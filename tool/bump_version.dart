import 'dart:io';

const _pubspecs = ['apps/hoppd/pubspec.yaml', 'apps/backoffice/pubspec.yaml'];

/// Each changelog, and its line for a version with nothing for Users.
const _changelogs = {
  'CHANGELOG.md': '- Nothing that Users would notice.',
  'CHANGELOG.pt.md': '- Nada que quem usa o Hoppd note.',
};

final _versionLine = RegExp(
  r'^version: (\d+\.\d+\.\d+)\+(\d+)$',
  multiLine: true,
);

/// The version after [version], from the [labels] of the merged pull requests.
///
/// The highest label counts (ADR 0016). Without one that raises the version,
/// it stays the same.
String nextVersion(String version, Iterable<String> labels) {
  final [major, minor, patch] = version.split('.').map(int.parse).toList();
  if (labels.contains('major-version')) {
    return '${major + 1}.0.0';
  }
  if (labels.contains('minor-version')) {
    return '$major.${minor + 1}.0';
  }
  if (labels.contains('patch')) {
    return '$major.$minor.${patch + 1}';
  }
  return version;
}

/// Raises the version in both apps and both changelogs of [root].
///
/// Returns the version that needs a tag, or null if there is none. A version
/// that is in the files but isn't [lastTag] is kept: it is the first one, or an
/// earlier run didn't finish.
String? bumpVersion(
  Directory root, {
  required String? lastTag,
  required Iterable<String> labels,
  required String date,
}) {
  final match = _versionIn(root, _pubspecs.first);
  final current = match.group(1)!;
  final currentBuild = int.parse(match.group(2)!);
  final hasTag = 'v$current' == lastTag;
  final version = hasTag ? nextVersion(current, labels) : current;
  if (hasTag && version == current) {
    return null;
  }
  final build = hasTag ? currentBuild + 1 : currentBuild;

  // Everything is worked out before writing, so a mistake changes no file.
  final contents = <File, String>{};
  for (final path in _pubspecs) {
    final line = _versionIn(root, path);
    contents[File('${root.path}/$path')] = line.input.replaceRange(
      line.start,
      line.end,
      'version: $version+$build',
    );
  }
  for (final MapEntry(key: path, value: nothing) in _changelogs.entries) {
    final file = File('${root.path}/$path');
    contents[file] = _withVersion(
      file.readAsStringSync(),
      version: version,
      date: date,
      nothing: nothing,
    );
  }
  for (final MapEntry(key: file, value: content) in contents.entries) {
    file.writeAsStringSync(content);
  }
  return version;
}

/// Prints the version that needs a tag, or nothing.
void main(List<String> args) {
  String? date;
  String? lastTag;
  final labels = <String>[];
  for (final arg in args) {
    if (arg.startsWith('--date=')) {
      date = arg.substring('--date='.length);
    } else if (arg.startsWith('--last-tag=')) {
      lastTag = arg.substring('--last-tag='.length);
    } else {
      labels.add(arg);
    }
  }
  if (date == null || !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(date)) {
    stderr.writeln(
      'Usage: dart tool/bump_version.dart --date=<YYYY-MM-DD, in UTC> '
      '[--last-tag=<vX.Y.Z>] [label ...]',
    );
    exit(1);
  }
  final version = bumpVersion(
    Directory(_repositoryRoot()),
    lastTag: lastTag,
    labels: labels,
    date: date,
  );
  if (version != null) {
    stdout.writeln(version);
  }
}

RegExpMatch _versionIn(Directory root, String path) {
  final pubspec = File('${root.path}/$path').readAsStringSync();
  final match = _versionLine.firstMatch(pubspec);
  if (match == null) {
    throw FormatException('$path has no version such as 0.4.3+7');
  }
  return match;
}

/// Moves what is under `Unreleased` in [changelog] to [version].
String _withVersion(
  String changelog, {
  required String version,
  required String date,
  required String nothing,
}) {
  if (changelog.contains('\n## [$version] - ')) {
    return changelog;
  }
  const unreleased = '\n## [Unreleased]\n';
  final heading = changelog.indexOf(unreleased);
  if (heading == -1) {
    throw const FormatException('A changelog has no Unreleased heading');
  }
  final start = heading + unreleased.length;
  final next = changelog.indexOf('\n## [', start);
  final end = next == -1 ? changelog.length : next;
  final entries = changelog.substring(start, end).trim();
  return '${changelog.substring(0, start)}\n'
      '## [$version] - $date\n\n'
      '${entries.isEmpty ? nothing : entries}\n'
      '${changelog.substring(end)}';
}

String _repositoryRoot() {
  return Directory(Platform.script.toFilePath()).parent.parent.path;
}
