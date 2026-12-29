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
  });

  SearchBloc build() => SearchBloc(catalog: catalog, views: views);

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
}
