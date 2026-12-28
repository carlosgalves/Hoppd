import 'dart:convert';
import 'dart:io';

/// Migrations that are only in the repository or only in the local database.
///
/// Reads the JSON of `supabase migration list`, where `remote` is the database
/// that was asked, here the local one.
List<String> findMigrationDifferences(String jsonText) {
  final decoded = jsonDecode(jsonText);
  final migrations = decoded is Map<String, dynamic>
      ? decoded['migrations']
      : null;
  if (migrations is! List<dynamic>) {
    throw const FormatException('No list of migrations');
  }
  final differences = <String>[];
  for (final migration in migrations) {
    if (migration is! Map<String, dynamic>) {
      throw const FormatException('A migration is not an object');
    }
    final file = migration['local'];
    final applied = migration['remote'];
    if (file is! String || applied is! String) {
      throw const FormatException('A migration has no versions');
    }
    if (applied.isEmpty) {
      differences.add('$file is not applied');
    } else if (file.isEmpty) {
      differences.add('$applied is applied, but is not in this branch');
    }
  }
  return differences;
}

void main(List<String> args) {
  if (args.isEmpty) {
    stderr.writeln('Usage: dart check_migrations.dart <migrations.json>');
    exit(1);
  }
  final differences = findMigrationDifferences(
    File(args.first).readAsStringSync(),
  );
  if (differences.isEmpty) {
    exit(0);
  }
  stderr.writeln('The local database has other migrations than this branch:');
  differences.forEach(stderr.writeln);
  stderr.writeln(
    'Apply missing ones with supabase migration up. supabase db reset applies '
    'all of them again, and deletes the local data.',
  );
  exit(1);
}
