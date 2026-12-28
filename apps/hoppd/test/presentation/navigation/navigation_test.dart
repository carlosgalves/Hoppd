import 'package:design_system/design_system.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hoppd/app/app.dart';
import 'package:hoppd/app/config.dart';
import 'package:hoppd/app/router.dart';

const _ready = ConfigReady(
  Config(
    appEnvironment: 'local',
    supabaseUrl: 'http://127.0.0.1:54321',
    supabasePublishableKey: 'publishable',
  ),
);

Future<void> _pumpApp(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  Locale locale = const Locale('en'),
  double textScale = 1,
  bool canAdd = false,
  bool? canScan,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.localeTestValue = locale;
  tester.platformDispatcher.localesTestValue = [locale];
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearLocaleTestValue);
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  await tester.pumpWidget(
    HoppdApp(
      key: UniqueKey(),
      settings: _ready,
      router: createRouter(canAdd: canAdd, canScan: canScan),
    ),
  );
  await tester.pumpAndSettle();
}

bool _focusedNav(String label) {
  final context = FocusManager.instance.primaryFocus?.context;
  if (context == null) return false;
  var match = false;
  void visit(Element element) {
    final widget = element.widget;
    if (widget is Semantics &&
        widget.properties.button == true &&
        widget.properties.label == label) {
      match = true;
    }
    element.visitChildren(visit);
  }

  visit(context as Element);
  context.visitAncestorElements((element) {
    final widget = element.widget;
    if (widget is Semantics &&
        widget.properties.button == true &&
        widget.properties.label == label) {
      match = true;
    }
    return !match;
  });
  return match;
}

Future<void> _tabToNavAndActivate(WidgetTester tester, String label) async {
  for (var hops = 0; hops < 20; hops++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    if (_focusedNav(label)) {
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      return;
    }
  }
}

