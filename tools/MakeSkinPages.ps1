# pfUI Octo :: page backgrounds for the window skins (12 Dec 2026)
# User: "where has my background gone for this skin make sure they all have them back hard saved to their skin".
# Each skin's mock-up (docs\src\skin-<key>.png, 1024 x 1024) has a painted page: a texture with the skin's emblem.
# This cuts it out as img\skin-<key>\page.tga (512 x 512): the clean lower part of the page (emblem and texture, under
# the mock-up's cards) at the bottom, the texture beside the emblem stretched over the top where the cards were.
#   powershell -ExecutionPolicy Bypass -File tools\MakeSkinPages.ps1
param([string[]]$Skins = @("alliance", "cartoon", "gothic", "horde", "steampunk"))
Add-Type -AssemblyName System.Drawing
$root = Split-Path -Parent $PSScriptRoot

function Save-Tga($bmp, $path) {
  $w = $bmp.Width; $h = $bmp.Height
  $fs = [IO.File]::Create($path)
  $hd = New-Object byte[] 18
  $hd[2] = 2; $hd[12] = $w % 256; $hd[13] = [math]::Floor($w / 256); $hd[14] = $h % 256; $hd[15] = [math]::Floor($h / 256)
  $hd[16] = 32; $hd[17] = 8
  $fs.Write($hd, 0, 18)
  $row = New-Object byte[] ($w * 4)
  for ($y = $h - 1; $y -ge 0; $y--) {
    for ($x = 0; $x -lt $w; $x++) {
      $c = $bmp.GetPixel($x, $y)
      $row[$x * 4] = $c.B; $row[$x * 4 + 1] = $c.G; $row[$x * 4 + 2] = $c.R; $row[$x * 4 + 3] = 255
    }
    $fs.Write($row, 0, $row.Length)
  }
  $fs.Close()
}

# the page in the mock-ups: x 236..966, y 310..932; the cards end at y 470
$PX1, $PY1, $PX2, $PY2, $CLEAN = 250, 310, 938, 928, 472
foreach ($k in $Skins) {
  $src = Join-Path $root "docs\src\skin-$k.png"
  if (-not (Test-Path $src)) { Write-Host "skip $k (no mock-up)"; continue }
  $img = [Drawing.Image]::FromFile($src)
  $out = New-Object Drawing.Bitmap 512, 512
  $g = [Drawing.Graphics]::FromImage($out)
  $g.InterpolationMode = [Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
  $top = [int](512 * ($CLEAN - $PY1) / ($PY2 - $PY1))
  # the texture left of the emblem, stretched over everything first
  $g.DrawImage($img, (New-Object Drawing.Rectangle 0, 0, 512, ($top + 8)), (New-Object Drawing.Rectangle ($PX1 + 6), ($PY2 - 130), 140, 120), [Drawing.GraphicsUnit]::Pixel)
  # the clean part of the page, emblem and all, underneath
  $g.DrawImage($img, (New-Object Drawing.Rectangle 0, $top, 512, (512 - $top)), (New-Object Drawing.Rectangle $PX1, $CLEAN, ($PX2 - $PX1), ($PY2 - $CLEAN)), [Drawing.GraphicsUnit]::Pixel)
  # no seam: the first 48 rows of the clean part fade in over the stretched texture
  $tex = New-Object Drawing.Bitmap 512, 64
  $gt = [Drawing.Graphics]::FromImage($tex)
  $gt.DrawImage($img, (New-Object Drawing.Rectangle 0, 0, 512, 64), (New-Object Drawing.Rectangle ($PX1 + 6), ($PY2 - 130), 140, 60), [Drawing.GraphicsUnit]::Pixel)
  $gt.Dispose()
  for ($y = 0; $y -lt 48; $y++) {
    $a = $y / 48
    for ($x = 0; $x -lt 512; $x++) {
      $c = $out.GetPixel($x, $top + $y); $d = $tex.GetPixel($x, [math]::Min(63, $y))
      $out.SetPixel($x, $top + $y, [Drawing.Color]::FromArgb(255, [int]($c.R * $a + $d.R * (1 - $a)), [int]($c.G * $a + $d.G * (1 - $a)), [int]($c.B * $a + $d.B * (1 - $a))))
    }
  }
  $tex.Dispose()
  $g.Dispose(); $img.Dispose()
  $dst = Join-Path $root "img\skin-$k\page.tga"
  Save-Tga $out $dst
  $out.Save((Join-Path $env:TEMP "skinpage-$k.png"))
  $out.Dispose()
  Write-Host "wrote $dst"
}
