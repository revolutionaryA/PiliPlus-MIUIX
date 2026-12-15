import 'package:flutter/widgets.dart';

/// Responsive shortcut grid: no squeezing five actions into one narrow row.
class MineItemLayout extends StatelessWidget {
  const MineItemLayout({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = constraints.maxWidth >= 520 ? 3 : 2;
      const gap = 8.0;
      final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final child in children)
            SizedBox(width: width, child: child),
        ],
      );
    },
  );
}
