import 'package:PiliPlus/common/widgets/rev/rev_tokens.dart';
import 'package:PiliPlus/utils/app_performance.dart';
import 'package:PiliPlus/common/assets.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/models/common/image_type.dart';
import 'package:PiliPlus/utils/extension/num_ext.dart';
import 'package:PiliPlus/utils/image_utils.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

class NetworkImgLayer extends StatelessWidget {
  const NetworkImgLayer({
    super.key,
    required this.src,
    required double this.width,
    required double this.height,
    this.type = .def,
    this.fadeInDuration = const Duration(milliseconds: 120),
    this.quality = 10,
    this.borderRadius = Style.mdRadius,
    this.placeHolder,
    this.fit = .cover,
    this.alignment = .center,
    this.isCacheWidth = true,
  });

  const NetworkImgLayer.adaptive({
    super.key,
    required this.src,
    this.type = .def,
    this.fadeInDuration = const Duration(milliseconds: 120),
    this.quality = 10,
    this.borderRadius = Style.mdRadius,
    this.placeHolder,
    this.fit = .cover,
    this.alignment = .center,
    this.isCacheWidth = true,
  }) : width = null,
       height = null;

  final String? src;
  final double? width;
  final double? height;
  final ImageType type;
  final Duration fadeInDuration;
  final int quality;
  final BorderRadius borderRadius;
  final ValueGetter<Widget?>? placeHolder;
  final BoxFit fit;
  final Alignment alignment;
  final bool isCacheWidth;

  static Color? reduceLuxColor = Pref.reduceLuxColor;
  static bool reduce = false;

  @override
  Widget build(BuildContext context) {
    final isEmote = type == .emote;
    final isAvatar = type == .avatar;
    if (src?.isNotEmpty == true) {
      Widget child = _buildImage(context, isEmote: isEmote, isAvatar: isAvatar);
      if (isEmote) {
        return child;
      } else if (isAvatar) {
        return ClipOval(child: child);
      } else {
        return ClipRRect(borderRadius: borderRadius, child: child);
      }
    } else {
      return placeHolder?.call() ??
          _placeholder(context, isEmote: isEmote, isAvatar: isAvatar);
    }
  }

  Widget _buildImage(
    BuildContext context, {
    required bool isEmote,
    required bool isAvatar,
  }) {
    return CachedNetworkImage(
      gaplessPlayback: isAvatar || isEmote,
      isCacheWidth: isCacheWidth,
      imageUrl: ImageUtils.thumbnailUrl(src, quality: quality),
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      fadeInDuration: AppPerformance.imageFade(
        fadeInDuration,
        reduceMotion: MediaQuery.maybeDisableAnimationsOf(context) ?? false,
      ),
      fadeInCurve: Curves.easeOutCubic,
      filterQuality: .low,
      placeholder: (_, _) => placeHolder?.call() ??
          _placeholder(context, isEmote: isEmote, isAvatar: isAvatar),
      errorBuilder: (_, _, _) =>
          _placeholder(context, isEmote: isEmote, isAvatar: isAvatar),
      colorBlendMode: reduce ? .modulate : null,
      color: reduce ? reduceLuxColor : null,
    );
  }

  Widget _placeholder(
    BuildContext context, {
    required bool isEmote,
    required bool isAvatar,
  }) {
    final surface = RevPalette.of(context).surface;
    return Container(
      width: width,
      height: height,
      clipBehavior: isEmote ? .none : .antiAlias,
      decoration: BoxDecoration(
        shape: isAvatar ? .circle : .rectangle,
        color: surface,
        borderRadius: isEmote || isAvatar ? null : borderRadius,
      ),
      child: isAvatar
          ? Image.asset(
              gaplessPlayback: true,
              Assets.avatarPlaceHolder,
              width: width,
              height: height,
              cacheWidth: width?.cacheSize(context),
              colorBlendMode: reduce ? .modulate : null,
              color: reduce ? reduceLuxColor : null,
            )
          : null,
    );
  }
}
