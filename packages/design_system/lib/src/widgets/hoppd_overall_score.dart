import 'package:design_system/src/theme/hoppd_colors.dart';
import 'package:design_system/src/theme/hoppd_spacing.dart';
import 'package:design_system/src/theme/hoppd_typography.dart';
import 'package:flutter/material.dart';

/// The calculated overall score. It asks for all three scores until it has one.
class HoppdOverallScore extends StatelessWidget {
  const new({
    required this.label,
    required this.emptyText,
    this.valueText,
    super.key,
  });

  final String label;
  final String emptyText;
  final String? valueText;

  @override
  Widget build(BuildContext context) {
    final colors = HoppdColors.of(context);
    final spacing = HoppdSpacing.of(context);
    final typography = HoppdTypography.of(context);
    final value = valueText;

    return Semantics(
      enabled: false,
      label: value == null ? '$label, $emptyText' : '$label, $value',
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(spacing.cornerControl),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: spacing.space16,
              vertical: spacing.space12,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: typography.body.copyWith(color: colors.textMuted),
                  ),
                ),
                if (value == null)
                  Flexible(
                    child: Text(
                      emptyText,
                      textAlign: TextAlign.end,
                      style: typography.body.copyWith(color: colors.textMuted),
                    ),
                  )
                else
                  Text(
                    value,
                    style: typography.sectionTitle.copyWith(
                      fontFeatures: HoppdTypography.tabularFigures,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
