import 'package:design_system/design_system.dart';
import 'package:domain/accounts.dart';
import 'package:domain/catalog.dart';
import 'package:domain/core.dart';
import 'package:domain/ratings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hoppd/app/app.dart';
import 'package:hoppd/app/config.dart';
import 'package:hoppd/app/router.dart';
import 'package:hoppd/l10n/generated/app_localizations.dart';
import 'package:hoppd/presentation/catalog/beer_screen.dart';
import 'package:hoppd/presentation/catalog/catalog_home_layout.dart';
import 'package:test_support/test_support.dart';

final CatalogBeerDetail _pier = fakeCatalogBeerDetail(
  id: 'beer-1',
  displayName: 'Pier Pils',
  propertyTags: const [
    CatalogNamedDetail(
      nameEnglish: 'Unfiltered',
      namePortuguese: 'Não filtrada',
    ),
  ],
);

final CatalogBeerDetail _shared = fakeCatalogBeerDetail(
  id: 'beer-3',
  displayName: 'Shared Saison',
  originalName: 'Saison Commune',
  breweryName: 'Hill Farmhouse',
  collaborators: const [
    CatalogBreweryName(id: 'brewery-1', displayName: 'North Pier Brewing'),
  ],
  familyNameEnglish: 'Belgian Ale',
  familyNamePortuguese: 'Ale belga',
  styleNameEnglish: 'Saison',
  styleNamePortuguese: 'Saison',
  countryCode: 'BE',
  countryNameEnglish: 'Belgium',
  countryNamePortuguese: 'Bélgica',
  abv: 6.1,
  ibu: 24,
  descriptionEnglish: 'Brewed together by two farmhouses.',
  descriptionPortuguese: null,
);

final CatalogBeerDetail _harbour = fakeCatalogBeerDetail(
  id: 'beer-2',
  displayName: 'Harbour Lager',
  styleNameEnglish: null,
  styleNamePortuguese: null,
  ibu: null,
  vessels: const [],
  descriptionEnglish: null,
  descriptionPortuguese: null,
);

final CatalogBeerDetail _clear = fakeCatalogBeerDetail(
  id: 'beer-4',
  displayName: '<b>Clear Morning</b>',
  abv: 0,
  ibu: 0,
  descriptionEnglish: null,
  descriptionPortuguese: '<i>Uma helles sem álcool, leve e maltada.</i>',
);

FakeCatalogRepository _catalog() {
  return FakeCatalogRepository(
    beers: [
      fakeCatalogBeer(id: 'beer-1', displayName: 'Pier Pils'),
      fakeCatalogBeer(id: 'beer-2', displayName: 'Harbour Lager'),
    ],
    details: [_pier, _harbour, _shared, _clear],
  );
}

