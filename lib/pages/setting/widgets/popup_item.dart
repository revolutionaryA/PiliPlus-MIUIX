import 'package:PiliPlus/common/widgets/miuix/miuix_widgets.dart';
import 'package:PiliPlus/models/common/enum_with_label.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:flutter_miuix/miuix.dart';
import 'package:material_ui/material_ui.dart' hide ListTile;

typedef PopupMenuItemSelected<T> = void Function(
  T value,
  VoidCallback setState,
);

List<PopupMenuEntry<T>> enumItemBuilder<T extends EnumWithLabel>(
  Iterable<T> items,
) => items.map((e) => PopupMenuItem(value: e, child: Text(e.label))).toList();

enum DescPosType { subtitle, title, trailing }

class PopupListTile<T> extends StatefulWidget {
  const PopupListTile({
    super.key,
    this.dense,
    this.safeArea = true,
    this.enabled = true,
    this.leading,
    required this.title,
    this.descPosType = .subtitle,
    required this.value,
    required this.itemBuilder,
    required this.onSelected,
    this.titleStyle,
    this.descStyle,
  });

  final bool? dense;
  final bool safeArea;
  final bool enabled;
  final Widget? leading;
  final Widget title;

  final DescPosType descPosType;
  final ValueGetter<(T, String)> value;
  final PopupMenuItemBuilder<T> itemBuilder;
  final PopupMenuItemSelected<T> onSelected;
  final TextStyle? titleStyle;
  final TextStyle? descStyle;

  @override
  State<PopupListTile<T>> createState() => _PopupListTileState<T>();
}

class _PopupListTileState<T> extends State<PopupListTile<T>> {
  void _showButtonMenu(TapUpDetails details, T value) {
    final RenderBox overlay =
        Overlay.of(context).context.findRenderObject()! as RenderBox;
    final RenderBox box = context.findRenderObject()! as RenderBox;
    final Offset topRight = box.localToGlobal(
      Offset(box.size.width - 16, box.size.height),
      ancestor: overlay,
    );
    final RelativeRect position = PlatformUtils.isDesktop
        ? RelativeRect.fromLTRB(
            details.globalPosition.dx + 1,
            details.globalPosition.dy + 5,
            details.globalPosition.dx + 1,
            0,
          )
        : RelativeRect.fromRect(
            Rect.fromLTWH(topRight.dx - 160, topRight.dy - 8, 160, 0),
            Offset.zero & overlay.size,
          );
    showMenu<T>(
      context: context,
      position: position,
      items: widget.itemBuilder(context),
      initialValue: value,
      requestFocus: false,
    ).then<void>((newValue) {
      if (!mounted) return;
      if (newValue == null || newValue == value) return;
      widget.onSelected(newValue, _refresh);
    });
  }

  void _refresh() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final miuix = MiuixTheme.of(context).colors;
    final textStyles = MiuixTheme.of(context).textStyles;
    final hideIcon = MinimalistSettingScope.shouldHideLeadingIcons(context);
    final (value, descStr) = widget.value();
    final startAction = (hideIcon || widget.leading == null)
        ? null
        : IconTheme.merge(
            data: IconThemeData(
              size: 20,
              color: widget.enabled
                  ? miuix.onSurfaceVariantActions
                  : miuix.disabledOnSurface,
            ),
            child: widget.leading!,
          );

    final actionColor = widget.enabled
        ? miuix.onSurfaceVariantActions
        : miuix.disabledOnSecondaryVariant;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapUp: widget.enabled
          ? (details) => _showButtonMenu(details, value)
          : null,
      child: MiuixBasicComponent(
        enabled: widget.enabled,
        startAction: startAction,
        insideMargin: EdgeInsets.symmetric(
          horizontal: 15,
          vertical: widget.dense == true ? 9 : 10,
        ),
        content: [
          DefaultTextStyle.merge(
            style:
                widget.titleStyle ??
                TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: widget.enabled
                      ? miuix.onBackground
                      : miuix.disabledOnSecondaryVariant,
                ),
            child: widget.title,
          ),
        ],
        endActions: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 130),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Text(
                descStr,
                key: ValueKey(descStr),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: (widget.descStyle ?? textStyles.body2).copyWith(
                  color: widget.enabled
                      ? miuix.onSurfaceVariantSummary
                      : miuix.disabledOnSecondaryVariant,
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          MiuixDropdownArrowEndAction(actionColor: actionColor),
        ],
      ),
    );
  }
}
