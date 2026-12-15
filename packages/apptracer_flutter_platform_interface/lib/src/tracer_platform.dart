import 'package:flutter/foundation.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'models/tracer_event.dart';
import 'models/tracer_delivery_diagnostic.dart';
import 'models/tracer_diagnostic_result.dart';
import 'models/tracer_collection_result.dart';
import 'models/tracer_options.dart';
import 'models/tracer_queue_state.dart';

/// The interface every platform implementation of the Tracer integration
/// implements.
///
/// Platform implementations must extend this class rather than implement it, so
/// that new members can be added without a breaking change. The
/// [PlatformInterface] token check enforces that.
///
/// ### Why [initialize] takes no `appRunner`
///
/// Running the host application inside a guarded zone is a Dart-side concern:
/// the zone, the handler chain and the "call `appRunner` exactly once" rule are
/// identical on every platform. Duplicating them per platform would be a way to
/// get them subtly wrong per platform. That logic therefore lives in
/// `Tracer.initialize` in the `apptracer_flutter` package, and this interface
/// stays a thin transport contract.
abstract class TracerPlatform extends PlatformInterface {
  /// Creates a platform implementation.
  TracerPlatform() : super(token: _token);

  static final Object _token = Object();

  static TracerPlatform _instance = UnsupportedTracerPlatform();

  /// The implementation registered for the current platform.
  ///
  /// Defaults to [UnsupportedTracerPlatform], which is inert. It is never
  /// `null`, so callers never have to null-check before use.
  static TracerPlatform get instance => _instance;

  /// Registers [value] as the implementation for the current platform.
  static set instance(TracerPlatform value) {
    PlatformInterface.verify(value, _token);
    _instance = value;
  }

  /// Whether collection is currently running.
  ///
  /// `false` before [initialize], after [stopCollection], when collection was
  /// disabled through [TracerOptions.isCollectionEnabled], and on any platform
  /// without an implementation.
  bool get isEnabled;

  /// Short identifier of the delivery backend, used in diagnostics — for
  /// example `android-native`, `ios-native`, `sentry-http` or `unsupported`.
  /// Use a fixed identifier without account data or credentials.
  String get backendName;

  /// Updates diagnostics even when an already running SDK needs no second start.
  /// A pending session detaches listeners while earlier cleanup finishes.
  void configureDelivery(TracerOptions options,
      {bool activateListener = true}) {
    deliveryListener = activateListener ? options.deliveryListener : null;
  }

  /// Listener for the current session. Backends may supply a constructor fallback.
  @protected
  TracerDeliveryListener? deliveryListener;

  /// Whether breadcrumbs have to be mirrored into the platform log buffer as
  /// they happen.
  ///
  /// The native SDKs have no notion of a breadcrumb: the only way a trail
  /// reaches a report — including a *native* crash or an ANR, which the Dart
  /// side never sees — is if each entry was written to the native log when it
  /// occurred. Those implementations leave this `true`.
  ///
  /// A backend that carries breadcrumbs as structured data with the event,
  /// such as the Sentry protocol, sets this to `false`; mirroring there would
  /// send every breadcrumb twice.
  bool get mirrorsBreadcrumbsToLog => true;

  /// Whether this backend needs an `issueKey` synthesised when the caller did
  /// not supply one.
  ///
  /// Both native SDKs do: measured against a live project, Tracer keys an
  /// Android group on the top frame's class and method alone, so a
  /// `StateError` and a `TimeoutException` thrown from two closures in the
  /// same `build` land in one group; on iOS a Dart trace has no native
  /// addresses to group on at all. A backend that groups on richer data — the
  /// Sentry protocol, which carries the exception type and the full frame list
  /// — leaves this `false`. The Web implementation also enables this to
  /// distinguish errors after converting browser Dart stacks to JS syntax.
  /// See [SyntheticIssueKey].
  bool get needsSyntheticIssueKey => false;

  /// Starts the platform SDK with [options].
  ///
  /// Implementations must not throw: a failure to start has to leave the
  /// integration disabled, not break the host application.
  Future<void> initialize(TracerOptions options);

  /// Invalidates a prepared start before a serialized withdrawal reaches native code.
  void cancelPendingStart() {}

  /// Stops collection and releases platform resources.
  ///
  /// Must be idempotent.
  Future<void> stopCollection();

  /// Performs the legacy stop and observes its result without requesting a purge.
  /// Older implementations continue to receive their [stopCollection] call.
  Future<TracerCollectionResult> stopCollectionAndGetState() async {
    await stopCollection();
    return getCollectionState();
  }

  /// Temporarily disables a live SDK without purging reports or account data.
  /// This is not consent withdrawal or cancellation of in-flight uploads.
  Future<TracerCollectionResult> pauseCollection() async =>
      const TracerCollectionResult(TracerCollectionState.unsupported,
          reason: 'runtime_pause_unsupported');

