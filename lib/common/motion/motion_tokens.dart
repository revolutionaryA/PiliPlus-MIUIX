import 'dart:math' as math;

import 'package:flutter/physics.dart';

/// Response is the undamped natural period, not the time to settle.
/// These are PiliRev's initial design values, not Apple's private constants.
class RevSpringSpec {
  const RevSpringSpec({
    required this.response,
    required this.dampingRatio,
  }) : assert(response > 0),
       assert(dampingRatio > 0);

  final double response;
  final double dampingRatio;

  SpringDescription get description {
    final omega = 2 * math.pi / response;
    return SpringDescription.withDampingRatio(
      mass: 1,
      stiffness: omega * omega,
      ratio: dampingRatio,
    );
  }
}

/// iOS Fluid (B), natural speed. Shared by subsequent motion migrations.
abstract final class RevMotionTokens {
  static const page = RevSpringSpec(response: .32, dampingRatio: .95);
  static const back = RevSpringSpec(response: .30, dampingRatio: 1);
  static const hero = RevSpringSpec(response: .36, dampingRatio: .95);
  static const navigation = RevSpringSpec(response: .28, dampingRatio: .88);
  static const sheet = RevSpringSpec(response: .32, dampingRatio: .92);
  static const dialog = RevSpringSpec(response: .26, dampingRatio: .98);
  static const micro = RevSpringSpec(response: .18, dampingRatio: .85);

  static const tabContentDuration = Duration(milliseconds: 160);
  static const playerChromeDuration = Duration(milliseconds: 180);
  static const pressedScale = .97;
  static const litePressedScale = .99;

  /// Units are normalized progress, not pixels. Gesture velocity must be
  /// converted from pixels/second to progress/second by the caller.
  static const tolerance = Tolerance(distance: .001, velocity: .01);
}
