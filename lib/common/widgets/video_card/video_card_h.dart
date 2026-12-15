import 'package:PiliPlus/common/widgets/rev/rev_tokens.dart';
import 'package:PiliPlus/common/widgets/rev/rev_media.dart';
import 'package:PiliPlus/common/widgets/video_card/cover_flight.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/badge.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/progress_bar/video_progress_indicator.dart';
import 'package:PiliPlus/common/widgets/stat/stat.dart';
import 'package:PiliPlus/common/widgets/video_popup_menu.dart';
import 'package:PiliPlus/http/search.dart';
import 'package:PiliPlus/models/horizontal_video_model.dart';
import 'package:PiliPlus/models_new/video/video_detail/dimension.dart';
import 'package:PiliPlus/utils/date_utils.dart';
import 'package:PiliPlus/utils/duration_utils.dart';
import 'package:PiliPlus/utils/page_utils.dart';
import 'package:flutter_miuix/miuix.dart';
import 'package:material_ui/material_ui.dart';

// 视频卡片 - 水平布局
class VideoCardH extends StatelessWidget {
  const VideoCardH({
    super.key,
    required this.videoItem,
    this.onTap,
    this.onViewLater,
    this.onRemove,
  });
  final HorizontalVideoModel videoItem;
  final VoidCallback? onTap;
  final ValueChanged<int>? onViewLater;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final flight = CoverFlight.forCard(context, videoItem.cover);
    final miuix = MiuixTheme.of(context).colors;
    final progress = videoItem.progress;
    void onLongPress() => showVideoActionSheet(
      context: context,
      videoItem: videoItem,
      onRemove: onRemove,
    );
    final card = RevMediaSurface(
      onTap: onTap ?? () => pushVideoH(videoItem, flight: flight),
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
        crossAxisAlignment: .start,
        children: [
          Stack(
            clipBehavior: .none,
            children: [
              CoverFlight.source(
                flight,
                NetworkImgLayer(
                  width: 144,
                  height: 90,
                  src: videoItem.cover,
                  borderRadius: RevTokens.coverCorners,
                ),
              ),
              if (videoItem.badge case final badge?)
                PBadge(
                  text: badge,
                  top: 5.0,
                  right: 5.0,
                  type: switch (badge) {
                    '充电专属' => .error,
                    _ => .primary,
                  },
                ),
              if (progress != null && progress != 0) ...[
                PBadge(
                  text: progress == -1
                      ? '已看完'
                      : '${DurationUtils.formatDuration(progress)}/${DurationUtils.formatDuration(videoItem.duration)}',
                  right: 5,
                  bottom: 7,
                  type: .gray,
                ),
                Positioned(
                  left: 0,
                  bottom: 0,
                  right: 0,
                  child: VideoProgressIndicator(
                    color: miuix.primary,
                    backgroundColor: miuix.secondaryContainer,
                    progress: progress == -1
                        ? 1
                        : progress / videoItem.duration,
                  ),
                ),
              ] else if (videoItem.duration > 0)
                PBadge(
                  text: DurationUtils.formatDuration(
                    videoItem.duration,
                  ),
                  right: 5.0,
                  bottom: 5.0,
                  type: .gray,
                ),
            ],
          ),
          const SizedBox(width: 10),
          content(context, miuix),
        ],
        ),
      ),
    );
    return RepaintBoundary(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Style.safeSpace,
          vertical: 4,
        ),
        child: card,
      ),
    );
  }

  Widget content(BuildContext context, MiuixColors miuix) {
    String pubdate = DateFormatUtils.dateFormat(videoItem.pubdate!);
    if (pubdate != '') pubdate += '  ';
    return Expanded(
      child: Column(
        crossAxisAlignment: .start,
        children: [
          if (videoItem.titleList?.isNotEmpty == true)
            Flexible(
              child: Text.rich(
                overflow: .ellipsis,
                maxLines: 2,
                TextSpan(
                  children: videoItem.titleList!
                      .map(
                        (e) => TextSpan(
                          text: e.text,
                          style: RevMediaText.title(context).copyWith(color: e.isEm ? miuix.primary : null),
                        ),
                      )
                      .toList(),
                ),
              ),
            )
          else
            Flexible(
              child: Text(
                videoItem.title,
                textAlign: .start,
                style: RevMediaText.title(context),
                maxLines: 2,
                overflow: .ellipsis,
              ),
            ),
          const SizedBox(height: 4),
          Text(
            "$pubdate${videoItem.owner.name}",
            maxLines: 1,
            style: RevMediaText.meta(context).copyWith(overflow: TextOverflow.ellipsis),
          ),
          if (videoItem.isLive != true) ...[
            const SizedBox(height: 3),
            Row(
              spacing: 8,
              children: [
                StatWidget(
                  type: .play,
                  value: videoItem.stat.view,
                ),
                StatWidget(
                  type: .danmaku,
                  value: videoItem.stat.danmu,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

Future<void> pushVideoH(
  HorizontalVideoModel videoItem, {
  CoverFlight? flight,
}) async {
  if (videoItem.isPugv ?? false) {
    PageUtils.viewPugv(seasonId: videoItem.seasonId);
    return;
  }

  if (videoItem.isLive ?? false) {
    if (videoItem.roomId case final roomId?) {
      PageUtils.toLiveRoom(roomId);
    }
    return;
  }

  if (videoItem.redirectUrl?.isNotEmpty == true &&
      PageUtils.viewPgcFromUri(videoItem.redirectUrl!)) {
    return;
  }

  int? cid = videoItem.cid;
  Dimension? dimension = videoItem.dimension;
  if (cid == null) {
    if (await SearchHttp.ab2cWithDimension(
          aid: videoItem.aid,
          bvid: videoItem.bvid,
        )
        case final res?) {
      cid = res.cid;
      dimension = res.dimension;
    }
  }
  if (cid != null) {
    PageUtils.toVideoPage(
      coverFlight: flight,
      bvid: videoItem.bvid,
      cid: cid,
      cover: videoItem.cover,
      title: videoItem.title,
      dimension: dimension,
    );
  }
}
