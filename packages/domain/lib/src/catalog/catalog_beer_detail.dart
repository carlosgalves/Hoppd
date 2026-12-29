import 'package:domain/src/catalog/localized_text.dart';
import 'package:equatable/equatable.dart';

/// A brewery named on a beer's page. Names stay as stored (R-CAT-07).
class CatalogBreweryName extends Equatable {
  const new({required this.id, required this.displayName});

  final String id;
  final String displayName;

  @override
  List<Object?> get props => [id, displayName];
}

/// A vessel or property tag, with both names so the page can localise them.
class CatalogNamedDetail extends Equatable {
  const new({required this.nameEnglish, this.namePortuguese});

  final String nameEnglish;
  final String? namePortuguese;

  /// The name in the reader's language (R-CAT-05).
  String name(String language) {
    return catalogName(
      english: nameEnglish,
      portuguese: namePortuguese,
      language: language,
    );
  }

  @override
  List<Object?> get props => [nameEnglish, namePortuguese];
}

/// One verified beer, with everything its page shows except ratings.
class CatalogBeerDetail extends Equatable {
  const new({
    required this.id,
    required this.displayName,
    required this.brewery,
    required this.familyNameEnglish,
    required this.countryCode,
    required this.countryNameEnglish,
    required this.abv,
    this.originalName,
    this.collaborators = const [],
    this.familyNamePortuguese,
    this.styleNameEnglish,
    this.styleNamePortuguese,
    this.countryNamePortuguese,
    this.ibu,
    this.vessels = const [],
    this.propertyTags = const [],
    this.descriptionEnglish,
    this.descriptionPortuguese,
    this.imageName,
  });

  final String id;
  final String displayName;
  final String? originalName;
  final CatalogBreweryName brewery;
  final List<CatalogBreweryName> collaborators;
  final String familyNameEnglish;
  final String? familyNamePortuguese;
  final String? styleNameEnglish;
  final String? styleNamePortuguese;
  final String countryCode;
  final String countryNameEnglish;
  final String? countryNamePortuguese;
  final double abv;
  final double? ibu;
  final List<CatalogNamedDetail> vessels;
  final List<CatalogNamedDetail> propertyTags;
  final String? descriptionEnglish;
  final String? descriptionPortuguese;
  final String? imageName;

  /// The beer's main family (R-CAT-43).
  String familyName(String language) {
    return catalogName(
      english: familyNameEnglish,
      portuguese: familyNamePortuguese,
      language: language,
    );
  }

  /// The style, if the beer has one.
  String? styleName(String language) {
    final style = styleNameEnglish;
    if (style == null || style.isEmpty) return null;
    return catalogName(
      english: style,
      portuguese: styleNamePortuguese,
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

  /// Description in the reader's language, then English, then whichever exists
  /// (R-CAT-08).
  String? description(String language) {
    return catalogDescription(
      english: descriptionEnglish,
      portuguese: descriptionPortuguese,
      language: language,
    );
  }

  @override
  List<Object?> get props => [
    id,
    displayName,
    originalName,
    brewery,
    collaborators,
    familyNameEnglish,
    familyNamePortuguese,
    styleNameEnglish,
    styleNamePortuguese,
    countryCode,
    countryNameEnglish,
    countryNamePortuguese,
    abv,
    ibu,
    vessels,
    propertyTags,
    descriptionEnglish,
    descriptionPortuguese,
    imageName,
  ];
}
