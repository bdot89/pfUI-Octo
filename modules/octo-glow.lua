if UpsiUI_Skip then return end -- pfUI Octo :: glows (12 Dec 2026), OctoOps' Glows.lua brought over. User: "look at the glows ... add them in pfui ...
-- this should be over stuff that is new and added in ... demo them on buttons clean should work same".
-- Ten styles, any colour, picked on Settings > UI look > Glow; the NEW marks (octo-new.lua) wear the picked one.
-- A glow is a set of plain textures on one frame. draw(g, t, c, size, bright) runs every frame while it shows:
--   t seconds since it started (times the speed), c the colour, size and bright the sliders.
-- Whatever a style does not use in a frame is hidden again by itself. Pictures in img\glow\ (OctoOps' topbar-*).
pfUI.octoui = pfUI.octoui or {}
local B = pfUI.octoui
local G = {}
pfUI.glow = G

local PATH = pfUI_DIR .. "img\\glow\\"
local sin, abs, floor, min, max, pi = math.sin, math.abs, math.floor, math.min, math.max, math.pi
local mod = math.mod or math.fmod

-- ---------------------------------------------------------------- settings (per account: B.Store().glow)
G.DEFAULT_COLOUR = { 1, .78, .25 }   -- the NEW marks' gold
function G.Config()
  local s = B.Store and B.Store() or {}
  if type(s.glow) ~= "table" then s.glow = {} end
  local c = s.glow
  c.style = c.style or "chase"
  c.speed, c.size, c.bright = tonumber(c.speed) or 1, tonumber(c.size) or 1, tonumber(c.bright) or 1
  return c
end
function G.Colour()
  local c = G.Config().colour
  if type(c) == "table" then return c end
  if c == "match" and pfUI.octoui.W then local a = pfUI.octoui.W.C.accent return { a[1], a[2], a[3] } end
  return G.DEFAULT_COLOUR
end

-- ---------------------------------------------------------------- drawing
-- (22 Dec 2026, user's pictures: half as wide as what they surround, too high, and "GLOWS JUST LOOK SAME SAME ... LAG")
-- 1. This client's GetWidth / GetHeight of a frame sized by its anchors comes back far too small (.53 of the real size
--    at UI scale .53; honor.lua met it too). Rings are pinned to the frame's own corners, so no size is needed to sit
--    right, and the lights measure from the frame's edges (GetLeft ... GetBottom).
-- 2. The wrong height (14 for 26) also sent every glow into one plain cloud meant for thin rows. That cloud is gone:
--    a thin row gets the picked style, in small. And no style shares a steady cloud with the others any more.
-- 3. A ring is one frame with nine pieces placed ONCE; swelling moves that frame, fading is its alpha. The lights only
--    tell the game what changed. 60 draws a second at most.
local Glow = {}
Glow.__index = Glow
function Glow:Place(w, h) self.w, self.h = w, h end
-- the real size of what it surrounds
local function Measure(g)
  local f = g.frame
  local l, r, t, b = f:GetLeft(), f:GetRight(), f:GetTop(), f:GetBottom()
  if l and r and t and b and r - l > 1 and t - b > 1 then g.w, g.h = r - l, t - b end
end

local function Alpha(v) return max(0, min(1, v)) end
local function Tint(t, c, white)
  white = floor((white or 0) * 20 + .5) / 20
  if t.c1 == c[1] and t.c2 == c[2] and t.c3 == c[3] and t.white == white then return end
  t.c1, t.c2, t.c3, t.white = c[1], c[2], c[3], white
  t:SetVertexColor(c[1] + (1 - c[1]) * white, c[2] + (1 - c[2]) * white, c[3] + (1 - c[3]) * white)
end
local function Fade(t, a)
  a = floor(Alpha(a) * 100 + .5) / 100
  if t.a ~= a then t.a = a t:SetAlpha(a) end
end
local function Wake(t) if not t.on then t.on = true t:Show() end end
local function Next(g, kind)
  local n = (g.used[kind] or 0) + 1
  g.used[kind] = n
  local pool = g[kind]
  if not pool then pool = {} g[kind] = pool end
  return pool[n], pool, n
end

-- a soft light of any size at a point of the frame (y down from its top)
local function Dot(g, x, y, w, h, c, alpha, white)
  local t, pool, n = Next(g, "dots")
  if not t then
    t = g.frame:CreateTexture(nil, "OVERLAY")
    t:SetTexture(PATH .. "spark")
    t:SetBlendMode("ADD")
    pool[n] = t
  end
  Tint(t, c, white)
  Fade(t, alpha)
  if t.w0 ~= w then t.w0 = w t:SetWidth(w) end
  if t.h0 ~= h then t.h0 = h t:SetHeight(h) end
  if t.x0 ~= x or t.y0 ~= y then
    t.x0, t.y0 = x, y
    t:SetPoint("CENTER", g.frame, "TOPLEFT", x, -y)
  end
  Wake(t)
end

-- A ring: the picture (128 x 64) in nine pieces on a frame of its own. The corners (32 x 32 of it) keep their shape and
-- hang on the ring's corners, the sides stretch between them - so its ends never slide over what is on a long row.
-- pad = how far the picture's line lies from its rim.
local function Ring(g, kind, file, pad, grow, c, alpha, white)
  local r, pool, n = Next(g, kind)
  if not r then
    r = CreateFrame("Frame", nil, g.frame)
    r:SetFrameLevel(g.frame:GetFrameLevel())
    r:EnableMouse(false)
    r.bits = {}
    for i = 1, 9 do
      local col, row = mod(i - 1, 3), floor((i - 1) / 3)
      local t = r:CreateTexture(nil, "ARTWORK")
      t:SetTexture(file)
      t:SetBlendMode("ADD")
      t:SetTexCoord(col == 0 and 0 or col == 1 and .25 or .75, col == 0 and .25 or col == 1 and .75 or 1,
        row == 0 and 0 or row == 1 and .49 or .5, row == 0 and .5 or row == 1 and .51 or 1)
      r.bits[i] = t
    end
    pool[n] = r
  end
  local s = floor(min(1.5, min(g.w, g.h) / (64 - 2 * pad)) * 50 + .5) / 50
  local cap = 32 * s
  -- (half pixels: a slow swell moves it a few times a second, not on every draw)
  local out = floor((grow + pad * s) * 2 + .5) / 2
  -- the sides between the corners only where there is real room for them; else the corners meet in the middle (a side
  -- a pixel thin lay over both corners and shone as a small tick)
  local tall, wide = g.h + 2 * out - 2 * cap > cap * .5, g.w + 2 * out - 2 * cap > cap * .5
  if r.cap ~= cap or r.tall ~= tall or r.wide ~= wide then
    r.cap, r.tall, r.wide = cap, tall, wide
    -- the four lines each way: { side of the ring ("" = its middle), pixels from it }
    local X = { { "LEFT", 0 }, wide and { "LEFT", cap } or { "", 0 }, wide and { "RIGHT", -cap } or { "", 0 }, { "RIGHT", 0 } }
    local Y = { { "TOP", 0 }, tall and { "TOP", -cap } or { "", 0 }, tall and { "BOTTOM", cap } or { "", 0 }, { "BOTTOM", 0 } }
    local function At(x, y) local p = y[1] .. x[1] return p == "" and "CENTER" or p end
    for i, t in ipairs(r.bits) do
      local col, row = mod(i - 1, 3) + 1, floor((i - 1) / 3) + 1
      if (row ~= 2 or tall) and (col ~= 2 or wide) then
        t:SetPoint("TOPLEFT", r, At(X[col], Y[row]), X[col][2], Y[row][2])
        t:SetPoint("BOTTOMRIGHT", r, At(X[col + 1], Y[row + 1]), X[col + 1][2], Y[row + 1][2])
        t:Show()
      else
        t:Hide()
      end
    end
  end
  if r.out ~= out then
    r.out = out
    r:SetPoint("TOPLEFT", g.frame, "TOPLEFT", -out, out)
    r:SetPoint("BOTTOMRIGHT", g.frame, "BOTTOMRIGHT", out, -out)
  end
  white = floor((white or 0) * 20 + .5) / 20
  if r.c1 ~= c[1] or r.c2 ~= c[2] or r.c3 ~= c[3] or r.white ~= white then
    r.c1, r.c2, r.c3, r.white = c[1], c[2], c[3], white
    for _, t in ipairs(r.bits) do
      t:SetVertexColor(c[1] + (1 - c[1]) * white, c[2] + (1 - c[2]) * white, c[3] + (1 - c[3]) * white)
    end
  end
  Fade(r, alpha)
  Wake(r)
end
-- the line, "grow" pixels outside the frame (it sits 8 px in from the picture's rim)
local function Edge(g, grow, c, alpha, white) Ring(g, "edges", PATH .. "glow", 8, grow, c, alpha, white) end
-- the soft cloud round it (its clear middle hugs the frame)
local function Halo(g, grow, c, alpha, white) Ring(g, "halos", PATH .. "halo", 16, grow, c, alpha, white) end
-- light inside, from x1 to x2 (0-1) of the width
local function Fill(g, c, alpha, x1, x2)
  local t, pool, n = Next(g, "fills")
  if not t then
    t = g.frame:CreateTexture(nil, "ARTWORK")
    t:SetTexture("Interface\\Buttons\\WHITE8X8")
    t:SetBlendMode("ADD")
    pool[n] = t
  end
  Tint(t, c)
  Fade(t, alpha)
  x1, x2 = floor(1 + (g.w - 2) * (x1 or 0) + .5), floor(1 + (g.w - 2) * (x2 or 1) + .5)
  if t.x1 ~= x1 or t.x2 ~= x2 then
    t.x1, t.x2 = x1, x2
    t:SetPoint("TOPLEFT", g.frame, "TOPLEFT", x1, -1)
    t:SetPoint("BOTTOMRIGHT", g.frame, "BOTTOMLEFT", x2, 1)
  end
  Wake(t)
end

local function Around(g) return 2 * (g.w + g.h) end
-- a point p pixels round the border, clockwise from the top left
local function Border(g, p)
  local w, h = g.w, g.h
  local around = 2 * (w + h)
  p = mod(mod(p, around) + around, around)
  if p < w then return p, 0 end
  p = p - w
  if p < h then return w, p end
  p = p - h
  if p < w then return w - p, h end
  return 0, h - (p - w)
end
local function Wave(t, seconds) return .5 + .5 * sin(t * 2 * pi / seconds) end
-- a light with a fading tail; back = the tail runs the other way
local function Runner(g, at, c, size, bright, tail, step, back)
  for k = 0, tail - 1 do
    local x, y = Border(g, at + (back and k or -k) * step)
    local s = (26 - k * 18 / tail) * size
    Dot(g, x, y, s, s, c, bright * (1 - k * .9 / tail), k == 0 and .8 or 0)
  end
end

-- each style has its own shape: which of line, cloud, lights and fill it uses is what tells them apart
G.STYLES = {
  { key = "chase", name = "Chase", tip = "Two lights chase each other round a thin line.",
    draw = function(g, t, c, size, bright)
      Edge(g, 0, c, .4 * bright)
      local around = Around(g)
      Runner(g, t / 2 * around, c, size, bright, 7, 5 * size)
      Runner(g, (t / 2 + .5) * around, c, size, bright, 7, 5 * size)
    end },
  { key = "breathe", name = "Breathe", tip = "A soft cloud that slowly swells and fades. The calmest one.",
    draw = function(g, t, c, size, bright)
      local pulse = Wave(t, 2.6)
      Halo(g, 5 * pulse * size, c, (.2 + .8 * pulse) * bright)
    end },
  { key = "comet", name = "Comet", tip = "One bright comet with a long tail, nothing else.",
    draw = function(g, t, c, size, bright)
      Runner(g, t / 1.7 * Around(g), c, size * 1.3, bright, 20, 6 * size)
    end },
  { key = "marquee", name = "Marquee", tip = "A row of small bulbs marching round, like a theatre sign.",
    draw = function(g, t, c, size, bright)
      local around = Around(g)
      local count = 3 * min(10, max(3, floor(around / (42 * size))))
      local turn = floor(t * 5)
      for k = 0, count - 1 do
        local x, y = Border(g, k / count * around)
        local lit = mod(k + 900000 - turn, 3) == 0
        local s = (lit and 17 or 9) * size
        Dot(g, x, y, s, s, c, (lit and 1 or .55) * bright, lit and .7 or 0)
      end
    end },
  { key = "flash", name = "Flash", tip = "All of it blinks hard, twice, then rests. Impossible to miss.",
    draw = function(g, t, c, size, bright)
      local at = mod(t, 1.4)
      local on = (at < .16 or (at > .28 and at < .44)) and 1 or max(0, .5 - abs(at - .44))
      Fill(g, c, .55 * on * bright)
      Edge(g, 0, c, (.25 + .75 * on) * bright, .6 * on)
      Halo(g, 0, c, .9 * on * bright)
    end },
  { key = "ripple", name = "Ripple", tip = "Rings spread out, one after the other.",
    draw = function(g, t, c, size, bright)
      for k = 0, 2 do
        local at = mod(t / 2 + k / 3, 1)
        Edge(g, at * 16 * size, c, (1 - at) * bright, .4 * (1 - at))
      end
    end },
  { key = "twinkle", name = "Twinkle", tip = "Little stars light up and fade all along the edge.",
    draw = function(g, t, c, size, bright)
      local around = Around(g)
      for k = 1, 12 do
        local life = t * .9 + k * .37
        local turn = floor(life)
        local up = sin((life - turn) * pi)
        local x, y = Border(g, mod(turn * 97 + k * 61.7, 101) / 101 * around)
        -- a star: a small light with a thin ray each way
        Dot(g, x, y, 12 * size, 12 * size, c, up * bright, .8)
        Dot(g, x, y, 34 * size, 6 * size, c, up * bright, .3)
        Dot(g, x, y, 6 * size, 34 * size, c, up * bright, .3)
      end
    end },
  { key = "shine", name = "Shine", tip = "A band of light sweeps across it.",
    draw = function(g, t, c, size, bright)
      local at = mod(t / 2, 1) * 1.6 - .3
      Edge(g, 0, c, .3 * bright)
      for k = -4, 4 do
        local x1, x2 = max(0, at + k * .03), min(1, at + (k + 1) * .03)
        if x2 > x1 then Fill(g, c, (1 - abs(k) / 5) * .8 * bright, x1, x2) end
      end
    end },
  { key = "corners", name = "Corners", tip = "Four corner brackets close in and open again, like a target.",
    draw = function(g, t, c, size, bright)
      local out = (1 + 6 * Wave(t, 1.3)) * size
      local w, h = g.w, g.h
      -- (a bracket never reaches past the middle of a small icon)
      local lx, ly = min(30 * size, w * .5), min(26 * size, h * .6)
      for k = 1, 4 do
        local left, top = k == 1 or k == 4, k < 3
        local x, y = left and -out or w + out, top and -out or h + out
        local dx, dy = left and 1 or -1, top and 1 or -1
        Dot(g, x + dx * lx * .4, y, lx, 7 * size, c, bright, .5)
        Dot(g, x + dx * lx * .4, y, lx, 7 * size, c, bright, .2)
        Dot(g, x, y + dy * ly * .4, 7 * size, ly, c, bright, .5)
        Dot(g, x, y + dy * ly * .4, 7 * size, ly, c, bright, .2)
      end
    end },
  { key = "clash", name = "Clash", tip = "Two lights race in opposite directions and burst where they meet.",
    draw = function(g, t, c, size, bright)
      local around = Around(g)
      local start = g.w / 2
      local lap = mod(t / 2, 1)
      Runner(g, start + lap * around, c, size, bright, 7, 5 * size)
      Runner(g, start - lap * around, c, size, bright, 7, 5 * size, true)
      local near = min(abs(lap - .5), min(lap, 1 - lap))
      local burst = max(0, 1 - near / .1)
      local x, y = Border(g, start + (abs(lap - .5) < .25 and around / 2 or 0))
      Dot(g, x, y, 80 * size, 34 * size, c, burst * bright, .6)
      Halo(g, 0, c, .9 * burst * bright)
    end },
}
function G.Style(key)
  for _, s in ipairs(G.STYLES) do if s.key == key then return s end end
  return G.STYLES[1]
end

local POOLS = { "dots", "edges", "halos", "fills" }
-- style, colour: only the previews on the Glow page pass them
function Glow:Draw(t, style, colour)
  local cf = G.Config()
  -- (what it surrounds can change size: looked at four times a second)
  if not self.sized or t - self.sized > .25 or t < self.sized then
    self.sized = t
    Measure(self)
  end
  for _, k in ipairs(POOLS) do self.used[k] = 0 end
  -- (12 Dec 2026, user: "the glow should size accordingly to what it is over ... it is smart") lights grow with the
  -- thing they surround: a 16 px icon gets small ones, a tall card big ones (26 px = 1)
  local fit = max(.5, min(1.6, min(self.w, self.h) / 26))
  G.Style(style or cf.style).draw(self, t * cf.speed, colour or G.Colour(), cf.size * fit, cf.bright)
  for _, k in ipairs(POOLS) do
    local pool = self[k]
    if pool then
      for n = self.used[k] + 1, table.getn(pool) do
        if pool[n].on then pool[n].on = nil pool[n]:Hide() end
      end
    end
  end
  if not self.shown then self.shown = true self.frame:Show() end
end
function Glow:Hide() self.shown = nil self.frame:Hide() end

-- parent: the frame it surrounds. Lit glows are drawn by one shared timer while their frame is seen.
G.lit = {}
function G.New(parent, w, h)
  local g = setmetatable({ used = {}, start = GetTime() }, Glow)
  g.frame = CreateFrame("Frame", nil, parent)
  g.frame:SetAllPoints(parent)
  -- (over the frame's own controls too: "over everything")
  g.frame:SetFrameLevel(parent:GetFrameLevel() + 12)
  g.frame:EnableMouse(false)
  w, h = w or parent:GetWidth(), h or parent:GetHeight()
  g:Place(w and w > 1 and w or 80, h and h > 1 and h or 24)
  return g
end
-- keep it drawing (style/colour for a preview); off: hidden
function G.Light(g, on, style, colour)
  if on then
    g.style, g.colour = style, colour
    G.lit[g] = true
  else
    G.lit[g] = nil
    g:Hide()
  end
end
G.RATE = 60
local timer = CreateFrame("Frame")
timer:SetScript("OnUpdate", function()
  local now = GetTime()
  if (this.at or 0) > now then return end
  -- (Home > "No flashing or moving": a glow stands still, a second into its style; drawn again once a second for its size)
  local calm = pfUI.octonew and pfUI.octonew.Calm()
  -- (a little under a 60th: at 60 frames a second every frame draws)
  this.at = now + (calm and 1 or .9 / G.RATE)
  -- (a glow whose frame is hidden is hidden with it: nothing to do)
  for g in pairs(G.lit) do
    if g.frame:GetParent():IsVisible() then g:Draw(calm and 1 or now - g.start, g.style, g.colour) end
  end
end)
