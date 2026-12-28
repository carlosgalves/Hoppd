import 'dart:convert';
import 'dart:io';

/// How OSV-Scanner findings should be treated (NFR-04).
class VulnerabilityReport {
  /// Creates a report of blocking and warning findings.
  const new({required this.blocking, required this.warnings});

  /// Critical or high vulnerabilities that have a fix.
  final List<String> blocking;

  /// Other vulnerabilities.
  final List<String> warnings;
}

/// Reads OSV-Scanner JSON and applies NFR-04.
VulnerabilityReport readVulnerabilityReport(String jsonText) {
  final decoded = jsonDecode(jsonText);
  if (decoded is! Map<String, dynamic>) {
    return const VulnerabilityReport(blocking: [], warnings: []);
  }
  final blocking = <String>[];
  final warnings = <String>[];
  final results = decoded['results'];
  if (results is! List<dynamic>) {
    return const VulnerabilityReport(blocking: [], warnings: []);
  }

  for (final result in results) {
    if (result is! Map<String, dynamic>) {
      continue;
    }
    final packages = result['packages'];
    if (packages is! List<dynamic>) {
      continue;
    }
    for (final package in packages) {
      if (package is! Map<String, dynamic>) {
        continue;
      }
      _readPackage(package, blocking, warnings);
    }
  }
  return VulnerabilityReport(blocking: blocking, warnings: warnings);
}

void main(List<String> args) {
  if (args.isEmpty) {
    stderr.writeln('Usage: dart check_vulnerabilities.dart <osv.json>');
    exit(1);
  }
  final report = readVulnerabilityReport(File(args.first).readAsStringSync());
  for (final warning in report.warnings) {
    stdout.writeln('warning: $warning');
  }
  report.blocking.forEach(stderr.writeln);
  exit(report.blocking.isEmpty ? 0 : 1);
}

void _readPackage(
  Map<String, dynamic> package,
  List<String> blocking,
  List<String> warnings,
) {
  final info = package['package'];
  final name = info is Map<String, dynamic> ? info['name'] : 'unknown';
  final version = info is Map<String, dynamic> ? info['version'] : '';
  final vulnerabilities = <String, Map<String, dynamic>>{};
  final rawVulns = package['vulnerabilities'];
  if (rawVulns is List<dynamic>) {
    for (final vuln in rawVulns) {
      if (vuln is Map<String, dynamic> && vuln['id'] is String) {
        vulnerabilities[vuln['id'] as String] = vuln;
      }
    }
  }

  final groups = package['groups'];
  if (groups is! List<dynamic>) {
    return;
  }
  for (final group in groups) {
    if (group is! Map<String, dynamic>) {
      continue;
    }
    final ids = group['ids'];
    if (ids is! List<dynamic> || ids.isEmpty) {
      continue;
    }
    final id = ids.first.toString();
    final severity = _severityOf(group['max_severity']);
    // Some advisories have a level, such as HIGH, but no score.
    final isSerious = severity != null
        ? severity >= 7
        : ids.any((id) => _hasSeriousLevel(vulnerabilities[id.toString()]));
    final hasFix = ids.any((groupId) {
      final vuln = vulnerabilities[groupId.toString()];
      return vuln != null && _hasFix(vuln, info);
    });
    final line = '$id in $name $version';
    if (isSerious && hasFix) {
      blocking.add('$line (high or critical, and a fix exists)');
    } else {
      warnings.add(line);
    }
  }
}

double? _severityOf(Object? value) {
  if (value is num) {
    return value.toDouble();
  }
  if (value is String && value.isNotEmpty) {
    return double.tryParse(value);
  }
  return null;
}

bool _hasSeriousLevel(Map<String, dynamic>? vulnerability) {
  final details = vulnerability?['database_specific'];
  final level = details is Map<String, dynamic> ? details['severity'] : null;
  return level is String &&
      const {'HIGH', 'CRITICAL'}.contains(level.toUpperCase());
}

/// Whether the advisory has a fix for [package]. It can list other packages too,
/// and their fixes don't help.
bool _hasFix(Map<String, dynamic> vulnerability, Object? package) {
  final affected = vulnerability['affected'];
  if (affected is! List<dynamic>) {
    return false;
  }
  for (final item in affected) {
    if (item is! Map<String, dynamic> ||
        !_isSamePackage(item['package'], package)) {
      continue;
    }
    final ranges = item['ranges'];
    if (ranges is! List<dynamic>) {
      continue;
    }
    for (final range in ranges) {
      if (range is! Map<String, dynamic>) {
        continue;
      }
      final events = range['events'];
      if (events is! List<dynamic>) {
        continue;
      }
      for (final event in events) {
        if (event is Map<String, dynamic> && event['fixed'] != null) {
          return true;
        }
      }
    }
  }
  return false;
}

bool _isSamePackage(Object? affected, Object? package) =>
    affected is Map<String, dynamic> &&
    package is Map<String, dynamic> &&
    affected['name'] == package['name'] &&
    affected['ecosystem'] == package['ecosystem'];
