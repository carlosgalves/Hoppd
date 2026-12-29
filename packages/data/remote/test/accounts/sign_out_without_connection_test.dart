@Tags(['supabase'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:data_remote/data_remote.dart';
import 'package:domain/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _NetworkBinding extends AutomatedTestWidgetsFlutterBinding {
  @override
  bool get overrideHttpClient => false;
}

class _MemoryAsyncStorage extends GotrueAsyncStorage {
  final _values = <String, String>{};

  @override
  Future<String?> getItem({required String key}) async => _values[key];

  @override
  Future<void> setItem({required String key, required String value}) async {
    _values[key] = value;
  }

  @override
  Future<void> removeItem({required String key}) async {
    _values.remove(key);
  }
}

Future<({String url, String key})> _localSupabase() async {
  final url = Platform.environment['SUPABASE_URL'];
  final key =
      Platform.environment['SUPABASE_PUBLISHABLE_KEY'] ??
      Platform.environment['SUPABASE_ANON_KEY'];
  if (url != null && url.isNotEmpty && key != null && key.isNotEmpty) {
    return (url: url, key: key);
  }

  final result = await Process.run('supabase', ['status', '-o', 'json']);
  if (result.exitCode != 0) {
    fail('Local Supabase is not running. Start it with supabase start.');
  }
  final json = jsonDecode(result.stdout as String) as Map<String, dynamic>;
  return (
    url: json['API_URL'] as String,
    key: (json['PUBLISHABLE_KEY'] ?? json['ANON_KEY']) as String,
  );
}

void main() {
  _NetworkBinding();

  test(
    'UC-BO-02, 1b: signing out removes the session when Auth cannot be reached',
    () async {
      final local = await _localSupabase();
      await Supabase.initialize(
        url: local.url,
        publishableKey: local.key,
        authOptions: FlutterAuthClientOptions(
          localStorage: const EmptyLocalStorage(),
          pkceAsyncStorage: _MemoryAsyncStorage(),
          detectSessionInUri: false,
        ),
      );
      final signedIn = RemoteAccountRepository(Supabase.instance.client);
      final signIn = await signedIn.signIn(
        email: 'admin@example.com',
        password: 'local-admin-only',
      );
      expect(signIn, isA<Ok<void>>());
      final session = Supabase.instance.client.auth.currentSession;
      expect(session, isNotNull);

      final offline = SupabaseClient(
        'http://127.0.0.1:1',
        local.key,
        authOptions: const AuthClientOptions(autoRefreshToken: false),
      );
      await offline.auth.setInitialSession(jsonEncode(session!.toJson()));
      final accounts = RemoteAccountRepository(offline);
      expect(accounts.currentSession?.email, 'admin@example.com');

      final result = await accounts.signOut(allDevices: false);

      expect(accounts.currentSession, isNull);
      expect(result, isA<Ok<void>>());
      await offline.dispose();
    },
  );
}
