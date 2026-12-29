import 'package:bloc_test/bloc_test.dart';
import 'package:domain/accounts.dart';
import 'package:domain/core.dart';
import 'package:domain/ratings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoppd/presentation/catalog/beer_bloc.dart';
import 'package:test_support/test_support.dart';

const _user = Session(userId: 'user-1', isAdmin: false);
const _admin = Session(userId: 'admin-1', isAdmin: true);

const _scores = BeerScores(
  beerId: 'beer-1',
  overall: 4.083333333333333,
  aroma: 4.25,
  taste: 4,
  aftertaste: 4,
  ratingsCount: 3,
  ratersCount: 2,
);

const _vessels = [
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

  BeerLoaded shown({
    bool hasOwnRating = false,
    BeerPrompt prompt = BeerPrompt.none,
    BeerRatingsStatus ratingsStatus = BeerRatingsStatus.empty,
    BeerScores? scores,
    List<VesselScores> vesselScores = const [],
    Failure? ratingsFailure,
    bool vesselAveragesOpen = true,
  }) {
    return BeerLoaded(
      beer: beer,
      hasOwnRating: hasOwnRating,
      prompt: prompt,
      ratingsStatus: ratingsStatus,
      scores: scores,
      vesselScores: vesselScores,
      vessels: ratingsStatus == BeerRatingsStatus.loaded
          ? fakeVessels
          : const [],
      ratingsFailure: ratingsFailure,
      vesselAveragesOpen: vesselAveragesOpen,
    );
  }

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
    'loading, then the beer, then no ratings yet',
    build: build,
    act: (bloc) => bloc.add(const BeerStarted()),
    expect: () => [const BeerLoading(), BeerLoaded(beer: beer), shown()],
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
      shown(),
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
    skip: 3,
    expect: () => [
      shown(hasOwnRating: true),
      shown(hasOwnRating: true, prompt: BeerPrompt.rate),
    ],
  );

  blocTest<BeerBloc, BeerState>(
    'after a rating is saved, the beer can be rated again',
    build: build,
    seed: () => shown(),
    act: (bloc) => bloc.add(const BeerRated()),
    expect: () => [
      shown(hasOwnRating: true),
      shown(hasOwnRating: true, ratingsStatus: BeerRatingsStatus.loading),
      shown(hasOwnRating: true),
    ],
  );

  for (final (who, session) in [('a visitor', null), ('an Admin', _admin)]) {
    blocTest<BeerBloc, BeerState>(
      'R-ACC-30: $who who chooses to rate is asked to sign in',
      setUp: () => accounts.setSession(session),
      build: build,
      seed: () => shown(),
      act: (bloc) => bloc
        ..add(const BeerRateChosen())
        ..add(const BeerPromptShown()),
      expect: () => [shown(prompt: BeerPrompt.signIn), shown()],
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
      shown(prompt: BeerPrompt.rate),
      const BeerLoading(),
      BeerLoaded(beer: beer),
      shown(),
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
    skip: 3,
    expect: () => [shown(hasOwnRating: true), shown()],
  );

  blocTest<BeerBloc, BeerState>(
    "the beer still shows when the User's ratings can't be read",
    setUp: () {
      accounts.setSession(_user);
      ratings.nextReadFailure = const NoConnection();
    },
    build: build,
    act: (bloc) => bloc.add(const BeerStarted()),
    expect: () => [const BeerLoading(), BeerLoaded(beer: beer), shown()],
  );

  blocTest<BeerBloc, BeerState>(
    'the worked example loads the four averages and the vessels',
    setUp: () {
      ratings.scores['beer-1'] = _scores;
      ratings.vesselScores['beer-1'] = _vessels;
    },
    build: build,
    act: (bloc) => bloc.add(const BeerStarted()),
    expect: () => [
      const BeerLoading(),
      BeerLoaded(beer: beer),
      shown(
        ratingsStatus: BeerRatingsStatus.loaded,
        scores: _scores,
        vesselScores: _vessels,
      ),
    ],
  );

  blocTest<BeerBloc, BeerState>(
    'failed averages leave the beer, and trying again loads them',
    setUp: () {
      ratings.nextScoresFailure = const NoConnection();
    },
    build: build,
    act: (bloc) async {
      bloc.add(const BeerStarted());
      await Future<void>.delayed(Duration.zero);
      ratings.scores['beer-1'] = _scores;
      ratings.vesselScores['beer-1'] = _vessels;
      bloc.add(const BeerRatingsRetried());
    },
    expect: () => [
      const BeerLoading(),
      BeerLoaded(beer: beer),
      shown(
        ratingsStatus: BeerRatingsStatus.failed,
        ratingsFailure: const NoConnection(),
      ),
      shown(ratingsStatus: BeerRatingsStatus.loading),
      shown(
        ratingsStatus: BeerRatingsStatus.loaded,
        scores: _scores,
        vesselScores: _vessels,
      ),
    ],
  );

  blocTest<BeerBloc, BeerState>(
    'vessel averages hide and show again',
    build: build,
    seed: () => shown(
      ratingsStatus: BeerRatingsStatus.loaded,
      scores: _scores,
      vesselScores: _vessels,
    ),
    act: (bloc) => bloc
      ..add(const BeerVesselAveragesToggled())
      ..add(const BeerVesselAveragesToggled()),
    expect: () => [
      shown(
        ratingsStatus: BeerRatingsStatus.loaded,
        scores: _scores,
        vesselScores: _vessels,
        vesselAveragesOpen: false,
      ),
      shown(
        ratingsStatus: BeerRatingsStatus.loaded,
        scores: _scores,
        vesselScores: _vessels,
      ),
    ],
  );
}
