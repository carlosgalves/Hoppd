import 'package:backoffice/app/app.dart';
import 'package:backoffice/app/config.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  HoppdTheme.registerLicenses();
  runApp(BackofficeApp(settings: Config.fromEnvironment()));
}
