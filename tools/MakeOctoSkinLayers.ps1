# pfUI Octo :: colour layers of the window skins' frames (12 Dec 2026), the way OctoOps' tools\MakeColourLayers.ps1 does it.
# User: "look at octoops how it changes the logo amazingly ... Ours just smudges colour everywhere", then "do the colour split".
# Tinting the whole picture with one colour smudged everything. Instead each frame piece is split into:
#   frameN-base  the picture with its main-colour and trim parts turned grey (letters, shadows, the X stay as painted)
#   frameN-a     only the main parts, as brightness  -> tinted with the main colour
#   frameN-c     only the trim, as brightness        -> tinted with the trim colour
# xmas-skin.lua lays a and c over base and tints them (SetVertexColor); "As painted" shows the untouched frameN.
# Run after MakeOctoSkinArt.ps1, once per skin:
#   powershell -ExecutionPolicy Bypass -File tools\MakeOctoSkinLayers.ps1 -Name octo|cartoon|gothic|horde|alliance [-Check <png>]
param([string]$Check = '', [string]$Name = 'octo')
$ErrorActionPreference = 'Stop'
$sub = if ($Name -eq 'octo') { 'octoskin' } else { "skin-$Name" }
$dir = (Resolve-Path (Join-Path $PSScriptRoot "..\img\$sub")).Path
# each skin: main hue from, to (may wrap past 360), the least strength that counts as main; trim hue from, to
#   octo     the octopus' teal-blue-purple and the slate body; bronze trim
#   cartoon  the purple octopus and arches; gold trim
#   gothic   the purple glow, crystals and tentacles; the dull bronze bits
#   horde    the blood red; brown-bronze trim
#   alliance the royal blue; gold trim
$RANGES = @{ octo = @(160, 348, 0.07, 14, 80); cartoon = @(255, 335, 0.18, 34, 66); gothic = @(245, 335, 0.12, 14, 70);
  horde = @(335, 18, 0.30, 20, 50); alliance = @(195, 245, 0.25, 30, 66);
  steampunk = @(8, 34, 0.30, 36, 60);
  upsi = @(160, 250, 0.07, 14, 80);
  error = @(350, 42, 0.45, 205, 255) }
