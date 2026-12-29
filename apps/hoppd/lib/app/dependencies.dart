import 'package:data_remote/data_remote.dart';
import 'package:domain/accounts.dart';
import 'package:domain/catalog.dart';

/// The repositories the app needs.
class Dependencies {
  const new({
    required this.apiClient,
    required this.accounts,
    required this.catalog,
    required this.catalogViews,
  });

  final ApiClient apiClient;
  final AccountRepository accounts;
  final CatalogRepository catalog;
  final CatalogViewStore catalogViews;
}
