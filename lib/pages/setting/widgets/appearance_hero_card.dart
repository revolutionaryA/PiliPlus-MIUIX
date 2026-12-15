import 'package:PiliPlus/common/widgets/rev/rev_tokens.dart';
import 'package:PiliPlus/common/widgets/rev/rev_settings.dart';
import 'package:PiliPlus/common/widgets/miuix/miuix_motion_system.dart';
import 'package:PiliPlus/common/widgets/miuix/miuix_widgets.dart';
import 'package:PiliPlus/models/common/theme/theme_color_type.dart';
import 'package:PiliPlus/models/common/theme/theme_type.dart';
import 'package:PiliPlus/pages/mine/controller.dart';
import 'package:PiliPlus/utils/extension/get_ext.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:PiliPlus/utils/theme_utils.dart';
import 'package:flutter/services.dart';
import 'package:flutter_miuix/miuix.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

/// Compact iOS Display & Brightness style visual appearance switcher with
/// direct Light / Dark / System screen previews and one-tap accent swatches.
class AppearanceHeroCard extends StatefulWidget {
  const AppearanceHeroCard({super.key});

  @override
  State<AppearanceHeroCard> createState() => _AppearanceHeroCardState();
}

class _AppearanceHeroCardState extends State<AppearanceHeroCard> {
  static const List<int> _quickSwatchIndices = [0, 1, 2, 3, 5, 16];

  late ThemeType _themeType = Pref.themeType;
  late int _customColor = Pref.customColor;
  late bool _dynamicColor = Pref.dynamicColor;

  void _selectTheme(ThemeType mode) {
    if (_themeType == mode) return;
    if (miuixHapticsEnabled()) {
      HapticFeedback.selectionClick();
    }
    setState(() => _themeType = mode);
    try {
      Get.find<MineController>().themeType.value = mode;
    } catch (_) {}
    GStorage.setting.put(SettingBoxKey.themeMode, mode.index);
    Get.changeThemeMode(ThemeUtils.themeMode = mode.toThemeMode);
  }

  Future<void> _selectSwatch(int colorIndex) async {
    if (miuixHapticsEnabled()) {
      HapticFeedback.selectionClick();
    }
    setState(() {
      _dynamicColor = false;
      _customColor = colorIndex;
    });
    await GStorage.setting.put(SettingBoxKey.dynamicColor, false);
    await GStorage.setting.put(SettingBoxKey.customColor, colorIndex);
    Get.updateMyAppTheme();
  }

