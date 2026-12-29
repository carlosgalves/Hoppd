import 'package:design_system/src/theme/hoppd_colors.dart';
import 'package:design_system/src/theme/hoppd_spacing.dart';
import 'package:design_system/src/theme/hoppd_typography.dart';
import 'package:flutter/material.dart';

/// An error that belongs to no single field, on `errorSurface`.
class HoppdMessage extends StatelessWidget {
  const new({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = HoppdColors.of(context);
    final spacing = HoppdSpacing.of(context);
    final typography = HoppdTypography.of(context);

    return Semantics(
      // Alone, or a dialog around it takes its words and nobody hears them.
      container: true,
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.errorSurface,
          borderRadius: BorderRadius.circular(spacing.cornerControl),
        ),
        child: Padding(
          padding: EdgeInsets.all(spacing.space12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.error_outline,
                size: spacing.icon,
                color: colors.error,
              ),
              SizedBox(width: spacing.space8),
              Expanded(
                child: Text(
                  text,
                  style: typography.body.copyWith(color: colors.error),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
