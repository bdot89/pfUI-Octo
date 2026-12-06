# pfUI Octo :: the picture frame round the friends list (6 Dec 2026; user's painted "Friends List" window, 896 x 1200,
# kept as Downloads\friends frame.webp). Makes, in img\octo\:
#   friendframe.tga    512 x 1024  the whole picture cropped to its opaque box; its bright green opening keyed out
#                                  (cleared, the green fringe round it cleared or de-greened)
#   friendbutton.tga   256 x 64    its "Add Friend" button with the text wiped (the Ignore view's own buttons)
#   friendtab-on.tga   128 x 64    its lit "Friends" tab, text wiped   } the Ignore view paints these over the
#   friendtab-off.tga  128 x 64    its dark "Ignore" tab, text wiped   } picture's tabs (Ignore lit, Friends dark)
# The spots the Lua needs (modules\friendsframe-art.lua FA.ART) are measured on a 2-5x zoomed grid of the picture and
# printed here; -Check writes %TEMP%\friendframe-check.png (the cut picture on a dark backdrop with every spot outlined).
# Run: powershell -ExecutionPolicy Bypass -File tools\MakeFriendsArt.ps1 [-Src <webp/png>] [-Check]
param([string]$Src = "$env:USERPROFILE\Downloads\friends frame.webp", [switch]$Check)
$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName PresentationCore
$out = Join-Path $PSScriptRoot "..\img\octo"

$code = @"
using System;
using System.IO;
using System.Drawing;
using System.Drawing.Imaging;
using System.Runtime.InteropServices;
public static class FRArt {
  public static int W, H;
  // B G R A, from a webp / png through WIC
  public static byte[] Load(string path) {
    using (var fs = File.OpenRead(path)) {
      var dec = System.Windows.Media.Imaging.BitmapDecoder.Create(fs,
        System.Windows.Media.Imaging.BitmapCreateOptions.PreservePixelFormat, System.Windows.Media.Imaging.BitmapCacheOption.OnLoad);
      var c = new System.Windows.Media.Imaging.FormatConvertedBitmap(dec.Frames[0], System.Windows.Media.PixelFormats.Bgra32, null, 0);
      W = c.PixelWidth; H = c.PixelHeight;
      var px = new byte[W * H * 4];
      c.CopyPixels(px, W * 4, 0);
      return px;
    }
  }
  static bool Green(byte[] p, int i) { int b = p[i], g = p[i + 1], r = p[i + 2]; return g > 150 && r < 120 && b < 120; }
  // the green opening: clear every green pixel inside the box (grown by m), then the fringe: a pixel next to the
  // opening that is still mostly green goes clear, one with a green cast gets its green cut back to its red / blue
  public static int[] Key(byte[] p, int w, int h, int m) {
    int x1 = w, y1 = h, x2 = -1, y2 = -1;
    for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) if (Green(p, (y * w + x) * 4)) {
      if (x < x1) x1 = x; if (x > x2) x2 = x; if (y < y1) y1 = y; if (y > y2) y2 = y;
    }
    for (int y = y1 - m; y <= y2 + m; y++) for (int x = x1 - m; x <= x2 + m; x++) {
      int i = (y * w + x) * 4;
      bool inside = x >= x1 && x <= x2 && y >= y1 && y <= y2;
      int b = p[i], g = p[i + 1], r = p[i + 2], mx = Math.Max(r, b);
      if (inside && (Green(p, i) || g > mx + 20)) { p[i + 3] = 0; continue; }
      if (g > mx + 40) p[i + 3] = 0;
      else if (g > mx) p[i + 1] = (byte)mx;
    }
    return new int[] { x1, y1, x2, y2 };
  }
  // text wiped off a plate in [x1,x2] x [y1,y2]: each row filled from the plate either side (4 columns averaged),
  // blended across, a little grain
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
        double n = (rnd.NextDouble() - .5) * 5;
        for (int c = 0; c < 3; c++) {
          double v = l[c] * (1 - t) + r[c] * t + n;
          p[(y * w + x) * 4 + c] = (byte)Math.Max(0, Math.Min(255, v));
        }
        p[(y * w + x) * 4 + 3] = 255;
      }
    }
  }
  public static int[] Box(byte[] p, int w, int h) {
    int x1 = w, y1 = h, x2 = -1, y2 = -1;
    for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) if (p[(y * w + x) * 4 + 3] > 8) {
      if (x < x1) x1 = x; if (x > x2) x2 = x; if (y < y1) y1 = y; if (y > y2) y2 = y;
    }
    return new int[] { x1, y1, x2, y2 };
  }
  public static Bitmap ToBitmap(byte[] p, int w, int h) {
    var b = new Bitmap(w, h, PixelFormat.Format32bppArgb);
    var d = b.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.WriteOnly, PixelFormat.Format32bppArgb);
    for (int y = 0; y < h; y++) Marshal.Copy(p, y * w * 4, d.Scan0 + y * d.Stride, w * 4);
    b.UnlockBits(d);
    return b;
  }
  // crop (sx,sy,sw,sh) scaled to ow x oh, 32-bit uncompressed TGA, top-left origin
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
      f.Write((byte)32); f.Write((byte)0x28);
      f.Write(px);
    }
  }
  // the check picture: the cut frame over a dark slate backdrop (so a green fringe or a hole shows), x2, spots outlined
  public static void CheckPng(byte[] p, int w, int h, int[] rects, string path) {
    var src = ToBitmap(p, w, h);
    var o = new Bitmap(w, h, PixelFormat.Format32bppArgb);
    using (var g = Graphics.FromImage(o)) {
      g.Clear(Color.FromArgb(255, 18, 20, 26));
      g.DrawImage(src, 0, 0, w, h);
      var pen = new Pen(Color.FromArgb(255, 255, 0, 255), 1);
      for (int i = 0; i + 3 < rects.Length; i += 4) g.DrawRectangle(pen, rects[i], rects[i + 1], rects[i + 2] - rects[i], rects[i + 3] - rects[i + 1]);
    }
    o.Save(path); o.Dispose(); src.Dispose();
  }
}
"@
Add-Type -TypeDefinition $code -ReferencedAssemblies System.Drawing, PresentationCore, WindowsBase, System.Xaml

