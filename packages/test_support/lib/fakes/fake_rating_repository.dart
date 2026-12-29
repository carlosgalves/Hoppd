import 'package:domain/core.dart';
import 'package:domain/ratings.dart';
import 'package:test_support/fakes/fake_catalog_repository.dart';

/// An in-memory [RatingRepository] for tests.
class FakeRatingRepository implements RatingRepository {
  FakeRatingRepository({
    List<Rating>? ratings,
    Map<String, BeerScores>? scores,
    Map<String, List<VesselScores>>? vesselScores,
  }) : ratings = ratings ?? [],
       scores = scores ?? {},
       vesselScores = vesselScores ?? {};

  /// Of the signed-in User, in the order they were added.
  final List<Rating> ratings;

  /// Averages of verified beers, by beer ID.
  final Map<String, BeerScores> scores;

  /// Averages per vessel, by beer ID.
  final Map<String, List<VesselScores>> vesselScores;

  /// Every change ID that was sent, also if it failed.
  final sentChangeIds = <String>[];
  final _appliedChangeIds = <String>{};
  Failure? nextFailure;
  Failure? nextReadFailure;
  Failure? nextScoresFailure;
  CompleterGate? saveGate;
  CompleterGate? scoresGate;

  @override
  Future<Result<void>> addRating(
    Rating rating, {
    required Day today,
    required String changeId,
  }) async {
    sentChangeIds.add(changeId);
    await saveGate?.wait();
    final failure = nextFailure;
    nextFailure = null;
    if (failure != null) return Failed(failure);
    if (_appliedChangeIds.add(changeId)) {
      ratings.add(rating);
      _rememberScores(rating.beerId);
    }
    return const Ok(null);
  }

  /// A beer nobody had rated gets averages from this User's ratings, so a
  /// test can rate it and see the average appear.
  void _rememberScores(String beerId) {
    if (scores[beerId] != null) return;
    final ofBeer = [
      for (final rating in ratings)
        if (rating.beerId == beerId) rating,
    ];
    if (ofBeer.isEmpty) return;
    var aroma = 0.0;
    var taste = 0.0;
    var aftertaste = 0.0;
    var overall = 0.0;
    for (final rating in ofBeer) {
      aroma += rating.aroma.value;
      taste += rating.taste.value;
      aftertaste += rating.aftertaste.value;
      overall += rating.overall;
    }
    final count = ofBeer.length;
    scores[beerId] = BeerScores(
      beerId: beerId,
      overall: overall / count,
      aroma: aroma / count,
      taste: taste / count,
      aftertaste: aftertaste / count,
      ratingsCount: count,
      ratersCount: 1,
    );
  }

  @override
  Future<Result<List<Rating>>> getOwnRatings(String beerId) async {
    final failure = nextReadFailure;
    nextReadFailure = null;
    if (failure != null) return Failed(failure);
    return Ok([
      for (final rating in ratings.reversed)
        if (rating.beerId == beerId) rating,
    ]);
  }

  @override
  Future<Result<List<Rating>>> getAllOwnRatings() async {
    final failure = nextReadFailure;
    nextReadFailure = null;
    if (failure != null) return Failed(failure);
    return Ok(ratings.reversed.toList());
  }

  @override
  Future<Result<BeerScores?>> getBeerScores(String beerId) async {
    await scoresGate?.wait();
    final failure = nextScoresFailure;
    nextScoresFailure = null;
    if (failure != null) return Failed(failure);
    return Ok(scores[beerId]);
  }

  @override
  Future<Result<Map<String, BeerScores>>> getBeerScoresFor(
    Iterable<String> beerIds,
  ) async {
    final failure = nextScoresFailure;
    nextScoresFailure = null;
    if (failure != null) return Failed(failure);
    return Ok({
      for (final beerId in beerIds)
        if (scores[beerId] != null) beerId: scores[beerId]!,
    });
  }

  @override
  Future<Result<List<VesselScores>>> getVesselScores(String beerId) async {
    final failure = nextScoresFailure;
    nextScoresFailure = null;
    if (failure != null) return Failed(failure);
    return Ok(vesselScores[beerId] ?? const []);
  }
}
