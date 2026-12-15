import 'package:PiliPlus/common/motion/route_transition.dart';
import 'package:PiliPlus/common/motion/tab_reveal.dart';
import 'package:PiliPlus/common/widgets/rev/rev_navigation.dart';
import 'package:PiliPlus/utils/app_performance.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _items = [
  RevNavItem(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: '首页'),
  RevNavItem(icon: Icon(Icons.dynamic_feed_outlined), selectedIcon: Icon(Icons.dynamic_feed), label: '动态'),
  RevNavItem(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: '我的'),
];

void main() {
  testWidgets('one indicator survives rapid retargeting and ends at selected slot', (tester) async {
    var index = 0;
    late StateSetter update;
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Center(
      child: SizedBox(width: 300, child: StatefulBuilder(builder: (context, setState) {
        update = setState;
        return RevBottomBar(
          items: _items, selectedIndex: index, floating: false,
          onSelect: (value) => setState(() => index = value),
        );
      })),
    ))));
    final indicator = find.byKey(const ValueKey('rev-nav-indicator'));
    expect(indicator, findsOneWidget);
    final start = tester.getCenter(indicator).dx;
    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    final mid = tester.getCenter(indicator).dx;
    expect(mid, greaterThan(start));
    expect(indicator, findsOneWidget);
    update(() => index = 1);
    await tester.pump();
    expect(tester.getCenter(indicator).dx, closeTo(mid, .1));
    await tester.pumpAndSettle();
    expect(indicator, findsOneWidget);
    expect(tester.getCenter(indicator).dx, closeTo(start + 100, .1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion snaps indicator to destination', (tester) async {
    var index = 0;
    await tester.pumpWidget(MaterialApp(home: MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: Scaffold(body: Center(child: SizedBox(width: 300,
        child: StatefulBuilder(builder: (context, setState) => RevBottomBar(
          items: _items, selectedIndex: index, floating: false,
          onSelect: (value) => setState(() => index = value),
        )),
      ))),
    )));
    final indicator = find.byKey(const ValueKey('rev-nav-indicator'));
    final start = tester.getCenter(indicator).dx;
    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pump();
    expect(tester.getCenter(indicator).dx, closeTo(start + 200, .1));
  });

  testWidgets('tab reveal keeps child state and does not reset on interruption', (tester) async {
    var index = 0;
    late StateSetter update;
    final key = GlobalKey();
    final child = TextField(key: key);
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: StatefulBuilder(
      builder: (context, setState) {
        update = setState;
        return RevTabReveal(selectedIndex: index, child: child);
      },
    ))));
    await tester.enterText(find.byType(TextField), '保留状态');
    final origin = tester.getTopLeft(find.byKey(key));
    update(() => index = 2);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    final opacity = find.descendant(
      of: find.byType(RevTabReveal), matching: find.byType(Opacity),
    ).first;
    final mid = tester.widget<Opacity>(opacity).opacity;
    expect(mid, lessThan(1));
    expect(tester.getTopLeft(find.byKey(key)), origin);
    update(() => index = 1);
    await tester.pump();
    expect(tester.widget<Opacity>(opacity).opacity, closeTo(mid, .001));
    await tester.pumpAndSettle();
    expect(tester.widget<Opacity>(opacity).opacity, 1);
    expect(find.text('保留状态'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('route uses physical progress directly without second easing', (tester) async {
    final previous = AppPerformance.effective;
    AppPerformance.effective = PerformanceMode.full;
    addTearDown(() => AppPerformance.effective = previous);
    const marker = ValueKey('route-child');
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: Align(
      alignment: Alignment.topLeft,
      child: SizedBox(width: 200, height: 100, child: RevRouteTransition(
        animation: AlwaysStoppedAnimation(.5),
        secondaryAnimation: AlwaysStoppedAnimation(0.0),
        child: SizedBox.expand(key: marker),
      )),
    ))));
    expect(tester.getTopLeft(find.byKey(marker)).dx, closeTo(100, .1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('route preserves text size and snaps translation to device pixels',
      (tester) async {
    final previous = AppPerformance.effective;
    AppPerformance.effective = PerformanceMode.full;
    addTearDown(() => AppPerformance.effective = previous);
    const marker = ValueKey('route-text');
    await tester.pumpWidget(const MaterialApp(home: MediaQuery(
      data: MediaQueryData(devicePixelRatio: 2.75),
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: 203, height: 100, child: RevRouteTransition(
          animation: AlwaysStoppedAnimation(.731),
          secondaryAnimation: AlwaysStoppedAnimation(.4),
          child: SizedBox.expand(key: marker),
        )),
      ),
    )));
    final rect = tester.getRect(find.byKey(marker));
    expect(rect.size, const Size(203, 100));
    expect(rect.top, 0);
    expect(rect.left * 2.75, closeTo(123, .001));
  });
}
