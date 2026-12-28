import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:hoppd/l10n/generated/app_localizations.dart';

/// Shown when a required setting was left out of the build.
class MissingSettingsScreen extends StatelessWidget {
  const new({required this.name, super.key});

  final String name;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = HoppdSpacing.of(context);
    final width = MediaQuery.sizeOf(context).width;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(HoppdWindow.sideMargin(width)),
          child: Align(
            alignment: Alignment.topLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.missingSettingsTitle,
                    style: HoppdTypography.of(context).screenTitle,
                  ),
                  SizedBox(height: spacing.space16),
                  Text(
                    l10n.missingSettingsMessage(name),
                    style: HoppdTypography.of(context).body,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
