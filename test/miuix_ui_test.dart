import 'package:PiliPlus/common/widgets/rev/rev_dialog.dart';
import 'dart:io' show Directory;

import 'package:PiliPlus/common/widgets/custom_toast.dart';
import 'package:PiliPlus/common/widgets/main_layout.dart';
import 'package:PiliPlus/common/widgets/miuix/miuix_motion_system.dart';
import 'package:PiliPlus/common/widgets/miuix/miuix_widgets.dart';
import 'package:PiliPlus/models/common/setting_type.dart';
import 'package:PiliPlus/pages/setting/common_setting.dart';
import 'package:PiliPlus/pages/setting/models/model.dart';
import 'package:PiliPlus/pages/setting/setting_registry.dart';
import 'package:PiliPlus/pages/setting/widgets/dual_slider_dialog.dart';
import 'package:PiliPlus/pages/setting/widgets/multi_select_dialog.dart';
import 'package:PiliPlus/pages/setting/widgets/select_dialog.dart';
import 'package:PiliPlus/pages/setting/widgets/slider_dialog.dart';
import 'package:PiliPlus/utils/miuix_theme_bridge.dart';
import 'package:PiliPlus/utils/path_utils.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:flutter_miuix/miuix.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrapMiuix(Widget child, {Brightness brightness = Brightness.light}) {
  final isDark = brightness == Brightness.dark;
  final miuixColors = isDark ? darkColorScheme() : lightColorScheme();
  final baseScheme = ColorScheme.fromSeed(
    seedColor: miuixColors.primary,
    brightness: brightness,
  );
  final scheme = MiuixThemeBridge.toMaterialColorScheme(
    baseScheme: baseScheme,
    miuix: miuixColors,
    isDark: isDark,
  );
  return MaterialApp(
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: miuixColors.surface,
    ),
    home: MiuixTheme(
      data: MiuixThemeData(
        colors: miuixColors,
        textStyles: defaultTextStyles(),
        brightness: brightness,
      ),
      child: Scaffold(body: child),
    ),
  );
}

