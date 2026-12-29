import 'package:domain/catalog.dart';
import 'package:test/test.dart';

void main() {
  test(
    'R-CAT-51: until chosen, narrow windows show a list and wide ones a grid',
    () {
      expect(
        catalogViewOrDefault(chosen: null, isWide: false),
        CatalogView.list,
      );
      expect(
        catalogViewOrDefault(chosen: null, isWide: true),
        CatalogView.grid,
      );
    },
  );

  test('R-CAT-51: a saved choice is used at every width', () {
    expect(
      catalogViewOrDefault(chosen: CatalogView.grid, isWide: false),
      CatalogView.grid,
    );
    expect(
      catalogViewOrDefault(chosen: CatalogView.list, isWide: true),
      CatalogView.list,
    );
  });
}
