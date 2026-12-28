import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:hoppd/l10n/generated/app_localizations.dart';

/// Placeholder at `/` until Home exists.
class StartScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(HoppdWindow.sideMargin(width)),
          child: Center(
            child: Text(
              AppLocalizations.of(context).appTitle,
              style: HoppdTypography.of(context).screenTitle,
            ),
          ),
        ),
      ),
    );
  }
}
