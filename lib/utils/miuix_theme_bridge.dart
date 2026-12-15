import 'package:PiliPlus/common/widgets/rev/rev_tokens.dart';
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

  static MiuixColors _minimalistLightBase() =>
      _neutralSurfaces(lightColorScheme(), RevPalette.light, useDefaultAccent: true);

  static MiuixColors _minimalistDarkBase() =>
      _neutralSurfaces(darkColorScheme(), RevPalette.dark, useDefaultAccent: true);

  // A single neutral surface mapping keeps Material and the remaining MIUIX
  // widgets consistent while custom/dynamic accent colors remain available.
  static MiuixColors _neutralSurfaces(
    MiuixColors base,
    RevPalette palette, {
    required bool useDefaultAccent,
  }) {
    final onAccent = palette == RevPalette.dark ? Colors.black : Colors.white;
    return base.copy(
      primary: useDefaultAccent ? palette.accent : base.primary,
      onPrimary: useDefaultAccent ? onAccent : base.onPrimary,
      primaryVariant: useDefaultAccent ? palette.accent : base.primaryVariant,
      primaryContainer: useDefaultAccent ? palette.accent : base.primaryContainer,
      onPrimaryContainer: useDefaultAccent ? onAccent : base.onPrimaryContainer,
      secondary: palette.selected,
      onSecondary: palette.text,
      secondaryContainer: palette.surface,
      onSecondaryContainer: palette.text,
      secondaryVariant: palette.selected,
      onSecondaryVariant: palette.text,
      tertiaryContainer: palette.selected,
      onTertiaryContainer: palette.text,
      surface: palette.background,
      onSurface: palette.text,
      surfaceContainer: palette.surface,
      onSurfaceContainer: palette.text,
      surfaceContainerHigh: palette.surface,
      surfaceContainerHighest: palette.selected,
      background: palette.background,
      onBackground: palette.text,
      surfaceVariant: palette.surface,
      onSurfaceSecondary: palette.text,
      onSurfaceVariantSummary: palette.muted,
      onSurfaceVariantActions: palette.muted,
      dividerLine: palette.outline,
      outline: palette.outline,
      sliderBackground: palette.selected,
    );
  }

  static MiuixColors resolveColors({
    required ColorScheme sourceScheme,
    required bool isDark,
    required bool isDynamic,
    required bool isPureBlack,
  }) {
    final palette = isDark ? RevPalette.dark : RevPalette.light;
    final useDefault = !isDynamic && Pref.customColor == 0;
    var base = useDefault
        ? (isDark ? _minimalistDarkBase() : _minimalistLightBase())
        : _neutralSurfaces(
            miuixColorsFromSeed(seed: sourceScheme.primary, dark: isDark),
            palette,
            useDefaultAccent: false,
          );
    if (isDark && isPureBlack) {
      base = base.copy(
        surfaceContainer: const Color(0xFF181818),
        surfaceContainerHigh: const Color(0xFF222222),
        surfaceContainerHighest: const Color(0xFF303030),
        surfaceVariant: const Color(0xFF181818),
        secondaryContainer: const Color(0xFF222222),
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
    final pillFill = (isDark ? RevPalette.dark : RevPalette.light).selected;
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
            background: animated.surface,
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
