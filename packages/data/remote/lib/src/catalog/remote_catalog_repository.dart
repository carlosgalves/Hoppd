import 'dart:async';

import 'package:data_remote/src/catalog/catalog_beer_detail_dto.dart';
import 'package:data_remote/src/catalog/catalog_beer_dto.dart';
import 'package:domain/catalog.dart';
import 'package:domain/core.dart';
import 'package:http/http.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final _beerId = RegExp(
  r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
);

/// Reads verified beers from Supabase.
class RemoteCatalogRepository implements CatalogRepository {
  RemoteCatalogRepository(
    this._client, {
    Future<void> Function(Duration duration)? wait,
  }) : _wait = wait ?? Future<void>.delayed;

  final SupabaseClient _client;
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
    var attempt = 0;
    while (true) {
      try {
        final rows = await _client
            .rpc<List<dynamic>>('get_verified_beer', params: {'p_beer_id': id})
            .timeout(const Duration(seconds: 10));
        if (rows.isEmpty) {
          return const Failed(NotFound());
        }
        return Ok(
          catalogBeerDetailFromJson(
            Map<String, Object?>.from(rows.first as Map),
          ),
        );
      } on TimeoutException {
        if (attempt >= 2) return const Failed(NoConnection());
      } on AuthRetryableFetchException {
        if (attempt >= 2) return const Failed(NoConnection());
      } on ClientException {
        if (attempt >= 2) return const Failed(NoConnection());
      } on PostgrestException catch (error) {
        if (error.code == '22P02' || error.code == 'PGRST116') {
          return const Failed(NotFound());
        }
        return Failed(Unexpected(reference: error.code ?? ''));
      } on FormatException {
        return const Failed(Unexpected(reference: ''));
      } on Exception {
        // Remaining package or platform failures, such as a lost socket.
        // Errors stay uncaught, so a programming mistake reaches the app handler.
        if (attempt >= 2) return const Failed(NoConnection());
      }
      attempt++;
      await _wait(Duration(seconds: attempt));
    }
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
        return const Failed(NoConnection());
      } on Exception {
        if (attempt >= 2) return const Failed(NoConnection());
      }
      attempt++;
      await _wait(Duration(seconds: attempt));
    }
  }
}
