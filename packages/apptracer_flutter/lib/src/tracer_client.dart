import 'dart:async';
import 'dart:convert';
import 'dart:isolate';

import 'package:apptracer_flutter_platform_interface/apptracer_flutter_platform_interface.dart';
import 'package:flutter/foundation.dart';

import 'breadcrumb_buffer.dart';
import 'configuration_report.dart';
import 'deduplicator.dart';
import 'error_handler_chain.dart';
import 'error_normalizer.dart';
import 'event_rate_limiter.dart';

String? _invalidLimit(TracerOptions options) {
  final limit = options.rateLimit;
  if (limit.period <= Duration.zero ||
      limit.maxEvents < 0 ||
      limit.maxPerGroup < 0) {
    return 'invalid_rate_limit';
  }
  if (options.maxBreadcrumbs < 0) return 'invalid_max_breadcrumbs';
  if (options.maxRawStackTraceLogBytes < 0) {
    return 'invalid_max_raw_stack_trace_log_bytes';
  }
  if (options.maxStackFrames < 0) return 'invalid_max_stack_frames';
  return null;
}

/// The Dart-side engine behind the [Tracer] facade.
///
/// Kept as an ordinary object rather than a pile of statics so that the
/// handler-chaining, deduplication and breadcrumb rules can be tested without
/// process-wide state. Application code should use [Tracer].
class TracerClient {
  static TracerClient _instance = TracerClient();

  /// The client used by the public facade in this isolate.
  static TracerClient get instance => _instance;

  @visibleForTesting
  static set instance(TracerClient client) => _instance = client;

  /// Creates a client.
  ///
  /// [platform] defaults to the registered platform implementation, resolved
  /// lazily so that a plugin registered after construction is still picked up.
  TracerClient({
    TracerPlatform? platform,
    ErrorHandlerBindings bindings = const ErrorHandlerBindings.live(),
    EventDeduplicator? deduplicator,
  })  : _platformOverride = platform,
        _bindings = bindings,
        _deduplicator = deduplicator ?? EventDeduplicator();

  final TracerPlatform? _platformOverride;
  final ErrorHandlerBindings _bindings;
  final EventDeduplicator _deduplicator;
  final _limiter = EventRateLimiter();

  /// Number suppressed in this session.
  int get rateLimitedEvents => _limiter.skipped;

  TracerOptions _options = const TracerOptions();
  BreadcrumbBuffer _breadcrumbs = BreadcrumbBuffer(maxLength: 100);
  final Map<String, String> _customKeys = <String, String>{};
  ErrorHandlerChain? _chain;
  bool _started = false;
  bool _paused = false;
  int _generation = 0;
  int? _startingGeneration;
  String? _rejectedBootstrapReason;
  Future<void> _lifecycleTail = Future<void>.value();

  Future<TracerCollectionResult> _serialize(
    Future<TracerCollectionResult> Function() action,
  ) {
    final next = _lifecycleTail.then((_) => action());
    _lifecycleTail = next.then<void>((_) {}, onError: (Object _) {});
    return next;
  }

  void _disableDart() {
    _paused = false;
    _suspendDart();
    _deduplicator.clear();
    _limiter.clear();
    _breadcrumbs.clear();
    _customKeys.clear();
  }

  ReceivePort? _isolateErrors;

  /// Provides a single listener per active session on VM platforms.
  SendPort? get isolateErrorPort {
    if (kIsWeb || !isEnabled) return null;
    final current = _isolateErrors;
    if (current != null) return current.sendPort;
    final port = _isolateErrors = ReceivePort();
    port.listen((dynamic message) {
      if (!identical(port, _isolateErrors) || !isEnabled) return;
      if (message case [final String error, final String? stack]) {
        recordUnhandledError(error, StackTrace.fromString(stack ?? ''));
      }
    });
    return port.sendPort;
  }

  /// Rejects queued messages and retires all copies of the old send port.
  void stopIsolateCapture() {
    _isolateErrors?.close();
    _isolateErrors = null;
  }

  void _suspendDart() {
    stopIsolateCapture();
    _started = false;
    _chain?.restore();
    _chain = null;
  }

