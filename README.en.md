<div align="center">
  <img width="144" height="144" src="assets/images/logo/logo.png" alt="PiliPlus MIUIX Logo" />
  <h1>PiliPlus MIUIX</h1>
  <p><strong>A minimalist iOS × MIUIX third-party Bilibili Flutter client with side-by-side package coexistence</strong></p>

  <p>
    <a href="README.md">简体中文</a> · English
  </p>

  <p>
    <a href="https://github.com/revolutionaryA/PiliPlus-MIUIX/releases">
      <img src="https://img.shields.io/github/v/release/revolutionaryA/PiliPlus-MIUIX?label=Release&color=007AFF" alt="Release" />
    </a>
    <img src="https://img.shields.io/badge/Package-io.piliplus.miuix-34C759" alt="Package ID" />
    <img src="https://img.shields.io/github/stars/revolutionaryA/PiliPlus-MIUIX?color=5856D6" alt="Stars" />
    <img src="https://img.shields.io/badge/Flutter-3.50.3-02569B?logo=flutter" alt="Flutter 3.50.3" />
  </p>
</div>

---

## Overview

**PiliPlus MIUIX** reimagines the visual language, gesture ergonomics, and settings structure of [bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus). While preserving the full feature set (MPV playback, danmaku, comments, dynamics, offline downloads, and deep configurability), it blends **modern iOS interaction minimalism (fewer persistent buttons, frosted long-press context sheets, visual pickers)** with **MIUIX continuous superellipse surfaces and Liquid Glass translucency**.

### Highlights

- **Synced with Upstream + Side-by-Side Coexistence (`io.piliplus.miuix`)**
  - Cherry-picked the latest upstream fixes from [bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus) (overlay refresh on player status changes, UGC part panel reordering, SC key restore, and desktop PiP fix).
  - Independent `applicationId` (`io.piliplus.miuix`) and scoped `DocumentsProvider` authority allow side-by-side installation alongside upstream builds without conflicts.
- **Tight, Authentic iOS × MIUIX Proportions**
  - Grouped light (`#F2F2F7` / `#FFFFFF`) and true OLED dark (`#000000` / `#1C1C1E`, Pure Black `#121214`) palettes, `0.5dp` hairline dividers, `RoundedSuperellipseBorder` superellipses, and **Liquid Glass frosted vibrancy** on the floating bottom bar and floating action sheets.
  - Eliminated wasted vertical whitespace: crisp `44dp` single-line iOS preference rows with right-aligned values (no verbose static descriptions or essay footers), compact `78dp` root headers, and `44dp` centered sub-page navigation bars with zero frame-1 overlap.
- **Gesture-Native Minimalism (Fewer Visible Controls)**
  - **Calm Home & Editorial Video Cards**: Merged the Home bell button into a clean unread dot on the user avatar (**long-press Avatar for Incognito / Theme / Account / Messages / Settings**). Vertical video cards tuck play count & duration cleanly onto a subtle cover scrim, leaving only the 2-line title and `Author · Time` below—**long-press (or right-click) any card for a frosted preview action sheet**.
  - **Weightless Player & Grabber-Only Control Sheet**: Portrait top overlay keeps just two crisp white icons (PiP + `•••`), while bottom-right keeps Speed (**long-press resets to 1.0x**) + Fullscreen. The video detail bar drops its heavy box frame to 4 spacious inline actions (**long-press Like for triple, Fav for quick fav, Share for Cache/Watch Later/Audio/Cover/Dislike**), and the control sheet strips redundant header/close chrome down to a sleek grabber and two clean card tiers.
  - **Streamlined Mine Page**: Removed duplicate `•••` pills and extra borders while keeping long-press quick sheets on the profile card and Settings button.
- **Curated ~65 Essential iOS Settings**
  - Intentionally pruned over 110 obscure low-value flags down to **~65 genuinely useful everyday controls** across **5 clean modules**, with at most one focused sub-page where truly needed and full instant search.

---

## Settings Architecture (5 Curated Modules)

| Module | Primary Page (44dp Single-Line iOS Rows) | Sub-Page (Only Where Needed) |
| :--- | :--- | :--- |
| **Appearance & Display** | Visual Light/Dark/System mini-screen previews & accent swatches, pure black OLED, dark video page, fonts, UI scale, refresh rate, image quality; startup tab, home channels, bottom nav, floating glass bar, scroll-hide bars | **Layout & Large Screen** (landscape, sidebar, Mine modules, dynamic waterfall, desktop window/tray) |
| **Playback & Quality** | Wi-Fi / cellular video quality, Wi-Fi audio quality, guest 1080P; auto-play, default speed, after-play action, fullscreen orientation, auto-fullscreen, background playback, auto-PiP, double-tap seek, side-swipe brightness/volume, auto-subtitles, mini progress bar | **Decoding & CDN** (hardware decoding, codec preference, super-resolution, CDN route & speed test, live quality) |
| **Danmaku & Interaction** | Default danmaku, tap danmaku, VIP color, merge danmaku, line height; comment & sub-reply sorting, collapse lines, default dynamics tab, unread check | None (all on one screen) |
| **Content Filtering** | SponsorBlock ad skip, anime intro/outro skip, AI video summary; feed source, ad-comment/dynamic filters, blacklist | **Keyword Filters** (title / category / comment / dynamic keyword rules) |
| **General** | Haptics, swipe-back, quick favorite, system browser, silent image save; search suggestions/history, cache size/path, proxy, update checks | None (all on one screen) |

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