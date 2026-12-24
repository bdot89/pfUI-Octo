# The window skins' painted name (24 Dec 2026, the rebrand): the pictures in docs\src said "pfUI-Octo". This paints the old
# words over (a smooth fill from the pixels round them) and lays the gold "UpsiUI" letters of the user's emblem
# (docs\logo-source.png) there. "Bdot89" stays. Run ONCE per picture that says the old name; then MakeOctoSkinArt.ps1 and
# MakeOctoSkinLayers.ps1 -Name <name> (Christmas: MakeXmasArt.ps1, MakeSkinLayers.ps1 -Skins xmas).
#   powershell -ExecutionPolicy Bypass -File tools\MakeSkinName.ps1 [-From <folder with the old pictures>] [-Sheet <png>]
param([string]$From = "", [string]$Sheet = "")
$ErrorActionPreference = "Stop"
$root = Split-Path $PSScriptRoot; $dst = Join-Path $root "docs\src"; if (-not $From) { $From = $dst }
Add-Type -AssemblyName System.Drawing
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @"
using System; using System.Collections.Generic; using System.Drawing; using System.Drawing.Imaging; using System.IO; using System.Runtime.InteropServices;
public class Sn {
  public int W, H; public byte[] P;
  public static Sn Load(string f) {
    using (var b = new Bitmap(new MemoryStream(File.ReadAllBytes(f)))) {
      var x = new Sn(); x.W = b.Width; x.H = b.Height; x.P = new byte[x.W * x.H * 4];
      var d = b.LockBits(new Rectangle(0, 0, x.W, x.H), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
      for (int y = 0; y < x.H; y++) Marshal.Copy(d.Scan0 + y * d.Stride, x.P, y * x.W * 4, x.W * 4);
      b.UnlockBits(d); return x;
    }
  }
  public void Png(string f) {
    using (var b = new Bitmap(W, H, PixelFormat.Format32bppArgb)) {
      var d = b.LockBits(new Rectangle(0, 0, W, H), ImageLockMode.WriteOnly, PixelFormat.Format32bppArgb);
      for (int y = 0; y < H; y++) Marshal.Copy(P, y * W * 4, d.Scan0 + y * d.Stride, W * 4);
      b.UnlockBits(d); b.Save(f, ImageFormat.Png);
    }
  }
  // the emblem's letters: gold pixels in the word's box, joined, only big pieces; small holes (cracks, key pattern) filled
  public Sn Letters(int x0, int y0, int w, int h) {
    var m = new bool[w * h];
    for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) {
      int i = ((y0 + y) * W + x0 + x) * 4; double b = P[i], g = P[i + 1], r = P[i + 2];
      m[y * w + x] = r > b * 1.18 && r > g * 1.02 && r > 62;
    }
    var id = new int[w * h]; int n = 0; var keep = new bool[w * h];
    for (int s = 0; s < w * h; s++) if (m[s] && id[s] == 0) {
      n++; var q = new List<int>(); q.Add(s); id[s] = n; int top = h, bot = 0, lef = w, rig = 0;
      for (int k = 0; k < q.Count; k++) { int c = q[k], cx = c % w, cy = c / w;
        if (cy < top) top = cy; if (cy > bot) bot = cy; if (cx < lef) lef = cx; if (cx > rig) rig = cx;
        for (int e = 0; e < 4; e++) { int nx = cx + (e == 0 ? 1 : e == 1 ? -1 : 0), ny = cy + (e == 2 ? 1 : e == 3 ? -1 : 0);
          if (nx < 0 || ny < 0 || nx >= w || ny >= h) continue; int o = ny * w + nx; if (m[o] && id[o] == 0) { id[o] = n; q.Add(o); } } }
      bool dot = q.Count > 700 && top < 40 && bot < 60 && lef > 390 && rig < 460;
      bool big = q.Count > 2500 && bot - top > 90;
      if (dot || big) { foreach (int c in q) keep[c] = true; Found += "  piece " + lef + "-" + rig + " x " + top + "-" + bot + " " + q.Count + "\n"; }
    }
    m = keep;
    // close cracks of up to 8 px
    m = Grow(m, w, h, 4, true); m = Grow(m, w, h, 4, false);
    var o2 = new Sn(); o2.W = w; o2.H = h; o2.P = new byte[w * h * 4];
    for (int i = 0; i < w * h; i++) if (m[i]) { int a = ((y0 + i / w) * W + x0 + i % w) * 4; for (int c = 0; c < 3; c++) o2.P[i * 4 + c] = P[a + c]; o2.P[i * 4 + 3] = 255; }
    return o2;
  }
  public string Found = "";
  static bool[] Grow(bool[] m, int w, int h, int r, bool on) {
    var o = new bool[w * h];
    for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) { bool hit = false;
      for (int dy = -r; dy <= r && !hit; dy++) for (int dx = -r; dx <= r && !hit; dx++) { if (dx * dx + dy * dy > r * r) continue; int nx = x + dx, ny = y + dy;
        bool v = nx >= 0 && ny >= 0 && nx < w && ny < h && m[ny * w + nx]; if (v == on) hit = true; }
      o[y * w + x] = hit ? on : !on; }
    return o;
  }
  // a smooth fill of the boxes (x0,y0,x1,y1, ...) from what lies round them, with the faint grain of the picture
  public void Fill(int[] bx, int grain) {
    var inn = new bool[W * H]; var L = new List<int>();
    for (int k = 0; k + 3 < bx.Length; k += 4) for (int y = bx[k + 1]; y <= bx[k + 3]; y++) for (int x = bx[k]; x <= bx[k + 2]; x++) { int i = y * W + x; if (!inn[i]) { inn[i] = true; L.Add(i); } }
    var v = new double[W * H * 3]; for (int i = 0; i < W * H; i++) for (int c = 0; c < 3; c++) v[i * 3 + c] = P[i * 4 + c];
    foreach (int i in L) { int y = i / W, x = i % W, l = x, r = x, t = y, b = y; while (inn[y * W + l]) l--; while (inn[y * W + r]) r++; while (inn[t * W + x]) t--; while (inn[b * W + x]) b++;
      for (int c = 0; c < 3; c++) v[i * 3 + c] = (v[(t * W + x) * 3 + c] * (b - y) + v[(b * W + x) * 3 + c] * (y - t)) / (b - t); }
    for (int it = 0; it < 900; it++) foreach (int i in L) for (int c = 0; c < 3; c++) v[i * 3 + c] = (v[(i - 1) * 3 + c] + v[(i + 1) * 3 + c] + v[(i - W) * 3 + c] + v[(i + W) * 3 + c]) / 4;
    var rnd = new Random(7);
    foreach (int i in L) { int g = rnd.Next(-grain, grain + 1); for (int c = 0; c < 3; c++) P[i * 4 + c] = B(v[i * 3 + c] + g); P[i * 4 + 3] = 255; }
  }
  static byte B(double v) { return (byte)(v < 0 ? 0 : v > 255 ? 255 : v + .5); }
  // the letters w x h big at x, y: a dark edge and soft shadow, then the letters; silver > 0 = that much steel instead of gold
  public void Lay(Sn t, double x, double y, double w, double h, double silver, double sr, double sg, double sb, double lift, int er, int eg, int eb) {
    int X0 = (int)x - 6, Y0 = (int)y - 6, X1 = (int)(x + w) + 7, Y1 = (int)(y + h) + 7, N = 6; int cw = X1 - X0, ch = Y1 - Y0;
    var A = new double[cw * ch]; var C = new double[cw * ch * 3];
    for (int py = 0; py < ch; py++) for (int px = 0; px < cw; px++) for (int s = 0; s < N * N; s++) {
      double fx = (X0 + px + (s % N + .5) / N - x) / w * t.W, fy = (Y0 + py + (s / N + .5) / N - y) / h * t.H; int ix = (int)Math.Floor(fx), iy = (int)Math.Floor(fy);
      if (ix < 0 || iy < 0 || ix >= t.W || iy >= t.H) continue; int i = (iy * t.W + ix) * 4; if (t.P[i + 3] == 0) continue;
      A[py * cw + px] += 1.0 / (N * N); for (int c = 0; c < 3; c++) C[(py * cw + px) * 3 + c] += t.P[i + c] / (double)(N * N);
    }
    for (int py = 0; py < ch; py++) for (int px = 0; px < cw; px++) {
      double e = 0, sh = 0;
      for (int dy = -4; dy <= 4; dy++) for (int dx = -4; dx <= 4; dx++) { int nx = px + dx, ny = py + dy; if (nx < 0 || ny < 0 || nx >= cw || ny >= ch) continue; double a = A[ny * cw + nx], d = Math.Sqrt(dx * dx + dy * dy);
        double k = d <= 1.2 ? 1 : d < 2.4 ? (2.4 - d) / 1.2 : 0; if (a * k > e) e = a * k; double q = d < 4.5 ? (4.5 - d) / 4.5 * .6 : 0; if (a * q > sh) sh = a * q; }
      double dark = Math.Max(e * .95, sh); int o = ((Y0 + py) * W + X0 + px) * 4; int m = py * cw + px;
      P[o] = B(P[o] * (1 - dark) + eb * dark); P[o + 1] = B(P[o + 1] * (1 - dark) + eg * dark); P[o + 2] = B(P[o + 2] * (1 - dark) + er * dark);
      if (P[o + 3] < 255) P[o + 3] = B(Math.Max(P[o + 3], dark * 255));
      double al = A[m]; if (al <= 0) continue; double b = C[m * 3] / al, g = C[m * 3 + 1] / al, r = C[m * 3 + 2] / al;
      double lu = .3 * r + .59 * g + .11 * b; b = b * (1 - silver) + lu * sb * silver; g = g * (1 - silver) + lu * sg * silver; r = r * (1 - silver) + lu * sr * silver;
      double[] z = { b, g, r }; for (int c = 0; c < 3; c++) { double q = 255 * Math.Pow(Math.Min(1, Math.Max(0, z[c] / 255 * lift)), .92); P[o + c] = B(P[o + c] * (1 - al) + q * al); }
      P[o + 3] = 255;
    }
  }
}
"@
$logo = [Sn]::Load((Join-Path $root "docs\logo-source.png"))
$word = $logo.Letters(158, 416, 712, 256)
Write-Host $logo.Found
if ($Sheet) { $word.Png(($Sheet -replace '\.png$', '-word.png')) }
# name, the old words' boxes, where the word goes (x, y, w, h), silver (how much; its r g b), brighter, its dark edge
$T = @(
  @{ n = "octo-skin";      box = 454,111,577,138, 454,139,489,144; at = 451,105,122,39; s = 0; e = 6,16,24 }
  @{ n = "skin-alliance";  box = 450,83,573,111                 ;  at = 453,80,114,34; s = 0; e = 6,14,34 }
  @{ n = "skin-cartoon";   box = 450,85,574,111, 448,112,464,117;  at = 453,80,114,34; s = 0; e = 40,20,50 }
  @{ n = "skin-gothic";    box = 450,86,573,112, 448,112,464,117;  at = 453,80,114,34; s = .92; c = 1.02,.96,1.2; e = 10,8,16 }
  @{ n = "skin-horde";     box = 450,85,573,112, 448,112,464,117;  at = 453,80,114,34; s = .9; c = 1.08,1.02,1.0; e = 12,8,8 }
  @{ n = "skin-steampunk"; box = 450,85,573,112, 448,112,464,117;  at = 453,80,114,34; s = 0; e = 22,12,6 }
  @{ n = "xmas-skin";      box = 450,84,576,111, 450,112,488,115;   at = 451,79,122,38; s = 0; e = 24,6,6 }
  @{ n = "skin-error";     box = 429,160,594,193, 429,194,447,197;  at = 433,155,156,48; s = 0; e = 26,8,4 }
)
$sheetBmp = $null; if ($Sheet) { $sheetBmp = New-Object Drawing.Bitmap 1600, 1360; $gr = [Drawing.Graphics]::FromImage($sheetBmp); $gr.Clear([Drawing.Color]::DimGray); $gr.InterpolationMode = "HighQualityBicubic" }
$i = 0
foreach ($k in $T) {
  $p = [Sn]::Load((Join-Path $From ($k.n + ".png")))
  $p.Fill([int[]]$k.box, 2)
  $c = if ($k.c) { $k.c } else { 1, 1, 1 }; $a = $k.at; $e = $k.e
  $p.Lay($word, $a[0], $a[1], $a[2], $a[3], $k.s, $c[0], $c[1], $c[2], 1.22, $e[0], $e[1], $e[2])
  $f = Join-Path $dst ($k.n + ".png"); $p.Png($f)
  if ($sheetBmp) { $b = [Drawing.Bitmap]::FromFile($f); $oy = if ($k.n -eq "skin-error") { 90 } else { 40 }; $gr.DrawImage($b, (New-Object Drawing.Rectangle (($i % 2) * 800), ([int][Math]::Floor($i / 2) * 340), 790, 330), 354, $oy, 316, 132, "Pixel"); $b.Dispose() }
  $i++
}
if ($sheetBmp) { $sheetBmp.Save($Sheet) }
"painted $i pictures"
