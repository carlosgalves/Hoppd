import 'package:domain/src/ratings/rating.dart';
import 'package:equatable/equatable.dart';

/// A User's rating for a beer: the average of all their ratings of it
/// (R-RAT-03). Exact, and not rounded (R-RAT-07).
final class OwnRating extends Equatable {
  const new({
    required this.aroma,
    required this.taste,
    required this.aftertaste,
    required this.overall,
  });

  final double aroma;
  final double taste;
  final double aftertaste;
  final double overall;

  @override
  List<Object?> get props => [aroma, taste, aftertaste, overall];
}

/// The User's rating for a beer, or null when they have not rated it.
OwnRating? ownRatingForBeer(List<Rating> ratings) {
  if (ratings.isEmpty) return null;
  var aroma = 0.0;
  var taste = 0.0;
  var aftertaste = 0.0;
  var overall = 0.0;
  for (final rating in ratings) {
    aroma += rating.aroma.value;
    taste += rating.taste.value;
    aftertaste += rating.aftertaste.value;
    overall += rating.overall;
  }
  final count = ratings.length;
  return OwnRating(
    aroma: aroma / count,
    taste: taste / count,
    aftertaste: aftertaste / count,
    overall: overall / count,
  );
}
