import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:hoppd/app/app.dart';
import 'package:hoppd/app/config.dart';
import 'package:hoppd/app/dependencies.dart';
import 'package:hoppd/app/dependencies_android.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  HoppdTheme.registerLicenses();
  final settings = Config.fromEnvironment();
  var startFailed = false;
  Dependencies? dependencies;
  if (settings is ConfigReady) {
    try {
      dependencies = await createAndroidDependencies(settings.config);
    } on Exception {
      startFailed = true;
    }
  }
  runApp(
    HoppdApp(
      settings: settings,
      startFailed: startFailed,
      accounts: dependencies?.accounts,
      catalog: dependencies?.catalog,
      catalogViews: dependencies?.catalogViews,
      ratings: dependencies?.ratings,
    ),
  );
}
