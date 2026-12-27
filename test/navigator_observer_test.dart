import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:uxtracker_flutter_sdk/src/platform_interface.dart';
import 'package:uxtracker_flutter_sdk/uxtracker_flutter_sdk.dart';

class _RecordingPlatform extends UxTrackerPlatform with MockPlatformInterfaceMixin {
  final screens = <Object?>[];

  @override
  Future<T?> invoke<T>(String method, [Map<String, Object?>? arguments]) async {
    screens.add(method == 'screen' ? arguments!['name'] : method);
    return null;
  }
}

void main() {
  late _RecordingPlatform platform;
  final key = GlobalKey<NavigatorState>();
  NavigatorState navigator() => key.currentState!;

  setUp(() => UxTrackerPlatform.instance = platform = _RecordingPlatform());

  Route<void> page(String? name) =>
      MaterialPageRoute(settings: RouteSettings(name: name), builder: (_) => Scaffold(body: Text('$name')));

  Widget app({UxTrackerNavigatorObserver? observer, Color? color}) => MaterialApp(
        color: color,
        navigatorKey: key,
        navigatorObservers: [observer ?? UxTrackerNavigatorObserver()],
        onGenerateRoute: (settings) => page(settings.name == '/' ? 'Home' : settings.name),
      );

  /// The screens recorded since the last time it was called.
  Future<List<Object?>> seen(WidgetTester tester, [void Function()? action]) async {
    action?.call();
    await tester.pumpAndSettle();
    final result = [...platform.screens];
    platform.screens.clear();
    return result;
  }

  testWidgets('records each screen, and coming back to it', (tester) async {
    await tester.pumpWidget(app());

    expect(await seen(tester), ['Home']);
    expect(await seen(tester, () => navigator().push(page('Orders'))), ['Orders']);
    expect(await seen(tester, () => navigator().push(page('Order'))), ['Order']);
    expect(await seen(tester, () => navigator().pop()), ['Orders']);
    expect(await seen(tester, () => navigator().maybePop()), ['Home']);
  });

  testWidgets('dialogs, bottom sheets and menus are not screens', (tester) async {
    await tester.pumpWidget(app());
    await seen(tester);
    final context = tester.element(find.text('Home'));

    for (final open in <void Function()>[
      () => showDialog<void>(context: context, routeSettings: const RouteSettings(name: 'Dialog'), builder: (_) => const Dialog()),
      () => showModalBottomSheet<void>(context: context, builder: (_) => const SizedBox(height: 90)),
      () => showMenu<void>(context: context, position: RelativeRect.fill, items: [const PopupMenuItem(child: Text('Item'))]),
    ]) {
      expect(await seen(tester, open), isEmpty);
      expect(await seen(tester, () => navigator().pop()), isEmpty);
    }
  });

  testWidgets('only the screen the person ends in counts', (tester) async {
    await tester.pumpWidget(app());
    await seen(tester);
    void open(List<String> names) {
      for (final name in names) {
        navigator().push(page(name));
      }
    }

    expect(await seen(tester, () => open(['Orders', 'Order'])), ['Order']);
    expect(await seen(tester, () => navigator().pushReplacement(page('Receipt'))), ['Receipt']);
    expect(await seen(tester, () => navigator().popUntil((route) => route.isFirst)), ['Home']);
    open(['Cart', 'Payment']);
    expect(await seen(tester, () => navigator().pushAndRemoveUntil(page('Thanks'), (_) => false)), ['Thanks']);
    expect(await seen(tester, () => navigator().popAndPushNamed('Orders')), ['Orders']);
  });

  testWidgets('a change below the visible screen records nothing', (tester) async {
    await tester.pumpWidget(app());
    final orders = page('Orders');
    await seen(tester, () => navigator().push(orders));
    await seen(tester, () => navigator().push(page('Order')));

    final other = page('Other orders');
    expect(await seen(tester, () => navigator().replace(oldRoute: orders, newRoute: other)), isEmpty);
    expect(await seen(tester, () => navigator().removeRoute(other)), isEmpty);
    expect(await seen(tester, () => navigator().pop()), ['Home']);
  });

  testWidgets('works when a dialog is open over the screen that leaves', (tester) async {
    await tester.pumpWidget(app());
    await seen(tester, () => navigator().push(page('Orders')));
    showDialog<void>(context: navigator().context, builder: (_) => const Dialog());
    await seen(tester);

    expect(await seen(tester, () => navigator().pushReplacement(page('Receipt'))), ['Receipt']);
    showDialog<void>(context: navigator().context, builder: (_) => const Dialog());
    expect(await seen(tester, () => navigator().popUntil((route) => route.isFirst)), ['Home']);
  });

  testWidgets('rebuilding the app neither repeats nor loses screens', (tester) async {
    await tester.pumpWidget(app());
    await seen(tester, () => navigator().push(page('Orders')));

    await tester.pumpWidget(app(color: Colors.red));
    expect(await seen(tester), isEmpty);
    expect(await seen(tester, () => navigator().pop()), ['Home']);
  });

  testWidgets('the swipe of iOS counts only when it finishes', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await tester.pumpWidget(app());
    await seen(tester, () => navigator().push(page('Orders')));

    await tester.dragFrom(const Offset(5, 300), const Offset(100, 0));
    expect(await seen(tester), isEmpty);
    await tester.dragFrom(const Offset(5, 300), const Offset(600, 0));
    expect(await seen(tester), ['Home']);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('an address is recorded without its parameters', (tester) async {
    await tester.pumpWidget(app());
    await seen(tester);

    expect(await seen(tester, () => navigator().pushNamed('/orders?email=ana@example.com#top')), ['/orders']);
    expect(await seen(tester, () => navigator().push(page('Any questions?'))), ['Any questions?']);
  });

  testWidgets('a screen without a name is skipped, but coming back from it counts', (tester) async {
    await tester.pumpWidget(app());
    await seen(tester);

    for (final name in [null, '']) {
      expect(await seen(tester, () => navigator().push(page(name))), isEmpty);
      expect(await seen(tester, () => navigator().pop()), ['Home']);
    }
  });

  testWidgets('the app can change or skip names', (tester) async {
    String? name(Route<dynamic> route) => switch (UxTrackerNavigatorObserver.routeName(route)) {
          'Splash' => null,
          final name? when name.startsWith('/orders/') => 'Order',
          final name => name,
        };
    await tester.pumpWidget(app(observer: UxTrackerNavigatorObserver(screenName: name)));
    await seen(tester);

    expect(await seen(tester, () => navigator().pushNamed('/orders/8431?tab=notes')), ['Order']);
    expect(await seen(tester, () => navigator().pushNamed('Splash')), isEmpty);
  });

  testWidgets('follows a navigator that receives its list of pages', (tester) async {
    Widget pages(List<String> names) => MaterialApp(
          home: Navigator(
            key: key,
            observers: [UxTrackerNavigatorObserver()],
            onDidRemovePage: (_) {},
            pages: [for (final name in names) MaterialPage(key: ValueKey(name), name: name, child: Text(name))],
          ),
        );
    Future<List<Object?>> show(List<String> names) async {
      await tester.pumpWidget(pages(names));
      return seen(tester);
    }

    expect(await show(['Home', 'Order']), ['Order']);
    expect(await show(['Home', 'Orders', 'Order']), isEmpty);
    expect(await show(['Home']), ['Home']);
    expect(await show(['Login']), ['Login']);
    expect(await show(['Home', 'Orders', 'Order']), ['Order']);
    expect(await show(['Home', 'Order']), isEmpty);
  });

  testWidgets('each nested navigator has its own observer', (tester) async {
    final nested = GlobalKey<NavigatorState>();
    await tester.pumpWidget(app());
    final shell = MaterialPageRoute<void>(
      settings: const RouteSettings(name: 'Shell'),
      builder: (_) => Navigator(
        key: nested,
        observers: [UxTrackerNavigatorObserver()],
        onGenerateRoute: (_) => page('Tab'),
      ),
    );
    await seen(tester);

    expect(await seen(tester, () => navigator().push(shell)), ['Shell', 'Tab']);
    expect(await seen(tester, () => nested.currentState!.push(page('Detail'))), ['Detail']);
    expect(await seen(tester, () => nested.currentState!.pop()), ['Tab']);
    expect(await seen(tester, () => navigator().pop()), ['Home']);
  });
}
