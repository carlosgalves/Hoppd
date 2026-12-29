import 'package:bloc_test/bloc_test.dart';
import 'package:domain/catalog.dart';
import 'package:domain/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoppd/presentation/catalog/home_bloc.dart';
import 'package:test_support/test_support.dart';

void main() {
  late FakeCatalogRepository catalog;
  late FakeCatalogViewStore views;
  late FakeRatingRepository ratings;
  late FakeAccountRepository accounts;

  final beers = [
    fakeCatalogBeer(id: '1', displayName: 'Alpha'),
    fakeCatalogBeer(id: '2', displayName: 'Beta'),
    fakeCatalogBeer(id: '3', displayName: 'Gamma'),
  ];

  setUp(() {
    catalog = FakeCatalogRepository(beers: beers, pageSize: 2);
    views = FakeCatalogViewStore();
    ratings = FakeRatingRepository();
    accounts = FakeAccountRepository();
  });

  HomeBloc build() => HomeBloc(
    catalog: catalog,
    views: views,
    ratings: ratings,
    accounts: accounts,
  );

  blocTest<HomeBloc, HomeState>(
    'loading, then the beers',
    build: build,
    act: (bloc) => bloc.add(const HomeStarted(isWide: false)),
    expect: () => [
      const HomeLoading(view: CatalogView.list),
      isA<HomeLoaded>()
          .having((state) => state.beers.map((beer) => beer.id), 'ids', [
            '1',
            '2',
          ])
          .having((state) => state.hasMore, 'hasMore', true)
          .having((state) => state.view, 'view', CatalogView.list),
    ],
  );

  blocTest<HomeBloc, HomeState>(
    'empty when there are no verified beers',
    build: () {
      catalog = FakeCatalogRepository();
      return build();
    },
    act: (bloc) => bloc.add(const HomeStarted(isWide: false)),
    expect: () => [
      const HomeLoading(view: CatalogView.list),
      const HomeEmpty(view: CatalogView.list, totalCount: 0),
    ],
  );

  blocTest<HomeBloc, HomeState>(
    'failed, then trying again loads the beers',
    build: build,
    act: (bloc) async {
      catalog.nextFailure = const NoConnection();
      bloc.add(const HomeStarted(isWide: false));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const HomeRetried());
    },
    expect: () => [
      const HomeLoading(view: CatalogView.list),
      const HomeFailed(view: CatalogView.list, failure: NoConnection()),
      const HomeLoading(view: CatalogView.list),
      isA<HomeLoaded>(),
    ],
  );

  blocTest<HomeBloc, HomeState>(
    'loading more adds the next page',
    build: build,
    act: (bloc) async {
      bloc.add(const HomeStarted(isWide: false));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const HomeMoreAsked());
    },
    skip: 2,
    expect: () => [
      isA<HomeLoaded>().having(
        (state) => state.isLoadingMore,
        'loading more',
        true,
      ),
      isA<HomeLoaded>()
          .having((state) => state.beers.map((beer) => beer.id), 'ids', [
            '1',
            '2',
            '3',
          ])
          .having((state) => state.hasMore, 'hasMore', false),
    ],
  );

  blocTest<HomeBloc, HomeState>(
    'when loading more fails, the beers already shown stay',
    build: build,
    act: (bloc) async {
      bloc.add(const HomeStarted(isWide: false));
      await Future<void>.delayed(Duration.zero);
      catalog.nextLoadMoreFailure = const NoConnection();
      bloc.add(const HomeMoreAsked());
    },
    skip: 2,
    expect: () => [
      isA<HomeLoaded>().having(
        (state) => state.isLoadingMore,
        'loading more',
        true,
      ),
      isA<HomeLoaded>()
          .having((state) => state.beers.length, 'kept', 2)
          .having(
            (state) => state.loadMoreFailure,
            'failure',
            const NoConnection(),
          ),
    ],
  );

  blocTest<HomeBloc, HomeState>(
    'R-CAT-51: until chosen, a narrow window shows a list and a wide one a grid',
    build: build,
    act: (bloc) => bloc.add(const HomeStarted(isWide: true)),
    expect: () => [
      const HomeLoading(view: CatalogView.grid),
      isA<HomeLoaded>().having((state) => state.view, 'view', CatalogView.grid),
    ],
  );

  blocTest<HomeBloc, HomeState>(
    'R-CAT-51: the list or grid choice is remembered on the device',
    build: build,
    act: (bloc) async {
      bloc.add(const HomeStarted(isWide: false));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const HomeViewToggled());
    },
    verify: (_) {
      expect(views.chosen, CatalogView.grid);
    },
  );

  blocTest<HomeBloc, HomeState>(
    'R-CAT-51: a chosen view stays when the window width changes',
    build: build,
    act: (bloc) async {
      bloc.add(const HomeStarted(isWide: false));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const HomeViewToggled());
      bloc.add(const HomeWindowChanged(isWide: true));
    },
    verify: (bloc) {
      final state = bloc.state;
      expect(state, isA<HomeLoaded>());
      expect((state as HomeLoaded).view, CatalogView.grid);
    },
  );

  blocTest<HomeBloc, HomeState>(
    'choosing a beer asks to open /beers/<id>',
    build: build,
    act: (bloc) async {
      bloc.add(const HomeStarted(isWide: false));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const HomeBeerChosen('1'));
    },
    skip: 2,
    expect: () => [
      isA<HomeLoaded>().having((state) => state.beerToOpen, 'open', '1'),
    ],
  );
}
