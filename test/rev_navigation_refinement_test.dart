import 'package:PiliPlus/common/motion/selection_motion.dart';
import 'package:PiliPlus/common/motion/tab_reveal.dart';
import 'package:PiliPlus/common/widgets/rev/rev_navigation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

const _items = [
  RevNavItem(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: '首页'),
  RevNavItem(icon: Icon(Icons.dynamic_feed_outlined), selectedIcon: Icon(Icons.dynamic_feed), label: '动态'),
  RevNavItem(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: '我的'),
];

void main() {
  testWidgets('main indicator and reveal use a shared spring through retargets', (tester) async {
    var index = 0;
    late StateSetter update;
    late RevSelectionMotion shared;
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: StatefulBuilder(
      builder: (context, setState) {
        update = setState;
        return RevSelectionHost(
          selectedIndex: index,
          builder: (context, motion) {
            shared = motion;
            return Column(children: [
              Expanded(child: RevTabReveal(
                selectedIndex: index, motion: motion, child: const Text('content'),
              )),
              SizedBox(width: 300, child: RevBottomBar(
                items: _items, selectedIndex: index, floating: false, motion: motion,
                onSelect: (i) => setState(() => index = i),
              )),
            ]);
          },
        );
      },
    ))));
    final indicator = find.byKey(const ValueKey('rev-nav-indicator'));
    final opacity = find.descendant(
      of: find.byType(RevTabReveal), matching: find.byType(Opacity),
    ).first;
    final start = tester.getCenter(indicator).dx;
    update(() => index = 2);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(shared.position, greaterThan(0));
    expect(tester.getCenter(indicator).dx, closeTo(start + 100 * shared.position, .1));
    final mid = tester.widget<Opacity>(opacity).opacity;
    expect(mid, greaterThanOrEqualTo(.95));
    expect(mid, closeTo(.95 + .05 * shared.reveal, .001));
    update(() => index = 1);
    await tester.pump();
    expect(tester.widget<Opacity>(opacity).opacity, closeTo(mid, .001));
    await tester.pumpAndSettle();
    expect(shared.position, 1);
    expect(tester.widget<Opacity>(opacity).opacity, 1);
    expect(indicator, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('channel tap and direct swipe share one variable-width indicator', (tester) async {
    final controller = TabController(length: 3, vsync: const TestVSync(),
      animationDuration: Duration.zero);
    addTearDown(controller.dispose);
    late RevSelectionMotion shared;
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: RevChannelMotionHost(
      controller: controller,
      builder: (context, motion, select) {
        shared = motion;
        return Column(children: [
          RevChannelBar(controller: controller,
            tabs: const ['推荐', '热门视频', '影视'], motion: motion, onSelect: select),
          Expanded(child: RevTabReveal(
            selectedIndex: controller.index, motion: motion,
            child: TabBarView(controller: controller, children: const [
              Center(child: Text('page 0')),
              Center(child: Text('page 1')),
              Center(child: Text('page 2')),
            ]),
          )),
        ]);
      },
    ))));
    final indicator = find.byKey(const ValueKey('rev-channel-indicator'));
    final startWidth = tester.getSize(indicator).width;
    await tester.tap(find.text('热门视频'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    expect(controller.index, 1);
    expect(shared.position, greaterThan(0));
    expect(shared.position, lessThan(1));
    expect(indicator, findsOneWidget);
    expect(tester.getSize(indicator).width, greaterThan(startWidth));
    await tester.pumpAndSettle();
    expect(shared.position, 1);
    expect(find.text('page 1').hitTestable(), findsOneWidget);
    final gesture = await tester.startGesture(tester.getCenter(find.text('page 1')));
    await gesture.moveBy(const Offset(-40, 0));
    await tester.pump();
    await gesture.moveBy(const Offset(-120, 0));
    await tester.pump();
    expect(shared.position, greaterThan(1));
    expect(shared.position, lessThan(2));
    expect(shared.reveal, 1);
    expect(indicator, findsOneWidget);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(shared.position, closeTo(controller.index.toDouble(), .001));
    expect(tester.takeException(), isNull);
  });

  testWidgets('shared motion honors reduce motion and large text', (tester) async {
    final controller = TabController(length: 2, vsync: const TestVSync(),
      animationDuration: Duration.zero);
    addTearDown(controller.dispose);
    late RevSelectionMotion shared;
    await tester.pumpWidget(MaterialApp(home: MediaQuery(
      data: const MediaQueryData(disableAnimations: true, textScaler: TextScaler.linear(2)),
      child: Scaffold(body: RevChannelMotionHost(
        controller: controller,
        builder: (context, motion, select) {
          shared = motion;
          return RevChannelBar(controller: controller,
            tabs: const ['推荐', '热门视频'], motion: motion, onSelect: select);
        },
      )),
    )));
    await tester.tap(find.text('热门视频'));
    await tester.pumpAndSettle();
    expect(shared.position, 1);
    expect(shared.reveal, 1);
    expect(shared.isAnimating, isFalse);
    expect(find.byKey(const ValueKey('rev-channel-indicator')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
