import 'package:material_ui/material_ui.dart';

/// Always-dark controls drawn over video, independent of the surrounding theme.
abstract final class RevPlayerStyle {
  static const Color menu = Color(0xFF262626);
  static const Color control = Color(0x66000000);
  static const Color outline = Color(0xFF555555);
  static const ShapeBorder menuShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(20)),
    side: BorderSide(color: outline, width: 0.8),
  );
}

/// Visual only: no player state, hit testing or seek logic.
class RevPlayerPill extends StatelessWidget {
  const RevPlayerPill({super.key, required this.child, this.padding = EdgeInsets.zero});
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const ShapeDecoration(
      color: RevPlayerStyle.control,
      shape: StadiumBorder(),
    ),
    child: Padding(padding: padding, child: child),
  );
}
