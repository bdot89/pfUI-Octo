# The Octo skin of the options window (12 Dec 2026): cuts the user's picture (docs\src\octo-skin.png, 1024 x 1024, with
# its own see-through background) into the textures modules\xmas-skin.lua draws when the Octo skin is picked.
#   powershell -ExecutionPolicy Bypass -File tools\MakeOctoSkinArt.ps1 [-Check <png to write the whole result to>]
# The picture's window opening (68,198)-(955,934) is stretched onto the Christmas skin's opening (50,174)-(974,940), so
# every place the options window puts things (X.At) is the same for both skins. Then:
#   - the pages are cut out (the window draws its own), the painted words, buttons and slider on the header and footer
#     bars are wiped (each row takes its own middle colour), the cog is kept apart as its own picture
# Writes img\octoskin\: frame1-4.tga (4 x 512 x 512: never one picture over 512, see texture-size crash), cog.tga (32 x 32)
# (12 Dec 2026) -Name cartoon|gothic|horde|alliance: the user's four other skin pictures (docs\src\skin-<name>.png), all
# drawn on one template: opening (53,174)-(971,937), header items on y 128-170, a clock in the middle, footer y 941-980.
# They go to img\skin-<name>\ (frame1-4.tga only; the window draws its own cog).
param([string]$Check = "", [string]$Name = "octo")
$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Drawing
$root = Split-Path $PSScriptRoot
if ($Name -eq "octo") { $src = Join-Path $root "docs\src\octo-skin.png"; $out = Join-Path $root "img\octoskin" }
else { $src = Join-Path $root "docs\src\skin-$Name.png"; $out = Join-Path $root "img\skin-$Name" }
if (-not (Test-Path $out)) { New-Item -ItemType Directory $out | Out-Null }

