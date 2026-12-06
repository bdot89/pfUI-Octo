param(
  [string]$GameDir = "",
  [switch]$Check,
  [switch]$Force,
  # (29 Oct 2026: the official weirdutils.dll stopped this client at a quarter of the loading bar;
  # the installer takes weirdutils_noperf.dll - every module but weirdperformance - instead)
  [switch]$WeirdUtils,  # optional since 5 Dec 2026: install it without the question
  # (25 Nov 2026, code review) AuctionQueryThrottle lifts the client's 5 s wait between auction house searches: your
  # call, so it is only installed when asked (or kept up to date when it is already in dlls.txt)
  [switch]$AuctionQueryThrottle,
  [switch]$Yes          # no "Install these?" question
)
# pfUI Octo: puts the newest client DLLs pfUI Octo uses into the game folder
# (user, 26 Oct 2026: "an install bat that installs the newest version of
# everything this addon needs ... one button install like in dmorph").
#
#   ClassicAPI    better data everywhere (auras, casts, items, combat log...)
#   SuperWoW      GUIDs, cast events, the focus frame, mouseover casts
#   nampower      spell events for combat text and meters
#   UnitXP_SP3    distances and line of sight
#   DucielPerf    BigWigs danger areas on the ground, crash fixes; replaces WeirdUtils, world markers, transmogfix, Interact (Hapto, octowow.st)
#   WeirdUtils    world markers, minimap icons, transmog fix, bigger cursor... (Codeberg; not put in beside DucielPerf)
#   Interact      one key to right-click the nearest NPC, object, herb, vein or corpse
#
#   AuctionQueryThrottle  no 5 s wait between auction house searches (only with -AuctionQueryThrottle)
#
# (25 Nov 2026, code review: "the latest release of six third-party DLLs, injected into the game, checked only for
# MZ") Each is PINNED: one release tag and the SHA-256 of its DLL, both tested here. The installer fetches that release,
# and a file whose hash differs is refused - a changed or replaced release never reaches the game. To move to a newer
# release: test it in game, then change its Tag and Sha256 below in a commit (Get-FileHash <dll> -Algorithm SHA256).
# It lists what it will install and asks first (-Yes skips the question).
#
# Each comes from its author's GitHub (or Codeberg) release, is checked to
# be a Windows DLL, and is only copied when it differs from the one in the
# game folder - the old one is kept in <game>\DLL-backups first. A DLL that
# is not in dlls.txt yet is added (VanillaFixes, which OctoLauncher starts the
# game with, loads every DLL listed there). dlls.txt is backed up once, to
# dlls.txt.pfui-backup. pfUI Octo works without any of them - they only make
# it better.
#
# The easy way: close the game and double-click "Install pfUI Octo DLLs.bat"
# in the pfUI folder. Or:
#
#   powershell -ExecutionPolicy Bypass -File tools\install_dlls.ps1          (install / update)
#   powershell -ExecutionPolicy Bypass -File tools\install_dlls.ps1 -Check   (only say what would change)
#   powershell -ExecutionPolicy Bypass -File tools\install_dlls.ps1 -Force   (take the releases even over newer builds)
#
# A DLL you have that is newer than its release (OctoLauncher or the author
# hand some out) is kept. An antivirus that blocks a download (SuperWoW is
# often flagged, as it hooks into the game) is not worked around: that DLL
# is skipped and the others go on.
#
# The game folder is found by going up from this folder to the one with
# WoW.exe; elsewhere, add -GameDir C:\path\to\OctoWoW. To undo one DLL, copy
# its file back from DLL-backups (or take its line out of dlls.txt).

$ErrorActionPreference = "Stop"
trap {
  Write-Host ""
  Write-Host ("Not done: " + $_.Exception.Message) -ForegroundColor Red
  exit 1
}

