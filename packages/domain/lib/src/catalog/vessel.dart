import 'package:domain/src/catalog/localized_text.dart';
import 'package:equatable/equatable.dart';

/// What a beer can be drunk from, and whether one beer comes in it.
class Vessel extends Equatable {
  const new({
    required this.id,
    required this.nameEnglish,
    this.namePortuguese,
    this.beerComesInIt = false,
  });

  final String id;
  final String nameEnglish;
  final String? namePortuguese;
  final bool beerComesInIt;

  /// The name in the reader's language (R-CAT-05).
  String name(String language) {
    return catalogName(
      english: nameEnglish,
      portuguese: namePortuguese,
      language: language,
    );
  }

  @override
  List<Object?> get props => [id, nameEnglish, namePortuguese, beerComesInIt];
}

/// All vessels, those the beer comes in first (R-RAT-11). Both parts keep the
/// order they are given in.
List<Vessel> vesselsToChoose(List<Vessel> vessels) {
  return [
    ...vessels.where((vessel) => vessel.beerComesInIt),
    ...vessels.where((vessel) => !vessel.beerComesInIt),
  ];
}