$code = @"
using System; using System.Collections.Generic; using System.Drawing; using System.Drawing.Imaging;
using System.IO; using System.Runtime.InteropServices;
public class Oc {
  public int W, H; public byte[] P; // BGRA
  public static Oc Load(string f) {
    using (var b = new Bitmap(f)) {
      var x = new Oc(); x.W = b.Width; x.H = b.Height; x.P = new byte[x.W * x.H * 4];
      var d = b.LockBits(new Rectangle(0, 0, x.W, x.H), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
      for (int y = 0; y < x.H; y++) Marshal.Copy(d.Scan0 + y * d.Stride, x.P, y * x.W * 4, x.W * 4);
      b.UnlockBits(d); return x;
    }
  }
  public static Oc Blank(int w, int h) { var x = new Oc(); x.W = w; x.H = h; x.P = new byte[w * h * 4]; return x; }
  int I(int x, int y) { return (y * W + x) * 4; }
  public void Tga(string f) {
    using (var w = new BinaryWriter(File.Create(f))) {
      w.Write(new byte[] { 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0 });
      w.Write((short)W); w.Write((short)H); w.Write((byte)32); w.Write((byte)0x28); w.Write(P);
    }
  }
  public void Png(string f) {
    using (var b = new Bitmap(W, H, PixelFormat.Format32bppArgb)) {
      var d = b.LockBits(new Rectangle(0, 0, W, H), ImageLockMode.WriteOnly, PixelFormat.Format32bppArgb);
      for (int y = 0; y < H; y++) Marshal.Copy(P, y * W * 4, d.Scan0 + y * d.Stride, W * 4);
      b.UnlockBits(d); b.Save(f, ImageFormat.Png);
    }
  }
  public Oc Cut(int x0, int y0, int w, int h, int tw, int th) {
    var o = Blank(tw, th);
    for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) {
      int a = I(x0 + x, y0 + y), b = (y * tw + x) * 4;
      for (int c = 0; c < 4; c++) o.P[b + c] = P[a + c];
    }
    return o;
  }
  public void Clear(int x1, int y1, int x2, int y2) {
    for (int y = y1; y <= y2; y++) for (int x = x1; x <= x2; x++) { int i = I(x, y); P[i] = P[i + 1] = P[i + 2] = P[i + 3] = 0; }
  }
  // each row of x1..x2 becomes the middle colour of its first 9 px (clear of the painted things), with a faint grain so it is not flat
  public void Wipe(int x1, int y1, int x2, int y2) {
    var rnd = new Random(11);
    for (int y = y1; y <= y2; y++) {
      var m = new int[3];
      for (int c = 0; c < 3; c++) {
        var v = new List<int>();
        for (int x = x1; x <= x1 + 8; x++) v.Add(P[I(x, y) + c]); // (the clear stretch at the left end)
        v.Sort(); m[c] = v[v.Count / 2];
      }
      for (int x = x1; x <= x2; x++) {
        int i = I(x, y); int g = rnd.Next(-2, 3);
        for (int c = 0; c < 3; c++) { int q = m[c] + g; P[i + c] = (byte)(q < 0 ? 0 : q > 255 ? 255 : q); }
        P[i + 3] = 255;
      }
    }
  }
  // copies the columns sx.. over x1..x2 on rows y1..y2 (the divider without the slider on it)
  public void CopyCols(int sx, int x1, int y1, int x2, int y2) {
    for (int y = y1; y <= y2; y++) for (int x = x1; x <= x2; x++) {
      int a = I(sx + ((x - x1) % 40), y), b = I(x, y);
      for (int c = 0; c < 4; c++) P[b + c] = P[a + c];
    }
  }
  // the clock's painted hands: a disc of radius r becomes the middle colour of the ring just outside it (the window turns its own)
  public void Disc(double cx, double cy, double r) {
    var ring = new List<int>[3]; for (int c = 0; c < 3; c++) ring[c] = new List<int>();
    for (int y = (int)(cy - r - 3); y <= cy + r + 3; y++) for (int x = (int)(cx - r - 3); x <= cx + r + 3; x++) {
      double d = Math.Sqrt((x - cx) * (x - cx) + (y - cy) * (y - cy));
      if (d > r + .5 && d < r + 1.8) for (int c = 0; c < 3; c++) ring[c].Add(P[I(x, y) + c]);
    }
    var m = new int[3]; for (int c = 0; c < 3; c++) { ring[c].Sort(); m[c] = ring[c][ring[c].Count / 2]; }
    for (int y = (int)(cy - r - 1); y <= cy + r + 1; y++) for (int x = (int)(cx - r - 1); x <= cx + r + 1; x++) {
      double d = Math.Sqrt((x - cx) * (x - cx) + (y - cy) * (y - cy));
      double k = d <= r - .5 ? 1 : d >= r + .5 ? 0 : r + .5 - d; int i = I(x, y);
      for (int c = 0; c < 3; c++) P[i + c] = (byte)(P[i + c] * (1 - k) + m[c] * k);
    }
  }
  // (12 Dec 2026) the ERROR picture: its header (two rows) is taller than the window's and its opening shorter. Kept at one
  // scale k (nothing squashed): the header rises above the window (the canvas starts 256 rows above picture row 0), and
  // the opening gets its missing height by showing a band of the side pillars (src rows b0..) twice.
  public Oc FitTall(double sx0, double sy0, double sx1, double sy1, double dx0, double dy0, double dx1, double dy1, double b0) {
    var o = Blank(1024, 1280);
    double k = (dx1 - dx0) / (sx1 - sx0);
    double need = (dy1 - dy0) - (sy1 - sy0) * k;          // rows the opening is short of
    double cut = dy0 + (b0 - sy0) * k;                     // where the band starts on the window
    for (int y = 0; y < 1280; y++) for (int x = 0; x < 1024; x++) {
      double dy = y - 256 + .5, dx = x + .5;
      double fy;
      if (dy < cut) fy = sy0 + (dy - dy0) / k;
      else if (dy < cut + need) fy = b0 + (dy - cut) / k;
      else fy = b0 + (dy - cut - need) / k;
      double fx = sx0 + (dx - dx0) / k;
      fx -= .5; fy -= .5;
      int ix = (int)Math.Floor(fx), iy = (int)Math.Floor(fy);
      if (ix < 0 || iy < 0 || ix + 1 >= W || iy + 1 >= H) continue;
      double ax = fx - ix, ay = fy - iy; int b = (y * 1024 + x) * 4; double[] acc = new double[4];
      for (int q = 0; q < 4; q++) {
        int px = ix + (q & 1), py = iy + (q >> 1);
        double wgt = ((q & 1) == 1 ? ax : 1 - ax) * ((q >> 1) == 1 ? ay : 1 - ay);
        int i = I(px, py); double al = P[i + 3] / 255.0 * wgt;
        acc[0] += P[i] * al; acc[1] += P[i + 1] * al; acc[2] += P[i + 2] * al; acc[3] += al;
      }
      if (acc[3] <= 0) continue;
      for (int c = 0; c < 3; c++) { double v = acc[c] / acc[3]; o.P[b + c] = (byte)(v > 255 ? 255 : v); }
      o.P[b + 3] = (byte)(acc[3] * 255 + .5);
    }
    return o;
  }
  // the picture squeezed into 512 x 256 (bilinear), its top 30% fading to nothing (the page's shade shows through)
  public void Scene(string file, int ow, int oh, int fade) {
    var o = Blank(ow, oh);
    for (int y = 0; y < oh; y++) for (int x = 0; x < ow; x++) {
      double fx = (x + .5) * W / (double)ow - .5, fy = (y + .5) * H / (double)oh - .5;
      int ix = (int)Math.Floor(fx), iy = (int)Math.Floor(fy); if (ix < 0) ix = 0; if (iy < 0) iy = 0;
      if (ix > W - 2) ix = W - 2; if (iy > H - 2) iy = H - 2;
      double ax = fx - ix, ay = fy - iy; int b = (y * ow + x) * 4;
      for (int c = 0; c < 3; c++) {
        double v = P[I(ix, iy) + c] * (1 - ax) * (1 - ay) + P[I(ix + 1, iy) + c] * ax * (1 - ay) + P[I(ix, iy + 1) + c] * (1 - ax) * ay + P[I(ix + 1, iy + 1) + c] * ax * ay;
        o.P[b + c] = (byte)Math.Min(255, v);
      }
      double t = y / (double)fade; t = t > 1 ? 1 : t; t = t * t * (3 - 2 * t);
      o.P[b + 3] = (byte)(255 * t);
    }
    o.Tga(file);
  }
  public Oc TileWH(int x0, int y0, int w, int h) {
    var o = Blank(w, h);
    for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) {
      int sx = x0 + x, sy = y0 + y;
      if (sx < 0 || sy < 0 || sx >= W || sy >= H) continue;
      Array.Copy(P, I(sx, sy), o.P, (y * w + x) * 4, 4);
    }
    return o;
  }
  public Oc Tile(int x0, int y0) {
    var o = Blank(512, 512);
    for (int y = 0; y < 512; y++) for (int x = 0; x < 512; x++) {
      int sx = x0 + x, sy = y0 + y;
      if (sx < 0 || sy < 0 || sx >= W || sy >= H) continue;
      Array.Copy(P, I(sx, sy), o.P, (y * 512 + x) * 4, 4);
    }
    return o;
  }
  // the picture's opening onto the Christmas skin's: bilinear, in a 1024 x 1024 result
  public Oc Fit(double sx0, double sy0, double sx1, double sy1, double dx0, double dy0, double dx1, double dy1) {
    var o = Blank(1024, 1024);
    double kx = (sx1 - sx0) / (dx1 - dx0), ky = (sy1 - sy0) / (dy1 - dy0);
    for (int y = 0; y < 1024; y++) for (int x = 0; x < 1024; x++) {
      double fx = sx0 + (x + .5 - dx0) * kx - .5, fy = sy0 + (y + .5 - dy0) * ky - .5;
      int ix = (int)Math.Floor(fx), iy = (int)Math.Floor(fy);
      if (ix < 0 || iy < 0 || ix + 1 >= W || iy + 1 >= H) continue;
      double ax = fx - ix, ay = fy - iy;
      int b = (y * 1024 + x) * 4;
      double[] acc = new double[4];
      for (int k = 0; k < 4; k++) {
        int px = ix + (k & 1), py = iy + (k >> 1);
        double wgt = ((k & 1) == 1 ? ax : 1 - ax) * ((k >> 1) == 1 ? ay : 1 - ay);
        int i = I(px, py); double al = P[i + 3] / 255.0 * wgt;
        acc[0] += P[i] * al; acc[1] += P[i + 1] * al; acc[2] += P[i + 2] * al; acc[3] += al;
      }
      if (acc[3] <= 0) continue;
      for (int c = 0; c < 3; c++) { double q = acc[c] / acc[3]; o.P[b + c] = (byte)(q > 255 ? 255 : q); }
      o.P[b + 3] = (byte)(acc[3] * 255 + .5);
    }
    return o;
  }
}
"@
Add-Type -TypeDefinition $code -ReferencedAssemblies System.Drawing

