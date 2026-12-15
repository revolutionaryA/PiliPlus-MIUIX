<div align="center">
  <img width="144" height="144" src="assets/images/logo/logo.png" alt="PiliPlus MIUIX Logo" />
  <h1>PiliPlus MIUIX</h1>
  <p><strong>An Android-only, deeply optimized minimalist iOS 26 × MIUIX Liquid Glass Bilibili client with side-by-side coexistence</strong></p>

  <p>
    <a href="README.md">简体中文</a> · English
  </p>

  <p>
    <a href="https://github.com/revolutionaryA/PiliPlus-MIUIX/releases">
      <img src="https://img.shields.io/github/v/release/revolutionaryA/PiliPlus-MIUIX?label=Release&color=007AFF" alt="Release" />
    </a>
    <img src="https://img.shields.io/badge/Android-Only-34C759?logo=android" alt="Android Only" />
    <img src="https://img.shields.io/badge/Package-io.piliplus.miuix-34C759" alt="Package ID" />
    <img src="https://img.shields.io/badge/Flutter-3.50.3-02569B?logo=flutter" alt="Flutter 3.50.3" />
  </p>
</div>

---

## Overview

**PiliPlus MIUIX** re-engineers [bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus) specifically for **Android**: stripping all Windows, macOS, Linux, and iOS directories and dead bindings while introducing a **custom GPU Liquid Glass Fresnel Rim shader, full Folme spring-physics motion engine, and 120Hz low-level performance tuning**.

### Highlights

- **GPU Liquid Glass Shader (`shaders/liquid_glass_rim.frag`)**
  - Analytical SDF GLSL fragment shader (zero offscreen texture readback, smooth on both Android Skia and Impeller) rendering **directional Fresnel rim speculars, top curved-glass meniscus, subtle prismatic edge dispersion, and interactive focus spotlights** on the floating dock, action sheets, dialogs, and player control sheet.
  - **Liquid-Stretching Floating Dock (`MiuixLiquidNavBar`)**: dual-edge Folme spring droplet capsule supporting **interactive horizontal finger slide with haptic clicks**; continuous scroll-linked liquid pill channel tabs (`MiuixLiquidTabBar`); theme-tinted radial aurora glow on the Mine profile card.
- **End-to-End Folme Spring Motion System**
  - **Fluid Parallax Spring Route Transitions**: 420ms Folme spring navigation transitions with dynamic superellipse corner morphing, ambient edge shadow, `-26%` background parallax, subtle `0.968` depth recession, and 1:1 edge-swipe back support.
  - **Interactive Spring Glass Sheets & Dialogs**: live backdrop blur (`0 -> 12σ`), Folme spring entrance, upward rubber-band resistance, velocity-aware swipe-to-dismiss, dual-edge spring segmented controls, and velocity-preserving elastic card pressables.
- **Deep Android-Only Performance & Footprint Optimization**
  - **Non-Android Code Stripped**: removed `windows/`, `macos/`, `linux/`, `ios/`, desktop assets/workflows, 137 KB Linux Fontconfig FFI bindings, and all desktop/iOS window, PiP, and WebView branches; converted `PlatformUtils` to compile-time constants for full Dart AOT dead-code elimination.
  - **120Hz Smoothness Tuning**: defaults to native high refresh rate (`FlutterDisplayMode.setHighRefreshRate()`), enables **VSync touch resampling (`GestureBinding.instance.resamplingEnabled = true`)**, tunes a 128 MB thumbnail `ImageCache`, pre-warms the GLSL shader asynchronously at startup, lazily allocates `MiuixPressable` `AnimationController`s (zero `Ticker` allocations on untouched scrolling list items), removes offscreen `Opacity` saveLayers in collapsing headers, isolates video cards & frosted surfaces in `RepaintBoundary`, enforces zero-flash edge-to-edge in `MainActivity.kt`, and strips 80+ unused AndroidX locales & redundant `META-INF` entries in Gradle.
- **Synced Upstream + Curated ~65 Settings + Coexistent Package (`io.piliplus.miuix`)**
  - Synced upstream fixes through `d1fdfa1`, installs side-by-side with upstream PiliPlus, and keeps ~65 crisp `44dp` single-line iOS controls across 5 modules with instant search.

---

