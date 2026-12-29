import 'package:domain/catalog.dart';
import 'package:test/test.dart';

Vessel _vessel(String name, {bool beerComesInIt = false, String? portuguese}) {
  return Vessel(
    id: name.toLowerCase(),
    nameEnglish: name,
    namePortuguese: portuguese,
    beerComesInIt: beerComesInIt,
  );
}

void main() {
  test("R-RAT-11: the vessels the beer comes in are first, then the others, each in the Catalog's order", () {
    final vessels = vesselsToChoose([
      _vessel('Bottle'),
      _vessel('Can', beerComesInIt: true),
      _vessel('Draft', beerComesInIt: true),
      _vessel('Growler'),
    ]);
    expect(vessels.map((vessel) => vessel.nameEnglish), [
      'Can',
      'Draft',
      'Bottle',
      'Growler',
    ]);
  });

  test(
    "R-CAT-05: a vessel's name is in Portuguese, or in English without one",
    () {
      expect(_vessel('Bottle', portuguese: 'Garrafa').name('pt'), 'Garrafa');
      expect(_vessel('Bottle', portuguese: 'Garrafa').name('en'), 'Bottle');
      expect(_vessel('Bottle').name('pt'), 'Bottle');
    },
  );
}
