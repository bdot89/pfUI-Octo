# pfUI Octo :: the ERROR skin's moving parts (12 Dec 2026). User: "the flames moving like real flames would ... the portal
# wisping and acting like a portal would add glows where needed". Draws the pictures xmas-skin.lua animates:
#   img\skin-error\flame.tga  64 x 128  one tongue of fire: white-yellow core, orange, red edge, soft see-through rim
#   img\skin-error\swirl.tga  128 x 128 a three-armed swirl, white (tinted in the game), for the portal turning
#   img\skin-error\mist.tga   64 x 64   a soft round puff (smoke over the flames, mist in the portal)
#   powershell -ExecutionPolicy Bypass -File tools\MakeErrorFx.ps1
$ErrorActionPreference = 'Stop'
$out = Join-Path (Split-Path $PSScriptRoot) 'img\skin-error'
Add-Type -TypeDefinition @"
using System; using System.IO;
public static class Fx {
  static double S(double a, double b, double x) { double t = (x - a) / (b - a); t = t < 0 ? 0 : t > 1 ? 1 : t; return t * t * (3 - 2 * t); }
  static void Tga(string f, int w, int h, Func<double, double, double[]> px) {
    var d = new byte[18 + w * h * 4];
    d[2] = 2; d[12] = (byte)w; d[13] = (byte)(w >> 8); d[14] = (byte)h; d[15] = (byte)(h >> 8); d[16] = 32; d[17] = 0x28;
    for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) {
      var c = px((x + .5) / w, (y + .5) / h); int i = 18 + (y * w + x) * 4;
      for (int k = 0; k < 3; k++) d[i + 2 - k] = (byte)Math.Max(0, Math.Min(255, c[k] * 255));
      d[i + 3] = (byte)Math.Max(0, Math.Min(255, c[3] * 255));
    }
    File.WriteAllBytes(f, d);
  }
  public static void Make(string dir) {
    // fire: v = 0 top (the tip), 1 bottom (the root)
    Tga(Path.Combine(dir, "flame.tga"), 64, 128, (u, v) => {
      double x = Math.Abs(u - .5) * 2;
      double w = .92 * Math.Pow(v, .62) * Math.Pow(1 - S(.82, 1, v), .5) + .001;
      double e = x / w;
      double body = (1 - S(.45, 1, e)) * S(0, .18, v);
      double heat = (1 - e) * (.35 + .65 * v);
      double r = 1, g = .28 + .7 * S(.15, .75, heat), b = .05 + .7 * S(.55, .95, heat);
      return new[] { r, g, b, body };
    });
    // the portal's swirl: three arms winding in
    Tga(Path.Combine(dir, "swirl.tga"), 128, 128, (u, v) => {
      double dx = u - .5, dy = v - .5, r = Math.Sqrt(dx * dx + dy * dy) * 2, th = Math.Atan2(dy, dx);
      double arms = .5 + .5 * Math.Cos(3 * th + 7 * r);
      double a = Math.Pow(arms, 2.2) * (1 - S(.7, 1, r)) * S(.02, .25, r);
      return new[] { 1.0, 1.0, 1.0, a };
    });
    // edge.tga, 256 x 32: a backdrop edge (8 squares of 32: left, right, top, bottom, four corners) drawing a glowing line
    // through each square's middle, so a frame 16 px larger all round glows along its own border
    {
      int w = 256, h = 32; var d = new byte[18 + w * h * 4];
      d[2] = 2; d[12] = (byte)w; d[13] = (byte)(w >> 8); d[14] = (byte)h; d[16] = 32; d[17] = 0x28;
      for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) {
        int seg = x / 32; double px = x % 32 + .5, py = y + .5, dist;
        double ix = px, iy = py;
        // corners: TL, TR, BL, BR (mirror into a top-left one; the line turns round the square's middle)
        if (seg >= 4) {
          if (seg == 5 || seg == 7) ix = 32 - px;
          if (seg == 6 || seg == 7) iy = 32 - py;
          if (ix < 16 && iy < 16) dist = Math.Sqrt((16 - ix) * (16 - ix) + (16 - iy) * (16 - iy));
          else if (ix >= 16 && iy < 16) dist = 16 - iy;
          else if (iy >= 16 && ix < 16) dist = 16 - ix;
          else dist = Math.Min(ix - 16, iy - 16);
        } else dist = Math.Abs(px - 16);
        double a = Math.Exp(-dist * dist / 2.0) * .9 + Math.Exp(-dist * dist / 40.0) * .45;
        if (a > 1) a = 1;
        int i = 18 + (y * w + x) * 4;
        d[i] = d[i + 1] = d[i + 2] = 255; d[i + 3] = (byte)(a * 255);
      }
      File.WriteAllBytes(Path.Combine(dir, "edge.tga"), d);
    }
    Tga(Path.Combine(dir, "mist.tga"), 64, 64, (u, v) => {
      double dx = u - .5, dy = v - .5, r = Math.Sqrt(dx * dx + dy * dy) * 2;
      double a = Math.Pow(1 - S(0, 1, r), 1.6);
      return new[] { 1.0, 1.0, 1.0, a };
    });
  }
}
"@
[Fx]::Make($out)
"wrote $out\flame.tga, swirl.tga, mist.tga"
