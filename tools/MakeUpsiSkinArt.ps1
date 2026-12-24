# The UpsiUI skin of the options window (24 Dec 2026): the user's own picture (docs\src\skin-upsi.png, 1024 x 1024, a square
# window with a two-row header) fitted to our wide window, whose header has one row.
#   - its painted words, buttons, page and emblem are taken out; borders, corners and the red X stay
#   - its opening (22,258)-(1002,965) goes on the Christmas skin's (50,174)-(974,940), one scale for corners and borders;
#     only the plain slate between the header's top and its lower line is squeezed (two rows of buttons -> one)
#   - the emblem is its own picture, emblem.tga (512 x 512, from docs\logo-source.png: sharper than the one in the picture);
#     modules\xmas-skin.lua lays it over the frame (SKINS.upsi emblem)
# Writes img\skin-upsi\frame1-4.tga + emblem.tga. Then: tools\MakeOctoSkinLayers.ps1 -Name upsi (colour layers).
#   powershell -ExecutionPolicy Bypass -File tools\MakeUpsiSkinArt.ps1
$ErrorActionPreference = "Stop"
$root = Split-Path $PSScriptRoot; $out = Join-Path $root "img\skin-upsi"
if (-not (Test-Path $out)) { New-Item -ItemType Directory $out | Out-Null }
Add-Type -AssemblyName System.Drawing
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @"
using System; using System.Collections.Generic; using System.Drawing; using System.Drawing.Imaging; using System.IO; using System.Runtime.InteropServices;
public class Us {
  public int W, H; public byte[] P;
  public static Us Blank(int w, int h) { var x = new Us(); x.W = w; x.H = h; x.P = new byte[w * h * 4]; return x; }
  public static Us Load(string f) {
    using (var b = new Bitmap(f)) { var x = Blank(b.Width, b.Height);
      var d = b.LockBits(new Rectangle(0, 0, x.W, x.H), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
      for (int y = 0; y < x.H; y++) Marshal.Copy(d.Scan0 + y * d.Stride, x.P, y * x.W * 4, x.W * 4);
      b.UnlockBits(d); return x; }
  }
  public void Tga(string f) { using (var w = new BinaryWriter(File.Create(f))) { w.Write(new byte[] { 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0 }); w.Write((short)W); w.Write((short)H); w.Write((byte)32); w.Write((byte)0x28); w.Write(P); } }
  int I(int x, int y) { return (y * W + x) * 4; }
  public void Clear(int x1, int y1, int x2, int y2) { for (int y = y1; y <= y2; y++) for (int x = x1; x <= x2; x++) { int i = I(x, y); P[i] = P[i + 1] = P[i + 2] = P[i + 3] = 0; } }
  // each row becomes the middle colour of its 9 px at sx (plain slate there), with a faint grain
  public void Wipe(int sx, int x1, int y1, int x2, int y2) {
    var rnd = new Random(11);
    for (int y = y1; y <= y2; y++) { var m = new int[3];
      for (int c = 0; c < 3; c++) { var v = new List<int>(); for (int x = sx; x <= sx + 8; x++) v.Add(P[I(x, y) + c]); v.Sort(); m[c] = v[4]; }
      for (int x = x1; x <= x2; x++) { int i = I(x, y), g = rnd.Next(-1, 2); for (int c = 0; c < 3; c++) P[i + c] = (byte)Math.Max(0, Math.Min(255, m[c] + g)); P[i + 3] = 255; } }
  }
  // columns x1..x2 get the 80 columns from sx, there and back (the border behind the emblem)
  public void Cols(int sx, int x1, int y1, int x2, int y2) {
    for (int y = y1; y <= y2; y++) for (int x = x1; x <= x2; x++) { int k = (x - x1) % 160; if (k > 79) k = 159 - k; Array.Copy(P, I(sx + k, y), P, I(x, y), 4); }
  }
  // area average (n x n looks per pixel, alpha counted in): dest pixel -> src place through fx and fy tables
  static double Look(double[] t, double v) { // t = d0, s0, d1, s1, ...
    int k = 0; while (k + 4 < t.Length && v > t[k + 2]) k += 2;
    return t[k + 1] + (v - t[k]) * (t[k + 3] - t[k + 1]) / (t[k + 2] - t[k]);
  }
  public Us Map(int w, int h, double[] tx, double[] ty, int n) {
    var o = Blank(w, h);
    for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) { double a = 0, r = 0, g = 0, b = 0;
      for (int s = 0; s < n * n; s++) {
        double fx = Look(tx, x + (s % n + .5) / n) - .5, fy = Look(ty, y + (s / n + .5) / n) - .5; int ix = (int)Math.Floor(fx), iy = (int)Math.Floor(fy); double ax = fx - ix, ay = fy - iy;
        for (int q = 0; q < 4; q++) { int px = ix + (q & 1), py = iy + (q >> 1); if (px < 0 || py < 0 || px >= W || py >= H) continue;
          double k = ((q & 1) == 1 ? ax : 1 - ax) * ((q >> 1) == 1 ? ay : 1 - ay); int i = I(px, py); double al = P[i + 3] / 255.0 * k; a += al; b += P[i] * al; g += P[i + 1] * al; r += P[i + 2] * al; } }
      if (a <= 0) continue; int e = (y * w + x) * 4; o.P[e] = (byte)Math.Min(255, b / a + .5); o.P[e + 1] = (byte)Math.Min(255, g / a + .5); o.P[e + 2] = (byte)Math.Min(255, r / a + .5); o.P[e + 3] = (byte)Math.Min(255, a / (n * n) * 255 + .5); }
    return o;
  }
  // a soft dark shade of the picture's own shape, r px wide, laid under it
  public void Shade(int r, double strength) {
    var a = new double[W * H]; for (int i = 0; i < W * H; i++) a[i] = P[i * 4 + 3] / 255.0;
    for (int pass = 0; pass < 2; pass++) { var t = new double[W * H];
      for (int y = 0; y < H; y++) for (int x = 0; x < W; x++) { double s = 0; for (int d = -r; d <= r; d++) { int k = x + d; if (k >= 0 && k < W) s += a[y * W + k]; } t[y * W + x] = s / (2 * r + 1); }
      for (int x = 0; x < W; x++) for (int y = 0; y < H; y++) { double s = 0; for (int d = -r; d <= r; d++) { int k = y + d; if (k >= 0 && k < H) s += t[k * W + x]; } a[y * W + x] = s / (2 * r + 1); } }
    for (int i = 0; i < W * H; i++) { double p = P[i * 4 + 3] / 255.0, d = a[i] * strength * (1 - p), al = p + d; if (al <= 0) continue;
      P[i * 4] = (byte)((P[i * 4] * p + 10 * d) / al); P[i * 4 + 1] = (byte)((P[i * 4 + 1] * p + 6 * d) / al); P[i * 4 + 2] = (byte)((P[i * 4 + 2] * p + 3 * d) / al); P[i * 4 + 3] = (byte)(al * 255 + .5); }
  }
  // alpha below lo = nothing (the source's near-invisible specks)
  public void Clean(int lo) { for (int i = 3; i < P.Length; i += 4) if (P[i] < lo) { P[i] = P[i - 1] = P[i - 2] = P[i - 3] = 0; } }
  public Us Tile(int x0, int y0) { var o = Blank(512, 512); for (int y = 0; y < 512; y++) for (int x = 0; x < 512; x++) { int sx = x0 + x, sy = y0 + y; if (sx >= 0 && sy >= 0 && sx < W && sy < H) Array.Copy(P, I(sx, sy), o.P, (y * 512 + x) * 4, 4); } return o; }
}
"@
$p = [Us]::Load((Join-Path $root "docs\src\skin-upsi.png"))
if ($p.W -ne 1024 -or $p.H -ne 1024) { throw "skin-upsi.png must be 1024 x 1024" }
# outside the window: nothing (the picture has black there, and the emblem's top)
$p.Clear(0, 0, 1023, 106); $p.Clear(0, 1019, 1023, 1023); $p.Clear(0, 0, 4, 1023); $p.Clear(1019, 0, 1023, 1023)
# the emblem over the top border and the header's lower line
$p.Cols(180, 380, 107, 650, 119); $p.Cols(180, 380, 252, 650, 262)
$p.Wipe(320, 26, 120, 990, 251); $p.Wipe(320, 26, 200, 996, 251)
$p.Clear(23, 259, 1000, 962)
$p.Wipe(326, 27, 967, 995, 996); $p.Wipe(326, 29, 997, 992, 1009)
$k = 924 / 980
$tx = [double[]](0, (22 - 50 / $k), 50, 22, 974, 1002, 1024, (1002 + 50 / $k))
$ty = [double[]](0, (107 - 82 / $k), 82, 107, (82 + 46 * $k), 153, (174 - 11.5 * $k), 247, 174, 258.5, 940, 965, 1024, (965 + 84 / $k))
$f = $p.Map(1024, 1024, $tx, $ty, 3)
for ($i = 0; $i -lt 4; $i++) { $f.Tile(2 + ($i % 2) * 510 - 1, 6 + [math]::Floor($i / 2) * 510 - 1).Tga((Join-Path $out "frame$($i + 1).tga")) }
# the emblem: (97,138)-(928,916) of the logo, 480 wide in the middle of 512 x 512, with a soft shade round it
$l = [Us]::Load((Join-Path $root "docs\logo-source.png")); $l.Clean(24)
$q = 831 / 480
$ex = [double[]](0, (512.5 - 256 * $q), 512, (512.5 + 256 * $q)); $ey = [double[]](0, (527 - 256 * $q), 512, (527 + 256 * $q))
$e = $l.Map(512, 512, $ex, $ey, 3); $e.Shade(7, .8); $e.Tga((Join-Path $out "emblem.tga"))
"wrote $out"
