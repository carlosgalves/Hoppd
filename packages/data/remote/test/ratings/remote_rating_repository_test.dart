@Tags(['supabase'])
library;

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:data_remote/data_remote.dart';
import 'package:domain/catalog.dart';
import 'package:domain/core.dart';
import 'package:domain/ratings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _sharedSaison = '30000000-0000-4000-8000-000000000003';
const _email = 'rating-integration@example.com';
const _password = 'invented-only';

Future<Map<String, dynamic>> _localSupabase() async {
  final result = await Process.run('supabase', ['status', '-o', 'json']);
  if (result.exitCode != 0) {
    fail('Local Supabase is not running. Start it with supabase start.');
  }
  return jsonDecode(result.stdout as String) as Map<String, dynamic>;
}

/// Removes the invented User and their ratings, which the database tests don't
/// expect. The API can't: nobody may delete a rating with a key.
Future<void> _removeUser() async {
  final result = await Process.run('supabase', [
    'db',
    'query',
    '''
do \$\$ begin
  delete from public.ratings where user_id in (
    select id from auth.users where email = '$_email'
  );
  delete from auth.users where email = '$_email';
end \$\$''',
  ]);
  if (result.exitCode != 0) {
    fail('The invented User could not be removed: ${result.stderr}');
  }
}

/// Makes the invented User the way `sign_up` does.
Future<void> _addUser(String url, String secret) async {
  final http = HttpClient();
  final request = await http.postUrl(Uri.parse('$url/auth/v1/admin/users'));
  request.headers
    ..contentType = ContentType.json
    ..set('apikey', secret)
    ..set('Authorization', 'Bearer $secret');
  request.write(
    jsonEncode({
      'email': _email,
      'password': _password,
      'email_confirm': true,
      'app_metadata': {'created_by': 'sign_up'},
      'user_metadata': {'username': 'rating_test', 'is_adult': true},
    }),
  );
  final response = await request.close();
  final body = await utf8.decodeStream(response);
  http.close();
  if (response.statusCode >= 400) {
    fail('The invented User could not be made: $body');
  }
}

String _newId() {
  final random = Random.secure();
  final hex = [
    for (var i = 0; i < 32; i++) random.nextInt(16).toRadixString(16),
  ].join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-4${hex.substring(13, 16)}'
      '-8${hex.substring(17, 20)}-${hex.substring(20)}';
}

void main() {
  const today = Day(2026, 12, 26);
  late SupabaseClient client;
  late SupabaseClient visitor;
  late RemoteRatingRepository ratings;

  RemoteRatingRepository repository(SupabaseClient client) {
    return RemoteRatingRepository(client, newReference: () => '7F3A-21');
  }

  Rating rating({String beerId = _sharedSaison, String? vesselId}) {
    return Rating(
      id: _newId(),
      beerId: beerId,
      aroma: Score.check(4) as Score,
      taste: Score.check(4.5) as Score,
      aftertaste: Score.check(4) as Score,
      tastedOn: const Day(2026, 12, 20),
      vesselId: vesselId,
    );
  }

  setUpAll(() async {
    final local = await _localSupabase();
    final url = local['API_URL'] as String;
    final key = (local['PUBLISHABLE_KEY'] ?? local['ANON_KEY']) as String;
    // An earlier run that was stopped may have left them.
    await _removeUser();
    await _addUser(
      url,
      (local['SECRET_KEY'] ?? local['SERVICE_ROLE_KEY']) as String,
    );
    const options = AuthClientOptions(autoRefreshToken: false);
    client = SupabaseClient(url, key, authOptions: options);
    visitor = SupabaseClient(url, key, authOptions: options);
    await client.auth.signInWithPassword(email: _email, password: _password);
    ratings = repository(client);
  });

  tearDownAll(() async {
    await client.dispose();
    await visitor.dispose();
    await _removeUser();
  });

  test("the remote repository saves a rating and reads the author's own, the last added first", () async {
    final catalog = RemoteCatalogRepository(
      client,
      newReference: () => '7F3A-21',
    );
    final vessels =
        (await catalog.getVessels(_sharedSaison) as Ok<List<Vessel>>).value;
    expect(vessels.map((vessel) => vessel.nameEnglish), [
      'Bottle',
      'Can',
      'Draft',
    ]);
    expect(
      vessels.where((vessel) => vessel.beerComesInIt).single.nameEnglish,
      'Bottle',
    );

    final first = rating(vesselId: vessels.last.id);
    final second = rating();
    for (final added in [first, second]) {
      expect(
        await ratings.addRating(added, today: today, changeId: _newId()),
        isA<Ok<void>>(),
      );
    }
    final own = await ratings.getOwnRatings(_sharedSaison);
    expect((own as Ok<List<Rating>>).value.take(2), [second, first]);
  });

  test('NFR-24: the same change sent twice at once saves one rating', () async {
    final added = rating();
    final changeId = _newId();
    final results = await Future.wait([
      for (var i = 0; i < 2; i++)
        ratings.addRating(added, today: today, changeId: changeId),
    ]);
    expect(results, everyElement(isA<Ok<void>>()));
    final own = await ratings.getOwnRatings(_sharedSaison);
    expect((own as Ok<List<Rating>>).value.where((one) => one.id == added.id), [
      added,
    ]);
  });

  test(
    'the remote repository treats a missing or pending beer as not found',
    () async {
      for (final beerId in [
        '30000000-0000-4000-8000-000000009999',
        '30000000-0000-4000-8000-000000000006',
      ]) {
        final result = await ratings.addRating(
          rating(beerId: beerId),
          today: today,
          changeId: _newId(),
        );
        expect((result as Failed<void>).failure, const NotFound());
      }
    },
  );

  test('NFR-01: a visitor is signed out, and has no ratings', () async {
    final result = await repository(visitor)
        .addRating(rating(), today: today, changeId: _newId());
    expect((result as Failed<void>).failure, const SignedOut());
    final own = await repository(visitor).getOwnRatings(_sharedSaison);
    expect((own as Ok<List<Rating>>).value, isEmpty);
  });
}
