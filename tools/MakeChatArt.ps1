param([string]$Root = (Join-Path $PSScriptRoot ".."))
# Draws the NEW chat's art (modules/chat-bar.lua, 28 Nov 2026; user: "use ANY ART YOU CAN FIND OR MAKE SIMILAR ...
# make this the best and high quality not cheap looking"). Our own drawings, white shapes in the alpha channel so the
# game tints them (SetVertexColor), every edge a signed distance field with 4 x 4 samples per pixel:
#   img\chat\chat        a speech bubble         (32 x 32)   the chat button
#   img\chat\whisper     an envelope             (32 x 32)   Whispers
#   img\chat\history     a clock                 (32 x 32)   History
#   img\chat\hash        #                       (32 x 32)   the channel menu
#   img\chat\raid        crossed swords          (32 x 32)   the raid chat window
#   img\chat\left        a chevron <             (32 x 32)   fold (mirrored for >)
#   img\chat\down        a chevron v             (32 x 32)   fold on the dock (mirrored for ^)
#   img\chat\circle      a filled circle         (64 x 64)   round pills (its halves are the caps), chips, dock buttons
#   img\chat\diamond     a filled diamond        (32 x 32)   Royal's gems at the bar's ends
#   img\chat\glow        a soft round glow       (64 x 64)   under the open button
#   img\chat\frost       fine grain              (128 x 64)  Glass's frosted veil
# Uncompressed 32-bit TGA, bottom-left origin. Same output every run.
#   powershell -ExecutionPolicy Bypass -File tools\MakeChatArt.ps1

$src = @'
using System;
using System.IO;
public static class ChatArt {
  // ---------------------------------------------------------------- distance fields (64 x 64 drawing space, < 0 inside)
  static double Len(double x, double y) { return Math.Sqrt(x * x + y * y); }
  static double Seg(double x, double y, double ax, double ay, double bx, double by) {
    double vx = bx - ax, vy = by - ay, wx = x - ax, wy = y - ay;
    double t = (vx * wx + vy * wy) / (vx * vx + vy * vy + 1e-9);
    t = Math.Max(0, Math.Min(1, t));
    return Len(wx - vx * t, wy - vy * t);
  }
  static double Circ(double x, double y, double cx, double cy, double r) { return Len(x - cx, y - cy) - r; }
  static double RRect(double x, double y, double x0, double y0, double x1, double y1, double r) {
    double cx = (x0 + x1) / 2, cy = (y0 + y1) / 2, hw = (x1 - x0) / 2, hh = (y1 - y0) / 2;
    double qx = Math.Abs(x - cx) - hw + r, qy = Math.Abs(y - cy) - hh + r;
    return Len(Math.Max(qx, 0), Math.Max(qy, 0)) + Math.Min(Math.Max(qx, qy), 0) - r;
  }
  // a stroke of width w along a field's edge / a line
  static double Ring(double d, double w) { return Math.Abs(d) - w / 2; }
  static double Line(double x, double y, double ax, double ay, double bx, double by, double w) { return Seg(x, y, ax, ay, bx, by) - w / 2; }

  const double W = 6.4;   // stroke width (64 space) = 3.2 px at 32 x 32

  static double Shape(string name, double x, double y) {
    switch (name) {
      case "chat": {
        double body = Ring(RRect(x, y, 7, 10, 57, 44, 12), W);
        double tail = Math.Min(Line(x, y, 20, 44, 13, 55, W), Line(x, y, 13, 55, 31, 44, W));
        return Math.Min(body, tail);
      }
      case "whisper": {
        double box = Ring(RRect(x, y, 7, 15, 57, 49, 5), W);
        double v = Math.Min(Line(x, y, 10, 19, 32, 35, W), Line(x, y, 32, 35, 54, 19, W));
        return Math.Min(box, v);
      }
      case "history": {
        double face = Ring(Circ(x, y, 32, 32, 23.5), W);
        double hands = Math.Min(Line(x, y, 32, 32, 32, 17, W), Line(x, y, 32, 32, 42, 39, W));
        return Math.Min(face, hands);
      }
      case "hash": {
        double a = Math.Min(Line(x, y, 27, 9, 22, 55, W), Line(x, y, 43, 9, 38, 55, W));
        double b = Math.Min(Line(x, y, 11, 24, 55, 24, W), Line(x, y, 9, 40, 53, 40, W));
        return Math.Min(a, b);
      }
      case "raid": {
        // crossed swords: two blades, a guard across each near its grip
        double a = Math.Min(Line(x, y, 14, 50, 50, 12, W), Line(x, y, 9, 39, 25, 55, W));
        double b = Math.Min(Line(x, y, 14, 12, 50, 50, W), Line(x, y, 39, 55, 55, 39, W));
        return Math.Min(a, b);
      }
      case "left": return Math.Min(Line(x, y, 39, 12, 21, 32, W * 1.25), Line(x, y, 21, 32, 39, 52, W * 1.25));
      case "down": return Math.Min(Line(x, y, 12, 23, 32, 42, W * 1.25), Line(x, y, 32, 42, 52, 23, W * 1.25));
      case "circle": return Circ(x, y, 32, 32, 31.5);
      case "diamond": return (Math.Abs(x - 32) + Math.Abs(y - 32) - 28) / 1.41421356;
    }
    return 1;
  }

