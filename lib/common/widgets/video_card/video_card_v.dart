import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/badge.dart';
import 'package:PiliPlus/common/widgets/image/image_save.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/video_popup_menu.dart';
import 'package:PiliPlus/http/search.dart';
import 'package:PiliPlus/models/home/rcmd/result.dart';
import 'package:PiliPlus/models/model_rec_video_item.dart';
import 'package:PiliPlus/models_new/video/video_detail/dimension.dart';
import 'package:PiliPlus/utils/app_scheme.dart';
import 'package:PiliPlus/utils/date_utils.dart';
import 'package:PiliPlus/utils/duration_utils.dart';
import 'package:PiliPlus/utils/extension/dimension_ext.dart';
import 'package:PiliPlus/utils/id_utils.dart';
import 'package:PiliPlus/utils/num_utils.dart';
import 'package:PiliPlus/utils/page_utils.dart';
import 'package:flutter_miuix/miuix.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

// 视频卡片 - 极简垂直布局（封面底角融入播放量/时长，卡片下方仅留标题与作者）
class VideoCardV extends StatelessWidget {
  final BaseRcmdVideoItemModel videoItem;
  final VoidCallback? onRemove;

  const VideoCardV({
    super.key,
    required this.videoItem,
    this.onRemove,
  });

  Future<void> onPushDetail() async {
    switch (videoItem.goto) {
      case 'bangumi':
        PageUtils.viewPgc(epId: videoItem.param!);
        break;
      case 'av':
        var bvid = videoItem.bvid ?? IdUtils.av2bv(videoItem.aid!);
        var cid = videoItem.cid;
        bool isVertical = false;
        Dimension? dimension;
        if (videoItem is RcmdVideoItemAppModel) {
          if (videoItem.uri case final uri?) {
            isVertical = uri.isVerticalFromUri;
          }
        }
        if (cid == null) {
          if (await SearchHttp.ab2cWithDimension(aid: videoItem.aid, bvid: bvid)
              case final res?) {
            cid = res.cid;
            dimension = res.dimension;
          }
        }
        if (cid != null) {
          PageUtils.toVideoPage(
            aid: videoItem.aid,
            bvid: bvid,
            cid: cid,
            cover: videoItem.cover,
            title: videoItem.title,
            isVertical: isVertical,
            dimension: dimension,
          );
        }
        break;
      case 'picture':
        try {
          PiliScheme.routePushFromUrl(videoItem.uri!);
        } catch (err) {
          SmartDialog.showToast(err.toString());
        }
        break;
      default:
        if (videoItem.uri?.isNotEmpty == true) {
          PiliScheme.routePushFromUrl(videoItem.uri!);
        }
    }
  }

  static final shortFormat = DateFormat('M-d');
  static final longFormat = DateFormat('yy-M-d');

  @override
  Widget build(BuildContext context) {
    void onLongPress() {
      if (videoItem.goto == 'av') {
        showVideoActionSheet(
          context: context,
          videoItem: videoItem,
          onRemove: onRemove,
        );
      } else {
        imageSaveDialog(
          title: videoItem.title,
          cover: videoItem.cover,
          bvid: videoItem.bvid,
        );
      }
    }

    final viewCount = videoItem.stat.view;
    final hasDuration = videoItem.duration > 0;
    final showScrim = (viewCount != null && viewCount > 0) || hasDuration;

    final isDark = MiuixTheme.of(context).brightness == Brightness.dark;
    Widget card = MiuixCard(
      cornerRadius: 14,
      onPressed: onPushDetail,
      onLongPress: onLongPress,
      feedbackType: MiuixPressFeedbackType.sink,
      sinkAmount: 0.968,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.all(Radius.circular(14)),
          border: isDark
              ? Border.all(
                  color: Colors.white.withValues(alpha: 0.055),
                  width: 0.5,
                )
              : null,
        ),
        child: Column(
          crossAxisAlignment: .start,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: Style.aspectRatio,
                  child: NetworkImgLayer.adaptive(
                    src: videoItem.cover,
                    borderRadius: const .vertical(top: .circular(14)),
                  ),
                ),
                if (showScrim)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Color(0x99000000)],
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(7, 14, 7, 5),
                        child: Row(
                          children: [
                            if (viewCount != null && viewCount > 0) ...[
                              const Icon(
                                Icons.play_arrow_rounded,
                                size: 13,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                NumUtils.numFormat(viewCount),
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white,
                                  height: 1,
                                ),
                              ),
                            ],
                            const Spacer(),
                            if (hasDuration)
                              Text(
                                DurationUtils.formatDuration(videoItem.duration),
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white,
                                  height: 1,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            content(context),
          ],
        ),
      ),
    );
    return RepaintBoundary(child: card);
  }

  Widget content(BuildContext context) {
    final miuix = MiuixTheme.of(context).colors;
    final dateText = videoItem is RcmdVideoItemModel
        ? DateFormatUtils.dateFormat(
            videoItem.pubdate,
            short: shortFormat,
            long: longFormat,
          )
        : '';
    final ownerText = dateText.isNotEmpty
        ? '${videoItem.owner.name} · $dateText'
        : videoItem.owner.name.toString();

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(9, 7, 9, 7),
        child: Column(
          crossAxisAlignment: .start,
          children: [
            Expanded(
              child: Text(
                videoItem.title,
                maxLines: 2,
                overflow: .ellipsis,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.3,
                  fontWeight: FontWeight.w500,
                  color: miuix.onSurfaceContainer,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              spacing: 4,
              children: [
                if (videoItem.goto == 'bangumi')
                  PBadge(
                    text: videoItem.pgcBadge,
                    isStack: false,
                    size: .small,
                    type: .line_primary,
                    fontSize: 9,
                  )
                else if (videoItem.goto == 'picture')
                  const PBadge(
                    text: '动态',
                    isStack: false,
                    size: .small,
                    type: .line_primary,
                    fontSize: 9,
                  )
                else if (videoItem.isFollowed)
                  const PBadge(
                    text: '已关注',
                    isStack: false,
                    size: .small,
                    type: .secondary,
                  ),
                Expanded(
                  child: Text(
                    ownerText,
                    maxLines: 1,
                    overflow: .ellipsis,
                    semanticsLabel: 'UP：${videoItem.owner.name}',
                    style: TextStyle(
                      fontSize: 11.5,
                      height: 1.2,
                      color: miuix.onSurfaceVariantSummary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
