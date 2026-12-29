import 'dart:io';

import 'package:test/test.dart';

import '../bump_version.dart';

void main() {
  late Directory root;

  setUp(() {
    root = Directory.systemTemp.createTempSync('bump_version_');
    _writeApps(root, '0.4.3+7');
    _write(root, 'CHANGELOG.md', _english);
    _write(root, 'CHANGELOG.pt.md', _portuguese);
  });

  tearDown(() {
    root.deleteSync(recursive: true);
  });

  group('the next version', () {
    test('patch raises the last number', () {
      expect(nextVersion('0.4.3', ['patch']), '0.4.4');
    });

    test('minor-version raises the second number', () {
      expect(nextVersion('0.4.3', ['minor-version']), '0.5.0');
    });

    test('major-version raises the first number', () {
      expect(nextVersion('0.8.2', ['major-version']), '1.0.0');
    });

    test('several labels give one version, from the highest', () {
      expect(nextVersion('0.4.3', ['patch', 'minor-version']), '0.5.0');
      expect(
        nextVersion('0.4.3', ['patch', 'major-version', 'minor-version']),
        '1.0.0',
      );
      expect(nextVersion('0.4.3', ['internal', 'patch', 'patch']), '0.4.4');
    });

    test('documentation and internal leave the version as it is', () {
      expect(nextVersion('0.4.3', ['documentation']), '0.4.3');
      expect(nextVersion('0.4.3', ['internal', 'documentation']), '0.4.3');
      expect(nextVersion('0.4.3', []), '0.4.3');
    });
  });

  test(
    'both apps get the same version, and the build number goes up by one',
    () {
      final version = bumpVersion(
        root,
        lastTag: 'v0.4.3',
        labels: ['minor-version'],
        date: '2027-02-10',
      );

      expect(version, '0.5.0');
      for (final app in ['hoppd', 'backoffice']) {
        expect(
          _read(root, 'apps/$app/pubspec.yaml'),
          'name: $app\nversion: 0.5.0+8\n\nenvironment:\n  sdk: ^3.13.4\n',
        );
      }
    },
  );

  test('both changelogs move the unreleased entries to the dated version', () {
    bumpVersion(
      root,
      lastTag: 'v0.4.3',
      labels: ['minor-version'],
      date: '2027-02-10',
    );

    expect(
      _read(root, 'CHANGELOG.md'),
      '# Changelog\n\n## [Unreleased]\n\n'
      '## [0.5.0] - 2027-02-10\n\n- Two.\n- One.\n\n'
      '## [0.4.3] - 2027-02-01\n\n- Zero.\n',
    );
    expect(
      _read(root, 'CHANGELOG.pt.md'),
      '# Registo\n\n## [Unreleased]\n\n'
      '## [0.5.0] - 2027-02-10\n\n- Dois.\n- Um.\n\n'
      '## [0.4.3] - 2027-02-01\n\n- Nada.\n',
    );
  });

  test('a version with nothing for Users says so in each language', () {
    _write(
      root,
      'CHANGELOG.md',
      '# Changelog\n\n## [Unreleased]\n\n## [0.4.3] - 2027-02-01\n\n- Zero.\n',
    );
    _write(root, 'CHANGELOG.pt.md', '# Registo\n\n## [Unreleased]\n');

    bumpVersion(root, lastTag: 'v0.4.3', labels: ['patch'], date: '2027-02-10');

    expect(
      _read(root, 'CHANGELOG.md'),
      '# Changelog\n\n## [Unreleased]\n\n'
      '## [0.4.4] - 2027-02-10\n\n- Nothing that Users would notice.\n\n'
      '## [0.4.3] - 2027-02-01\n\n- Zero.\n',
    );
    expect(
      _read(root, 'CHANGELOG.pt.md'),
      '# Registo\n\n## [Unreleased]\n\n'
      '## [0.4.4] - 2027-02-10\n\n- Nada que quem usa o Hoppd note.\n',
    );
  });

  test('running again with the new version in the files does not raise it', () {
    String? run() => bumpVersion(
      root,
      lastTag: 'v0.4.3',
      labels: ['minor-version'],
      date: '2027-02-10',
    );
    run();
    final english = _read(root, 'CHANGELOG.md');
    final portuguese = _read(root, 'CHANGELOG.pt.md');

    expect(run(), '0.5.0');

    expect(_read(root, 'apps/hoppd/pubspec.yaml'), contains('0.5.0+8'));
    expect(_read(root, 'apps/backoffice/pubspec.yaml'), contains('0.5.0+8'));
    expect(_read(root, 'CHANGELOG.md'), english);
    expect(_read(root, 'CHANGELOG.pt.md'), portuguese);
  });

  test('documentation and internal change no file and give no version', () {
    final version = bumpVersion(
      root,
      lastTag: 'v0.4.3',
      labels: ['documentation', 'internal'],
      date: '2027-02-10',
    );

    expect(version, isNull);
    expect(_read(root, 'apps/hoppd/pubspec.yaml'), contains('0.4.3+7'));
    expect(_read(root, 'CHANGELOG.md'), _english);
    expect(_read(root, 'CHANGELOG.pt.md'), _portuguese);
  });

  test('the first version, with no tag, stays 0.1.0', () {
    _writeApps(root, '0.1.0+1');
    _write(root, 'CHANGELOG.md', '# Changelog\n\n## [Unreleased]\n\n- One.\n');
    _write(root, 'CHANGELOG.pt.md', '# Registo\n\n## [Unreleased]\n\n- Um.\n');

    final version = bumpVersion(
      root,
      lastTag: null,
      labels: ['minor-version'],
      date: '2026-12-29',
    );

    expect(version, '0.1.0');
    expect(_read(root, 'apps/hoppd/pubspec.yaml'), contains('0.1.0+1\n'));
    expect(_read(root, 'apps/backoffice/pubspec.yaml'), contains('0.1.0+1\n'));
    expect(
      _read(root, 'CHANGELOG.md'),
      '# Changelog\n\n## [Unreleased]\n\n## [0.1.0] - 2026-12-29\n\n- One.\n',
    );
    expect(
      _read(root, 'CHANGELOG.pt.md'),
      '# Registo\n\n## [Unreleased]\n\n## [0.1.0] - 2026-12-29\n\n- Um.\n',
    );
  });

  test('a changelog without Unreleased stops it before any file changes', () {
    _write(root, 'CHANGELOG.pt.md', '# Registo\n');

    expect(
      () => bumpVersion(
        root,
        lastTag: 'v0.4.3',
        labels: ['patch'],
        date: '2027-02-10',
      ),
      throwsFormatException,
    );

    expect(_read(root, 'apps/hoppd/pubspec.yaml'), contains('0.4.3+7'));
    expect(_read(root, 'CHANGELOG.md'), _english);
  });
}

const _english =
    '# Changelog\n\n## [Unreleased]\n\n- Two.\n- One.\n\n'
    '## [0.4.3] - 2027-02-01\n\n- Zero.\n';

const _portuguese =
    '# Registo\n\n## [Unreleased]\n\n- Dois.\n- Um.\n\n'
    '## [0.4.3] - 2027-02-01\n\n- Nada.\n';

void _writeApps(Directory root, String version) {
  for (final app in ['hoppd', 'backoffice']) {
    _write(
      root,
      'apps/$app/pubspec.yaml',
      'name: $app\nversion: $version\n\nenvironment:\n  sdk: ^3.13.4\n',
    );
  }
}

String _read(Directory root, String path) =>
    File('${root.path}/$path').readAsStringSync();

void _write(Directory root, String path, String content) {
  File('${root.path}/$path')
    ..createSync(recursive: true)
    ..writeAsStringSync(content);
}