$p = [Oc]::Load($src)
if ($p.W -ne 1024 -or $p.H -ne 1024) { throw "octo-skin.png must be 1024 x 1024" }
if ($Name -eq "octo") {
  # the cog, before the header is wiped
  $p.Cut(918, 127, 28, 28, 32, 32).Tga((Join-Path $out "cog.tga"))
  # the pages
  $p.Clear(69, 199, 954, 933)
  # header: online, server time, the five buttons, Window Scale, the cog (the red X on the corner stays)
  $p.Wipe(70, 153, 952, 196)
  $p.Wipe(730, 113, 948, 152)
  # footer: Reload UI ... Close
  $p.Wipe(70, 937, 952, 982)
  $fit = $p.Fit(68, 198, 955, 934, 50, 174, 974, 940)
} elseif ($Name -eq "error") {
  # the ERROR guild picture (its own layout): the page, the painted ONLINE words, the clock's words, the Window Scale
  # panel's words and slider and the footer buttons are wiped; the five big header buttons, the cog and the X stay
  # (the window's buttons lie over them unseen, xmas-skin.lua SKINS.error)
  # (user: "get more of the art in fade it out less") every row below the last panel, in two sharp halves, a short fade
  # the scene from the user's sharper picture of it (docs\src\skin-error-scene.png, 1443 x 973): 1040 x 632 of it,
  # zoomed in round the portal, in two halves
  $sc = [Oc]::Load((Join-Path $root "docs\src\skin-error-scene.png"))
  $sc.TileWH(170, 248, 520, 632).Scene((Join-Path $out "scene1.tga"), 512, 512, 30)
  $sc.TileWH(690, 248, 520, 632).Scene((Join-Path $out "scene2.tga"), 512, 512, 30)
  # (only the stone: right of x 222 the mock-up's page begins - its title and tabs came along as ghost text)
  $p1 = $p.TileWH(176, 318, 64, 512); $p1.Clear(46, 0, 63, 511); $p1.Tga((Join-Path $out "pillar1.tga"))
  $p2 = $p.TileWH(176, 830, 64, 128); $p2.Clear(46, 0, 63, 127); $p2.Tga((Join-Path $out "pillar2.tga"))
  $p.Clear(42, 318, 980, 950)
  $p.Wipe(94, 180, 148, 217)
  $p.Wipe(476, 253, 548, 293)
  # (the panel's inside, words and slider; each row from its own clean inside at x 829-837; the runes below stay)
  $p.Wipe(829, 242, 960, 282)
  $p.Wipe(46, 958, 978, 1004)
  $fit = $p.FitTall(40, 315, 982, 952, 50, 174, 974, 940, 600)
} else {
  # the painted button (Home: its right edge, mirrored for the left - the left has the icon in it - and a clear column) as a 16 x 32 three-part picture, button.tga,
  # before the header is wiped: the window's header buttons wear it (xmas-skin.lua X.Look)
  $bt = [Oc]::Blank(16, 32)
  for ($y = 0; $y -lt 32; $y++) { for ($x = 0; $x -lt 16; $x++) {
    $sx = if ($x -lt 6) { 802 - $x } elseif ($x -lt 10) { 796 } else { 797 + $x - 10 }
    $a = ((134 + $y) * $p.W + $sx) * 4; $b = ($y * 16 + $x) * 4
    for ($c = 0; $c -lt 4; $c++) { $bt.P[$b + $c] = $p.P[$a + $c] } } }
  $bt.Tga((Join-Path $out "button.tga"))
  # (the template's painted cog, top right, stays: the window's own cog button sits on it, xmas-skin.lua SKINS cog)
  $p.Clear(54, 175, 970, 936)
  # header left of the clock (online, three buttons), the clock's painted time, right of it (two buttons, scale)
  $p.Wipe(56, 127, 452, 171)
  $p.Wipe(497, 131, 558, 169)
  $p.Disc(478.8, 150, 8.5)
  $p.Wipe(576, 127, 968, 171)
  $p.Wipe(56, 940, 968, 981)
  $fit = $p.Fit(53, 174, 971, 937, 50, 174, 974, 940)
}
if ($Check) { $fit.Png($Check) }
# four pictures of 512 x 512, laid as in the Christmas skin: tile i shows picture px (2 + col*510, 6 + row*510), 510 x 510,
# with a 1 px margin of its neighbour all round
if ($Name -eq "error") {
  # the canvas starts 256 rows above the window's picture: the four usual pieces from row 256, two more (512 x 256) above
  for ($i = 0; $i -lt 4; $i++) {
    $col = $i % 2; $row = [math]::Floor($i / 2)
    $fit.TileWH(2 + $col * 510 - 1, 256 + 6 + $row * 510 - 1, 512, 512).Tga((Join-Path $out ("frame" + ($i + 1) + ".tga")))
  }
  for ($i = 0; $i -lt 2; $i++) {
    $fit.TileWH(2 + $i * 510 - 1, 7, 512, 256).Tga((Join-Path $out ("frame" + ($i + 5) + ".tga")))
  }
  "wrote $out (tall)"
  return
}
for ($i = 0; $i -lt 4; $i++) {
  $col = $i % 2; $row = [math]::Floor($i / 2)
  $x0 = 2 + $col * 510 - 1; $y0 = 6 + $row * 510 - 1
  $t = $fit.Tile($x0, $y0)
  $t.Tga((Join-Path $out ("frame" + ($i + 1) + ".tga")))
}
"wrote $out"
