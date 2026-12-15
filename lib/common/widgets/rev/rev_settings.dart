import 'package:PiliPlus/common/widgets/rev/rev_tokens.dart';
import 'package:PiliPlus/common/widgets/rev/rev_widgets.dart';
import 'package:material_ui/material_ui.dart';

/// Neutral grouped settings surfaces shared by the registry and search.
class RevSettingsGroup extends StatelessWidget {
  const RevSettingsGroup({
    super.key,
    required this.children,
    this.margin = const EdgeInsets.symmetric(horizontal: 16),
    this.padding = EdgeInsets.zero,
    this.showDividers = true,
    this.dividerIndent = 15,
  });
  final List<Widget> children;
  final EdgeInsetsGeometry margin;
  final EdgeInsetsGeometry padding;
  final bool showDividers;
  final double dividerIndent;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    final palette = RevPalette.of(context);
    return Padding(
      padding: margin,
      child: Material(
        color: palette.surface,
        shape: RoundedRectangleBorder(
          borderRadius: RevTokens.surfaceCorners,
          side: BorderSide(color: palette.outline, width: RevTokens.borderWidth),
        ),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                children[i],
                if (showDividers && i < children.length - 1)
                  Divider(height: 1, thickness: 0.6, indent: dividerIndent,
                    endIndent: 16, color: palette.outline),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class RevSettingsRow extends StatelessWidget {
  const RevSettingsRow({
    super.key,
    required this.title,
    this.summary,
    this.startAction,
    this.endActions,
    this.insideMargin = const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
    this.onClick,
    this.enabled = true,
    this.disclosure = false,
    this.titleStyle,
  });
  final String title;
  final String? summary;
  final Widget? startAction;
  final List<Widget>? endActions;
  final EdgeInsetsGeometry insideMargin;
  final VoidCallback? onClick;
  final bool enabled;
  final bool disclosure;
  final TextStyle? titleStyle;

  @override
  Widget build(BuildContext context) {
    final palette = RevPalette.of(context);
    final color = enabled ? palette.text : palette.muted;
    return InkWell(
      onTap: enabled ? onClick : null,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 54),
        child: Padding(
          padding: insideMargin,
          child: Row(
            children: [
              if (startAction != null) ...[startAction!, const SizedBox(width: 12)],
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(fontSize: 15, color: color, height: 1.3).merge(titleStyle)),
                    if (summary != null && summary!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(summary!, style: TextStyle(fontSize: 12, height: 1.35, color: palette.muted)),
                    ],
                  ],
                ),
              ),
              if (endActions != null) ...[const SizedBox(width: 8), ...endActions!],
              if (disclosure) Icon(Icons.chevron_right_rounded, size: 20, color: palette.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class RevSettingsPage extends StatelessWidget {
  const RevSettingsPage({
    super.key,
    required this.title,
    required this.slivers,
    this.largeTitle = false,
    this.onBack,
  });
  final String title;
  final List<Widget> slivers;
  final bool largeTitle;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      toolbarHeight: 56,
      leading: onBack == null ? const RevBackButton() : Padding(
        padding: const EdgeInsets.all(4),
        child: RevIconButton(icon: Icons.arrow_back_rounded, label: '返回', onPressed: onBack),
      ),
      title: Text(title, style: TextStyle(fontSize: largeTitle ? 20 : 17, fontWeight: FontWeight.w500)),
    ),
    body: CustomScrollView(
      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      slivers: slivers,
    ),
  );
}

/// Shared heading for grouped settings, independent of the legacy theme.
class RevSettingsHeading extends StatelessWidget {
  const RevSettingsHeading(this.title, {super.key, this.padding = const EdgeInsets.fromLTRB(24, 12, 16, 8)});
  final String title;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding,
    child: Text(title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: RevPalette.of(context).muted)),
  );
}

/// Shared settings presentation scope; legacy callers retain the same type.
class MinimalistSettingScope extends InheritedWidget {
  const MinimalistSettingScope({
    super.key,
    required this.hideLeadingIcons,
    this.compactIosRows = true,
    required super.child,
  });

  final bool hideLeadingIcons;
  final bool compactIosRows;

  static bool shouldHideLeadingIcons(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<MinimalistSettingScope>()
            ?.hideLeadingIcons ??
        false;
  }

  static bool isCompactIos(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<MinimalistSettingScope>()
            ?.compactIosRows ??
        false;
  }

  @override
  bool updateShouldNotify(MinimalistSettingScope oldWidget) =>
      hideLeadingIcons != oldWidget.hideLeadingIcons ||
      compactIosRows != oldWidget.compactIosRows;
}


class RevSegmentedControl<T> extends StatelessWidget {
  const RevSegmentedControl({super.key, required this.value, required this.segments,
    required this.onChanged, this.height = 36});

  final T value;
  final List<({T value, String label, IconData? icon})> segments;
  final ValueChanged<T> onChanged;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (segments.isEmpty) return const SizedBox.shrink();
    final palette = RevPalette.of(context);
    return LayoutBuilder(builder: (context, constraints) {
      final width = constraints.maxWidth;
      final rtl = Directionality.of(context) == TextDirection.rtl;
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onHorizontalDragEnd: (details) {
          if (!width.isFinite || width <= 0) return;
          final dx = details.localPosition.dx;
          final fraction = (rtl ? width - dx : dx) / width;
          final index = (fraction * segments.length).floor().clamp(0, segments.length - 1).toInt();
          final next = segments[index].value;
          if (next != value) onChanged(next);
        },
        child: Material(
          type: MaterialType.transparency,
          child: SizedBox(
            height: height,
            child: Row(
              children: [
                for (final item in segments)
                  Expanded(
                    child: Semantics(
                      button: true, selected: item.value == value,
                      child: InkWell(
                        borderRadius: const BorderRadius.all(Radius.circular(10)),
                        onTap: () { if (item.value != value) onChanged(item.value); },
                        child: AnimatedContainer(
                          duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : RevTokens.fastMotion,
                          curve: Curves.easeOut,
                          decoration: BoxDecoration(
                            color: item.value == value ? palette.selected : Colors.transparent,
                            borderRadius: const BorderRadius.all(Radius.circular(10)),
                          ),
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            if (item.icon != null) Icon(item.icon, size: 14, color: palette.text),
                            Flexible(child: Text(item.label, maxLines: 1, overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 13, fontWeight: item.value == value ? FontWeight.w500 : FontWeight.w400,
                                color: item.value == value ? palette.text : palette.muted))),
                          ]),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    });
  }
}
