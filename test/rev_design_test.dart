import 'package:PiliPlus/common/constants.dart';
import 'package:PiliPlus/common/widgets/rev/rev_tokens.dart';
import 'package:PiliPlus/common/widgets/rev/rev_widgets.dart';
import 'package:PiliPlus/http/api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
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
