import 'package:apptracer_flutter/apptracer_flutter.dart';
import 'package:apptracer_flutter/src/error_handler_chain.dart';
import 'package:apptracer_flutter/src/tracer_client.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

class _Broken implements StackTrace {
  @override
  String toString() => throw StateError('failed');
}

void main() {
  test('manual and automatic reporting tolerate broken formatters', () async {
    final platform = FakeTracerPlatform();
    var calls = 0;
    final bindings = FakeErrorHandlerBindings(flutterOnError: (_) => calls++);
    final client = TracerClient(platform: platform, bindings: bindings);
    await client.start(const TracerOptions());
    await client.recordError(_Broken(), _Broken());
    bindings.flutterOnError!(
        FlutterErrorDetails(exception: _Broken(), stack: _Broken()));
    bindings.platformOnError!(_Broken(), _Broken());
    client.handleZoneError(_Broken(), _Broken());
    expect(calls, 1);
    expect(platform.events, hasLength(4));
    for (final event in platform.events) {
      expect(event.exceptionType, '_Broken');
      expect(event.message, '[message unavailable]');
      expect(event.stackTrace.raw, isEmpty);
    }
  });

  test('a failing reporter cannot suppress or repeat application handlers', () {
    var calls = 0;
    final bindings = FakeErrorHandlerBindings(
      flutterOnError: (_) => calls++,
      platformOnError: (_, __) => true,
    );
    ErrorHandlerChain(
      bindings: bindings,
      onFlutterError: (_) => throw _Broken(),
      onPlatformError: (_, __) => throw _Broken(),
    ).install(
        captureFlutterErrors: true, capturePlatformDispatcherErrors: true);
    bindings.flutterOnError!(FlutterErrorDetails(exception: _Broken()));
    expect(calls, 1);
    expect(bindings.platformOnError!(_Broken(), _Broken()), isTrue);
  });
}
