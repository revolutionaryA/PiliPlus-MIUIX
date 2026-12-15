import 'dart:async';

import 'package:PiliPlus/common/motion/cover_handoff.dart';
import 'package:PiliPlus/common/motion/cover_transition.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('renderer failure exposes controls and a retry waits for its own frame', (tester) async {
    final failed = Completer<void>();
    final retry = Completer<void>();
    final next = Completer<void>();
    Widget build(Completer<void> frame) => MaterialApp(home: RevCoverHandoff(
      image: const SizedBox.expand(), autoplay: true, firstFrame: frame.future,
    ));
    final poster = find.byKey(const ValueKey('rev-cover-handoff-opacity'));
    await tester.pumpWidget(build(failed));
    failed.completeError(StateError('decode'));
    await tester.pump();
    await tester.pump();
    expect(tester.widget<AnimatedOpacity>(poster).duration, Duration.zero);
    expect(tester.widget<AnimatedOpacity>(poster).opacity, 0);
    await tester.pumpWidget(build(retry));
    await tester.pumpWidget(build(next));
    retry.complete();
    await tester.pump();
    expect(tester.widget<AnimatedOpacity>(poster).opacity, 1);
    next.complete();
    await tester.pumpAndSettle();
    expect(tester.widget<AnimatedOpacity>(poster).opacity, 0);
    expect(tester.widget<AnimatedOpacity>(poster).duration,
        const Duration(milliseconds: 100));
  });

  test('cover retracts monotonically without stranding a bottom strip', () {
    const size = Size(390, 844);
    Rect clip(double t) => RevCoverRevealClipper(t, topInset: 40, ratio: 2.75)
        .getClip(size);
    var previous = clip(0);
    for (var i = 1; i <= 100; i++) {
      final next = clip(i / 100);
      expect(next.top, lessThanOrEqualTo(previous.top));
      expect(next.bottom, greaterThanOrEqualTo(previous.bottom));
      previous = next;
    }
    expect(clip(.5).bottom, lessThan(size.height / 2));
    expect(clip(1), Offset.zero & size);
  });

  testWidgets('opaque reveal has no full-page opacity or blank intermediate stage', (tester) async {
    final controller = AnimationController(vsync: const TestVSync());
    addTearDown(controller.dispose);
    final marker = GlobalKey();
    await tester.pumpWidget(MaterialApp(home: Scaffold(
      body: RevCoverRouteTransition(
        animation: controller,
        surface: Colors.white,
        child: SizedBox.expand(key: marker),
      ),
    )));
    final reveal = find.byKey(const ValueKey('rev-cover-opaque-reveal'));
    final original = marker.currentContext;
    for (final progress in [0.0, .1, .2, .38, .42, .6, 1.0, .8, .42, .2, 0.0, .3, 1.0]) {
      controller.value = progress;
      await tester.pump();
      final clip = tester.widget<ClipRect>(reveal);
      final size = tester.getSize(reveal);
      final rect = clip.clipper!.getClip(size);
      if (progress == 0) expect(rect.isEmpty, isTrue);
      if (progress == 1) expect(rect, Offset.zero & size);
      if (progress > 0 && progress < 1) {
        expect(rect.height, greaterThan(0));
        expect(rect.bottom, lessThan(size.height));
      }
      expect(rect.width, size.width);
      expect(clip.clipBehavior, Clip.hardEdge);
      expect(find.descendant(of: reveal, matching: find.byType(Opacity)), findsNothing);
      expect(marker.currentContext, same(original));
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('early first frame waits until the Hero entry completes', (tester) async {
    final route = AnimationController(vsync: const TestVSync());
    addTearDown(route.dispose);
    final frame = Completer<void>();
    await tester.pumpWidget(MaterialApp(home: Scaffold(
      body: RevCoverHandoff(
        image: const Text('poster'),
        autoplay: true,
        firstFrame: frame.future,
        routeAnimation: route,
      ),
    )));
    final opacity = find.byKey(const ValueKey('rev-cover-handoff-opacity'));
    route.value = .4;
    frame.complete();
    await tester.pump();
    expect(tester.widget<AnimatedOpacity>(opacity).opacity, 1);
    route.value = .7;
    await tester.pump();
    expect(tester.widget<AnimatedOpacity>(opacity).opacity, 1);
    route.value = 1;
    await tester.pump();
    await tester.pumpAndSettle();
    expect(tester.widget<AnimatedOpacity>(opacity).opacity, 0);
    // Returning after successful playback must not resurrect the poster
    // outside Navigator's own Hero shuttle.
    route.value = .5;
    await tester.pump();
    expect(tester.widget<AnimatedOpacity>(opacity).opacity, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('temporary placeholder removal retains frame readiness', (tester) async {
    final frame = Completer<void>();
    var placeholder = true;
    late StateSetter update;
    await tester.pumpWidget(MaterialApp(home: Scaffold(
      body: StatefulBuilder(builder: (context, setState) {
        update = setState;
        return RevCoverHandoff(
          image: const Text('poster'),
          autoplay: true,
          firstFrame: frame.future,
          wrap: (child) => placeholder ? const SizedBox.expand() : Center(child: child),
        );
      }),
    )));
    final poster = find.text('poster');
    final mountedPoster = tester.element(poster);
    update(() => placeholder = false);
    await tester.pump();
    expect(tester.element(poster), same(mountedPoster));
    update(() => placeholder = true);
    await tester.pump();
    expect(tester.element(poster), same(mountedPoster));
    frame.complete();
    await tester.pumpAndSettle();
    final opacity = find.byKey(const ValueKey('rev-cover-handoff-opacity'));
    expect(tester.widget<AnimatedOpacity>(opacity).opacity, 0);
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
