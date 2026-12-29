import 'package:domain/core.dart';
import 'package:domain/src/ratings/beer_scores.dart';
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

  /// Every rating of the signed-in User. Empty without an account.
  Future<Result<List<Rating>>> getAllOwnRatings();

  /// The averages of a verified beer, or null when nobody rated it.
  Future<Result<BeerScores?>> getBeerScores(String beerId);

  /// The averages of the given verified beers. Beers nobody rated are left out.
  Future<Result<Map<String, BeerScores>>> getBeerScoresFor(
    Iterable<String> beerIds,
  );

  /// Averages per vessel, Catalog order, with ratings without a vessel last.
  Future<Result<List<VesselScores>>> getVesselScores(String beerId);
}
