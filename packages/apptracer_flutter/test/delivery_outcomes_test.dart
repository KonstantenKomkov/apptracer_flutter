import 'package:apptracer_flutter/apptracer_flutter.dart';
import 'package:apptracer_flutter/src/tracer_client.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  test(
      'delivery outcomes distinguish final HTTP results and intermediate failures',
      () {
    TracerDeliveryOutcome? outcome(TracerDeliveryState state, String reason) =>
        TracerDeliveryDiagnostic(state, reason: reason).outcome;
    expect(outcome(TracerDeliveryState.sent, 'http_204'),
        TracerDeliveryOutcome.sent);
    expect(outcome(TracerDeliveryState.dropped, 'http_400'),
        TracerDeliveryOutcome.rejected);
    expect(outcome(TracerDeliveryState.dropped, 'retry_exhausted'),
        TracerDeliveryOutcome.lost);
    expect(outcome(TracerDeliveryState.retry, 'http_429'), isNull);
    expect(outcome(TracerDeliveryState.failed, 'storage_unavailable'), isNull);
  });
  test('local decisions are observable without claiming native delivery',
      () async {
    final client = TracerClient(
        platform: FakeTracerPlatform(), bindings: FakeErrorHandlerBindings());
    final diagnostics = <TracerDeliveryDiagnostic>[];
    await client.start(TracerOptions(
      deliveryListener: diagnostics.add,
      filterErrorPolicy: TracerFilterErrorPolicy.drop,
      rateLimit: const TracerRateLimit(maxEvents: 1),
      beforeSend: (event) =>
          event.message == 'bad' ? throw StateError('private') : event,
    ));
    for (final message in ['bad', 'ok', 'ok', 'other']) {
      await client.recordError(message, null);
    }
    expect(diagnostics.map((e) => e.reason),
        ['filter_error', 'duplicate', 'rate_limit']);
    expect(diagnostics.map((e) => e.outcome),
        everyElement(TracerDeliveryOutcome.filtered));
    expect(
        (await client.checkConfiguration()).unavailableOutcomes,
        unorderedEquals([
          TracerDeliveryOutcome.sent,
          TracerDeliveryOutcome.lost,
          TracerDeliveryOutcome.rejected
        ]));
  });
}
