import 'package:PiliPlus/common/motion/rev_motion.dart';
import 'package:PiliPlus/common/widgets/rev/rev_widgets.dart';
import 'package:PiliPlus/utils/app_performance.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('projected back gesture respects reversals and display width', () {
    expect(RevBackDecision.commit(.68, 0, 400), isFalse);
    expect(RevBackDecision.commit(.68, 120, 400), isTrue);
    expect(RevBackDecision.commit(.68, 240, 800), isTrue);
    expect(RevBackDecision.commit(.2, -800, 400), isFalse);
    expect(RevBackDecision.commit(.98, 800, 400), isTrue);
    expect(RevBackDecision.commit(.2, 10, 0), isFalse);
  });

  test('Fluid B tokens retain the chosen response and damping', () {
    expect(RevMotionTokens.page.response, .34);
    expect(RevMotionTokens.page.dampingRatio, .94);
    expect(RevMotionTokens.navigation.dampingRatio, .86);
    expect(RevMotionTokens.hero.response, .38);
    expect(RevMotionTokens.sheet.dampingRatio, .92);
    expect(RevMotionTokens.micro.response, .16);
    expect(RevMotionTokens.pressedScale, .97);
    expect(RevMotionTokens.page.description.stiffness, greaterThan(0));
  });

  test('motion policy respects performance and reduced motion', () {
    const full = RevMotionPolicy(
      performance: PerformanceMode.full,
      reduceMotion: false,
    );
    const balanced = RevMotionPolicy(
      performance: PerformanceMode.balanced,
      reduceMotion: false,
    );
    const lite = RevMotionPolicy(
      performance: PerformanceMode.lite,
      reduceMotion: false,
    );
    const reduced = RevMotionPolicy(
      performance: PerformanceMode.full,
      reduceMotion: true,
    );
    expect(full.pageDepth, isTrue);
    expect(balanced.pageDepth, isFalse);
    expect(balanced.pageParallax, isTrue);
    expect(lite.pageParallax, isFalse);
    expect(lite.heroFlight, isFalse);
    expect(lite.pressScale, .99);
    expect(reduced.heroFlight, isFalse);
    expect(reduced.pressScale, 1);
    expect(reduced.duration(RevMotionTokens.tabContentDuration), Duration.zero);
  });

  testWidgets('retargeting preserves position and initial velocity direction', (
    tester,
  ) async {
    final spring = RevSpringController(vsync: const TestVSync());
    // TestVSync uses a real Ticker driven by the widget test clock.
    addTearDown(spring.dispose);
    spring.settleTo(1, spec: RevMotionTokens.page);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    final position = spring.value;
    expect(position, greaterThan(0));
    expect(position, lessThan(1));
    expect(spring.velocity, greaterThan(0));
    spring.settleTo(0, spec: RevMotionTokens.page);
    expect(spring.value, closeTo(position, 1e-9));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));
    // A reverse target must not instantly discard positive momentum.
    expect(spring.value, greaterThan(position));
    await tester.pumpAndSettle();
    expect(spring.value, 0);
    expect(spring.isAnimating, isFalse);
  });

  testWidgets('drag takeover, release, snap and reduced motion', (tester) async {
    final spring = RevSpringController(vsync: const TestVSync());
    addTearDown(spring.dispose);
    spring.settleTo(1, spec: RevMotionTokens.navigation);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 32));
    final stopped = spring.beginDrag();
    await tester.pump(const Duration(milliseconds: 50));
    expect(spring.value, stopped);
    spring.dragTo(.45);
    expect(spring.value, .45);
    spring.settleTo(
      1,
      spec: RevMotionTokens.back,
      initialVelocity: 2,
    );
    await tester.pumpAndSettle();
    expect(spring.value, 1);
    spring.settleTo(0, spec: RevMotionTokens.back, reduceMotion: true);
    expect(spring.value, 0);
    expect(spring.isAnimating, isFalse);
    spring.dragTo(1.1);
    expect(spring.progress, 1);
    spring.dragTo(-.1);
    expect(spring.progress, 0);
    expect(() => spring.jumpTo(double.nan), throwsArgumentError);
  });

  testWidgets('toolbar feedback preserves taps, layout and cancellation', (
    tester,
  ) async {
    final previous = AppPerformance.effective;
    AppPerformance.effective = PerformanceMode.full;
    addTearDown(() => AppPerformance.effective = previous);
    var taps = 0;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: Center(child: RevIconButton(
        icon: Icons.person_outline,
        label: 'profile',
        onPressed: () => taps++,
      ))),
    ));
    final button = find.byType(RevIconButton);
    final size = tester.getSize(button);
    final gesture = await tester.startGesture(tester.getCenter(button));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 90));
    final transform = find.descendant(
      of: find.byType(RevPressFeedback),
      matching: find.byType(Transform),
    ).first;
    expect(tester.widget<Transform>(transform).transform.storage[0],
        lessThan(1));
    expect(tester.getSize(button), size);
    await gesture.cancel();
    await tester.pumpAndSettle();
    expect(taps, 0);
    expect(tester.widget<Transform>(transform).transform.storage[0], 1);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(taps, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion disables the visual press but retains tap', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(MaterialApp(
      home: MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: Scaffold(body: Center(child: RevIconButton(
          icon: Icons.person_outline,
          label: 'profile',
          onPressed: () => taps++,
        ))),
      ),
    ));
    final button = find.byType(RevIconButton);
    final gesture = await tester.startGesture(tester.getCenter(button));
    await tester.pump();
    final transform = find.descendant(
      of: find.byType(RevPressFeedback),
      matching: find.byType(Transform),
    ).first;
    expect(tester.widget<Transform>(transform).transform.storage[0], 1);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(taps, 1);
    expect(tester.takeException(), isNull);
  });
}
