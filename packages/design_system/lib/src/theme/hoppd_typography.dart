import 'package:flutter/material.dart';

/// Text styles of the design system. Fonts are bundled with this package.
@immutable
class HoppdTypography extends ThemeExtension<HoppdTypography> {
  const new({
    required this.displayTitle,
    required this.screenTitle,
    required this.sectionTitle,
    required this.body,
    required this.bodyStrong,
    required this.button,
    required this.label,
    required this.note,
  });

  factory from(Color color) {
    TextStyle sansita({
      required double size,
      required double height,
      required FontWeight weight,
      double letterSpacing = 0,
    }) {
      return TextStyle(
        fontFamily: sansitaFamily,
        package: package,
        fontSize: size,
        height: height / size,
        fontWeight: weight,
        letterSpacing: letterSpacing,
        color: color,
      );
    }

    TextStyle figtree({
      required double size,
      required double height,
      required FontWeight weight,
    }) {
      return TextStyle(
        fontFamily: figtreeFamily,
        package: package,
        fontSize: size,
        height: height / size,
        fontWeight: weight,
        color: color,
      );
    }

    return HoppdTypography(
      displayTitle: sansita(
        size: 36,
        height: 44,
        weight: FontWeight.w700,
        letterSpacing: 36 * -0.01,
      ),
      screenTitle: sansita(
        size: 28,
        height: 34,
        weight: FontWeight.w700,
        letterSpacing: 28 * -0.01,
      ),
      sectionTitle: sansita(size: 20, height: 26, weight: FontWeight.w700),
      body: figtree(size: 16, height: 24, weight: FontWeight.w400),
      bodyStrong: figtree(size: 16, height: 24, weight: FontWeight.w600),
      button: figtree(size: 16, height: 21, weight: FontWeight.w600),
      label: figtree(size: 14, height: 20, weight: FontWeight.w600),
      note: figtree(size: 14, height: 20, weight: FontWeight.w400),
    );
  }

  static const package = 'design_system';
  static const sansitaFamily = 'Sansita';
  static const figtreeFamily = 'Figtree';

  /// Digits of equal width, so that scores, prices and amounts line up.
  static const tabularFigures = [FontFeature.tabularFigures()];

  final TextStyle displayTitle;
  final TextStyle screenTitle;
  final TextStyle sectionTitle;
  final TextStyle body;
  final TextStyle bodyStrong;
  final TextStyle button;
  final TextStyle label;
  final TextStyle note;

  static HoppdTypography of(BuildContext context) {
    return Theme.of(context).extension<HoppdTypography>()!;
  }

  @override
  HoppdTypography copyWith({
    TextStyle? displayTitle,
    TextStyle? screenTitle,
    TextStyle? sectionTitle,
    TextStyle? body,
    TextStyle? bodyStrong,
    TextStyle? button,
    TextStyle? label,
    TextStyle? note,
  }) {
    return HoppdTypography(
      displayTitle: displayTitle ?? this.displayTitle,
      screenTitle: screenTitle ?? this.screenTitle,
      sectionTitle: sectionTitle ?? this.sectionTitle,
      body: body ?? this.body,
      bodyStrong: bodyStrong ?? this.bodyStrong,
      button: button ?? this.button,
      label: label ?? this.label,
      note: note ?? this.note,
    );
  }

  @override
  HoppdTypography lerp(ThemeExtension<HoppdTypography>? other, double t) {
    if (other is! HoppdTypography) {
      return this;
    }
    return HoppdTypography(
      displayTitle: TextStyle.lerp(displayTitle, other.displayTitle, t)!,
      screenTitle: TextStyle.lerp(screenTitle, other.screenTitle, t)!,
      sectionTitle: TextStyle.lerp(sectionTitle, other.sectionTitle, t)!,
      body: TextStyle.lerp(body, other.body, t)!,
      bodyStrong: TextStyle.lerp(bodyStrong, other.bodyStrong, t)!,
      button: TextStyle.lerp(button, other.button, t)!,
      label: TextStyle.lerp(label, other.label, t)!,
      note: TextStyle.lerp(note, other.note, t)!,
    );
  }
}
