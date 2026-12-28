import 'package:design_system/design_system.dart';
import 'package:domain/accounts.dart';
import 'package:domain/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hoppd/l10n/generated/app_localizations.dart';

/// Asks whether to sign out of this device or of all (UC-ACC-08).
Future<void> showSignOutSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    builder: (context) => const SignOutSheet(),
  );
}

class SignOutSheet extends StatefulWidget {
  const new({super.key});

  @override
  State<SignOutSheet> createState() => _SignOutSheetState();
}

class _SignOutSheetState extends State<SignOutSheet> {
  var _stillSignedIn = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = HoppdSpacing.of(context);
    return Padding(
      padding: EdgeInsets.all(spacing.space24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.signOutTitle,
            style: HoppdTypography.of(context).screenTitle,
          ),
          SizedBox(height: spacing.space12),
          Text(l10n.signOutMessage, style: HoppdTypography.of(context).body),
          if (_stillSignedIn) ...[
            SizedBox(height: spacing.space12),
            HoppdMessage(text: l10n.signOutStillSignedIn),
          ],
          SizedBox(height: spacing.space24),
          HoppdMainButton(
            label: l10n.signOutThisDevice,
            onPressed: () => _signOut(context, allDevices: false),
          ),
          SizedBox(height: spacing.space12),
          HoppdSecondButton(
            label: l10n.signOutAllDevices,
            onPressed: () => _signOut(context, allDevices: true),
          ),
          SizedBox(height: spacing.space12),
          HoppdSecondButton(
            label: l10n.signOutStay,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  Future<void> _signOut(
    BuildContext context, {
    required bool allDevices,
  }) async {
    final result = await SignOut(context.read<AccountRepository>())(
      allDevices: allDevices,
    );
    if (!context.mounted) return;
    if (result is Failed<void> &&
        result.failure is BreaksRule &&
        (result.failure as BreaksRule).code == 'others_still_signed_in') {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).signOutOthersStay)),
      );
      return;
    }
    if (result is Failed<void>) {
      setState(() => _stillSignedIn = true);
      return;
    }
    Navigator.of(context).pop();
  }
}
