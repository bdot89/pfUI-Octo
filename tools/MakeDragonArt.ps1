param([string]$Src, [string]$Corners)
# pfUI Octo :: the painted elite dragons (6 Dec 2026, user's sheet: 4 dragons x gold / silver / ice / red).
# The sheet: dragons in rows, colours in columns, transparent background, each dragon wrapping a frame's RIGHT side
# (head over the top, spine down the right, tail under the bottom). Each is cut to what it draws, drawn into a
# 256x256 TGA (top-left), and measured on its gold picture so it can sit flush on a frame:
#   r, b   texcoords of the drawn part (right, bottom)
#   s      the spine's inner edge (x, 0..1 of the picture) at mid height: goes on the frame's right edge
#   ot, ob the gap between head and tail (y, 0..1) at that edge: the frame's top and bottom go there
# Writes img\dragons\<key>-<elite|rare|rareelite|boss>.tga and modules\art-dragons.lua.
$ErrorActionPreference = "Stop"
$root = Split-Path $PSScriptRoot -Parent
# x ranges of the columns, y ranges of the rows (measured on the sheet: empty runs between them)
$COLS = @(@(68, 288), @(364, 584), @(664, 884), @(964, 1184))
$ROWS = @(@(16, 232), @(232, 440), @(456, 668), @(668, 892))
$TIERS = @("elite", "rare", "rareelite", "boss")
$DRAGONS = @(
  @("wyrmcoil", "Wyrm Coil", "a scaled dragon curling round the frame"),
  @("krakenarm", "Kraken Arm", "an armoured tentacle coiling down the side"),
  @("griffondrake", "Griffon Drake", "an eagle-headed drake folding its wing"),
  @("bonewyrm", "Bone Wyrm", "a horned dragon skeleton, spine and tail"))
