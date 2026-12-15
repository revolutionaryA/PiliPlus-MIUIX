import 'package:PiliPlus/common/widgets/selection_text.dart';
import 'package:PiliPlus/common/widgets/view_safe_area.dart';
import 'package:flutter_miuix/miuix.dart';
import 'package:material_ui/material_ui.dart';

class HttpError extends StatelessWidget {
  const HttpError({
    super.key,
    this.isSliver = true,
    this.errMsg,
    this.emptyLabel = '暂无内容',
    this.emptyIcon = Icons.inbox_outlined,
    this.onReload,
    this.btnText,
    this.safeArea = true,
  });

  final bool isSliver;
  final String? errMsg;
  final String emptyLabel;
  final IconData emptyIcon;
  final VoidCallback? onReload;
  final String? btnText;
  final bool safeArea;

  @override
  Widget build(BuildContext context) {
    final miuix = MiuixTheme.of(context).colors;
    final child = Column(
      mainAxisSize: .min,
      mainAxisAlignment: .center,
      crossAxisAlignment: .center,
      children: [
        const SizedBox(height: 84),
        Icon(
          errMsg == null ? emptyIcon : Icons.cloud_off_outlined,
          size: 42,
          color: miuix.onSurfaceVariantSummary.withValues(alpha: .68),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const .symmetric(horizontal: 20, vertical: 6),
          child: SelectionText(
            errMsg ?? emptyLabel,
            textAlign: .center,
            style: TextStyle(
              fontSize: 15,
              color: miuix.onSurfaceVariantSummary,
            ),
          ),
        ),
        if (onReload != null && (errMsg != null || btnText != null)) ...[
          const SizedBox(height: 10),
          MiuixTextButton(
            btnText ?? '点击重试',
            onPressed: onReload,
            colors: MiuixButtonColors(
              color: miuix.tertiaryContainer,
              disabledColor: miuix.disabledSecondary,
              contentColor: miuix.onTertiaryContainer,
              disabledContentColor: miuix.disabledOnSecondary,
            ),
            cornerRadius: 16,
            minHeight: 42,
            insideMargin: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 10,
            ),
            textStyle: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
        if (safeArea) const ViewSafeArea.bottom(minBottom: 40),
      ],
    );

    return isSliver
        ? SliverToBoxAdapter(child: child)
        : SizedBox(width: double.infinity, child: child);
  }
}
