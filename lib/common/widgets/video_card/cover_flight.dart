import 'package:PiliPlus/common/motion/cover_handoff.dart';
import 'package:PiliPlus/common/motion/motion_policy.dart';
import 'package:PiliPlus/common/widgets/rev/rev_tokens.dart';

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
        !RevMotionPolicy.of(context).heroFlight ||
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

  Widget wrap(Widget child, {bool destination = false}) => Hero(
    tag: this,
    transitionOnUserGestures: true,
    // The destination's placeholder masks the live video texture for the
    // entire Hero flight. The source retains its normal layout but no image.
    placeholderBuilder: (_, size, child) => SizedBox.fromSize(
      size: size,
      child: destination ? const ColoredBox(color: Colors.black) : null,
    ),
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
            borderRadius: BorderRadius.circular(RevTokens.thumbnailRadius * (1 - t)),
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

/// One destination cover for both manual playback and first-frame handoff.
/// The live player stays behind it; do not add a second image to manual UI.
class PlayerCover extends StatelessWidget {
  const PlayerCover({
    super.key,
    required this.flight,
    required this.firstFrame,
    required this.autoplay,
    this.active = true,
  });

  final CoverFlight flight;
  final Future<void>? firstFrame;
  final bool autoplay;
  final bool active;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: HeroMode(
      enabled: active && RevMotionPolicy.of(context).heroFlight,
      child: flight.wrap(
        RevCoverHandoff(
          key: ObjectKey(flight),
          active: active,
          autoplay: autoplay,
          firstFrame: firstFrame,
          image: SizedBox.expand(
            child: NetworkImgLayer.adaptive(
              src: flight.url,
              borderRadius: BorderRadius.zero,
              fadeInDuration: Duration.zero,
            ),
          ),
        ),
        destination: true,
      ),
    ),
  );
}
