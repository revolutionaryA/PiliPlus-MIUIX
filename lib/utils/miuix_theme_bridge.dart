import 'package:PiliPlus/utils/font_utils.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:flutter_miuix/miuix.dart';
import 'package:material_ui/material_ui.dart';

/// Bridges PiliPlus's theme settings (Light / Dark / Pure Black / Custom Seed /
/// Android Monet Dynamic Color) with `flutter_miuix`'s [MiuixThemeData],
/// uniting grouped surface tokens with MIUIX continuous
/// superellipse controls.
abstract final class MiuixThemeBridge {
  static MiuixColors lightColors = _minimalistLightBase();
  static MiuixColors darkColors = _minimalistDarkBase();

  static MiuixColors _minimalistLightBase() {
    return lightColorScheme().copy(
      primary: const Color(0xFF82BBF8),
      onPrimary: const Color(0xFF14283C),
      primaryVariant: const Color(0xFF2869AB),
      primaryContainer: const Color(0xFF82BBF8),
      onPrimaryContainer: const Color(0xFF14283C),
      secondary: const Color(0xFFE5E5EA),
      onSecondary: const Color(0xFF14283C),
      secondaryContainer: const Color(0xFFE9EFF6),
      onSecondaryContainer: const Color(0xFF1C2027),
      secondaryVariant: const Color(0xFFE9EFF6),
      onSecondaryVariant: const Color(0xFF1C2027),
      tertiaryContainer: const Color(0xFFEAF3FF),
      onTertiaryContainer: const Color(0xFF2869AB),
      surface: const Color(0xFFF3F6FA),
      onSurface: const Color(0xFF202631),
      surfaceContainer: const Color(0xFFFCFDFE),
      onSurfaceContainer: const Color(0xFF202631),
      surfaceContainerHigh: const Color(0xFFE9EFF6),
      surfaceContainerHighest: const Color(0xFFE5E5EA),
      background: const Color(0xFFFCFDFE),
      onBackground: const Color(0xFF202631),
      surfaceVariant: const Color(0xFFFCFDFE),
      onSurfaceSecondary: const Color(0xFF3C3C43),
      onSurfaceVariantSummary: const Color(0xFF697585),
      onSurfaceVariantActions: const Color(0xFF697585),
      dividerLine: const Color(0xFFE5E5EA),
      outline: const Color(0xFFD1D1D6),
      error: const Color(0xFFFF3B30),
      sliderBackground: const Color(0xFFE5E5EA),
    );
  }

  static MiuixColors _minimalistDarkBase() {
    return darkColorScheme().copy(
      primary: const Color(0xFF91C5FF),
      onPrimary: const Color(0xFF14283C),
      primaryVariant: const Color(0xFF9DCEFF),
      primaryContainer: const Color(0xFF91C5FF),
      onPrimaryContainer: const Color(0xFF14283C),
      secondary: const Color(0xFF39393D),
      onSecondary: const Color(0xFF14283C),
      secondaryContainer: const Color(0xFF272D36),
      onSecondaryContainer: const Color(0xFFE9EDF4),
      secondaryVariant: const Color(0xFF272D36),
      onSecondaryVariant: const Color(0xFFE9EDF4),
      tertiaryContainer: const Color(0xFF162B45),
      onTertiaryContainer: const Color(0xFF9DCEFF),
      surface: const Color(0xFF111419),
      onSurface: const Color(0xFFE9EDF4),
      surfaceContainer: const Color(0xFF1C2027),
      onSurfaceContainer: const Color(0xFFE9EDF4),
      surfaceContainerHigh: const Color(0xFF272D36),
      surfaceContainerHighest: const Color(0xFF3A3A3C),
      background: const Color(0xFF1C2027),
      onBackground: const Color(0xFFE9EDF4),
      surfaceVariant: const Color(0xFF1C2027),
      onSurfaceSecondary: const Color(0xFFEBEBF5),
      onSurfaceVariantSummary: const Color(0xFFA0AABB),
      onSurfaceVariantActions: const Color(0xFFA0AABB),
      dividerLine: const Color(0xFF38383A),
      outline: const Color(0xFF48484A),
      error: const Color(0xFFFF453A),
      sliderBackground: const Color(0xFF272D36),
    );
  }

