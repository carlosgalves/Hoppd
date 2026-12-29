import 'package:domain/catalog.dart';
import 'package:test/test.dart';

CatalogBeerDetail _beer({
  String? familyPortuguese = 'Lager clara',
  String? styleEnglish = 'Pilsner',
  String? stylePortuguese = 'Pilsner',
  String? countryPortuguese = 'Portugal',
  String? descriptionEnglish = 'A dry pilsner.',
  String? descriptionPortuguese = 'Uma pilsner seca.',
  List<CatalogNamedDetail> vessels = const [
    CatalogNamedDetail(nameEnglish: 'Bottle', namePortuguese: 'Garrafa'),
  ],
  List<CatalogNamedDetail> tags = const [
    CatalogNamedDetail(
      nameEnglish: 'Unfiltered',
      namePortuguese: 'Não filtrada',
    ),
  ],
}) {
  return CatalogBeerDetail(
    id: 'beer-1',
    displayName: 'Pier Pils',
    originalName: 'Pier Original',
    brewery: const CatalogBreweryName(
      id: 'brewery-1',
      displayName: 'North Pier Brewing',
    ),
    familyNameEnglish: 'Pale Lager',
    familyNamePortuguese: familyPortuguese,
    styleNameEnglish: styleEnglish,
    styleNamePortuguese: stylePortuguese,
    countryCode: 'PT',
    countryNameEnglish: 'Portugal',
    countryNamePortuguese: countryPortuguese,
    abv: 5.2,
    vessels: vessels,
    propertyTags: tags,
    descriptionEnglish: descriptionEnglish,
    descriptionPortuguese: descriptionPortuguese,
  );
}

void main() {
  test('R-CAT-05: a family, style, vessel, tag or country shows its pt-PT name when it exists', () {
    final beer = _beer();
    expect(beer.familyName('pt-PT'), 'Lager clara');
    expect(beer.styleName('pt-PT'), 'Pilsner');
    expect(beer.countryName('pt'), 'Portugal');
    expect(beer.vessels.single.name('pt-PT'), 'Garrafa');
    expect(beer.propertyTags.single.name('pt-PT'), 'Não filtrada');

    final englishOnly = _beer(
      familyPortuguese: null,
      stylePortuguese: null,
      countryPortuguese: null,
      vessels: const [CatalogNamedDetail(nameEnglish: 'Bottle')],
      tags: const [CatalogNamedDetail(nameEnglish: 'Unfiltered')],
    );
    expect(englishOnly.familyName('pt-PT'), 'Pale Lager');
    expect(englishOnly.styleName('pt-PT'), 'Pilsner');
    expect(englishOnly.countryName('pt-PT'), 'Portugal');
    expect(englishOnly.vessels.single.name('pt-PT'), 'Bottle');
    expect(englishOnly.propertyTags.single.name('pt-PT'), 'Unfiltered');
  });

  test('R-CAT-08: the description falls back to English, and then to the language that exists', () {
    expect(_beer().description('en'), 'A dry pilsner.');
    expect(_beer().description('pt-PT'), 'Uma pilsner seca.');
    expect(
      _beer(descriptionEnglish: null).description('en'),
      'Uma pilsner seca.',
    );
    expect(
      _beer(descriptionPortuguese: null).description('pt-PT'),
      'A dry pilsner.',
    );
    expect(
      _beer(
        descriptionEnglish: null,
        descriptionPortuguese: null,
      ).description('en'),
      isNull,
    );
  });

  test('R-CAT-43: the page shows only the main family', () {
    final beer = _beer();
    expect(beer.familyName('en'), 'Pale Lager');
    expect(beer.styleName('en'), 'Pilsner');
    expect(
      _beer(styleEnglish: null, stylePortuguese: null).styleName('en'),
      isNull,
    );
  });
}