void main() {
  testWidgets('MiuixGroupedCard, MiuixIconBadge & MiuixSwitch render in light & dark', (
    tester,
  ) async {
    for (final brightness in Brightness.values) {
      bool enabled = true;
      await tester.pumpWidget(
        _wrapMiuix(
          StatefulBuilder(
            builder: (context, setState) => MiuixGroupedCard(
              children: [
                MiuixArrowPreference(
                  title: '外观设置',
                  summary: 'HyperOS 风格',
                  startAction: const MiuixIconBadge(icon: Icon(Icons.style)),
                  onClick: () {},
                ),
                MiuixSwitchPreference(
                  title: '动态取色',
                  value: enabled,
                  onChanged: (v) => setState(() => enabled = v),
                ),
              ],
            ),
          ),
          brightness: brightness,
        ),
      );
      expect(find.text('外观设置'), findsOneWidget);
      expect(find.text('动态取色'), findsOneWidget);
      await tester.tap(find.byType(MiuixSwitch));
      await tester.pumpAndSettle();
      expect(enabled, isFalse);
    }
  });

  testWidgets('MiuixFloatingNavigationBar shrink-wraps cleanly inside MainLayout', (
    tester,
  ) async {
    int selected = 0;
    await tester.pumpWidget(
      _wrapMiuix(
        StatefulBuilder(
          builder: (context, setState) => MainLayout(
            sideBar: null,
            body: const Center(child: Text('Feed Body')),
            bottomNav: MiuixFloatingNavigationBar(
              children: [
                MiuixFloatingNavigationBarItem(
                  selected: selected == 0,
                  onPressed: () => setState(() => selected = 0),
                  icon: const Icon(Icons.home),
                  label: '首页',
                ),
                MiuixFloatingNavigationBarItem(
                  selected: selected == 1,
                  onPressed: () => setState(() => selected = 1),
                  icon: const Icon(Icons.person),
                  label: '我的',
                ),
              ],
            ),
          ),
        ),
      ),
    );
    final navSize = tester.getSize(find.byType(MiuixFloatingNavigationBar));
    expect(navSize.height, lessThan(140));
    await tester.tap(find.byIcon(Icons.person));
    await tester.pumpAndSettle();
    expect(selected, 1);
  });

  testWidgets('MiuixTabBarBridge syncs with TabController', (tester) async {
    await tester.pumpWidget(
      _wrapMiuix(
        DefaultTabController(
          length: 3,
          child: Builder(
            builder: (context) {
              final ctr = DefaultTabController.of(context);
              return MiuixTabBarBridge(
                controller: ctr,
                tabs: const ['推荐', '热门', '直播'],
              );
            },
          ),
        ),
      ),
    );
    expect(find.text('推荐'), findsOneWidget);
    expect(find.text('热门'), findsOneWidget);
    await tester.tap(find.text('热门'));
    await tester.pumpAndSettle();
  });

  testWidgets('MIUIX dialogs and toast/loading widgets render cleanly', (
    tester,
  ) async {
    CustomToast.toastOpacity = 1.0;
    await tester.pumpWidget(
      _wrapMiuix(
        const Column(
          children: [
            CustomToast('已切换到 MIUIX 样式'),
            LoadingWidget('加载中...'),
          ],
        ),
        brightness: Brightness.dark,
      ),
    );
    expect(find.text('已切换到 MIUIX 样式'), findsOneWidget);
    expect(find.text('加载中...'), findsOneWidget);
    expect(find.byType(MiuixInfiniteProgressIndicator), findsOneWidget);

    await tester.pumpWidget(
      _wrapMiuix(
        const SelectDialog<int>(
          title: '主题模式',
          value: 0,
          values: [(0, '浅色'), (1, '深色')],
        ),
      ),
    );
    expect(find.text('主题模式'), findsOneWidget);
    expect(find.byType(RevChoiceRow), findsNWidgets(2));

    await tester.pumpWidget(
      _wrapMiuix(
        const MultiSelectDialog<int>(
          title: '多选',
          initValues: [1],
          values: {0: 'A', 1: 'B'},
        ),
      ),
    );
    expect(find.byType(RevChoiceRow), findsNWidgets(2));

    await tester.pumpWidget(
      _wrapMiuix(
        const SliderDialog(
          title: Text('缩放'),
          value: 1.0,
          min: 0.5,
          max: 2.0,
          divisions: 15,
        ),
      ),
    );
    expect(find.byType(Slider), findsOneWidget);
    final slider = tester.widget<Slider>(find.byType(Slider));
    expect(slider.min, 0.5);
    expect(slider.max, 2.0);
    expect(slider.divisions, 15);
    slider.onChanged!(1.5);
    await tester.pumpAndSettle();
    expect(tester.widget<Slider>(find.byType(Slider)).value, 1.5);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      _wrapMiuix(
        const DualSliderDialog(
          title: Text('宽度'),
          description1: Text('主页'),
          description2: Text('其他'),
          value1: 240,
          value2: 240,
          min: 150,
          max: 500,
        ),
      ),
    );
    expect(find.byType(Slider), findsNWidgets(2));
    final sliders = find.byType(Slider);
    tester.widget<Slider>(sliders.first).onChanged!(300);
    await tester.pumpAndSettle();
    expect(tester.widget<Slider>(sliders.first).value, 300);
    expect(tester.widget<Slider>(sliders.last).value, 240);
    tester.widget<Slider>(sliders.last).onChanged!(350);
    await tester.pumpAndSettle();
    expect(tester.widget<Slider>(sliders.first).value, 300);
    expect(tester.widget<Slider>(sliders.last).value, 350);
    expect(tester.takeException(), isNull);
  });

  testWidgets('MiuixSliverPage lays out below header on frame 1 with zero overlap', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrapMiuix(
        const MiuixSliverPage(
          title: '设置',
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('搜索设置'),
              ),
            ),
            SliverToBoxAdapter(
              child: MiuixCollapsibleSection(
                title: '高级自定义',
                badgeText: '3 项',
                child: MiuixGroupedCard(
                  children: [
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('MPV 缓冲参数'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        brightness: Brightness.dark,
      ),
    );

    // On Frame 1 (no extra post-frame pumps!), '搜索设置' must already sit
    // cleanly below the 78px compact large-title sliver navigation bar.
    final searchTop = tester.getTopLeft(find.text('搜索设置')).dy;
    expect(searchTop, greaterThanOrEqualTo(78));
    expect(find.text('高级自定义'), findsOneWidget);
    expect(find.text('MPV 缓冲参数'), findsNothing);

    await tester.tap(find.text('高级自定义'));
    await tester.pumpAndSettle();
    expect(find.text('MPV 缓冲参数'), findsOneWidget);
  });

  test('SettingRegistry curates all 5 modules cleanly with zero duplicates', () async {
    final tempDir = await Directory.systemTemp.createTemp('piliplus_test_');
    appSupportDirPath = tempDir.path;
    Hive.init(tempDir.path);
    GStorage.setting = await Hive.openBox('setting');
    GStorage.video = await Hive.openBox('video');
    GStorage.localCache = await Hive.openBox('localCache');
    GStorage.historyWord = await Hive.openBox('historyWord');
    addTearDown(() async {
      await Hive.close();
      if (tempDir.existsSync()) {
        await tempDir.delete(recursive: true);
      }
    });

    const coreTypes = [
      SettingType.appearance,
      SettingType.playback,
      SettingType.interaction,
      SettingType.contentFilter,
      SettingType.general,
    ];
    final seenTitles = <String>{};
    for (final type in coreTypes) {
      final bundle = SettingRegistry.bundleFor(type);
      expect(bundle.primarySections, isNotEmpty);
      final direct = bundle.primarySections.expand((section) => section.items);
      expect(direct.length, lessThanOrEqualTo(12), reason: type.title);
      for (final subPage in bundle.subPages) {
        expect(
          subPage.itemCount,
          lessThanOrEqualTo(12),
          reason: 'Sub-page "${subPage.title}" is too bloated (${subPage.itemCount} items)',
        );
      }
      for (final item in bundle.allItems) {
        final title = item.effectiveTitle;
        expect(
          seenTitles.add(title),
          isTrue,
          reason: 'Duplicate setting title detected: $title',
        );
      }
    }
    // Bound the visible choices separately from the searchable catalog.
    expect(seenTitles.length, lessThanOrEqualTo(123));
    expect(SettingRegistry.index.map((entry) => entry.item.effectiveTitle),
        unorderedEquals(seenTitles));
    for (final title in [
      '渲染性能档位',
      '页面过渡动画',
      '流量默认音质',
      '点播缓冲大小',
      '点播缓冲时长',
      '音画自动同步',
      '显示视频评论',
    ]) {
      expect(seenTitles, contains(title));
    }
    expect(seenTitles.contains('B站定向流量支持'), isFalse);
    expect(seenTitles.contains('Wi-Fi 默认画质'), isTrue);
    expect(seenTitles.contains('默认播放倍速'), isTrue);
    expect(seenTitles.contains('深浅外观'), isTrue);
    expect(seenTitles.contains('自动跳过广告片段（空降助手）'), isTrue);
    expect(SettingRegistry.allSearchableSettings.length, seenTitles.length);
  });

  testWidgets('SettingSubPage renders secondary customization groups below compact bar on frame 1', (
    tester,
  ) async {
    const group = SettingSubPageGroup(
      title: '解码与线路',
      sections: [
        SettingSection(
          title: '解码器',
          items: [
            NormalModel(
              title: '硬件加速解码',
              subtitle: '以较低功耗播放视频',
            ),
          ],
        ),
      ],
    );

    await tester.pumpWidget(
      _wrapMiuix(
        const SettingSubPage(group: group),
      ),
    );

    expect(find.text('解码与线路'), findsOneWidget);
    expect(find.text('解码器'), findsOneWidget);
    expect(find.text('硬件加速解码'), findsOneWidget);
    // Rev settings preserve the explanatory subtitle for informed choices.
    expect(find.text('以较低功耗播放视频'), findsOneWidget);
    expect(tester.getTopLeft(find.text('以较低功耗播放视频')).dy,
        greaterThan(tester.getTopLeft(find.text('硬件加速解码')).dy));
    final headerTop = tester.getTopLeft(find.text('解码器')).dy;
    expect(headerTop, greaterThanOrEqualTo(44));
  });

  testWidgets('MiuixGlassSurface, MiuixSlidingSegmentedControl & showMiuixActionSheet work smoothly', (
    tester,
  ) async {
    int mode = 0;
    String? picked;

    await tester.pumpWidget(
      _wrapMiuix(
        StatefulBuilder(
          builder: (context, setState) => Column(
            children: [
              MiuixGlassSurface(
                padding: const EdgeInsets.all(12),
                child: MiuixSlidingSegmentedControl<int>(
                  value: mode,
                  segments: const [
                    (value: 0, label: '浅色', icon: Icons.light_mode_outlined),
                    (value: 1, label: '深色', icon: Icons.dark_mode_outlined),
                    (value: 2, label: '自动', icon: null),
                  ],
                  onChanged: (v) => setState(() => mode = v),
                ),
              ),
              TextButton(
                onPressed: () => showMiuixActionSheet(
                  context: context,
                  title: '快捷操作',
                  actions: [
                    MiuixActionSheetItem(
                      title: '稍后再看',
                      icon: Icons.watch_later_outlined,
                      onTap: () => picked = 'later',
                    ),
                  ],
                  secondaryActions: [
                    MiuixActionSheetItem(
                      title: '不感兴趣',
                      icon: Icons.thumb_down_off_alt_rounded,
                      isDestructive: true,
                      onTap: () => picked = 'dislike',
                    ),
                  ],
                ),
                child: const Text('打开菜单'),
              ),
            ],
          ),
        ),
        brightness: Brightness.dark,
      ),
    );

    await tester.tap(find.text('深色'));
    await tester.pumpAndSettle();
    expect(mode, 1);

    await tester.tap(find.text('打开菜单'));
    await tester.pumpAndSettle();
    expect(find.text('快捷操作'), findsOneWidget);
    expect(find.text('稍后再看'), findsOneWidget);
    expect(find.text('不感兴趣'), findsOneWidget);
    expect(find.text('取消'), findsOneWidget);

    await tester.tap(find.text('稍后再看'));
    await tester.pumpAndSettle();
    expect(picked, 'later');
  });

  test('MiuixSpringCurve presets and Android-only PlatformUtils are well-formed', () {
    expect(PlatformUtils.isMobile, isTrue);
    expect(PlatformUtils.isDesktop, isFalse);
    expect(PlatformUtils.isDarwin, isFalse);

    for (final curve in [
      MiuixSpringCurve.page,
      MiuixSpringCurve.sheet,
      MiuixSpringCurve.bouncy,
      MiuixSpringCurve.snappy,
      MiuixSpringCurve.fluid,
    ]) {
      expect(curve.transform(0.0), 0.0);
      expect(curve.transform(1.0), 1.0);
      for (var t = 0.05; t < 1.0; t += 0.1) {
        final v = curve.transform(t);
        expect(v.isFinite, isTrue);
        expect(v, greaterThan(0.0));
      }
    }
  });

  testWidgets('MiuixLiquidNavBar switches destinations with spring capsule & rim', (
    tester,
  ) async {
    int selected = 0;
    await tester.pumpWidget(
      _wrapMiuix(
        StatefulBuilder(
          builder: (context, setState) => MainLayout(
            sideBar: null,
            body: const Center(child: Text('Home Feed')),
            bottomNav: MiuixLiquidNavBar(
              selectedIndex: selected,
              onSelect: (idx) => setState(() => selected = idx),
              items: const [
                MiuixLiquidNavItem(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: '首页',
                ),
                MiuixLiquidNavItem(
                  icon: Icon(Icons.explore_outlined),
                  selectedIcon: Icon(Icons.explore_rounded),
                  label: '动态',
                ),
                MiuixLiquidNavItem(
                  icon: Icon(Icons.person_outline_rounded),
                  selectedIcon: Icon(Icons.person_rounded),
                  label: '我的',
                ),
              ],
            ),
          ),
        ),
        brightness: Brightness.dark,
      ),
    );

    expect(find.text('首页'), findsOneWidget);
    expect(find.text('动态'), findsOneWidget);
    expect(find.text('我的'), findsOneWidget);
    await tester.tap(find.text('我的'));
    await tester.pumpAndSettle();
    expect(selected, 2);
  });
}
