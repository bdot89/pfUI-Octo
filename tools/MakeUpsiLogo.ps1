param([string]$Root = (Join-Path $PSScriptRoot ".."))
# Draws UpsiUI's logo (24 Dec 2026, the new name): the Greek letter upsilon in light blue, "UPSI" light blue + "UI" white.
#   img\octo\logo.tga   256 x 128  the About page's logo (32-bit TGA, alpha)
#   docs\logo.png       560 x 256  the same for the web page
#   docs\avatar.png     512 x 512  the mark alone, for Discord and GitHub
#   docs\banner.png     1280 x 640 the web page's top picture and link preview (uses docs\layouts.jpg, meters.jpg, gear.jpg)
#   powershell -ExecutionPolicy Bypass -File tools\MakeUpsiLogo.ps1
Add-Type -AssemblyName System.Drawing
$ErrorActionPreference = "Stop"
$Root = (Resolve-Path $Root).Path
$fonts = New-Object System.Drawing.Text.PrivateFontCollection
$fonts.AddFontFile((Join-Path $Root "fonts\BigNoodleTitling.ttf"))
$fonts.AddFontFile((Join-Path $Root "fonts\Expressway.ttf"))
$noodle = $fonts.Families | Where-Object { $_.Name -like "*Noodle*" } | Select-Object -First 1
$express = $fonts.Families | Where-Object { $_.Name -like "*Expressway*" } | Select-Object -First 1

