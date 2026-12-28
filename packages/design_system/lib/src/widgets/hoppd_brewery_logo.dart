import 'package:design_system/src/theme/hoppd_colors.dart';
import 'package:design_system/src/theme/hoppd_spacing.dart';
import 'package:flutter/material.dart';

/// A brewery logo on a 96 px `picture` square. Without a logo, nothing.
class HoppdBreweryLogo extends StatelessWidget {
  const new({this.image, super.key});

  final ImageProvider? image;

  @override
  Widget build(BuildContext context) {
    if (image == null) {
      return const SizedBox.shrink();
    }

    final colors = HoppdColors.of(context);
    final spacing = HoppdSpacing.of(context);

    return SizedBox(
      width: spacing.breweryLogo,
      height: spacing.breweryLogo,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.picture,
          borderRadius: BorderRadius.circular(spacing.cornerControl),
        ),
        child: Padding(
          padding: EdgeInsets.all(spacing.space8),
          child: Image(
            image: image!,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) =>
                const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}
