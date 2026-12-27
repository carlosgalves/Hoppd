import 'dart:io';

/// A forbidden import found in the repository (NFR-32).
class ForbiddenImport {
  /// Creates a finding for [path] importing [importUri].
  const new({
    required this.path,
    required this.importUri,
    required this.reason,
  });

  /// The file that has the import, relative to the repository root.
  final String path;

  /// The imported URI.
  final String importUri;

  /// Why the import is forbidden.
  final String reason;
}

const _capabilities = {
  'accounts',
  'catalog',
  'ratings',
  'collections',
  'social',
  'shelves',
  'backoffice',
  'ai',
};

const _androidDependencies = 'apps/hoppd/lib/app/dependencies_android.dart';

/// Finds imports that break the client architecture (NFR-32).
List<ForbiddenImport> findForbiddenImports(Directory root) {
  final findings = <ForbiddenImport>[];
  for (final file in _dartFiles(root)) {
    final relative = _relativePath(root, file);
    for (final importUri in _importsOf(file)) {
      final reason = _reasonIfForbidden(relative, importUri);
      if (reason != null) {
        findings.add(
          ForbiddenImport(path: relative, importUri: importUri, reason: reason),
        );
      }
    }
  }
  return findings;
}

void main(List<String> args) {
  final root = Directory(args.isEmpty ? _repositoryRoot() : args.first);
  final findings = findForbiddenImports(root);
  if (findings.isEmpty) {
    exit(0);
  }
  for (final finding in findings) {
    stderr.writeln('${finding.path}: ${finding.importUri} (${finding.reason})');
  }
  exit(1);
}

String? _reasonIfForbidden(String fromPath, String importUri) {
  if (_importsDataLocal(importUri, fromPath) &&
      fromPath != _androidDependencies) {
    return 'Only dependencies_android.dart may import data_local';
  }

  if (_isDomain(fromPath)) {
    if (_isFlutter(importUri)) {
      return 'Domain code depends on no Flutter code';
    }
    if (_isSupabase(importUri)) {
      return 'Domain code depends on no Supabase code';
    }
    if (_isDrift(importUri)) {
      return 'Domain code depends on no drift code';
    }
    if (_isJson(importUri)) {
      return 'Domain code depends on no JSON code';
    }
    if (_isDataLayer(importUri, fromPath)) {
      return 'Domain code depends on no Data layer';
    }
  }

  if (_isScreen(fromPath) && _isDataLayer(importUri, fromPath)) {
    return 'A screen may not import the Data layer';
  }

  if (_isBloc(fromPath)) {
    if (_isFlutter(importUri)) {
      return 'A Bloc or Cubit may not import Flutter';
    }
    if (_isSupabase(importUri) || _isDrift(importUri)) {
      return 'A Bloc or Cubit may not import Supabase or drift';
    }
    if (_isDataLayer(importUri, fromPath)) {
      return 'A Bloc or Cubit may not import an adapter';
    }
    if (_importsAnotherBloc(fromPath, importUri)) {
      return 'A Bloc or Cubit may not import another Bloc';
    }
  }

  final foreignSrc = _foreignPackageSrc(fromPath, importUri);
  if (foreignSrc != null) {
    return foreignSrc;
  }

  final otherCapability = _otherCapabilitySrc(fromPath, importUri);
  if (otherCapability != null) {
    return otherCapability;
  }

  return null;
}

bool _importsDataLocal(String importUri, String fromPath) {
  if (importUri == 'package:data_local/data_local.dart' ||
      importUri.startsWith('package:data_local/')) {
    return true;
  }
  final resolved = _resolveRelative(fromPath, importUri);
  return resolved != null && resolved.startsWith('packages/data/local/');
}

bool _isDomain(String path) => path.startsWith('packages/domain/lib/');

bool _isScreen(String path) =>
    path.contains('/presentation/') && path.endsWith('_screen.dart');

bool _isBloc(String path) =>
    path.endsWith('_bloc.dart') || path.endsWith('_cubit.dart');

bool _isFlutter(String importUri) =>
    importUri.startsWith('package:flutter/') || importUri == 'dart:ui';

bool _isSupabase(String importUri) =>
    importUri.startsWith('package:supabase/') ||
    importUri.startsWith('package:supabase_flutter/');

bool _isDrift(String importUri) => importUri.startsWith('package:drift/');

bool _isJson(String importUri) =>
    importUri == 'dart:convert' ||
    importUri.startsWith('package:json_annotation/') ||
    importUri.startsWith('package:json_serializable/');

bool _isDataLayer(String importUri, String fromPath) {
  if (importUri.startsWith('package:data_local/') ||
      importUri.startsWith('package:data_remote/')) {
    return true;
  }
  final resolved = _resolveRelative(fromPath, importUri);
  return resolved != null &&
      (resolved.startsWith('packages/data/local/') ||
          resolved.startsWith('packages/data/remote/'));
}