  /// Resumes a live pause. Must never initialize a stopped SDK or bypass purge.
  Future<TracerCollectionResult> resumeCollection() async =>
      const TracerCollectionResult(TracerCollectionState.unsupported,
          reason: 'runtime_resume_unsupported');

  /// Runs the optional heap module. Never installs or enables it implicitly.
  Future<TracerDiagnosticResult> runHeapDump({required String tag}) async =>
      const TracerDiagnosticResult(TracerDiagnosticState.unsupported,
          reason: 'heap_dumps_unsupported');

  /// Requests an unconstrained one-time disk sample from an installed module.
  Future<TracerDiagnosticResult> runDiskUsage() async =>
      const TracerDiagnosticResult(TracerDiagnosticState.unsupported,
          reason: 'disk_usage_unsupported');

  /// Updates the opt-in native provider installed by the Android host.
  Future<TracerDiagnosticResult> setHeapDumpEnabled(bool enabled) async =>
      const TracerDiagnosticResult(TracerDiagnosticState.unsupported,
          reason: 'heap_dump_provider_unsupported');

  /// Explicit start without bootstrapping the application. Older backends
  /// remain source compatible but cannot claim deferred native support.
  Future<TracerCollectionResult> startCollection(TracerOptions options) async {
    if (options.nativeInitialization == TracerNativeInitialization.deferred) {
      return const TracerCollectionResult(TracerCollectionState.unsupported,
          reason: 'deferred_initialization_unsupported');
    }
    await initialize(options);
    return getCollectionState();
  }

  /// Stops even before initialization. An older implementation cannot prove
  /// that its persisted reports were removed, so the default is unsupported.
  Future<TracerCollectionResult> stopAndClearCollection() async {
    await stopCollection();
    return const TracerCollectionResult(TracerCollectionState.unsupported,
        reason: 'native_cleanup_unsupported');
  }

  /// Native implementations query their process-wide state over the channel.
  Future<TracerCollectionResult> getCollectionState() async =>
      TracerCollectionResult(isEnabled
          ? TracerCollectionState.enabled
          : backendName == 'unsupported'
              ? TracerCollectionState.unsupported
              : TracerCollectionState.disabled);

  /// Stops pending queue work synchronously before serialized consent cleanup.
  void cancelQueue() {}

  /// Reads the queue without starting delivery.
  TracerQueueState getQueueState() =>
      const TracerQueueState(TracerQueueStatus.unsupported);

  /// Waits for queued work without bypassing server retry delays.
  Future<TracerQueueState> flush({required Duration timeout}) async =>
      const TracerQueueState(TracerQueueStatus.unsupported);

  /// Delivers [event] to Tracer.
  Future<void> recordError(TracerEvent event);

  /// Appends [message] to the log buffer that Tracer attaches to events.
  Future<void> recordLog(String message);

  /// Sets a custom key/value pair on all subsequent events.
  Future<void> setCustomKey({required String key, required String value});

  /// Removes a previously set custom key.
  Future<void> removeCustomKey(String key);

  /// Associates subsequent events with [userId], or clears it when `null`.
  ///
  /// A user identifier is personal data. Nothing sets it automatically; call
  /// this only when you have a lawful basis to do so.
  Future<void> setUserId(String? userId);
}

/// The inert implementation used on platforms that have none.
///
/// Every method succeeds and does nothing. A single diagnostic line is printed
/// the first time the integration is used, so that the absence of reports is
/// discoverable without turning it into a crash.
class UnsupportedTracerPlatform extends TracerPlatform {
  /// Creates the inert implementation.
  UnsupportedTracerPlatform();

  bool _warned = false;

  @override
  bool get isEnabled => false;

  @override
  String get backendName => 'unsupported';

  void _warnOnce() {
    if (_warned) {
      return;
    }
    _warned = true;
    debugPrint(
      'apptracer_flutter: no Tracer implementation is registered for '
      '${kIsWeb ? 'web' : defaultTargetPlatform.name}, so Dart errors are being discarded. '
      'Android, iOS and Web use the bundled plugins. Web needs the JS project appToken. '
      'For supported macOS, Windows and Ubuntu configurations, add '
      'apptracer_flutter_desktop and set TracerOptions.dsn to the target Tracer '
      'project DSN for the official Sentry SDK. Aurora OS is unsupported. '
      'See docs/platform-matrix.md.',
    );
  }

  @override
  Future<void> initialize(TracerOptions options) async => _warnOnce();

  @override
  Future<void> stopCollection() async {}

  @override
  Future<void> recordError(TracerEvent event) async => _warnOnce();

  @override
  Future<void> recordLog(String message) async {}

  @override
  Future<void> setCustomKey({
    required String key,
    required String value,
  }) async {}

  @override
  Future<void> removeCustomKey(String key) async {}

  @override
  Future<void> setUserId(String? userId) async {}
}
