import 'dart:io';

/// Line coverage for the Domain and for everything else (NFR-39, NFR-40).
class CoverageReport {
  /// Creates a coverage report.
  const new({
    required this.domainPercent,
    required this.otherPercent,
    required this.newDomainPercent,
    required this.newOtherPercent,
    required this.warnings,
  });

  /// Percent of Domain lines that ran.
  final double? domainPercent;

  /// Percent of other counted lines that ran.
  final double? otherPercent;

  /// Percent of new Domain lines that ran.
  final double? newDomainPercent;

  /// Percent of other new lines that ran.
  final double? newOtherPercent;

  /// Targets that were missed.
  final List<String> warnings;
}

/// Reads lcov files and, if [changedLines] is given, new-code coverage.
CoverageReport readCoverage(
  List<File> lcovFiles, {
  Map<String, Set<int>> changedLines = const {},
}) {
  final hits = <String, Map<int, int>>{};
  for (final file in lcovFiles) {
    if (!file.existsSync()) {
      continue;
    }
    _readLcov(file, hits);
  }

  final domain = _counts(hits, _isDomain);
  final other = _counts(hits, _isOther);
  final newDomain = _changedCounts(hits, changedLines, _isDomain);
  final newOther = _changedCounts(hits, changedLines, _isOther);

  final warnings = <String>[];
  _warn(warnings, 'Domain coverage', domain.percent, 90);
  _warn(warnings, 'Other coverage', other.percent, 65);
  if (changedLines.isNotEmpty) {
    _warn(warnings, 'New Domain coverage', newDomain.percent, 90);
    _warn(warnings, 'New other coverage', newOther.percent, 80);
  }

  return CoverageReport(
    domainPercent: domain.percent,
    otherPercent: other.percent,
    newDomainPercent: newDomain.percent,
    newOtherPercent: newOther.percent,
    warnings: warnings,
  );
}

void main(List<String> args) {
  final files = [
    for (final path in args)
      if (!path.startsWith('--')) File(path),
  ];
  final changed = _changedLinesFromGit();
  final report = readCoverage(files, changedLines: changed);
  stdout
    ..writeln(
      'Domain coverage: ${_format(report.domainPercent)} '
      '(target 90%)',
    )
    ..writeln(
      'Other coverage: ${_format(report.otherPercent)} '
      '(target 65%)',
    );
  if (changed.isNotEmpty) {
    stdout
      ..writeln(
        'New Domain coverage: ${_format(report.newDomainPercent)} '
        '(target 90%)',
      )
      ..writeln(
        'New other coverage: ${_format(report.newOtherPercent)} '
        '(target 80%)',
      );
  }
  for (final warning in report.warnings) {
    stdout.writeln('warning: $warning');
  }
}

void _readLcov(File file, Map<String, Map<int, int>> hits) {
  String? source;
  for (final line in file.readAsLinesSync()) {
    if (line.startsWith('SF:')) {
      source = _normalize(line.substring(3));
      hits.putIfAbsent(source, () => <int, int>{});
    } else if (line.startsWith('DA:') && source != null) {
      final parts = line.substring(3).split(',');
      if (parts.length < 2) {
        continue;
      }
      final lineNumber = int.tryParse(parts[0]);
      final count = int.tryParse(parts[1]);
      if (lineNumber == null || count == null) {
        continue;
      }
      final previous = hits[source]![lineNumber] ?? 0;
      hits[source]![lineNumber] = previous + count;
    } else if (line == 'end_of_record') {
      source = null;
    }
  }
}

({int hit, int total, double? percent}) _counts(
  Map<String, Map<int, int>> hits,
  bool Function(String path) include,
) {
  var hit = 0;
  var total = 0;
  for (final entry in hits.entries) {
    if (!include(entry.key) || _isGenerated(entry.key)) {
      continue;
    }
    for (final count in entry.value.values) {
      total += 1;
      if (count > 0) {
        hit += 1;
      }
    }
  }
  return (
    hit: hit,
    total: total,
    percent: total == 0 ? null : (hit * 100) / total,
  );
}

