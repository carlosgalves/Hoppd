import 'package:domain/src/catalog/localized_text.dart';
import 'package:equatable/equatable.dart';

/// How many breweries All shows before the link to the rest (R-CAT-54).
const catalogSearchBreweryPreview = 3;

/// One verified brewery in search: the display name, never the original or an alias.
class CatalogBrewery extends Equatable {
  const new({
    required this.id,
    required this.displayName,
    required this.countryCode,
    required this.countryNameEnglish,
    required this.beerCount,
    this.countryNamePortuguese,
    this.imageName,
    this.matchRank = 0,
  });

  final String id;
  final String displayName;
  final String countryCode;
  final String countryNameEnglish;
  final String? countryNamePortuguese;
  final String? imageName;
  final int beerCount;
  final int matchRank;

  /// Country name in the reader's language (R-CAT-05).
  String countryName(String language) {
    return catalogName(
      english: countryNameEnglish,
      portuguese: countryNamePortuguese,
      language: language,
    );
  }

  @override
  List<Object?> get props => [
    id,
    displayName,
    countryCode,
    countryNameEnglish,
    countryNamePortuguese,
    imageName,
    beerCount,
    matchRank,
  ];
}

/// One page of matching verified breweries.
class CatalogBreweryPage extends Equatable {
  const new({
    required this.breweries,
    required this.totalCount,
    required this.hasMore,
  });

  final List<CatalogBrewery> breweries;
  final int totalCount;
  final bool hasMore;

  @override
  List<Object?> get props => [breweries, totalCount, hasMore];
}
