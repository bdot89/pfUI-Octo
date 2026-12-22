-- pfUI Octo :: glows (12 Dec 2026), OctoOps' Glows.lua brought over. User: "look at the glows ... add them in pfui ...
-- this should be over stuff that is new and added in ... demo them on buttons clean should work same".
-- Ten styles, any colour, picked on Settings > UI look > Glow; the NEW marks (octo-new.lua) wear the picked one.
-- A glow is a set of plain textures on one frame. draw(g, t, c, size, bright) runs every frame while it shows:
--   t seconds since it started (times the speed), c the colour, size and bright the sliders.
-- Whatever a style does not use in a frame is hidden again by itself. Pictures in img\glow\ (OctoOps' topbar-*).
pfUI.octoui = pfUI.octoui or {}
local B = pfUI.octoui
local G = {}
pfUI.glow = G

local PATH = "Interface\\AddOns\\pfUI\\img\\glow\\"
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
local Glow = {}
Glow.__index = Glow
function Glow:Place(w, h) self.w, self.h = w, h end

local function Next(g, kind, file)
  local n = (g.used[kind] or 0) + 1
  g.used[kind] = n
  local pool = g[kind]
  if not pool then pool = {} g[kind] = pool end
  local t = pool[n]
  if not t then
    t = g.frame:CreateTexture(nil, kind == "dots" and "OVERLAY" or "ARTWORK")
    t:SetTexture(file)
    t:SetBlendMode("ADD")
    pool[n] = t
  end
  t:Show()
  return t
end
local function Alpha(v) return max(0, min(1, v)) end
local function Tint(t, c, white)
  white = white or 0
  t:SetVertexColor(c[1] + (1 - c[1]) * white, c[2] + (1 - c[2]) * white, c[3] + (1 - c[3]) * white)
end
-- a soft light of any size at a point of the frame (y down from its top)
local function Dot(g, x, y, w, h, c, alpha, white)
  if g.soft then return end
  local t = Next(g, "dots", PATH .. "spark")
  Tint(t, c, white)
  t:SetAlpha(Alpha(alpha))
  t:SetWidth(w)
  t:SetHeight(h)
  t:ClearAllPoints()
  t:SetPoint("CENTER", g.frame, "TOPLEFT", x, -y)
end
-- one piece of a picture, between two points of the frame (y down from its top)
local function Piece(g, kind, file, c, alpha, white, x1, x2, y1, y2, u1, u2, v1, v2)
  local t = Next(g, kind, file)
  Tint(t, c, white)
  t:SetAlpha(alpha)
  t:SetTexCoord(u1, u2, v1, v2)
  t:ClearAllPoints()
  t:SetPoint("TOPLEFT", g.frame, "TOPLEFT", x1, -y1)
  t:SetPoint("BOTTOMRIGHT", g.frame, "TOPLEFT", x2, -y2)
end
local function Row(g, kind, file, c, alpha, white, x0, x1, x2, x3, y1, y2, v1, v2)
  Piece(g, kind, file, c, alpha, white, x0, x1, y1, y2, 0, .25, v1, v2)
  if x2 - x1 > .5 then Piece(g, kind, file, c, alpha, white, x1, x2, y1, y2, .25, .75, v1, v2) end
  Piece(g, kind, file, c, alpha, white, x2, x3, y1, y2, .75, 1, v1, v2)
end
-- (22 Dec 2026, user's picture of "Clean screen while idle": the glow lay over the first letter and the switch) the
-- pictures are 128 x 64; stretched whole over a long row their round ends grew to 90 px and slid over what is on it.
-- Now the corners (32 x 32 of the picture) keep their shape and only what is between them stretches.
-- pad = how far the picture's line lies from its rim
local function Around9(g, kind, file, pad, grow, c, alpha, white)
  local w, h = g.w + grow * 2, g.h + grow * 2
  if w <= 0 or h <= 0 then return end
  alpha = Alpha(alpha)
  local s = min(2.4, min(w, h) / (64 - 2 * pad))
  local out, cap = grow + pad * s, 32 * s
  local x0, x3, y0, y3 = -out, g.w + out, -out, g.h + out
  local x1, x2, y1, y2 = x0 + cap, x3 - cap, y0 + cap, y3 - cap
  if y2 - y1 > .5 then
    Row(g, kind, file, c, alpha, white, x0, x1, x2, x3, y0, y1, 0, .5)
    Row(g, kind, file, c, alpha, white, x0, x1, x2, x3, y1, y2, .49, .51)
    Row(g, kind, file, c, alpha, white, x0, x1, x2, x3, y2, y3, .5, 1)
  else
    Row(g, kind, file, c, alpha, white, x0, x1, x2, x3, y0, y3, 0, 1)
  end
end
-- the edge, "grow" pixels outside the frame (its line sits 8 px in from the picture's rim)
local function Edge(g, grow, c, alpha, white)
  if g.soft then return end
  Around9(g, "edges", PATH .. "glow", 8, grow, c, alpha, white)
end
-- the soft cloud round it (its clear middle hugs the frame)
local function Halo(g, grow, c, alpha, white)
  Around9(g, "halos", PATH .. "halo", 16, grow, c, alpha, white)
end
-- light inside, from x1 to x2 (0-1) of the width
local function Fill(g, c, alpha, x1, x2)
  if g.soft then return end
  local t = Next(g, "fills", "Interface\\Buttons\\WHITE8X8")
  t:SetVertexColor(c[1], c[2], c[3])
  t:SetAlpha(Alpha(alpha))
  t:ClearAllPoints()
  t:SetPoint("TOPLEFT", g.frame, "TOPLEFT", 3 + (g.w - 6) * (x1 or 0), -3)
  t:SetPoint("BOTTOMRIGHT", g.frame, "BOTTOMLEFT", 3 + (g.w - 6) * (x2 or 1), 3)
end
-- (12 Dec 2026, user: "they are small still") every light runs ON the frame's edge, not 3 px inside it, and every
-- style has a cloud round the whole frame, so each one is as big as Breathe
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
    local s = (24 - k * 16 / tail) * size
    Dot(g, x, y, s, s, c, bright * (1 - k * .9 / tail), k == 0 and .75 or 0)
  end
end

G.STYLES = {
  { key = "chase", name = "Chase", tip = "Two lights chase each other round it while it breathes.",
    draw = function(g, t, c, size, bright)
      local pulse = Wave(t, .91)
      local flash = t < .7 and 1 - t / .7 or 0
      Halo(g, (1 + 2 * pulse + 6 * flash) * size, c, (.45 + .55 * pulse + flash) * bright, flash)
      Edge(g, 0, c, (.65 + .35 * pulse) * bright, .35 * pulse)
      local around = Around(g)
      Runner(g, t / 1.6 * around, c, size, bright, 5, 5)
      Runner(g, (t / 1.6 + .5) * around, c, size, bright, 5, 5)
    end },
  { key = "breathe", name = "Breathe", tip = "A soft cloud that slowly swells and fades. The calmest one.",
    draw = function(g, t, c, size, bright)
      local pulse = Wave(t, 2.6)
      Halo(g, (1 + 6 * pulse) * size, c, (.15 + .85 * pulse) * bright)
      Halo(g, (3 + 9 * pulse) * size, c, .5 * pulse * bright)
      Edge(g, 0, c, (.35 + .5 * pulse) * bright)
    end },
  { key = "comet", name = "Comet", tip = "One bright comet with a long tail.",
    draw = function(g, t, c, size, bright)
      Halo(g, 3 * size, c, .45 * bright)
      Edge(g, 0, c, .5 * bright)
      Runner(g, t / 1.5 * Around(g), c, size * 1.15, bright, 18, 5)
    end },
  { key = "marquee", name = "Marquee", tip = "A row of small bulbs marching round, like a theatre sign.",
    draw = function(g, t, c, size, bright)
      local around = Around(g)
      local count = min(26, max(8, floor(around / 14)))
      Halo(g, 3 * size, c, .4 * bright)
      Edge(g, 0, c, .5 * bright)
      for k = 0, count - 1 do
        local x, y = Border(g, (k / count) * around + t * 22)
        local lit = mod(k + floor(t * 5), 3) == 0
        local s = (lit and 16 or 10) * size
        Dot(g, x, y, s, s, c, (lit and 1 or .4) * bright, lit and .5 or 0)
      end
    end },
  { key = "flash", name = "Flash", tip = "It blinks hard, twice, then rests. Impossible to miss.",
    draw = function(g, t, c, size, bright)
      local at = mod(t, 1.3)
      local on = (at < .16 or (at > .28 and at < .44)) and 1 or max(0, .6 - abs(at - .44))
      Fill(g, c, .42 * on * bright)
      Edge(g, 0, c, (.35 + .65 * on) * bright, .5 * on)
      Halo(g, (2 + 7 * on) * size, c, (.25 + .75 * on) * bright)
    end },
  { key = "ripple", name = "Ripple", tip = "Rings spread out, one after the other.",
    draw = function(g, t, c, size, bright)
      Halo(g, 3 * size, c, .4 * bright)
      Edge(g, 0, c, .8 * bright)
      for k = 0, 2 do
        local at = mod(t / 1.8 + k / 3, 1)
        Edge(g, at * 20 * size, c, (1 - at) * bright, .3 * (1 - at))
      end
    end },
  { key = "twinkle", name = "Twinkle", tip = "Little stars light up and fade all along the edge.",
    draw = function(g, t, c, size, bright)
      Halo(g, 3 * size, c, .4 * bright)
      Edge(g, 0, c, .55 * bright)
      local around = Around(g)
      for k = 1, 12 do
        local life = t * .9 + k * .37
        local turn = floor(life)
        local at = life - turn
        local x, y = Border(g, mod(turn * 97 + k * 61.7, 101) / 101 * around)
        local s = (6 + 24 * sin(at * pi)) * size
        Dot(g, x, y, s, s, c, sin(at * pi) * bright, .6 * sin(at * pi))
      end
    end },
  { key = "shine", name = "Shine", tip = "A band of light sweeps across it.",
    draw = function(g, t, c, size, bright)
      local at = mod(t / 1.7, 1) * 1.5 - .25
      local mid = max(0, 1 - abs(at - .5) * 2)
      Halo(g, (3 + 4 * mid) * size, c, (.35 + .5 * mid) * bright)
      Edge(g, 0, c, (.55 + .4 * mid) * bright)
      for k = -4, 4 do
        local x = at + k * .035 * size
        local x1, x2 = max(0, x), min(1, x + .035 * size)
        if x2 > x1 then Fill(g, c, (1 - abs(k) / 5) * .6 * bright, x1, x2) end
      end
    end },
  { key = "corners", name = "Corners", tip = "Four corner lights close in and open again, like a target.",
    draw = function(g, t, c, size, bright)
      local pulse = Wave(t, 1.1)
      local out = (2 + 6 * pulse) * size
      local w, h = g.w, g.h
      local spots = { { -out, -out }, { w + out, -out }, { w + out, h + out }, { -out, h + out } }
      for k = 1, 4 do
        local x, y = spots[k][1], spots[k][2]
        local dx, dy = (k == 1 or k == 4) and 1 or -1, k < 3 and 1 or -1
        Dot(g, x, y, 26 * size, 26 * size, c, bright, .6)
        Dot(g, x + dx * 14 * size, y, 38 * size, 11 * size, c, .9 * bright)
        Dot(g, x, y + dy * 10 * size, 11 * size, 30 * size, c, .9 * bright)
      end
      Halo(g, (2 + 5 * (1 - pulse)) * size, c, (.3 + .4 * (1 - pulse)) * bright)
      Edge(g, 0, c, (.8 - .5 * pulse) * bright)
    end },
  { key = "clash", name = "Clash", tip = "Two lights race in opposite directions and burst where they meet.",
    draw = function(g, t, c, size, bright)
      local around = Around(g)
      local start = g.w / 2
      local lap = mod(t / 1.8, 1)
      Runner(g, start + lap * around, c, size, bright, 7, 5)
      Runner(g, start - lap * around, c, size, bright, 7, 5, true)
      local near = min(abs(lap - .5), min(lap, 1 - lap))
      local burst = max(0, 1 - near / .12)
      local x, y = Border(g, start + (abs(lap - .5) < .25 and around / 2 or 0))
      if burst > 0 then Dot(g, x, y, 60 * burst * size, 34 * burst * size, c, burst * bright, .5 * burst) end
      Halo(g, (3 + 5 * burst) * size, c, (.35 + .6 * burst) * bright)
      Edge(g, 0, c, (.35 + .6 * burst) * bright, .4 * burst)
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
  self.used = {}
  local w, h = self.frame:GetWidth(), self.frame:GetHeight()
  if w and w > 0 then self.w, self.h = w, h end
  -- (12 Dec 2026, user: "the glow should size accordingly to what it is over ... it is smart") every spark, cloud and
  -- ring grows with the thing it surrounds: a 16 px icon gets a small glow, a tall card a big one (26 px = 1)
  local fit = min(self.w or 26, self.h or 26) / 26
  fit = max(.45, min(2.4, fit))
  -- (14 Dec 2026, user on a sidebar row's glow: "this little square rectangle bullshit shouldnt be there the glow should
  -- look alot better ... when i imported to forever these glows worked ALOT better") the 1.12 client draws the edge
  -- line and the sparks hard and blocky on a thin row (under 26 px): there the glow is only its soft cloud, breathing
  -- in the style's rhythm - no edge line, no sparks, no fill. Bigger things keep the full style.
  self.soft = (self.h or 26) < 26
  if self.soft then
    local c = colour or G.Colour()
    local pulse = .5 + .5 * sin(t * cf.speed * 2 * pi / 1.6)
    local size = cf.size * max(.7, fit)
    Halo(self, (2 + 4 * pulse) * size, c, (.35 + .45 * pulse) * cf.bright)
    Halo(self, (5 + 7 * pulse) * size, c, .3 * pulse * cf.bright)
  else
    G.Style(style or cf.style).draw(self, t * cf.speed, colour or G.Colour(), cf.size * fit, cf.bright)
  end
  for _, k in ipairs(POOLS) do
    local pool = self[k]
    if pool then for n = (self.used[k] or 0) + 1, table.getn(pool) do pool[n]:Hide() end end
  end
  self.frame:Show()
end
function Glow:Hide() self.frame:Hide() end

-- parent: the frame it surrounds. Lit glows are drawn by one shared timer while their frame is seen.
G.lit = {}
function G.New(parent, w, h)
  local g = setmetatable({ used = {}, start = GetTime() }, Glow)
  g.frame = CreateFrame("Frame", nil, parent)
  g.frame:SetAllPoints(parent)
  -- (over the frame's own controls too: "over everything")
  g.frame:SetFrameLevel(parent:GetFrameLevel() + 12)
  g.frame:EnableMouse(false)
  g:Place(w or parent:GetWidth() or 80, h or parent:GetHeight() or 24)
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
local timer = CreateFrame("Frame")
timer:SetScript("OnUpdate", function()
  local now = GetTime()
  for g in pairs(G.lit) do
    local p = g.frame:GetParent()
    if p and p:IsVisible() then g:Draw(now - g.start, g.style, g.colour) else g.frame:Hide() end
  end
end)
