import 'dart:convert';
import 'dart:io';

/// Translation keys that exist in only one of the two language files (NFR-28).
List<String> findMissingTranslationKeys(Directory root) {
  final english = _keys(File('${root.path}/apps/hoppd/lib/l10n/app_en.arb'));
  final portuguese = _keys(File('${root.path}/apps/hoppd/lib/l10n/app_pt.arb'));
  final missing = english
      .difference(portuguese)
      .union(portuguese.difference(english));
  return missing.toList()..sort();
}

void main(List<String> args) {
  final root = Directory(args.isEmpty ? _repositoryRoot() : args.first);
  final missing = findMissingTranslationKeys(root);
  if (missing.isEmpty) {
    exit(0);
  }
  stderr.writeln('Translation keys differ:');
  missing.forEach(stderr.writeln);
  exit(1);
}

Set<String> _keys(File file) {
  final json = jsonDecode(file.readAsStringSync()) as Map;
  return json.keys.cast<String>().where((key) => !key.startsWith('@')).toSet();
}

String _repositoryRoot() {
  return Directory(Platform.script.toFilePath()).parent.parent.path;
}
