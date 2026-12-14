import 'package:flutter_miuix/miuix.dart';
import 'package:material_ui/material_ui.dart';

/// HyperOS-style grouped container card with crisp 16dp squircle corners and
/// automatic 0.75dp hairline dividers between rows.
class MiuixGroupedCard extends StatelessWidget {
  const MiuixGroupedCard({
    super.key,
    required this.children,
    this.margin = const EdgeInsets.symmetric(horizontal: 12),
    this.padding = EdgeInsets.zero,
    this.cornerRadius = 16,
    this.showDividers = true,
    this.dividerIndent = 16,
  });

  final List<Widget> children;
  final EdgeInsetsGeometry margin;
  final EdgeInsetsGeometry padding;
  final double cornerRadius;
  final bool showDividers;
  final double dividerIndent;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    final dividerColor = MiuixTheme.of(context).colors.dividerLine.withValues(
      alpha: 0.65,
    );
    return Padding(
      padding: margin,
      child: MiuixCard(
        cornerRadius: cornerRadius,
        insideMargin: padding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (int i = 0; i < children.length; i++) ...[
              children[i],
              if (showDividers && i != children.length - 1)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: dividerIndent),
                  child: MiuixHorizontalDivider(
                    thickness: 0.6,
                    color: dividerColor,
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Squircle tinted icon container matching HyperOS Settings and Mine rows.
class MiuixIconBadge extends StatelessWidget {
  const MiuixIconBadge({
    super.key,
    required this.icon,
    this.color,
    this.backgroundColor,
    this.size = 34,
    this.iconSize = 19,
    this.cornerRadius = 10,
  });

  final Widget icon;
  final Color? color;
  final Color? backgroundColor;
  final double size;
  final double iconSize;
  final double cornerRadius;

  @override
  Widget build(BuildContext context) {
    final miuix = MiuixTheme.of(context).colors;
    final fg = color ?? miuix.primary;
    final bg =
        backgroundColor ??
        (MiuixTheme.of(context).brightness == Brightness.dark
            ? fg.withValues(alpha: 0.16)
            : fg.withValues(alpha: 0.10));
    return SizedBox(
      width: size,
      height: size,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: bg,
          shape: MiuixSquircleBorder(cornerRadius: cornerRadius),
        ),
        child: Center(
          child: IconTheme.merge(
            data: IconThemeData(size: iconSize, color: fg),
            child: icon,
          ),
        ),
      ),
    );
  }
}

/// Bidirectional bridge between Flutter's [TabController] and [MiuixTabRow].
/// Keeps swipe transitions in [TabBarView] synced with HyperOS squircle tabs,
/// and invokes [onReselect] when tapping the already active tab.
class MiuixTabBarBridge extends StatefulWidget {
  const MiuixTabBarBridge({
    super.key,
    required this.controller,
    required this.tabs,
    this.onTap,
    this.onReselect,
    this.height = 38,
    this.minWidth = 64,
    this.maxWidth = 96,
    this.cornerRadius = 12,
    this.itemSpacing = 8,
    this.padding = const EdgeInsets.symmetric(horizontal: 12),
    this.colors,
  });

  final TabController controller;
  final List<String> tabs;
  final ValueChanged<int>? onTap;
  final ValueChanged<int>? onReselect;
  final double height;
  final double minWidth;
  final double maxWidth;
  final double cornerRadius;
  final double itemSpacing;
  final EdgeInsetsGeometry padding;
  final MiuixTabRowColors? colors;

  @override
  State<MiuixTabBarBridge> createState() => _MiuixTabBarBridgeState();
}

class _MiuixTabBarBridgeState extends State<MiuixTabBarBridge> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.controller.index;
    widget.controller.addListener(_handleControllerChange);
  }

  @override
  void didUpdateWidget(MiuixTabBarBridge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_handleControllerChange);
      widget.controller.addListener(_handleControllerChange);
      _currentIndex = widget.controller.index;
    }
  }

  void _handleControllerChange() {
    final idx = widget.controller.index;
    if (idx != _currentIndex && mounted) {
      setState(() => _currentIndex = idx);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleControllerChange);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final miuix = MiuixTheme.of(context).colors;
    final effectiveColors =
        widget.colors ??
        MiuixTabRowColors(
          backgroundColor: Colors.transparent,
          contentColor: miuix.onSurfaceVariantSummary,
          selectedBackgroundColor: miuix.surfaceContainer,
          selectedContentColor: miuix.primary,
        );

    return Padding(
      padding: widget.padding,
      child: MiuixTabRow(
        tabs: widget.tabs,
        selectedTabIndex: _currentIndex.clamp(0, widget.tabs.length - 1),
        height: widget.height,
        minWidth: widget.minWidth,
        maxWidth: widget.maxWidth,
        cornerRadius: widget.cornerRadius,
        itemSpacing: widget.itemSpacing,
        colors: effectiveColors,
        onTabSelected: (index) {
          final isSame =
              index == widget.controller.index &&
              !widget.controller.indexIsChanging;
          if (index != widget.controller.index) {
            widget.controller.animateTo(index);
          }
          widget.onTap?.call(index);
          if (isSame) {
            widget.onReselect?.call(index);
          }
        },
      ),
    );
  }
}

