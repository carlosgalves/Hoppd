import 'package:flutter_test/flutter_test.dart';
import 'package:hoppd/presentation/catalog/beer_numbers.dart';

void main() {
  test('NFR-28: an ABV shows as each language writes it, without needless decimals', () {
    expect(formatAbv(5.2, 'en'), '5.2%');
    expect(formatAbv(5.2, 'pt'), '5,2%');
    expect(formatAbv(4.75, 'pt'), '4,75%');
    expect(formatAbv(5, 'pt'), '5%');
    expect(formatAbv(0, 'pt'), '0%');
  });

  test('NFR-28: an IBU shows as each language writes it, without needless decimals', () {
    expect(formatIbu(32, 'pt'), '32');
    expect(formatIbu(32.5, 'en'), '32.5');
    expect(formatIbu(32.5, 'pt'), '32,5');
    expect(formatIbu(0, 'pt'), '0');
  });
}
