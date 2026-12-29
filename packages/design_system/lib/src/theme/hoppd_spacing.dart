import 'package:flutter/material.dart';

/// Space, corners and sizes of the design system.
@immutable
class HoppdSpacing extends ThemeExtension<HoppdSpacing> {
  const new();

  static const instance = HoppdSpacing();

  double get space4 => 4;
  double get space8 => 8;
  double get space12 => 12;
  double get space16 => 16;
  double get space24 => 24;
  double get space32 => 32;
  double get space48 => 48;
  double get space64 => 64;

  double get cornerSmall => 4;
  double get cornerCheckbox => 6;
  double get cornerControl => 12;
  double get cornerSheet => 20;

  double get controlHeight => 52;
  double get touchTarget => 48;
  double get icon => 24;
  double get iconBesideNote => 18;
  double get focusRingWidth => 2;
  double get focusRingGap => 4;
  double get fieldLabelGap => 6;
  double get formGroupGap => 12;
  double get formSectionGap => 24;

  double get navigationBarHeight => 72;
  double get navigationSideWidth => 88;
  double get topBarHeight => 64;
  double get addButtonPhone => 56;
  double get addButtonBar => 44;
  double get addButtonRise => 20;
  double get addMenuWidth => 256;
  double get addMenuRowHeight => 52;
  double get flag => 20;
  double get breweryLogo => 96;
  double get smallCardWidth => 160;
  double get breweryCardImage => 80;
  double get smallButtonHeight => 40;
  double get lowBeerCardPhotoHeight => 112;
  double get tallBeerCardPhotoHeight => 160;
  double get smallBeerCardPhotoHeight => 120;
  double get sliderThumb => 24;
  double get pickerStar => 48;
  double get smallStar => 16;
  double get averageStar => 20;

  /// A ring 4 away from a control with corners of 12 has corners of 16.
  double focusRingCorner(double controlCorner) => controlCorner + focusRingGap;

  static HoppdSpacing of(BuildContext context) {
    return Theme.of(context).extension<HoppdSpacing>() ?? instance;
  }

  @override
  HoppdSpacing copyWith() => this;

  @override
  HoppdSpacing lerp(ThemeExtension<HoppdSpacing>? other, double t) => this;
}
