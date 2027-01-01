if UpsiUI_Skip then return end pfUI:RegisterModule("procwatch", "vanilla:tbc", function ()
  -- UpsiUI :: Proc check (1 Jan 2027, Ire on Discord: "an addon that can figure out the approximate internal cool down
  -- of the proc is on this axe"; Naghai's manual way - afk on a dummy, count, work out the PPM - done for you).
  -- You press Watch and attack a dummy; it finds the buffs your weapon procs (the ones that keep coming back while you
  -- hit) and, per proc, shows: how many times it fired, procs per minute, and the SHORTEST gap between two procs, which
  -- is about the internal cooldown (a proc cannot fire again until the cooldown is over).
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

  -- ---------------------------------------------------------------- the maths (one number at a time, no lists)
  local CAP = 24 -- most procs tracked at once; a weapon has one or two, this is only a guard
  function PW.Fire(key, name, icon, kind, t)
    t = t or now()
    local p = PW.procs[key]
    if not p then
      if table.getn(PW.order) >= CAP then return end
      p = { name = name, icon = icon, kind = kind, n = 0, first = t, last = nil, gap = nil }
      PW.procs[key] = p
      table.insert(PW.order, key)
    end
    if p.last then
      local g = t - p.last
      -- a gap under the swing floor is the same hit counted twice, not the cooldown
      if g >= 0.1 and (not p.gap or g < p.gap) then p.gap = g end
    end
    p.n = p.n + 1
    p.last = t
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

  -- what to show for one proc: fires, procs-per-minute, and the shortest gap (~ internal cooldown)
  function PW.Stat(key)
    local p = PW.procs[key]
    if not p then return end
    local ppm = (PW.attack > 0) and (p.n / (PW.attack / 60)) or nil
    return { name = p.name, icon = p.icon, n = p.n, ppm = ppm, icd = p.gap,
      span = (p.last and p.first) and (p.last - p.first) or 0 }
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
    PW.attack, PW.since, PW.last = 0, now(), now()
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

  -- ---------------------------------------------------------------- watching (the only time anything runs)
  local ticker
  function PW.Start()
    PW.Reset()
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
  local ranked = {}
  local function num(v, f) return v and format(f, v) or "-" end

  local function Build()
    if win then return win end
    win = CreateFrame("Frame", "UpsiProcCheck", UIParent)
    win:SetWidth(320) win:SetHeight(240)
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
    win.note:SetText("Press Watch, then attack a level 60 dummy for a few minutes.")

    win.watch = CreateFrame("Button", nil, win, "UIPanelButtonTemplate")
    win.watch:SetWidth(90) win.watch:SetHeight(22)
    win.watch:SetPoint("TOPLEFT", win, "TOPLEFT", 10, -52)
    win.watch:SetText("Watch")
    win.watch:SetScript("OnClick", function() if PW.watching then PW.Stop() else PW.Start() end end)

    win.reset = CreateFrame("Button", nil, win, "UIPanelButtonTemplate")
    win.reset:SetWidth(70) win.reset:SetHeight(22)
    win.reset:SetPoint("LEFT", win.watch, "RIGHT", 6, 0)
    win.reset:SetText("Reset")
    win.reset:SetScript("OnClick", function() PW.Reset() if PW.OnChange then PW.OnChange() end end)

    win.head = win:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    win.head:SetPoint("TOPLEFT", win, "TOPLEFT", 12, -82)
    win.head:SetText("Proc - fires - per min - ~ cooldown")
    win.head:SetTextColor(.8, .8, .8)

    win.list = CreateFrame("Frame", nil, win)
    win.list:SetPoint("TOPLEFT", win, "TOPLEFT", 10, -98)
    win.list:SetPoint("BOTTOMRIGHT", win, "BOTTOMRIGHT", -10, 30)

    win.tip = win:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    win.tip:SetPoint("BOTTOMLEFT", win, "BOTTOMLEFT", 10, 9)
    win.tip:SetPoint("RIGHT", win, "RIGHT", -10, 0)
    win.tip:SetJustifyH("LEFT")
    PW.win = win
    return win
  end

  local function Row(i)
    if rows[i] then return rows[i] end
    local r = CreateFrame("Frame", nil, win.list)
    r:SetHeight(18)
    r:SetPoint("TOPLEFT", win.list, "TOPLEFT", 0, -(i - 1) * 18)
    r:SetPoint("RIGHT", win.list, "RIGHT", 0, 0)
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
    rows[i] = r
    return r
  end

  function PW.Refresh()
    if not win or not win:IsShown() then return end
    win.watch:SetText(PW.watching and "Stop" or "Watch")
    PW.Ranked(ranked)
    local shown = min(table.getn(ranked), 10)
    for i = 1, shown do
      local s = PW.Stat(ranked[i])
      local r = Row(i)
      r.icon:SetTexture(s.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
      r.name:SetText(s.name)
      r.stat:SetText(format("%d      %s      %s", s.n, num(s.ppm, "%.1f"), num(s.icd, "%.0fs")))
      r:Show()
    end
    for i = shown + 1, table.getn(rows) do rows[i]:Hide() end
    -- the plain-words read of the top proc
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
