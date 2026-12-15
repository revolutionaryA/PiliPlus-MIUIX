import 'dart:io';

import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:flutter_miuix/miuix.dart' show MiuixRenderBudget, MiuixRenderQuality;

enum PerformanceMode {
  automatic('自动'),
  full('完整'),
  balanced('均衡'),
  lite('轻量');

  const PerformanceMode(this.label);
  final String label;
}

/// Startup-only profile. Memory class is a conservative heuristic, not a GPU
/// benchmark. Users may override it and restart without losing other settings.
abstract final class AppPerformance {
  static const _channel = MethodChannel('io.piliplus.miuix/performance');
  // The library owns the effective rendering quality. Both application
  // widgets and MIUIX components read the same budget.
  static PerformanceMode get effective => switch (MiuixRenderBudget.quality) {
    MiuixRenderQuality.lite => PerformanceMode.lite,
    MiuixRenderQuality.balanced => PerformanceMode.balanced,
    MiuixRenderQuality.full => PerformanceMode.full,
  };

  static set effective(PerformanceMode mode) {
    MiuixRenderBudget.quality = switch (mode) {
      PerformanceMode.lite => MiuixRenderQuality.lite,
      PerformanceMode.balanced => MiuixRenderQuality.balanced,
      _ => MiuixRenderQuality.full,
    };
  }

  static PerformanceMode decode(Object? saved) => PerformanceMode.values
      .firstWhere((mode) => mode.name == saved,
          orElse: () => PerformanceMode.automatic);

  static PerformanceMode resolve(
    PerformanceMode requested, {
    required bool lowRam,
    required int memoryBytes,
  }) {
    if (requested != PerformanceMode.automatic) return requested;
    if (lowRam || (memoryBytes > 0 && memoryBytes <= (4 << 30))) {
      return PerformanceMode.lite;
    }
    if (memoryBytes > 0 && memoryBytes <= (6 << 30)) {
      return PerformanceMode.balanced;
    }
    return PerformanceMode.full;
  }

  static Future<void> initialize(Object? saved) async {
    final requested = decode(saved);
    var lowRam = false;
    var bytes = 0;
    if (Platform.isAndroid && requested == PerformanceMode.automatic) {
      try {
        final info = await _channel
            .invokeMapMethod<String, dynamic>('memoryInfo')
            .timeout(const Duration(milliseconds: 400));
        lowRam = info?['lowRam'] == true;
        final memory = info?['totalBytes'];
        if (memory is int) bytes = memory;
      } catch (_) {
        // Older APKs, test environments or unavailable channel: preserve UI.
      }
    }
    effective = resolve(requested, lowRam: lowRam, memoryBytes: bytes);
    final (count, budgetMiB) = switch (effective) {
      PerformanceMode.lite => (100, 48),
      PerformanceMode.balanced => (180, 80),
      _ => (260, 128),
    };
    PaintingBinding.instance.imageCache
      ..maximumSize = count
      ..maximumSizeBytes = budgetMiB << 20;
  }

  /// Reduce independent image animations without changing cache keys or quality.
  static Duration imageFade(Duration requested, {required bool reduceMotion}) {
    if (reduceMotion || effective == PerformanceMode.lite) return Duration.zero;
    if (effective == PerformanceMode.balanced &&
        requested > const Duration(milliseconds: 80)) {
      return const Duration(milliseconds: 80);
    }
    return requested;
  }

  static bool get usePageDepth => effective == PerformanceMode.full;
  static bool get usePageParallax => effective != PerformanceMode.lite;

  static bool get useRimShader => useBlur;
  static bool get useBlur => MiuixRenderBudget.captureEnabled;
  static double blur(double sigma) => MiuixRenderBudget.blur(sigma);

  static Color tint(Color color) => useBlur
      ? color
      : color.withValues(alpha: 1.0);
}
