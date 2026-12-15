import 'package:PiliPlus/common/widgets/rev/rev_tokens.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';

class SearchText extends StatelessWidget {
  final String text;
  final ValueChanged<String>? onTap;
  final ValueChanged<String>? onLongPress;
  final double? fontSize;
  final Color? bgColor;
  final Color? textColor;
  final TextAlign? textAlign;
  final double? height;
  final EdgeInsets padding;
  final BorderRadius borderRadius;
  final int? maxLines;
  final TextOverflow? overflow;

  const SearchText({
    super.key,
    required this.text,
    this.onTap,
    this.onLongPress,
    this.fontSize,
    this.bgColor,
    this.textColor,
    this.textAlign,
    this.height,
    this.padding = const .symmetric(horizontal: 12, vertical: 6),
    this.borderRadius = RevTokens.pillCorners,
    this.maxLines,
    this.overflow,
  });

  @override
  Widget build(BuildContext context) {
    final palette = RevPalette.of(context);
    final hasLongPress = onLongPress != null;
    final shape = RoundedRectangleBorder(borderRadius: borderRadius);
    Widget chip = Material(
      color: bgColor ?? palette.surface,
      shape: shape,
      child: InkWell(
        customBorder: shape,
        onTap: onTap == null ? null : () => onTap!(text),
        onLongPress: hasLongPress ? () => onLongPress!(text) : null,
        child: Padding(
          padding: padding,
          child: Text(
            text,
            maxLines: maxLines,
            overflow: overflow,
            textAlign: textAlign,
            style: TextStyle(
              fontSize: fontSize,
              height: height,
              color: textColor ?? palette.text,
            ),
          ),
        ),
      ),
    );
    if (hasLongPress && !PlatformUtils.isMobile) {
      chip = GestureDetector(
        onSecondaryTap: () => onLongPress!(text),
        child: chip,
      );
    }
    return chip;
  }
}