  // ---------------------------------------------------------------- files
  static byte[] Tga(int w, int h) {
    byte[] data = new byte[18 + w * h * 4];
    data[2] = 2;
    data[12] = (byte)(w & 255); data[13] = (byte)(w >> 8);
    data[14] = (byte)(h & 255); data[15] = (byte)(h >> 8);
    data[16] = 32; data[17] = 8;
    return data;
  }
  static void Put(byte[] data, int w, int h, int px, int row, double a) {
    int o = 18 + ((h - 1 - row) * w + px) * 4;
    byte v = (byte)Math.Round(Math.Max(0, Math.Min(1, a)) * 255);
    data[o] = 255; data[o + 1] = 255; data[o + 2] = 255; data[o + 3] = v;
  }
  // a shape, 4 x 4 samples a pixel, drawn into size x size from the 64 x 64 space
  public static void Glyph(string path, string name, int size) {
    byte[] data = Tga(size, size);
    double s = 64.0 / size;
    for (int row = 0; row < size; row++)
      for (int px = 0; px < size; px++) {
        int hit = 0;
        for (int sy = 0; sy < 4; sy++)
          for (int sx = 0; sx < 4; sx++) {
            double x = (px + (sx + .5) / 4) * s, y = (row + (sy + .5) / 4) * s;
            if (Shape(name, x, y) <= 0) hit++;
          }
        Put(data, size, size, px, row, hit / 16.0);
      }
    File.WriteAllBytes(path, data);
  }
  public static void Glow(string path) {
    byte[] data = Tga(64, 64);
    for (int row = 0; row < 64; row++)
      for (int px = 0; px < 64; px++) {
        double d = Len(px + .5 - 32, row + .5 - 32) / 31.5;
        double a = Math.Max(0, 1 - d);
        Put(data, 64, 64, px, row, a * a * (3 - 2 * a));
      }
    File.WriteAllBytes(path, data);
  }
  // fine grain, softened by its neighbours (a fixed seed: the same every run)
  public static void Frost(string path) {
    int w = 128, h = 64;
    Random rnd = new Random(1712);
    double[] n = new double[w * h];
    for (int i = 0; i < n.Length; i++) n[i] = rnd.NextDouble();
    byte[] data = Tga(w, h);
    for (int row = 0; row < h; row++)
      for (int px = 0; px < w; px++) {
        double sum = 0;
        for (int dy = -1; dy <= 1; dy++)
          for (int dx = -1; dx <= 1; dx++) {
            int xx = (px + dx + w) % w, yy = (row + dy + h) % h;
            sum += n[yy * w + xx] * ((dx == 0 && dy == 0) ? 4 : 1);
          }
        Put(data, w, h, px, row, sum / 12.0);
      }
    File.WriteAllBytes(path, data);
  }
}
'@
Add-Type -TypeDefinition $src
$dir = Join-Path $Root "img\chat"
New-Item -ItemType Directory -Force $dir | Out-Null
foreach ($g in "chat", "whisper", "history", "hash", "left", "down", "diamond", "raid") { [ChatArt]::Glyph((Join-Path $dir "$g.tga"), $g, 32) }
[ChatArt]::Glyph((Join-Path $dir "circle.tga"), "circle", 64)
[ChatArt]::Glow((Join-Path $dir "glow.tga"))
[ChatArt]::Frost((Join-Path $dir "frost.tga"))
Get-ChildItem $dir -Filter *.tga | ForEach-Object { "{0,-14} {1,7} bytes" -f $_.Name, $_.Length }
