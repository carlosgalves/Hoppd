import 'package:design_system/design_system.dart';
import 'package:domain/core.dart';
import 'package:flutter/material.dart';

/// Shown when a saved Admin session could not be checked.
class RestoreFailedScreen extends StatelessWidget {
  const new({required this.failure, required this.onTryAgain, super.key});

  final Failure failure;
  final VoidCallback onTryAgain;

  @override
  Widget build(BuildContext context) {
    final spacing = HoppdSpacing.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final message = failure is NoConnection
        ? 'No connection. Check it and try again.'
        : "The Backoffice can't sign you in.";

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
                  HoppdMessage(text: message),
                  SizedBox(height: spacing.space16),
                  HoppdSecondButton(label: 'Try again', onPressed: onTryAgain),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
