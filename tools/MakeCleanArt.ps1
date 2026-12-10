param([string]$OutDir = (Join-Path $PSScriptRoot "..\img\bars"))
# Draws the three pictures of the clean unit frame looks (modules/unitframes-clean.lua). Our own drawings, white + alpha,
# tinted in game. Uncompressed 32-bit TGA, bottom-left origin.
#   clean-round   64 x 64  a filled square with round corners (radius 24), cut in nine by the module
#   clean-shadow  64 x 64  a soft shadow, full inside, fading out over the outer 24 px
#   clean-corner  32 x 32  what is left of a square outside a quarter circle: laid over a bar's top left corner
#   powershell -ExecutionPolicy Bypass -File tools\MakeCleanArt.ps1
$src = @"
using System; using System.IO;
public static class CleanArt {
  static double Box(double x, double y, double h, double r) {
    double qx = Math.Max(Math.Abs(x) - (h - r), 0), qy = Math.Max(Math.Abs(y) - (h - r), 0);
    return Math.Sqrt(qx * qx + qy * qy) - r;
  }
  public static void Save(string path, int n, int kind) {
    byte[] b = new byte[18 + n * n * 4];
    b[2] = 2; b[12] = (byte)n; b[14] = (byte)n; b[16] = 32; b[17] = 8;
    for (int y = 0; y < n; y++) for (int x = 0; x < n; x++) {
      double s = 0; const int K = 8;
      for (int j = 0; j < K; j++) for (int i = 0; i < K; i++) {
        double px = x + (i + .5) / K, py = y + (j + .5) / K, v = 0;
        if (kind == 0) v = Box(px - 32, py - 32, 32, 24) <= 0 ? 1 : 0;
        else if (kind == 1) { double d = Math.Max(0, Box(px - 32, py - 32, 8, 2)); double t = Math.Max(0, 1 - d / 24); v = t * t * (3 - 2 * t); }
        else { double dx = n - px, dy = py; v = dx * dx + dy * dy > (double)n * n ? 1 : 0; }
        s += v;
      }
      int o = 18 + (y * n + x) * 4;
      b[o] = b[o + 1] = b[o + 2] = 255; b[o + 3] = (byte)Math.Round(255 * s / (K * K));
    }
    File.WriteAllBytes(path, b);
  }
}
"@
Add-Type -TypeDefinition $src
$OutDir = (Resolve-Path $OutDir).Path
[CleanArt]::Save("$OutDir\clean-round.tga", 64, 0)
[CleanArt]::Save("$OutDir\clean-shadow.tga", 64, 1)
[CleanArt]::Save("$OutDir\clean-corner.tga", 32, 2)
"clean art written to $OutDir"
