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

  late RemoteAccountRepository accounts;

  setUpAll(() async {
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
    accounts = RemoteAccountRepository(Supabase.instance.client);
  });

  test(
    'R-ACC-10: too many sign-in attempts are refused for a while (NFR-06)',
    () async {
      Result<void>? last;
      for (var attempt = 0; attempt < 40; attempt++) {
        last = await accounts.signIn(
          email: 'nobody-limit@example.com',
          password: 'wrong-password',
        );
        if (last is Failed<void> && last.failure is LimitReached) {
          break;
        }
      }

      expect(last, isA<Failed<void>>());
      expect((last! as Failed<void>).failure, isA<LimitReached>());

      final again = await accounts.signIn(
        email: 'admin@example.com',
        password: 'local-admin-only',
      );
      expect(again, isA<Failed<void>>());
      expect((again as Failed<void>).failure, isA<LimitReached>());
    },
  );
}
