import 'package:design_system/src/theme/hoppd_colors.dart';
import 'package:design_system/src/theme/hoppd_spacing.dart';
import 'package:design_system/src/theme/hoppd_typography.dart';
import 'package:flutter/material.dart';

/// A beer photo, shown whole on `picture`. Without one, the bottle.
class HoppdPhoto extends StatelessWidget {
  const new({this.image, super.key});

  final ImageProvider? image;

  static const bottle = AssetImage(
    'assets/placeholder_beer.webp',
    package: HoppdTypography.package,
  );

  @override
  Widget build(BuildContext context) {
    final colors = HoppdColors.of(context);
    final spacing = HoppdSpacing.of(context);

    return ColoredBox(
      color: colors.picture,
      child: Padding(
        padding: EdgeInsets.all(spacing.space8),
        child: image == null
            ? const _Bottle()
            : Image(
                image: image!,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const _Bottle(),
              ),
      ),
    );
  }
}

class _Bottle extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return const Image(
      image: HoppdPhoto.bottle,
      fit: BoxFit.contain,
      excludeFromSemantics: true,
    );
  }
}
