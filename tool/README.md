# Development Tools

Utilities for maintaining native Android bindings and verifying builds in **PiliPlus MIUIX**.

## Regenerate Android JNI Bindings

Updates `lib/utils/android/bindings.g.dart` from the Android helper classes:

```bash
dart run tool/jnigen.dart
```

## Local Patch & Verification Workflow

Before building or running tests after switching Flutter versions:

```bash
pwsh lib/scripts/patch.ps1 android
dart analyze
flutter test test/miuix_ui_test.dart
```