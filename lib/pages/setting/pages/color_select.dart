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
import 'package:flutter_miuix/miuix.dart';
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
  late final MiuixExitUntilCollapsedScrollBehavior _scrollBehavior =
      miuixScrollBehavior();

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
  void dispose() {
    _scrollBehavior.state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final miuix = MiuixTheme.of(context).colors;
    return MiuixScaffold(
      topBar: MiuixTopAppBar(
        title: '应用主题',
        scrollBehavior: _scrollBehavior,
        navigationIcon: MiuixIconButton(
          onPressed: Get.back,
          child: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20,
            color: miuix.onSurface,
          ),
        ),
      ),
      content: (padding) => Material(
        type: MaterialType.transparency,
        child: MiuixScrollBehaviorListener(
          behavior: _scrollBehavior,
          child: Padding(
            padding: EdgeInsets.only(top: padding.top),
            child: CustomScrollView(
              slivers: [
                SliverList.list(
                  children: [
                    const MiuixSmallTitle('色彩与模式'),
                    MiuixGroupedCard(
                      children: [
                        Obx(
                          () => MiuixArrowPreference(
                            title: '主题模式',
                            summary: '当前模式：${ctr.themeType.value.label}',
                            startAction: MiuixIconBadge(
                              icon: const Icon(Icons.flashlight_on_outlined),
                              color: miuix.primary,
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
                                  Get.find<MineController>().themeType.value =
                                      result;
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
                            leading: const Icon(Icons.palette_outlined),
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
                            () => MiuixSwitchPreference(
                              title: '动态取色 (Monet)',
                              summary: '跟随系统壁纸自动生成 HyperOS 配色',
                              startAction: MiuixIconBadge(
                                icon: const Icon(Icons.color_lens_outlined),
                                color: miuix.primary,
                              ),
                              value: ctr.dynamicColor.value,
                              onChanged: _onChanged,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Obx(
                      () => ctr.dynamicColor.value
                          ? const SizedBox.shrink()
                          : const MiuixSmallTitle('主题色'),
                    ),
                    ViewSafeArea.horizontal(
                      minLeft: 12,
                      minRight: 12,
                      minBottom: 12,
                      child: Obx(_buildColorPanel),
                    ),
                    const MiuixSmallTitle('预览'),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: SafeArea(top: false, child: _Preview()),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
                const ViewSliverSafeArea.bottom(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildColorPanel() {
    final currentColor = ctr.currentColor.value;
    final miuix = MiuixTheme.of(context).colors;
    return AnimatedHeightWidgetExt(
      expand: !ctr.dynamicColor.value,
      duration: const Duration(milliseconds: 200),
      child: MiuixCard(
        cornerRadius: 16,
        insideMargin: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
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
                              ? miuix.primary
                              : miuix.onSurfaceVariantSummary,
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
                              ? miuix.primary
                              : miuix.onSurfaceVariantSummary,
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
    final miuix = MiuixTheme.of(context).colors;
    const cardH = SizedBox(
      height: 110,
      child: VideoCardHSkeleton(skeleton: false),
    );
    const cardV = Expanded(
      child: SizedBox(
        height: 190,
        child: MiuixCard(
          cornerRadius: 14,
          child: VideoCardVSkeleton(skeleton: false),
        ),
      ),
    );
    final child = DecoratedBox(
      decoration: ShapeDecoration(
        color: miuix.surface,
        shape: MiuixSquircleBorder(
          cornerRadius: 20,
          side: BorderSide(color: miuix.dividerLine, width: 0.75),
        ),
      ),
      child: ClipPath(
        clipper: const ShapeBorderClipper(
          shape: MiuixSquircleBorder(cornerRadius: 20),
        ),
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
                          shape: const MiuixSquircleBorder(cornerRadius: 19),
                          color: miuix.surfaceContainer,
                        ),
                        child: Row(
                          children: [
                            const SizedBox(width: 12),
                            MiuixIcon(
                              vector: MiuixIcons.basic.search,
                              size: 16,
                              tint: miuix.onSurfaceVariantActions,
                            ),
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
                      color: miuix.surfaceContainer,
                      shape: const CircleBorder(),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(7),
                      child: Icon(
                        Icons.person_rounded,
                        size: 18,
                        color: miuix.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              child: MiuixTabRow(
                tabs: HomeTabType.values.map((e) => e.label).toList(),
                selectedTabIndex: 1,
                height: 34,
                minWidth: 56,
                onTabSelected: (_) {},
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
            MiuixNavigationBar(
              defaultWindowInsetsPadding: false,
              children: NavigationBarType.values
                  .mapIndexed(
                    (idx, item) => MiuixNavigationBarItem(
                      selected: idx == 0,
                      onPressed: () {},
                      icon: idx == 0 ? item.selectIcon : item.icon,
                      label: item.label,
                    ),
                  )
                  .toList(),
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
