import 'package:domain/core.dart';
import 'package:domain/ratings.dart';

/// One row of `ratings`.
Rating ratingFromJson(Map<String, Object?> json) {
  return Rating(
    id: json['id']! as String,
    beerId: json['beer_id']! as String,
    aroma: _score(json['aroma']),
    taste: _score(json['taste']),
    aftertaste: _score(json['aftertaste']),
    tastedOn: Day.parse(json['tasted_on']! as String),
    vesselId: json['vessel_id'] as String?,
  );
}

Score _score(Object? value) {
  final checked = Score.check(value! as num);
  if (checked is Score) return checked;
  throw FormatException('Not a score', value);
}
