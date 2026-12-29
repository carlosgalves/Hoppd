import 'package:bloc_test/bloc_test.dart';
import 'package:domain/accounts.dart';
import 'package:domain/core.dart';
import 'package:domain/ratings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoppd/presentation/catalog/beer_bloc.dart';
import 'package:test_support/test_support.dart';

const _user = Session(userId: 'user-1', isAdmin: false);
const _admin = Session(userId: 'admin-1', isAdmin: true);

void main() {
  late FakeCatalogRepository catalog;
  late FakeRatingRepository ratings;
  late FakeAccountRepository accounts;
  final beer = fakeCatalogBeerDetail(id: 'beer-1', displayName: 'Pier Pils');
  final score = Score.check(4) as Score;
  final rating = Rating(
    id: 'rating-1',
    beerId: 'beer-1',
    aroma: score,
    taste: score,
    aftertaste: score,
    tastedOn: const Day(2026, 12, 20),
  );

  setUp(() {
    catalog = FakeCatalogRepository(details: [beer]);
    ratings = FakeRatingRepository();
    accounts = FakeAccountRepository();
  });

  BeerBloc build({String beerId = 'beer-1', bool rateWhenLoaded = false}) {
    return BeerBloc(
      catalog: catalog,
      ratings: ratings,
      accounts: accounts,
      beerId: beerId,
      rateWhenLoaded: rateWhenLoaded,
    );
  }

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
    build: () => build(beerId: 'missing'),
    act: (bloc) => bloc.add(const BeerStarted()),
    expect: () => [const BeerLoading(), const BeerNotAvailable()],
  );

  blocTest<BeerBloc, BeerState>(
    'US-RAT-02, 02.1: a beer the User rated can be rated again',
    setUp: () {
      accounts.setSession(_user);
      ratings.ratings.add(rating);
    },
    build: build,
    act: (bloc) async {
      bloc.add(const BeerStarted());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const BeerRateChosen());
    },
    skip: 2,
    expect: () => [
      BeerLoaded(beer: beer, hasOwnRating: true),
      BeerLoaded(beer: beer, hasOwnRating: true, prompt: BeerPrompt.rate),
    ],
  );

  blocTest<BeerBloc, BeerState>(
    'after a rating is saved, the beer can be rated again',
    build: build,
    seed: () => BeerLoaded(beer: beer),
    act: (bloc) => bloc.add(const BeerRated()),
    expect: () => [BeerLoaded(beer: beer, hasOwnRating: true)],
  );

  for (final (who, session) in [('a visitor', null), ('an Admin', _admin)]) {
    blocTest<BeerBloc, BeerState>(
      'R-ACC-30: $who who chooses to rate is asked to sign in',
      setUp: () => accounts.setSession(session),
      build: build,
      seed: () => BeerLoaded(beer: beer),
      act: (bloc) => bloc
        ..add(const BeerRateChosen())
        ..add(const BeerPromptShown()),
      expect: () => [
        BeerLoaded(beer: beer, prompt: BeerPrompt.signIn),
        BeerLoaded(beer: beer),
      ],
    );
  }

  blocTest<BeerBloc, BeerState>(
    'R-ACC-19, US-ACC-08, 08.2: after signing in, rating that beer opens again, once',
    setUp: () => accounts.setSession(_user),
    build: () => build(rateWhenLoaded: true),
    act: (bloc) async {
      bloc.add(const BeerStarted());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const BeerRetried());
    },
    expect: () => [
      const BeerLoading(),
      BeerLoaded(beer: beer, prompt: BeerPrompt.rate),
      const BeerLoading(),
      BeerLoaded(beer: beer),
    ],
  );

  blocTest<BeerBloc, BeerState>(
    'signing out beside the open beer forgets that the User rated it',
    setUp: () {
      accounts.setSession(_user);
      ratings.ratings.add(rating);
    },
    build: build,
    act: (bloc) async {
      bloc.add(const BeerStarted());
      await Future<void>.delayed(Duration.zero);
      accounts.setSession(null);
    },
    skip: 2,
    expect: () => [
      BeerLoaded(beer: beer, hasOwnRating: true),
      BeerLoaded(beer: beer),
    ],
  );

  blocTest<BeerBloc, BeerState>(
    "the beer still shows when the User's ratings can't be read",
    setUp: () {
      accounts.setSession(_user);
      ratings.nextReadFailure = const NoConnection();
    },
    build: build,
    act: (bloc) => bloc.add(const BeerStarted()),
    expect: () => [const BeerLoading(), BeerLoaded(beer: beer)],
  );
}
