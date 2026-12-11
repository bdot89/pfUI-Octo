# The Christmas skin of the options window (10 Dec 2026): cuts the user's picture (docs\src\xmas-skin.png, 1024 x 1024)
# into the textures modules\xmas-skin.lua draws. Run again after changing the picture:
#   powershell -ExecutionPolicy Bypass -File tools\MakeXmasArt.ps1 [-Check <dir for check pictures>]
# Writes img\xmas\:
#   frame1-4.tga  4 x 512 x 512  the whole frame: pink edges cleaned, painted words and buttons wiped off the header and
#                              footer bars, the pages cut out (only the frost and the gold divider stay), the bulbs dimmed
#   bg.tga         256 x 256   the dark pine green behind the pages (follows the Background slider)
#   button.tga     256 x 64    the red button without words, 180 x 60 used, 40 px ends
#   plate.tga      512 x 64    a card's label bar, 421 x 63 used, 64 px ends
#   tick-off / tick-on.tga     the tick box (64 x 64, drawn here)
#   flake.tga / glow.tga       the slider's snowflake, a bulb's light (64 x 64, drawn here)
#   ic-*.tga       32 x 32    the pictures on the header buttons and OctoLoot (drawn here)
# and prints the bulbs' places (picture px): X.BULBS in modules\xmas-skin.lua.
param([string]$Check = "")
$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Drawing
$root = Split-Path $PSScriptRoot
$src = Join-Path $root "docs\src\xmas-skin.png"
$out = Join-Path $root "img\xmas"
if (-not (Test-Path $out)) { New-Item -ItemType Directory $out | Out-Null }

