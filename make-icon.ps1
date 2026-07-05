$ErrorActionPreference = "Stop"

Add-Type -AssemblyName System.Drawing

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$assets = Join-Path $root "assets"
New-Item -ItemType Directory -Force -Path $assets | Out-Null

$png256 = Join-Path $assets "app-icon-256.png"
$ico = Join-Path $assets "app-icon.ico"

function New-RoundedRectPath {
    param(
        [float]$X,
        [float]$Y,
        [float]$Width,
        [float]$Height,
        [float]$Radius
    )

    $path = [System.Drawing.Drawing2D.GraphicsPath]::new()
    $diameter = $Radius * 2
    $path.AddArc($X, $Y, $diameter, $diameter, 180, 90)
    $path.AddArc($X + $Width - $diameter, $Y, $diameter, $diameter, 270, 90)
    $path.AddArc($X + $Width - $diameter, $Y + $Height - $diameter, $diameter, $diameter, 0, 90)
    $path.AddArc($X, $Y + $Height - $diameter, $diameter, $diameter, 90, 90)
    $path.CloseFigure()
    return $path
}

function Draw-AppIcon {
    param([int]$Size)

    $bmp = [System.Drawing.Bitmap]::new($Size, $Size, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
    $g.Clear([System.Drawing.Color]::Transparent)

    $scale = $Size / 256.0

    $shadow = New-RoundedRectPath (18*$scale) (22*$scale) (220*$scale) (218*$scale) (48*$scale)
    $shadowBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(90, 0, 0, 0))
    $g.FillPath($shadowBrush, $shadow)

    $bg = New-RoundedRectPath (14*$scale) (14*$scale) (228*$scale) (228*$scale) (50*$scale)
    $bgBrush = [System.Drawing.Drawing2D.LinearGradientBrush]::new(
        [System.Drawing.RectangleF]::new(14*$scale, 14*$scale, 228*$scale, 228*$scale),
        [System.Drawing.Color]::FromArgb(255, 18, 24, 38),
        [System.Drawing.Color]::FromArgb(255, 5, 10, 20),
        [System.Drawing.Drawing2D.LinearGradientMode]::ForwardDiagonal
    )
    $g.FillPath($bgBrush, $bg)

    $borderPen = [System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(255, 84, 218, 255), [Math]::Max(2, 5*$scale))
    $g.DrawPath($borderPen, $bg)

    $key = New-RoundedRectPath (57*$scale) (64*$scale) (142*$scale) (120*$scale) (28*$scale)
    $keyBrush = [System.Drawing.Drawing2D.LinearGradientBrush]::new(
        [System.Drawing.RectangleF]::new(57*$scale, 64*$scale, 142*$scale, 120*$scale),
        [System.Drawing.Color]::FromArgb(255, 48, 57, 79),
        [System.Drawing.Color]::FromArgb(255, 20, 28, 44),
        [System.Drawing.Drawing2D.LinearGradientMode]::Vertical
    )
    $g.FillPath($keyBrush, $key)
    $keyPen = [System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(255, 148, 163, 184), [Math]::Max(1, 4*$scale))
    $g.DrawPath($keyPen, $key)

    $fontSize = [Math]::Max(10, 82*$scale)
    $font = [System.Drawing.Font]::new("Segoe UI Semibold", $fontSize, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
    $textBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(255, 245, 247, 250))
    $format = [System.Drawing.StringFormat]::new()
    $format.Alignment = [System.Drawing.StringAlignment]::Center
    $format.LineAlignment = [System.Drawing.StringAlignment]::Center
    $g.DrawString("F", $font, $textBrush, [System.Drawing.RectangleF]::new(57*$scale, 58*$scale, 142*$scale, 124*$scale), $format)

    $badge = New-RoundedRectPath (52*$scale) (184*$scale) (152*$scale) (36*$scale) (16*$scale)
    $badgeBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(255, 250, 204, 21))
    $g.FillPath($badgeBrush, $badge)

    if ($Size -ge 64) {
        $badgeFontSize = [Math]::Max(7, 24*$scale)
        $badgeFont = [System.Drawing.Font]::new("Segoe UI Semibold", $badgeFontSize, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
        $badgeTextBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(255, 17, 24, 39))
        $badgeFormat = [System.Drawing.StringFormat]::new()
        $badgeFormat.Alignment = [System.Drawing.StringAlignment]::Center
        $badgeFormat.LineAlignment = [System.Drawing.StringAlignment]::Center
        $g.DrawString("AUTO", $badgeFont, $badgeTextBrush, [System.Drawing.RectangleF]::new(52*$scale, 181*$scale, 152*$scale, 39*$scale), $badgeFormat)
        foreach ($obj in @($badgeFont, $badgeTextBrush, $badgeFormat)) {
            if ($null -ne $obj) { $obj.Dispose() }
        }
    }

    foreach ($obj in @($shadow, $shadowBrush, $bg, $bgBrush, $borderPen, $key, $keyBrush, $keyPen, $font, $textBrush, $format, $badge, $badgeBrush, $g)) {
        if ($null -ne $obj) { $obj.Dispose() }
    }

    return $bmp
}

function Save-Png {
    param([System.Drawing.Bitmap]$Bitmap, [string]$Path)
    $Bitmap.Save($Path, [System.Drawing.Imaging.ImageFormat]::Png)
}

function Write-Ico {
    param(
        [string]$Path,
        [byte[][]]$PngEntries,
        [int[]]$Sizes
    )

    $fs = [System.IO.File]::Open($Path, [System.IO.FileMode]::Create, [System.IO.FileAccess]::Write)
    $bw = [System.IO.BinaryWriter]::new($fs)
    try {
        $count = [UInt16]$PngEntries.Count
        $bw.Write([UInt16]0)
        $bw.Write([UInt16]1)
        $bw.Write($count)

        $offset = 6 + (16 * $count)
        for ($i = 0; $i -lt $count; $i++) {
            $size = $Sizes[$i]
            $entrySize = $size
            if ($size -eq 256) {
                $entrySize = 0
            }
            $bw.Write([byte]$entrySize)
            $bw.Write([byte]$entrySize)
            $bw.Write([byte]0)
            $bw.Write([byte]0)
            $bw.Write([UInt16]1)
            $bw.Write([UInt16]32)
            $bw.Write([UInt32]$PngEntries[$i].Length)
            $bw.Write([UInt32]$offset)
            $offset += $PngEntries[$i].Length
        }

        foreach ($entry in $PngEntries) {
            $bw.Write($entry)
        }
    } finally {
        $bw.Dispose()
        $fs.Dispose()
    }
}

$sizes = @(256, 128, 64, 48, 32, 16)
$entries = New-Object System.Collections.Generic.List[byte[]]

foreach ($size in $sizes) {
    $bmp = Draw-AppIcon -Size $size
    try {
        if ($size -eq 256) {
            Save-Png -Bitmap $bmp -Path $png256
        }

        $stream = [System.IO.MemoryStream]::new()
        $bmp.Save($stream, [System.Drawing.Imaging.ImageFormat]::Png)
        $entries.Add($stream.ToArray())
        $stream.Dispose()
    } finally {
        $bmp.Dispose()
    }
}

Write-Ico -Path $ico -PngEntries $entries.ToArray() -Sizes $sizes

Get-Item -LiteralPath $png256, $ico | Select-Object FullName, Length, LastWriteTime
