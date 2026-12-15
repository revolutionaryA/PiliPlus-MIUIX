import 'package:PiliPlus/common/widgets/rev/rev_dialog.dart';
import 'package:PiliPlus/pages/setting/widgets/select_dialog.dart';
import 'package:PiliPlus/pages/setting/widgets/multi_select_dialog.dart';
import 'package:PiliPlus/common/widgets/player_bar.dart';
import 'package:PiliPlus/common/widgets/rev/rev_player.dart';
import 'package:PiliPlus/pages/video/introduction/ugc/widgets/action_item.dart';
import 'package:PiliPlus/plugin/pl_player/widgets/common_btn.dart';
import 'package:PiliPlus/common/widgets/rev/rev_settings.dart';
import 'package:PiliPlus/pages/mine/widgets/item_layout.dart';
import 'package:PiliPlus/common/widgets/rev/rev_media.dart';
import 'package:PiliPlus/common/widgets/rev/rev_icons.dart';
import 'package:PiliPlus/common/widgets/main_layout.dart';
import 'package:PiliPlus/common/constants.dart';
import 'package:PiliPlus/common/widgets/rev/rev_navigation.dart';
import 'package:PiliPlus/common/widgets/rev/rev_tokens.dart';
import 'package:PiliPlus/common/widgets/rev/rev_widgets.dart';
import 'package:PiliPlus/http/api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Rev settings controls work without a MIUIX theme', (tester) async {
    for (final brightness in [Brightness.light, Brightness.dark]) {
      var selected = 0;
      await tester.pumpWidget(MaterialApp(
        key: ValueKey(brightness),
        theme: ThemeData(brightness: brightness),
        home: Scaffold(body: Center(child: SizedBox(
          width: 210,
          child: StatefulBuilder(builder: (context, setState) =>
            RevSegmentedControl<int>(
              value: selected,
              segments: const [
                (value: 0, label: '简洁', icon: null),
                (value: 1, label: '自然', icon: null),
                (value: 2, label: '弹性', icon: null),
              ],
              onChanged: (value) => setState(() => selected = value),
            ),
          ),
        ))),
      ));
      await tester.tap(find.text('弹性'));
      await tester.pumpAndSettle();
      expect(selected, 2);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Rev single selection returns the original typed value', (tester) async {
    int? selected;
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Builder(
      builder: (context) => TextButton(
        onPressed: () async {
          selected = await showDialog<int>(
            context: context,
            builder: (_) => const SelectDialog<int>(
              value: 0, title: '主题模式', values: [(0, '浅色'), (1, '深色')],
            ),
          );
        },
        child: const Text('打开'),
      ),
    ))));
    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('深色'));
    await tester.pumpAndSettle();
    expect(selected, 1);
    expect(find.byType(RevChoiceRow), findsNothing);
  });

  testWidgets('Rev multiselect changes local state without a MIUIX theme', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: MultiSelectDialog<int>(
      title: '多选测试', initValues: [1], values: {0: '选项甲', 1: '选项乙'},
    ))));
    final rows = find.byType(RevChoiceRow);
    expect(tester.widget<RevChoiceRow>(rows.first).selected, false);
    expect(tester.widget<RevChoiceRow>(rows.last).selected, true);
    await tester.tap(find.text('选项甲'));
    await tester.pumpAndSettle();
    expect(tester.widget<RevChoiceRow>(rows.first).selected, true);
    await tester.tap(find.text('选项乙'));
    await tester.pumpAndSettle();
    expect(tester.widget<RevChoiceRow>(rows.last).selected, false);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion keeps action buttons interactive', (tester) async {
    var count = 0;
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: Center(child: SizedBox(width: 240, height: 54, child: Row(children: [
        ActionItem(icon: const Icon(Icons.star_border_rounded),
          selectIcon: const Icon(Icons.star_rounded), text: '收藏',
          onTap: () => count++),
        ActionItem(icon: const Icon(Icons.share_outlined), text: '分享',
          onTap: () => count++),
      ]))),
    ))));
    expect(find.byType(AnimatedSwitcher), findsNothing);
    await tester.tap(find.text('收藏'));
    await tester.tap(find.text('分享'));
    expect(count, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('player pill keeps toolbar controls tappable in both themes', (tester) async {
    for (final brightness in [Brightness.light, Brightness.dark]) {
      var taps = 0;
      await tester.pumpWidget(MaterialApp(
        theme: ThemeData(brightness: brightness),
        home: Scaffold(body: Center(child: SizedBox(width: 320,
          child: PlayerBar(
            left: RevPlayerPill(child: Row(mainAxisSize: MainAxisSize.min, children: [
              ComBtn(tooltip: '播放', icon: const Icon(Icons.play_arrow), onTap: () => taps++),
              const Text('00:30 / 03:00'),
            ])),
            right: RevPlayerPill(child: Row(mainAxisSize: MainAxisSize.min, children: [
              ComBtn(tooltip: '全屏', icon: const Icon(Icons.fullscreen), onTap: () => taps++),
              const Text('1.0X'),
            ])),
          ),
        ))),
      ));
      await tester.tap(find.byTooltip('播放'));
      await tester.tap(find.byTooltip('全屏'));
      expect(taps, 2);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('video action preserves tap and long press callbacks', (tester) async {
    var taps = 0;
    var longPresses = 0;
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Center(child: SizedBox(
      width: 280, height: 54,
      child: Row(children: [
        ActionItem(icon: const Icon(Icons.star_border_rounded),
          selectIcon: const Icon(Icons.star_rounded), selectStatus: true,
          text: '12', onTap: () => taps++, onLongPress: () => longPresses++),
        ActionItem(icon: const Icon(Icons.ios_share_rounded),
          text: '3', onTap: () => taps++),
      ]),
    )))));
    expect(find.byIcon(Icons.star_rounded), findsOneWidget);
    await tester.tap(find.text('12'));
    await tester.longPress(find.text('12'));
    await tester.tap(find.text('3'));
    expect(taps, 2);
    expect(longPresses, 1);
    expect(tester.takeException(), isNull);
  });


  testWidgets('Rev grouped settings preserve row actions and disabled state', (tester) async {
    var taps = 0;
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: SingleChildScrollView(
      child: RevSettingsGroup(children: [
        RevSettingsRow(title: '播放设置', summary: '清晰度', disclosure: true, onClick: () => taps++),
        RevSettingsRow(title: '禁用项', enabled: false, onClick: () => taps++),
      ]),
    ))));
    expect(find.text('清晰度'), findsOneWidget);
    await tester.tap(find.text('播放设置'));
    await tester.tap(find.text('禁用项'));
    expect(taps, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Rev settings group adapts to narrow screens and large text', (tester) async {
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Center(
      child: SizedBox(width: 280, child: MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(1.5)),
        child: RevSettingsGroup(children: [
          RevSettingsRow(title: '显示底栏文字', summary: '默认仅显示图标', endActions: [
            Switch(value: false, onChanged: (_) {}),
          ]),
        ]),
      )),
    ))));
    expect(find.text('显示底栏文字'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });


  testWidgets('profile shortcuts wrap on compact screens without losing taps', (tester) async {
    var taps = 0;
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Center(
      child: SizedBox(width: 280, child: MineItemLayout(children: [
        for (var i = 0; i < 5; i++)
          TextButton(onPressed: () => taps++, child: Text('入口 $i')),
      ])),
    ))));
    expect(tester.getTopLeft(find.text('入口 2')).dy,
        greaterThan(tester.getTopLeft(find.text('入口 0')).dy));
    await tester.tap(find.text('入口 4'));
    expect(taps, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Rev back button pops the active route', (tester) async {
    await tester.pumpWidget(MaterialApp(home: Builder(builder: (context) =>
      Scaffold(body: TextButton(
        onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => Scaffold(appBar: AppBar(leading: const RevBackButton()), body: const Text('详情')),
        )),
        child: const Text('打开'),
      )),
    )));
    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();
    expect(find.text('详情'), findsOneWidget);
    await tester.tap(find.byTooltip('返回'));
    await tester.pumpAndSettle();
    expect(find.text('打开'), findsOneWidget);
  });


  testWidgets('editable search retains text, submit and clear callbacks', (tester) async {
    final controller = TextEditingController();
    final focus = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(focus.dispose);
    var submitted = 0;
    var changed = '';
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: RevSearchField(
      controller: controller,
      focusNode: focus,
      hint: '搜索视频',
      onChanged: (value) => changed = value,
      onSubmit: () => submitted++,
      onClear: controller.clear,
    ))));
    await tester.enterText(find.byType(TextField), 'PiliRev');
    await tester.pump();
    expect(changed, 'PiliRev');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    expect(submitted, 1);
    await tester.tap(find.byTooltip('清空搜索'));
    await tester.pump();
    expect(controller.text, isEmpty);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('media surface preserves click and long press', (tester) async {
    var taps = 0;
    var longPresses = 0;
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: RevMediaSurface(
      onTap: () => taps++,
      onLongPress: () => longPresses++,
      child: const SizedBox(width: 120, height: 80, child: Icon(RevIcons.play)),
    ))));
    await tester.tap(find.byIcon(RevIcons.play));
    await tester.longPress(find.byIcon(RevIcons.play));
    expect(taps, 1);
    expect(longPresses, 1);
    expect(tester.takeException(), isNull);
  });


  testWidgets('main layout reserves navigation and gesture space', (tester) async {
    const bodyKey = ValueKey('body');
    const navKey = ValueKey('nav');
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: MainLayout(
      sideBar: null,
      bottomNav: SizedBox(key: navKey, height: 76, width: 300),
      body: ColoredBox(key: bodyKey, color: Colors.black),
    ))));
    expect(tester.getRect(find.byKey(bodyKey)).bottom,
        tester.getRect(find.byKey(navKey)).top);
    expect(tester.takeException(), isNull);
  });

  testWidgets('navigation defaults to icon only with accessible labels', (tester) async {
    var selected = 0;
    Widget app(bool labels) => MaterialApp(home: Scaffold(body: RevBottomBar(
      items: const [
        RevNavItem(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_outlined), label: '首页'),
        RevNavItem(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person_outline), label: '我的'),
      ],
      selectedIndex: selected,
      onSelect: (index) => selected = index,
      floating: false,
      showLabels: labels,
    )));
    await tester.pumpWidget(app(false));
    expect(find.text('首页'), findsNothing);
    expect(find.text('我的'), findsNothing);
    await tester.tap(find.byIcon(Icons.person_outline));
    expect(selected, 1);
    await tester.pumpWidget(app(true));
    await tester.pumpAndSettle();
    expect(find.text('首页'), findsOneWidget);
    expect(find.text('我的'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('channel taps, reselection and controller changes stay in sync', (tester) async {
    final controller = TabController(length: 3, vsync: const TestVSync());
    addTearDown(controller.dispose);
    var reselected = -1;
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: RevChannelBar(
      controller: controller,
      tabs: const ['推荐', '热门', '直播'],
      onReselect: (index) => reselected = index,
    ))));
    await tester.pumpAndSettle();
    await tester.tap(find.text('热门'));
    await tester.pumpAndSettle();
    expect(controller.index, 1);
    await tester.tap(find.text('热门'));
    expect(reselected, 1);
    controller.index = 2;
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('solid bottom navigation retains labels and tap targets', (tester) async {
    var selected = 0;
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: RevBottomBar(
      items: const [
        RevNavItem(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: '首页'),
        RevNavItem(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: '我的'),
      ],
      selectedIndex: selected,
      onSelect: (index) => selected = index,
      floating: true,
      showLabels: true,
    ))));
    await tester.tap(find.text('我的'));
    expect(selected, 1);
    expect(tester.takeException(), isNull);
  });

  test('PiliRev branding and update source refer to the same fork', () {
    expect(Constants.appName, 'PiliRev');
    expect(Api.latestApp, Constants.releasesApiUrl);
    expect(Constants.sourceCodeUrl, contains(Constants.repository));
    expect(Constants.sourceCodeUrl, isNot(Constants.upstreamCodeUrl));
  });

  test('neutral palettes retain readable text contrast', () {
    for (final palette in [RevPalette.light, RevPalette.dark]) {
      double contrast(Color a, Color b) {
        final l1 = a.computeLuminance();
        final l2 = b.computeLuminance();
        return l1 > l2 ? (l1 + 0.05) / (l2 + 0.05) : (l2 + 0.05) / (l1 + 0.05);
      }

      expect(contrast(palette.text, palette.background), greaterThan(4.5));
      expect(contrast(palette.muted, palette.surface), greaterThan(4.5));
    }
  });

  for (final brightness in Brightness.values) {
    testWidgets('Rev controls render and invoke callbacks in $brightness', (tester) async {
      var searches = 0;
      var actions = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(brightness: brightness),
          home: Scaffold(
            body: Column(
              children: [
                RevSurface(
                  child: RevIconButton(
                    icon: Icons.settings_outlined,
                    label: '设置',
                    onPressed: () => actions++,
                  ),
                ),
                RevSearchTrigger(
                  label: '搜索视频',
                  onTap: () => searches++,
                ),
              ],
            ),
          ),
        ),
      );
      final context = tester.element(find.byType(RevSurface));
      expect(RevPalette.of(context), brightness == Brightness.dark ? RevPalette.dark : RevPalette.light);
      expect(tester.getSize(find.byType(RevIconButton)).height, 48);
      expect(tester.getSize(find.byType(RevSearchTrigger)).height, greaterThanOrEqualTo(48));
      await tester.tap(find.byTooltip('设置'));
      await tester.tap(find.text('搜索视频'));
      await tester.pump();
      expect(actions, 1);
      expect(searches, 1);
      expect(tester.takeException(), isNull);
    });
  }
}
