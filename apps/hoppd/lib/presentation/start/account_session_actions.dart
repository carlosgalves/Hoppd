import 'package:design_system/design_system.dart';
import 'package:domain/accounts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hoppd/l10n/generated/app_localizations.dart';
import 'package:hoppd/presentation/accounts/sign_out_sheet.dart';

/// Temporary sign-in, sign-up and sign-out on Home until Profile exists.
class AccountSessionActions extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    AccountRepository? accounts;
    try {
      accounts = context.read<AccountRepository>();
    } on ProviderNotFoundException {
      accounts = null;
    }
    if (accounts == null) return const SizedBox.shrink();

    return Expanded(
      child: Column(
        children: [
          const Spacer(),
          StreamBuilder<Session?>(
            stream: accounts.watchSession(),
            initialData: accounts.currentSession,
            builder: (context, snapshot) {
              final signedIn =
                  snapshot.data != null && snapshot.data?.isAdmin != true;
              if (signedIn) {
                return HoppdSecondButton(
                  label: l10n.signOutTitle,
                  onPressed: () => showSignOutSheet(context),
                );
              }
              return Column(
                children: [
                  HoppdMainButton(
                    label: l10n.signInTitle,
                    onPressed: () => context.go('/sign-in?from=/'),
                  ),
                  SizedBox(height: HoppdSpacing.of(context).space12),
                  HoppdSecondButton(
                    label: l10n.signUpTitle,
                    onPressed: () => context.go('/sign-up?from=/'),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
