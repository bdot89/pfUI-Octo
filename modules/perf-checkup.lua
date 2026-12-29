if UpsiUI_Skip then return end pfUI:RegisterModule("perf-checkup", "vanilla", function ()
  -- pfUI Octo :: add-on check-up (24 Dec 2026; user: "is there anything else we have learnt from optimizing any of our
  -- addons we could bring ... to give people", "Build the check-up"; "find stuff that doesn't work on the others and add
  -- stuff of our own"). One minute of play, then in plain words what each add-on costs: the waste we kept finding in our own.
  --   * scripts that run on every frame, and how many of them only ask "is it time yet?"
  --   * time a second, throwaway memory a second
  --   * windows and buttons made during the minute (made again and again = never used again)
  --   * add-on messages sent, Lua memory held (ClassicAPI)
  --   * the game: worst frame, and the stops for a memory clean-up (what the DLLs leave over)
  -- Whose script it is: DucielPerf_FuncSource (file of the function), else ClassicAPI's frame:GetSourceLocation(), else
  -- the frame's or its parent's name. Never walks tables (perf-window.lua says why). Everything is put back after.
  -- (24 Dec 2026, a player: "how do we know what to look for ... what's good or bad"; "if there is no stutter in the minute,
  -- how to know what is causing it?") red is for time and stutters only, a guide stands under the list, and
  -- "Catch a stutter" (/pfperf stutter) waits up to 10 minutes for 3 slow frames and says who was busy in each.
  -- /pfperf check ; Settings > Performance > Check my add-ons. Nothing runs unless you start it.
  local PF = pfUI.perf
  local PW = PF and PF.win
  if not PW then return end
  local CU = { SECS = 60, CATCH = 600, WANT = 3, SLOW = 50, GAME = "The game itself", LOST = "Could not be told" }
  PF.checkup = CU
  local floor, max, min, format = math.floor, math.max, math.min, string.format
  local function GT() return GetTime() end

  -- ---------------------------------------------------------------- whose is it
  local names     -- { { folder name, lower name } } of the loaded add-ons, longest first
  local function Names()
    names = {}
    for i = 1, GetNumAddOns() do
      local n = GetAddOnInfo(i)
      if n and IsAddOnLoaded(i) then table.insert(names, { n, string.lower(n) }) end
    end
    table.sort(names, function(a, b) return string.len(a[1]) > string.len(b[1]) end)
  end
  CU.Names = Names
  -- "@Interface\AddOns\X\file.lua:12", "X\file.lua:12" -> X ; "Interface\FrameXML\..." -> the game
  function CU.FromPath(s)
    if type(s) ~= "string" then return end
    s = string.gsub(s, "/", "\\")
    local _, _, a = string.find(s, "[Aa][Dd][Dd][Oo][Nn][Ss]\\([^\\]+)\\")
    if not a and string.find(s, "FrameXML", 1, true) then return CU.GAME end
    if not a then _, _, a = string.find(s, "^@?([^\\:]+)\\") end
    if not a then return end
    a = string.lower(a)
    for _, n in ipairs(names) do if n[2] == a then return n[1] end end
    -- (the game's own Blizzard_ add-ons)
    if string.find(a, "^blizzard_") then return CU.GAME end
  end
  function CU.FromName(s)
    if type(s) ~= "string" then return end
    s = string.lower(s)
    if string.find(s, "^pf%a") then return UpsiUI_Folder end
    for _, n in ipairs(names) do
      if string.len(n[2]) >= 4 and string.sub(s, 1, string.len(n[2])) == n[2] then return n[1] end
    end
  end
  function CU.Owner(f, fn)
    local src = _G.DucielPerf_FuncSource
    if fn and type(src) == "function" then
      local good, s = pcall(src, fn)
      local who = good and CU.FromPath(s)
      if who then return who end
      -- a script inside the game's own XML: no folder in its name
      if good and type(s) == "string" and string.find(s, "%.xml") then return CU.FromName(f.GetName and f:GetName()) or CU.GAME end
    end
    if PF.tags[f] then return UpsiUI_Folder end
    if f.GetSourceLocation then
      local good, s = pcall(f.GetSourceLocation, f)
      local who = good and CU.FromPath(s)
      if who then return who end
    end
    local p, named = f, nil
    for _ = 1, 8 do
      if not p or p == UIParent or p == WorldFrame then break end
      local n = p.GetName and p:GetName()
      local who = CU.FromName(n)
      if who then return who end
      named = named or n
      p = p.GetParent and p:GetParent()
    end
    return CU.LOST
  end

  -- ---------------------------------------------------------------- the minute
  local clock, mem = PW.Clock, gcinfo
  local inner, on = 0, false      -- time of the scripts called from inside the one being timed
  local function Get(who)
    local a = CU.by[who]
    if not a then
      a = { who = who, ms = 0, kb = 0, recs = {}, made = 0, sent = 0, cur = 0, was = 0 }
      CU.by[who] = a
      table.insert(CU.all, a)
    end
    return a
  end
  function CU.Wrap(orig, a, kind)
    local r = { calls = 0, ms = 0, kb = 0, kind = kind }
    table.insert(a.recs, r)
    return function(a1, a2, a3, a4, a5, a6, a7, a8, a9)
      if not on then return orig(a1, a2, a3, a4, a5, a6, a7, a8, a9) end
      local outer = inner
      inner = 0
      local m0, t0 = mem(), clock()
      orig(a1, a2, a3, a4, a5, a6, a7, a8, a9)
      local all, dm = clock() - t0, mem() - m0
      local own = all - inner
      inner = outer + all
      r.calls = r.calls + 1
      if own > 0 then r.ms, a.cur = r.ms + own, a.cur + own end
      if dm > 0 then r.kb = r.kb + dm end
    end
  end

  local hooks, seen, sender, oldSend
  local function Each(fn)
    local f, n = EnumerateFrames(), 0
    while f and n < 20000 do
      n = n + 1
      fn(f)
      f = EnumerateFrames(f)
    end
    return n
  end
  function CU.Running() return CU.till ~= nil end

  function CU.Start(secs, catch)
    if CU.till or type(EnumerateFrames) ~= "function" then return end
    -- the window's own measuring would count twice
    CU.hadScan = PW.scanned
    if PW.Hooked() > 0 then PW.Unhook() end
    Names()
    CU.by, CU.all, CU.result, hooks, seen = {}, {}, nil, {}, {}
    CU.catch, CU.slow = catch and true or nil, {}
    mem = gcinfo
    clock = type(debugprofilestop) == "function" and debugprofilestop or PW.Clock
    CU.frames = Each(function(f)
      seen[f] = true
      if CU.window and (f == CU.window or f == CU.driver) then return end
      for _, s in ipairs(PW.SCRIPTS) do
        local good, fn = pcall(f.GetScript, f, s)
        if good and type(fn) == "function" then
          local w = CU.Wrap(fn, Get(CU.Owner(f, fn)), s)
          if pcall(f.SetScript, f, s, w) then table.insert(hooks, { f, s, fn, w }) end
        end
      end
    end)
    -- add-on messages: who sends them stands in the call's own trail
    oldSend = SendAddonMessage
    sender = function(a1, a2, a3, a4, a5)
      if on then
        local s = type(debugstack) == "function" and debugstack(2, 1, 0) or ""
        local a = Get(CU.FromPath(s) or CU.LOST)
        a.sent = a.sent + 1
      end
      return oldSend(a1, a2, a3, a4, a5)
    end
    _G.SendAddonMessage = sender
    CU.Memory("m0")
    CU.n, CU.worst, CU.stops, CU.stopWorst, CU.fight = 0, 0, 0, 0, false
    CU.from, CU.till, CU.lastMem = GT(), GT() + (secs or catch and CU.CATCH or CU.SECS), mem()
    inner, on = 0, true
    CU.driver:Show()
    CU.Paint()
  end

  function CU.Memory(key)
    if not PW.CanMap() then return end
    pcall(_G.UpdateAddOnMemoryUsage)
    for i = 1, GetNumAddOns() do
      if IsAddOnLoaded(i) then
        local good, kb = pcall(_G.GetAddOnMemoryUsage, i)
        if good and tonumber(kb) then Get((GetAddOnInfo(i)))[key] = kb end
      end
    end
  end

  -- everything back as it was; a script somebody has changed since stays theirs (ours in it only passes on)
  function CU.PutBack()
    on = false
    for _, h in ipairs(hooks or {}) do
      local good, cur = pcall(h[1].GetScript, h[1], h[2])
      if good and cur == h[4] then pcall(h[1].SetScript, h[1], h[2], h[3]) end
    end
    if sender and _G.SendAddonMessage == sender then _G.SendAddonMessage = oldSend end
    hooks, sender = nil, nil
    if CU.hadScan then PW.Scan() end
  end

  function CU.Stop(cancel)
    if not CU.till then return end
    local secs = GT() - CU.from
    CU.till = nil
    CU.driver:Hide()
    CU.PutBack()
    if not cancel and (secs >= 5 or CU.slow[1]) then
      Each(function(f) if not seen[f] then local a = Get(CU.Owner(f)) a.made = a.made + 1 end end)
      CU.Memory("m1")
      CU.Judge(secs)
    end
    seen = nil
    CU.Paint()
  end

  -- a slow frame: who was busy in it. (Scripts run before and after this one in a frame, so the time since the last look
  -- and the time before that one both count.)
  function CU.Slow(ms, clean)
    local who, most = nil, 0
    for _, a in ipairs(CU.all) do
      local v = max(a.cur, a.was)
      if v > most then who, most = a, v end
    end
    -- (a clean-up runs inside whatever script is on at that moment: not its fault)
    if clean or most < ms * .4 then who = nil end
    if who then
      who.slow, who.slowest = (who.slow or 0) + 1, max(who.slowest or 0, most)
      -- (the same work must not be blamed for the next frame too)
      who.cur, who.was = 0, 0
    end
    table.insert(CU.slow, { ms = ms, who = who and who.who, busy = most, clean = clean })
  end

  CU.driver = CreateFrame("Frame")
  CU.driver:Hide()
  CU.driver:SetScript("OnUpdate", function()
    local ms, kb = (arg1 or 0) * 1000, mem()
    -- the first frames carry the start's own work
    if GT() - CU.from > 1 then
      CU.n = CU.n + 1
      CU.usual = CU.usual and CU.usual * .95 + min(ms, 100) * .05 or ms
      if ms >= CU.SLOW and ms > CU.usual * 2 then CU.Slow(ms, kb < CU.lastMem - 2048) end
      if ms > CU.worst then CU.worst = ms end
      if kb < CU.lastMem - 2048 then
        CU.stops = CU.stops + 1
        if ms > CU.stopWorst then CU.stopWorst = ms end
      end
    end
    CU.lastMem = kb
    for _, a in ipairs(CU.all) do a.was, a.cur = a.cur, 0 end
    if CU.catch and table.getn(CU.slow) >= CU.WANT then CU.Stop() return end
    if UnitAffectingCombat("player") then CU.fight = true end
    if GT() >= CU.till then CU.Stop() return end
    if GT() >= (CU.paintAt or 0) then CU.paintAt = GT() + .25 CU.Paint() end
  end)
  CU.driver:RegisterEvent("PLAYER_LEAVING_WORLD")
  CU.driver:SetScript("OnEvent", function() CU.Stop(not (CU.slow and CU.slow[1])) end)

  -- ---------------------------------------------------------------- the verdict
  local function Num(v)
    if v >= 100 then return format("%.0f", v) elseif v >= 10 then return format("%.1f", v) end
    return format("%.2f", v)
  end
  -- { what, yellow from, red from }
  -- (red only for what you feel: time. Memory held, scripts and leftovers say why, they do not make an add-on heavy)
  CU.LIMIT = { ms = { 30, 100 }, every = { 10 }, kb = { 150 }, made = { 40 }, sent = { 30, 120 }, held = { 60 } }
  local function Mark(key, v)
    local l = CU.LIMIT[key]
    return l[2] and v >= l[2] and 2 or v >= l[1] and 1 or 0
  end
  function CU.Judge(secs)
    local fps = CU.n / max(1, secs - 1)
    local frames = fps * secs
    local r = { secs = secs, fps = fps, worst = CU.worst, stops = CU.stops, stopWorst = CU.stopWorst, fight = CU.fight, list = {}, slow = CU.slow, catch = CU.catch,
      mem = mem() / 1024,
      ms = 0, every = 0, idle = 0, everyMs = 0 }
    for who, a in pairs(CU.by) do
      local e = { who = who, ms = 0, kb = 0, every = 0, idle = 0, everyMs = 0, made = a.made * 60 / secs, sent = a.sent * 60 / secs,
        held = (a.m1 or a.m0 or 0) / 1024, say = {}, level = 0 }
      for _, s in ipairs(a.recs) do
        e.ms, e.kb = e.ms + s.ms / secs, e.kb + s.kb / secs
        if s.kind == "OnUpdate" and s.calls >= frames * .8 and s.calls > 20 then
          e.every, e.everyMs = e.every + 1, e.everyMs + s.ms / secs
          -- next to nothing done and nothing made: it only looked at the clock
          if s.ms / s.calls < .004 and s.kb < 2 then e.idle = e.idle + 1 end
        end
      end
      r.ms, r.every, r.idle, r.everyMs = r.ms + e.ms, r.every + e.every, r.idle + e.idle, r.everyMs + e.everyMs
      local function Say(key, v, text)
        local m = Mark(key, v)
        if m > 0 then
          table.insert(e.say, { m, text })
          if m > e.level then e.level = m end
        end
      end
      if a.slow then
        table.insert(e.say, { 2, "Busy in " .. a.slow .. (a.slow == 1 and " stutter" or " stutters") .. ", up to " .. floor(a.slowest + .5) .. " ms at once." })
        e.level = 2
      end
      Say("ms", e.ms, "Uses " .. Num(e.ms) .. " ms of every second (" .. Num(e.ms / 10) .. "% of the time).")
      Say("every", e.every, "Runs " .. e.every .. " scripts on every single frame"
        .. (e.idle > 0 and "; " .. e.idle .. " of them only check the time." or "."))
      Say("kb", e.kb, "Makes " .. Num(e.kb) .. " KB of throwaway memory a second.")
      Say("made", e.made, "Made " .. floor(e.made + .5) .. " new windows or buttons in a minute. Normal once, bad if it does so every time.")
      Say("sent", e.sent, "Sent " .. floor(e.sent + .5) .. " add-on messages in a minute.")
      -- (the game counts what is loaded: a big database is not slow by itself)
      Say("held", e.held, "Holds " .. Num(e.held) .. " MB of memory. That alone costs no FPS.")
      if e.level > 0 or e.ms >= .05 or e.held >= 1 then table.insert(r.list, e) end
    end
    table.sort(r.list, function(a, b)
      if a.level ~= b.level then return a.level > b.level end
      if a.ms ~= b.ms then return a.ms > b.ms end
      return a.who < b.who
    end)
    -- in frames a second: at the very most, as if the game had nothing else to wait for
    r.gain = fps * r.ms / max(100, 1000 - r.ms)
    -- what running the every-frame scripts 20 times a second would save (the idea for a DLL of our own)
    r.save = fps > 20 and r.everyMs * (1 - 20 / fps) or 0
    r.when = date("%Y-%m-%d %H:%M")
    CU.result = r
    return r
  end

  CU.GUIDE = {
    "All add-ons together: under 5% is good, 5 to 15% normal in a big fight, more is too much.",
    "One add-on: under 3% (30 ms) is fine, 3 to 10% worth a look, over 10% heavy.",
    "Worst frame: up to 33 ms you hardly notice, from 50 ms on you see a stutter.",
    "Memory costs no FPS. But all together the game can crash near 256 MB: stay under 200.",
    "Worth it? Switch it off, check again in the same place, and compare the FPS.",
    "Stutters now and then: press Catch a stutter and play on. It waits for them.",
  }
  -- the report as lines: { text, level (nil = a plain line), who }
  function CU.Lines()
    local r, out = CU.result, {}
    if not r then return out end
    local function Add(text, level, head) table.insert(out, { text, level, head }) end
    local pct = r.ms / 10
    Add(format("%.0f FPS. All scripts together: %s ms of every second (%s%%).", r.fps, Num(r.ms), Num(pct)))
    Add((pct < 5 and "That is good." or pct < 15 and "Normal in a big fight, a lot for standing around." or "That is too much.")
      .. " Without any add-on: at most " .. (r.gain < 1 and "1" or format("%.0f", r.gain)) .. " FPS more.")
    Add(r.every .. " scripts run on every frame, " .. r.idle .. " of them only to check the time. Worst frame: " .. floor(r.worst + .5) .. " ms.")
    if r.stops > 0 then Add("The game stopped " .. r.stops .. (r.stops == 1 and " time" or " times") .. " to clean up memory, the longest " .. floor(r.stopWorst + .5) .. " ms.") end
    for i, h in ipairs(r.slow) do
      if i > 5 then break end
      Add("Stutter " .. i .. ", " .. floor(h.ms + .5) .. " ms: " .. (h.who and ((h.who == UpsiUI_Folder and "UpsiUI" or h.who) .. " was busy for " .. floor(h.busy + .5) .. " ms of it.")
        or h.clean and "a memory clean-up." or "no add-on. The game was loading something, or your PC was busy."))
    end
    if r.catch and not r.slow[1] then Add("No stutter in " .. floor(r.secs / 60 + .5) .. " minutes.") end
    if not r.fight then Add("You weren't fighting. Check again in a raid or battleground: that is where it counts.") end
    for _, e in ipairs(r.list) do
      local right = Num(e.ms) .. " ms" .. (e.held > 0 and "   " .. Num(e.held) .. " MB" or "")
      Add(e.who == UpsiUI_Folder and "UpsiUI" or e.who, e.level, right)
      for _, s in ipairs(e.say) do Add(s[2], s[1]) end
      if e.level == 2 and e.who ~= CU.GAME and e.who ~= CU.LOST and e.who ~= UpsiUI_Folder then
        Add("Don't need it? Switch it off. Need it? Send this report to its maker.", 0)
      end
    end
    Add("What is good, what is bad?")
    for _, l in ipairs(CU.GUIDE) do Add(l, 0) end
    if r.mem >= 200 then Add("Memory in use now: " .. floor(r.mem) .. " MB. That is a lot: switch off add-ons you don't need.", 2) end
    return out
  end
  local WORD = { [0] = "fine", [1] = "worth a look", [2] = "heavy" }
  function CU.Text()
    local r = CU.result
    if not r then return "" end
    local out = { "UpsiUI add-on check-up, " .. r.when .. ", " .. floor(r.secs + .5) .. " s, UpsiUI " .. tostring(pfUI.version.octo) }
    for _, l in ipairs(CU.Lines()) do
      table.insert(out, l[3] and (l[1] .. " (" .. WORD[l[2]] .. ")  " .. l[3]) or (l[2] and "  - " or "") .. l[1])
    end
    table.insert(out, "Every-frame scripts at 20 a second would save " .. Num(r.save) .. " ms of every second.")
    return table.concat(out, "\n")
  end

  -- ---------------------------------------------------------------- the window
  local ROWS, ROWH, WIDE = 20, 17, 600
  local COL = { [0] = { .35, .9, .45 }, [1] = { 1, .8, .25 }, [2] = { 1, .35, .3 } }
  function CU.Build()
    if CU.window then return CU.window end
    local ar, ag, ab = GetAccentColor()
    local f = CreateFrame("Frame", "pfOctoCheckup", UIParent)
    f:SetToplevel(true)
    CU.window = f
    f:SetFrameStrata("DIALOG")
    f:SetWidth(WIDE)
    f:SetHeight(ROWS * ROWH + 96)
    f:SetPoint("CENTER", 0, 0)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:SetClampedToScreen(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function() this:StartMoving() end)
    f:SetScript("OnDragStop", function() this:StopMovingOrSizing() end)
    f:Hide()
    CreateBackdrop(f, nil, true, .92)
    CreateBackdropShadow(f)
    table.insert(UISpecialFrames, "pfOctoCheckup")
    local function Text(parent, size, just)
      local t = parent:CreateFontString(nil, "OVERLAY", "GameFontWhite")
      t:SetFont(pfUI.font_default, size, "OUTLINE")
      t:SetJustifyH(just or "LEFT")
      return t
    end
    f.title = Text(f, 15)
    f.title:SetPoint("TOPLEFT", 12, -10)
    f.title:SetText("Add-on check-up")
    f.title:SetTextColor(ar, ag, ab)
    f.close = CreateFrame("Button", nil, f, "UIPanelCloseButton")
    f.close:SetWidth(20) f.close:SetHeight(20)
    f.close:SetPoint("TOPRIGHT", 0, 0)
    f.close:SetScript("OnClick", function() f:Hide() end)
    SkinCloseButton(f.close, f, -6, -6)
    local function Btn(label, w, fn)
      local b = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
      b:SetWidth(w) b:SetHeight(20)
      b:SetText(label)
      SkinButton(b)
      b:SetScript("OnClick", fn)
      return b
    end
    f.go = Btn("Start", 110, function() if CU.till then CU.Stop(true) else CU.Start() end end)
    f.go:SetPoint("TOPLEFT", 12, -34)
    f.copy = Btn("Copy report", 110, function() CU.Copy() end)
    f.copy:SetPoint("LEFT", f.go, "RIGHT", 6, 0)
    f.bar = CreateFrame("StatusBar", nil, f)
    f.hunt = Btn("Catch a stutter", 120, function() CU.offset = 0 CU.Start(nil, true) end)
    f.hunt:SetPoint("LEFT", f.copy, "RIGHT", 6, 0)
    f.bar:SetPoint("TOPLEFT", f.hunt, "TOPRIGHT", 8, -1)
    f.bar:SetPoint("BOTTOMRIGHT", f, "TOPRIGHT", -12, -53)
    f.bar:SetStatusBarTexture(pfUI.media["img:bar"])
    f.bar:SetStatusBarColor(ar, ag, ab, .8)
    f.bar:SetMinMaxValues(0, 1)
    CreateBackdrop(f.bar)
    f.bar.text = Text(f.bar, 11, "CENTER")
    f.bar.text:SetPoint("CENTER", 0, 0)
    f.intro = Text(f, 12)
    f.intro:SetPoint("TOPLEFT", 14, -74)
    f.intro:SetWidth(WIDE - 28)
    f.intro:SetJustifyV("TOP")
    f.rows = {}
    for i = 1, ROWS do
      local r = CreateFrame("Frame", nil, f)
      r:SetHeight(ROWH)
      r:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -66 - (i - 1) * ROWH)
      r:SetPoint("TOPRIGHT", f, "TOPRIGHT", -26, -66 - (i - 1) * ROWH)
      r.bg = r:CreateTexture(nil, "BACKGROUND")
      r.bg:SetAllPoints()
      r.bg:SetTexture(1, 1, 1, .07)
      r.dot = r:CreateTexture(nil, "ARTWORK")
      r.dot:SetWidth(4)
      r.dot:SetPoint("TOPLEFT", 0, 0)
      r.dot:SetPoint("BOTTOMLEFT", 0, 0)
      r.text = Text(r, 12)
      r.right = Text(r, 11, "RIGHT")
      r.right:SetPoint("RIGHT", -4, 0)
      r.right:SetTextColor(.75, .75, .75)
      f.rows[i] = r
    end
    local bar = CreateFrame("Slider", nil, f)
    f.slide = bar
    bar:SetOrientation("VERTICAL")
    bar:SetWidth(10)
    bar:SetPoint("TOPRIGHT", f, "TOPRIGHT", -12, -66)
    bar:SetHeight(ROWS * ROWH)
    bar.bg = bar:CreateTexture(nil, "BACKGROUND")
    bar.bg:SetAllPoints(bar)
    bar.bg:SetTexture(0, 0, 0, .5)
    bar.thumb = bar:CreateTexture(nil, "OVERLAY")
    bar.thumb:SetTexture(ar, ag, ab, .9)
    bar.thumb:SetWidth(10)
    bar.thumb:SetHeight(30)
    bar:SetThumbTexture(bar.thumb)
    bar:SetValueStep(1)
    bar:SetMinMaxValues(0, 0)
    bar:SetValue(0)
    bar:SetScript("OnValueChanged", function()
      if CU.syncing then return end
      CU.offset = floor((this:GetValue() or 0) + .5)
      CU.Paint()
    end)
    f:EnableMouseWheel(1)
    f:SetScript("OnMouseWheel", function() CU.offset = max(0, (CU.offset or 0) - arg1 * 3) CU.Paint() end)
    f.note = Text(f, 11)
    f.note:SetPoint("BOTTOMLEFT", 12, 8)
    f.note:SetTextColor(.65, .65, .65)
    return f
  end

  function CU.Paint()
    local f = CU.window
    if not f or not f:IsShown() then return end
    local run, r = CU.till, CU.result
    f.go:SetText(run and "Stop" or r and "Check again" or "Start")
    if run then
      local part = min(1, (GT() - CU.from) / (run - CU.from))
      f.bar:Show()
      f.bar:SetValue(part)
      f.bar.text:SetText((CU.catch and "Stutters: " .. table.getn(CU.slow) .. " of " .. CU.WANT .. ", " or "Play on: ")
        .. max(0, math.ceil(run - GT())) .. " s left")
      f.hunt:Disable()
    else
      f.bar:Hide()
      f.hunt:Enable()
    end
    if r and not run then f.copy:Enable() else f.copy:Disable() end
    if r and not run then f.intro:Hide() else
      f.intro:SetText(run and "Measuring. Close this window if you like: it opens again when it is done."
        or "Play for a minute as you always do, best in a fight. Then you see here what each add-on costs you, and which ones to look at.\n\n"
        .. "The game stutters now and then? Press Catch a stutter and play on: it waits up to 10 minutes for three of them and "
        .. "tells you what was busy each time.\n\n"
        .. "It only measures: nothing is changed or switched off. It costs a little speed while it runs.")
      f.intro:Show()
    end
    local lines = r and not run and CU.Lines() or {}
    local n = table.getn(lines)
    local most = max(0, n - ROWS)
    CU.offset = min(CU.offset or 0, most)
    CU.syncing = true
    f.slide:SetMinMaxValues(0, most)
    f.slide:SetValue(CU.offset)
    CU.syncing = nil
    if most > 0 then f.slide:Show() else f.slide:Hide() end
    for i, row in ipairs(f.rows) do
      local l = lines[i + CU.offset]
      if l then
        local head = l[3]
        local c = COL[l[2] or 0]
        row.text:ClearAllPoints()
        row.text:SetPoint("LEFT", head and 10 or l[2] and 22 or 2, 0)
        PW.Fit(row.text, l[1], WIDE - (head and 220 or 66))
        if head then row.text:SetTextColor(c[1], c[2], c[3]) else row.text:SetTextColor(.92, .92, .92) end
        row.right:SetText(head or "")
        row.dot:SetTexture(c[1], c[2], c[3], 1)
        if head then row.bg:Show() row.dot:Show() else row.bg:Hide() row.dot:Hide() end
        row:Show()
      else
        row:Hide()
      end
    end
    local told = type(_G.DucielPerf_FuncSource) == "function"
    f.note:SetText(r and not run and (told and "Red = heavy, yellow = worth a look, green = fine."
      or "With DucielPerf (Octo Installer) more scripts can be told apart.") or "")
  end

  function CU.Copy()
    if not CU.result then return end
    local lines = {}
    for l in string.gfind(CU.Text() .. "\n", "([^\n]*)\n") do table.insert(lines, l) end
    PW.snap = { lines = lines, parts = { { 1, table.getn(lines) } }, done = {}, at = 1, made = GT() }
    PW.ShowPart(1)
  end
  function CU.Open()
    CU.Build():Show()
    CU.Paint()
  end
  -- done while the window was shut: it opens (not in a fight: a line in chat, then)
  local stop = CU.Stop
  function CU.Stop(cancel)
    if not CU.till then return end
    stop(cancel)
    if cancel or not CU.result then return end
    if UnitAffectingCombat("player") then
      DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r The add-on check-up is done: /upsiperf check")
    else
      CU.Open()
    end
  end

  -- ---------------------------------------------------------------- part by part (24 Dec 2026)
  -- A script timer cannot see what the client does because of our calls (layout, text, drawing). This can: in one fight
  -- each part of pfUI is off for a few seconds, with everything on before and after, and only the frame rate is read.
  -- /pfperf parts ; again = stop. The result is said in chat and kept in pfUI_cache.perfparts.
  -- (three short rounds, not one long one: the fight itself goes up and down more than most parts cost)
  -- (it starts by itself once no more nameplates come up: a crowd still arriving made the first rounds look cheap; and it
  -- ends with TIME seconds of timing every script of ours by event, for pfUI_cache.perfdetail)
  local PT = { SECS = 2, SETTLE = .4, ROUNDS = 3, WAIT = 5, LONGEST = 40, TIME = 8 }
  PF.parts = PT
  PT.TIMED = { "OnUpdate", "OnEvent", "OnValueChanged", "OnShow", "OnHide", "OnSizeChanged" }
  local function Tag(f)
    local p = f
    for _ = 1, 10 do
      if not p or p == UIParent or p == WorldFrame then return end
      if PF.tags[p] then return tostring(PF.tags[p]) end
      -- (made outside a module: libs, macros, rankings by their file)
      local at = pfUI.prof and pfUI.prof.where and pfUI.prof.where[p]
      if at then return string.lower((string.gsub(at, "/", "\\"))) end
      p = p.GetParent and p:GetParent()
    end
  end
  local function Is(list)
    return function(f)
      local t = Tag(f)
      if not t then return end
      for _, m in ipairs(list) do if string.find(t, m) then return true end end
    end
  end
  local function Plates(off)
    local NP = pfUI.nameplates
    if not NP then return end
    if off then
      PT.np = { NP.OnUpdate, NP.OnDataChanged, NP.QuickHealth }
      NP.OnUpdate, NP.OnDataChanged, NP.QuickHealth = function() end, function() end, function() return true end
    elseif PT.np then
      NP.OnUpdate, NP.OnDataChanged, NP.QuickHealth = PT.np[1], PT.np[2], PT.np[3]
      PT.np = nil
    end
    for _, f in ipairs({ WorldFrame:GetChildren() }) do
      local n = f.nameplate
      if n and n.original then
        if off then n:Hide() else n.eventcache, n.calmAt = true, nil n:Show() end
      end
    end
  end
  PT.LIST = {
    { "Nameplates", nil, Plates },
    { "Combat text", Is({ "^sct" }) },
    { "Damage meter and rankings", Is({ "^meters", "^octorank" }) },
    { "Unit frames", Is({ "^unitframes", "^player", "^target", "^group", "^raid", "^focus", "^pet" }) },
    { "Cooldown bars, DoTs, buffs", Is({ "^cdm", "^dots", "^rinse", "^buff", "^procs", "^swing" }) },
    { "Macros and their debuff watch", Is({ "scrm\\" }) },
    { "Shared helpers (libs)", Is({ "libs\\", "api\\" }) },
    { "The game's combat log window", function(f) return f == _G.ChatFrame2 end },
    { "All of UpsiUI's scripts", function(f) return CU.Owner(f) == UpsiUI_Folder end },
    { "The whole interface hidden", nil, function(off) if off then UIParent:Hide() else UIParent:Show() end end },
  }
  local held, jobs
  function PT.Off(p)
    PT.cur = p
    if p[3] then p[3](true) return end
    held, jobs = {}, {}
    Each(function(f)
      if f == PT.driver then return end
      local good, mine = pcall(p[2], f)
      if not (good and mine) then return end
      for _, s in ipairs(PW.SCRIPTS) do
        local ok, fn = pcall(f.GetScript, f, s)
        if ok and type(fn) == "function" and pcall(f.SetScript, f, s, nil) then table.insert(held, { f, s, fn }) end
      end
      -- (the parts on the shared clock)
      if f.octoEvery then
        table.insert(jobs, { f, f.octoEvery })
        f.octoEvery = function() end
        jobs[table.getn(jobs)][3] = f.octoEvery
      end
    end)
  end
  function PT.On()
    local p = PT.cur
    PT.cur = nil
    if not p then return end
    if p[3] then p[3](false) return end
    for _, h in ipairs(held) do
      -- (a script somebody set meanwhile stays)
      local ok, cur = pcall(h[1].GetScript, h[1], h[2])
      if ok and not cur then pcall(h[1].SetScript, h[1], h[2], h[3]) end
    end
    for _, j in ipairs(jobs) do if j[1].octoEvery == j[3] then j[1].octoEvery = j[2] end end
    held, jobs = nil, nil
  end
  local function Say(t) DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r " .. t) end
  local function Crowd()
    local c = pfUI.plates and pfUI.plates.crowd
    return c and c.n or 0
  end

  -- every script of ours timed for a few seconds, one line per script and event
  local timed
  function PT.TimeOn()
    PW.Calibrate()
    local dps = rawget(_G, "debugprofilestop")
    local clock = type(dps) == "function" and pcall(dps) and dps or PW.Clock
    local names = {}
    timed = { data = {}, set = {}, jobs = {}, frames = 0, from = GT(), kb = 0, mem = gcinfo and gcinfo() or 0 }
    local data = timed.data
    local function Wrap(fn, label, events)
      return function(a1, a2, a3, a4, a5, a6, a7, a8, a9)
        local ev = events and _G.event or ""
        local t0 = clock()
        fn(a1, a2, a3, a4, a5, a6, a7, a8, a9)
        local dt = clock() - t0 - PW.over
        local key = label .. " " .. tostring(ev)
        local r = data[key]
        if not r then r = { 0, 0, 0 } data[key] = r end
        if dt < 0 then dt = 0 end
        r[1], r[2] = r[1] + dt, r[2] + 1
        if dt > r[3] then r[3] = dt end
      end
    end
    Each(function(f)
      if f == PT.driver then return end
      local plate = f.nameplate and "a nameplate"
      if not plate and f.GetParent then
        local p = f:GetParent()
        if p and p.nameplate and p.nameplate.original and p.nameplate.original.healthbar == f then plate = "a nameplate's health" end
      end
      if f == _G.ChatFrame2 then plate = "the combat log window" .. (f:IsVisible() and " (open)" or " (hidden)") end
      if not plate then
        local good, who = pcall(CU.Owner, f)
        if not good or who ~= UpsiUI_Folder then return end
      end
      local label = plate
      if not label then
        label = Tag(f) or "?"
        local n = f.GetName and f:GetName()
        if not n then
          names[label] = (names[label] or 0) + 1
          n = "#" .. names[label]
        end
        label = label .. " " .. n
      end
      for _, s in ipairs(PT.TIMED) do
        local ok, fn = pcall(f.GetScript, f, s)
        if ok and type(fn) == "function" then
          local w = Wrap(fn, label .. " " .. s, s == "OnEvent")
          if pcall(f.SetScript, f, s, w) then table.insert(timed.set, { f, s, fn, w }) end
        end
      end
      if f.octoEvery then
        local j = { f, f.octoEvery }
        f.octoEvery = Wrap(j[2], label .. " clock")
        j[3] = f.octoEvery
        table.insert(timed.jobs, j)
      end
    end)
    local CR = rawget(_G, "CleveRoids")
    if type(CR) == "table" and type(CR.TestForAllActiveActions) == "function" then
      timed.cr = CR.TestForAllActiveActions
      timed.crw = Wrap(timed.cr, "(part of the above) all macros tested")
      CR.TestForAllActiveActions = timed.crw
    end
  end
  function PT.TimeOff()
    if not timed then return end
    local t = timed
    timed = nil
    for _, h in ipairs(t.set) do
      local ok, cur = pcall(h[1].GetScript, h[1], h[2])
      if ok and cur == h[4] then pcall(h[1].SetScript, h[1], h[2], h[3]) end
    end
    for _, j in ipairs(t.jobs) do if j[1].octoEvery == j[3] then j[1].octoEvery = j[2] end end
    if t.cr and _G.CleveRoids.TestForAllActiveActions == t.crw then _G.CleveRoids.TestForAllActiveActions = t.cr end
    local out, all, calls, events = {}, 0, 0, {}
    for k, r in pairs(t.data) do
      table.insert(out, { k, r[1], r[2], r[3] })
      -- (the shared clock's own line already holds the parts that run on it)
      if not string.find(k, "^%(part") and not string.find(k, " clock $") then all, calls = all + r[1], calls + r[2] end
      local _, _, ev = string.find(k, " OnEvent ([%u_]+)$")
      if ev then
        local e = events[ev]
        if not e then e = { ev, 0, 0, 0 } events[ev] = e end
        e[2], e[3], e[4] = e[2] + r[1], e[3] + r[2], e[4] + 1
      end
    end
    table.sort(out, function(a, b) return a[2] > b[2] end)
    local frames = math.max(1, t.frames)
    local lines = { format("%d frames in %.1f s, %d plates, our scripts %.1f ms a frame, %.0f calls and %.0f KB a frame", t.frames, GT() - t.from, Crowd(),
      all / frames, calls / frames, t.kb / frames) }
    for i = 1, math.min(60, table.getn(out)) do
      local r = out[i]
      table.insert(lines, format("%.2f ms a frame, %.1f calls, worst %.1f ms: %s", r[2] / frames, r[3] / frames, r[4], r[1]))
    end
    local ev = {}
    for _, e in pairs(events) do table.insert(ev, e) end
    table.sort(ev, function(a, b) return a[3] > b[3] end)
    for i = 1, math.min(25, table.getn(ev)) do
      table.insert(lines, format("event %s: %.1f calls and %.2f ms a frame, %d listeners", ev[i][1], ev[i][3] / frames, ev[i][2] / frames, ev[i][4]))
    end
    return lines
  end

  function PT.Start()
    if CU.till then Say("The add-on check-up is running: let it finish first.") return end
    if PW.Hooked() > 0 then PW.Unhook() end
    Names()
    PT.res, PT.step = {}, 0
    PT.from = GT()
    PT.n = nil
    PT.wait = { from = GT(), at = GT(), high = 0 }
    PT.low, PT.high = nil, nil
    PT.driver:Show()
    Say("Comparing the parts of UpsiUI, about " .. floor(((table.getn(PT.LIST) * 2 * PT.ROUNDS + 1) * (PT.SECS + PT.SETTLE) + PT.TIME) / 60 * 10 + .5) / 10
      .. " minutes. It starts when no more nameplates come up. Things go off and come back by themselves: keep fighting, keep the camera still. /upsiperf parts stops it.")
    if PF.profiling then Say("The CPU profiler is on and slows everything: /upsiperf off first gives better numbers.") end
  end
  function PT.Stop(quiet)
    PT.driver:Hide()
    PT.On()
    PT.TimeOff()
    if not quiet then Say("Stopped, everything is back on.") end
  end
  function PT.Report()
    local out = {}
    local n = table.getn(PT.LIST)
    for i, p in ipairs(PT.LIST) do
      local on, off, low, high = 0, 0, nil, nil
      for round = 0, PT.ROUNDS - 1 do
        local k = (round * n + i) * 2
        local a, b = (PT.res[k - 1] + PT.res[k + 1]) / 2, PT.res[k]
        on, off = on + a / PT.ROUNDS, off + b / PT.ROUNDS
        if not low or a - b < low then low = a - b end
        if not high or a - b > high then high = a - b end
      end
      table.insert(out, { p[1], on, off, on - off, low, high })
    end
    table.sort(out, function(a, b) return a[4] > b[4] end)
    local lines = { "UpsiUI " .. tostring(pfUI.version.octo) .. " part by part, " .. date("%Y-%m-%d %H:%M") .. (PT.high and format(", %d to %d nameplates up", PT.low, PT.high) or "") .. (PF.profiling and " (CPU profiler on)" or "") }
    for _, r in ipairs(out) do
      table.insert(lines, format("%s: %.1f FPS without, %.1f with (costs %.1f ms a frame; rounds %.0f to %.0f)", r[1], 1000 / r[3], 1000 / r[2], r[4], r[5], r[6]))
    end
    return lines
  end
  function PT.Finish()
    PT.driver:Hide()
    local detail, lines = PT.TimeOff(), PT.Report()
    if type(pfUI_cache) == "table" then
      pfUI_cache.perfparts = table.concat(lines, "\n")
      pfUI_cache.perfdetail = table.concat(detail or {}, "\n")
    end
    for _, l in ipairs(lines) do Say(l) end
    Say("Done, everything is back on. Type /reload after the fight: some numbers on screen missed a few seconds.")
  end
  PT.driver = CreateFrame("Frame")
  PT.driver:Hide()
  PT.driver:SetScript("OnUpdate", function()
    local now = GT()
    if PT.wait then
      local w, n = PT.wait, Crowd()
      if n > w.high + 2 then w.high, w.at = n, now end
      if now - w.at < PT.WAIT and now - w.from < PT.LONGEST then return end
      PT.wait, PT.from = nil, now
      Say("Started, " .. n .. " nameplates up.")
      return
    end
    if timed then
      timed.frames = timed.frames + 1
      local mem = gcinfo and gcinfo() or 0
      if mem > timed.mem then timed.kb = timed.kb + mem - timed.mem end
      timed.mem = mem
      if now - timed.from >= PT.TIME then PT.Finish() end
      return
    end
    if now - PT.from < PT.SETTLE then return end
    if not PT.n then PT.n, PT.at = 0, now return end
    PT.n = PT.n + 1
    if now - PT.at < PT.SECS then return end
    table.insert(PT.res, (now - PT.at) * 1000 / PT.n)
    if not PT.cur then
      local n = Crowd()
      if not PT.low or n < PT.low then PT.low = n end
      if not PT.high or n > PT.high then PT.high = n end
    end
    PT.On()
    PT.step, PT.n = PT.step + 1, nil
    local parts = table.getn(PT.LIST)
    if PT.step > parts * 2 * PT.ROUNDS then
      PT.TimeOn()
      return
    end
    -- (odd steps: a part off; even: all on)
    if math.mod(PT.step, 2) == 1 then PT.Off(PT.LIST[math.mod((PT.step - 1) / 2, parts) + 1]) end
    PT.from = GT()
  end)
  PT.driver:RegisterEvent("PLAYER_LEAVING_WORLD")
  PT.driver:SetScript("OnEvent", function() if this:IsShown() then PT.Stop(true) end end)

  local old = SlashCmdList.PFPERF
  SlashCmdList.PFPERF = function(msg)
    local m = string.lower(msg or "")
    if m == "parts" then if PT.driver:IsShown() then PT.Stop() else PT.Start() end return end
    if m == "stutter" then
      CU.Open()
      if CU.till then CU.Stop(true) else CU.Start(nil, true) end
      return
    end
    if m == "check" or m == "checkup" or m == "check-up" then CU.Open() return end
    old(msg)
  end
end)
