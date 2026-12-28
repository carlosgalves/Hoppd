import 'package:test/test.dart';

import '../check_migrations.dart';

void main() {
  test('migrations that are applied are no difference', () {
    expect(
      findMigrationDifferences('{"migrations":[{"local":"1","remote":"1"}]}'),
      isEmpty,
    );
  });

  test('a migration that is not applied is listed', () {
    expect(
      findMigrationDifferences('{"migrations":[{"local":"2","remote":""}]}'),
      ['2 is not applied'],
    );
  });

  test('a migration of another branch is listed', () {
    expect(
      findMigrationDifferences('{"migrations":[{"local":"","remote":"3"}]}'),
      ['3 is applied, but is not in this branch'],
    );
  });

  test('output without migrations is an error', () {
    expect(() => findMigrationDifferences('{}'), throwsFormatException);
  });
}
