import 'package:PiliPlus/common/widgets/rev/rev_tokens.dart';
import 'package:PiliPlus/common/widgets/rev/rev_icons.dart';
import 'package:PiliPlus/utils/app_performance.dart';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_miuix/miuix.dart';
import 'package:material_ui/material_ui.dart';

typedef MotionStyle = MiuixMotionStyle;

abstract final class AppMotion {
  static MotionStyle get style => miuixMotionStyle;
  static set style(MotionStyle value) => miuixMotionStyle = value;

  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  static Duration duration(int milliseconds) {
    if (ui
        .PlatformDispatcher
        .instance
        .accessibilityFeatures
        .disableAnimations) {
      return Duration.zero;
    }
    final factor = switch (style) {
      MotionStyle.simple => .42,
      MotionStyle.natural => .86,
      MotionStyle.elastic => 1.0,
    };
    return Duration(milliseconds: (milliseconds * factor).round());
  }

  static Curve curve(Curve spring) => switch (style) {
    MotionStyle.simple => Curves.easeOut,
    MotionStyle.natural => Curves.easeOutCubic,
    MotionStyle.elastic => spring,
  };
}

/// Physics-based spring curves modeled on Apple UISpringTimingParameters &
/// HyperOS Folme springs. Evaluates an analytical [SpringSimulation] so every
/// curve starts with organic velocity and settles smoothly with zero stiffness.
class MiuixSpringCurve extends Curve {
  MiuixSpringCurve({
    required double damping,
    required double response,
    double initialVelocity = 0.0,
  }) : _simulation = SpringSimulation(
         folmeSpring(damping: damping, response: response),
         0.0,
         1.0,
         initialVelocity,
       ),
       _durationSeconds = _estimateDuration(damping, response);

  final SpringSimulation _simulation;
  final double _durationSeconds;

  static double _estimateDuration(double damping, double response) {
    // Settle time scales cleanly with response; clamp to keep curve endpoints crisp.
    return (response * (damping < 0.85 ? 2.15 : 1.75)).clamp(0.24, 0.72);
  }

  /// Silky iOS/HyperOS page push/pop curve — smooth initial impulse, long plush tail.
  static final MiuixSpringCurve page = MiuixSpringCurve(
    damping: 0.78,
    response: 0.36,
  );

  /// Tactile modal sheet rise curve with subtle spring cushion.
  static final MiuixSpringCurve sheet = MiuixSpringCurve(
    damping: 0.71,
    response: 0.35,
  );

  /// Bouncy micro-interaction curve for cards, icons, pills & dialogs.
  static final MiuixSpringCurve bouncy = MiuixSpringCurve(
    damping: 0.66,
    response: 0.32,
  );

  /// Snappy critically-damped curve for controls & chrome visibility.
  static final MiuixSpringCurve snappy = MiuixSpringCurve(
    damping: 0.95,
    response: 0.24,
  );

  /// Fluid gentle curve for theme/color and layout transitions.
  static final MiuixSpringCurve fluid = MiuixSpringCurve(
    damping: 0.90,
    response: 0.34,
  );

  @override
  double transformInternal(double t) {
    if (t <= 0.0) return 0.0;
    if (t >= 1.0) return 1.0;
    final val = _simulation.x(t * _durationSeconds);
    // Smoothly blend the final 8% to exact 1.0 to avoid any residual micro-step.
    if (t > 0.92) {
      final blend = (t - 0.92) / 0.08;
      return ui.lerpDouble(val, 1.0, blend)!;
    }
    return val;
  }
}

/// Manages async precompilation of the GPU Liquid Glass Fresnel Rim shader.
/// Falls back seamlessly to a crisp vector gradient border if unavailable.
abstract final class MiuixLiquidGlassShader {
  static const String _assetPath = 'shaders/liquid_glass_rim.frag';
  static ui.FragmentProgram? _program;
  static Future<void>? _loading;
  static bool _finished = false;
  static final List<VoidCallback> _listeners = [];

  static ui.FragmentProgram? get program => _program;
  static bool get isReady => _program != null;

  static Future<void> preload() {
    return _loading ??= _load();
  }

  static Future<void> _load() async {
    try {
      _program = await ui.FragmentProgram.fromAsset(_assetPath);
    } catch (_) {
      // Headless tests or GPUs without runtime shaders fall back gracefully.
    } finally {
      _finished = true;
    }
    final callbacks = List<VoidCallback>.of(_listeners);
    _listeners.clear();
    if (_program != null) {
      for (final cb in callbacks) {
        cb();
      }
    }
  }

  static void addReadyListener(VoidCallback cb) {
    if (_finished) return;
    _listeners.add(cb);
    preload();
  }

  static void removeReadyListener(VoidCallback cb) {
    _listeners.remove(cb);
  }
}

