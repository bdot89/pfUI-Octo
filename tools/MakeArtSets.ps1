param([string[]]$Sets, [string]$Crests)
# pfUI Octo :: builds the user's painted raid mark sets and elite crests (6 Dec 2026).
#   -Sets   folder of mark sets: <set>\*_01_star.png .. *_08_skull.png  -> img\marks\<set>.tga (512, 4x4 game layout)
#   -Crests folder of crest tiers: <Tier>\crest_<name>_<tier>.png       -> img\crests\<tier>\<name>.tga (128)
# Each picture is cut to what it draws (alpha box) and fitted, centred. Then writes modules\art-sets.lua.
# Names and looks of the mark sets are below (MARKNAMES); crest names come from the file names.
$ErrorActionPreference = "Stop"
$root = Split-Path $PSScriptRoot -Parent
Add-Type -AssemblyName System.Drawing
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @"
using System;
using System.IO;
using System.Drawing;
using System.Drawing.Imaging;
using System.Drawing.Drawing2D;
using System.Runtime.InteropServices;
public static class ArtSet {
  // the box of pixels that draw (alpha > 8)
  static Rectangle Box(Bitmap b) {
    var d = b.LockBits(new Rectangle(0,0,b.Width,b.Height), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
    var px = new byte[b.Width*b.Height*4]; Marshal.Copy(d.Scan0, px, 0, px.Length); b.UnlockBits(d);
    int x0 = b.Width, y0 = b.Height, x1 = -1, y1 = -1;
    for (int y = 0; y < b.Height; y++) for (int x = 0; x < b.Width; x++)
      if (px[(y*b.Width+x)*4+3] > 8) { if (x<x0) x0=x; if (y<y0) y0=y; if (x>x1) x1=x; if (y>y1) y1=y; }
    if (x1 < 0) return new Rectangle(0,0,b.Width,b.Height);
    return new Rectangle(x0, y0, x1-x0+1, y1-y0+1);
  }
  // draws src into dst's cell (cx,cy,size) at fill of the cell, aspect kept, centred
  public static void Put(Graphics g, string src, int cx, int cy, int size, double fill) {
    using (var b = new Bitmap(src)) {
      var r = Box(b);
      double s = size * fill / Math.Max(r.Width, r.Height);
      float w = (float)(r.Width * s), h = (float)(r.Height * s);
      g.DrawImage(b, new RectangleF(cx + (size - w) / 2f, cy + (size - h) / 2f, w, h), r, GraphicsUnit.Pixel);
    }
  }
  public static Bitmap Canvas(int w, int h, out Graphics g) {
    var b = new Bitmap(w, h, PixelFormat.Format32bppPArgb);
    g = Graphics.FromImage(b);
    g.Clear(Color.Transparent);
    g.InterpolationMode = InterpolationMode.HighQualityBicubic;
    g.PixelOffsetMode = PixelOffsetMode.HighQuality;
    g.CompositingQuality = CompositingQuality.HighQuality;
    g.SmoothingMode = SmoothingMode.HighQuality;
    return b;
  }
  // 32-bit uncompressed TGA, bottom-up (what the 1.12 client reads everywhere)
  public static void Tga(Bitmap b, string path) {
    var d = b.LockBits(new Rectangle(0,0,b.Width,b.Height), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
    var px = new byte[b.Width*b.Height*4]; Marshal.Copy(d.Scan0, px, 0, px.Length); b.UnlockBits(d);
    Directory.CreateDirectory(Path.GetDirectoryName(path));
    using (var f = new FileStream(path, FileMode.Create)) {
      var head = new byte[18]; head[2] = 2; head[12] = (byte)(b.Width & 255); head[13] = (byte)(b.Width >> 8);
      head[14] = (byte)(b.Height & 255); head[15] = (byte)(b.Height >> 8); head[16] = 32; head[17] = 8;
      f.Write(head, 0, 18);
      for (int y = b.Height - 1; y >= 0; y--) f.Write(px, y * b.Width * 4, b.Width * 4);
    }
  }
}
"@

# key = folder name; label = shown name; look = what it looks like (the tile's tip); group = the Art page's tab
#   painted = Painted HD, gems = Gems and glass, crafted = Crafted, clean = Clean and fun
$MARKNAMES = [ordered]@{
  "painted_abyssal_kraken"   = @("Abyssal Kraken", "dark sea relics: black gems, a tide moon, a horned sea-demon skull", "painted")
  "painted_celestial_glass"  = @("Celestial Glass", "radiant gold star, sunburst glass orb, a golden sun-crowned skull", "painted")
  "painted_dragon_relic"     = @("Dragon Relic", "dragon-eye amulets, gold-ringed crystals, a horned dragon skull", "painted")
  "painted_elven_nature"     = @("Elven Nature", "amber leaf orb, violet gem in a crescent, jade, a white stag skull", "painted")
  "painted_molten_magma"     = @("Molten Core", "black obsidian split by glowing lava cracks", "painted")
  "painted_scourge_icecrown" = @("Scourge Runes", "dark rune crystals, a frost-rune cube, a spiked lich mask", "painted")
  "painted_steampunk_brass"  = @("Clockwork", "clock faces, brass cogs, a crimson cross and a goblin mask", "painted")
  "relics_painted"    = @("Relics", "gold compass star, rune orb, violet crystal, crowned skull", "painted")
  "crystalline_geode" = @("Geode", "cut gems, glowing orbs, a violet crystal and a banded skull", "gems")
  "biolum_deep"       = @("Deepglow", "bright marks in dark, starry deep-sea orbs with a glowing rim", "gems")
  "cosmic_nebula"     = @("Starlit Rings", "white marks in night-sky orbs ringed with gold", "gems")
  "stained_glass"     = @("Stained Glass", "glowing leaded-glass windows", "gems")
  "alchemical_vials"  = @("Alchemist's Vials", "each mark floating in a corked potion flask", "gems")
  "molten_magma"      = @("Magma Sparks", "white-hot bursts of light in the marks' colours", "gems")
  "icecrown_frost"    = @("Icecrown Frost", "marks in jagged icy starbursts", "gems")
  "dragon_scales"     = @("Dragon Scales", "marks set in shiny teardrop dragon scales", "crafted")
  "fel_legion"        = @("Fel Legion", "marks on dark spiked demon plates, a fel-green skull", "crafted")
  "mechagon_brass"    = @("Mechagon Brass", "marks inside brass cog wheels", "crafted")
  "mossy_ruins"       = @("Mossy Ruins", "marks carved on old stone tiles with creeping ivy", "crafted")
  "tarot_foil"        = @("Tarot Foil", "marks on black cards with gold foil borders", "crafted")
  "tribal_totem"      = @("Totem Wood", "marks painted on carved wooden plaques", "crafted")
  "wax_seals"         = @("Wax Seals", "marks pressed into coloured wax seals", "crafted")
  "esports_tactical"  = @("Tactical", "clean, bold flat shapes - the clearest at a glance", "clean")
  "cyber_hud"         = @("Cyber HUD", "thin neon outlines in dark targeting brackets", "clean")
  "chibi_cartoon"     = @("Cutie Pals", "chubby smiling cartoon marks with little faces", "clean")
  "origami_paper"     = @("Origami", "folded paper shapes with crisp creases", "clean")
  "pixel_16bit"       = @("16-Bit", "chunky retro pixel-art marks", "clean")
}
# the old Relics set keeps its key, so saved choices stay; the painted file replaces it
$MARKKEY = @{ "relics_painted" = "relics"; "painted_molten_magma" = "moltencore" }
# the marks in sheet order; a picture's place = the first of these words in its file name
$ORDER = @("star", "circle", "diamond", "triangle", "moon", "square", "cross", "skull")
$lua = New-Object System.Collections.Generic.List[string]
$lua.Add("-- pfUI Octo :: the painted mark sets and elite crests. GENERATED by tools\MakeArtSets.ps1 - do not edit by hand.")
$lua.Add("-- Marks: img\marks\<key>.tga (4x4 game layout). Crests: img\crests\<tier>\<key>.tga, tiers in pfUI.artCrestTiers.")

if ($Sets) {
  $lua.Add("pfUI.artMarkSets = {")
  foreach ($k in $MARKNAMES.Keys) {
    $dir = @($Sets | ForEach-Object { Join-Path $_ $k } | Where-Object { Test-Path $_ })[0]; if (-not $dir) { throw "no folder $k" }
    $files = @(Get-ChildItem $dir -Filter *.png | Sort-Object { $n = $_.BaseName.ToLower(); $at = 99; for ($o = 0; $o -lt 8; $o++) { if ($n.Contains($ORDER[$o])) { $at = $o; break } }; $at })
    if ($files.Count -ne 8) { throw "$dir has $($files.Count) pictures, needs 8" }
    $g = $null
    $bmp = [ArtSet]::Canvas(512, 512, [ref]$g)
    for ($i = 0; $i -lt 8; $i++) {
      [ArtSet]::Put($g, $files[$i].FullName, ($i % 4) * 128, [math]::Floor($i / 4) * 128, 128, 0.9)
    }
    $g.Dispose()
    $key = if ($MARKKEY[$k]) { $MARKKEY[$k] } else { $k -replace '^painted_', '' -replace '_', '' }
    [ArtSet]::Tga($bmp, (Join-Path $root "img\marks\$key.tga"))
    $bmp.Dispose()
    $n = $MARKNAMES[$k]
    $lua.Add(('  {{ "{0}", "{1}", "{2}", "{3}" }},' -f $key, $n[0], $n[1], $n[2]))
  }
  $lua.Add("}")
  "marks: $($MARKNAMES.Count) sets"
}

if ($Crests) {
  # tier folder -> key, shown name, colour word
  $TIERS = @(
    @("Elite", "elite", "Gold"), @("Rare", "rare", "Silver"), @("Mythic", "mythic", "Ice blue"),
    @("Boss", "boss", "Red"), @("Void", "void", "Void purple"))
  $lua.Add("pfUI.artCrestTiers = {")
  foreach ($t in $TIERS) { $lua.Add(('  {{ "{0}", "{1}" }},' -f $t[1], $t[2])) }
  $lua.Add("}")
  # groups by the name's words, first match wins
  $GROUPS = @(
    @("Skulls", "skull|lich|reaper|frostwyrm"),
    @("Wings", "wing|pinion"),
    @("Crowns", "crown|coronet|tiara|diadem|mitre"),
    @("Beasts", "dragon|drake|wyvern|hydra|serpent|ouroboros|griffin|gryphon|lion|bear|wolf|boar|tiger|eagle|raven|chimera|arachnid|minotaur|bull|bat"),
    @("Shields and honours", "shield|buckler|sword|blade|medal|trophy|banner|ribbon|laurel|marshal|citadel|cross"),
    @("Stars and suns", "star|sun|nova|halo|compass|burst|moon|crescent|astrolabe"))
  $names = @(Get-ChildItem (Join-Path $Crests "Elite") -Filter *.png | Sort-Object Name |
    ForEach-Object { $_.BaseName -replace '^crest_', '' -replace '_elite$', '' })
  $ti = (Get-Culture).TextInfo
  $lua.Add("pfUI.artCrests = {")
  foreach ($nm in $names) {
    foreach ($t in $TIERS) {
      $src = Join-Path $Crests ("{0}\crest_{1}_{2}.png" -f $t[0], $nm, $t[1])
      if (-not (Test-Path $src)) { throw "missing $src" }
      $g = $null
      $bmp = [ArtSet]::Canvas(128, 128, [ref]$g)
      [ArtSet]::Put($g, $src, 0, 0, 128, 0.94)
      $g.Dispose()
      [ArtSet]::Tga($bmp, (Join-Path $root ("img\crests\{0}\{1}.tga" -f $t[1], $nm)))
      $bmp.Dispose()
    }
    $grp = "Emblems"
    foreach ($gr in $GROUPS) { if ($nm -match $gr[1]) { $grp = $gr[0]; break } }
    $label = $ti.ToTitleCase(($nm -replace '_s_', "'s " -replace '_', ' '))
    if ($nm -eq "pfui_octo_classic") { $label = "pfUI Octo Classic" }
    $lua.Add(('  {{ "{0}", "{1}", "{2}" }},' -f $nm, $label, $grp))
  }
  $lua.Add("}")
  "crests: $($names.Count) x $($TIERS.Count) tiers"
}

[IO.File]::WriteAllLines((Join-Path $root "modules\art-sets.lua"), $lua)
"wrote modules\art-sets.lua"
