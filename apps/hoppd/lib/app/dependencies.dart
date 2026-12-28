import 'package:data_remote/data_remote.dart';
import 'package:domain/accounts.dart';

/// The repositories the app needs.
class Dependencies {
  const new({required this.apiClient, required this.accounts});

  final ApiClient apiClient;
  final AccountRepository accounts;
}
