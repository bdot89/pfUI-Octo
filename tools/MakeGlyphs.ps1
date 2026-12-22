param([string]$Out = (Join-Path $PSScriptRoot "..\img\octo\glyphs.tga"), [string]$Png = "")
# Draws img\octo\glyphs.tga: small one-colour menu icons for the flat micro menu (modules\panel.lua) and the map's
# side bar (modules\minimap-style.lua). Our own drawings. 256 x 64, cells of 32: character, spellbook, talents, quest,
# friends, map, menu, help / options. White on clear, 32-bit TGA. Drawn four times as big, then made smaller.
#   powershell -ExecutionPolicy Bypass -File tools\MakeGlyphs.ps1
Add-Type -AssemblyName System.Drawing
$k = 128
$big = New-Object Drawing.Bitmap (8 * $k), (2 * $k), ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [Drawing.Graphics]::FromImage($big)
$g.SmoothingMode = "AntiAlias"
$w = New-Object Drawing.SolidBrush ([Drawing.Color]::White)
function P($t) { $g.ResetTransform(); $g.TranslateTransform(($t % 8) * $k, [math]::Floor($t / 8) * $k) }
function Poly($a) { $pts = @(); for ($i = 0; $i -lt $a.Count; $i += 2) { $pts += New-Object Drawing.PointF $a[$i], $a[$i + 1] }; $g.FillPolygon($w, [Drawing.PointF[]]$pts) }
function Person($cx, $s) {
  $g.FillEllipse($w, $cx - 20 * $s, 64 - 50 * $s, 40 * $s, 40 * $s)
  $g.FillPie($w, $cx - 38 * $s, 64 - 2 * $s, 76 * $s, 96 * $s, 180, 180)
}
# 0 character
P 0; Person 64 1.05
# 1 spellbook: an open book
P 1; Poly @(12,30, 36,24, 59,34, 59,106, 36,96, 12,102); Poly @(116,30, 92,24, 69,34, 69,106, 92,96, 116,102)
# 2 talents: a small tree of points
P 2
$pen = New-Object Drawing.Pen ([Drawing.Color]::White), 9
$g.DrawLine($pen, 64, 28, 28, 98); $g.DrawLine($pen, 64, 28, 100, 98); $g.DrawLine($pen, 64, 28, 64, 98)
$g.FillEllipse($w, 46, 10, 36, 36); foreach ($x in 12, 48, 84) { $g.FillEllipse($w, $x, 82, 32, 32) }
# 3 quest
P 3; Poly @(50,12, 78,12, 73,80, 55,80); $g.FillEllipse($w, 51, 90, 26, 26)
# 4 friends
P 4; Person 40 0.8; Person 88 0.8
# 5 map: folded in three
P 5; Poly @(12,28, 42,18, 42,98, 12,108); Poly @(48,18, 80,30, 80,110, 48,98); Poly @(86,30, 116,20, 116,100, 86,110)
# 6 menu
P 6; foreach ($y in 28, 56, 84) { $g.FillRectangle($w, 16, $y, 96, 15) }
# 7 help
P 7
$pen2 = New-Object Drawing.Pen ([Drawing.Color]::White), 18
$g.DrawArc($pen2, 38, 20, 52, 48, 170, 235); $g.DrawLine($pen2, 64, 62, 64, 84); $g.FillEllipse($w, 53, 94, 22, 22)
# 8 options: a cog
P 8
for ($i = 0; $i -lt 8; $i++) {
  P 8; $g.TranslateTransform(64, 64); $g.RotateTransform($i * 45); $g.FillRectangle($w, -11, -54, 22, 26)
}
P 8; $pen3 = New-Object Drawing.Pen ([Drawing.Color]::White), 22; $g.DrawEllipse($pen3, 35, 35, 58, 58)
$g.Dispose()
$W2 = 256; $H2 = 64
$buf = New-Object byte[] (18 + $W2 * $H2 * 4)
$buf[2] = 2; $buf[12] = 0; $buf[13] = 1; $buf[14] = 64; $buf[16] = 32; $buf[17] = 8
$rect = New-Object Drawing.Rectangle 0, 0, $big.Width, $big.Height
$d = $big.LockBits($rect, "ReadOnly", "Format32bppArgb")
$raw = New-Object byte[] ($d.Stride * $big.Height)
[Runtime.InteropServices.Marshal]::Copy($d.Scan0, $raw, 0, $raw.Length)
$big.UnlockBits($d)
for ($y = 0; $y -lt $H2; $y++) { for ($x = 0; $x -lt $W2; $x++) {
  $sum = 0
  for ($j = 0; $j -lt 4; $j++) { for ($i = 0; $i -lt 4; $i++) { $sum += $raw[($y * 4 + $j) * $d.Stride + ($x * 4 + $i) * 4 + 3] } }
  $o = 18 + (($H2 - 1 - $y) * $W2 + $x) * 4
  $buf[$o] = 255; $buf[$o + 1] = 255; $buf[$o + 2] = 255; $buf[$o + 3] = [byte][math]::Round($sum / 16)
} }
[IO.File]::WriteAllBytes($Out, $buf)
if ($Png) { $c = New-Object Drawing.Bitmap $big.Width, $big.Height; $h = [Drawing.Graphics]::FromImage($c); $h.Clear([Drawing.Color]::Black); $h.DrawImage($big, 0, 0); $c.Save($Png); $h.Dispose() }
"glyphs: $Out"
