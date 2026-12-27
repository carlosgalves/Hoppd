import 'package:design_system/src/theme/hoppd_colors.dart';
import 'package:design_system/src/theme/hoppd_spacing.dart';
import 'package:design_system/src/theme/hoppd_typography.dart';
import 'package:flutter/material.dart';

enum HoppdNoteKind { hint, success, error }

/// A hint, a tick when a rule is met, or an icon and what to do when it isn't.
class HoppdNote extends StatelessWidget {
  const new({required this.text, this.kind = HoppdNoteKind.hint, super.key});

  const new hint(this.text, {super.key}) : kind = HoppdNoteKind.hint;

  const new success(this.text, {super.key}) : kind = HoppdNoteKind.success;

  const new error(this.text, {super.key}) : kind = HoppdNoteKind.error;

  final String text;
  final HoppdNoteKind kind;

  @override
  Widget build(BuildContext context) {
    final colors = HoppdColors.of(context);
    final spacing = HoppdSpacing.of(context);
    final typography = HoppdTypography.of(context);
    final color = switch (kind) {
      HoppdNoteKind.hint => colors.textMuted,
      HoppdNoteKind.success => colors.success,
      HoppdNoteKind.error => colors.error,
    };
    final icon = switch (kind) {
      HoppdNoteKind.hint => null,
      HoppdNoteKind.success => Icons.check,
      HoppdNoteKind.error => Icons.error_outline,
    };

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (icon != null) ...[
          Icon(icon, size: spacing.iconBesideNote, color: color),
          SizedBox(width: spacing.space4),
        ],
        Expanded(
          child: Text(text, style: typography.note.copyWith(color: color)),
        ),
      ],
    );
  }
}