/// Reusable HyperOS-styled dialog container for imperative `showDialog` calls.
/// Uses a 28dp squircle container, centered HyperOS title typography, and
/// full-width side-by-side squircle action buttons.
class MiuixDialogShell extends StatelessWidget {
  const MiuixDialogShell({
    super.key,
    this.title,
    this.titleWidget,
    this.summary,
    this.content,
    this.contentPadding = const EdgeInsets.only(top: 12),
    this.actions,
    this.maxWidth = 400,
  });

  final String? title;
  final Widget? titleWidget;
  final String? summary;
  final Widget? content;
  final EdgeInsetsGeometry contentPadding;
  final List<Widget>? actions;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final theme = MiuixTheme.of(context);
    final colors = theme.colors;
    final textStyles = theme.textStyles;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: colors.background,
            shape: const MiuixSquircleBorder(cornerRadius: 28),
          ),
          child: ClipPath(
            clipper: const ShapeBorderClipper(
              shape: MiuixSquircleBorder(cornerRadius: 28),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (title != null)
                    Text(
                      title!,
                      textAlign: TextAlign.center,
                      style: textStyles.title4.copyWith(
                        color: colors.onBackground,
                        fontWeight: FontWeight.w600,
                      ),
                    )
                  else if (titleWidget != null)
                    DefaultTextStyle.merge(
                      textAlign: TextAlign.center,
                      style: textStyles.title4.copyWith(
                        color: colors.onBackground,
                        fontWeight: FontWeight.w600,
                      ),
                      child: titleWidget!,
                    ),
                  if (summary != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      summary!,
                      textAlign: TextAlign.center,
                      style: textStyles.body2.copyWith(
                        color: colors.onSurfaceSecondary,
                        height: 1.45,
                      ),
                    ),
                  ],
                  if (content != null)
                    Flexible(
                      child: Padding(
                        padding: contentPadding,
                        child: content,
                      ),
                    ),
                  if (actions != null && actions!.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        for (int i = 0; i < actions!.length; i++) ...[
                          if (i > 0) const SizedBox(width: 12),
                          Expanded(child: actions![i]),
                        ],
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Primary (filled accent) HyperOS squircle button for dialogs and forms.
class MiuixDialogPrimaryButton extends StatelessWidget {
  const MiuixDialogPrimaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isDestructive = false,
  });

  final String text;
  final VoidCallback? onPressed;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final miuix = MiuixTheme.of(context).colors;
    final colors = isDestructive
        ? MiuixButtonColors(
            color: miuix.error,
            disabledColor: miuix.error.withValues(alpha: 0.4),
            contentColor: miuix.onError,
            disabledContentColor: miuix.onError.withValues(alpha: 0.6),
          )
        : MiuixButtonDefaults.buttonColorsPrimary(context);
    return MiuixTextButton(
      text,
      onPressed: onPressed,
      colors: colors,
      cornerRadius: 16,
      minHeight: 46,
      insideMargin: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      textStyle: MiuixTheme.of(context).textStyles.body1.copyWith(
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

/// Secondary (neutral surface) HyperOS squircle button for dialogs and forms.
class MiuixDialogSecondaryButton extends StatelessWidget {
  const MiuixDialogSecondaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.textColor,
  });

  final String text;
  final VoidCallback? onPressed;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    final defaults = MiuixButtonDefaults.buttonColors(context);
    final colors = textColor == null
        ? defaults
        : MiuixButtonColors(
            color: defaults.color,
            disabledColor: defaults.disabledColor,
            contentColor: textColor!,
            disabledContentColor: defaults.disabledContentColor,
          );
    return MiuixTextButton(
      text,
      onPressed: onPressed,
      colors: colors,
      cornerRadius: 16,
      minHeight: 46,
      insideMargin: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      textStyle: MiuixTheme.of(context).textStyles.body1.copyWith(
        fontWeight: FontWeight.w500,
      ),
    );
  }
}
