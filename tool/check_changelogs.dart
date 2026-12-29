import 'dart:io';

/// Versions and entry counts that differ between the two changelogs.
List<String> findChangelogMismatches(Directory root) {
  final english = _readChangelog(File('${root.path}/CHANGELOG.md'));
  final portuguese = _readChangelog(File('${root.path}/CHANGELOG.pt.md'));
  final mismatches = <String>[];

  final englishVersions = english.map((section) => section.version).toList();
  final portugueseVersions = portuguese
      .map((section) => section.version)
      .toList();
  for (final version in englishVersions) {
    if (!portugueseVersions.contains(version)) {
      mismatches.add('versions differ: $version is only in CHANGELOG.md');
    }
  }
  for (final version in portugueseVersions) {
    if (!englishVersions.contains(version)) {
      mismatches.add('versions differ: $version is only in CHANGELOG.pt.md');
    }
  }

  final portugueseByVersion = {
    for (final section in portuguese) section.version: section,
  };
  for (final section in english) {
    final other = portugueseByVersion[section.version];
    if (other == null) {
      continue;
    }
    if (section.entries != other.entries) {
      mismatches.add(
        '${section.version}: CHANGELOG.md has ${section.entries} entries, '
        'CHANGELOG.pt.md has ${other.entries}',
      );
    }
  }
  return mismatches;
}

void main(List<String> args) {
  final root = Directory(args.isEmpty ? _repositoryRoot() : args.first);
  final mismatches = findChangelogMismatches(root);
  if (mismatches.isEmpty) {
    exit(0);
  }
  stderr.writeln('Changelogs differ:');
  mismatches.forEach(stderr.writeln);
  exit(1);
}

class _Section {
  const new({required this.version, required this.entries});

  final String version;
  final int entries;
}

List<_Section> _readChangelog(File file) {
  if (!file.existsSync()) {
    return const [];
  }
  final heading = RegExp(r'^## \[([^\]]+)\]');
  final sections = <_Section>[];
  String? version;
  var entries = 0;
  for (final line in file.readAsLinesSync()) {
    final match = heading.firstMatch(line);
    if (match != null) {
      if (version != null) {
        sections.add(_Section(version: version, entries: entries));
      }
      version = match.group(1);
      entries = 0;
    } else if (version != null && line.startsWith('- ')) {
      entries++;
    }
  }
  if (version != null) {
    sections.add(_Section(version: version, entries: entries));
  }
  return sections;
}

String _repositoryRoot() {
  return Directory(Platform.script.toFilePath()).parent.parent.path;
}