  static MiuixColors resolveColors({
    required ColorScheme sourceScheme,
    required bool isDark,
    required bool isDynamic,
    required bool isPureBlack,
  }) {
    final bool useDefaultMinimalist = !isDynamic && Pref.customColor == 0;
    MiuixColors base;
    if (useDefaultMinimalist) {
      base = isDark ? _minimalistDarkBase() : _minimalistLightBase();
    } else {
      final seed = sourceScheme.primary;
      base = miuixColorsFromSeed(seed: seed, dark: isDark);
      // Preserve grouped surface hierarchy even for custom/Monet seeds.
      if (isDark) {
        base = base.copy(
          surface: const Color(0xFF111419),
          surfaceContainer: const Color(0xFF1C2027),
          surfaceContainerHigh: const Color(0xFF272D36),
          surfaceContainerHighest: const Color(0xFF3A3A3C),
          background: const Color(0xFF1C2027),
          surfaceVariant: const Color(0xFF1C2027),
          secondaryContainer: const Color(0xFF272D36),
          onSurface: const Color(0xFFE9EDF4),
          onBackground: const Color(0xFFE9EDF4),
          onSurfaceContainer: const Color(0xFFE9EDF4),
          onSurfaceSecondary: const Color(0xFFEBEBF5),
          onSurfaceVariantSummary: const Color(0xFFA0AABB),
          onSurfaceVariantActions: const Color(0xFFA0AABB),
          dividerLine: const Color(0xFF38383A),
          outline: const Color(0xFF48484A),
          error: const Color(0xFFFF453A),
        );
      } else {
        base = base.copy(
          surface: const Color(0xFFF3F6FA),
          surfaceContainer: const Color(0xFFFCFDFE),
          surfaceContainerHigh: const Color(0xFFE9EFF6),
          surfaceContainerHighest: const Color(0xFFE5E5EA),
          background: const Color(0xFFFCFDFE),
          surfaceVariant: const Color(0xFFFCFDFE),
          secondaryContainer: const Color(0xFFE9EFF6),
          onSurface: const Color(0xFF202631),
          onBackground: const Color(0xFF202631),
          onSurfaceContainer: const Color(0xFF202631),
          onSurfaceSecondary: const Color(0xFF3C3C43),
          onSurfaceVariantSummary: const Color(0xFF697585),
          onSurfaceVariantActions: const Color(0xFF697585),
          dividerLine: const Color(0xFFE5E5EA),
          outline: const Color(0xFFD1D1D6),
          error: const Color(0xFFFF3B30),
        );
      }
    }

    if (isDark && isPureBlack) {
      base = base.copy(
        surface: const Color(0xFF000000),
        background: const Color(0xFF121214),
        surfaceVariant: const Color(0xFF121214),
        surfaceContainer: const Color(0xFF121214),
        surfaceContainerHigh: const Color(0xFF1C1C1E),
        surfaceContainerHighest: const Color(0xFF252528),
        secondaryContainer: const Color(0xFF1E1E22),
        dividerLine: const Color(0xFF28282C),
      );
    }

    if (isDark) {
      darkColors = base;
    } else {
      lightColors = base;
    }
    return base;
  }

