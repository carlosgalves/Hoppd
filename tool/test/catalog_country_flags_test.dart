import 'dart:io';

import 'package:test/test.dart';

void main() {
  test('every country in the Catalog migration has a flag', () {
    final root = _repositoryRoot();
    final sql = File(
      '${root.path}/supabase/migrations/20261228230100_add_catalog_reference_data.sql',
    ).readAsStringSync();
    final codes = RegExp(r"\('([A-Z]{2})',")
        .allMatches(sql)
        .map((match) => match.group(1)!.toLowerCase())
        .toList();

    expect(codes, hasLength(249));
    for (final code in codes) {
      expect(
        File(
          '${root.path}/packages/design_system/assets/flags/country/$code.svg',
        ).existsSync(),
        isTrue,
        reason: 'missing flag for $code',
      );
    }
  });
}

Directory _repositoryRoot() {
  var directory = Directory.current;
  while (true) {
    if (File('${directory.path}/pubspec.yaml').existsSync() &&
        Directory('${directory.path}/supabase').existsSync()) {
      return directory;
    }
    final parent = directory.parent;
    if (parent.path == directory.path) {
      throw StateError('Could not find the repository root');
    }
    directory = parent;
  }
}
