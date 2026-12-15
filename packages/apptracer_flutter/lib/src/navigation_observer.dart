import 'package:apptracer_flutter_platform_interface/apptracer_flutter_platform_interface.dart';
import 'package:flutter/widgets.dart';

import 'tracer_client.dart';

/// Records named route changes as navigation breadcrumbs.
/// Arguments, query strings and fragments are excluded. Use [filterName] to
/// replace dynamic path segments with templates or omit a route entirely.
class TracerNavigatorObserver extends NavigatorObserver {
  /// Use one instance per Navigator.
  TracerNavigatorObserver({this.filterName});

  /// Receives the stripped name. Return null to omit this route.
  final String? Function(String name)? filterName;

  String? _name(Route<dynamic>? route) {
    final name = route?.settings.name?.split(RegExp('[?#]')).first;
    if (name == null || name.isEmpty) return null;
    final filter = filterName;
    return filter == null ? name : filter(name);
  }

  void _report(String action, Route<dynamic>? from, Route<dynamic>? to) {
    final client = TracerClient.instance;
    if (!client.isEnabled) return;
    try {
      final source = _name(from);
      final destination = _name(to);
      if (source == null && destination == null) return;
      client.addBreadcrumb(TracerBreadcrumb(
        message: action,
        category: 'navigation',
        data: {
          if (source != null) 'from': source,
          if (destination != null) 'to': destination,
        },
      ));
    } catch (_) {
      // A failing name filter must neither block navigation nor expose names.
    }
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _report('push', previousRoute, route);

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _report('pop', route, previousRoute);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) =>
      _report('replace', oldRoute, newRoute);

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _report('remove', route, previousRoute);
}
