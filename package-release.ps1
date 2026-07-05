$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$versionPath = Join-Path $root "VERSION"
$version = (Get-Content -LiteralPath $versionPath -Raw).Trim()

if (-not $version) {
    throw "VERSION is empty"
}

$dist = Join-Path $root "dist"
$releaseDir = Join-Path $dist "GenshinFRepeater-v$version-win64"
$zipPath = Join-Path $dist "GenshinFRepeater-v$version-win64.zip"
$checksumsPath = Join-Path $dist "SHA256SUMS.txt"

New-Item -ItemType Directory -Force -Path $dist | Out-Null

if (Test-Path -LiteralPath $releaseDir) {
    Remove-Item -LiteralPath $releaseDir -Recurse -Force
}

if (Test-Path -LiteralPath $zipPath) {
    Remove-Item -LiteralPath $zipPath -Force
}

& (Join-Path $root "build.ps1") | Out-Host

New-Item -ItemType Directory -Force -Path $releaseDir | Out-Null

$files = @(
    "GenshinFRepeater.exe",
    "README.md",
    "DISCLAIMER.md",
    "LICENSE",
    "RELEASE_NOTES.md"
)

foreach ($file in $files) {
    $source = Join-Path $root $file
    if (-not (Test-Path -LiteralPath $source)) {
        throw "Release file missing: $source"
    }
    Copy-Item -LiteralPath $source -Destination $releaseDir -Force
}

$releaseFiles = Get-ChildItem -LiteralPath $releaseDir -Force
Compress-Archive -LiteralPath $releaseFiles.FullName -DestinationPath $zipPath -Force

$hashTargets = @(
    (Join-Path $root "GenshinFRepeater.exe"),
    $zipPath
)

$lines = foreach ($target in $hashTargets) {
    $hash = Get-FileHash -LiteralPath $target -Algorithm SHA256
    "{0}  {1}" -f $hash.Hash.ToLowerInvariant(), (Split-Path -Leaf $target)
}

$lines | Set-Content -LiteralPath $checksumsPath -Encoding ASCII

Get-Item -LiteralPath $zipPath, $checksumsPath | Select-Object FullName, Length, LastWriteTime
