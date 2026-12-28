import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:hoppd/l10n/generated/app_localizations.dart';

/// Shown when Hoppd hits an unexpected error (ADR 0015).
class UnexpectedErrorScreen extends StatelessWidget {
  const new({required this.reference, required this.onTryAgain, super.key});

  final String reference;
  final VoidCallback onTryAgain;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final width = MediaQuery.sizeOf(context).width;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(HoppdWindow.sideMargin(width)),
          child: Align(
            alignment: Alignment.topLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: HoppdFailed(
                title: l10n.unexpectedErrorTitle,
                message: l10n.unexpectedErrorMessage,
                tryAgainLabel: l10n.commonTryAgain,
                onTryAgain: onTryAgain,
                reference: reference,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