/// Draws a GPU-accelerated Fresnel specular glass rim and optional interactive
/// spotlight over a rounded glass surface. Always isolated inside a
/// [RepaintBoundary] so [FlutterFragCoord] aligns cleanly at (0, 0) and
/// scrolling behind the glass never re-tessellates unrelated layers.
class MiuixLiquidRimOverlay extends StatefulWidget {
  const MiuixLiquidRimOverlay({
    super.key,
    required this.child,
    this.cornerRadius = 20,
    this.focusX = 0.5,
    this.focusAmount = 0.0,
    this.intensity = 1.0,
    this.accentColor,
  });

  final Widget child;
  final double cornerRadius;
  final double focusX;
  final double focusAmount;
  final double intensity;
  final Color? accentColor;

  @override
  State<MiuixLiquidRimOverlay> createState() => _MiuixLiquidRimOverlayState();
}

class _MiuixLiquidRimOverlayState extends State<MiuixLiquidRimOverlay> {
  ui.FragmentShader? _shader;

  void _onShaderReady() {
    if (mounted) {
      setState(() {
        _shader ??= MiuixLiquidGlassShader.program?.fragmentShader();
      });
    }
  }

  @override
  void initState() {
    super.initState();
    if (!AppPerformance.useRimShader) return;
    _shader = MiuixLiquidGlassShader.program?.fragmentShader();
    if (_shader == null) {
      MiuixLiquidGlassShader.addReadyListener(_onShaderReady);
    }
  }

  @override
  void dispose() {
    MiuixLiquidGlassShader.removeReadyListener(_onShaderReady);
    _shader?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!AppPerformance.useRimShader) return widget.child;
    final theme = MiuixTheme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = widget.accentColor ?? theme.colors.primary;

    return RepaintBoundary(
      child: CustomPaint(
        foregroundPainter: _LiquidRimPainter(
          shader: _shader,
          cornerRadius: widget.cornerRadius,
          isDark: isDark,
          focusX: widget.focusX,
          focusAmount: widget.focusAmount,
          accent: accent,
          intensity: widget.intensity,
        ),
        child: widget.child,
      ),
    );
  }
}

class _LiquidRimPainter extends CustomPainter {
  const _LiquidRimPainter({
    required this.shader,
    required this.cornerRadius,
    required this.isDark,
    required this.focusX,
    required this.focusAmount,
    required this.accent,
    required this.intensity,
  });

  final ui.FragmentShader? shader;
  final double cornerRadius;
  final bool isDark;
  final double focusX;
  final double focusAmount;
  final Color accent;
  final double intensity;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || intensity <= 0.01) return;
    final rect = Offset.zero & size;

    final shader = this.shader;
    if (shader != null) {
      shader
        ..setFloat(0, size.width)
        ..setFloat(1, size.height)
        ..setFloat(2, cornerRadius)
        ..setFloat(3, isDark ? 1.0 : 0.0)
        ..setFloat(4, focusX.clamp(0.0, 1.0))
        ..setFloat(5, focusAmount.clamp(0.0, 1.0))
        ..setFloat(6, accent.r)
        ..setFloat(7, accent.g)
        ..setFloat(8, accent.b)
        ..setFloat(9, intensity);
      canvas.drawRect(rect, Paint()..shader = shader);
      return;
    }

    // Crisp vector fallback (e.g. headless widget tests or before shader warms up).
    final rrect = RRect.fromRectAndRadius(
      rect.deflate(0.45),
      Radius.circular(math.min(cornerRadius, size.shortestSide / 2)),
    );
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: (isDark ? 0.30 : 0.62) * intensity),
          Colors.white.withValues(alpha: (isDark ? 0.06 : 0.14) * intensity),
          (focusAmount > 0.05 ? accent : Colors.white).withValues(
            alpha: (isDark ? 0.18 : 0.24) * intensity,
          ),
        ],
        stops: const [0.0, 0.48, 1.0],
      ).createShader(rect);
    canvas.drawRRect(rrect, borderPaint);
  }

  @override
  bool shouldRepaint(_LiquidRimPainter oldDelegate) {
    return shader != oldDelegate.shader ||
        cornerRadius != oldDelegate.cornerRadius ||
        isDark != oldDelegate.isDark ||
        (focusX - oldDelegate.focusX).abs() > 0.002 ||
        (focusAmount - oldDelegate.focusAmount).abs() > 0.005 ||
        accent != oldDelegate.accent ||
        (intensity - oldDelegate.intensity).abs() > 0.005;
  }
}

/// Core shared builder for our silky iOS × HyperOS spring page transition:
/// - Foreground page glides in with Folme spring physics, dynamic superellipse
///   corner morphing during travel, and a soft ambient left edge shadow.
/// - Background page recedes with -26% parallax, subtle 0.968 depth scale, and
///   a soft darkening veil — while keeping 1:1 interactive swipe-back gestures.
class _FluidTransition extends StatefulWidget {
  const _FluidTransition({
    required this.animation,
    required this.secondaryAnimation,
    required this.child,
    required this.curve,
    required this.reverseCurve,
  });

