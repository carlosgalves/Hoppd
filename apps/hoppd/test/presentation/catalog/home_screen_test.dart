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
import 'package:hoppd/presentation/catalog/home_screen.dart';
import 'package:test_support/test_support.dart';

Future<void> _pumpHome(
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
    routes: [
      GoRoute(path: '/', builder: (_, _) => const HomeScreen()),
      GoRoute(
        path: '/beers/:beerId',
        builder: (context, state) =>
            BeerScreen(beerId: state.pathParameters['beerId']!),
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
      ),
    ),
  );
}

void main() {
  final beers = [
    fakeCatalogBeer(
      id: 'beer-1',
      displayName: 'Pier Pils',
      styleNameEnglish: 'Pilsner',
    ),
    fakeCatalogBeer(
      id: 'beer-2',
      displayName: 'Harbour Lager',
      styleNameEnglish: null,
      styleNamePortuguese: null,
    ),
    fakeCatalogBeer(id: 'beer-3', displayName: '<b>Markup</b>'),
  ];

  testWidgets('Home: loading, then loaded as a list', (tester) async {
    final catalog = FakeCatalogRepository(beers: beers);
    await _pumpHome(tester, catalog: catalog);
    expect(find.byType(HoppdLoading), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('All beers'), findsOneWidget);
    expect(find.text('Pier Pils'), findsOneWidget);
    expect(find.byType(HoppdBeerCard), findsWidgets);
    expect(
      tester.widget<HoppdBeerCard>(find.byType(HoppdBeerCard).first).form,
      HoppdBeerCardForm.low,
    );
  });

  testWidgets('Home: empty', (tester) async {
    await _pumpHome(tester, catalog: FakeCatalogRepository());
    await tester.pumpAndSettle();
    expect(find.text('No beers yet'), findsOneWidget);
    expect(find.byType(HoppdEmptyGlass), findsOneWidget);
  });

  testWidgets('Home: failed, then trying again', (tester) async {
    final catalog = FakeCatalogRepository(beers: beers)
      ..nextFailure = const NoConnection();
    await _pumpHome(tester, catalog: catalog);
    await tester.pumpAndSettle();
    expect(find.text("The beers couldn't be loaded"), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Pier Pils'), findsOneWidget);
  });

  testWidgets('Home: loaded as a grid', (tester) async {
    await _pumpHome(
      tester,
      catalog: FakeCatalogRepository(beers: beers),
      views: FakeCatalogViewStore(CatalogView.grid),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<HoppdBeerCard>(find.byType(HoppdBeerCard).first).form,
      HoppdBeerCardForm.small,
    );
  });

  testWidgets('R-CAT-06: a card shows the display name, never an alias', (
    tester,
  ) async {
    await _pumpHome(tester, catalog: FakeCatalogRepository(beers: beers));
    await tester.pumpAndSettle();
    expect(find.text('Pier Pils'), findsOneWidget);
    expect(find.text('Saison Commune'), findsNothing);
  });

  testWidgets('a beer without a photo shows the bottle', (tester) async {
    await _pumpHome(tester, catalog: FakeCatalogRepository(beers: beers));
    await tester.pumpAndSettle();
    expect(find.byType(HoppdPhoto), findsWidgets);
  });

  testWidgets('NFR-05: a name with markup shows as plain text', (tester) async {
    await _pumpHome(tester, catalog: FakeCatalogRepository(beers: beers));
    await tester.pumpAndSettle();
    expect(find.text('<b>Markup</b>'), findsOneWidget);
  });

  testWidgets('Home at 320, 600, 1,024 and 1,440 px', (tester) async {
    for (final width in [320.0, 600.0, 1024.0, 1440.0]) {
      await _pumpHome(
        tester,
        catalog: FakeCatalogRepository(beers: beers),
        size: Size(width, 900),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Pier Pils'), findsOneWidget);

      await _pumpHome(
        tester,
        catalog: FakeCatalogRepository(beers: beers),
        size: Size(width, 900),
        locale: const Locale('pt'),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Todas as cervejas'), findsOneWidget);
    }
  });

  testWidgets(
    'the grid on a phone uses small cards; large text that no longer fits uses one column',
    (tester) async {
      expect(
        homeColumnCount(width: 390, view: CatalogView.grid, textScale: 1),
        2,
      );
      expect(
        homeColumnCount(width: 390, view: CatalogView.grid, textScale: 2),
        1,
      );
      expect(
        homeCardForm(width: 390, view: CatalogView.grid),
        HoppdBeerCardForm.small,
      );
    },
  );

  testWidgets('choosing a beer opens /beers/<id>', (tester) async {
    await _pumpHome(tester, catalog: FakeCatalogRepository(beers: beers));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pier Pils'));
    await tester.pumpAndSettle();
    expect(find.text('Pier Pils'), findsWidgets);
    expect(find.text('North Pier Brewing'), findsWidgets);
  });

  testWidgets('R-CAT-05: Portuguese names show when they exist', (
    tester,
  ) async {
    await _pumpHome(
      tester,
      catalog: FakeCatalogRepository(beers: beers),
      locale: const Locale('pt'),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Lager clara'), findsWidgets);
  });

  testWidgets('R-CAT-43: a beer without a style shows its family', (
    tester,
  ) async {
    await _pumpHome(tester, catalog: FakeCatalogRepository(beers: beers));
    await tester.pumpAndSettle();
    expect(find.textContaining('Pale Lager'), findsOneWidget);
  });

  testWidgets('Home: loading more', (tester) async {
    final many = [
      for (var i = 1; i <= 4; i++)
        fakeCatalogBeer(id: 'beer-$i', displayName: 'Beer $i'),
    ];
    await _pumpHome(
      tester,
      catalog: FakeCatalogRepository(beers: many, pageSize: 2),
    );
    await tester.pumpAndSettle();
    expect(find.text('Beer 1'), findsOneWidget);
    expect(find.text('Beer 3'), findsNothing);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -800));
    await tester.pumpAndSettle();
    expect(find.text('Beer 3'), findsOneWidget);
  });

  testWidgets(
    'cards show Everyone, You if the User rated the beer, and nothing if nobody rated it',
    (tester) async {
      final catalog = FakeCatalogRepository(
        beers: [
          fakeCatalogBeer(id: 'beer-3', displayName: 'Shared Saison'),
          fakeCatalogBeer(id: 'beer-2', displayName: 'Harbour Lager'),
        ],
      );
      final score = Score.check(4) as Score;
      final ratings = FakeRatingRepository(
        scores: {
          'beer-3': const BeerScores(
            beerId: 'beer-3',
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
            beerId: 'beer-3',
            aroma: Score.check(4) as Score,
            taste: Score.check(4.5) as Score,
            aftertaste: score,
            tastedOn: const Day(2026, 9, 5),
          ),
          Rating(
            id: 'rating-2',
            beerId: 'beer-3',
            aroma: Score.check(3) as Score,
            taste: Score.check(3.5) as Score,
            aftertaste: Score.check(3) as Score,
            tastedOn: const Day(2026, 10, 9),
          ),
        ],
      );
      final accounts = FakeAccountRepository()
        ..setSession(const Session(userId: 'ana', isAdmin: false));

      await _pumpHome(
        tester,
        catalog: catalog,
        ratings: ratings,
        accounts: accounts,
      );
      await tester.pumpAndSettle();
      expect(find.text('Everyone'), findsOneWidget);
      expect(find.text('4.08'), findsOneWidget);
      expect(find.text('You'), findsOneWidget);
      expect(find.text('3.67'), findsOneWidget);
      expect(find.text('Harbour Lager'), findsOneWidget);

      await _pumpHome(tester, catalog: catalog, ratings: ratings);
      await tester.pumpAndSettle();
      expect(find.text('Everyone'), findsOneWidget);
      expect(find.text('4.08'), findsOneWidget);
      expect(find.text('You'), findsNothing);
      expect(find.text('3.67'), findsNothing);
    },
  );

  for (final width in [320.0, 600.0, 1024.0, 1440.0]) {
    for (final locale in [const Locale('en'), const Locale('pt')]) {
      testWidgets(
        'cards with ratings work at ${width.toInt()} px in ${locale.languageCode}',
        (tester) async {
          await _pumpHome(
            tester,
            catalog: FakeCatalogRepository(
              beers: [
                fakeCatalogBeer(id: 'beer-3', displayName: 'Shared Saison'),
              ],
            ),
            ratings: FakeRatingRepository(
              scores: {
                'beer-3': const BeerScores(
                  beerId: 'beer-3',
                  overall: 4.083333333333333,
                  aroma: 4.25,
                  taste: 4,
                  aftertaste: 4,
                  ratingsCount: 3,
                  ratersCount: 2,
                ),
              },
            ),
            size: Size(width, 900),
            locale: locale,
          );
          await tester.pumpAndSettle();
          expect(
            find.text(locale.languageCode == 'pt' ? '4,08' : '4.08'),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
