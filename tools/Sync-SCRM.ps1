# pfUI Octo :: build scrm\ from SuperCleveRoidMacros (20 Nov 2026).
# User: "Can we not just merge the SCRM into this version so it works across all it will fetch over any you had
# and just carry on working". SuperCleveRoidMacros (MIT, DWG / _brain / Torio / yani9o / Avitasia, kept as
# brues' octowow.st copy) is copied into pfUI\scrm, its LICENSE with it, and:
#   - a guard line on top of every Lua file: the copy steps aside when a separate SuperCleveRoidMacros is
#     switched on, or the client has no ClassicAPI 1.15.8+ (it cannot finish loading without it)
#   - its ADDON_LOADED start-ups also run on "pfUI"
#   - it never switches pfUI off (its "missing requirements" path disables its own add-on by name)
#   - no "rename your folder" warning about pfUI's macrotweak (ours stands aside for it)
#   - scrm\scrm.xml in its .toc's load order, its saved variables in pfUI.toc
# Run again to update: .\tools\Sync-SCRM.ps1 [-Src <SuperCleveRoidMacros folder>]
param(
  [string]$Src = "",
  [string]$Repo = "https://octowow.st/git/brues/SuperCleveRoidMacros.git"
)
$ErrorActionPreference = "Stop"
$pfui = Split-Path -Parent $PSScriptRoot
$dst = Join-Path $pfui "scrm"
$tmp = $null
if (-not $Src) {
  $tmp = Join-Path ([IO.Path]::GetTempPath()) ("scrm-" + [Guid]::NewGuid().ToString("N"))
  git clone -q --depth 1 $Repo $tmp
  if ($LASTEXITCODE -ne 0) { throw "git clone $Repo failed" }
  $Src = $tmp
}
$toc = Join-Path $Src "SuperCleveRoidMacros.toc"
if (-not (Test-Path $toc)) { throw "missing $toc" }
$commit = ""
if (Test-Path (Join-Path $Src ".git")) { $commit = (git -C $Src log -1 --format="%h %ad" --date=short) }

if (Test-Path $dst) {
  # keep guard.lua and check.lua (ours), rebuild the rest
  Get-ChildItem $dst | Where-Object { $_.Name -ne "guard.lua" -and $_.Name -ne "check.lua" } | Remove-Item -Recurse -Force
} else {
  New-Item -ItemType Directory -Force $dst | Out-Null
}
$utf8 = New-Object Text.UTF8Encoding($false)
$guard = "if pfUIOctoSCRMSkip then return end -- pfUI Octo: built-in SuperCleveRoidMacros off (see scrm\guard.lua)`r`n"

function Must([string]$text, [string]$old, [string]$new, [string]$file) {
  if (-not $text.Contains($old)) { throw "SuperCleveRoidMacros changed: '$old' not found in $file" }
  return $text.Replace($old, $new)
}
# (24 Nov 2026, Khijazi: Puppeteer's macro bindings missed the unit under the mouse) Puppeteer's hover counts as a
# unit frame mouseover source, and a non-unit tooltip no longer wipes the mouseover while it lasts
$ptHover = @'
  -- (pfUI Octo, 24 Nov 2026) the unit of the Puppeteer frame under the mouse, or nil
  function CleveRoids.PuppeteerHover()
    local PT = _G.Puppeteer
    local f = type(PT) == "table" and PT.MouseoverFrame
    if type(f) ~= "table" or not f.hovered or type(f.GetResolvedUnit) ~= "function" then return nil end
    if type(f.button) == "table" and f.button.IsVisible and not f.button:IsVisible() then return nil end
    local ok, u = pcall(f.GetResolvedUnit, f)
    if ok and type(u) == "string" and u ~= "" and UnitExists(u) then return u end
    return nil
  end

  local function getBest()
'@
$ptBest = @'
    -- (pfUI Octo, 24 Nov 2026, Khijazi) Puppeteer's live hover is a unit frame source (see PuppeteerHover)
    if bestP < 3 then
      local u = CleveRoids.PuppeteerHover and CleveRoids.PuppeteerHover()
      if u then bestP, bestSource, bestUnit = 3, "puppeteer", u end
    end
    return bestSource, bestUnit