  final Animation<double> animation;
  final Animation<double> secondaryAnimation;
  final Widget child;
  final Curve curve;
  final Curve reverseCurve;

  @override
  State<_FluidTransition> createState() => _FluidTransitionState();
}

class _FluidTransitionState extends State<_FluidTransition> {
  late CurvedAnimation primary;
  late CurvedAnimation secondary;

  CurvedAnimation _curved(Animation<double> parent) => CurvedAnimation(
    parent: parent,
    curve: widget.curve,
    reverseCurve: widget.reverseCurve,
  );

  @override
  void initState() {
    super.initState();
    primary = _curved(widget.animation);
    secondary = _curved(widget.secondaryAnimation);
  }

  @override
  void didUpdateWidget(covariant _FluidTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animation != widget.animation ||
        oldWidget.secondaryAnimation != widget.secondaryAnimation ||
        oldWidget.curve != widget.curve ||
        oldWidget.reverseCurve != widget.reverseCurve) {
      primary.dispose();
      secondary.dispose();
      primary = _curved(widget.animation);
      secondary = _curved(widget.secondaryAnimation);
    }
  }

  @override
  void dispose() {
    primary.dispose();
    secondary.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    // Secondary exit (underlying page parallax + subtle depth scale + scrim).
    Widget page = AnimatedBuilder(
      animation: secondary,
      builder: (context, child) {
        final s = secondary.value.clamp(0.0, 1.0);
        if (s <= 0.0005 || !AppPerformance.usePageParallax) return child!;
        final dx = (isRtl ? 0.26 : -0.26) * s;
        final scale = AppPerformance.usePageDepth ? 1.0 - 0.04 * s : 1.0;
        return FractionalTranslation(
          translation: Offset(dx, 0),
          child: Transform.scale(
            scale: scale,
            filterQuality: FilterQuality.low,
            child: Stack(
              fit: StackFit.passthrough,
              children: [
                child!,
                IgnorePointer(
                  child: ColoredBox(
                    color: Colors.black.withValues(alpha: 0.16 * s),
                  ),
                ),
              ],
            ),
          ),
        );
      },
      child: widget.child,
    );

    // Primary entrance (foreground spring slide + dynamic rounded corner + edge shadow).
    return AnimatedBuilder(
      animation: primary,
      builder: (context, child) {
        final p = primary.value;
        if (p >= 1.0) {
          if (p == 1.0) return child!;
          return FractionalTranslation(
            translation: Offset((isRtl ? 1 : -1) * (p - 1) * .2, 0),
            child: child,
          );
        }
        final remain = (1.0 - p).clamp(0.0, 1.0);
        final dx = (isRtl ? -1.0 : 1.0) * remain;
        final cornerRadius = 24.0 * math.sin(remain * math.pi).clamp(0.0, 1.0);
        final shadowAlpha = (0.18 * math.sin(p.clamp(0.0, 1.0) * math.pi)).clamp(
          0.0,
          0.20,
        );

        Widget decorated = child!;
        if (AppPerformance.usePageDepth && cornerRadius > 0.5) {
          decorated = ClipRRect(
            borderRadius: BorderRadius.horizontal(
              left: isRtl ? Radius.zero : Radius.circular(cornerRadius),
              right: isRtl ? Radius.circular(cornerRadius) : Radius.zero,
            ),
            child: decorated,
          );
        }

        return FractionalTranslation(
          translation: Offset(dx, 0),
          child: DecoratedBox(
            decoration: AppPerformance.usePageDepth && shadowAlpha > 0.004
                ? BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: shadowAlpha),
                        blurRadius: 28,
                        spreadRadius: 2,
                        offset: Offset(isRtl ? 6 : -6, 0),
                      ),
                    ],
                  )
                : const BoxDecoration(),
            child: decorated,
          ),
        );
      },
      child: page,
    );
  }
}

/// ThemeData [PageTransitionsBuilder] powering Material/Navigator routes with
/// fluid spring parallax and interactive swipe-back gestures.
class MiuixFluidPageTransitionsBuilder extends PageTransitionsBuilder {
  const MiuixFluidPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (AppMotion.reduced(context)) return child;
    final linear = route.popGestureInProgress;
    if (AppMotion.style == MotionStyle.simple && !linear) {
      return FadeTransition(opacity: animation, child: child);
    }
    if (AppPerformance.effective == PerformanceMode.lite) {
      return SlideTransition(
        position: animation.drive(CurveTween(curve: linear ? Curves.linear : Curves.easeOutCubic)).drive(
          Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero),
        ),
        textDirection: Directionality.of(context),
        child: child,
      );
    }
    return _FluidTransition(
      animation: animation,
      secondaryAnimation: secondaryAnimation,
      curve: linear ? Curves.linear : AppMotion.curve(MiuixSpringCurve.page),
      reverseCurve: linear ? Curves.linear : Curves.easeOutCubic,
      child: child,
    );
  }
}

