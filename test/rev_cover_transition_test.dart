import 'dart:async';

import 'package:PiliPlus/common/motion/cover_handoff.dart';
import 'package:PiliPlus/common/motion/cover_transition.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('cover surface occludes old page before details appear in either direction', (tester) async {
    final controller = AnimationController(vsync: const TestVSync());
    addTearDown(controller.dispose);
    await tester.pumpWidget(MaterialApp(home: Scaffold(
      body: RevCoverRouteTransition(
        animation: controller,
        surface: Colors.black,
        child: const Text('detail'),
      ),
    )));
    final backdrop = find.byKey(const ValueKey('rev-cover-backdrop'));
    final detail = find.byKey(const ValueKey('rev-cover-detail-opacity'));
    for (final progress in [0.0, .2, .38, .42, .6, 1.0, .8, .42, .2, 0.0]) {
      controller.value = progress;
      await tester.pump();
      final alpha = tester.widget<ColoredBox>(backdrop).color.a;
      final opacity = tester.widget<Opacity>(detail).opacity;
      if (opacity > 0) expect(alpha, 1);
      if (alpha < 1) expect(opacity, 0);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('manual cover stays visible and autoplay waits for actual first frame', (tester) async {
    final frame = Completer<void>();
    var autoplay = false;
    late StateSetter update;
    await tester.pumpWidget(MaterialApp(home: Scaffold(
      body: StatefulBuilder(builder: (context, setState) {
        update = setState;
        return RevCoverHandoff(
          image: const Text('one cover'),
          autoplay: autoplay,
          firstFrame: autoplay ? frame.future : null,
        );
      }),
    )));
    final opacity = find.byKey(const ValueKey('rev-cover-handoff-opacity'));
    expect(tester.widget<AnimatedOpacity>(opacity).opacity, 1);
    update(() => autoplay = true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.widget<AnimatedOpacity>(opacity).opacity, 1);
    expect(find.text('one cover'), findsOneWidget);
    frame.complete();
    await tester.pump();
    await tester.pumpAndSettle();
    expect(tester.widget<AnimatedOpacity>(opacity).opacity, 0);
    update(() => autoplay = false);
    await tester.pump();
    expect(tester.widget<AnimatedOpacity>(opacity).opacity, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('stalled or failed first frame releases cover and reduced motion skips fade', (tester) async {
    final frame = Completer<void>();
    await tester.pumpWidget(MaterialApp(home: MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: Scaffold(body: RevCoverHandoff(
        image: const Text('cover'),
        autoplay: true,
        firstFrame: frame.future,
        timeout: const Duration(milliseconds: 100),
      )),
    )));
    final opacity = find.byKey(const ValueKey('rev-cover-handoff-opacity'));
    expect(tester.widget<AnimatedOpacity>(opacity).opacity, 1);
    await tester.pump(const Duration(milliseconds: 101));
    expect(tester.widget<AnimatedOpacity>(opacity).opacity, 0);
    expect(tester.widget<AnimatedOpacity>(opacity).duration, Duration.zero);
    frame.completeError(StateError('renderer failed'));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
