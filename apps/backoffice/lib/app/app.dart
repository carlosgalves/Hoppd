import 'package:backoffice/app/config.dart';
import 'package:backoffice/presentation/start/missing_settings_screen.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// The Backoffice. Features are added in later issues.
class BackofficeApp extends StatelessWidget {
  /// Creates the Backoffice.
  const new({required this.settings, super.key});

  final ConfigRead settings;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: HoppdTheme.light(),
      darkTheme: HoppdTheme.dark(),
      home: switch (settings) {
        ConfigMissing(:final name) => MissingSettingsScreen(name: name),
        ConfigReady() => const _StartScreen(),
      },
    );
  }
}

class _StartScreen extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text(
          'Backoffice',
          style: HoppdTypography.of(context).screenTitle,
        ),
      ),
    );
  }
}
