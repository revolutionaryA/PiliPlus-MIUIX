import 'package:PiliPlus/common/motion/motion_policy.dart';
import 'package:flutter/widgets.dart';

/// Reveal an opaque destination with a single advancing paint boundary.
/// There is no independently fading full-screen surface and no route-wide
/// opacity. Uncovered pixels still belong to the actual previous route.
/// The destination remains laid out at its final coordinates for Hero.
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

  @override
  Widget build(BuildContext context) {
    final reduced = RevMotionPolicy.of(context).reduceMotion;
    // Keep this subtree structurally stable at both endpoints and on
    // interruption. The player and destination Hero must not be remounted.
    return AnimatedBuilder(
      animation: animation,
      child: ColoredBox(color: surface.withValues(alpha: 1), child: child),
      builder: (context, child) {
        final progress = reduced
            ? 1.0
            : animation.value.clamp(0.0, 1.0).toDouble();
        return ClipRect(
          key: const ValueKey('rev-cover-opaque-reveal'),
          clipper: RevCoverRevealClipper(progress),
          clipBehavior: Clip.hardEdge,
          child: IgnorePointer(
            ignoring: progress < 1,
            child: child,
          ),
        );
      },
    );
  }
}

/// Bottom-up paint reveal keeps the upper player region covered by the source
/// route until the independent cover shuttle is approaching its destination.
/// The same geometry is used for push, pop, canceled gestures and reversal.
class RevCoverRevealClipper extends CustomClipper<Rect> {
  const RevCoverRevealClipper(this.progress);

  final double progress;

  @override
  Rect getClip(Size size) => Rect.fromLTRB(
    0,
    size.height * (1 - progress.clamp(0.0, 1.0)),
    size.width,
    size.height,
  );

  @override
  bool shouldReclip(covariant RevCoverRevealClipper oldClipper) =>
      oldClipper.progress != progress;
}
