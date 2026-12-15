import 'package:PiliPlus/common/widgets/rev/rev_widgets.dart';
import 'package:PiliPlus/common/widgets/rev/rev_tokens.dart';
import 'package:PiliPlus/common/widgets/selection_text.dart';
import 'package:PiliPlus/common/widgets/view_safe_area.dart';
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
    final palette = RevPalette.of(context);
    final child = Column(
      mainAxisSize: .min,
      mainAxisAlignment: .center,
      crossAxisAlignment: .center,
      children: [
        const SizedBox(height: 84),
        RevSurface(
          padding: const EdgeInsets.all(14),
          child: Icon(
            errMsg == null ? emptyIcon : Icons.cloud_off_outlined,
            size: 32,
            color: palette.muted,
          ),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const .symmetric(horizontal: 20, vertical: 6),
          child: SelectionText(
            errMsg ?? emptyLabel,
            textAlign: .center,
            style: TextStyle(
              fontSize: 15,
              color: palette.muted,
            ),
          ),
        ),
        if (onReload != null && (errMsg != null || btnText != null)) ...[
          const SizedBox(height: 10),
          TextButton(
            onPressed: onReload,
            style: TextButton.styleFrom(
              backgroundColor: palette.surface,
              foregroundColor: palette.text,
              minimumSize: const Size(88, 48),
              shape: const StadiumBorder(),
            ),
            child: Text(btnText ?? '点击重试'),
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
