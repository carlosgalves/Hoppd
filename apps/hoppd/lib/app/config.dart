import 'package:equatable/equatable.dart';

/// Settings given at build time. The only file that reads them.
class Config extends Equatable {
  const new({
    required this.appEnvironment,
    required this.supabaseUrl,
    required this.supabasePublishableKey,
    this.webAppUrl = '',
    this.turnstileSiteKey = '',
    this.sentryDsn = '',
    this.googleWebClientId = '',
    this.firebaseProjectId = '',
    this.firebaseMessagingSenderId = '',
    this.firebaseApiKeyAndroid = '',
    this.firebaseAppIdAndroid = '',
    this.firebaseApiKeyWeb = '',
    this.firebaseAppIdWeb = '',
    this.firebaseVapidKey = '',
  });

  /// Reads the settings passed with `--dart-define-from-file`.
  static ConfigRead fromEnvironment() {
    return fromValues(const {
      'APP_ENV': String.fromEnvironment('APP_ENV'),
      'SUPABASE_URL': String.fromEnvironment('SUPABASE_URL'),
      'SUPABASE_PUBLISHABLE_KEY': String.fromEnvironment(
        'SUPABASE_PUBLISHABLE_KEY',
      ),
      'WEB_APP_URL': String.fromEnvironment('WEB_APP_URL'),
      'TURNSTILE_SITE_KEY': String.fromEnvironment('TURNSTILE_SITE_KEY'),
      'SENTRY_DSN': String.fromEnvironment('SENTRY_DSN'),
      'GOOGLE_WEB_CLIENT_ID': String.fromEnvironment('GOOGLE_WEB_CLIENT_ID'),
      'FIREBASE_PROJECT_ID': String.fromEnvironment('FIREBASE_PROJECT_ID'),
      'FIREBASE_MESSAGING_SENDER_ID': String.fromEnvironment(
        'FIREBASE_MESSAGING_SENDER_ID',
      ),
      'FIREBASE_API_KEY_ANDROID': String.fromEnvironment(
        'FIREBASE_API_KEY_ANDROID',
      ),
      'FIREBASE_APP_ID_ANDROID': String.fromEnvironment(
        'FIREBASE_APP_ID_ANDROID',
      ),
      'FIREBASE_API_KEY_WEB': String.fromEnvironment('FIREBASE_API_KEY_WEB'),
      'FIREBASE_APP_ID_WEB': String.fromEnvironment('FIREBASE_APP_ID_WEB'),
      'FIREBASE_VAPID_KEY': String.fromEnvironment('FIREBASE_VAPID_KEY'),
    });
  }

  /// Reads [values], and names the first setting that stops the app.
  static ConfigRead fromValues(Map<String, String> values) {
    for (final name in requiredSettings) {
      final value = values[name];
      if (value == null || value.isEmpty) {
        return ConfigMissing(name);
      }
    }

    // NFR-03. Android's own rule doesn't cover Flutter's connections. Anything
    // but local is checked, so a misspelled APP_ENV can't turn this off.
    if (values['APP_ENV'] != 'local') {
      for (final name in _addressSettings) {
        final address = values[name] ?? '';
        if (address.isNotEmpty && !address.startsWith('https://')) {
          return ConfigInsecure(name);
        }
      }
    }

    return ConfigReady(
      Config(
        appEnvironment: values['APP_ENV']!,
        supabaseUrl: values['SUPABASE_URL']!,
        supabasePublishableKey: values['SUPABASE_PUBLISHABLE_KEY']!,
        webAppUrl: values['WEB_APP_URL'] ?? '',
        turnstileSiteKey: values['TURNSTILE_SITE_KEY'] ?? '',
        sentryDsn: values['SENTRY_DSN'] ?? '',
        googleWebClientId: values['GOOGLE_WEB_CLIENT_ID'] ?? '',
        firebaseProjectId: values['FIREBASE_PROJECT_ID'] ?? '',
        firebaseMessagingSenderId: values['FIREBASE_MESSAGING_SENDER_ID'] ?? '',
        firebaseApiKeyAndroid: values['FIREBASE_API_KEY_ANDROID'] ?? '',
        firebaseAppIdAndroid: values['FIREBASE_APP_ID_ANDROID'] ?? '',
        firebaseApiKeyWeb: values['FIREBASE_API_KEY_WEB'] ?? '',
        firebaseAppIdWeb: values['FIREBASE_APP_ID_WEB'] ?? '',
        firebaseVapidKey: values['FIREBASE_VAPID_KEY'] ?? '',
      ),
    );
  }

  static const requiredSettings = [
    'APP_ENV',
    'SUPABASE_URL',
    'SUPABASE_PUBLISHABLE_KEY',
  ];

  static const _addressSettings = ['SUPABASE_URL', 'WEB_APP_URL'];

  final String appEnvironment;
  final String supabaseUrl;
  final String supabasePublishableKey;
  final String webAppUrl;
  final String turnstileSiteKey;
  final String sentryDsn;
  final String googleWebClientId;
  final String firebaseProjectId;
  final String firebaseMessagingSenderId;
  final String firebaseApiKeyAndroid;
  final String firebaseAppIdAndroid;
  final String firebaseApiKeyWeb;
  final String firebaseAppIdWeb;
  final String firebaseVapidKey;

  bool get isLocal => appEnvironment == 'local';

  @override
  List<Object?> get props => [
    appEnvironment,
    supabaseUrl,
    supabasePublishableKey,
    webAppUrl,
    turnstileSiteKey,
    sentryDsn,
    googleWebClientId,
    firebaseProjectId,
    firebaseMessagingSenderId,
    firebaseApiKeyAndroid,
    firebaseAppIdAndroid,
    firebaseApiKeyWeb,
    firebaseAppIdWeb,
    firebaseVapidKey,
  ];
}

/// Whether the app can start with its settings.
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
final class ConfigMissing extends ConfigRead {
  const new(this.name);

  final String name;

  @override
  List<Object?> get props => [name];
}

/// An address that must use HTTPS doesn't. [name] is the setting's name.
final class ConfigInsecure extends ConfigRead {
  const new(this.name);

  final String name;

  @override
  List<Object?> get props => [name];
}