# where each DLL comes from: GitHub owner/repo, the file in the game folder,
# and the release file it is in (a .dll, or a .zip holding it)
# (pins checked 25 Nov 2026: each is the release in the game here, byte for byte)
$DLLS = @(
  # (5 Dec 2026, user: DucielPerf "needs to be a prio DLL ... goes hand in hand with bigwigs" and in this installer too)
  # Hapto's DLL on octowow.st: BigWigs draws its danger areas with it; it also takes over WeirdUtils, world markers,
  # the transmog fix and Interact (Replaces: those lines leave dlls.txt, so WeirdUtils is not put in beside it).
  # Its Install page: the file goes in <game>\dll\, the dlls.txt line is dll\ducielperf.dll.
  @{ Name = "DucielPerf";  Repo = "Hapto/DucielPerf";         File = "dll\ducielperf.dll"; Api = "https://octowow.st/git/api/v1/repos/"; Site = "octowow.st/git/"
     Tag = "v0.9.67"; Sha256 = "B937B5CB046B262D83BCB4C5A59C057ABC0D1F1C66DCBE119B729583355F13C7"
     # (5 Dec 2026, user: "i want to keep weird utils ... just optional": weirdutils_noperf.dll is no longer taken out)
     Replaces = @("weirdutils.dll", "weirdutils_octo.dll", "dll\weirdutils.dll", "worldmarkers.dll", "dll\worldmarkers.dll", "transmogfix.dll", "interact.dll", "dll\interact.dll", "perf_boost.dll") },
  @{ Name = "ClassicAPI";  Repo = "brues-code/ClassicAPI";    File = "ClassicAPI.dll"; Tag = "v1.23.9"
     Sha256 = "6E79A2862602CF9212319292EBFB9B6D555FB62ACD0F2EA5EE9F5ACC490AABC4" },
  @{ Name = "SuperWoW";    Repo = "balakethelock/SuperWoW";   File = "SuperWoWhook.dll"; Tag = "Release"
     Sha256 = "BD214B32C878649E94CE654835946BD05E0CE7710E8F01BAE10D8AB50A89351D" },
  @{ Name = "nampower";    Repo = "brues-code/nampower";      File = "nampower.dll"; Tag = "v5.0.0"
     Sha256 = "2CB9D86D312554C7EE2F790CC6FE6C4368081E4B5543624E2594730D0F53A3F6" },
  @{ Name = "UnitXP_SP3";  Repo = "brues-code/UnitXP_SP3";    File = "UnitXP_SP3.dll"; Tag = "v90"
     Sha256 = "1D1A622FC4FD74864BDD5AA29D8C4ED2DD5CBB0340F978CBF4DACA815235D10A" },
  # (on Codeberg, whose release API answers like GitHub's. The noperf build: the full one hung this
  # client at the loading bar. v0.7.1 has no interact module; our build of newer source crashed, 29 Oct)
  @{ Name = "WeirdUtils";  Repo = "MarcelineVQ/WeirdUtils";   File = "weirdutils_noperf.dll"; Api = "https://codeberg.org/api/v1/repos/"; Site = "codeberg.org/"
     Tag = "v0.7.1"; Sha256 = "29FB2573C899AC378A41FF52CD652AB26494D7911CE5C524EA1F49273F492E76"; Optional = "WeirdUtils"; Ask = $true },
  # (15 Nov 2026, the auction house: lifts the client's 5 s wait between searches, so a search of
  # every page runs as fast as the server answers. GPL-3, taken from its author's release as it is)
  @{ Name = "AuctionQueryThrottle"; Repo = "brues-code/AuctionQueryThrottle"; File = "AuctionQueryThrottle.dll"; Tag = "v1.2.0"
     Sha256 = "720B7AD72941206249DF23CB9D36ADDAFA2634F190081F7B33834B84AF184F5E"; Optional = "AuctionQueryThrottle" }
  # (the interact key: InteractNearest(), as OctoBG's Interact key calls it - MIT, github.com/lookino/Interact.
  # It extends UnitXP like UnitXP_SP3 does, so it loads after it: new lines go at the end of dlls.txt)
  # (29 Oct 2026: v1.0.4 crashed the game, #132 inside Interact.dll, on every key press here - left out)
  # @{ Name = "Interact";    Repo = "lookino/Interact";         File = "Interact.dll"; Addon = "Interact" }
)

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$headers = @{ "User-Agent" = "pfUI-Octo-installer" }

# The game folder: the nearest folder above this one with WoW.exe in it.
if (-not $GameDir) {
  $dir = [IO.Path]::GetFullPath($PSScriptRoot)
  while ($dir -and -not (Test-Path (Join-Path $dir "WoW.exe"))) {
    $parent = [IO.Path]::GetDirectoryName($dir)
    if ($parent -eq $dir) { $dir = $null } else { $dir = $parent }
  }
  if (-not $dir) {
    throw "Couldn't find the game folder (the one with WoW.exe) above $PSScriptRoot. Put pfUI in <game>\Interface\AddOns, or run this with -GameDir C:\path\to\OctoWoW."
  }
  $GameDir = $dir
}
$list = Join-Path $GameDir "dlls.txt"
"Game folder: $GameDir"
if ($Check) { "(check only: nothing is changed)" }
""

