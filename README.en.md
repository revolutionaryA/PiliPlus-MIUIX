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

**PiliPlus MIUIX** reimagines the visual language, navigation flow, and interaction ergonomics of [bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus). While preserving the full feature set (MPV playback, danmaku, comments, dynamics, offline caching, and deep customization), it unites **MIUIX continuous superellipse controls** with **ultra-minimalist iOS grouped aesthetics** so everyday users immediately understand every screen without losing power-user configurability.

### Highlights

- **Side-by-Side Coexistence (`io.piliplus.miuix`)**
  - Ships as **PiliPlus MIUIX** with an independent Android `applicationId` (`io.piliplus.miuix`) and scoped `DocumentsProvider` authority so it installs cleanly alongside upstream PiliPlus or other forks without conflicts.
- **Minimalist iOS × MIUIX Aesthetic**
  - Grouped surface hierarchy: `#F2F2F7` / `#FFFFFF` in Light mode and true OLED `#000000` / `#1C1C1E` (`#121214` in Pure Black mode) in Dark mode, paired with `0.5dp` hairline dividers and GPU-accelerated `RoundedSuperellipseBorder` corners.
  - Vendors and adapts `packages/flutter_miuix` for Flutter 3.50's decoupled `package:material_ui/material_ui.dart`, defaulting to Minimalist Blue (`#007AFF` / `#0A84FF`) while keeping HyperOS Blue, custom accent colors, and Android Monet dynamic color.
- **Zero-Lag Single-Pass Collapsing Headers & Fluid Motion**
  - Synchronous single-pass `MiuixSliverNavigationBar` / `MiuixSliverPage` eliminates post-frame header overlap and jumping while providing frosted translucent headers, bouncing scroll physics, tuned press springs, and smooth `350ms` Cupertino page transitions.
- **Intuitive App-Wide UX Refactor**
  - **5 Core Settings Modules + Dedicated Secondary Sub-Pages**: Renamed cryptic labels, pruned dead/redundant toggles, kept every module page calm with everyday controls up front, and organized deeper customizations into clean secondary sub-pages (`SettingSubPage`)—all instantly searchable.
  - **Two-Tier Minimalist Video Player Sheet**: Decluttered the portrait top-right player overlay to 3 clean buttons; tapping More opens a modern iOS × MIUIX control sheet with quick-action pills (Watch Later, Offline Cache, Audio-Only, Background Play), quality/audio/repeat/timer/danmaku/subtitle/cast controls, and an in-place **More Playback Tools** secondary view for flips, super-resolution, CDN, decoding, subtitle files, SponsorBlock, and MPV diagnostics.
  - **Cleaner Video Detail & Mine Page**: Streamlined the video detail action strip to 5 balanced buttons (Like, Coin, Favorite, Cache, Share) with a clean pill Follow button (moving Dislike cleanly to the overflow menu), and decluttered the Mine header by turning Incognito, Switch Account, and My Comments into clearly labeled quick-action pills.

---

## Settings Architecture (5 Modules + Sub-Pages)

| Module | Primary Page (Everyday Controls) | Secondary Sub-Pages ("More Customization") |
| :--- | :--- | :--- |
| **Appearance & Navigation** | Light/dark mode, palette, pure black, dark video page, font & size, UI scale, startup tab, home channels, bottom nav bar, floating nav, hide bars on scroll | **Images & Motion** (image quality, refresh rate, transitions & springs)<br>**Tablet & Large Screen** (landscape mode, sidebar, list width)<br>**Interface Details** (badges, decorations, Mine modules & desktop window) |
| **Playback & Quality** | Wi-Fi / cellular video & audio quality, guest 1080P, auto-play, default speed, after-play action, fullscreen policy, background play, PiP & media notification | **Gestures & Playback Controls** (seek steps, subtitles, loudnorm, super-resolution, fullscreen buttons & parts)<br>**Live & Landscape Playback** (live quality, fan medal, SuperChat, sidebars)<br>**Decoding, CDN & Buffers** (hardware decode, codecs, CDN & speed test, MPV buffers) |
| **Danmaku, Comments & Dynamics** | Default danmaku, tap danmaku, VIP color/merge, line height; comment visibility, sorting & collapse lines; default dynamics tab, unread check, interactions & waterfall layout | **Anti-Fraud & Display Details** (comment/dynamic anti-fraud, history, thread collapse, dynamic UP bar layout & detail bottom bar) |
| **Content Filtering & Cleanup** | Feed source, keep last refresh, last-seen marker, SponsorBlock ad skip, anime intro/outro skip, AI summary, block ad comments/dynamics, blacklist | **Keyword Block Rules** (title, zone, comment & dynamic keyword filters)<br>**Fine-Grained Thresholds** (like ratio, duration, play count, followed exemptions & `@` reply filters) |
| **General & Privacy** | Haptics, swipe-back, quick favorite, external browser, anime schedule, popular entry, search suggestions/history, cache size/path, silent image save, Live Photo, update check | **Search Trends Display** (trending, discover & default query)<br>**Network, Privacy & Low-Level** (proxy, HTTP/2, retries, SSL, `buvid`, account modes, storage provider & touch slop) |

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

The output APK is written to `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`. Remove `--target-platform android-arm64` to build all split ABIs (`arm64-v8a`, `armeabi-v7a`, `x86_64`).

---

## Disclaimer & Credits

This project is intended solely for personal learning and testing. Please delete it within 24 hours of downloading. All APIs are sourced from public endpoints with no circumvention or cracked content.

Credits and thanks to:

- Upstream project: [bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)
- Original projects: [orz12/PiliPalaX](https://github.com/orz12/PiliPalaX) · [guozhigq/pilipala](https://github.com/guozhigq/pilipala)
- MIUIX design system & Flutter port: [compose-miuix-ui/miuix](https://github.com/compose-miuix-ui/miuix) · [ChuxinNeko/flutter_miuix](https://github.com/ChuxinNeko/flutter_miuix)
- Core libraries: [media-kit](https://github.com/media-kit/media-kit) · [bilibili-API-collect](https://github.com/SocialSisterYi/bilibili-API-collect) · [dio](https://pub.dev/packages/dio)