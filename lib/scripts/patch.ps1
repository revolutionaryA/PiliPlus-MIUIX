param(
    [ValidateSet('android')]
    [string]$platform = 'android'
)

$ErrorActionPreference = 'Stop'
$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path

# The Android patch order is retained from the previously verified workflow.
$sdkPatches = @(
    'lib/scripts/modal_barrier.patch',
    'lib/scripts/text_selection.patch',
    'lib/scripts/mouse_cursor.patch',
    'lib/scripts/image_anim.patch',
    'lib/scripts/layout_builder.patch',
    'lib/scripts/navigation_drawer.patch',
    'lib/scripts/popup_menu.patch',
    'lib/scripts/fab.patch',
    'lib/scripts/null_safety_for_selectable_region.patch',
    'lib/scripts/selectable_region.patch',
    'lib/scripts/editable_text.patch',
    'lib/scripts/text_field.patch',
    'lib/scripts/scroll_position.patch',
    'lib/scripts/scrollable.patch',
    'lib/scripts/scrollable_gesture.patch',
    'lib/scripts/draggable_scrollable_sheet.patch',
    'lib/scripts/scaffold.patch',
    'lib/scripts/text.patch',
    'lib/scripts/text_painter.patch',
    'lib/scripts/sliver.patch',
    'lib/scripts/double_tap_gesture.patch',
    'lib/scripts/media_query.patch',
    'lib/scripts/hero.patch',
    'lib/scripts/bottom_sheet_android.patch',
    'lib/scripts/scroll_view.patch',
    'lib/scripts/navigator.patch'
)
$materialPatches = @(
    'lib/scripts/material/modal_barrier_material.patch',
    'lib/scripts/material/navigation_drawer.patch',
    'lib/scripts/material/popup_menu.patch',
    'lib/scripts/material/fab.patch',
    'lib/scripts/material/text_field.patch',
    'lib/scripts/material/scaffold.patch',
    'lib/scripts/material/tabs.patch',
    'lib/scripts/material/hero_controller.patch',
    'lib/scripts/material/bottom_sheet_android.patch'
)

function Apply-Patch([string]$directory, [string]$relativePath) {
    $patch = Join-Path $repoRoot $relativePath
    if (!(Test-Path -LiteralPath $patch)) {
        throw "Patch not found: $relativePath"
    }
    git -C $directory apply --check $patch 2>$null
    if ($LASTEXITCODE -eq 0) {
        git -C $directory apply $patch
        if ($LASTEXITCODE -ne 0) { throw "Failed to apply $relativePath" }
        Write-Host "$relativePath applied"
        return
    }
    git -C $directory apply --reverse --check $patch 2>$null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "$relativePath already applied"
        return
    }
    throw "Patch does not match the installed dependency: $relativePath"
}

$flutterRoot = $env:FLUTTER_ROOT
if (!$flutterRoot) {
    $flutterExecutable = (Get-Command flutter -ErrorAction Stop).Source
    $flutterRoot = Split-Path (Split-Path $flutterExecutable -Parent) -Parent
}
$flutterRoot = (Resolve-Path $flutterRoot).Path

# CI restores the pinned SDK as before. Do not discard a developer's local
# Flutter checkout changes when running this script outside Actions.
if ($env:GITHUB_ACTIONS -eq 'true') {
    git -C $flutterRoot reset --hard HEAD
    if ($LASTEXITCODE -ne 0) { throw 'Could not reset the CI Flutter SDK' }
}
foreach ($patch in $sdkPatches) {
    Apply-Patch $flutterRoot $patch
}

Push-Location $repoRoot
try {
    flutter pub get
    if ($LASTEXITCODE -ne 0) { throw 'flutter pub get failed' }

    # Resolve the exact material_ui version actually selected by pub, not the
    # last directory found in a shared cache.
    $lock = Get-Content pubspec.lock -Raw
    $match = [regex]::Match($lock, '(?ms)^  material_ui:\r?\n(?:(?!^  \S).)*?^    version: "([^"]+)"')
    if (!$match.Success) { throw 'material_ui version not found in pubspec.lock' }
    $version = $match.Groups[1].Value
    $pubCache = $env:PUB_CACHE
    if (!$pubCache) {
        $pubCache = if ($IsWindows) { Join-Path $env:LOCALAPPDATA 'Pub/Cache' } else { Join-Path $HOME '.pub-cache' }
    }
    $materialDir = Join-Path $pubCache "hosted/pub.dev/material_ui-$version"
    if (!(Test-Path -LiteralPath $materialDir)) { throw "material_ui $version not found in pub cache" }

    # Start from clean package content on CI; preserve local developer caches.
    if ($env:GITHUB_ACTIONS -eq 'true') {
        Remove-Item -LiteralPath $materialDir -Recurse -Force
        flutter pub get
        if ($LASTEXITCODE -ne 0 -or !(Test-Path -LiteralPath $materialDir)) {
            throw 'Could not restore the resolved material_ui package'
        }
    }
    foreach ($patch in $materialPatches) {
        Apply-Patch $materialDir $patch
    }
} finally {
    Pop-Location
}
