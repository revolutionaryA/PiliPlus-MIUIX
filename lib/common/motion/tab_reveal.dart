import 'package:PiliPlus/common/motion/selection_motion.dart';
import 'package:PiliPlus/common/motion/motion_policy.dart';
import 'package:PiliPlus/common/motion/motion_tokens.dart';
import 'package:flutter/widgets.dart';

/// Reveal the new destination without remounting the underlying PageView.
/// Its controller jumps directly to the selected page, so no intermediate
/// tab is painted. Only one page is visible; no overlapping live video feeds.
class RevTabReveal extends StatefulWidget {
  const RevTabReveal({
    super.key,
    required this.selectedIndex,
    required this.child,
    this.motion,
  });

  final int selectedIndex;
  final Widget child;
  final RevSelectionMotion? motion;

  @override
  State<RevTabReveal> createState() => _RevTabRevealState();
}

class _RevTabRevealState extends State<RevTabReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late RevMotionPolicy _policy;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      value: 1,
      duration: RevMotionTokens.tabContentDuration,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _policy = RevMotionPolicy.of(context);
    if (_policy.reduceMotion) _controller.value = 1;
  }

  @override
  void didUpdateWidget(covariant RevTabReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.motion != null || oldWidget.selectedIndex == widget.selectedIndex) return;
    if (_policy.reduceMotion) {
      _controller.value = 1;
    } else if (!_controller.isAnimating) {
      _controller.forward(from: 0);
    }
    // If a new selection interrupts the short reveal, keep the current
    // progress rather than flashing back to the initial opacity.
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.motion ?? _controller,
    child: widget.child,
    builder: (context, child) {
      final shared = widget.motion;
      final t = _policy.reduceMotion ? 1.0 :
          shared?.reveal ?? Curves.easeOutCubic.transform(_controller.value);
      final distance = shared == null ? 2.0 : 3.0;
      final startOpacity = shared == null ? .97 : .95;
      return Opacity(
        opacity: startOpacity + (1 - startOpacity) * t,
        child: Transform.translate(
          offset: Offset(0, distance * (1 - t)),
          child: child,
        ),
      );
    },
  );
}
