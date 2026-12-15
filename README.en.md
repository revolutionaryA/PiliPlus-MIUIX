<div align="center">
  <img src="assets/images/logo/logo.png" width="112" alt="PiliRev" />
  <h1>PiliRev</h1>
  <p>A modern, configurable Bilibili client for Android</p>

  <a href="https://github.com/revolutionaryA/PiliPlus-MIUIX/releases"><img alt="beta1" src="https://img.shields.io/badge/Version-beta1-007AFF" /></a>
  <img alt="Android" src="https://img.shields.io/badge/Platform-Android-34A853?logo=android&logoColor=white" />
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-3.50.3-02569B?logo=flutter" />
  <a href="https://github.com/revolutionaryA/PiliPlus-MIUIX/actions/workflows/build.yml"><img alt="Build" src="https://github.com/revolutionaryA/PiliPlus-MIUIX/actions/workflows/build.yml/badge.svg?branch=main" /></a>

  <a href="README.md">简体中文</a> · English
</div>

## About

PiliRev is an Android-focused video client based on [PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus). Its new visual direction uses neutral colors, rounded outline icons, pill controls and restrained blur while retaining a video-first layout and the existing playback features.

**The existing beta1 APKs are a prerelease under the former name.** The PiliRev UI migration is in preparation; source branding and the design foundations do not mean a new APK has been released. See the [UI refactor roadmap](docs/pilirev-ui-refactor.md).

## Download

Visit [Releases](https://github.com/revolutionaryA/PiliPlus-MIUIX/releases) for the beta1 prerelease and APKs. If it is not available yet, check [Actions](https://github.com/revolutionaryA/PiliPlus-MIUIX/actions/workflows/build.yml).

| Architecture | Device |
| --- | --- |
| arm64-v8a | Most modern 64-bit Android phones and tablets |
| armeabi-v7a | Older devices supporting 32-bit ARM |
| x86_64 | Compatible Android emulators and devices |

Verify APKs using the release's `SHA256SUMS.txt`. The package ID is `io.piliplus.miuix`, allowing coexistence with upstream. Updating an existing installation also requires matching signatures. Back up settings before testing.

## Existing beta1 features (retained during migration)

- **Liquid glass:** GPU rim highlights, frosted floating navigation, dialogs and continuous corners.
- **Spring motion:** elastic transitions, interactive edge-swipe back, liquid tabs and video cover transitions.
- **Performance controls:** refresh-rate selection, image-cache budgets and glass-rendering profiles.
- **Playback:** video/audio quality, hardware decoding, danmaku, subtitles, picture-in-picture and casting.
- **Settings:** five modules, search, themes, navigation customization and WebDAV backup.

### Rendering profiles

Settings → Appearance & Display → Rendering Performance. Restart to apply. Automatic mode uses Android memory information; manual overrides are available.

| Profile | Image cache limit | Blur radius | Glass backdrop capture |
| --- | ---: | ---: | --- |
| Full | 128 MiB | Original | Original sampling |
| Balanced | 80 MiB | 60% | Reduced sampling |
| Lite | 48 MiB | Off on integrated paths | Off; solid surfaces |

These are configuration budgets, not measured performance gains.

## What's new in beta1

- Route guards and animation/shader lifecycle fixes.
- Video-cover timeout and error fallback.
- Restored settings, search and legacy preference compatibility.
- Adaptive rendering across app and MIUIX glass paths.
- DLNA control URL and TLS validation improvements.
- Static analysis, regression tests and Android build workflow.

## Build

Flutter 3.50.3, Dart 3.14.x, JDK 21, Android SDK 37 and the Flutter/Gradle-configured NDK. PowerShell 7 is required for patching dependencies.

```bash
git clone https://github.com/revolutionaryA/PiliPlus-MIUIX.git
cd PiliPlus-MIUIX
pwsh lib/scripts/patch.ps1 android
flutter analyze --no-pub --no-fatal-infos
flutter test --no-pub
flutter build apk --release --split-per-abi --no-pub
```

See the [Build workflow](.github/workflows/build.yml) for Linux test dependencies and release metadata generation. Pull requests and main pushes run validation. The source version is `2.2.1-beta1`; the release tag is `beta1`.

## Credits

Thanks to [PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus), [PiliPalaX](https://github.com/orz12/PiliPalaX), [PiliPala](https://github.com/guozhigq/pilipala), [MIUIX](https://github.com/compose-miuix-ui/miuix), [flutter_miuix](https://github.com/ChuxinNeko/flutter_miuix), [media-kit](https://github.com/media-kit/media-kit) and other open-source contributors.

This is an unofficial client intended for personal learning and technical experimentation. Respect the platform's terms of service. See [LICENSE](LICENSE).
