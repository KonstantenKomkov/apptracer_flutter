import 'package:apptracer_flutter/apptracer_flutter.dart';
import 'package:apptracer_flutter/src/tracer_client.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

class _Backend extends FakeTracerPlatform {
  _Backend(this.backendName);
  @override
  final String backendName;
  bool fails = false;
  @override
  Future<TracerCollectionResult> getCollectionState() async {
    if (fails) throw StateError('private');
    return super.getCollectionState();
  }
}

void main() {
  test('configuration checks never start a transport or echo secrets',
      () async {
    const options = TracerOptions(
        appToken: 'private', dsn: 'https://private@host/', maxStackFrames: -1);
    final platform = _Backend('sentry-sdk')..fails = true;
    final client = TracerClient(platform: platform);
    final report = await client.checkConfiguration(options);
    expect(report.adapter, 'sentry-sdk');
    expect(report.sdkAvailable, isNull);
    expect(
        report.issues,
        containsAll(
            ['invalid_dsn', 'invalid_max_stack_frames', 'platform_error']));
    expect(report.toString(), isNot(contains('private')));
    expect(platform.startCalls, 0);
    expect(
        (await TracerClient(platform: _Backend('private')).checkConfiguration())
            .adapter,
        'custom');
    expect(
        (await TracerClient(platform: UnsupportedTracerPlatform())
                .checkConfiguration())
            .sdkAvailable,
        isFalse);
  });

  test('observes enabled and missing settings by adapter', () async {
    final client = TracerClient(
        platform: _Backend('android-native'),
        bindings: FakeErrorHandlerBindings());
    await client.startCollection();
    final report = await client.checkConfiguration();
    expect(report.sdkAvailable, isTrue);
    expect(report.dartEnabled, isTrue);
    expect(report.capabilities, contains('pause_resume'));
    expect(report.issues, isEmpty);
    final web = await TracerClient(platform: _Backend('web-tracer-http'))
        .checkConfiguration();
    expect(web.issues, contains('missing_app_token'));
  });
}
