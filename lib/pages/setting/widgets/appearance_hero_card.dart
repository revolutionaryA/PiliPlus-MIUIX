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

/// iOS Display & Brightness inspired interactive appearance hero card.
/// Provides direct visual switching between Light / Dark / System modes plus
/// one-tap curated accent color swatches right at the top of Appearance
/// settings, eliminating nested modal dialogs for everyday look customization.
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
    HapticFeedback.selectionClick();
    setState(() => _themeType = mode);
    try {
      Get.find<MineController>().themeType.value = mode;
    } catch (_) {}
    GStorage.setting.put(SettingBoxKey.themeMode, mode.index);
    Get.changeThemeMode(ThemeUtils.themeMode = mode.toThemeMode);
  }

  Future<void> _selectSwatch(int colorIndex) async {
    HapticFeedback.selectionClick();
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

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const MiuixSectionHeader(
          '外观预览',
          padding: EdgeInsets.fromLTRB(28, 10, 20, 7),
        ),
        MiuixGroupedCard(
          showDividers: false,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
          children: [
            Row(
              spacing: 12,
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
                  label: '跟随系统',
                  mode: ThemeType.system,
                  selected: _themeType == ThemeType.system,
                  accent: miuix.primary,
                  onTap: () => _selectTheme(ThemeType.system),
                ),
              ],
            ),
            const SizedBox(height: 16),
            MiuixHorizontalDivider(thickness: 0.5, color: dividerColor),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  '主题色',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w500,
                    color: miuix.onSurfaceContainer,
                  ),
                ),
                const Spacer(),
                Row(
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
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: ShapeDecoration(
                          color: miuix.secondaryContainer,
                          shape: const StadiumBorder(),
                        ),
                        child: Text(
                          _dynamicColor ? '动态色 ›' : '更多 ›',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: miuix.onSurfaceVariantSummary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        const MiuixSectionFooter('轻点上方预览卡片即时切换外观与主题色，点击「更多」可开启壁纸动态取色。'),
      ],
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
    final bg = dark ? const Color(0xFF000000) : const Color(0xFFF2F2F7);
    final card = dark ? const Color(0xFF1C1C1E) : const Color(0xFFFFFFFF);
    final bar = dark ? const Color(0xFF3A3A3C) : const Color(0xFFD1D1D6);
    return Container(
      color: bg,
      padding: const EdgeInsets.all(6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 6,
            width: 24,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: card,
                borderRadius: BorderRadius.circular(6),
              ),
              padding: const EdgeInsets.all(5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    height: 4,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: bar,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    height: 4,
                    width: 22,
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
          borderRadius: BorderRadius.all(Radius.circular(14)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              height: 66,
              decoration: ShapeDecoration(
                shape: RoundedSuperellipseBorder(
                  borderRadius: const BorderRadius.all(Radius.circular(13)),
                  side: BorderSide(
                    color: selected
                        ? accent
                        : miuix.dividerLine.withValues(alpha: 0.8),
                    width: selected ? 2.0 : 0.8,
                  ),
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(11.5),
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
            const SizedBox(height: 7),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? accent : miuix.onSurfaceVariantSummary,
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
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        width: 22,
        height: 22,
        padding: EdgeInsets.all(selected ? 2.5 : 0),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: selected ? Border.all(color: color, width: 1.8) : null,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}
