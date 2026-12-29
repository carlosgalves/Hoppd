import 'package:domain/catalog.dart';

/// One row from `get_verified_beer`.
CatalogBeerDetail catalogBeerDetailFromJson(Map<String, Object?> json) {
  return CatalogBeerDetail(
    id: json['id']! as String,
    displayName: json['display_name']! as String,
    originalName: json['original_name'] as String?,
    brewery: CatalogBreweryName(
      id: json['brewery_id']! as String,
      displayName: json['brewery_name']! as String,
    ),
    collaborators: [
      for (final row in _maps(json['collaborators']))
        CatalogBreweryName(
          id: row['id']! as String,
          displayName: row['display_name']! as String,
        ),
    ],
    familyNameEnglish: json['family_name_en']! as String,
    familyNamePortuguese: json['family_name_pt'] as String?,
    styleNameEnglish: json['style_name_en'] as String?,
    styleNamePortuguese: json['style_name_pt'] as String?,
    countryCode: (json['country_code']! as String).trim(),
    countryNameEnglish: json['country_name_en']! as String,
    countryNamePortuguese: json['country_name_pt'] as String?,
    abv: (json['abv']! as num).toDouble(),
    ibu: (json['ibu'] as num?)?.toDouble(),
    vessels: [
      for (final row in _maps(json['vessels']))
        CatalogNamedDetail(
          nameEnglish: row['name_en']! as String,
          namePortuguese: row['name_pt'] as String?,
        ),
    ],
    propertyTags: [
      for (final row in _maps(json['property_tags']))
        CatalogNamedDetail(
          nameEnglish: row['name_en']! as String,
          namePortuguese: row['name_pt'] as String?,
        ),
    ],
    descriptionEnglish: json['description_en'] as String?,
    descriptionPortuguese: json['description_pt'] as String?,
    imageName: json['image_name'] as String?,
  );
}

List<Map<String, Object?>> _maps(Object? value) {
  if (value is! List) return const [];
  return [for (final row in value) Map<String, Object?>.from(row as Map)];
}