  /// The platform implementation in use.
  TracerPlatform get platform => _platformOverride ?? TracerPlatform.instance;

  /// The options this client was started with.
  TracerOptions get options => _options;

  /// Whether the client started and collection is running.
  bool get isEnabled => _started && platform.isEnabled;

  /// The buffered breadcrumbs, oldest first.
  List<TracerBreadcrumb> get breadcrumbs => _breadcrumbs.entries;

  /// The custom keys currently applied to every event.
  Map<String, String> get customKeys =>
      Map<String, String>.unmodifiable(_customKeys);

  /// Whether the error handlers are installed.
  @visibleForTesting
  bool get hasInstalledHandlers => _chain?.isInstalled ?? false;

  /// Starts collection with [options].
  ///
  /// Never throws. A platform SDK that fails to start leaves the client
  /// disabled; the host application keeps running either way.
  Future<void> start(TracerOptions options) async {
    final reason = _invalidLimit(options);
    if (options.isCollectionEnabled && reason != null) {
      // Remember a rejected cold bootstrap for a later argumentless retry.
      // A live, paused or starting session still owns its validated options.
      if (!_started && !_paused && _startingGeneration != _generation) {
        _rejectedBootstrapReason = reason;
      }
      return;
    }
    final needsStop = _started ||
        _paused ||
        _startingGeneration != null ||
        platform.isEnabled;
    _configureDelivery(options);
    _options = options;
    if (options.nativeInitialization == TracerNativeInitialization.deferred ||
        !options.isCollectionEnabled) {
      if (needsStop) {
        // A second bootstrap must also stop the already running native SDK.
        await _startCollection(options.copyWith(isCollectionEnabled: false));
      } else {
        ++_generation;
        _disableDart();
      }
      return;
    }
    await _startCollection(options);
  }

  void _configureDelivery(TracerOptions options) {
    _rejectedBootstrapReason = null;
    final listenerChanged =
        _options.deliveryListener != options.deliveryListener;
    if (listenerChanged ||
        _options.resolvedAppToken != options.resolvedAppToken ||
        _options.auroraAccountScope != options.auroraAccountScope ||
        _options.apiUrl != options.apiUrl ||
        _options.dsn != options.dsn ||
        _options.isCollectionEnabled != options.isCollectionEnabled) {
      ++_generation;
      platform.configureDelivery(options, activateListener: false);
    }
    if (!_started && !_paused) {
      _options = options;
    } else if (listenerChanged) {
      _options = _options.copyWith(
          deliveryListener: options.deliveryListener,
          removeDeliveryListener: options.deliveryListener == null);
    }
  }

  /// Starts transport without re-running appRunner or creating a guarded zone.
  Future<TracerCollectionResult> startCollection([TracerOptions? options]) {
    final rejected = _rejectedBootstrapReason;
    if (options == null && rejected != null) {
      return Future.value(TracerCollectionResult(TracerCollectionState.error,
          reason: rejected));
    }
    if (options != null &&
        (!options.isCollectionEnabled || _invalidLimit(options) == null)) {
      _configureDelivery(options);
    }
    return _startCollection(options ?? _options);
  }

