import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:domain/catalog.dart';
import 'package:domain/core.dart';
import 'package:domain/ratings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoppd/presentation/ratings/rate_beer_bloc.dart';
import 'package:test_support/test_support.dart';

void main() {
  const today = Day(2026, 12, 26);
  late FakeRatingRepository ratings;
  late FakeCatalogRepository catalog;
  late int ids;

  setUp(() {
    ratings = FakeRatingRepository();
    catalog = FakeCatalogRepository();
    ids = 0;
  });

  RateBeerBloc build() {
    return RateBeerBloc(
      rateBeer: RateBeer(ratings),
      catalog: catalog,
      beerId: 'beer-1',
      today: () => today,
      newId: () => 'id-${++ids}',
    );
  }

  void giveScores(RateBeerBloc bloc) {
    bloc
      ..add(const RateBeerScoreChosen(RatedPart.aroma, 4))
      ..add(const RateBeerScoreChosen(RatedPart.taste, 4.5))
      ..add(const RateBeerScoreChosen(RatedPart.aftertaste, 4));
  }

  Future<void> submit(RateBeerBloc bloc) async {
    bloc.add(const RateBeerSubmitted());
    await Future<void>.delayed(Duration.zero);
  }

  test('US-RAT-02, 02.1: a new form is empty, with today and no vessel', () {
    ratings.ratings.add(
      Rating(
        id: 'rating-1',
        beerId: 'beer-1',
        aroma: Score.check(4) as Score,
        taste: Score.check(4) as Score,
        aftertaste: Score.check(4) as Score,
        tastedOn: const Day(2026, 12, 20),
      ),
    );
    final bloc = build();
    addTearDown(bloc.close);
    expect(bloc.state, const RateBeerState(openedOn: today, tastedOn: today));
    expect(bloc.state.isChanged, isFalse);
  });

  blocTest<RateBeerBloc, RateBeerState>(
    'filling in and saving stores the scores, the date and the vessel',
    build: build,
    act: (bloc) async {
      giveScores(bloc);
      bloc
        ..add(const RateBeerDateChosen(Day(2026, 12, 20)))
        ..add(const RateBeerVesselChosen('draft'));
      await submit(bloc);
    },
    verify: (bloc) {
      expect(bloc.state.status, RateBeerStatus.saved);
      final rating = ratings.ratings.single;
      expect(rating.beerId, 'beer-1');
      expect(rating.overall.toStringAsFixed(2), '4.17');
      expect(rating.tastedOn, const Day(2026, 12, 20));
      expect(rating.vesselId, 'draft');
    },
  );

  blocTest<RateBeerBloc, RateBeerState>(
    'UC-RAT-01, 6a: a missing score is pointed out, the rest is kept and nothing is sent',
    build: build,
    act: (bloc) async {
      bloc
        ..add(const RateBeerScoreChosen(RatedPart.aroma, 4))
        ..add(const RateBeerScoreChosen(RatedPart.taste, 4.5));
      await submit(bloc);
    },
    verify: (bloc) {
      expect(bloc.state.status, RateBeerStatus.editing);
      expect(bloc.state.missing, [RatedPart.aftertaste]);
      expect(bloc.state.scores, hasLength(2));
      expect(ratings.sentChangeIds, isEmpty);
    },
  );

  blocTest<RateBeerBloc, RateBeerState>(
    'NFR-24: trying again after a failure keeps the scores and uses the same change ID',
    build: build,
    act: (bloc) async {
      ratings.nextFailure = const NoConnection();
      giveScores(bloc);
      await submit(bloc);
      expect(bloc.state.status, RateBeerStatus.failed);
      expect(bloc.state.failure, const NoConnection());
      expect(bloc.state.scores, hasLength(3));
      await submit(bloc);
    },
    verify: (bloc) {
      expect(bloc.state.status, RateBeerStatus.saved);
      expect(ratings.sentChangeIds, hasLength(2));
      expect(ratings.sentChangeIds.toSet(), hasLength(1));
      expect(ratings.ratings, hasLength(1));
    },
  );

  blocTest<RateBeerBloc, RateBeerState>(
    'a rating changed after a failure is another change (ADR 0020)',
    build: build,
    act: (bloc) async {
      ratings.nextFailure = const NoConnection();
      giveScores(bloc);
      await submit(bloc);
      bloc.add(const RateBeerScoreChosen(RatedPart.aroma, 1));
      await submit(bloc);
    },
    verify: (_) {
      expect(ratings.sentChangeIds.toSet(), hasLength(2));
      expect(ratings.ratings.single.aroma.value, 1);
    },
  );

  blocTest<RateBeerBloc, RateBeerState>(
    'UC-RAT-01, 6c: a beer that is gone is not available',
    build: build,
    act: (bloc) async {
      ratings.nextFailure = const NotFound();
      giveScores(bloc);
      await submit(bloc);
    },
    verify: (bloc) {
      expect(bloc.state.status, RateBeerStatus.beerNotAvailable);
      expect(ratings.ratings, isEmpty);
    },
  );

  blocTest<RateBeerBloc, RateBeerState>(
    'a vessel that is gone is refused, the vessels load again and the choice is cleared',
    build: build,
    act: (bloc) async {
      bloc.add(const RateBeerStarted());
      giveScores(bloc);
      bloc.add(const RateBeerVesselChosen('gone'));
      ratings.nextFailure = const BreaksRule(code: 'vessel_not_found');
      await submit(bloc);
      await Future<void>.delayed(Duration.zero);
    },
    verify: (bloc) {
      expect(bloc.state.status, RateBeerStatus.failed);
      expect(bloc.state.failure, const BreaksRule(code: 'vessel_not_found'));
      expect(bloc.state.vesselId, isNull);
      expect(bloc.state.scores, hasLength(3));
    },
  );

  blocTest<RateBeerBloc, RateBeerState>(
    'NFR-16: while it is saving, it is not sent twice and nothing changes',
    build: build,
    act: (bloc) async {
      final answer = Completer<void>();
      ratings.saveGate = CompleterGate()..hold(() => answer.future);
      giveScores(bloc);
      await submit(bloc);
      bloc.add(const RateBeerScoreChosen(RatedPart.aroma, 1));
      await submit(bloc);
      expect(bloc.state.status, RateBeerStatus.saving);
      answer.complete();
    },
    verify: (_) {
      expect(ratings.sentChangeIds, hasLength(1));
      expect(ratings.ratings.single.aroma.value, 4);
    },
  );

  blocTest<RateBeerBloc, RateBeerState>(
    "vessels that can't be loaded can be tried again",
    build: build,
    act: (bloc) async {
      catalog.nextVesselsFailure = const NoConnection();
      bloc.add(const RateBeerStarted());
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.vesselsStatus, RateBeerVessels.failed);
      bloc.add(const RateBeerVesselsRetried());
    },
    verify: (bloc) {
      expect(bloc.state.vesselsStatus, RateBeerVessels.loaded);
      expect(bloc.state.vessels.map((Vessel vessel) => vessel.id), [
        'can',
        'bottle',
        'draft',
      ]);
    },
  );
}