/// Spring pop-in entrance wrapper for dialogs (`SelectDialog`, `SliderDialog`,
/// `MiuixDialogShell`) giving an authentic iOS / HyperOS jewel-like arrival.
class MiuixSpringDialogEntrance extends StatefulWidget {
  const MiuixSpringDialogEntrance({super.key, required this.child});

  final Widget child;

  @override
  State<MiuixSpringDialogEntrance> createState() =>
      _MiuixSpringDialogEntranceState();
}

class _MiuixSpringDialogEntranceState extends State<MiuixSpringDialogEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController.unbounded(
    vsync: this,
    value: 0.0,
  );

  @override
  void initState() {
    super.initState();
    _controller.animateWith(
      SpringSimulation(
        folmeSpring(
          damping: AppMotion.style == MotionStyle.elastic ? .68 : 1.0,
          response: AppMotion.style == MotionStyle.simple ? .14 : .30,
        ),
        0.0,
        1.0,
        0.0,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduced(context)) return widget.child;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final v = _controller.value;
        final scale = 0.90 + 0.10 * v;
        final opacity = v.clamp(0.0, 1.0);
        final dy = (1.0 - v.clamp(0.0, 1.06)) * 12.0;
        return Transform.translate(
          offset: Offset(0, dy),
          child: Transform.scale(
            scale: scale,
            child: Opacity(opacity: opacity, child: child),
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// Interactive spring-physics floating modal sheet route with live background
/// frosted blur, Folme spring rise, upward rubber-band drag, and velocity fling
/// dismiss.
class MiuixSpringSheetRoute<T> extends PopupRoute<T> {
  MiuixSpringSheetRoute({
    required this.builder,
    this.maxBackdropBlur = 0.0,
    this.scrimAlpha = 0.32,
  });

  final WidgetBuilder builder;
  final double maxBackdropBlur;
  final double scrimAlpha;

  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => true;

  @override
  String? get barrierLabel => '关闭';

  @override
  Duration get transitionDuration => AppMotion.duration(400);

  @override
  Duration get reverseTransitionDuration => AppMotion.duration(240);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return _SpringSheetHost(
      animation: animation,
      maxBackdropBlur: maxBackdropBlur,
      scrimAlpha: scrimAlpha,
      onDismiss: () => Navigator.of(context).maybePop(),
      child: builder(context),
    );
  }
}

class _SpringSheetHost extends StatefulWidget {
  const _SpringSheetHost({
    required this.animation,
    required this.maxBackdropBlur,
    required this.scrimAlpha,
    required this.onDismiss,
    required this.child,
  });

  final Animation<double> animation;
  final double maxBackdropBlur;
  final double scrimAlpha;
  final VoidCallback onDismiss;
  final Widget child;

  @override
  State<_SpringSheetHost> createState() => _SpringSheetHostState();
}

class _SpringSheetHostState extends State<_SpringSheetHost>
    with SingleTickerProviderStateMixin {
  late final AnimationController _dragOffset = AnimationController.unbounded(
    vsync: this,
    value: 0.0,
  );
  bool _dismissing = false;
  late CurvedAnimation _curved;

  CurvedAnimation _makeCurve() => CurvedAnimation(
    parent: widget.animation,
    curve: AppMotion.curve(MiuixSpringCurve.sheet),
    reverseCurve: Curves.easeInCubic,
  );

  @override
  void initState() {
    super.initState();
    _curved = _makeCurve();
  }

  @override
  void didUpdateWidget(covariant _SpringSheetHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animation != oldWidget.animation) {
      _curved.dispose();
      _curved = _makeCurve();
    }
  }

  @override
  void dispose() {
    _curved.dispose();
    _dragOffset.dispose();
    super.dispose();
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (_dismissing) return;
    final delta = details.delta.dy;
    final next = _dragOffset.value + delta;
    if (next < 0) {
      // Gentle iOS rubber-band resistance when pulling upward.
      _dragOffset.value = next * 0.28;
    } else {
      _dragOffset.value = next;
    }
  }

  void _onDragEnd(DragEndDetails details) {
    if (_dismissing) return;
    final vy = details.velocity.pixelsPerSecond.dy;
    if (_dragOffset.value > 78 || vy > 620) {
      _dismissing = true;
      widget.onDismiss();
    } else {
      _dragOffset.animateWith(
        SpringSimulation(
          folmeSpring(damping: 0.80, response: 0.28),
          _dragOffset.value,
          0.0,
          vy / 1000.0,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final curved = _curved;

    return Material(
      type: MaterialType.transparency,
      child: AnimatedBuilder(
        animation: Listenable.merge([curved, _dragOffset]),
        builder: (context, child) {
          final rawT = widget.animation.value.clamp(0.0, 1.0);
          final springT = curved.value;
          final dragDy = _dragOffset.value;
          final dragProgress = (1.0 - (dragDy / 260.0).clamp(0.0, 0.7)).clamp(
            0.0,
            1.0,
          );
          final blurSigma = AppPerformance.blur(
            widget.maxBackdropBlur * rawT * dragProgress,
          );
          final scrimOpacity = widget.scrimAlpha * rawT * dragProgress;
          final slideOffset = Offset(0, (1.0 - springT) * 0.26);
          final scale = 0.96 + 0.04 * springT.clamp(0.0, 1.03);

          return Stack(
            fit: StackFit.expand,
            children: [
              // Live blurred backdrop + tap-to-dismiss barrier
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: widget.onDismiss,
                child: RepaintBoundary(
                  child: blurSigma > 0.35
                      ? BackdropFilter(
                          filter: ui.ImageFilter.blur(
                            sigmaX: blurSigma,
                            sigmaY: blurSigma,
                          ),
                          child: ColoredBox(
                            color: Colors.black.withValues(alpha: scrimOpacity),
                          ),
                        )
                      : ColoredBox(
                          color: Colors.black.withValues(alpha: scrimOpacity),
                        ),
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onVerticalDragUpdate: _onDragUpdate,
                  onVerticalDragEnd: _onDragEnd,
                  child: Transform.translate(
                    offset: Offset(0, dragDy),
                    child: FractionalTranslation(
                      translation: slideOffset,
                      child: Transform.scale(
                        scale: scale,
                        alignment: Alignment.bottomCenter,
                        child: Opacity(
                          opacity: rawT,
                          child: child,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
        child: widget.child,
      ),
    );
  }
}

/// Destination descriptor for [MiuixLiquidNavBar].
@immutable
class MiuixLiquidNavItem {
  const MiuixLiquidNavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    this.badge,
  });

  final Widget icon;
  final Widget selectedIcon;
  final String label;
  final Widget? badge;
}

/// iOS 26 / HyperOS 4 inspired Liquid Glass floating bottom dock:
/// - Real dual-edge Folme spring stretching capsule (leading edge races ahead,
///   trailing edge stretches and snaps smoothly like a liquid droplet).
/// - Interactive horizontal finger slide across destinations with haptic ticks.
/// - GPU Fresnel rim shader with live spotlight tracking the active capsule.
/// - Fully wrapped in [RepaintBoundary] for locked 120fps scrolling.
class MiuixLiquidNavBar extends StatefulWidget {
  const MiuixLiquidNavBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelect,
    this.showLabels = true,
  }) : assert(items.length >= 2 && items.length <= 5);

  final List<MiuixLiquidNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final bool showLabels;

  @override
  State<MiuixLiquidNavBar> createState() => _MiuixLiquidNavBarState();
}

class _MiuixLiquidNavBarState extends State<MiuixLiquidNavBar>
    with TickerProviderStateMixin {
  late final AnimationController _leadEdge = AnimationController.unbounded(
    vsync: this,
    value: widget.selectedIndex.toDouble(),
  );
  late final AnimationController _trailEdge = AnimationController.unbounded(
    vsync: this,
    value: widget.selectedIndex.toDouble(),
  );
  late final AnimationController _pressLift = AnimationController.unbounded(
    vsync: this,
    value: 0.0,
  );

  bool _dragging = false;
  int? _dragHoveredIndex;

  static SpringDescription get _fastEdge => controlSpring(
    damping: 0.72,
    response: 0.34,
  );
  static SpringDescription get _slowEdge => controlSpring(
    damping: 0.78,
    response: 0.44,
  );
  static final SpringDescription _liftSpring = folmeSpring(
    damping: 0.80,
    response: 0.22,
  );

  @override
  void didUpdateWidget(MiuixLiquidNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final clamped = widget.selectedIndex.clamp(0, widget.items.length - 1);
    if (oldWidget.items.length != widget.items.length) {
      _leadEdge.value = clamped.toDouble();
      _trailEdge.value = clamped.toDouble();
    } else if (oldWidget.selectedIndex != widget.selectedIndex && !_dragging) {
      _animateToIndex(clamped);
    }
  }

  void _animateToIndex(int targetIndex) {
    final target = targetIndex.toDouble();
    if (AppMotion.reduced(context)) {
      _leadEdge.value = target;
      _trailEdge.value = target;
      return;
    }
    final movingRight = target > _leadEdge.value;
    _leadEdge.animateWith(
      SpringSimulation(
        movingRight ? _fastEdge : _slowEdge,
        _leadEdge.value,
        target,
        _leadEdge.velocity,
      ),
    );
    _trailEdge.animateWith(
      SpringSimulation(
        movingRight ? _slowEdge : _fastEdge,
        _trailEdge.value,
        target,
        _trailEdge.velocity,
      ),
    );
  }

  void _setLift(double target) {
    _pressLift.animateWith(
      SpringSimulation(
        _liftSpring,
        _pressLift.value,
        target,
        _pressLift.velocity,
      ),
    );
  }

  void _handleDragStart(DragStartDetails details, double innerWidth) {
    _dragging = true;
    _setLift(1.0);
    _updateDrag(details.localPosition.dx, innerWidth);
  }

  void _handleDragUpdate(DragUpdateDetails details, double innerWidth) {
    _updateDrag(details.localPosition.dx, innerWidth);
  }

  void _updateDrag(double localX, double innerWidth) {
    if (innerWidth <= 0) return;
    final count = widget.items.length;
    final slot = innerWidth / count;
    final fractional = ((localX - slot / 2) / slot).clamp(
      0.0,
      (count - 1).toDouble(),
    );
    _leadEdge.value = fractional;
    _trailEdge.value = fractional;
    final hovered = fractional.round().clamp(0, count - 1);
    if (hovered != _dragHoveredIndex) {
      _dragHoveredIndex = hovered;
      if (miuixHapticsEnabled()) {
        HapticFeedback.selectionClick();
      }
    }
  }

  void _handleDragEnd() {
    _dragging = false;
    _setLift(0.0);
    final target = (_dragHoveredIndex ?? widget.selectedIndex).clamp(
      0,
      widget.items.length - 1,
    );
    _dragHoveredIndex = null;
    _animateToIndex(target);
    widget.onSelect(target);
  }

  @override
  void dispose() {
    _leadEdge.dispose();
    _trailEdge.dispose();
    _pressLift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = MiuixTheme.of(context);
    final colors = theme.colors;
    final isDark = theme.brightness == Brightness.dark;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final count = widget.items.length;
    final barHeight = widget.showLabels ? 58.0 : 52.0;

    return Padding(
      padding: EdgeInsets.fromLTRB(22, 0, 22, bottomInset + 10),
      child: Center(
        heightFactor: 1.0,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: (count * 94.0).clamp(240.0, 396.0),
          ),
          child: AnimatedBuilder(
            animation: Listenable.merge([_leadEdge, _trailEdge, _pressLift]),
            builder: (context, _) {
              final leftIdx = math.min(_leadEdge.value, _trailEdge.value);
              final rightIdx = math.max(_leadEdge.value, _trailEdge.value);
              final centerIdx = (leftIdx + rightIdx) * 0.5;
              final focusX = ((centerIdx + 0.5) / count).clamp(0.05, 0.95);
              final lift = _pressLift.value.clamp(0.0, 1.2);

              return Transform.scale(
                scale: 1.0 + 0.014 * lift,
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    shape: const StadiumBorder(),
                    shadows: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: isDark ? 0.20 : 0.07,
                        ),
                        blurRadius: 28,
                        spreadRadius: -3,
                        offset: const Offset(0, 10),
                      ),
                      BoxShadow(
                        color: colors.primary.withValues(
                          alpha: isDark ? 0.04 : 0.025,
                        ),
                        blurRadius: 18,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: MiuixLiquidRimOverlay(
                    cornerRadius: barHeight / 2,
                    focusX: focusX,
                    focusAmount: 0.78 + 0.22 * lift,
                    intensity: 0.12,
                    child: ClipPath(
                      clipper: const ShapeBorderClipper(shape: StadiumBorder()),
                      child: BackdropFilter(
                        enabled: AppPerformance.useBlur,
                        filter: ui.ImageFilter.blur(
                          sigmaX: AppPerformance.blur(14),
                          sigmaY: AppPerformance.blur(14),
                        ),
                        child: Container(
                          height: barHeight,
                          padding: const EdgeInsets.all(4.5),
                          color: AppPerformance.tint(colors.surfaceContainer.withValues(
                            alpha: isDark ? 0.72 : 0.80,
                          )),
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final innerW = constraints.maxWidth;
                              final innerH = constraints.maxHeight;
                              final slotW = innerW / count;
                              final pillLeft = (leftIdx * slotW)
                                  .clamp(0.0, math.max(0.0, innerW - slotW))
                                  .toDouble();
                              final pillRight = ((rightIdx + 1.0) * slotW)
                                  .clamp(slotW, innerW)
                                  .toDouble();
                              final pillW = math.max(
                                slotW,
                                pillRight - pillLeft,
                              );
                              final stretch = ((pillW - slotW) / slotW).clamp(
                                0.0,
                                0.8,
                              );

                              return GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onHorizontalDragStart: (d) =>
                                    _handleDragStart(d, innerW),
                                onHorizontalDragUpdate: (d) =>
                                    _handleDragUpdate(d, innerW),
                                onHorizontalDragEnd: (_) => _handleDragEnd(),
                                onHorizontalDragCancel: _handleDragEnd,
                                child: Stack(
                                  children: [
                                    // Liquid-stretching refractive capsule indicator
                                    Positioned(
                                      left: pillLeft,
                                      top: 1.5 * stretch,
                                      width: pillW,
                                      height: innerH - 3.0 * stretch,
                                      child: DecoratedBox(
                                        decoration: ShapeDecoration(
                                          color: colors.primary.withValues(
                                            alpha:
                                                (isDark ? .19 : .23) +
                                                .04 * lift,
                                          ),
                                          shape: const StadiumBorder(),
                                        ),
                                      ),
                                    ),
                                    // Interactive destination buttons
                                    Row(
                                      children: [
                                        for (int i = 0; i < count; i++)
                                          Expanded(
                                            child: _LiquidNavSlot(
                                              item: widget.items[i],
                                              selected:
                                                  (_dragging
                                                      ? _dragHoveredIndex
                                                      : widget.selectedIndex) ==
                                                  i,
                                              showLabel: widget.showLabels,
                                              primaryColor: colors.primary,
                                              unselectedColor: colors
                                                  .onSurfaceContainer
                                                  .withValues(alpha: 0.56),
                                              onTap: () {
                                                if (miuixHapticsEnabled()) {
                                                  HapticFeedback.selectionClick();
                                                }
                                                _animateToIndex(i);
                                                widget.onSelect(i);
                                              },
                                            ),
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _LiquidNavSlot extends StatelessWidget {
  const _LiquidNavSlot({
    required this.item,
    required this.selected,
    required this.showLabel,
    required this.primaryColor,
    required this.unselectedColor,
    required this.onTap,
  });

  final MiuixLiquidNavItem item;
  final bool selected;
  final bool showLabel;
  final Color primaryColor;
  final Color unselectedColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? primaryColor : unselectedColor;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Center(
        child: AnimatedScale(
          scale: selected ? 1.04 : 0.96,
          duration: AppMotion.duration(280),
          curve: MiuixSpringCurve.bouncy,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  IconTheme(
                    data: IconThemeData(size: showLabel ? 22 : 24, color: fg),
                    child: selected ? item.selectedIcon : item.icon,
                  ),
                  if (item.badge != null)
                    Positioned(top: -4, right: -8, child: item.badge!),
                ],
              ),
              if (showLabel) ...[
                const SizedBox(height: 2),
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5,
                    height: 1.1,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: fg,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Scroll-linked liquid sliding pill tab bar synchronized smoothly with
/// [TabController.animation] so swiping between Home feeds glides the glass
/// pill in real time at 120fps.
class MiuixLiquidTabBar extends StatefulWidget {
  const MiuixLiquidTabBar({
    super.key,
    required this.controller,
    required this.tabs,
    this.onTap,
    this.onReselect,
    this.height = 33,
    this.padding = const EdgeInsets.symmetric(horizontal: 14),
  });

  final TabController controller;
  final List<String> tabs;
  final ValueChanged<int>? onTap;
  final ValueChanged<int>? onReselect;
  final double height;
  final EdgeInsetsGeometry padding;

  @override
  State<MiuixLiquidTabBar> createState() => _MiuixLiquidTabBarState();
}

class _MiuixLiquidTabBarState extends State<MiuixLiquidTabBar> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_scrollActiveTabIntoView);
  }

  @override
  void didUpdateWidget(MiuixLiquidTabBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_scrollActiveTabIntoView);
      widget.controller.addListener(_scrollActiveTabIntoView);
    }
  }

  void _scrollActiveTabIntoView() {
    if (!_scrollController.hasClients || widget.tabs.isEmpty) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    if (maxScroll <= 0) return;
    final ratio = widget.controller.index / math.max(1, widget.tabs.length - 1);
    final target = (maxScroll * ratio).clamp(0.0, maxScroll);
    _scrollController.animateTo(
      target,
      duration: AppMotion.duration(280),
      curve: MiuixSpringCurve.snappy,
    );
  }

  @override
  void dispose() {
    widget.controller.removeListener(_scrollActiveTabIntoView);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.tabs.isEmpty) return const SizedBox.shrink();
    final theme = MiuixTheme.of(context);
    final colors = theme.colors;
    final isDark = theme.brightness == Brightness.dark;
    final animation = widget.controller.animation!;

    return SizedBox(
      height: widget.height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final count = widget.tabs.length;
          final horizPad = widget.padding.horizontal;
          final available = (constraints.maxWidth - horizPad).clamp(
            0.0,
            double.infinity,
          );
          final slotWidth = count <= 5
              ? (available / count).clamp(60.0, 96.0)
              : 74.0;
          final totalWidth = slotWidth * count;

          final content = SizedBox(
            width: totalWidth,
            height: widget.height,
            child: AnimatedBuilder(
              animation: animation,
              builder: (context, _) {
                final pos = animation.value.clamp(0.0, (count - 1).toDouble());
                final frac = (pos - pos.round()).abs();
                // Liquid slight stretch while traversing between tabs.
                final stretchPx = 8.0 * math.sin(frac * math.pi);
                final pillW = slotWidth - 4.0 + stretchPx;
                final pillLeft = (pos * slotWidth + 2.0 - stretchPx * 0.5)
                    .clamp(0.0, math.max(0.0, totalWidth - pillW))
                    .toDouble();

                return Stack(
                  children: [
                    Positioned(
                      left: pillLeft,
                      top: 2,
                      width: pillW,
                      height: widget.height - 4,
                      child: DecoratedBox(
                        decoration: ShapeDecoration(
                          color: isDark
                              ? colors.surfaceContainerHighest.withValues(
                                  alpha: 0.92,
                                )
                              : colors.surfaceContainer,
                          shape: RoundedSuperellipseBorder(
                            borderRadius: const BorderRadius.all(
                              Radius.circular(11),
                            ),
                            side: BorderSide(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.10)
                                  : Colors.black.withValues(alpha: 0.045),
                              width: 0.5,
                            ),
                          ),
                          shadows: [
                            BoxShadow(
                              color: Colors.black.withValues(
                                alpha: isDark ? 0.24 : 0.055,
                              ),
                              blurRadius: 8,
                              offset: const Offset(0, 1.5),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        for (int i = 0; i < count; i++)
                          SizedBox(
                            width: slotWidth,
                            height: widget.height,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                final isSame =
                                    i == widget.controller.index &&
                                    !widget.controller.indexIsChanging;
                                if (i != widget.controller.index) {
                                  widget.controller.animateTo(
                                    i,
                                    duration: const Duration(milliseconds: 340),
                                    curve: MiuixSpringCurve.fluid,
                                  );
                                }
                                widget.onTap?.call(i);
                                if (isSame) {
                                  widget.onReselect?.call(i);
                                }
                              },
                              child: Center(
                                child: Builder(
                                  builder: (context) {
                                    final proximity = (1.0 - (pos - i).abs())
                                        .clamp(0.0, 1.0);
                                    final textColor = Color.lerp(
                                      colors.onSurfaceVariantSummary,
                                      colors.onSurface,
                                      proximity,
                                    )!;
                                    return Transform.scale(
                                      scale: 0.96 + 0.05 * proximity,
                                      child: Text(
                                        widget.tabs[i],
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: proximity > 0.5
                                              ? FontWeight.w600
                                              : FontWeight.w500,
                                          color: textColor,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                );
              },
            ),
          );

          if (totalWidth <= available) {
            return Padding(
              padding: widget.padding,
              child: Align(
                alignment: Alignment.centerLeft,
                child: content,
              ),
            );
          }
          return SingleChildScrollView(
            controller: _scrollController,
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: widget.padding,
            child: content,
          );
        },
      ),
    );
  }
}

/// The live text field stays mounted so its focus and keyboard don't travel.
class SearchFieldFlight extends StatelessWidget {
  const SearchFieldFlight({super.key, required this.child, this.label = ''});
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduced(context) || AppMotion.style == MotionStyle.simple) {
      return child;
    }
    final palette = RevPalette.of(context);
    return Hero(
      tag: SearchFieldFlight,
      createRectTween: (begin, end) => RectTween(begin: begin, end: end),
      transitionOnUserGestures: true,
      placeholderBuilder: (_, size, child) => SizedBox.fromSize(
        size: size,
        child: Opacity(opacity: 0, child: child),
      ),
      flightShuttleBuilder: (_, _, _, _, _) => Material(
        color: palette.surface,
        shape: StadiumBorder(
          side: BorderSide(color: palette.outline, width: RevTokens.borderWidth),
        ),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(children: [
            Icon(RevIcons.search, size: 21, color: palette.muted),
            const SizedBox(width: 8),
            Expanded(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 14, color: palette.muted))),
          ]),
        ),
      ),
      child: child,
    );
  }
}

class MotionReveal extends StatelessWidget {
  const MotionReveal({
    super.key,
    required this.child,
    this.order = 0,
    this.animate = true,
  });
  final bool animate;
  final Widget child;
  final int order;

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduced(context) || AppMotion.style == MotionStyle.simple) {
      return child;
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: animate ? 0 : 1, end: 1),
      duration: AppMotion.duration(260 + order * 24),
      builder: (context, value, child) {
        final t = Interval(order * 24 / (260 + order * 24), 1).transform(value);
        return Opacity(
          opacity: Curves.easeOut.transform(t),
          child: Transform.translate(
            offset: Offset(
              0,
              12 * (1 - AppMotion.curve(MiuixSpringCurve.bouncy).transform(t)),
            ),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
