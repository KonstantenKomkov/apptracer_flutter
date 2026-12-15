import 'package:apptracer_flutter/apptracer_flutter.dart';
import 'package:apptracer_flutter/src/tracer_client.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  const filter = TracerPrivacyFilter(keys: {'Name'});
  const data =
      'a@b.test +7 (999) 123-45-67 eyJabc.xyz.sig password="a b" token=qwerty '
      '4111 1111 1111 1111 https://example.test/a?x=hidden&y=two';
  test('masks common patterns, credentials and selected keys', () {
    expect(
        filter.text(data),
        '[redacted] [redacted] [redacted] password=[redacted] token=[redacted] '
        '[redacted] https://example.test/a[redacted]');
    expect(
        filter.text('Authorization: Bearer abc'), 'Authorization: [redacted]');
    expect(filter.text('safe text'), 'safe text');
    expect(const TracerPrivacyFilter.disabled().text(data), data);
  });

  test('masks hooks, raw logs, direct calls and bootstrap keys', () async {
    final platform = FakeTracerPlatform();
    final client =
        TracerClient(platform: platform, bindings: FakeErrorHandlerBindings());
    await client.start(TracerOptions(
      privacyFilter: filter,
      initialCustomKeys: const {'name': 'private'},
      beforeSend: (e) => e.copyWith(context: 'private@b.test'),
      beforeBreadcrumb: (b) => b.copyWith(category: 'private@b.test'),
    ));
    await client.setCustomKey(key: 'password', value: 'private');
    await client.recordLog('token=private');
    client.addBreadcrumb(TracerBreadcrumb(
        message: 'private@b.test', data: const {'NAME': 'private'}));
    await client.recordError('private@b.test', 'https://app.test?query=private',
        customKeys: const {'name': 'private'}, issueKey: 'private@b.test');
    expect(platform.events.single.error, isNull);
    expect(platform.keys, {'name': '[redacted]', 'password': '[redacted]'});
    expect(platform.logs, hasLength(3));
    for (final item in [
      ...platform.logs,
      client.options.initialCustomKeys,
      client.breadcrumbs,
      platform.events.single.toMap()
    ]) {
      expect(item.toString(), isNot(contains('private')));
    }
  });
}
