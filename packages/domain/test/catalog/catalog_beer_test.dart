import 'package:domain/catalog.dart';
import 'package:test/test.dart';

CatalogBeer _beer({
  String? styleEnglish,
  String? stylePortuguese,
  String familyEnglish = 'Pale Lager',
  String? familyPortuguese = 'Lager clara',
  String countryEnglish = 'Portugal',
  String? countryPortuguese = 'Portugal',
}) {
  return CatalogBeer(
    id: 'beer-1',
    displayName: 'Pier Pils',
    breweryName: 'North Pier Brewing',
    familyNameEnglish: familyEnglish,
    familyNamePortuguese: familyPortuguese,
    styleNameEnglish: styleEnglish,
    styleNamePortuguese: stylePortuguese,
    countryCode: 'PT',
    countryNameEnglish: countryEnglish,
    countryNamePortuguese: countryPortuguese,
    abv: 5.2,
  );
}

void main() {
  test(
    'R-CAT-05: a style, family or country shows its pt-PT name when it exists',
    () {
      final withStyle = _beer(
        styleEnglish: 'Pilsner',
        stylePortuguese: 'Pilsner',
        countryPortuguese: 'Portugal',
      );
      expect(withStyle.classification('pt-PT'), 'Pilsner');
      expect(withStyle.countryName('pt-PT'), 'Portugal');

      final familyOnly = _beer();
      expect(familyOnly.classification('pt-PT'), 'Lager clara');
      expect(familyOnly.classification('en'), 'Pale Lager');

      final noPortuguese = _beer(
        familyPortuguese: null,
        countryPortuguese: null,
        countryEnglish: 'Belgium',
      );
      expect(noPortuguese.classification('pt-PT'), 'Pale Lager');
      expect(noPortuguese.countryName('pt'), 'Belgium');
    },
  );

  test('R-CAT-43: a beer without a style is listed under its family', () {
    final beer = _beer();
    expect(beer.classification('en'), 'Pale Lager');
    expect(beer.styleNameEnglish, isNull);
  });

  test('R-CAT-43: a beer with a style is listed under that style', () {
    final beer = _beer(styleEnglish: 'Pilsner', stylePortuguese: 'Pilsner');
    expect(beer.classification('en'), 'Pilsner');
  });

  test('R-CAT-05: a country shows its pt-PT name when it exists', () {
    const brewery = CatalogBrewery(
      id: 'brewery-1',
      displayName: 'North Pier Brewing',
      countryCode: 'DE',
      countryNameEnglish: 'Germany',
      countryNamePortuguese: 'Alemanha',
      beerCount: 1,
    );
    expect(brewery.countryName('pt-PT'), 'Alemanha');
    expect(brewery.countryName('en'), 'Germany');

    const withoutPortuguese = CatalogBrewery(
      id: 'brewery-2',
      displayName: 'Hill Farmhouse',
      countryCode: 'BE',
      countryNameEnglish: 'Belgium',
      beerCount: 1,
    );
    expect(withoutPortuguese.countryName('pt'), 'Belgium');
  });
}
