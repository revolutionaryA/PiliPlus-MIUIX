import 'package:flutter_miuix/miuix.dart' show miuixHapticsEnabled;
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/motion/surface_route.dart';
import 'package:PiliPlus/pages/setting/setting_labels.dart';
import 'package:PiliPlus/common/widgets/rev/rev_dialog.dart';
import 'package:PiliPlus/common/widgets/rev/rev_settings.dart';
import 'package:PiliPlus/common/widgets/miuix/miuix_motion_system.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:PiliPlus/models/common/enum_with_label.dart';
import 'package:PiliPlus/pages/setting/widgets/normal_item.dart';
import 'package:PiliPlus/pages/setting/widgets/popup_item.dart';
import 'package:PiliPlus/pages/setting/widgets/select_dialog.dart';
import 'package:PiliPlus/pages/setting/widgets/switch_item.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:flutter/services.dart'
    show FilteringTextInputFormatter, HapticFeedback;
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart' hide PopupMenuItemSelected;

@immutable
sealed class SettingsModel {
  final String? subtitle;
  final Widget? leading;
  final EdgeInsetsGeometry? contentPadding;
  final TextStyle? titleStyle;

  String? get title;
  Widget get _control;
  String get displayTitle => SettingLabels.name(effectiveTitle);

  String get aliases => switch (effectiveTitle) {
    '导航方式' => '改用侧边栏 默认 底栏',
    '播放页强制深色' => '视频播放页使用深色主题 夜间模式',
    '封面清晰度' => '图片清晰度 图片质量',
    '大图清晰度' => '查看大图画质',
    '深色模式图片降亮' => '深色下图片降亮叠加',
    '动效风格' => '动画 弹性 转场',
    '屏幕刷新率' => '屏幕帧率 hz',
    _ => '',
  };

  String get help {
    final tip = switch (effectiveTitle) {
      '屏幕刷新率' => '自动跟随系统。更高的刷新率能让滚动更流畅，也可能增加耗电。实际刷新率由系统决定。',
      '封面清晰度' => '控制列表中封面的加载质量。提高比例会使用更多流量，已缓存的图片可能不会立即更新。',
      '大图清晰度' => '控制点开图片后的预览画质，不影响视频播放清晰度。',
      '悬浮底栏' => '默认导航下，让底栏悬浮在内容上方。使用侧边栏时无效。',
      '底部导航栏' => '调整底部标签的顺序和显示项目。使用侧边栏时不显示底栏。',
      '启动后默认页面' => '选择每次冷启动应用时首先打开的页面。',
      '横屏适配' => '为平板和折叠屏启用横向布局。建议将默认全屏方向设为不改变当前方向。',
      '硬件加速解码' => '使用设备的视频解码器以减少处理器负担。遇到花屏或黑屏时可以尝试关闭。',
      '开播自动全屏' => '开始播放视频时自动进入全屏，方向由默认全屏方向控制。',
      '后台继续播放' => '切换到其他应用后继续播放声音。系统省电策略可能会暂停播放。',
      '退回桌面开启画中画' => '回到桌面时将视频缩为浮窗。需要系统允许画中画。',
      '合并弹幕' => '将短时间内重复出现的相同弹幕合并显示，减少画面遮挡。',
      '记录搜索历史' => '保存之后输入的搜索词，方便再次搜索。',
      '自动播放' => '打开视频详情时自动开始播放。关闭后需要点播放按钮。',
      '硬解模式' => '选择播放器调用硬件解码器的方式。仅在开启硬件加速解码时生效。',
      '首选解码格式' => '优先请求所选编码。具体可用格式取决于视频源和设备能力。',
      '画质增强（超分辨率）' => '放大低分辨率画面时增强细节。可能增加耗电和发热，播放不流畅时可关闭。',
      'CDN 线路设置' => '选择从哪个节点加载视频。遇到频繁缓冲时可以切换线路。',
      'Wi-Fi 默认画质' => '使用 Wi-Fi 播放时优先选择的清晰度。可选画质受视频源和账号权限影响。',
      '流量默认画质' => '使用移动数据播放时优先选择的清晰度。较低的清晰度可以节省流量。',
      'Wi-Fi 默认音质' => '使用 Wi-Fi 时优先加载的音轨质量。可用音轨取决于视频源和账号权限。',
      '直播默认画质' => '进入直播间时优先选择的画质。各直播间提供的清晰度可能不同。',
      '默认播放倍速' => '新视频开始播放时的速度。1 倍为正常速度。',
      '播完后动作' => '选择视频播放到结尾时的行为，例如停止或继续播放。',
      '默认全屏方向' => '指定进入全屏时的屏幕方向。使用横屏布局时建议保持当前方向。',
      '左右侧滑动调节亮度/音量' => '在播放画面的左侧上下滑动调节亮度，右侧上下滑动调节音量。',
      '底部迷你进度条' => '播放控件收起后，在画面底部保留一条细进度线。',
      '弹幕行高' => '调节弹幕行间距。数值越高，同时能显示的弹幕行数越少。',
      '评论折叠行数' => '超过这个行数的长评论会先收起，点开后可阅读全文。',
      '黑名单管理' => '查看已屏蔽的用户，或将用户移出黑名单。',
      '最大缓存大小' => '限制应用临时缓存占用的空间。达到上限时会清理旧缓存。',
      '我的页显示模块' => '调整「我的」页面展示的内容模块，例如收藏、历史记录和稍后再看。',
      '启用点击弹幕' => '允许点按画面中的弹幕。关闭后，可减少播放时误触弹幕的情况。',
      '显示底栏文字' => '开启后底部标签显示名称，关闭后仅显示图标。',
      '触感反馈' => '在支持的设备上为部分交互提供轻微振动，受系统触感设置影响。',
      _ => effectiveSubtitle,
    };
    final toggle = switch (this) {
      SwitchModel model => model,
      SplitModel model => model.switchModel,
      _ => null,
    };
    final text =
        tip ??
        (toggle == null
            ? '点按可查看并调整「$effectiveTitle」。'
            : '点按切换「$effectiveTitle」。默认${toggle.defaultVal ? '开启' : '关闭'}。');
    return toggle?.needReboot == true ? '$text\n修改后重启应用生效。' : text;
  }

