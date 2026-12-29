import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:hoppd/l10n/generated/app_localizations.dart';

/// Placeholder at `/breweries/<id>` until a brewery can be opened.
class BreweryScreen extends StatelessWidget {
  const new({required this.breweryId, super.key});

  final String breweryId;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final l10n = AppLocalizations.of(context);

    return Title(
      title: l10n.breweryPlaceholderTitle,
      color: HoppdColors.of(context).text,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(HoppdWindow.sideMargin(width)),
          child: Align(
            alignment: Alignment.topLeft,
            child: Text(
              '${l10n.breweryPlaceholderTitle} $breweryId',
              style: HoppdTypography.of(context).screenTitle,
            ),
          ),
        ),
      ),
    );
  }
}
