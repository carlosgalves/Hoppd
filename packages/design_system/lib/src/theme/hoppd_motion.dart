import 'package:flutter/material.dart';

/// Durations and curves of the design system.
@immutable
class HoppdMotion extends ThemeExtension<HoppdMotion> {
  const new();

  static const instance = HoppdMotion();

  Duration get tap => const Duration(milliseconds: 100);
  Duration get menu => const Duration(milliseconds: 250);
  Duration get sheet => const Duration(milliseconds: 400);
  Duration get close => const Duration(milliseconds: 150);
  Duration get pour => const Duration(milliseconds: 500);
  Curve get curve => Curves.easeOut;

  static HoppdMotion of(BuildContext context) {
    return Theme.of(context).extension<HoppdMotion>() ?? instance;
  }

  /// When the device asks for less motion, things fade instead of moving.
  Duration duration(BuildContext context, Duration moving) {
    return MediaQuery.disableAnimationsOf(context) ? tap : moving;
  }

  @override
  HoppdMotion copyWith() => this;

  @override
  HoppdMotion lerp(ThemeExtension<HoppdMotion>? other, double t) => this;
}
