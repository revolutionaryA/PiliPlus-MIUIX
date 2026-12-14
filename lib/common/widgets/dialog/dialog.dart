import 'package:PiliPlus/common/widgets/miuix/miuix_widgets.dart';
import 'package:flutter_miuix/miuix.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

Future<bool> showConfirmDialog({
  required BuildContext context,
  required Widget title,
  Widget? content,
  // @Deprecated('use `bool result = await showConfirmDialog()` instead')
  VoidCallback? onConfirm,
}) async {
  return await showDialog<bool>(
        context: context,
        builder: (context) => MiuixDialogShell(
          titleWidget: title,
          content: content == null
              ? null
              : DefaultTextStyle.merge(
                  style: MiuixTheme.of(context).textStyles.body2.copyWith(
                    color: MiuixTheme.of(context).colors.onSurfaceSecondary,
                    height: 1.45,
                  ),
                  child: content,
                ),
          actions: [
            MiuixDialogSecondaryButton(
              text: '取消',
              onPressed: Get.back,
            ),
            MiuixDialogPrimaryButton(
              text: '确认',
              onPressed: () {
                Get.back(result: true);
                onConfirm?.call();
              },
            ),
          ],
        ),
      ) ??
      false;
}

void showPgcFollowDialog({
  required BuildContext context,
  required String type,
  required int followStatus,
  required ValueChanged<int> onUpdateStatus,
}) {
  showDialog(
    context: context,
    builder: (context) {
      final miuix = MiuixTheme.of(context).colors;
      return MiuixDialogShell(
        title: '追番状态',
        contentPadding: const EdgeInsets.only(top: 10),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ...const [
              (followStatus: 3, title: '看过'),
              (followStatus: 2, title: '在看'),
              (followStatus: 1, title: '想看'),
            ].map(
              (item) => MiuixRadioButtonPreference(
                title: '标记为 ${item.title}',
                selected: followStatus == item.followStatus,
                radioButtonLocation: MiuixRadioButtonLocation.end,
                insideMargin: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 12,
                ),
                onClick: () {
                  Get.back();
                  onUpdateStatus(item.followStatus);
                },
              ),
            ),
            MiuixHorizontalDivider(
              thickness: 0.6,
              color: miuix.dividerLine.withValues(alpha: 0.65),
            ),
            MiuixBasicComponent(
              title: '取消$type',
              titleColor: MiuixBasicComponentColors(
                color: miuix.error,
                disabledColor: miuix.error.withValues(alpha: 0.4),
              ),
              insideMargin: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 12,
              ),
              onClick: () {
                Get.back();
                onUpdateStatus(-1);
              },
            ),
          ],
        ),
        actions: [
          MiuixDialogSecondaryButton(
            text: '取消',
            onPressed: Get.back,
          ),
        ],
      );
    },
  );
}
