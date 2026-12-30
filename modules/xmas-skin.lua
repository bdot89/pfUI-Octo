if UpsiUI_Skip then return end pfUI:RegisterModule("xmas-skin", "vanilla:tbc", function ()
  -- pfUI Octo :: the Christmas skin of the options window (10 Dec 2026, user's picture: "just add this as our main skin
  -- ... Make the xmas lights flash like xmas lights do slowly"). The only window skin; the earlier painted frames are in
  -- docs\parked\old-frames. Runs before octo-options.lua, which builds the window with these parts:
  --   X.Frame(f)           the picture round the window, the solid parts you drag it by, the lights
  --   X.Button(b, w, icon) a plain button made into a red and gold one
  --   X.At(frame, x, y)    puts something on the picture, in the picture's own pixels
  --   X.Header(bar)        players online and the server's time
  -- Pictures: img\xmas, made by tools\MakeXmasArt.ps1 from docs\src\xmas-skin.png (1024 x 1024). Its opening is
  -- x 50-974, y 174-940; the window (1080 wide) fills it exactly. Fixed numbers only, nothing measured in game.
  local B = pfUI.octoui
  local W = B and B.W
  if not W then return end
  local K = W.C
  local PATH = pfUI_DIR .. "img\\xmas\\"

  -- (22 Dec 2026, user: "would being rectangle landscape fit our info in better ... as clean as" EllesmereUI's) The window
  -- is wide now: 1480 x 800, was 1080 x 895. The pictures stay as they are; X.PlaceArt cuts them up and only the plain
  -- strips between the corners and the crest get longer (X.MapX) and the sides shorter (X.MapY).
  local X = { PATH = PATH, L = 50, T = 174, R = 974, B = 940, WIDTH = 1480, HEIGHT = 800 }
  pfUI.xmas = X

  -- (12 Dec 2026, user's picture: "Add this skin into our skins option") the window's skins. Both lay their picture on the
  -- same 1024 x 1024 places (tools\MakeOctoSkinArt.ps1 stretches the Octo picture onto this one), so everything X.At puts
  -- on the picture sits right on either. Picked on Settings > UI look; shows after a reload.
  --   art     where frame1-4.tga are     lights  the twinkling bulbs    flat  plain buttons and slider knobs
  --   palette the window's colours (W.ApplyPalette), on top of W.C's own
  X.SKINS = {
    -- layers / tone2: the frame is split into colour layers by tools\MakeSkinLayers.ps1 (tone2 = its printed offset);
    -- every skin that comes in gets the same (user, 12 Dec 2026: "this must work for all skins we now import")
    -- side: the picture has things of its own left of x 246 (the line beside the sidebar, the gift, the watch): not stretched
    xmas = { name = "Christmas", art = PATH, lights = true, layers = true, tone2 = 0, side = true },
    octo = { name = "Octo", art = pfUI_DIR .. "img\\octoskin\\", flat = true, layers = true, tone2 = -78, bgcolor = { .067, .1, .14 },
      palette = {
        bg = { .067, .1, .14 }, panel = { .075, .11, .14 }, card = { .085, .125, .155 }, head = { .12, .17, .2 },
        field = { .035, .06, .08 }, btn = { .13, .18, .21 }, line = { .34, .3, .22 }, lineHi = { .6, .49, .3 },
        accent = { .85, .68, .38 }, label = { .82, .76, .62 }, title = { 1, .88, .62 },
      } },
  }
  -- (12 Dec 2026, user: "new skins to add") four pictures on one template (tools\MakeOctoSkinArt.ps1 -Name <key>);
  -- their own painted cog stays, the cog button sits on it (cog = its place on the picture)
  local function Skin(key, name, bg, pal)
    pal.bg = bg
    X.SKINS[key] = { name = name, art = pfUI_DIR .. "img\\skin-" .. key .. "\\", flat = true, layers = true, bgcolor = bg,
      cog = { 923, 113 }, palette = pal, buttonArt = true, page = true,
      -- (12 Dec 2026, user: "why have our clocks not gone into the artwork") the painted clock in the middle shows the
      -- server time and its face's hands turn (the painted hands are wiped by MakeOctoSkinArt.ps1); places on the picture
      clock = { face = { 478.6, 149.9 }, cap = { 528, 139.5 }, time = { 527, 154.5 }, hand = 18 } }
  end
  Skin("cartoon", "Cartoon", { .25, .26, .4 }, {
    panel = { .3, .31, .47 }, card = { .33, .34, .5 }, head = { .4, .4, .58 }, field = { .18, .19, .3 }, btn = { .55, .45, .2 },
    line = { .55, .5, .3 }, lineHi = { .95, .78, .3 }, accent = { 1, .82, .3 }, label = { 1, .9, .62 }, title = { 1, .92, .55 } })
  -- (22 Dec 2026) its bright page at half light: gold headings and white words lie right on the page now
  X.SKINS.cartoon.pagetone = .42
  Skin("gothic", "Gothic", { .045, .04, .065 }, {
    panel = { .07, .06, .095 }, card = { .085, .075, .11 }, head = { .15, .11, .2 }, field = { .03, .025, .045 }, btn = { .16, .12, .22 },
    line = { .26, .22, .32 }, lineHi = { .5, .38, .66 }, accent = { .66, .45, .95 }, label = { .8, .72, .92 }, title = { .9, .82, 1 } })
  Skin("horde", "Horde", { .065, .045, .04 }, {
    panel = { .09, .06, .05 }, card = { .1, .07, .06 }, head = { .22, .08, .07 }, field = { .04, .03, .025 }, btn = { .3, .09, .07 },
    line = { .3, .2, .16 }, lineHi = { .6, .2, .15 }, accent = { .9, .25, .18 }, label = { .92, .75, .65 }, title = { 1, .82, .7 } })
  Skin("alliance", "Alliance", { .045, .085, .15 }, {
    panel = { .06, .11, .19 }, card = { .07, .13, .22 }, head = { .1, .2, .36 }, field = { .03, .06, .11 }, btn = { .12, .22, .4 },
    line = { .45, .38, .22 }, lineHi = { .8, .64, .3 }, accent = { .9, .72, .32 }, label = { .9, .82, .62 }, title = { 1, .9, .6 } })
  -- (the cartoon clock face is cream: dark words on it)
  X.SKINS.cartoon.clock = { face = { 478.6, 149.9 }, cap = { 528, 139.5 }, time = { 527, 154.5 }, hand = 18, ink = { .22, .16, .32 } }
  X.SKINS.cartoon.buttonInk = { .12, .2, .3 }
  -- (12 Dec 2026, user's two more pictures) Steampunk on the same template; ERROR (the guild's own) has its own
  -- layout: a crest rising above the window, big painted header buttons (ours lie over them unseen), a round clock
  -- without hands, and moving flames and a portal (X.Anim). Places are on the window's 1024 picture.
  Skin("steampunk", "Steampunk", { .085, .06, .045 }, {
    panel = { .11, .08, .06 }, card = { .13, .095, .07 }, head = { .26, .16, .09 }, field = { .05, .035, .025 }, btn = { .3, .18, .1 },
    line = { .36, .25, .15 }, lineHi = { .72, .5, .26 }, accent = { .95, .66, .3 }, label = { .92, .8, .6 }, title = { 1, .86, .6 } })
  X.SKINS.steampunk.clock = { face = { 478.6, 149.9 }, cap = { 528, 139.5 }, time = { 527, 154.5 }, hand = 18, ink = { .2, .13, .07 } }
  Skin("error", "KeenhoofArtERROR", { .055, .042, .038 }, {
    panel = { .08, .06, .05 }, card = { .1, .075, .06 }, head = { .16, .09, .06 }, field = { .035, .025, .02 }, btn = { .42, .08, .04 },
    line = { .55, .24, .09 }, lineHi = { .85, .38, .12 }, accent = { 1, .5, .15 }, label = { 1, .78, .55 }, title = { 1, .85, .6 } })
  local E_ = X.SKINS.error
  E_.tall, E_.anim, E_.ghost, E_.buttonArt, E_.scene = true, "error", true, nil, true
  E_.cog, E_.close = { 925, 58 }, { 990, 40 }
  E_.row = { 88, 176, 418, 606 }
  E_.header = { { 61.8, 145.2 }, { 219.7, 87.3 }, { 321.7, 88.3 }, { 613.1, 89.3 }, { 715.1, 90.3 } }
  E_.headY, E_.headH = 127.9, 59
  E_.online = { 106, 52 }
  E_.pillar, E_.edgeGlow = true, true
  E_.page = nil -- (its own painted scene instead of a page picture)
  -- held only by the dark bar left and right of the crest, the stone sides and the bottom edge
  -- (12 Dec 2026, user: "this part i marked red still isn't draggable") the pillar crest holds the window too
  E_.drag = { { "eCrest", 335, 0, 690, 118 }, { "eTopL", 14, 22, 335, 96 }, { "eTopR", 690, 22, 1011, 96 }, { "eLeft", 14, 174, 50, 940 },
    { "eRight", 974, 174, 1011, 940 }, { "eBottom", 14, 940, 1011, 1004 } }
  E_.clock = { cap = { 512.2, 115 }, time = { 512.2, 139 } }
  E_.scale = { 840, 114, 834, 131, 112 }
  -- (24 Dec 2026, user: "Could we also add this skin ... fitted to our rectangle") the UpsiUI picture. The octopus emblem is
  -- a picture of its own over the frame (tools\MakeUpsiSkinArt.ps1): emblem = { middle x, middle y, size } on the picture,
  -- so it stays sharp, keeps its colours under every colour profile and rises above the window.
  Skin("upsi", "UpsiUI", { .045, .08, .115 }, {
    panel = { .055, .095, .13 }, card = { .065, .11, .15 }, head = { .1, .155, .185 }, field = { .025, .045, .065 }, btn = { .08, .135, .18 },
    line = { .34, .3, .22 }, lineHi = { .62, .5, .3 }, accent = { .92, .72, .36 }, label = { .86, .78, .6 }, title = { 1, .88, .62 } })
  local U_ = X.SKINS.upsi
  U_.cog, U_.clock, U_.buttonArt, U_.page = nil, nil, nil, nil
  U_.cogAt, U_.close = { 949, 114 }, { 977, 94 }
  -- (user: "center this the lines on the text at each side move the logo down") the points left and right of its name lie
  -- on the window's top gold line (y 84); its top is no higher than the other skins' crests
  U_.emblem = { 512.4, 87.1, 200 }
  U_.drag = { { "top", 28, 82, 996, 174 }, { "crest", 416, 0, 608, 82 }, { "left", 28, 174, 50, 940 },
    { "right", 974, 174, 996, 940 }, { "bottom", 28, 940, 996, 998 } }
  X.SKIN_ORDER = { "upsi", "xmas", "octo", "cartoon", "gothic", "horde", "alliance", "steampunk", "error" }
  function X.Skin()
    local s = B and B.Store and B.Store().skin
    if s and X.SKINS[s] then return s end
    return "upsi" -- the standard one (24 Dec 2026; who had Christmas keeps it: pfUI.KeepSkin)
  end
  function X.Def() return X.SKINS[X.Skin()] end
  X.FS = 1080 / (X.R - X.L)
  local FS = X.FS
  -- how much wider and taller (less than 0: shorter) the frame is than its picture, in picture pixels
  X.EX = X.WIDTH / FS - (X.R - X.L)
  X.EY = X.HEIGHT / FS - (X.B - X.T)
  -- where the corner at the left ends at height y
  local function LeftEnd(y) return X.Def().side and y and y > 125 and 246 or 60 end
  -- a place on the picture -> the same place on the wide frame (corners, crest and what is in them keep their shape)
  -- the middle that keeps its shape: x from, to (a skin with painted buttons has a narrower one in their row:
  -- row = { y from, y to, x from, x to }, so all of them get wider by the same)
  local function Middle(y)
    local r = X.Def().row
    if r and y and y > r[1] and y < r[2] then return r[3], r[4] end
    return 300, 724
  end
  function X.MapX(x, y)
    local a, half = LeftEnd(y), X.EX / 2
    local l, r = Middle(y)
    if x <= a then return x end
    if x < l then return a + (x - a) * (l + half - a) / (l - a) end
    if x <= r then return x + half end
    if x < 964 then return r + half + (x - r) * (964 - r + half) / (964 - r) end
    return x + X.EX
  end
  function X.MapY(y)
    if y <= 240 then return y end
    if y < 870 then return 240 + (y - 240) * (630 + X.EY) / 630 end
    return y + X.EY
  end

  -- ---------------------------------------------------------------- the lights
  -- every bulb in the picture { x, y, 1 = a pale blue one }, in order round the window. In frame.tga they are unlit;
  -- each gets a light over it here.
  X.BULBS = {
    { 20, 218 }, { 41, 224 }, { 33, 205 }, { 32, 165 }, { 38, 152 }, { 24, 144 }, { 101, 90 }, { 138, 100 }, { 152, 89 },
    { 165, 91 }, { 182, 100, 1 }, { 210, 107 }, { 223, 97 }, { 233, 115 }, { 256, 117 }, { 282, 115 }, { 304, 108 },
    { 321, 99 }, { 360, 106 }, { 364, 94 }, { 370, 77 }, { 393, 51 }, { 403, 76 }, { 410, 103 }, { 441, 73 }, { 470, 123 },
    { 554, 124 }, { 611, 69 }, { 635, 69, 1 }, { 644, 107 }, { 701, 99 }, { 719, 109 }, { 741, 116 }, { 767, 118 },
    { 790, 115 }, { 800, 97 }, { 813, 107 }, { 841, 100, 1 }, { 857, 91 }, { 870, 91 }, { 886, 99 }, { 899, 85 },
    { 910, 91 }, { 997, 144 }, { 981, 150 }, { 990, 165 }, { 984, 199 }, { 1002, 219 }, { 981, 219 }, { 988, 876 },
    { 982, 896 }, { 1000, 924 }, { 991, 936 }, { 990, 948 }, { 939, 1001 }, { 921, 986 }, { 902, 998 }, { 875, 993 },
    { 836, 1000 }, { 791, 996 }, { 231, 996 }, { 186, 1000 }, { 148, 993 }, { 119, 998 }, { 101, 986 }, { 84, 1001 },
    { 31, 949 }, { 32, 933 }, { 40, 896 },
  }
  local WARM, BLUE = { 1, .78, .36 }, { .45, .75, 1 }
  local PARTY = { { 1, .22, .16 }, { .3, 1, .35 }, { 1, .78, .3 }, { .35, .6, 1 } }
  -- C.art.xmaslights: how they flash; seconds from bright to bright (0 = always lit)
  X.SPEED = { slow = 5, faster = 2.5, steady = 0 }
  -- how bright a bulb of group 0-2 is at time t: the three groups fade one after the other, like a string of lights
  function X.Glow(t, group, period)
    if not period or period <= 0 then return .85 end
    local v = (1 + math.sin(6.2832 * (t / period + group / 3))) / 2
    v = v * v * (3 - 2 * v)
    return .08 + .92 * v
  end
  function X.PaintLights()
    local h = X.lights
    if not h then return end
    -- (12 Dec 2026, user: "skippin skins fast bugs them out") only the Christmas skin has lights, whoever asks
    if not X.Def().lights then h:Hide() return end
    local mode = C.art and C.art.xmaslights or "faster"
    if mode == "off" then h:Hide() return end
    h.period = X.SPEED[mode] or X.SPEED.slow
    if pfUI.octonew and pfUI.octonew.Calm() then h.period = 0 end -- (Home > "No flashing or moving": lit, still)
    for i, t in ipairs(h.bulbs) do
      local c = t.blue and BLUE or WARM
      if C.art and C.art.xmascolor == "party" then c = PARTY[math.mod(i, 4) + 1] end
      t:SetVertexColor(c[1], c[2], c[3], 1)
    end
    h.at = nil
    h:Show()
  end
  local function Lights(art)
    -- one string of lights only: a second one left the first lit on other skins
    if X.lights then
      if X.lights:GetParent() == art then X.PaintLights() return end
      X.lights:Hide()
    end
    local h = CreateFrame("Frame", nil, art)
    h:SetAllPoints(art)
    h:SetFrameLevel(art:GetFrameLevel() + 3)
    h.bulbs = {}
    for i, b in ipairs(X.BULBS) do
      local t = h:CreateTexture(nil, "OVERLAY")
      t:SetTexture(PATH .. "glow")
      t:SetBlendMode("ADD")
      t:SetWidth(40 * FS)
      t:SetHeight(40 * FS)
      t:SetPoint("CENTER", art, "TOPLEFT", (X.MapX(b[1], b[2]) + .5) * FS, -(X.MapY(b[2]) + .5) * FS)
      t.blue, t.group = b[3] == 1, math.mod(i, 3)
      table.insert(h.bulbs, t)
    end
    -- (runs only while the window is open; three brightnesses worked out, 25 times a second)
    local g = {}
    h:SetScript("OnUpdate", function()
      local now = GetTime()
      if (this.at or 0) > now then return end
      this.at = now + (this.period > 0 and .04 or 1)
      for n = 0, 2 do g[n] = X.Glow(now, n, this.period) end
      for _, t in ipairs(this.bulbs) do t:SetAlpha(g[t.group]) end
    end)
    X.lights = h
    X.PaintLights()
  end

  -- ---------------------------------------------------------------- the frame
  -- x, y on the picture -> an anchor on the window's art
  function X.At(frame, x, y, point)
    frame:ClearAllPoints()
    frame:SetPoint(point or "CENTER", X.art, "TOPLEFT", X.MapX(x, y) * FS, -X.MapY(y) * FS)
  end
  -- the same with x on the wide frame itself (our own bars, which follow nothing painted)
  function X.Spot(frame, x, y, point)
    frame:ClearAllPoints()
    frame:SetPoint(point or "CENTER", X.art, "TOPLEFT", x * FS, -X.MapY(y) * FS)
  end

  -- one picture drawn in pieces: takes the calls of a single texture
  local Many = {}
  Many.__index = Many
  for _, m in ipairs({ "SetTexture", "SetVertexColor", "SetAlpha", "Show", "Hide" }) do
    local name = m
    Many[name] = function(self, a, b, c, d)
      for _, t in ipairs(self) do t[name](t, a, b, c, d) end
      if name == "Show" then self.shown = true elseif name == "Hide" then self.shown = nil end
    end
  end
  function Many:IsShown() return self.shown end
  -- the pieces of picture i (1-4: 510 px squares from x 2, y 6; 5-6: the two 254 px tall ones above them)
  local function Pieces(i, layer)
    local list = setmetatable({ shown = true }, Many)
    local col = math.mod(i - 1, 2)
    local rows = (i > 4) and { { -248, 6 } } or (i < 3 and { { 6, 125 }, { 125, 240 }, { 240, 516 } } or { { 516, 870 }, { 870, 1026 } })
    for _, r in ipairs(rows) do
      for k = 1, 3 do
        -- (the page's opening is see-through: nothing to draw there)
        local open = r[1] >= 240 and r[2] <= 870 and ((col == 0 and k > 1) or (col == 1 and k < 3))
        if not open then
          local t = X.art:CreateTexture(nil, layer)
          t.x0, t.y0, t.high = 2 + col * 510, (i > 4) and -248 or (i > 2 and 516 or 6), (i > 4) and 256 or 512
          t.y1, t.y2, t.k, t.col = r[1], r[2], k, col
          table.insert(list, t)
        end
      end
    end
    return list
  end
  -- every piece at its place (again when a skin with another left corner is picked)
  function X.PlaceArt()
    local row = X.Def().row
    local function Do(list)
      for _, t in ipairs(list) do
        -- (the two cuts across the top sit where the skin's button row is)
        t.r1 = t.y1 == 125 and row and row[1] or t.y1 == 240 and row and row[2] or t.y1
        t.r2 = t.y2 == 125 and row and row[1] or t.y2 == 240 and row and row[2] or t.y2
        local a = LeftEnd((t.r1 + t.r2) / 2)
        local l, r = Middle((t.r1 + t.r2) / 2)
        local cuts = (t.col == 0) and { 2, a, l, 512 } or { 512, r, 964, 1022 }
        local x1, x2 = cuts[t.k], cuts[t.k + 1]
        t:SetTexCoord((x1 - t.x0 + 1) / 512, (x2 - t.x0 + 1) / 512, (t.r1 - t.y0 + 1) / t.high, (t.r2 - t.y0 + 1) / t.high)
        t:ClearAllPoints()
        local mid = (t.r1 + t.r2) / 2
        t:SetPoint("TOPLEFT", X.art, "TOPLEFT", X.MapX(x1, mid) * FS, -X.MapY(t.r1) * FS)
        t:SetPoint("BOTTOMRIGHT", X.art, "TOPLEFT", X.MapX(x2, mid) * FS, -X.MapY(t.r2) * FS)
      end
    end
    for _, set in ipairs({ X.tiles, X.layerA, X.layerB, X.layerC }) do
      for _, list in pairs(set) do Do(list) end
    end
    for i, t in ipairs(X.lights and X.lights.bulbs or {}) do
      local b = X.BULBS[i]
      t:ClearAllPoints()
      t:SetPoint("CENTER", X.art, "TOPLEFT", (X.MapX(b[1], b[2]) + .5) * FS, -(X.MapY(b[2]) + .5) * FS)
    end
  end

  -- where an unmoved window sits: with a big emblem a little under the screen's middle, so what rises above it and the
  -- border below it have equal room
  function X.Middle(f)
    f:ClearAllPoints()
    f:SetPoint("CENTER", UIParent, "CENTER", 0, X.Def().emblem and -math.floor((X.T - (1004 - X.B)) / 2 * FS + .5) or 0)
  end

  function X.Frame(f)
    X.win = f
    local art = CreateFrame("Frame", nil, f)
    X.art = art
    art:SetFrameLevel(f:GetFrameLevel() + 8)
    art:SetWidth((1024 + X.EX) * FS)
    art:SetHeight((1024 + X.EY) * FS)
    art:SetPoint("TOPLEFT", f, "TOPLEFT", -X.L * FS, X.T * FS)
    -- four pictures of 512 x 512 (10 Dec 2026): the game unpacks every picture into one 512 x 512 buffer without a check,
    -- so the one of 1024 x 1024 crashed it (#132 at 004492E5) unless ClassicAPI or DucielPerf made that buffer bigger.
    -- Each shows 510 of its 512; the 1 px round it is its neighbour's, so no seam shows.
    -- (12 Dec 2026) a tall skin (ERROR) rises above the window: pictures 5 and 6 of 512 x 256 over the four
    X.tiles, X.layerA, X.layerB, X.layerC = {}, {}, {}, {}
    for i = 1, 6 do
      X.tiles[i] = Pieces(i, "ARTWORK")
      X.tiles[i]:SetTexture(X.Def().art .. "frame" .. i)
      if i > 4 then X.tiles[i]:Hide() end
      -- the colour layers over it (shown by X.Restyle when a colour profile is picked)
      for _, which in ipairs({ "A", "B", "C" }) do
        local l = Pieces(i, "OVERLAY")
        l:Hide()
        X["layer" .. which][i] = l
      end
    end
    X.PlaceArt()
    -- the pages' dark green, on the window's lowest frame so everything draws over it; O:ApplyAlpha fades it
    local low = f.backdrop or f
    local bg = low:CreateTexture(nil, "BORDER")
    if X.Def().bgcolor then local c = X.Def().bgcolor bg:SetTexture(c[1], c[2], c[3], 1) else bg:SetTexture(PATH .. "bg") end
    bg:SetAllPoints(f)
    X.bg = bg
    -- the art covers the pages too, so it takes no mouse itself; these solid parts do (you drag the window by them)
    local parts = {}
    function X.PlacePart(p, x1, y1, x2, y2)
      p:ClearAllPoints()
      p:SetPoint("TOPLEFT", art, "TOPLEFT", X.MapX(x1) * FS, -X.MapY(y1) * FS)
      p:SetWidth((X.MapX(x2) - X.MapX(x1)) * FS)
      p:SetHeight((X.MapY(y2) - X.MapY(y1)) * FS)
    end
    local function Part(key, x1, y1, x2, y2)
      local p = CreateFrame("Frame", nil, art)
      p:SetFrameLevel(art:GetFrameLevel() + 1)
      X.PlacePart(p, x1, y1, x2, y2)
      p:EnableMouse(true)
      p:RegisterForDrag("LeftButton")
      p:SetScript("OnDragStart", function() f:StartMoving() end)
      p:SetScript("OnDragStop", function() f:StopMovingOrSizing() end)
      p:SetScript("OnHide", function() f:StopMovingOrSizing() end)
      parts[key] = p
    end
    Part("top", 28, 82, 996, 174)
    Part("crest", 345, 12, 690, 82)
    Part("left", 28, 174, 50, 940)
    Part("right", 974, 174, 996, 940)
    Part("bottom", 28, 940, 996, 998)
    X.parts = parts
    X.PartAt = function(key, x1, y1, x2, y2) if not parts[key] then Part(key, x1, y1, x2, y2) end return parts[key] end
    if X.Def().lights then Lights(art) end
    if X.Restyle then X.Restyle() end
    return art, parts
  end

  -- the picture's own X at the top right, made to work: a light comes on over it
  function X.Close(f, fn)
    local b = CreateFrame("Button", nil, f)
    b:SetFrameLevel(f:GetFrameLevel() + 20)
    b:SetWidth(30 * FS)
    b:SetHeight(30 * FS)
    X.At(b, 981, 96)
    X.closeBtn = b
    local hl = b:CreateTexture(nil, "HIGHLIGHT")
    hl:SetTexture(PATH .. "glow")
    hl:SetBlendMode("ADD")
    hl:SetVertexColor(1, .6, .3, .8)
    hl:SetWidth(52 * FS)
    hl:SetHeight(52 * FS)
    hl:SetPoint("CENTER", b, "CENTER", 0, 0)
    b:SetScript("OnClick", fn)
    return b
  end

  -- (12 Dec 2026) the cog left of the X: opens UI settings (Settings > UI look), as OctoOps' cog opens its settings
  function X.Cog(f, fn)
    local b = CreateFrame("Button", nil, f)
    b:SetFrameLevel(f:GetFrameLevel() + 20)
    b:SetWidth(24 * FS)
    b:SetHeight(24 * FS)
    if X.Def().cog then X.At(b, X.Def().cog[1], X.Def().cog[2]) elseif X.Def().cogAt then X.Spot(b, X.Def().cogAt[1] + X.EX, X.Def().cogAt[2]) elseif X.Skin() == "octo" then X.Spot(b, 949 + X.EX, 114) else X.Spot(b, 951 + X.EX, 96) end
    local t = b:CreateTexture(nil, "ARTWORK")
    t:SetTexture(pfUI_DIR .. "img\\octoskin\\cog")
    t:SetAllPoints(b)
    b.pic = t
    if X.Def().cog then t:Hide() end
    local hl = b:CreateTexture(nil, "HIGHLIGHT")
    hl:SetTexture(PATH .. "glow")
    hl:SetBlendMode("ADD")
    hl:SetVertexColor(1, .8, .45, .7)
    X.cog = b
    hl:SetWidth(44 * FS)
    hl:SetHeight(44 * FS)
    hl:SetPoint("CENTER", b, "CENTER", 0, 0)
    b:SetScript("OnClick", fn)
    return b
  end

  -- ---------------------------------------------------------------- buttons
  -- button.tga: 180 x 60 used in 256 x 64, the corner ornaments in its 40 px ends. w = width in picture px.
  -- The picture and the words are one group in the middle of the button, clear of the corner ornaments.
  function X.Fit(b, top)
    local pw, gap = b.pic and b.pic:GetWidth() or 0, b.pic and 6 or 0
    local room = (b:GetWidth() or 60) - 24 - pw - gap
    local size = top or 13
    while true do
      W.Font(b.label, size)
      if size <= 8 or (b.label:GetStringWidth() or 0) <= room then break end
      size = size - 1
    end
    if b.pic then
      local tw = b.label:GetStringWidth() or 0
      b.pic:ClearAllPoints()
      b.pic:SetPoint("LEFT", b, "CENTER", -math.floor((pw + gap + tw) / 2 + .5), 0)
      b.label:ClearAllPoints()
      b.label:SetPoint("LEFT", b.pic, "RIGHT", gap, 0)
    end
    return size
  end
  -- buttons side by side wear one letter size: the largest that fits them all
  function X.FitAll(list)
    local low = 13
    for _, b in ipairs(list) do low = math.min(low, X.Fit(b, low)) end
    for _, b in ipairs(list) do X.Fit(b, low) end
  end
  -- (12 Dec 2026, live skins) every button gets both looks: the painted red-and-gold one (Christmas) and a slate one
  -- with a bronze edge (Octo); X.Look(b) shows the one the skin uses, so a skin change repaints them at once
  X.buttons = X.buttons or {}
  function X.Look(b)
    local def = X.Def()
    local flat = def.flat
    for _, t in ipairs(b.xart or {}) do if flat then t:Hide() else t:Show() end end
    -- (12 Dec 2026, user: "look at our buttons ... the frame how they should be") a skin's own painted button
    -- (button.tga cut from its picture by MakeOctoSkinArt.ps1: edge, middle, edge), only on the buttons that ask for it
    if def.buttonArt and b.xart then
      if not b.sart then
        b.sart = {}
        local h = b:GetHeight() or 26
        local cap = 6 * h / 32
        local function Slice(a, z)
          local t = b:CreateTexture(nil, "BACKGROUND")
          t:SetTexCoord(a / 16, z / 16, 0, 1)
          table.insert(b.sart, t)
          return t
        end
        local l, m, r = Slice(0, 6), Slice(6, 10), Slice(10, 16)
        l:SetWidth(cap) l:SetPoint("TOPLEFT", b, "TOPLEFT", 0, 0) l:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 0, 0)
        r:SetWidth(cap) r:SetPoint("TOPRIGHT", b, "TOPRIGHT", 0, 0) r:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 0, 0)
        m:SetPoint("TOPLEFT", l, "TOPRIGHT", 0, 0) m:SetPoint("BOTTOMRIGHT", r, "BOTTOMLEFT", 0, 0)
      end
      for _, t in ipairs(b.sart) do t:SetTexture(def.art .. "button") t:Show() end
      local ink = def.buttonInk or { 1, .95, .86 }
      if b.label then b.label:SetTextColor(ink[1], ink[2], ink[3]) end
      b:SetBackdrop(nil)
      return
    end
    for _, t in ipairs(b.sart or {}) do t:Hide() end
    if b.label then b.label:SetTextColor(1, .95, .86) end
    if flat then W.Flat(b, K.btn, 1, K.lineHi) else b:SetBackdrop(nil) end
  end
  -- (12 Dec 2026, ERROR) a skin whose picture paints the header buttons whole (icon and words): ours lie over them unseen,
  -- with only a warm light when the mouse is on one
  function X.Ghost(b, on)
    if on then
      b.ghost = true
      if b.octoEdgeGlow then b.octoEdgeGlow:Hide() end
      for _, t in ipairs(b.xart or {}) do t:Hide() end
      for _, t in ipairs(b.sart or {}) do t:Hide() end
      b:SetBackdrop(nil)
      if b.pic then b.pic:Hide() end
      b.label:SetAlpha(0)
      if not b.ghostHi then
        b.ghostHi = b:CreateTexture(nil, "HIGHLIGHT")
        b.ghostHi:SetTexture(pfUI_DIR .. "img\\glow\\halo")
        b.ghostHi:SetBlendMode("ADD")
        b.ghostHi:SetVertexColor(1, .55, .2, .55)
        b.ghostHi:SetPoint("TOPLEFT", b, "TOPLEFT", -10, 10)
        b.ghostHi:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 10, -10)
      end
      b.ghostHi:Show()
    elseif b.ghost then
      b.ghost = nil
      if b.pic then b.pic:Show() end
      b.label:SetAlpha(1)
      if b.ghostHi then b.ghostHi:Hide() end
      X.Look(b)
    end
  end
  -- the header buttons: where the skin's picture painted them, else their Christmas places
  function X.LayoutHeader()
    local lay = X.Def().header
    for i, b in ipairs(X.headList or {}) do
      local x, w = b.headX, b.headW
      if lay and lay[i] then
        local y = X.Def().headY or 150
        x = X.MapX(lay[i][1], y)
        w = X.MapX(lay[i][1] + lay[i][2], y) - x
      end
      if x and w then
        b:SetWidth(w * FS)
        b:SetHeight((lay and X.Def().headH or 31) * FS)
        X.Spot(b, x, lay and X.Def().headY or 150, "LEFT")
      end
      X.Ghost(b, lay and X.Def().ghost)
    end
    if not X.headList then return end
    for _, b in ipairs(X.headList) do b.headText = b.headText or b.label:GetText() end
    if not lay then
      for _, b in ipairs(X.headList) do b.label:SetText(b.headText) end
      X.FitAll(X.headList)
      return
    end
    -- (12 Dec 2026, user: "the text on ranks leaves the box ... also quite small") on a skin's narrower painted buttons
    -- a two-word-group name goes on two lines as the picture has it.
    -- (same day, user: "all texts are different size in buttons keep them to the same size as each other") every
    -- header button wears ONE size: the largest (up to 13 px) at which every button's words fit, two-line ones too
    local two = {}
    for _, b in ipairs(X.headList) do
      local _, _, a, z = string.find(b.headText or "", "^(.-)%s+(&.+)$")
      if a then
        b.label:SetText(a .. "\n" .. z)
        b.label:SetJustifyH("CENTER")
        two[b] = true
      else
        b.label:SetText(b.headText)
      end
    end
    local low = 13
    for _, b in ipairs(X.headList) do
      if two[b] then
        local room = (b:GetWidth() or 60) - 24 - (b.pic and (b.pic:GetWidth() or 17) + 4 or 0)
        local size = low
        while size > 8 do
          W.Font(b.label, size)
          if (b.label:GetStringWidth() or 0) <= room then break end
          size = size - 1
        end
        low = math.min(low, size)
      else
        low = math.min(low, X.Fit(b, low))
      end
    end
    for _, b in ipairs(X.headList) do
      if two[b] then
        W.Font(b.label, low)
        if b.pic then
          b.pic:ClearAllPoints()
          b.pic:SetPoint("LEFT", b, "LEFT", 8, 0)
          b.label:ClearAllPoints()
          b.label:SetPoint("CENTER", b, "CENTER", ((b.pic:GetWidth() or 17) + 4) / 2, 0)
        end
      else
        X.Fit(b, low)
      end
    end
  end
  function X.Button(b, w, icon, tall, pic)
    local h = tall or 31 * FS
    b:SetWidth(w * FS)
    b:SetHeight(h)
    for _, r in ipairs({ b:GetRegions() }) do
      if r.GetDrawLayer and r:GetDrawLayer() == "HIGHLIGHT" then r:SetAlpha(0) end
    end
    b:SetScript("OnMouseDown", nil)
    b:SetScript("OnMouseUp", nil)
    b.xart = {}
    local cap = 40 * h / 60
    local function Skin(layer, add, host)
      local function Slice(a, z)
        local t = (host or b):CreateTexture(nil, layer)
        t:SetTexture(PATH .. "button")
        t:SetTexCoord(a / 256, z / 256, 0, 60 / 64)
        if add then t:SetBlendMode("ADD") t:SetVertexColor(.6, .5, .4, 1) end
        table.insert(b.xart, t)
        return t
      end
      local l, m, r = Slice(0, 40), Slice(40, 140), Slice(140, 180)
      l:SetWidth(cap)
      l:SetPoint("TOPLEFT", b, "TOPLEFT", 0, 0)
      l:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 0, 0)
      r:SetWidth(cap)
      r:SetPoint("TOPRIGHT", b, "TOPRIGHT", 0, 0)
      r:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 0, 0)
      m:SetPoint("TOPLEFT", l, "TOPRIGHT", 0, 0)
      m:SetPoint("BOTTOMRIGHT", r, "BOTTOMLEFT", 0, 0)
      if X.Def().flat then l:Hide() m:Hide() r:Hide() end
    end
    b.Skin = Skin
    Skin("BACKGROUND")
    Skin("HIGHLIGHT", true)
    if icon then
      b.pic = b:CreateTexture(nil, "ARTWORK")
      b.pic:SetTexture(PATH .. "ic-" .. icon)
      b.pic:SetWidth(pic or 17)
      b.pic:SetHeight(pic or 17)
    end
    b.label:SetTextColor(1, .95, .86)
    X.Look(b)
    X.Fit(b)
    table.insert(X.buttons, b)
    return b
  end

  -- a slider whose knob is a snowflake on a gold rail (Christmas) or the plain knob (Octo)
  X.sliders = X.sliders or {}
  function X.KnobLook(s)
    if not s.xplain then
      local th = s:GetThumbTexture()
      s.xplain = th and th:GetTexture() or ""
      s.xsize = th and { th:GetWidth(), th:GetHeight() } or { 16, 16 }
    end
    if X.Def().flat then
      if s.xplain ~= "" then s:SetThumbTexture(s.xplain) end
      local th = s:GetThumbTexture()
      if th then th:SetWidth(s.xsize[1]) th:SetHeight(s.xsize[2]) end
    else
      s:SetThumbTexture(PATH .. "flake")
      local th = s:GetThumbTexture()
      if th then
        th:SetWidth(20)
        th:SetHeight(20)
        th:SetVertexColor(1, 1, 1, 1)
      end
    end
  end
  function X.Slider(s)
    X.KnobLook(s)
    W.FillToThumb(s)
    table.insert(X.sliders, s)
  end

  -- ---------------------------------------------------------------- ERROR's fire and portal (12 Dec 2026)
  -- User: "the flames moving like real flames would amazing animation and the portal wisping and acting like a portal
  -- would add glows where needed". Pictures from tools\MakeErrorFx.ps1. Drawn only while the window shows (its OnUpdate
  -- runs on a frame inside the window), 30 times a second.
  local FX = pfUI_DIR .. "img\\skin-error\\"
  local GLOW = pfUI_DIR .. "img\\glow\\"
  -- base x, base y (the bottom of the fire), height
  local FIRES = { { 381.6, 57, 50 }, { 638.6, 57, 50 }, { 439.5, 135, 30 }, { 584.6, 135, 30 } }
  local PORTAL = { 513, 4, 104 }
  local SWORDS = { { 401, 86 }, { 621, 86 } }
  local function Tex(fx, file, layer, blend)
    local t = fx:CreateTexture(nil, layer or "OVERLAY")
    t:SetTexture(file)
    t:SetBlendMode(blend or "ADD")
    return t
  end
  local function Place(t, x, y, w, h, point)
    t:ClearAllPoints()
    t:SetWidth(w * FS)
    t:SetHeight(h * FS)
    t:SetPoint(point or "CENTER", X.art, "TOPLEFT", X.MapX(x, y) * FS, -X.MapY(y) * FS)
  end
  -- turns a square picture by deg (as the watch hands)
  local function Spin(t, deg)
    local c, s = math.cos(math.rad(deg)) * .70711, math.sin(math.rad(deg)) * .70711
    t:SetTexCoord(.5 - c + s, .5 - s - c, .5 - c - s, .5 - s + c, .5 + c + s, .5 + s - c, .5 + c - s, .5 + s + c)
  end
  local function BuildFx()
    local fx = CreateFrame("Frame", nil, X.art)
    fx:SetFrameLevel(X.art:GetFrameLevel() + 1)
    fx:SetAllPoints(X.art)
    X.fx = fx
    fx.fires = {}
    for i, f in ipairs(FIRES) do
      local one = { x = f[1], y = f[2], h = f[3], seed = i * 1.7 }
      one.glow = Tex(fx, GLOW .. "spark", "ARTWORK")          -- the warm light round the fire
      one.outer = Tex(fx, FX .. "flame")                       -- the big soft tongue
      one.mid = Tex(fx, FX .. "flame")                         -- a second one, out of step
      one.core = Tex(fx, FX .. "flame")                        -- the hot white middle
      one.embers = {}
      for e = 1, 6 do
        local em = Tex(fx, GLOW .. "spark")
        table.insert(one.embers, { t = em, age = math.mod(e * .37 + i * .21, 1), dx = 0, speed = .6 + math.mod(e * .53, .5) })
      end
      table.insert(fx.fires, one)
    end
    local p = { x = PORTAL[1], y = PORTAL[2], s = PORTAL[3] }
    p.back = Tex(fx, GLOW .. "spark", "ARTWORK")
    p.swirl1 = Tex(fx, FX .. "swirl")
    p.swirl2 = Tex(fx, FX .. "swirl")
    p.mist = Tex(fx, FX .. "mist")
    p.wisps = {}
    for w = 1, 12 do
      table.insert(p.wisps, { t = Tex(fx, GLOW .. "spark"), a = w * 30, r = math.mod(w * .29, 1) })
    end
    fx.portal = p
    fx.swords = {}
    for _, sw in ipairs(SWORDS) do table.insert(fx.swords, { x = sw[1], y = sw[2], t = Tex(fx, GLOW .. "spark") }) end
    fx:SetScript("OnUpdate", function()
      local now = GetTime()
      if (this.at or 0) > now then return end
      this.at = now + .033
      X.DrawFx(now)
    end)
  end
  function X.DrawFx(t)
    local fx = X.fx
    if not fx then return end
    local sin = math.sin
    for _, f in ipairs(fx.fires) do
      local s = f.seed
      -- fire never repeats: a few waves of different speeds added up
      local flick = .82 + .1 * sin(t * 7.3 + s) + .06 * sin(t * 13.1 + s * 2) + .04 * sin(t * 23.7 + s * 3)
      local lean = .07 * sin(t * 2.3 + s) + .04 * sin(t * 5.9 + s * 1.3)
      local h, w = f.h * flick, f.h * .5 * (.92 + .08 * sin(t * 9.1 + s))
      Place(f.glow, f.x, f.y - f.h * .35, f.h * 2.2, f.h * 1.8)
      f.glow:SetVertexColor(1, .45, .12)
      f.glow:SetAlpha(.35 + .15 * flick)
      local function Tongue(tx, hh, ww, l, a, r, g, b)
        Place(tx, f.x + l * hh * .4, f.y, ww, hh, "BOTTOM")
        -- the tip sways more than the root
        tx:SetTexCoord(-l, 0, 0, 1, 1 - l, 0, 1, 1)
        tx:SetVertexColor(r, g, b)
        tx:SetAlpha(a)
      end
      Tongue(f.outer, h * 1.05, w * 1.15, lean, .75, 1, .55, .3)
      local h2 = f.h * (.8 + .12 * sin(t * 8.7 + s * 2.2) + .05 * sin(t * 17 + s))
      Tongue(f.mid, h2, w * .85, lean * 1.6 - .03 * sin(t * 4 + s), .65, 1, .7, .35)
      Tongue(f.core, h * .55, w * .45, lean * .6, .9, 1, .95, .8)
      for _, em in ipairs(f.embers) do
        em.age = em.age + .033 * em.speed * .9
        if em.age >= 1 then em.age = em.age - 1 em.dx = (math.random() - .5) * f.h * .3 end
        local a = em.age
        local ex = f.x + em.dx + sin(t * 3 + a * 6 + s) * f.h * .08
        local ey = f.y - f.h * .5 - a * f.h * 1.3
        local sz = f.h * .12 * (1 - a * .6)
        Place(em.t, ex, ey, sz, sz)
        em.t:SetVertexColor(1, .55 + .3 * (1 - a), .2)
        em.t:SetAlpha((1 - a) * (.6 + .4 * sin(t * 20 + a * 9)))
      end
    end
    local p = fx.portal
    local pulse = .5 + .5 * sin(t * 1.6)
    Place(p.back, p.x, p.y, p.s * 1.5, p.s * 1.6)
    p.back:SetVertexColor(1, .42, .1)
    p.back:SetAlpha(.35 + .25 * pulse)
    Place(p.swirl1, p.x, p.y, p.s, p.s)
    Spin(p.swirl1, t * 40)
    p.swirl1:SetVertexColor(1, .5, .15)
    p.swirl1:SetAlpha(.45 + .15 * pulse)
    Place(p.swirl2, p.x, p.y, p.s * .8, p.s * .8)
    Spin(p.swirl2, -t * 65 + 60)
    p.swirl2:SetVertexColor(1, .78, .4)
    p.swirl2:SetAlpha(.35 + .2 * (1 - pulse))
    Place(p.mist, p.x + 4 * sin(t * .7), p.y + 3 * sin(t * .9), p.s * (.7 + .1 * pulse), p.s * (.8 + .1 * pulse))
    p.mist:SetVertexColor(1, .85, .6)
    p.mist:SetAlpha(.18 + .14 * pulse)
    -- wisps drawn in towards the middle, round and round
    for _, w in ipairs(p.wisps) do
      w.r = w.r - .033 * .35
      w.a = w.a + .033 * (120 + 200 * (1 - w.r))
      if w.r <= .05 then w.r = 1 w.a = math.random(0, 359) end
      local rad = math.rad(w.a)
      local wx, wy = p.x + math.cos(rad) * p.s * .5 * w.r, p.y + math.sin(rad) * p.s * .55 * w.r
      local sz = 4 + 7 * w.r
      Place(w.t, wx, wy, sz, sz)
      w.t:SetVertexColor(1, .7 + .3 * (1 - w.r), .4 + .5 * (1 - w.r))
      w.t:SetAlpha(math.min(1, (1 - w.r) * 2.5) * w.r * 1.6)
    end
    -- the statues' blue blades breathe
    for i, sw in ipairs(fx.swords) do
      Place(sw.t, sw.x, sw.y, 34, 60)
      sw.t:SetVertexColor(.35, .5, 1)
      sw.t:SetAlpha(.3 + .25 * (.5 + .5 * sin(t * 2.1 + i * 2)))
    end
  end
  -- the scene keeps the picture's shape (1040 x 632) at whatever width the page has
  function X.SceneSize()
    if not X.scene then return end
    -- the page's width from the layout itself (GetWidth is 0 or old before the game has placed it)
    local w = (X.ContentW and X.ContentW() or 760) - 2
    -- (never higher than the page)
    local h = math.min(w / 1.646, X.HEIGHT - 124)
    X.scene:SetHeight(h)
    X.scene2:SetHeight(h)
  end
  -- (12 Dec 2026, user's mock-up "WITH THE BUTTON GLOW EFFECTS") glowing orange edges round buttons, tabs, heads and
  -- cards: a frame 8 px larger all round with a glow edge (tools\MakeErrorFx.ps1 edge.tga, its line in the middle)
  local GLOWA
  function X.EdgeGlow(f, col)
    if not GLOWA then GLOWA = { [K.btn] = .95, [K.head] = .8, [K.card] = .45, [K.lineHi] = .95, [K.accent] = .95 } end
    -- (not on the header buttons lying unseen over the painted ones)
    local a = col and not f.ghost and GLOWA[col]
    local g = f.octoEdgeGlow
    if not a then if g then g:Hide() end return end
    if not g then
      g = CreateFrame("Frame", nil, f)
      g:SetPoint("TOPLEFT", f, "TOPLEFT", -8, 8)
      g:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 8, -8)
      g:SetBackdrop({ edgeFile = FX .. "edge", edgeSize = 16 })
      f.octoEdgeGlow = g
    end
    g:SetBackdropBorderColor(1, .42, .1, a)
    g:Show()
  end
  function X.EdgeGlows(on)
    W.OnFlat = on and X.EdgeGlow or nil
    GLOWA = nil
    for obj, kind in pairs(W.PAINTED or {}) do
      if type(kind) == "table" and kind[1] == "flat" then
        if on then X.EdgeGlow(obj, kind[2]) elseif obj.octoEdgeGlow then obj.octoEdgeGlow:Hide() end
      end
    end
  end
  -- the stone pillar between the sidebar and the pages (pillar1 + pillar2: 64 x 632 rows of the picture)
  function X.Pillar(on)
    if on and not X.pillar and X.win then
      local f = X.win
      X.pillar = {}
      for k = 1, 2 do
        local t = X.art:CreateTexture(nil, "ARTWORK")
        t:SetTexture(FX .. "pillar" .. k)
        X.pillar[k] = t
      end
      -- (46 of the 64 columns are stone)
      X.pillar[1]:SetTexCoord(0, 46 / 64, 0, 1)
      X.pillar[2]:SetTexCoord(0, 46 / 64, 0, 120 / 128)
      local h = f:GetHeight()
      local x = (X.NAV_W or 204) + 8
      X.pillar[1]:SetPoint("TOPLEFT", f, "TOPLEFT", x, 0)
      X.pillar[1]:SetWidth(40) X.pillar[1]:SetHeight(h * 512 / 632)
      X.pillar[2]:SetPoint("TOPLEFT", X.pillar[1], "BOTTOMLEFT", 0, 0)
      X.pillar[2]:SetWidth(40) X.pillar[2]:SetHeight(h * 120 / 632)
    end
    for _, t in ipairs(X.pillar or {}) do if on then t:Show() else t:Hide() end end
  end
  function X.Anim()
    local on = X.Def().anim == "error" and not (pfUI.octonew and pfUI.octonew.Calm())
    if on and not X.fx and X.art then BuildFx() end
    if X.fx then if on then X.fx:Show() else X.fx:Hide() end end
  end

  -- (12 Dec 2026, user: "make it live") a skin picked on UI look, shown on the open window at once: the frame pictures,
  -- the page colour, the lights, the watch, the cog's place, every button and slider knob
  function X.Restyle()
    local def = X.Def()
    if X.tiles then X.PlaceArt() end
    -- (12 Dec 2026, as OctoOps: the whole frame takes the picked colour) the picture tinted, the page in the bg shade
    local P = W.Paint
    local prof = P and P.Profile()
    -- (12 Dec 2026, user: "look at octoops how it changes the logo ... Ours just smudges colour everywhere") not one
    -- tint over the picture any more: as OctoOps, the picture is split (tools\MakeOctoSkinLayers.ps1) into a grey base,
    -- the main parts (octopus, slate) and the trim (bronze); each part takes its own colour, letters and the X stay
    local layered = def.layers and prof and not prof.original
    local ar, ag, ab, cr, cg, cb, br, bg2, bb
    if layered then ar, ag, ab, cr, cg, cb, br, bg2, bb = P.LayerTints(prof, def.tone2) end
    for i, tex in ipairs(X.tiles or {}) do
      tex:SetTexture(def.art .. "frame" .. i .. (layered and "-base" or ""))
      tex:SetVertexColor(1, 1, 1, 1)
      local la, lc, lb = X.layerA and X.layerA[i], X.layerC and X.layerC[i], X.layerB and X.layerB[i]
      -- (the two pictures above the window only for a tall skin)
      local off = i > 4 and not def.tall
      if off then tex:Hide() else tex:Show() end
      if off then la, lc = nil, nil if lb then lb:Hide() lb = nil end if X.layerA[i] then X.layerA[i]:Hide() X.layerC[i]:Hide() end end
      if lb then
        if layered then lb:SetTexture(def.art .. "frame" .. i .. "-b") lb:SetVertexColor(br, bg2, bb, 1) lb:Show() else lb:Hide() end
      end
      if la and lc then
        if layered then
          la:SetTexture(def.art .. "frame" .. i .. "-a") la:SetVertexColor(ar, ag, ab, 1) la:Show()
          lc:SetTexture(def.art .. "frame" .. i .. "-c") lc:SetVertexColor(cr, cg, cb, 1) lc:Show()
        else
          la:Hide() lc:Hide()
        end
      end
    end
    if X.bg then
      if prof and not prof.original then X.bg:SetTexture(K.bg[1], K.bg[2], K.bg[3], 1)
      elseif def.bgcolor then local c = def.bgcolor X.bg:SetTexture(c[1], c[2], c[3], 1) else X.bg:SetTexture(PATH .. "bg") end
    end
    if def.lights then
      if not X.lights and X.art then Lights(X.art) end
      if X.lights then X.lights:Show() end
      X.PaintLights()
    elseif X.lights then
      X.lights:Hide()
    end
    X.PlaceClock()
    -- (12 Dec 2026, user: "where is the background from the second image") a skin's painted scene behind the pages
    if X.scene then
      if def.scene then
        -- two halves side by side (sharper than one squeezed picture), anchored to meet in the middle
        for k, t in ipairs({ X.scene, X.scene2 }) do
          t:SetTexture(def.art .. "scene" .. k)
          t:Show()
        end
        X.SceneSize()
        if X.mark then X.mark:Hide() end
      else
        X.scene:Hide()
        X.scene2:Hide()
        if X.PaintMark then X.PaintMark() end
      end
    end
    -- (12 Dec 2026, user: "clicking anywhere on the art will drag the frame") a skin says where the window is held
    -- (def.drag); the crest and the pictures are only looked at
    if X.parts then
      local drag = def.drag or {
        { "top", 28, 82, 996, 174 }, { "crest", 345, 12, 690, 82 }, { "left", 28, 174, 50, 940 },
        { "right", 974, 174, 996, 940 }, { "bottom", 28, 940, 996, 998 } }
      for _, p in pairs(X.parts) do p:Hide() end
      for _, d in ipairs(drag) do
        local p = X.PartAt(d[1], d[2], d[3], d[4], d[5])
        X.PlacePart(p, d[2], d[3], d[4], d[5])
        p:Show()
      end
    end
    if X.art then
      local em = X.emblem
      if def.emblem and not em then
        em = CreateFrame("Frame", nil, X.art)
        em:SetFrameLevel(X.art:GetFrameLevel() + 1)
        em.pic = em:CreateTexture(nil, "ARTWORK")
        em.pic:SetAllPoints(em)
        X.emblem = em
      end
      if em and def.emblem then
        local e = def.emblem
        em:SetWidth(e[3] * FS)
        em:SetHeight(e[3] * FS)
        X.At(em, e[1], e[2])
        em.pic:SetTexture(def.art .. "emblem")
        em:Show()
      elseif em then
        em:Hide()
      end
    end
    if X.closeBtn then local c = def.close or { 981, 96 } X.At(X.closeBtn, c[1], c[2]) end
    if X.Anim then X.Anim() end
    X.EdgeGlows(def.edgeGlow and true or false)
    X.Pillar(def.pillar and X.builtPillar and true or false)
    -- the pillar's room is laid out when the window is built: a swap to or from such a skin asks for a reload
    -- (moving the built pages live cut their text)
    if X.builtPillar ~= nil and X.builtPillar ~= (def.pillar and true or false) then
      if not StaticPopupDialogs["PFUI_OCTO_SKIN_RELOAD"] then
        StaticPopupDialogs["PFUI_OCTO_SKIN_RELOAD"] = { text = "This skin lays the window out differently.\nReload the UI now to finish?",
          button1 = ACCEPT or "Reload", button2 = CANCEL or "Later", OnAccept = function() ReloadUI() end,
          timeout = 0, whileDead = 1, hideOnEscape = 1 }
      end
      StaticPopup_Show("PFUI_OCTO_SKIN_RELOAD")
    end
    if X.cog then
      if def.cog then X.At(X.cog, def.cog[1], def.cog[2]) elseif def.cogAt then X.Spot(X.cog, def.cogAt[1] + X.EX, def.cogAt[2]) elseif X.Skin() == "octo" then X.Spot(X.cog, 949 + X.EX, 114) else X.Spot(X.cog, 951 + X.EX, 96) end
      -- a skin with its own painted cog shows that one; the cog picture is for the others
      if X.cog.pic then if def.cog then X.cog.pic:Hide() else X.cog.pic:Show() end end
      if pfUI.coffee then pfUI.coffee.Place() end
    end
    for _, b in ipairs(X.buttons) do X.Look(b) end
    X.LayoutHeader()
    -- (slider knobs keep their look until the window is built again: swapping thumbs live is left out on purpose)
  end
  -- ---------------------------------------------------------------- online, server time
  -- Players online comes from the server's own ".server info" (a command every player may use; our realm bots ask it
  -- every few minutes): asked while the window is open, once a minute, its answer kept out of the chat.
  -- (30 Dec 2026, user: "our online number is off", 1,396 beside the 1387 they had just asked for) it was up to 5 minutes
  -- old, and an answer the player asked for themselves was not read. The same answer tells the real server time: the
  -- game's own clock (GetGameTime) is 12 hours off on Kalimdor (03:17 for 15:17).
  X.ASK = 60
  local HIDE = { "players online", "online players", "server uptime", "server time:", "no such command", "core revision" }
  function X.Reply(text)
    if type(text) ~= "string" then return nil end
    local low = string.lower(text)
    local _, _, n = string.find(low, "^[^%a]*players online:?%s*(%d+)")
    if n then
      X.online = tonumber(n)
      if X.PaintHeader then X.PaintHeader() end
    end
    local _, _, h, m, s = string.find(low, "^[^%a]*server time:.-(%d%d?):(%d%d):(%d%d)")
    if h then X.clockAt = { h * 3600 + m * 60 + s, GetTime() } end
    -- (whoever asked, it is read; hidden only when we did)
    if not X.wait or GetTime() > X.wait then return nil end
    if string.find(low, "no such command", 1, true) then X.noInfo = true end
    for _, p in ipairs(HIDE) do if string.find(low, p, 1, true) then return true end end
    return nil
  end
  -- every chat window hands its events to ChatFrame_OnEvent by name, so this one wrap covers them all
  if type(_G.ChatFrame_OnEvent) == "function" then
    local orig = _G.ChatFrame_OnEvent
    _G.ChatFrame_OnEvent = function(ev, a2, a3, a4, a5)
      if (ev or event) == "CHAT_MSG_SYSTEM" and X.Reply(arg1) then return end
      return orig(ev, a2, a3, a4, a5)
    end
  end
  -- the server's time of day: from its own answer, else the game's clock
  function X.ServerTime()
    local c = X.clockAt
    if c then
      local s = math.mod(math.floor(c[1] + GetTime() - c[2]), 86400)
      return math.floor(s / 3600), math.floor(math.mod(s, 3600) / 60)
    end
    local h, m = GetGameTime()
    return tonumber(h) or 0, tonumber(m) or 0
  end
  function X.AskOnline()
    local now = GetTime()
    if X.noInfo or (X.asked and now - X.asked < X.ASK) then return end
    X.asked, X.wait = now, now + 8
    SendChatMessage(".server info", "SAY")
  end
  function X.Thousands(n)
    local s = tostring(n)
    local _, _, a, b = string.find(s, "^(%d+)(%d%d%d)$")
    return a and (a .. "," .. b) or s
  end
  -- the time and the turning hands: on the Christmas watch, in a skin's painted clock, or (Octo) the time on its own
  function X.PlaceClock()
    local def = X.Def()
    -- (12 Dec 2026) a skin with its own places for ONLINE and Window Scale (ERROR)
    if X.onlineVal and X.onlineCap then
      local on = def.online
      if on then X.At(X.onlineCap, on[1], on[2], "LEFT") X.At(X.onlineVal, on[1], on[2] + 16, "LEFT")
      else X.Spot(X.onlineCap, 103, 141, "LEFT") X.Spot(X.onlineVal, 103, 156, "LEFT") end
    end
    local sp = X.scaleParts
    if sp then
      local sc = def.scale
      sp[1].baseW = sp[1].baseW or sp[1]:GetWidth()
      if sc then X.At(sp[2], sc[1], sc[2], "LEFT") X.At(sp[1], sc[3], sc[4], "LEFT")
      else X.Spot(sp[2], 820 + X.EX, 143, "LEFT") X.Spot(sp[1], 819 + X.EX, 158, "LEFT") end
      -- (12 Dec 2026, user: "scale box still fucked") the slider fits inside the skin's painted panel
      if sc and sc[5] then sp[1]:SetWidth((X.MapX(sc[3] + sc[5], sc[4]) - X.MapX(sc[3], sc[4])) * FS) elseif sp[1].baseW and sp[1].baseW > 0 then sp[1]:SetWidth(sp[1].baseW) end
    end
    local ck = def.clock
    local val, cap = X.clockVal, X.clockCap
    if val and cap then
      val:ClearAllPoints()
      cap:ClearAllPoints()
      if ck then
        X.At(cap, ck.cap[1], ck.cap[2])
        X.At(val, ck.time[1], ck.time[2])
        cap:SetJustifyH("CENTER")
        val:SetJustifyH("CENTER")
        if ck.ink then val:SetTextColor(ck.ink[1], ck.ink[2], ck.ink[3]) cap:SetTextColor(ck.ink[1], ck.ink[2], ck.ink[3])
        else val:SetTextColor(1, 1, 1) cap:SetTextColor(.82, .82, .86) end
      else
        X.Spot(cap, 203, 141, "LEFT")
        X.Spot(val, 203, 156, "LEFT")
        val:SetTextColor(1, 1, 1)
        cap:SetTextColor(K.accent[1], K.accent[2], K.accent[3])
      end
    end
    for _, h in ipairs(X.hands or {}) do
      if ck and not ck.face then
        h:Hide()
      elseif ck then
        h:ClearAllPoints()
        h:SetWidth(ck.hand * .7071 * FS)
        h:SetHeight(ck.hand * .7071 * FS)
        X.At(h, ck.face[1], ck.face[2])
        h:Show()
      elseif X.Skin() == "xmas" then
        h:ClearAllPoints()
        h:SetWidth(22 * .7071 * FS)
        h:SetHeight(22 * .7071 * FS)
        X.At(h, 183.4, 149.2)
        h:Show()
      else
        h:Hide()
      end
    end
  end
  function X.Header(bar)
    local function Pair(x, cap)
      local c = W.Font(bar:CreateFontString(nil, "OVERLAY"), 11, K.accent[1], K.accent[2], K.accent[3])
      X.Spot(c, x, 141, "LEFT")
      c:SetText(cap)
      local v = W.Font(bar:CreateFontString(nil, "OVERLAY"), 17, 1, 1, 1)
      X.Spot(v, x, 156, "LEFT")
      return v, c
    end
    local online, onlineCap = Pair(103, "ONLINE:")
    X.onlineVal, X.onlineCap = online, onlineCap
    local clock, clockCap = Pair(203, "SERVER TIME:")
    X.clockVal, X.clockCap = clock, clockCap
    -- the painted watch tells the server's time (10 Dec 2026, user): its painted hands are off frame1.tga, these two turn
    -- (tools\MakeWatchHands.pl). The square is the hand's picture cut to 1 / sqrt 2, so a turned one stays inside it.
    local function Hand(pic)
      local t = bar:CreateTexture(nil, "OVERLAY")
      t:SetTexture(PATH .. pic)
      t:SetWidth(22 * .7071 * FS)
      t:SetHeight(22 * .7071 * FS)
      X.At(t, 183.4, 149.2)
      return t
    end
    X.hands = { Hand("hand-hour"), Hand("hand-minute") }
    X.PlaceClock()
    function X.Turn(t, deg)
      local c, s = math.cos(math.rad(deg)) * .35355, math.sin(math.rad(deg)) * .35355
      t:SetTexCoord(.5 - c - s, .5 + s - c, .5 - c + s, .5 + s + c, .5 + c - s, .5 - s - c, .5 + c + s, .5 - s + c)
    end
    function X.Watch(h, m)
      if X.watchAt == h * 60 + m then return end
      X.watchAt = h * 60 + m
      X.Turn(X.hands[1], (math.mod(h, 12) + m / 60) * 30)
      X.Turn(X.hands[2], m * 6)
    end
    function X.PaintHeader()
      online:SetText(X.online and X.Thousands(X.online) or "--")
      local h, m = X.ServerTime()
      clock:SetText(string.format("%02d:%02d", h, m))
      X.Watch(h, m)
    end
    local tick = CreateFrame("Frame", nil, bar)
    tick:SetScript("OnShow", function() X.AskOnline() X.PaintHeader() end)
    tick:SetScript("OnUpdate", function()
      if (this.at or 0) > GetTime() then return end
      this.at = GetTime() + 1
      X.AskOnline()
      X.PaintHeader()
    end)
    X.PaintHeader()
  end
end)
