import 'package:PiliPlus/common/widgets/progress_bar/audio_video_progress_bar.dart';
import 'package:PiliPlus/common/widgets/progress_bar/segment_progress_bar.dart';
import 'package:PiliPlus/pages/video/controller.dart';
import 'package:PiliPlus/plugin/pl_player/controller.dart';
import 'package:PiliPlus/plugin/pl_player/view/view.dart';
import 'package:PiliPlus/common/widgets/rev/rev_player.dart';
import 'package:PiliPlus/utils/feed_back.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class BottomControl extends StatelessWidget {
  const BottomControl({
    super.key,
    required this.isFullScreen,
    required this.toolbarAnimCtr,
    required this.controller,
    required this.buildBottomControl,
    required this.videoDetailController,
  });

  final bool isFullScreen;
  final AnimationController toolbarAnimCtr;
  final PlPlayerController controller;
  final ValueGetter<Widget> buildBottomControl;
  final VideoDetailController videoDetailController;

  void onDragStart(ThumbDragDetails duration) {
    feedBack();
    controller.onSeekStart(duration.seconds);
  }

  void onDragUpdate(ThumbDragDetails duration) {
    if (!controller.isFileSource && controller.showSeekPreview) {
      controller.updatePreviewIndex(duration.seconds);
      if (controller.hoverDx != null) {
        controller.hoverDx = duration.localPosition.dx;
      }
    }
    controller.seekPosition.value = duration.seconds;
  }

  void onSeek(int milliseconds) {
    controller
      ..hoverDx = null
      ..position.value = milliseconds ~/ 1000
      ..onSeekEnd()
      ..seekTo(Duration(milliseconds: milliseconds));
  }

  void _onHover(double dx, int seconds) {
    if (toolbarAnimCtr.isAnimating) return;
    if (controller.isSeeking.rawValue) return;
    controller
      ..hoverDx = dx
      ..seekPosition.value = seconds
      ..updatePreviewIndex(seconds);
  }

  void _onExit() {
    if (controller.isSeeking.rawValue || controller.hoverDx == null) {
      return;
    }
    controller
      ..hidePreview()
      ..hideTaskControls();
  }

  @override
  Widget build(BuildContext context) {
    const primary = Colors.white;
    final thumbGlowColor = primary.withAlpha(48);
    const bufferedBarColor = Color(0x80FFFFFF);

    final enableHover =
        PlatformUtils.isDesktop &&
        controller.showSeekPreview &&
        !controller.isFileSource;

    return Padding(
      padding: const .symmetric(horizontal: 12, vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
            child: AnimatedBuilder(
              animation: toolbarAnimCtr,
              builder: (context, child) => IgnorePointer(
                ignoring: toolbarAnimCtr.value <= .01,
                child: child,
              ),
              child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.bottomCenter,
                  children: [
                    Obx(
                      () => ProgressBar(
                        progress: controller.progress,
                        buffered: controller.buffered.value,
                        total: controller.duration.value,
                        progressBarColor: primary,
                        baseBarColor: const Color(0x3DFFFFFF),
                        bufferedBarColor: bufferedBarColor,
                        thumbColor: Colors.white,
                        thumbGlowColor: thumbGlowColor,
                        barHeight: 3.5,
                        thumbRadius: 5.0,
                        thumbGlowRadius: 16,
                        onDragStart: onDragStart,
                        onDragUpdate: onDragUpdate,
                        onSeek: onSeek,
                        onHover: enableHover ? _onHover : null,
                        onExit: enableHover ? _onExit : null,
                      ),
                    ),
                    if (controller.enableBlock &&
                        videoDetailController.segmentProgressList.isNotEmpty)
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 5.25,
                        child: SegmentProgressBar(
                          segments: videoDetailController.segmentProgressList,
                        ),
                      ),
                    if (controller.showViewPoints &&
                        videoDetailController.viewPointList.isNotEmpty &&
                        videoDetailController.showVP.value)
                      Padding(
                        padding: const .only(bottom: 8.75),
                        child: ViewPointSegmentProgressBar(
                          segments: videoDetailController.viewPointList,
                          onSeek: PlatformUtils.isDesktop
                              ? controller.seekTo
                              : null,
                        ),
                      ),
                    if (videoDetailController.showDmTrendChart.value)
                      if (videoDetailController.dmTrend.value?.dataOrNull
                          case final list?)
                        buildDmChart(primary, list, videoDetailController, 4.5),
                  ],
                ),
            ),
          ),
          RevPlayerPill(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: buildBottomControl(),
          ),
        ],
      ),
    );
  }
}
