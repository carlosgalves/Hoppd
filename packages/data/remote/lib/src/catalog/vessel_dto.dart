import 'package:domain/catalog.dart';

/// One row of `vessels`, with the rows of `beer_vessels` for one beer.
Vessel vesselFromJson(Map<String, Object?> json) {
  return Vessel(
    id: json['id']! as String,
    nameEnglish: json['name_en']! as String,
    namePortuguese: json['name_pt'] as String?,
    beerComesInIt: (json['beer_vessels']! as List).isNotEmpty,
  );
}