## Settings Architecture (5 Curated Modules)

| Module | Primary Page (44dp Single-Line iOS Rows) | Sub-Page (Only Where Needed) |
| :--- | :--- | :--- |
| **Appearance & Display** | Visual Light/Dark/System mini-screen previews & accent swatches, pure black OLED, dark video page, fonts, UI scale, refresh rate, image quality; startup tab, home channels, bottom nav, floating glass bar, scroll-hide bars | **Layout & Large Screen** (landscape, sidebar, Mine modules, dynamic waterfall) |
| **Playback & Quality** | Wi-Fi / cellular video quality, Wi-Fi audio quality, guest 1080P; auto-play, default speed, after-play action, fullscreen orientation, auto-fullscreen, background playback, auto-PiP, double-tap seek, side-swipe brightness/volume, auto-subtitles, mini progress bar | **Decoding & CDN** (hardware decoding, codec preference, super-resolution, CDN route & speed test, live quality) |
| **Danmaku & Interaction** | Default danmaku, tap danmaku, VIP color, merge danmaku, line height; comment & sub-reply sorting, collapse lines, default dynamics tab, unread check | None (all on one screen) |
| **Content Filtering** | SponsorBlock ad skip, anime intro/outro skip, AI video summary; feed source, ad-comment/dynamic filters, blacklist | **Keyword Filters** (title / category / comment / dynamic keyword rules) |
| **General** | Haptics, swipe-back, quick favorite, system browser, silent image save; search suggestions/history, cache limit, private storage access, proxy, update checks | None (all on one screen) |

Plus **WebDAV Backup**, **Switch Account / Sign Out**, and **About (Cache & Import/Export)** right on the root Settings screen.

---

## Download

Grab the latest release from [Releases](https://github.com/revolutionaryA/PiliPlus-MIUIX/releases) or download the prebuilt `arm64-v8a` APK directly:

- **Android (`arm64-v8a`, package `io.piliplus.miuix`)**: [PiliPlus_miuix_2.2.1_arm64-v8a.apk](https://github.com/revolutionaryA/PiliPlus-MIUIX/raw/apk-release/PiliPlus_miuix_2.2.1_arm64-v8a.apk)
- **SHA-256 Checksum**: [SHA256SUMS.txt](https://github.com/revolutionaryA/PiliPlus-MIUIX/blob/apk-release/SHA256SUMS.txt)

> **Coexistence note**: Uses the independent package ID `io.piliplus.miuix`, allowing side-by-side installation alongside upstream `com.example.piliplus` builds.

---

## Building Locally

### Requirements

- **Flutter**: `3.50.3` (Dart `3.14.x`, matching `.fvmrc` and `pubspec.yaml`)
- **Java**: OpenJDK `21`
- **Android SDK**: `compileSdk 37`, `build-tools 37.0.0`, `NDK 28.2.13676358`

### Commands

```bash
# 1. Clone the repository
git clone https://github.com/revolutionaryA/PiliPlus-MIUIX.git
cd PiliPlus-MIUIX

# 2. Apply Flutter SDK and material_ui patches
pwsh lib/scripts/patch.ps1 android

# 3. Verify static analysis and MIUIX widget tests
dart analyze
flutter test test/miuix_ui_test.dart

# 4. Build Android Release APK (--no-pub preserves patched material_ui)
flutter build apk --release --target-platform android-arm64 --split-per-abi --no-pub
```

The output APK is written to `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`.

---

## Disclaimer & Credits

This project is intended solely for personal learning and testing. Please delete it within 24 hours of downloading. All APIs are sourced from public endpoints with no circumvention or cracked content.

Credits and thanks to:

- Upstream project: [bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)
- Original projects: [orz12/PiliPalaX](https://github.com/orz12/PiliPalaX) · [guozhigq/pilipala](https://github.com/guozhigq/pilipala)
- MIUIX design system & Flutter port: [compose-miuix-ui/miuix](https://github.com/compose-miuix-ui/miuix) · [ChuxinNeko/flutter_miuix](https://github.com/ChuxinNeko/flutter_miuix)
- Core libraries: [media-kit](https://github.com/media-kit/media-kit) · [bilibili-API-collect](https://github.com/SocialSisterYi/bilibili-API-collect) · [dio](https://pub.dev/packages/dio)