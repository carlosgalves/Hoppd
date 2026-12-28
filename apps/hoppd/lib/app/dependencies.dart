import 'package:data_remote/data_remote.dart';

/// The repositories the app needs. Empty until the first feature.
class Dependencies {
  const new({required this.apiClient});

  final ApiClient apiClient;
}
