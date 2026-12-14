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

- **Side-by-Side Coexistence (`io.piliplus.miuix`)**
  - Ships as **PiliPlus MIUIX** with an independent Android `applicationId` (`io.piliplus.miuix`) and scoped `DocumentsProvider` authority so it installs cleanly alongside upstream PiliPlus builds without conflicts.
- **Modern iOS × MIUIX Visual Polish**
  - Grouped light (`#F2F2F7` / `#FFFFFF`) and true OLED dark (`#000000` / `#1C1C1E`, Pure Black `#121214`) palettes, `0.5dp` hairline dividers, GPU-accelerated `RoundedSuperellipseBorder` corners, and **Liquid Glass frosted vibrancy** on the floating bottom bar and floating action sheets.
  - Zero-lag single-pass `MiuixSliverNavigationBar` / `MiuixSliverPage` with bouncing scroll physics and smooth Cupertino transitions.
- **Minimal Visible Controls + Gesture-Driven Shortcuts**
  - **Clutter-Free Video Cards**: Removed floating `⋮` buttons from every vertical and horizontal video card; **long-pressing (or right-clicking) any card opens a frosted iOS preview action sheet** (Watch Later, Copy BV, Save Cover, AI Summary, Visit UP, Dislike, Block, Incognito).
  - **Minimalist Player & Detail Bar**: Portrait player overlay reduced to 2 translucent circular controls (PiP + More) and an uncluttered bottom bar (Play/Time/Speed with **long-press 1.0x reset**/Episodes/Fullscreen). Send-Danmaku and Danmaku-Toggle are unified into a single capsule (**long-press for Danmaku Settings**), and the video detail bar is streamlined to 4 spacious buttons (**long-press Share for Offline Cache, Watch Later, Audio Mode, Cover Save, and Dislike**).
  - **Calm Home & Mine Pages**: Stadium pill Home search bar with **long-press Avatar quick menu** (Incognito, Theme, Switch Account, Messages, Settings), and a single-button Mine header paired with a clean frosted profile action sheet.
- **Structured, Visual iOS-Style Settings**
  - Top-of-page **Visual Appearance Hero Card** (interactive Light / Dark / System mini-screen previews + 1-tap accent color swatches).
  - All settings organized into **5 intuitive modules** with calm everyday cards, explanatory iOS footnotes, and finely scoped single-topic secondary sub-pages—all searchable from one bar.

---

## Settings Architecture (5 Modules + Scoped Sub-Pages)

| Module | Primary Page (Everyday Controls) | Secondary Sub-Pages ("Advanced Customization") |
| :--- | :--- | :--- |
| **Appearance & Navigation** | Live Light/Dark/System visual previews & accent swatches, pure black OLED, dark video page, palette, fonts, UI scale, startup tab, home channels, bottom nav bar, floating glass nav | **Scrolling & Motion** · **Images & UI Elements** · **Tablet & Large Screen** |
| **Playback & Quality** | Wi-Fi / cellular video & audio quality, guest 1080P, auto-play, default speed, after-play action, fullscreen orientation, auto-fullscreen | **Background & PiP** · **Gestures & Shortcuts** · **Subtitles, Audio & Super-Res**<br>**Player UI & Parts** · **Live & Landscape** · **Decoding, CDN & Buffers** |
| **Danmaku, Comments & Dynamics** | Default danmaku, tap danmaku, VIP color/merge; comment visibility & sorting; default dynamics tab, unread check, interactions & waterfall layout | **Danmaku & Comment Details** · **Dynamic Layout & Safety** |
| **Content Filtering & Cleanup** | SponsorBlock ad skip, anime intro/outro skip, AI video summary, feed source, ad-comment/dynamic filters & blacklist | **Feed Tweaks** · **Keyword Block Rules** · **Thresholds & Deep Cleanup** |
| **General & Privacy** | Haptics, swipe-back, quick favorite, external browser, silent image save, search suggestions/history, cache size/path, update checks | **Discovery & Search Trends** · **Network & Proxy** · **Privacy & Low-Level** |

Plus dedicated **WebDAV Backup**, **Switch Account / Sign Out**, and **About (Cache & Import/Export)** entries.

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