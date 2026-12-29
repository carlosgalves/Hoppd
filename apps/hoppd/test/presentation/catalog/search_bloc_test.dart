import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:domain/catalog.dart';
import 'package:domain/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoppd/presentation/catalog/search_bloc.dart';
import 'package:test_support/test_support.dart';

void main() {
  late FakeCatalogRepository catalog;
  late FakeCatalogViewStore views;
  late FakeRatingRepository ratings;
  late FakeAccountRepository accounts;

  final beers = [
    fakeCatalogBeer(id: 'beer-1', displayName: 'Bock Damm'),
    fakeCatalogBeer(id: 'beer-2', displayName: 'Double Bock'),
    fakeCatalogBeer(
      id: 'beer-3',
      displayName: 'Pier Pils',
      breweryName: 'North Pier Brewing',
    ),
  ];
  final breweries = [
    fakeCatalogBrewery(id: 'brewery-1', displayName: 'Bock House'),
    fakeCatalogBrewery(id: 'brewery-2', displayName: 'North Pier Brewing'),
  ];

  setUp(() {
    catalog = FakeCatalogRepository(
      beers: beers,
      breweries: breweries,
      pageSize: 2,
    );
    views = FakeCatalogViewStore();
    ratings = FakeRatingRepository();
    accounts = FakeAccountRepository();
  });

  SearchBloc build() => SearchBloc(
    catalog: catalog,
    views: views,
    ratings: ratings,
    accounts: accounts,
  );

  blocTest<SearchBloc, SearchState>(
    'before typing, then loading, then the results',
    build: build,
    act: (bloc) async {
      bloc.add(const SearchStarted(isWide: false));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const SearchTextChanged('bock'));
    },
    expect: () => [
      const SearchBeforeTyping(view: CatalogView.list),
      isA<SearchLoading>().having((state) => state.query, 'query', 'bock'),
      isA<SearchLoaded>()
          .having((state) => state.beers.map((beer) => beer.id), 'beers', [
            'beer-1',
            'beer-2',
          ])
          .having(
            (state) => state.breweries.map((brewery) => brewery.id),
            'breweries',
            ['brewery-1'],
          )
          .having((state) => state.kind, 'kind', CatalogSearchKind.all),
    ],
  );

  blocTest<SearchBloc, SearchState>(
    'nothing found',
    build: build,
    act: (bloc) async {
      bloc.add(const SearchStarted(isWide: false));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const SearchTextChanged('zzz'));
    },
    skip: 2,
    expect: () => [
      isA<SearchNothingFound>().having((state) => state.query, 'query', 'zzz'),
    ],
  );

  blocTest<SearchBloc, SearchState>(
    'failed, then trying again loads the results',
    build: build,
    act: (bloc) async {
      catalog.nextFailure = const NoConnection();
      bloc.add(const SearchStarted(isWide: false));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const SearchTextChanged('bock'));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const SearchRetried());
    },
    skip: 1,
    expect: () => [
      isA<SearchLoading>(),
      isA<SearchFailed>()
          .having((state) => state.query, 'query', 'bock')
          .having((state) => state.failure, 'failure', const NoConnection()),
      isA<SearchLoading>(),
      isA<SearchLoaded>(),
    ],
  );

  blocTest<SearchBloc, SearchState>(
    'R-CAT-52: an older answer never replaces a newer one',
    build: build,
    act: (bloc) async {
      bloc.add(const SearchStarted(isWide: false));
      await Future<void>.delayed(Duration.zero);
      final first = Completer<void>();
      final firstStarted = Completer<void>();
      catalog.searchGate = CompleterGate()
        ..hold(() async {
          if (!firstStarted.isCompleted) firstStarted.complete();
          await first.future;
        });
      bloc.add(const SearchTextChanged('bock'));
      await firstStarted.future;
      catalog.searchGate = null;
      bloc.add(const SearchTextChanged('pils'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state, isA<SearchLoaded>());
      expect((bloc.state as SearchLoaded).query, 'pils');
      first.complete();
      await Future<void>.delayed(const Duration(milliseconds: 20));
    },
    verify: (bloc) {
      expect(bloc.state, isA<SearchLoaded>());
      expect((bloc.state as SearchLoaded).query, 'pils');
      expect(
        (bloc.state as SearchLoaded).beers.map((beer) => beer.displayName),
        ['Pier Pils'],
      );
    },
  );

  blocTest<SearchBloc, SearchState>(
    'R-CAT-53: All, Beers and Breweries change what is shown',
    build: build,
    act: (bloc) async {
      bloc.add(const SearchStarted(isWide: false));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const SearchTextChanged('bock'));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const SearchKindChosen(CatalogSearchKind.beers));
      bloc.add(const SearchKindChosen(CatalogSearchKind.breweries));
    },
    skip: 3,
    expect: () => [
      isA<SearchLoaded>().having(
        (state) => state.kind,
        'kind',
        CatalogSearchKind.beers,
      ),
      isA<SearchLoaded>().having(
        (state) => state.kind,
        'kind',
        CatalogSearchKind.breweries,
      ),
    ],
  );

  blocTest<SearchBloc, SearchState>(
    'R-CAT-51: Search uses the same list or grid choice as Home',
    build: () {
      views.chosen = CatalogView.grid;
      return build();
    },
    act: (bloc) => bloc.add(const SearchStarted(isWide: false)),
    expect: () => [const SearchBeforeTyping(view: CatalogView.grid)],
  );

  blocTest<SearchBloc, SearchState>(
    'choosing a beer asks to open /beers/<id>',
    build: build,
    act: (bloc) async {
      bloc.add(const SearchStarted(isWide: false));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const SearchTextChanged('bock'));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const SearchBeerChosen('beer-1'));
    },
    skip: 3,
    expect: () => [
      isA<SearchLoaded>().having((state) => state.beerToOpen, 'open', 'beer-1'),
    ],
  );

  blocTest<SearchBloc, SearchState>(
    'choosing a brewery asks to open /breweries/<id>',
    build: build,
    act: (bloc) async {
      bloc.add(const SearchStarted(isWide: false));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const SearchTextChanged('bock'));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const SearchBreweryChosen('brewery-1'));
    },
    skip: 3,
    expect: () => [
      isA<SearchLoaded>().having(
        (state) => state.breweryToOpen,
        'open',
        'brewery-1',
      ),
    ],
  );

  blocTest<SearchBloc, SearchState>(
    'when loading more fails, the beers already shown stay',
    build: () {
      catalog = FakeCatalogRepository(
        beers: [
          fakeCatalogBeer(id: 'beer-1', displayName: 'Bock One'),
          fakeCatalogBeer(id: 'beer-2', displayName: 'Bock Two'),
          fakeCatalogBeer(id: 'beer-3', displayName: 'Bock Three'),
        ],
        pageSize: 2,
      );
      return build();
    },
    act: (bloc) async {
      bloc.add(const SearchStarted(isWide: false));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const SearchTextChanged('bock'));
      await Future<void>.delayed(Duration.zero);
      catalog.nextLoadMoreFailure = const NoConnection();
      bloc.add(const SearchMoreAsked());
    },
    verify: (bloc) {
      expect(bloc.state, isA<SearchLoaded>());
      final loaded = bloc.state as SearchLoaded;
      expect(loaded.beers, hasLength(2));
      expect(loaded.loadMoreFailure, const NoConnection());
    },
  );

  group('while the next page is on its way', () {
    late Completer<void> nextPage;

    SearchBloc buildWithPages() {
      catalog = FakeCatalogRepository(
        beers: [
          for (var i = 1; i <= 4; i++)
            fakeCatalogBeer(id: 'beer-$i', displayName: 'Bock $i'),
          fakeCatalogBeer(id: 'pils', displayName: 'Pier Pils'),
        ],
        breweries: [
          for (var i = 1; i <= 5; i++)
            fakeCatalogBrewery(id: 'brewery-$i', displayName: 'Bock House $i'),
        ],
        pageSize: 2,
      );
      return build();
    }

    Future<void> askForMore(SearchBloc bloc) async {
      bloc.add(const SearchStarted(isWide: false));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const SearchTextChanged('bock'));
      await Future<void>.delayed(Duration.zero);
      nextPage = Completer<void>();
      catalog.searchGate = CompleterGate()..hold(() => nextPage.future);
      bloc.add(const SearchMoreAsked());
      await Future<void>.delayed(Duration.zero);
      catalog.searchGate = null;
    }

    blocTest<SearchBloc, SearchState>(
      'R-CAT-52: a newer search is not replaced by it',
      build: buildWithPages,
      act: (bloc) async {
        await askForMore(bloc);
        bloc.add(const SearchTextChanged('pils'));
        await Future<void>.delayed(Duration.zero);
        nextPage.complete();
        await Future<void>.delayed(Duration.zero);
      },
      verify: (bloc) {
        final loaded = bloc.state as SearchLoaded;
        expect(loaded.query, 'pils');
        expect(loaded.beers.map((beer) => beer.id), ['pils']);
        expect(loaded.isLoadingMore, isFalse);
      },
    );

    blocTest<SearchBloc, SearchState>(
      'the kind and the view chosen meanwhile stay, and the page is added',
      build: buildWithPages,
      act: (bloc) async {
        await askForMore(bloc);
        bloc
          ..add(const SearchKindChosen(CatalogSearchKind.beers))
          ..add(const SearchViewToggled());
        await Future<void>.delayed(Duration.zero);
        nextPage.complete();
        await Future<void>.delayed(Duration.zero);
      },
      verify: (bloc) {
        final loaded = bloc.state as SearchLoaded;
        expect(loaded.kind, CatalogSearchKind.beers);
        expect(loaded.view, CatalogView.grid);
        expect(loaded.beers.map((beer) => beer.id), [
          'beer-1',
          'beer-2',
          'beer-3',
          'beer-4',
        ]);
        expect(loaded.isLoadingMore, isFalse);
      },
    );

    blocTest<SearchBloc, SearchState>(
      'choosing Breweries loads them too, and neither page is lost',
      build: buildWithPages,
      act: (bloc) async {
        await askForMore(bloc);
        bloc.add(const SearchKindChosen(CatalogSearchKind.breweries));
        await Future<void>.delayed(Duration.zero);
        nextPage.complete();
        await Future<void>.delayed(Duration.zero);
      },
      verify: (bloc) {
        final loaded = bloc.state as SearchLoaded;
        expect(loaded.kind, CatalogSearchKind.breweries);
        expect(loaded.breweries, hasLength(5));
        expect(loaded.beers, hasLength(4));
        expect(loaded.isLoadingMore, isFalse);
      },
    );

    blocTest<SearchBloc, SearchState>(
      'when it fails after choosing Breweries, no failure shows there',
      build: buildWithPages,
      act: (bloc) async {
        catalog.nextLoadMoreFailure = const NoConnection();
        await askForMore(bloc);
        bloc.add(const SearchKindChosen(CatalogSearchKind.breweries));
        await Future<void>.delayed(Duration.zero);
        nextPage.complete();
        await Future<void>.delayed(Duration.zero);
      },
      verify: (bloc) {
        final loaded = bloc.state as SearchLoaded;
        expect(loaded.breweries, hasLength(5));
        expect(loaded.loadMoreFailure, isNull);
      },
    );
  });

  group('Breweries has pages of 30', () {
    SearchBloc buildWithBreweries() {
      catalog = FakeCatalogRepository(
        breweries: [
          for (var i = 10; i < 50; i++)
            fakeCatalogBrewery(id: 'brewery-$i', displayName: 'Bock House $i'),
        ],
      );
      return build();
    }

    blocTest<SearchBloc, SearchState>(
      'when the text changes while it is chosen, and then loads the rest',
      build: buildWithBreweries,
      act: (bloc) async {
        bloc.add(const SearchStarted(isWide: false));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const SearchTextChanged('bock'));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const SearchKindChosen(CatalogSearchKind.breweries));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const SearchTextChanged('bock house'));
        await Future<void>.delayed(Duration.zero);
        expect((bloc.state as SearchLoaded).breweries, hasLength(30));
        bloc.add(const SearchMoreAsked());
        await Future<void>.delayed(Duration.zero);
      },
      verify: (bloc) {
        final ids = (bloc.state as SearchLoaded).breweries.map((b) => b.id);
        expect(ids, [for (var i = 10; i < 50; i++) 'brewery-$i']);
      },
    );

    blocTest<SearchBloc, SearchState>(
      'when it is chosen while the search is still loading',
      build: buildWithBreweries,
      act: (bloc) async {
        bloc.add(const SearchStarted(isWide: false));
        await Future<void>.delayed(Duration.zero);
        final gate = Completer<void>();
        catalog.searchGate = CompleterGate()..hold(() => gate.future);
        bloc.add(const SearchTextChanged('bock'));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const SearchKindChosen(CatalogSearchKind.breweries));
        await Future<void>.delayed(Duration.zero);
        gate.complete();
        await Future<void>.delayed(Duration.zero);
      },
      verify: (bloc) {
        expect((bloc.state as SearchLoaded).breweries, hasLength(30));
      },
    );
  });

  blocTest<SearchBloc, SearchState>(
    'R-CAT-51: until someone chooses, a wide window starts with the grid',
    build: build,
    act: (bloc) => bloc.add(const SearchStarted(isWide: true)),
    expect: () => [const SearchBeforeTyping(view: CatalogView.grid)],
  );
}