  void showOptions(BuildContext context) {
    if (miuixHapticsEnabled()) {
      HapticFeedback.selectionClick();
    }
    final pinned = QuickPreferences.decode(GStorage.setting.get(QuickPreferences.key))
        .contains(effectiveTitle);
    showRevDialog<void>(
      context: context,
      builder: (dialog) => RevDialogShell(
        title: displayTitle,
        content: SingleChildScrollView(
          child: Text(help, style: const TextStyle(height: 1.55)),
        ),
        actions: [
          TextButton.icon(
            icon: Icon(pinned ? Icons.push_pin : Icons.push_pin_outlined, size: 18),
            label: Text(pinned ? '移出常用' : '加入常用'),
            onPressed: () async {
              final current = QuickPreferences.decode(GStorage.setting.get(QuickPreferences.key));
              final id = effectiveTitle;
              if (current.contains(id) == pinned) {
                await GStorage.setting.put(QuickPreferences.key, QuickPreferences.toggle(current, id));
              }
              if (dialog.mounted) Navigator.pop(dialog);
            },
          ),
          RevDialogPrimaryButton(
            text: '知道了',
            onPressed: () => Navigator.pop(dialog),
          ),
        ],
      ),
    );

  }

  Widget get widget => Builder(
    key: ValueKey(effectiveTitle),
    builder: (context) => GestureDetector(
      behavior: HitTestBehavior.translucent,
      onLongPress: () => showOptions(context),
      child: _control,
    ),
  );

  String get effectiveTitle;
  String? get effectiveSubtitle;

  const SettingsModel({
    this.subtitle,
    this.leading,
    this.contentPadding,
    this.titleStyle,
  });
}

class SegmentedModel extends SettingsModel {
  const SegmentedModel({
    required this.title,
    required this.storageKey,
    required this.labels,
    required super.subtitle,
  });
  @override
  final String title;
  final String storageKey;
  final List<String> labels;
  @override
  String get effectiveTitle => title;
  @override
  String? get effectiveSubtitle => subtitle;
  @override
  Widget get _control => StreamBuilder(
    stream: GStorage.setting.watch(key: storageKey),
    builder: (context, _) {
      final navigation = storageKey == SettingBoxKey.useSideBar;
      final value = navigation
          ? (Pref.useSideBar ? 1 : 0)
          : AppMotion.style.index;
      final control = RevSegmentedControl<int>(
        value: value,
        segments: [
          for (var i = 0; i < labels.length; i++)
            (value: i, label: labels[i], icon: null),
        ],
        onChanged: (index) async {
          if (index == value) return;
          if (!navigation) AppMotion.style = MotionStyle.values[index];
          await GStorage.setting.put(
            storageKey,
            navigation ? index == 1 : index,
          );
          if (navigation) SmartDialog.showToast('重启后切换导航方式');
        },
      );
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final heading = Text(
              displayTitle,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            );
            final width =
                labels.length * MediaQuery.textScalerOf(context).scale(62);
            if (constraints.maxWidth < width + 94) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [heading, const SizedBox(height: 8), control],
              );
            }
            return Row(
              children: [
                Expanded(child: heading),
                SizedBox(width: width, child: control),
              ],
            );
          },
        ),
      );
    },
  );
}

