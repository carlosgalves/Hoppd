import 'package:design_system/design_system.dart';
import 'package:domain/accounts.dart';
import 'package:domain/catalog.dart';
import 'package:domain/core.dart';
import 'package:domain/ratings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hoppd/l10n/generated/app_localizations.dart';
import 'package:hoppd/presentation/catalog/beer_screen.dart';
import 'package:hoppd/presentation/catalog/brewery_screen.dart';
import 'package:hoppd/presentation/catalog/search_screen.dart';
import 'package:test_support/test_support.dart';

Future<void> _pumpSearch(
  WidgetTester tester, {
  required FakeCatalogRepository catalog,
  FakeCatalogViewStore? views,
  FakeRatingRepository? ratings,
  FakeAccountRepository? accounts,
  Size size = const Size(390, 844),
  Locale locale = const Locale('en'),
  double textScale = 1,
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

  final router = GoRouter(
    initialLocation: '/search',
    routes: [
      GoRoute(
        path: '/search',
        builder: (_, _) => const SearchScope(child: SearchScreen()),
      ),
      GoRoute(
        path: '/beers/:beerId',
        builder: (context, state) =>
            BeerScreen(beerId: state.pathParameters['beerId']!),
      ),
      GoRoute(
        path: '/breweries/:breweryId',
        builder: (context, state) =>
            BreweryScreen(breweryId: state.pathParameters['breweryId']!),
      ),
    ],
  );

  await tester.pumpWidget(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<CatalogRepository>.value(value: catalog),
        RepositoryProvider<CatalogViewStore>.value(
          value: views ?? FakeCatalogViewStore(),
        ),
        RepositoryProvider<AccountRepository>.value(
          value: accounts ?? FakeAccountRepository(),
        ),
        RepositoryProvider<RatingRepository>.value(
          value: ratings ?? FakeRatingRepository(),
        ),
      ],
      child: MaterialApp.router(
        theme: HoppdTheme.light(),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
        builder: (context, child) =>
            Scaffold(body: child ?? const SizedBox.shrink()),
      ),
    ),
  );
}

FakeCatalogRepository _catalog() {
  return FakeCatalogRepository(
    beers: [
      fakeCatalogBeer(id: 'beer-1', displayName: 'Bock Damm'),
      fakeCatalogBeer(id: 'beer-2', displayName: 'Double Bock'),
      fakeCatalogBeer(id: 'beer-3', displayName: '<b>Markup Bock</b>'),
      fakeCatalogBeer(id: 'beer-4', displayName: 'Pier Pils'),
    ],
    breweries: [
      fakeCatalogBrewery(id: 'brewery-1', displayName: 'Bock House'),
      fakeCatalogBrewery(
        id: 'brewery-2',
        displayName: 'North Pier Brewing',
        beerCount: 3,
      ),
    ],
  );
}

/// Nothing reaches past the window, and only the field scrolls sideways.
void _expectNothingSideways(WidgetTester tester, double width) {
  final cards = find.byWidgetPredicate(
    (widget) => widget is HoppdBeerCard || widget is HoppdBreweryCard,
  );
  for (final card in cards.evaluate()) {
    final rect = tester.getRect(find.byWidget(card.widget));
    expect(rect.left, greaterThanOrEqualTo(0));
    expect(rect.right, lessThanOrEqualTo(width));
  }
  final sideways = find.byWidgetPredicate(
    (widget) =>
        widget is Scrollable &&
        axisDirectionToAxis(widget.axisDirection) == Axis.horizontal,
  );
  final inField = find.descendant(
    of: find.byType(TextField),
    matching: sideways,
  );
  expect(sideways.evaluate().length, inField.evaluate().length);
}

