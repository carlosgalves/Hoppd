import 'package:domain/catalog.dart';

/// One row from `list_verified_beers`.
CatalogBeer catalogBeerFromJson(Map<String, Object?> json) {
  return CatalogBeer(
    id: json['id']! as String,
    displayName: json['display_name']! as String,
    breweryName: json['brewery_name']! as String,
    familyNameEnglish: json['family_name_en']! as String,
    familyNamePortuguese: json['family_name_pt'] as String?,
    styleNameEnglish: json['style_name_en'] as String?,
    styleNamePortuguese: json['style_name_pt'] as String?,
    countryCode: (json['country_code']! as String).trim(),
    countryNameEnglish: json['country_name_en']! as String,
    countryNamePortuguese: json['country_name_pt'] as String?,
    abv: (json['abv']! as num).toDouble(),
    imageName: json['image_name'] as String?,
    matchRank: (json['match_rank'] as num?)?.toInt() ?? 0,
  );
}

/// One row from `search_verified_breweries`.
CatalogBrewery catalogBreweryFromJson(Map<String, Object?> json) {
  return CatalogBrewery(
    id: json['id']! as String,
    displayName: json['display_name']! as String,
    countryCode: (json['country_code']! as String).trim(),
    countryNameEnglish: json['country_name_en']! as String,
    countryNamePortuguese: json['country_name_pt'] as String?,
    imageName: json['image_name'] as String?,
    beerCount: (json['beer_count']! as num).toInt(),
    matchRank: (json['match_rank'] as num?)?.toInt() ?? 0,
  );
}
