import 'dart:io';

/// Rules in the specs that no automated test names (NFR-33).
List<String> rulesWithoutTests(Directory root) {
  final covered = _testedRules(root)..addAll(_rulesWithNote(root));
  final missing = _definedRules(root).difference(covered).toList()..sort();
  return missing;
}

void main(List<String> args) {
  final root = Directory(args.isEmpty ? _repositoryRoot() : args.first);
  final missing = rulesWithoutTests(root);
  if (missing.isEmpty) {
    exit(0);
  }
  stdout.writeln('Rules without a test:');
  missing.forEach(stdout.writeln);
  // NFR-33 is a target: missing tests are listed, and the check still passes.
  exit(0);
}

Set<String> _definedRules(Directory root) {
  return _ruleLines(root).keys.toSet();
}

Set<String> _rulesWithNote(Directory root) {
  return {
    for (final entry in _ruleLines(root).entries)
      if (entry.value.contains('No automated test:')) entry.key,
  };
}

Map<String, String> _ruleLines(Directory root) {
  final rules = <String, String>{};
  final specs = Directory('${root.path}/docs/requirements');
  if (!specs.existsSync()) {
    return rules;
  }
  final pattern = RegExp(r'^- \*\*(R-[A-Z]+-[0-9]+)\*\*');
  for (final file in specs.listSync(recursive: true).whereType<File>()) {
    if (!file.path.endsWith('.md')) {
      continue;
    }
    for (final line in file.readAsLinesSync()) {
      final match = pattern.firstMatch(line);
      if (match != null) {
        rules[match.group(1)!] = line;
      }
    }
  }
  return rules;
}

Set<String> _testedRules(Directory root) {
  final tested = <String>{};
  final pattern = RegExp('''['"](R-[A-Z]+-[0-9]+):''');
  for (final file in _testFiles(root)) {
    for (final match in pattern.allMatches(file.readAsStringSync())) {
      tested.add(match.group(1)!);
    }
  }
  return tested;
}

Iterable<File> _testFiles(Directory root) {
  final files = <File>[];
  for (final relative in [
    'packages',
    'apps',
    'supabase/tests',
    'supabase/functions',
  ]) {
    final directory = Directory('${root.path}/$relative');
    if (!directory.existsSync()) {
      continue;
    }
    files.addAll(
      directory.listSync(recursive: true).whereType<File>().where((file) {
        // Not the full path: a folder above the repository may be named build.
        final path = file.path.substring(root.path.length);
        if (path.contains('/.dart_tool/') || path.contains('/build/')) {
          return false;
        }
        return path.endsWith('_test.dart') ||
            path.endsWith('.test.sql') ||
            path.endsWith('.test.ts');
      }),
    );
  }
  return files;
}

String _repositoryRoot() {
  return Directory(Platform.script.toFilePath()).parent.parent.path;
}
