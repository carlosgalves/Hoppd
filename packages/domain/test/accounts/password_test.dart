import 'package:domain/accounts.dart';
import 'package:test/test.dart';

void main() {
  test('R-ACC-08: a password of 8 or 64 characters is accepted', () {
    expect(Password.check('a' * 8), isA<Password>());
    expect(Password.check('a' * 64), isA<Password>());
    expect(Password.check('pass word'), isA<Password>());
  });

  test('R-ACC-08: a password of 7 characters is refused', () {
    expect(Password.check('a' * 7), const PasswordNotAllowed());
  });

  test('R-ACC-08: a password of 65 characters is refused', () {
    expect(Password.check('a' * 65), const PasswordNotAllowed());
  });
}
