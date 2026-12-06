param([string]$Src, [string]$Out, [string]$Boxes, [int]$Cell = 128, [double]$Fill = 0.9)
# Cuts 8 raid marks from one picture (white or transparent background) into a 4x4 game-layout sheet (TGA 32-bit).
# $Boxes: "x0,y0,x1,y1;..." in source pixels, in mark order (star circle diamond triangle moon square cross skull).
Add-Type -AssemblyName System.Drawing
$code = @"
using System;
using System.Drawing;
using System.Drawing.Imaging;
using System.Drawing.Drawing2D;
using System.Runtime.InteropServices;
using System.Collections.Generic;
public static class MarkCut {
  static byte[] px; static int W, H;
  public static void Load(string path) {
    var b = new Bitmap(path); W = b.Width; H = b.Height;
    var d = b.LockBits(new Rectangle(0,0,W,H), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
    px = new byte[W*H*4]; Marshal.Copy(d.Scan0, px, 0, px.Length); b.UnlockBits(d); b.Dispose();
    // white background -> transparent: flood from the edges over near-white, low-colour pixels
    bool anyClear = false;
    for (int i = 3; i < px.Length; i += 4) if (px[i] < 200) { anyClear = true; break; }
    if (anyClear) return;
    var bg = new bool[W*H]; var q = new Queue<int>();
    Func<int,bool> White = i => { int B=px[i*4],G=px[i*4+1],R=px[i*4+2]; int mn=Math.Min(R,Math.Min(G,B)), mx=Math.Max(R,Math.Max(G,B)); return mn > 225 && mx - mn < 22; };
    for (int x = 0; x < W; x++) { q.Enqueue(x); q.Enqueue((H-1)*W+x); }
    for (int y = 0; y < H; y++) { q.Enqueue(y*W); q.Enqueue(y*W+W-1); }
    while (q.Count > 0) { int i = q.Dequeue(); if (bg[i] || !White(i)) continue; bg[i] = true; int x = i % W, y = i / W;
      if (x > 0) q.Enqueue(i-1); if (x < W-1) q.Enqueue(i+1); if (y > 0) q.Enqueue(i-W); if (y < H-1) q.Enqueue(i+W); }
    for (int i = 0; i < W*H; i++) {
      if (bg[i]) { px[i*4+3] = 0; continue; }
      int x = i % W, y = i / W; bool edge = false;
      for (int dy = -1; dy <= 1 && !edge; dy++) for (int dx = -1; dx <= 1; dx++) { int xx = x+dx, yy = y+dy;
        if (xx >= 0 && yy >= 0 && xx < W && yy < H && bg[yy*W+xx]) { edge = true; break; } }
      if (!edge) continue;
      // soft edge: how far from white, then take the white back out of the colour
      int B=px[i*4],G=px[i*4+1],R=px[i*4+2]; int mn = Math.Min(R,Math.Min(G,B));
      double a = Math.Max(0.15, Math.Min(1.0, (255.0 - mn) / 90.0));
      for (int c = 0; c < 3; c++) { double v = (px[i*4+c] - (1-a)*255) / a; px[i*4+c] = (byte)Math.Max(0, Math.Min(255, v)); }
      px[i*4+3] = (byte)(a*255);
    }
  }
  public static Bitmap Crop(int x0, int y0, int x1, int y1) {
    int bx0 = x1, by0 = y1, bx1 = x0, by1 = y0;
    for (int y = y0; y <= y1; y++) for (int x = x0; x <= x1; x++) if (px[(y*W+x)*4+3] > 30) {
      if (x < bx0) bx0 = x; if (x > bx1) bx1 = x; if (y < by0) by0 = y; if (y > by1) by1 = y; }
    int w = bx1-bx0+1, h = by1-by0+1; var b = new Bitmap(w, h, PixelFormat.Format32bppArgb);
    var d = b.LockBits(new Rectangle(0,0,w,h), ImageLockMode.WriteOnly, PixelFormat.Format32bppArgb);
    var row = new byte[w*4];
    for (int y = 0; y < h; y++) { Array.Copy(px, ((by0+y)*W+bx0)*4, row, 0, w*4); Marshal.Copy(row, 0, d.Scan0 + y*d.Stride, w*4); }
    b.UnlockBits(d); return b;
  }
  public static void Sheet(string outPath, int[] boxes, int cell, double fill) {
    int S = cell*4; var sheet = new Bitmap(S, S, PixelFormat.Format32bppArgb);
    using (var g = Graphics.FromImage(sheet)) {
      g.Clear(Color.Transparent); g.InterpolationMode = InterpolationMode.HighQualityBicubic;
      g.PixelOffsetMode = PixelOffsetMode.HighQuality; g.CompositingQuality = CompositingQuality.HighQuality;
      for (int m = 0; m < 8; m++) {
        var c = Crop(boxes[m*4], boxes[m*4+1], boxes[m*4+2], boxes[m*4+3]);
        double k = cell * fill / Math.Max(c.Width, c.Height);
        float w = (float)(c.Width*k), h = (float)(c.Height*k);
        float cx = (m % 4) * cell + (cell - w) / 2f, cy = (m / 4) * cell + (cell - h) / 2f;
        using (var ia = new ImageAttributes()) { ia.SetWrapMode(WrapMode.TileFlipXY);
          g.DrawImage(c, new Rectangle((int)Math.Round(cx), (int)Math.Round(cy), (int)Math.Round(w), (int)Math.Round(h)), 0, 0, c.Width, c.Height, GraphicsUnit.Pixel, ia); }
        c.Dispose();
      }
    }
    var d = sheet.LockBits(new Rectangle(0,0,S,S), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
    var all = new byte[S*S*4]; Marshal.Copy(d.Scan0, all, 0, all.Length); sheet.UnlockBits(d);
    using (var f = System.IO.File.Create(outPath)) {
      var hd = new byte[18]; hd[2] = 2; hd[12] = (byte)(S & 255); hd[13] = (byte)(S >> 8); hd[14] = (byte)(S & 255); hd[15] = (byte)(S >> 8); hd[16] = 32; hd[17] = 8;
      f.Write(hd, 0, 18);
      for (int y = S-1; y >= 0; y--) f.Write(all, y*S*4, S*4); // bottom-up, like the other sheets
    }
    sheet.Save(outPath + ".png", ImageFormat.Png);
  }
}
"@
Add-Type -TypeDefinition $code -ReferencedAssemblies System.Drawing
[MarkCut]::Load($Src)
$nums = @()
foreach ($b in $Boxes.Split(';')) { foreach ($v in $b.Split(',')) { $nums += [int]$v } }
[MarkCut]::Sheet($Out, [int[]]$nums, $Cell, $Fill)
"wrote $Out"
