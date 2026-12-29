import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Shown when the Backoffice is opened somewhere other than localhost (R-BO-01).
class LocalhostScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final spacing = HoppdSpacing.of(context);

    return Scaffold(
      body: Padding(
        padding: EdgeInsets.all(spacing.space32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'The Backoffice runs only on localhost',
              style: HoppdTypography.of(context).screenTitle,
            ),
            SizedBox(height: spacing.space16),
            Text(
              'Open it on this computer, at localhost.',
              style: HoppdTypography.of(context).body,
            ),
          ],
        ),
      ),
    );
  }
}