$code = @"
using System; using System.Collections.Generic; using System.Drawing; using System.Drawing.Imaging;
using System.Drawing.Drawing2D; using System.IO; using System.Runtime.InteropServices;
public class Xm {
  public int W, H; public byte[] P; // BGRA
  public static Xm Load(string f) {
    using (var b0 = new Bitmap(f)) return From(b0);
  }
  public static Xm From(Bitmap b) {
    var x = new Xm(); x.W = b.Width; x.H = b.Height; x.P = new byte[x.W * x.H * 4];
    var d = b.LockBits(new Rectangle(0, 0, x.W, x.H), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
    for (int y = 0; y < x.H; y++) Marshal.Copy(d.Scan0 + y * d.Stride, x.P, y * x.W * 4, x.W * 4);
    b.UnlockBits(d); return x;
  }
  public static Xm Blank(int w, int h) { var x = new Xm(); x.W = w; x.H = h; x.P = new byte[w * h * 4]; return x; }
  public Xm Copy() { var x = Blank(W, H); Array.Copy(P, x.P, P.Length); return x; }
  public Bitmap Bmp() {
    var b = new Bitmap(W, H, PixelFormat.Format32bppArgb);
    var d = b.LockBits(new Rectangle(0, 0, W, H), ImageLockMode.WriteOnly, PixelFormat.Format32bppArgb);
    for (int y = 0; y < H; y++) Marshal.Copy(P, y * W * 4, d.Scan0 + y * d.Stride, W * 4);
    b.UnlockBits(d); return b;
  }
  public void Tga(string f) {
    using (var w = new BinaryWriter(File.Create(f))) {
      w.Write(new byte[] { 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0 });
      w.Write((short)W); w.Write((short)H); w.Write((byte)32); w.Write((byte)0x28); w.Write(P);
    }
  }
  int I(int x, int y) { return (y * W + x) * 4; }
  static byte B(double v) { return (byte)(v < 0 ? 0 : v > 255 ? 255 : v + .5); }
  static double Cl(double v) { return v < 0 ? 0 : v > 1 ? 1 : v; }
  static double Sm(double v) { v = Cl(v); return v * v * (3 - 2 * v); }

  // the pink the picture stood on: taken out of every pixel it mixed into
  public void Despill() {
    for (int i = 0; i < P.Length; i += 4) {
      double b = P[i], g = P[i + 1], r = P[i + 2];
      double m = Math.Min(r, b) - g;
      if (m < 14 || P[i + 3] == 0) continue;
      double t = Cl((m - 8) / 190);
      if (t > .62) { P[i] = P[i + 1] = P[i + 2] = P[i + 3] = 0; continue; }
      double k = 1 - t;
      P[i] = B(Math.Min((b - t * 255) / k, g / k + 14)); P[i + 1] = B(g / k); P[i + 2] = B((r - t * 255) / k);
      P[i + 3] = B(P[i + 3] * (1 - Sm(t * 1.5)));
    }
  }
  // the colour of a short column run, words kept out by taking the middle value
  double[] Edge(int x, int dir, int y) {
    var s = new List<double[]>();
    for (int k = 0; k < 5; k++) for (int dy = -1; dy <= 1; dy++) { int i = I(x + dir * k, y + dy); s.Add(new double[] { P[i], P[i + 1], P[i + 2] }); }
    var o = new double[3];
    for (int c = 0; c < 3; c++) { var v = new List<double>(); foreach (var q in s) v.Add(q[c]); v.Sort(); o[c] = v[v.Count / 2]; }
    return o;
  }
  // wipes x1..x2 by running each row's colour from its left side to its right side (a little grain so it is not flat)
  public void Wipe(int x1, int y1, int x2, int y2) {
    var rnd = new Random(7);
    for (int y = y1; y <= y2; y++) {
      var a = Edge(x1 - 1, -1, y); var b = Edge(x2 + 1, 1, y);
      for (int x = x1; x <= x2; x++) {
        double t = Sm((x - x1 + 1.0) / (x2 - x1 + 2.0)), n = rnd.NextDouble() * 3 - 1.5; int i = I(x, y);
        for (int c = 0; c < 3; c++) P[i + c] = B(a[c] + (b[c] - a[c]) * t + n);
        P[i + 3] = 255;
      }
    }
  }
  // the same from its left side only (the red bow stands at the right end)
  public void WipeL(int x1, int y1, int x2, int y2) {
    var rnd = new Random(9);
    for (int y = y1; y <= y2; y++) {
      var a = Edge(x1 - 1, -1, y);
      for (int x = x1; x <= x2; x++) { double n = rnd.NextDouble() * 3 - 1.5; int i = I(x, y); for (int c = 0; c < 3; c++) P[i + c] = B(a[c] + n); P[i + 3] = 255; }
    }
  }
  // cuts the pages out; frost (pale, bluish or white) stays with see-through-ness from its brightness
  public void Open(int x1, int y1, int x2, int y2, int[][] frost) {
    for (int y = y1; y <= y2; y++) for (int x = x1; x <= x2; x++) {
      int i = I(x, y); bool keep = false;
      foreach (var f in frost) if (x >= f[0] && x <= f[2] && y >= f[1] && y <= f[3]) keep = true;
      double b = P[i], g = P[i + 1], r = P[i + 2], l = (r + g + b) / 3;
      double a = keep && b >= r - 6 ? Sm((l - 52) / 150) * .85 : 0;
      if (a <= .02) { P[i] = P[i + 1] = P[i + 2] = P[i + 3] = 0; continue; }
      P[i] = B(Math.Max(b, 170 + 80 * a)); P[i + 1] = B(Math.Max(g, 135 + 100 * a)); P[i + 2] = B(Math.Max(r, 85 + 140 * a));
      P[i + 3] = B(255 * a);
    }
  }
  public void Paste(Xm s, int sx, int sy, int w, int h, int dx, int dy) { // over
    for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) {
      int a = s.I(sx + x, sy + y), b = I(dx + x, dy + y); double k = s.P[a + 3] / 255.0, u = P[b + 3] / 255.0, o = k + u * (1 - k);
      if (k <= 0) continue;
      for (int c = 0; c < 3; c++) P[b + c] = B((s.P[a + c] * k + P[b + c] * u * (1 - k)) / o);
      P[b + 3] = B(o * 255);
    }
  }
  public Xm Scale(int sx, int sy, int sw, int sh, int ow, int oh, int cw, int ch) {
    var o = new Bitmap(cw, ch, PixelFormat.Format32bppArgb);
    using (var s = Bmp()) using (var g = Graphics.FromImage(o)) using (var ia = new ImageAttributes()) {
      g.InterpolationMode = InterpolationMode.HighQualityBicubic; g.PixelOffsetMode = PixelOffsetMode.HighQuality;
      g.CompositingMode = CompositingMode.SourceCopy; ia.SetWrapMode(WrapMode.TileFlipXY);
      g.DrawImage(s, new Rectangle(0, 0, ow, oh), sx, sy, sw, sh, GraphicsUnit.Pixel, ia);
    }
    var r = From(o); o.Dispose(); return r;
  }
  // an unlit bulb: its glare taken down, most of its colour out (the game draws the light over it)
  public void Dim(int cx, int cy) {
    for (int y = Math.Max(0, cy - 9); y <= Math.Min(H - 1, cy + 9); y++) for (int x = Math.Max(0, cx - 9); x <= Math.Min(W - 1, cx + 9); x++) {
      double d = Math.Sqrt((x - cx) * (x - cx) + (y - cy) * (y - cy)); double k = Sm((9.5 - d) / 5); if (k <= 0) continue;
      int i = I(x, y); double l = (P[i] + P[i + 1] + P[i + 2]) / 3.0; double hot = Sm((l - 60) / 90) * k;
      for (int c = 0; c < 3; c++) P[i + c] = B(P[i + c] * (1 - .62 * hot) + 0 * l);
    }
  }
}
"@
Add-Type -TypeDefinition $code -ReferencedAssemblies System.Drawing
function Boxes($list) { $a = New-Object 'int[][]' $list.Count; for ($i = 0; $i -lt $list.Count; $i++) { $a[$i] = [int[]]$list[$i] }; , $a }

