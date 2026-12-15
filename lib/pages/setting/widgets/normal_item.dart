import 'package:PiliPlus/common/widgets/rev/rev_settings.dart';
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
  static String? _compactValue(String? raw) {
    if (raw == null) return null;
    var text = raw.split('\n').first.split('·').first.trim();
    text = text.replaceFirst(
      RegExp(r'^当前(?:最大缓存大小|缩放比例|优先展示|缓存路径)?[:：]?\s*'),
      '',
    );
    text = text.replaceAll('「', '').replaceAll('」', '').trim();
    if (text.isEmpty || text.length > 22) return null;
    return text;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final miuix = MiuixTheme.of(context).colors;
    final hideIcon = MinimalistSettingScope.shouldHideLeadingIcons(context);
    final compactIos = MinimalistSettingScope.isCompactIos(context);
    final titleText = widget.title ?? widget.getTitle!();
    final dynamicRaw = widget.getSubtitle?.call();
    final trailing = widget.getTrailing?.call(theme);
    final startAction = (hideIcon || widget.leading == null)
        ? null
        : IconTheme.merge(
            data: IconThemeData(size: 20, color: miuix.onSurfaceVariantActions),
            child: widget.leading!,
          );
    final insideMargin =
        widget.contentPadding ??
        EdgeInsets.symmetric(horizontal: 15, vertical: compactIos ? 10 : 12);
    final onClick = widget.onTap == null
        ? null
        : () => widget.onTap!(context, refresh);

    // In compact iOS mode, move short dynamic values right-aligned beside the
    // disclosure chevron and drop verbose static explanatory subtitles.
    final String? summaryText;
    final String? inlineValue;
    if (compactIos) {
      inlineValue = _compactValue(dynamicRaw);
      summaryText = onClick == null ? widget.subtitle : null;
    } else {
      inlineValue = null;
      summaryText = widget.subtitle ?? dynamicRaw;
    }

    if (onClick != null) {
      return RevSettingsRow(
        disclosure: true,
        titleStyle: widget.titleStyle,
        title: titleText,
        summary: summaryText,
        startAction: startAction,
        endActions: trailing != null
            ? [trailing]
            : inlineValue != null
            ? [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 145),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Text(
                      inlineValue,
                      key: ValueKey(inlineValue),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        fontSize: 13.5,
                        color: miuix.onSurfaceVariantSummary,
                      ),
                    ),
                  ),
                ),
              ]
            : null,
        insideMargin: insideMargin,
        onClick: onClick,
      );
    }

    return RevSettingsRow(
      titleStyle: widget.titleStyle,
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
