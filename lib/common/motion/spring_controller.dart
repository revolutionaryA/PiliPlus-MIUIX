import 'package:PiliPlus/common/motion/motion_tokens.dart';
import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/scheduler.dart';

/// Owns one ticker per active motion. Never reset to an arbitrary start value
/// when retargeting. The current position and physical velocity are inherited.
///
/// The simulation itself is unbounded so that tiny overshoots do not destroy
/// velocity continuity. Consumers must use [progress] for opacity or other
/// bounded properties, and [value] for physical translations.
class RevSpringController {
  RevSpringController({required TickerProvider vsync, double value = 0})
    : _controller = AnimationController.unbounded(
        vsync: vsync,
        value: value,
        animationBehavior: AnimationBehavior.preserve,
      );

  final AnimationController _controller;

  Listenable get listenable => _controller;
  double get value => _controller.value;
  double get progress => value.clamp(0.0, 1.0).toDouble();
  double get velocity => _controller.velocity;
  bool get isAnimating => _controller.isAnimating;

  /// Stop autonomous motion when a finger takes ownership. Position is kept.
  double beginDrag() {
    _controller.stop();
    return value;
  }

  /// Follow the caller's position directly, with no easing while dragging.
  void dragTo(double position) => jumpTo(position);

  void jumpTo(double position) {
    if (!position.isFinite) {
      throw ArgumentError.value(position, 'position', 'Must be finite');
    }
    _controller.value = position;
  }

  /// Settle from the current position. A release velocity supplied by a
  /// gesture overrides the inherited simulation velocity (progress/second).
  /// ScrollSpringSimulation gives an exact endpoint once within tolerance.
  void settleTo(
    double target, {
    required RevSpringSpec spec,
    double? initialVelocity,
    bool reduceMotion = false,
  }) {
    final start = value;
    final speed = initialVelocity ?? velocity;
    if (!target.isFinite || !speed.isFinite) {
      throw ArgumentError('Motion target and velocity must be finite');
    }
    if (reduceMotion ||
        ((target - start).abs() <= RevMotionTokens.tolerance.distance &&
            speed.abs() <= RevMotionTokens.tolerance.velocity)) {
      jumpTo(target);
      return;
    }
    _controller.animateWith(
      ScrollSpringSimulation(
        spec.description,
        start,
        target,
        speed,
        tolerance: RevMotionTokens.tolerance,
      ),
    );
  }

  void dispose() => _controller.dispose();
}
