import 'package:PiliPlus/common/motion/motion_policy.dart';
import 'package:PiliPlus/common/motion/motion_tokens.dart';
import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

enum RevSurfaceKind { dialog, actionSheet, playerPanel }

/// Route-owned physical progress. The same value drives the scrim, content,
/// and action-sheet drag; no entrance-only secondary ticker.
class RevSurfaceRoute<T> extends PopupRoute<T> {
  RevSurfaceRoute({
    required this.pageBuilder,
    required this.kind,
    required this.reduceMotion,
    this.dismissible = true,
    this.scrim = const Color(0x52000000),
    this.label = '关闭',
    super.settings,
  });

  final RoutePageBuilder pageBuilder;
  final RevSurfaceKind kind;
  final bool reduceMotion;
  final bool dismissible;
  final Color scrim;
  final String label;
  double? _releaseVelocity;
  bool _dragging = false;

  @override
  Color get barrierColor => _nested && scrim == const Color(0x52000000)
      ? const Color(0x24000000) : scrim;

  bool _nested = false;

  @override
  void didChangePrevious(Route<dynamic>? previousRoute) {
    super.didChangePrevious(previousRoute);
    final nested = previousRoute is RevSurfaceRoute;
    if (_nested != nested) {
      _nested = nested;
      changedInternalState();
    }
  }
  @override
  bool get barrierDismissible => dismissible;
  @override
  String get barrierLabel => label;
  @override
  Curve get barrierCurve => Curves.linear;

  @override
  Duration get transitionDuration => reduceMotion
      ? Duration.zero
      : kind == RevSurfaceKind.dialog
      ? const Duration(milliseconds: 250)
      : const Duration(milliseconds: 340);
  @override
  Duration get reverseTransitionDuration => reduceMotion
      ? Duration.zero
      : const Duration(milliseconds: 280);

  RevSpringSpec get _spec => kind == RevSurfaceKind.dialog
      ? RevMotionTokens.dialog
      : RevMotionTokens.sheet;

  @override
  Simulation? createSimulation({required bool forward}) {
    final ctrl = controller;
    if (reduceMotion || ctrl == null) {
      return super.createSimulation(forward: forward);
    }
    return ScrollSpringSimulation(
      _spec.description, ctrl.value, forward ? 1 : 0,
      _releaseVelocity ?? ctrl.velocity,
      tolerance: RevMotionTokens.tolerance,
    );
  }

  bool startDrag() {
    final ctrl = controller;
    if (ctrl == null || !isCurrent || reduceMotion ||
        !dismissible || ctrl.status != AnimationStatus.completed) {
      return false;
    }
    _dragging = true;
    ctrl.stop();
    return true;
  }

  void dragBy(double delta, double height) {
    if (!_dragging || height <= 0) return;
    final ctrl = controller!;
    // Do not hit dismissed while the route still owns the gesture.
    ctrl.value = (ctrl.value - delta / height).clamp(.02, 1.0).toDouble();
  }

  Future<void> finishDrag(double velocity, {bool cancel = false}) async {
    if (!_dragging) return;
    _dragging = false;
    final ctrl = controller;
    final nav = navigator;
    if (ctrl == null || nav == null || !isCurrent) return;
    final projected = ctrl.value + velocity * .12;
    if (!cancel && (velocity < -1.3 || (velocity < 1.3 && projected < .65))) {
      _releaseVelocity = velocity;
      try {
        await nav.maybePop();
      } finally {
        _releaseVelocity = null;
      }
      if (!isCurrent || !nav.mounted) return;
    }
    ctrl.animateWith(ScrollSpringSimulation(
      _spec.description, ctrl.value, 1, cancel ? 0 : velocity,
      tolerance: RevMotionTokens.tolerance,
    ));
  }

  @override
  Widget buildPage(BuildContext context, Animation<double> animation,
      Animation<double> secondaryAnimation) {
    Widget child = pageBuilder(context, animation, secondaryAnimation);
    if (kind == RevSurfaceKind.actionSheet) {
      child = _RevActionSheetHost(route: this, animation: animation, child: child);
    }
    return Semantics(scopesRoute: true, explicitChildNodes: true, child: child);
  }

  @override
  Widget buildTransitions(BuildContext context, Animation<double> animation,
      Animation<double> secondaryAnimation, Widget child) {
    if (reduceMotion || kind == RevSurfaceKind.actionSheet) return child;
    return RevSurfaceTransition(
      animation: animation, kind: kind, child: child,
    );
  }
}

