import 'package:PiliPlus/common/widgets/rev/rev_tokens.dart';
import 'package:material_ui/material_ui.dart';

class RevMediaSurface extends StatelessWidget {
  const RevMediaSurface({
    super.key,
    required this.child,
    required this.onTap,
    this.onLongPress,
    this.onSecondaryTap,
  });

  final Widget child;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onSecondaryTap;

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: InkWell(
      borderRadius: RevTokens.coverCorners,
      onTap: onTap,
      onLongPress: onLongPress,
      onSecondaryTap: onSecondaryTap,
      child: child,
    ),
  );
}

abstract final class RevMediaText {
  static TextStyle title(BuildContext context) => TextStyle(
    fontSize: RevTokens.videoTitleSize,
    height: RevTokens.videoTitleHeight,
    fontWeight: FontWeight.w400,
    color: RevPalette.of(context).text,
  );

  static TextStyle meta(BuildContext context) => TextStyle(
    fontSize: RevTokens.videoMetaSize,
    height: 1.2,
    color: RevPalette.of(context).muted,
  );
}