'@
# (21 Dec 2026, /startattack report on Discord) AttackTarget() is a toggle and SCRM's own autoAttack flag drifts: the
# real Attack slot is asked first, and the flag survives a change to another live enemy as the swing itself does
$atkHelper = @'
-- pfUI Octo: the real swing state from the bars: true / false, or nil when no Attack action is on any slot
-- (21 Dec 2026). Our own autoAttack flag drifts, and AttackTarget() is a toggle: trusting the flag stopped the
-- swing. Only a slot the game calls an attack action counts - a macro that is merely NAMED Attack always reads
-- "not current". No Attack anywhere is remembered for two seconds (conditions ask often), or until a slot changes.
function CleveRoids.RealAutoAttacking()
    if not IsAttackAction then return nil end
    local slot = CleveRoids._attackSlotScan
    if not (slot and IsAttackAction(slot)) then
        if CleveRoids._attackSlotMiss and GetTime() - CleveRoids._attackSlotMiss < 2 then return nil end
        slot = CleveRoids.GetProxyActionSlot(CleveRoids.Localized.Attack)
        if not (slot and IsAttackAction(slot)) then
            slot = nil
            for i = 1, 120 do
                if IsAttackAction(i) then slot = i break end
            end
        end
        CleveRoids._attackSlotScan = slot
        CleveRoids._attackSlotMiss = not slot and GetTime() or nil
        if not slot then return nil end
    end
    local isCurrent = CleveRoids.Hooks.IsCurrentAction or IsCurrentAction
    return isCurrent(slot) and true or false
end

-- The same, with our flag put right by it; the flag alone when no slot can tell.
function CleveRoids.SyncAutoAttack()
    local real = CleveRoids.RealAutoAttacking()
    if real ~= nil then CleveRoids.CurrentSpell.autoAttack = real end
    return CleveRoids.CurrentSpell.autoAttack
end

function CleveRoids.DeferStopAttack()
'@
$atkOldAction = @'
    -- Ground truth is the real action-bar state, NOT the cached autoAttack flag.
    -- The flag can drift stale-true (e.g. set optimistically after AttackTarget below,
    -- or a target dying without PLAYER_LEAVE_COMBAT firing), which would make us wrongly
    -- believe we're already swinging and skip the attack. Use the ORIGINAL API here:
    -- the overridden global IsCurrentAction just echoes the cached flag for the attack
    -- slot, so it can't detect drift. Fall back to the flag only if the slot is unknown.
    local isAttacking = CleveRoids.CurrentSpell.autoAttack
    local slot = CleveRoids.GetProxyActionSlot(CleveRoids.Localized.Attack)
    if slot then
        isAttacking = CleveRoids.Hooks.IsCurrentAction(slot) and true or false
        CleveRoids.CurrentSpell.autoAttack = isAttacking
    end
'@
$atkOldSlash = @'
    -- Check both event-based flag AND action bar state for reliable detection
    local isAttacking = CleveRoids.CurrentSpell.autoAttack
    if not isAttacking then
        -- Fallback: check action bar state via IsCurrentAction
        local slot = CleveRoids.GetProxyActionSlot(CleveRoids.Localized.Attack)
        if slot and IsCurrentAction(slot) then
            CleveRoids.CurrentSpell.autoAttack = true
            isAttacking = true
        end
    end
'@
$atkNow = '    local isAttacking = CleveRoids.SyncAutoAttack() -- pfUI Octo: the bars know, our flag drifts'
$atkOldTarget = @'
function CleveRoids.Frame:PLAYER_TARGET_CHANGED()
    CleveRoids.CurrentSpell.autoAttack = false
'@
$atkTarget = @'
function CleveRoids.Frame:PLAYER_TARGET_CHANGED()
    -- pfUI Octo: 1.12 goes on swinging at the next live enemy; PLAYER_LEAVE_COMBAT clears it when it really stops
    if not (UnitExists("target") and UnitCanAttack("player", "target") and not CleveRoids.IsUnitDead("target")) then
        CleveRoids.CurrentSpell.autoAttack = false
    end
'@
$atkOldCond = @'
        local slot = CleveRoids.GetProxyActionSlot(CleveRoids.Localized.Attack)
        if slot then
            local isActive = IsCurrentAction(slot)
'@
$atkCond = @'
        local isActive = CleveRoids.RealAutoAttacking() -- pfUI Octo: nil when no Attack is on the bars
        if isActive ~= nil then