bool _importsAnotherBloc(String fromPath, String importUri) {
  final target = _importTargetPath(fromPath, importUri);
  if (target == null || target == fromPath) {
    return false;
  }
  return target.endsWith('_bloc.dart') || target.endsWith('_cubit.dart');
}

String? _foreignPackageSrc(String fromPath, String importUri) {
  final match = RegExp('^package:([^/]+)/src/').firstMatch(importUri);
  if (match == null) {
    return null;
  }
  final importedPackage = match.group(1)!;
  final fromPackage = _packageName(fromPath);
  if (fromPackage != importedPackage) {
    return 'Other packages import only the files directly in lib/';
  }
  return null;
}

String? _otherCapabilitySrc(String fromPath, String importUri) {
  final fromCapability = _capabilityOf(fromPath);
  if (fromCapability == null) {
    return null;
  }
  final target = _importTargetPath(fromPath, importUri);
  if (target == null) {
    return null;
  }
  final targetCapability = _capabilityOf(target);
  if (targetCapability == null || targetCapability == fromCapability) {
    return null;
  }
  if (target.contains('/lib/src/')) {
    return "A capability uses another only through that capability's "
        'public contract';
  }
  return null;
}

String? _capabilityOf(String path) {
  final domain = RegExp('^packages/domain/lib/(?:src/)?([^/]+)')
      .firstMatch(path);
  if (domain != null && _capabilities.contains(domain.group(1))) {
    return domain.group(1);
  }
  final presentation = RegExp('/presentation/([^/]+)/').firstMatch(path);
  if (presentation != null && _capabilities.contains(presentation.group(1))) {
    return presentation.group(1);
  }
  return null;
}

String? _packageName(String path) {
  if (path.startsWith('packages/domain/')) {
    return 'domain';
  }
  if (path.startsWith('packages/data/local/')) {
    return 'data_local';
  }
  if (path.startsWith('packages/data/remote/')) {
    return 'data_remote';
  }
  if (path.startsWith('packages/design_system/')) {
    return 'design_system';
  }
  if (path.startsWith('packages/test_support/')) {
    return 'test_support';
  }
  if (path.startsWith('apps/hoppd/')) {
    return 'hoppd';
  }
  if (path.startsWith('apps/backoffice/')) {
    return 'backoffice';
  }
  if (path.startsWith('tool/')) {
    return 'hoppd_tool';
  }
  return null;
}

String? _importTargetPath(String fromPath, String importUri) {
  if (importUri.startsWith('package:')) {
    return _pathOfPackageUri(importUri);
  }
  return _resolveRelative(fromPath, importUri);
}

String? _pathOfPackageUri(String importUri) {
  final match = RegExp(r'^package:([^/]+)/(.*)$').firstMatch(importUri);
  if (match == null) {
    return null;
  }
  final package = match.group(1)!;
  final rest = match.group(2)!;
  switch (package) {
    case 'domain':
      return 'packages/domain/lib/$rest';
    case 'data_local':
      return 'packages/data/local/lib/$rest';
    case 'data_remote':
      return 'packages/data/remote/lib/$rest';
    case 'design_system':
      return 'packages/design_system/lib/$rest';
    case 'test_support':
      return 'packages/test_support/lib/$rest';
    case 'hoppd':
      return 'apps/hoppd/lib/$rest';
    case 'backoffice':
      return 'apps/backoffice/lib/$rest';
    default:
      return null;
  }
}

String? _resolveRelative(String fromPath, String importUri) {
  if (importUri.startsWith('package:') ||
      importUri.startsWith('dart:') ||
      importUri.startsWith('dart-ext:')) {
    return null;
  }
  final slash = fromPath.lastIndexOf('/');
  final dir = slash == -1 ? '' : fromPath.substring(0, slash);
  return _normalize('$dir/$importUri');
}

String _normalize(String path) {
  final parts = <String>[];
  for (final part in path.split('/')) {
    if (part.isEmpty || part == '.') {
      continue;
    }
    if (part == '..') {
      if (parts.isNotEmpty) {
        parts.removeLast();
      }
      continue;
    }
    parts.add(part);
  }
  return parts.join('/');
}

Iterable<File> _dartFiles(Directory root) {
  if (!root.existsSync()) {
    return const [];
  }
  return root.listSync(recursive: true).whereType<File>().where((file) {
    final path = file.path;
    return path.endsWith('.dart') &&
        !path.contains('/.dart_tool/') &&
        !path.contains('/build/');
  });
}

Iterable<String> _importsOf(File file) {
  final imports = <String>[];
  final pattern = RegExp(
    r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''',
    multiLine: true,
  );
  for (final match in pattern.allMatches(file.readAsStringSync())) {
    imports.add(match.group(1)!);
  }
  return imports;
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
