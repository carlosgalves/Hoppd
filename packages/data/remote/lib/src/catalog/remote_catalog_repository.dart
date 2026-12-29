import 'dart:async';

import 'package:data_remote/src/catalog/catalog_beer_detail_dto.dart';
import 'package:data_remote/src/catalog/catalog_beer_dto.dart';
import 'package:data_remote/src/catalog/vessel_dto.dart';
import 'package:domain/catalog.dart';
import 'package:domain/core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final _beerId = RegExp(
  r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
);

/// Reads verified beers from Supabase.
class RemoteCatalogRepository implements CatalogRepository {
  RemoteCatalogRepository(
    this._client, {
    required this.newReference,
    Future<void> Function(Duration duration)? wait,
  }) : _wait = wait ?? Future<void>.delayed;

  final SupabaseClient _client;

  /// Names an unexpected failure, so that it can be found later.
  final String Function() newReference;
  final Future<void> Function(Duration duration) _wait;

  @override
  Future<Result<CatalogBeerPage>> listVerifiedBeers({
    String? afterName,
    String? afterId,
  }) {
    return _read(() async {
      final rows = await _client.rpc<List<dynamic>>(
        'list_verified_beers',
        params: {
          'p_after_name': afterName,
          'p_after_id': afterId,
          'p_limit': catalogPageSize,
        },
      );
      final count = await _client.rpc<int>('count_verified_beers');
      final beers = [
        for (final row in rows)
          catalogBeerFromJson(Map<String, Object?>.from(row as Map)),
      ];
      return CatalogBeerPage(
        beers: beers,
        totalCount: count,
        hasMore: beers.length >= catalogPageSize,
      );
    });
  }

  @override
  Future<Result<CatalogBeerDetail>> getVerifiedBeer(String id) async {
    if (!_beerId.hasMatch(id)) {
      return const Failed(NotFound());
    }
    final result = await _read(() async {
      final rows = await _client.rpc<List<dynamic>>(
        'get_verified_beer',
        params: {'p_beer_id': id},
      );
      if (rows.isEmpty) return null;
      return catalogBeerDetailFromJson(
        Map<String, Object?>.from(rows.first as Map),
      );
    });
    return switch (result) {
      Ok(value: final beer?) => Ok(beer),
      Ok() => const Failed(NotFound()),
      Failed(:final failure) => Failed(failure),
    };
  }

  @override
  Future<Result<List<Vessel>>> getVessels(String beerId) {
    return _read(() async {
      final rows = await _client
          .from('vessels')
          .select('id, name_en, name_pt, beer_vessels(beer_id)')
          .eq('beer_vessels.beer_id', beerId)
          .order('name_en', ascending: true)
          .order('id', ascending: true);
      return [for (final row in rows) vesselFromJson(row)];
    });
  }

  @override
  Future<Result<CatalogBeerPage>> searchVerifiedBeers({
    required String query,
    int? afterRank,
    String? afterName,
    String? afterId,
  }) {
    return _read(() async {
      final rows = await _client.rpc<List<dynamic>>(
        'search_verified_beers',
        params: {
          'p_query': query,
          'p_after_rank': afterRank,
          'p_after_name': afterName,
          'p_after_id': afterId,
          'p_limit': catalogPageSize,
        },
      );
      final count = await _client.rpc<int>(
        'count_matching_verified_beers',
        params: {'p_query': query},
      );
      final beers = [
        for (final row in rows)
          catalogBeerFromJson(Map<String, Object?>.from(row as Map)),
      ];
      return CatalogBeerPage(
        beers: beers,
        totalCount: count,
        hasMore: beers.length >= catalogPageSize,
      );
    });
  }

  @override
  Future<Result<CatalogBreweryPage>> searchVerifiedBreweries({
    required String query,
    int limit = catalogPageSize,
    int? afterRank,
    String? afterName,
    String? afterId,
  }) {
    return _read(() async {
      final rows = await _client.rpc<List<dynamic>>(
        'search_verified_breweries',
        params: {
          'p_query': query,
          'p_after_rank': afterRank,
          'p_after_name': afterName,
          'p_after_id': afterId,
          'p_limit': limit,
        },
      );
      final count = await _client.rpc<int>(
        'count_matching_verified_breweries',
        params: {'p_query': query},
      );
      final breweries = [
        for (final row in rows)
          catalogBreweryFromJson(Map<String, Object?>.from(row as Map)),
      ];
      return CatalogBreweryPage(
        breweries: breweries,
        totalCount: count,
        hasMore: breweries.length >= limit,
      );
    });
  }

  Future<Result<T>> _read<T>(Future<T> Function() run) async {
    var attempt = 0;
    while (true) {
      try {
        final value = await run().timeout(const Duration(seconds: 10));
        return Ok(value);
      } on TimeoutException {
        if (attempt >= 2) return const Failed(NoConnection());
      } on PostgrestException {
        // The server answered, so this isn't the connection (ADR 0015).
        if (attempt >= 2) {
          return Failed(Unexpected(reference: newReference()));
        }
      } on FormatException {
        // An answer that can't be read stays unreadable, so don't try again.
        return Failed(Unexpected(reference: newReference()));
      } on Exception {
        if (attempt >= 2) return const Failed(NoConnection());
      }
      attempt++;
      await _wait(Duration(seconds: attempt));
    }
  }
}
