param(
    [string]$Arg = ''
)

$ErrorActionPreference = 'Stop'

try {
    $commitHash = (git rev-parse HEAD).Trim()
    if ($LASTEXITCODE -ne 0 -or $commitHash.Length -lt 9) {
        throw 'Could not read Git commit hash'
    }

    $versionCode = [int](git rev-list --count HEAD).Trim()
    if ($LASTEXITCODE -ne 0 -or $versionCode -le 0) {
        throw 'Could not generate a valid build number'
    }

    $lines = Get-Content -Path 'pubspec.yaml' -Encoding UTF8
    $versionPattern = '^\s*version:\s*(\d+\.\d+\.\d+(?:-[0-9A-Za-z.-]+)?)(?:\+\d+)?\s*$'
    $versionIndexes = @(
        for ($i = 0; $i -lt $lines.Count; $i++) {
            if ($lines[$i] -match '^\s*version:') { $i }
        }
    )
    if ($versionIndexes.Count -ne 1) {
        throw 'Expected exactly one version declaration in pubspec.yaml'
    }

    $index = $versionIndexes[0]
    $match = [regex]::Match($lines[$index], $versionPattern)
    if (!$match.Success) {
        throw "Invalid pubspec version: $($lines[$index])"
    }
    $versionName = $match.Groups[1].Value
    # Preserve prerelease identifiers (e.g. beta1). Keep the previous commit
    # suffix behavior for ordinary Android development versions.
    if ($Arg -eq 'android' -and $versionName -notmatch '-') {
        $versionName += '-' + $commitHash.Substring(0, 9)
    }
    $lines[$index] = "version: $versionName+$versionCode"
    $lines | Set-Content -Path 'pubspec.yaml' -Encoding utf8NoBOM

    $data = @{
        'pili.name' = $versionName
        'pili.code' = $versionCode
        'pili.hash' = $commitHash
        'pili.time' = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
    }
    $data | ConvertTo-Json -Compress | Set-Content 'pili_release.json' -Encoding utf8NoBOM

    if ($env:GITHUB_ENV) {
        Add-Content -Path $env:GITHUB_ENV -Value "version=$versionName+$versionCode" -Encoding utf8NoBOM
    }
    Write-Host "Prepared version $versionName+$versionCode"
}
catch {
    Write-Error "Prebuild Error: $($_.Exception.Message)"
    exit 1
}
