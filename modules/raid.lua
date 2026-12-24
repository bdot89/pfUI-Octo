if UpsiUI_Skip then return end pfUI:RegisterModule("raid", "vanilla:tbc", function ()
  -- do not go further on disabled UFs
  if C.unitframes.disable == "1" then return end

  pfUI.uf.raid = CreateFrame("Frame", "pfRaidUpdater", UIParent)

  local maxraid = tonumber(C.unitframes.maxraid)
  local rawborder, default_border = GetBorderSize("chat")
  local cluster = CreateFrame("Frame", "pfRaidCluster", UIParent)
  cluster:SetFrameLevel(20)
  cluster:SetWidth(120)
  cluster:SetHeight(10)
  cluster:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", default_border*2, C.chat.left.height + default_border*5)
  UpdateMovable(cluster)

  pfUI.uf.raid.tanksfirst = {
    ["PF_TANK_TOGGLE"] = { T["Toggle as Tank"], "toggleTank" }
  }

  -- no tank order for now, just "all tanks first"
  pfUI.uf.raid.tankrole = { }

  -- (octo, 26 Nov 2026, Wolfahrt's /pfload: "raid" 64 ms at every login) the 40 raid frames are made the first time they
  -- are wanted - in a raid, layout mode, the raid demo (pfUI.uf.raid:Build) - not at login. Until then only the cluster
  -- (the layout mode box) is there, sized from the settings.
  -- wanted now: in a raid, or in a party with "raid frames for the party" on
  function pfUI.uf.raid.Wanted()
    if UnitInRaid("player") then return true end
    return C.unitframes.raidforgroup == "1" and (GetNumPartyMembers() or 0) > 0
  end
  function pfUI.uf.raid:Build()
    if pfUI.uf.raid.built then return end
    pfUI.uf.raid.built = true
    pfUI.uf.raid:UpdateConfig()
    pfUI.uf.raid:Show()
  end
  function pfUI.uf.raid:UpdateConfig()
    local rawborder, default_border = GetBorderSize("unitframes")
    maxraid = tonumber(C.unitframes.maxraid)

    if not pfUI.uf.raid.built then
      if pfUI.uf.raid.Wanted() then return pfUI.uf.raid:Build() end
      local cfg = C.unitframes.raid
      local w = (tonumber(cfg.width) or 50) + 2 * default_border
      local h = (tonumber(cfg.height) or 30) + (tonumber(cfg.pheight) or 0) + 2 * default_border
      local pad = (tonumber(cfg.raidpadding) or 0) * GetPerfectPixel()
      local _, _, x, y = string.find(cfg.raidlayout or "5x8", "(.+)x(.+)")
      x, y = tonumber(x) or 5, tonumber(y) or 8
      cluster:SetWidth(math.max(10, x * (pad + w) - pad))
      cluster:SetHeight(math.max(10, y * (pad + h) - pad))
      return
    end

    for i=1,maxraid do
      pfUI.uf.raid[i] = pfUI.uf.raid[i] or pfUI.uf:CreateUnitFrame("Raid", i, C.unitframes.raid)
      pfUI.uf.raid[i]:SetParent(cluster)
      pfUI.uf.raid[i]:SetFrameLevel(5)

      pfUI.uf.raid[i]:UpdateConfig()
      pfUI.uf.raid[i]:UpdateFrameSize()
    end

    local i = 1
    local width = pfUI.uf.raid[1]:GetWidth()+2*default_border
    local height = pfUI.uf.raid[1]:GetHeight()+2*default_border
    local layout = pfUI.uf.raid[1].config.raidlayout
    local padding = tonumber(pfUI.uf.raid[1].config.raidpadding)*GetPerfectPixel()
    local fill = pfUI.uf.raid[1].config.raidfill
    local _, _, x, y = string.find(layout,"(.+)x(.+)")
    x, y = tonumber(x), tonumber(y)

    -- octo: the raid frames sit in a grid inside pfRaidCluster, which is the
    -- one box layout mode shows for them (user, 20 Oct 2026: "the raid frame
    -- is one big window not lots of multiple ones"). Frames moved one by one
    -- before go back into the grid.
    -- (25 Oct 2026) growth: o_growy UP (first row at the bottom, pfUI's way)
    -- or DOWN, o_growx RIGHT or LEFT (first column on the right)
    local cfg = pfUI.uf.raid[1].config
    local down, left = cfg.o_growy == "DOWN", cfg.o_growx == "LEFT"
    local corner = (down and "TOP" or "BOTTOM") .. (left and "RIGHT" or "LEFT")
    local sx, sy = left and -1 or 1, down and -1 or 1
    local function Put(f, r, g)
      f:ClearAllPoints()
      f:SetPoint(corner, cluster, corner, sx*(r-1)*(padding+width), sy*(g-1)*(padding+height))
      RemoveMovable(f)
    end
    if fill == "VERTICAL" then
      for r=1, x do for g=1, y do
        if pfUI.uf.raid[i] then Put(pfUI.uf.raid[i], r, g) end
        i = i + 1
      end end
    else
      for g=1, y do for r=1, x do
        if pfUI.uf.raid[i] then Put(pfUI.uf.raid[i], r, g) end
        i = i + 1
      end end
    end
    cluster:SetWidth(math.max(10, x * (padding + width) - padding))
    cluster:SetHeight(math.max(10, y * (padding + height) - padding))
  end

  pfUI.uf.raid:UpdateConfig()

  local function SetRaidIndex(frame, id)
    frame.id = id
    frame.label = "raid"
    frame:UpdateVisibility()
  end

  -- add units to the beginning of their groups
  function pfUI.uf.raid:AddUnitToGroup(index, group)
    for subindex = 1, 5 do
      local ids = subindex + 5*(group-1)
      if pfUI.uf.raid[ids] and pfUI.uf.raid[ids].id == 0 and pfUI.uf.raid[ids].config.visible == "1" then
        SetRaidIndex(pfUI.uf.raid[ids], index)
        return
      end
    end
  end

  pfUI.uf.raid:Hide()
  pfUI.uf.raid:RegisterEvent("RAID_ROSTER_UPDATE")
  pfUI.uf.raid:RegisterEvent("VARIABLES_LOADED")
  pfUI.uf.raid:RegisterEvent("PLAYER_ENTERING_WORLD")
  pfUI.uf.raid:RegisterEvent("PARTY_MEMBERS_CHANGED")
  pfUI.uf.raid:SetScript("OnEvent", function()
    if not this.built then
      if not this.Wanted() then return end
      this:Build()
    end
    this:Show()
  end)
  pfUI.uf.raid:SetScript("OnUpdate", function()
    -- don't proceed without raid or during combat
    -- (octo, 22 Nov 2026: out of a raid it went to sleep only after a sort, so it asked UnitInRaid every frame from the
    -- first roster change on; roster events show it again)
    if not UnitInRaid("player") then this:Hide() return end
    if InCombatLockdown and InCombatLockdown() then return end

    -- (octo, 25 Nov 2026, user's /pfperf in the raid demo: pfRaidUpdater 19.5 ms a second) every sort set all 40
    -- frames to 0 and then filled them again: two full visibility updates per frame, even when nobody moved. The new
    -- order is worked out first (the same rules: tanks first, then everyone, each to the first free visible slot of
    -- their group); only frames whose member changed are touched.
    local want = pfUI.uf.raid.want or {}
    pfUI.uf.raid.want = want
    for i = 1, maxraid do want[i] = 0 end
    local function Place(index, group)
      for subindex = 1, 5 do
        local ids = subindex + 5 * (group - 1)
        local f = pfUI.uf.raid[ids]
        if f and want[ids] == 0 and f.config.visible == "1" then
          want[ids] = index
          return
        end
      end
    end
    local n = GetNumRaidMembers()
    for pass = 1, 2 do
      for i = 1, n do
        local name, _, subgroup = GetRaidRosterInfo(i)
        local tank = name and pfUI.uf.raid.tankrole[name] and true or false
        if name and subgroup and tank == (pass == 1) then Place(i, subgroup) end
      end
    end
    for i = 1, maxraid do
      local f = pfUI.uf.raid[i]
      if f and (f.id ~= want[i] or f.label ~= "raid") then SetRaidIndex(f, want[i]) end
    end

    this:Hide()
  end)

  -- raid popup option to toggle tank role
  for _, menu in pairs({"RAID", "PARTY"}) do
    for label, data in pairs(pfUI.uf.raid.tanksfirst) do
      UnitPopupButtons[label] = { text = TEXT(data[1]), dist = 0 }
      table.insert(UnitPopupMenus[menu], 3, label)
    end
  end

  hooksecurefunc("UnitPopup_OnClick", function()
    local dropdownFrame = _G[UIDROPDOWNMENU_INIT_MENU]
    local button = this.value
    local unit = dropdownFrame.unit
    local name = dropdownFrame.name

    if button and pfUI.uf.raid.tanksfirst[button] and name then
      pfUI.uf.raid.tankrole[name] = not pfUI.uf.raid.tankrole[name]
      pfUI.uf.raid:Show()
    end
  end)
end)
