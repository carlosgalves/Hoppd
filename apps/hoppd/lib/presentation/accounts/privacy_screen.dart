import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:hoppd/l10n/generated/app_localizations.dart';

/// Placeholder until the privacy policy issue is built.
class PrivacyScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(
            HoppdWindow.sideMargin(MediaQuery.sizeOf(context).width),
          ),
          child: Text(
            AppLocalizations.of(context).privacyPlaceholder,
            style: HoppdTypography.of(context).body,
          ),
        ),
      ),
    );
  }
}
