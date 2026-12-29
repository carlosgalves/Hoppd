import 'package:data_remote/data_remote.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('R-CAT-06: a beer page row drops aliases', () {
    final beer = catalogBeerDetailFromJson({
      'id': 'beer-3',
      'display_name': 'Shared Saison',
      'original_name': 'Saison Commune',
      'brewery_id': 'brewery-1',
      'brewery_name': 'Hill Farmhouse',
      'collaborators': <Object?>[],
      'family_name_en': 'Belgian Ale',
      'family_name_pt': 'Ale belga',
      'style_name_en': 'Saison',
      'style_name_pt': 'Saison',
      'country_code': 'BE',
      'country_name_en': 'Belgium',
      'country_name_pt': 'Bélgica',
      'abv': 6.1,
      'ibu': 24,
      'vessels': <Object?>[],
      'property_tags': <Object?>[],
      'description_en': 'Brewed together by two farmhouses.',
      'description_pt': null,
      'image_name': null,
      'aliases': ['Farmhouse Twin'],
    });

    expect(beer.displayName, 'Shared Saison');
    expect(beer.originalName, 'Saison Commune');
    expect(beer.displayName, isNot('Farmhouse Twin'));
    expect(beer.originalName, isNot('Farmhouse Twin'));
    expect(beer.descriptionEnglish, isNot(contains('Farmhouse Twin')));
  });
}
