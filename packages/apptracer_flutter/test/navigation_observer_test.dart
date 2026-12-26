import 'dart:async';

import 'package:apptracer_flutter/apptracer_flutter.dart';
import 'package:apptracer_flutter/src/tracer_client.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  testWidgets('push, replace and pop omit arguments and private parameters',
      (tester) async {
    final previous = TracerClient.instance;
    final platform = FakeTracerPlatform();
    TracerClient.instance =
        TracerClient(platform: platform, bindings: FakeErrorHandlerBindings());
    addTearDown(() {
      TracerClient.instance = previous;
    });
    await Tracer.startCollection();
    final observer = TracerNavigatorObserver(
        filterName: (name) => name.startsWith('/user/') ? '/user/:id' : name);
    final key = GlobalKey<NavigatorState>();
    await tester.pumpWidget(WidgetsApp(
      color: const Color(0xFF000000),
      navigatorKey: key,
      navigatorObservers: [observer],
      onGenerateRoute: (settings) => PageRouteBuilder<void>(
        settings: settings,
        pageBuilder: (_, __, ___) => const SizedBox(),
      ),
    ));
    final nav = key.currentState!;
    unawaited(nav.pushNamed<void>('/user/private?secret=private',
        arguments: 'private'));
    await tester.pumpAndSettle();
    unawaited(nav.pushReplacementNamed<void, void>('/cart#private'));
    await tester.pumpAndSettle();
    nav.pop();
    await tester.pumpAndSettle();
    final crumbs = Tracer.breadcrumbs;
    expect(crumbs.map((b) => b.message), ['push', 'push', 'replace', 'pop']);
    expect(crumbs[2].data, {'from': '/user/:id', 'to': '/cart'});
    expect(crumbs.last.data, {'from': '/cart', 'to': '/'});
    expect(platform.logs.join(), isNot(contains('private')));
    await Tracer.stopCollection();
  });
}
