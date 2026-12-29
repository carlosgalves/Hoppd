import 'dart:convert';
import 'dart:io';

import 'package:data_remote/data_remote.dart';
import 'package:domain/catalog.dart';
import 'package:domain/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Answers like the server, without one (ADR 0015).
void main() {
  late HttpServer server;
  late SupabaseClient client;
  late RemoteCatalogRepository catalog;
  late List<Duration> pauses;
  late int requests;

  /// How many requests fail before the server answers.
  late int failures;

  setUp(() async {
    pauses = [];
    requests = 0;
    failures = 0;
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      requests++;
      final response = request.response..headers.contentType = ContentType.json;
      if (requests <= failures) {
        response
          ..statusCode = HttpStatus.forbidden
          ..write(
            jsonEncode({'code': '42501', 'message': 'permission denied'}),
          );
      } else {
        final isCount = request.uri.path.contains('count_');
        response.write(isCount ? '0' : '[]');
      }
      await response.close();
    });
    client = SupabaseClient('http://127.0.0.1:${server.port}', 'publishable');
    catalog = RemoteCatalogRepository(
      client,
      newReference: () => '7F3A-21',
      wait: (duration) async => pauses.add(duration),
    );
  });

  tearDown(() async {
    await client.dispose();
    await server.close(force: true);
  });

  test('what the server refuses is unexpected, with a reference, after two more tries', () async {
    failures = 100;
    final result = await catalog.searchVerifiedBeers(query: 'pils');
    expect(
      (result as Failed<CatalogBeerPage>).failure,
      const Unexpected(reference: '7F3A-21'),
    );
    expect(requests, 3);
    expect(pauses, const [Duration(seconds: 1), Duration(seconds: 2)]);
  });

  test('a read that fails once and then works gives its results', () async {
    failures = 1;
    final result = await catalog.searchVerifiedBreweries(query: 'pier');
    expect(result, isA<Ok<CatalogBreweryPage>>());
    expect(pauses, const [Duration(seconds: 1)]);
  });

  test("a beer's page the server refuses is unexpected, with a reference, after two more tries", () async {
    failures = 100;
    final result = await catalog.getVerifiedBeer(
      '30000000-0000-4000-8000-000000000001',
    );
    expect(
      (result as Failed<CatalogBeerDetail>).failure,
      const Unexpected(reference: '7F3A-21'),
    );
    expect(requests, 3);
  });

  test("a beer that isn't there is not found, without trying again", () async {
    final result = await catalog.getVerifiedBeer(
      '30000000-0000-4000-8000-000000000001',
    );
    expect((result as Failed<CatalogBeerDetail>).failure, const NotFound());
    expect(requests, 1);
  });

  test(
    'without a connection, it is no connection after two more tries',
    () async {
      await server.close(force: true);
      final result = await catalog.searchVerifiedBeers(query: 'pils');
      expect((result as Failed<CatalogBeerPage>).failure, const NoConnection());
      expect(pauses, hasLength(2));
    },
  );
}
