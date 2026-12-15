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
    this.timeout = const Duration(seconds: 10),
  });

  final Widget image;
  final bool autoplay;
  final Future<void>? firstFrame;
  final bool active;
  final Duration timeout;

  @override
  State<RevCoverHandoff> createState() => _RevCoverHandoffState();
}

class _RevCoverHandoffState extends State<RevCoverHandoff> {
  Timer? _timer;
  Future<void>? _observed;
  int _generation = 0;
  bool _ready = false;
  bool _expired = false;

  @override
  void initState() {
    super.initState();
    _restart();
  }

  void _restart() {
    _timer?.cancel();
    _generation++;
    _observed = null;
    _ready = false;
    _expired = false;
    if (widget.autoplay) {
      _timer = Timer(widget.timeout, () {
        if (mounted && !_ready) setState(() => _expired = true);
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
      (_) => _finish(generation),
      onError: (Object error, StackTrace stack) => _finish(generation),
    );
  }

  void _finish(int generation) {
    if (!mounted || generation != _generation || !widget.autoplay) return;
    _timer?.cancel();
    setState(() => _ready = true);
  }

  @override
  void didUpdateWidget(covariant RevCoverHandoff oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.autoplay != oldWidget.autoplay) {
      _restart();
    } else if (widget.autoplay && !_ready && !_expired) {
      _watchFrame();
    }
  }

  @override
  void dispose() {
    _generation++;
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final show = widget.active && (!widget.autoplay || (!_ready && !_expired));
    return IgnorePointer(
      child: AnimatedOpacity(
        key: const ValueKey('rev-cover-handoff-opacity'),
        opacity: show ? 1 : 0,
        // Appear immediately when a manual cover is required; only fade out.
        duration: show ? Duration.zero :
            RevMotionPolicy.of(context).duration(const Duration(milliseconds: 140)),
        curve: Curves.easeOutCubic,
        child: widget.image,
      ),
    );
  }
}
