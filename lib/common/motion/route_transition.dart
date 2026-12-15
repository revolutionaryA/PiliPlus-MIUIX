import 'package:PiliPlus/common/motion/motion_policy.dart';
import 'package:flutter/widgets.dart';

/// The route's animation already represents physical position. Applying a
/// second easing curve would break linear finger tracking and velocity.
class RevRouteTransition extends StatelessWidget {
  const RevRouteTransition({
    super.key,
    required this.animation,
    required this.secondaryAnimation,
    required this.child,
  });

  final Animation<double> animation;
  final Animation<double> secondaryAnimation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final policy = RevMotionPolicy.of(context);
    if (policy.reduceMotion) return child;
    final direction = Directionality.of(context) == TextDirection.rtl ? -1.0 : 1.0;
    return ClipRect(
      child: AnimatedBuilder(
        animation: Listenable.merge([animation, secondaryAnimation]),
        child: child,
        builder: (context, child) {
          final foreground = animation.value.clamp(0.0, 1.0).toDouble();
          final background = secondaryAnimation.value.clamp(0.0, 1.0).toDouble();
          return FractionalTranslation(
            translation: Offset(
              direction * (1 - foreground - (policy.pageParallax ? .12 * background : 0)),
              0,
            ),
            child: Transform.scale(
              scale: 1 - (policy.pageDepth ? .015 * background : 0),
              child: child,
            ),
          );
        },
      ),
    );
  }
}
