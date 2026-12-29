import 'package:domain/core.dart';
import 'package:domain/ratings.dart';
import 'package:test/test.dart';

class _Ratings implements RatingRepository {
  final added = <(Rating, Day, String)>[];

  @override
  Future<Result<void>> addRating(
    Rating rating, {
    required Day today,
    required String changeId,
  }) async {
    added.add((rating, today, changeId));
    return const Ok(null);
  }

  @override
  Future<Result<List<Rating>>> getOwnRatings(String beerId) async {
    return const Ok([]);
  }

  @override
  Future<Result<List<Rating>>> getAllOwnRatings() async {
    return const Ok([]);
  }

  @override
  Future<Result<BeerScores?>> getBeerScores(String beerId) async {
    return const Ok(null);
  }

  @override
  Future<Result<Map<String, BeerScores>>> getBeerScoresFor(
    Iterable<String> beerIds,
  ) async {
    return const Ok({});
  }

  @override
  Future<Result<List<VesselScores>>> getVesselScores(String beerId) async {
    return const Ok([]);
  }
}

Score _score(double value) => Score.check(value) as Score;

void main() {
  const today = Day(2026, 12, 26);
  late _Ratings ratings;

  setUp(() => ratings = _Ratings());

  Future<Result<void>> rate({
    bool aroma = true,
    bool taste = true,
    bool aftertaste = true,
    Day tastedOn = today,
  }) {
    return RateBeer(ratings)(
      ratingId: 'rating-1',
      beerId: 'beer-1',
      aroma: aroma ? _score(4) : null,
      taste: taste ? _score(4.5) : null,
      aftertaste: aftertaste ? _score(4) : null,
      tastedOn: tastedOn,
      today: today,
      changeId: 'change-1',
      vesselId: 'can',
    );
  }

  Matcher refused(String code) {
    return isA<Failed<void>>().having(
      (result) => result.failure,
      'failure',
      BreaksRule(code: code),
    );
  }

  test(
    'R-RAT-01: a rating without one of the three scores is refused',
    () async {
      expect(await rate(aroma: false), refused('score_not_allowed'));
      expect(await rate(taste: false), refused('score_not_allowed'));
      expect(await rate(aftertaste: false), refused('score_not_allowed'));
      expect(ratings.added, isEmpty);
    },
  );

  test('R-RAT-10: today is accepted, by the date on the device', () async {
    expect(await rate(), isA<Ok<void>>());
    final (rating, sentToday, changeId) = ratings.added.single;
    expect(rating.tastedOn, today);
    expect(rating.vesselId, 'can');
    expect(sentToday, today);
    expect(changeId, 'change-1');
  });

  test('R-RAT-10: tomorrow is refused', () async {
    expect(
      await rate(tastedOn: const Day(2026, 12, 27)),
      refused('tasted_on_in_future'),
    );
    expect(ratings.added, isEmpty);
  });
}