void main() {
  setUp(() => GoRouter.optionURLReflectsImperativeAPIs = true);
  tearDown(() => GoRouter.optionURLReflectsImperativeAPIs = false);

  testWidgets('Search: before typing, loading, nothing found, failed, loaded', (
    tester,
  ) async {
    final catalog = _catalog();
    await _pumpSearch(tester, catalog: catalog);
    await tester.pumpAndSettle();
    expect(find.text('Find a beer or a brewery'), findsOneWidget);
    expect(find.text('Bock Damm'), findsNothing);

    catalog.searchGate = CompleterGate()
      ..hold(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.enterText(find.byType(TextField), 'bock');
    await tester.pump();
    expect(find.byType(HoppdLoading), findsOneWidget);
    catalog.searchGate!.release();
    await tester.pumpAndSettle();
    expect(find.text('Bock Damm'), findsOneWidget);
    expect(find.text('Bock House'), findsOneWidget);
    expect(find.text('All'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('Nothing found for "zzz"'), findsOneWidget);
    expect(find.text('Add a missing beer'), findsNothing);

    catalog.nextFailure = const NoConnection();
    await tester.enterText(find.byType(TextField), 'pils');
    await tester.pumpAndSettle();
    expect(find.text("The results couldn't be loaded"), findsOneWidget);
    expect(find.text('pils'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Pier Pils'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.text('Find a beer or a brewery'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'pils');
    await tester.pumpAndSettle();
    expect(find.text('Pier Pils'), findsOneWidget);
  });

  testWidgets(
    'R-CAT-54: All shows up to 3 breweries and then beers, and hides a kind without matches',
    (tester) async {
      final catalog = FakeCatalogRepository(
        beers: [fakeCatalogBeer(id: 'beer-1', displayName: 'Bock Damm')],
        breweries: [
          for (var i = 1; i <= 4; i++)
            fakeCatalogBrewery(id: 'brewery-$i', displayName: 'Bock $i'),
        ],
      );
      await _pumpSearch(tester, catalog: catalog);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'bock');
      await tester.pumpAndSettle();
      expect(find.byType(HoppdBreweryCard), findsNWidgets(3));
      expect(find.text('See all 4 breweries'), findsOneWidget);
      expect(find.text('Bock Damm'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'damm');
      await tester.pumpAndSettle();
      expect(find.text('Breweries'), findsNothing);
      expect(find.text('Bock Damm'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Bock 1');
      await tester.pumpAndSettle();
      expect(find.byType(HoppdBreweryCard), findsOneWidget);
      expect(find.text('Beers'), findsNothing);

      await tester.enterText(find.byType(TextField), 'bock');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Beers (1)'));
      await tester.pumpAndSettle();
      expect(find.byType(HoppdBreweryCard), findsNothing);
      expect(find.text('Bock Damm'), findsOneWidget);

      await tester.tap(find.text('Breweries (4)'));
      await tester.pumpAndSettle();
      expect(find.byType(HoppdBreweryCard), findsNWidgets(4));
      expect(find.text('Bock Damm'), findsNothing);
    },
  );

  testWidgets(
    'R-CAT-54: when the chosen kind has no matches, All shows the other one, and the choice returns with its matches',
    (tester) async {
      bool isChosen(String label) => tester
          .widget<HoppdChoice>(find.widgetWithText(HoppdChoice, label))
          .isChosen;

      await _pumpSearch(tester, catalog: _catalog());
      await tester.pumpAndSettle();
      for (final (kind, other, card) in [
        ('Breweries (1)', 'damm', 'Bock Damm'),
        ('Beers (3)', 'house', 'Bock House'),
      ]) {
        await tester.enterText(find.byType(TextField), 'bock');
        await tester.pumpAndSettle();
        await tester.tap(find.text(kind));
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField), other);
        await tester.pumpAndSettle();
        expect(find.text(card), findsOneWidget);
        expect(isChosen('All'), isTrue);

        await tester.enterText(find.byType(TextField), 'bock');
        await tester.pumpAndSettle();
        expect(isChosen(kind), isTrue);
      }
    },
  );

  testWidgets(
    'R-CAT-06: a card shows the display name, never the original name or an alias',
    (tester) async {
      await _pumpSearch(
        tester,
        catalog: FakeCatalogRepository(
          beers: [fakeCatalogBeer(id: 'beer-1', displayName: 'Shared Saison')],
          hiddenNames: const {
            'beer-1': ['Saison Commune', 'Farmhouse Alias'],
          },
        ),
      );
      await tester.pumpAndSettle();
      for (final hidden in ['Saison Commune', 'Farmhouse Alias']) {
        // Part of the name, so that the field itself doesn't show all of it.
        await tester.enterText(find.byType(TextField), hidden.substring(2));
        await tester.pumpAndSettle();
        expect(find.text('Shared Saison'), findsOneWidget);
        expect(find.textContaining(hidden), findsNothing);
      }
    },
  );

  testWidgets('a brewery without a photo shows its first letter', (
    tester,
  ) async {
    await _pumpSearch(tester, catalog: _catalog());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'bock');
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const Key('brewery-brewery-1')),
        matching: find.text('B'),
      ),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextField), 'north');
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const Key('brewery-brewery-2')),
        matching: find.text('N'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('NFR-05: a name with markup shows as plain text', (tester) async {
    await _pumpSearch(tester, catalog: _catalog());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'markup');
    await tester.pumpAndSettle();
    expect(find.text('<b>Markup Bock</b>'), findsOneWidget);
  });

  testWidgets('NFR-31: Search at 320, 600, 1,024 and 1,440 px', (tester) async {
    for (final width in [320.0, 600.0, 1024.0, 1440.0]) {
      await _pumpSearch(tester, catalog: _catalog(), size: Size(width, 900));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'bock');
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Bock Damm'), findsOneWidget);
      _expectNothingSideways(tester, width);

      await _pumpSearch(
        tester,
        catalog: _catalog(),
        size: Size(width, 900),
        locale: const Locale('pt'),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'bock');
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Tudo'), findsOneWidget);
      _expectNothingSideways(tester, width);
    }
  });

  testWidgets(
    'R-CAT-51: until someone chooses, a wide window shows a grid and a narrow one a list',
    (tester) async {
      for (final (width, isGrid) in [(390.0, false), (1440.0, true)]) {
        await _pumpSearch(tester, catalog: _catalog(), size: Size(width, 900));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'bock');
        await tester.pumpAndSettle();
        final first = tester.getTopLeft(find.byKey(const Key('beer-beer-1')));
        final second = tester.getTopLeft(find.byKey(const Key('beer-beer-2')));
        expect(first.dy == second.dy, isGrid, reason: '$width px');
      }
    },
  );

  testWidgets('R-CAT-51: resizing changes the view until someone chooses', (
    tester,
  ) async {
    await _pumpSearch(tester, catalog: _catalog());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'bock');
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Show as grid'), findsOneWidget);

    tester.view.physicalSize = const Size(1440, 900);
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Show as list'), findsOneWidget);
    expect(find.text('bock'), findsOneWidget);
    expect(find.text('Bock Damm'), findsOneWidget);
  });

  testWidgets(
    'US-CAT-01, 01.10 and 01.11: the grid has the same beers in the same order, and is still chosen when Search opens again',
    (tester) async {
      final views = FakeCatalogViewStore();
      List<Key?> shownBeers() => [
        for (final card in tester.widgetList<HoppdBeerCard>(
          find.byType(HoppdBeerCard),
        ))
          card.key,
      ];

      // Tall, because cards outside the window aren't built.
      const size = Size(390, 2000);
      await _pumpSearch(tester, catalog: _catalog(), views: views, size: size);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'bock');
      await tester.pumpAndSettle();
      final asList = shownBeers();
      expect(asList, hasLength(3));

      await tester.tap(find.bySemanticsLabel('Show as grid'));
      await tester.pumpAndSettle();
      expect(shownBeers(), asList);

      await tester.pumpWidget(const SizedBox.shrink());
      await _pumpSearch(tester, catalog: _catalog(), views: views, size: size);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'bock');
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Show as list'), findsOneWidget);
      expect(shownBeers(), asList);
    },
  );

  testWidgets(
    'NFR-27: the grid has one column when the text is twice its size',
    (tester) async {
      for (final (textScale, columns) in [(1.0, 2), (2.0, 1)]) {
        await _pumpSearch(
          tester,
          catalog: FakeCatalogRepository(
            beers: [
              fakeCatalogBeer(id: 'beer-1', displayName: 'Bock One'),
              fakeCatalogBeer(id: 'beer-2', displayName: 'Bock Two'),
            ],
          ),
          views: FakeCatalogViewStore(CatalogView.grid),
          textScale: textScale,
        );
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'bock');
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final first = tester.getRect(find.byKey(const Key('beer-beer-1')));
        expect(first.width > 390 / 2, columns == 1);
        _expectNothingSideways(tester, 390);
      }
    },
  );

  testWidgets(
    'the grid on a phone uses small cards; large text that no longer fits uses one column',
    (tester) async {
      expect(
        searchColumnCount(
          width: 390,
          view: CatalogView.grid,
          textScale: 1,
          underAll: false,
        ),
        2,
      );
      expect(
        searchColumnCount(
          width: 390,
          view: CatalogView.grid,
          textScale: 2,
          underAll: false,
        ),
        1,
      );
      expect(
        searchColumnCount(
          width: 1440,
          view: CatalogView.grid,
          textScale: 1,
          underAll: true,
        ),
        5,
      );

      await _pumpSearch(
        tester,
        catalog: _catalog(),
        views: FakeCatalogViewStore(CatalogView.grid),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'pils');
      await tester.pumpAndSettle();
      expect(
        tester.widget<HoppdBeerCard>(find.byType(HoppdBeerCard)).form,
        HoppdBeerCardForm.small,
      );
    },
  );

  testWidgets(
    'choosing a beer opens the beer from Search; choosing a brewery opens it',
    (tester) async {
      await _pumpSearch(tester, catalog: _catalog());
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'bock');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bock Damm'));
      await tester.pumpAndSettle();
      expect(find.byType(BeerScreen), findsOneWidget);
      expect(find.text('Bock Damm'), findsOneWidget);
      final beerContext = tester.element(find.byType(BeerScreen));
      expect(
        GoRouter.of(beerContext).routeInformationProvider.value.uri.path,
        '/beers/beer-1',
      );

      await _pumpSearch(tester, catalog: _catalog());
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'bock');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bock House'));
      await tester.pumpAndSettle();
      expect(find.text('Brewery brewery-1'), findsOneWidget);
      final breweryContext = tester.element(find.text('Brewery brewery-1'));
      expect(
        GoRouter.of(breweryContext).routeInformationProvider.value.uri.path,
        '/breweries/brewery-1',
      );
    },
  );

  testWidgets(
    "Filters, the sort button, ratings, scanning and Add a missing beer aren't shown",
    (tester) async {
      await _pumpSearch(tester, catalog: _catalog());
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'bock');
      await tester.pumpAndSettle();
      expect(find.text('Filters'), findsNothing);
      expect(find.text('Best match'), findsNothing);
      expect(find.text('Everyone'), findsNothing);
      expect(find.byIcon(Icons.qr_code_scanner), findsNothing);
      expect(find.text('Add a missing beer'), findsNothing);
    },
  );

  testWidgets(
    'Search cards show Everyone, and You if the User rated the beer',
    (tester) async {
      final ratings = FakeRatingRepository(
        scores: {
          'beer-1': const BeerScores(
            beerId: 'beer-1',
            overall: 4.083333333333333,
            aroma: 4.25,
            taste: 4,
            aftertaste: 4,
            ratingsCount: 3,
            ratersCount: 2,
          ),
        },
        ratings: [
          Rating(
            id: 'rating-1',
            beerId: 'beer-1',
            aroma: Score.check(4) as Score,
            taste: Score.check(4.5) as Score,
            aftertaste: Score.check(4) as Score,
            tastedOn: const Day(2026, 9, 5),
          ),
          Rating(
            id: 'rating-2',
            beerId: 'beer-1',
            aroma: Score.check(3) as Score,
            taste: Score.check(3.5) as Score,
            aftertaste: Score.check(3) as Score,
            tastedOn: const Day(2026, 10, 9),
          ),
        ],
      );
      await _pumpSearch(
        tester,
        catalog: _catalog(),
        ratings: ratings,
        accounts: FakeAccountRepository()
          ..setSession(const Session(userId: 'ana', isAdmin: false)),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'bock');
      await tester.pumpAndSettle();
      expect(find.text('Everyone'), findsOneWidget);
      expect(find.text('4.08'), findsOneWidget);
      expect(find.text('You'), findsOneWidget);
      expect(find.text('3.67'), findsOneWidget);
    },
  );
}
