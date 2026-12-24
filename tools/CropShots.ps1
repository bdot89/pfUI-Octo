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
  public static void Plain(string shot, string outFile, Rectangle r, long quality, params Rectangle[] cover) {
    using (var s = new Bitmap(shot)) using (var b = s.Clone(r, PixelFormat.Format24bppRgb)) {
      foreach (var q in cover) using (var g = Graphics.FromImage(b)) using (var c = new SolidBrush(Color.FromArgb(62, 66, 76))) g.FillRectangle(c, q.X - r.X, q.Y - r.Y, q.Width, q.Height);
      Save(b, outFile, quality);
    }
  }
  // takes one piece of the window from another screenshot (a tooltip that hangs over its edge)
  public static void Patch(string shot, string from, string outFile, Rectangle q) {
    using (var a = new Bitmap(shot)) using (var f = new Bitmap(from)) using (var b = a.Clone(new Rectangle(0, 0, a.Width, a.Height), PixelFormat.Format24bppRgb)) {
      using (var g = Graphics.FromImage(b)) { g.DrawImage(f, q, q, GraphicsUnit.Pixel); g.DrawImage(a, new Rectangle(q.X - 4, q.Y, 4, q.Height), new Rectangle(q.X - 9, q.Y, 4, q.Height), GraphicsUnit.Pixel); } // (and the last bit of the page: from just beside it)
      b.Save(outFile, ImageFormat.Png);
    }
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
  home = "203838"; about = "203842"; raidsettings = "203852"; performance = "203857"; qol = "203903"; autoloot = "204001"
}
foreach ($k in $pages.Keys) {
  if ($Only -and $k -notmatch $Only) { continue }
  $shot = "$Shots\WoWScrnShot_${Day}_$($pages[$k])_0.png"
  if ($k -eq "performance") { # a tooltip hung over the window's edge: that spot from the Settings shot before it
    $tmp = Join-Path $env:TEMP "upsicut.png"
    [UpsiCut]::Patch($shot, "$Shots\WoWScrnShot_${Day}_$($pages.raidsettings)_0.png", $tmp, [Drawing.Rectangle]::new(1839, 672, 59, 115))
    $shot = $tmp
  }
  [UpsiCut]::Window($shot, "$Out\u-$k.jpg", $win, $crest, 1169, 224, 226, $none, 88)
}
if (-not $Only) {
  [UpsiCut]::Plain("$Shots\WoWScrnShot_${Day}_202125_0.png", "$Out\u-octoloot.jpg", [Drawing.Rectangle]::new(449, 152, 1598, 976), 88)
  [UpsiCut]::Plain("$Shots\WoWScrnShot_${Day}_202415_0.png", "$Out\u-boards.jpg", [Drawing.Rectangle]::new(630, 314, 1300, 884), 88)
  # (mail: other players' names covered)
  [UpsiCut]::Plain("$Shots\WoWScrnShot_${Day}_204025_0.png", "$Out\u-mail.jpg", [Drawing.Rectangle]::new(304, 344, 1126, 800), 90, [Drawing.Rectangle[]]@([Drawing.Rectangle]::new(386, 459, 44, 20), [Drawing.Rectangle]::new(386, 519, 34, 18)))
  [UpsiCut]::Plain("$Shots\WoWScrnShot_${Day}_204039_0.png", "$Out\u-layoutmode.jpg", [Drawing.Rectangle]::new(0, 0, 2560, 1380), 85)
  [UpsiCut]::Plain("$Shots\WoWScrnShot_${Day}_204057_0.png", "$Out\u-arcade.jpg", [Drawing.Rectangle]::new(879, 392, 802, 639), 92)
}
"$(@(Get-ChildItem "$Out\u-*.jpg").Count) pictures"
