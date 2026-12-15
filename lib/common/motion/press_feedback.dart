import 'package:PiliPlus/common/motion/motion_policy.dart';
import 'package:PiliPlus/common/motion/motion_tokens.dart';
import 'package:PiliPlus/common/motion/spring_controller.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

/// Visual-only pilot for existing toolbar buttons. The child still owns taps,
/// keyboard actions, tooltips, semantics and existing haptic callbacks.
class RevPressFeedback extends StatefulWidget {
  const RevPressFeedback({
    super.key,
    required this.child,
    this.enabled = true,
  });

  final Widget child;
  final bool enabled;

  @override
  State<RevPressFeedback> createState() => _RevPressFeedbackState();
}

class _RevPressFeedbackState extends State<RevPressFeedback>
    with SingleTickerProviderStateMixin {
  late final RevSpringController _spring;
  late RevMotionPolicy _policy;
  int? _pointer;

  @override
  void initState() {
    super.initState();
    _spring = RevSpringController(vsync: this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _policy = RevMotionPolicy.of(context);
    if (_policy.reduceMotion) {
      _spring.jumpTo(_pointer == null ? 0 : 1);
    }
  }

  @override
  void didUpdateWidget(covariant RevPressFeedback oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled && oldWidget.enabled) {
      _pointer = null;
      _spring.jumpTo(0);
    }
  }

  void _settle(double target) => _spring.settleTo(
    target,
    spec: RevMotionTokens.micro,
    reduceMotion: _policy.reduceMotion,
  );

  void _down(PointerDownEvent event) {
    if (!widget.enabled || _pointer != null ||
        (event.buttons & kPrimaryButton) == 0) {
      return;
    }
    _pointer = event.pointer;
    _settle(1);
  }

  void _release(PointerEvent event) {
    if (_pointer != event.pointer) return;
    _pointer = null;
    _settle(0);
  }

  void _move(PointerMoveEvent event) {
    if (_pointer != event.pointer) return;
    final size = context.size;
    if (size != null && !(Offset.zero & size).contains(event.localPosition)) {
      _release(event);
    }
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: _down,
    onPointerMove: _move,
    onPointerUp: _release,
    onPointerCancel: _release,
    child: AnimatedBuilder(
      animation: _spring.listenable,
      child: widget.child,
      builder: (context, child) => Transform.scale(
        scale: 1 - (1 - _policy.pressScale) * _spring.progress,
        transformHitTests: false,
        child: child,
      ),
    ),
  );

  @override
  void dispose() {
    _spring.dispose();
    super.dispose();
  }
}
