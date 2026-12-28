import 'dart:io';

import 'package:test/test.dart';

import '../check_coverage.dart';

void main() {
  const beer = 'packages/domain/lib/src/catalog/beer.dart';
  const rating = 'packages/domain/lib/src/ratings/rating.dart';
  late Directory folder;
  late File lcov;

  setUp(() {
    folder = Directory.systemTemp.createTempSync('check_coverage_');
    lcov = File('${folder.path}/domain.info')
      ..writeAsStringSync('SF:$beer\nDA:3,1\nDA:4,0\nend_of_record\n');
  });

  tearDown(() {
    folder.deleteSync(recursive: true);
  });

  test("NFR-40: changed lines that can't run don't count", () {
    final report = readCoverage(
      [lcov],
      changedLines: {
        beer: {1, 2, 3},
      },
    );

    expect(report.newDomainPercent, 100);
  });

  test('NFR-40: changed lines that no test runs count', () {
    final report = readCoverage(
      [lcov],
      changedLines: {
        beer: {3, 4},
      },
    );

    expect(report.newDomainPercent, 50);
  });

  test('NFR-39: a file that no test loads gets a warning', () {
    final report = readCoverage([lcov], sourceFiles: [beer, rating]);

    expect(report.warnings, contains(contains(rating)));
    expect(report.warnings, isNot(contains(contains(beer))));
  });

  test('NFR-39: an entry point that no test loads gets no warning', () {
    final report = readCoverage(
      [lcov],
      sourceFiles: [
        'apps/backoffice/lib/main.dart',
        'apps/hoppd/lib/main_android.dart',
        'apps/hoppd/lib/app/router.dart',
      ],
    );

    expect(report.warnings, contains(contains('router.dart')));
    expect(report.warnings, isNot(contains(contains('lib/main'))));
  });
}