'@
function Crlf([string]$t) { return $t.Replace("`r`n", "`n").Replace("`n", "`r`n") }
$patches = @{
  "Console.lua" = @(
    ,@((Crlf $atkOldSlash), $atkNow)
  );
  "Conditionals.lua" = @(
    ,@((Crlf $atkOldCond), (Crlf $atkCond))
  );
  "Utility.lua" = @(
    @("  local function getBest()`r`n", ($ptHover.Replace("`r`n", "`n").Replace("`n", "`r`n") + "`r`n")),
    @("    return bestSource, bestUnit`r`n", ($ptBest.Replace("`r`n", "`n").Replace("`n", "`r`n") + "`r`n"))
  );
  "Extensions\Mouseover\GameTooltip.lua" = @(
    ,@("  if _G.SetMouseoverUnit then`r`n    CleveRoids.__mo.selfTriggered = true",
      "  if _G.SetMouseoverUnit and not (CleveRoids.PuppeteerHover and CleveRoids.PuppeteerHover()) then -- pfUI Octo: Puppeteer (Khijazi)`r`n    CleveRoids.__mo.selfTriggered = true")
  );
  "Core.lua" = @(
    @('if arg1 ~= "SuperCleveRoidMacros" then return end',
      'if arg1 ~= "SuperCleveRoidMacros" and not (pfUIOctoSCRM and arg1 == "pfUI") then return end -- pfUI Octo: built in'),
    @("function CleveRoids.DeferStopAttack()", (Crlf $atkHelper)),
    @((Crlf $atkOldAction), $atkNow),
    @((Crlf $atkOldTarget), (Crlf $atkTarget)),
    @("function CleveRoids.Frame:ACTIONBAR_SLOT_CHANGED()`r`n",
      "function CleveRoids.Frame:ACTIONBAR_SLOT_CHANGED()`r`n    CleveRoids._attackSlotScan, CleveRoids._attackSlotMiss = nil, nil -- pfUI Octo: see RealAutoAttacking`r`n"),
    @('pcall(DisableAddOn, addonName)',
      'if not pfUIOctoSCRM then pcall(DisableAddOn, addonName) end -- pfUI Octo: never switch pfUI off'),
    @('if addon == "CleveRoidMacros" or addon == "SuperCleveRoidMacros" then',
      'if addon == "CleveRoidMacros" or addon == "SuperCleveRoidMacros" or (pfUIOctoSCRM and addon == "pfUI") then -- pfUI Octo'),
    # (3 Dec 2026, Bezz: "[mod:shift,@cursor] Rain of Fire; Shadowburn" always cast Shadowburn) CleverMacro's @cursor
    # became the unit "cursor", which never exists, so the whole block failed; it means SCRM's [cursor] modifier
    @('        conditionals.target = string.sub(target, 2)',
      '        if string.lower(target) == "@cursor" then conditionals.cursor = true else conditionals.target = string.sub(target, 2) end -- pfUI Octo: CleverMacro''s @cursor = [cursor] (Bezz)'),
    # (6 Dec 2026, user: "FOCUS IS STILL DROPPING AFTER MY FIRST ONE") its /focus wrapper wiped the focus frame's unit
    # whenever pfUI set no unitname - always, with ClassicAPI / SuperWoW - so the frame vanished until a /reload
    @('pfUI.uf.focus.label = found_label', 'if found_label then pfUI.uf.focus.label = found_label end -- pfUI Octo'),
    @('pfUI.uf.focus.id = found_id', 'if found_label then pfUI.uf.focus.id = found_id end -- pfUI Octo'),
    @('pfUI.uf.focus.label = nil', '-- pfUI Octo: keeps pfUI''s own focus (label)'),
    @('pfUI.uf.focus.id = nil', '-- pfUI Octo: keeps pfUI''s own focus (id)')
  );
  "Init.lua" = @(
    ,@('and not IsAddOnLoaded("SuperCleveRoidMacros") then',
      'and not IsAddOnLoaded("SuperCleveRoidMacros") and not pfUIOctoSCRM then -- pfUI Octo: built in, macrotweak stands aside')
  )
}
# (24 Dec 2026) raid speed: see docs\claude\history.md
$n = "`r`n"
$speed = @{
  "Core.lua" = @(
    @(('function CleveRoids.QueueActionUpdate()'+$n+''), ('-- pfUI Octo (24 Dec 2026): something about ANOTHER unit changed: the icons follow at the normal refresh rate.'+$n+'-- Queued like your own events it bypassed that rate, so in a raid every macro was tested again on every frame.'+$n+'function CleveRoids.QueueSoftUpdate()'+$n+'    if CleveRoidMacros.realtime == 0 then'+$n+'        CleveRoids.isActionUpdateSoft = true'+$n+'    end'+$n+'end'+$n+''+$n+'function CleveRoids.QueueActionUpdate()'+$n+'')),
    @(('        if CR.isActionUpdateQueued then'+$n+'            CR.TestForAllActiveActions()'+$n+''), ('        if CR.isActionUpdateQueued or CR.isActionUpdateSoft then -- pfUI Octo: see QueueSoftUpdate'+$n+'            CR.isActionUpdateSoft = nil'+$n+'            CR.TestForAllActiveActions()'+$n+'')),
    @(('            CleveRoids.lastUnitAuraUpdate = now'+$n+'            CleveRoids.QueueActionUpdate()'+$n+''), ('            CleveRoids.lastUnitAuraUpdate = now'+$n+'            if arg1 == "player" or arg1 == CleveRoids.GetGUID("player") then CleveRoids.QueueActionUpdate() else CleveRoids.QueueSoftUpdate() end -- pfUI Octo'+$n+'')),
    @(('            CleveRoids.lastUnitHealthUpdate = now'+$n+'            CleveRoids.QueueActionUpdate()'+$n+''), ('            CleveRoids.lastUnitHealthUpdate = now'+$n+'            CleveRoids.QueueSoftUpdate() -- pfUI Octo'+$n+'')),
    @(('            CleveRoids.lastUnitPowerUpdate = now'+$n+'            CleveRoids.QueueActionUpdate()'+$n+''), ('            CleveRoids.lastUnitPowerUpdate = now'+$n+'            CleveRoids.QueueSoftUpdate() -- pfUI Octo'+$n+'')),
    @(('        CleveRoids.QueueActionUpdate()'+$n+'    end'+$n+'end'+$n+''+$n+'-- Nampower SPELL_CAST_EVENT handler for reliable channel tracking'+$n+''), ('        -- pfUI Octo: your own and your target''s casts at once, everyone else''s at the refresh rate'+$n+'        if caster == CleveRoids.GetGUID("player") or caster == CleveRoids.GetGUID("target") then CleveRoids.QueueActionUpdate() else CleveRoids.QueueSoftUpdate() end'+$n+'    end'+$n+'end'+$n+''+$n+'-- Nampower SPELL_CAST_EVENT handler for reliable channel tracking'+$n+''))
  );
  "Utility.lua" = @(
    @(('    -- Skip the remaining miss/debuff work if pfUI enhanced tracking is active'+$n+'    if lib.hasPfUIEnhanced then return end'+$n+''+$n+'    local spellId = arg2'+$n+'    local casterGuid = arg3'+$n+''), ('    -- Skip the remaining miss/debuff work if pfUI enhanced tracking is active'+$n+'    if lib.hasPfUIEnhanced then return end'+$n+'    -- pfUI Octo: the rest is about your own casts (someone else''s miss was even noted as yours)'+$n+'    if arg3 ~= CleveRoids.GetGUID("player") then return end'+$n+''+$n+'    local spellId = arg2'+$n+'    local casterGuid = arg3'+$n+'')),
    @(('      lib.allAuraCasts[targetGuid][spellName][casterGuid] = {'+$n+'        startTime = now,'+$n+'        duration = duration,'+$n+'        rank = rankNum,'+$n+'      }'+$n+''), ('      -- pfUI Octo: the entry is used again, not made new on every refresh'+$n+'      local by = casterGuid or "unknown"'+$n+'      local a = lib.allAuraCasts[targetGuid][spellName][by]'+$n+'      if not a then a = {} lib.allAuraCasts[targetGuid][spellName][by] = a end'+$n+'      a.startTime, a.duration, a.rank = now, duration, rankNum'+$n+'')),
    @(('    if not playerGUID then return end'+$n+''+$n+'    -- Determine current target GUID'+$n+''), ('    if not playerGUID then return end'+$n+'    -- pfUI Octo: everything below is about your swings or swings at you'+$n+'    if not isPlayerAttacker and targetGuid ~= playerGUID then return end'+$n+''+$n+'    -- Determine current target GUID'+$n+'')),
    @(('immunityFrame:RegisterEvent("RAW_COMBATLOG")'+$n+''), ('-- pfUI Octo: no RAW_COMBATLOG here, CleveRoidsUnifiedCombatLogFrame already hands both parsers each line (it was read twice)'+$n+'')),
    @(('    local lowerMsg = lower(msg)'+$n+''), ('    -- pfUI Octo: most lines hold none of the four words: no lower-case copy of those'+$n+'    if not (find(msg, "odge") or find(msg, "arry") or find(msg, "lock") or find(msg, "esist")) then return end'+$n+'    local lowerMsg = lower(msg)'+$n+''))
  );
  "Conditionals.lua" = @(
    ,@(('        if spellName then'+$n+'            CleveRoids.DebugChanged("AuraTrack_" .. tostring(spellId) .. "_"'), ('        if spellName and CleveRoids.debug then -- pfUI Octo: no debug text built for nothing'+$n+'            CleveRoids.DebugChanged("AuraTrack_" .. tostring(spellId) .. "_"'))
  );
}
foreach ($k in $speed.Keys) { $patches[$k] = @($patches[$k]) + $speed[$k] }
# (28 Dec 2026, Clank: past the buff cap "sometimes it judges but not re seal") a seal without an aura slot is forgotten
# when Judgement uses it up or another seal replaces it
$sealHelper = @'
-- pfUI Octo (28 Dec 2026, Clank: "sometimes it judges but not re seal" at the buff cap): a seal past the 32 slots has no
-- slot, so nothing tells when it goes. Judgement uses it up and a new seal replaces the old one: forgotten here, else
-- [nomybuff:"Seal of ..."] stays false for the seal's whole 30 seconds. except: the seal just cast.
function CleveRoids.IsSeal(id) -- (Seal of the Dawn is a trinket)
    local name = id and C_Spell.GetSpellName(id) or ""
    return string.find(name, "^Seal of ") and name ~= "Seal of the Dawn"
