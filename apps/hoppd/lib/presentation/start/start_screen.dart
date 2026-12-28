import 'package:design_system/design_system.dart';
import 'package:domain/accounts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hoppd/l10n/generated/app_localizations.dart';

/// Placeholder at `/` until Home exists.
class StartScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final l10n = AppLocalizations.of(context);
    AccountRepository? accounts;
    try {
      accounts = context.read<AccountRepository>();
    } on ProviderNotFoundException {
      accounts = null;
    }

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(HoppdWindow.sideMargin(width)),
          child: Column(
            children: [
              const Spacer(),
              Text(
                l10n.appTitle,
                style: HoppdTypography.of(context).screenTitle,
              ),
              const Spacer(),
              if (accounts != null)
                HoppdSecondButton(
                  label: l10n.signUpTitle,
                  onPressed: () => context.go('/sign-up?from=/'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
