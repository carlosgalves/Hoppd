import 'dart:io';

import 'package:test/test.dart';

import '../check_changelogs.dart';

void main() {
  late Directory root;

  setUp(() {
    root = Directory.systemTemp.createTempSync('check_changelogs_');
  });

  tearDown(() {
    root.deleteSync(recursive: true);
  });

  test('the same versions and entry counts pass', () {
    _write(
      root,
      'CHANGELOG.md',
      '# Changelog\n\n## [Unreleased]\n\n- One.\n- Two.\n\n## [0.1.0] - 2026-12-28\n\n- First.\n',
    );
    _write(
      root,
      'CHANGELOG.pt.md',
      '# Registo\n\n## [Unreleased]\n\n- Um.\n- Dois.\n\n## [0.1.0] - 2026-12-28\n\n- Primeiro.\n',
    );

    expect(findChangelogMismatches(root), isEmpty);
  });

  test('different versions are found', () {
    _write(
      root,
      'CHANGELOG.md',
      '## [Unreleased]\n\n- One.\n\n## [0.2.0] - 2026-12-28\n\n- Two.\n',
    );
    _write(root, 'CHANGELOG.pt.md', '## [Unreleased]\n\n- Um.\n');

    expect(
      findChangelogMismatches(root),
      contains('versions differ: 0.2.0 is only in CHANGELOG.md'),
    );
  });

  test('different entry counts are found', () {
    _write(root, 'CHANGELOG.md', '## [Unreleased]\n\n- One.\n- Two.\n');
    _write(root, 'CHANGELOG.pt.md', '## [Unreleased]\n\n- Um.\n');

    expect(
      findChangelogMismatches(root),
      contains('Unreleased: CHANGELOG.md has 2 entries, CHANGELOG.pt.md has 1'),
    );
  });
}

void _write(Directory root, String path, String text) {
  File('${root.path}/$path').writeAsStringSync(text);
}
