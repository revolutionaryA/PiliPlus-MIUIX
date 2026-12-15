import 'package:PiliPlus/common/widgets/miuix/miuix_widgets.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:flutter_displaymode/flutter_displaymode.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:material_ui/material_ui.dart';

/// Persist the requested rate independently of vendor mode IDs.
abstract final class RefreshRates {
  static const _key = SettingBoxKey.displayMode;
  static bool _busy = false;

  static int decode(dynamic saved) {
    if (saved is int) return saved < 0 ? 0 : saved;
    if (saved is String) {
      final match = RegExp(r'@\s*([\d.]+)Hz').firstMatch(saved);
      return double.tryParse(match?[1] ?? '')?.round() ?? 0;
    }
    return 0;
  }

  static Map<int, DisplayMode> choices(
    List<DisplayMode> modes,
    DisplayMode active,
  ) {
    final result = {0: DisplayMode.auto};
    for (final mode in modes) {
      final rate = mode.refreshRate.round();
      if (rate <= 0) continue;
      if (!result.containsKey(rate) ||
          (mode.width == active.width && mode.height == active.height)) {
        result[rate] = mode;
      }
    }
    return result;
  }

  static String label(int rate) => rate == 0 ? '自动' : '$rate Hz';
  static String get current => label(decode(GStorage.setting.get(_key)));

  static Future<Map<int, DisplayMode>> _read() async => choices(
    await FlutterDisplayMode.supported,
    await FlutterDisplayMode.active,
  );

  static Future<void> restore() async {
    final saved = GStorage.setting.get(_key);
    if (saved == null) return;
    try {
      final modes = await _read();
      final previous = modes.values
          .where((m) => m.toString() == saved)
          .firstOrNull;
      final rate = previous?.refreshRate.round() ?? decode(saved);
      final mode = modes[rate] ?? DisplayMode.auto;
      await FlutterDisplayMode.setPreferredMode(mode);
      if (saved != mode.refreshRate.round()) {
        await GStorage.setting.put(_key, mode.refreshRate.round());
      }
    } catch (error) {
      debugPrint('Could not restore display mode: $error');
    }
  }

  static Future<void> show(BuildContext context, VoidCallback refresh) async {
    if (_busy) return;
    _busy = true;
    try {
      final modes = await _read();
      final previous = await FlutterDisplayMode.preferred;
      if (!context.mounted) return;
      int? picked;
      await showMiuixActionSheet(
        context: context,
        title: '屏幕刷新率',
        actions: [
          for (final rate in modes.keys.toList()..sort())
            MiuixActionSheetItem(
              title: label(rate),
              selected: rate == previous.refreshRate.round(),
              onTap: () => picked = rate,
            ),
        ],
      );
      if (picked == null) return;
      try {
        await FlutterDisplayMode.setPreferredMode(modes[picked]!);
        await GStorage.setting.put(_key, picked);
        if (context.mounted) refresh();
      } catch (_) {
        await FlutterDisplayMode.setPreferredMode(previous);
        rethrow;
      }
    } catch (_) {
      SmartDialog.showToast('无法设置刷新率，请检查系统显示设置');
    } finally {
      _busy = false;
    }
  }
}
