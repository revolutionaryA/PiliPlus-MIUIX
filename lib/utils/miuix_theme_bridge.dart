import 'package:PiliPlus/utils/font_utils.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:flutter_miuix/miuix.dart';
import 'package:material_ui/material_ui.dart';

/// Bridges PiliPlus's theme settings (Light / Dark / Pure Black / Custom Seed /
/// Android Monet Dynamic Color) with `flutter_miuix`'s [MiuixThemeData] and
/// maps HyperOS semantic color roles back into [ColorScheme] so both native
/// `Miuix*` widgets and existing pages share one authentic MIUIX palette.
abstract final class MiuixThemeBridge {
  static MiuixColors lightColors = lightColorScheme();
  static MiuixColors darkColors = darkColorScheme();

  static MiuixColors resolveColors({
    required ColorScheme sourceScheme,
    required bool isDark,
    required bool isDynamic,
    required bool isPureBlack,
  }) {
    final bool useDefaultHyperOS = !isDynamic && Pref.customColor == 0;
    MiuixColors base;
    if (useDefaultHyperOS) {
      base = isDark ? darkColorScheme() : lightColorScheme();
    } else {
      final seed = sourceScheme.primary;
      base = miuixColorsFromSeed(seed: seed, dark: isDark);
      // Preserve authentic HyperOS canvas/card separation even for custom/Monet seeds.
      if (isDark) {
        base = base.copy(
          surface: const Color(0xFF000000),
          surfaceContainer: const Color(0xFF242424),
          surfaceContainerHigh: const Color(0xFF242424),
          surfaceContainerHighest: const Color(0xFF2D2D2D),
          background: const Color(0xFF242424),
          surfaceVariant: const Color(0xFF242424),
          onSurface: const Color(0xFFF2F2F2),
          onBackground: const Color(0xE6FFFFFF),
          onSurfaceContainer: const Color(0xE6FFFFFF),
          onSurfaceSecondary: const Color(0xCCFFFFFF),
          onSurfaceVariantSummary: const Color(0x80FFFFFF),
          onSurfaceVariantActions: const Color(0x66FFFFFF),
          dividerLine: const Color(0xFF393939),
          outline: const Color(0xFF404040),
        );
      } else {
        base = base.copy(
          surface: const Color(0xFFF7F7F7),
          surfaceContainer: const Color(0xFFFFFFFF),
          surfaceContainerHigh: const Color(0xFFE8E8E8),
          surfaceContainerHighest: const Color(0xFFE8E8E8),
          background: const Color(0xFFFFFFFF),
          surfaceVariant: const Color(0xFFFFFFFF),
          onSurface: const Color(0xFF000000),
          onBackground: const Color(0xFF000000),
          onSurfaceContainer: const Color(0xFF000000),
          onSurfaceSecondary: const Color(0xCC000000),
          onSurfaceVariantSummary: const Color(0x99000000),
          onSurfaceVariantActions: const Color(0x66000000),
          dividerLine: const Color(0xFFE0E0E0),
          outline: const Color(0xFFD9D9D9),
        );
      }
    }

    if (isDark && isPureBlack) {
      base = base.copy(
        surface: const Color(0xFF000000),
        background: const Color(0xFF141414),
        surfaceVariant: const Color(0xFF141414),
        surfaceContainer: const Color(0xFF141414),
        surfaceContainerHigh: const Color(0xFF1C1C1C),
        surfaceContainerHighest: const Color(0xFF242424),
        secondaryContainer: const Color(0xFF262626),
        dividerLine: const Color(0xFF262626),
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
        ? const Color(0xFF2D2D2D)
        : const Color(0xFFF0F0F0);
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
          ? const Color(0xFFF2F2F2)
          : const Color(0xFF242424),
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
