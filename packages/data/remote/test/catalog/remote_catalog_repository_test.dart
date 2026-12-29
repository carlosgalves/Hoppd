@Tags(['supabase'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:data_remote/data_remote.dart';
import 'package:domain/catalog.dart';
import 'package:domain/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _NetworkBinding extends AutomatedTestWidgetsFlutterBinding {
  @override
  bool get overrideHttpClient => false;
}

class _MemoryAsyncStorage extends GotrueAsyncStorage {
  final _values = <String, String>{};

  @override
  Future<String?> getItem({required String key}) async => _values[key];

  @override
  Future<void> setItem({required String key, required String value}) async {
    _values[key] = value;
  }

  @override
  Future<void> removeItem({required String key}) async {
    _values.remove(key);
  }
}

Future<({String url, String key})> _localSupabase() async {
  final url = Platform.environment['SUPABASE_URL'];
  final key =
      Platform.environment['SUPABASE_PUBLISHABLE_KEY'] ??
      Platform.environment['SUPABASE_ANON_KEY'];
  if (url != null && url.isNotEmpty && key != null && key.isNotEmpty) {
    return (url: url, key: key);
  }

  final result = await Process.run('supabase', ['status', '-o', 'json']);
  if (result.exitCode != 0) {
    fail('Local Supabase is not running. Start it with supabase start.');
  }
  final json = jsonDecode(result.stdout as String) as Map<String, dynamic>;
  return (
    url: json['API_URL'] as String,
    key: (json['PUBLISHABLE_KEY'] ?? json['ANON_KEY']) as String,
  );
}

void main() {
  _NetworkBinding();

  late RemoteCatalogRepository catalog;

  setUpAll(() async {
    final local = await _localSupabase();
    await Supabase.initialize(
      url: local.url,
      publishableKey: local.key,
      authOptions: FlutterAuthClientOptions(
        localStorage: const EmptyLocalStorage(),
        pkceAsyncStorage: _MemoryAsyncStorage(),
        detectSessionInUri: false,
      ),
    );
    catalog = RemoteCatalogRepository(Supabase.instance.client);
  });

  test(
    'the remote repository reads a page of beers from a real local Supabase',
    () async {
      final result = await catalog.listVerifiedBeers();
      expect(result, isA<Ok<CatalogBeerPage>>());
      final page = (result as Ok<CatalogBeerPage>).value;
      expect(page.totalCount, greaterThanOrEqualTo(5));
      expect(page.beers, isNotEmpty);
      expect(page.beers.length, lessThanOrEqualTo(catalogPageSize));
      expect(
        page.beers.map((beer) => beer.displayName),
        containsAll(['Clear Morning', 'Harbour Lager', 'Pier Pils']),
      );
      final harbour = page.beers.firstWhere(
        (beer) => beer.displayName == 'Harbour Lager',
      );
      expect(harbour.styleNameEnglish, isNull);
      expect(harbour.familyNameEnglish, 'Pale Lager');
      expect(harbour.breweryName, 'North Pier Brewing');
      expect(harbour.countryCode, 'PT');
    },
  );

  test('R-CAT-38: the remote repository returns beers by name', () async {
    final result = await catalog.listVerifiedBeers();
    final page = (result as Ok<CatalogBeerPage>).value;
    final names = page.beers.map((beer) => beer.displayName).toList();
    final sorted = [...names]
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    expect(names, sorted);
  });

  test('the remote repository reads one verified beer, with its details, from a real local Supabase', () async {
    final result = await catalog.getVerifiedBeer(
      '30000000-0000-4000-8000-000000000003',
    );
    expect(result, isA<Ok<CatalogBeerDetail>>());
    final beer = (result as Ok<CatalogBeerDetail>).value;
    expect(beer.displayName, 'Shared Saison');
    expect(beer.originalName, 'Saison Commune');
    expect(beer.brewery.displayName, 'Hill Farmhouse');
    expect(
      beer.collaborators.map((brewery) => brewery.displayName),
      contains('North Pier Brewing'),
    );
    expect(beer.familyNameEnglish, 'Belgian Ale');
    expect(beer.styleNameEnglish, 'Saison');
    expect(beer.countryCode, 'BE');
    expect(beer.abv, 6.1);
    expect(beer.ibu, 24);
    expect(
      beer.vessels.map((vessel) => vessel.nameEnglish),
      contains('Bottle'),
    );
    expect(beer.descriptionEnglish, 'Brewed together by two farmhouses.');
    expect(beer.displayName, isNot('Farmhouse Twin'));
    expect(beer.originalName, isNot('Farmhouse Twin'));
    expect(beer.descriptionEnglish, isNot(contains('Farmhouse Twin')));
  });

  test('the remote repository treats a missing, pending or rejected beer as not found', () async {
    expect(
      await catalog.getVerifiedBeer('30000000-0000-4000-8000-000000009999'),
      isA<Failed<CatalogBeerDetail>>().having(
        (result) => result.failure,
        'failure',
        isA<NotFound>(),
      ),
    );
    expect(
      await catalog.getVerifiedBeer('not-a-beer'),
      isA<Failed<CatalogBeerDetail>>().having(
        (result) => result.failure,
        'failure',
        isA<NotFound>(),
      ),
    );

    const pendingId = '30000000-0000-4000-8000-00000000aa01';
    const rejectedId = '30000000-0000-4000-8000-00000000aa02';
    addTearDown(() async {
      await _localSql('''
        delete from public.beers
        where id in ('$pendingId', '$rejectedId');
      ''');
    });
    await _localSql('''
      insert into public.beers (
        id, display_name, brewery_id, family_id, style_id, country_id, abv, status
      )
      select
        beer.id,
        beer.display_name,
        verified.brewery_id,
        verified.family_id,
        verified.style_id,
        verified.country_id,
        5,
        beer.status::public.submission_status
      from (
        values
          ('$pendingId'::uuid, 'Pending Page Beer', 'pending'),
          ('$rejectedId'::uuid, 'Rejected Page Beer', 'rejected')
      ) as beer(id, display_name, status)
      cross join public.beers as verified
      where verified.id = '30000000-0000-4000-8000-000000000001';
    ''');

    expect(
      await catalog.getVerifiedBeer(pendingId),
      isA<Failed<CatalogBeerDetail>>().having(
        (result) => result.failure,
        'failure',
        isA<NotFound>(),
      ),
    );
    expect(
      await catalog.getVerifiedBeer(rejectedId),
      isA<Failed<CatalogBeerDetail>>().having(
        (result) => result.failure,
        'failure',
        isA<NotFound>(),
      ),
    );
  });
}

Future<void> _localSql(String sql) async {
  final names = await Process.run('docker', ['ps', '--format', '{{.Names}}']);
  if (names.exitCode != 0) {
    fail('Docker is not running, so the test cannot add pending beers.');
  }
  final database = (names.stdout as String)
      .split('\n')
      .map((name) => name.trim())
      .firstWhere((name) => name.startsWith('supabase_db_'), orElse: () => '');
  if (database.isEmpty) {
    fail('Local Supabase is not running. Start it with supabase start.');
  }
  final result = await Process.run('docker', [
    'exec',
    database,
    'psql',
    '-U',
    'postgres',
    '-d',
    'postgres',
    '-v',
    'ON_ERROR_STOP=1',
    '-c',
    sql,
  ]);
  if (result.exitCode != 0) {
    fail(result.stderr as String);
  }
}
