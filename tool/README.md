# Development Tools

Utilities for maintaining native Android bindings and verifying builds in **PiliRev**.

## Regenerate Android JNI Bindings

Updates `lib/utils/android/bindings.g.dart` from the Android helper classes:

```bash
dart run tool/jnigen.dart
```

## Local Patch & Verification Workflow

Before building or running tests after switching Flutter versions:

```bash
pwsh lib/scripts/patch.ps1 android
flutter analyze --no-pub --no-fatal-infos
flutter test --no-pub
```

## Architecture audit

Run `python3 tool/audit_redundancy.py` against a Git checkout. It reports actual app imports of the compatibility layer and rejects reintroduced Extended/OS4 icon packs. Remaining compatibility references are candidates for staged migration, not automatic deletion.
