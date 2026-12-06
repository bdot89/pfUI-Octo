# pfUI Octo :: the picture frames round the talent and character windows (6 Dec 2026; user: "fit this around our
# character window like you did the UI frame", then the talent window, then "Do the same now with character frame").
# From the user's own 896 x 1200 pictures (Downloads):
#   -Kind talent     "Character frame.png" (a talent-window mock-up)
#     talentframe.tga  512 x 1024  the frame, cropped to its picture, baked title text wiped, the 3 baked tabs cut off
#     talenttab.tga    128 x 64    one of its tabs with the text wiped off, for our tabs
#   -Kind character  "character frame2.png"
#     charframe.tga    512 x 1024  the same: name + level wiped off the plate, the 4 baked tabs cut off
#     chartab.tga      128 x 64    its "Skills" tab, text wiped
# Both go to img\octo\. The numbers the Lua needs are printed at the end (opening, box), in the picture's own pixels:
# copy them into modules\talentframe-art.lua (TA.ART) / modules\charframe-art.lua (CA.ART) if a picture changes.
# Run: powershell -ExecutionPolicy Bypass -File tools\MakeTalentFrameArt.ps1 -Kind talent|character [-Src <png>]
param([string]$Kind = "talent", [string]$Src)
if (-not $Src) {
  if ($Kind -eq "character") { $Src = "$env:USERPROFILE\Downloads\character frame2.png" }
  else { $Src = "$env:USERPROFILE\Downloads\Character frame.png" }
}
$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Drawing
$out = Join-Path $PSScriptRoot "..\img\octo"

