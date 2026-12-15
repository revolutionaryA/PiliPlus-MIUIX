import 'package:PiliPlus/common/widgets/rev/rev_navigation.dart';
import 'package:PiliPlus/common/widgets/rev/rev_tokens.dart';
import 'package:PiliPlus/common/widgets/rev/rev_widgets.dart';
import 'package:PiliPlus/common/widgets/rev/rev_settings.dart';
import 'dart:io' show Platform;

import 'package:PiliPlus/common/skeleton/video_card_h.dart';
import 'package:PiliPlus/common/skeleton/video_card_v.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/animated_height.dart';
import 'package:PiliPlus/common/widgets/color_palette.dart';
import 'package:PiliPlus/common/widgets/miuix/miuix_widgets.dart';
import 'package:PiliPlus/common/widgets/view_safe_area.dart';
import 'package:PiliPlus/common/widgets/view_sliver_safe_area.dart';
import 'package:PiliPlus/main.dart' show MyApp;
import 'package:PiliPlus/models/common/home_tab_type.dart';
import 'package:PiliPlus/models/common/nav_bar_config.dart';
import 'package:PiliPlus/models/common/theme/theme_color_type.dart';
import 'package:PiliPlus/models/common/theme/theme_type.dart';
import 'package:PiliPlus/pages/mine/controller.dart';
import 'package:PiliPlus/pages/setting/slide_color_picker.dart';
import 'package:PiliPlus/pages/setting/widgets/popup_item.dart';
import 'package:PiliPlus/pages/setting/widgets/select_dialog.dart';
import 'package:PiliPlus/utils/extension/get_ext.dart';
import 'package:PiliPlus/utils/extension/theme_ext.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:PiliPlus/utils/theme_utils.dart';
import 'package:collection/collection.dart';
import 'package:flex_seed_scheme/flex_seed_scheme.dart';
import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class ColorSelectPage extends StatefulWidget {
  const ColorSelectPage({super.key});

  @override
  State<ColorSelectPage> createState() => _ColorSelectPageState();
}

class Item {
  Item({
    required this.expandedValue,
    required this.headerValue,
    this.isExpanded = false,
  });

  String expandedValue;
  String headerValue;
  bool isExpanded;
}

class _ColorSelectPageState extends State<ColorSelectPage> {
  final ctr = Get.put(_ColorSelectController());
  FlexSchemeVariant _dynamicSchemeVariant = Pref.schemeVariant;

  Future<void> _onChanged([bool? val]) async {
    val ??= !ctr.dynamicColor.value;
    if (val && !await MyApp.initPlatformState()) {
      SmartDialog.showToast('设备可能不支持动态取色');
      if (kReleaseMode) {
        return;
      }
    }
    ctr.dynamicColor.value = val;
    await GStorage.setting.put(SettingBoxKey.dynamicColor, val);
    Get.updateMyAppTheme();
  }