  Future<TracerCollectionResult> _startCollection(TracerOptions requested) {
    if (requested.privacyFilter.enabled &&
        requested.initialCustomKeys.isNotEmpty) {
      requested = requested.copyWith(
          initialCustomKeys:
              requested.privacyFilter.fields(requested.initialCustomKeys));
    }
    final reason = _invalidLimit(requested);
    final invalid = reason == null
        ? null
        : TracerCollectionResult(TracerCollectionState.error, reason: reason);
    if (!requested.isCollectionEnabled) {
      _cancelQueue();
      if (_startingGeneration != null) platform.cancelPendingStart();
      final generation = ++_generation;
      _disableDart();
      return _serialize(
          () => _stopPlatform(generation, invalidResult: invalid));
    }
    if (invalid != null) return Future.value(invalid);
    final generation = _generation;
    return _serialize(() async {
      if (generation != _generation) {
        return const TracerCollectionResult(
          TracerCollectionState.disabled,
          reason: 'superseded',
        );
      }
      var operation = 'startCollection';
      try {
        platform.configureDelivery(requested);
        if (isEnabled) {
          operation = 'getCollectionState';
          final current = await platform.getCollectionState();
          _observeCollectionResult(current, operation, generation);
          operation = 'startCollection';
          if (generation != _generation) {
            return const TracerCollectionResult(
              TracerCollectionState.disabled,
              reason: 'superseded',
            );
          }
          if (current.isEnabled) return current;
        }
        _options = requested;
        _rejectedBootstrapReason = null;
        _disableDart();
        _startingGeneration = generation;
        final result = await platform.startCollection(requested);
        if (generation != _generation) {
          return const TracerCollectionResult(
            TracerCollectionState.disabled,
            reason: 'superseded',
          );
        }
        _observeCollectionResult(result, 'startCollection', generation);
        if (!result.isEnabled) return result;
        if (!platform.isEnabled) {
          _diagnose(
            generation,
            operation: 'startCollection',
            reason: 'operation_error',
          );
          return const TracerCollectionResult(
            TracerCollectionState.error,
            reason: 'enabled_state_not_confirmed',
          );
        }
        _breadcrumbs = BreadcrumbBuffer(maxLength: requested.maxBreadcrumbs);
        _customKeys.addAll(requested.initialCustomKeys);
        _started = true;
        for (final entry in _customKeys.entries.toList()) {
          if (generation != _generation) break;
          await _guard(
            () => platform.setCustomKey(key: entry.key, value: entry.value),
            operation: 'setCustomKey',
          );
        }
        if (generation == _generation) _installHandlers();
        return generation == _generation
            ? result
            : const TracerCollectionResult(
                TracerCollectionState.disabled,
                reason: 'superseded',
              );
      } catch (error) {
        _diagnose(
          generation,
          operation: operation,
          reason: 'platform_exception',
        );
        if (generation == _generation) _disableDart();
        return TracerCollectionResult(
          TracerCollectionState.error,
          reason: 'start_failed: $error',
        );
      } finally {
        _startingGeneration = null;
      }
    });
  }

  TracerQueueControl? get _queue {
    final backend = platform;
    return backend is TracerQueueControl ? backend as TracerQueueControl : null;
  }

  void _cancelQueue() {
    try {
      _queue?.cancelQueue();
    } catch (_) {
      // Continue revocation even when a third-party queue fails to cancel.
    }
  }

  /// Reads queue counts only while authorized.
  TracerQueueState getQueueState() {
    try {
      if (!isEnabled) return const TracerQueueState(TracerQueueStatus.disabled);
      return _queue?.getQueueState() ??
          const TracerQueueState(TracerQueueStatus.unsupported);
    } catch (_) {
      return const TracerQueueState(TracerQueueStatus.failed);
    }
  }

  /// Enforces the caller deadline even for a third-party adapter.
  Future<TracerQueueState> flush({required Duration timeout}) async {
    const disabled = TracerQueueState(TracerQueueStatus.disabled);
    final generation = _generation;
    if (!isEnabled) return disabled;
    try {
      final queue = _queue;
      if (queue == null) {
        return const TracerQueueState(TracerQueueStatus.unsupported);
      }
      final result = await queue.flush(timeout: timeout).timeout(timeout,
          onTimeout: () => const TracerQueueState(TracerQueueStatus.timedOut));
      return generation == _generation && isEnabled ? result : disabled;
    } catch (_) {
      return const TracerQueueState(TracerQueueStatus.failed);
    }
  }

  /// Checks the current backend and validates the supplied or active options.
  Future<TracerConfigurationReport> checkConfiguration(
      [TracerOptions? options]) async {
    final selected = options ?? _options;
    final backend = platform;
    final generation = _generation;
    TracerCollectionState state;
    try {
      state = (await backend.getCollectionState()).state;
    } catch (_) {
      state = TracerCollectionState.error;
    }
    if (_generation != generation) state = TracerCollectionState.error;
    return TracerConfigurationReport.inspect(
        backend,
        state,
        isEnabled,
        selected,
        options == null
            ? _rejectedBootstrapReason ?? _invalidLimit(selected)
            : _invalidLimit(selected));
  }

