import 'package:flutter_miuix/miuix.dart';
import 'package:material_ui/material_ui.dart';

class ColorPalette extends StatelessWidget {
  final ColorScheme colorScheme;
  final bool selected;
  final bool showBgColor;

  const ColorPalette({
    super.key,
    required this.colorScheme,
    required this.selected,
    this.showBgColor = true,
  });

  @override
  Widget build(BuildContext context) {
    final miuix = MiuixTheme.of(context).colors;
    final primary = colorScheme.primary;
    final tertiary = colorScheme.tertiary;
    final primaryContainer = colorScheme.primaryContainer;
    Widget child = ClipOval(
      child: Column(
        children: [
          _coloredBox(primary),
          Expanded(
            child: Row(
              children: [
                _coloredBox(tertiary),
                _coloredBox(primaryContainer),
              ],
            ),
          ),
        ],
      ),
    );
    if (selected) {
      child = Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          child,
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: miuix.surfaceContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.check_rounded,
              color: primary,
              size: 13,
            ),
          ),
        ],
      );
    }
    if (showBgColor) {
      return SizedBox(
        width: 52,
        height: 52,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: miuix.secondaryContainer,
            shape: MiuixSquircleBorder(
              cornerRadius: 14,
              side: selected
                  ? BorderSide(color: primary, width: 2)
                  : BorderSide.none,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: child,
          ),
        ),
      );
    }
    return child;
  }

  static Widget _coloredBox(Color color) => Expanded(
    child: ColoredBox(
      color: color,
      child: const SizedBox.expand(),
    ),
  );
}
