import 'package:design_system/src/theme/hoppd_colors.dart';
import 'package:design_system/src/theme/hoppd_spacing.dart';
import 'package:design_system/src/theme/hoppd_typography.dart';
import 'package:design_system/src/widgets/hoppd_link.dart';
import 'package:flutter/material.dart';

/// One place in the Backoffice menu.
class HoppdBackofficePlace {
  const new({required this.label});

  final String label;
}

/// The side menu of the Backoffice: places that exist, the environment,
/// the Admin's email, and Sign out.
class HoppdBackofficeMenu extends StatelessWidget {
  const new({
    required this.places,
    required this.currentIndex,
    required this.onPlaceSelected,
    required this.environmentLabel,
    required this.isProduction,
    required this.email,
    required this.signOutLabel,
    required this.onSignOut,
    super.key,
  });

  final List<HoppdBackofficePlace> places;
  final int currentIndex;
  final ValueChanged<int> onPlaceSelected;
  final String environmentLabel;
  final bool isProduction;
  final String email;
  final String signOutLabel;
  final VoidCallback onSignOut;

  static const width = 264.0;

  @override
  Widget build(BuildContext context) {
    final colors = HoppdColors.of(context);
    final spacing = HoppdSpacing.of(context);
    final typography = HoppdTypography.of(context);

    return Material(
      color: colors.background,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(right: BorderSide(color: colors.divider)),
        ),
        child: SizedBox(
          width: width,
          child: Padding(
            padding: EdgeInsets.all(spacing.space16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Hoppd', style: typography.displayTitle),
                Text(
                  'Backoffice',
                  style: typography.note.copyWith(color: colors.textMuted),
                ),
                SizedBox(height: spacing.space16),
                _EnvironmentLabel(
                  label: environmentLabel,
                  isProduction: isProduction,
                ),
                SizedBox(height: spacing.space24),
                for (var index = 0; index < places.length; index++) ...[
                  _PlaceButton(
                    label: places[index].label,
                    isCurrent: index == currentIndex,
                    onPressed: () => onPlaceSelected(index),
                  ),
                  SizedBox(height: spacing.space8),
                ],
                const Spacer(),
                Text(email, style: typography.note),
                SizedBox(height: spacing.space8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: HoppdLink(
                    label: signOutLabel,
                    onPressed: onSignOut,
                    corner: spacing.cornerSmall,
                    child: Text(
                      signOutLabel,
                      style: typography.bodyStrong.copyWith(color: colors.link),
                    ),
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

class _EnvironmentLabel extends StatelessWidget {
  const new({required this.label, required this.isProduction});

  final String label;
  final bool isProduction;

  @override
  Widget build(BuildContext context) {
    final colors = HoppdColors.of(context);
    final spacing = HoppdSpacing.of(context);
    final typography = HoppdTypography.of(context);
    final background = isProduction ? colors.error : colors.surface;
    final foreground = isProduction ? colors.errorSurface : colors.text;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(spacing.cornerSmall),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: spacing.space12,
          vertical: spacing.space8,
        ),
        child: Text(label, style: typography.label.copyWith(color: foreground)),
      ),
    );
  }
}

class _PlaceButton extends StatelessWidget {
  const new({
    required this.label,
    required this.isCurrent,
    required this.onPressed,
  });

  final String label;
  final bool isCurrent;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = HoppdColors.of(context);
    final spacing = HoppdSpacing.of(context);
    final typography = HoppdTypography.of(context);

    return Semantics(
      button: true,
      selected: isCurrent,
      child: Material(
        color: isCurrent ? colors.primary : colors.background,
        borderRadius: BorderRadius.circular(spacing.cornerControl),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(spacing.cornerControl),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: spacing.space12,
              vertical: spacing.space8,
            ),
            child: Text(
              label,
              style: typography.bodyStrong.copyWith(color: colors.text),
            ),
          ),
        ),
      ),
    );
  }
}
