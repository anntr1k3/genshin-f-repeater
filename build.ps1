$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$compiler = Join-Path $env:LOCALAPPDATA "Programs\AutoHotkey\Compiler\Ahk2Exe.exe"
$base = Join-Path $env:LOCALAPPDATA "Programs\AutoHotkey\v2\AutoHotkey64.exe"
$script = Join-Path $root "genshin-f-dialogue.ahk"
$out = Join-Path $root "GenshinFRepeater.exe"
$icon = Join-Path $root "assets\app-icon.ico"

if (-not (Test-Path -LiteralPath $compiler)) {
    throw "Ahk2Exe not found: $compiler"
}

if (-not (Test-Path -LiteralPath $base)) {
    throw "AutoHotkey v2 base executable not found: $base"
}

if (-not (Test-Path -LiteralPath $script)) {
    throw "Source script not found: $script"
}

if (Test-Path -LiteralPath $out) {
    Remove-Item -LiteralPath $out -Force
}

if (Test-Path -LiteralPath $icon) {
    & $compiler /in $script /out $out /base $base /icon $icon
} else {
    & $compiler /in $script /out $out /base $base
}

for ($i = 0; $i -lt 20 -and -not (Test-Path -LiteralPath $out); $i++) {
    Start-Sleep -Milliseconds 250
}

if (-not (Test-Path -LiteralPath $out)) {
    throw "Build failed: output was not created: $out"
}

Get-Item -LiteralPath $out | Select-Object FullName, Length, LastWriteTime
