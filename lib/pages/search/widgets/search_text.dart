import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:flutter_miuix/miuix.dart';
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
    this.borderRadius = const .all(.circular(10)),
    this.maxLines,
    this.overflow,
  });

  @override
  Widget build(BuildContext context) {
    final miuix = MiuixTheme.of(context).colors;
    final hasLongPress = onLongPress != null;
    final radius = borderRadius.topLeft.x;
    final shape = MiuixSquircleBorder(cornerRadius: radius);
    Widget chip = MiuixPressable(
      onPressed: onTap == null ? null : () => onTap!(text),
      onLongPress: hasLongPress ? () => onLongPress!(text) : null,
      shape: shape,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: bgColor ?? miuix.secondaryContainer,
          shape: shape,
        ),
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
              color: textColor ?? miuix.onSurfaceContainer,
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
