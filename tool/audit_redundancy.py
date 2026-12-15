#!/usr/bin/env python3
"""Report direct package references across all tracked Dart and build files.

This is a candidate report, not an automatic dead-code remover. Flutter
plugins can be registered or used transitively without a Dart import.
"""
from pathlib import Path
import re
import subprocess

root = Path(__file__).resolve().parent.parent
files = subprocess.check_output(
    ["git", "-C", str(root), "ls-files", "-z"]
).decode().split("\0")
sources = {}
for name in files:
    if name.endswith((".dart", ".kt", ".java", ".gradle", ".kts", ".ps1", ".yaml", ".yml", ".xml")):
        if name and name != "tool/audit_redundancy.py":
            sources[name] = (root / name).read_text(encoding="utf-8", errors="replace")

manifest = sources["pubspec.yaml"]
direct = manifest.split("\ndependencies:\n", 1)[1].split("\ndependency_overrides:", 1)[0]
names = re.findall(r"^  ([a-z_][a-z_0-9]*):", direct, re.M)
candidates = {
    "audio_service_mpris", "nm", "permission_handler_apple", "screen_retriever",
    "tray_manager", "webview_all_linux", "win32", "window_manager", "nativeapi",
}
dart_sources = {p: s for p, s in sources.items() if p.endswith(".dart")}
for name in names:
    token = "package:" + name + "/"
    refs = [p for p, s in dart_sources.items() if token in s]
    if name in candidates or not refs:
        native = [
            p for p, s in sources.items()
            if not p.endswith(".dart")
            and p != "pubspec.yaml"
            and re.search(r"\b" + re.escape(name) + r"\b", s)
        ]
        print(f"DEPENDENCY {name}: {len(refs)} Dart file(s), {len(native)} other reference(s)")
        for path in refs + native:
            print(f"  {path}")
for symbol in ["MiuixIcons", "MiuixExtendedIcons", "MiuixOs4Icons", "MiuixIconWeight"]:
    paths = [
        p for p, s in dart_sources.items()
        if not p.startswith("packages/flutter_miuix/") and re.search(r"\b" + symbol + r"\b", s)
    ]
    print(f"ICON API {symbol}: {len(paths)} app/test file(s)")
    for path in paths:
        print(f"  {path}")
# Report actual extended/OS4 API use, including internal components.
for token in ["MiuixIcons.extended", "MiuixIcons.os4", "MiuixExtendedIcons", "MiuixOs4Icons", "MiuixIconWeight"]:
    hits = []
    for path, source in dart_sources.items():
        if "/icon/miuix_" in path or path.endswith("/miuix.dart"):
            continue
        for line in source.splitlines():
            if token in line:
                hits.append((path, line.strip()[:180]))
    print(f"ICON DETAIL {token}: {len(hits)} line(s)")
    for path, line in hits:
        print(f"  {path}: {line}")
for token in ["assets/screenshots/", "assets/linux/", "distribute_options.yaml", "bottom_sheet_ios"]:
    matches = [p for p, s in sources.items() if token in s]
    print(f"RETIRED {token}: {matches}")
