if UpsiUI_Skip then return end pfUI:RegisterModule("dll-extras", "vanilla", function ()
  -- UpsiUI :: what the DLLs can do and no add-on used yet (1 Jan 2027, user: "add full support in our QoL section for
  -- all dlls and what they can do ... colour options for stuff we can change"). Three small things, all off until
  -- picked; off = no events, no timer. Their settings: Quality of Life > DLLs (modules\dll-options.lua).
  --   pfUI.groundring  a ring on the ground under your target and round you (DucielPerf: DP_AttachGroundShape; the DLL
  --                    makes it follow, we only say when). Spec: git.duciel.dev/duciel/DucielPerf/wiki/Area-drawings
  --   pfUI.mapdots     your group as dots in class colours on the minimap, and mailboxes, bankers ... (VanillaHelpers:
  --                    SetUnitBlip / SetObjectTypeBlip; it cannot tint a picture: one file per colour, img\blips,
  --                    tools\MakeBlips.pl)
  --   Clickthrough     SuperWoW's click through empty corpses; it forgets it at every start
  local function Fn(name) return type(_G[name]) == "function" end
  local function Num(v, d) return tonumber(v) or d end
  local function Col(str)
    local r, g, b, a = pfUI.api.GetStringColor(str or "")
    return tonumber(r) or 1, tonumber(g) or 1, tonumber(b) or 1, tonumber(a) or 1
  end

  -- ---------------------------------------------------------------- rings on the ground
  local R = { ids = {}, guid = {} }
  pfUI.groundring = R
  R.Col = Col
  local function G() return C.groundring end
  function R.Can() return Fn("DP_AttachGroundShape") and Fn("DP_RemoveModel") end

  local FACTION = { enemy = { .95, .2, .15 }, neutral = { 1, .85, .2 }, friend = { .25, .9, .35 } }
  function R.Colour(kind)
    local S = G()
    local mode = S[kind .. "_colormode"]
    local r, g, b = Col(S[kind .. "_color"])
    if mode == "custom" then return r, g, b end
    local unit = kind == "me" and "player" or "target"
    if kind == "me" or UnitIsPlayer(unit) then
      local _, class = UnitClass(unit)
      local c = class and RAID_CLASS_COLORS[class]
      if c and (kind == "me" or mode == "class") then return c.r, c.g, c.b end
    end
    local side = UnitIsFriend("player", unit) and "friend" or (UnitReaction(unit, "player") == 4 and "neutral") or "enemy"
    return FACTION[side][1], FACTION[side][2], FACTION[side][3]
  end
  function R.Spec(kind)
    local S = G()
    local r, g, b = R.Colour(kind)
    local s = { shape = "circle", radius = Num(S[kind .. "_radius"], 2), r = r, g = g, b = b,
      fill = Num(S[kind .. "_fill"], .15), edge = Num(S[kind .. "_edge"], .9) }
    local look = S[kind .. "_look"]
    if look == "dash" then s.dash, s.dashGap = .8, .5
    elseif look == "stripe" then s.stripes, s.stripeGap, s.stripeAngle = .5, .8, 45 end
    return s
  end
  -- should it be there now
  function R.Wanted(kind)
    local S = G()
    if R.trying then return kind == "me" or UnitExists("target") and not UnitIsUnit("target", "player") end
    if S[kind] ~= "1" then return false end
    if S[kind .. "_combat"] == "1" and not UnitAffectingCombat("player") then return false end
    if kind == "me" then return true end
    if not UnitExists("target") or UnitIsUnit("target", "player") then return false end
    if S.target_who == "enemy" then return UnitCanAttack("player", "target") and true or false end
    if S.target_who == "friend" then return UnitIsFriend("player", "target") and true or false end
    return true
  end
  function R.Clear(kind)
    local id = R.ids[kind]
    R.ids[kind], R.guid[kind] = nil, nil
    if id then pcall(_G.DP_RemoveModel, id) end
  end
  -- true: there as it should be; false: the DLL would not (not in the world yet, no such unit near)
  function R.Draw(kind)
    if not R.Can() then return true end
    if not R.Wanted(kind) then R.Clear(kind) return true end
    local unit = kind == "me" and "player" or "target"
    local _, guid = UnitExists(unit)
    if type(guid) ~= "string" then guid = nil end
    if R.ids[kind] and guid and R.guid[kind] == guid and Fn("DP_UpdateGroundShape") then
      local ok, done = pcall(_G.DP_UpdateGroundShape, R.ids[kind], R.Spec(kind))
      if ok and done then return true end
    end
    R.Clear(kind)
    local ok, id = pcall(_G.DP_AttachGroundShape, R.Spec(kind), guid or unit)
    if not (ok and id) then return false end
    R.ids[kind], R.guid[kind] = id, guid
    return true
  end

  local f = CreateFrame("Frame")
  R.f = f
  f:Hide()
  -- (only shown while something is waiting: a ring the DLL would not draw yet, or the end of a try)
  f:SetScript("OnUpdate", function()
    local now = GetTime()
    if now < (this.at or 0) then return end
    this.at = now + 1
    if R.trying and now >= R.trying then
      R.trying = nil
      R.Draw("target")
    end
    local there = R.Draw("me")
    this.tries = (this.tries or 0) + 1
    if not R.trying and (there or this.tries > 8) then this:Hide() end
  end)
  local function Wait(sec)
    f.at, f.tries = GetTime() + sec, 0
    f:Show()
  end
  f:SetScript("OnEvent", function()
    if event == "PLAYER_ENTERING_WORLD" then
      -- (a loading screen takes every model away)
      R.ids, R.guid = {}, {}
      Wait(1)
      R.Draw("target")
    elseif event == "PLAYER_TARGET_CHANGED" then R.Draw("target")
    else R.Draw("target") R.Draw("me") end
  end)
  local EVENTS = { "PLAYER_ENTERING_WORLD", "PLAYER_TARGET_CHANGED", "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED" }
  function R.Apply()
    local on = R.Can() and (G().target == "1" or G().me == "1")
    for _, e in ipairs(EVENTS) do if on then f:RegisterEvent(e) else f:UnregisterEvent(e) end end
    R.Draw("target")
    if not R.Draw("me") then Wait(1) end
  end
  -- both for sec seconds, also when they are off
  function R.Try(sec)
    if not R.Can() then return false end
    R.trying = GetTime() + (sec or 10)
    R.Draw("target")
    R.Draw("me")
    Wait(1)
    return true
  end

  -- ---------------------------------------------------------------- dots on the minimap
  local D = { done = {}, set = {} }
  pfUI.mapdots = D
  local IMG = pfUI_DIR .. "img\\blips\\"
  local function M() return C.mapdots end
  D.COLOURS = { { "red", "Red" }, { "orange", "Orange" }, { "yellow", "Yellow" }, { "green", "Green" }, { "cyan", "Cyan" },
    { "blue", "Blue" }, { "purple", "Purple" }, { "pink", "Pink" }, { "white", "White" } }
  -- { settings key, the DLL's name for it, ours }
  D.KINDS = { { "mailbox", "Mailbox", "Mailboxes" }, { "banker", "Banker", "Bankers" }, { "auctioneer", "Auctioneer", "Auctioneers" },
    { "flightmaster", "Flight Master", "Flight masters" }, { "innkeeper", "Innkeeper", "Innkeepers" }, { "repair", "Repair", "Repairs" },
    { "trainer", "Trainer", "Trainers" }, { "vendor", "Vendor", "Vendors" }, { "brainwasher", "Brainwashing", "Brainwashing device" } }
  function D.Can() return Fn("SetUnitBlip") and Fn("SetObjectTypeBlip") end
  -- WeirdUtils puts its own pictures on the same things: then they are its business
  function D.Taken() return pfUI.weirdutils and pfUI.weirdutils.Version and pfUI.weirdutils.Version("minimapicons") and true or false end

  function D.Kinds()
    if not D.Can() or D.Taken() then return end
    for _, k in ipairs(D.KINDS) do
      local want = M()[k[1]]
      want = want and want ~= "off" and (want .. Num(M().scale, 1)) or nil
      if want ~= D.set[k[1]] then
        if want then pcall(_G.SetObjectTypeBlip, k[2], IMG .. M()[k[1]] .. ".tga", Num(M().scale, 1))
        else pcall(_G.SetObjectTypeBlip, k[2]) end
        D.set[k[1]] = want
      end
    end
  end

  local RAID, PARTY = {}, {}
  for i = 1, 40 do RAID[i] = "raid" .. i end
  for i = 1, 4 do PARTY[i] = "party" .. i end
  -- a dot can only be given to somebody near enough to be seen; the DLL keeps it from then on
  function D.Group()
    local n, list = GetNumRaidMembers(), RAID
    if n == 0 then n, list = GetNumPartyMembers(), PARTY end
    local mode = M().group
    local scale = Num(M().groupscale, 1)
    for i = 1, n do
      local u = list[i]
      if UnitExists(u) and UnitIsVisible(u) and not UnitIsUnit(u, "player") then
        local _, key = UnitExists(u)
        if type(key) ~= "string" then key = UnitName(u) end
        local tex = mode
        if mode == "class" then
          local _, class = UnitClass(u)
          tex = class and string.lower(class) or "white"
        end
        if key and D.done[key] ~= tex .. scale and pcall(_G.SetUnitBlip, u, IMG .. tex .. ".tga", scale) then
          D.done[key] = tex .. scale
        end
      end
    end
  end
  -- who left the group gets their usual look back (SuperWoW only: it can name them by GUID)
  function D.Left()
    local here = {}
    for _, list in ipairs({ PARTY, RAID }) do
      for _, u in ipairs(list) do
        local is, key = UnitExists(u)
        if is then here[type(key) == "string" and key or UnitName(u) or ""] = true end
      end
    end
    for key in pairs(D.done) do
      if not here[key] then
        if string.sub(key, 1, 2) == "0x" then pcall(_G.SetUnitBlip, key) end
        D.done[key] = nil
      end
    end
  end
  -- the game's own dots again, for everyone we can still name
  function D.Undo()
    for key in pairs(D.done) do
      if string.sub(key, 1, 2) == "0x" then pcall(_G.SetUnitBlip, key) end
    end
    for _, list in ipairs({ PARTY, RAID }) do
      for _, u in ipairs(list) do if next(D.done) and UnitExists(u) then pcall(_G.SetUnitBlip, u) end end
    end
    D.done = {}
  end

  local m = CreateFrame("Frame")
  D.f = m
  m:Hide()
  m:SetScript("OnUpdate", function()
    if (this.at or 0) > GetTime() then return end
    this.at = GetTime() + 2
    D.Group()
  end)
  local function Grouped() return GetNumRaidMembers() > 0 or GetNumPartyMembers() > 0 end
  m:SetScript("OnEvent", function()
    if event == "PLAYER_ENTERING_WORLD" then
      D.done, D.set = {}, {}
      D.Kinds()
    elseif next(D.done) then D.Left() end
    if M().group ~= "off" and Grouped() then m:Show()
    else
      m:Hide()
      if next(D.done) then D.Undo() end
    end
  end)
  function D.Apply()
    local group = D.Can() and M().group ~= "off"
    local any = group
    if D.Can() then for _, k in ipairs(D.KINDS) do if (M()[k[1]] or "off") ~= "off" then any = true end end end
    for _, e in ipairs({ "PARTY_MEMBERS_CHANGED", "RAID_ROSTER_UPDATE" }) do if group then m:RegisterEvent(e) else m:UnregisterEvent(e) end end
    if any then m:RegisterEvent("PLAYER_ENTERING_WORLD") else m:UnregisterEvent("PLAYER_ENTERING_WORLD") end
    D.Kinds()
    if group and Grouped() then m.at = nil m:Show()
    else
      m:Hide()
      if next(D.done) then D.Undo() end
    end
  end

  -- ---------------------------------------------------------------- SuperWoW: click through empty corpses
  function pfUI.Clickthrough(on)
    if Fn("Clickthrough") then pcall(_G.Clickthrough, on and 1 or 0) end
  end

  R.Apply()
  D.Apply()
  if C.superwow.clickthrough == "1" then pfUI.Clickthrough(true) end
end)
