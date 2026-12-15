import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/miuix/miuix_motion_system.dart';
import 'package:PiliPlus/utils/extension/theme_ext.dart';
import 'package:PiliPlus/utils/font_utils.dart';
import 'package:PiliPlus/utils/miuix_theme_bridge.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoThemeData;
import 'package:flutter/foundation.dart' show PlatformDispatcher;
import 'package:material_ui/material_ui.dart';

abstract final class ThemeUtils {
  static late ThemeData lightTheme;

  static late ThemeData darkTheme;

  static late ThemeMode themeMode;

  static ThemeData get theme {
    if (themeMode == .dark ||
        (themeMode == .system &&
            PlatformDispatcher.instance.platformBrightness == .dark)) {
      return darkTheme;
    }
    return lightTheme;
  }

  static bool get isDarkMode => theme.isDark;

  static String themeUrl(bool isDark) =>
      'native.theme=${isDark ? 2 : 1}&night=${isDark ? 1 : 0}';

  static ThemeData getThemeData({
    required ColorScheme colorScheme,
    required bool isDynamic,
    bool isDark = false,
  }) {
    final fontWeight = Pref.appFontWeight;
    final fontFamily = FontUtils.fontFamily;
    final isPureBlack = isDark && Pref.isPureBlackTheme;

    final miuix = MiuixThemeBridge.resolveColors(
      sourceScheme: colorScheme,
      isDark: isDark,
      isDynamic: isDynamic,
      isPureBlack: isPureBlack,
    );
    final miuixScheme = MiuixThemeBridge.toMaterialColorScheme(
      baseScheme: colorScheme,
      miuix: miuix,
      isDark: isDark,
    );

    TextTheme? textTheme;
    if (fontWeight != .normal) {
      final textStyle = TextStyle(fontWeight: fontWeight);
      textTheme = TextTheme(
        displayLarge: textStyle,
        displayMedium: textStyle,
        displaySmall: textStyle,
        headlineLarge: textStyle,
        headlineMedium: textStyle,
        headlineSmall: textStyle,
        titleLarge: textStyle,
        titleMedium: textStyle,
        titleSmall: textStyle,
        bodyLarge: textStyle,
        bodyMedium: textStyle,
        bodySmall: textStyle,
        labelLarge: textStyle,
        labelMedium: textStyle,
        labelSmall: textStyle,
      );
    }

    final pressHighlight = isDark
        ? Colors.white.withValues(alpha: 0.05)
        : Colors.black.withValues(alpha: 0.035);

    return ThemeData(
      useMaterial3: true,
      colorScheme: miuixScheme,
      fontFamily: fontFamily,
      textTheme: textTheme,
      scaffoldBackgroundColor: miuix.surface,
      canvasColor: miuix.surface,
      cardColor: miuix.surfaceContainer,
      dividerColor: miuix.dividerLine,
      splashFactory: NoSplash.splashFactory,
      splashColor: Colors.transparent,
      highlightColor: pressHighlight,
      hoverColor: pressHighlight,
      appBarTheme: AppBarTheme(
        elevation: 0,
        titleSpacing: 0,
        centerTitle: true,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        backgroundColor: miuix.surface,
        foregroundColor: miuix.onSurface,
        iconTheme: IconThemeData(color: miuix.onSurface, size: 20),
        titleTextStyle: TextStyle(
          fontSize: 17,
          letterSpacing: -0.25,
          fontWeight: fontWeight == .normal ? FontWeight.w600 : fontWeight,
          fontFamily: fontFamily,
          color: miuix.onSurface,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        elevation: 0,
        backgroundColor: miuix.background,
        surfaceTintColor: Colors.transparent,
        indicatorColor: miuix.tertiaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11,
            fontFamily: fontFamily,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected
                ? miuix.primary
                : miuix.onBackground.withValues(alpha: 0.45),
          );
        }),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        elevation: 0,
        backgroundColor: miuix.background,
        selectedItemColor: miuix.primary,
        unselectedItemColor: miuix.onBackground.withValues(alpha: 0.45),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: miuix.surface,
        indicatorColor: miuix.tertiaryContainer,
        indicatorShape: const RoundedSuperellipseBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
        ),
        selectedIconTheme: IconThemeData(color: miuix.primary),
        unselectedIconTheme: IconThemeData(
          color: miuix.onSurface.withValues(alpha: 0.52),
        ),
        selectedLabelTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontWeight: FontWeight.w600,
          color: miuix.primary,
        ),
        unselectedLabelTextStyle: TextStyle(
          fontFamily: fontFamily,
          color: miuix.onSurface.withValues(alpha: 0.52),
        ),
      ),
      tabBarTheme: TabBarThemeData(
        dividerColor: Colors.transparent,
        dividerHeight: 0,
        labelColor: miuix.onSurface,
        unselectedLabelColor: miuix.onSurfaceVariantSummary,
        indicatorSize: TabBarIndicatorSize.label,
        indicator: UnderlineTabIndicator(
          borderRadius: const BorderRadius.all(Radius.circular(2)),
          borderSide: BorderSide(width: 2.2, color: miuix.primary),
        ),
        labelStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 15,
          fontWeight: FontWeight.w400,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        shape: const RoundedSuperellipseBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
        actionTextColor: miuix.primary,
        closeIconColor: miuix.onSurfaceVariantSummary,
        backgroundColor: isDark
            ? const Color(0xFF2C2C2E)
            : const Color(0xFF1C1C1E),
        contentTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontWeight: fontWeight,
          color: Colors.white,
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        elevation: 1,
        color: miuix.surfaceContainer,
        shadowColor: Colors.black.withValues(alpha: isDark ? 0.45 : 0.12),
        surfaceTintColor: Colors.transparent,
        shape: RoundedSuperellipseBorder(
          borderRadius: const BorderRadius.all(Radius.circular(24)),
          side: BorderSide(
            color: miuix.dividerLine.withValues(alpha: isDark ? 0.55 : 0.4),
            width: 0.5,
          ),
        ),
        textStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 15,
          color: miuix.onBackground,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: miuix.surfaceContainer,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        shape: const RoundedSuperellipseBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
      ),
      dividerTheme: DividerThemeData(
        thickness: 0.5,
        space: 1,
        color: miuix.dividerLine,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        // ignore: deprecated_member_use
        year2023: false,
        color: miuix.primary,
        linearTrackColor: miuix.secondaryContainer,
        circularTrackColor: miuix.secondaryContainer,
        refreshBackgroundColor: miuix.surfaceContainer,
      ),
      dialogTheme: DialogThemeData(
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        backgroundColor: miuix.surfaceContainer,
        shape: const RoundedSuperellipseBorder(
          borderRadius: BorderRadius.all(Radius.circular(28)),
        ),
        titleTextStyle: TextStyle(
          fontSize: 17,
          letterSpacing: -0.2,
          fontWeight: fontWeight == .normal ? FontWeight.w600 : fontWeight,
          fontFamily: fontFamily,
          color: miuix.onBackground,
        ),
        contentTextStyle: TextStyle(
          fontSize: 14.5,
          fontWeight: fontWeight,
          fontFamily: fontFamily,
          color: miuix.onSurfaceSecondary,
        ),
        constraints: const BoxConstraints(minWidth: 280, maxWidth: 400),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        backgroundColor: miuix.surfaceContainer,
        modalBackgroundColor: miuix.surfaceContainer,
        dragHandleColor: miuix.onSurfaceVariantSummary.withValues(alpha: 0.28),
        dragHandleSize: const Size(40, 4),
        shape: const RoundedSuperellipseBorder(
          borderRadius: Style.bottomSheetRadius,
        ),
      ),
      sliderTheme: SliderThemeData(
        // ignore: deprecated_member_use
        year2023: false,
        activeTrackColor: miuix.primary,
        inactiveTrackColor: miuix.sliderBackground,
        thumbColor: miuix.primary,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
        trackHeight: 4,
        overlayColor: miuix.primary.withValues(alpha: 0.12),
      ),
      tooltipTheme: TooltipThemeData(
        textStyle: TextStyle(
          fontSize: 13,
          color: Colors.white,
          fontFamily: fontFamily,
          fontWeight: fontWeight,
        ),
        decoration: ShapeDecoration(
          color: isDark ? const Color(0xEB3A3A3A) : const Color(0xE6262626),
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
        ),
      ),
      cupertinoOverrideTheme: CupertinoThemeData(
        primaryColor: miuix.primary,
        selectionHandleColor: miuix.primary,
      ),
      switchTheme: SwitchThemeData(
        padding: .zero,
        materialTapTargetSize: .shrinkWrap,
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return states.contains(WidgetState.selected)
                ? miuix.disabledOnPrimary
                : miuix.disabledOnSecondary;
          }
          return states.contains(WidgetState.selected)
              ? miuix.onPrimary
              : miuix.onSecondary;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return states.contains(WidgetState.selected)
                ? miuix.disabledPrimary
                : miuix.disabledSecondary;
          }
          return states.contains(WidgetState.selected)
              ? miuix.primary
              : miuix.secondary;
        }),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: const CircleBorder(),
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return miuix.primary;
          }
          return Colors.transparent;
        }),
        checkColor: WidgetStatePropertyAll(miuix.onPrimary),
        side: BorderSide(color: miuix.outline, width: 1.5),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return miuix.primary;
          }
          return miuix.onSurfaceVariantActions;
        }),
      ),
      chipTheme: ChipThemeData(
        elevation: 0,
        pressElevation: 0,
        backgroundColor: miuix.secondaryContainer,
        selectedColor: miuix.tertiaryContainer,
        side: BorderSide.none,
        shape: const RoundedSuperellipseBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
        labelStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 13,
          color: miuix.onSurface,
        ),
        secondaryLabelStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: miuix.onTertiaryContainer,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: miuix.secondaryContainer,
        hintStyle: TextStyle(
          color: miuix.onSurfaceVariantSummary,
          fontFamily: fontFamily,
        ),
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
          borderSide: BorderSide.none,
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          borderSide: BorderSide(color: miuix.primary, width: 1),
        ),
      ),
      expansionTileTheme: const ExpansionTileThemeData(
        shape: Border(),
        collapsedShape: Border(),
      ),
      listTileTheme: ListTileThemeData(
        controlAffinity: .leading,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 16,
          fontWeight: fontWeight == .normal ? FontWeight.w500 : fontWeight,
          color: miuix.onBackground,
        ),
        subtitleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 13,
          color: miuix.onSurfaceVariantSummary,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          elevation: const WidgetStatePropertyAll(0),
          shadowColor: const WidgetStatePropertyAll(Colors.transparent),
          shape: const WidgetStatePropertyAll(
            RoundedSuperellipseBorder(
              borderRadius: BorderRadius.all(Radius.circular(16)),
            ),
          ),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return miuix.disabledPrimaryButton;
            }
            return miuix.primary;
          }),
          foregroundColor: WidgetStatePropertyAll(miuix.onPrimary),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ButtonStyle(
          elevation: const WidgetStatePropertyAll(0),
          shadowColor: const WidgetStatePropertyAll(Colors.transparent),
          backgroundColor: WidgetStatePropertyAll(miuix.secondaryVariant),
          foregroundColor: WidgetStatePropertyAll(miuix.onSecondaryVariant),
          shape: const WidgetStatePropertyAll(
            RoundedSuperellipseBorder(
              borderRadius: BorderRadius.all(Radius.circular(16)),
            ),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          elevation: const WidgetStatePropertyAll(0),
          side: WidgetStatePropertyAll(BorderSide(color: miuix.dividerLine)),
          shape: const WidgetStatePropertyAll(
            RoundedSuperellipseBorder(
              borderRadius: BorderRadius.all(Radius.circular(16)),
            ),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStatePropertyAll(miuix.primaryVariant),
          shape: const WidgetStatePropertyAll(
            RoundedSuperellipseBorder(
              borderRadius: BorderRadius.all(Radius.circular(14)),
            ),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 0,
        highlightElevation: 0,
        backgroundColor: miuix.surfaceContainer,
        foregroundColor: miuix.onSurface,
        shape: StadiumBorder(side: BorderSide(color: miuix.dividerLine)),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: MiuixFluidPageTransitionsBuilder(),
        },
      ),
    );
  }

  static ThemeData darkenTheme(ThemeData theme) {
    final colorScheme = theme.colorScheme;
    final color = colorScheme.surfaceContainerHighest.darken(0.7);
    return theme.copyWith(
      canvasColor: Colors.black,
      scaffoldBackgroundColor: Colors.black,
      appBarTheme: theme.appBarTheme.copyWith(
        backgroundColor: Colors.black,
      ),
      cardTheme: theme.cardTheme.copyWith(
        color: const Color(0xFF141414),
      ),
      dialogTheme: theme.dialogTheme.copyWith(backgroundColor: color),
      bottomSheetTheme: theme.bottomSheetTheme.copyWith(
        backgroundColor: color,
      ),
      bottomNavigationBarTheme: theme.bottomNavigationBarTheme.copyWith(
        backgroundColor: color,
      ),
      navigationBarTheme: theme.navigationBarTheme.copyWith(
        backgroundColor: color,
      ),
      navigationRailTheme: theme.navigationRailTheme.copyWith(
        backgroundColor: Colors.black,
      ),
      popupMenuTheme: theme.popupMenuTheme.copyWith(color: color),
    );
  }
}
