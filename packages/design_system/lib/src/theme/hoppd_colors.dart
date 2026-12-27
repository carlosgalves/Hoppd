import 'package:flutter/material.dart';

/// Colours named by use, so a screen never needs to know which theme is on.
@immutable
class HoppdColors extends ThemeExtension<HoppdColors> {
  const new({
    required this.background,
    required this.surface,
    required this.text,
    required this.textMuted,
    required this.divider,
    required this.outline,
    required this.primary,
    required this.primaryPressed,
    required this.onPrimary,
    required this.link,
    required this.error,
    required this.errorSurface,
    required this.success,
    required this.picture,
    required this.onPicture,
    required this.glass,
    required this.beer,
    required this.bubble,
    required this.foam,
    required this.onBeer,
  });

  static const light = HoppdColors(
    background: Color(0xFFFFFFFF),
    surface: Color(0xFFF6F3EE),
    text: Color(0xFF2A1A10),
    textMuted: Color(0xFF6B5646),
    divider: Color(0xFFE3DBD0),
    outline: Color(0xFF8C7765),
    primary: Color(0xFFF5AE1B),
    primaryPressed: Color(0xFFD89A1D),
    onPrimary: Color(0xFF2A1A10),
    link: Color(0xFF8A5100),
    error: Color(0xFFB42318),
    errorSurface: Color(0xFFFDECE9),
    success: Color(0xFF2F6B2F),
    picture: Color(0xFFF1ECE4),
    onPicture: Color(0xFF2A1A10),
    glass: Color(0xFFFBE6B8),
    beer: Color(0xFFF5AE1B),
    bubble: Color(0xFFFFD477),
    foam: Color(0xFFFFFFFF),
    onBeer: Color(0xFF2A1A10),
  );

  static const dark = HoppdColors(
    background: Color(0xFF1D130D),
    surface: Color(0xFF2A1D15),
    text: Color(0xFFF7EDE2),
    textMuted: Color(0xFFC7B3A0),
    divider: Color(0xFF443227),
    outline: Color(0xFF9C8571),
    primary: Color(0xFFF5AE1B),
    primaryPressed: Color(0xFFD89A1D),
    onPrimary: Color(0xFF2A1A10),
    link: Color(0xFFF9C04D),
    error: Color(0xFFFF9C8F),
    errorSurface: Color(0xFF43201A),
    success: Color(0xFF9CCB8E),
    picture: Color(0xFFBFA583),
    onPicture: Color(0xFF2A1A10),
    glass: Color(0xFF3A281C),
    beer: Color(0xFF0E0704),
    bubble: Color(0xFF3A2212),
    foam: Color(0xFFDDBF96),
    onBeer: Color(0xFFF0D9B8),
  );

  final Color background;
  final Color surface;
  final Color text;
  final Color textMuted;
  final Color divider;
  final Color outline;
  final Color primary;
  final Color primaryPressed;
  final Color onPrimary;
  final Color link;
  final Color error;
  final Color errorSurface;
  final Color success;
  final Color picture;
  final Color onPicture;
  final Color glass;
  final Color beer;
  final Color bubble;
  final Color foam;
  final Color onBeer;

  static HoppdColors of(BuildContext context) {
    return Theme.of(context).extension<HoppdColors>()!;
  }

  @override
  HoppdColors copyWith({
    Color? background,
    Color? surface,
    Color? text,
    Color? textMuted,
    Color? divider,
    Color? outline,
    Color? primary,
    Color? primaryPressed,
    Color? onPrimary,
    Color? link,
    Color? error,
    Color? errorSurface,
    Color? success,
    Color? picture,
    Color? onPicture,
    Color? glass,
    Color? beer,
    Color? bubble,
    Color? foam,
    Color? onBeer,
  }) {
    return HoppdColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      text: text ?? this.text,
      textMuted: textMuted ?? this.textMuted,
      divider: divider ?? this.divider,
      outline: outline ?? this.outline,
      primary: primary ?? this.primary,
      primaryPressed: primaryPressed ?? this.primaryPressed,
      onPrimary: onPrimary ?? this.onPrimary,
      link: link ?? this.link,
      error: error ?? this.error,
      errorSurface: errorSurface ?? this.errorSurface,
      success: success ?? this.success,
      picture: picture ?? this.picture,
      onPicture: onPicture ?? this.onPicture,
      glass: glass ?? this.glass,
      beer: beer ?? this.beer,
      bubble: bubble ?? this.bubble,
      foam: foam ?? this.foam,
      onBeer: onBeer ?? this.onBeer,
    );
  }

  @override
  HoppdColors lerp(ThemeExtension<HoppdColors>? other, double t) {
    if (other is! HoppdColors) {
      return this;
    }
    return HoppdColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      text: Color.lerp(text, other.text, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      outline: Color.lerp(outline, other.outline, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryPressed: Color.lerp(primaryPressed, other.primaryPressed, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      link: Color.lerp(link, other.link, t)!,
      error: Color.lerp(error, other.error, t)!,
      errorSurface: Color.lerp(errorSurface, other.errorSurface, t)!,
      success: Color.lerp(success, other.success, t)!,
      picture: Color.lerp(picture, other.picture, t)!,
      onPicture: Color.lerp(onPicture, other.onPicture, t)!,
      glass: Color.lerp(glass, other.glass, t)!,
      beer: Color.lerp(beer, other.beer, t)!,
      bubble: Color.lerp(bubble, other.bubble, t)!,
      foam: Color.lerp(foam, other.foam, t)!,
      onBeer: Color.lerp(onBeer, other.onBeer, t)!,
    );
  }
}