$org = [Xm]::Load($src)
$p = $org.Copy()
$p.Despill()

# the bulbs in the picture, in order round the window (1 = a pale blue one); found by eye on an enlarged picture
$bulbs = @(@(20, 218), @(41, 224), @(33, 205), @(32, 165), @(38, 152), @(24, 144), @(101, 90), @(138, 100), @(152, 89), @(165, 91), @(182, 100, 1),
  @(210, 107), @(223, 97), @(233, 115), @(256, 117), @(282, 115), @(304, 108), @(321, 99), @(360, 106), @(364, 94), @(370, 77), @(393, 51), @(403, 76),
  @(410, 103), @(441, 73), @(470, 123), @(554, 124), @(611, 69), @(635, 69, 1), @(644, 107), @(701, 99), @(719, 109), @(741, 116), @(767, 118), @(790, 115),
  @(800, 97), @(813, 107), @(841, 100, 1), @(857, 91), @(870, 91), @(886, 99), @(899, 85), @(910, 91), @(997, 144), @(981, 150), @(990, 165), @(984, 199),
  @(1002, 219), @(981, 219), @(988, 876), @(982, 896), @(1000, 924), @(991, 936), @(990, 948), @(939, 1001), @(921, 986), @(902, 998), @(875, 993), @(836, 1000),
  @(791, 996), @(231, 996), @(186, 1000), @(148, 993), @(119, 998), @(101, 986), @(84, 1001), @(31, 949), @(32, 933), @(40, 896))