Future<void> _pumpBeer(
  WidgetTester tester, {
  required FakeCatalogRepository catalog,
  String beerId = 'beer-1',
  Size size = const Size(390, 844),
  Locale locale = const Locale('en'),
  bool showClose = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.localeTestValue = locale;
  tester.platformDispatcher.localesTestValue = [locale];
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearLocaleTestValue);
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);

  final router = GoRouter(
    initialLocation: '/beers/$beerId',
    routes: [
      GoRoute(path: '/', builder: (_, _) => const SizedBox()),
      GoRoute(path: '/search', builder: (_, _) => const Text('Search')),
      GoRoute(
        path: '/beers/:beerId',
        builder: (context, state) => BeerScreen(
          beerId: state.pathParameters['beerId']!,
          showClose: showClose,
        ),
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
          value: FakeAccountRepository(),
        ),
        RepositoryProvider<RatingRepository>.value(
          value: FakeRatingRepository(),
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

const _ready = ConfigReady(
  Config(
    appEnvironment: 'local',
    supabaseUrl: 'http://127.0.0.1:54321',
    supabasePublishableKey: 'publishable',
  ),
);

Future<void> _pumpApp(
  WidgetTester tester, {
  required FakeCatalogRepository catalog,
  Size size = const Size(390, 844),
  String location = '/',
  Locale locale = const Locale('en'),
  FakeAccountRepository? accounts,
  FakeRatingRepository? ratings,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.localeTestValue = locale;
  tester.platformDispatcher.localesTestValue = [locale];
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearLocaleTestValue);
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);

  final router = createRouter();
  await tester.pumpWidget(
    HoppdApp(
      key: UniqueKey(),
      settings: _ready,
      router: router,
      catalog: catalog,
      catalogViews: FakeCatalogViewStore(),
      accounts: accounts ?? FakeAccountRepository(),
      ratings: ratings ?? FakeRatingRepository(),
    ),
  );
  await tester.pumpAndSettle();
  if (location != '/') {
    router.go(location);
    await tester.pumpAndSettle();
  }
}

void main() {
  testWidgets('Beer: loading, then loaded', (tester) async {
    await _pumpBeer(tester, catalog: _catalog());
    expect(find.byType(HoppdLoading), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byType(HoppdLoading), findsNothing);
    expect(find.text('Pier Pils'), findsOneWidget);
  });

  testWidgets(
    'R-CAT-06: the original name shows only here, and aliases never',
    (tester) async {
      // The page model has no aliases. The DTO and integration tests prove
      // that Farmhouse Twin is dropped before the page can show it.
      await _pumpBeer(tester, catalog: _catalog(), beerId: 'beer-3');
      await tester.pumpAndSettle();
      expect(find.text('Shared Saison'), findsOneWidget);
      expect(find.text('Saison Commune'), findsOneWidget);
      expect(find.text('Farmhouse Twin'), findsNothing);
    },
  );

  testWidgets('R-CAT-07: beer and brewery names stay as stored in Portuguese', (
    tester,
  ) async {
    await _pumpBeer(
      tester,
      catalog: _catalog(),
      beerId: 'beer-3',
      locale: const Locale('pt'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Shared Saison'), findsOneWidget);
    expect(find.text('Saison Commune'), findsOneWidget);
    expect(find.textContaining('Hill Farmhouse'), findsOneWidget);
    expect(find.textContaining('North Pier Brewing'), findsOneWidget);
  });

  testWidgets('R-CAT-43: the page shows only the main family', (tester) async {
    await _pumpBeer(tester, catalog: _catalog());
    await tester.pumpAndSettle();
    expect(find.text('Pale Lager / Pilsner'), findsOneWidget);
  });

  testWidgets(
    'missing details are left out; ABV of 0 shows; IBU of 0 shows; a missing IBU is left out',
    (tester) async {
      await _pumpBeer(tester, catalog: _catalog(), beerId: 'beer-2');
      await tester.pumpAndSettle();
      expect(find.text('Harbour Lager'), findsOneWidget);
      expect(find.text('Pale Lager'), findsOneWidget);
      expect(find.text('IBU'), findsNothing);
      expect(find.text('Vessels'), findsNothing);
      expect(find.text('Tags'), findsNothing);

      await _pumpBeer(tester, catalog: _catalog(), beerId: 'beer-4');
      await tester.pumpAndSettle();
      expect(find.text('0%'), findsOneWidget);
      expect(find.text('0'), findsOneWidget);
    },
  );

  testWidgets('a beer without a photo shows the bottle', (tester) async {
    await _pumpBeer(tester, catalog: _catalog());
    await tester.pumpAndSettle();
    expect(find.byType(HoppdPhoto), findsOneWidget);
    expect(
      find.byWidgetPredicate((widget) {
        return widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName.contains('placeholder_beer');
      }),
      findsOneWidget,
    );
    expect(tester.widget<HoppdPhoto>(find.byType(HoppdPhoto)).image, isNull);
  });

  testWidgets('US-CAT-03, 03.1: the main brewery and each collaborator show', (
    tester,
  ) async {
    await _pumpBeer(tester, catalog: _catalog(), beerId: 'beer-3');
    await tester.pumpAndSettle();
    expect(find.text('Hill Farmhouse with North Pier Brewing'), findsOneWidget);
  });

  testWidgets(
    'US-CAT-03, 03.2 and R-CAT-08: a Portuguese-only description shows in English',
    (tester) async {
      await _pumpBeer(tester, catalog: _catalog(), beerId: 'beer-4');
      await tester.pumpAndSettle();
      expect(
        find.text('<i>Uma helles sem álcool, leve e maltada.</i>'),
        findsOneWidget,
      );
    },
  );

  testWidgets('Beer: failed, then trying again', (tester) async {
    final catalog = _catalog()..nextDetailFailure = const NoConnection();
    await _pumpBeer(tester, catalog: catalog);
    await tester.pumpAndSettle();
    expect(find.text("The beer couldn't be loaded"), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Pier Pils'), findsOneWidget);
  });

  testWidgets('Beer: not available', (tester) async {
    await _pumpBeer(tester, catalog: _catalog(), beerId: 'missing');
    await tester.pumpAndSettle();
    expect(find.text("This beer isn't available"), findsOneWidget);
  });

  testWidgets('Search beers on the not-available page opens Search', (
    tester,
  ) async {
    await _pumpBeer(tester, catalog: _catalog(), beerId: 'missing');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Search beers'));
    await tester.pumpAndSettle();
    expect(find.text('Search'), findsOneWidget);
  });

  testWidgets("Favorite, Wishlist, Shelf, the menu and ratings aren't shown", (
    tester,
  ) async {
    await _pumpBeer(tester, catalog: _catalog());
    await tester.pumpAndSettle();
    expect(find.text('Favorite'), findsNothing);
    expect(find.text('Wishlist'), findsNothing);
    expect(find.text('Shelf'), findsNothing);
    expect(find.text('No ratings yet'), findsNothing);
    expect(find.byIcon(Icons.more_vert), findsNothing);
  });

  testWidgets('NFR-05: text with markup shows as plain text', (tester) async {
    await _pumpBeer(tester, catalog: _catalog(), beerId: 'beer-4');
    await tester.pumpAndSettle();
    expect(find.text('<b>Clear Morning</b>'), findsOneWidget);
    expect(
      find.text('<i>Uma helles sem álcool, leve e maltada.</i>'),
      findsOneWidget,
    );
  });

  testWidgets('the page at 320, 600, 1,024 and 1,440 px (NFR-31)', (
    tester,
  ) async {
    for (final locale in [const Locale('en'), const Locale('pt')]) {
      for (final width in [320.0, 600.0, 1024.0, 1440.0]) {
        await _pumpApp(
          tester,
          catalog: _catalog(),
          size: Size(width, 900),
          location: '/beers/beer-1',
          locale: locale,
        );
        expect(tester.takeException(), isNull);
        expect(find.text('Pier Pils'), findsWidgets);
        if (width >= 1024) {
          expect(
            find.text(
              locale.languageCode == 'pt' ? 'Todas as cervejas' : 'All beers',
            ),
            findsOneWidget,
          );
        }
      }
    }

    await _pumpApp(
      tester,
      catalog: _catalog(),
      size: const Size(320, 900),
      location: '/beers/beer-1',
    );
    final country = tester.renderObject<RenderBox>(find.text('Portugal'));
    expect(country.size.height, lessThan(28));

    await _pumpApp(
      tester,
      catalog: _catalog(),
      size: const Size(1440, 900),
      location: '/beers/beer-1',
    );
    await tester.drag(
      find.descendant(
        of: find.byType(BeerScreen),
        matching: find.byType(Scrollable),
      ),
      const Offset(0, -400),
    );
    await tester.pumpAndSettle();
    final description = tester.renderObject<RenderBox>(
      find.text('A dry pilsner with a firm bitterness.'),
    );
    expect(description.size.width, lessThanOrEqualTo(640));
  });

  testWidgets(
    'on compact and medium, back returns; in a wide window, the beer sits beside the list and the cross closes it',
    (tester) async {
      final catalog = _catalog();
      await _pumpApp(tester, catalog: catalog);
      await tester.tap(find.text('Pier Pils'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Back'), findsOneWidget);
      expect(find.text('All beers'), findsNothing);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text('All beers'), findsOneWidget);

      await _pumpApp(tester, catalog: catalog, size: const Size(600, 900));
      await tester.tap(find.text('Pier Pils'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Back'), findsOneWidget);
      expect(find.text('All beers'), findsNothing);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text('All beers'), findsOneWidget);

      await _pumpApp(tester, catalog: catalog, size: const Size(1024, 900));
      await tester.tap(find.text('Pier Pils'));
      await tester.pumpAndSettle();
      expect(find.text('All beers'), findsOneWidget);
      expect(find.text('Pier Pils'), findsWidgets);
      expect(find.bySemanticsLabel('Close'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Close'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Close'), findsNothing);
      expect(find.text('All beers'), findsOneWidget);
    },
  );

  testWidgets(
    'opened from Search in a wide window, the beer sits beside the results; another result takes its place, and the cross returns to the results',
    (tester) async {
      await _pumpApp(tester, catalog: _catalog(), size: const Size(1024, 900));
      await tester.tap(find.text('Search').last);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Pier');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pier Pils'));
      await tester.pumpAndSettle();
      expect(find.text('All beers'), findsNothing);
      expect(find.text('Pier'), findsOneWidget);
      expect(find.byKey(const Key('beer-beer-1')), findsOneWidget);
      expect(
        tester.widget<BeerScreen>(find.byType(BeerScreen)).beerId,
        'beer-1',
      );

      await tester.enterText(find.byType(TextField), 'Harbour');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('beer-beer-2')));
      await tester.pumpAndSettle();
      expect(
        tester.widget<BeerScreen>(find.byType(BeerScreen)).beerId,
        'beer-2',
      );

      await tester.tap(find.bySemanticsLabel('Close'));
      await tester.pumpAndSettle();
      expect(find.byType(BeerScreen), findsNothing);
      expect(find.text('All beers'), findsNothing);
      expect(find.text('Harbour'), findsOneWidget);
      expect(find.byKey(const Key('beer-beer-2')), findsOneWidget);
    },
  );

  testWidgets(
    "a direct /beers/<id> in a wide window sits beside Home's list; resizing keeps the beer open",
    (tester) async {
      final catalog = _catalog();
      await _pumpApp(
        tester,
        catalog: catalog,
        size: const Size(1024, 900),
        location: '/beers/beer-1',
      );
      expect(find.text('All beers'), findsOneWidget);
      expect(find.text('North Pier Brewing'), findsWidgets);

      tester.view.physicalSize = const Size(390, 844);
      await tester.pumpAndSettle();
      expect(find.text('Pier Pils'), findsWidgets);
      expect(find.text('North Pier Brewing'), findsWidgets);
      expect(find.byType(CatalogHomeLayout), findsOneWidget);
    },
  );

  testWidgets('R-CAT-05: Portuguese names show when they exist', (
    tester,
  ) async {
    await _pumpBeer(tester, catalog: _catalog(), locale: const Locale('pt'));
    await tester.pumpAndSettle();
    expect(find.text('Lager clara / Pilsner'), findsOneWidget);
    expect(find.text('5,2%'), findsOneWidget);
    expect(find.text('Garrafa'), findsOneWidget);
    expect(find.text('Não filtrada'), findsOneWidget);
  });

  group('rating', () {
    FakeAccountRepository user() {
      return FakeAccountRepository()
        ..setSession(const Session(userId: 'user-1', isAdmin: false));
    }

    Future<void> giveScores(WidgetTester tester) async {
      for (var i = 0; i < 3; i++) {
        final stars = find.byKey(const Key('hoppd-score-picker-stars')).at(i);
        await tester.ensureVisible(stars);
        await tester.tapAt(tester.getTopLeft(stars) + const Offset(180, 24));
        await tester.pump();
      }
    }

    testWidgets(
      'US-RAT-02, 02.1: Rate this beer saves one, and Rate again opens a new empty form',
      (tester) async {
        final ratings = FakeRatingRepository();
        await _pumpApp(
          tester,
          catalog: _catalog(),
          location: '/beers/beer-1',
          accounts: user(),
          ratings: ratings,
        );
        await tester.tap(find.text('Rate this beer'));
        await tester.pumpAndSettle();
        expect(find.text('Rate a beer'), findsOneWidget);
        await giveScores(tester);
        await tester.tap(find.text('Save rating'));
        await tester.pumpAndSettle();

        expect(find.text('Rate a beer'), findsNothing);
        expect(find.text('Rate this beer'), findsNothing);
        final first = ratings.ratings.single;

        await tester.tap(find.text('Rate again'));
        await tester.pumpAndSettle();
        expect(find.text('No score'), findsNWidgets(3));
        await giveScores(tester);
        await tester.tap(find.text('Save rating'));
        await tester.pumpAndSettle();
        expect(ratings.ratings, hasLength(2));
        expect(ratings.ratings.first, first);
        expect(ratings.ratings.last.id, isNot(first.id));
      },
    );

    for (final signUp in [false, true]) {
      testWidgets(
        'R-ACC-30, R-ACC-19: a visitor who rates is asked to sign ${signUp ? 'up' : 'in'}, and returns to rating that beer',
        (tester) async {
          final accounts = FakeAccountRepository(
            passwords: {'ana@example.com': 'password'},
          );
          await _pumpApp(
            tester,
            catalog: _catalog(),
            size: const Size(800, 1600),
            location: '/beers/beer-1',
            accounts: accounts,
          );
          await tester.tap(find.text('Rate this beer'));
          await tester.pumpAndSettle();
          expect(find.text('Rate a beer'), findsNothing);
          expect(find.text('New to Hoppd? Create an account'), findsOneWidget);

          final fields = find.byType(TextField);
          if (signUp) {
            await tester.tap(find.text('New to Hoppd? Create an account'));
            await tester.pumpAndSettle();
            await tester.enterText(fields.at(0), 'rui@example.com');
            await tester.enterText(fields.at(1), 'password');
            await tester.enterText(fields.at(2), 'rui_porto');
            await tester.tap(find.text('I am 18 or older'));
            await tester.pump();
            await tester.tap(find.text('Create account'));
          } else {
            await tester.enterText(fields.at(0), 'ana@example.com');
            await tester.enterText(fields.at(1), 'password');
            await tester.pump();
            await tester.tap(find.byType(HoppdMainButton));
          }
          await tester.pumpAndSettle();

          expect(accounts.currentSession, isNotNull);
          expect(find.text('Rate a beer'), findsOneWidget);
          await tester.tap(find.bySemanticsLabel('Close'));
          await tester.pumpAndSettle();
          expect(find.text('Rate this beer'), findsOneWidget);
          expect(
            tester.widget<BeerScreen>(find.byType(BeerScreen)).beerId,
            'beer-1',
          );
        },
      );
    }

    testWidgets('R-ACC-19: signing in over the form keeps what was entered', (
      tester,
    ) async {
      final accounts = user()..passwords['ana@example.com'] = 'password';
      final ratings = FakeRatingRepository()..nextFailure = const SignedOut();
      await _pumpApp(
        tester,
        catalog: _catalog(),
        location: '/beers/beer-1',
        accounts: accounts,
        ratings: ratings,
      );
      await tester.tap(find.text('Rate this beer'));
      await tester.pumpAndSettle();
      await giveScores(tester);
      await tester.tap(find.text('Save rating'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(0), 'ana@example.com');
      await tester.enterText(find.byType(TextField).at(1), 'password');
      await tester.pump();
      await tester.tap(find.byType(HoppdMainButton));
      await tester.pumpAndSettle();

      expect(find.text('No score'), findsNothing);
      await tester.tap(find.text('Save rating'));
      await tester.pumpAndSettle();
      expect(ratings.ratings, hasLength(1));
      expect(find.text('Rate again'), findsOneWidget);
    });

    testWidgets(
      'UC-RAT-01, 6c: after the form says the beer is gone, so does its page',
      (tester) async {
        final catalog = _catalog();
        final ratings = FakeRatingRepository()..nextFailure = const NotFound();
        await _pumpApp(
          tester,
          catalog: catalog,
          location: '/beers/beer-1',
          accounts: user(),
          ratings: ratings,
        );
        await tester.tap(find.text('Rate this beer'));
        await tester.pumpAndSettle();
        await giveScores(tester);
        catalog.nextDetailFailure = const NotFound();
        await tester.tap(find.text('Save rating'));
        await tester.pumpAndSettle();
        expect(find.text("This beer isn't available"), findsOneWidget);
        expect(
          find.textContaining("Your rating wasn't saved."),
          findsOneWidget,
        );
        await tester.tap(find.text('Close'));
        await tester.pumpAndSettle();
        expect(find.text('Search beers'), findsOneWidget);
        expect(ratings.ratings, isEmpty);
      },
    );

    testWidgets(
      'a wider window keeps what was entered, and the page still hears that it was saved',
      (tester) async {
        await _pumpApp(
          tester,
          catalog: _catalog(),
          location: '/beers/beer-1',
          accounts: user(),
        );
        await tester.tap(find.text('Rate this beer'));
        await tester.pumpAndSettle();
        await giveScores(tester);
        tester.view.physicalSize = const Size(1440, 900);
        await tester.pumpAndSettle();
        expect(find.text('No score'), findsNothing);
        await tester.tap(find.text('Save rating'));
        await tester.pumpAndSettle();
        expect(find.text('Rate again'), findsOneWidget);
      },
    );

    testWidgets('Find a beer, rate it and see the average change', (
      tester,
    ) async {
      final ratings = FakeRatingRepository();
      await _pumpApp(
        tester,
        catalog: _catalog(),
        accounts: user(),
        ratings: ratings,
      );
      expect(find.text('Harbour Lager'), findsOneWidget);
      expect(find.text('Everyone'), findsNothing);

      await tester.tap(find.text('Harbour Lager'));
      await tester.pumpAndSettle();
      expect(find.text('No ratings yet'), findsOneWidget);

      await tester.tap(find.text('Rate this beer'));
      await tester.pumpAndSettle();
      await giveScores(tester);
      await tester.tap(find.text('Save rating'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Ratings'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('No ratings yet'), findsNothing);
      expect(find.text('1 rating from 1 person'), findsOneWidget);

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text('Everyone'), findsOneWidget);
      expect(find.text('You'), findsOneWidget);
    });
  });
}
