import 'package:PiliPlus/common/motion/surface_route.dart';
import 'package:PiliPlus/common/motion/motion_tokens.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('surface tokens use restrained spring damping', () {
    expect(RevMotionTokens.sheet.dampingRatio, .92);
    expect(RevMotionTokens.dialog.dampingRatio, .98);
  });

  testWidgets('dialog returns typed value and keeps route content mounted', (tester) async {
    int? result;
    final key = GlobalKey();
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Builder(
      builder: (context) => TextButton(
        onPressed: () async {
          result = await showRevDialog<int>(
            context: context,
            builder: (context) => Dialog(child: TextButton(
              key: key, onPressed: () => Navigator.pop(context, 7),
              child: const Text('confirm'),
            )),
          );
        },
        child: const Text('open'),
      ),
    ))));
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    final original = key.currentContext;
    expect(original, isNotNull);
    await tester.pumpAndSettle();
    expect(key.currentContext, same(original));
    await tester.tap(find.text('confirm'));
    await tester.pumpAndSettle();
    expect(result, 7);
    expect(find.text('confirm'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sheet handle follows drag, restores short drag, dismisses long drag', (tester) async {
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Builder(
      builder: (context) => TextButton(
        onPressed: () => Navigator.of(context).push<void>(RevSurfaceRoute<void>(
          kind: RevSurfaceKind.actionSheet, reduceMotion: false,
          pageBuilder: (_, _, _) => const Material(
            child: SizedBox(width: 300, height: 260, child: Text('menu')),
          ),
        )),
        child: const Text('open'),
      ),
    ))));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    final handle = find.byKey(const ValueKey('rev-sheet-drag-handle'));
    final start = tester.getCenter(handle);
    final drag = await tester.startGesture(start);
    await drag.moveBy(const Offset(0, 22));
    await tester.pump();
    await drag.moveBy(const Offset(0, 20));
    await tester.pump();
    expect(tester.getCenter(handle).dy, greaterThan(start.dy));
    await drag.cancel();
    await tester.pumpAndSettle();
    expect(tester.getCenter(handle).dy, closeTo(start.dy, .1));
    await tester.drag(handle, const Offset(0, 200));
    await tester.pumpAndSettle();
    expect(find.text('menu'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion still returns dialog value', (tester) async {
    bool? result;
    await tester.pumpWidget(MaterialApp(home: MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: Scaffold(body: Builder(builder: (context) => TextButton(
        onPressed: () async {
          result = await showRevDialog<bool>(
            context: context,
            builder: (context) => Dialog(child: TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('confirm'),
            )),
          );
        },
        child: const Text('open'),
      ))),
    )));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byType(RevSurfaceTransition), findsNothing);
    await tester.tap(find.text('confirm'));
    await tester.pumpAndSettle();
    expect(result, true);
  });
}
