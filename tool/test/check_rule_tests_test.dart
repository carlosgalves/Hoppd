import 'dart:io';

import 'package:test/test.dart';

import '../check_rule_tests.dart';

void main() {
  late Directory root;

  setUp(() {
    root = Directory.systemTemp.createTempSync('check_rule_tests_');
  });

  tearDown(() {
    if (root.existsSync()) {
      root.deleteSync(recursive: true);
    }
  });

  test('NFR-33: a rule without a test is listed', () {
    _write(
      root,
      'docs/requirements/catalog/README.md',
      '- **R-CAT-01** Beers are classified in two levels.\n',
    );

    expect(rulesWithoutTests(root), ['R-CAT-01']);
  });

  test('NFR-33: a rule named at the start of a test is not listed', () {
    _write(
      root,
      'docs/requirements/catalog/README.md',
      '- **R-CAT-01** Beers are classified in two levels.\n'
          '- **R-CAT-02** A beer has exactly one family.\n',
    );
    _write(
      root,
      'packages/domain/test/catalog/beer_test.dart',
      'void main() {\n'
          "  test('R-CAT-01: beers have a family and a style', () {});\n"
          '}\n',
    );

    expect(rulesWithoutTests(root), ['R-CAT-02']);
  });

  test(
    'NFR-33: a mention of the ID that is not the test name does not count',
    () {
      _write(
        root,
        'docs/requirements/catalog/README.md',
        '- **R-CAT-01** Beers are classified in two levels.\n',
      );
      _write(
        root,
        'packages/domain/test/catalog/beer_test.dart',
        'void main() {\n'
            "  test('classifies beers', () {\n"
            '    // R-CAT-01\n'
            '  });\n'
            '}\n',
      );

      expect(rulesWithoutTests(root), ['R-CAT-01']);
    },
  );

  test('NFR-33: a note saying why there is no test covers the rule', () {
    _write(
      root,
      'docs/requirements/catalog/README.md',
      '- **R-CAT-07** Beer and brewery names are never translated. '
          'No automated test: there is nothing to run.\n',
    );

    expect(rulesWithoutTests(root), isEmpty);
  });

  test('NFR-33: a rule mentioned in a use case is not a definition', () {
    _write(
      root,
      'docs/requirements/catalog/README.md',
      '- **R-CAT-01** Beers are classified in two levels.\n',
    );
    _write(
      root,
      'docs/requirements/catalog/use-cases/UC-CAT-01-find-beers.md',
      '- **Rules:** R-CAT-01, R-CAT-32\n',
    );
    _write(
      root,
      'packages/domain/test/catalog/beer_test.dart',
      'void main() {\n'
          "  test('R-CAT-01: beers have a family and a style', () {});\n"
          '}\n',
    );

    expect(rulesWithoutTests(root), isEmpty);
  });

  test('NFR-33: an Edge Function test can name the rule', () {
    _write(
      root,
      'docs/requirements/accounts/README.md',
      '- **R-ACC-09** Signing up with email in the web app requires a CAPTCHA.\n',
    );
    _write(
      root,
      'supabase/functions/sign_up/index.test.ts',
      'Deno.test("R-ACC-09: a missing CAPTCHA is refused on the web", () {});\n',
    );

    expect(rulesWithoutTests(root), isEmpty);
  });

  test('NFR-33: a database test can name the rule', () {
    _write(
      root,
      'docs/requirements/catalog/README.md',
      '- **R-CAT-02** A beer has exactly one family.\n',
    );
    _write(
      root,
      'supabase/tests/catalog/family.test.sql',
      'select is(\n'
          '  true,\n'
          '  true,\n'
          "  'R-CAT-02: a beer has exactly one family'\n"
          ');\n',
    );

    expect(rulesWithoutTests(root), isEmpty);
  });

  test('NFR-33: tests in a repository in a folder named build count', () {
    final nested = Directory('${root.path}/build/Hoppd');
    _write(
      nested,
      'docs/requirements/catalog/README.md',
      '- **R-CAT-01** Beers are classified in two levels.\n',
    );
    _write(
      nested,
      'packages/domain/test/catalog/beer_test.dart',
      "void main() => test('R-CAT-01: beers have a family', () {});\n",
    );

    expect(rulesWithoutTests(nested), isEmpty);
  });
}

void _write(Directory root, String relativePath, String contents) {
  final file = File('${root.path}/$relativePath');
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(contents);
}
