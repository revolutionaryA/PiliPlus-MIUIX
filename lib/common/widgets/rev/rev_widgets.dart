import 'package:PiliPlus/common/motion/rev_motion.dart';
import 'package:PiliPlus/common/widgets/rev/rev_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:PiliPlus/common/widgets/rev/rev_tokens.dart';

/// Solid neutral surface. No shader, saveLayer, or backdrop capture.
class RevSurface extends StatelessWidget {
  const RevSurface({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final palette = RevPalette.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: RevTokens.surfaceCorners,
        border: Border.all(
          color: palette.outline,
          width: RevTokens.borderWidth,
        ),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

/// Reusable circular toolbar action with a full 48dp target.
class RevIconButton extends StatelessWidget {
  const RevIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = RevPalette.of(context);
    return RevPressFeedback(
      enabled: onPressed != null,
      child: Material(
        color: palette.surface,
        shape: CircleBorder(
          side: BorderSide(color: palette.outline, width: RevTokens.borderWidth),
        ),
        child: SizedBox.square(
          dimension: RevTokens.controlSize,
          child: IconButton(
            tooltip: label,
            onPressed: onPressed,
            icon: Icon(icon, size: RevTokens.iconSize),
            color: palette.text,
          ),
        ),
      ),
    );
  }
}

/// Top-of-feed search entry; route/focus ownership stays with the caller.
/// Not a fake TextField, and does not change existing search behavior.
class RevSearchTrigger extends StatelessWidget {
  const RevSearchTrigger({
    super.key,
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = RevPalette.of(context);
    return Semantics(
      button: true,
      child: Material(
        color: palette.surface,
        shape: StadiumBorder(
          side: BorderSide(color: palette.outline, width: RevTokens.borderWidth),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: RevTokens.controlSize),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                children: [
                  Icon(RevIcons.search, size: 21, color: palette.muted),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: palette.muted, fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Editable search surface; the owning page retains focus and query state.
class RevSearchField extends StatelessWidget {
  const RevSearchField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.hint,
    required this.onChanged,
    required this.onSubmit,
    required this.onClear,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String hint;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmit;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final palette = RevPalette.of(context);
    return Material(
      color: palette.surface,
      shape: StadiumBorder(side: BorderSide(color: palette.outline, width: RevTokens.borderWidth)),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: RevTokens.controlSize,
        child: Row(
          children: [
            const SizedBox(width: 12),
            Icon(RevIcons.search, size: 21, color: palette.muted),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                autofocus: true,
                focusNode: focusNode,
                controller: controller,
                textInputAction: TextInputAction.search,
                onChanged: onChanged,
                onSubmitted: (_) => onSubmit(),
                style: TextStyle(fontSize: 14, color: palette.text),
                decoration: InputDecoration(
                  filled: false,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  hintText: hint,
                  hintStyle: TextStyle(fontSize: 14, color: palette.muted),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
              ),
            ),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller,
              builder: (context, value, _) => value.text.isEmpty
                  ? const SizedBox(width: 12)
                  : IconButton(
                      tooltip: '清空搜索',
                      onPressed: onClear,
                      icon: Icon(RevIcons.close, size: 19, color: palette.muted),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Standard circular back action for non-player pages.
class RevBackButton extends StatelessWidget {
  const RevBackButton({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(4),
    child: RevIconButton(
      icon: RevIcons.back,
      label: '返回',
      onPressed: () => Navigator.maybePop(context),
    ),
  );
}