({int hit, int total, double? percent}) _changedCounts(
  Map<String, Map<int, int>> hits,
  Map<String, Set<int>> changedLines,
  bool Function(String path) include,
) {
  var hit = 0;
  var total = 0;
  for (final entry in changedLines.entries) {
    final path = _normalize(entry.key);
    if (!include(path) || _isGenerated(path)) {
      continue;
    }
    final fileHits = hits[path] ?? _hitsEndingWith(hits, path);
    for (final line in entry.value) {
      total += 1;
      if ((fileHits[line] ?? 0) > 0) {
        hit += 1;
      }
    }
  }
  return (
    hit: hit,
    total: total,
    percent: total == 0 ? null : (hit * 100) / total,
  );
}

Map<int, int> _hitsEndingWith(Map<String, Map<int, int>> hits, String path) {
  for (final entry in hits.entries) {
    if (entry.key.endsWith(path) || path.endsWith(entry.key)) {
      return entry.value;
    }
  }
  return const {};
}

bool _isDomain(String path) => path.contains('packages/domain/lib/');

bool _isOther(String path) {
  if (_isDomain(path) || path.contains('/test/') || path.startsWith('tool/')) {
    return false;
  }
  return path.contains('packages/data/') ||
      path.contains('packages/design_system/lib/') ||
      path.contains('apps/hoppd/lib/') ||
      path.contains('apps/backoffice/lib/');
}

bool _isGenerated(String path) {
  return path.endsWith('.g.dart') ||
      path.endsWith('.freezed.dart') ||
      path.contains('/l10n/generated/');
}

void _warn(List<String> warnings, String label, double? percent, int target) {
  if (percent != null && percent < target) {
    warnings.add('$label is ${percent.toStringAsFixed(1)}%, below $target%');
  }
}

String _format(double? percent) {
  if (percent == null) {
    return 'no lines';
  }
  return '${percent.toStringAsFixed(1)}%';
}

String _normalize(String path) {
  return path.replaceAll(r'\', '/');
}

Map<String, Set<int>> _changedLinesFromGit() {
  final base = _mergeBase();
  if (base == null) {
    return {};
  }
  final result = Process.runSync('git', ['diff', '-U0', base, '--', '*.dart']);
  if (result.exitCode != 0) {
    return {};
  }
  final changed = _parseDiff(result.stdout as String);
  final untracked = Process.runSync('git', [
    'ls-files',
    '--others',
    '--exclude-standard',
    '--',
    '*.dart',
  ]);
  if (untracked.exitCode == 0) {
    for (final path in (untracked.stdout as String).split('\n')) {
      if (path.isEmpty) {
        continue;
      }
      final file = File(path);
      if (!file.existsSync()) {
        continue;
      }
      changed[path] = {
        for (var i = 1; i <= file.readAsLinesSync().length; i++) i,
      };
    }
  }
  return changed;
}

String? _mergeBase() {
  for (final candidate in ['origin/main', 'main']) {
    final result = Process.runSync('git', ['merge-base', 'HEAD', candidate]);
    if (result.exitCode == 0) {
      return (result.stdout as String).trim();
    }
  }
  return null;
}

Map<String, Set<int>> _parseDiff(String diff) {
  final changed = <String, Set<int>>{};
  String? path;
  final hunk = RegExp(r'^@@ -\d+(?:,\d+)? \+(\d+)(?:,(\d+))? @@');
  for (final line in diff.split('\n')) {
    if (line.startsWith('+++ b/')) {
      path = line.substring(6);
      continue;
    }
    final match = hunk.firstMatch(line);
    if (match == null || path == null) {
      continue;
    }
    final start = int.parse(match.group(1)!);
    final count = int.parse(match.group(2) ?? '1');
    if (count == 0) {
      continue;
    }
    changed.putIfAbsent(path, () => <int>{});
    for (var i = 0; i < count; i++) {
      changed[path]!.add(start + i);
    }
  }
  return changed;
}
