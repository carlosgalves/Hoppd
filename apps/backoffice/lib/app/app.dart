import 'package:flutter/material.dart';

/// The empty shell of the Backoffice. Features are added in later issues.
class BackofficeApp extends StatelessWidget {
  /// Creates the Backoffice.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(body: Center(child: Text('Backoffice'))),
    );
  }
}
