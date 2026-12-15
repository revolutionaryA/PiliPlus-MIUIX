import 'package:material_ui/material_ui.dart';

/// Proposed PiliRev tokens, independent of the legacy MIUIX theme.
/// Screen layouts remain video-first; only visual primitives are shared.
@immutable
class RevPalette {
  const RevPalette({
    required this.background,
    required this.surface,
    required this.selected,
    required this.outline,
    required this.text,
    required this.muted,
    required this.accent,
  });

  final Color background;
  final Color surface;
  final Color selected;
  final Color outline;
  final Color text;
  final Color muted;
  final Color accent;

  static const light = RevPalette(
    background: Color(0xFFFFFFFF),
    surface: Color(0xFFF3F3F3),
    selected: Color(0xFFE4E4E4),
    outline: Color(0xFFD9D9D9),
    text: Color(0xFF171717),
    muted: Color(0xFF626262),
    accent: Color(0xFF1764C4),
  );

  static const dark = RevPalette(
    background: Color(0xFF000000),
    surface: Color(0xFF303030),
    selected: Color(0xFF424242),
    outline: Color(0xFF4A4A4A),
    text: Color(0xFFF5F5F5),
    muted: Color(0xFFA8A8A8),
    accent: Color(0xFF75B4FF),
  );

  static RevPalette of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

abstract final class RevTokens {
  static const double pageInset = 20;
  static const double gridGap = 10;
  static const double thumbnailRadius = 10;
  static const double videoTitleSize = 13.5;
  static const double videoMetaSize = 11.5;
  static const double videoTitleHeight = 1.3;
  static const double surfaceRadius = 24;
  static const double controlSize = 48;
  static const double rowHeight = 54;
  static const double iconSize = 23;
  static const double borderWidth = 0.8;
  static const Duration fastMotion = Duration(milliseconds: 160);
  static const Duration pageMotion = Duration(milliseconds: 240);

  static const BorderRadius coverCorners = BorderRadius.all(Radius.circular(thumbnailRadius));
  static const BorderRadius surfaceCorners =
      BorderRadius.all(Radius.circular(surfaceRadius));
  static const BorderRadius pillCorners =
      BorderRadius.all(Radius.circular(100));
}
