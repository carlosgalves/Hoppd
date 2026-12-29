import 'package:backoffice/app/config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const complete = {
    'APP_ENV': 'local',
    'SUPABASE_URL': 'http://127.0.0.1:54321',
    'SUPABASE_PUBLISHABLE_KEY': 'publishable',
  };

  test(
    'the Backoffice refuses to start without a required setting, and names it',
    () {
      for (final name in [
        'APP_ENV',
        'SUPABASE_URL',
        'SUPABASE_PUBLISHABLE_KEY',
      ]) {
        final values = Map<String, String>.of(complete)..remove(name);
        final result = Config.fromValues(values);

        expect(
          result,
          ConfigMissing(
            name,
            appEnvironment: name == 'APP_ENV' ? null : 'local',
          ),
        );
      }
    },
  );

  test('the Backoffice starts when every required setting is present', () {
    final result = Config.fromValues(complete);

    expect(result, isA<ConfigReady>());
    final config = (result as ConfigReady).config;
    expect(config.appEnvironment, 'local');
    expect(config.supabaseUrl, 'http://127.0.0.1:54321');
    expect(config.supabasePublishableKey, 'publishable');
    expect(config.isLocal, isTrue);
  });
}
