import 'dart:async';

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
import 'package:test_support/test_support.dart';

const _worked = BeerScores(
  beerId: 'beer-3',
  overall: 4.083333333333333,
  aroma: 4.25,
  taste: 4,
  aftertaste: 4,
  ratingsCount: 3,
  ratersCount: 2,
);

const _workedVessels = [
  VesselScores(
    vesselId: 'bottle',
    overall: 4.333333333333333,
    aroma: 4.5,
    taste: 4.25,
    aftertaste: 4.25,
    ratingsCount: 2,
    ratersCount: 2,
  ),
  VesselScores(
    vesselId: 'can',
    overall: 3.1666666666666665,
    aroma: 3,
    taste: 3.5,
    aftertaste: 3,
    ratingsCount: 1,
    ratersCount: 1,
  ),
];

FakeCatalogRepository _catalog() {
  return FakeCatalogRepository(
    details: [
      fakeCatalogBeerDetail(id: 'beer-1', displayName: 'Pier Pils'),
      fakeCatalogBeerDetail(id: 'beer-2', displayName: 'Harbour Lager'),
      fakeCatalogBeerDetail(id: 'beer-3', displayName: 'Shared Saison'),
    ],
  );
}

FakeRatingRepository _workedRatings({List<VesselScores>? vessels}) {
  return FakeRatingRepository(
    scores: {'beer-3': _worked},
    vesselScores: {'beer-3': vessels ?? _workedVessels},
  );
}

