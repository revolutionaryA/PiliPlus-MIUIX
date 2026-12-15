import 'package:PiliPlus/common/widgets/rev/rev_settings.dart';
import 'package:PiliPlus/pages/setting/setting_labels.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('pinned order survives duplicate entries and display label changes', () {
    final ids = QuickPreferences.decode(['触感反馈', '流量默认画质', '触感反馈', 1]);
    expect(ids, ['触感反馈', '流量默认画质']);
    expect(SettingLabels.name(ids.last), '移动网络画质');
    expect(QuickPreferences.toggle(ids, '触感反馈'), ['流量默认画质']);
    expect(QuickPreferences.toggle(ids, '自动播放').first, '触感反馈');
    expect(QuickPreferences.decode(null), isEmpty);
    expect(ids.length, 2);
  });

  test('search handles alternate spellings and familiar names', () {
    expect(SettingLabels.normalize('Wi-Fi 默认画质'), 'wifi默认画质');
    expect(SettingLabels.keywords('触感反馈'), contains('震动'));
    expect(SettingLabels.keywords('退回桌面开启画中画'), contains('小窗'));
  });

  for (final rtl in [false, true]) {
    testWidgets('segmented swipe commits once, vertical scrolling stays separate rtl=$rtl', (tester) async {
      final changes = <int>[];
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: Directionality(
        textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
        child: Center(child: SizedBox(width: 300, child: RevSegmentedControl<int>(
          value: 0,
          segments: const [
            (value: 0, label: '一', icon: null),
            (value: 1, label: '二', icon: null),
            (value: 2, label: '三', icon: null),
          ],
          onChanged: changes.add,
        ))),
      ))));
      await tester.drag(find.text('一'), const Offset(0, 80));
      expect(changes, isEmpty);
      await tester.drag(find.text('一'), Offset(rtl ? -200 : 200, 0));
      await tester.pumpAndSettle();
      expect(changes, [2]);
      await tester.tap(find.text('二'));
      expect(changes, [2, 1]);
    });
  }
}
