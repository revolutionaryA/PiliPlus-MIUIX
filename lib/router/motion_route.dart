import 'package:PiliPlus/common/widgets/miuix/miuix_motion_system.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

/// The pinned GetX native transition bypasses PageTransitionsTheme. Keep GetX's
/// route matching, middleware and lifetime management, but use the app builder.
class MotionApp extends GetMaterialApp {
  const MotionApp({
    super.key,
    super.title,
    super.theme,
    super.darkTheme,
    super.themeMode,
    super.localizationsDelegates,
    super.locale,
    super.fallbackLocale,
    super.supportedLocales,
    super.initialRoute,
    super.getPages,
    super.defaultTransition,
    super.builder,
    super.navigatorObservers,
  });

  @override
  Route<dynamic> generator(RouteSettings settings) {
    final redirect = PageRedirect(
      settings: settings,
      unknownRoute: unknownRoute,
    );
    while (redirect.needRecheck()) {}
    final match = (redirect.isUnknown
        ? redirect.unknownRoute
        : redirect.route)!;
    return MotionRoute<dynamic>(
      page: match.page,
      parameter: match.parameters,
      settings: redirect.settings,
      binding: match.binding,
      bindings: match.bindings,
      middlewares: match.middlewares,
    );
  }

  @override
  List<Route<dynamic>> initialRoutesGenerate(String name) => [
    generator(RouteSettings(name: name)),
  ];
}

class MotionRoute<T> extends GetPageRoute<T> {
  MotionRoute({
    required super.page,
    super.parameter,
    super.settings,
    super.binding,
    super.bindings,
    super.middlewares,
  });

  // Use only the leading edge. Horizontal lists and video gestures keep the
  // remaining area, and PopScope retains its fullscreen and unsaved-form veto.
  static bool Function() swipeEnabled = () => false;
  bool _dragging = false;

  void _finishDrag(bool commit) {
    if (!_dragging) return;
    _dragging = false;
    final nav = navigator;
    final ctrl = controller;
    if (nav == null || ctrl == null) return;
    if (isCurrent) {
      if (commit && popDisposition == RoutePopDisposition.pop) {
        nav.pop();
      } else {
        ctrl.forward();
      }
    }
    if (!ctrl.isAnimating) {
      nav.didStopUserGesture();
      return;
    }
    void finish(AnimationStatus status) {
      if (status != AnimationStatus.completed &&
          status != AnimationStatus.dismissed) {
        return;
      }
      ctrl.removeStatusListener(finish);
      if (nav.mounted) nav.didStopUserGesture();
    }

    ctrl.addStatusListener(finish);
  }

  Widget _withBackGesture(BuildContext context, Widget page) {
    final direction = Directionality.of(context) == TextDirection.rtl
        ? -1.0
        : 1.0;
    final width = MediaQuery.sizeOf(context).width;
    return Stack(
      fit: StackFit.expand,
      children: [
        page,
        if (!isFirst && swipeEnabled())
          PositionedDirectional(
            start: 0,
            top: 0,
            bottom: 0,
            width: 20,
            child: GestureDetector(
              excludeFromSemantics: true,
              behavior: HitTestBehavior.translucent,
              onHorizontalDragStart: (_) {
                if (!isCurrent ||
                    !popGestureEnabled ||
                    navigator!.userGestureInProgress) {
                  return;
                }
                _dragging = true;
                handleStartBackGesture(progress: 1);
              },
              onHorizontalDragUpdate: (details) {
                if (!_dragging || width <= 0) return;
                handleUpdateBackGestureProgress(
                  progress:
                      (animation!.value - direction * details.delta.dx / width)
                          .clamp(0, 1),
                );
              },
              onHorizontalDragCancel: () => _finishDrag(false),
              onHorizontalDragEnd: (details) {
                final speed = (details.primaryVelocity ?? 0) * direction;
                _finishDrag(
                  speed.abs() > 600 ? speed > 0 : animation!.value < .62,
                );
              },
            ),
          ),
      ],
    );
  }

  bool get _custom => Get.defaultTransition == Transition.native;
  bool get _cover {
    final args = settings.arguments;
    return settings.name?.split('?').first == '/videoV' &&
        args is Map &&
        args['coverFlight'] != null;
  }

  @override
  Duration get transitionDuration => _custom
      ? AppMotion.duration(_cover ? 450 : 380)
      : super.transitionDuration;
  @override
  Duration get reverseTransitionDuration =>
      _custom ? AppMotion.duration(300) : super.reverseTransitionDuration;

  @override
  bool canTransitionTo(TransitionRoute<dynamic> nextRoute) =>
      (_custom && nextRoute is MotionRoute && !nextRoute.fullscreenDialog) ||
      super.canTransitionTo(nextRoute);

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (AppMotion.reduced(context)) return _custom ? _withBackGesture(context, child) : child;
    if (!_custom) {
      return super.buildTransitions(
        context,
        animation,
        secondaryAnimation,
        child,
      );
    }
    if (_cover && AppMotion.style != MotionStyle.simple) {
      // Keep the destination rect stationary while the cover moves above it.
      return _withBackGesture(
        context,
        FadeTransition(
          opacity: animation.drive(CurveTween(curve: const Interval(0, .65))),
          child: child,
        ),
      );
    }
    return _withBackGesture(
      context,
      const MiuixFluidPageTransitionsBuilder().buildTransitions(
        this,
        context,
        animation,
        secondaryAnimation,
        child,
      ),
    );
  }
}
