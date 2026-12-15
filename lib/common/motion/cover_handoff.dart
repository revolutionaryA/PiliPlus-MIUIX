import 'dart:async';

import 'package:PiliPlus/common/motion/motion_policy.dart';
import 'package:flutter/widgets.dart';

/// Keep a single cover mounted while awaiting a real first video frame.
/// A failed or stalled renderer must eventually expose its normal controls
/// and error UI. A successful first frame is remembered across rebuilds.
class RevCoverHandoff extends StatefulWidget {
  const RevCoverHandoff({
    super.key,
    required this.image,
    required this.autoplay,
    required this.firstFrame,
    this.active = true,
    this.routeAnimation,
    this.wrap,
    this.timeout = const Duration(seconds: 10),
  });

  final Widget image;
  final bool autoplay;
  final Future<void>? firstFrame;
  final bool active;
  final Animation<double>? routeAnimation;

  /// Wrap an empty, full-size anchor. The poster remains its sibling so
  /// replacing a Hero placeholder never detaches the decoded image.
  final Widget Function(Widget child)? wrap;
  final Duration timeout;

  @override
  State<RevCoverHandoff> createState() => _RevCoverHandoffState();
}

enum _FrameState { waiting, rendered, failed, timedOut }

class _RevCoverHandoffState extends State<RevCoverHandoff> {
  Timer? _timer;
  Future<void>? _observed;
  int _generation = 0;
  _FrameState _frame = _FrameState.waiting;
  bool _entrySettled = true;

  @override
  void initState() {
    super.initState();
    _attachRoute();
    _restart();
  }

  void _attachRoute() {
    final animation = widget.routeAnimation;
    _entrySettled = animation == null ||
        animation.status == AnimationStatus.completed;
    animation?.addStatusListener(_routeStatusChanged);
  }

  void _routeStatusChanged(AnimationStatus status) {
    if (_entrySettled || status != AnimationStatus.completed) return;
    final animation = widget.routeAnimation;
    // Release the poster only after the completion frame, so a very fast
    // decoder cannot remove it while Navigator is handing off the Hero.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _entrySettled ||
          !identical(animation, widget.routeAnimation) ||
          animation?.status != AnimationStatus.completed) {
        return;
      }
      setState(() => _entrySettled = true);
    });
    // Status may change outside an active ticker (e.g. a direct jump).
    // Registering a post-frame callback alone does not schedule a frame.
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void _restart() {
    _timer?.cancel();
    _generation++;
    _observed = null;
    _frame = _FrameState.waiting;
    if (widget.autoplay) {
      _timer = Timer(widget.timeout, () {
        if (mounted && _frame == _FrameState.waiting) {
          setState(() => _frame = _FrameState.timedOut);
        }
      });
      _watchFrame();
    }
  }

  void _watchFrame() {
    final future = widget.firstFrame;
    if (future == null || identical(_observed, future)) return;
    _observed = future;
    final generation = ++_generation;
    future.then<void>(
      (_) => _finish(generation, _FrameState.rendered),
      onError: (Object error, StackTrace stack) => _finish(generation, _FrameState.failed),
    );
  }

  void _finish(int generation, _FrameState result) {
    if (!mounted || generation != _generation || !widget.autoplay) return;
    _timer?.cancel();
    setState(() => _frame = result);
  }

  @override
  void didUpdateWidget(covariant RevCoverHandoff oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.routeAnimation, widget.routeAnimation)) {
      oldWidget.routeAnimation?.removeStatusListener(_routeStatusChanged);
      _attachRoute();
    }
    final newAttempt = widget.autoplay && _frame != _FrameState.rendered &&
        widget.firstFrame != null &&
        _observed != null && !identical(widget.firstFrame, _observed);
    if (widget.autoplay != oldWidget.autoplay || newAttempt) {
      _restart();
    } else if (widget.autoplay && _frame == _FrameState.waiting) {
      _watchFrame();
    }
  }

  @override
  void dispose() {
    _generation++;
    widget.routeAnimation?.removeStatusListener(_routeStatusChanged);
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final show = widget.active &&
        (!widget.autoplay || !_entrySettled || _frame == _FrameState.waiting);
    final cover = AnimatedOpacity(
      key: const ValueKey('rev-cover-handoff-opacity'),
      opacity: show ? 1 : 0,
      // A stale poster must not fade over another episode or fullscreen.
      duration: show || !widget.active || _frame != _FrameState.rendered
          ? Duration.zero :
          RevMotionPolicy.of(context).duration(const Duration(milliseconds: 100)),
      curve: Curves.easeOutCubic,
      child: widget.image,
    );
    final wrap = widget.wrap;
    return IgnorePointer(
      child: wrap == null
          ? cover
          : Stack(
              fit: StackFit.expand,
              children: [cover, wrap(const SizedBox.expand())],
            ),
    );
  }
}
