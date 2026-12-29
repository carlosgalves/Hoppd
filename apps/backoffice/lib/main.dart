import 'package:backoffice/app/app.dart';
import 'package:backoffice/app/config.dart';
import 'package:backoffice/app/dependencies.dart';
import 'package:backoffice/app/router.dart';
import 'package:design_system/design_system.dart';
import 'package:domain/backoffice.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  HoppdTheme.registerLicenses();
  final settings = Config.fromEnvironment();
  Dependencies? dependencies;
  if (settings is ConfigReady) {
    try {
      dependencies = await createDependencies(
        url: settings.config.supabaseUrl,
        publishableKey: settings.config.supabasePublishableKey,
      );
      await RestoreBackofficeSession(
        dependencies.accounts,
        dependencies.admins,
      )();
    } on Exception {
      dependencies = null;
    }
  }
  runApp(
    BackofficeApp(
      settings: settings,
      accounts: dependencies?.accounts,
      admins: dependencies?.admins,
      runningOnLocalhost: isBackofficeHost(Uri.base),
    ),
  );
}
