# pfUI Octo :: colour layers of EVERY window skin's frame (12 Dec 2026; one run does img\octoskin and img\xmas,
# a new skin = add its folder to -Skins). The skin's two main tones are found from its pictures (or given in -Tones).
# Was MakeOctoSkinLayers.ps1 (Octo skin only), the way OctoOps' tools\MakeColourLayers.ps1 does it.
# User: "look at octoops how it changes the logo amazingly ... Ours just smudges colour everywhere".
# Tinting the whole picture with one colour smudged everything. Instead each frame piece is split into:
#   frameN-base  the picture with its main-colour parts turned grey (bronze, letters, red X stay as painted)
#   frameN-a     the tentacles, as brightness            -> steel with a hint of the main colour
#   frameN-b     the head, the "Octo" letters, the slate body -> the main colour (as OctoOps' hood)
#   frameN-c     only the bronze and gold trim, as brightness                                           -> trim colour
# xmas-skin.lua lays a and c over base and tints them (SetVertexColor); "As painted" shows the untouched frameN.
# Run after MakeOctoSkinArt.ps1:  powershell -ExecutionPolicy Bypass -File tools\MakeOctoSkinLayers.ps1 [-Check <png>]
param([string[]]$Skins = @('octoskin', 'xmas'), [string]$Check = '', [hashtable]$Tones = @{ octoskin = @(268, 190) })
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @"
using System; using System.IO; using System.Drawing; using System.Drawing.Imaging; using System.Runtime.InteropServices;
public static class OcLayers {
  static double Ramp(double x, double a, double b) { double t = (x - a) / (b - a); t = t < 0 ? 0 : t > 1 ? 1 : t; return t * t * (3 - 2 * t); }
  static byte B(double v) { return (byte)(v < 0 ? 0 : v > 255 ? 255 : v + 0.5); }
  // (12 Dec 2026, user: "this must work for all skins we now import") the skin's own two main tones, found from the
  // pictures: a saturation-weighted hue count over all four pieces (gold/bronze left out: that is the trim)
  public static double P1, P2;
  static bool Trim(double hue) { return hue >= 14 && hue <= 70; }
  public static string Peaks(string dir) {
    double[] hist = new double[360];
    for (int t = 1; t <= 4; t++) {
      byte[] src = File.ReadAllBytes(Path.Combine(dir, "frame" + t + ".tga"));
      int at = 18 + src[0], n = (src.Length - at) / 4;
      for (int i = 0; i < n; i += 3) {
        int p = at + i * 4; double b = src[p], g = src[p + 1], r = src[p + 2], a = src[p + 3] / 255.0;
        double mx = Math.Max(r, Math.Max(g, b)), mn = Math.Min(r, Math.Min(g, b)), d = mx - mn;
        if (d < 8 || a < 0.5) continue;
        double s = d / mx, hue = mx == r ? 60 * ((g - b) / d) : mx == g ? 60 * ((b - r) / d + 2) : 60 * ((r - g) / d + 4); if (hue < 0) hue += 360;
        if (Trim(hue)) continue;
        hist[(int)hue % 360] += s * s * s * (mx / 255.0);   // vivid paint counts, dull slate hardly
      }
    }
    double[] sm = new double[360];
    for (int hh = 0; hh < 360; hh++) for (int j = -12; j <= 12; j++) sm[hh] += hist[(hh + j + 360) % 360];
    int a1 = 0; for (int hh = 1; hh < 360; hh++) if (sm[hh] > sm[a1]) a1 = hh;
    int a2 = -1; for (int hh = 0; hh < 360; hh++) { double dd = Math.Abs(hh - a1); dd = Math.Min(dd, 360 - dd); if (dd >= 40 && dd <= 100 && (a2 < 0 || sm[hh] > sm[a2])) a2 = hh; }
    if (sm[a2] < sm[a1] * 0.12) a2 = a1;                    // one tone only
    P1 = a1; P2 = a2;
    return "tones " + a1 + " and " + a2;
  }
  public static void SetPeaks(double a, double b) { P1 = a; P2 = b; }
  static double Dist(double a, double b) { double d = Math.Abs(a - b); return Math.Min(d, 360 - d); }
  public static byte[][] Split(string dir, string name, int col, int row) {
    byte[] src = File.ReadAllBytes(Path.Combine(dir, name + ".tga"));
    if (src[2] != 2 || src[16] != 32) throw new Exception(name + ": only plain 32 bit TGA");
    int w = src[12] + 256 * src[13], h = src[14] + 256 * src[15], at = 18 + src[0], n = w * h;
    byte[][] o = new byte[4][];
    for (int k = 0; k < 4; k++) { o[k] = new byte[at + n * 4]; Array.Copy(src, o[k], at); }
    double[] wa = new double[n], wb = new double[n], wc = new double[n];
    for (int i = 0; i < n; i++) {
      int p = at + i * 4;
      double b = src[p], g = src[p + 1], r = src[p + 2];
      double mx = Math.Max(r, Math.Max(g, b)), mn = Math.Min(r, Math.Min(g, b)), d = mx - mn;
      double s = mx > 0 ? d / mx : 0, v = mx / 255, hue = 0;
      if (d > 0) { hue = mx == r ? 60 * ((g - b) / d) : mx == g ? 60 * ((b - r) / d + 2) : 60 * ((r - g) / d + 4); if (hue < 0) hue += 360; }
      // main: pixels near either of the skin's two tones; white letters and pale reflections stay
      double near = Math.Min(Dist(hue, P1), Dist(hue, P2));
      double main = (1 - Ramp(near, 35, 60)) * Ramp(s, 0.07, 0.22) * (1 - Ramp(v - s, 0.62, 0.8));
      // trim: bronze and gold
      double trim = Ramp(hue, 14, 24) * (1 - Ramp(hue, 62, 80)) * Ramp(s, 0.18, 0.36);
      // (12 Dec 2026, user: "the same colour merging and fading and glows and reflections ... just changed colour tone")
      // two tones that blend into each other keep a layer each (a = the main tone, b = the second), so a new colour gets
      // the same blend; how much a pixel takes = how coloured it was painted, so highlights stay pale.
      double da = Dist(hue, P1), db = Dist(hue, P2);
      double tone = P1 == P2 ? 1 : db / Math.Max(1, da + db);   // 1 = main tone, 0 = second tone
      double amount = main * Ramp(s, 0.05, 0.55);
      wa[i] = amount * tone; wb[i] = amount * (1 - tone);      wc[i] = trim * (1 - main);
    }
    for (int i = 0; i < n; i++) {
      int p = at + i * 4;
      double b = src[p], g = src[p + 1], r = src[p + 2], a = src[p + 3], mx = Math.Max(r, Math.Max(g, b));
      double luma = 0.3 * r + 0.59 * g + 0.11 * b, m = wa[i] + wb[i], c = wc[i];
      o[0][p] = B(b + (luma - b) * (m + c)); o[0][p + 1] = B(g + (luma - g) * (m + c)); o[0][p + 2] = B(r + (luma - r) * (m + c)); o[0][p + 3] = src[p + 3];
      o[1][p] = o[1][p + 1] = o[1][p + 2] = B(mx); o[1][p + 3] = B(a * wa[i]);
      o[2][p] = o[2][p + 1] = o[2][p + 2] = B(mx); o[2][p + 3] = B(a * c);
      o[3][p] = o[3][p + 1] = o[3][p + 2] = B(mx); o[3][p + 3] = B(a * wb[i]);
    }
    string[] suffix = { "-base", "-a", "-c", "-b" };
    for (int k = 0; k < 4; k++) File.WriteAllBytes(Path.Combine(dir, name + suffix[k] + ".tga"), o[k]);
    return o;
  }
  // the four pieces put together in a few colours, to look at
  public static void Check(string dir, string file) {
    double[][][] looks = { new[]{ new[]{.6,.4,1.0}, new[]{.85,.85,.95}, new[]{.35,.75,1.0} }, new[]{ new[]{.25,.9,.45}, new[]{1,.8,.4}, new[]{.6,1,.35} },
                           new[]{ new[]{1,.3,.3}, new[]{1,.75,.4}, new[]{1,.55,.3} } };
    int S = 512, W = 2 * S, H = 2 * S;
    var bmp = new Bitmap(W * looks.Length / 2, H / 2, PixelFormat.Format32bppArgb);
    for (int l = 0; l < looks.Length; l++) for (int t = 0; t < 4; t++) {
      string nm = "frame" + (t + 1);
      byte[] bs = File.ReadAllBytes(Path.Combine(dir, nm + "-base.tga")), la = File.ReadAllBytes(Path.Combine(dir, nm + "-a.tga")), lc = File.ReadAllBytes(Path.Combine(dir, nm + "-c.tga")), lb = File.ReadAllBytes(Path.Combine(dir, nm + "-b.tga"));
      bool top = (bs[17] & 32) != 0;
      for (int y = 0; y < S; y += 2) for (int x = 0; x < S; x += 2) {
        int q = 18 + ((top ? y : S - 1 - y) * S + x) * 4; double[] col = new double[3];
        for (int c = 0; c < 3; c++) {
          double al = bs[q + 3] / 255.0, val = 40 * (1 - al) + bs[q + c] * al;
          double vv = looks[l][0][2 - c], v2 = looks[l][2][2 - c];
          al = la[q + 3] / 255.0; val = val * (1 - al) + la[q + c] * vv * al;
          al = lb[q + 3] / 255.0; val = val * (1 - al) + lb[q + c] * v2 * al;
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
foreach ($skin in $Skins) {
  $dir = (Resolve-Path (Join-Path $PSScriptRoot "..\img\$skin")).Path
  $found = [OcLayers]::Peaks($dir)
  # a skin whose tones the count gets wrong (the Octo skin's dull slate outweighs its octopus): its tones by hand
  if ($Tones.ContainsKey($skin)) { [OcLayers]::SetPeaks($Tones[$skin][0], $Tones[$skin][1]); $found = "tones $($Tones[$skin] -join ' and ') (by hand)" }
  foreach ($i in 1..4) { [void][OcLayers]::Split($dir, "frame$i", ($i - 1) % 2, [math]::Floor(($i - 1) / 2)) }
  if ($Check) { [OcLayers]::Check($dir, ($Check -replace '\.png$', "-$skin.png")) }
  # tone2 = how far the second tone sits from the main one: put it in the skin's pfUI.xmas.SKINS entry
  $off = [OcLayers]::P2 - [OcLayers]::P1; if ($off -gt 180) { $off -= 360 } elseif ($off -lt -180) { $off += 360 }
  "$skin : $found -> tone2 = $off ; wrote frame1-4 -base/-a/-b/-c"
}