function Col([string]$hex, [int]$a = 255) {
  $v = [Convert]::ToInt32($hex, 16)
  [System.Drawing.Color]::FromArgb($a, ($v -shr 16) -band 255, ($v -shr 8) -band 255, $v -band 255)
}
function Pt([double]$x, [double]$y) { [System.Drawing.PointF]::new([single]$x, [single]$y) }
function NewCanvas([int]$w, [int]$h) {
  $bmp = [System.Drawing.Bitmap]::new($w, $h, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
  $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
  $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
  $g.Clear([System.Drawing.Color]::Transparent)
  return $bmp, $g
}
# a shape with a soft glow, a dark edge and a top-to-bottom colour
function Shape($g, $path, [double]$edge, [string]$top, [string]$bottom, [int]$glow) {
  for ($i = 7; $i -ge 1; $i--) {
    $pen = [System.Drawing.Pen]::new((Col "33b3ff" ([int]($glow * (8 - $i) / 7))), [single]($edge * 1.1 * $i + $edge))
    $pen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
    $g.DrawPath($pen, $path)
  }
  $pen = [System.Drawing.Pen]::new((Col "05070c"), [single]($edge * 2))
  $pen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
  $g.DrawPath($pen, $path)
  $r = $path.GetBounds()
  $b = [System.Drawing.Drawing2D.LinearGradientBrush]::new((Pt $r.Left ($r.Top - 1)), (Pt $r.Left ($r.Bottom + 1)), (Col $top), (Col $bottom))
  $g.FillPath($b, $path)
}
# the upsilon: two arms that curl outwards at the top and meet in a straight stem; s = height
function Mark($g, [double]$x, [double]$y, [double]$s, [int]$glow) {
  $u = $s / 100
  $p = New-Object System.Drawing.Drawing2D.GraphicsPath
  $p.FillMode = [System.Drawing.Drawing2D.FillMode]::Winding
  $P2 = { param([double]$a, [double]$b) Pt ($x + $a * $u) ($y + $b * $u) }
  $p.StartFigure()
  $p.AddLine((& $P2 41 100), (& $P2 41 62))
  $p.AddBezier((& $P2 41 62), (& $P2 41 38), (& $P2 33 19), (& $P2 19 19))
  $p.AddBezier((& $P2 19 19), (& $P2 12 19), (& $P2 9 24), (& $P2 9 32))
  $p.AddLine((& $P2 9 32), (& $P2 -1 32))
  $p.AddBezier((& $P2 -1 32), (& $P2 -1 11), (& $P2 8 0), (& $P2 22 0))
  $p.AddBezier((& $P2 22 0), (& $P2 37 0), (& $P2 46 11), (& $P2 50 32))
  $p.AddBezier((& $P2 50 32), (& $P2 54 11), (& $P2 63 0), (& $P2 78 0))
  $p.AddBezier((& $P2 78 0), (& $P2 92 0), (& $P2 101 11), (& $P2 101 32))
  $p.AddLine((& $P2 101 32), (& $P2 91 32))
  $p.AddBezier((& $P2 91 32), (& $P2 91 24), (& $P2 88 19), (& $P2 81 19))
  $p.AddBezier((& $P2 81 19), (& $P2 67 19), (& $P2 59 38), (& $P2 59 62))
  $p.AddLine((& $P2 59 62), (& $P2 59 100))
  $p.CloseFigure()
  Shape $g $p ($s * .018) "7fd4ff" "1f8fe6" $glow
}
function Word($g, [string]$text, [double]$x, [double]$y, [double]$em, [string]$top, [string]$bottom, [int]$glow) {
  $p = New-Object System.Drawing.Drawing2D.GraphicsPath
  $p.AddString($text, $noodle, 0, [single]$em, (Pt 0 0), [System.Drawing.StringFormat]::GenericTypographic)
  $r = $p.GetBounds()
  $m = New-Object System.Drawing.Drawing2D.Matrix
  $m.Translate([single]($x - $r.Left), [single]($y - $r.Top))
  $p.Transform($m)
  Shape $g $p ($em * .014) $top $bottom $glow
  return $p.GetBounds()
}
# mark + word + byline, cut to what was drawn
function LogoImage([int]$w, [int]$h, [bool]$byline, [bool]$atLeft = $false) {
  $c = NewCanvas 2048 640; $g = $c[1]
  Mark $g 60 80 400 12
  $a = Word $g "UPSI" 530 100 420 "7fd4ff" "1f8fe6" 8
  $b = Word $g "UI" ($a.Right + 26) 100 420 "ffffff" "cfdcec" 5
  if ($byline) {
    $bf = [System.Drawing.Font]::new($express, [single]74, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Pixel)
    $bp = New-Object System.Drawing.Drawing2D.GraphicsPath
    $bp.AddString("by Bdot89", $express, 0, [single]74, (Pt 528 ($a.Bottom + 26)), [System.Drawing.StringFormat]::GenericTypographic)
    $pen = [System.Drawing.Pen]::new((Col "05070c" 220), [single]9); $pen.LineJoin = "Round"
    $g.DrawPath($pen, $bp); $g.FillPath([System.Drawing.SolidBrush]::new((Col "c9d6e8")), $bp)
  }
  $cw = $b.Right + 60; $ch = 560.0
  $o = NewCanvas $w $h
  $s = [math]::Min($w / $cw, $h / $ch)
  $ox = $(if ($atLeft) { 0 } else { ($w - $cw * $s) / 2 })
  $o[1].DrawImage($c[0], [System.Drawing.RectangleF]::new([single]$ox, [single](($h - $ch * $s) / 2), [single]($cw * $s), [single]($ch * $s)),
    [System.Drawing.RectangleF]::new(0, 0, [single]$cw, [single]$ch), [System.Drawing.GraphicsUnit]::Pixel)
  return $o[0]
}
# uncompressed 32-bit TGA, bottom-left origin (what 1.12 reads)
function SaveTga($bmp, [string]$path) {
  $w = $bmp.Width; $h = $bmp.Height
  $bw = [System.IO.BinaryWriter]::new([System.IO.File]::Create($path))
  $bw.Write([byte[]](0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0)); $bw.Write([uint16]$w); $bw.Write([uint16]$h); $bw.Write([byte]32); $bw.Write([byte]8)
  $data = $bmp.LockBits([System.Drawing.Rectangle]::new(0, 0, $w, $h), "ReadOnly", "Format32bppArgb")
  $bytes = New-Object byte[] ($data.Stride * $h)
  [System.Runtime.InteropServices.Marshal]::Copy($data.Scan0, $bytes, 0, $bytes.Length); $bmp.UnlockBits($data)
  for ($y = $h - 1; $y -ge 0; $y--) { $bw.Write($bytes, $y * $data.Stride, $w * 4) }
  $bw.Close()
}
function Night($g, [int]$w, [int]$h) {
  $g.Clear((Col "0b0e14"))
  foreach ($spot in @(@(.85, .05, 1.1, "33b3ff", 70), @(.1, 1.0, 1.0, "9a6bff", 45))) {
    $d = $spot[2] * [math]::Max($w, $h) * .8
    $gp = New-Object System.Drawing.Drawing2D.GraphicsPath
    $gp.AddEllipse([single]($spot[0] * $w - $d / 2), [single]($spot[1] * $h - $d / 2), [single]$d, [single]$d)
    $pg = [System.Drawing.Drawing2D.PathGradientBrush]::new($gp)
    $pg.CenterColor = Col $spot[3] $spot[4]; $pg.SurroundColors = @((Col $spot[3] 0))
    $g.FillPath($pg, $gp)
  }
}
$png = [System.Drawing.Imaging.ImageFormat]::Png
SaveTga (LogoImage 256 128 $true) (Join-Path $Root "img\octo\logo.tga")
(LogoImage 560 256 $true).Save((Join-Path $Root "docs\logo.png"), $png)
$c = NewCanvas 512 512
Night $c[1] 512 512
Mark $c[1] 116 116 280 14
$c[0].Save((Join-Path $Root "docs\avatar.png"), $png)
$c = NewCanvas 1280 640; $g = $c[1]
Night $g 1280 640
$g.DrawImage((LogoImage 640 200 $false $true), 37, 14)
$White = [System.Drawing.SolidBrush]::new((Col "e9eef6")); $Soft = [System.Drawing.SolidBrush]::new((Col "9fb3c8"))
$g.TextRenderingHint = "AntiAlias"
$g.DrawString("Your whole interface in one addon, for OctoWoW (1.12)", [System.Drawing.Font]::new($express, [single]30, 0, 2), $White, [single]56, [single]214)
$g.DrawString("Formerly pfUI Octo  -  by Bdot89, based on pfUI by Shagu", [System.Drawing.Font]::new($express, [single]22, 0, 2), $Soft, [single]56, [single]256)
$x = 56
foreach ($name in @("layouts.jpg", "meters.jpg", "gear.jpg")) {
  $img = [System.Drawing.Image]::FromFile((Join-Path $Root "docs\$name"))
  # each picture fills the same box, cut at the bottom / sides, never stretched
  $bw2 = 376; $bh = 290; $s = [math]::Max($bw2 / $img.Width, $bh / ($img.Height * .94))
  $g.FillRectangle([System.Drawing.SolidBrush]::new((Col "33b3ff")), [single]($x - 2), 312, [single]($bw2 + 4), [single]($bh + 4))
  $g.DrawImage($img, [System.Drawing.RectangleF]::new($x, 314, $bw2, $bh), [System.Drawing.RectangleF]::new(0, [single]($img.Height * .06), [single]($bw2 / $s), [single]($bh / $s)), [System.Drawing.GraphicsUnit]::Pixel)
  $img.Dispose(); $x += $bw2 + 20
}
$c[0].Save((Join-Path $Root "docs\banner.png"), $png)
"logo.tga, logo.png, avatar.png, banner.png"
