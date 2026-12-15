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
    return Material(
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
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: Row(
                children: [
                  Icon(Icons.search_rounded, size: 21, color: palette.muted),
                  const SizedBox(width: 10),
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
