import 'dart:io';

import 'package:test/test.dart';

import '../check_links.dart';

void main() {
  late Directory root;

  setUp(() {
    root = Directory.systemTemp.createTempSync('check_links_');
    Process.runSync('git', ['init'], workingDirectory: root.path);
  });

  tearDown(() {
    root.deleteSync(recursive: true);
  });

  test('a link to a missing file is broken', () {
    _write(root, 'a.md', '[b](nope.md) and [`c`](gone.md "Title")\n');

    expect(findBrokenLinks(root), ['a.md: gone.md', 'a.md: nope.md']);
  });

  test('links to files with spaces and parentheses work', () {
    _write(root, 'my file.md', '');
    _write(root, 'x(1).md', '');
    _write(root, 'a.md', '[b](my%20file.md#part) [c](x(1).md)\n');

    expect(findBrokenLinks(root), isEmpty);
  });

  test('links with a scheme are left out', () {
    _write(root, 'a.md', '[b](tel:1) [c](https://example.com)\n');

    expect(findBrokenLinks(root), isEmpty);
  });

  test('links in code are left out, and the ones after it are read', () {
    _write(
      root,
      'a.md',
      '`[b](one.md)`\n\n```md\n[c](two.md)\n```\n\n[d](three.md)\n',
    );

    expect(findBrokenLinks(root), ['a.md: three.md']);
  });

  test('files that Git ignores are left out', () {
    _write(root, '.gitignore', 'clone/\n');
    _write(root, 'clone/a.md', '[b](nope.md)\n');

    expect(findBrokenLinks(root), isEmpty);
  });

  for (final item in ['-', '1.', '> *']) {
    test('links after a code block in a list item "$item" are read', () {
      _write(root, 'a.md', '$item ```md\n  [b](one.md)\n  ```\n[c](two.md)\n');

      expect(findBrokenLinks(root), ['a.md: two.md']);
    });
  }

  test('a link to a file that Git ignores is broken', () {
    _write(root, '.gitignore', 'ignored.md\nclone/\n');
    _write(root, 'ignored.md', '');
    _write(root, 'clone/b.md', '');
    _write(root, 'a.md', '[b](ignored.md) [c](clone/)\n');

    expect(findBrokenLinks(root), ['a.md: clone/', 'a.md: ignored.md']);
  });

  test('links to folders and to the repository itself work', () {
    _write(root, 'docs/guide/b.md', '[c](../) [d](../..) [e](/x)\n');
    _write(root, 'docs/guide/x', '');
    _write(root, 'a.md', '[b](docs/guide/) [c](./docs)\n');

    expect(findBrokenLinks(root), isEmpty);
  });
}

void _write(Directory root, String relativePath, String contents) {
  final file = File('${root.path}/$relativePath');
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(contents);
}
