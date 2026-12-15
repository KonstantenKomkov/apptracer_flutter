@TestOn('vm')
library;

import 'dart:isolate';

import 'package:apptracer_flutter/apptracer_flutter.dart';
import 'package:apptracer_flutter/src/tracer_client.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void _worker(String message) => throw StateError(message);

Future<void> _spawn(SendPort? port) async {
  final exit = ReceivePort();
  try {
    await Isolate.spawn(_worker, 'worker failed',
        onError: port, onExit: exit.sendPort);
    await exit.first.timeout(const Duration(seconds: 5));
    await Future<void>.delayed(Duration.zero);
  } finally {
    exit.close();
  }
}

void main() {
  test('Isolate.spawn delivers once and old ports stay disconnected', () async {
    final platform = FakeTracerPlatform();
    final previous = TracerClient.instance;
    TracerClient.instance =
        TracerClient(platform: platform, bindings: FakeErrorHandlerBindings());
    addTearDown(() async {
      await Tracer.stopCollection();
      TracerClient.instance = previous;
    });
    expect(Tracer.isolateErrorPort, isNull);
    await Tracer.startCollection();
    final port = Tracer.isolateErrorPort!;
    expect(Tracer.isolateErrorPort, port);
    await _spawn(port);
    expect(platform.events.single.message, contains('worker failed'));
    expect(platform.events.single.stackTrace.raw, contains('_worker'));
    Tracer.stopIsolateCapture();
    await _spawn(port);
    expect(platform.events, hasLength(1));
    final next = Tracer.isolateErrorPort!;
    next.send(['queued', 'stack']);
    await Tracer.stopAndClearCollection();
    expect(Tracer.isolateErrorPort, isNull);
    await Tracer.startCollection();
    await _spawn(next);
    expect(platform.events, hasLength(1));
    await _spawn(Tracer.isolateErrorPort);
    expect(platform.events, hasLength(2));
  });
}
