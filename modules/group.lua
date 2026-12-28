if UpsiUI_Skip then return end pfUI:RegisterModule("group", "vanilla:tbc", function ()
  -- do not go further on disabled UFs
  if C.unitframes.disable == "1" then return end

  -- hide blizzard group frames
  local frame
  for i=1, 4 do
    frame = _G[string.format("PartyMemberFrame%d", i)]
    if frame then
      frame:Hide()
      frame:UnregisterAllEvents()
      frame.Show = function () return end
    end
  end

  pfUI.uf.group = {}

  -- (octo, 26 Nov 2026, Wolfahrt's /pfload: "group" 47 ms at every login) the party frames (and their targets / pets) are
  -- made the first time they are wanted - in a party, layout mode, the demo (pfUI.uf.group:Build) - not at login
  function pfUI.uf.group:Build()
    if pfUI.uf.group.built then return end
    pfUI.uf.group.built = true
    pfUI.uf.group:UpdateConfig()
  end
  local wake = CreateFrame("Frame")
  wake:RegisterEvent("PARTY_MEMBERS_CHANGED")
  wake:RegisterEvent("RAID_ROSTER_UPDATE")
  wake:RegisterEvent("PLAYER_ENTERING_WORLD")
  wake:SetScript("OnEvent", function()
    if pfUI.uf.group.built then this:UnregisterAllEvents() return end
    if (GetNumPartyMembers() or 0) > 0 or UnitInRaid("player") then pfUI.uf.group:Build() this:UnregisterAllEvents() end
  end)

  function pfUI.uf.group:UpdateConfig()
    if not pfUI.uf.group.built then
      if (GetNumPartyMembers() or 0) > 0 or UnitInRaid("player") then pfUI.uf.group.built = true else return end
    end
    local startid = C.unitframes.selfingroup == "1" and 0 or 1
    local spacing = C.unitframes.group.pspace
    local rawborder, default_border = GetBorderSize("unitframes")

    for i=0, 4 do
      local active = i >= 1 or startid == 0

      if active then
        pfUI.uf.group[i] = pfUI.uf.group[i] or pfUI.uf:CreateUnitFrame("Party", i, C.unitframes.group)
        pfUI.uf.group[i]:UpdateFrameSize()
        pfUI.uf.group[i]:SetPoint("TOPLEFT", 5, -5 - ((i-startid)*75))
        pfUI.uf.group[i]:UpdateConfig()
        UpdateMovable(pfUI.uf.group[i])
      elseif pfUI.uf.group[i] then
        pfUI.uf.group[i]:UpdateConfig()
        RemoveMovable(pfUI.uf.group[i])
      end

      if C.unitframes.grouptarget.visible == "1" and active then
        pfUI.uf.group[i].target = pfUI.uf.group[i].target or pfUI.uf:CreateUnitFrame("Party" .. i .. "Target", nil, C.unitframes.grouptarget, 0.2)
        pfUI.uf.group[i].target:UpdateFrameSize()
        pfUI.uf.group[i].target:SetPoint("TOPLEFT", pfUI.uf.group[i], "TOPRIGHT", 3*default_border, 0)
        pfUI.uf.group[i].target:UpdateConfig()
        UpdateMovable(pfUI.uf.group[i].target)
      elseif pfUI.uf.group[i] and pfUI.uf.group[i].target then
        pfUI.uf.group[i].target:UpdateConfig()
        RemoveMovable(pfUI.uf.group[i].target)
      end

      if C.unitframes.grouppet.visible == "1" and active then
        pfUI.uf.group[i].pet = pfUI.uf.group[i].pet or pfUI.uf:CreateUnitFrame("PartyPet", i, C.unitframes.grouppet, 0.5)
        pfUI.uf.group[i].pet:UpdateFrameSize()
        pfUI.uf.group[i].pet:SetPoint("BOTTOMLEFT", pfUI.uf.group[i], "BOTTOMRIGHT", 3*default_border, -default_border)
        pfUI.uf.group[i].pet:UpdateConfig()
        UpdateMovable(pfUI.uf.group[i].pet)
      elseif pfUI.uf.group[i] and pfUI.uf.group[i].pet then
        pfUI.uf.group[i].pet:UpdateConfig()
        RemoveMovable(pfUI.uf.group[i].pet)
      end
    end
  end

  -- (27 Dec 2026, Morlitanan: "how to reduce spacing between party members unit frames? I cannot find the setting") There was
  -- none: each party frame has a place of its own. group:Gap() says how far apart they are now, group:Gap(v) puts them v apart in the rows
  -- and columns they stand in; the first one stays. Nothing is stored but their places, so nothing runs for it.
  local function Places()
    local _, border = GetBorderSize("unitframes")
    local W, H = pfUI.api.ScreenSize()
    local out, base = {}, UIParent:GetEffectiveScale()
    for i = C.unitframes.selfingroup == "1" and 0 or 1, 4 do
      local f = pfUI.uf.group[i]
      if f then
        local pos, s = C.position[f:GetName()], f:GetEffectiveScale() / base
        local w, h, a, x, y, l, t = f:GetWidth() * s, f:GetHeight() * s
        if pos and pos.attach then
          -- (locked to another frame: where it is on the screen now)
          a, l, t = "TOPLEFT", (f:GetLeft() or 0) * s, (f:GetTop() or 0) * s
          x, y = l / s, (t - H) / s
        else
          if pos and pos.xpos and pos.ypos then a, x, y = pos.anchor or "TOPLEFT", tonumber(pos.xpos) or 0, tonumber(pos.ypos) or 0
          else local _ a, _, _, x, y = f:GetPoint(1) a, x, y = a or "TOPLEFT", x or 0, y or 0 end
          l = x * s + (string.find(a, "LEFT") and 0 or string.find(a, "RIGHT") and W - w or (W - w) / 2)
          t = y * s + (string.find(a, "TOP") and H or string.find(a, "BOTTOM") and h or (H + h) / 2)
        end
        table.insert(out, { f = f, a = a, x = x, y = y, s = s, l = l, t = t, w = w, h = h, b = border * s })
      end
    end
    -- the row and column of each (less than half a frame off = the same one)
    for _, o in ipairs(out) do
      local ls, ts = {}, {}
      o.col, o.row = 0, 0
      for _, q in ipairs(out) do
        local newl, newt = q.l < o.l - o.w / 2, q.t > o.t + o.h / 2
        for _, v in ipairs(ls) do if math.abs(v - q.l) < o.w / 2 then newl = nil end end
        for _, v in ipairs(ts) do if math.abs(v - q.t) < o.h / 2 then newt = nil end end
        if newl then table.insert(ls, q.l) o.col = o.col + 1 end
        if newt then table.insert(ts, q.t) o.row = o.row + 1 end
      end
    end
    return out
  end

  function pfUI.uf.group:Gap(v)
    pfUI.uf.group:Build()
    local all = Places()
    local one = all[1]
    if not one then return 0 end
    if not v then
      for i = 2, table.getn(all) do
        local p, q = all[i - 1], all[i]
        if p.col == q.col and p.row ~= q.row then
          return round((math.abs(p.t - q.t) - q.h) / math.abs(p.row - q.row) - 2 * q.b)
        elseif p.row == q.row and p.col ~= q.col then
          return round((math.abs(p.l - q.l) - q.w) / math.abs(p.col - q.col) - 2 * q.b)
        end
      end
      return 0
    end
    local across, down = round((one.w + 2 * one.b + v) / one.s), round((one.h + 2 * one.b + v) / one.s)
    for i = 2, table.getn(all) do
      local o = all[i]
      local name, k = o.f:GetName(), one.s / o.s
      local old = C.position[name]
      C.position[name] = { anchor = one.a, xpos = round((one.x + (o.col - one.col) * across) * k),
        ypos = round((one.y - (o.row - one.row) * down) * k), parent = "UIParent", scale = old and old.scale }
      UpdateMovable(o.f)
      if o.f.OnMove then o.f:OnMove() end
    end
  end

  pfUI.uf.group:UpdateConfig()
end)
