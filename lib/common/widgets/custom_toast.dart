import 'package:PiliPlus/common/widgets/view_safe_area.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:flutter_miuix/miuix.dart';
import 'package:material_ui/material_ui.dart';

class CustomToast extends StatelessWidget {
  const CustomToast(this.msg, {super.key});

  final String msg;

  static double toastOpacity = Pref.defaultToastOp;

  @override
  Widget build(BuildContext context) {
    final theme = MiuixTheme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bgColor = (isDark ? const Color(0xFF2E2E2E) : const Color(0xFF222222))
        .withValues(alpha: toastOpacity.clamp(0.72, 1.0));
    return ViewSafeArea.bottom(
      minBottom: 34,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: bgColor,
          shape: const MiuixSquircleBorder(cornerRadius: 22),
          shadows: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.16),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const .symmetric(horizontal: 18, vertical: 10),
          child: Text(
            msg,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

class LoadingWidget extends StatelessWidget {
  const LoadingWidget(this.msg, {super.key});

  ///loading msg
  final String msg;

  @override
  Widget build(BuildContext context) {
    final miuix = MiuixTheme.of(context).colors;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: miuix.background,
        shape: const MiuixSquircleBorder(cornerRadius: 22),
        shadows: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const .symmetric(horizontal: 28, vertical: 22),
        child: Column(
          spacing: 16,
          mainAxisSize: .min,
          children: [
            MiuixInfiniteProgressIndicator(
              color: miuix.primary,
              size: 26,
              strokeWidth: 2.5,
              orbitingDotSize: 3,
            ),
            Text(
              msg,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: miuix.onBackground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class NotifyWarning extends StatelessWidget {
  const NotifyWarning(this.msg, {super.key});

  final String msg;

  @override
  Widget build(BuildContext context) {
    final miuix = MiuixTheme.of(context).colors;
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: const MiuixSquircleBorder(cornerRadius: 16),
        color: miuix.background,
        shadows: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const .symmetric(horizontal: 20, vertical: 12),
        child: Column(
          spacing: 6,
          mainAxisSize: .min,
          children: [
            Icon(
              Icons.warning_amber_rounded,
              size: 22,
              color: miuix.error,
            ),
            Text(
              msg,
              style: TextStyle(
                fontSize: 14,
                color: miuix.onBackground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