  /// Observes transport; never grants permission to emit Dart events.
  Future<TracerCollectionResult> getCollectionState() async {
    final generation = _generation;
    try {
      final result = await platform.getCollectionState();
      _observeCollectionResult(result, 'getCollectionState', generation);
      return result;
    } catch (error) {
      _diagnose(
        generation,
        operation: 'getCollectionState',
        reason: 'platform_exception',
      );
      return TracerCollectionResult(
        TracerCollectionState.error,
        reason: 'state_failed: $error',
      );
    }
  }

  /// Runs an opt-in Android heap dump off the platform thread.
  Future<TracerDiagnosticResult> runHeapDump({required String tag}) =>
      _diagnostic('runHeapDump', () => platform.runHeapDump(tag: tag));

  /// Requests a one-time sample from an already installed disk module.
  Future<TracerDiagnosticResult> runDiskUsage() =>
      _diagnostic('runDiskUsage', platform.runDiskUsage);

  /// Changes the host-installed native heap decision provider.
  Future<TracerDiagnosticResult> setHeapDumpEnabled(bool enabled) =>
      _diagnostic(
        'setHeapDumpEnabled',
        () => platform.setHeapDumpEnabled(enabled),
        allowDisabled: !enabled,
      );

  Future<TracerDiagnosticResult> _diagnostic(
    String name,
    Future<TracerDiagnosticResult> Function() operation, {
    bool allowDisabled = false,
  }) async {
    if (!isEnabled && !allowDisabled) {
      return const TracerDiagnosticResult(
        TracerDiagnosticState.disabled,
        reason: 'collection_disabled',
      );
    }
    final generation = _generation;
    try {
      final result = await operation();
      if (result.state == TracerDiagnosticState.error) {
        _diagnose(generation, operation: name, reason: 'operation_error');
      }
      return generation == _generation
          ? result
          : const TracerDiagnosticResult(
              TracerDiagnosticState.disabled,
              reason: 'superseded',
            );
    } catch (_) {
      _diagnose(
        generation,
        operation: name,
        reason: 'platform_exception',
      );
      return const TracerDiagnosticResult(
        TracerDiagnosticState.error,
        reason: 'native_diagnostic_failed',
      );
    }
  }

  /// Pauses the current session, retaining its diagnostic context.
  /// Unlike stop/clear, this does not revoke consent or purge native queues.
  Future<TracerCollectionResult> pauseCollection() {
    _paused = _paused || _started;
    final generation = ++_generation;
    _suspendDart();
    return _serialize(() async {
      if (generation != _generation) {
        return const TracerCollectionResult(
          TracerCollectionState.disabled,
          reason: 'superseded',
        );
      }
      try {
        final result = await platform.pauseCollection();
        _observeCollectionResult(result, 'pauseCollection', generation);
        return result;
      } catch (error) {
        _diagnose(
          generation,
          operation: 'pauseCollection',
          reason: 'platform_exception',
        );
        return TracerCollectionResult(
          TracerCollectionState.error,
          reason: 'pause_failed: $error',
        );
      }
    });
  }

  /// Resumes only a previously authorized, paused Dart session.
  Future<TracerCollectionResult> resumeCollection() {
    final generation = _generation;
    return _serialize(() async {
      if (generation != _generation || !_paused) {
        return const TracerCollectionResult(
          TracerCollectionState.disabled,
          reason: 'no_live_pause',
        );
      }
      try {
        final result = await platform.resumeCollection();
        if (generation != _generation) {
          return const TracerCollectionResult(
            TracerCollectionState.disabled,
            reason: 'superseded',
          );
        }
        _observeCollectionResult(result, 'resumeCollection', generation);
        if (result.isEnabled && platform.isEnabled) {
          _paused = false;
          _started = true;
          _installHandlers();
        } else if (result.isEnabled) {
          _diagnose(generation,
              operation: 'resumeCollection', reason: 'operation_error');
          return const TracerCollectionResult(
            TracerCollectionState.error,
            reason: 'enabled_state_not_confirmed',
          );
        }
        return result;
      } catch (error) {
        _diagnose(
          generation,
          operation: 'resumeCollection',
          reason: 'platform_exception',
        );
        return TracerCollectionResult(
          TracerCollectionState.error,
          reason: 'resume_failed: $error',
        );
      }
    });
  }

