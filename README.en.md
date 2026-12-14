<div align="center">
  <img width="144" height="144" src="assets/images/logo/logo.png" alt="PiliPlus MIUIX Logo" />
  <h1>PiliPlus MIUIX</h1>
  <p><strong>A minimalist iOS × MIUIX styled third-party Bilibili client built with Flutter</strong></p>

  <p>
    <a href="README.md">简体中文</a> · English
  </p>

  <p>
    <a href="https://github.com/revolutionaryA/PiliPlus-MIUIX/releases">
      <img src="https://img.shields.io/github/v/release/revolutionaryA/PiliPlus-MIUIX?label=Release&color=007AFF" alt="Release" />
    </a>
    <img src="https://img.shields.io/github/repo-size/revolutionaryA/PiliPlus-MIUIX?color=34C759" alt="Repo Size" />
    <img src="https://img.shields.io/github/stars/revolutionaryA/PiliPlus-MIUIX?color=5856D6" alt="Stars" />
    <img src="https://img.shields.io/badge/Flutter-3.50.3-02569B?logo=flutter" alt="Flutter 3.50.3" />
  </p>
</div>

---

## Overview

**PiliPlus MIUIX** reimagines the visual design, motion language, and settings architecture of [bggRGjQaUbCoE/PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus). While preserving the full feature set (MPV playback, danmaku, comments, dynamics, offline downloads, and power-user customization), it combines **MIUIX continuous superellipse controls** with **ultra-minimalist iOS grouped aesthetics**.

### Highlights

- **Minimalist iOS × MIUIX Aesthetic**
  - Clean grouped surface hierarchy: `#F2F2F7` / `#FFFFFF` in Light mode and true OLED `#000000` / `#1C1C1E` (`#121214` in Pure Black mode) in Dark mode, paired with `0.5dp` hairline dividers and GPU-accelerated continuous superellipses (`RoundedSuperellipseBorder`).
  - Vendors and adapts `packages/flutter_miuix` for Flutter 3.50's decoupled `package:material_ui/material_ui.dart`, defaulting to crisp Minimalist Blue (`#007AFF` / `#0A84FF`) while retaining HyperOS Blue, custom accent colors, and Android Monet dynamic color.
- **Zero-Lag Single-Pass Collapsing Headers & Fluid Motion**
  - Introduces a synchronous single-pass `MiuixSliverNavigationBar` / `MiuixSliverPage`, eliminating post-frame padding jumps and header overlap while delivering pixel-accurate translucent frosted glass headers, bouncing scroll physics, refined press springs, and smooth `350ms` Cupertino page transitions.
- **High Customizability Without Daily Clutter**
  - Reorganizes ~180+ scattered settings into **6 intuitive top-level modules**, each separated into calm everyday cards plus a collapsed **Advanced Customization** disclosure drawer at the bottom—keeping daily settings effortless while retaining every power-user control and full instant search.

---

## Reorganized Settings Architecture

| Module | Everyday Controls (Always Visible) | Advanced Customization (Collapsed by Default) |
| :--- | :--- | :--- |
| **Appearance & Display** | Theme mode, palette, pure black, fonts, UI scale, refresh rate, image quality, startup tab & navigation | Transitions, spring physics, tablet/sidebar layout, grid widths, waterfall dynamics, badges, decorations & desktop window |
| **Video & Decoding** | Default/cellular video & audio quality, live quality, hardware decoding, guest 1080P | CDN & live CDN tuning, speed tests, audio output device, preferred codecs, MPV buffer sizes/durations & sync flags |
| **Playback & Gestures** | Auto-play, fullscreen orientation, speed, intro/outro skip, background/PiP playback, gestures, subtitles, loudnorm, super-resolution | Seek step durations, fullscreen button toggles, high-energy progress bar, part resume/reverse order, SuperChat, desktop keys |
| **Danmaku & Interaction** | Danmaku toggle/tap/line-height/VIP color/merge, comment display/sorting/collapse, dynamics tab & unread checks | Anti-fraud checks for comments & dynamics, thread collapse depth, keyword highlight, dispute notices |
| **Recommendations & Filters** | Feed source, keep last refresh, SponsorBlock, AI summaries, title/zone/comment/dynamic keyword filters | Like-ratio/duration/play-count thresholds, followed-UP exemptions, ad-comment/dynamic & `@` spam filters |
| **General & Network** | Haptics, swipe-back, quick favorite, external browser, search toggles, blacklist, cache limits, image download, update checks | Proxy, HTTP/2, retry count/interval, SSL toggle, `buvid`, account mode API reference, storage provider & touch thresholds |

Plus dedicated **WebDAV Backup**, **Account Switch / Sign Out**, and **About (Cache & Import/Export)** pages.

---

## Download

Grab the latest build from [Releases](https://github.com/revolutionaryA/PiliPlus-MIUIX/releases) or download the prebuilt `arm64-v8a` APK directly:

- **Android (`arm64-v8a`)**: [PiliPlus_miuix_2.2.1_arm64-v8a.apk](https://github.com/revolutionaryA/PiliPlus-MIUIX/raw/apk-release/PiliPlus_miuix_2.2.1_arm64-v8a.apk)
- **SHA-256 Checksum**: [SHA256SUMS.txt](https://github.com/revolutionaryA/PiliPlus-MIUIX/blob/apk-release/SHA256SUMS.txt)

> **Install note**: Prebuilt APKs are signed with the default fallback debug keystore (APK Signature Scheme v2). Uninstall any differently signed PiliPlus build before installing.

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