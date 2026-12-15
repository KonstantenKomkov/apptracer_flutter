import 'dart:convert';
import 'dart:io';

import 'package:apptracer_flutter/apptracer_flutter.dart';
import 'package:apptracer_flutter/src/tracer_client.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test/fakes.dart';

void main() {
  test('measure facade initialization and large stack reporting', () async {
    const frames = 5000;
    const warmup = 3;
    const samples = 15;
    final raw = List.generate(
            frames, (i) => '#$i      Foo.run (package:app/foo.dart:$i:1)')
        .join('\n');
    final starts = <int>[];
    final reports = <int>[];
    final rss = <int>[];
    for (var i = -warmup; i < samples; i++) {
      final platform = FakeTracerPlatform();
      final client = TracerClient(
          platform: platform, bindings: FakeErrorHandlerBindings());
      final watch = Stopwatch()..start();
      await client.start(const TracerOptions());
      final start = watch.elapsedMicroseconds;
      watch.reset();
      await client.recordError(StateError('probe'), raw);
      watch.stop();
      expect(platform.events.single.stackTrace.frames, hasLength(128));
      expect(platform.logs, hasLength(1));
      if (i >= 0) {
        starts.add(start);
        reports.add(watch.elapsedMicroseconds);
        rss.add(ProcessInfo.currentRss);
      }
      await client.stop();
    }
    const output = String.fromEnvironment('BENCHMARK_OUTPUT');
    File(output).writeAsStringSync(jsonEncode({
      'dart': Platform.version,
      'os': Platform.operatingSystemVersion,
      'frames': frames,
      'warmup': warmup,
      'samples': samples,
      'values': {'start_us': starts, 'report_us': reports, 'rss_bytes': rss},
    }));
  });
}