  void _installHandlers() {
    if (!_options.captureFlutterErrors &&
        !_options.capturePlatformDispatcherErrors) {
      return;
    }
    final chain = _chain ??= ErrorHandlerChain(
      onFlutterError: recordFlutterError,
      onPlatformError: recordUnhandledError,
      bindings: _bindings,
      debug: _options.debug,
    );
    chain.install(
      captureFlutterErrors: _options.captureFlutterErrors,
      capturePlatformDispatcherErrors: _options.capturePlatformDispatcherErrors,
    );
  }

  /// Stops collection, removes the installed handlers and restores whatever
  /// was there before.
  ///
  /// Always reaches the platform, including before a successful Dart start.
  Future<void> stop() async {
    _cancelQueue();
    if (_startingGeneration != null) platform.cancelPendingStart();
    final generation = ++_generation;
    _disableDart();
    _options = _options.copyWith(
      initialCustomKeys: const <String, String>{},
      preservePreviousReports: false,
    );
    await _serialize(() => _stopPlatform(generation));
  }

  Future<TracerCollectionResult> _stopPlatform(
    int generation, {
    TracerCollectionResult? invalidResult,
  }) async {
    try {
      if (generation == _generation) platform.configureDelivery(_options);
      final result = await platform.stopCollectionAndGetState();
      _observeCollectionResult(result, 'stopCollection', generation);
      if (invalidResult != null &&
          (result.state == TracerCollectionState.disabled ||
              result.state == TracerCollectionState.restartRequired)) {
        return invalidResult;
      }
      return result;
    } catch (error) {
      _diagnose(generation,
          operation: 'stopCollection', reason: 'platform_exception');
      return TracerCollectionResult(TracerCollectionState.error,
          reason: 'stop_failed: $error');
    }
  }

  /// Revokes Dart collection synchronously, then stops and purges transport.
  Future<TracerCollectionResult> stopAndClearCollection() {
    _cancelQueue();
    if (_startingGeneration != null) platform.cancelPendingStart();
    final generation = ++_generation;
    _disableDart();
    _options = _options.copyWith(
      initialCustomKeys: const <String, String>{},
      preservePreviousReports: false,
    );
    return _serialize(() async {
      try {
        if (generation == _generation) platform.configureDelivery(_options);
        final result = await platform.stopAndClearCollection();
        _observeCollectionResult(result, 'stopAndClearCollection', generation);
        return result;
      } catch (error) {
        _diagnose(
          generation,
          operation: 'stopAndClearCollection',
          reason: 'platform_exception',
        );
        return TracerCollectionResult(
          TracerCollectionState.error,
          reason: 'cleanup_failed: $error',
        );
      }
    });
  }

  /// Reports an error raised by the guarded zone.
  void handleZoneError(Object error, StackTrace stackTrace) =>
      recordUnhandledError(error, stackTrace);

  /// Reports an error that no application code caught.
  ///
  /// Reached from the guarded zone and from
  /// `PlatformDispatcher.instance.onError`. Severity follows
  /// [TracerOptions.reportUnhandledErrorsAsFatal], which defaults to `false`:
  /// an uncaught Dart error leaves the process running, and reporting it as
  /// fatal would count a crash that never happened against the crash-free
  /// metric.
  void recordUnhandledError(Object error, StackTrace stackTrace) {
    final fatal = _options.reportUnhandledErrorsAsFatal;
    unawaited(
      recordError(
        error,
        stackTrace,
        severity: fatal ? TracerSeverity.fatal : TracerSeverity.error,
        fatal: fatal,
      ),
    );
  }

