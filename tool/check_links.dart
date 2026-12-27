import 'dart:io';

/// Broken relative links between files in the repository.
List<String> findBrokenLinks(Directory root) {
  final broken = <String>[];
  final link = RegExp(r'!?\[[^\]]*\]\(([^)]+)\)');
  for (final file in _markdownFiles(root)) {
    final relative = _relativePath(root, file);
    final text = file.readAsStringSync();
    for (final match in link.allMatches(text)) {
      final href = match.group(1)!.trim().split(RegExp(r'\s+')).first;
      if (_ignored(href)) {
        continue;
      }
      final path = href.split('#').first;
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
  return href.startsWith('http://') ||
      href.startsWith('https://') ||
      href.startsWith('mailto:') ||
      href.startsWith('<') ||
      href.contains('<');
}

Iterable<File> _markdownFiles(Directory root) {
  return root.listSync(recursive: true).whereType<File>().where((file) {
    final path = file.path;
    if (!path.endsWith('.md')) {
      return false;
    }
    return !path.contains('/.dart_tool/') &&
        !path.contains('/build/') &&
        !path.contains('/.git/');
  });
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
