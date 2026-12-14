import 'package:PiliPlus/common/widgets/custom_toast.dart';
import 'package:PiliPlus/common/widgets/main_layout.dart';
import 'package:PiliPlus/common/widgets/miuix/miuix_widgets.dart';
import 'package:PiliPlus/pages/setting/widgets/dual_slider_dialog.dart';
import 'package:PiliPlus/pages/setting/widgets/multi_select_dialog.dart';
import 'package:PiliPlus/pages/setting/widgets/select_dialog.dart';
import 'package:PiliPlus/pages/setting/widgets/slider_dialog.dart';
import 'package:PiliPlus/utils/miuix_theme_bridge.dart';
import 'package:flutter_miuix/miuix.dart';
import 'package:flutter_test/flutter_test.dart';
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
    expect(find.byType(MiuixRadioButtonPreference), findsNWidgets(2));

    await tester.pumpWidget(
      _wrapMiuix(
        const MultiSelectDialog<int>(
          title: '多选',
          initValues: [1],
          values: {0: 'A', 1: 'B'},
        ),
      ),
    );
    expect(find.byType(MiuixCheckboxPreference), findsNWidgets(2));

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
    expect(find.byType(MiuixSlider), findsOneWidget);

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
    expect(find.byType(MiuixSlider), findsNWidgets(2));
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
    // cleanly below the 96px large-title sliver navigation bar.
    final searchTop = tester.getTopLeft(find.text('搜索设置')).dy;
    expect(searchTop, greaterThanOrEqualTo(96));
    expect(find.text('高级自定义'), findsOneWidget);
    expect(find.text('MPV 缓冲参数'), findsNothing);

    await tester.tap(find.text('高级自定义'));
    await tester.pumpAndSettle();
    expect(find.text('MPV 缓冲参数'), findsOneWidget);
  });
}
