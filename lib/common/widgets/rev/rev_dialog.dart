import 'package:PiliPlus/common/motion/press_feedback.dart';
import 'package:PiliPlus/common/widgets/rev/rev_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Neutral dialogs shared by settings and legacy compatibility callers.
class RevDialogShell extends StatelessWidget {
  const RevDialogShell({
    super.key,
    this.title,
    this.titleWidget,
    this.summary,
    this.content,
    this.contentPadding = const EdgeInsets.only(top: 12),
    this.actions,
    this.maxWidth = 380,
  });

  final String? title;
  final Widget? titleWidget;
  final String? summary;
  final Widget? content;
  final EdgeInsetsGeometry contentPadding;
  final List<Widget>? actions;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final palette = RevPalette.of(context);
    return Dialog(
      backgroundColor: palette.surface,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(Radius.circular(28)),
        side: BorderSide(color: palette.outline, width: RevTokens.borderWidth),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (title != null)
                Text(title!, textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500, color: palette.text))
              else if (titleWidget != null)
                DefaultTextStyle.merge(textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500, color: palette.text),
                  child: titleWidget!),
              if (summary != null) ...[
                const SizedBox(height: 8),
                Text(summary!, textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, height: 1.4, color: palette.muted)),
              ],
              if (content != null)
                Flexible(child: Padding(padding: contentPadding, child: content)),
              if (actions != null && actions!.isNotEmpty) ...[
                const SizedBox(height: 18),
                Row(children: [
                  for (var i = 0; i < actions!.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(child: actions![i]),
                  ],
                ]),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Primary filled button for dialogs and forms.
class RevDialogPrimaryButton extends StatelessWidget {
  const RevDialogPrimaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isDestructive = false,
  });

  final String text;
  final VoidCallback? onPressed;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final palette = RevPalette.of(context);
    final scheme = Theme.of(context).colorScheme;
    return RevPressFeedback(
      enabled: onPressed != null,
      child: FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: isDestructive ? scheme.error : palette.text,
        foregroundColor: isDestructive ? scheme.onError : palette.background,
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        shape: const StadiumBorder(),
      ),
      child: Text(text, textAlign: TextAlign.center),
      ),
    );
  }
}

/// Secondary neutral button for dialogs and forms.
class RevDialogSecondaryButton extends StatelessWidget {
  const RevDialogSecondaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.textColor,
  });

  final String text;
  final VoidCallback? onPressed;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    final palette = RevPalette.of(context);
    return RevPressFeedback(
      enabled: onPressed != null,
      child: OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: textColor ?? palette.text,
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        side: BorderSide(color: palette.outline),
        shape: const StadiumBorder(),
      ),
      child: Text(text, textAlign: TextAlign.center),
      ),
    );
  }
}


/// Selection row for immediate or confirmed choices. The enclosing dialog owns
/// the value; this widget has no state or persistence responsibilities.
class RevChoiceRow extends StatelessWidget {
  const RevChoiceRow({super.key, required this.title, required this.selected,
    required this.onTap, this.subtitle, this.multiple = false});

  final String title;
  final bool selected;
  final VoidCallback onTap;
  final Widget? subtitle;
  final bool multiple;

  @override
  Widget build(BuildContext context) {
    final palette = RevPalette.of(context);
    final primary = ColorScheme.of(context).primary;
    return Semantics(
      checked: selected,
      inMutuallyExclusiveGroup: !multiple,
      child: InkWell(
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            child: Row(
              children: [
                Expanded(child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(fontSize: 15, color: palette.text)),
                    if (subtitle != null) ...[
                      const SizedBox(height: 3),
                      DefaultTextStyle.merge(
                        style: TextStyle(fontSize: 12, color: palette.muted),
                        child: subtitle!,
                      ),
                    ],
                  ],
                )),
                const SizedBox(width: 10),
                Icon(
                  multiple
                    ? (selected ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded)
                    : (selected ? Icons.radio_button_checked : Icons.radio_button_unchecked),
                  size: 23,
                  color: selected ? primary : palette.muted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
