import 'package:PiliPlus/common/motion/motion_tokens.dart';
import 'package:PiliPlus/utils/app_performance.dart';
import 'package:flutter/widgets.dart';

/// Read the existing performance budget, never create a second setting store.
class RevMotionPolicy {
  const RevMotionPolicy({
    required this.performance,
    required this.reduceMotion,
  });

  final PerformanceMode performance;
  final bool reduceMotion;

  factory RevMotionPolicy.of(BuildContext context) => RevMotionPolicy(
    performance: AppPerformance.effective,
    reduceMotion: MediaQuery.maybeDisableAnimationsOf(context) ??
        WidgetsBinding.instance.platformDispatcher.accessibilityFeatures
            .disableAnimations,
  );

  // All profiles retain the same interaction state and gesture semantics.
  bool get pageParallax => !reduceMotion && performance != PerformanceMode.lite;
  bool get pageDepth => !reduceMotion && performance == PerformanceMode.full;
  bool get heroFlight => !reduceMotion && performance != PerformanceMode.lite;
  bool get fullHeroDetail =>
      !reduceMotion && performance == PerformanceMode.full;

  double get pressScale => reduceMotion
      ? 1
      : performance == PerformanceMode.lite
      ? RevMotionTokens.litePressedScale
      : RevMotionTokens.pressedScale;

  Duration duration(Duration reference) =>
      reduceMotion ? Duration.zero : reference;
}
