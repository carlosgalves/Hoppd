import 'package:design_system/src/theme/hoppd_colors.dart';
import 'package:design_system/src/theme/hoppd_spacing.dart';
import 'package:flutter/material.dart';

/// A brewery logo on a 96 px `picture` square. Without a logo, nothing.
class HoppdBreweryLogo extends StatefulWidget {
  const new({this.image, super.key});

  final ImageProvider? image;

  @override
  State<HoppdBreweryLogo> createState() => _HoppdBreweryLogoState();
}

class _HoppdBreweryLogoState extends State<HoppdBreweryLogo> {
  var _failed = false;

  @override
  void didUpdateWidget(HoppdBreweryLogo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.image != widget.image) {
      _failed = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.image == null || _failed) {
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
            image: widget.image!,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  setState(() => _failed = true);
                }
              });
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }
}
