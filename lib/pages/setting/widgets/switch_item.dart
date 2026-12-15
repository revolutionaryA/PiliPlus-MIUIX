import 'package:PiliPlus/common/widgets/rev/rev_settings.dart';
import 'package:PiliPlus/common/widgets/dialog/dialog.dart';
import 'package:PiliPlus/common/widgets/miuix/miuix_widgets.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:flutter_miuix/miuix.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:material_ui/material_ui.dart' hide ListTile;

class SetSwitchItem extends StatefulWidget {
  final String title;
  final String? subtitle;
  final String setKey;
  final bool defaultVal;
  final ValueChanged<bool>? onChanged;
  final bool needReboot;
  final Widget? leading;
  final void Function(BuildContext context)? onTap;
  final EdgeInsetsGeometry? contentPadding;
  final TextStyle? titleStyle;
  final bool isSplit;

  const SetSwitchItem({
    super.key,
    required this.title,
    this.subtitle,
    required this.setKey,
    this.defaultVal = false,
    this.onChanged,
    this.needReboot = false,
    this.leading,
    this.onTap,
    this.contentPadding,
    this.titleStyle,
    this.isSplit = false,
  });

  @override
  State<SetSwitchItem> createState() => _SetSwitchItemState();
}

class _SetSwitchItemState extends State<SetSwitchItem> {
  late bool val;

  void _setVal() {
    val = GStorage.setting.get(widget.setKey, defaultValue: widget.defaultVal);
  }

  @override
  void didUpdateWidget(SetSwitchItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    _setVal();
  }

  @override
  void initState() {
    super.initState();
    _setVal();
  }

  Future<void> switchChange([bool? value]) async {
    val = value ?? !val;

    if (val && widget.setKey == SettingBoxKey.badCertificateCallback) {
      val = await showConfirmDialog(
        context: context,
        title: const Text('确定禁用 SSL 证书验证？'),
        content: const Text('禁用容易受到中间人攻击'),
      );
      if (!val) return;
    }

    await GStorage.setting.put(widget.setKey, val);

    widget.onChanged?.call(val);
    if (widget.needReboot) SmartDialog.showToast('重启生效');
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final miuix = MiuixTheme.of(context).colors;
    final hideIcon = MinimalistSettingScope.shouldHideLeadingIcons(context);
    final compactIos = MinimalistSettingScope.isCompactIos(context);
    final enabled = widget.onTap == null ? true : val;
    final startAction = (hideIcon || widget.leading == null)
        ? null
        : IconTheme.merge(
            data: IconThemeData(
              size: 20,
              color: enabled
                  ? miuix.onSurfaceVariantActions
                  : miuix.disabledOnSurface,
            ),
            child: widget.leading!,
          );
    final insideMargin =
        widget.contentPadding ??
        EdgeInsets.symmetric(horizontal: 15, vertical: compactIos ? 9 : 12);
    final sensitive = widget.setKey == SettingBoxKey.enableDocProvider;
    final resolvedSummary = compactIos && !sensitive ? null : widget.subtitle;

    final switchBtn = Switch(
      value: val,
      onChanged: switchChange,
    );

    if (widget.isSplit) {
      return Row(
        children: [
          Expanded(
            child: RevSettingsRow(
              disclosure: widget.onTap != null,
              titleStyle: widget.titleStyle,
              title: widget.title,
              summary: resolvedSummary,
              startAction: startAction,
              enabled: enabled,
              insideMargin: insideMargin,
              onClick: widget.onTap == null
                  ? switchChange
                  : () => widget.onTap!(context),
            ),
          ),
          SizedBox(
            height: 22,
            child: MiuixVerticalDivider(
              thickness: 0.75,
              color: miuix.dividerLine,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 12, right: 15),
            child: switchBtn,
          ),
        ],
      );
    }

    return RevSettingsRow(
              titleStyle: widget.titleStyle,
      disclosure: widget.onTap != null,
      title: widget.title,
      summary: resolvedSummary,
      startAction: startAction,
      enabled: enabled,
      insideMargin: insideMargin,
      onClick: widget.onTap == null
          ? switchChange
          : () => widget.onTap!(context),
      endActions: [switchBtn],
    );
  }
}