$R = $RANGES[$Name]
if (-not $R) { throw "unknown skin $Name" }
Add-Type -AssemblyName System.Drawing
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @"
using System; using System.IO; using System.Drawing; using System.Drawing.Imaging; using System.Runtime.InteropServices;
public static class OcLayers2 {
  static double Ramp(double x, double a, double b) { double t = (x - a) / (b - a); t = t < 0 ? 0 : t > 1 ? 1 : t; return t * t * (3 - 2 * t); }
  static byte B(double v) { return (byte)(v < 0 ? 0 : v > 255 ? 255 : v + 0.5); }
  // how far hue h lies inside a..b (soft edges), a range may wrap past 360
  static double In(double h, double a, double b) {
    if (b < a) { b += 360; if (h < a - 10) h += 360; }
    return Ramp(h, a - 10, a + 6) * (1 - Ramp(h, b - 6, b + 10));
  }
  public static void Split(string dir, string name, double m0, double m1, double ms, double t0, double t1) {
    byte[] src = File.ReadAllBytes(Path.Combine(dir, name + ".tga"));
    if (src[2] != 2 || src[16] != 32) throw new Exception(name + ": only plain 32 bit TGA");
    int w = src[12] + 256 * src[13], h = src[14] + 256 * src[15], at = 18 + src[0], n = w * h;
    byte[][] o = new byte[3][];
    for (int k = 0; k < 3; k++) { o[k] = new byte[at + n * 4]; Array.Copy(src, o[k], at); }
    for (int i = 0; i < n; i++) {
      int p = at + i * 4;
      double b = src[p], g = src[p + 1], r = src[p + 2], a = src[p + 3];
      double mx = Math.Max(r, Math.Max(g, b)), mn = Math.Min(r, Math.Min(g, b)), d = mx - mn;
      double s = mx > 0 ? d / mx : 0, v = mx / 255, hue = 0;
      if (d > 0) { hue = mx == r ? 60 * ((g - b) / d) : mx == g ? 60 * ((b - r) / d + 2) : 60 * ((r - g) / d + 4); if (hue < 0) hue += 360; }
      double m = In(hue, m0, m1) * Ramp(s, ms, ms + 0.15) * (1 - Ramp(v - s, 0.62, 0.8));
      double c = In(hue, t0, t1) * Ramp(s, 0.18, 0.36) * (1 - m);
      double luma = 0.3 * r + 0.59 * g + 0.11 * b;
      double gk = m * Math.Min(1, s / 0.7) + c * Math.Min(1, s / 0.6); gk = gk > 1 ? 1 : gk;
      o[0][p] = B(b + (luma - b) * gk); o[0][p + 1] = B(g + (luma - g) * gk); o[0][p + 2] = B(r + (luma - r) * gk); o[0][p + 3] = src[p + 3];
      // (12 Dec 2026, user: "this blending is really bad") the colour goes on only as strongly as the pixel had colour:
      // a faintly blue steel tentacle stays mostly steel, a deep blue banner turns deep red. Painting every main pixel at
      // full strength made grey parts loud and their edges blotchy.
      double ks = Math.Min(1, s / 0.7), kt = Math.Min(1, s / 0.6);
      o[1][p] = o[1][p + 1] = o[1][p + 2] = B(mx); o[1][p + 3] = B(a * m * ks);
      o[2][p] = o[2][p + 1] = o[2][p + 2] = B(mx); o[2][p + 3] = B(a * c * kt);
    }
    string[] suffix = { "-base", "-a", "-c" };
    for (int k = 0; k < 3; k++) File.WriteAllBytes(Path.Combine(dir, name + suffix[k] + ".tga"), o[k]);
  }
  // the four pieces put together in three colours, to look at
  public static void Check(string dir, string file) {
    double[][][] looks = { new[]{ new[]{.75,.45,1.0}, new[]{.85,.85,.95} }, new[]{ new[]{.35,1,.5}, new[]{1,.8,.4} },
                           new[]{ new[]{1,.35,.3}, new[]{1,.75,.4} } };
    int S = 512;
    var bmp = new Bitmap(S * looks.Length, S, PixelFormat.Format32bppArgb);
    for (int l = 0; l < looks.Length; l++) for (int t = 0; t < 4; t++) {
      string nm = "frame" + (t + 1);
      byte[] bs = File.ReadAllBytes(Path.Combine(dir, nm + "-base.tga")), la = File.ReadAllBytes(Path.Combine(dir, nm + "-a.tga")), lc = File.ReadAllBytes(Path.Combine(dir, nm + "-c.tga"));
      bool top = (bs[17] & 32) != 0;
      for (int y = 0; y < S; y += 2) for (int x = 0; x < S; x += 2) {
        int q = 18 + ((top ? y : S - 1 - y) * S + x) * 4; double[] col = new double[3];
        for (int c = 0; c < 3; c++) {
          double al = bs[q + 3] / 255.0, val = 40 * (1 - al) + bs[q + c] * al;
          al = la[q + 3] / 255.0; val = val * (1 - al) + la[q + c] * looks[l][0][2 - c] * al;
          al = lc[q + 3] / 255.0; val = val * (1 - al) + lc[q + c] * looks[l][1][2 - c] * al;
          col[c] = val;
        }
        int px = l * S + (t % 2) * S / 2 + x / 2, py = (t / 2) * S / 2 + y / 2;
        bmp.SetPixel(px, py, Color.FromArgb(255, B(col[2]), B(col[1]), B(col[0])));
      }
    }
    bmp.Save(file);
  }
}
"@
foreach ($i in 1..6) { if (-not (Test-Path (Join-Path $dir "frame$i.tga"))) { continue }; [OcLayers2]::Split($dir, "frame$i", $R[0], $R[1], $R[2], $R[3], $R[4]) }
if ($Check) { [OcLayers2]::Check($dir, $Check) }
"wrote $dir\frame1-4 -base/-a/-c"