  /// Reports a `FlutterErrorDetails`.
  void recordFlutterError(FlutterErrorDetails details) {
    if (!isEnabled) {
      return;
    }
    if (_deduplicator.isDuplicate(details.exception, details.stack)) {
      _filtered(_generation, 'duplicate');
      return;
    }
    final fatal = _options.reportUnhandledErrorsAsFatal;
    final event = ErrorNormalizer.fromFlutterError(
      details,
      severity: fatal ? TracerSeverity.fatal : TracerSeverity.error,
      fatal: fatal,
      customKeys: customKeys,
      breadcrumbs: breadcrumbs,
    );
    unawaited(_dispatch(event));
  }

  /// Reports [error] with [stackTrace].
  Future<void> recordError(
    Object? error,
    Object? stackTrace, {
    TracerSeverity severity = TracerSeverity.error,
    bool fatal = false,
    String? issueKey,
    Map<String, String> customKeys = const <String, String>{},
  }) async {
    if (!isEnabled) {
      return;
    }
    if (_deduplicator.isDuplicate(error, stackTrace)) {
      _filtered(_generation, 'duplicate');
      return;
    }
    final merged = <String, String>{...this.customKeys, ...customKeys};
    final event = ErrorNormalizer.fromError(
      error,
      stackTrace,
      severity: severity,
      fatal: fatal,
      issueKey: issueKey,
      customKeys: merged,
      breadcrumbs: breadcrumbs,
    );
    await _dispatch(event);
  }

  Future<void> _dispatch(TracerEvent event) async {
    final generation = _generation;
    if (!isEnabled) return;
    var outgoing = event;
    // A hook can reinitialize the facade before it returns or throws.
    final options = _options;
    final beforeSend = options.beforeSend;
    if (beforeSend != null) {
      try {
        final filtered = beforeSend(outgoing);
        if (filtered == null) {
          _filtered(generation, 'before_send');
          _log('event dropped by beforeSend');
          return;
        }
        outgoing = filtered;
      } catch (_) {
        if (options.filterErrorPolicy == TracerFilterErrorPolicy.drop) {
          _filtered(generation, 'filter_error');
          _log('beforeSend threw; event dropped by filter error policy');
          return;
        }
        _log('beforeSend threw; original event kept by filter error policy');
      }
    }

    outgoing = options.privacyFilter.event(outgoing);
    // После beforeSend, чтобы ключ, выставленный хуком, не затирался, и до
    // отправки. Бэкенды, которые группируют сами по достаточным данным,
    // оставляют флаг false и ключ не получают.
    if (outgoing.issueKey == null && platform.needsSyntheticIssueKey) {
      final String key = SyntheticIssueKey.forError(
        exceptionType: outgoing.exceptionType,
        frames: outgoing.stackTrace.frames,
      );
      // Ключ определяет группу в Tracer, поэтому в debug его печать экономит
      // час на вопрос «почему это событие оказалось не там, где я ждал».
      _log('issueKey synthesised for ${outgoing.exceptionType}: $key');
      outgoing = outgoing.copyWith(issueKey: key);
    }

    if (!isEnabled || generation != _generation) return;
    if (!_limiter.admit(outgoing, options.rateLimit)) {
      _filtered(generation, 'rate_limit');
      return;
    }
    if (options.attachRawStackTraceAsLog &&
        outgoing.stackTrace.raw.isNotEmpty) {
      await _guard(
        () => platform.recordLog(
          _rawStackTraceLog(outgoing, options.maxRawStackTraceLogBytes),
        ),
        operation: 'recordLog',
      );
    }

    if (!isEnabled || generation != _generation) return;
    final limited = outgoing.stackTrace.limitFrames(options.maxStackFrames);
    await _guard(
      () => platform.recordError(
        identical(limited, outgoing.stackTrace)
            ? outgoing
            : outgoing.copyWith(stackTrace: limited),
      ),
      operation: 'recordError',
    );
  }

