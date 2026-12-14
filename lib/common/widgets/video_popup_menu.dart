import 'package:PiliPlus/common/widgets/icon/custom_icons.dart';
import 'package:PiliPlus/common/widgets/image/image_save.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/miuix/miuix_widgets.dart';
import 'package:PiliPlus/http/user.dart';
import 'package:PiliPlus/http/video.dart';
import 'package:PiliPlus/models/home/rcmd/result.dart';
import 'package:PiliPlus/models/model_video.dart';
import 'package:PiliPlus/models_new/space/space_archive/item.dart';
import 'package:PiliPlus/pages/mine/controller.dart';
import 'package:PiliPlus/pages/search/widgets/search_text.dart';
import 'package:PiliPlus/pages/video/ai_conclusion/view.dart';
import 'package:PiliPlus/pages/video/introduction/ugc/controller.dart';
import 'package:PiliPlus/utils/accounts.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:PiliPlus/utils/utils.dart';
import 'package:flutter/services.dart';
import 'package:flutter_miuix/miuix.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:material_ui/material_ui.dart';

/// Opens a modern iOS-inspired frosted context action sheet for a video card,
/// triggered by long-press (mobile) or right-click (desktop) so feed cards stay
/// completely free of floating three-dot button clutter.
Future<void> showVideoActionSheet({
  required BuildContext context,
  required BaseSimpleVideoItemModel videoItem,
  VoidCallback? onRemove,
}) {
  HapticFeedback.mediumImpact();
  final miuix = MiuixTheme.of(context).colors;
  final bvid = videoItem.bvid;
  final hasBvid = bvid != null && bvid.isNotEmpty;
  final isAnonymity = MineController.anonymity.value;

  final primaryActions = <MiuixActionSheetItem>[
    if (hasBvid && Accounts.main.isLogin)
      MiuixActionSheetItem(
        title: '稍后再看',
        icon: Icons.watch_later_outlined,
        onTap: () => UserHttp.toViewLater(bvid: bvid),
      ),
    if (hasBvid)
      MiuixActionSheetItem(
        title: '复制 BV 号',
        subtitle: bvid,
        icon: CustomIcons.identifier_circle,
        onTap: () => Utils.copyText(bvid),
      ),
    if (videoItem.cover?.isNotEmpty == true)
      MiuixActionSheetItem(
        title: '保存封面',
        icon: Icons.image_outlined,
        onTap: () => imageSaveDialog(
          title: videoItem.title,
          cover: videoItem.cover,
          bvid: bvid,
        ),
      ),
    if (hasBvid && videoItem.cid != null && Pref.enableAi)
      MiuixActionSheetItem(
        title: 'AI 视频总结',
        icon: CustomIcons.ai_circle,
        onTap: () async {
          final res = await UgcIntroController.getAiConclusion(
            bvid,
            videoItem.cid!,
            videoItem.owner.mid,
          );
          if (res != null && context.mounted) {
            showDialog(
              context: context,
              builder: (context) => Dialog(
                child: Padding(
                  padding: const .symmetric(vertical: 14),
                  child: AiConclusionPanel.buildContent(
                    context,
                    Theme.of(context),
                    res,
                    tap: false,
                  ),
                ),
              ),
            );
          }
        },
      ),
    if (videoItem is! SpaceArchiveItem && videoItem.owner.mid != null)
      MiuixActionSheetItem(
        title: '访问 UP 主页',
        subtitle: videoItem.owner.name,
        icon: Icons.person_outline_rounded,
        onTap: () => Get.toNamed('/member?mid=${videoItem.owner.mid}'),
      ),
    MiuixActionSheetItem(
      title: isAnonymity ? '退出无痕浏览' : '开启无痕浏览',
      icon: isAnonymity ? MdiIcons.incognitoOff : MdiIcons.incognito,
      selected: isAnonymity,
      onTap: MineController.onChangeAnonymity,
    ),
  ];

  final secondaryActions = <MiuixActionSheetItem>[
    if (videoItem is! SpaceArchiveItem) ...[
      MiuixActionSheetItem(
        title: '不感兴趣',
        icon: Icons.thumb_down_off_alt_rounded,
        onTap: () => _handleDislike(context, videoItem, onRemove),
      ),
      if (videoItem.owner.mid != null)
        MiuixActionSheetItem(
          title: '拉黑：${videoItem.owner.name ?? '该 UP 主'}',
          icon: Icons.block_rounded,
          isDestructive: true,
          onTap: () => _handleBlockOwner(context, videoItem, onRemove),
        ),
    ],
  ];

  final header = Padding(
    padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
    child: Row(
      children: [
        if (videoItem.cover?.isNotEmpty == true) ...[
          NetworkImgLayer(
            width: 74,
            height: 46,
            src: videoItem.cover,
            borderRadius: const BorderRadius.all(Radius.circular(8)),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                videoItem.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                  color: miuix.onSurfaceContainer,
                ),
              ),
              if (videoItem.owner.name?.isNotEmpty == true) ...[
                const SizedBox(height: 3),
                Text(
                  videoItem.owner.name!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: miuix.onSurfaceVariantSummary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    ),
  );

  return showMiuixActionSheet(
    context: context,
    header: header,
    actions: primaryActions,
    secondaryActions: secondaryActions,
  );
}

void _handleDislike(
  BuildContext context,
  BaseSimpleVideoItemModel videoItem,
  VoidCallback? onRemove,
) {
  final rcmd = Accounts.get(.recommend);
  if (rcmd.accessKey == null || rcmd.accessKey == '') {
    SmartDialog.showToast(rcmd.isLogin ? '请退出账号后重新登录' : '账号未登录');
    return;
  }
  if (videoItem case final RcmdVideoItemAppModel item) {
    final tp = item.threePoint;
    if (tp == null) {
      SmartDialog.showToast('未能获取反馈选项');
      return;
    }
    if (tp.dislikeReasons == null && tp.feedbacks == null) {
      SmartDialog.showToast('未能获取反馈选项');
      return;
    }
    Widget actionButton(Reason? r, Reason? f) {
      return SearchText(
        text: r?.name ?? f?.name ?? '未知',
        onTap: (_) async {
          Get.back();
          SmartDialog.showLoading(msg: '正在提交');
          final res = await VideoHttp.feedDislike(
            reasonId: r?.id,
            feedbackId: f?.id,
            id: item.param!,
            goto: item.goto!,
          );
          SmartDialog.dismiss();
          if (res.isSuccess) {
            SmartDialog.showToast(r?.toast ?? f!.toast!);
            onRemove?.call();
          } else {
            res.toast();
          }
        },
      );
    }

    showDialog(
      context: context,
      builder: (context) {
        return MiuixDialogShell(
          title: '减少推荐',
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (tp.dislikeReasons != null) ...[
                  const Text('我不想看', style: TextStyle(fontSize: 13)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: tp.dislikeReasons!
                        .map((e) => actionButton(e, null))
                        .toList(),
                  ),
                ],
                if (tp.feedbacks != null) ...[
                  const SizedBox(height: 12),
                  const Text('反馈', style: TextStyle(fontSize: 13)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: tp.feedbacks!
                        .map((e) => actionButton(null, e))
                        .toList(),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            MiuixDialogSecondaryButton(
              text: '撤销上次',
              onPressed: () async {
                SmartDialog.showLoading(msg: '正在提交');
                final res = await VideoHttp.feedDislikeCancel(
                  id: item.param!,
                  goto: item.goto!,
                );
                SmartDialog.dismiss();
                SmartDialog.showToast(
                  res.isSuccess ? '已撤销' : res.toString(),
                );
                Get.back();
              },
            ),
            MiuixDialogPrimaryButton(text: '关闭', onPressed: Get.back),
          ],
        );
      },
    );
  } else {
    showDialog(
      context: context,
      builder: (context) => MiuixDialogShell(
        title: '减少推荐',
        summary: 'Web 端推荐暂不支持细粒度理由，可直接标记不喜欢。',
        actions: [
          MiuixDialogSecondaryButton(
            text: '撤销',
            onPressed: () async {
              Get.back();
              SmartDialog.showLoading(msg: '正在提交');
              final res = await VideoHttp.dislikeVideo(
                bvid: videoItem.bvid!,
                type: false,
              );
              SmartDialog.dismiss();
              SmartDialog.showToast(res.isSuccess ? '已撤销' : res.toString());
            },
          ),
          MiuixDialogPrimaryButton(
            text: '不感兴趣',
            onPressed: () async {
              Get.back();
              SmartDialog.showLoading(msg: '正在提交');
              final res = await VideoHttp.dislikeVideo(
                bvid: videoItem.bvid!,
                type: true,
              );
              SmartDialog.dismiss();
              if (res.isSuccess) {
                SmartDialog.showToast('已标记不感兴趣');
                onRemove?.call();
              } else {
                res.toast();
              }
            },
          ),
        ],
      ),
    );
  }
}

void _handleBlockOwner(
  BuildContext context,
  BaseSimpleVideoItemModel videoItem,
  VoidCallback? onRemove,
) {
  showDialog(
    context: context,
    builder: (context) {
      return MiuixDialogShell(
        title: '拉黑 UP 主',
        summary:
            '确定屏蔽 ${videoItem.owner.name}（${videoItem.owner.mid}）吗？\n可在「内容过滤与净化 › 黑名单管理」中随时解除。',
        actions: [
          MiuixDialogSecondaryButton(text: '取消', onPressed: Get.back),
          MiuixDialogSecondaryButton(
            text: '仅本地屏蔽',
            onPressed: () {
              Get.back();
              Pref.setBlackMid(videoItem.owner.mid!);
              onRemove?.call();
            },
          ),
          MiuixDialogPrimaryButton(
            text: '拉黑',
            isDestructive: true,
            onPressed: () async {
              Get.back();
              final res = await VideoHttp.relationMod(
                mid: videoItem.owner.mid!,
                act: 5,
                reSrc: 11,
              );
              if (res.isSuccess) {
                onRemove?.call();
              } else {
                res.toast();
              }
            },
          ),
        ],
      );
    },
  );
}

class VideoPopupMenu extends StatelessWidget {
  final double? iconSize;
  final double menuItemHeight;
  final BaseSimpleVideoItemModel videoItem;
  final VoidCallback? onRemove;

  const VideoPopupMenu({
    super.key,
    required this.iconSize,
    required this.videoItem,
    this.onRemove,
    this.menuItemHeight = 45,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      padding: EdgeInsets.zero,
      tooltip: '更多操作',
      icon: Icon(
        Icons.more_horiz_rounded,
        color: Theme.of(context).colorScheme.outline,
        size: iconSize,
      ),
      onPressed: () => showVideoActionSheet(
        context: context,
        videoItem: videoItem,
        onRemove: onRemove,
      ),
    );
  }
}
