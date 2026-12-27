-- pfUI Octo combat text: movement over time (16 Dec 2026, FilotiKilla: over plates "Vertical" stood still and
-- "Rainbow arc" only went sideways - nothing tested where a text really is, frame by frame, on a measured plate).
-- Every movement runs on a nameplate (edge keeper ON, plate near the top of the screen: the case that broke) and in a
-- screen area, and its path must look like its name. Then each Over plates setting must change the drawing.
-- Run by tests\sct.lua (Tick, LiveText, FOE, plate passed in).
local ok = octo_ok
return function(B, CT, Tick, FOE, plate)
  local P = B.db.sct.plates
  local X = B.db.sct.areas.extra
  local keepP, keepX = {}, {}
  for k, v in pairs(P) do keepP[k] = v end
  for k, v in pairs(X) do keepX[k] = v end
  local keepSpeed = B.db.sct.speed
  B.db.sct.speed = 1

  -- a real-looking screen and a plate near its top (y 700 of 768), measured like in game
  pfCombatTextContainer.w, pfCombatTextContainer.h = 1024, 768
  plate.shown = true

  -- the game's anchoring, for the probe CT:Measure pins to a plate: a point of a frame (in its own units, GetCenter /
  -- GetTop) turned into the container's units with the frame's TRUE scale (f.trueScale, else GetEffectiveScale).
  -- In game a WorldFrame plate's scale sums went wrong (16 Dec, FilotiKilla: "Plate off screen" hid every text);
  -- the game's own anchoring never does, so the engine must measure through it.
  -- (the probes' fake anchoring is CT_TestProbeCenter in tests\sct.lua, given to each probe by CT.OnProbe)

  -- where the text is against its own anchor, minus its fixed start offsets
  local function Where(o)
    local p = o.fs.point
    if not p then return nil end
    return (p[4] or 0) - (o.xv or 0) - (o.px or 0), (p[5] or 0) - (o.py or 0), p[2]
  end
  -- runs one text through its whole life: the path (offsets) and the frame it hung on
  local function Run(where, opts, text)
    CT:Clear()
    CT:Show(text, 1, 1, 1, where, opts)
    local o
    for i = 1, CT.nlive do if CT.live[i].fs.text == text then o = CT.live[i] end end
    if not o then return nil end
    local path, anchors = {}, {}
    local x, y, rel = Where(o)
    table.insert(path, { x, y })
    anchors[tostring(rel)] = true
    local steps = math.floor(o.dur / 0.05) - 2
    for _ = 1, steps do
      Tick(0.05)
      x, y, rel = Where(o)
      if x then table.insert(path, { x, y }) anchors[tostring(rel)] = true end
    end
    return path, o, anchors
  end
  local function Stats(path)
    local s = { x0 = path[1][1], y0 = path[1][2], minx = 1e9, maxx = -1e9, miny = 1e9, maxy = -1e9, len = 0 }
    for i, p in ipairs(path) do
      if p[1] < s.minx then s.minx = p[1] end
      if p[1] > s.maxx then s.maxx = p[1] end
      if p[2] < s.miny then s.miny = p[2] end
      if p[2] > s.maxy then s.maxy = p[2] end
      if i > 1 then
        local dx, dy = p[1] - path[i - 1][1], p[2] - path[i - 1][2]
        s.len = s.len + math.sqrt(dx * dx + dy * dy)
      end
    end
    local n = table.getn(path)
    s.x1, s.y1 = path[n][1], path[n][2]
    s.n = n
    return s
  end

  -- what each name promises (H = travel height, W = travel width; direction Up, side Right)
  local RISES = { vertical = true, sway = true, wave = true, zigzag = true, spiral = true, helix = true, rocket = true,
    float = true, fountain = true, comet = true }
  local function Check(key, s, H, W)
    if key == "static" then return s.len < 1, "stands still" end
    if key == "vertical" then
      return s.y1 - s.y0 > H * 0.6 and math.abs(s.x1 - s.x0) < 2, "rises straight up (" .. math.floor(s.y1 - s.y0) .. " of " .. H .. ")"
    end
    if key == "rainbow" then
      return s.maxy - s.y0 > H * 0.15 and math.abs(s.x1 - s.x0) > W * 0.3, "arcs up and to the side (up "
        .. math.floor(s.maxy - s.y0) .. ", side " .. math.floor(math.abs(s.x1 - s.x0)) .. ")"
    end
    if key == "horizontal" then return math.abs(s.x1 - s.x0) > W * 0.5, "travels sideways" end
    if key == "rainfall" or key == "drop" then return s.miny < s.y0 - 5 or s.y1 < s.maxy - 5, "falls" end
    -- (how high a fountain goes is drawn by lot: 14 to 80 of 120; 36 was asked, so it passed by luck)
    if key == "fountain" then return s.maxy - s.y0 > H * 0.1, "rises (" .. math.floor(s.maxy - s.y0) .. ")" end
    if RISES[key] then return s.maxy - s.y0 > H * 0.3, "rises (" .. math.floor(s.maxy - s.y0) .. ")" end
    return s.len > 20, "moves (" .. math.floor(s.len) .. " px of path)"
  end

  local H, W = 120, 160
  local badPlate, badArea, badAnchor = {}, {}, {}
  for _, m in ipairs(CT.MOVES) do
    local key = m.key
    if key ~= "random" and CT.MOVE[key] then
      -- on the plate
      P.hit, P.crit, P.critMove, P.miss, P.heal = key, "normal", "same", key, key
      P.height, P.width, P.time, P.feel, P.dir, P.side = H, W, 1.5, "steady", "up", "right"
      P.clamp, P.stack, P.merge, P.xVariance = true, false, false, 0
      local path, o, anchors = Run("plate", { guid = FOE, target = true, kind = "hit" }, "mv-" .. key)
      if not path then
        table.insert(badPlate, key .. " (no text)")
      else
        for a in pairs(anchors) do if a ~= tostring(o.anchor) then table.insert(badAnchor, key) end end
        local good, why = Check(key, Stats(path), H, W)
        if not good then table.insert(badPlate, key .. ": " .. why) end
      end
      -- in a screen area
      X.enabled, X.anim, X.crit, X.height, X.width, X.time, X.feel, X.dir, X.side = true, key, "normal", H, W, 1.5, "steady", "up", "right"
      path = Run("extra", {}, "mva-" .. key)
      if not path then
        table.insert(badArea, key .. " (no text)")
      else
        local good, why = Check(key, Stats(path), H, W)
        if not good then table.insert(badArea, key .. ": " .. why) end
      end
    end
  end
  ok(table.getn(badPlate) == 0, "over plates every movement does what its name says" .. (badPlate[1] and (": " .. table.concat(badPlate, "; ")) or ""))
  ok(table.getn(badArea) == 0, "in screen areas every movement does what its name says" .. (badArea[1] and (": " .. table.concat(badArea, "; ")) or ""))
  ok(table.getn(badAnchor) == 0, "plate texts stay hung on their plate all the way (never moved to screen coordinates)"
    .. (badAnchor[1] and (": " .. table.concat(badAnchor, ", ")) or ""))

  -- the reported case word for word: Rainbow arc, Up, Alternate, on hits, heals and misses
  P.hit, P.miss, P.heal, P.dir, P.side, P.height, P.width = "rainbow", "rainbow", "rainbow", "up", "alt", 80, 130
  for _, kind in ipairs({ "hit", "heal", "miss" }) do
    local path = Run("plate", { guid = FOE, target = true, kind = kind }, "fk-" .. kind)
    local s = path and Stats(path)
    ok(s and s.maxy - s.y0 > 10 and math.abs(s.x1 - s.x0) > 30,
      "FilotiKilla's setup: " .. kind .. " arcs up and sideways on the plate" .. (s and (" (up " .. math.floor(s.maxy - s.y0) .. ", side " .. math.floor(math.abs(s.x1 - s.x0)) .. ")") or ""))
  end
  P.hit, P.miss, P.heal = "vertical", "vertical", "vertical"
  local vp = Run("plate", { guid = FOE, target = true, kind = "hit" }, "fk-vert")
  local vs = vp and Stats(vp)
  ok(vs and vs.y1 - vs.y0 > 50, "FilotiKilla's setup: Vertical rises on the plate (" .. (vs and math.floor(vs.y1 - vs.y0) or "no text") .. ")")

  -- every Over plates setting reaches the drawing
  local function Rise(opts)
    local path = Run("plate", opts or { guid = FOE, target = true, kind = "hit" }, "set-" .. math.random(1, 1e6))
    return path and Stats(path)
  end
  P.hit, P.dir, P.side, P.feel, P.clamp, P.xVariance = "vertical", "up", "right", "steady", true, 0
  P.height = 60
  local a = Rise()
  P.height = 180
  local b = Rise()
  ok(a and b and b.y1 - b.y0 > (a.y1 - a.y0) * 2, "Travel height: higher setting, longer rise")
  P.dir = "down"
  local d = Rise()
  ok(d and d.y1 < d.y0 - 50, "Direction Down: the text goes down")
  P.dir = "up"
  P.hit = "horizontal"
  P.width = 60
  local w1 = Rise()
  P.width = 240
  local w2 = Rise()
  ok(w1 and w2 and math.abs(w2.x1 - w2.x0) > math.abs(w1.x1 - w1.x0) * 2, "Travel width: wider setting, further sideways")
  P.side = "left"
  local l = Rise()
  ok(l and l.x1 < l.x0 - 20, "Side Left: sideways to the left")
  P.side = "right"
  P.hit, P.height, P.time = "vertical", 120, 3
  CT:Clear()
  CT:Show("time3", 1, 1, 1, "plate", { guid = FOE, target = true, kind = "hit" })
  local o3 = CT.live[CT.nlive]
  ok(o3 and math.abs(o3.dur - 3) < 0.01, "Time on screen reaches the text (" .. tostring(o3 and o3.dur) .. ")")
  P.time = 1.5
  -- (a plate in the middle of the screen: near the top the edge keeper would rightly pull it down)
  plate.GetCenter = function() return 500, 400 end
  plate.GetTop = function() return 400 end
  P.yOffset = 45
  CT:Clear()
  CT:Show("yoff", 1, 1, 1, "plate", { guid = FOE, target = true, kind = "hit" })
  local oy = CT.live[CT.nlive]
  ok(oy and oy.py == 45 and oy.fs.point and oy.fs.point[5] >= 44, "Height above the plate: the text starts that high")
  P.yOffset = 20
  plate.GetCenter, plate.GetTop = nil, nil
  P.xVariance = 40
  local spread = {}
  for i = 1, 12 do
    CT:Show("spr" .. i, 1, 1, 1, "plate", { guid = FOE, target = true, kind = "hit" })
    spread[CT.live[CT.nlive].xv or 0] = true
  end
  local nx = 0
  for v in pairs(spread) do if v ~= 0 and math.abs(v) <= 40 then nx = nx + 1 end end
  ok(nx >= 4, "Random spread: texts start at different places across the plate (" .. nx .. ")")
  P.xVariance = 0
  P.size = 26
  CT:Clear()
  CT:Show("size", 1, 1, 1, "plate", { guid = FOE, target = true, kind = "hit" })
  local os = CT.live[CT.nlive]
  ok(os and os.fs.font and os.fs.font[2] >= 26 * 0.99, "Text size reaches the font (" .. tostring(os and os.fs.font and os.fs.font[2]) .. ")")
  -- a plate at the left edge: the edge keeper moves the start in, and the text still rises the whole way
  plate.GetCenter = function() return 5, 400 end
  plate.GetTop = function() return 400 end
  P.size, P.hit = 18, "vertical"
  local e = Rise()
  ok(e and e.x0 > 0 and e.y1 - e.y0 > 80, "at the screen edge the text is pulled in and still rises")
  plate.GetCenter, plate.GetTop = nil, nil
  -- a plate measured nonsense (the in-game fault): the rise is untouched
  plate.GetTop = function() return 99999 end
  local nonsense = Rise()
  ok(nonsense and nonsense.y1 - nonsense.y0 > 80, "a bad plate measurement can't stop the rise")
  plate.GetTop = nil

  -- (16 Dec 2026 audit) the options that did not do what they said
  -- "No plate showing: Nowhere (hide)": a message with no plate at all is hidden too
  P.fallback = "hide"
  CT:Clear()
  CT:Show("noguid", 1, 1, 1, "hide", {})
  ok(CT.nlive == 0, "No plate showing = Nowhere: hidden, not sent to Outgoing")
  P.fallback = "out"
  -- Style Blizzard: straight up in a screen area too (a Static area keeps stacking)
  local keepStyle = B.db.sct.style
  B.db.sct.style = "blizzard"
  X.enabled, X.anim = true, "rainbow"
  CT:Clear()
  CT:Show("bz", 1, 1, 1, "extra", {})
  ok(CT.live[CT.nlive] and CT.live[CT.nlive].move == "vertical", "Style Blizzard: screen areas go straight up too")
  X.anim = "static"
  CT:Show("bzs", 1, 1, 1, "extra", {})
  ok(CT.live[CT.nlive] and CT.live[CT.nlive].move == "static", "Style Blizzard: a Static area keeps stacking")
  B.db.sct.style = keepStyle
  -- Static on a plate with Direction Down: lines step down
  P.hit, P.dir = "static", "down"
  CT:Clear()
  CT:Show("st1", 1, 1, 1, "plate", { guid = FOE, target = true, kind = "hit" })
  CT:Show("st2", 1, 1, 1, "plate", { guid = FOE, target = true, kind = "hit" })
  Tick(0.05)
  local older = CT.live[1]
  ok(older and older.d == -1 and older.fs.point[5] < CT.live[2].fs.point[5], "Static on a plate, Direction Down: older lines step down")
  P.dir = "up"
  -- the rising newer movements start at the bottom of their area with Up
  for _, mv in ipairs({ "float", "rocket", "helix" }) do
    ok(CT.Origin({ anim = mv, dir = "up" }) == "BOTTOM", mv .. " starts at the bottom of its area when it goes up")
  end

  -- (16 Dec 2026) Plate off screen: use the scrolling area - a plate past each edge sends its text to the fallback
  -- area; on screen it stays on the plate; switched off it stays on the plate
  P.offScreen, P.fallback, P.hit, P.dir = true, "out", "vertical", "up"
  B.db.sct.areas.out.enabled = true
  local spots = { left = { -40, 400 }, right = { 1100, 400 }, bottom = { 500, -30 }, top = { 500, 800 } }
  for side, xy in pairs(spots) do
    plate.GetCenter = function() return xy[1], xy[2] end
    CT:Clear()
    CT:Show("off-" .. side, 1, 1, 1, "plate", { guid = FOE, target = true, kind = "hit" })
    local o = CT.live[CT.nlive]
    ok(o and not o.plate and o.areaKey == "out", "plate off the " .. side .. " edge: text goes to the scrolling area")
  end
  plate.GetCenter = function() return 500, 400 end
  CT:Clear()
  CT:Show("on-screen", 1, 1, 1, "plate", { guid = FOE, target = true, kind = "hit" })
  ok(CT.live[CT.nlive] and CT.live[CT.nlive].plate == plate, "plate on screen: text stays on the plate")
  P.offScreen = false
  plate.GetCenter = function() return -40, 400 end
  CT:Clear()
  CT:Show("off-but-off", 1, 1, 1, "plate", { guid = FOE, target = true, kind = "hit" })
  ok(CT.live[CT.nlive] and CT.live[CT.nlive].plate == plate, "option off: an off-screen plate keeps its text")
  plate.GetCenter = nil

  -- (16 Dec 2026, FilotiKilla on 1.4.71) plates at their own scale (WorldFrame, 1) under a UI at 0.64: the screen is
  -- 1600 x 1200 container units. The plate's GetEffectiveScale lies (says 0.64 like UIParent) - only the game's
  -- anchoring knows the truth. Plates all over the screen must count as ON screen and keep their text.
  P.offScreen = true
  pfCombatTextContainer.w, pfCombatTextContainer.h = 1600, 1200
  pfCombatTextContainer.trueScale = 0.64
  plate.trueScale = 1
  local keepPES = plate.GetEffectiveScale
  plate.GetEffectiveScale = function() return 0.64 end
  local lost = {}
  for _, xy in ipairs({ { 100, 100 }, { 512, 384 }, { 900, 700 }, { 1000, 740 }, { 20, 740 } }) do
    plate.GetCenter = function() return xy[1], xy[2] end
    CT:Clear()
    CT:Show("sc", 1, 1, 1, "plate", { guid = FOE, target = true, kind = "hit" })
    local o = CT.live[CT.nlive]
    if not (o and o.plate == plate) then table.insert(lost, xy[1] .. "," .. xy[2]) end
  end
  ok(table.getn(lost) == 0, "UI scale 0.64, plates at scale 1: plates on screen keep their text"
    .. (lost[1] and (" (lost at " .. table.concat(lost, "; ") .. ")") or ""))
  plate.GetCenter = function() return 1100, 400 end
  CT:Clear()
  CT:Show("sc-off", 1, 1, 1, "plate", { guid = FOE, target = true, kind = "hit" })
  ok(CT.live[CT.nlive] and CT.live[CT.nlive].areaKey == "out", "UI scale 0.64: a plate truly off the right edge still goes to the scrolling area")
  -- the edge keeper under the same scales: a plate in the middle is not nudged
  P.offScreen = false
  plate.GetCenter = function() return 512, 384 end
  plate.GetTop = function() return 390 end
  CT:Clear()
  CT:Show("sc-mid", 1, 1, 1, "plate", { guid = FOE, target = true, kind = "hit" })
  local om = CT.live[CT.nlive]
  local nx, ny = CT:EdgeNudge(om, 0, P.yOffset)
  ok(nx == 0 and ny == 0, "UI scale 0.64: a plate mid-screen gets no edge nudge (" .. nx .. ", " .. ny .. ")")
  plate.GetCenter, plate.GetTop, plate.trueScale, plate.GetEffectiveScale = nil, nil, nil, keepPES
  pfCombatTextContainer.trueScale = nil
  pfCombatTextContainer.w, pfCombatTextContainer.h = 1024, 768

  -- (16 Dec 2026, FilotiKilla on 1.4.72: "Plate off screen" + 2 or more targets = nothing on the plates) three plates
  -- on screen, far apart, hit in turn: every text stays on its own plate. A probe re-pinned from plate to plate reads
  -- the previous plate's spot first (CT_TestProbeCenter), so a shared probe fails here.
  P.offScreen, P.hit = true, "vertical"
  local spotsM = { { 60, 300 }, { 980, 500 }, { 500, 720 } }
  local plates = {}
  for i = 1, 3 do
    local g = "0x00000000000000D" .. i
    Mock.Enemy(g, "Dummy" .. i, "WARRIOR", 60, 0)
    local pl = Mock.Plate(g)
    pl.shown = true
    local xy = spotsM[i]
    pl.GetCenter = function() return xy[1], xy[2] end
    pl.GetTop = function() return xy[2] + 10 end
    plates[i] = { g = g, pl = pl }
  end
  Tick(0.3) -- the plate cache rebuilds
  local strayed = {}
  for round = 1, 3 do
    for i = 1, 3 do
      CT:Clear()
      CT:Show("mp" .. round .. i, 1, 1, 1, "plate", { guid = plates[i].g, kind = "hit" })
      local o = CT.live[CT.nlive]
      if not (o and o.plate) then table.insert(strayed, "plate " .. i .. " round " .. round) end
    end
  end
  ok(table.getn(strayed) == 0, "Plate off screen with 3 targets on screen: every text stays on its plate"
    .. (strayed[1] and (" (sent away: " .. table.concat(strayed, ", ") .. ")") or ""))
  for i = 1, 3 do plates[i].pl.shown = false end
  Tick(0.3)

  -- (16 Dec 2026, FilotiKilla at 4K on 1.4.74: "back on the head of the dummy") the client reads probes in other units
  -- than GetWidth / GetHeight (here x2). A plate mid-screen, Height above the plate 40: no nudge, the text stays above
  -- the plate; and whatever the reading, a nudge never takes the text below the plate's top.
  CT_TestUnits = 2
  P.offScreen, P.clamp, P.hit, P.yOffset = true, true, "vertical", 40
  plate.GetCenter = function() return 512, 500 end
  plate.GetTop = function() return 510 end
  CT:Clear()
  CT:Show("4k", 1, 1, 1, "plate", { guid = FOE, target = true, kind = "hit" })
  local o4 = CT.live[CT.nlive]
  ok(o4 and o4.plate == plate, "4K units: a plate mid-screen keeps its text (not sent to the scrolling area)")
  local kx, ky = 0, 0
  if o4 then kx, ky = CT:EdgeNudge(o4, 0, 40) end
  ok(kx == 0 and ky == 0, "4K units: a plate mid-screen is not nudged (" .. kx .. ", " .. ky .. ")")
  plate.GetTop = function() return 760 end -- truly at the top of the screen
  local _, ty = CT:EdgeNudge(o4, 0, 40)
  ok(ty < 0 and ty >= -40, "a plate at the top: the text comes down, but never below the plate's top (" .. ty .. ")")
  CT_TestUnits = nil
  plate.GetCenter, plate.GetTop = nil, nil
  P.yOffset = 20

  -- the text stands ON the plate's top, its foot at Height above the plate (it was centred there: half on the name)
  P.hit, P.yOffset = "vertical", 20
  CT:Clear()
  CT:Show("foot", 1, 1, 1, "plate", { guid = FOE, target = true, kind = "hit" })
  local of = CT.live[CT.nlive]
  ok(of and of.fs.point and of.fs.point[1] == "BOTTOM" and of.fs.point[3] == "TOP",
    "plate text: its bottom stands on the plate's top (" .. tostring(of and of.fs.point and of.fs.point[1]) .. ")")

  CT:Clear()
  for k in pairs(P) do P[k] = nil end
  for k, v in pairs(keepP) do P[k] = v end
  for k in pairs(X) do X[k] = nil end
  for k, v in pairs(keepX) do X[k] = v end
  B.db.sct.speed = keepSpeed
end
