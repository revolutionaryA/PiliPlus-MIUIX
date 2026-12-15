import 'package:PiliPlus/common/motion/motion_policy.dart';
import 'package:flutter/widgets.dart';

/// During the initial phase, only the previous page and a solid surface are
/// visible. The detail page is revealed only after the surface is opaque.
/// The shared cover flies independently in Navigator's Hero overlay.
class RevCoverRouteTransition extends StatelessWidget {
  const RevCoverRouteTransition({
    super.key,
    required this.animation,
    required this.surface,
    required this.child,
  });

  final Animation<double> animation;
  final Color surface;
  final Widget child;

  static const backdropEnd = .38;
  static const contentStart = .42;

  @override
  Widget build(BuildContext context) {
    if (RevMotionPolicy.of(context).reduceMotion) return child;
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final t = animation.value.clamp(0.0, 1.0).toDouble();
        final backdrop = (t / backdropEnd).clamp(0.0, 1.0).toDouble();
        final reveal = ((t - contentStart) / (1 - contentStart))
            .clamp(0.0, 1.0).toDouble();
        return Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(
              key: const ValueKey('rev-cover-backdrop'),
              color: surface.withValues(alpha: backdrop),
            ),
            IgnorePointer(
              ignoring: reveal < 1,
              child: Opacity(
                key: const ValueKey('rev-cover-detail-opacity'),
                opacity: reveal,
                child: child,
              ),
            ),
          ],
        );
      },
    );
  }
}
