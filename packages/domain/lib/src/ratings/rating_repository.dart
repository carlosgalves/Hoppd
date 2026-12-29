import 'package:domain/core.dart';
import 'package:domain/src/ratings/rating.dart';

/// Saves and reads the signed-in User's ratings.
abstract class RatingRepository {
  /// Saves a new rating. Sending the same [changeId] again saves it only once
  /// (NFR-24). A beer that is gone, or that they may not rate, is [NotFound].
  Future<Result<void>> addRating(
    Rating rating, {
    required Day today,
    required String changeId,
  });

  /// The User's own ratings of a beer, the last added first.
  Future<Result<List<Rating>>> getOwnRatings(String beerId);
}