  @override
  Widget build(BuildContext context) {
    final miuix = MiuixTheme.of(context).colors;
    final isDark = MiuixTheme.of(context).brightness == Brightness.dark;
    final dividerColor = miuix.dividerLine.withValues(
      alpha: isDark ? 0.55 : 0.72,
    );

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: RevSettingsGroup(
        showDividers: false,
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 11),
        children: [
          Row(
            spacing: 10,
            children: [
              _AppearanceOptionTile(
                label: '浅色',
                mode: ThemeType.light,
                selected: _themeType == ThemeType.light,
                accent: miuix.primary,
                onTap: () => _selectTheme(ThemeType.light),
              ),
              _AppearanceOptionTile(
                label: '深色',
                mode: ThemeType.dark,
                selected: _themeType == ThemeType.dark,
                accent: miuix.primary,
                onTap: () => _selectTheme(ThemeType.dark),
              ),
              _AppearanceOptionTile(
                label: '自动',
                mode: ThemeType.system,
                selected: _themeType == ThemeType.system,
                accent: miuix.primary,
                onTap: () => _selectTheme(ThemeType.system),
              ),
            ],
          ),
          const SizedBox(height: 12),
          MiuixHorizontalDivider(thickness: 0.5, color: dividerColor),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                '强调色',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w500,
                  color: miuix.onSurfaceContainer,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Wrap(
                  alignment: WrapAlignment.end,
                  runSpacing: 8,
                  spacing: 8,
                  children: [
                    for (final idx in _quickSwatchIndices)
                      _ColorSwatchDot(
                        color: colorThemeTypes[idx].color,
                        selected: !_dynamicColor && _customColor == idx,
                        onTap: () => _selectSwatch(idx),
                      ),
                    GestureDetector(
                      onTap: () async {
                        await Get.toNamed('/colorSetting');
                        if (mounted) {
                          setState(() {
                            _dynamicColor = Pref.dynamicColor;
                            _customColor = Pref.customColor;
                            _themeType = Pref.themeType;
                          });
                        }
                      },
                      child: Icon(
                        Icons.chevron_right_rounded,
                        size: 20,
                        color: miuix.onSurfaceVariantActions,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AppearanceOptionTile extends StatelessWidget {
  const _AppearanceOptionTile({
    required this.label,
    required this.mode,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final ThemeType mode;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  Widget _buildMiniHalf({required bool dark}) {
    final bg = (dark ? RevPalette.dark : RevPalette.light).background;
    final card = (dark ? RevPalette.dark : RevPalette.light).surface;
    final bar = dark ? const Color(0xFF3A3A3C) : const Color(0xFFD1D1D6);
    return Container(
      color: bg,
      padding: const EdgeInsets.all(5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 5,
            width: 20,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(2.5),
            ),
          ),
          const SizedBox(height: 5),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: card,
                borderRadius: BorderRadius.circular(5),
              ),
              padding: const EdgeInsets.all(4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    height: 3.5,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: bar,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 3.5),
                  Container(
                    height: 3.5,
                    width: 18,
                    decoration: BoxDecoration(
                      color: bar.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final miuix = MiuixTheme.of(context).colors;
    return Expanded(
      child: MiuixPressable(
        onPressed: onTap,
        feedbackType: MiuixPressFeedbackType.sink,
        sinkAmount: 0.96,
        shape: const RoundedSuperellipseBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedScale(
              scale: selected ? 1.03 : 1.0,
              duration: AppMotion.duration(300),
              curve: AppMotion.curve(MiuixSpringCurve.bouncy),
              child: AnimatedContainer(
                duration: AppMotion.duration(280),
                curve: MiuixSpringCurve.fluid,
                height: 52,
                decoration: ShapeDecoration(
                  shape: RoundedSuperellipseBorder(
                    borderRadius: const BorderRadius.all(Radius.circular(11)),
                    side: BorderSide(
                      color: selected
                          ? accent
                          : miuix.dividerLine.withValues(alpha: 0.8),
                      width: selected ? 2.0 : 0.7,
                    ),
                  ),
                  shadows: selected
                      ? [
                          BoxShadow(
                            color: accent.withValues(alpha: 0.24),
                            blurRadius: 12,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : null,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(9.5),
                  child: switch (mode) {
                    ThemeType.light => _buildMiniHalf(dark: false),
                    ThemeType.dark => _buildMiniHalf(dark: true),
                    ThemeType.system => Row(
                      children: [
                        Expanded(child: _buildMiniHalf(dark: false)),
                        Expanded(child: _buildMiniHalf(dark: true)),
                      ],
                    ),
                  },
                ),
              ),
            ),
            const SizedBox(height: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                color: selected
                    ? miuix.primaryVariant
                    : miuix.onSurfaceVariantSummary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ColorSwatchDot extends StatelessWidget {
  const _ColorSwatchDot({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedScale(
        scale: selected ? 1.12 : 1.0,
        duration: AppMotion.duration(280),
        curve: AppMotion.curve(MiuixSpringCurve.bouncy),
        child: AnimatedContainer(
          duration: AppMotion.duration(240),
          curve: MiuixSpringCurve.fluid,
          width: 20,
          height: 20,
          padding: EdgeInsets.all(selected ? 2.2 : 0),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: selected ? Border.all(color: color, width: 1.6) : null,
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: 0.35),
                      blurRadius: 8,
                    ),
                  ]
                : null,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}
