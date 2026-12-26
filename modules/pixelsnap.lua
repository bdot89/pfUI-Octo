if UpsiUI_Skip then return end -- pfUI Octo :: whole screen pixels everywhere (10 Dec 2026, user: "go over the whole UI and make it pixel perfect").
-- api.lua works out one screen pixel for a frame at the UI's own scale. This file does the rest:
--   * a frame with a scale of its own (layout mode's size, a target's bigger nameplate, the options window) gets a
--     border that is whole pixels at THAT scale - before, a "1 pixel" border came out as .7 or 1.3 of one
--   * frames from layout mode sit on a whole pixel, so nothing inside them is smeared over two
-- Follows Settings > Border > pixel perfect (appearance.border.pixelperfect). Nothing runs all the time: a pass at
-- login, after layout mode, after a new scale and after a frame was placed.
pfUI:RegisterModule("pixelsnap", "vanilla:tbc", function ()
  local N = {}
  pfUI.pixelsnap = N
  local Pixel = pfUI.api.ScreenPixel
  local function On() return C.appearance.border.pixelperfect == "1" end

  -- the border's width in a frame with this effective scale
  local function Width(es, flat)
    local px = Pixel(es)
    if not px then return end
    if flat then return math.max(1, math.floor(1 / px + .5)) * px end
    GetPerfectPixel()
    local n = pfUI.realpixel and math.floor(pfUI.pixel / pfUI.realpixel + .5) or 1
    return math.max(1, n) * px
  end
  N.Width = Width

  local function Sign(v, e) v = tonumber(v) or 0 return (v > 0 and e) or (v < 0 and -e) or 0 end
  -- the width a border was made with. A frame of another add-on can answer every unknown field with a function (26 Dec 2026,
  -- "pixelsnap.lua:33: attempt to perform arithmetic on a function value"): only a number written on the frame itself counts.
  local function Made(f)
    local e = rawget(f, "octoEdge")
    return type(e) == "number" and e or nil
  end
  function N.Edge(f)
    if not f or not f.GetBackdrop or not f.GetEffectiveScale then return end
    local flat = pfUI.edges[f] == "flat"
    local es = f:GetEffectiveScale()
    if not es or es <= 0 then return end
    local e = Width(es, flat)
    -- at the UI's own scale the border was right from the start
    if not e or math.abs(e - (Made(f) or (flat and 1 or pfUI.pixel) or 1)) < .004 then return end
    local b = f:GetBackdrop()
    if type(b) ~= "table" or not b.edgeFile or not string.find(string.lower(b.edgeFile), "white8x8") then return end
    if (tonumber(b.edgeSize) or 0) > 3 then return end
    local r, g, bl, a = f:GetBackdropColor()
    local er, eg, eb, ea = f:GetBackdropBorderColor()
    b.edgeSize = e
    local i = b.insets or {}
    b.insets = { left = Sign(i.left, e), right = Sign(i.right, e), top = Sign(i.top, e), bottom = Sign(i.bottom, e) }
    f:SetBackdrop(b)
    if r then f:SetBackdropColor(r, g, bl, a or 1) end
    if er then f:SetBackdropBorderColor(er, eg, eb, ea or 1) end
    f.octoEdge = e
  end

  -- a nameplate that just changed its size (plates.lua)
  function pfUI.api.SnapPlate(plate)
    if not On() then return end
    for _, part in ipairs({ plate.health, plate.castbar, plate.castbar and plate.castbar.icon }) do
      if part and part.backdrop then N.Edge(part.backdrop) end
    end
  end

  -- thin lines (1 unit) in a window: whole pixels, so they are all the same
  function N.Lines(f, depth)
    if not On() or not f or not f.GetRegions then return end
    local e = Width(f:GetEffectiveScale(), true)
    if e and math.abs(e - 1) > .004 then
      for _, r in ipairs({ f:GetRegions() }) do
        if r.GetObjectType and r:GetObjectType() == "Texture" then
          local w, h = r:GetWidth(), r:GetHeight()
          if w and math.abs(w - 1) < .001 then r:SetWidth(e) end
          if h and math.abs(h - 1) < .001 then r:SetHeight(e) end
        end
      end
    end
    if (depth or 0) < 12 then
      for _, k in ipairs({ f:GetChildren() }) do N.Lines(k, (depth or 0) + 1) end
    end
  end

  -- a frame from layout mode: its top left corner on a whole pixel. What is saved stays as you put it.
  function N.Place(f)
    if not f or not pfUI.api.IsOwnFrame(f) or not f.GetNumPoints or f:GetNumPoints() ~= 1 then return end
    if pfUI.api.IsDragging and pfUI.api.IsDragging(f) then return end
    local l, t, px = f:GetLeft(), f:GetTop(), Pixel(f:GetEffectiveScale())
    if not l or not t or not px then return end
    local dx = math.floor(l / px + .5) * px - l
    local dy = math.floor(t / px + .5) * px - t
    if math.abs(dx) < px * .03 and math.abs(dy) < px * .03 then return end
    local a, rel, rp, x, y = f:GetPoint(1)
    if not a then return end
    rel = rel or f:GetParent()
    if not rel or rel == f then return end
    f:ClearAllPoints()
    f:SetPoint(a, rel, rp or a, (x or 0) + dx, (y or 0) + dy)
  end

  function N.Pass()
    if not On() then return end
    for f in pairs(pfUI.edges) do N.Edge(f) end
    if not (pfUI.unlock and pfUI.unlock.IsShown and pfUI.unlock:IsShown()) then
      -- (twice: frames locked to another one move along with it)
      for _ = 1, 2 do
        for _, f in pairs(pfUI.movables or {}) do if type(f) == "table" then N.Place(f) end end
      end
    end
  end

  -- one frame that moved, and those locked to another one (they move along)
  function N.PassOne(list)
    if not On() then return end
    for f in pairs(list) do
      if f.backdrop then N.Edge(f.backdrop) end
      N.Place(f)
    end
    for _, f in pairs(pfUI.movables or {}) do
      local pos = type(f) == "table" and f.GetName and C.position and C.position[f:GetName() or ""]
      if pos and pos.attach then N.Place(f) end
    end
  end

  local run = CreateFrame("Frame")
  N.run = run
  run:Hide()
  local one = {}
  run:SetScript("OnUpdate", function()
    if GetTime() < (this.at or 0) then return end
    -- (never under a moving mouse in layout mode: it waits until that closes)
    if pfUI.unlock and pfUI.unlock.IsShown and pfUI.unlock:IsShown() then this.at = GetTime() + 1 return end
    -- (22 Dec 2026) the whole screen's borders are a hitch: in a fight they wait for its end
    if this.full and UnitAffectingCombat("player") then
      if next(one) then N.PassOne(one) for f in pairs(one) do one[f] = nil end end
      this.at = GetTime() + 1
      return
    end
    this:Hide()
    if this.full then
      this.full = nil
      N.Pass()
    else
      N.PassOne(one)
    end
    for f in pairs(one) do one[f] = nil end
  end)
  -- f: only that frame moved
  function N.Soon(wait, f)
    if f then one[f] = true else run.full = true end
    run.at = GetTime() + (wait or .3)
    run:Show()
  end

  -- a new UI scale (pixelperfect.lua): the borders already made are set for it, new ones are worked out anew
  function N.Rescale()
    local was = pfUI.pixel
    pfUI.pixel, pfUI.borders = nil, nil
    GetPerfectPixel()
    if was and math.abs(was - pfUI.pixel) > .0001 then
      for f, kind in pairs(pfUI.edges) do
        if kind ~= "flat" and not Made(f) then f.octoEdge = was end
      end
    end
    N.Soon()
  end

  run:RegisterEvent("PLAYER_ENTERING_WORLD")
  run:SetScript("OnEvent", function() N.Soon(2) end)
end)
