import 'package:domain/core.dart';
import 'package:domain/ratings.dart';
import 'package:test_support/fakes/fake_catalog_repository.dart';

/// An in-memory [RatingRepository] for tests.
class FakeRatingRepository implements RatingRepository {
  FakeRatingRepository({List<Rating>? ratings}) : ratings = ratings ?? [];

  /// Of the signed-in User, in the order they were added.
  final List<Rating> ratings;

  /// Every change ID that was sent, also if it failed.
  final sentChangeIds = <String>[];
  final _appliedChangeIds = <String>{};
  Failure? nextFailure;
  Failure? nextReadFailure;
  CompleterGate? saveGate;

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
    if (_appliedChangeIds.add(changeId)) ratings.add(rating);
    return const Ok(null);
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
}