$code = @"
using System;
using System.IO;
using System.Drawing;
using System.Drawing.Imaging;
using System.Runtime.InteropServices;
public static class CFArt {
  public static int W, H;
  public static byte[] Load(string path) {
    var b = new Bitmap(path);
    W = b.Width; H = b.Height;
    var d = b.LockBits(new Rectangle(0, 0, W, H), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
    var px = new byte[W * H * 4];
    for (int y = 0; y < H; y++) Marshal.Copy(d.Scan0 + y * d.Stride, px, y * W * 4, W * 4);
    b.UnlockBits(d); b.Dispose();
    return px; // B G R A
  }
  // wipe text in [x1,x2] x [y1,y2]: each row is filled from the plate either side of the text (a few columns averaged),
  // blended across, with a little of the plate's own grain from the rows above / below the text
  public static void Wipe(byte[] p, int w, int x1, int x2, int y1, int y2) {
    var rnd = new Random(7);
    for (int y = y1; y <= y2; y++) {
      double[] l = new double[4], r = new double[4];
      for (int k = 1; k <= 4; k++) for (int c = 0; c < 4; c++) {
        l[c] += p[(y * w + x1 - k) * 4 + c] / 4.0;
        r[c] += p[(y * w + x2 + k) * 4 + c] / 4.0;
      }
      for (int x = x1; x <= x2; x++) {
        double t = (double)(x - x1 + 1) / (x2 - x1 + 2);
        double n = (rnd.NextDouble() - .5) * 6;
        for (int c = 0; c < 3; c++) {
          double v = l[c] * (1 - t) + r[c] * t + n;
          p[(y * w + x) * 4 + c] = (byte)Math.Max(0, Math.Min(255, v));
        }
        p[(y * w + x) * 4 + 3] = 255;
      }
    }
  }
  // the same, filled top to bottom (each column from the plate above and below the text) - for text that runs to the
  // plate's side edges, two lines high (the character frame's name + level)
  public static void WipeV(byte[] p, int w, int x1, int x2, int y1, int y2) {
    var rnd = new Random(11);
    for (int x = x1; x <= x2; x++) {
      double[] u = new double[4], d = new double[4];
      // 3 rows x 15 columns averaged either side, so neighbouring columns do not streak
      for (int k = 1; k <= 3; k++) for (int j = -7; j <= 7; j++) for (int c = 0; c < 4; c++) {
        int xx = Math.Max(x1, Math.Min(x2, x + j));
        u[c] += p[((y1 - k) * w + xx) * 4 + c] / 45.0;
        d[c] += p[((y2 + k) * w + xx) * 4 + c] / 45.0;
      }
      for (int y = y1; y <= y2; y++) {
        double t = (double)(y - y1 + 1) / (y2 - y1 + 2);
        double n = (rnd.NextDouble() - .5) * 6;
        for (int c = 0; c < 3; c++) {
          double v = u[c] * (1 - t) + d[c] * t + n;
          p[(y * w + x) * 4 + c] = (byte)Math.Max(0, Math.Min(255, v));
        }
        p[(y * w + x) * 4 + 3] = 255;
      }
    }
  }
  // the inner edge glow: the frame's slate teal at the edge fading into the window's black, with soft ripple rings
  // (brighter teal crests, like the runes' light) running parallel to the edge; n x n, stretched over the opening
  public static void Glow(string path, int n) {
    var px = new byte[n * n * 4];
    var rnd = new Random(5);
    double band = n * .2;
    for (int y = 0; y < n; y++) for (int x = 0; x < n; x++) {
      double dx = Math.Min(x + .5, n - x - .5), dy = Math.Min(y + .5, n - y - .5);
      // rounded inner corners: distance to the edge, eased round the corners
      double d;
      if (dx < band && dy < band) d = band - Math.Sqrt((band - dx) * (band - dx) + (band - dy) * (band - dy));
      else d = Math.Min(dx, dy);
      if (d < 0) d = 0;
      double t = d / band;                       // 0 at the edge, 1 at the band's end
      double fall = t >= 1 ? 0 : Math.Pow(1 - t, 1.6);
      double ripple = .5 + .5 * Math.Cos(t * Math.PI * 7);
      double crest = ripple * (1 - t) * .5;
      double a = fall * (.8 + .2 * ripple) + (rnd.NextDouble() - .5) * .03 * fall;
      a = Math.Max(0, Math.Min(1, a));
      // (6 Dec 2026, user: "abit darker to match the immediate frame into the black blend some purple in too so its
      // the same kind of purple and blue mix") the base is the frame's inner edge a shade darker (45,47,58 measured),
      // the crests take turns between the runes' teal and the tentacles' purple (61,64,92 measured, lifted)
      double hue = .5 + .5 * Math.Cos(t * Math.PI * 3.5);   // 1 = teal crest, 0 = purple crest
      double cr = 38 * hue + 86 * (1 - hue), cg = 92 * hue + 62 * (1 - hue), cb = 100 * hue + 128 * (1 - hue);
      double r = 34 + (cr - 34) * crest, g = 36 + (cg - 36) * crest, b = 46 + (cb - 46) * crest;
      int i = (y * n + x) * 4;
      px[i] = (byte)Math.Min(255, b); px[i + 1] = (byte)Math.Min(255, g); px[i + 2] = (byte)Math.Min(255, r);
      px[i + 3] = (byte)(a * 255);
    }
    using (var f = new BinaryWriter(File.Create(path))) {
      f.Write(new byte[] { 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0 });
      f.Write((short)n); f.Write((short)n);
      f.Write((byte)32); f.Write((byte)0x28);
      f.Write(px);
    }
  }
  // fill [x1,x2] x [y1,y2] with the same rows of the plain stone at [s1,s2] (stretched to fit, every other copy
  // mirrored so copies meet without a seam), its edges feathered into what is there over 5 columns - for painted
  // buttons on a textured bar (the profession frame's bottom bar)
  public static void Clone(byte[] p, int w, int x1, int x2, int y1, int y2, int s1, int s2) {
    var src = (byte[])p.Clone();
    int sw = s2 - s1, span = x2 - x1;
    int copies = Math.Max(1, (int)Math.Round((double)span / sw));
    double cw = (double)span / copies;
    for (int y = y1; y <= y2; y++) for (int x = x1; x <= x2; x++) {
      double u = (x - x1) / cw;
      int c = Math.Min(copies - 1, (int)u);
      double f = u - c;
      if (c % 2 == 1) f = 1 - f;
      int sx = s1 + (int)Math.Round(f * sw);
      double a = Math.Min(1.0, Math.Min(x - x1, x2 - x) / 5.0);
      for (int k = 0; k < 3; k++) {
        double v = src[(y * w + sx) * 4 + k] * a + src[(y * w + x) * 4 + k] * (1 - a);
        p[(y * w + x) * 4 + k] = (byte)Math.Max(0, Math.Min(255, v));
      }
      p[(y * w + x) * 4 + 3] = 255;
    }
  }
  // a flat colour over [x1,x2] x [y1,y2] (the spellbook's baked tab icons: the real ones sit on top)
  public static void Fill(byte[] p, int w, int x1, int x2, int y1, int y2, int r, int g, int b) {
    for (int y = y1; y <= y2; y++) for (int x = x1; x <= x2; x++) {
      int i = (y * w + x) * 4;
      p[i] = (byte)b; p[i + 1] = (byte)g; p[i + 2] = (byte)r; p[i + 3] = 255;
    }
  }
  // green-screen fringe round a cleared opening: pixels within m of the rectangle that are mostly green go clear
  public static void Degreen(byte[] p, int w, int x1, int x2, int y1, int y2, int m) {
    for (int y = y1 - m; y <= y2 + m; y++) for (int x = x1 - m; x <= x2 + m; x++) {
      int i = (y * w + x) * 4;
      int b = p[i], g = p[i + 1], r = p[i + 2];
      if (g > r + 30 && g > b + 30) p[i + 3] = 0;
    }
  }
  // columns [x1,x2] of rows [y1,y2] rebuilt from the clean rows [s1,s2] of the same columns, tiled top to bottom (every
  // other copy upside down so they meet without a seam), alpha included - the spellbook's right edge under its slots
  public static void TileV(byte[] p, int w, int x1, int x2, int y1, int y2, int s1, int s2) {
    var src = (byte[])p.Clone();
    int sh = s2 - s1 + 1;
    for (int y = y1; y <= y2; y++) {
      int d = (y2 - y);
      int c = d / sh, o = d % sh;
      int sy = (c % 2 == 0) ? s1 + o : s2 - o;
      for (int x = x1; x <= x2; x++) for (int k = 0; k < 4; k++) p[(y * w + x) * 4 + k] = src[(sy * w + x) * 4 + k];
    }
  }
  // an outline's opening inside its box (x1..x2, y1..y2): walks out from the middle along 5 rows and 5 columns and
  // keeps the widest (vines, gems or icicles hanging in shorten single walks); a walk that leaves the box is ignored
  public static int[] Open(byte[] p, int w, int x1, int y1, int x2, int y2) {
    int cx = (x1 + x2) / 2, cy = (y1 + y2) / 2, bw = x2 - x1, bh = y2 - y1;
    int l = cx, r = cx, t = cy, b = cy;
    double[] f = { -.15, -.07, 0, .07, .15 }, g = { -.3, -.15, 0, .15, .3 };
    foreach (double k in f) {
      int y = cy + (int)(k * bh);
      int x = cx; while (x > x1 && p[(y * w + x) * 4 + 3] <= 128) x--;
      if (x > x1 && x + 1 < l) l = x + 1;
      x = cx; while (x < x2 && p[(y * w + x) * 4 + 3] <= 128) x++;
      if (x < x2 && x - 1 > r) r = x - 1;
    }
    foreach (double k in g) {
      int x = cx + (int)(k * bw);
      int y = cy; while (y > y1 && p[(y * w + x) * 4 + 3] <= 128) y--;
      if (y > y1 && y + 1 < t) t = y + 1;
      y = cy; while (y < y2 && p[(y * w + x) * 4 + 3] <= 128) y++;
      if (y < y2 && y - 1 > b) b = y - 1;
    }
    return new int[] { l, t, r, b };
  }
  // the bounding box of opaque pixels inside a region
  public static int[] BoxIn(byte[] p, int w, int x1, int y1, int x2, int y2) {
    int a = x2, c = y2, e = x1, d = y1;
    for (int y = y1; y <= y2; y++) for (int x = x1; x <= x2; x++) if (p[(y * w + x) * 4 + 3] > 8) {
      if (x < a) a = x; if (x > e) e = x; if (y < c) c = y; if (y > d) d = y;
    }
    return new int[] { a, c, e, d };
  }
  public static void Clear(byte[] p, int w, int x1, int x2, int y1, int y2) {
    for (int y = y1; y <= y2; y++) for (int x = x1; x <= x2; x++) p[(y * w + x) * 4 + 3] = 0;
  }
  public static Bitmap ToBitmap(byte[] p, int w, int h) {
    var b = new Bitmap(w, h, PixelFormat.Format32bppArgb);
    var d = b.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.WriteOnly, PixelFormat.Format32bppArgb);
    for (int y = 0; y < h; y++) Marshal.Copy(p, y * w * 4, d.Scan0 + y * d.Stride, w * 4);
    b.UnlockBits(d);
    return b;
  }
  // crop (sx,sy,sw,sh) of src scaled to ow x oh, saved as 32-bit uncompressed TGA (top-down)
  public static void SaveTga(Bitmap src, int sx, int sy, int sw, int sh, int ow, int oh, string path) {
    var o = new Bitmap(ow, oh, PixelFormat.Format32bppArgb);
    using (var g = Graphics.FromImage(o)) {
      g.Clear(Color.Transparent);
      g.InterpolationMode = System.Drawing.Drawing2D.InterpolationMode.HighQualityBicubic;
      g.PixelOffsetMode = System.Drawing.Drawing2D.PixelOffsetMode.HighQuality;
      g.CompositingMode = System.Drawing.Drawing2D.CompositingMode.SourceCopy;
      using (var ia = new ImageAttributes()) {
        ia.SetWrapMode(System.Drawing.Drawing2D.WrapMode.TileFlipXY);
        g.DrawImage(src, new Rectangle(0, 0, ow, oh), sx, sy, sw, sh, GraphicsUnit.Pixel, ia);
      }
    }
    var d = o.LockBits(new Rectangle(0, 0, ow, oh), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
    var px = new byte[ow * oh * 4];
    for (int y = 0; y < oh; y++) Marshal.Copy(d.Scan0 + y * d.Stride, px, y * ow * 4, ow * 4);
    o.UnlockBits(d); o.Dispose();
    using (var f = new BinaryWriter(File.Create(path))) {
      f.Write(new byte[] { 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0 });
      f.Write((short)ow); f.Write((short)oh);
      f.Write((byte)32); f.Write((byte)0x28); // 8 alpha bits, top-left origin
      f.Write(px);
    }
  }
  // the bounding box of every pixel with alpha > 8
  public static int[] Box(byte[] p, int w, int h) {
    int x1 = w, y1 = h, x2 = -1, y2 = -1;
    for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) if (p[(y * w + x) * 4 + 3] > 8) {
      if (x < x1) x1 = x; if (x > x2) x2 = x; if (y < y1) y1 = y; if (y > y2) y2 = y;
    }
    return new int[] { x1, y1, x2, y2 };
  }
  // first opaque pixel walking from (x,y) by (dx,dy)
  public static int Walk(byte[] p, int w, int x, int y, int dx, int dy) {
    while (p[(y * w + x) * 4 + 3] <= 128) { x += dx; y += dy; }
    return dx != 0 ? x : y;
  }
}
"@
Add-Type -TypeDefinition $code -ReferencedAssemblies System.Drawing