$px = [FRArt]::Load($Src)
$w = [FRArt]::W; $h = [FRArt]::H
if ($w -ne 896 -or $h -ne 1200) { throw "expected the 896 x 1200 picture, got $w x $h (the measured spots are for that one)" }

# measured spots, in the picture's own pixels (x1, y1, x2, y2)
$spots = [ordered]@{
  addfriend  = @(142, 940, 440, 997);   sendmsg   = @(460, 940, 760, 997)
  removefr   = @(142, 1008, 440, 1065); invite    = @(460, 1008, 760, 1065)
  tabfriends = @(137, 173, 262, 229);   tabignore = @(272, 173, 397, 229)
  btfriends  = @(77, 1100, 255, 1180);  btwho     = @(260, 1100, 410, 1171)
  btguild    = @(415, 1100, 567, 1171); btraid    = @(572, 1100, 720, 1171)
  close      = @(801, 88, 851, 138)
}

# the plain pieces first, from the untouched picture
$tmp = $px.Clone()
[FRArt]::Wipe($tmp, $w, 156, 426, 950, 987)            # "Add Friend"
[FRArt]::Wipe($tmp, $w, 150, 250, 183, 221)            # "Friends" (lit tab)
[FRArt]::Wipe($tmp, $w, 284, 386, 183, 221)            # "Ignore" (dark tab)
$tb = [FRArt]::ToBitmap($tmp, $w, $h)
$s = $spots.addfriend;  [FRArt]::SaveTga($tb, $s[0], $s[1], $s[2] - $s[0] + 1, $s[3] - $s[1] + 1, 256, 64, (Join-Path $out "friendbutton.tga"))
$s = $spots.tabfriends; [FRArt]::SaveTga($tb, $s[0], $s[1], $s[2] - $s[0] + 1, $s[3] - $s[1] + 1, 128, 64, (Join-Path $out "friendtab-on.tga"))
$s = $spots.tabignore;  [FRArt]::SaveTga($tb, $s[0], $s[1], $s[2] - $s[0] + 1, $s[3] - $s[1] + 1, 128, 64, (Join-Path $out "friendtab-off.tga"))
$tb.Dispose()

# the opening keyed out
$op = [FRArt]::Key($px, $w, $h, 4)
$box = [FRArt]::Box($px, $w, $h)
$bx = $box[0]; $by = $box[1]; $bw = $box[2] - $box[0] + 1; $bh = $box[3] - $box[1] + 1
$bm = [FRArt]::ToBitmap($px, $w, $h)
[FRArt]::SaveTga($bm, $bx, $by, $bw, $bh, 512, 1024, (Join-Path $out "friendframe.tga"))
$bm.Dispose()

if ($Check) {
  $r = New-Object System.Collections.Generic.List[int]
  foreach ($v in $spots.Values) { $r.AddRange([int[]]$v) }
  $r.AddRange([int[]]@($op[0], $op[1], $op[2], $op[3]))
  [FRArt]::CheckPng($px, $w, $h, $r.ToArray(), (Join-Path $env:TEMP "friendframe-check.png"))
}

"picture box   x $bx..$($box[2])  y $by..$($box[3])  ($bw x $bh)"
"opening       x $($op[0])..$($op[2])  y $($op[1])..$($op[3])  ($($op[2] - $op[0] + 1) x $($op[3] - $op[1] + 1))"
"for FA.ART (box-relative): w = $bw, h = $bh, l = $($op[0] - $bx), t = $($op[1] - $by), r = $($op[2] - $bx + 1), b = $($op[3] - $by + 1)"
foreach ($k in $spots.Keys) { $v = $spots[$k]; "  $k = { $($v[0] - $bx), $($v[1] - $by), $($v[2] - $bx + 1), $($v[3] - $by + 1) }," }
Get-ChildItem $out -Filter "friend*.tga" | ForEach-Object { "{0,-18} {1,8} bytes" -f $_.Name, $_.Length }
