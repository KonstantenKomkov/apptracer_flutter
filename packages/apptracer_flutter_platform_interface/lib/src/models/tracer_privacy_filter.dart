import 'dart_stack_trace.dart';
import 'tracer_breadcrumb.dart';
import 'tracer_event.dart';

/// Best-effort masking for Dart reports. Do not send sensitive data deliberately.
/// This cannot inspect native crashes, user IDs or opaque unlabelled secrets.
final class TracerPrivacyFilter {
  /// Enable common patterns and additional case-insensitive structured keys.
  const TracerPrivacyFilter({this.keys = const {}}) : enabled = true;

  /// Preserve existing behavior.
  const TracerPrivacyFilter.disabled()
      : enabled = false,
        keys = const {};

  /// Whether masking is active.
  final bool enabled;

  /// Additional keys whose entire values must be hidden.
  final Set<String> keys;

  static const _mask = '[redacted]';
  static const _secret =
      r'(?:[\w-]*token|password|passwd|pwd|authorization|api[_-]?key|secret|cookie)';
  static final _key = RegExp('^$_secret\$', caseSensitive: false);
  static final _assignment = RegExp(
    r'''(\b''' +
        _secret +
        r'''["']?\s*[:=]\s*)(?:(?:bearer|basic)\s+)?(?:"[^"]*"|'[^']*'|[^\s,;&}]+)''',
    caseSensitive: false,
  );
  static final _patterns = [
    RegExp(r'\b(?:bearer|basic)\s+[^\s,;]+', caseSensitive: false),
    RegExp(r'\beyJ[\w-]*\.[\w-]+\.[\w-]*'),
    RegExp(r'''\b[\w.%+-]+@[\w.-]+\.[a-zA-Z]{2,}'''),
    RegExp(r'\+?\d(?:[ ().-]*\d){6,}'),
    RegExp(r'''[?#][^\s#?]*=[^\s"']*'''),
  ];

  /// Masks labelled credentials, JWTs, email, phone/card numbers and URL parameters.
  String text(String input) {
    if (!enabled) return input;
    var output = input.replaceAllMapped(_assignment, (m) => '${m[1]}$_mask');
    for (final pattern in _patterns) {
      output = output.replaceAll(pattern, _mask);
    }
    return output;
  }

  /// Masks a structured value even when its contents have no recognizable pattern.
  String value(String key, String input) {
    if (!enabled) return input;
    if (_key.hasMatch(key) ||
        keys.any((k) => k.toLowerCase() == key.toLowerCase())) {
      return _mask;
    }
    return text(input);
  }

  /// Sanitizes both names and values.
  Map<String, String> fields(Map<String, String> data) => !enabled
      ? data
      : {
          for (final entry in data.entries)
            text(entry.key): value(entry.key, entry.value),
        };

  /// Sanitizes a breadcrumb before buffering or native mirroring.
  TracerBreadcrumb breadcrumb(TracerBreadcrumb crumb) => !enabled
      ? crumb
      : crumb.copyWith(
          message: text(crumb.message),
          category: crumb.category == null ? null : text(crumb.category!),
          data: fields(crumb.data),
        );

  /// Creates a wire-safe snapshot without retaining the original exception.
  TracerEvent event(TracerEvent source) {
    if (!enabled) return source;
    final raw = text(source.stackTrace.raw);
    return TracerEvent(
      exceptionType: text(source.exceptionType),
      message: text(source.message),
      stackTrace: DartStackTrace.parse(raw),
      severity: source.severity,
      fatal: source.fatal,
      issueKey: source.issueKey == null ? null : text(source.issueKey!),
      customKeys: fields(source.customKeys),
      breadcrumbs: source.breadcrumbs.map(breadcrumb).toList(),
      library: source.library == null ? null : text(source.library!),
      context: source.context == null ? null : text(source.context!),
      timestamp: source.timestamp,
    );
  }
}
