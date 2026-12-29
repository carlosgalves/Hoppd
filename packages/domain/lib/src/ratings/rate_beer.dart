import 'package:domain/core.dart';
import 'package:domain/src/ratings/rating.dart';
import 'package:domain/src/ratings/rating_repository.dart';
import 'package:domain/src/ratings/score.dart';

/// Adds a rating of a beer (UC-RAT-01).
class RateBeer {
  const new(this._ratings);

  final RatingRepository _ratings;

  Future<Result<void>> call({
    required String ratingId,
    required String beerId,
    required Score? aroma,
    required Score? taste,
    required Score? aftertaste,
    required Day tastedOn,
    required Day today,
    required String changeId,
    String? vesselId,
  }) async {
    // R-RAT-01: a rating needs all three.
    if (aroma == null || taste == null || aftertaste == null) {
      return const Failed(BreaksRule(code: 'score_not_allowed'));
    }
    // R-RAT-10: today is the date on the device.
    if (tastedOn.isAfter(today)) {
      return const Failed(BreaksRule(code: 'tasted_on_in_future'));
    }
    return await _ratings.addRating(
      Rating(
        id: ratingId,
        beerId: beerId,
        aroma: aroma,
        taste: taste,
        aftertaste: aftertaste,
        tastedOn: tastedOn,
        vesselId: vesselId,
      ),
      today: today,
      changeId: changeId,
    );
  }
}
