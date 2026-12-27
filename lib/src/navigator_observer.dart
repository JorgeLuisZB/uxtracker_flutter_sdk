import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'ux_tracker.dart';

/// Records every screen the person sees, as [UxTracker.screen] does:
///
/// ```dart
/// MaterialApp(navigatorObservers: [UxTrackerNavigatorObserver()], …)
/// ```
///
/// Coming back to a screen counts too. Dialogs, menus and bottom sheets don't, and tabs never reach the navigator:
/// call [UxTracker.screen] for the ones that matter. Each nested [Navigator] needs its own observer.
class UxTrackerNavigatorObserver extends NavigatorObserver {
  /// [screenName] names each screen, and is [routeName] by default. Null or empty means not to record it.
  UxTrackerNavigatorObserver({this.screenName = routeName});

  final String? Function(Route<dynamic> route) screenName;

  /// Kept by navigator, because an app that builds its observers in `build` replaces them in every rebuild.
  static final Expando<_Screens> _screensOf = Expando();

  /// The name in the route's settings. An address, like `/orders?email=ana@example.com`, loses what follows its path:
  /// it often carries personal data.
  static String? routeName(Route<dynamic> route) {
    final name = route.settings.name;
    return name != null && name.startsWith('/') ? name.split(RegExp('[?#]')).first : name;
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _update((routes) => routes.insert(previousRoute == null ? 0 : _after(previousRoute, routes), route));

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) => _update((routes) => routes.remove(route));

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) => _update((routes) => routes.remove(route));

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) => _update((routes) {
        if (newRoute != null) routes.insert(_after(oldRoute, routes), newRoute);
        routes.remove(oldRoute);
      });

  /// Where the route above [route] goes: on top of all when it is unknown.
  static int _after(Route<dynamic>? route, List<Route<dynamic>> routes) {
    final index = routes.indexWhere((item) => identical(item, route));
    return index < 0 ? routes.length : index + 1;
  }

  void _update(void Function(List<Route<dynamic>> routes) change) {
    final screens = _screensOf[navigator ?? this] ??= _Screens();
    change(screens.routes);
    // One call, like popUntil, can go through several screens, and the person only sees the last one.
    scheduleMicrotask(() {
      final visible = screens.routes.whereType<PageRoute<dynamic>>().lastOrNull;
      if (visible == null || identical(visible, screens.visible)) return;
      screens.visible = visible;
      _record(visible);
    });
  }

  void _record(Route<dynamic> route) {
    final name = screenName(route);
    if (name != null && name.isNotEmpty) {
      UxTracker.screen(name);
    } else if (kDebugMode && route.settings.name == null) {
      debugPrint('UxTracker: a screen without a name was not recorded; give its route RouteSettings(name: …)');
    }
  }
}

/// What a navigator is showing.
class _Screens {
  /// From the bottom to the top, with dialogs and menus.
  final List<Route<dynamic>> routes = [];

  /// The last screen seen, recorded or not.
  Route<dynamic>? visible;
}