  late ThemeData theme;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    theme = Theme.of(context);
  }

  @override
  Widget build(BuildContext context) {
    return RevSettingsPage(
        title: '应用主题',
        onBack: Get.back,
        slivers: [
          SliverList.list(
            children: [
              const RevSettingsHeading(
                '色彩与模式',
                padding: EdgeInsets.fromLTRB(28, 12, 20, 7),
              ),
              RevSettingsGroup(
                dividerIndent: 16,
                children: [
                  Obx(
                    () => RevSettingsRow(
                      title: '主题模式',
                      disclosure: true,
                      summary: '当前：${ctr.themeType.value.label}',
                      insideMargin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 13,
                      ),
                      onClick: () async {
                        final result = await showDialog<ThemeType>(
                          context: context,
                          builder: (context) => SelectDialog<ThemeType>(
                            title: '主题模式',
                            value: ctr.themeType.value,
                            values: ThemeType.values
                                .map((e) => (e, e.label))
                                .toList(),
                          ),
                        );
                        if (result != null) {
                          try {
                            Get.find<MineController>().themeType.value = result;
                          } catch (_) {}
                          ctr.themeType.value = result;
                          GStorage.setting.put(
                            SettingBoxKey.themeMode,
                            result.index,
                          );
                          Get.changeThemeMode(
                            ThemeUtils.themeMode = result.toThemeMode,
                          );
                        }
                      },
                    ),
                  ),
                  Obx(
                    () => PopupListTile<FlexSchemeVariant>(
                      enabled: !ctr.dynamicColor.value,
                      title: const Text('调色板风格'),
                      value: () => (
                        _dynamicSchemeVariant,
                        _dynamicSchemeVariant.variantName,
                      ),
                      itemBuilder: (_) => FlexSchemeVariant.values
                          .map(
                            (e) => PopupMenuItem(
                              value: e,
                              child: Text(e.variantName),
                            ),
                          )
                          .toList(),
                      onSelected: (value, setState) {
                        _dynamicSchemeVariant = value;
                        GStorage.setting
                            .put(SettingBoxKey.schemeVariant, value.index)
                            .whenComplete(Get.updateMyAppTheme);
                      },
                    ),
                  ),
                  if (!Platform.isIOS)
                    Obx(
                      () => RevSettingsRow(
                        title: '动态取色 (Monet)',
                        summary: '跟随系统壁纸自动生成配色',
                        onClick: _onChanged,
                        endActions: [
                          Switch(value: ctr.dynamicColor.value, onChanged: _onChanged),
                        ],
                      ),
                    ),
                ],
              ),
              Obx(
                () => ctr.dynamicColor.value
                    ? const SizedBox.shrink()
                    : const RevSettingsHeading('主题色'),
              ),
              ViewSafeArea.horizontal(
                minLeft: 16,
                minRight: 16,
                minBottom: 8,
                child: Obx(_buildColorPanel),
              ),
              const RevSettingsHeading('预览'),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: SafeArea(top: false, child: _Preview()),
              ),
              const SizedBox(height: 24),
            ],
          ),
          const ViewSliverSafeArea.bottom(minBottom: 16),
        ],
    );
  }

  Widget _buildColorPanel() {
    final currentColor = ctr.currentColor.value;
    final scheme = ColorScheme.of(context);
    return AnimatedHeightWidgetExt(
      expand: !ctr.dynamicColor.value,
      duration: const Duration(milliseconds: 200),
      child: RevSurface(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        child: Wrap(
          spacing: 18,
          runSpacing: 16,
          alignment: .center,
          children: [
            Builder(
              builder: (context) {
                final isCurr = currentColor > colorThemeTypes.length;
                final color = isCurr
                    ? Color(currentColor)
                    : colorThemeTypes[currentColor].color;
                return GestureDetector(
                  behavior: .opaque,
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) => MiuixDialogShell(
                        title: '自定义主题色',
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 12,
                        ),
                        content: SlideColorPicker(
                          color: color,
                          onChanged: (Color? color) {
                            if (color != null) {
                              final res = color.toARGB32();
                              ctr.currentColor.value = res;
                              GStorage.setting
                                  .put(SettingBoxKey.customColor, res)
                                  .whenComplete(Get.updateMyAppTheme);
                            }
                          },
                        ),
                        actions: [
                          MiuixDialogPrimaryButton(
                            text: '完成',
                            onPressed: Get.back,
                          ),
                        ],
                      ),
                    );
                  },
                  child: Column(
                    spacing: 4,
                    children: [
                      ColorPalette(
                        colorScheme: color.asColorSchemeSeed(
                          _dynamicSchemeVariant,
                          theme.brightness,
                        ),
                        selected: isCurr,
                      ),
                      Text(
                        '自定义',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: isCurr
                              ? FontWeight.w600
                              : FontWeight.w400,
                          color: isCurr
                              ? scheme.primary
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            ...colorThemeTypes.mapIndexed(
              (i, e) {
                final color = e.color;
                final isCurr = currentColor == i;
                return GestureDetector(
                  behavior: .opaque,
                  onTap: () {
                    ctr.currentColor.value = i;
                    GStorage.setting
                        .put(SettingBoxKey.customColor, i)
                        .whenComplete(Get.updateMyAppTheme);
                  },
                  child: Column(
                    spacing: 4,
                    children: [
                      ColorPalette(
                        colorScheme: color.asColorSchemeSeed(
                          _dynamicSchemeVariant,
                          theme.brightness,
                        ),
                        selected: isCurr,
                      ),
                      Text(
                        e.label,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: isCurr
                              ? FontWeight.w600
                              : FontWeight.w400,
                          color: isCurr
                              ? scheme.primary
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ColorSelectController extends GetxController {
  final RxBool dynamicColor = Pref.dynamicColor.obs;
  final RxInt currentColor = Pref.customColor.obs;
  final Rx<ThemeType> themeType = Pref.themeType.obs;
}

class _Preview extends StatelessWidget {
  const _Preview();

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.of(context);
    const cardH = SizedBox(
      height: 110,
      child: VideoCardHSkeleton(skeleton: false),
    );
    const cardV = Expanded(
      child: SizedBox(
        height: 190,
        child: VideoCardVSkeleton(skeleton: false),
      ),
    );
    final child = DecoratedBox(
      decoration: ShapeDecoration(
        color: scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: RevTokens.surfaceCorners,
          side: BorderSide(color: scheme.outlineVariant, width: 0.75),
        ),
      ),
      child: ClipRRect(
        borderRadius: RevTokens.surfaceCorners,
        child: Column(
          crossAxisAlignment: .start,
          children: [
            Padding(
              padding: const .fromLTRB(12, 10, 12, 4),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 38,
                      child: DecoratedBox(
                        decoration: ShapeDecoration(
                          shape: const StadiumBorder(),
                          color: scheme.surfaceContainer,
                        ),
                        child: Row(
                          children: [
                            const SizedBox(width: 12),
                            Icon(Icons.search_rounded, size: 16, color: scheme.onSurfaceVariant),
                            const SizedBox(width: 8),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(Icons.notifications_none, size: 20),
                  const SizedBox(width: 8),
                  DecoratedBox(
                    decoration: ShapeDecoration(
                      color: scheme.surfaceContainer,
                      shape: const CircleBorder(),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(7),
                      child: Icon(
                        Icons.person_rounded,
                        size: 18,
                        color: scheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(children: [
                  for (final (index, item) in HomeTabType.values.indexed)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: index == 1 ? RevPalette.of(context).selected : Colors.transparent,
                        borderRadius: RevTokens.pillCorners,
                      ),
                      child: Text(item.label, style: TextStyle(
                        color: index == 1 ? scheme.onSurface : scheme.onSurfaceVariant,
                        fontSize: 12,
                      )),
                    ),
                ]),
              ),
            ),
            const Padding(
              padding: .symmetric(horizontal: Style.safeSpace, vertical: 6),
              child: Row(
                spacing: 8,
                children: [cardV, cardV],
              ),
            ),
            cardH,
            const SizedBox(height: 6),
            RevBottomBar(
              selectedIndex: 0,
              floating: false,
              includeBottomInset: false,
              showLabels: Pref.enableMYBar,
              onSelect: (_) {},
              items: NavigationBarType.values.map((item) => RevNavItem(
                icon: item.icon, selectedIcon: item.selectIcon, label: item.label,
              )).toList(),
            ),
          ],
        ),
      ),
    );

    return ExcludeFocus(
      child: IgnorePointer(
        child: Center(
          child: ConstrainedBox(
            constraints: const .new(maxWidth: 420),
            child: child,
          ),
        ),
      ),
    );
  }
}
