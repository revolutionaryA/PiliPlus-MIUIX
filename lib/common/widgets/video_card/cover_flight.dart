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

  Size? _thumbnailSize;

  Widget _thumbnail({bool shuttle = false}) {
    final image = NetworkImgLayer.adaptive(
      src: url, borderRadius: BorderRadius.zero, fadeInDuration: Duration.zero,
      // Never paint a loading tile over a ready poster or a playing frame.
      placeHolder: shuttle ? () => const SizedBox.expand() : null,
    );
    final size = _thumbnailSize;
    if (size == null || size.isEmpty || !size.isFinite) return image;
    return FittedBox(
      fit: BoxFit.cover,
      clipBehavior: Clip.hardEdge,
      child: SizedBox.fromSize(size: size, child: image),
    );
  }

  Widget wrap(Widget child) => Hero(
    tag: this,
    transitionOnUserGestures: true,
    placeholderBuilder: (_, size, _) => SizedBox.fromSize(size: size),
    createRectTween: (begin, end) => RectTween(begin: begin, end: end),
    flightShuttleBuilder: (_, animation, direction, from, to) {
      // Resolve the source size once. The shuttle scales the same decoded
      // thumbnail instead of changing its cache width on every flight frame.
      final source = direction == HeroFlightDirection.push ? from : to;
      final box = source.findRenderObject();
      final size = box is RenderBox && box.hasSize ? box.size : null;
      if (size != null && size.isFinite && !size.isEmpty) {
        _thumbnailSize = size;
      }
      return AnimatedBuilder(
        animation: animation,
        child: _thumbnail(shuttle: true),
        builder: (context, child) {
          // A matched flight owns its image until HeroController ends it.
          // Offstage source routes are normal during pop; rechecking their
          // live visibility here could erase the shuttle mid-animation.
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
      flight == null ? child : flight.wrap(LayoutBuilder(
        builder: (_, constraints) {
          final size = constraints.biggest;
          if (size.isFinite && !size.isEmpty) flight._thumbnailSize = size;
          return child;
        },
      ));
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
      child: RevCoverHandoff(
        key: ObjectKey(flight),
        active: active,
        autoplay: autoplay,
        firstFrame: firstFrame,
        routeAnimation: ModalRoute.of(context)?.animation,
        // Only the empty geometry anchor participates in Hero reparenting.
        // The real poster keeps its image stream and handoff opacity on pop.
        wrap: flight.wrap,
        image: SizedBox.expand(
          child: NetworkImgLayer.adaptive(
            src: flight.url,
            placeHolder: () => flight._thumbnail(),
            borderRadius: BorderRadius.zero,
            fadeInDuration: Duration.zero,
          ),
        ),
      ),
    ),
  );
}