Future<void> _pumpBeer(
  WidgetTester tester, {
  required FakeCatalogRepository catalog,
  FakeRatingRepository? ratings,
  FakeAccountRepository? accounts,
  String beerId = 'beer-3',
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
    initialLocation: '/beers/$beerId',
    routes: [
      GoRoute(path: '/', builder: (_, _) => const SizedBox()),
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
          value: FakeCatalogViewStore(),
        ),
        RepositoryProvider<AccountRepository>.value(
          value: accounts ?? FakeAccountRepository(),
        ),
        RepositoryProvider<RatingRepository>.value(
          value: ratings ?? FakeRatingRepository(),
        ),
      ],
      child: MaterialApp.router(
        key: UniqueKey(),
        theme: HoppdTheme.light(),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
}

Future<void> _showRatings(WidgetTester tester, String title) async {
  await tester.scrollUntilVisible(
    find.text(title),
    300,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'US-RAT-05, 05.1 and 05.2: the worked example shows 4.08 and the vessels',
    (tester) async {
      await _pumpBeer(tester, catalog: _catalog(), ratings: _workedRatings());
      await tester.pumpAndSettle();
      await _showRatings(tester, 'Ratings');
      expect(find.text('4.08'), findsOneWidget);
      expect(find.text('3 ratings from 2 people'), findsOneWidget);
      expect(find.text('4.25'), findsOneWidget);
      expect(find.text('4.00'), findsNWidgets(2));
      expect(find.text('Bottle'), findsWidgets);
      expect(find.text('2 ratings from 2 people'), findsOneWidget);
      expect(find.text('4.33'), findsOneWidget);
      expect(find.text('Can'), findsWidgets);
      expect(find.text('1 rating from 1 person'), findsOneWidget);
      expect(find.text('3.17'), findsOneWidget);
    },
  );

  testWidgets('US-CAT-03, 03.3: a beer without ratings says so, with no 0', (
    tester,
  ) async {
    await _pumpBeer(tester, catalog: _catalog(), beerId: 'beer-2');
    await tester.pumpAndSettle();
    await _showRatings(tester, 'Ratings');
    expect(find.text('No ratings yet'), findsOneWidget);
    expect(find.text('Be the first to rate this beer.'), findsOneWidget);
    expect(find.text('0.00'), findsNothing);
    expect(find.text('0'), findsNothing);
  });

  testWidgets(
    'no ratings yet, one rating and many, with the right singular and plural',
    (tester) async {
      await _pumpBeer(tester, catalog: _catalog(), beerId: 'beer-2');
      await tester.pumpAndSettle();
      await _showRatings(tester, 'Ratings');
      expect(find.text('No ratings yet'), findsOneWidget);

      await _pumpBeer(
        tester,
        catalog: _catalog(),
        beerId: 'beer-1',
        ratings: FakeRatingRepository(
          scores: {
            'beer-1': const BeerScores(
              beerId: 'beer-1',
              overall: 4,
              aroma: 4,
              taste: 4,
              aftertaste: 4,
              ratingsCount: 1,
              ratersCount: 1,
            ),
          },
        ),
      );
      await tester.pumpAndSettle();
      await _showRatings(tester, 'Ratings');
      expect(find.text('1 rating from 1 person'), findsOneWidget);

      await _pumpBeer(tester, catalog: _catalog(), ratings: _workedRatings());
      await tester.pumpAndSettle();
      await _showRatings(tester, 'Ratings');
      expect(find.text('3 ratings from 2 people'), findsOneWidget);

      await _pumpBeer(
        tester,
        catalog: _catalog(),
        beerId: 'beer-2',
        locale: const Locale('pt'),
      );
      await tester.pumpAndSettle();
      await _showRatings(tester, 'Classificações');
      expect(find.text('Ainda sem classificações'), findsOneWidget);

      await _pumpBeer(
        tester,
        catalog: _catalog(),
        beerId: 'beer-1',
        locale: const Locale('pt'),
        ratings: FakeRatingRepository(
          scores: {
            'beer-1': const BeerScores(
              beerId: 'beer-1',
              overall: 4,
              aroma: 4,
              taste: 4,
              aftertaste: 4,
              ratingsCount: 1,
              ratersCount: 1,
            ),
          },
        ),
      );
      await tester.pumpAndSettle();
      await _showRatings(tester, 'Classificações');
      expect(find.text('1 classificação de 1 pessoa'), findsOneWidget);
    },
  );

  testWidgets('vessel averages open, hide and show again; Not specified last', (
    tester,
  ) async {
    await _pumpBeer(
      tester,
      catalog: _catalog(),
      ratings: _workedRatings(
        vessels: [
          ..._workedVessels,
          const VesselScores(
            overall: 4,
            aroma: 4,
            taste: 4,
            aftertaste: 4,
            ratingsCount: 1,
            ratersCount: 1,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Hide averages by vessel'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Hide averages by vessel'), findsOneWidget);
    expect(find.text('Bottle'), findsWidgets);
    expect(find.text('Not specified'), findsOneWidget);
    final bottle = tester.getTopLeft(find.text('Bottle').last);
    final unspecified = tester.getTopLeft(find.text('Not specified'));
    expect(unspecified.dy, greaterThan(bottle.dy));

    await tester.tap(find.text('Hide averages by vessel'));
    await tester.pumpAndSettle();
    expect(find.text('Show averages by vessel'), findsOneWidget);
    expect(find.text('4.33'), findsNothing);
    expect(find.text('Not specified'), findsNothing);

    await tester.ensureVisible(find.text('Show averages by vessel'));
    await tester.tap(find.text('Show averages by vessel'));
    await tester.pumpAndSettle();
    expect(find.text('Hide averages by vessel'), findsOneWidget);
    expect(find.text('4.33'), findsOneWidget);
    expect(find.text('Not specified'), findsOneWidget);
  });

  testWidgets(
    'US-RAT-05, 05.9: a visitor sees everyone\'s ratings and no choice of whose',
    (tester) async {
      await _pumpBeer(tester, catalog: _catalog(), ratings: _workedRatings());
      await tester.pumpAndSettle();
      await _showRatings(tester, 'Ratings');
      expect(find.text('4.08'), findsOneWidget);
      expect(find.text('Everyone'), findsNothing);
      expect(find.text('Friends'), findsNothing);
      expect(find.text('You'), findsNothing);
    },
  );

  testWidgets(
    'US-RAT-05, 05.3: a private profile\'s scores count, and no name is shown',
    (tester) async {
      await _pumpBeer(tester, catalog: _catalog(), ratings: _workedRatings());
      await tester.pumpAndSettle();
      await _showRatings(tester, 'Ratings');
      expect(find.text('4.08'), findsOneWidget);
      expect(find.text('3 ratings from 2 people'), findsOneWidget);
      expect(find.text('Ana_Local'), findsNothing);
      expect(find.text('rui.local'), findsNothing);
      expect(find.text('4.17'), findsNothing);
      expect(find.text('4.50'), findsNothing);
    },
  );

  testWidgets(
    'failed averages leave the beer\'s details, and trying again loads them',
    (tester) async {
      final ratings = _workedRatings()
        ..nextScoresFailure = const NoConnection();
      await _pumpBeer(tester, catalog: _catalog(), ratings: ratings);
      await tester.pumpAndSettle();
      expect(find.text('Shared Saison'), findsOneWidget);
      await _showRatings(tester, 'Ratings');
      expect(find.text("The ratings couldn't be loaded"), findsOneWidget);
      expect(find.text('4.08'), findsNothing);

      await tester.scrollUntilVisible(
        find.text('Try again'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      await _showRatings(tester, 'Ratings');
      expect(find.text('4.08'), findsOneWidget);
    },
  );

  testWidgets('loading shapes go when the averages arrive', (tester) async {
    final hold = Completer<void>();
    final ratings = _workedRatings()
      ..scoresGate = (CompleterGate()..hold(() => hold.future));
    await _pumpBeer(tester, catalog: _catalog(), ratings: ratings);
    await tester.pump();
    await tester.pump();
    expect(find.text('Shared Saison'), findsOneWidget);
    expect(find.byType(HoppdLoading), findsOneWidget);
    expect(find.text('4.08'), findsNothing);

    hold.complete();
    ratings.scoresGate!.release();
    await tester.pumpAndSettle();
    await _showRatings(tester, 'Ratings');
    expect(find.byType(HoppdLoading), findsNothing);
    expect(find.text('4.08'), findsOneWidget);
  });

  testWidgets('R-CAT-05, NFR-28: Portuguese numbers and vessel names', (
    tester,
  ) async {
    await _pumpBeer(
      tester,
      catalog: _catalog(),
      ratings: _workedRatings(),
      locale: const Locale('pt'),
    );
    await tester.pumpAndSettle();
    await _showRatings(tester, 'Classificações');
    expect(find.text('4,08'), findsOneWidget);
    expect(find.text('4,25'), findsOneWidget);
    expect(find.text('4,00'), findsNWidgets(2));
    expect(find.text('4,33'), findsOneWidget);
    expect(find.text('3,17'), findsOneWidget);
    expect(find.text('Garrafa'), findsWidgets);
    expect(find.text('Lata'), findsWidgets);
    expect(find.text('3 classificações de 2 pessoas'), findsOneWidget);
  });

  for (final width in [320.0, 600.0, 1024.0, 1440.0]) {
    for (final locale in [const Locale('en'), const Locale('pt')]) {
      testWidgets(
        'the beer works at ${width.toInt()} px in ${locale.languageCode}',
        (tester) async {
          await _pumpBeer(
            tester,
            catalog: _catalog(),
            ratings: _workedRatings(),
            size: Size(width, 900),
            locale: locale,
          );
          await tester.pumpAndSettle();
          expect(find.text('Shared Saison'), findsOneWidget);
          await _showRatings(
            tester,
            locale.languageCode == 'pt' ? 'Classificações' : 'Ratings',
          );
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
