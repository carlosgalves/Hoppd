import 'dart:async';

import 'package:data_remote/src/api/api_client.dart';
import 'package:data_remote/src/api/failure_mapping.dart';
import 'package:data_remote/src/ratings/beer_scores_dto.dart';
import 'package:data_remote/src/ratings/rating_dto.dart';
import 'package:domain/core.dart';
import 'package:domain/ratings.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Saves and reads ratings through Supabase.
class RemoteRatingRepository implements RatingRepository {
  RemoteRatingRepository(
    this._client, {
    required this.newReference,
    Future<void> Function(Duration duration)? wait,
  }) : _wait = wait ?? Future<void>.delayed;

  final SupabaseClient _client;

  /// Names an unexpected failure, so that it can be found later.
  final String Function() newReference;
  final Future<void> Function(Duration duration) _wait;

  @override
  Future<Result<void>> addRating(
    Rating rating, {
    required Day today,
    required String changeId,
  }) {
    // Sent again only when the User asks (ADR 0015).
    return _run(retries: 0, () {
      return _client.rpc<void>(
        'rate_beer',
        params: {
          'p_rating_id': rating.id,
          'p_beer_id': rating.beerId,
          'p_aroma': rating.aroma.value,
          'p_taste': rating.taste.value,
          'p_aftertaste': rating.aftertaste.value,
          'p_tasted_on': rating.tastedOn.toString(),
          'p_today': today.toString(),
          'p_change_id': changeId,
          'p_vessel_id': rating.vesselId,
        },
      );
    });
  }

  @override
  Future<Result<List<Rating>>> getOwnRatings(String beerId) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return const Ok([]);
    return await _run(retries: 2, () async {
      final rows = await _client
          .from('ratings')
          .select('id, beer_id, aroma, taste, aftertaste, tasted_on, vessel_id')
          .eq('beer_id', beerId)
          .eq('user_id', userId)
          .order('created_at', ascending: false)
          .order('id', ascending: true);
      return [for (final row in rows) ratingFromJson(row)];
    });
  }

  @override
  Future<Result<List<Rating>>> getAllOwnRatings() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return const Ok([]);
    return await _run(retries: 2, () async {
      final rows = await _client
          .from('ratings')
          .select('id, beer_id, aroma, taste, aftertaste, tasted_on, vessel_id')
          .eq('user_id', userId)
          .order('created_at', ascending: false)
          .order('id', ascending: true);
      return [for (final row in rows) ratingFromJson(row)];
    });
  }

  @override
  Future<Result<BeerScores?>> getBeerScores(String beerId) {
    return _run(retries: 2, () async {
      final rows = await _client
          .from('beer_scores')
          .select(
            'beer_id, overall, aroma, taste, aftertaste, ratings_count, raters_count',
          )
          .eq('beer_id', beerId);
      if (rows.isEmpty) return null;
      return beerScoresFromJson(rows.first);
    });
  }

  @override
  Future<Result<Map<String, BeerScores>>> getBeerScoresFor(
    Iterable<String> beerIds,
  ) {
    final ids = beerIds.toList();
    if (ids.isEmpty) return Future.value(const Ok({}));
    return _run(retries: 2, () async {
      final rows = await _client
          .from('beer_scores')
          .select(
            'beer_id, overall, aroma, taste, aftertaste, ratings_count, raters_count',
          )
          .inFilter('beer_id', ids);
      return {
        for (final row in rows)
          row['beer_id']! as String: beerScoresFromJson(row),
      };
    });
  }

  @override
  Future<Result<List<VesselScores>>> getVesselScores(String beerId) {
    return _run(retries: 2, () async {
      final rows = await _client.rpc<List<dynamic>>(
        'get_beer_vessel_scores',
        params: {'p_beer_id': beerId},
      );
      return [
        for (final row in rows)
          vesselScoresFromJson(Map<String, Object?>.from(row as Map)),
      ];
    });
  }

  Future<Result<T>> _run<T>(
    Future<T> Function() request, {
    required int retries,
  }) async {
    var attempt = 0;
    while (true) {
      try {
        return Ok(await request().timeout(ApiClient.ordinaryTimeout));
      } on PostgrestException catch (error) {
        return Failed(_failureFrom(error));
      } on FormatException {
        return Failed(Unexpected(reference: newReference()));
      } on Exception {
        if (attempt >= retries) return const Failed(NoConnection());
      }
      attempt++;
      await _wait(Duration(seconds: attempt));
    }
  }

  Failure _failureFrom(PostgrestException error) {
    final code = error.code ?? '';
    // PostgREST's own answers when the session can't be read or has expired.
    if (code == 'PGRST301' || code == 'PGRST303') return const SignedOut();
    // A database function answers PT and the status, with the code as message.
    return failureFromServer(
      status: code.startsWith('PT') ? int.tryParse(code.substring(2)) ?? 0 : 0,
      code: error.message,
      reference: newReference(),
    );
  }
}