  /// Builds the verbatim stack-trace log line.
  ///
  /// An obfuscated AOT trace is a list of addresses plus a header; only the
  /// exact original text can be fed to `flutter symbolize`. Reformatting it,
  /// or sending only the parsed frames, would destroy the one artefact that
  /// makes the report decodable.
  static String _rawStackTraceLog(TracerEvent event, int maxBytes) {
    final buffer = StringBuffer()
      ..writeln('--- apptracer_flutter: verbatim Dart stack trace ---')
      ..writeln(event.title);
    if (event.stackTrace.needsSymbolication) {
      buffer.writeln(
        'address-only trace; decode with: flutter symbolize '
        '-d app.<platform>-<arch>.symbols',
      );
    }
    final prefix = buffer.toString();
    // Обфусцированный трейс уходит дословно: только его принимает
    // flutter symbolize, и он же единственный, ради которого вся эта запись
    // существует. Читаемый трейс symbolize не нужен, поэтому его номера
    // кадров можно обезвредить.
    final raw = event.stackTrace.needsSymbolication
        ? event.stackTrace.raw
        : defuseFrameNumbers(event.stackTrace.raw);
    if (maxBytes <= 0) {
      return '$prefix$raw';
    }
    return truncateToBytes('$prefix$raw', maxBytes);
  }

  /// Rewrites Dart frame numbers so Tracer's console cannot mistake them for
  /// log records.
  ///
  /// The console parses the event log by looking for the *next* record marker
  /// in sequence — `#3` after `#2` — and expects `#0 timestamp | text` where it
  /// finds one. A Dart stack trace numbers its frames the same way, so a trace
  /// sitting in record `#2` hands the parser a `#3` of its own a few lines
  /// down. The table view then renders nothing but
  /// «Ошибка форматирования текста … Match line error», and points at the text
  /// tab instead. Measured against a live project on 2026-08-26, and confirmed
  /// by the case that works: an obfuscated trace numbers its frames `#00`,
  /// `#01`, `#02`, so a parser hunting for `#2` never matches it.
  ///
  /// Indentation does not help — the leading space was tried first and the
  /// parser found `#3` anyway. Only removing the `#N` sequence does. Frames
  /// become `[0]`, `[1]`, which reads as a frame index and matches nothing the
  /// console looks for.
  ///
  /// Applied to readable traces only. An obfuscated AOT trace has to survive
  /// byte for byte, because `flutter symbolize` is the one thing that makes it
  /// decodable, and it is also the case the console renders correctly anyway.
  @visibleForTesting
  static String defuseFrameNumbers(String raw) =>
      raw.replaceAllMapped(_frameNumber, (Match m) => '${m[1]}[${m[2]}]');

  static final RegExp _frameNumber = RegExp(r'^(\s*)#(\d+)', multiLine: true);

  /// Truncates [text] to at most [maxBytes] UTF-8 bytes, on a line boundary.
  ///
  /// Whole lines only: half a stack frame is not a stack frame, and
  /// `flutter symbolize` parses line by line. The beginning is kept, because
  /// that is where the `build_id` header and the frames nearest the throw
  /// live. What was dropped is stated rather than left to be guessed at.
  @visibleForTesting
  static String truncateToBytes(String text, int maxBytes) {
    if (maxBytes <= 0) {
      return '';
    }
    if (utf8.encode(text).length <= maxBytes) {
      return text;
    }

    final lines = const LineSplitter().convert(text);
    String marker(int count) =>
        '... [apptracer_flutter] truncated, $count more line(s); '
        'raise TracerOptions.maxRawStackTraceLogBytes\n';
    final reserve = utf8.encode(marker(lines.length)).length;
    if (reserve > maxBytes) {
      const short = '... truncated';
      return short.substring(0, maxBytes.clamp(1, short.length));
    }
    final kept = StringBuffer();
    var used = reserve;
    var dropped = lines.length;
    for (final line in lines) {
      used += utf8.encode(line).length + 1;
      if (used > maxBytes) break;
      kept.writeln(line);
      dropped--;
    }
    return '$kept${marker(dropped)}';
  }

