import 'package:data_remote/data_remote.dart';
import 'package:domain/accounts.dart';
import 'package:domain/catalog.dart';
import 'package:domain/ratings.dart';

/// The repositories the app needs.
class Dependencies {
  const new({
    required this.apiClient,
    required this.accounts,
    required this.catalog,
    required this.catalogViews,
    required this.ratings,
  });

  final ApiClient apiClient;
  final AccountRepository accounts;
  final CatalogRepository catalog;
  final CatalogViewStore catalogViews;
  final RatingRepository ratings;
}
