import 'package:PiliPlus/common/widgets/rev/rev_tokens.dart';
import 'package:PiliPlus/common/motion/rev_motion.dart';
import 'package:PiliPlus/pages/video/introduction/ugc/widgets/triple_widget.dart';
import 'package:PiliPlus/utils/extension/theme_ext.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';

enum RevActionEffect { like, coin, favorite }

class ActionItem extends StatelessWidget {
  const ActionItem({
    super.key,
    required this.icon,
    this.selectIcon,
    this.effect,
    this.onTap,
    this.onLongPress,
    this.text,
    this.selectStatus = false,
    this.semanticsLabel,
    this.expand = true,
    this.animation,
    this.onStartTriple,
    this.onCancelTriple,
  }) : assert(!selectStatus || selectIcon != null),
       _isThumbsUp = onStartTriple != null;

  final Icon icon;
  final Icon? selectIcon;
  final RevActionEffect? effect;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final String? text;
  final bool selectStatus;
  final String? semanticsLabel;
  final bool expand;
  final Animation<double>? animation;
  final VoidCallback? onStartTriple;
  final void Function([bool])? onCancelTriple;
  final bool _isThumbsUp;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    late final primary = !expand && colorScheme.isLight
        ? colorScheme.inversePrimary
        : colorScheme.primary;
    Widget child = Icon(
      selectStatus ? selectIcon!.icon! : icon.icon,
      size: 20,
      color: selectStatus ? primary : icon.color ?? (expand ? RevPalette.of(context).text : colorScheme.outline),
      semanticLabel: semanticsLabel,
    );

    final policy = RevMotionPolicy.of(context);
    if (selectIcon != null && !policy.reduceMotion) {
      child = AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        reverseDuration: const Duration(milliseconds: 100),
        transitionBuilder: (icon, progress) {
          final selected = icon.key == const ValueKey(true);
          return AnimatedBuilder(
            animation: progress,
            child: icon,
            builder: (context, child) {
              final t = progress.value;
              final pulse = selected && progress.status != AnimationStatus.reverse
                  ? 4 * t * (1 - t) : 0.0;
              final angle = switch (effect) {
                RevActionEffect.like => -.14 * pulse,
                RevActionEffect.favorite => .12 * pulse,
                _ => 0.0,
              };
              return Opacity(
                opacity: Curves.easeOutCubic.transform(t),
                child: Transform.translate(
                  offset: Offset(0, effect == RevActionEffect.coin ? -3 * pulse : 0),
                  child: Transform.rotate(
                    angle: angle,
                    child: Transform.scale(
                      scale: .96 + .04 * t + .16 * pulse,
                      child: child,
                    ),
                  ),
                ),
              );
            },
          );
        },
        child: KeyedSubtree(key: ValueKey(selectStatus), child: child),
      );
    }
    if (animation != null) {
      child = TripleWidget(
        size: 28,
        color: primary,
        strokeWidth: 1.6,
        animation: animation!,
        child: child,
      );
    } else {
      child = SizedBox.square(dimension: 28, child: child);
    }

    child = Material(
      type: expand ? MaterialType.canvas : MaterialType.transparency,
      color: expand
          ? (selectStatus ? RevPalette.of(context).selected : RevPalette.of(context).surface)
          : null,
      borderRadius: const BorderRadius.all(Radius.circular(16)),
      child: InkWell(
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        onTap: _isThumbsUp ? null : onTap,
        onLongPress: _isThumbsUp ? null : onLongPress,
        onSecondaryTap: PlatformUtils.isMobile || _isThumbsUp
            ? null
            : onLongPress,
        onTapDown: _isThumbsUp ? (_) => onStartTriple!() : null,
        onTapUp: _isThumbsUp ? (_) => onCancelTriple!(true) : null,
        onTapCancel: _isThumbsUp ? onCancelTriple : null,
        child: expand
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  child,
                  if (policy.reduceMotion)
                    _buildText(theme)
                  else
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 140),
                      transitionBuilder: (label, animation) => FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, .18), end: Offset.zero,
                          ).animate(animation),
                          child: label,
                        ),
                      ),
                      child: _buildText(theme),
                    ),
                ],
              )
            : child,
      ),
    );
    if (!_isThumbsUp && (onTap != null || onLongPress != null)) {
      child = RevPressFeedback(child: child);
    }
    return expand ? Expanded(child: child) : child;
  }

  Widget _buildText(ThemeData theme) {
    final hasText = text != null;
    final child = Text(
      hasText ? text! : '-',
      key: hasText ? ValueKey(text!) : null,
      style: TextStyle(
        color: selectStatus
            ? theme.colorScheme.primary
            : theme.colorScheme.outline,
        fontSize: theme.textTheme.labelSmall!.fontSize,
      ),
    );
    return child;
  }
}