# -Kind glow: only the character window's inner edge glow (charglow.tga, 256 x 256), no picture needed
if ($Kind -eq "glow") {
  [CFArt]::Glow((Join-Path $out "charglow.tga"), 256)
  Get-Item (Join-Path $out "charglow.tga") | ForEach-Object { "{0,-14} {1,8} bytes" -f $_.Name, $_.Length }
  return
}

# -Kind bars: the unit frame bar art (6 Dec 2026; user: "the first is health bar outline the second is power bar
# outline the 3rd is the bars / textures that will fill and empty"). From Downloads:
#   "Frames 1.png"     4 health bar outlines (gold, steel, frost, lava) -> img\bars\frame-hp-<style>.tga  1024 x 128
#   "Framepwoer.png"   4 power bar outlines (same styles)                -> img\bars\frame-pw-<style>.tga  1024 x 128
#   "infillpower.png"  16 bars (4 styles x 4 looks): their inner channel -> img\bars\fill-<n>.tga         512 x 32
# Prints each outline's box and opening (source pixels) for UO.BARFRAMES in modules\unitframes-octo.lua.
if ($Kind -eq "bars") {
  $dl = "$env:USERPROFILE\Downloads"
  $bo = Join-Path $PSScriptRoot "..\img\bars"
  $styles = @("gold", "steel", "frost", "lava")
  $sets = @(
    @{ src = "Frames 1.png"; pre = "hp"; bands = @(@(41, 173), @(212, 364), @(391, 580), @(582, 755)) },
    @{ src = "Framepwoer.png"; pre = "pw"; bands = @(@(15, 183), @(222, 362), @(399, 557), @(589, 735)) })
  foreach ($set in $sets) {
    $px = [CFArt]::Load((Join-Path $dl $set.src)); $w = [CFArt]::W; $h = [CFArt]::H
    $bm = [CFArt]::ToBitmap($px, $w, $h)
    for ($i = 0; $i -lt 4; $i++) {
      $y1 = $set.bands[$i][0]; $y2 = $set.bands[$i][1]
      $x1 = $w; $x2 = -1; $t1 = $h; $t2 = -1
      for ($y = $y1; $y -le $y2; $y++) { for ($x = 0; $x -lt $w; $x++) { if ($px[($y * $w + $x) * 4 + 3] -gt 8) {
        if ($x -lt $x1) { $x1 = $x }; if ($x -gt $x2) { $x2 = $x }; if ($y -lt $t1) { $t1 = $y }; if ($y -gt $t2) { $t2 = $y } } } }
      $cx = 688; $cy = [int](($y1 + $y2) / 2)
      $oL = [CFArt]::Walk($px, $w, $cx, $cy, -1, 0) + 1
      $oR = [CFArt]::Walk($px, $w, $cx, $cy, 1, 0) - 1
      $oT = [CFArt]::Walk($px, $w, $cx, $cy, 0, -1) + 1
      $oB = [CFArt]::Walk($px, $w, $cx, $cy, 0, 1) - 1
      $bw = $x2 - $x1 + 1; $bh = $t2 - $t1 + 1
      [CFArt]::SaveTga($bm, $x1, $t1, $bw, $bh, 1024, 128, (Join-Path $bo ("frame-" + $set.pre + "-" + $styles[$i] + ".tga")))
      "    $($styles[$i]) = { w = $bw, h = $bh, l = $($oL - $x1), t = $($oT - $t1), r = $($oR - $x1 + 1), b = $($oB - $t1 + 1) },  -- $($set.pre)"
    }
    $bm.Dispose()
  }
  $px = [CFArt]::Load((Join-Path $dl "infillpower.png")); $w = [CFArt]::W; $h = [CFArt]::H
  $bm = [CFArt]::ToBitmap($px, $w, $h)
  $cols = @(@(0, 733), @(779, 1443), @(1493, 2173), @(2232, 2921))
  $rows = @(@(3, 63), @(78, 139), @(148, 220), @(228, 298))
  $n = 0
  for ($r = 0; $r -lt 4; $r++) { for ($c = 0; $c -lt 4; $c++) {
    $n++
    $cw = $cols[$c][1] - $cols[$c][0] + 1; $ch = $rows[$r][1] - $rows[$r][0] + 1
    $sx = $cols[$c][0] + [int]($cw * .10); $sw = [int]($cw * .80)
    $sy = $rows[$r][0] + [int]($ch * .25); $sh = [int]($ch * .50)
    [CFArt]::SaveTga($bm, $sx, $sy, $sw, $sh, 512, 32, (Join-Path $bo ("fill-" + $n + ".tga")))
  } }
  $bm.Dispose()
  "fills: $n"
  return
}

