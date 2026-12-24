param([string]$Root = (Join-Path $PSScriptRoot ".."))
# UpsiUI's logo (24 Dec 2026, the user's own picture: docs\logo-source.png, 1024 x 1024 with a see-through background)
# in every size it is used in:
#   img\octo\logo.tga   256 x 256  the About page (32-bit TGA, alpha)
#   docs\logo.png       512 x 512  web page, Discord
#   docs\avatar.png     512 x 512  the same on a dark ground (round pictures: nothing is cut off)
#   docs\banner.png     1280 x 640 the web page's top picture and link preview
#   docs\features.png   1600 x 1530 everything inside, for Discord and the web page
#   powershell -ExecutionPolicy Bypass -File tools\MakeUpsiLogo.ps1
Add-Type -AssemblyName System.Drawing
$ErrorActionPreference = "Stop"
$Root = (Resolve-Path $Root).Path
$fonts = New-Object System.Drawing.Text.PrivateFontCollection
$fonts.AddFontFile((Join-Path $Root "fonts\Expressway.ttf"))
$express = $fonts.Families[0]
$src = [System.Drawing.Bitmap]::FromFile((Join-Path $Root "docs\logo-source.png"))
# the art itself: x 97-926, y 140-912; cut as a square round its middle
$cut = [System.Drawing.Rectangle]::new(91, 105, 842, 842)

function Col([string]$hex, [int]$a = 255) {
  $v = [Convert]::ToInt32($hex, 16)
  [System.Drawing.Color]::FromArgb($a, ($v -shr 16) -band 255, ($v -shr 8) -band 255, $v -band 255)
}
function NewCanvas([int]$w, [int]$h) {
  $bmp = [System.Drawing.Bitmap]::new($w, $h, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = "AntiAlias"; $g.InterpolationMode = "HighQualityBicubic"; $g.PixelOffsetMode = "HighQuality"; $g.TextRenderingHint = "AntiAlias"
  $g.Clear([System.Drawing.Color]::Transparent)
  return $bmp, $g
}
function Emblem($g, [int]$x, [int]$y, [int]$size) {
  $g.DrawImage($src, [System.Drawing.Rectangle]::new($x, $y, $size, $size), $cut, [System.Drawing.GraphicsUnit]::Pixel)
}
function Night($g, [int]$w, [int]$h, $spots) {
  $g.Clear((Col "080d13"))
  foreach ($s in $spots) {
    $gp = New-Object System.Drawing.Drawing2D.GraphicsPath
    $gp.AddEllipse([single]($s[0] - $s[2]), [single]($s[1] - $s[2]), [single](2 * $s[2]), [single](2 * $s[2]))
    $pg = [System.Drawing.Drawing2D.PathGradientBrush]::new($gp)
    $pg.CenterColor = Col $s[3] $s[4]; $pg.SurroundColors = @((Col $s[3] 0))
    $g.FillPath($pg, $gp)
  }
}
# uncompressed 32-bit TGA, bottom-left origin (what 1.12 reads)
function SaveTga($bmp, [string]$path) {
  $w = $bmp.Width; $h = $bmp.Height
  $data = $bmp.LockBits([System.Drawing.Rectangle]::new(0, 0, $w, $h), "ReadOnly", "Format32bppArgb")
  $bytes = New-Object byte[] ($data.Stride * $h)
  [System.Runtime.InteropServices.Marshal]::Copy($data.Scan0, $bytes, 0, $bytes.Length); $bmp.UnlockBits($data)
  $bw = [System.IO.BinaryWriter]::new([System.IO.File]::Create($path))
  $bw.Write([byte[]](0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0)); $bw.Write([uint16]$w); $bw.Write([uint16]$h); $bw.Write([byte]32); $bw.Write([byte]8)
  for ($y = $h - 1; $y -ge 0; $y--) { $bw.Write($bytes, $y * $data.Stride, $w * 4) }
  $bw.Close()
}
$png = [System.Drawing.Imaging.ImageFormat]::Png
$c = NewCanvas 256 256; Emblem $c[1] 0 0 256; SaveTga $c[0] (Join-Path $Root "img\octo\logo.tga")
$c = NewCanvas 512 512; Emblem $c[1] 0 0 512; $c[0].Save((Join-Path $Root "docs\logo.png"), $png)
$c = NewCanvas 512 512; Night $c[1] 512 512 @(, @(256, 256, 330, "1f7f92", 110)); Emblem $c[1] 26 26 460
$c[0].Save((Join-Path $Root "docs\avatar.png"), $png)

# the banner and the poster are web pages (tools\art\*.html), drawn by Edge
$c = NewCanvas 900 900; Emblem $c[1] 0 0 900; $c[0].Save((Join-Path $Root "docs\logo-crop.png"), $png)
$edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
$tmp = Join-Path $env:TEMP "upsiui-art"
foreach ($p in @(@("banner", 1280, 640), @("features", 1600, 1530))) {
  $page = "file:///" + (Join-Path $PSScriptRoot "art\$($p[0]).html").Replace("\", "/")
  $shot = Join-Path $Root "docs\$($p[0]).png"
  Start-Process $edge -Wait -WindowStyle Hidden -ArgumentList "--headless=new", "--disable-gpu", "--hide-scrollbars", "--user-data-dir=`"$tmp`"", "--allow-file-access-from-files", "--window-size=$($p[1]),$($p[2])", "--screenshot=`"$shot`"", "`"$page`""
}
Remove-Item (Join-Path $Root "docs\logo-crop.png") # (only for the two pages)
$src.Dispose()
"logo.tga, logo.png, avatar.png, banner.png, features.png"