# a card's bar and the red button, before the pages go
$bar = $org.Copy()
$bar.Wipe(254, 503, 860, 530); $bar.Wipe(862, 503, 909, 530)
$plate = [Xm]::Blank(512, 64)
$plate.Paste($bar.Scale(244, 502, 30, 30, 64, 63, 64, 64), 0, 0, 64, 64, 0, 0)
$plate.Paste($bar.Scale(400, 502, 200, 30, 293, 63, 293, 64), 0, 0, 293, 64, 64, 0)
$plate.Paste($bar.Scale(888, 502, 30, 30, 64, 63, 64, 64), 0, 0, 64, 64, 357, 0)
$plate.Tga((Join-Path $out "plate.tga"))
$bt = $org.Copy()
$bt.Wipe(279, 951, 329, 972)
$bt.Scale(259, 947, 90, 30, 180, 60, 256, 64).Tga((Join-Path $out "button.tga"))

# the header and footer bars: painted numbers, buttons and sliders off (the gift and the clock stay; then run tools\MakeWatchHands.pl: the watch's hands)
$p.Wipe(101, 134, 162, 166); $p.Wipe(202, 134, 808, 166); $p.Wipe(814, 134, 930, 166); $p.Wipe(931, 145, 963, 153); $p.WipeL(814, 154, 963, 166)
$p.Wipe(58, 944, 374, 978); $p.Wipe(378, 944, 758, 978); $p.WipeL(752, 944, 963, 961); $p.WipeL(752, 962, 951, 978)

# the pages: only frost and the divider stay; the divider moves 5 px right, between our sidebar and page
$div = $p.Copy()
$frost = Boxes @(@(50, 174, 59, 939), @(50, 174, 215, 187), @(205, 174, 244, 226), @(245, 174, 950, 186), @(930, 174, 974, 190),
  @(958, 174, 974, 939), @(50, 931, 974, 939), @(100, 915, 900, 939), @(198, 880, 280, 939), @(900, 926, 946, 939))
$p.Open(50, 174, 974, 939, $frost)
$strip = $div.Copy()
$p.Paste($strip, 226, 174, 6, 766, 231, 174)

foreach ($b in $bulbs) { $p.Dim($b[0], $b[1]) }
# four of 512 x 512, never one of 1024: a bigger picture crashes a game without ClassicAPI / DucielPerf (#132 at 004492E5)
for ($i = 0; $i -lt 4; $i++) {
  $q = [Xm]::Blank(512, 512); $sx = 1 + 510 * ($i % 2); $sy = 5 + 510 * [Math]::Floor($i / 2)
  $q.Paste($p, $sx, $sy, [Math]::Min(512, 1024 - $sx), [Math]::Min(512, 1024 - $sy), 0, 0)
  $q.Tga((Join-Path $out "frame$($i + 1).tga"))
}

