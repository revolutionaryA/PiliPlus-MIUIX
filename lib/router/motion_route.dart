import 'package:PiliPlus/common/motion/cover_transition.dart';
import 'package:PiliPlus/common/widgets/video_card/cover_flight.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:PiliPlus/common/motion/motion_policy.dart';
import 'package:PiliPlus/common/motion/motion_tokens.dart';
import 'package:PiliPlus/common/motion/route_transition.dart';
import 'package:flutter/physics.dart';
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
  double? _releaseVelocity;

  void _finishDrag(bool commit, {double velocity = 0}) {
    if (!_dragging) return;
    _dragging = false;
    final nav = navigator;
    final ctrl = controller;
    if (nav == null || ctrl == null) return;
    if (isCurrent) {
      if (commit && popDisposition == RoutePopDisposition.pop) {
        _releaseVelocity = velocity;
        try {
          nav.pop();
        } finally {
          _releaseVelocity = null;
        }
        // A local history entry may consume the pop without removing the route.
        if (isCurrent && !ctrl.isAnimating) {
          _restoreAfterDrag(ctrl, velocity);
        }
      } else {
        _restoreAfterDrag(ctrl, velocity);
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

  void _restoreAfterDrag(AnimationController ctrl, double velocity) {
    if (_reduced) {
      ctrl.value = 1;
    } else if (_fluid) {
      ctrl.animateWith(ScrollSpringSimulation(
        RevMotionTokens.back.description,
        ctrl.value, 1, velocity,
        tolerance: RevMotionTokens.tolerance,
      ));
    } else {
      ctrl.forward();
    }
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
            width: 24,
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
                  RevBackDecision.commit(animation!.value, speed, width),
                  velocity: width > 0 ? (-speed / width).clamp(-8.0, 8.0).toDouble() : 0,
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
        args['coverFlight'] is CoverFlight;
  }

  bool get _fluid => _custom &&
      AppMotion.style != MotionStyle.simple && !fullscreenDialog;

  bool get _reduced {
    final context = navigator?.context;
    return context != null && RevMotionPolicy.of(context).reduceMotion;
  }

  // Keep GetX/Navigator route lifetime and Hero coordination. Flutter owns
  // forward/reverse animation status and final disposal.
  @override
  Simulation? createSimulation({required bool forward}) {
    final ctrl = controller;
    if (!_fluid || _reduced || ctrl == null) {
      return super.createSimulation(forward: forward);
    }
    final spec = _cover
        ? RevMotionTokens.hero
        : _releaseVelocity != null
        ? RevMotionTokens.back
        : RevMotionTokens.page;
    return ScrollSpringSimulation(
      spec.description,
      ctrl.value,
      forward ? 1 : 0,
      _releaseVelocity ?? ctrl.velocity,
      tolerance: RevMotionTokens.tolerance,
    );
  }

  @override
  Duration get transitionDuration => _custom
      ? AppMotion.duration(_cover ? 450 : 380)
      : super.transitionDuration;
  @override
  Duration get reverseTransitionDuration =>
      _custom ? AppMotion.duration(300) : super.reverseTransitionDuration;

  @override
  bool canTransitionTo(TransitionRoute<dynamic> nextRoute) {
    // Keep the source card or search field stationary during a shared flight.
    // HeroController still owns the overlay and matches its unique tag.
    if (nextRoute is MotionRoute && nextRoute._custom &&
        (nextRoute._cover || nextRoute.settings.name?.split('?').first == '/search') &&
        AppMotion.style != MotionStyle.simple) {
      return false;
    }
    return (_custom && nextRoute is MotionRoute && !nextRoute.fullscreenDialog) ||
        super.canTransitionTo(nextRoute);
  }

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
      // A single opaque paint boundary replaces the old two-stage fade.
      // It also works when no matching source Hero remains on the stack.
      return _withBackGesture(
        context,
        RevCoverRouteTransition(
          animation: animation,
          surface: Pref.darkVideoPage
              ? Colors.black : Theme.of(context).colorScheme.surface,
          child: child,
        ),
      );
    }
    if (_fluid) {
      return _withBackGesture(
        context,
        RevRouteTransition(
          animation: animation,
          secondaryAnimation: secondaryAnimation,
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