class SplitModel extends SettingsModel {
  const SplitModel({
    super.contentPadding,
    super.titleStyle,
    required this.normalModel,
    required this.switchModel,
  });

  @override
  String? get effectiveSubtitle => normalModel.effectiveSubtitle;

  @override
  String get effectiveTitle => normalModel.effectiveTitle;

  @override
  String? get title => normalModel.title;

  final NormalModel normalModel;

  final SwitchModel switchModel;

  @override
  Widget get _control => SetSwitchItem(
    title: displayTitle,
    subtitle: effectiveSubtitle,
    setKey: switchModel.setKey,
    defaultVal: switchModel.defaultVal,
    onChanged: switchModel.onChanged,
    needReboot: switchModel.needReboot,
    leading: normalModel.leading,
    onTap: switchModel.onTap,
    contentPadding: contentPadding,
    titleStyle: titleStyle,
    isSplit: true,
  );
}

class PopupModel<T extends EnumWithLabel> extends SettingsModel {
  const PopupModel({
    required this.title,
    super.leading,
    super.contentPadding,
    super.titleStyle,
    required this.value,
    required this.items,
    required this.onSelected,
  });

  @override
  String? get effectiveSubtitle => null;

  @override
  String get effectiveTitle => title;

  @override
  final String title;

  final ValueGetter<T> value;
  final Iterable<T> items;
  final PopupMenuItemSelected<T> onSelected;

  @override
  Widget get _control {
    final options = items.toList(growable: false);
    if (options.length == 2 &&
        options.every((item) => item.label.length <= 4)) {
      return StatefulBuilder(
        builder: (context, update) {
          final selected = value();
          if (!options.contains(selected)) return _popup;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
            child: Wrap(
              spacing: 12,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  displayTitle,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(
                  width: MediaQuery.textScalerOf(context).scale(146),
                  child: RevSegmentedControl<T>(
                    value: selected,
                    segments: [
                      for (final item in options)
                        (value: item, label: item.label, icon: null),
                    ],
                    onChanged: (choice) => onSelected(choice, () {
                      if (context.mounted) update(() {});
                    }),
                  ),
                ),
              ],
            ),
          );
        },
      );
    }
    return _popup;
  }

  Widget get _popup => PopupListTile<T>(
    safeArea: false,
    leading: leading,
    title: Text(displayTitle),
    value: () {
      final v = value();
      return (v, v.label);
    },
    itemBuilder: (_) => enumItemBuilder(items),
    onSelected: onSelected,
  );
}

class NormalModel extends SettingsModel {
  @override
  final String? title;
  final ValueGetter<String>? getTitle;
  final ValueGetter<String>? getSubtitle;
  final Widget Function(ThemeData theme)? getTrailing;
  final void Function(BuildContext context, VoidCallback setState)? onTap;

  const NormalModel({
    super.subtitle,
    super.leading,
    super.contentPadding,
    super.titleStyle,
    this.title,
    this.getTitle,
    this.getSubtitle,
    this.getTrailing,
    this.onTap,
  }) : assert(title != null || getTitle != null);

  const NormalModel.split({
    super.subtitle,
    super.leading,
    super.contentPadding,
    super.titleStyle,
    this.title,
    this.getTitle,
    this.getSubtitle,
    this.getTrailing,
  }) : onTap = null,
       assert(title != null || getTitle != null);

  @override
  String get effectiveTitle => title ?? getTitle!();
  @override
  String? get effectiveSubtitle => subtitle ?? getSubtitle?.call();

  @override
  Widget get _control => NormalItem(
    title: title == null ? null : displayTitle,
    getTitle: getTitle,
    subtitle: subtitle,
    getSubtitle: getSubtitle,
    leading: leading,
    getTrailing: getTrailing,
    onTap: onTap,
    contentPadding: contentPadding,
    titleStyle: titleStyle,
  );
}

class SwitchModel extends SettingsModel {
  @override
  final String? title;
  final String setKey;
  final bool defaultVal;
  final ValueChanged<bool>? onChanged;
  final bool needReboot;
  final void Function(BuildContext context)? onTap;

