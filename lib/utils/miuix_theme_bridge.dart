import 'package:PiliPlus/utils/font_utils.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:flutter_miuix/miuix.dart';
import 'package:material_ui/material_ui.dart';

/// Bridges PiliPlus's theme settings (Light / Dark / Pure Black / Custom Seed /
/// Android Monet Dynamic Color) with `flutter_miuix`'s [MiuixThemeData],
/// uniting Apple iOS minimalist grouped surface tokens with MIUIX continuous
/// superellipse controls.
abstract final class MiuixThemeBridge {
  static MiuixColors lightColors = _minimalistLightBase();
  static MiuixColors darkColors = _minimalistDarkBase();

  static MiuixColors _minimalistLightBase() {
    return lightColorScheme().copy(
      primary: const Color(0xFF007AFF),
      onPrimary: const Color(0xFFFFFFFF),
      primaryVariant: const Color(0xFF0062CC),
      primaryContainer: const Color(0xFF007AFF),
      onPrimaryContainer: const Color(0xFFFFFFFF),
      secondary: const Color(0xFFE5E5EA),
      onSecondary: const Color(0xFFFFFFFF),
      secondaryContainer: const Color(0xFFECECF1),
      onSecondaryContainer: const Color(0xFF1C1C1E),
      secondaryVariant: const Color(0xFFECECF1),
      onSecondaryVariant: const Color(0xFF1C1C1E),
      tertiaryContainer: const Color(0xFFEAF3FF),
      onTertiaryContainer: const Color(0xFF007AFF),
      surface: const Color(0xFFF2F2F7),
      onSurface: const Color(0xFF111113),
      surfaceContainer: const Color(0xFFFFFFFF),
      onSurfaceContainer: const Color(0xFF111113),
      surfaceContainerHigh: const Color(0xFFE9E9EE),
      surfaceContainerHighest: const Color(0xFFE5E5EA),
      background: const Color(0xFFFFFFFF),
      onBackground: const Color(0xFF111113),
      surfaceVariant: const Color(0xFFFFFFFF),
      onSurfaceSecondary: const Color(0xFF3C3C43),
      onSurfaceVariantSummary: const Color(0xFF8E8E93),
      onSurfaceVariantActions: const Color(0xFFAEAEB2),
      dividerLine: const Color(0xFFE5E5EA),
      outline: const Color(0xFFD1D1D6),
      error: const Color(0xFFFF3B30),
      sliderBackground: const Color(0xFFE5E5EA),
    );
  }

  static MiuixColors _minimalistDarkBase() {
    return darkColorScheme().copy(
      primary: const Color(0xFF0A84FF),
      onPrimary: const Color(0xFFFFFFFF),
      primaryVariant: const Color(0xFF409CFF),
      primaryContainer: const Color(0xFF0A84FF),
      onPrimaryContainer: const Color(0xFFFFFFFF),
      secondary: const Color(0xFF39393D),
      onSecondary: const Color(0xFFFFFFFF),
      secondaryContainer: const Color(0xFF2C2C2E),
      onSecondaryContainer: const Color(0xFFF5F5F7),
      secondaryVariant: const Color(0xFF2C2C2E),
      onSecondaryVariant: const Color(0xFFF5F5F7),
      tertiaryContainer: const Color(0xFF162B45),
      onTertiaryContainer: const Color(0xFF409CFF),
      surface: const Color(0xFF000000),
      onSurface: const Color(0xFFF5F5F7),
      surfaceContainer: const Color(0xFF1C1C1E),
      onSurfaceContainer: const Color(0xFFF5F5F7),
      surfaceContainerHigh: const Color(0xFF2C2C2E),
      surfaceContainerHighest: const Color(0xFF3A3A3C),
      background: const Color(0xFF1C1C1E),
      onBackground: const Color(0xFFF5F5F7),
      surfaceVariant: const Color(0xFF1C1C1E),
      onSurfaceSecondary: const Color(0xFFEBEBF5),
      onSurfaceVariantSummary: const Color(0xFF8E8E93),
      onSurfaceVariantActions: const Color(0xFF636366),
      dividerLine: const Color(0xFF38383A),
      outline: const Color(0xFF48484A),
      error: const Color(0xFFFF453A),
      sliderBackground: const Color(0xFF2C2C2E),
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
      // Preserve crisp iOS grouped surface hierarchy even for custom/Monet seeds.
      if (isDark) {
        base = base.copy(
          surface: const Color(0xFF000000),
          surfaceContainer: const Color(0xFF1C1C1E),
          surfaceContainerHigh: const Color(0xFF2C2C2E),
          surfaceContainerHighest: const Color(0xFF3A3A3C),
          background: const Color(0xFF1C1C1E),
          surfaceVariant: const Color(0xFF1C1C1E),
          secondaryContainer: const Color(0xFF2C2C2E),
          onSurface: const Color(0xFFF5F5F7),
          onBackground: const Color(0xFFF5F5F7),
          onSurfaceContainer: const Color(0xFFF5F5F7),
          onSurfaceSecondary: const Color(0xFFEBEBF5),
          onSurfaceVariantSummary: const Color(0xFF8E8E93),
          onSurfaceVariantActions: const Color(0xFF636366),
          dividerLine: const Color(0xFF38383A),
          outline: const Color(0xFF48484A),
          error: const Color(0xFFFF453A),
        );
      } else {
        base = base.copy(
          surface: const Color(0xFFF2F2F7),
          surfaceContainer: const Color(0xFFFFFFFF),
          surfaceContainerHigh: const Color(0xFFE9E9EE),
          surfaceContainerHighest: const Color(0xFFE5E5EA),
          background: const Color(0xFFFFFFFF),
          surfaceVariant: const Color(0xFFFFFFFF),
          secondaryContainer: const Color(0xFFECECF1),
          onSurface: const Color(0xFF111113),
          onBackground: const Color(0xFF111113),
          onSurfaceContainer: const Color(0xFF111113),
          onSurfaceSecondary: const Color(0xFF3C3C43),
          onSurfaceVariantSummary: const Color(0xFF8E8E93),
          onSurfaceVariantActions: const Color(0xFFAEAEB2),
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
    final pillFill = isDark
        ? const Color(0xFF2C2C2E)
        : const Color(0xFFECECF1);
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
      onTertiary: miuix.onPrimary,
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

  static MiuixThemeData themeDataFor(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return MiuixThemeData(
      colors: isDark ? darkColors : lightColors,
      textStyles: buildTextStyles(),
      brightness: brightness,
      fontWeightAdjustment: resolveFontWeightAdjustment(),
    );
  }
}