Add-Type -AssemblyName System.Drawing
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @"
using System;
using System.IO;
using System.Drawing;
using System.Drawing.Imaging;
using System.Drawing.Drawing2D;
using System.Runtime.InteropServices;
public static class DragonArt {
  static byte[] px; static int W, H;
  public static void Load(string path) {
    using (var b = new Bitmap(path)) {
      W = b.Width; H = b.Height;
      var d = b.LockBits(new Rectangle(0,0,W,H), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
      px = new byte[W*H*4]; Marshal.Copy(d.Scan0, px, 0, px.Length); b.UnlockBits(d);
    }
  }
  static int A(int x, int y) { return px[(y*W+x)*4+3]; }
  // cut box -> 256 canvas; returns { r, b, s, ot, ob }
  public static double[] Cut(string src, int x0, int y0, int x1, int y1, string outPath, bool corner) {
    int bx0 = x1, by0 = y1, bx1 = x0, by1 = y0;
    for (int y = y0; y < y1 && y < H; y++) for (int x = x0; x < x1 && x < W; x++)
      if (A(x,y) > 24) { if (x<bx0) bx0=x; if (x>bx1) bx1=x; if (y<by0) by0=y; if (y>by1) by1=y; }
    int w = bx1-bx0+1, h = by1-by0+1;
    double k = 256.0 / Math.Max(w, h);
    int dw = (int)Math.Round(w*k), dh = (int)Math.Round(h*k);
    using (var src2 = new Bitmap(src))
    using (var o = new Bitmap(256, 256, PixelFormat.Format32bppPArgb))
    using (var g = Graphics.FromImage(o)) {
      g.Clear(Color.Transparent);
      g.InterpolationMode = InterpolationMode.HighQualityBicubic;
      g.PixelOffsetMode = PixelOffsetMode.HighQuality;
      g.CompositingQuality = CompositingQuality.HighQuality;
      using (var ia = new ImageAttributes()) {
        ia.SetWrapMode(WrapMode.TileFlipXY);
        g.DrawImage(src2, new Rectangle(0, 0, dw, dh), bx0, by0, w, h, GraphicsUnit.Pixel, ia);
      }
      var od = o.LockBits(new Rectangle(0,0,256,256), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
      var op = new byte[256*256*4]; Marshal.Copy(od.Scan0, op, 0, op.Length); o.UnlockBits(od);
      Directory.CreateDirectory(Path.GetDirectoryName(outPath));
      using (var f = new FileStream(outPath, FileMode.Create)) {
        var hd = new byte[18]; hd[2] = 2; hd[13] = 1; hd[15] = 1; hd[16] = 32; hd[17] = 8;  // 256 x 256
        f.Write(hd, 0, 18);
        for (int y = 255; y >= 0; y--) f.Write(op, y * 1024, 1024);
      }
    }
    // the spine's inner edge: across the middle band, from the LEFT edge the first ink (the opening of the C is
    // clear from the left at mid height); the median of the band's rows
    int ys = by0 + h * 40 / 100, ye = by0 + h * 60 / 100;
    if (corner) { ys = by0 + h * 70 / 100; ye = by0 + h * 85 / 100; }   // a corner: its thin lower arm
    var xs = new System.Collections.Generic.List<int>();
    for (int y = ys; y <= ye; y++) {
      int x = bx0;
      while (x < bx1 && A(x,y) <= 24) x++;
      xs.Add(x);
    }
    xs.Sort();
    int sx = xs[xs.Count / 2];
    // the gap: half way into the opening, up and down from mid height to the first ink
    int cx = bx0 + (sx - bx0) / 2;
    int my = by0 + h / 2, ty = my, byy = my;
    while (ty > by0 && A(cx,ty) <= 24) ty--;
    while (byy < by1 && A(cx,byy) <= 24) byy++;
    if (corner) {
      // the top arm's lower edge, a quarter in from the left: the frame's top goes there, its bottom at the art's bottom
      int ax = bx0 + w / 4, ay = by0 + h / 2;
      while (ay > by0 && A(ax,ay) <= 24) ay--;
      ty = ay; byy = by1;
    }
    return new double[] { (double)dw / 256, (double)dh / 256, (double)(sx - bx0) / w, (double)(ty - by0) / h, (double)(byy - by0) / h };
  }
}
"@
# (6 Dec 2026) the second sheet: corner pieces (top-right corner, an arm along the top and one down the side)
$CORNERCOLS = @(@(80, 290), @(368, 578), @(656, 866), @(945, 1158))
$CORNERROWS = @(@(24, 240), @(250, 470), @(472, 682), @(684, 900))
$CORNERLIST = @(
  @("filigree", "Gilded Filigree", "a jewelled filigree corner"),
  @("skullking", "Skull King", "a horned, crowned skull on a scrolled bracket"),
  @("lionguard", "Lion Guard", "a roaring lion's head on an ornate bracket"),
  @("spinetail", "Spine Tail", "a spiked, jewelled tail hooking down the side"))
$lua = New-Object System.Collections.Generic.List[string]
$lua.Add("-- pfUI Octo :: the painted elite dragons. GENERATED by tools\MakeDragonArt.ps1 - do not edit by hand.")
$lua.Add("-- { key, label, look, r, b, s, ot, ob, group }: img\dragons\<key>-<tier>, drawn on a frame's right side.")
$lua.Add("-- r, b = texcoords of the picture; s = the spine's inner edge (x); ot, ob = where the frame's top and bottom go (y), all 0..1.")
$lua.Add("pfUI.artDragons = {")
function Sheet([string]$path, $cols, $rows, $list, [bool]$corner, [string]$group) {
  [DragonArt]::Load($path)
  $src = $path
  for ($r = 0; $r -lt 4; $r++) {
    $m = $null
    for ($c = 0; $c -lt 4; $c++) {
      $out = Join-Path $root ("img\dragons\{0}-{1}.tga" -f $list[$r][0], $TIERS[$c])
      $v = [DragonArt]::Cut($src, $cols[$c][0], $rows[$r][0], $cols[$c][1], $rows[$r][1], $out, $corner)
      if ($c -eq 0) { $m = $v }
    }
    $f = $m | ForEach-Object { $_.ToString("0.###", [Globalization.CultureInfo]::InvariantCulture) }
    $lua.Add(('  {{ "{0}", "{1}", "{2}", {3}, {4}, {5}, {6}, {7}, "{8}" }},' -f $list[$r][0], $list[$r][1], $list[$r][2], $f[0], $f[1], $f[2], $f[3], $f[4], $group))
  }
}
Sheet $Src $COLS $ROWS $DRAGONS $false "Dragons"
if ($Corners) { Sheet $Corners $CORNERCOLS $CORNERROWS $CORNERLIST $true "Corners" }
$lua.Add("}")
[IO.File]::WriteAllLines((Join-Path $root "modules\art-dragons.lua"), $lua)
"wrote 16 dragons + modules\art-dragons.lua"