# drawn here: the page's dark green, the tick box, the snowflake, the light
$bg = [Xm]::Blank(256, 256)
for ($y = 0; $y -lt 256; $y++) { for ($x = 0; $x -lt 256; $x++) {
  $dx = ($x - 140) / 140.0; $dy = ($y - 110) / 150.0; $d = [Math]::Min(1.0, [Math]::Sqrt($dx * $dx + $dy * $dy))
  $i = ($y * 256 + $x) * 4
  $bg.P[$i] = [byte](31 - 3 * $d); $bg.P[$i + 1] = [byte](33 - 15 * $d); $bg.P[$i + 2] = [byte](17 - 7 * $d); $bg.P[$i + 3] = 255
} }
$bg.Tga((Join-Path $out "bg.tga"))
function Draw($name, $fn) {
  $b = New-Object Drawing.Bitmap 64, 64, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $g = [Drawing.Graphics]::FromImage($b); $g.SmoothingMode = 'AntiAlias'; $g.PixelOffsetMode = 'HighQuality'
  & $fn $g
  $g.Dispose(); [Xm]::From($b).Tga((Join-Path $out "$name.tga")); $b.Dispose()
}
function Col($a, $r, $g, $b) { [Drawing.Color]::FromArgb($a, $r, $g, $b) }
$box = {
  param($g)
  $r = New-Object Drawing.Rectangle 9, 9, 46, 46
  $f = New-Object Drawing.Drawing2D.LinearGradientBrush $r, (Col 255 18 44 42), (Col 255 8 20 22), 90
  $g.FillRectangle($f, $r)
  $g.DrawRectangle((New-Object Drawing.Pen (Col 255 60 40 18), 7), $r)
  $g.DrawRectangle((New-Object Drawing.Pen (Col 255 203 164 92), 3.5), $r)
}
Draw "tick-off" $box
Draw "tick-on" {
  param($g)
  & $box $g
  $pts = [Drawing.PointF[]]@((New-Object Drawing.PointF 19, 33), (New-Object Drawing.PointF 28, 43), (New-Object Drawing.PointF 46, 20))
  foreach ($w in @(@(12, (Col 255 50 30 8)), @(7.5, (Col 255 255 226 150)))) {
    $pen = New-Object Drawing.Pen $w[1], $w[0]; $pen.LineJoin = 'Round'; $pen.StartCap = 'Round'; $pen.EndCap = 'Round'; $g.DrawLines($pen, $pts)
  }
}
Draw "flake" {
  param($g)
  foreach ($w in @(@(9, (Col 120 20 70 130)), @(4.5, (Col 255 190 232 255)))) {
    $pen = New-Object Drawing.Pen $w[1], $w[0]; $pen.StartCap = 'Round'; $pen.EndCap = 'Round'
    for ($k = 0; $k -lt 6; $k++) {
      $s = $g.Save(); $g.TranslateTransform(32, 32); $g.RotateTransform(60 * $k)
      $g.DrawLine($pen, 0, 0, 0, -26); $g.DrawLine($pen, 0, -15, 8, -22); $g.DrawLine($pen, 0, -15, -8, -22)
      $g.Restore($s)
    }
  }
}
$gl = [Xm]::Blank(64, 64)
for ($y = 0; $y -lt 64; $y++) { for ($x = 0; $x -lt 64; $x++) {
  $d = [Math]::Sqrt(($x - 31.5) * ($x - 31.5) + ($y - 31.5) * ($y - 31.5)) / 31.5; if ($d -gt 1) { $d = 1 }
  $v = [Math]::Min(1, [Math]::Pow(1 - $d, 2.6) * .75 + [Math]::Exp(-$d * $d * 60) * .9) * 255
  $i = ($y * 64 + $x) * 4; $gl.P[$i] = $gl.P[$i + 1] = $gl.P[$i + 2] = 255; $gl.P[$i + 3] = [byte]$v
} }
$gl.Tga((Join-Path $out "glow.tga"))

# the header buttons' and OctoLoot's pictures: solid gold shapes with a dark edge, drawn small (32 x 32) on purpose -
# the client has no smaller copies of a .tga, so a 64 px line drawing shown at 16 px breaks up into specks
function Shape($name, $fn) {
  $b = New-Object Drawing.Bitmap 32, 32, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $g = [Drawing.Graphics]::FromImage($b); $g.SmoothingMode = 'AntiAlias'; $g.PixelOffsetMode = 'HighQuality'; $g.ScaleTransform(.5, .5)
  $path = New-Object Drawing.Drawing2D.GraphicsPath; $path.FillMode = 'Winding'
  $cut = & $fn $path
  $edge = New-Object Drawing.Pen (Col 235 42 8 6), 9; $edge.LineJoin = 'Round'
  $g.DrawPath($edge, $path)
  $gold = New-Object Drawing.Drawing2D.LinearGradientBrush (New-Object Drawing.Rectangle 0, 0, 64, 64), (Col 255 255 240 190), (Col 255 226 160 62), 90
  $g.FillPath($gold, $path)
  if ($cut) { & $cut $g (New-Object Drawing.SolidBrush (Col 255 70 14 10)) }
  $g.Dispose(); [Xm]::From($b).Tga((Join-Path $out "$name.tga")); $b.Dispose()
}
function Pts($a) { $o = @(); for ($i = 0; $i -lt $a.Count; $i += 2) { $o += New-Object Drawing.PointF $a[$i], $a[$i + 1] }; , [Drawing.PointF[]]$o }
Shape "ic-crown" { param($p)
  $p.AddPolygon((Pts @(8, 18, 21, 31, 32, 10, 43, 31, 56, 18, 51, 45, 13, 45))); $p.AddRectangle((New-Object Drawing.Rectangle 13, 48, 38, 7)) }