  const SwitchModel({
    super.subtitle,
    super.leading,
    super.contentPadding,
    super.titleStyle,
    required String this.title,
    required this.setKey,
    this.defaultVal = false,
    this.onChanged,
    this.needReboot = false,
    this.onTap,
  });

  const SwitchModel.split({
    required this.setKey,
    this.defaultVal = false,
    this.needReboot = false,
    this.onChanged,
    this.onTap,
  }) : title = null;

  @override
  String get effectiveTitle => title!;
  @override
  String? get effectiveSubtitle => subtitle;

  @override
  Widget get _control => SetSwitchItem(
    title: displayTitle,
    subtitle: subtitle,
    setKey: setKey,
    defaultVal: defaultVal,
    onChanged: onChanged,
    needReboot: needReboot,
    leading: leading,
    onTap: onTap,
    contentPadding: contentPadding,
    titleStyle: titleStyle,
  );
}

SettingsModel getBanWordModel({
  required String title,
  required String key,
  required ValueChanged<RegExp> onChanged,
  String? banScope,
}) {
  String banWord = GStorage.setting.get(key, defaultValue: '');
  return NormalModel(
    leading: const Icon(Icons.filter_alt_outlined),
    title: title,
    getSubtitle: () {
      final subtitle = banWord.isEmpty ? "点击添加" : banWord;
      if (banScope != null) {
        return '作用域: $banScope\n$subtitle';
      }
      return subtitle;
    },
    onTap: (context, setState) {
      String editValue = banWord;
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          constraints: Style.dialogFixedConstraints,
          title: Text(title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('使用|隔开，如：尝试|测试'),
              TextFormField(
                autofocus: true,
                initialValue: editValue,
                textInputAction: TextInputAction.newline,
                minLines: 1,
                maxLines: 4,
                onChanged: (value) => editValue = value,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: Get.back,
              child: Text(
                '取消',
                style: TextStyle(color: ColorScheme.of(context).outline),
              ),
            ),
            TextButton(
              child: const Text('保存'),
              onPressed: () {
                Get.back();
                banWord = editValue;
                setState();
                onChanged(RegExp(banWord, caseSensitive: false));
                SmartDialog.showToast('已保存');
                GStorage.setting.put(key, banWord);
              },
            ),
          ],
        ),
      );
    },
  );
}

SettingsModel getVideoFilterSelectModel({
  required String title,
  String? subtitle,
  String? suffix,
  required String key,
  required List<int> values,
  int defaultValue = 0,
  bool isFilter = true,
  String? filterScope,
  ValueChanged<int>? onChanged,
}) {
  assert(!isFilter || onChanged != null);
  int value = GStorage.setting.get(key, defaultValue: defaultValue);
  return NormalModel(
    title: '$title${isFilter ? '过滤' : ''}',
    leading: const Icon(Icons.timelapse_outlined),
    subtitle: subtitle,
    getSubtitle: subtitle == null
        ? () {
            if (isFilter) {
              final subtitle = '过滤掉$title小于「$value${suffix ?? ""}」的视频';
              if (filterScope != null) {
                return '作用域: $filterScope\n$subtitle';
              }
              return subtitle;
            }
            return '当前$title:「$value${suffix ?? ""}」';
          }
        : null,
    onTap: (context, setState) async {
      var result = await showDialog<int>(
        context: context,
        builder: (context) => SelectDialog<int>(
          title: '选择$title${isFilter ? '（0即不过滤）' : ''}',
          value: value,
          values:
              (values
                    ..addIf(!values.contains(value), value)
                    ..sort())
                  .map((e) => (e, suffix == null ? e.toString() : '$e $suffix'))
                  .toList()
                ..add((-1, '自定义')),
        ),
      );
      if (result != null) {
        if (result == -1 && context.mounted) {
          String valueStr = '';
          await showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: Text('自定义$title'),
              content: TextField(
                autofocus: true,
                onChanged: (value) => valueStr = value,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(suffixText: suffix),
              ),
              actions: [
                TextButton(
                  onPressed: Get.back,
                  child: Text(
                    '取消',
                    style: TextStyle(color: ColorScheme.of(context).outline),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    try {
                      result = int.parse(valueStr);
                      Get.back();
                    } catch (e) {
                      SmartDialog.showToast(e.toString());
                    }
                  },
                  child: const Text('确定'),
                ),
              ],
            ),
          );
        }
        if (result != -1) {
          value = result!;
          setState();
          onChanged?.call(value);
          GStorage.setting.put(key, value);
        }
      }
    },
  );
}
