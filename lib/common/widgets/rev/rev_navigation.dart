import 'package:PiliPlus/common/motion/rev_motion.dart';
import 'package:PiliPlus/common/widgets/rev/rev_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Channel labels remain attached to the existing TabController. No GPU
/// backdrop capture or animated liquid indicator is needed.
class RevChannelBar extends StatefulWidget {
  const RevChannelBar({
    super.key,
    required this.controller,
    required this.tabs,
    this.onTap,
    this.onReselect,
  });

  final TabController controller;
  final List<String> tabs;
  final ValueChanged<int>? onTap;
  final ValueChanged<int>? onReselect;

  @override
  State<RevChannelBar> createState() => _RevChannelBarState();
}

class _RevChannelBarState extends State<RevChannelBar> {
  late List<GlobalKey> _keys;
  int _lastIndex = -1;

  @override
  void initState() {
    super.initState();
    _keys = List.generate(widget.tabs.length, (_) => GlobalKey());
    widget.controller.addListener(_selectionChanged);
    _selectionChanged();
  }

  @override
  void didUpdateWidget(covariant RevChannelBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_selectionChanged);
      widget.controller.addListener(_selectionChanged);
      _lastIndex = -1;
    }
    if (_keys.length != widget.tabs.length) {
      _keys = List.generate(widget.tabs.length, (_) => GlobalKey());
      _lastIndex = -1;
    }
    _selectionChanged();
  }

  void _selectionChanged() {
    final index = widget.controller.index;
    if (_lastIndex == index) return;
    _lastIndex = index;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || index != widget.controller.index || index >= _keys.length) return;
      final tabContext = _keys[index].currentContext;
      if (tabContext != null) {
        Scrollable.ensureVisible(
          tabContext,
          alignment: 0.5,
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : RevTokens.fastMotion,
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  @override
  void dispose() {
    widget.controller.removeListener(_selectionChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = RevPalette.of(context);
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        return SizedBox(
          height: RevTokens.controlSize,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                for (var i = 0; i < widget.tabs.length; i++)
                  Padding(
                    key: _keys[i],
                    padding: const EdgeInsets.only(right: 6),
                    child: Semantics(
                      selected: widget.controller.index == i,
                      button: true,
                      child: InkWell(
                        borderRadius: RevTokens.pillCorners,
                        onTap: () {
                          widget.onTap?.call(i);
                          if (widget.controller.index == i) {
                            widget.onReselect?.call(i);
                          } else {
                            widget.controller.animateTo(i);
                          }
                        },
                        child: SizedBox(
                          height: RevTokens.controlSize,
                          child: Center(
                            child: AnimatedContainer(
                              duration: MediaQuery.disableAnimationsOf(context)
                                  ? Duration.zero
                                  : RevTokens.fastMotion,
                              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
                              decoration: BoxDecoration(
                                color: widget.controller.index == i
                                    ? palette.selected
                                    : Colors.transparent,
                                borderRadius: RevTokens.pillCorners,
                              ),
                              child: Text(
                                widget.tabs[i],
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: widget.controller.index == i ? palette.text : palette.muted,
                                  fontSize: 14,
                                  fontWeight: widget.controller.index == i ? FontWeight.w500 : FontWeight.w400,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

@immutable
class RevNavItem {
  const RevNavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    this.badge,
  });

  final Widget icon;
  final Widget selectedIcon;
  final String label;
  final Widget? badge;
}

/// Solid navigation surface; preserves the destination model and safe-area
/// dimensions of the existing floating bar.
class RevBottomBar extends StatefulWidget {
  const RevBottomBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelect,
    required this.floating,
    this.showLabels = false,
    this.includeBottomInset = true,
  });

  final List<RevNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final bool floating;
  final bool showLabels;
  final bool includeBottomInset;

  @override
  State<RevBottomBar> createState() => _RevBottomBarState();
}

class _RevBottomBarState extends State<RevBottomBar>
    with SingleTickerProviderStateMixin {
  late final RevSpringController _indicator;
  late RevMotionPolicy _policy;

  @override
  void initState() {
    super.initState();
    _indicator = RevSpringController(
      vsync: this,
      value: widget.selectedIndex.toDouble(),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _policy = RevMotionPolicy.of(context);
    if (_policy.reduceMotion) {
      _indicator.jumpTo(widget.selectedIndex.toDouble());
    }
  }

  @override
  void didUpdateWidget(covariant RevBottomBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.items.length != widget.items.length) {
      _indicator.jumpTo(widget.selectedIndex.toDouble());
    } else if (oldWidget.selectedIndex != widget.selectedIndex) {
      _indicator.settleTo(
        widget.selectedIndex.toDouble(),
        spec: RevMotionTokens.navigation,
        reduceMotion: _policy.reduceMotion,
      );
    }
  }

  @override
  void dispose() {
    _indicator.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = RevPalette.of(context);
    final items = widget.items;
    if (items.isEmpty) return const SizedBox.shrink();
    final floating = widget.floating;
    final showLabels = widget.showLabels;
    final inset = widget.includeBottomInset
        ? MediaQuery.viewPaddingOf(context).bottom
        : 0.0;
    final bar = Material(
      color: floating ? palette.surface : palette.background,
      shape: floating
          ? StadiumBorder(side: BorderSide(
              color: palette.outline, width: RevTokens.borderWidth))
          : Border(top: BorderSide(
              color: palette.outline, width: RevTokens.borderWidth)),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: showLabels ? 60 : 52,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final slotWidth = constraints.maxWidth / items.length;
            final indicatorWidth = (showLabels ? 42.0 : 38.0)
                .clamp(0.0, slotWidth).toDouble();
            final indicatorHeight = showLabels ? 28.0 : 38.0;
            return Stack(
              fit: StackFit.expand,
              children: [
                // One surface, one position, one ticker. No per-item fade
                // backgrounds, including during interrupted motion.
                IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _indicator.listenable,
                    child: SizedBox(
                      key: const ValueKey('rev-nav-indicator'),
                      width: indicatorWidth,
                      height: indicatorHeight,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: palette.selected,
                          borderRadius: RevTokens.pillCorners,
                        ),
                      ),
                    ),
                    builder: (context, child) {
                      final index = _indicator.value
                          .clamp(0.0, (items.length - 1).toDouble())
                          .toDouble();
                      final center = (index + .5) * slotWidth;
                      return Align(
                        alignment: Alignment.topLeft,
                        child: Transform.translate(
                          offset: Offset(center - indicatorWidth / 2, 7),
                          child: child,
                        ),
                      );
                    },
                  ),
                ),
                Row(
                  children: [
                    for (var i = 0; i < items.length; i++)
                      Expanded(
                        child: Semantics(
                          selected: widget.selectedIndex == i,
                          button: true,
                          label: items[i].label,
                          child: InkWell(
                            onTap: () => widget.onSelect(i),
                            child: Padding(
                              padding: const EdgeInsets.only(top: 7),
                              child: Column(
                                children: [
                                  Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      SizedBox(
                                        width: indicatorWidth,
                                        height: indicatorHeight,
                                        child: Center(
                                          child: IconTheme(
                                            data: IconThemeData(
                                              color: widget.selectedIndex == i
                                                  ? palette.text : palette.muted,
                                              size: 23,
                                            ),
                                            child: widget.selectedIndex == i
                                                ? items[i].selectedIcon
                                                : items[i].icon,
                                          ),
                                        ),
                                      ),
                                      if (items[i].badge case final badge?)
                                        Positioned(right: -2, top: -2, child: badge),
                                    ],
                                  ),
                                  if (showLabels)
                                    Expanded(
                                      child: Center(
                                        child: Text(
                                          items[i].label,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: widget.selectedIndex == i
                                                ? palette.text : palette.muted,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(floating ? 16 : 0, floating ? 4 : 0,
          floating ? 16 : 0, inset + (floating ? 6 : 0)),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: floating ? 420 : double.infinity),
          child: bar,
        ),
      ),
    );
  }
}
