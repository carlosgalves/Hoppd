import 'dart:convert';
import 'dart:io';

import 'package:data_remote/data_remote.dart';
import 'package:domain/core.dart';
import 'package:domain/ratings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Answers like the server, without one (ADR 0015).
void main() {
  const today = Day(2026, 12, 26);
  final rating = Rating(
    id: '18800000-0000-4000-8000-0000000000d1',
    beerId: '30000000-0000-4000-8000-000000000003',
    aroma: Score.check(4) as Score,
    taste: Score.check(4.5) as Score,
    aftertaste: Score.check(4) as Score,
    tastedOn: today,
  );
  late HttpServer server;
  late SupabaseClient client;
  late RemoteRatingRepository ratings;
  late List<Object?> bodies;
  late int status;
  late Map<String, Object?> answer;

  setUp(() async {
    bodies = [];
    status = HttpStatus.noContent;
    answer = {};
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      bodies.add(jsonDecode(await utf8.decodeStream(request)));
      final response = request.response..statusCode = status;
      if (status != HttpStatus.noContent) {
        response
          ..headers.contentType = ContentType.json
          ..write(jsonEncode(answer));
      }
      await response.close();
    });
    client = SupabaseClient('http://127.0.0.1:${server.port}', 'publishable');
    ratings = RemoteRatingRepository(
      client,
      newReference: () => '7F3A-21',
      wait: (_) async {},
    );
  });

  tearDown(() async {
    await client.dispose();
    await server.close(force: true);
  });

  Future<Result<void>> add() {
    return ratings.addRating(rating, today: today, changeId: 'change-1');
  }

  test(
    "a rating is sent with its date, the device's today and its change ID",
    () async {
      expect(await add(), isA<Ok<void>>());
      expect(bodies.single, {
        'p_rating_id': '18800000-0000-4000-8000-0000000000d1',
        'p_beer_id': '30000000-0000-4000-8000-000000000003',
        'p_aroma': 4,
        'p_taste': 4.5,
        'p_aftertaste': 4,
        'p_tasted_on': '2026-12-26',
        'p_today': '2026-12-26',
        'p_change_id': 'change-1',
        'p_vessel_id': null,
      });
    },
  );

  for (final (code, message, failure) in [
    ('PT401', 'signed_out', const SignedOut()),
    ('PGRST303', 'JWT expired', const SignedOut()),
    ('PT404', 'not_found', const NotFound()),
    ('PT422', 'vessel_not_found', const BreaksRule(code: 'vessel_not_found')),
    ('PT400', 'invalid_request', const Unexpected(reference: '7F3A-21')),
    ('XX000', 'something else', const Unexpected(reference: '7F3A-21')),
  ]) {
    test(
      '$message becomes ${failure.runtimeType}, without trying again',
      () async {
        status = 400;
        answer = {'code': code, 'message': message};
        expect((await add() as Failed<void>).failure, failure);
        expect(bodies, hasLength(1));
      },
    );
  }

  test('without a connection, it is no connection', () async {
    await server.close(force: true);
    expect((await add() as Failed<void>).failure, const NoConnection());
  });

  test('without a session, there are no own ratings to read', () async {
    final result = await ratings.getOwnRatings('beer-1');
    expect((result as Ok<List<Rating>>).value, isEmpty);
    expect(bodies, isEmpty);
  });
}
