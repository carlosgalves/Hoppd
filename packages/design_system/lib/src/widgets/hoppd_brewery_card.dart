import 'package:design_system/src/theme/hoppd_colors.dart';
import 'package:design_system/src/theme/hoppd_spacing.dart';
import 'package:design_system/src/theme/hoppd_typography.dart';
import 'package:design_system/src/widgets/hoppd_card_surface.dart';
import 'package:design_system/src/widgets/hoppd_flag.dart';
import 'package:design_system/src/widgets/hoppd_link.dart';
import 'package:flutter/material.dart';

/// One brewery in search: image or first letter, name, country and beer count.
class HoppdBreweryCard extends StatelessWidget {
  const new({
    required this.name,
    required this.country,
    required this.beerCount,
    required this.onPressed,
    this.image,
    this.countryCode,
    super.key,
  });

  final String name;
  final String country;
  final String beerCount;
  final VoidCallback? onPressed;
  final ImageProvider? image;
  final String? countryCode;

  @override
  Widget build(BuildContext context) {
    final colors = HoppdColors.of(context);
    final spacing = HoppdSpacing.of(context);
    final typography = HoppdTypography.of(context);
    final letter = name.isEmpty ? '' : name.characters.first.toUpperCase();

    return HoppdLink(
      label: '$name, $country, $beerCount',
      onPressed: onPressed,
      corner: spacing.cornerControl,
      child: HoppdCardSurface(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: spacing.breweryCardImage),
          child: Row(
            children: [
              SizedBox(
                width: spacing.breweryCardImage,
                height: spacing.breweryCardImage,
                child: ColoredBox(
                  color: colors.picture,
                  child: image == null
                      ? Center(
                          child: Text(
                            letter,
                            style: typography.sectionTitle.copyWith(
                              color: colors.onPicture,
                            ),
                          ),
                        )
                      : Padding(
                          padding: EdgeInsets.all(spacing.space8),
                          child: Image(
                            image: image!,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return Center(
                                child: Text(
                                  letter,
                                  style: typography.sectionTitle.copyWith(
                                    color: colors.onPicture,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.all(spacing.space12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(name, style: typography.bodyStrong),
                      SizedBox(height: spacing.space8),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          return Wrap(
                            spacing: spacing.space12,
                            runSpacing: spacing.space4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: constraints.maxWidth,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (countryCode != null) ...[
                                      HoppdFlag(countryCode: countryCode!),
                                      SizedBox(width: spacing.space8),
                                    ],
                                    Flexible(
                                      child: Text(
                                        country,
                                        style: typography.note.copyWith(
                                          color: colors.textMuted,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                beerCount,
                                style: typography.note.copyWith(
                                  color: colors.textMuted,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
