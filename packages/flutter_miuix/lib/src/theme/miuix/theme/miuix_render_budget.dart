// SPDX-License-Identifier: Apache-2.0

/// Host-selected rendering quality, configured before the first widget mounts.
/// The library defaults to full quality when used independently.
enum MiuixRenderQuality { full, balanced, lite }

abstract final class MiuixRenderBudget {
  static MiuixRenderQuality quality = MiuixRenderQuality.full;

  static bool get captureEnabled => quality != MiuixRenderQuality.lite;

  static double blur(double radius) => switch (quality) {
    MiuixRenderQuality.full => radius,
    MiuixRenderQuality.balanced => radius * 0.6,
    MiuixRenderQuality.lite => 0.0,
  };

  static double captureRatio(double ratio) {
    if (quality != MiuixRenderQuality.balanced || ratio <= 0.5) return ratio;
    return (ratio * 0.65).clamp(0.5, ratio).toDouble();
  }

  static double textureRatio(double ratio) =>
      quality == MiuixRenderQuality.balanced ? ratio * 0.75 : ratio;
}