  /// Maps [MiuixColors] onto a Material [ColorScheme] while respecting how
  /// PiliPlus uses `outline` (secondary/muted text), `secondary` (accent stats
  /// and icons), and `onInverseSurface` (pill/chip fills).
  static ColorScheme toMaterialColorScheme({
    required ColorScheme baseScheme,
    required MiuixColors miuix,
    required bool isDark,
  }) {
    final pillFill = isDark ? const Color(0xFF2C2C2E) : const Color(0xFFECECF1);
    return baseScheme.copyWith(
      brightness: isDark ? Brightness.dark : Brightness.light,
      primary: miuix.primary,
      onPrimary: miuix.onPrimary,
      primaryContainer: miuix.tertiaryContainer,
      onPrimaryContainer: miuix.onTertiaryContainer,
      secondary: miuix.primary,
      onSecondary: miuix.onPrimary,
      secondaryContainer: miuix.tertiaryContainer,
      onSecondaryContainer: miuix.onTertiaryContainer,
      tertiary: miuix.primaryVariant,
      onTertiary: isDark ? miuix.onPrimary : const Color(0xFFFCFDFE),
      tertiaryContainer: miuix.tertiaryContainer,
      onTertiaryContainer: miuix.onTertiaryContainer,
      error: miuix.error,
      onError: miuix.onError,
      errorContainer: miuix.errorContainer,
      onErrorContainer: miuix.onErrorContainer,
      surface: miuix.surface,
      onSurface: miuix.onSurface,
      onSurfaceVariant: miuix.onSurfaceVariantSummary,
      surfaceContainerLowest: miuix.surfaceContainer,
      surfaceContainerLow: miuix.surface,
      surfaceContainer: miuix.surfaceContainer,
      surfaceContainerHigh: miuix.surfaceContainerHigh,
      surfaceContainerHighest: miuix.surfaceContainerHighest,
      surfaceTint: Colors.transparent,
      inverseSurface: isDark
          ? const Color(0xFFF5F5F7)
          : const Color(0xFF1C1C1E),
      onInverseSurface: pillFill,
      inversePrimary: miuix.primaryContainer,
      outline: miuix.onSurfaceVariantSummary,
      outlineVariant: miuix.dividerLine,
      shadow: Colors.black,
      scrim: miuix.windowDimming,
    );
  }

  static MiuixTextStyles buildTextStyles() {
    final base = defaultTextStyles();
    final fontFamily = FontUtils.fontFamily;
    if (fontFamily == null) return base;
    TextStyle applyFont(TextStyle s) => s.copyWith(fontFamily: fontFamily);
    return base.copy(
      main: applyFont(base.main),
      paragraph: applyFont(base.paragraph),
      body1: applyFont(base.body1),
      body2: applyFont(base.body2),
      button: applyFont(base.button),
      footnote1: applyFont(base.footnote1),
      footnote2: applyFont(base.footnote2),
      headline1: applyFont(base.headline1),
      headline2: applyFont(base.headline2),
      subtitle: applyFont(base.subtitle),
      title1: applyFont(base.title1),
      title2: applyFont(base.title2),
      title3: applyFont(base.title3),
      title4: applyFont(base.title4),
    );
  }

  static int resolveFontWeightAdjustment() {
    final fw = Pref.appFontWeight;
    return (fw.value - FontWeight.w400.value).clamp(-300, 400);
  }

  static MiuixThemeData themeDataFor(
    Brightness brightness, {
    ColorScheme? animated,
  }) {
    final isDark = brightness == Brightness.dark;
    final base = isDark ? darkColors : lightColors;
    // Follow the same interpolated theme as Material during theme changes.
    final colors = animated == null
        ? base
        : base.copy(
            surface: animated.surface,
            surfaceContainer: animated.surfaceContainer,
            surfaceContainerHigh: animated.surfaceContainerHigh,
            surfaceContainerHighest: animated.surfaceContainerHighest,
            background: animated.surfaceContainer,
            surfaceVariant: animated.surfaceContainer,
            secondaryContainer: animated.surfaceContainerHigh,
            onSurface: animated.onSurface,
            onBackground: animated.onSurface,
            onSurfaceContainer: animated.onSurface,
            onSurfaceVariantSummary: animated.onSurfaceVariant,
            primary: animated.primary,
            onPrimary: animated.onPrimary,
            primaryVariant: animated.tertiary,
            dividerLine: animated.outlineVariant,
            tertiaryContainer: animated.primaryContainer,
            onTertiaryContainer: animated.onPrimaryContainer,
          );
    return MiuixThemeData(
      colors: colors,
      textStyles: buildTextStyles(),
      brightness: brightness,
      fontWeightAdjustment: resolveFontWeightAdjustment(),
    );
  }
}
