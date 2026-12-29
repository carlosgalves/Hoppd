import 'package:domain/src/catalog/localized_text.dart';
import 'package:equatable/equatable.dart';

/// How many verified beers Home asks for at a time.
const catalogPageSize = 30;

/// One verified beer on Home: the display name, never the original or an alias.
class CatalogBeer extends Equatable {
  const new({
    required this.id,
    required this.displayName,
    required this.breweryName,
    required this.familyNameEnglish,
    required this.countryCode,
    required this.countryNameEnglish,
    required this.abv,
    this.familyNamePortuguese,
    this.styleNameEnglish,
    this.styleNamePortuguese,
    this.countryNamePortuguese,
    this.imageName,
    this.matchRank = 0,
  });

  final String id;
  final String displayName;
  final String breweryName;
  final String familyNameEnglish;
  final String? familyNamePortuguese;
  final String? styleNameEnglish;
  final String? styleNamePortuguese;
  final String countryCode;
  final String countryNameEnglish;
  final String? countryNamePortuguese;
  final double abv;
  final String? imageName;
  final int matchRank;

  /// Style if the beer has one, otherwise its family (R-CAT-43).
  String classification(String language) {
    final style = styleNameEnglish;
    if (style != null && style.isNotEmpty) {
      return catalogName(
        english: style,
        portuguese: styleNamePortuguese,
        language: language,
      );
    }
    return catalogName(
      english: familyNameEnglish,
      portuguese: familyNamePortuguese,
      language: language,
    );
  }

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
    breweryName,
    familyNameEnglish,
    familyNamePortuguese,
    styleNameEnglish,
    styleNamePortuguese,
    countryCode,
    countryNameEnglish,
    countryNamePortuguese,
    abv,
    imageName,
    matchRank,
  ];
}

/// One page of verified beers, and how many verified beers there are.
class CatalogBeerPage extends Equatable {
  const new({
    required this.beers,
    required this.totalCount,
    required this.hasMore,
  });

  final List<CatalogBeer> beers;
  final int totalCount;
  final bool hasMore;

  @override
  List<Object?> get props => [beers, totalCount, hasMore];
}