end
function CleveRoids.DropOverflowSeals(except)
    local gone
    for id in pairs(CleveRoids.OverflowBuffs) do
        if id ~= except and CleveRoids.IsSeal(id) then
            CleveRoids.OverflowBuffs[id] = nil
            gone = true
        end
    end
    if gone and CleveRoids.QueueActionUpdate then CleveRoids.QueueActionUpdate() end
end

'@
$patches["Conditionals.lua"] = @($patches["Conditionals.lua"]) + @(
  @("-- Process AURA_CAST events for cap status tracking$n", ((Crlf $sealHelper) + $n + "-- Process AURA_CAST events for cap status tracking$n")),
  @("    if not auraCapStatus then return end$n$n    local now = GetTime()$n    CleveRoids.AuraCapStatus.playerLastUpdate = now$n",
    "    if not auraCapStatus then return end$n$n    -- pfUI Octo: a new seal takes the place of the old one$n    if next(CleveRoids.OverflowBuffs) and CleveRoids.IsSeal(spellId) then CleveRoids.DropOverflowSeals(spellId) end$n$n    local now = GetTime()$n    CleveRoids.AuraCapStatus.playerLastUpdate = now$n"),
  @("            this:RegisterEvent(`"AURA_CAST_ON_OTHER`")$n",
    "            this:RegisterEvent(`"AURA_CAST_ON_OTHER`")$n            -- pfUI Octo: your Judgement uses up the seal (see DropOverflowSeals); only paladins listen$n            local _, class = UnitClass(`"player`")$n            if class == `"PALADIN`" then this:RegisterEvent(`"SPELL_GO_SELF`") end$n"),
  @("    elseif event == `"AURA_CAST_ON_OTHER`" then$n        OnAuraCastOther(",
    "    elseif event == `"SPELL_GO_SELF`" then$n        if arg2 == 20271 and next(CleveRoids.OverflowBuffs) then CleveRoids.DropOverflowSeals() end$n$n    elseif event == `"AURA_CAST_ON_OTHER`" then$n        OnAuraCastOther(")
)

