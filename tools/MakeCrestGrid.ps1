param([string]$Src, [int]$Cols = 5, [int]$Rows = 4, [string]$Keys)
# pfUI Octo :: cuts a painted crest sheet (transparent background, crests in an even grid, row by row) into
# img\crests\painted\<key>.tga, 128 px, each cut to what it draws and fitted, centred (6 Dec 2026).
# Painted crests have one colour of their own: every unit kind shows the same picture (modules\art.lua A.PAINTED).
$ErrorActionPreference = "Stop"
$Names = @($Keys -split "[ ,]+" | Where-Object { $_ })  # names, space separated
$root = Split-Path $PSScriptRoot -Parent
if ($Names.Count -ne $Cols * $Rows) { throw "$($Names.Count) keys for $($Cols * $Rows) cells" }
Add-Type -AssemblyName System.Drawing
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @"
using System;
using System.IO;
using System.Drawing;
using System.Drawing.Imaging;
using System.Drawing.Drawing2D;
using System.Runtime.InteropServices;
public static class CrestGrid {
  public static void Cut(string src, int cols, int rows, int index, string outPath) {
    using (var b = new Bitmap(src)) {
      int cw = b.Width / cols, ch = b.Height / rows;
      int x0c = (index % cols) * cw, y0c = (index / cols) * ch;
      var d = b.LockBits(new Rectangle(0,0,b.Width,b.Height), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
      var px = new byte[b.Width*b.Height*4]; Marshal.Copy(d.Scan0, px, 0, px.Length); b.UnlockBits(d);
      int x0 = x0c + cw, y0 = y0c + ch, x1 = -1, y1 = -1;
      for (int y = y0c; y < y0c + ch; y++) for (int x = x0c; x < x0c + cw; x++)
        if (px[(y*b.Width+x)*4+3] > 24) { if (x<x0) x0=x; if (y<y0) y0=y; if (x>x1) x1=x; if (y>y1) y1=y; }
      if (x1 < 0) throw new Exception("empty cell " + index);
      var r = new Rectangle(x0, y0, x1-x0+1, y1-y0+1);
      using (var o = new Bitmap(128, 128, PixelFormat.Format32bppPArgb))
      using (var g = Graphics.FromImage(o)) {
        g.Clear(Color.Transparent);
        g.InterpolationMode = InterpolationMode.HighQualityBicubic;
        g.PixelOffsetMode = PixelOffsetMode.HighQuality;
        g.CompositingQuality = CompositingQuality.HighQuality;
        double s = 128 * 0.94 / Math.Max(r.Width, r.Height);
        float w = (float)(r.Width * s), h = (float)(r.Height * s);
        using (var ia = new ImageAttributes()) {
          ia.SetWrapMode(WrapMode.TileFlipXY);
          g.DrawImage(b, new Rectangle((int)Math.Round((128 - w) / 2), (int)Math.Round((128 - h) / 2), (int)Math.Round(w), (int)Math.Round(h)),
            r.X, r.Y, r.Width, r.Height, GraphicsUnit.Pixel, ia);
        }
        var od = o.LockBits(new Rectangle(0,0,128,128), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
        var op = new byte[128*128*4]; Marshal.Copy(od.Scan0, op, 0, op.Length); o.UnlockBits(od);
        Directory.CreateDirectory(Path.GetDirectoryName(outPath));
        using (var f = new FileStream(outPath, FileMode.Create)) {
          var hd = new byte[18]; hd[2] = 2; hd[12] = 128; hd[14] = 128; hd[16] = 32; hd[17] = 8;
          f.Write(hd, 0, 18);
          for (int y = 127; y >= 0; y--) f.Write(op, y * 512, 512);
        }
      }
    }
  }
}
"@
for ($i = 0; $i -lt $Names.Count; $i++) {
  [CrestGrid]::Cut($Src, $Cols, $Rows, $i, (Join-Path $root "img\crests\painted\$($Names[$i]).tga"))
}
"cut $($Names.Count) crests from $Src"