# -Kind bars2: the second set (6 Dec 2026, user: "more to do"), outlines usable on either bar:
#   "Frames 3.png"                    4 outlines: vine, void, copper, holy                 -> frame-x-<key>.tga
#   "one full power and frames.png"   8 rows: left a filled bar, right its empty outline   -> frame-x-<key>.tga + fill-25..32
#                                     (two outlines have a solid middle: cleared; the left bar's fill = the right opening)
#   "power 3.png"                     8 bars (4 x bright / dark)                           -> fill-17..24
if ($Kind -eq "bars2") {
  $dl = "$env:USERPROFILE\Downloads"
  $bo = Join-Path $PSScriptRoot "..\img\bars"
  function Outline($px, $w, $bm, $box, $key, $op) {
    if (-not $op) { $op = [CFArt]::Open($px, $w, $box[0], $box[1], $box[2], $box[3]) }
    $bw = $box[2] - $box[0] + 1; $bh = $box[3] - $box[1] + 1
    Write-Host "    $key = { w = $bw, h = $bh, l = $($op[0] - $box[0]), t = $($op[1] - $box[1]), r = $($op[2] - $box[0] + 1), b = $($op[3] - $box[1] + 1), tex = `"frame-x-$key`" },"
    return ,$op
  }
  # Frames 3
  $px = [CFArt]::Load((Join-Path $dl "Frames 3.png")); $w = [CFArt]::W; $h = [CFArt]::H
  $bm = [CFArt]::ToBitmap($px, $w, $h)
  $keys = @("vine", "void", "copper", "holy"); $bands = @(@(10, 197), @(204, 389), @(391, 574), @(575, 767))
  for ($i = 0; $i -lt 4; $i++) {
    $box = [CFArt]::BoxIn($px, $w, 0, $bands[$i][0], $w - 1, $bands[$i][1])
    $null = Outline $px $w $bm $box $keys[$i] $null
    [CFArt]::SaveTga($bm, $box[0], $box[1], $box[2] - $box[0] + 1, $box[3] - $box[1] + 1, 1024, 128, (Join-Path $bo "frame-x-$($keys[$i]).tga"))
  }
  $bm.Dispose()
  # the paired sheet: right = outline, left = the same bar filled
  $px = [CFArt]::Load((Join-Path $dl "one full power and frames.png")); $w = [CFArt]::W; $h = [CFArt]::H
  $orig = [CFArt]::ToBitmap($px, $w, $h)
  $keys = @("arcane", "wildwood", "fel", "shadow", "temple", "clockwork", "crimson", "circuit")
  $lrows = @(@(5, 102), @(103, 197), @(198, 291), @(292, 385), @(386, 481), @(482, 578), @(579, 667), @(668, 767))
  $rrows = @(@(4, 104), @(105, 197), @(198, 289), @(290, 384), @(385, 480), @(481, 577), @(578, 675), @(676, 764))
  # the two with a solid middle, measured on the picture (inner panel's left, top, bottom; the right mirrored)
  $solid = @{ 4 = @(751, 419, 457); 6 = @(737, 602, 649) }
  for ($i = 0; $i -lt 8; $i++) {
    $rb = [CFArt]::BoxIn($px, $w, 688, $rrows[$i][0], $w - 1, $rrows[$i][1])
    $op = $null
    if ($solid.ContainsKey($i)) {
      $s = $solid[$i]; $op = @($s[0], $s[1], ($rb[0] + $rb[2] - $s[0]), $s[2])
      [CFArt]::Clear($px, $w, $op[0], $op[2], $op[1], $op[3])
    }
    $op = Outline $px $w $null $rb $keys[$i] $op
    $bm = [CFArt]::ToBitmap($px, $w, $h)
    [CFArt]::SaveTga($bm, $rb[0], $rb[1], $rb[2] - $rb[0] + 1, $rb[3] - $rb[1] + 1, 1024, 128, (Join-Path $bo "frame-x-$($keys[$i]).tga"))
    $bm.Dispose()
    # the left bar's channel: the right opening mapped onto the left box, its rounded ends left out
    $lb = [CFArt]::BoxIn($px, $w, 0, $lrows[$i][0], 687, $lrows[$i][1])
    $kx = ($lb[2] - $lb[0]) / ($rb[2] - $rb[0]); $ky = ($lb[3] - $lb[1]) / ($rb[3] - $rb[1])
    $fl = $lb[0] + ($op[0] - $rb[0]) * $kx; $fr = $lb[0] + ($op[2] - $rb[0]) * $kx
    $ft = $lb[1] + ($op[1] - $rb[1]) * $ky; $fb = $lb[1] + ($op[3] - $rb[1]) * $ky
    $ins = ($fb - $ft) * .5
    [CFArt]::SaveTga($orig, [int]($fl + $ins), [int]($ft + 2), [int]($fr - $fl - 2 * $ins), [int]($fb - $ft - 4), 512, 32, (Join-Path $bo "fill-$(25 + $i).tga"))
    # (user: "left is with power right is without (drained)") the two with a solid middle: that middle, uncleared, is
    # the drained look of the bar's empty part (drain-<n>.tga); the other six are see-through when drained
    if ($solid.ContainsKey($i)) {
      $dins = ($op[3] - $op[1]) * .5
      [CFArt]::SaveTga($orig, [int]($op[0] + $dins), [int]($op[1] + 2), [int]($op[2] - $op[0] - 2 * $dins), [int]($op[3] - $op[1] - 4), 512, 32, (Join-Path $bo "drain-$(25 + $i).tga"))
    }
  }
  $orig.Dispose()
  # power 3: 4 rows x (bright, dark)
  $px = [CFArt]::Load((Join-Path $dl "power 3.png")); $w = [CFArt]::W; $h = [CFArt]::H
  $bm = [CFArt]::ToBitmap($px, $w, $h)
  $rows = @(@(62, 162), @(243, 343), @(424, 533), @(606, 712)); $n = 17; $wl = $w - 1
  foreach ($r in $rows) { foreach ($c in @(@(0, 687), @(688, $wl))) {
    $b = [CFArt]::BoxIn($px, $w, $c[0], $r[0], $c[1], $r[1])
    $cw = $b[2] - $b[0]; $ch = $b[3] - $b[1]
    [CFArt]::SaveTga($bm, [int]($b[0] + $cw * .10), [int]($b[1] + $ch * .25), [int]($cw * .80), [int]($ch * .50), 512, 32, (Join-Path $bo "fill-$n.tga"))
    $n++
  } }
  $bm.Dispose()
  "fills up to $($n - 1)"
  return
}

# -Kind bars3: the third set (6 Dec 2026, user: "more health frames"), "top power frames.png" (1376 x 768, see-through
# background, painted full). Half of the sheet is the second set again (arcane, crimson, circuit, clockwork, temple); the
# five new designs are cut here as outlines: their painted middle (measured on the picture, band-relative l, t, r, b)
# is cleared so the bar shows through -> frame-x-<key>.tga
if ($Kind -eq "bars3") {
  $dl = "$env:USERPROFILE\Downloads"
  $bo = Join-Path $PSScriptRoot "..\img\bars"
  $px = [CFArt]::Load((Join-Path $dl "top power frames.png")); $w = [CFArt]::W; $h = [CFArt]::H
  $set = @(
    @{ key = "wildroot"; band = @(688, 10, 1375, 107); op = @(56, 28, 632, 72) },
    @{ key = "felspike"; band = @(0, 164, 687, 309); op = @(52, 70, 640, 102) },
    @{ key = "voideye"; band = @(688, 187, 1375, 290); op = @(56, 32, 632, 81) },
    @{ key = "gearworks"; band = @(688, 389, 1375, 486); op = @(54, 32, 634, 69) },
    @{ key = "runeforge"; band = @(0, 674, 687, 766); op = @(64, 21, 626, 65) }
  )
  foreach ($s in $set) {
    $b = $s.band; $o = $s.op
    $l = $b[0] + $o[0]; $t = $b[1] + $o[1]; $r = $b[0] + $o[2] - 1; $bt = $b[1] + $o[3] - 1
    [CFArt]::Clear($px, $w, $l, $r, $t, $bt)
    $box = [CFArt]::BoxIn($px, $w, $b[0], $b[1], $b[2], $b[3])
    $bw = $box[2] - $box[0] + 1; $bh = $box[3] - $box[1] + 1
    Write-Host "      $($s.key) = { w = $bw, h = $bh, l = $($l - $box[0]), t = $($t - $box[1]), r = $($r - $box[0] + 1), b = $($bt - $box[1] + 1), tex = `"frame-x-$($s.key)`" },"
    $bm = [CFArt]::ToBitmap($px, $w, $h)
    [CFArt]::SaveTga($bm, $box[0], $box[1], $bw, $bh, 1024, 128, (Join-Path $bo "frame-x-$($s.key).tga"))
    $bm.Dispose()
  }
  $bm = [CFArt]::ToBitmap($px, $w, $h)
  $bm.Save((Join-Path $env:TEMP "bars3-check.png"))
  $bm.Dispose()
  return
}

