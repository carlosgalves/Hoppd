import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:hoppd/app/app.dart';
import 'package:hoppd/app/config.dart';
import 'package:hoppd/app/dependencies_android.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  HoppdTheme.registerLicenses();
  final settings = Config.fromEnvironment();
  var startFailed = false;
  if (settings is ConfigReady) {
    try {
      await createAndroidDependencies(settings.config);
    } on Exception {
      startFailed = true;
    }
  }
  runApp(HoppdApp(settings: settings, startFailed: startFailed));
}
