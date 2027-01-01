if UpsiUI_Skip then return end pfUI:RegisterModule("procwatch", "vanilla:tbc", function ()
  -- UpsiUI :: Proc check (1 Jan 2027, Ire on Discord: "an addon that can figure out the approximate internal cool down
  -- of the proc is on this axe"; Naghai's manual way - afk on a dummy, count, work out the PPM - done for you).
  -- You press Watch and attack a dummy; it finds the buffs your weapon procs (the ones that keep coming back while you
  -- hit) and, per proc, shows: how many times it fired, procs per minute, and the SHORTEST gap between two procs, which
  -- is about the internal cooldown (a proc cannot fire again until the cooldown is over).
  --
  -- HIT PROCS too (1 Jan 2027, Ire: a "Decapitate" axe proc): some weapon procs leave no buff - they just deal damage.
  -- While watching we also read your OWN spell damage from the combat log and count any spell that is NOT in your
  -- spellbook (the same test the combat text uses for weapon / item "damage procs"). Language-independent: the source is
  -- nampower's events, or ClassicAPI's combat log, both by GUID - never parsed chat text.
  --
  -- LIGHT ON MEMORY (user rule 1 Jan 2027): the numbers are kept as they come in - a count, the first and last time,
  -- and the running shortest gap - never a list of every proc, so an hour's afk costs the same as a minute. Nothing is
  -- built or watched until you open it, and the watch loop only runs while you are watching.
  local PW = { watching = false, procs = {}, order = {}, up = {}, seen = {}, attack = 0, since = 0, last = 0 }
  pfUI.procwatch = PW
  local now = GetTime
  local floor, min, format = math.floor, math.min, string.format

  -- common buffs that are not a weapon proc: keep the list out of the way (the proc is the one with the high count)
  PW.IGNORE = {
    ["Food"] = true, ["Drink"] = true, ["Refreshment"] = true, ["Well Fed"] = true, ["Food & Drink"] = true,
  }

  -- ---------------------------------------------------------------- reading your buffs (light: one reused list)
  local curList = {}
  local tipscan
  function PW.ReadBuffs()
    -- reuse curList; n says how many are filled this pass
    local n = 0
    local ua = C_UnitAuras and C_UnitAuras.UnitAura
    if ua then
      for i = 1, 40 do
        local ok, name, tex = pcall(ua, "player", i, "HELPFUL")
        if not ok then n = -1 break end
        if not name then break end
        n = n + 1
        curList[n] = curList[n] or {}
        curList[n].name, curList[n].icon = name, tex
      end
      if n >= 0 then curList.n = n return curList end
      n = 0
    end
    if GetPlayerBuff then
      for i = 0, 31 do
        local id = GetPlayerBuff(i, "HELPFUL")
        if type(id) ~= "number" or id < 0 then break end
        local tex = GetPlayerBuffTexture and GetPlayerBuffTexture(id)
        local name
        tipscan = tipscan or (pfUI.api and pfUI.api.libtipscan and pfUI.api.libtipscan:GetScanner("procwatch"))
        if tipscan and tipscan.SetPlayerBuff then tipscan:SetPlayerBuff(id) name = tipscan:Line(1) end
        if name then
          n = n + 1
          curList[n] = curList[n] or {}
          curList[n].name, curList[n].icon = name, tex
        end
      end
    end
    curList.n = n
    return curList
  end
  PW.buffsrc = PW.ReadBuffs -- tests swap this for a fake set

  -- ---------------------------------------------------------------- the maths (running numbers only, no per-fire list)
  local mod = math.mod
  local CAP = 24 -- most procs tracked at once; a weapon has one or two, this is only a guard
  -- everything about a proc, kept as it comes in: fires, the gaps (shortest ~ ICD, longest, the sum for an average),
  -- and for a damage proc the amounts (total, biggest, smallest, crits, last) - never a list, so an hour costs the
  -- same as a minute.
  function PW.Fire(key, name, icon, kind, t, amount, crit)
    t = t or now()
    local p = PW.procs[key]
    if not p then
      if table.getn(PW.order) >= CAP then return end
      p = { name = name, icon = icon, kind = kind, n = 0, first = t, last = nil,
            gap = nil, maxgap = nil, gapsum = 0, gapn = 0,
            hits = 0, dmg = 0, dmgmax = nil, dmgmin = nil, maxcrit = false, crits = 0, lastdmg = nil, lastcrit = false }
      PW.procs[key] = p
      table.insert(PW.order, key)
    end
    if p.last then
      local g = t - p.last
      -- a gap under the swing floor is the same hit counted twice, not the cooldown: left out of every gap number
      if g >= 0.1 then
        if not p.gap or g < p.gap then p.gap = g end
        if not p.maxgap or g > p.maxgap then p.maxgap = g end
        p.gapsum = p.gapsum + g
        p.gapn = p.gapn + 1
      end
    end
    p.n = p.n + 1
    p.last = t
    if amount then
      p.hits = p.hits + 1
      p.dmg = p.dmg + amount
      if not p.dmgmax or amount > p.dmgmax then p.dmgmax = amount p.maxcrit = crit and true or false end
      if not p.dmgmin or amount < p.dmgmin then p.dmgmin = amount end
      if crit then p.crits = p.crits + 1 end
      p.lastdmg, p.lastcrit = amount, crit and true or false
    end
  end

  -- one look at your buffs: a buff that is up now and was not up last time = one proc
  function PW.Scan(t)
    t = t or now()
    local cur = PW.buffsrc()
    local seen = PW.seen
    for k in pairs(seen) do seen[k] = nil end
    for i = 1, (cur.n or 0) do
      local b = cur[i]
      if b and b.name then
        seen[b.name] = true
        if not PW.up[b.name] and not PW.IGNORE[b.name] then PW.Fire(b.name, b.name, b.icon, "buff", t) end
      end
    end
    for k in pairs(PW.up) do if not seen[k] then PW.up[k] = nil end end
    for k in pairs(seen) do PW.up[k] = true end
  end

  -- what to show for one proc: fires, procs-per-minute, the gaps and (for a damage proc) the damage numbers
  function PW.Stat(key)
    local p = PW.procs[key]
    if not p then return end
    local ppm = (PW.attack > 0) and (p.n / (PW.attack / 60)) or nil
    local hits = p.hits or 0
    local avg = hits > 0 and (p.dmg / hits) or nil
    local critrate = hits > 0 and (p.crits / hits) or nil
    local avggap = (p.gapn and p.gapn > 0) and (p.gapsum / p.gapn) or nil
    return { name = p.name, icon = p.icon, kind = p.kind, n = p.n, ppm = ppm, icd = p.gap,
      maxgap = p.maxgap, avggap = avggap,
      hits = hits, dmg = p.dmg or 0, avg = avg, max = p.dmgmax, min = p.dmgmin, maxcrit = p.maxcrit,
      crits = p.crits or 0, critrate = critrate, last = p.lastdmg, lastcrit = p.lastcrit,
      span = (p.last and p.first) and (p.last - p.first) or 0 }
  end

  -- EVERYTHING about a proc, as label / value pairs (1 Jan 2027, user: "it should show everything about the proc! all
  -- info"). Labels are plain English (translated when drawn); values are numbers only (digits, %, s), so no value ever
  -- needs a translation. The damage lines are there only for a damage proc (a buff proc deals no damage we can read).
  local function dps(v) return v and format("%d", floor(v + 0.5)) or "-" end
  function PW.Detail(key)
    local s = PW.Stat(key)
    if not s then return {} end
    local out = {}
    local function add(l, v) table.insert(out, { l = l, v = v }) end
    add("Fires", format("%d", s.n))
    add("Procs per minute", s.ppm and format("%.1f", s.ppm) or "-")
    add("Internal cooldown", s.icd and format("%.1fs", s.icd) or "-")
    add("Longest gap", s.maxgap and format("%.1fs", s.maxgap) or "-")
    add("Average gap", s.avggap and format("%.1fs", s.avggap) or "-")
    if s.hits > 0 then
      add("Total damage", dps(s.dmg))
      add("Average hit", dps(s.avg))
      add("Biggest hit", s.max and format("%d", s.max) or "-")
      add("Smallest hit", s.min and format("%d", s.min) or "-")
      add("Crit rate", s.critrate and format("%d%% (%d/%d)", floor(s.critrate * 100 + 0.5), s.crits, s.hits) or "-")
      add("Last hit", s.last and format("%d", s.last) or "-")
    end
    add("In combat", format("%ds", floor(PW.attack + 0.5)))
    return out
  end

  -- a short plain-words read of the internal cooldown
  -- fixed lines only (the gap number shows in the row's cooldown column), so every language is a plain translation
  function PW.Says(key)
    local p = PW.procs[key]
    if not p then return "" end
    if p.n < 3 then return "Keep attacking - need a few more procs." end
    if not p.gap then return "Not enough yet to tell." end
    if p.gap < 1 then return "Fires almost every hit - little or no cooldown." end
    return "The shortest gap below is about the internal cooldown."
  end

  function PW.Reset()
    for k in pairs(PW.procs) do PW.procs[k] = nil end
    for k in pairs(PW.up) do PW.up[k] = nil end
    local o = PW.order
    for i = table.getn(o), 1, -1 do o[i] = nil end
    if table.setn then table.setn(o, 0) end
    PW.attack, PW.since, PW.last, PW.selected = 0, now(), now(), nil
  end

  -- sorted keys, most fires first (built on demand for the window, small list)
  function PW.Ranked(out)
    out = out or {}
    local o = out
    for i = table.getn(o), 1, -1 do o[i] = nil end
    for i = 1, table.getn(PW.order) do o[i] = PW.order[i] end
    table.sort(o, function(a, b) return (PW.procs[a].n or 0) > (PW.procs[b].n or 0) end)
    return o
  end

  -- ---------------------------------------------------------------- hit procs (a damage proc, no buff)
  -- The spells you already know (read once when you press Watch): a proc is a spell of YOURS you do NOT know.
  PW.book, PW.bookSize = {}, 0
  PW.HITIGNORE = {   -- your normal white / ranged / thrown attacks, never a proc
    ["Auto Shot"] = true, ["Shoot"] = true, ["Shoot Bow"] = true, ["Shoot Gun"] = true, ["Shoot Crossbow"] = true,
    ["Throw"] = true, ["Attack"] = true, ["Melee"] = true, ["Auto Attack"] = true,
  }
  function PW.ReadBook()
    local book, n = {}, 0
    local bt = rawget(_G, "BOOKTYPE_SPELL") or "spell"
    local i = 1
    while i <= 1024 do
      local ok, name = pcall(GetSpellName, i, bt)
      if not ok or not name then break end
      book[name] = true
      n = n + 1
      i = i + 1
    end
    PW.book, PW.bookSize = book, n
  end

  -- spell name + icon from its id (cached; light)
  local spellCache, nCache = {}, 0
  local function SpellName(id)
    id = tonumber(id)
    if not id or id == 0 then return nil end
    local c = spellCache[id]
    if c then return c[1], c[2] end
    local name, icon
    if SpellInfo then local ok, nm, _, tx = pcall(SpellInfo, id) if ok then name, icon = nm, tx end end
    if not name and GetSpellNameAndRankForId then local ok, nm = pcall(GetSpellNameAndRankForId, id) if ok then name = nm end end
    if not icon and C_Spell and C_Spell.GetSpellTexture then local ok, tx = pcall(C_Spell.GetSpellTexture, id) if ok then icon = tx end end
    if nCache >= 1000 then spellCache, nCache = {}, 0 end
    spellCache[id] = { name, icon }
    nCache = nCache + 1
    return name, icon
  end
  PW.SpellName = SpellName

  -- one of your spell-damage hits: count it as a proc when the spell is not one of yours (and the book is read)
  function PW.HitProc(name, icon, t, amount, crit)
    if not name then return end
    if PW.bookSize <= 0 or PW.book[name] then return end   -- your own ability, or the book is not read yet
    if PW.HITIGNORE[name] then return end
    PW.Fire("hit:" .. name, name, icon, "hit", t, amount, crit)
  end

  -- the player's GUID (only needed for the ClassicAPI path): SuperWoW returns it from UnitExists, else UnitGUID
  local function PlayerGUID()
    local ok, _, g = pcall(UnitExists, "player")
    if ok and type(g) == "string" then return g end
    if UnitGUID then local ok2, g2 = pcall(UnitGUID, "player") if ok2 and g2 then return g2 end end
    return nil
  end

  -- combat-log source, set up once the first time you Watch. nampower if it is here (OctoWoW), else ClassicAPI's log.
  -- Each handler does nothing unless you are watching, so it costs a single boolean check the rest of the time.
  local hits
  local function SetupHits()
    if hits then return end
    hits = CreateFrame("Frame")
    if rawget(_G, "GetNampowerVersion") then
      -- nampower SPELL_DAMAGE_EVENT_SELF: arg1 target, arg2 caster (you), arg3 spellId
      hits:RegisterEvent("SPELL_DAMAGE_EVENT_SELF")
      hits:SetScript("OnEvent", function()
        if not PW.watching then return end
        if arg1 and PW.me and arg1 == PW.me then return end   -- damage on yourself, not an outgoing proc
        -- arg4 amount, arg6 hitInfo (bit 0x2 = crit)
        local name, icon = SpellName(arg3)
        local hit = tonumber(arg6) or 0
        PW.HitProc(name, icon, nil, tonumber(arg4), mod(floor(hit / 2), 2) == 1)
      end)
    elseif type(rawget(_G, "CombatLogGetCurrentEventInfo")) == "function" then
      -- ClassicAPI retail-layout log: a12 spellId, a13 spellName, sourceGUID must be you
      hits:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
      hits:SetScript("OnEvent", function()
        if not PW.watching or not PW.me then return end
        -- a12 spellId, a13 spellName, a15 amount, a21 critical (retail layout, as the combat text reads it)
        local _, sub, _, sG, _, _, _, dG, _, _, _, a12, a13, _, a15, _, _, _, _, _, a21 = _G.CombatLogGetCurrentEventInfo()
        if not sub or sG ~= PW.me then return end
        if sub == "SPELL_DAMAGE" or sub == "RANGE_DAMAGE" or sub == "SPELL_PERIODIC_DAMAGE" then
          if dG and dG == PW.me then return end
          local _, icon = SpellName(a12)
          PW.HitProc(a13 or SpellName(a12), icon, nil, tonumber(a15), a21 and true or false)
        end
      end)
    end
  end
  PW.SetupHits = SetupHits

  -- ---------------------------------------------------------------- watching (the only time anything runs)
  local ticker
  function PW.Start()
    PW.Reset()
    PW.ReadBook()       -- so we can tell your own abilities from a damage proc
    PW.me = PlayerGUID()
    SetupHits()
    PW.watching = true
    if not ticker then
      ticker = CreateFrame("Frame")
      ticker.acc = 0
      ticker:SetScript("OnUpdate", function()
        if not PW.watching then return end
        local t = now()
        ticker.acc = ticker.acc + (arg1 or 0)
        -- count the seconds you are actually in a fight, for procs-per-minute
        if UnitAffectingCombat and UnitAffectingCombat("player") then PW.attack = PW.attack + (arg1 or 0) end
        if ticker.acc >= 0.2 then ticker.acc = 0 PW.Scan(t) if PW.OnChange then PW.OnChange() end end
      end)
    end
    if PW.OnChange then PW.OnChange() end
  end
  function PW.Stop()
    PW.watching = false
    if PW.OnChange then PW.OnChange() end
  end

  -- ---------------------------------------------------------------- the window (built the first time you open it)
  local win
  local rows = {}
  local DETAIL = {}   -- pool of { l = label, v = value } font strings for the detail panel
  local ranked = {}
  local function num(v, f) return v and format(f, v) or "-" end

  local function Build()
    if win then return win end
    win = CreateFrame("Frame", "UpsiProcCheck", UIParent)
    win:SetWidth(300) win:SetHeight(440)
    win:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    win:SetFrameStrata("DIALOG")
    win:EnableMouse(true) win:SetMovable(true)
    if win.RegisterForDrag then win:RegisterForDrag("LeftButton") end
    win:SetScript("OnMouseDown", function() if win.StartMoving then win:StartMoving() end end)
    win:SetScript("OnMouseUp", function() if win.StopMovingOrSizing then win:StopMovingOrSizing() end end)
    if CreateBackdrop then CreateBackdrop(win) end
    if CreateBackdropShadow then CreateBackdropShadow(win) end

    win.title = win:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    win.title:SetPoint("TOPLEFT", win, "TOPLEFT", 10, -9)
    win.title:SetText("Proc check")

    win.close = CreateFrame("Button", nil, win, "UIPanelCloseButton")
    win.close:SetPoint("TOPRIGHT", win, "TOPRIGHT", -4, -4)
    win.close:SetScript("OnClick", function() win:Hide() end)

    win.note = win:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    win.note:SetPoint("TOPLEFT", win, "TOPLEFT", 10, -28)
    win.note:SetPoint("RIGHT", win, "RIGHT", -10, 0)
    win.note:SetJustifyH("LEFT")
    win.note:SetText("Press Watch, then attack a level 60 dummy for a few minutes. Buff procs and damage procs (like Decapitate) both show.")

    win.watch = CreateFrame("Button", nil, win, "UIPanelButtonTemplate")
    win.watch:SetWidth(90) win.watch:SetHeight(22)
    win.watch:SetPoint("TOPLEFT", win, "TOPLEFT", 10, -64)
    win.watch:SetText("Watch")
    win.watch:SetScript("OnClick", function() if PW.watching then PW.Stop() else PW.Start() end end)

    win.reset = CreateFrame("Button", nil, win, "UIPanelButtonTemplate")
    win.reset:SetWidth(70) win.reset:SetHeight(22)
    win.reset:SetPoint("LEFT", win.watch, "RIGHT", 6, 0)
    win.reset:SetText("Reset")
    win.reset:SetScript("OnClick", function() PW.Reset() if PW.OnChange then PW.OnChange() end end)

    win.head = win:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    win.head:SetPoint("TOPLEFT", win, "TOPLEFT", 12, -94)
    win.head:SetText("Proc - fires - per min - ~ cooldown")
    win.head:SetTextColor(.8, .8, .8)

    -- the procs found: click one to see everything about it below
    win.list = CreateFrame("Frame", nil, win)
    win.list:SetPoint("TOPLEFT", win, "TOPLEFT", 10, -110)
    win.list:SetWidth(280) win.list:SetHeight(5 * 18)

    -- the detail panel: the selected proc's name, then ALL its numbers (user: "show everything about the proc!")
    win.detail = CreateFrame("Frame", nil, win)
    win.detail:SetPoint("TOPLEFT", win.list, "BOTTOMLEFT", 0, -6)
    win.detail:SetPoint("BOTTOMRIGHT", win, "BOTTOMRIGHT", -10, 28)
    win.dhead = win.detail:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    win.dhead:SetPoint("TOPLEFT", win.detail, "TOPLEFT", 2, 0)
    win.dhead:SetText("")

    win.tip = win:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    win.tip:SetPoint("BOTTOMLEFT", win, "BOTTOMLEFT", 10, 9)
    win.tip:SetPoint("RIGHT", win, "RIGHT", -10, 0)
    win.tip:SetJustifyH("LEFT")
    PW.win = win
    return win
  end

  local function Row(i)
    if rows[i] then return rows[i] end
    local r = CreateFrame("Button", nil, win.list)
    r:SetHeight(18)
    r:SetPoint("TOPLEFT", win.list, "TOPLEFT", 0, -(i - 1) * 18)
    r:SetPoint("RIGHT", win.list, "RIGHT", 0, 0)
    r.sel = r:CreateTexture(nil, "BACKGROUND")
    r.sel:SetAllPoints(r)
    r.sel:SetTexture(1, 0.82, 0, 0.12)
    r.sel:Hide()
    r.icon = r:CreateTexture(nil, "ARTWORK")
    r.icon:SetWidth(16) r.icon:SetHeight(16)
    r.icon:SetPoint("LEFT", r, "LEFT", 0, 0)
    r.icon:SetTexCoord(.08, .92, .08, .92)
    r.name = r:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    r.name:SetPoint("LEFT", r.icon, "RIGHT", 4, 0)
    r.name:SetWidth(120) r.name:SetJustifyH("LEFT")
    r.stat = r:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    r.stat:SetPoint("LEFT", r.name, "RIGHT", 2, 0)
    r.stat:SetJustifyH("LEFT")
    r:SetScript("OnClick", function() PW.selected = r.key if PW.Refresh then PW.Refresh() end end)
    rows[i] = r
    return r
  end

  local function DetailRow(i)
    if DETAIL[i] then return DETAIL[i] end
    local y = -16 - (i - 1) * 15
    local l = win.detail:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    l:SetPoint("TOPLEFT", win.detail, "TOPLEFT", 4, y)
    l:SetJustifyH("LEFT")
    l:SetTextColor(.8, .8, .8)
    local v = win.detail:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    v:SetPoint("TOPLEFT", win.detail, "TOPLEFT", 140, y)
    v:SetJustifyH("LEFT")
    DETAIL[i] = { l = l, v = v }
    return DETAIL[i]
  end

  function PW.Refresh()
    if not win or not win:IsShown() then return end
    win.watch:SetText(PW.watching and "Stop" or "Watch")
    PW.Ranked(ranked)
    local shown = min(table.getn(ranked), 5)
    -- keep a valid selection; default to the most-fired proc
    local sel = PW.selected
    if not sel or not PW.procs[sel] then sel = ranked[1] PW.selected = sel end
    for i = 1, shown do
      local key = ranked[i]
      local s = PW.Stat(key)
      local r = Row(i)
      r.key = key
      r.icon:SetTexture(s.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
      r.name:SetText(s.name)
      r.stat:SetText(format("%d      %s      %s", s.n, num(s.ppm, "%.1f"), num(s.icd, "%.0fs")))
      if key == sel then r.sel:Show() else r.sel:Hide() end
      r:Show()
    end
    for i = shown + 1, table.getn(rows) do rows[i]:Hide() end
    -- the detail panel: everything about the selected proc
    if sel and PW.procs[sel] then
      local s = PW.Stat(sel)
      win.dhead:SetText(s.name or "")
      local lines = PW.Detail(sel)
      for i = 1, table.getn(lines) do
        local d = DetailRow(i)
        d.l:SetText(lines[i].l)
        d.v:SetText(lines[i].v)
        d.l:Show() d.v:Show()
      end
      for i = table.getn(lines) + 1, table.getn(DETAIL) do DETAIL[i].l:Hide() DETAIL[i].v:Hide() end
    else
      win.dhead:SetText("")
      for i = 1, table.getn(DETAIL) do DETAIL[i].l:Hide() DETAIL[i].v:Hide() end
    end
    win.tip:SetText(ranked[1] and PW.Says(ranked[1]) or (PW.watching and "Watching... attack something." or ""))
  end
  PW.OnChange = PW.Refresh

  function PW.Open()
    Build()
    win:Show()
    PW.Refresh()
  end
  function PW.Toggle()
    Build()
    if win:IsShown() then win:Hide() else PW.Open() end
  end

  _G.SLASH_UPSIPROC1 = "/upsiproc"
  _G.SLASH_UPSIPROC2 = "/procicd"
  _G.SlashCmdList.UPSIPROC = function(msg)
    if msg == "watch" then PW.Open() PW.Start() return end
    if msg == "stop" then PW.Stop() return end
    PW.Toggle()
  end
end)
