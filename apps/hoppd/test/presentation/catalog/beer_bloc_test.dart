import 'package:bloc_test/bloc_test.dart';
import 'package:domain/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoppd/presentation/catalog/beer_bloc.dart';
import 'package:test_support/test_support.dart';

void main() {
  late FakeCatalogRepository catalog;
  final beer = fakeCatalogBeerDetail(id: 'beer-1', displayName: 'Pier Pils');

  setUp(() {
    catalog = FakeCatalogRepository(details: [beer]);
  });

  BeerBloc build() => BeerBloc(catalog: catalog, beerId: 'beer-1');

  blocTest<BeerBloc, BeerState>(
    'loading, then the beer',
    build: build,
    act: (bloc) => bloc.add(const BeerStarted()),
    expect: () => [const BeerLoading(), BeerLoaded(beer: beer)],
  );

  blocTest<BeerBloc, BeerState>(
    'loading, then failed, then trying again loads the beer',
    build: build,
    act: (bloc) async {
      catalog.nextDetailFailure = const NoConnection();
      bloc.add(const BeerStarted());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const BeerRetried());
    },
    expect: () => [
      const BeerLoading(),
      const BeerFailed(failure: NoConnection()),
      const BeerLoading(),
      BeerLoaded(beer: beer),
    ],
  );

  blocTest<BeerBloc, BeerState>(
    'a missing beer is not available',
    build: () => BeerBloc(catalog: catalog, beerId: 'missing'),
    act: (bloc) => bloc.add(const BeerStarted()),
    expect: () => [const BeerLoading(), const BeerNotAvailable()],
  );
}
