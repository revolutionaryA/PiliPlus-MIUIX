import 'package:PiliPlus/common/motion/motion_policy.dart';
import 'package:flutter/widgets.dart';

/// Expand an opaque destination around the player and details boundary.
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
    final inset = MediaQuery.viewPaddingOf(context).top;
    final ratio = MediaQuery.devicePixelRatioOf(context);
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
          clipper: RevCoverRevealClipper(progress, topInset: inset, ratio: ratio),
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

/// Open around the nominal player baseline. On return the recommendation
/// list retracts from the bottom instead of lingering over the home feed.
/// Geometry depends only on progress, including a canceled back gesture.
class RevCoverRevealClipper extends CustomClipper<Rect> {
  const RevCoverRevealClipper(this.progress, {this.topInset = 0, this.ratio = 1});

  final double progress;
  final double topInset;
  final double ratio;

  @override
  Rect getClip(Size size) {
    if (progress >= 1) return Offset.zero & size;
    final t = progress.clamp(0.0, 1.0).toDouble();
    final anchor = (topInset + size.width * 9 / 16)
        .clamp(0.0, size.height * .5).toDouble();
    double snap(double y) =>
        ((y * ratio).round() / ratio).clamp(0.0, size.height).toDouble();
    // Keep the upper player behind the moving poster until late in entry.
    return Rect.fromLTRB(
      0,
      snap(anchor * (1 - t * t * t)),
      size.width,
      snap(anchor + (size.height - anchor) * t * t),
    );
  }

  @override
  bool shouldReclip(covariant RevCoverRevealClipper oldClipper) =>
      oldClipper.progress != progress || oldClipper.topInset != topInset ||
      oldClipper.ratio != ratio;
}
