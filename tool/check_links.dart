import 'dart:io';

/// Broken relative links between files in the repository.
List<String> findBrokenLinks(Directory root) {
  final broken = <String>[];
  // The target may hold balanced parentheses, and a title may follow it.
  final link = RegExp(
    r'!?\[[^\]]*\]\(\s*((?:[^()\s]|\((?:[^()\s]|\([^()\s]*\))*\))+)'
    r'''(?:\s+(?:"[^"]*"|'[^']*'|\([^)]*\)))?\s*\)''',
  );
  for (final file in _markdownFiles(root)) {
    final relative = _relativePath(root, file);
    final text = _withoutCode(file.readAsStringSync());
    for (final match in link.allMatches(text)) {
      final href = match.group(1)!;
      if (_ignored(href)) {
        continue;
      }
      final path = _decode(href.split('#').first);
      if (path.isEmpty) {
        continue;
      }
      final target = File('${file.parent.path}/$path');
      final directory = Directory('${file.parent.path}/$path');
      if (!target.existsSync() && !directory.existsSync()) {
        broken.add('$relative: $href');
      }
    }
  }
  broken.sort();
  return broken;
}

void main(List<String> args) {
  final root = Directory(args.isEmpty ? _repositoryRoot() : args.first);
  final broken = findBrokenLinks(root);
  if (broken.isEmpty) {
    exit(0);
  }
  stderr.writeln('Broken links:');
  broken.forEach(stderr.writeln);
  exit(1);
}

bool _ignored(String href) {
  final hasScheme = RegExp('^[a-zA-Z][a-zA-Z0-9+.-]*:').hasMatch(href);
  return hasScheme || href.contains('<');
}

String _decode(String path) {
  // A `%` that encodes nothing is part of the name.
  if (RegExp('%(?![0-9a-fA-F]{2})').hasMatch(path)) {
    return path;
  }
  try {
    return Uri.decodeComponent(path);
  } on FormatException {
    return path;
  }
}

/// Removes code blocks and inline code, where a link is only an example.
String _withoutCode(String text) {
  final fence = RegExp(r'^[\s>]*(`{3,}|~{3,})(.*)$');
  final kept = <String>[];
  String? open;
  for (final line in text.split('\n')) {
    final match = fence.firstMatch(line);
    final marker = match?.group(1);
    final rest = match?.group(2) ?? '';
    if (open != null) {
      if (marker != null && marker.startsWith(open) && rest.trim().isEmpty) {
        open = null;
      }
    } else if (marker != null && !(marker[0] == '`' && rest.contains('`'))) {
      open = marker;
    } else {
      kept.add(line);
      continue;
    }
    // An empty line, so that text around the block isn't joined.
    kept.add('');
  }
  final inlineCode = RegExp(
    r'(?<!`)(`+)(?!`)(?:(?!\n\s*\n)[\s\S])*?(?<!`)\1(?!`)',
  );
  return kept.join('\n').replaceAll(inlineCode, '');
}

/// The Markdown files Git would publish. Ignored folders can hold clones of
/// other repositories.
Iterable<File> _markdownFiles(Directory root) {
  final result = Process.runSync('git', [
    'ls-files',
    '-z',
    '--cached',
    '--others',
    '--exclude-standard',
    '--',
    '*.md',
  ], workingDirectory: root.path);
  if (result.exitCode != 0) {
    throw ProcessException(
      'git',
      const ['ls-files'],
      result.stderr as String,
      result.exitCode,
    );
  }
  return (result.stdout as String)
      .split('\x00')
      .where((path) => path.isNotEmpty)
      .map((path) => File('${root.path}/$path'))
      .where((file) => file.existsSync());
}

String _relativePath(Directory root, File file) {
  final rootPath = root.absolute.path;
  final filePath = file.absolute.path;
  final prefix = rootPath.endsWith('/') ? rootPath : '$rootPath/';
  return filePath.startsWith(prefix)
      ? filePath.substring(prefix.length)
      : filePath;
}

String _repositoryRoot() {
  return Directory(Platform.script.toFilePath()).parent.parent.path;
}