/// Pure paint transformations; the page remains mounted at its final layout.
/// A player panel keeps the original orientation-specific placement.
class RevSurfaceTransition extends StatelessWidget {
  const RevSurfaceTransition({
    super.key, required this.animation, required this.kind, required this.child,
  });
  final Animation<double> animation;
  final RevSurfaceKind kind;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (RevMotionPolicy.of(context).reduceMotion) return child;
    final portrait = MediaQuery.isPortraitOf(context);
    return AnimatedBuilder(
      animation: animation, child: child,
      builder: (context, child) {
        final t = animation.value.clamp(0.0, 1.0).toDouble();
        return IgnorePointer(
          ignoring: t < .01,
          child: kind == RevSurfaceKind.dialog
              ? Opacity(
                  opacity: t,
                  child: Transform.scale(scale: .96 + .04 * t, child: child),
                )
              : FractionalTranslation(
                  translation: portrait || kind == RevSurfaceKind.actionSheet
                      ? Offset(0, 1 - t)
                      : Offset(1 - t, 0),
                  child: child,
                ),
        );
      },
    );
  }
}

/// The handle and the outer menu's leading overscroll share route progress.
/// Horizontal controls and nested lists retain their own gesture arenas.
class _RevActionSheetHost extends StatefulWidget {
  const _RevActionSheetHost({
    required this.route, required this.animation, required this.child,
  });
  final RevSurfaceRoute<dynamic> route;
  final Animation<double> animation;
  final Widget child;

  @override
  State<_RevActionSheetHost> createState() => _RevActionSheetHostState();
}

class _RevActionSheetHostState extends State<_RevActionSheetHost> {
  final _sheet = GlobalKey();
  double _height = 1;
  bool _drag = false;
  bool _pull = false;

  void _measure() {
    final box = _sheet.currentContext?.findRenderObject();
    _height = box is RenderBox && box.hasSize && box.size.height > 0
        ? box.size.height : 1;
  }

  bool _onScroll(ScrollNotification event) {
    if (event.depth != 0 || event.metrics.axisDirection != AxisDirection.down ||
        _drag || widget.route.reduceMotion) return false;
    if (event is OverscrollNotification &&
        event.dragDetails != null && event.overscroll < 0 &&
        event.metrics.extentBefore == 0) {
      if (!_pull) {
        _pull = widget.route.startDrag();
        if (_pull) _measure();
      }
      if (_pull) widget.route.dragBy(-event.overscroll, _height);
    } else if (_pull && event is ScrollUpdateNotification &&
        event.dragDetails != null && (event.scrollDelta ?? 0) > 0) {
      _endPull(cancel: true);
    } else if (event is ScrollEndNotification) {
      _endPull();
    }
    return false;
  }

  void _endPull({bool cancel = false}) {
    if (!_pull) return;
    _pull = false;
    widget.route.finishDrag(0, cancel: cancel);
  }

  @override
  Widget build(BuildContext context) {
    final handle = GestureDetector(
      key: const ValueKey('rev-sheet-drag-handle'),
      behavior: HitTestBehavior.opaque,
      onVerticalDragStart: (_) {
        _drag = widget.route.startDrag();
        _measure();
      },
      onVerticalDragUpdate: (details) {
        if (_drag) widget.route.dragBy(details.delta.dy, _height);
      },
      onVerticalDragEnd: (details) {
        if (!_drag) return;
        _drag = false;
        widget.route.finishDrag(
          (-(details.primaryVelocity ?? 0) / _height)
              .clamp(-8.0, 8.0).toDouble(),
        );
      },
      onVerticalDragCancel: () {
        if (!_drag) return;
        _drag = false;
        widget.route.finishDrag(0, cancel: true);
      },
      child: SizedBox(
        width: 96, height: 28,
        child: Center(child: Container(
          width: 34, height: 4,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .75),
            borderRadius: BorderRadius.circular(2),
          ),
        )),
      ),
    );
    final sheet = Column(
      key: _sheet,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!widget.route.reduceMotion) handle,
        Flexible(child: Listener(
          onPointerCancel: (_) => _endPull(cancel: true),
          onPointerUp: (_) => _endPull(),
          child: NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: widget.child,
          ),
        )),
      ],
    );
    return Align(
      alignment: Alignment.bottomCenter,
      child: RevSurfaceTransition(
        animation: widget.animation,
        kind: RevSurfaceKind.actionSheet,
        child: sheet,
      ),
    );
  }
}

/// Drop-in for the settings dialogs migrated in dev08.4. Preserve theme,
/// safe area, root navigator, barrier behavior and typed return value.
Future<T?> showRevDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  bool useRootNavigator = true,
  bool useSafeArea = true,
  Color? barrierColor,
  String? barrierLabel,
  RouteSettings? routeSettings,
}) {
  final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  return navigator.push<T>(RevSurfaceRoute<T>(
    kind: RevSurfaceKind.dialog,
    reduceMotion: RevMotionPolicy.of(context).reduceMotion,
    dismissible: barrierDismissible,
    scrim: barrierColor ?? const Color(0x66000000),
    label: barrierLabel ?? MaterialLocalizations.of(context).modalBarrierDismissLabel,
    settings: routeSettings,
    pageBuilder: (context, _, _) {
      final child = themes.wrap(Builder(builder: builder));
      return useSafeArea ? SafeArea(child: child) : child;
    },
  ));
}