# -Kind bars4: the last set (6 Dec 2026, user: "last lot for now do what you can with them"), "frames more.png"
# (1376 x 768, see-through): 8 solid painted plates with no window. Each is cut to its rim: the plain middle is cleared
# either side of the centre ornament (kept whole, drawn over the bar's middle) and of any end pieces (the copper plate's
# stained-glass windows). Measured on the picture, band-relative: op = opening l, t, r, b; c = centre x and the width
# kept; e = end pieces kept inside the opening (left, right). -> frame-x-<key>.tga + its numbers for UO.BARFRAMES
# (mid / cx / capl / capr: the centre and ends LayBarFrame must not stretch).
if ($Kind -eq "bars4") {
  $dl = "$env:USERPROFILE\Downloads"
  $bo = Join-Path $PSScriptRoot "..\img\bars"
  $px = [CFArt]::Load((Join-Path $dl "frames more.png")); $w = [CFArt]::W; $h = [CFArt]::H
  # the two corner webs at the top of the sheet are not part of any plate
  [CFArt]::Clear($px, $w, 0, 37, 0, 200); [CFArt]::Clear($px, $w, 0, 110, 0, 47)
  [CFArt]::Clear($px, $w, 1337, $w - 1, 0, 200); [CFArt]::Clear($px, $w, 1270, $w - 1, 0, 45)
  $set = @(
    @{ key = "greenvine"; band = @(0, 40, 687, 165); op = @(48, 22, 652, 104); c = @(342, 150); e = @(0, 0) },
    @{ key = "stainedcopper"; band = @(0, 220, 687, 338); op = @(48, 18, 652, 100); c = @(342, 170); e = @(90, 90) },
    @{ key = "bronzespike"; band = @(0, 400, 687, 540); op = @(70, 45, 622, 100); c = @(338, 110); e = @(0, 0) },
    @{ key = "orrery"; band = @(0, 592, 687, 718); op = @(52, 22, 646, 104); c = @(343, 140); e = @(0, 0) },
    @{ key = "amethystgear"; band = @(688, 40, 1375, 165); op = @(40, 30, 630, 96); c = @(337, 210); e = @(0, 0) },
    @{ key = "arcpipes"; band = @(688, 210, 1375, 348); op = @(30, 26, 635, 112); c = @(322, 260); e = @(0, 0) },
    @{ key = "bloodheart"; band = @(688, 378, 1375, 552); op = @(40, 55, 630, 120); c = @(338, 160); e = @(0, 0) },
    @{ key = "sundisc"; band = @(688, 582, 1375, 725); op = @(32, 32, 648, 110); c = @(338, 150); e = @(0, 0) }
  )
  foreach ($s in $set) {
    $b = $s.band; $o = $s.op
    $l = $b[0] + $o[0]; $t = $b[1] + $o[1]; $r = $b[0] + $o[2] - 1; $bt = $b[1] + $o[3] - 1
    $c0 = $b[0] + $s.c[0] - [int]($s.c[1] / 2); $c1 = $b[0] + $s.c[0] + [int]($s.c[1] / 2)
    [CFArt]::Clear($px, $w, $l + $s.e[0], $c0 - 1, $t, $bt)
    [CFArt]::Clear($px, $w, $c1 + 1, $r - $s.e[1], $t, $bt)
    $box = [CFArt]::BoxIn($px, $w, $b[0], $b[1], $b[2], $b[3])
    $bw = $box[2] - $box[0] + 1; $bh = $box[3] - $box[1] + 1
    $capl = ""; if ($s.e[0] -gt 0) { $capl = ", capl = $($l - $box[0] + $s.e[0])" }
    $capr = ""; if ($s.e[1] -gt 0) { $capr = ", capr = $($box[2] - $r + $s.e[1])" }
    Write-Host "      $($s.key) = { w = $bw, h = $bh, l = $($l - $box[0]), t = $($t - $box[1]), r = $($r - $box[0] + 1), b = $($bt - $box[1] + 1), mid = $($c1 - $c0 + 1), cx = $($b[0] + $s.c[0] - $box[0])$capl$capr, tex = `"frame-x-$($s.key)`" },"
    $bm = [CFArt]::ToBitmap($px, $w, $h)
    [CFArt]::SaveTga($bm, $box[0], $box[1], $bw, $bh, 1024, 128, (Join-Path $bo "frame-x-$($s.key).tga"))
    $bm.Save((Join-Path $env:TEMP "bars4-check.png"))
    $bm.Dispose()
  }
  return
}

# -Kind spellbook: "newmainprof.png" (1024 x 1024, a green-screen opening with a black Prev / Next bar under it).
# spellframe.tga (512 x 512): "General" wiped off the top bar, the 8 side-tab icons blanked (the real tabs sit in the
# slots), the green AND the black bar cleared (the window's own grid and footer fill them), the bottom tab cut off;
# spelltab.tga (128 x 64): that tab, "Spellbook" wiped, for the window's own tabs.
if ($Kind -eq "spellbook") {
  if (-not $PSBoundParameters.ContainsKey("Src")) { $Src = "$env:USERPROFILE\Downloads\newmainprof.png" }
  $px = [CFArt]::Load($Src)
  $w = [CFArt]::W; $h = [CFArt]::H
  if ($w -ne 1024 -or $h -ne 1024) { throw "expected the 1024 x 1024 picture, got $w x $h" }
  $tab = $px.Clone()
  [CFArt]::Wipe($tab, $w, 136, 266, 956, 988)
  $tb = [CFArt]::ToBitmap($tab, $w, $h)
  [CFArt]::SaveTga($tb, 112, 955, 184, 47, 128, 64, (Join-Path $out "spelltab.tga"))
  $tb.Dispose()
  [CFArt]::Wipe($px, $w, 180, 302, 134, 176)
  [CFArt]::Fill($px, $w, 883, 948, 219, 285, 14, 15, 18)
  foreach ($c in @(338, 422, 506, 590, 674, 758, 841)) { [CFArt]::Fill($px, $w, 879, 939, $c - 29, $c + 29, 14, 15, 18) }
  # (6 Dec 2026, user: "fix the empty button slots on the side") one slot (the second, icon blanked) as spellslot.tga,
  # drawn only behind the tabs the book has; the 8 painted slots taken off and the frame's right edge rebuilt under them
  # from its clean stretch below the last slot
  $sb = [CFArt]::ToBitmap($px, $w, $h)
  [CFArt]::SaveTga($sb, 852, 296, 134, 88, 256, 128, (Join-Path $out "spellslot.tga"))
  $sb.Dispose()
  [CFArt]::TileV($px, $w, 852, 886, 205, 883, 884, 911)
  [CFArt]::Clear($px, $w, 887, $w - 1, 205, 883)
  [CFArt]::Clear($px, $w, 145, 806, 197, 889)
  [CFArt]::Degreen($px, $w, 145, 806, 197, 889, 4)
  [CFArt]::Clear($px, $w, 0, $w - 1, 961, $h - 1)
  $box = [CFArt]::Box($px, $w, $h)
  $bx = $box[0]; $by = $box[1]; $bw = $box[2] - $box[0] + 1; $bh = $box[3] - $box[1] + 1
  $bm = [CFArt]::ToBitmap($px, $w, $h)
  [CFArt]::SaveTga($bm, $bx, $by, $bw, $bh, 512, 512, (Join-Path $out "spellframe.tga"))
  $bm.Save((Join-Path $env:TEMP "spellframe-check.png"))
  $bm.Dispose()
  "picture box   x $bx..$($box[2])  y $by..$($box[3])  ($bw x $bh)"
  "opening (box-relative): l = $(145 - $bx), t = $(197 - $by), r = $(807 - $bx), b = $(890 - $by)"
  return
}

# -Kind profession: "prof window.png" (1024 x 1024). profframe.tga (512 x 512): the title plate's "Profession" wiped,
# the bar's three painted buttons cloned over with the bar's plain stone; profbutton.tga (128 x 64): its Exit button,
# text wiped, for the windows' own buttons (Create / Create All / Exit; Enchanting has no Create All).
if ($Kind -eq "profession") {
  if (-not $PSBoundParameters.ContainsKey("Src")) { $Src = "$env:USERPROFILE\Downloads\prof window.png" }
  $px = [CFArt]::Load($Src)
  $w = [CFArt]::W; $h = [CFArt]::H
  if ($w -ne 1024 -or $h -ne 1024) { throw "expected the 1024 x 1024 picture, got $w x $h" }
  $cx = 500; $cy = 500
  $oL = [CFArt]::Walk($px, $w, $cx, $cy, -1, 0) + 1
  $oR = [CFArt]::Walk($px, $w, $cx, $cy, 1, 0) - 1
  $oT = [CFArt]::Walk($px, $w, $cx, $cy, 0, -1) + 1
  $oB = [CFArt]::Walk($px, $w, $cx, $cy, 0, 1) - 1
  $btn = $px.Clone()
  [CFArt]::Wipe($btn, $w, 826, 874, 896, 926)
  $tb = [CFArt]::ToBitmap($btn, $w, $h)
  [CFArt]::SaveTga($tb, 789, 890, 123, 43, 128, 64, (Join-Path $out "profbutton.tga"))
  $tb.Dispose()
  [CFArt]::Wipe($px, $w, 414, 608, 62, 112)
  [CFArt]::Clone($px, $w, 332, 487, 886, 936, 492, 630)
  [CFArt]::Clone($px, $w, 634, 916, 886, 936, 492, 630)
  $box = [CFArt]::Box($px, $w, $h)
  $bx = $box[0]; $by = $box[1]; $bw = $box[2] - $box[0] + 1; $bh = $box[3] - $box[1] + 1
  $bm = [CFArt]::ToBitmap($px, $w, $h)
  [CFArt]::SaveTga($bm, $bx, $by, $bw, $bh, 512, 512, (Join-Path $out "profframe.tga"))
  $bm.Save((Join-Path $env:TEMP "profframe-check.png"))
  $bm.Dispose()
  "picture box   x $bx..$($box[2])  y $by..$($box[3])  ($bw x $bh)"
  "opening       x $oL..$oR  y $oT..$oB  ($($oR - $oL + 1) x $($oB - $oT + 1))"
  "for PA.ART (box-relative): w = $bw, h = $bh, l = $($oL - $bx), t = $($oT - $by), r = $($oR - $bx + 1), b = $($oB - $by + 1)"
  return
}

$px = [CFArt]::Load($Src)
$w = [CFArt]::W; $h = [CFArt]::H
if ($w -ne 896 -or $h -ne 1200) { throw "expected the 896 x 1200 picture, got $w x $h (the measured spots below are for that one)" }

# the opening, measured on its middle row / column before anything changes
$cx = 464; $cy = 620
$oL = [CFArt]::Walk($px, $w, $cx, $cy, -1, 0) + 1
$oR = [CFArt]::Walk($px, $w, $cx, $cy, 1, 0) - 1
$oT = [CFArt]::Walk($px, $w, $cx, $cy, 0, -1) + 1
$oB = [CFArt]::Walk($px, $w, $cx, $cy, 0, 1) - 1

# the tab picture first (one tab, text wiped), before the tabs are cut off
$tab = $px.Clone()
if ($Kind -eq "character") {
  # the "Skills" tab
  [CFArt]::Wipe($tab, $w, 486, 562, 1118, 1158)
  $tb = [CFArt]::ToBitmap($tab, $w, $h)
  [CFArt]::SaveTga($tb, 455, 1104, 138, 70, 128, 64, (Join-Path $out "chartab.tga"))
} else {
  # the "Holy" tab
  [CFArt]::Wipe($tab, $w, 346, 412, 1122, 1160)
  $tb = [CFArt]::ToBitmap($tab, $w, $h)
  [CFArt]::SaveTga($tb, 302, 1106, 156, 68, 128, 64, (Join-Path $out "talenttab.tga"))
}
$tb.Dispose()

# the title plate's text, then the tabs below the frame's bottom edge
if ($Kind -eq "character") {
  [CFArt]::WipeV($px, $w, 280, 620, 79, 149)
  [CFArt]::Clear($px, $w, 0, $w - 1, 1107, $h - 1)
  $name = "charframe.tga"
} else {
  [CFArt]::Wipe($px, $w, 286, 626, 74, 116)
  [CFArt]::Clear($px, $w, 0, $w - 1, 1110, $h - 1)
  $name = "talentframe.tga"
}

$box = [CFArt]::Box($px, $w, $h)
$bx = $box[0]; $by = $box[1]; $bw = $box[2] - $box[0] + 1; $bh = $box[3] - $box[1] + 1
$bm = [CFArt]::ToBitmap($px, $w, $h)
[CFArt]::SaveTga($bm, $bx, $by, $bw, $bh, 512, 1024, (Join-Path $out $name))
$bm.Dispose()

"picture box   x $bx..$($box[2])  y $by..$($box[3])  ($bw x $bh)"
"opening       x $oL..$oR  y $oT..$oB  ($($oR - $oL + 1) x $($oB - $oT + 1))"
"for CF.ART (in the picture's own pixels, box-relative):"
"  w = $bw, h = $bh, l = $($oL - $bx), t = $($oT - $by), r = $($oR - $bx + 1), b = $($oB - $by + 1)"
Get-ChildItem $out -Filter "*.tga" | Where-Object { $_.Name -match "^(talent|char)(frame|tab)" } | ForEach-Object { "{0,-14} {1,8} bytes" -f $_.Name, $_.Length }
