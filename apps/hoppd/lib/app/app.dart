import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// The empty shell of the app. Features are added in later issues.
class HoppdApp extends StatelessWidget {
  /// Creates the app.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: HoppdTheme.light(),
      darkTheme: HoppdTheme.dark(),
      home: const _StartScreen(),
    );
  }
}

class _StartScreen extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text('Hoppd', style: HoppdTypography.of(context).screenTitle),
      ),
    );
  }
}
