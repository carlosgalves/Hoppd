@Tags(['supabase'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:data_remote/data_remote.dart';
import 'package:domain/core.dart';
import 'package:domain/ratings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:test_support/test_support.dart';

Future<Map<String, dynamic>> _localSupabase() async {
  final result = await Process.run('supabase', ['status', '-o', 'json']);
  if (result.exitCode != 0) {
    fail('Local Supabase is not running. Start it with supabase start.');
  }
  return jsonDecode(result.stdout as String) as Map<String, dynamic>;
}

void main() {
  late SupabaseClient visitor;
  late RemoteRatingRepository ratings;

  setUpAll(() async {
    final local = await _localSupabase();
    final url = local['API_URL'] as String;
    final key = (local['PUBLISHABLE_KEY'] ?? local['ANON_KEY']) as String;
    const options = AuthClientOptions(autoRefreshToken: false);
    visitor = SupabaseClient(url, key, authOptions: options);
    ratings = RemoteRatingRepository(visitor, newReference: () => '7F3A-21');
  });

  tearDownAll(() async {
    await visitor.dispose();
  });

  ratingScoresContract(() => ratings);

  test('a visitor reads the worked example from local Supabase', () async {
    final scores = await ratings.getBeerScores(workedExampleBeerId);
    expect((scores as Ok<BeerScores?>).value?.ratersCount, 2);
  });
}
