import 'package:apptracer_flutter_platform_interface/apptracer_flutter_platform_interface.dart';

/// Session-local counters use elapsed time so a wall clock change cannot
/// prematurely reopen the window or permanently block reporting.
class EventRateLimiter {
  /// Uses a monotonic clock unless a test clock is supplied.
  EventRateLimiter({Duration Function()? elapsed})
      : _elapsed = elapsed ?? _runningClock();

  static Duration Function() _runningClock() {
    final watch = Stopwatch()..start();
    return () => watch.elapsed;
  }

  final Duration Function() _elapsed;
  final _groups = <String, int>{};
  Duration? _start;
  int _accepted = 0;

  /// Events suppressed since the last reset.
  int skipped = 0;

  /// Forget all groups and counters on stop.
  void clear() {
    _groups.clear();
    _accepted = skipped = 0;
    _start = null;
  }

  /// Consume a slot only when both limits allow delivery.
  bool admit(TracerEvent event, TracerRateLimit limit) {
    if (limit.maxEvents == 0 && limit.maxPerGroup == 0) return true;
    if (!limit.includeFatal &&
        (event.fatal || event.severity == TracerSeverity.fatal)) {
      return true;
    }
    final now = _elapsed();
    if (_start == null || now - _start! >= limit.period) {
      _start = now;
      _groups.clear();
      _accepted = 0;
    }
    if (limit.maxEvents > 0 && _accepted >= limit.maxEvents) {
      skipped++;
      return false;
    }
    if (limit.maxPerGroup > 0) {
      final key = event.issueKey ??
          SyntheticIssueKey.forError(
            exceptionType: event.exceptionType,
            frames: event.stackTrace.frames,
          );
      final count = _groups[key] ?? 0;
      if (count >= limit.maxPerGroup ||
          (count == 0 && _groups.length >= 4096)) {
        skipped++;
        return false;
      }
      _groups[key] = count + 1;
    }
    _accepted++;
    return true;
  }
}
