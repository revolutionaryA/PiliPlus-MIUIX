import 'package:PiliPlus/common/motion/cover_handoff.dart';
import 'package:PiliPlus/common/motion/motion_policy.dart';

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

  // The source stays mounted and painted when a video page covers it.
  static Widget source(CoverFlight? flight, Widget child) => child;

  static Widget poster(String? url, {BoxFit fit = BoxFit.cover}) {
    final bounded = url != null && url.contains('.hdslb.com/') &&
        !url.contains('@') && !url.contains('?') ? '$url@960w.webp' : url;
    return NetworkImgLayer.adaptive(
      key: ValueKey(bounded),
      src: bounded,
      quality: 60,
      fit: fit,
      isCacheWidth: false,
      borderRadius: BorderRadius.zero,
      fadeInDuration: Duration.zero,
    );
  }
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
  Widget build(BuildContext context) => RevCoverHandoff(
    key: ObjectKey(flight),
    active: active,
    autoplay: autoplay,
    firstFrame: firstFrame,
    routeAnimation: ModalRoute.of(context)?.animation,
    image: SizedBox.expand(child: CoverFlight.poster(flight.url)),
  );
}
