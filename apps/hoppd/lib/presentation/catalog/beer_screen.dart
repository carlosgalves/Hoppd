import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:hoppd/l10n/generated/app_localizations.dart';

/// Placeholder at `/beers/<id>` until a beer can be opened.
class BeerScreen extends StatelessWidget {
  const new({required this.beerId, super.key});

  final String beerId;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final l10n = AppLocalizations.of(context);

    return Title(
      title: l10n.beerPlaceholderTitle,
      color: HoppdColors.of(context).text,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(HoppdWindow.sideMargin(width)),
          child: Align(
            alignment: Alignment.topLeft,
            child: Text(
              '${l10n.beerPlaceholderTitle} $beerId',
              style: HoppdTypography.of(context).screenTitle,
            ),
          ),
        ),
      ),
    );
  }
}
