import 'package:equatable/equatable.dart';

/// Settings given at build time. The only file that reads them.
class Config extends Equatable {
  const new({
    required this.appEnvironment,
    required this.supabaseUrl,
    required this.supabasePublishableKey,
    this.sentryDsn = '',
  });

  /// Reads the settings passed with `--dart-define-from-file`.
  static ConfigRead fromEnvironment() {
    return fromValues(const {
      'APP_ENV': String.fromEnvironment('APP_ENV'),
      'SUPABASE_URL': String.fromEnvironment('SUPABASE_URL'),
      'SUPABASE_PUBLISHABLE_KEY': String.fromEnvironment(
        'SUPABASE_PUBLISHABLE_KEY',
      ),
      'SENTRY_DSN': String.fromEnvironment('SENTRY_DSN'),
    });
  }

  /// Reads [values], and names the first required setting that is missing.
  static ConfigRead fromValues(Map<String, String> values) {
    for (final name in requiredSettings) {
      final value = values[name];
      if (value == null || value.isEmpty) {
        final environment = values['APP_ENV'];
        return ConfigMissing(
          name,
          appEnvironment: environment == null || environment.isEmpty
              ? null
              : environment,
        );
      }
    }

    return ConfigReady(
      Config(
        appEnvironment: values['APP_ENV']!,
        supabaseUrl: values['SUPABASE_URL']!,
        supabasePublishableKey: values['SUPABASE_PUBLISHABLE_KEY']!,
        sentryDsn: values['SENTRY_DSN'] ?? '',
      ),
    );
  }

  static const requiredSettings = [
    'APP_ENV',
    'SUPABASE_URL',
    'SUPABASE_PUBLISHABLE_KEY',
  ];

  final String appEnvironment;
  final String supabaseUrl;
  final String supabasePublishableKey;
  final String sentryDsn;

  bool get isLocal => appEnvironment == 'local';

  bool get isProduction => appEnvironment == 'production';

  @override
  List<Object?> get props => [
    appEnvironment,
    supabaseUrl,
    supabasePublishableKey,
    sentryDsn,
  ];
}

/// Whether the required settings are present.
sealed class ConfigRead extends Equatable {
  const new();
}

/// Every required setting is present.
final class ConfigReady extends ConfigRead {
  const new(this.config);

  final Config config;

  @override
  List<Object?> get props => [config];
}

/// A required setting is missing. [name] is the setting's name.
///
/// [appEnvironment] is set when `APP_ENV` itself was present, so the screen
/// can still say whether this Backoffice is local or production.
final class ConfigMissing extends ConfigRead {
  const new(this.name, {this.appEnvironment});

  final String name;
  final String? appEnvironment;

  @override
  List<Object?> get props => [name, appEnvironment];
}