Shape "ic-key" { param($p)
  $p.AddEllipse(6, 18, 28, 28); $p.AddRectangle((New-Object Drawing.Rectangle 31, 28, 27, 8)); $p.AddRectangle((New-Object Drawing.Rectangle 50, 34, 8, 12)); $p.AddRectangle((New-Object Drawing.Rectangle 39, 34, 7, 9))
  { param($g, $d) $g.FillEllipse($d, 14, 26, 12, 12) } }
Shape "ic-person" { param($p)
  $p.AddEllipse(21, 8, 22, 22); $p.StartFigure(); $p.AddArc(10, 34, 44, 42, 180, 180); $p.CloseFigure() }
Shape "ic-star" { param($p)
  $a = @(); for ($k = 0; $k -lt 10; $k++) { $r = $(if ($k % 2) { 11.5 } else { 27 }); $t = [Math]::PI * ($k / 5.0 - .5); $a += 32 + $r * [Math]::Cos($t); $a += 34 + $r * [Math]::Sin($t) }
  $p.AddPolygon((Pts $a)) }
Shape "ic-home" { param($p)
  $p.AddPolygon((Pts @(32, 8, 59, 33, 5, 33))); $p.AddRectangle((New-Object Drawing.Rectangle 14, 31, 36, 25))
  { param($g, $d) $g.FillRectangle($d, 27, 39, 10, 17) } }
Shape "ic-chest" { param($p)
  $p.AddArc(6, 10, 52, 34, 180, 180); $p.AddLine(58, 27, 58, 54); $p.AddLine(58, 54, 6, 54); $p.CloseFigure()
  { param($g, $d) $g.FillRectangle($d, 6, 27, 52, 4); $g.FillRectangle($d, 15, 13, 4, 41); $g.FillRectangle($d, 45, 13, 4, 41)
    $g.FillRectangle($d, 25, 24, 14, 17); $g.FillEllipse((New-Object Drawing.SolidBrush (Col 255 255 236 170)), 28, 28, 8, 8) } }

"bulbs: $($bulbs.Count)"
($bulbs | ForEach-Object { "{ $($_[0]), $($_[1])$(if ($_[2]) { ', 1' }) }" }) -join ", "

if ($Check) {
  $b = $p.Bmp(); $o = New-Object Drawing.Bitmap 1024, 1024; $g = [Drawing.Graphics]::FromImage($o); $g.Clear((Col 255 96 110 90)); $g.DrawImage($b, 0, 0, 1024, 1024)
  $o.Save((Join-Path $Check "frame.png"))
  foreach ($q in $bulbs) { $g.DrawEllipse([Drawing.Pens]::Cyan, $q[0] - 8, $q[1] - 8, 16, 16) }
  $o.Save((Join-Path $Check "bulbs.png"))
  $o2 = New-Object Drawing.Bitmap 600, 260; $g2 = [Drawing.Graphics]::FromImage($o2); $g2.Clear((Col 255 70 70 70))
  $y = 4; foreach ($n in "plate", "button") { $t = if ($n -eq "plate") { $plate } else { $bt.Scale(259, 947, 90, 30, 180, 60, 256, 64) }; $g2.DrawImage($t.Bmp(), 4, $y); $y += 70 }
  $o2.Save((Join-Path $Check "parts.png"))
}
