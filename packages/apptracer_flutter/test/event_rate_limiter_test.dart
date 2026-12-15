import 'package:apptracer_flutter/apptracer_flutter.dart';
import 'package:apptracer_flutter/src/event_rate_limiter.dart';
import 'package:apptracer_flutter/src/tracer_client.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  test('window resets on the boundary and fatal limits are opt-in', () {
    var now = Duration.zero;
    final limiter = EventRateLimiter(elapsed: () => now);
    const limit = TracerRateLimit(maxEvents: 1, includeFatal: true);
    final event = TracerEvent(
        exceptionType: 'Error',
        message: '',
        stackTrace: DartStackTrace.empty,
        fatal: true);
    expect(limiter.admit(event, limit), isTrue);
    now = limit.period - const Duration(microseconds: 1);
    expect(limiter.admit(event, limit), isFalse);
    now = limit.period;
    expect(limiter.admit(event, limit), isTrue);
    expect(limiter.skipped, 1);
  });

  test('filters, per-group and global budgets precede raw logging', () async {
    final platform = FakeTracerPlatform();
    final client =
        TracerClient(platform: platform, bindings: FakeErrorHandlerBindings());
    await client.start(TracerOptions(
      rateLimit: const TracerRateLimit(maxEvents: 2, maxPerGroup: 1),
      beforeSend: (e) => e.message == 'ignore' ? null : e,
    ).copyWith());
    await client.recordError('ignore', 'stack');
    await client.recordError('a', 'stack');
    await client.recordError('b', 'stack');
    await client.recordError('c', 'stack', issueKey: 'other');
    await client.recordError('d', 'stack', issueKey: 'third');
    await client.recordError('e', 'stack', fatal: true);
    await client.recordError('f', 'stack', severity: TracerSeverity.fatal);
    expect(platform.events.map((e) => e.message), ['a', 'c', 'e', 'f']);
    expect(platform.logs, hasLength(4));
    expect(client.rateLimitedEvents, 2);
    await client.stop();
    expect(client.rateLimitedEvents, 0);
    final invalid = await client.startCollection(
        const TracerOptions(rateLimit: TracerRateLimit(period: Duration.zero)));
    expect(invalid.reason, 'invalid_rate_limit');
  });
}
