$ErrorActionPreference = "Stop"

Add-Type -AssemblyName System.Drawing

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$outDir = Join-Path $root "assets\icon-variants"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

function New-RoundedRectPath {
    param([float]$X, [float]$Y, [float]$Width, [float]$Height, [float]$Radius)
    $path = [System.Drawing.Drawing2D.GraphicsPath]::new()
    $d = $Radius * 2
    $path.AddArc($X, $Y, $d, $d, 180, 90)
    $path.AddArc($X + $Width - $d, $Y, $d, $d, 270, 90)
    $path.AddArc($X + $Width - $d, $Y + $Height - $d, $d, $d, 0, 90)
    $path.AddArc($X, $Y + $Height - $d, $d, $d, 90, 90)
    $path.CloseFigure()
    return $path
}

function New-Canvas {
    $bmp = [System.Drawing.Bitmap]::new(256, 256, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
    $g.Clear([System.Drawing.Color]::Transparent)

    $bg = New-RoundedRectPath 14 14 228 228 48
    $bgBrush = [System.Drawing.Drawing2D.LinearGradientBrush]::new(
        [System.Drawing.RectangleF]::new(14, 14, 228, 228),
        [System.Drawing.Color]::FromArgb(255, 18, 24, 38),
        [System.Drawing.Color]::FromArgb(255, 5, 10, 20),
        [System.Drawing.Drawing2D.LinearGradientMode]::ForwardDiagonal
    )
    $g.FillPath($bgBrush, $bg)
    $g.DrawPath([System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(255, 84, 218, 255), 5), $bg)
    $bg.Dispose()
    $bgBrush.Dispose()

    return @{ Bitmap = $bmp; Graphics = $g }
}

function Draw-Key {
    param(
        [System.Drawing.Graphics]$G,
        [float]$X,
        [float]$Y,
        [float]$W,
        [float]$H,
        [float]$FontSize = 84,
        [string]$Text = "F",
        [int]$Alpha = 255
    )

    $key = New-RoundedRectPath $X $Y $W $H 28
    $brush = [System.Drawing.Drawing2D.LinearGradientBrush]::new(
        [System.Drawing.RectangleF]::new($X, $Y, $W, $H),
        [System.Drawing.Color]::FromArgb($Alpha, 48, 57, 79),
        [System.Drawing.Color]::FromArgb($Alpha, 20, 28, 44),
        [System.Drawing.Drawing2D.LinearGradientMode]::Vertical
    )
    $G.FillPath($brush, $key)
    $G.DrawPath([System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb($Alpha, 148, 163, 184), 4), $key)

    $font = [System.Drawing.Font]::new("Segoe UI Semibold", $FontSize, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
    $textBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb($Alpha, 245, 247, 250))
    $format = [System.Drawing.StringFormat]::new()
    $format.Alignment = [System.Drawing.StringAlignment]::Center
    $format.LineAlignment = [System.Drawing.StringAlignment]::Center
    $G.DrawString($Text, $font, $textBrush, [System.Drawing.RectangleF]::new($X, $Y - 5, $W, $H), $format)

    foreach ($obj in @($key, $brush, $font, $textBrush, $format)) { $obj.Dispose() }
}

function Save-Variant {
    param([string]$Name, [scriptblock]$Draw)
    $canvas = New-Canvas
    try {
        & $Draw $canvas.Graphics
        $path = Join-Path $outDir "$Name.png"
        $canvas.Bitmap.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
        return $path
    } finally {
        $canvas.Graphics.Dispose()
        $canvas.Bitmap.Dispose()
    }
}

$paths = @()

$paths += Save-Variant "01-minimal-key" {
    param($g)
    Draw-Key $g 52 61 152 134 92
}

$paths += Save-Variant "02-double-key-repeat" {
    param($g)
    Draw-Key $g 72 54 126 108 62 "F" 125
    Draw-Key $g 49 82 146 122 82
}

$paths += Save-Variant "03-dialogue-bubble" {
    param($g)
    Draw-Key $g 50 58 150 124 82
    $bubble = New-RoundedRectPath 67 182 122 34 13
    $g.FillPath([System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(255, 250, 204, 21)), $bubble)
    $tail = [System.Drawing.PointF[]]@(
        [System.Drawing.PointF]::new(103, 214),
        [System.Drawing.PointF]::new(123, 214),
        [System.Drawing.PointF]::new(107, 230)
    )
    $g.FillPolygon([System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(255, 250, 204, 21)), $tail)
    $bubble.Dispose()
}

$paths += Save-Variant "04-on-switch" {
    param($g)
    Draw-Key $g 50 53 150 120 82
    $track = New-RoundedRectPath 67 190 122 32 16
    $g.FillPath([System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(255, 34, 197, 94)), $track)
    $g.FillEllipse([System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(255, 245, 247, 250)), 154, 194, 24, 24)
    $track.Dispose()
}

$paths += Save-Variant "05-auto-badge" {
    param($g)
    Draw-Key $g 50 52 150 118 82
    $badge = New-RoundedRectPath 52 184 152 36 16
    $g.FillPath([System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(255, 250, 204, 21)), $badge)
    $font = [System.Drawing.Font]::new("Segoe UI Semibold", 24, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
    $format = [System.Drawing.StringFormat]::new()
    $format.Alignment = [System.Drawing.StringAlignment]::Center
    $format.LineAlignment = [System.Drawing.StringAlignment]::Center
    $g.DrawString("AUTO", $font, [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(255, 17, 24, 39)), [System.Drawing.RectangleF]::new(52, 181, 152, 39), $format)
    $badge.Dispose()
    $font.Dispose()
    $format.Dispose()
}

$paths += Save-Variant "06-clean-letter" {
    param($g)
    $font = [System.Drawing.Font]::new("Segoe UI Semibold", 118, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
    $format = [System.Drawing.StringFormat]::new()
    $format.Alignment = [System.Drawing.StringAlignment]::Center
    $format.LineAlignment = [System.Drawing.StringAlignment]::Center
    $g.DrawString("F", $font, [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(255, 245, 247, 250)), [System.Drawing.RectangleF]::new(0, 39, 256, 150), $format)
    $bar = New-RoundedRectPath 75 185 106 12 6
    $g.FillPath([System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(255, 250, 204, 21)), $bar)
    $font.Dispose()
    $format.Dispose()
    $bar.Dispose()
}

# Contact sheet.
$tileW = 190
$tileH = 226
$sheet = [System.Drawing.Bitmap]::new($tileW * 3, $tileH * 2, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$sg = [System.Drawing.Graphics]::FromImage($sheet)
$sg.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$sg.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
$sg.Clear([System.Drawing.Color]::FromArgb(255, 245, 247, 250))
$labelFont = [System.Drawing.Font]::new("Segoe UI", 13, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Pixel)
$labelBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(255, 31, 41, 55))

for ($i = 0; $i -lt $paths.Count; $i++) {
    $img = [System.Drawing.Image]::FromFile($paths[$i])
    try {
        $col = $i % 3
        $row = [Math]::Floor($i / 3)
        $x = $col * $tileW
        $y = $row * $tileH
        $sg.DrawImage($img, $x + 31, $y + 12, 128, 128)
        $name = [System.IO.Path]::GetFileNameWithoutExtension($paths[$i])
        $sg.DrawString($name, $labelFont, $labelBrush, [System.Drawing.RectangleF]::new($x + 8, $y + 152, $tileW - 16, 50))
    } finally {
        $img.Dispose()
    }
}

$sheetPath = Join-Path $outDir "contact-sheet.png"
$sheet.Save($sheetPath, [System.Drawing.Imaging.ImageFormat]::Png)
$sg.Dispose()
$sheet.Dispose()
$labelFont.Dispose()
$labelBrush.Dispose()

Get-ChildItem -LiteralPath $outDir -Filter "*.png" | Select-Object FullName, Length, LastWriteTime
