import 'dart:async';

import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/miuix/miuix_motion_system.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

/// One tag per mounted card, even for repeated recommendations of the same URL.
/// A route must not keep the originating list or its controller alive.
final class CoverFlight {
  CoverFlight._(BuildContext context, this.url)
    : _origin = WeakReference(context);
  final WeakReference<BuildContext> _origin;
  final String url;
  static final _tags = Expando<CoverFlight>();

  static CoverFlight? forCard(BuildContext context, String? url) {
    if (url == null ||
        url.isEmpty ||
        AppMotion.reduced(context) ||
        AppMotion.style == MotionStyle.simple ||
        Get.defaultTransition != Transition.native) {
      return null;
    }
    final previous = _tags[context];
    if (previous != null && previous.url == url) return previous;
    return _tags[context] = CoverFlight._(context, url);
  }

  bool get visible {
    final context = _origin.target;
    if (context == null || !context.mounted || _tags[context] != this) {
      return false;
    }
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return false;
    final rect = box.localToGlobal(Offset.zero) & box.size;
    return rect.overlaps(Offset.zero & MediaQuery.sizeOf(context));
  }

  Widget wrap(Widget child) => Hero(
    tag: this,
    transitionOnUserGestures: true,
    createRectTween: (begin, end) => RectTween(begin: begin, end: end),
    flightShuttleBuilder: (_, animation, direction, _, _) {
      return AnimatedBuilder(
        animation: animation,
        child: NetworkImgLayer.adaptive(
          src: url,
          borderRadius: BorderRadius.zero,
          fadeInDuration: Duration.zero,
        ),
        builder: (context, child) {
          if (direction == HeroFlightDirection.pop && !visible) {
            return const SizedBox.shrink();
          }
          final t = animation.value.clamp(0.0, 1.0);
          return ClipRRect(
            borderRadius: BorderRadius.circular(16 * (1 - t)),
            child: child,
          );
        },
      );
    },
    child: child,
  );

  static Widget source(CoverFlight? flight, Widget child) =>
      flight?.wrap(child) ?? child;
}

/// Keep only the image in the overlay. The actual video texture stays mounted.
class PlayerCover extends StatefulWidget {
  const PlayerCover({
    super.key,
    required this.flight,
    required this.firstFrame,
    required this.autoplay,
  });
  final CoverFlight flight;
  final Future<void>? firstFrame;
  final bool autoplay;

  @override
  State<PlayerCover> createState() => _PlayerCoverState();
}

class _PlayerCoverState extends State<PlayerCover> {
  Timer? _timeout;
  bool _expired = false;

  void _startTimeout() {
    _timeout?.cancel();
    _expired = false;
    if (widget.autoplay) {
      _timeout = Timer(const Duration(seconds: 10), () {
        if (mounted) setState(() => _expired = true);
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _startTimeout();
  }

  @override
  void didUpdateWidget(covariant PlayerCover oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.flight != widget.flight ||
        oldWidget.autoplay != widget.autoplay) {
      _startTimeout();
    }
  }

  @override
  void dispose() {
    _timeout?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: widget.flight.wrap(
      FutureBuilder<void>(
        future: widget.firstFrame,
        builder: (context, snapshot) {
          final show = widget.autoplay &&
              !_expired &&
              !snapshot.hasError &&
              snapshot.connectionState != ConnectionState.done;
          return AnimatedSwitcher(
            duration: AppMotion.duration(160),
            child: show
                ? SizedBox.expand(
                    child: NetworkImgLayer.adaptive(
                      src: widget.flight.url,
                      borderRadius: BorderRadius.zero,
                      fadeInDuration: Duration.zero,
                    ),
                  )
                : const SizedBox.expand(key: ValueKey('ready')),
          );
        },
      ),
    ),
  );
}
