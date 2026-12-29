import 'package:domain/core.dart';
import 'package:domain/src/catalog/catalog_beer.dart';
import 'package:domain/src/catalog/catalog_brewery.dart';

/// Reads verified beers for Home and Search.
abstract class CatalogRepository {
  /// The next page after [afterName] and [afterId], or the first page.
  Future<Result<CatalogBeerPage>> listVerifiedBeers({
    String? afterName,
    String? afterId,
  });

  /// Matching verified beers, best match first, in pages of 30.
  Future<Result<CatalogBeerPage>> searchVerifiedBeers({
    required String query,
    int? afterRank,
    String? afterName,
    String? afterId,
  });

  /// Matching verified breweries, best match first.
  Future<Result<CatalogBreweryPage>> searchVerifiedBreweries({
    required String query,
    int limit = catalogPageSize,
    int? afterRank,
    String? afterName,
    String? afterId,
  });
}
