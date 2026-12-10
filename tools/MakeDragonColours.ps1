param([string]$Only)
# pfUI Octo :: more colours for the painted elite dragons (6 Dec 2026, user: "add some the same but with green and
# purple also you can add more colours"). Each dragon's silver picture (img\dragons\<key>-rare.tga, near grey) is
# gradient-mapped: its brightness picks a colour between a shadow, a middle and a highlight tone, the alpha kept,
# so the painting's light and shade stay and only the metal changes colour.
# Writes img\dragons\<key>-<colour>.tga for every dragon in modules\art-dragons.lua and every colour below.
# The colour keys must match UO.DRAGONCOLOURS in modules\unitframes-octo.lua (tests\art.lua checks the files).
$ErrorActionPreference = "Stop"
$root = Split-Path $PSScriptRoot -Parent
# key = shadow, middle, highlight (r, g, b 0..1)
$COLOURS = [ordered]@{
  green  = @(@(.02, .10, .03), @(.16, .62, .24), @(.82, 1, .72))
  purple = @(@(.08, .02, .14), @(.52, .20, .82), @(.95, .82, 1))
  blue   = @(@(.01, .03, .14), @(.14, .32, .88), @(.76, .88, 1))
  fire   = @(@(.14, .02, 0), @(.95, .38, .05), @(1, .93, .55))
  shadow = @(@(.03, .02, .06), @(.32, .27, .44), @(.88, .82, 1))
  bronze = @(@(.11, .05, .02), @(.62, .36, .15), @(1, .84, .58))
  rose   = @(@(.14, .02, .07), @(.86, .30, .55), @(1, .84, .92))
  jade   = @(@(.01, .09, .08), @(.10, .58, .50), @(.74, 1, .92))
}
Add-Type -TypeDefinition @"
using System;
using System.IO;
public static class DragonTint {
  static double Mix(double a, double b, double t) { return a + (b - a) * t; }
  // in: an uncompressed 32-bit TGA (BGRA); out: the same, its colours gradient-mapped
  public static void Map(string src, string dst, double[] lo, double[] mid, double[] hi) {
    byte[] d = File.ReadAllBytes(src);
    if (d[2] != 2 || d[16] != 32) throw new Exception("not a 32-bit TGA: " + src);
    int start = 18 + d[0];
    // the picture's brightness range (ink only), so every dragon uses the whole gradient
    double mn = 1, mx = 0;
    for (int i = start; i + 3 < d.Length; i += 4) {
      if (d[i + 3] < 24) continue;
      double l = (0.299 * d[i + 2] + 0.587 * d[i + 1] + 0.114 * d[i]) / 255.0;
      if (l < mn) mn = l; if (l > mx) mx = l;
    }
    double span = Math.Max(0.05, mx - mn);
    for (int i = start; i + 3 < d.Length; i += 4) {
      if (d[i + 3] == 0) continue;
      double l = (0.299 * d[i + 2] + 0.587 * d[i + 1] + 0.114 * d[i]) / 255.0;
      double t = Math.Max(0, Math.Min(1, (l - mn) / span));
      double r, g, b;
      if (t < 0.5) { double k = t / 0.5; r = Mix(lo[0], mid[0], k); g = Mix(lo[1], mid[1], k); b = Mix(lo[2], mid[2], k); }
      else { double k = (t - 0.5) / 0.5; r = Mix(mid[0], hi[0], k); g = Mix(mid[1], hi[1], k); b = Mix(mid[2], hi[2], k); }
      d[i + 2] = (byte)Math.Round(255 * r); d[i + 1] = (byte)Math.Round(255 * g); d[i] = (byte)Math.Round(255 * b);
    }
    File.WriteAllBytes(dst, d);
  }
}
"@
$keys = @()
foreach ($line in Get-Content (Join-Path $root "modules\art-dragons.lua")) {
  if ($line -match '^\s*\{ "([a-z0-9]+)"') { $keys += $Matches[1] }
}
$n = 0
foreach ($k in $keys) {
  $src = Join-Path $root "img\dragons\$k-rare.tga"
  foreach ($c in $COLOURS.Keys) {
    if ($Only -and $c -ne $Only) { continue }
    $v = $COLOURS[$c]
    [DragonTint]::Map($src, (Join-Path $root "img\dragons\$k-$c.tga"), [double[]]$v[0], [double[]]$v[1], [double[]]$v[2])
    $n++
  }
}
"wrote $n dragon pictures ($($keys.Count) dragons x $($COLOURS.Count) colours)"
