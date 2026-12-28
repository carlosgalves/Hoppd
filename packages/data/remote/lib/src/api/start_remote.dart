import 'package:supabase_flutter/supabase_flutter.dart';

/// Starts the Supabase client with the settings given at build time.
Future<void> startRemote({
  required String url,
  required String publishableKey,
}) {
  return Supabase.initialize(url: url, publishableKey: publishableKey);
}

/// The client started by [startRemote].
SupabaseClient get remoteClient => Supabase.instance.client;
