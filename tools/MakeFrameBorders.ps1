param([string]$Sheet, [string]$Rails)
# pfUI Octo :: painted frame borders (6 Dec 2026, the user's sheets). Each border is cut to what it draws (only the
# piece the cell belongs to where rows touch), drawn into a TGA (512 wide, top-left) and measured so it can be laid
# round a unit frame of any size in 5 slices: left cap | stretch | centre piece | stretch | right cap.
#   r, b      texcoords of the drawn part
#   aspect    the drawn part's width / height
#   il,ir,it,ib  the opening (0..1 of the drawn part): the frame goes exactly there
#   s1, s2    the two thin columns that stretch (plain rail, no ornament)
# Writes img\borders\<key>.tga and modules\art-borders.lua.
$ErrorActionPreference = "Stop"
$root = Split-Path $PSScriptRoot -Parent
Add-Type -AssemblyName System.Drawing
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @"
using System;
using System.IO;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Imaging;
using System.Drawing.Drawing2D;
using System.Runtime.InteropServices;
public static class BorderArt {
  static byte[] px; static int W, H;
  public static void Load(string path) {
    using (var b = new Bitmap(path)) {
      W = b.Width; H = b.Height;
      var d = b.LockBits(new Rectangle(0,0,W,H), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
      px = new byte[W*H*4]; Marshal.Copy(d.Scan0, px, 0, px.Length); b.UnlockBits(d);
    }
  }
  static int A(int x, int y) { return px[(y*W+x)*4+3]; }
  // the 8-connected piece at (sx,sy) inside the box (alpha > 8); sy is moved down to the first ink
  static bool[] Piece(int x0, int y0, int x1, int y1, int sx, int sy) {
    int w = x1-x0, h = y1-y0; var m = new bool[w*h];
    while (sy < y1 && A(sx,sy) <= 8) sy++;
    if (sy >= y1) return m;
    var q = new Stack<int>(); q.Push((sy-y0)*w + (sx-x0)); m[(sy-y0)*w + (sx-x0)] = true;
    while (q.Count > 0) {
      int i = q.Pop(), x = i % w, y = i / w;
      for (int dy = -1; dy <= 1; dy++) for (int dx = -1; dx <= 1; dx++) {
        int nx = x+dx, ny = y+dy;
        if (nx < 0 || ny < 0 || nx >= w || ny >= h) continue;
        int j = ny*w+nx;
        if (!m[j] && A(nx+x0, ny+y0) > 8) { m[j] = true; q.Push(j); }
      }
    }
    return m;
  }
  // mode 0: everything in the box; 1: only the piece at the seed; 2: all but the piece at the seed
  public static double[] Cut(string src, int x0, int y0, int x1, int y1, int mode, int sx, int sy, string outPath) {
    int w0 = x1-x0, h0 = y1-y0;
    bool[] piece = mode == 0 ? null : Piece(x0, y0, x1, y1, sx, sy);
    var keep = new bool[w0*h0];
    for (int y = 0; y < h0; y++) for (int x = 0; x < w0; x++) {
      int i = y*w0+x;
      bool ink = A(x+x0, y+y0) > 0;
      keep[i] = ink && (mode == 0 || (mode == 1 ? piece[i] : !piece[i]));
    }
    // a pixel's alpha counts only if kept (for measuring: alpha > 24)
    Func<int,int,bool> K = (x, y) => keep[(y-y0)*w0 + (x-x0)] && A(x,y) > 24;
    int bx0 = x1, by0 = y1, bx1 = x0, by1 = y0;
    for (int y = y0; y < y1; y++) for (int x = x0; x < x1; x++)
      if (K(x,y)) { if (x<bx0) bx0=x; if (x>bx1) bx1=x; if (y<by0) by0=y; if (y>by1) by1=y; }
    int w = bx1-bx0+1, h = by1-by0+1;
    // the opening, from the middle out
    int cx = bx0 + w/2, cy = by0 + h/2;
    while (cy < by1 && K(cx,cy)) cy++;
    // top / bottom: the median over 5 columns (an ornament in the middle, like the phoenix's head, is outvoted)
    var tops = new List<int>(); var bots = new List<int>();
    foreach (int pc in new int[] { 35, 42, 50, 58, 65 }) {
      int x = bx0 + w * pc / 100, y = cy;
      if (K(x,y)) continue;
      int t2 = y, b2 = y;
      while (t2 > by0 && !K(x,t2)) t2--;
      while (b2 < by1 && !K(x,b2)) b2++;
      tops.Add(t2); bots.Add(b2);
    }
    if (tops.Count == 0) { tops.Add(by0); bots.Add(by1); }
    tops.Sort(); bots.Sort();
    int it = tops[tops.Count / 2], ib = bots[bots.Count / 2];
    // left / right: the median over 3 rows inside the opening
    var lefts = new List<int>(); var rights = new List<int>();
    foreach (int pc in new int[] { 35, 50, 65 }) {
      int y = it + (ib - it) * pc / 100, l2 = cx, r2 = cx;
      while (l2 > bx0 && !K(l2,y)) l2--;
      while (r2 < bx1 && !K(r2,y)) r2++;
      lefts.Add(l2); rights.Add(r2);
    }
    lefts.Sort(); rights.Sort();
    int il = lefts[1], ir = rights[1];
    // the stretch columns: least ink, in the inner part of each half of the opening
    int[] cnt = new int[w];
    for (int x = bx0; x <= bx1; x++) for (int y = by0; y <= by1; y++) if (K(x,y)) cnt[x-bx0]++;
    Func<int,int,int,int> Least = (a, b2, want) => {
      int best = a, bv = int.MaxValue;
      for (int x = a; x <= b2; x++) { int v = cnt[x-bx0] * 1000 + Math.Abs(x - want); if (v < bv) { bv = v; best = x; } }
      return best;
    };
    int ow = ir - il, mid = (il + ir) / 2;
    int s1 = Least(il + ow*15/100, mid - ow/10, il + ow*30/100);
    int s2 = Least(mid + ow/10, ir - ow*15/100, il + ow*70/100);
    // the picture: kept pixels only, fitted into 512 wide (or 256 high), height a power of two
    double k = Math.Min(512.0 / w, 256.0 / h);
    int dw = (int)Math.Round(w*k), dh = (int)Math.Round(h*k);
    int th = 32; while (th < dh) th *= 2;
    using (var cut = new Bitmap(w, h, PixelFormat.Format32bppArgb)) {
      var cd = cut.LockBits(new Rectangle(0,0,w,h), ImageLockMode.WriteOnly, PixelFormat.Format32bppArgb);
      var cp = new byte[w*h*4];
      for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) {
        int sxp = x+bx0, syp = y+by0;
        if (!keep[(syp-y0)*w0 + (sxp-x0)]) continue;
        int s = (syp*W+sxp)*4, o = (y*w+x)*4;
        cp[o] = px[s]; cp[o+1] = px[s+1]; cp[o+2] = px[s+2]; cp[o+3] = px[s+3];
      }
      Marshal.Copy(cp, 0, cd.Scan0, cp.Length); cut.UnlockBits(cd);
      using (var o = new Bitmap(512, th, PixelFormat.Format32bppPArgb))
      using (var g = Graphics.FromImage(o)) {
        g.Clear(Color.Transparent);
        g.InterpolationMode = InterpolationMode.HighQualityBicubic;
        g.PixelOffsetMode = PixelOffsetMode.HighQuality;
        g.CompositingQuality = CompositingQuality.HighQuality;
        using (var ia = new ImageAttributes()) {
          ia.SetWrapMode(WrapMode.TileFlipXY);
          g.DrawImage(cut, new Rectangle(0, 0, dw, dh), 0, 0, w, h, GraphicsUnit.Pixel, ia);
        }
        var od = o.LockBits(new Rectangle(0,0,512,th), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
        var op = new byte[512*th*4]; Marshal.Copy(od.Scan0, op, 0, op.Length); o.UnlockBits(od);
        Directory.CreateDirectory(Path.GetDirectoryName(outPath));
        using (var f = new FileStream(outPath, FileMode.Create)) {
          var hd = new byte[18]; hd[2] = 2; hd[12] = 0; hd[13] = 2; hd[14] = (byte)(th & 255); hd[15] = (byte)(th >> 8); hd[16] = 32; hd[17] = 8;
          f.Write(hd, 0, 18);
          for (int y = th-1; y >= 0; y--) f.Write(op, y * 2048, 2048);
        }
      }
    }
    return new double[] { (double)dw / 512, (double)dh / th, (double)w / h,
      (double)(il - bx0) / w, (double)(ir - bx0) / w, (double)(it - by0) / h, (double)(ib - by0) / h,
      (double)(s1 - bx0) / w, (double)(s2 - bx0) / w };
  }
}
"@
$lua = New-Object System.Collections.Generic.List[string]
$lua.Add("-- pfUI Octo :: painted frame borders. GENERATED by tools\MakeFrameBorders.ps1 - do not edit by hand.")
$lua.Add("-- { key, label, look, r, b, aspect, il, ir, it, ib, s1, s2, group }: img\borders\<key>; il..ib = the opening the")
$lua.Add("-- frame fills, s1 / s2 = the columns that stretch, all 0..1 of the drawn part.")
$lua.Add("pfUI.artBorders = {")
$inv = [Globalization.CultureInfo]::InvariantCulture
function Add-Border($src, $key, $label, $look, $group, $box, $mode, $sx, $sy) {
  $out = Join-Path $root ("img\borders\{0}.tga" -f $key)
  $v = [BorderArt]::Cut($src, $box[0], $box[1], $box[2], $box[3], $mode, $sx, $sy, $out)
  $f = $v | ForEach-Object { $_.ToString("0.####", $inv) }
  $lua.Add(('  {{ "{0}", "{1}", "{2}", {3}, "{4}" }},' -f $key, $label, $look, ($f -join ", "), $group))
}
# sheet 1: 6 rows x 4 columns. Rows 2 and 3 touch (icicles / gears), so row 2 keeps only the bracket's own piece and
# row 3 everything but it.
$COLS = @(@(19, 283), @(318, 583), @(619, 883), @(917, 1183))
$NAMES = @(
  @("ornategold", "Ornate Gold Bracket", "a gold rail with a scrolled corner", "Brackets"),
  @("ornatesteel", "Steel Bracket", "a polished steel rail", "Brackets"),
  @("ornateice", "Icicle Bracket", "a frozen rail dripping icicles", "Brackets"),
  @("ornateember", "Ember Bracket", "a dark rail glowing with embers", "Brackets"),
  @("plaingold", "Plain Gold Bracket", "a clean gold rail", "Brackets"),
  @("plainsteel", "Plain Steel Bracket", "a clean steel rail", "Brackets"),
  @("plainice", "Plain Ice Bracket", "a clean ice rail", "Brackets"),
  @("plainember", "Plain Ember Bracket", "a clean ember rail", "Brackets"),
  @("clockbronze", "Clockwork Bronze", "gears, a clock face and gold vines", "Clockwork"),
  @("clockbrass", "Clockwork Brass", "gears and a clock on steel, gold vines", "Clockwork"),
  @("clockspring", "Clockwork Spring", "gears and a clock, green and red leaves", "Clockwork"),
  @("clockautumn", "Clockwork Autumn", "gears and a clock, red berries", "Clockwork"),
  @("glaciershards", "Glacier Shards", "big ice crystals at every corner", "Frost and beasts"),
  @("frozenthorns", "Frozen Thorns", "ice crystals and frosted thorns", "Frost and beasts"),
  @("frostbriar", "Frost Briar", "a frosted thorn tangle", "Frost and beasts"),
  @("lioncrest", "Lion Crest", "a lion's head and paw on scrolled silver", "Frost and beasts"),
  @("twingold", "Golden Twin Dragons", "two gold dragons facing in", "Dragons"),
  @("twingoldsilver", "Gold and Silver Dragons", "a gold and a silver dragon", "Dragons"),
  @("twinshadow", "Shadow Twin Dragons", "two dark scaled dragons", "Dragons"),
  @("serpentcoil", "Coiled Serpents", "two long serpents curling round", "Dragons"),
  @("flamewreath", "Flame Wreath", "flame wings rising up both sides", "Wreaths"),
  @("bramblewreath", "Bramble Wreath", "golden bramble leaves", "Wreaths"),
  @("thornwreath", "Thorn Wreath", "dark twisted thorns", "Wreaths"),
  @("phoenix", "Phoenix Rising", "a phoenix with blazing wings", "Wreaths"))
$ROWS = @(@(8, 150), @(152, 300), @(255, 447), @(450, 593), @(594, 742), @(744, 896))
if ($Sheet) {
  [BorderArt]::Load($Sheet)
  for ($r = 0; $r -lt 6; $r++) {
    for ($c = 0; $c -lt 4; $c++) {
      $n = $NAMES[$r * 4 + $c]
      $box = @($COLS[$c][0], $ROWS[$r][0], $COLS[$c][1], $ROWS[$r][1])
      $mode = 0; $sx = 0; $sy = 0
      # the row-2 bracket: its top rail, a third in from the left
      $bx = $COLS[$c][0] + [int](($COLS[$c][1] - $COLS[$c][0]) / 3)
      if ($r -eq 1) { $mode = 1; $sx = $bx; $sy = 152 }
      if ($r -eq 2) { $mode = 2; $sx = $COLS[$c][1] - 20; $sy = 255 }
      Add-Border $Sheet $n[0] $n[1] $n[2] $n[3] $box $mode $sx $sy
    }
  }
}
# sheet 2: 4 long rails, one per row
$RAILLIST = @(
  @("railgold", "Gilded Rail", "a thin gold rail with jewelled ends", @(10, 36, 1366, 176)),
  @("railsteel", "Runed Steel", "brushed steel plates with runes", @(10, 206, 1366, 368)),
  @("railfrost", "Frozen Rail", "a stone rail crusted with ice", @(10, 386, 1366, 581)),
  @("railmolten", "Molten Rail", "dark spiked stone, lava cracks", @(10, 582, 1366, 760)))
if ($Rails) {
  [BorderArt]::Load($Rails)
  foreach ($n in $RAILLIST) { Add-Border $Rails $n[0] $n[1] $n[2] "Rails" $n[3] 0 0 0 }
}
$lua.Add("}")
[IO.File]::WriteAllLines((Join-Path $root "modules\art-borders.lua"), $lua)
"wrote modules\art-borders.lua"
