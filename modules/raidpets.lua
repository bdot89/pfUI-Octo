if UpsiUI_Skip then return end pfUI:RegisterModule("raidpets", "vanilla:tbc", function ()
  -- (14 Dec 2026, user: "I also want to make a custom pet frame people can load up shows all pets in part and raid clean
  -- matches raid frames easily enabled if you want") Raid pets: one box (pfRaidPetCluster in Move Frames) with every
  -- pet of the party or raid, drawn with the raid frames' own settings (C.unitframes.raid: size, look, colours), so it
  -- always matches them. Off unless switched on (C.unitframes.raidpets, opt-in; Unit Frames > Raid). Frames are made
  -- the first time they are wanted. Pets fill the slots in order, no gaps; the grid has as many columns as the raid
  -- frames' layout.
  if C.unitframes.disable == "1" then return end

  local RP = CreateFrame("Frame", "pfRaidPetUpdater", UIParent)
  pfUI.uf.raidpets = RP
  RP.frames = {}

  local cluster = CreateFrame("Frame", "pfRaidPetCluster", UIParent)
  cluster:SetFrameLevel(20)
  cluster:SetWidth(120)
  cluster:SetHeight(20)
  cluster:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", 6, (tonumber(C.chat.left.height) or 120) + 260)
  RP.cluster = cluster

  local MAX = 40
  local function On() return C.unitframes.raidpets == "1" end
  local function Cols()
    local _, _, x = string.find(C.unitframes.raid.raidlayout or "8x5", "(%d+)x")
    return math.max(1, tonumber(x) or 8)
  end
  -- (17 Dec 2026, Iso: "can only be resized") the grid: per line, filled by rows or columns, which way it grows.
  -- "raid" (the default) = the raid frames' columns and growth, as before; "own" = Unit Frames > Raid layout > Raid pets.
  function RP.Grid()
    local u, cfg = C.unitframes, C.unitframes.raid
    if u.rp_layout == "own" then
      return math.max(1, math.min(MAX, tonumber(u.rp_count) or 8)), u.rp_fill == "vertical",
        u.rp_growy == "DOWN", u.rp_growx == "LEFT"
    end
    return Cols(), false, cfg.o_growy == "DOWN", cfg.o_growx == "LEFT"
  end

  -- the pet units there are now, in order
  local function Units()
    local out = {}
    if UnitInRaid("player") then
      for i = 1, (GetNumRaidMembers() or 0) do
        if UnitExists("raidpet" .. i) then table.insert(out, { "raidpet", i }) end
      end
    else
      if UnitExists("pet") then table.insert(out, { "pet", "" }) end
      for i = 1, (GetNumPartyMembers() or 0) do
        if UnitExists("partypet" .. i) then table.insert(out, { "partypet", i }) end
      end
    end
    return out
  end

  local function Frame(i)
    if RP.frames[i] then return RP.frames[i] end
    local f = pfUI.uf:CreateUnitFrame("RaidPet", i, C.unitframes.raid)
    f:SetParent(cluster)
    f:SetFrameLevel(5)
    f.cache_raid = 0
    RP.frames[i] = f
    return f
  end

  local function Layout(n)
    local rawborder, default_border = GetBorderSize("unitframes")
    local cfg = C.unitframes.raid
    local w = (tonumber(cfg.width) or 50) + 2 * default_border
    local h = (tonumber(cfg.height) or 30) + math.max(0, tonumber(cfg.pheight) or 0) + 2 * default_border
    local f1 = RP.frames[1]
    if f1 and f1:GetWidth() > 0 then w, h = f1:GetWidth() + 2 * default_border, f1:GetHeight() + 2 * default_border end
    local pad = (tonumber(cfg.raidpadding) or 0) * GetPerfectPixel()
    local per, vertical, down, left = RP.Grid()
    local corner = (down and "TOP" or "BOTTOM") .. (left and "RIGHT" or "LEFT")
    local sx, sy = left and -1 or 1, down and -1 or 1
    for i, f in ipairs(RP.frames) do
      local a, b = math.mod(i - 1, per), floor((i - 1) / per)
      local c, r = a, b
      if vertical then c, r = b, a end
      f:ClearAllPoints()
      f:SetPoint(corner, cluster, corner, sx * c * (pad + w), sy * r * (pad + h))
    end
    local shown = math.max(1, n)
    local along, lines = math.min(shown, per), math.ceil(shown / per)
    local cw, rows = along, lines
    if vertical then cw, rows = lines, along end
    cluster:SetWidth(math.max(10, cw * (pad + w) - pad))
    cluster:SetHeight(math.max(10, rows * (pad + h) - pad))
  end

  function RP:UpdateConfig()
    if not On() then
      for _, f in ipairs(RP.frames) do f.label, f.id = "", "" f:UpdateVisibility() end
      cluster:Hide()
      return
    end
    cluster:Show()
    for _, f in ipairs(RP.frames) do f:UpdateConfig() f:UpdateFrameSize() end
    RP:Fill()
  end

  -- each pet to the next slot; slots past the last pet empty
  function RP:Fill()
    if not On() then return end
    if InCombatLockdown and InCombatLockdown() then RP.later = true return end
    local units = Units()
    local n = table.getn(units)
    -- in layout mode: a full row to place
    local unlock = pfUI.unlock and pfUI.unlock:IsShown()
    local want = unlock and math.max(n, math.min(MAX, (RP.Grid()))) or n
    for i = 1, want do
      local f = Frame(i)
      local u = units[i]
      local label, id = u and u[1] or "", u and u[2] or ""
      if f.label ~= label or tostring(f.id) ~= tostring(id) or unlock then
        f.label, f.id = label, id
        f:UpdateConfig()
        f:UpdateFrameSize()
        f:UpdateVisibility()
      end
    end
    for i = want + 1, table.getn(RP.frames) do
      local f = RP.frames[i]
      if f.label ~= "" then f.label, f.id = "", "" f:UpdateVisibility() end
    end
    Layout(want)
  end

  RP:RegisterEvent("PLAYER_ENTERING_WORLD")
  RP:RegisterEvent("RAID_ROSTER_UPDATE")
  RP:RegisterEvent("PARTY_MEMBERS_CHANGED")
  RP:RegisterEvent("UNIT_PET")
  RP:RegisterEvent("PLAYER_REGEN_ENABLED")
  RP:SetScript("OnEvent", function()
    if event == "PLAYER_REGEN_ENABLED" and not RP.later then return end
    RP.later = nil
    -- (a short wait: pets of a whole raid come in a burst)
    RP.at = GetTime() + .2
    RP:Show()
  end)
  RP:SetScript("OnUpdate", function()
    if (RP.at or 0) > GetTime() then return end
    RP:Hide()
    RP:Fill()
  end)
  RP:Hide()

  -- the raid frames' settings changed (size, look): the pets follow
  if pfUI.uf.raid and pfUI.uf.raid.UpdateConfig then
    local orig = pfUI.uf.raid.UpdateConfig
    pfUI.uf.raid.UpdateConfig = function(self)
      local r = orig(self)
      if On() then RP:UpdateConfig() end
      return r
    end
  end

  if On() then
    UpdateMovable(cluster)
  else
    cluster:Hide()
  end
  -- switched from the options: on at once, its box in Move Frames
  function RP.Switch(on)
    C.unitframes.raidpets = on and "1" or "0"
    if on then UpdateMovable(cluster) cluster:Show() RP:Fill()
    else
      if RemoveMovable then RemoveMovable(cluster) end
      RP:UpdateConfig()
    end
  end
end)
