import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:hoppd/app/app.dart';
import 'package:hoppd/app/config.dart';
import 'package:hoppd/app/dependencies.dart';
import 'package:hoppd/app/dependencies_web.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Real addresses, such as /beers/<id> and not /#/beers/<id> (ADR 0019).
  usePathUrlStrategy();
  // NFR-26: screen readers work on the web without turning anything on.
  SemanticsBinding.instance.ensureSemantics();
  HoppdTheme.registerLicenses();
  final settings = Config.fromEnvironment();
  var startFailed = false;
  Dependencies? dependencies;
  if (settings is ConfigReady) {
    try {
      dependencies = await createDependencies(settings.config);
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