  /// Buffers [breadcrumb] and mirrors it into the platform log buffer.
  ///
  /// The mirror matters: a native crash or an ANR is captured by the native
  /// SDK, which knows nothing about the Dart-side buffer, so breadcrumbs are
  /// only present in such a report if they were written to the native log as
  /// they happened.
  void addBreadcrumb(TracerBreadcrumb breadcrumb) {
    if (!isEnabled) return;
    final generation = _generation;
    var incoming = breadcrumb;
    final options = _options;
    final beforeBreadcrumb = options.beforeBreadcrumb;
    if (beforeBreadcrumb != null) {
      try {
        final filtered = beforeBreadcrumb(incoming);
        if (filtered == null) {
          return;
        }
        incoming = filtered;
      } catch (_) {
        if (options.filterErrorPolicy == TracerFilterErrorPolicy.drop) {
          _log(
            'beforeBreadcrumb threw; breadcrumb dropped by filter error policy',
          );
          return;
        }
        _log(
          'beforeBreadcrumb threw; original breadcrumb kept by filter error policy',
        );
      }
    }
    if (!isEnabled || generation != _generation) return;
    incoming = options.privacyFilter.breadcrumb(incoming);
    _breadcrumbs.add(incoming);
    if (isEnabled && platform.mirrorsBreadcrumbsToLog) {
      unawaited(
        _guard(
          () => platform.recordLog(incoming.toLogLine()),
          operation: 'recordLog',
        ),
      );
    }
  }

  /// Writes [message] straight to the platform log buffer.
  Future<void> recordLog(String message) async {
    if (!isEnabled) {
      return;
    }
    await _guard(() => platform.recordLog(_options.privacyFilter.text(message)),
        operation: 'recordLog');
  }

  /// Sets a custom key on every subsequent event.
  Future<void> setCustomKey({
    required String key,
    required String value,
  }) async {
    if (!isEnabled || key.isEmpty) {
      return;
    }
    value = _options.privacyFilter.value(key, value);
    key = _options.privacyFilter.text(key);
    _customKeys[key] = value;
    if (!isEnabled) {
      return;
    }
    await _guard(
      () => platform.setCustomKey(key: key, value: value),
      operation: 'setCustomKey',
    );
  }

  /// Removes a previously set custom key.
  Future<void> removeCustomKey(String key) async {
    key = _options.privacyFilter.text(key);
    _customKeys.remove(key);
    if (!isEnabled) {
      return;
    }
    await _guard(
      () => platform.removeCustomKey(key),
      operation: 'removeCustomKey',
    );
  }

  /// Associates subsequent events with [userId], or clears it when `null`.
  Future<void> setUserId(String? userId) async {
    if (!isEnabled) {
      return;
    }
    await _guard(() => platform.setUserId(userId), operation: 'setUserId');
  }

  void _filtered(int generation, String reason) {
    if (generation != _generation || !isEnabled) return;
    final listener = _options.deliveryListener;
    if (listener == null) return;
    TracerDeliveryDiagnostic(
      TracerDeliveryState.dropped,
      reason: reason,
      backend: platform.backendName,
      operation: 'recordError',
    ).notify(listener);
  }

  void _diagnose(
    int generation, {
    required String operation,
    required String reason,
  }) {
    if (generation != _generation) return;
    final listener = _options.deliveryListener;
    if (listener == null) return;
    TracerDeliveryDiagnostic(TracerDeliveryState.failed,
            reason: reason, backend: platform.backendName, operation: operation)
        .notify(listener);
  }

  void _observeCollectionResult(
    TracerCollectionResult result,
    String operation,
    int generation,
  ) {
    if (result.state == TracerCollectionState.error &&
        !result.failureReported) {
      _diagnose(generation, operation: operation, reason: 'operation_error');
    }
  }

  Future<void> _guard(
    Future<void> Function() action, {
    required String operation,
  }) async {
    final generation = _generation;
    try {
      await action();
    } catch (_) {
      _diagnose(
        generation,
        operation: operation,
        reason: 'platform_exception',
      );
      _log('platform call failed: $operation');
    }
  }

  void _log(String message) {
    if (!_options.debug) return;
    try {
      debugPrint('apptracer_flutter: $message');
    } catch (_) {
      // The application's debug printer must never change a filter decision.
    }
  }
}
