import 'package:design_system/src/theme/hoppd_colors.dart';
import 'package:design_system/src/theme/hoppd_motion.dart';
import 'package:design_system/src/theme/hoppd_spacing.dart';
import 'package:design_system/src/theme/hoppd_typography.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Light and dark [ThemeData] for Hoppd and the Backoffice.
abstract final class HoppdTheme {
  static ThemeData light() => _theme(HoppdColors.light, Brightness.light);

  static ThemeData dark() => _theme(HoppdColors.dark, Brightness.dark);

  /// Registers the font licences and the flags' MIT licence.
  static void registerLicenses() {
    LicenseRegistry.addLicense(() async* {
      yield LicenseEntryWithLineBreaks(
        ['Sansita'],
        await rootBundle.loadString(
          'packages/design_system/fonts/Sansita-OFL.txt',
        ),
      );
      yield LicenseEntryWithLineBreaks(
        ['Figtree'],
        await rootBundle.loadString(
          'packages/design_system/fonts/Figtree-OFL.txt',
        ),
      );
      yield LicenseEntryWithLineBreaks(
        ['circle-flags'],
        await rootBundle.loadString(
          'packages/design_system/assets/flags/LICENSE.md',
        ),
      );
    });
  }

  static ThemeData _theme(HoppdColors colors, Brightness brightness) {
    final typography = HoppdTypography.from(colors.text);
    final textTheme = TextTheme(
      displayLarge: typography.displayTitle,
      headlineMedium: typography.screenTitle,
      titleLarge: typography.sectionTitle,
      bodyLarge: typography.body,
      bodyMedium: typography.body,
      labelLarge: typography.button,
      labelMedium: typography.label,
      bodySmall: typography.note,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily:
          'packages/${HoppdTypography.package}/${HoppdTypography.figtreeFamily}',
      scaffoldBackgroundColor: colors.background,
      canvasColor: colors.background,
      dividerColor: colors.divider,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      splashColor: Colors.transparent,
      hoverColor: Colors.transparent,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: colors.primary,
        onPrimary: colors.onPrimary,
        secondary: colors.link,
        onSecondary: colors.background,
        error: colors.error,
        onError: colors.background,
        surface: colors.background,
        onSurface: colors.text,
      ),
      textTheme: textTheme,
      iconTheme: IconThemeData(color: colors.text, size: 24),
      // `primary` can't be read as text on `background`.
      datePickerTheme: DatePickerThemeData(
        cancelButtonStyle: TextButton.styleFrom(foregroundColor: colors.link),
        confirmButtonStyle: TextButton.styleFrom(foregroundColor: colors.link),
      ),
      extensions: [
        colors,
        typography,
        HoppdSpacing.instance,
        HoppdMotion.instance,
      ],
    );
  }
}
