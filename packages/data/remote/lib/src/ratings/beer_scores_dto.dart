import 'package:domain/ratings.dart';

/// One row of `beer_scores`.
BeerScores beerScoresFromJson(Map<String, Object?> json) {
  return BeerScores(
    beerId: json['beer_id']! as String,
    overall: (json['overall']! as num).toDouble(),
    aroma: (json['aroma']! as num).toDouble(),
    taste: (json['taste']! as num).toDouble(),
    aftertaste: (json['aftertaste']! as num).toDouble(),
    ratingsCount: (json['ratings_count']! as num).toInt(),
    ratersCount: (json['raters_count']! as num).toInt(),
  );
}

/// One row of `get_beer_vessel_scores`.
VesselScores vesselScoresFromJson(Map<String, Object?> json) {
  return VesselScores(
    vesselId: json['vessel_id'] as String?,
    overall: (json['overall']! as num).toDouble(),
    aroma: (json['aroma']! as num).toDouble(),
    taste: (json['taste']! as num).toDouble(),
    aftertaste: (json['aftertaste']! as num).toDouble(),
    ratingsCount: (json['ratings_count']! as num).toInt(),
    ratersCount: (json['raters_count']! as num).toInt(),
  );
}
