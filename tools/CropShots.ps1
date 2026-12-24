param([string]$Shots = "C:\Games\OctoWoW\Screenshots", [string]$Out = (Join-Path $PSScriptRoot "..\docs"), [string]$Day = "122426", [string]$Only = "")
# Cuts the web page's pictures out of the game's own screenshots (24 Dec 2026). The options window stands in the same place on
# every one (2560 x 1600, Window Scale 65%), so one cut fits all. What shows above the window beside the crest is taken out
# with the crest's own see-through shape (img\skin-upsi\emblem.tga). A new round: change $Day and the times below.
#   powershell -NoProfile -ExecutionPolicy Bypass -File tools\CropShots.ps1
Add-Type -AssemblyName System.Drawing
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @'
using System;using System.Drawing;using System.Drawing.Drawing2D;using System.Drawing.Imaging;using System.IO;using System.Runtime.InteropServices;
public static class UpsiCut {
  public static Bitmap Tga(string p) {
    byte[] d = File.ReadAllBytes(p); int w = d[12] | d[13] << 8, h = d[14] | d[15] << 8; bool top = (d[17] & 32) != 0; int o = 18 + d[0];
    var b = new Bitmap(w, h, PixelFormat.Format32bppArgb);
    var l = b.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.WriteOnly, PixelFormat.Format32bppArgb);
    for (int y = 0; y < h; y++) Marshal.Copy(d, o + (top ? y : h - 1 - y) * w * 4, new IntPtr(l.Scan0.ToInt64() + y * l.Stride), w * 4);
    b.UnlockBits(l); return b;
  }
  // the window x, y, w, h (y = its top edge); the crest's middle and size; more = a menu hanging out of the window
  public static void Window(string shot, string outFile, Rectangle win, Bitmap crest, int cx, int cy, int size, Rectangle more, long quality) {
    using (var s = new Bitmap(shot)) {
      int top = cy - size / 2 - 3, bottom = Math.Max(win.Bottom, more.Bottom + (more.Height > 0 ? 6 : 0));
      using (var b = new Bitmap(win.Width, bottom - top, PixelFormat.Format32bppArgb)) {
        using (var g = Graphics.FromImage(b)) {
          g.Clear(Color.FromArgb(8, 13, 19));
          using (var q = new Bitmap(size, size, PixelFormat.Format32bppArgb)) {
            using (var h = Graphics.FromImage(q)) { h.InterpolationMode = InterpolationMode.HighQualityBicubic; h.PixelOffsetMode = PixelOffsetMode.HighQuality; h.DrawImage(crest, 0, 0, size, size); }
            for (int y = 0; y < win.Y - (cy - size / 2); y++) for (int x = 0; x < size; x++) {
              Color e = q.GetPixel(x, y), p = s.GetPixel(cx - size / 2 + x, cy - size / 2 + y);
              if (e.A > 240) q.SetPixel(x, y, Color.FromArgb(255, p.R, p.G, p.B)); // (the soft edge keeps the art's own colour: no desert in it)
            }
            g.DrawImageUnscaled(q, cx - size / 2 - win.X, cy - size / 2 - top);
          }
          g.DrawImage(s, new Rectangle(0, win.Y - top, win.Width, win.Height), win, GraphicsUnit.Pixel);
          if (more.Height > 0) g.DrawImage(s, new Rectangle(more.X - win.X, more.Y - top, more.Width, more.Height), more, GraphicsUnit.Pixel);
        }
        Save(b, outFile, quality);
      }
    }
  }
  public static void Plain(string shot, string outFile, Rectangle r, long quality) {
    using (var s = new Bitmap(shot)) using (var b = s.Clone(r, PixelFormat.Format24bppRgb)) Save(b, outFile, quality);
  }
  static void Save(Bitmap b, string f, long quality) {
    var p = new EncoderParameters(1); p.Param[0] = new EncoderParameter(System.Drawing.Imaging.Encoder.Quality, quality);
    foreach (var c in ImageCodecInfo.GetImageEncoders()) if (c.MimeType == "image/jpeg") b.Save(f, c, p);
  }
}
'@
$crest = [UpsiCut]::Tga((Join-Path $PSScriptRoot "..\img\skin-upsi\emblem.tga"))
$win = [Drawing.Rectangle]::new(438, 218, 1460, 931)
$none = [Drawing.Rectangle]::Empty
$pages = [ordered]@{
  layouts = "202136"; blizzard = "202143"; unitframes = "202157"; rightclick = "202207"; nameplates = "202215"; cdm = "202220"
  actionbars = "202233"; swing = "202250"; minimap = "202259"; chat = "202302"; tooltip = "202305"; octorinse = "202309"
  octodots = "202312"; octototems = "202327"; meters = "202330"; bigwigs = "202333"; combattext = "202336"; consumes = "202340"
  auctions = "202344"; itemrack = "202347"; octolazy = "202350"; bags = "202353"; upsiquest = "202356"; scrm = "202359"; demo = "202401"
}
foreach ($k in $pages.Keys) {
  if ($Only -and $k -notmatch $Only) { continue }
  [UpsiCut]::Window("$Shots\WoWScrnShot_${Day}_$($pages[$k])_0.png", "$Out\u-$k.jpg", $win, $crest, 1169, 224, 226, $none, 88)
}
if (-not $Only) {
  [UpsiCut]::Plain("$Shots\WoWScrnShot_${Day}_202125_0.png", "$Out\u-octoloot.jpg", [Drawing.Rectangle]::new(449, 152, 1598, 976), 88)
  [UpsiCut]::Plain("$Shots\WoWScrnShot_${Day}_202415_0.png", "$Out\u-boards.jpg", [Drawing.Rectangle]::new(630, 314, 1300, 884), 88)
  # (older ones without the old name: cut down to what they show)
  [UpsiCut]::Plain("$Out\s-mail.jpg", "$Out\u-mail.jpg", [Drawing.Rectangle]::new(47, 55, 1125, 696), 90)
  [UpsiCut]::Plain("$Out\n-layoutmode.jpg", "$Out\u-layoutmode.jpg", [Drawing.Rectangle]::new(0, 0, 1600, 838), 90)
}
"$(@(Get-ChildItem "$Out\u-*.jpg").Count) pictures"
