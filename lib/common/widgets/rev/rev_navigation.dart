import 'package:PiliPlus/common/motion/rev_motion.dart';
import 'package:PiliPlus/common/motion/selection_motion.dart';
import 'package:PiliPlus/common/widgets/rev/rev_tokens.dart';
import 'package:material_ui/material_ui.dart';

double _emphasis(double position, int index) =>
    (1 - (position - index).abs()).clamp(0.0, 1.0).toDouble();

/// One variable-width indicator for all channel labels. The existing
/// TabController remains responsible for selection and swipe semantics.
class RevChannelBar extends StatefulWidget {
  const RevChannelBar({
    super.key,
    required this.controller,
    required this.tabs,
    this.onTap,
    this.onReselect,
    this.onSelect,
    this.motion,
  });

  final TabController controller;
  final List<String> tabs;
  final ValueChanged<int>? onTap;
  final ValueChanged<int>? onReselect;
  final ValueChanged<int>? onSelect;
  final RevSelectionMotion? motion;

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
      if (!mounted || index != widget.controller.index || index >= _keys.length) {
        return;
      }
      final tabContext = _keys[index].currentContext;
      if (tabContext != null) {
        Scrollable.ensureVisible(
          tabContext,
          alignment: 0.5,
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 200),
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
    final tabs = widget.tabs;
    if (tabs.isEmpty) return const SizedBox.shrink();
    final direction = Directionality.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final style = DefaultTextStyle.of(context).style.copyWith(
      fontSize: 14,
      fontWeight: FontWeight.w500,
    );
    final widths = <double>[];
    final offsets = <double>[];
    var total = 0.0;
    for (final label in tabs) {
      final painter = TextPainter(
        text: TextSpan(text: label, style: style),
        textDirection: direction,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      offsets.add(total);
      final width = painter.width.ceilToDouble() + 26;
      painter.dispose();
      widths.add(width);
      total += width + 6;
    }
    final height = (scaler.scale(14) * 1.35 + 12)
        .clamp(32.0, double.infinity).toDouble();
    final barHeight = height > 40 ? height + 8 : RevTokens.controlSize;
    final animation = widget.motion ?? widget.controller.animation ?? widget.controller;
    return SizedBox(
      height: barHeight,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: SizedBox(
          width: total,
          height: barHeight,
          child: AnimatedBuilder(
            animation: animation,
            builder: (context, _) {
              final position = (widget.motion?.position ??
                  widget.controller.animation?.value ??
                  widget.controller.index.toDouble())
                  .clamp(0.0, (tabs.length - 1).toDouble()).toDouble();
              final a = position.floor();
              final b = position.ceil();
              final t = position - a;
              final left = offsets[a] + (offsets[b] - offsets[a]) * t;
              final width = widths[a] + (widths[b] - widths[a]) * t;
              final extraWidth = 8 * t * (1 - t);
              return Stack(
                children: [
                  PositionedDirectional(
                    start: left - extraWidth,
                    top: (barHeight - height) / 2,
                    width: width + 2 * extraWidth,
                    height: height,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        key: const ValueKey('rev-channel-indicator'),
                        decoration: BoxDecoration(
                          color: palette.selected,
                          borderRadius: RevTokens.pillCorners,
                        ),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      for (var i = 0; i < tabs.length; i++)
                        Padding(
                          key: _keys[i],
                          padding: const EdgeInsetsDirectional.only(end: 6),
                          child: Semantics(
                            selected: widget.controller.index == i,
                            button: true,
                            child: InkWell(
                              borderRadius: RevTokens.pillCorners,
                              onTap: () {
                                widget.onTap?.call(i);
                                if (widget.controller.index == i) {
                                  widget.onReselect?.call(i);
                                } else if (widget.onSelect case final select?) {
                                  select(i);
                                } else {
                                  widget.controller.animateTo(i);
                                }
                              },
                              child: SizedBox(
                                width: widths[i],
                                height: barHeight,
                                child: Center(
                                  child: Text(
                                    tabs[i],
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: style.copyWith(
                                      color: Color.lerp(palette.muted, palette.text,
                                          _emphasis(position, i)),
                                    ),
                                  ),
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
      ),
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

class RevBottomBar extends StatefulWidget {
  const RevBottomBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelect,
    required this.floating,
    this.showLabels = false,
    this.includeBottomInset = true,
    this.motion,
  });

  final List<RevNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final bool floating;
  final bool showLabels;
  final bool includeBottomInset;
  final RevSelectionMotion? motion;

  @override
  State<RevBottomBar> createState() => _RevBottomBarState();
}

class _RevBottomBarState extends State<RevBottomBar>
    with SingleTickerProviderStateMixin {
  late final RevSelectionMotion _local;
  late RevMotionPolicy _policy;
  RevSelectionMotion get _motion => widget.motion ?? _local;

  @override
  void initState() {
    super.initState();
    _local = RevSelectionMotion(vsync: this, index: widget.selectedIndex);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _policy = RevMotionPolicy.of(context);
    if (_policy.reduceMotion && widget.motion == null) {
      _local.follow(widget.selectedIndex.toDouble(), widget.selectedIndex);
    }
  }

  @override
  void didUpdateWidget(covariant RevBottomBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.motion != null) return;
    if (oldWidget.motion != null ||
        oldWidget.items.length != widget.items.length) {
      _local.follow(widget.selectedIndex.toDouble(), widget.selectedIndex);
    } else if (oldWidget.selectedIndex != widget.selectedIndex) {
      _local.select(widget.selectedIndex, reduceMotion: _policy.reduceMotion);
    }
  }

  @override
  void dispose() {
    _local.dispose();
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
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final bar = Material(
      elevation: floating ? 3 : 0,
      shadowColor: const Color(0x24000000),
      surfaceTintColor: Colors.transparent,
      color: floating ? palette.surface : palette.background,
      shape: floating
          ? StadiumBorder(side: BorderSide(
              color: palette.outline, width: RevTokens.borderWidth))
          : Border(top: BorderSide(
              color: palette.outline, width: RevTokens.borderWidth)),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: floating ? (showLabels ? 68 : 60) : (showLabels ? 60 : 52),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final slotWidth = constraints.maxWidth / items.length;
            final indicatorWidth = (floating ? (showLabels ? 48.0 : 46.0) : (showLabels ? 42.0 : 38.0))
                .clamp(0.0, slotWidth).toDouble();
            final indicatorHeight = floating ? (showLabels ? 36.0 : 46.0) : (showLabels ? 28.0 : 38.0);
            return AnimatedBuilder(
              animation: _motion,
              builder: (context, _) {
                final position = _motion.position
                    .clamp(0.0, (items.length - 1).toDouble()).toDouble();
                final reveal = _motion.reveal;
                final stretch = _policy.reduceMotion ? 0.0 :
                    indicatorWidth * .12 * 4 * reveal * (1 - reveal);
                final center = (rtl ? items.length - position - .5 : position + .5)
                    * slotWidth;
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    IgnorePointer(
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: Transform.translate(
                          offset: Offset(center - (indicatorWidth + stretch) / 2, 7),
                          child: SizedBox(
                            key: const ValueKey('rev-nav-indicator'),
                            width: indicatorWidth + stretch,
                            height: indicatorHeight,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: palette.selected,
                                borderRadius: RevTokens.pillCorners,
                              ),
                            ),
                          ),
                        ),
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
                                                  color: Color.lerp(palette.muted,
                                                      palette.text, _emphasis(position, i)),
                                                  size: floating ? 26 : 23,
                                                ),
                                                child: Transform.scale(
                                                  scale: _policy.reduceMotion ? 1.0 :
                                                      1 + .055 * _emphasis(position, i),
                                                  child: _emphasis(position, i) >= .5
                                                      ? items[i].selectedIcon
                                                      : items[i].icon,
                                                ),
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
                                                color: Color.lerp(palette.muted,
                                                    palette.text, _emphasis(position, i)),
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
          constraints: BoxConstraints(maxWidth: floating ? 460 : double.infinity),
          child: bar,
        ),
      ),
    );
  }
}
