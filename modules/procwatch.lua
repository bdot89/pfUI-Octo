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
        -- skip food/drink, and skip buffs YOU cast (in your spellbook: Battle Shout, auras, seals...) - a proc is something you do not cast
        if not PW.up[b.name] and not PW.IGNORE[b.name] and not PW.book[b.name] then PW.Fire(b.name, b.name, b.icon, "buff", t) end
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

  -- the one plain line the detail panel leads with. Returns a sentence for the "not enough yet" cases (all
  -- already-translated), or nil when there IS a cooldown to show - then the panel shows the number itself.
  function PW.Verdict(key)
    local p = PW.procs[key]
    if not p then return nil end
    if p.n < 3 then return "Keep attacking - need a few more procs." end
    if not p.gap then return "Not enough yet to tell." end
    if p.gap < 1 then return "Fires almost every hit - little or no cooldown." end
    return nil
  end

  -- ---------------------------------------------------------------- saved setups (swap gear, compare)
  -- A setup is a snapshot of the current run. Saved per character in the account cache so it survives a reload
  -- and you can line two gear sets up side by side (user: "check with another setup if it procs more").
  PW.setups = PW.setups or {}
  local function CharKey()
    local n = UnitName and (UnitName("player")) or nil
    return (type(n) == "string" and n) or "player"
  end
  function PW.Store()
    local c = rawget(_G, "pfUI_cache")
    if type(c) ~= "table" then return end
    c.procwatch = c.procwatch or {}
    c.procwatch[CharKey()] = PW.setups
  end
  function PW.LoadSetups()
    local c = rawget(_G, "pfUI_cache")
    local mine = type(c) == "table" and type(c.procwatch) == "table" and c.procwatch[CharKey()]
    PW.setups = (type(mine) == "table") and mine or {}
    return PW.setups
  end
  -- save the current run under a name. Keeps only the summary of each proc, not a per-fire list (stays tiny).
  function PW.Save(name)
    if not name or name == "" then name = "Setup " .. (table.getn(PW.setups) + 1) end
    local snap = { name = name, attack = PW.attack, procs = {}, keys = {} }
    for i = 1, table.getn(PW.order) do
      local key = PW.order[i]
      local s = PW.Stat(key)
      if s then
        snap.procs[key] = { name = s.name, icon = s.icon, kind = s.kind, n = s.n, ppm = s.ppm,
          icd = s.icd, maxgap = s.maxgap, avggap = s.avggap, hits = s.hits, dmg = s.dmg, avg = s.avg,
          max = s.max, crits = s.crits, critrate = s.critrate }
        table.insert(snap.keys, key)
      end
    end
    table.insert(PW.setups, snap)
    PW.Store()
    return snap
  end
  function PW.DeleteSetup(i)
    if PW.setups[i] then table.remove(PW.setups, i) PW.Store() if PW.OnChange then PW.OnChange() end end
  end
  -- one proc lined up across the live run and every saved setup, for the compare table
  function PW.Compare(key)
    local out = {}
    local cur = PW.Stat(key)
    table.insert(out, { label = "Now", now = true, has = cur ~= nil,
      n = cur and cur.n or 0, ppm = cur and cur.ppm, icd = cur and cur.icd, avg = cur and cur.avg })
    for i = 1, table.getn(PW.setups) do
      local su = PW.setups[i]
      local p = su.procs[key]
      table.insert(out, { label = su.name, idx = i, has = p ~= nil,
        n = p and p.n or 0, ppm = p and p.ppm, icd = p and p.icd, avg = p and p.avg })
    end
    return out
  end
  -- every proc name seen in the live run OR any saved setup (the compare picker list), most-fired-now first
  function PW.AllKeys()
    local seen, out = {}, {}
    for i = 1, table.getn(PW.order) do local k = PW.order[i] if not seen[k] then seen[k] = true table.insert(out, k) end end
    for i = 1, table.getn(PW.setups) do
      local ks = PW.setups[i].keys or {}
      for j = 1, table.getn(ks) do local k = ks[j] if not seen[k] then seen[k] = true table.insert(out, k) end end
    end
    return out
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
  -- Known weapon / trinket / enchant procs. Two jobs:
  --   PW.KNOWN[spellId] = { "Name", "icon path" }  gives a proc a proper name + icon even when the
  --     client can't look the spell up (plain 1.12 has no GetSpellInfo) - add server procs here.
  --   PW.KNOWNNAME["Name"] = true  ALWAYS counts that hit as a proc, even if the book isn't read yet
  --     or the name somehow looks like one of yours. Use it for a proc you know by name.
  PW.KNOWN = {
    -- [20007]  = { "Holy Strength",      "Interface\\Icons\\Spell_Holy_BlessingOfStrength" },  -- Crusader
    -- [13897]  = { "Fiery Weapon",       "Interface\\Icons\\Spell_Fire_FlameBolt" },
  }
  PW.KNOWNNAME = {
    ["Decapitate"] = true,   -- Ire's axe: a damage proc with no buff, always show it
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
    local k = PW.KNOWN[id]                                    -- our own list first, so it works with no client help
    if k then name, icon = k[1], k[2] end
    if not name and GetSpellInfo then local ok, nm, _, tx = pcall(GetSpellInfo, id) if ok and nm and nm ~= "" then name, icon = nm, icon or tx end end
    if not name and SpellInfo then local ok, nm, _, tx = pcall(SpellInfo, id) if ok and nm and nm ~= "" then name, icon = nm, icon or tx end end
    if not name and GetSpellNameAndRankForId then local ok, nm = pcall(GetSpellNameAndRankForId, id) if ok and nm and nm ~= "" then name = nm end end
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
    if not PW.KNOWNNAME[name] then                          -- a known proc always counts; otherwise test it
      if PW.bookSize <= 0 then return end                   -- book not read: can't tell a proc from your own spell
      if PW.book[name] then return end                      -- it is one of your own spells, not a proc
      if PW.HITIGNORE[name] then return end                 -- a white / ranged / thrown swing
    end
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
        if not name then local id = tonumber(arg3) if id and id ~= 0 then name = "Proc #" .. id end end  -- still show it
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
          local nm, icon = SpellName(a12)
          if a13 and a13 ~= "" then nm = a13 end                              -- the log's own name, if it gave one
          if not nm then local id = tonumber(a12) if id and id ~= 0 then nm = "Proc #" .. id end end  -- still show it
          PW.HitProc(nm, icon, nil, tonumber(a15), a21 and true or false)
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
  local rows = {}           -- proc list rows
  local DETAIL = {}         -- pool of { l, v } font strings for the detail grid
  local CMP = {}            -- pool of compare-table rows
  local ranked = {}
  local GOLD = { 1, .82, 0 }
  local GREY = { .62, .62, .66 }
  local GREEN = { .45, .9, .45 }
  local RED = { .95, .5, .5 }
  local COLX = { -140, -74, -4 }   -- right edge x of the Fires / per-min / cooldown columns
  local function num(v, f) return v and format(f, v) or "-" end
  local function line(parent, w)   -- a faint divider
    local t = parent:CreateTexture(nil, "ARTWORK")
    t:SetTexture(1, 1, 1, .08) t:SetHeight(1)
    return t
  end
  local function col(parent, x, header)   -- a right-aligned number column
    local f = parent:CreateFontString(nil, "OVERLAY", header and "GameFontHighlightSmall" or "GameFontHighlight")
    f:SetPoint("RIGHT", parent, "RIGHT", x, 0)
    f:SetWidth(60) f:SetJustifyH("RIGHT")
    return f
  end

  local function Build()
    if win then return win end
    PW.LoadSetups()
    win = CreateFrame("Frame", "UpsiProcCheck", UIParent)
    win:SetWidth(360) win:SetHeight(504)
    win:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    win:SetFrameStrata("DIALOG")
    win:EnableMouse(true) win:SetMovable(true)
    if win.RegisterForDrag then win:RegisterForDrag("LeftButton") end
    win:SetScript("OnMouseDown", function() if win.StartMoving then win:StartMoving() end end)
    win:SetScript("OnMouseUp", function() if win.StopMovingOrSizing then win:StopMovingOrSizing() end end)
    if CreateBackdrop then CreateBackdrop(win) end
    if CreateBackdropShadow then CreateBackdropShadow(win) end

    win.title = win:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    win.title:SetPoint("TOPLEFT", win, "TOPLEFT", 12, -11)
    win.title:SetText("Proc check")
    win.title:SetTextColor(GOLD[1], GOLD[2], GOLD[3])

    win.close = CreateFrame("Button", nil, win, "UIPanelCloseButton")
    win.close:SetPoint("TOPRIGHT", win, "TOPRIGHT", -4, -4)
    win.close:SetScript("OnClick", function() win:Hide() end)

    win.note = win:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    win.note:SetPoint("TOPLEFT", win, "TOPLEFT", 12, -34)
    win.note:SetPoint("RIGHT", win, "RIGHT", -12, 0)
    win.note:SetJustifyH("LEFT")
    win.note:SetTextColor(GREY[1], GREY[2], GREY[3])
    win.note:SetText("Press Watch and hit a dummy for a minute. Click a proc to see its cooldown and every number. Save a run, swap gear, and compare.")

    local function mk(w, text)
      local b = CreateFrame("Button", nil, win, "UIPanelButtonTemplate")
      b:SetWidth(w) b:SetHeight(22) b:SetText(text)
      return b
    end
    win.watch = mk(80, "Watch")
    win.watch:SetPoint("TOPLEFT", win, "TOPLEFT", 12, -70)
    win.watch:SetScript("OnClick", function() if PW.watching then PW.Stop() else PW.Start() end end)
    win.reset = mk(62, "Reset")
    win.reset:SetPoint("LEFT", win.watch, "RIGHT", 5, 0)
    win.reset:SetScript("OnClick", function() PW.Reset() PW.Refresh() end)
    win.save = mk(62, "Save")
    win.save:SetPoint("LEFT", win.reset, "RIGHT", 5, 0)
    win.save:SetScript("OnClick", function()
      local nm = win.namebox and win.namebox.GetText and win.namebox:GetText()
      PW.Save(nm)
      if win.namebox and win.namebox.SetText then win.namebox:SetText("") end
      if win.namebox and win.namebox.ClearFocus then win.namebox:ClearFocus() end
      PW.Refresh()
    end)
    win.compare = mk(84, "Compare")
    win.compare:SetPoint("LEFT", win.save, "RIGHT", 5, 0)
    win.compare:SetScript("OnClick", function() PW.mode = (PW.mode == "compare") and "list" or "compare" PW.Refresh() end)

    -- name box for the next Save ("with ring", "naked"...)
    win.nameholder = CreateFrame("Frame", nil, win)
    win.nameholder:SetPoint("TOPLEFT", win, "TOPLEFT", 12, -98)
    win.nameholder:SetWidth(200) win.nameholder:SetHeight(20)
    if CreateBackdrop then CreateBackdrop(win.nameholder) end
    win.nameLabel = win.nameholder:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    win.nameLabel:SetPoint("LEFT", win.nameholder, "RIGHT", 8, 0)
    win.nameLabel:SetText("name this setup, then Save")
    win.nameLabel:SetTextColor(GREY[1], GREY[2], GREY[3])
    win.namebox = CreateFrame("EditBox", "UpsiProcName", win.nameholder)
    win.namebox:SetPoint("TOPLEFT", win.nameholder, "TOPLEFT", 5, -1)
    win.namebox:SetPoint("BOTTOMRIGHT", win.nameholder, "BOTTOMRIGHT", -5, 1)
    if win.namebox.SetAutoFocus then win.namebox:SetAutoFocus(false) end
    if win.namebox.SetFontObject then win.namebox:SetFontObject(GameFontHighlightSmall) end
    win.namebox:SetScript("OnEscapePressed", function() if win.namebox.ClearFocus then win.namebox:ClearFocus() end end)
    win.namebox:SetScript("OnEnterPressed", function() local f = win.save:GetScript("OnClick") if f then f() end end)

    -- column header over the proc list
    win.head = win:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    win.head:SetPoint("TOPLEFT", win, "TOPLEFT", 36, -124)
    win.head:SetText("Proc")
    win.head:SetTextColor(GREY[1], GREY[2], GREY[3])
    win.hcols = {}
    local hnames = { "Fires", "/min", "~CD" }
    for i = 1, 3 do
      local h = col(win, COLX[i], true)
      h:SetText(hnames[i])
      h:SetTextColor(GREY[1], GREY[2], GREY[3])
      win.hcols[i] = h
    end
    win.hline = line(win) win.hline:SetPoint("TOPLEFT", win, "TOPLEFT", 12, -138) win.hline:SetPoint("RIGHT", win, "RIGHT", -12, 0)

    -- the proc list (click a row)
    win.list = CreateFrame("Frame", nil, win)
    win.list:SetPoint("TOPLEFT", win, "TOPLEFT", 12, -144)
    win.list:SetPoint("RIGHT", win, "RIGHT", -12, 0)
    win.list:SetHeight(6 * 19)

    -- the detail panel: the selected proc, its cooldown big, then every number
    win.detail = CreateFrame("Frame", nil, win)
    win.detail:SetPoint("TOPLEFT", win.list, "BOTTOMLEFT", 0, -6)
    win.detail:SetPoint("BOTTOMRIGHT", win, "BOTTOMRIGHT", -12, 12)
    win.dline = line(win.detail) win.dline:SetPoint("TOPLEFT", win.detail, "TOPLEFT", 0, 0) win.dline:SetPoint("RIGHT", win.detail, "RIGHT", 0, 0)
    win.dhead = win.detail:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    win.dhead:SetPoint("TOPLEFT", win.detail, "TOPLEFT", 2, -8)
    win.dhead:SetTextColor(GOLD[1], GOLD[2], GOLD[3])
    win.cdlabel = win.detail:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    win.cdlabel:SetPoint("TOPLEFT", win.detail, "TOPLEFT", 2, -28)
    win.cdlabel:SetTextColor(GREY[1], GREY[2], GREY[3])
    win.cdbig = win.detail:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    win.cdbig:SetPoint("LEFT", win.cdlabel, "LEFT", 0, -16)
    win.cdbig:SetTextColor(1, 1, 1)

    -- the compare table (hidden until you press Compare)
    win.cmp = CreateFrame("Frame", nil, win)
    win.cmp:SetPoint("TOPLEFT", win, "TOPLEFT", 12, -124)
    win.cmp:SetPoint("BOTTOMRIGHT", win, "BOTTOMRIGHT", -12, 12)
    win.cmphead = win.cmp:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    win.cmphead:SetPoint("TOPLEFT", win.cmp, "TOPLEFT", 0, 0)
    win.cmphead:SetTextColor(GOLD[1], GOLD[2], GOLD[3])
    win.cmphint = win.cmp:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    win.cmphint:SetPoint("TOPLEFT", win.cmp, "TOPLEFT", 0, -18)
    win.cmphint:SetPoint("RIGHT", win.cmp, "RIGHT", 0, 0)
    win.cmphint:SetJustifyH("LEFT")
    win.cmphint:SetTextColor(GREY[1], GREY[2], GREY[3])
    win.cmpcols = {}
    local cnames = { "Fires", "/min", "~CD" }
    local chead = win.cmp:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    chead:SetPoint("TOPLEFT", win.cmp, "TOPLEFT", 2, -40) chead:SetText("Setup") chead:SetTextColor(GREY[1], GREY[2], GREY[3])
    for i = 1, 3 do
      local h = win.cmp:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
      h:SetPoint("TOPRIGHT", win.cmp, "TOPRIGHT", COLX[i] + 8, -40) h:SetWidth(60) h:SetJustifyH("RIGHT")
      h:SetText(cnames[i]) h:SetTextColor(GREY[1], GREY[2], GREY[3]) win.cmpcols[i] = h
    end
    win.cmpline = line(win.cmp) win.cmpline:SetPoint("TOPLEFT", win.cmp, "TOPLEFT", 0, -54) win.cmpline:SetPoint("RIGHT", win.cmp, "RIGHT", 0, 0)
    win.cmp:Hide()

    PW.win = win
    return win
  end

  local function Row(i)
    if rows[i] then return rows[i] end
    local r = CreateFrame("Button", nil, win.list)
    r:SetHeight(19)
    r:SetPoint("TOPLEFT", win.list, "TOPLEFT", 0, -(i - 1) * 19)
    r:SetPoint("RIGHT", win.list, "RIGHT", 0, 0)
    r.sel = r:CreateTexture(nil, "BACKGROUND")
    r.sel:SetAllPoints(r)
    r.sel:SetTexture(GOLD[1], GOLD[2], GOLD[3], .15)
    r.sel:Hide()
    r.hi = r:CreateTexture(nil, "BACKGROUND")
    r.hi:SetAllPoints(r) r.hi:SetTexture(1, 1, 1, .06) r.hi:Hide()
    r:SetScript("OnEnter", function() if not r.sel:IsShown() then r.hi:Show() end end)
    r:SetScript("OnLeave", function() r.hi:Hide() end)
    r.icon = r:CreateTexture(nil, "ARTWORK")
    r.icon:SetWidth(16) r.icon:SetHeight(16)
    r.icon:SetPoint("LEFT", r, "LEFT", 2, 0)
    r.icon:SetTexCoord(.08, .92, .08, .92)
    r.name = r:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    r.name:SetPoint("LEFT", r.icon, "RIGHT", 6, 0)
    r.name:SetWidth(140) r.name:SetJustifyH("LEFT")
    r.c1 = col(r, COLX[1])
    r.c2 = col(r, COLX[2])
    r.c3 = col(r, COLX[3])
    r:SetScript("OnClick", function() PW.selected = r.key PW.Refresh() end)
    rows[i] = r
    return r
  end

  local function DetailRow(i)
    if DETAIL[i] then return DETAIL[i] end
    local y = -72 - (i - 1) * 15
    local l = win.detail:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    l:SetPoint("TOPLEFT", win.detail, "TOPLEFT", 4, y)
    l:SetJustifyH("LEFT")
    l:SetTextColor(GREY[1], GREY[2], GREY[3])
    local v = win.detail:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    v:SetPoint("TOPLEFT", win.detail, "TOPLEFT", 150, y)
    v:SetJustifyH("LEFT")
    DETAIL[i] = { l = l, v = v }
    return DETAIL[i]
  end

  local function CmpRow(i)
    if CMP[i] then return CMP[i] end
    local y = -58 - (i - 1) * 19
    local r = {}
    r.name = win.cmp:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    r.name:SetPoint("TOPLEFT", win.cmp, "TOPLEFT", 2, y) r.name:SetWidth(150) r.name:SetJustifyH("LEFT")
    r.c = {}
    for j = 1, 3 do
      local f = win.cmp:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
      f:SetPoint("TOPRIGHT", win.cmp, "TOPRIGHT", COLX[j] + 8, y) f:SetWidth(60) f:SetJustifyH("RIGHT")
      r.c[j] = f
    end
    CMP[i] = r
    return r
  end

  -- fill the proc list + the detail panel for the selected proc
  local function ShowList(sel)
    PW.Ranked(ranked)
    local shown = min(table.getn(ranked), 6)
    for i = 1, shown do
      local key = ranked[i]
      local s = PW.Stat(key)
      local r = Row(i)
      r.key = key
      r.icon:SetTexture(s.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
      r.name:SetText(s.name)
      r.c1:SetText(format("%d", s.n))
      r.c2:SetText(num(s.ppm, "%.1f"))
      r.c3:SetText(num(s.icd, "%.1fs"))
      if key == sel then r.sel:Show() r.hi:Hide() else r.sel:Hide() end
      r:Show()
    end
    for i = shown + 1, table.getn(rows) do rows[i]:Hide() end

    if sel and PW.procs[sel] then
      local s = PW.Stat(sel)
      win.dhead:SetText(s.name or "")
      local verdict = PW.Verdict(sel)
      if verdict then
        win.cdlabel:SetText(verdict)
        win.cdbig:SetText("")
      else
        win.cdlabel:SetText("Internal cooldown")
        win.cdbig:SetText(format("%.1fs", s.icd))
      end
      local lines = PW.Detail(sel)
      for i = 1, table.getn(lines) do
        local d = DetailRow(i)
        d.l:SetText(lines[i].l) d.v:SetText(lines[i].v)
        d.l:Show() d.v:Show()
      end
      for i = table.getn(lines) + 1, table.getn(DETAIL) do DETAIL[i].l:Hide() DETAIL[i].v:Hide() end
    else
      win.dhead:SetText("") win.cdlabel:SetText("") win.cdbig:SetText("")
      for i = 1, table.getn(DETAIL) do DETAIL[i].l:Hide() DETAIL[i].v:Hide() end
    end
  end

  -- fill the compare table: the selected proc across the live run + every saved setup
  local function ShowCompare(sel)
    local s = sel and PW.Stat(sel)
    local name = (s and s.name) or (sel and PW.setups[1] and PW.setups[1].procs[sel] and PW.setups[1].procs[sel].name) or "-"
    win.cmphead:SetText(name)
    if table.getn(PW.setups) == 0 then
      win.cmphint:SetText("Save a run first, then swap gear and Save again to compare.")
    else
      win.cmphint:SetText("Now vs your saved setups - green is more procs per minute.")
    end
    local data = sel and PW.Compare(sel) or {}
    local base                                   -- the live run's per-min, to colour the rest against
    for i = 1, table.getn(data) do if data[i].now then base = data[i].ppm end end
    local n = table.getn(data)
    for i = 1, n do
      local d = data[i]
      local r = CmpRow(i)
      r.name:SetText(d.label or "-")
      if d.now then r.name:SetTextColor(GOLD[1], GOLD[2], GOLD[3]) else r.name:SetTextColor(1, 1, 1) end
      r.c[1]:SetText(format("%d", d.n or 0))
      r.c[2]:SetText(num(d.ppm, "%.1f"))
      r.c[3]:SetText(num(d.icd, "%.1fs"))
      -- colour per-min vs the live run
      if d.now or not base or not d.ppm then r.c[2]:SetTextColor(1, 1, 1)
      elseif d.ppm > base + 0.05 then r.c[2]:SetTextColor(GREEN[1], GREEN[2], GREEN[3])
      elseif d.ppm < base - 0.05 then r.c[2]:SetTextColor(RED[1], RED[2], RED[3])
      else r.c[2]:SetTextColor(1, 1, 1) end
      r.name:Show() r.c[1]:Show() r.c[2]:Show() r.c[3]:Show()
    end
    for i = n + 1, table.getn(CMP) do CMP[i].name:Hide() CMP[i].c[1]:Hide() CMP[i].c[2]:Hide() CMP[i].c[3]:Hide() end
  end

  function PW.Refresh()
    if not win or not win:IsShown() then return end
    win.watch:SetText(PW.watching and "Stop" or "Watch")
    win.compare:SetText((PW.mode == "compare") and "Back" or "Compare")
    PW.Ranked(ranked)
    local sel = PW.selected
    if not sel or (not PW.procs[sel] and PW.mode ~= "compare") then sel = ranked[1] PW.selected = sel end
    if PW.mode == "compare" and not sel then sel = (PW.AllKeys())[1] PW.selected = sel end

    local compare = (PW.mode == "compare")
    -- toggle the two views
    for i = 1, 3 do if win.hcols[i] then if compare then win.hcols[i]:Hide() else win.hcols[i]:Show() end end end
    if compare then win.head:Hide() win.hline:Hide() win.list:Hide() win.detail:Hide() win.cmp:Show()
    else win.head:Show() win.hline:Show() win.list:Show() win.detail:Show() win.cmp:Hide() end

    if compare then ShowCompare(sel) else ShowList(sel) end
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
