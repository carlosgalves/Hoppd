import 'package:flutter_test/flutter_test.dart';
import 'package:hoppd/app/config.dart';

void main() {
  const complete = {
    'APP_ENV': 'local',
    'SUPABASE_URL': 'http://127.0.0.1:54321',
    'SUPABASE_PUBLISHABLE_KEY': 'publishable',
  };

  test('the app refuses to start without a required setting, and names it', () {
    for (final name in [
      'APP_ENV',
      'SUPABASE_URL',
      'SUPABASE_PUBLISHABLE_KEY',
    ]) {
      final values = Map<String, String>.of(complete)..remove(name);
      final result = Config.fromValues(values);

      expect(result, ConfigMissing(name));
    }
  });

  test('the app starts when every required setting is present', () {
    final result = Config.fromValues(complete);

    expect(result, isA<ConfigReady>());
    final config = (result as ConfigReady).config;
    expect(config.appEnvironment, 'local');
    expect(config.supabaseUrl, 'http://127.0.0.1:54321');
    expect(config.supabasePublishableKey, 'publishable');
  });

  group('NFR-03:', () {
    const production = {
      'APP_ENV': 'production',
      'SUPABASE_URL': 'https://supabase.example.com',
      'SUPABASE_PUBLISHABLE_KEY': 'publishable',
      'WEB_APP_URL': 'https://hoppd.example.com',
    };

    for (final name in ['SUPABASE_URL', 'WEB_APP_URL']) {
      test('production refuses $name without HTTPS, and names it', () {
        for (final address in [
          'http://hoppd.example.com',
          'hoppd.example.com',
        ]) {
          final result = Config.fromValues({...production, name: address});

          expect(result, ConfigInsecure(name), reason: address);
        }
      });
    }

    test('production starts when every address uses HTTPS', () {
      expect(Config.fromValues(production), isA<ConfigReady>());
    });

    test('production starts without WEB_APP_URL', () {
      final values = Map<String, String>.of(production)..remove('WEB_APP_URL');

      expect(Config.fromValues(values), isA<ConfigReady>());
      expect(
        Config.fromValues({...values, 'WEB_APP_URL': ''}),
        isA<ConfigReady>(),
      );
    });

    test('the local app accepts addresses without HTTPS', () {
      final result = Config.fromValues({
        ...complete,
        'WEB_APP_URL': 'http://localhost:3000',
      });

      expect(result, isA<ConfigReady>());
    });
  });
}
