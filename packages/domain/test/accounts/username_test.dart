import 'package:domain/accounts.dart';
import 'package:test/test.dart';

void main() {
  test('R-ACC-05: a username of 5 to 20 allowed characters is accepted', () {
    expect(Username.check('a1234'), isA<Username>());
    expect(Username.check('a${'b' * 19}'), isA<Username>());
    expect(Username.check('A_name.1'), isA<Username>());
  });

  test('R-ACC-05: a username of 4 characters is refused', () {
    expect(Username.check('abcd'), const UsernameNotAllowed());
  });

  test('R-ACC-05: a username of 21 characters is refused', () {
    expect(Username.check('a${'b' * 20}'), const UsernameNotAllowed());
  });

  test('R-ACC-05: a username that starts with a symbol is refused', () {
    expect(Username.check('_name'), const UsernameNotAllowed());
    expect(Username.check('.name'), const UsernameNotAllowed());
  });

  test('R-ACC-05: other characters are refused', () {
    expect(Username.check('bad name'), const UsernameNotAllowed());
    expect(Username.check('naïve1'), const UsernameNotAllowed());
    expect(Username.check('name!'), const UsernameNotAllowed());
  });

  test('R-ACC-32: admin and hoppd are refused, ignoring case', () {
    expect(Username.check('admin'), const UsernameNotAllowed());
    expect(Username.check('Hoppd'), const UsernameNotAllowed());
  });

  test('R-ACC-05: the username is kept as it was typed', () {
    final username = Username.check('Ana_Porto');
    expect(username, isA<Username>());
    expect((username as Username).value, 'Ana_Porto');
  });
}
