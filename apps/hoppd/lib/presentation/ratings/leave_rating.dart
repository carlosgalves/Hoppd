import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:hoppd/l10n/generated/app_localizations.dart';

/// Asks whether to lose what was entered (UC-RAT-01, 4a). Closing the question
/// keeps the rating.
Future<bool> confirmLeavingRating(BuildContext context) async {
  final colors = HoppdColors.of(context);
  final spacing = HoppdSpacing.of(context);
  final compact =
      HoppdWindow.sizeOf(MediaQuery.sizeOf(context).width) ==
      HoppdWindowSize.compact;
  final leave = compact
      ? await showModalBottomSheet<bool>(
          context: context,
          isScrollControlled: true,
          backgroundColor: colors.background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(spacing.cornerSheet),
            ),
          ),
          builder: (context) => const SafeArea(child: _LeaveRating()),
        )
      : await showDialog<bool>(
          context: context,
          builder: (context) => Dialog(
            backgroundColor: colors.background,
            constraints: const BoxConstraints(maxWidth: 448),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(spacing.cornerSheet),
            ),
            child: const _LeaveRating(),
          ),
        );
  return leave ?? false;
}

class _LeaveRating extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = HoppdSpacing.of(context);
    final typography = HoppdTypography.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.all(spacing.space24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.rateBeerLeaveTitle, style: typography.screenTitle),
          SizedBox(height: spacing.space8),
          Text(
            l10n.rateBeerLeaveMessage,
            style: typography.body.copyWith(
              color: HoppdColors.of(context).textMuted,
            ),
          ),
          SizedBox(height: spacing.space24),
          HoppdMainButton(
            label: l10n.rateBeerKeep,
            onPressed: () => Navigator.of(context).pop(false),
          ),
          SizedBox(height: spacing.space12),
          HoppdDangerButton(
            label: l10n.rateBeerLeave,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
  }
}
