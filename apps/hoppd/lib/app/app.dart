import 'package:flutter/material.dart';

/// The empty shell of the app. Features are added in later issues.
class HoppdApp extends StatelessWidget {
  /// Creates the app.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(body: Center(child: Text('Hoppd'))),
    );
  }
}
