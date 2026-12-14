import 'package:PiliPlus/common/widgets/miuix/miuix_widgets.dart';
import 'package:flutter_miuix/miuix.dart';
import 'package:material_ui/material_ui.dart' hide ListTile;

class NormalItem extends StatefulWidget {
  final String? title;
  final ValueGetter<String>? getTitle;
  final String? subtitle;
  final ValueGetter<String>? getSubtitle;
  final Widget? leading;
  final Widget Function(ThemeData theme)? getTrailing;
  final void Function(BuildContext context, VoidCallback setState)? onTap;
  final EdgeInsetsGeometry? contentPadding;
  final TextStyle? titleStyle;

  const NormalItem({
    this.title,
    this.getTitle,
    this.subtitle,
    this.getSubtitle,
    this.leading,
    this.getTrailing,
    this.onTap,
    this.contentPadding,
    this.titleStyle,
    super.key,
  }) : assert(title != null || getTitle != null);

  @override
  State<NormalItem> createState() => _NormalItemState();
}

class _NormalItemState extends State<NormalItem> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final miuix = MiuixTheme.of(context).colors;
    final hideIcon = MinimalistSettingScope.shouldHideLeadingIcons(context);
    final titleText = widget.title ?? widget.getTitle!();
    final summaryText = widget.subtitle ?? widget.getSubtitle?.call();
    final trailing = widget.getTrailing?.call(theme);
    final startAction = (hideIcon || widget.leading == null)
        ? null
        : IconTheme.merge(
            data: IconThemeData(size: 20, color: miuix.onSurfaceVariantActions),
            child: widget.leading!,
          );
    final insideMargin =
        widget.contentPadding ??
        const EdgeInsets.symmetric(horizontal: 16, vertical: 13);
    final onClick = widget.onTap == null
        ? null
        : () => widget.onTap!(context, refresh);

    if (onClick != null && trailing == null) {
      return MiuixArrowPreference(
        title: titleText,
        summary: summaryText,
        startAction: startAction,
        insideMargin: insideMargin,
        onClick: onClick,
      );
    }

    return MiuixBasicComponent(
      title: titleText,
      summary: summaryText,
      startAction: startAction,
      endActions: trailing != null ? [trailing] : null,
      insideMargin: insideMargin,
      onClick: onClick,
    );
  }

  void refresh() {
    if (mounted) {
      setState(() {});
    }
  }
}