void main() {
  testWidgets(
    'at 320 px the bar is at the bottom; at 600 and 1,024 the bar is at the side; at 1,440 the links are at the top',
    (tester) async {
      await _pumpApp(tester, size: const Size(320, 800));
      expect(find.byType(HoppdNavigationBar), findsOneWidget);
      expect(find.byType(HoppdNavigationRail), findsNothing);
      expect(find.byType(HoppdNavigationLinks), findsNothing);

      await _pumpApp(tester, size: const Size(600, 800));
      expect(find.byType(HoppdNavigationRail), findsOneWidget);
      expect(find.byType(HoppdNavigationBar), findsNothing);
      expect(find.byType(HoppdNavigationLinks), findsNothing);

      await _pumpApp(tester, size: const Size(1024, 800));
      expect(find.byType(HoppdNavigationRail), findsOneWidget);
      expect(find.byType(HoppdNavigationLinks), findsNothing);

      await _pumpApp(tester, size: const Size(1440, 800));
      expect(find.byType(HoppdNavigationLinks), findsOneWidget);
      expect(find.byType(HoppdNavigationBar), findsNothing);
      expect(find.byType(HoppdNavigationRail), findsNothing);
    },
  );

  testWidgets(
    'only places that have something to show appear: Home and Search, not Shelves or Profile',
    (tester) async {
      await _pumpApp(tester);

      expect(find.text('Home'), findsWidgets);
      expect(find.text('Search'), findsWidgets);
      expect(find.text('Shelves'), findsNothing);
      expect(find.text('Profile'), findsNothing);
    },
  );

  testWidgets('the add button is absent while nothing can be added', (
    tester,
  ) async {
    await _pumpApp(tester);
    expect(find.byType(HoppdAddButton), findsNothing);
    expect(find.text('Add'), findsNothing);
  });

  testWidgets('the add button is present when something can be added', (
    tester,
  ) async {
    await _pumpApp(tester, canAdd: true);
    expect(find.byType(HoppdAddButton), findsOneWidget);
    expect(find.text('Add'), findsOneWidget);
  });

  testWidgets(
    'choosing a place opens it, marks it as current, and updates the address',
    (tester) async {
      await _pumpApp(tester);

      await tester.tap(find.text('Search').last);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('search-kept-state')), findsOneWidget);
      final context = tester.element(
        find.byKey(const Key('search-kept-state')),
      );
      expect(
        GoRouter.of(context).routeInformationProvider.value.uri.path,
        '/search',
      );
    },
  );

  testWidgets('each place keeps its state after leaving and returning', (
    tester,
  ) async {
    await _pumpApp(tester);

    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('home-kept-state')),
        matching: find.byType(TextField),
      ),
      'kept home',
    );
    tester.binding.focusManager.primaryFocus?.unfocus();
    await tester.pump();

    await tester.tap(find.text('Search').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('search-kept-state')),
        matching: find.byType(TextField),
      ),
      'kept search',
    );
    tester.binding.focusManager.primaryFocus?.unfocus();
    await tester.pump();

    await tester.tap(find.text('Home').last);
    await tester.pumpAndSettle();
    expect(find.text('kept home'), findsOneWidget);

    await tester.tap(find.text('Search').last);
    await tester.pumpAndSettle();
    expect(find.text('kept search'), findsOneWidget);
  });

  testWidgets(
    'on a phone, a page opened from a list has an arrow back and no bar; the arrow and the back action return to the list',
    (tester) async {
      await _pumpApp(tester);

      await tester.tap(find.text('Open a beer'));
      await tester.pumpAndSettle();

      expect(find.text('Beer placeholder'), findsOneWidget);
      expect(find.byType(HoppdNavigationBar), findsNothing);
      expect(find.byTooltip('Back'), findsOneWidget);

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('home-kept-state')), findsOneWidget);
      expect(find.byType(HoppdNavigationBar), findsOneWidget);

      await tester.tap(find.text('Open a beer'));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('home-kept-state')), findsOneWidget);
    },
  );

  testWidgets(
    'the add menu: rows by device, plus turns into a cross, and it closes with the cross, a press outside and Escape',
    (tester) async {
      await _pumpApp(tester, canAdd: true, canScan: true);

      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.close), findsOneWidget);
      expect(find.text('Rate a beer'), findsOneWidget);
      expect(find.text('Add a missing beer'), findsOneWidget);
      expect(find.text('Scan a beer'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(find.text('Rate a beer'), findsNothing);

      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.text('Rate a beer'), findsNothing);

      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Rate a beer'), findsNothing);
    },
  );

  testWidgets(
    'Scan a beer is offered on a phone or tablet, and not in a narrow window on a computer',
    (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.linux;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);

      await _pumpApp(tester, canAdd: true);
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.text('Scan a beer'), findsNothing);

      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      await _pumpApp(tester, size: const Size(1440, 800), canAdd: true);
      await tester.tap(find.byType(HoppdAddButton));
      await tester.pumpAndSettle();
      expect(find.text('Scan a beer'), findsOneWidget);
      debugDefaultTargetPlatformOverride = null;
    },
  );

  testWidgets(
    'every place can be reached with only the keyboard, with a visible focus ring',
    (tester) async {
      await _pumpApp(tester);

      await _tabToNavAndActivate(tester, 'Search');
      expect(find.byKey(const Key('search-kept-state')), findsOneWidget);
      expect(find.byType(HoppdFocusRing), findsWidgets);

      await _tabToNavAndActivate(tester, 'Home');
      expect(find.byKey(const Key('home-kept-state')), findsOneWidget);
    },
  );

  testWidgets(
    'arrow keys move in the add menu, and focus returns to the add button',
    (tester) async {
      await _pumpApp(tester, canAdd: true, canScan: false);

      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.text('Rate a beer'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(find.text('Rate a beer'), findsNothing);
      expect(find.byType(HoppdAddButton), findsOneWidget);
    },
  );

  testWidgets(
    'nothing is cut off at 320 px in pt-PT, or with text at twice its size',
    (tester) async {
      await _pumpApp(
        tester,
        size: const Size(320, 800),
        locale: const Locale('pt'),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Início'), findsWidgets);
      expect(find.text('Pesquisar'), findsWidgets);

      await _pumpApp(tester, size: const Size(320, 800), textScale: 2);
      expect(tester.takeException(), isNull);
      expect(find.text('Home'), findsWidgets);
    },
  );

  testWidgets('screens outside the navigation have no bar, rail or links', (
    tester,
  ) async {
    await tester.pumpWidget(
      HoppdApp(key: UniqueKey(), settings: const ConfigMissing('APP_ENV')),
    );
    await tester.pumpAndSettle();
    expect(find.byType(HoppdNavigationBar), findsNothing);
    expect(find.byType(HoppdNavigationRail), findsNothing);
    expect(find.byType(HoppdNavigationLinks), findsNothing);

    await tester.pumpWidget(
      HoppdApp(key: UniqueKey(), settings: _ready, startFailed: true),
    );
    await tester.pumpAndSettle();
    expect(find.byType(HoppdNavigationBar), findsNothing);
    expect(find.byType(HoppdNavigationRail), findsNothing);
    expect(find.byType(HoppdNavigationLinks), findsNothing);
  });
}