if (-not $Check) {
  $running = @(Get-Process -Name "WoW" -ErrorAction SilentlyContinue | Where-Object {
    $path = $null
    try { $path = $_.Path } catch { }
    # (a game whose folder Windows won't say counts as running too)
    (-not $path) -or ([IO.Path]::GetDirectoryName($path) -ieq $GameDir)
  })
  if ($running.Count -gt 0) { throw "The game is running. Close it completely, then run this again." }
}
if (-not (Test-Path $list)) {
  throw "There's no dlls.txt in $GameDir. Start the game once from OctoLauncher with the vanillaHelpers mod ticked (that makes it), close it, then run this again."
}

# a real Windows DLL: starts with MZ and is not tiny
function Test-Dll([string]$path) {
  if (-not (Test-Path $path)) { return $false }
  $len = (Get-Item $path).Length
  if ($len -lt 10000) { return $false }
  $fs = [IO.File]::OpenRead($path)
  try { $a = $fs.ReadByte(); $b = $fs.ReadByte() } finally { $fs.Close() }
  return ($a -eq 0x4D -and $b -eq 0x5A)
}

# when a DLL was built: the link time in its PE header (UTC), or $null
function Get-BuildDate([string]$path) {
  try {
    $b = [IO.File]::ReadAllBytes($path)
    $pe = [BitConverter]::ToInt32($b, 60)
    if ($pe -lt 0 -or $pe + 12 -gt $b.Length) { return $null }
    $ts = [BitConverter]::ToUInt32($b, $pe + 8)
    if ($ts -eq 0) { return $null }
    return ([DateTime]'1970-01-01').AddSeconds($ts)
  } catch { return $null }
}

