/// Android-only compile-time platform flags so Dart AOT tree-shaking eliminates
/// all legacy desktop/iOS code paths at compile time.
abstract final class PlatformUtils {
  static const bool isMobile = true;

  static const bool isDesktop = false;

  static const bool isDarwin = false;
}
