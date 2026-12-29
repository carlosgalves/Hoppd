import 'package:domain/core.dart';
import 'package:domain/src/catalog/catalog_beer.dart';
import 'package:domain/src/catalog/catalog_beer_detail.dart';
import 'package:domain/src/catalog/catalog_brewery.dart';
import 'package:domain/src/catalog/vessel.dart';

/// Reads verified beers for Home, Search and a beer's page.
abstract class CatalogRepository {
  /// The next page after [afterName] and [afterId], or the first page.
  Future<Result<CatalogBeerPage>> listVerifiedBeers({
    String? afterName,
    String? afterId,
  });

  /// One verified beer. Missing, pending, rejected and invalid IDs are
  /// [NotFound], including a User's own pending or rejected beer.
  Future<Result<CatalogBeerDetail>> getVerifiedBeer(String id);

  /// Every vessel by its English name, with those the beer comes in marked.
  Future<Result<List<Vessel>>> getVessels(String beerId);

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