$load = New-Object System.Collections.ArrayList
foreach ($line in [IO.File]::ReadAllLines($toc)) {
  $l = $line.Trim()
  if ($l -eq "" -or $l.StartsWith("#")) { continue }
  $from = Join-Path $Src $l
  if (-not (Test-Path $from)) { throw "the .toc lists $l, not found" }
  $to = Join-Path $dst $l
  New-Item -ItemType Directory -Force (Split-Path -Parent $to) | Out-Null
  $t = [IO.File]::ReadAllText($from)
  if ($t.Length -gt 0 -and $t[0] -eq [char]0xFEFF) { $t = $t.Substring(1) }
  $name = Split-Path -Leaf $l
  # (24 Nov 2026) patches keyed by the .toc path, so files in sub-folders can be patched too
  if ($patches.ContainsKey($l)) {
    foreach ($p in $patches[$l]) { $t = Must $t $p[0] $p[1] $l }
  }
  [IO.File]::WriteAllText($to, $guard + $t, $utf8)
  [void]$load.Add($l)
}
Copy-Item (Join-Path $Src "LICENSE") (Join-Path $dst "LICENSE-SuperCleveRoidMacros")

# scrm.xml: our guard, then its files in its own order
$xml = New-Object Text.StringBuilder
[void]$xml.Append("<Ui xmlns=`"http://www.blizzard.com/wow/ui/`">`r`n")
[void]$xml.Append("  <!-- pfUI Octo: SuperCleveRoidMacros built in, made by tools\Sync-SCRM.ps1" + $(if ($commit) { " from $commit" } else { "" }) + " -->`r`n")
[void]$xml.Append("  <Script file=`"guard.lua`"/>`r`n")
foreach ($l in $load) { [void]$xml.Append("  <Script file=`"$l`"/>`r`n") }
# (20 Nov 2026) last: check it all loaded, else switch it off and say why (check.lua)
[void]$xml.Append("  <Script file=`"check.lua`"/>`r`n")
[void]$xml.Append("</Ui>`r`n")
[IO.File]::WriteAllText((Join-Path $dst "scrm.xml"), $xml.ToString(), $utf8)

# its saved variables in pfUI.toc (account-wide, as in its own .toc)
$sv = ""
foreach ($line in [IO.File]::ReadAllLines($toc)) {
  if ($line -match '^##\s*SavedVariables:\s*(.+)$') { $sv = $Matches[1].Trim() }
}
$ptoc = Join-Path $pfui "pfUI.toc"
$lines = [IO.File]::ReadAllLines($ptoc)
$out = New-Object System.Collections.ArrayList
$hasXml = $false
foreach ($line in $lines) {
  if ($line -match '^## SavedVariables:') {
    $have = ($line -replace '^## SavedVariables:\s*', '') -split '\s*,\s*'
    foreach ($v in ($sv -split '\s*,\s*')) { if ($v -and ($have -notcontains $v)) { $line += ", $v" } }
  }
  if ($line.Trim() -eq "scrm\scrm.xml") { $hasXml = $true }
  [void]$out.Add($line)
}
if (-not $hasXml) { [void]$out.Add("scrm\scrm.xml") }
[IO.File]::WriteAllText($ptoc, (($out -join "`r`n") + "`r`n"), $utf8)

if ($tmp) { Remove-Item -Recurse -Force $tmp }
# (24 Dec 2026) what players read in these files says UpsiUI (tools\Rebrand.pl: texts only)
$perl = (Get-Command perl -ErrorAction SilentlyContinue).Source
if (-not $perl) { $perl = "C:\Program Files\Git\usr\bin\perl.exe" }
& $perl (Join-Path $PSScriptRoot "Rebrand.pl") apply @(Get-ChildItem -Recurse -Filter *.lua (Join-Path $PSScriptRoot "..\scrm") | Where-Object { $_.FullName -notmatch '\\db\\' } | ForEach-Object { $_.FullName })
if ($LASTEXITCODE -ne 0) { throw "Rebrand.pl failed" }
# (24 Dec 2026) paths and add-on name for either folder name (folder.lua), then the second .toc
Push-Location (Join-Path $PSScriptRoot "..")
try {
  & $perl (Join-Path $PSScriptRoot "Folder.pl") @(Get-ChildItem -Recurse -Filter *.lua (Join-Path $PSScriptRoot "..\scrm") | Where-Object { $_.FullName -notmatch '\\db\\' } | ForEach-Object { $_.FullName })
  if ($LASTEXITCODE -ne 0) { throw "Folder.pl failed" }
  & $perl (Join-Path $PSScriptRoot "MakeToc.pl")
  if ($LASTEXITCODE -ne 0) { throw "MakeToc.pl failed" }
  # (24 Dec 2026) our own changes beyond the lines above (leaks, debug texts, the re-index in a fight). After an edit in
  # scrm\: sync into a scratch copy without this step, then git diff --no-index from there to ours is the new scrm.patch
  & $perl (Join-Path $PSScriptRoot "OwnRank.pl") patch "tools/scrm.patch"
  if ($LASTEXITCODE -ne 0) { throw "scrm.patch does not fit" }
} finally { Pop-Location }
"scrm\ built: " + $load.Count + " files" + $(if ($commit) { " ($commit)" } else { "" })
