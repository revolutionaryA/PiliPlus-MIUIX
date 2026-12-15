import 'package:PiliPlus/common/motion/route_transition.dart';
import 'package:flutter/widgets.dart';

/// Keep the poster and controls in one opaque, full-size page in both
/// directions. No independently moving clip edge or reparented poster.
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
  Widget build(BuildContext context) => RevRouteTransition(
    animation: animation,
    secondaryAnimation: const AlwaysStoppedAnimation<double>(0),
    child: ColoredBox(color: surface.withValues(alpha: 1), child: child),
  );
}