$temp = Join-Path ([IO.Path]::GetTempPath()) ("pfui-octo-dlls-" + [Guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $temp | Out-Null
$backups = Join-Path $GameDir "DLL-backups"
$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$lines = New-Object System.Collections.ArrayList
foreach ($l in [IO.File]::ReadAllLines($list)) { [void]$lines.Add($l) }
$listChanged = $false
$changed = 0

# the ones this run looks at: optional ones only when asked for, or already in dlls.txt (kept up to date)
$want = @()
foreach ($d in $DLLS) {
  $inList = @($lines | Where-Object { $_.Trim() -ieq $d.File }).Count -gt 0
  if ($d.Optional -and -not $inList) {
    $asked = (Get-Variable -Name $d.Optional -ValueOnly -ErrorAction SilentlyContinue)
    # (5 Dec 2026) WeirdUtils is optional: asked about here (minimap tracking, big cursor, PNG screenshots, log
    # sessions, heal text fix, loose Data files - things DucielPerf doesn't do)
    if (-not $asked -and $d.Ask -and -not $Check -and -not $Yes) {
      $a = Read-Host ("Also install {0}? Optional: minimap tracking icons, a big cursor, PNG screenshots, per-day logs, the heal text fix (Y/N)" -f $d.Name)
      $asked = $a -match '^\s*[yY]'
    }
    if (-not $asked) {
      "  {0}: not installed (optional - run with -{1} to install it)." -f $d.Name, $d.Optional
      continue
    }
  }
  $want += $d
}
""
"This will install or update, each from its author's release (checked against the SHA-256 pinned in this script):"
foreach ($d in $want) {
  $site = if ($d.Site) { $d.Site } else { "github.com/" }
  "  {0,-22} {1,-9} {2}{3}" -f $d.Name, $d.Tag, $site, $d.Repo
}
"VanillaFixes loads every DLL in dlls.txt into the game."
if (-not $Check -and -not $Yes) {
  $answer = Read-Host "Install these? (Y/N)"
  if ($answer -notmatch '^\s*[yY]') { "Nothing changed."; exit 0 }
}
""

try {
  foreach ($d in $want) {
    $name, $file = $d.Name, $d.File
    # (DucielPerf: dll\ducielperf.dll - the release file is named by the leaf)
    $leaf = Split-Path $file -Leaf
    try {
      $api = if ($d.Api) { $d.Api } else { "https://api.github.com/repos/" }
      # (the pinned release, by its tag - never "the newest")
      $rel = Invoke-RestMethod -Uri ($api + $d.Repo + "/releases/tags/" + [Uri]::EscapeDataString($d.Tag)) -Headers $headers -TimeoutSec 30
    } catch {
      Write-Host ("  {0}: couldn't reach its download site ({1}) - left as it is." -f $name, $_.Exception.Message) -ForegroundColor Yellow
      continue
    }
    $tag = $rel.tag_name
    # (a release tagged "Release" says its version in its name: "SuperWoW 2.2")
    if ($tag -notmatch '\d' -and $rel.name) { $tag = ($rel.name -replace ("^" + $name + "\s*"), "") }
    # the DLL itself, else a zip with it inside
    $asset = $rel.assets | Where-Object { $_.name -ieq $leaf } | Select-Object -First 1
    $zip = $null
    if (-not $asset) { $zip = $rel.assets | Where-Object { $_.name -like "*.zip" -and $_.name -notlike "*Symbol*" } | Select-Object -First 1 }
    if (-not $asset -and -not $zip) {
      Write-Host ("  {0} {1}: no {2} in the release - left as it is." -f $name, $tag, $file) -ForegroundColor Yellow
      continue
    }
    $got = Join-Path $temp $leaf
    $inside = $true
    try {
      if ($asset) {
        Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $got -Headers $headers -UseBasicParsing -TimeoutSec 120
      } else {
        $zpath = Join-Path $temp ($name + ".zip")
        Invoke-WebRequest -Uri $zip.browser_download_url -OutFile $zpath -Headers $headers -UseBasicParsing -TimeoutSec 120
        $zdir = Join-Path $temp $name
        Expand-Archive -Path $zpath -DestinationPath $zdir -Force
        $inside = Get-ChildItem -Path $zdir -Recurse -Filter $leaf | Select-Object -First 1
        if ($inside) { Copy-Item $inside.FullName $got -Force }
        # (a release that brings its own addon - Interact: its key bindings - puts it in Interface\AddOns)
        if ($d.Addon -and -not $Check) {
          $adir = Get-ChildItem -Path $zdir -Recurse -Directory -Filter $d.Addon | Where-Object { $_.Parent.Name -ieq "AddOns" } | Select-Object -First 1
          if ($adir) { Copy-Item $adir.FullName (Join-Path $GameDir ("Interface\AddOns\" + $d.Addon)) -Recurse -Force }
        }
      }
    } catch {
      # (an antivirus that blocks it is not worked around: this one is skipped)
      $why = $_.Exception.Message
      $site = if ($d.Site) { $d.Site } else { "github.com/" }
      if ($why -match "virus|unwanted") { $why = "your antivirus blocked the download - allow it there to install it, or get it from " + $site + $d.Repo }
      Write-Host ("  {0} {1}: skipped - {2}." -f $name, $tag, $why.Trim()) -ForegroundColor Yellow
      continue
    }
    if (-not $inside) {
      Write-Host ("  {0} {1}: the download has no {2} - left as it is." -f $name, $tag, $file) -ForegroundColor Yellow
      continue
    }
    if (-not (Test-Dll $got)) {
      Write-Host ("  {0} {1}: the download is not a DLL - left as it is." -f $name, $tag) -ForegroundColor Yellow
      continue
    }
    # (25 Nov 2026) the exact file that was tested, or nothing
    $hash = (Get-FileHash $got -Algorithm SHA256).Hash
    if ($hash -ne $d.Sha256) {
      Write-Host ("  {0} {1}: REFUSED - the download is not the tested file (SHA-256 {2}, expected {3}). Left as it is." -f $name, $tag, $hash, $d.Sha256) -ForegroundColor Red
      continue
    }
    $target = Join-Path $GameDir $file
    $same = (Test-Path $target) -and ((Get-FileHash $got).Hash -eq (Get-FileHash $target).Hash)
    $listed = @($lines | Where-Object { $_.Trim() -ieq $file }).Count -gt 0
    # never older than what you have: the file's version against the release's,
    # else the file's date against the release's (OctoLauncher and the authors
    # hand out builds newer than a release - those stay)
    $mine = ""
    if (-not $same -and -not $Force -and (Test-Path $target)) {
      $fv = (Get-Item $target).VersionInfo.FileVersion
      $rv = ($tag -replace '^[vV]', '')
      $a, $b = $null, $null
      if ([Version]::TryParse(($fv -replace ',', '.' -replace '\s', ''), [ref]$a) -and [Version]::TryParse($rv, [ref]$b)) {
        if ($a -ge $b) { $mine = "your $fv is the same or newer" }
      } else {
        # (1 Nov 2026: the file's date on disk is when it was copied, not built -
        # a June nampower was kept over the August release. The build date in
        # the DLL's own header is compared instead, against the downloaded one's.)
        $have, $new = (Get-BuildDate $target), (Get-BuildDate $got)
        if ($have -and $new -and $have -gt $new) {
          $mine = "yours is a newer build (" + $have.ToString("d MMM yyyy") + ")"
        }
      }
    }
    if ($mine -ne "") {
      "  {0} {1}: kept - {2}." -f $name, $tag, $mine
    } elseif ($same) {
      "  {0} {1}: already this version." -f $name, $tag
    } elseif ($Check) {
      "  {0} {1}: would be {2}." -f $name, $tag, $(if (Test-Path $target) { "updated" } else { "installed" })
    } else {
      if (Test-Path $target) {
        if (-not (Test-Path $backups)) { New-Item -ItemType Directory -Path $backups | Out-Null }
        Copy-Item $target (Join-Path $backups ("{0}.{1}.bak" -f $leaf, $stamp)) -Force
      }
      $tdir = Split-Path $target -Parent
      if (-not (Test-Path $tdir)) { New-Item -ItemType Directory -Path $tdir | Out-Null }
      try { Copy-Item $got $target -Force } catch { throw "Couldn't copy $file into $GameDir. Close the game first, then run this again." }
      try { Unblock-File $target } catch { }
      $changed++
      "  {0} {1}: {2}." -f $name, $tag, $(if (Test-Path (Join-Path $backups ("{0}.{1}.bak" -f $leaf, $stamp))) { "updated (old one in DLL-backups)" } else { "installed" })
    }
    if (-not $listed) {
      if ($Check) {
        "  {0}: would be added to dlls.txt." -f $file
      } else {
        [void]$lines.Add($file)
        $listChanged = $true
        "  {0}: added to dlls.txt." -f $file
      }
    }
  }

  # (DucielPerf) the DLLs it replaces leave dlls.txt (the files stay, so putting a line back undoes it)
  foreach ($d in @($want | Where-Object { $_.Replaces })) {
    $gone = @($d.Replaces | ForEach-Object { $_.ToLower() })
    $hit = @($lines | Where-Object { $gone -contains $_.Trim().ToLower() } | ForEach-Object { $_.Trim() })
    if ($hit.Count -eq 0) { continue }
    if ($Check) { "  {0} replaces {1}: would be taken out of dlls.txt." -f $d.Name, ($hit -join ", "); continue }
    $keep = New-Object System.Collections.ArrayList
    foreach ($l in $lines) { if ($gone -notcontains $l.Trim().ToLower()) { [void]$keep.Add($l) } }
    $lines = $keep
    $listChanged = $true
    "  {0} replaces {1}: taken out of dlls.txt (the files stay in the folder)." -f $d.Name, ($hit -join ", ")
  }
  # (5 Dec 2026, Rag on Discord: "dll\ducielperf.dll ??? dafuq" - his dlls.txt had ducielperf.dll AND
  # dll\ducielperf.dll, so DucielPerf loaded twice) a DLL we keep in a sub-folder is listed once: another line with the
  # same file name (a copy put in the game folder by hand) leaves dlls.txt, once our own line is there. The sub-folder
  # line is the one DucielPerf's own install guide gives. (Same as the Octo Installer's Remove-DoubleLines.)
  foreach ($d in @($DLLS | Where-Object { $_.File -match '\\' })) {
    $own = $d.File.ToLower()
    $leaf = $own -replace '^.*\\', ''
    if (@($lines | Where-Object { ($_.Trim() -replace '/', '\').ToLower() -eq $own }).Count -eq 0) { continue }
    $extra = @($lines | Where-Object {
      $t = ($_.Trim() -replace '/', '\').ToLower() -replace '^\.\\', ''
      $t -and $t -ne $own -and ($t -replace '^.*\\', '') -eq $leaf
    })
    if ($extra.Count -eq 0) { continue }
    $shown = ($extra | ForEach-Object { $_.Trim() }) -join ", "
    if ($Check) { "  {0} is in dlls.txt twice ({1} and {2}): the {1} line would be taken out." -f $d.Name, $shown, $d.File; continue }
    $keep = New-Object System.Collections.ArrayList
    foreach ($l in $lines) { if ($extra -notcontains $l) { [void]$keep.Add($l) } }
    $lines = $keep
    $listChanged = $true
    "  {0} was in dlls.txt twice ({1} and {2}), so it loaded twice: the {1} line is taken out (the file stays; {2} is the one that loads, as its install guide says)." -f $d.Name, $shown, $d.File
  }
  # the full weirdutils.dll and our own (crashing) weirdutils_octo.dll never load beside the noperf build
  $old = @("weirdutils.dll", "weirdutils_octo.dll")
  $full = @($lines | Where-Object { $old -contains $_.Trim().ToLower() })
  if ($full.Count -gt 0) {
    if ($Check) {
      "  an old WeirdUtils DLL: would be taken out of dlls.txt (weirdutils_noperf.dll replaces it)."
    } else {
      $keep = New-Object System.Collections.ArrayList
      foreach ($l in $lines) { if ($old -notcontains $l.Trim().ToLower()) { [void]$keep.Add($l) } }
      $lines = $keep
      $listChanged = $true
      "  an old WeirdUtils DLL: taken out of dlls.txt (weirdutils_noperf.dll replaces it)."
    }
  }

  # (5 Dec 2026, user: "make sure their world markers dont clash ... use both together") DucielPerf and WeirdUtils share
  # three parts (world markers, smart clicking, transmog fix). Each part takes a lock per game (Local\WeirdUtils_<part>_
  # <pid>, both DLLs use it): the DLL that loads FIRST runs it and the other skips it - never both. DucielPerf's copies
  # are newer (markers on top of the world, markers alone), so its line goes before WeirdUtils'. Everything else
  # WeirdUtils does (tracking, cursor, PNG, logs, heal text fix) runs beside it.
  $dpAt, $wuAt = -1, -1
  for ($i = 0; $i -lt $lines.Count; $i++) {
    $t = ($lines[$i].Trim() -replace '/', '\').ToLower()
    if ($t -eq "dll\ducielperf.dll" -and $dpAt -lt 0) { $dpAt = $i }
    if ($t -eq "weirdutils_noperf.dll" -and $wuAt -lt 0) { $wuAt = $i }
  }
  if ($dpAt -ge 0 -and $wuAt -ge 0 -and $wuAt -lt $dpAt) {
    if ($Check) {
      "  WeirdUtils loads before DucielPerf: its line would move after DucielPerf's (DucielPerf runs the shared parts)."
    } else {
      $wl = $lines[$wuAt]
      $lines.RemoveAt($wuAt)
      $lines.Insert($dpAt, $wl)   # (DucielPerf moved up one when WeirdUtils' line left, so this is right after it)
      $listChanged = $true
      "  WeirdUtils' line moved after DucielPerf's: DucielPerf runs world markers, smart clicking and the transmog fix, WeirdUtils the rest."
    }
  }

  if ($listChanged) {
    $backup = "$list.pfui-backup"
    if (-not (Test-Path $backup)) { Copy-Item $list $backup }
    [IO.File]::WriteAllLines($list, [string[]]$lines.ToArray())
  }
} finally {
  Remove-Item -Recurse -Force $temp -ErrorAction SilentlyContinue
}

# (26 Nov 2026, Lobo / Wolfahrt / the user: everything white a few seconds after login, then #132 inside DXVK's d3d9.dll
# - WoW 0x5A10A0 -> d3d9 +0x2FD4D, memcpy from NULL. DXVK unmaps 32-bit managed textures past d3d9.textureMemory
# (100 MB) and a remap fails. d3d9.textureMemory = 0 never unmaps them (Wolfahrt: no crash since). As the Octo DLL
# Installer 1.6.0 does: only with DXVK's d3d9.dll in the game folder, other lines kept, backup once.)
try {
  $dxvkFix = "d3d9.textureMemory = 0"
  if (Test-Path (Join-Path $GameDir "d3d9.dll")) {
    $conf = Join-Path $GameDir "dxvk.conf"
    $cl = New-Object System.Collections.ArrayList
    if (Test-Path $conf) { foreach ($l in [IO.File]::ReadAllLines($conf)) { [void]$cl.Add($l) } }
    $found, $right = $false, $false
    for ($i = 0; $i -lt $cl.Count; $i++) {
      if ($cl[$i] -match '^\s*d3d9\.textureMemory\s*=\s*(\S*)') {
        if ($found) { $cl[$i] = "# " + $cl[$i]; continue }
        $found = $true
        if ($Matches[1] -eq "0") { $right = $true } else { $cl[$i] = $dxvkFix }
      }
    }
    if (-not $right) {
      if (-not $found) {
        [void]$cl.Add("# (pfUI Octo) keep every texture mapped: stops the white textures + error #132 crash")
        [void]$cl.Add($dxvkFix)
      }
      if ($Check) {
        "  dxvk.conf: would get $dxvkFix (stops the white textures + #132 crash)."
      } else {
        if ((Test-Path $conf) -and -not (Test-Path "$conf.pfui-backup")) { Copy-Item $conf "$conf.pfui-backup" }
        [IO.File]::WriteAllLines($conf, [string[]]$cl.ToArray())
        $changed++
        "  dxvk.conf: $dxvkFix set - stops the white textures followed by error #132 (old file: dxvk.conf.pfui-backup)."
      }
    }
  }
} catch {
  Write-Host ("  dxvk.conf: could not change it ({0})." -f $_.Exception.Message) -ForegroundColor Yellow
}

# (6 Dec 2026, user: "make this install it also") pfUI Octo's raid marks over heads, as the Octo Installer 2.6.0 does:
# the game draws the mark over a head itself (nameplates off) from UI-RaidTargetingIcons.blp, which the Art page can't
# reach. tools\RaidMarks.mpq (made by tools\MakeMarkMpq from the Relics sheet) goes in as Data\patch-!.mpq. Pinned by
# SHA-256 (the same file and hash as the Octo Installer's); a patch-!.mpq that isn't ours is left alone. Deleting it
# gives the game's own marks back. The game reads Data only when it starts.
try {
  $marksSha = "A5651211D20D69267223FA35332966DA827F03147F461BFE9152A981C6695BEA"
  $marksOld = @()   # earlier shipped versions' hashes (replaced without asking)
  $src = Join-Path $PSScriptRoot "RaidMarks.mpq"
  $data = Join-Path $GameDir "Data"
  $dst = Join-Path $data "patch-!.mpq"
  if (-not (Test-Path -LiteralPath $src)) {
    "  Raid marks over heads: tools\RaidMarks.mpq is missing - skipped."
  } elseif ((Get-FileHash -LiteralPath $src -Algorithm SHA256).Hash -ne $marksSha) {
    Write-Host "  Raid marks over heads: tools\RaidMarks.mpq is not the tested file - REFUSED, not put in." -ForegroundColor Yellow
  } elseif (-not (Test-Path -LiteralPath $data)) {
    "  Raid marks over heads: no Data folder in the game folder - skipped."
  } else {
    $have = $null
    if (Test-Path -LiteralPath $dst) { $have = (Get-FileHash -LiteralPath $dst -Algorithm SHA256).Hash }
    if ($have -eq $marksSha) {
      # already in
    } elseif ($have -and ($marksOld -notcontains $have)) {
      Write-Host "  Raid marks over heads: Data\patch-!.mpq is there but isn't ours - left alone." -ForegroundColor Yellow
    } elseif ($Check) {
      "  Raid marks over heads: pfUI Octo's marks (Data\patch-!.mpq) would be put in, so they show without nameplates too."
    } else {
      Copy-Item -LiteralPath $src -Destination $dst -Force
      $changed++
      "  Raid marks over heads: pfUI Octo's marks put in (Data\patch-!.mpq) - the game shows them from its next start. Delete that file to get the game's own marks back."
    }
  }
} catch {
  Write-Host ("  Raid marks over heads: could not put them in ({0})." -f $_.Exception.Message) -ForegroundColor Yellow
}

""
if ($Check) {
  "Check done: nothing was changed."
} elseif ($changed -gt 0 -or $listChanged) {
  "Done. Start the game from OctoLauncher as usual (if it's open, close it and start it again)."
  "If the game won't start: copy the old DLL back from DLL-backups, or restore dlls.txt from dlls.txt.pfui-backup."
} else {
  "Everything is already on these versions - nothing to do."
}
