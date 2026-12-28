if UpsiUI_Skip then return end -- pfUI Octo :: combat text (engine) - moved here from the OctoBG addon
-- (modules/SCT.lua there) on 19 Oct 2026; it runs on sct-core.lua's stand-in
-- for OctoBG's core. pfUI changes: frame names, the five areas are pfUI
-- movers (BuildPanels / PlaceArea / Moved), nothing else.
--
-- Scrolling combat text the way SCT, SCT - Damage, Mik's Scrolling Battle
-- Text, NameplateSCT and ClassicNumbers did it over the years, on one engine:
--   * five screen areas (Incoming, Outgoing, Healing and power, Notifications,
--     Extra), each with its own place, movement, direction, side, size, crit
--     style, speed, height, width, alignment, icon side, font and opacity;
--     placed with Arrange panels or by X / Y
--   * "On the nameplate": the text rises from the other unit's nameplate -
--     damage you deal from your target's (or any enemy's) plate, damage you
--     take from the attacker's. Target / off-target size and opacity, a limit
--     per plate, and a screen area to fall back to when no plate is showing
--   * movements: SCT's Vertical, Rainbow, Horizontal, Angled down / up,
--     Sprinkler, HUD curved / angled; MSBT's Parabola and Static; NameplateSCT's
--     Fountain, Rainfall and Fireworks; ClassicNumbers' Sway, Wave, Zigzag,
--     Spiral, Bounce, Shockwave, Comet and Random
--   * crits: Sticky (SCT: stays in the middle, bigger), Pow (MSBT: slams in),
--     Shake (BlizzSCT's epic crit), Flash (SCT: shrinks from double size into
--     the normal movement) or Normal (just bigger)
-- What to show and where comes from SCTEvents.lua; options are SCTOptions.lua.
--
-- Eviction: at most MAX_LIVE texts on screen (the oldest goes), at most
-- plates.max per nameplate, six stacked messages per static area; texts end
-- after their area's time. The nameplate cache is rebuilt every 0.25 s.

local B = pfUI.sctB
local U = B.U
local CT = { pool = {}, live = {}, nlive = 0, panels = {}, plateOf = {}, plateScanAt = 0, sticky = {}, spr = 18, alt = 1 }
B.SCT = CT

local PI = U.PI
local sin, cos, abs, sqrt, floor, random = math.sin, math.cos, math.abs, math.sqrt, math.floor, math.random
local MAX_LIVE = 90
local EDGE = 10   -- px a clamped nameplate text keeps from the screen edge
local STRAIGHT = { vertical = true, parabola = true, sway = true, wave = true, zigzag = true }

-- ---------------------------------------------------------------- settings

CT.AREA_ORDER = { "inc", "out", "heal", "note", "extra" }
CT.AREA_LABEL = { inc = "Incoming", out = "Outgoing", heal = "Healing and power", note = "Messages",
                  extra = "Extra", plate = "Nameplate" }
-- (22 Dec 2026, user: "make thier own scroll areas after the usyal 3 inc out and messages") AREA_ORDER = the areas you
-- have now, in the order they are shown: Incoming, Outgoing, Messages, Healing (can be removed), Extra (while it is
-- used), then your own (db.own). AREA_ALL = every one with settings. Both are refilled in place by CT:Order().
CT.BASE_AREAS = { "inc", "out", "note", "heal", "extra" }
CT.AREA_ALL = { "inc", "out", "note", "heal", "extra" }
CT.MAX_OWN = 6
local BASE_LABEL = {}
for k, v in pairs(CT.AREA_LABEL) do BASE_LABEL[k] = v end

local function Area(x, y, anim, more)
  local a = { enabled = true, x = x, y = y, anim = anim, dir = "up", side = "alt", align = "CENTER", size = 20,
              crit = "sticky", critScale = 1.5, alpha = 1, time = 2.4, height = 180, width = 140, icon = "LEFT",
              font = "", outline = "", feel = "steady" }
  for k, v in pairs(more or {}) do a[k] = v end
  return a
end

B.DEFAULTS.sct = {
  enabled = true,
  font = "Fonts\\FRIZQT__.TTF", outline = "OUTLINE", shadow = true,
  -- "octo": as set up here; "blizzard": the game's own damage-number look (its
  -- font, plain numbers, white melee / yellow spells, straight up, crits pop)
  -- on OctoBG's rules (areas, nameplates, filters, sounds)
  style = "octo",
  -- how crits stand out, everywhere: own font / outline / colour, a flash behind
  -- them, a mark ("2468!"), longer on screen
  critLook = { font = "", outline = "THICKOUTLINE", tint = false, r = 1, g = 0.82, b = 0.1,
               glow = true, glowSize = 1, mark = "none", hold = 1.25, numberOnly = false },
  bigScale = 1.4, bigGlow = true,   -- messages ticked "big" on the Messages page
  speed = 1,                       -- all texts: 0.5 = twice as long on screen, 2 = half
  scale = 1,                       -- (pfUI Octo) every text's size times this
  fade = 0.25,                     -- (pfUI Octo) the last part of a text's time it fades out over
  maxLive = 90,                    -- (pfUI Octo) most texts on screen at once
  icons = true, iconScale = 1,
  spellNames = true, schoolNames = false, schoolColors = true, names = false, truncate = "off", truncateLen = 18,
  showResist = true, showGlance = true, overheal = false, healerNames = true, critMark = false, selfHeals = true,
  abbreviate = false, commas = false,
  targetOnly = false, smallScale = 0.75, smallBelow = 0, smallHide = false,
  minDamage = 0, minHeal = 0, minPower = 0,
  lowHp = 40, lowMana = 40,
  hitDelay = 0,   -- seconds your own hits wait, so the number lands with the swing (24 Dec 2026)
  merge = true, mergeTime = 0.4, throttlePower = 0, regen = false, fullPower = false,
  cdReadyMin = 8, cdExclude = "", hideAuras = "",
  hideSpells = "", hideProcs = false, keepProcs = "",   -- (9 Nov 2026) spells left out of the texts
  procs = "Clearcasting, Shadow Trance, Enrage, Flurry, Nightfall, Elemental Focus, Stormstrike, Vengeance, Blood Craze",
  critSound = 0, hugeCrit = 0, killSound = "none", critSoundKey = "TellMessage", hugeCritKey = "RaidWarning",
  plates = { yOffset = 20, xVariance = 0, width = 130, height = 80, size = 18, critScale = 1.6, time = 1.5,
             hit = "fountain", crit = "pow", critMove = "vertical", miss = "vertical", heal = "vertical",
             targetScale = 1.15, offScale = 0.8, offAlpha = 0.6, offTarget = true, max = 8,
             fallback = "out", autoShow = false, feel = "steady",
             icon = "LEFT",   -- spell icon side on plates (LEFT | RIGHT | NONE); the areas' own setting never reached plates
             stack = true,     -- straight movements keep a line apart (AnySCT's line tower)
             merge = true,     -- identical hits on one plate add up in the text already there
             clamp = true,     -- texts of plates at the screen edge stay on screen
             offScreen = true }, -- (opt-in, sct.lua) a plate off the screen: its text goes to the scrolling area
  -- teammates' damage on the nameplate of whoever they hit (AnySCT's targetSCTs)
  team = { on = true, who = "party", names = "", pets = true, misses = false, dots = false, onlyTarget = false,
           scale = 0.75, alpha = 0.85, x = 46, classColor = true, r = 1, g = 0.6, b = 0.2, sourceName = false },
  -- (22 Dec 2026) a killing blow: "number" = a skull on the hit that killed, "line" = a line in its area
  killStyle = "number",
  -- (28 Dec 2026, Eldriq) looted items: in their quality's colour, with their icon, from this quality on (opt-in, sct.lua)
  lootColor = false, lootIcon = false, lootMin = 0,
  own = {}, areaNames = {}, gone = {},   -- your own areas' keys, areas you named, base areas you removed
  areas = {
    inc = Area(-200, 60, "vertical"),
    out = Area(200, 60, "vertical"),
    heal = Area(0, -150, "vertical", { dir = "down", size = 18 }),
    note = Area(0, 210, "static", { size = 22, time = 3, height = 100, width = 300, crit = "normal", critScale = 1.25 }),
    extra = Area(0, 120, "rainbow", { enabled = false }),
  },
  events = {},                     -- per event: on, r, g, b, area, crit, sound, fmt (SCTEvents.lua)
  imported = nil,
}

-- ---------------------------------------------------------------- movements

-- Each returns the offset (x, y) from the area's origin at progress t (0..1).
-- o.H / o.W: travel height / width, o.s: side (-1 left, 1 right), o.d: 1 up,
-- -1 down, o.r1..o.r3: random numbers 0..1 drawn when the text appears.
local MOVE = {}
CT.MOVE = MOVE

MOVE.vertical = function(o, t) return 0, o.d * t * o.H end
MOVE.static = function(o, t) return 0, o.d * (o.slot or 0) * (o.size + 4) end
MOVE.rainbow = function(o, t)
  return o.s * (20 + t * o.W * 0.6), o.d * (sin(PI * t) * o.H * (0.35 + 0.25 * o.r1) - t * o.H * 0.25)
end
MOVE.horizontal = function(o, t) return o.s * (30 + t * o.W), o.flat and 0 or (o.r1 - 0.5) * o.H * 0.6 end
-- SCT's angled types: out fast, shake, hold, drift away
local function Angled(o, t, up)
  local ax, ay = o.s * o.W * (0.35 + 0.15 * o.r1), (up and 1 or -1) * o.H * (0.25 + 0.1 * o.r2)
  if t < 0.15 then
    local p = t / 0.15
    return ax * p, ay * p
  elseif t < 0.45 then
    return ax + (random() - 0.5) * 3, ay + (random() - 0.5) * 3
  elseif t < 0.65 then
    return ax, ay
  end
  local q = (t - 0.65) / 0.35
  if up then return ax, ay + q * o.H * 0.3 end
  return ax + o.s * q * o.W * 0.25, ay + q * o.H * 0.2
end
MOVE.angledDown = function(o, t) return Angled(o, t, false) end
MOVE.angledUp = function(o, t) return Angled(o, t, true) end
-- SCT's sprinkler: each new text leaves at the next angle of a fan
MOVE.sprinkler = function(o, t)
  local k = o.spr / 18
  local ax, ay = k * o.W * 0.5, o.d * sqrt(1 - k * k) * o.H * 0.5
  local e = (t < 0.3) and (1 - (1 - t / 0.3) * (1 - t / 0.3)) or 1
  if t > 0.75 then e = e + (t - 0.75) * 0.4 end
  return ax * e, ay * e
end
-- SCT's HUD types: up the side of a circle / a slanted line beside the centre
MOVE.hudCurved = function(o, t)
  local half = o.H / 2
  local y = o.d * (t - 0.5) * o.H
  local cx = sqrt(math.max(0, half * half - y * y))
  return -o.s * (cx + o.W * 0.25), y
end
MOVE.hudAngled = function(o, t)
  local y = o.d * (t - 0.5) * o.H
  return -o.s * (o.W * 0.25 + (o.H * 0.5 - y * o.d) * 0.3), y
end
-- MSBT's parabola: bulges out half way up
MOVE.parabola = function(o, t)
  local c = 2 * t - 1
  return o.s * o.W * 0.5 * (1 - c * c), o.d * t * o.H
end
-- NameplateSCT's fountain: an arc out to the side, up then down
MOVE.fountain = function(o, t)
  local peak, low = o.H * (0.2 + 0.5 * o.r2), -o.H * (0.15 + 0.4 * o.r3)
  return o.s * o.W * (0.35 + 0.65 * o.r1) * t, o.d * (4 * peak * t * (1 - t) + low * t * t)
end
MOVE.rainfall = function(o, t)
  return (o.r1 - 0.5) * o.W, -o.H * (0.05 + 0.1 * o.r2) - t * t * o.H * (0.5 + 0.5 * o.r3)
end
MOVE.fireworks = function(o, t)
  local a = o.r1 * 2 * PI
  local dist = o.W * 0.3 + o.H * 0.7 * (1 - (1 - t) * (1 - t))
  return cos(a) * dist, sin(a) * dist
end
-- ClassicNumbers' styles
MOVE.sway = function(o, t) return sin(t * 2 * PI) * o.W * 0.15 * o.s, o.d * t * o.H end
MOVE.wave = function(o, t) return sin(t * 4 * PI) * o.W * 0.2 * o.s, o.d * t * o.H end
MOVE.zigzag = function(o, t)
  local z = abs(math.mod(t * 4, 2) - 1) * 2 - 1
  return z * o.W * 0.18 * o.s, o.d * t * o.H
end
MOVE.spiral = function(o, t)
  local r = o.W * 0.25 * (1 - t * 0.5)
  local a = t * 4 * PI + o.r1 * 2 * PI
  return cos(a) * r, o.d * t * o.H + sin(a) * r * 0.35
end
MOVE.bounce = function(o, t)
  return o.s * t * o.W * 0.25, o.d * (t * o.H * 0.6 + abs(sin(t * 3 * PI)) * o.H * 0.25 * (1 - t))
end
MOVE.shockwave = function(o, t)
  local a = (o.s > 0 and 0 or PI) + (o.flat and 0 or (o.r1 - 0.5) * PI / 1.5)
  local dist = o.W * 0.6 * (1 - (1 - t) * (1 - t) * (1 - t))
  return cos(a) * dist, sin(a) * dist * 0.6
end
MOVE.comet = function(o, t)
  local e = 1 - (1 - t) * (1 - t)
  return o.s * e * o.W * 0.8, o.d * (t * o.H * 0.25 + e * o.H * 0.2)
end
-- (16 Nov 2026, user: "more styles more animations ... the best ever") new movements, our own
-- float: rises fast and settles softly at the top, like a balloon
MOVE.float = function(o, t)
  local e = 1 - (1 - t) * (1 - t) * (1 - t)
  return 0, o.d * e * o.H
end
-- rocket: sits a moment, then takes off faster and faster
MOVE.rocket = function(o, t) return 0, o.d * t * t * t * o.H end
-- drop: falls from above its spot and bounces twice on landing
MOVE.drop = function(o, t)
  local y
  if t < 0.45 then
    local p = t / 0.45
    y = (1 - p * p) * o.H * 0.5
  elseif t < 0.75 then
    y = sin((t - 0.45) / 0.3 * PI) * o.H * 0.12
  else
    y = sin((t - 0.75) / 0.25 * PI) * o.H * 0.04
  end
  return (o.r1 - 0.5) * o.W * 0.3, o.d * y
end
-- boomerang: flies out to the side and curls back over the middle
MOVE.boomerang = function(o, t)
  return o.s * sin(PI * t) * o.W * 0.6, o.d * t * o.H * 0.8
end
-- orbit: circles once round its spot while it climbs
MOVE.orbit = function(o, t)
  local a = o.s * t * 2 * PI + o.r1 * 2 * PI
  local r = o.W * 0.22
  return cos(a) * r, o.d * (t * o.H * 0.5) + sin(a) * r * 0.5
end
-- pendulum: swings side to side, each swing smaller, while it rises
MOVE.pendulum = function(o, t)
  return o.s * sin(t * 3 * PI) * o.W * 0.3 * (1 - t), o.d * t * o.H * 0.85
end
-- scatter: a short burst in a random direction, then drifts up
MOVE.scatter = function(o, t)
  local a = o.r1 * 2 * PI
  local burst = o.W * 0.25 * (1 - (1 - math.min(1, t * 3)) * (1 - math.min(1, t * 3)))
  return cos(a) * burst, sin(a) * burst * 0.6 + o.d * t * o.H * 0.6
end
-- helix: two strands winding round each other as they rise (texts take turns)
MOVE.helix = function(o, t)
  return o.s * sin(t * 4 * PI) * o.W * 0.2, o.d * t * o.H + cos(t * 4 * PI) * 6
end

CT.MOVES = {
  { key = "vertical", label = "Vertical (SCT)", tip = "Straight up (or down) the area, one line after another." },
  { key = "rainbow", label = "Rainbow arc (SCT)", tip = "Arcs out to the side and drops, like a rainbow." },
  { key = "horizontal", label = "Horizontal (SCT)", tip = "Slides out sideways at a random height." },
  { key = "angledDown", label = "Angled down (SCT)", tip = "Shoots out and down, shakes, holds, then drifts away." },
  { key = "angledUp", label = "Angled up (SCT)", tip = "Shoots out and up, shakes, holds, then drifts up." },
  { key = "sprinkler", label = "Sprinkler (SCT)", tip = "Each new text leaves at the next angle of a fan." },
  { key = "hudCurved", label = "HUD curved (SCT)", tip = "Runs up the side of a circle round the middle of the screen." },
  { key = "hudAngled", label = "HUD angled (SCT)", tip = "Runs up a slanted line beside the middle of the screen." },
  { key = "parabola", label = "Parabola (MSBT)", tip = "Rises and bulges out half way up, MSBT style." },
  { key = "static", label = "Static (MSBT / messages)", tip = "Stays put; new lines push the older ones along. Good for messages." },
  { key = "fountain", label = "Fountain (NameplateSCT)", tip = "Flies up out to the side and falls, like a fountain." },
  { key = "rainfall", label = "Rainfall (NameplateSCT)", tip = "Falls down from a random spot." },
  { key = "fireworks", label = "Fireworks (NameplateSCT)", tip = "Bursts out in a random direction." },
  { key = "sway", label = "Sway", tip = "Rises with a slow sway from side to side." },
  { key = "wave", label = "Wave", tip = "Rises in a quicker wave." },
  { key = "zigzag", label = "Zigzag", tip = "Rises zigzagging left and right." },
  { key = "spiral", label = "Spiral", tip = "Rises turning in a spiral." },
  { key = "bounce", label = "Bounce", tip = "Bounces up and out to the side." },
  { key = "shockwave", label = "Shockwave", tip = "Blasts out to the side fast, then slows." },
  { key = "comet", label = "Comet", tip = "Streaks out to the side in a curve." },
  { key = "float", label = "Float", tip = "Rises quickly and settles softly at the top, like a balloon." },
  { key = "rocket", label = "Rocket", tip = "Waits a moment, then takes off faster and faster." },
  { key = "drop", label = "Drop and bounce", tip = "Falls onto its spot and bounces twice." },
  { key = "boomerang", label = "Boomerang", tip = "Flies out to the side and curls back over the middle." },
  { key = "orbit", label = "Orbit", tip = "Circles once round its spot while it climbs." },
  { key = "pendulum", label = "Pendulum", tip = "Swings side to side, each swing smaller, as it rises." },
  { key = "scatter", label = "Scatter", tip = "A short burst in a random direction, then drifts up." },
  { key = "helix", label = "Helix", tip = "Two strands winding round each other as they rise." },
  { key = "random", label = "Random mix", tip = "A different movement each time, picked at random." },
}
local RANDOM_POOL = { "vertical", "rainbow", "horizontal", "sprinkler", "parabola", "fountain", "rainfall", "sway",
                      "wave", "zigzag", "spiral", "bounce", "comet", "float", "boomerang", "orbit", "pendulum", "scatter" }
CT.RANDOM_POOL = RANDOM_POOL
-- How a movement feels: the same path, taken at an even pace or eased. Applied to the time, so every
-- movement (and the preview) gets it.
CT.FEELS = { { key = "steady", label = "Steady", tip = "The same speed all the way (the classic SCT feel)." },
             { key = "smooth", label = "Smooth", tip = "Starts gently, speeds up, slows down at the end." },
             { key = "snappy", label = "Snappy", tip = "Shoots out fast, then glides to a stop: easy to read." },
             { key = "lazy", label = "Lazy", tip = "Starts slowly and speeds up as it fades." } }
function CT.Ease(feel, t)
  if feel == "smooth" then return t * t * (3 - 2 * t) end
  if feel == "snappy" then local u = 1 - t return 1 - u * u * u end
  if feel == "lazy" then return t * t end
  return t
end
-- (pfUI Octo, 26 Oct 2026, user: "give crits options for movement same as hits ... it's hard to understand what
-- does what"): a crit's entrance (crit) and how it moves (critPath) are now two settings. Each entry has a tip
-- shown when the mouse is over it in the menu.
CT.CRITS = { { key = "sticky", label = "Pop (SCT Sticky)", tip = "Pops a little bigger for a moment as it appears." },
             { key = "pow", label = "Slam in (MSBT Pow)", tip = "Starts twice as big and slams down to size." },
             { key = "shake", label = "Slam and shake", tip = "Slams in like Pow, then shakes for half a second." },
             { key = "flash", label = "Shrink in from big (SCT Flash)", tip = "Starts twice as big and shrinks to size over a third of a second." },
             { key = "blizzard", label = "Swell and settle (Blizzard)", tip = "The game's own crit: swells fast, then settles a little bigger than a hit." },
             { key = "zoom", label = "Grow from small (Zoom)", tip = "Starts small and grows to size, with a little overshoot." },
             { key = "elastic", label = "Elastic", tip = "Springs in: overshoots, pulls back, and wobbles to size." },
             { key = "punch", label = "Punch", tip = "Pulls in small, then punches out big and settles." },
             { key = "heartbeat", label = "Heartbeat", tip = "Two quick beats as it appears: ba-dum." },
             { key = "jiggle", label = "Jiggle", tip = "Wiggles left and right for a moment as it appears." },
             { key = "throb", label = "Throb", tip = "Keeps pulsing gently the whole time it is on screen." },
             { key = "stamp", label = "Stamp", tip = "Drops in from big and thumps down with a little shake." },
             { key = "normal", label = "None, just bigger", tip = "No entrance: the crit is simply bigger than a hit." } }
-- A crit entrance at e seconds: its size (1 = normal) and a sideways shake (px). One place for the
-- engine and the options preview.
function CT.Entrance(cs, e)
  local sc, dx = 1, 0
  if cs == "pow" or cs == "shake" then
    if e < 0.12 then sc = 2 - e / 0.12 end
    if cs == "shake" and e < 0.5 then dx = sin(e * 60) * 6 * (1 - e / 0.5) end
  elseif cs == "flash" then
    if e < 0.3 then sc = 2 - e / 0.3 end
  elseif cs == "sticky" then
    if e < 0.1 then sc = 1.3 - e * 3 end
  elseif cs == "blizzard" then
    if e < 0.08 then sc = 1 + e / 0.08 * 0.7 elseif e < 0.22 then sc = 1.7 - (e - 0.08) / 0.14 * 0.5 else sc = 1.2 end
  elseif cs == "zoom" then
    if e < 0.15 then sc = 0.3 + e / 0.15 * 0.9 elseif e < 0.25 then sc = 1.2 - (e - 0.15) / 0.1 * 0.2 end
  elseif cs == "elastic" then
    if e < 0.6 then sc = 1 + sin(e * 22) * 0.45 * (1 - e / 0.6) * (1 - e / 0.6) end
    if e < 0.06 then sc = 0.4 + e / 0.06 * 0.6 end
  elseif cs == "punch" then
    if e < 0.08 then sc = 1 - e / 0.08 * 0.4 elseif e < 0.18 then sc = 0.6 + (e - 0.08) / 0.1 * 1.1
    elseif e < 0.35 then sc = 1.7 - (e - 0.18) / 0.17 * 0.7 end
  elseif cs == "heartbeat" then
    if e < 0.12 then sc = 1 + sin(e / 0.12 * PI) * 0.45
    elseif e < 0.18 then sc = 1
    elseif e < 0.3 then sc = 1 + sin((e - 0.18) / 0.12 * PI) * 0.3 end
  elseif cs == "jiggle" then
    if e < 0.45 then dx = sin(e * 45) * 5 * (1 - e / 0.45) sc = 1.1 end
  elseif cs == "throb" then
    sc = 1.08 + sin(e * 9) * 0.1
  elseif cs == "stamp" then
    if e < 0.1 then sc = 2.4 - e / 0.1 * 1.4
    elseif e < 0.3 then dx = sin(e * 80) * 3 * (1 - (e - 0.1) / 0.2) end
  end
  return sc, dx
end
-- How a crit moves: as the hits of that place, stays put, or any movement.
CT.CRIT_PATHS = { { key = "same", label = "Same as the hits here", tip = "Crits take the hits' movement of this area or nameplate." },
                  { key = "still", label = "Stay in place (SCT Sticky)", tip = "Crits stay where they appear, stacked above and below the middle, then fade." } }
for _, m in ipairs(CT.MOVES) do table.insert(CT.CRIT_PATHS, m) end
-- Settings from before 26 Oct 2026 keep their look: Sticky, Pow and Shake
-- crits stayed in place; a nameplate's crits moved by plates.critMove.
local PINNED = { sticky = true, pow = true, shake = true }
function CT.CritPath(t, plate)
  if not t then return "same" end
  if t.critPath then return t.critPath end
  if PINNED[t.crit] then return "still" end
  if plate then return t.critMove or "same" end
  return "same"
end
-- (22 Dec 2026, user: "could we also get the glow and crit and colour behaviour in this menu") a place's own glow and
-- crit colour (t = an area's settings, or the plates'); not set = as Looks and letters says for all of them.
CT.GLOWS = { { key = "", label = "Same as all", tip = "As set on Looks and letters: behind crits, behind big messages, or none." },
             { key = "none", label = "No glow", tip = "Nothing glows here, crits and big messages too." },
             { key = "crit", label = "Crits only", tip = "A flash in the number's colour behind every crit here." },
             { key = "all", label = "Every message", tip = "A flash behind everything that shows here." } }
CT.CRIT_COLOURS = { { key = "", label = "Same as all", tip = "As set on Looks and letters." },
                    { key = "msg", label = "The message's colour", tip = "Crits keep the colour of their message here." },
                    { key = "own", label = "A colour of their own", tip = "Every crit here gets the crit colour picked for this place." } }
-- does it glow, and how big
function CT.GlowOf(t, crit, big)
  local db = B.db.sct
  local g, size = t and t.glow or "", t and t.glowSize or db.critLook.glowSize or 1
  if g == "none" then return false, size end
  if g == "all" then return true, size end
  if g == "crit" then return crit and true or false, size end
  return (crit and db.critLook.glow or big and db.bigGlow) and true or false, size
end
-- a crit's colour here
function CT.CritColour(t, r, g, b)
  local L = B.db.sct.critLook
  local how = t and t.critTint or ""
  if how == "msg" then return r, g, b end
  if how == "own" then return CT.OwnCrit(t) end
  if L.tint then return L.r, L.g, L.b end
  return r, g, b
end
function CT.OwnCrit(t)
  local L = B.db.sct.critLook
  return t.critR or L.r, t.critG or L.g, t.critB or L.b
end
CT.MARKS = { { key = "none", label = "No mark" }, { key = "bang", label = "2468!" }, { key = "word", label = "CRIT! 2468" },
             { key = "stars", label = "*2468*" }, { key = "arrows", label = ">> 2468 <<" } }
CT.STYLES = { { key = "octo", label = "UpsiUI (as set up on these pages)" },
              { key = "blizzard", label = "Blizzard numbers (the game's look, these rules)" } }
-- The game's damage-number font (pfUI may set its own; that is what you see now).
local function GameDamageFont() return DAMAGE_TEXT_FONT or "Fonts\\FRIZQT__.TTF" end
CT.GameDamageFont = GameDamageFont

-- A crit's mark around its text.
function CT.Mark(mark, text)
  if mark == "bang" then return text .. "!" end
  if mark == "word" then return "CRIT! " .. text end
  if mark == "stars" then return "*" .. text .. "*" end
  if mark == "arrows" then return ">> " .. text .. " <<" end
  return text
end
CT.SIDES = { { key = "alt", label = "Alternate left and right", tip = "Each new text goes to the other side." },
             { key = "left", label = "Left", tip = "Every text goes left." },
             { key = "right", label = "Right", tip = "Every text goes right." },
             { key = "random", label = "Random side", tip = "Left or right, picked at random each time." },
             { key = "dmgLeft", label = "Damage left, heals right", tip = "Damage goes left, heals go right." },
             { key = "dmgRight", label = "Damage right, heals left", tip = "Damage goes right, heals go left." } }
CT.ALIGNS = { { key = "LEFT", label = "Left" }, { key = "CENTER", label = "Centre" }, { key = "RIGHT", label = "Right" } }
CT.ICONS = { { key = "LEFT", label = "Left of the text" }, { key = "RIGHT", label = "Right of the text" },
             { key = "NONE", label = "No icon here" } }
CT.DIRS = { { key = "up", label = "Up", tip = "Texts travel upwards." }, { key = "down", label = "Down", tip = "Texts travel downwards." },
            { key = "alt", label = "Up and down, taking turns", tip = "Each new text goes the other way, starting from the middle." } }

-- (26 Oct 2026, user: "horizontal should show left and right ... vertical up and down ... diagonal etc")
-- Which ways each movement can be turned. dir = up / down matters, side = left / right matters (true always,
-- "lean" only when it leans to the side set), flow = "lean" for movements that rise or fall (they can go
-- diagonally) or "drift" for movements that go sideways (they can rise or fall as they go).
CT.AIM = {
  vertical = { dir = true, flow = "lean", side = "lean" }, rainbow = { dir = true, side = true },
  horizontal = { side = true, flow = "drift" }, angledDown = { side = true }, angledUp = { side = true },
  sprinkler = { dir = true }, hudCurved = { dir = true, side = true }, hudAngled = { dir = true, side = true },
  parabola = { dir = true, side = true }, static = { dir = true },
  fountain = { dir = true, side = true }, rainfall = { flow = "lean", side = "lean" }, fireworks = {},
  sway = { dir = true, flow = "lean", side = "lean" }, wave = { dir = true, flow = "lean", side = "lean" },
  zigzag = { dir = true, flow = "lean", side = "lean" }, spiral = { dir = true, flow = "lean", side = "lean" },
  bounce = { dir = true, side = true }, shockwave = { side = true, flow = "drift" }, comet = { dir = true, side = true },
  float = { dir = true, flow = "lean", side = "lean" }, rocket = { dir = true, flow = "lean", side = "lean" },
  drop = { dir = true }, boomerang = { dir = true, side = true }, orbit = { dir = true, side = true },
  pendulum = { dir = true, side = true }, scatter = { dir = true }, helix = { dir = true, side = true },
  random = { dir = true, side = true }, still = {}, same = {},
}
CT.LEANS = { { key = "none", label = "Straight", tip = "Straight up or down." },
             { key = "left", label = "Diagonal left", tip = "Slants to the left as it travels." },
             { key = "right", label = "Diagonal right", tip = "Slants to the right as it travels." },
             { key = "side", label = "Diagonal to the side", tip = "Slants to the side picked under Side (alternate, random, damage left...)." } }
CT.DRIFTS = { { key = "random", label = "At a random height", tip = "Each text starts a little higher or lower at random." },
              { key = "level", label = "Level", tip = "Straight across, all at the same height." },
              { key = "rise", label = "Rising (diagonal up)", tip = "Climbs as it goes sideways." },
              { key = "fall", label = "Falling (diagonal down)", tip = "Drops as it goes sideways." } }
CT.ANGLES = { { key = 0.27, label = "Slight (15 degrees)" }, { key = 0.58, label = "Medium (30 degrees)" },
              { key = 1, label = "Steep (45 degrees)" }, { key = 1.73, label = "Very steep (60 degrees)" } }
local function InList(list, k)
  for _, e in ipairs(list) do if e.key == k then return true end end
  return false
end

-- The choices a movement offers, in order: { key = setting, label, options, value, tip }.
-- t = the settings table, crit = read / write its crit keys (critDir...).
function CT.AimControls(move, t, crit)
  local aim = CT.AIM[move] or {}
  local pre = crit and "crit" or ""
  local function K(k) return crit and (pre .. string.upper(string.sub(k, 1, 1)) .. string.sub(k, 2)) or k end
  local function V(k) return crit and (t[K(k)] or t[k]) or t[k] end
  local out = {}
  if aim.dir then
    table.insert(out, { key = K("dir"), label = "Direction", options = CT.DIRS, value = V("dir") or "up",
      tip = "Up, down, or taking turns." })
  end
  local lean = V("lean")
  if aim.flow == "lean" then
    if not InList(CT.LEANS, lean) then lean = "none" end
    table.insert(out, { key = K("lean"), label = "Straight or diagonal", options = CT.LEANS, value = lean,
      tip = "Straight, or slanting left / right as it travels." })
  elseif aim.flow == "drift" then
    if not InList(CT.DRIFTS, lean) then lean = "random" end
    table.insert(out, { key = K("lean"), label = "Height as it goes", options = CT.DRIFTS, value = lean,
      tip = "A random height, level, or rising / falling diagonally." })
  end
  if aim.side == true or (aim.side == "lean" and lean == "side") then
    table.insert(out, { key = K("side"), label = "Side", options = CT.SIDES, value = V("side") or "alt",
      tip = "Left, right, alternate, random, or by damage and heals." })
  end
  if (aim.flow == "lean" and lean ~= "none") or (aim.flow == "drift" and (lean == "rise" or lean == "fall")) then
    local amt = V("leanAmt") or 0.58
    table.insert(out, { key = K("leanAmt"), label = "Angle", options = CT.ANGLES, value = amt,
      tip = "How steep the diagonal is." })
  end
  return out
end
CT.OUTLINES = { { key = "", label = "None" }, { key = "OUTLINE", label = "Outline" }, { key = "THICKOUTLINE", label = "Thick outline" } }

-- ---------------------------------------------------------------- area panels

local container = CreateFrame("Frame", "pfCombatTextContainer", UIParent)
container:SetAllPoints(UIParent)
container:SetFrameStrata("HIGH")
container:EnableMouse(false)
-- A plate is measured through this probe, pinned to it and read back in the container's own units: the game works
-- out the scales (plates hang on WorldFrame at their own scale, pfUI's at UIParent's), so nothing can be mixed up.
-- (16 Dec 2026, FilotiKilla on 1.4.71: "Plate off screen" hid ALL plate texts - the scale sums read plates as off)
-- (one per plate and point, made by CT:Measure)

function CT:AreaDB(key)
  return B.db.sct.areas[key]
end

-- Area panels are placed by their centre against the screen centre (x, y);
-- dragging one in Arrange panels writes x / y back.
-- pfUI: the drop position comes from pfUI's saved mover position (anchor +
-- offsets), not from GetCenter: the client may report a moved frame's edges
-- only on the next screen update.
local function Moved(f)
  local a = CT:AreaDB(f.area)
  local pos = pfUI_config.position and pfUI_config.position[f:GetName()]
  if pos and pos.xpos then
    local W, H = GetScreenWidth(), GetScreenHeight()
    local w, h = f:GetWidth(), f:GetHeight()
    local p = pos.anchor or "TOPLEFT"
    local px = strfind(p, "LEFT") and 0 or strfind(p, "RIGHT") and W or W / 2
    local py = strfind(p, "BOTTOM") and 0 or strfind(p, "TOP") and H or H / 2
    local dx = strfind(p, "LEFT") and -w / 2 or strfind(p, "RIGHT") and w / 2 or 0
    local dy = strfind(p, "BOTTOM") and -h / 2 or strfind(p, "TOP") and h / 2 or 0
    a.x = floor(px + pos.xpos - dx - W / 2 + 0.5)
    a.y = floor(py + pos.ypos - dy - H / 2 + 0.5)
  else
    local cx, cy = f:GetCenter()
    local ux, uy = UIParent:GetCenter()
    local s = f:GetEffectiveScale() / UIParent:GetEffectiveScale()
    if cx and ux then
      a.x, a.y = floor(cx * s - ux + 0.5), floor(cy * s - uy + 0.5)
    end
  end
  CT:PlaceArea(f.area)
  if B.Options then B.Options:Refresh() end
end

function CT:PlaceArea(key)
  local f = self.panels[key]
  if not f then return end
  local a = self:AreaDB(key)
  f:SetWidth(math.max(40, a.width))
  f:SetHeight(math.max(20, a.anim == "static" and (a.size + 8) or a.height))
  f.defPoint, f.defX, f.defY = "CENTER", a.x, a.y
  f:ClearAllPoints()
  f:SetPoint("CENTER", UIParent, "CENTER", a.x, a.y)
  -- pfUI mover: x / y are the truth, so drop the mover's saved place and
  -- take this one as its default
  if pfUI_config.position then pfUI_config.position[f:GetName()] = nil end
  if pfUI.api and pfUI.api.UpdateMovable then pfUI.api.UpdateMovable(f, true) end
end

local MOVER_NAME = { inc = "Incoming", out = "Outgoing", heal = "Healing", note = "Notes", extra = "Extra" }

local function Refill(t, list)
  for i = table.getn(t), 1, -1 do table.remove(t, i) end
  for i = 1, table.getn(list) do table.insert(t, list[i]) end
end
-- (23 Dec 2026, J...: "turns itself on every time you enter the game") 1.7.3 kept the names of your areas in db.names,
-- the switch for mob names: a list counts as on, and every login made it a list again. Saved lists move to areaNames.
function CT.SortNames(db)
  if type(db.names) ~= "table" then return end
  if type(db.areaNames) ~= "table" then db.areaNames = {} end
  for k, v in pairs(db.names) do if type(v) == "string" and db.areaNames[k] == nil then db.areaNames[k] = v end end
  db.names = false
end
-- the areas there are now, read again from the settings
function CT:Order()
  local db = B.db and B.db.sct
  if not db or not db.areas then return end
  CT.SortNames(db)
  local own, gone, names = db.own or {}, db.gone or {}, db.areaNames or {}
  local show, all = { "inc", "out", "note" }, { "inc", "out", "note", "heal", "extra" }
  if not gone.heal then table.insert(show, "heal") end
  if db.areas.extra and db.areas.extra.enabled then table.insert(show, "extra") end
  for i = 1, table.getn(own) do
    if db.areas[own[i]] then
      table.insert(show, own[i])
      table.insert(all, own[i])
    end
  end
  Refill(self.AREA_ORDER, show)
  Refill(self.AREA_ALL, all)
  for i = 1, table.getn(all) do
    local k = all[i]
    self.AREA_LABEL[k] = names[k] or BASE_LABEL[k] or "My area"
  end
end

-- An area of your own, beside the middle (or at x, y from it). Returns its key, nil when there are enough.
function CT:NewArea(x, y)
  local db = B.db.sct
  if table.getn(db.own) >= self.MAX_OWN then return nil end
  local n = 1
  while db.areas["own" .. n] do n = n + 1 end
  local key = "own" .. n
  local like = db.areas.out or {}
  -- (it looks like Outgoing: the same letters and crits)
  db.areas[key] = Area(floor((x or 0) + .5), floor((y or -60) + .5), "vertical", { size = like.size, crit = like.crit,
    critScale = like.critScale, font = like.font, outline = like.outline, feel = like.feel, icon = like.icon })
  db.areaNames[key] = "My area " .. n
  table.insert(db.own, key)
  self:Order()
  self:BuildPanel(key)
  return key
end

function CT:RenameArea(key, name)
  name = string.gsub(name or "", "^%s*(.-)%s*$", "%1")
  name = string.sub(string.gsub(name, "|", ""), 1, 24)
  B.db.sct.areaNames[key] = name ~= "" and name or nil
  self:Order()
end

function CT:CanRemove(key)
  return key ~= "inc" and key ~= "out" and key ~= "note" and B.db.sct.areas[key] ~= nil
end

-- Takes an area away; its messages go back to their usual place (or Messages / Incoming when that was this one).
function CT:RemoveArea(key)
  if not self:CanRemove(key) then return end
  local db = B.db.sct
  for i = 1, table.getn(self.EVENTS or {}) do
    local e = self.EVENTS[i]
    local s = db.events[e.key]
    if s and s.area == key then
      local d = B.DEFAULTS.sct.events[e.key]
      d = d and d.area
      if not d or d == key or (d ~= "plate" and (not db.areas[d] or (db.gone or {})[d])) then
        d = e.group == "heal" and "inc" or "note"
      end
      s.area = d
    end
  end
  if db.plates.fallback == key then db.plates.fallback = "out" end
  for i = self.nlive, 1, -1 do if self.live[i].areaKey == key then self:Drop(i) end end
  if key == "heal" or key == "extra" then
    db.gone[key] = key == "heal" and true or nil
    db.areas[key].enabled = false
  else
    for i = table.getn(db.own), 1, -1 do if db.own[i] == key then table.remove(db.own, i) end end
    db.areas[key], db.areaNames[key] = nil, nil
  end
  local f = self.panels[key]
  if f and pfUI.api.RemoveMovable then
    pfUI.api.RemoveMovable(f)
    if pfUI_config.position then pfUI_config.position[f:GetName()] = nil end
  end
  self:Order()
end

function CT:BringHealing()
  local db = B.db.sct
  db.gone.heal = nil
  db.areas.heal.enabled = true
  for i = 1, table.getn(self.EVENTS or {}) do
    local k = self.EVENTS[i].key
    if B.DEFAULTS.sct.events[k].area == "heal" and db.events[k] then db.events[k].area = "heal" end
  end
  self:Order()
  self:PlaceArea("heal")
end

-- One message to an area ("plate" = over nameplates), switched on there; Unsend: off.
function CT:Send(ev, key)
  local s = B.db.sct.events[ev]
  if not s then return end
  s.area, s.on = key, true
  local a = B.db.sct.areas[key]
  if a and not a.enabled then a.enabled = true self:Order() self:PlaceArea(key) end
end
-- (22 Dec 2026, Discord: "I cant tick it off") unticked is off. It used to go back to its usual place and still showed there.
function CT:Unsend(ev)
  local s = B.db.sct.events[ev]
  if s then s.on = false end
end

function CT:BuildPanels()
  self:Order()
  for i = 1, table.getn(self.AREA_ALL) do self:BuildPanel(self.AREA_ALL[i]) end
  if B.db.sct.gone.heal and pfUI.api.RemoveMovable then pfUI.api.RemoveMovable(self.panels.heal) end
end
function CT:BuildPanel(key)
  -- (an own area made again under an old key: its frame is still there)
  if self.panels[key] and string.sub(key, 1, 3) == "own" then self:PlaceArea(key) return end
  do
    local a = self:AreaDB(key)
    local f = U.Panel("pfCombatText" .. (MOVER_NAME[key] or key), "sct_" .. key, "Combat text: " .. self.AREA_LABEL[key], a.width, a.height, "CENTER", a.x, a.y)
    f.area = key
    f.afterMove = Moved
    f.noScale = true
    -- (17 Dec 2026, user: the wheel only grew the box, the numbers stayed, the box no longer matched the area and a
    -- drag snapped it back) layout mode never scales an area: the wheel / Size % scale the area's text size, width
    -- and height (ScaleTo), a typed width / height sets only that side (SizeTo); the frame keeps scale 1, so the
    -- mover's saved offsets and the engine's x / y stay the same numbers
    f.ScaleTo = function(self, k)
      local ar = CT:AreaDB(self.area)
      k = tonumber(k) or 1
      if k <= 0 then return end
      ar.size = math.max(6, math.min(72, floor((tonumber(ar.size) or 18) * k + 0.5)))
      ar.width = math.max(40, floor((tonumber(ar.width) or 140) * k + 0.5))
      ar.height = math.max(20, floor((tonumber(ar.height) or 180) * k + 0.5))
      self:SetScale(1)
      CT:PlaceArea(self.area)
      if B.Options then B.Options:Refresh() end
    end
    f.SizeTo = function(self, w, h)
      local ar = CT:AreaDB(self.area)
      if w then ar.width = math.max(40, floor(w + 0.5)) end
      if h then ar.height = math.max(20, floor(h + 0.5)) end
      self:SetScale(1)
      CT:PlaceArea(self.area)
      if B.Options then B.Options:Refresh() end
    end
    f:SetScale(1)
    B.db.pos["sct_" .. key] = nil
    self.panels[key] = f
    self:PlaceArea(key)
  end
end

-- Where texts start inside an area: the bottom for upward movement, the top
-- for downward, else the middle.
-- (anim / dir: the text's own, a crit's can differ from its area's)
local function Origin(a, anim, dir)
  anim, dir = anim or a.anim, dir or a.dir
  -- (16 Dec 2026) the newer rising ones start at the edge too, or with Up they ran half their height out of the box
  if anim == "vertical" or anim == "parabola" or anim == "sway" or anim == "wave"
     or anim == "zigzag" or anim == "spiral" or anim == "float" or anim == "rocket" or anim == "helix" then
    if dir == "alt" then return "CENTER" end
    return (dir == "down") and "TOP" or "BOTTOM"
  end
  return "CENTER"
end
CT.Origin = Origin

-- ---------------------------------------------------------------- nameplates

-- GUID -> nameplate frame: ClassicAPI's lookup, else the plates' nampower
-- GUIDs (frame:GetName(1)), rebuilt at most every 0.25 s.
function CT:Plate(guid)
  if not guid then return nil end
  if C_NamePlate and C_NamePlate.GetNamePlateForGUID then
    local ok, p = pcall(C_NamePlate.GetNamePlateForGUID, guid)
    if ok and p and p.IsVisible and p:IsVisible() then return p end
  end
  local p = self.plateOf[guid]
  if p and p:IsVisible() and self:PlateGuid(p) == guid then return p end
  local now = GetTime()
  if now - self.plateScanAt < 0.25 then return nil end
  self.plateScanAt = now
  local map = {}
  local kids = { WorldFrame:GetChildren() }
  for i = 1, table.getn(kids) do
    local k = kids[i]
    if k:IsVisible() then
      local g = self:PlateGuid(k)
      if g then map[g] = k end
    end
  end
  self.plateOf = map
  p = map[guid]
  if p then return p end
  return nil
end

-- (20 Dec 2026, Antimuggles with a video: "the final hit never shows up, and all damage text disappears as soon as the
-- target dies") the game takes a nameplate away in the very frame its unit dies, and the numbers went with it. A seat
-- is where a unit's plate stood last (container units, the plate's top middle). Texts whose plate goes sit down there
-- and finish; a hit that comes up to SEATKEEP seconds later (the killing blow) starts there too. A seat stands in for
-- the plate (o.plate), so the column, merging and the most-per-plate count go on as before.
local SEATKEEP = 1
CT.seats = {}
function CT:Seat(plate, guid, now)
  if not guid then return nil end
  local seat = self.seats[guid]
  if seat and seat.at == now then return seat end
  local seen = plate.nameplate
  if seen and seen.IsVisible and seen:IsVisible() then plate = seen end
  local X, Y = self:Measure(plate, "TOP")
  local l, b, w, h = self:Screen()
  if not (X and Y and l) then return nil end
  X, Y = X - l, Y - b
  -- (far off the screen: a bad reading)
  if X < -w or X > 2 * w or Y < -h or Y > 2 * h then return nil end
  if not seat then
    seat = { seat = true }
    self.seats[guid] = seat
  end
  seat.x, seat.y, seat.at = X, Y, now
  seat.k = self:PlaceFactor(l, b)
  return seat
end
-- (20 Dec 2026, Antimuggles with a video: "when the target dies, the text shifts to the left") placing units per
-- measured unit. It was the container's width over the measured screen width, which is not the same thing on every
-- client: there it came out below 1 and pulled every seated text toward the bottom left corner. Now measured: a probe
-- placed 100 units from the container's corner, read back like any plate.
function CT:PlaceFactor(l, b)
  local cal = self.calProbe
  if not cal then
    cal = CreateFrame("Frame", nil, container)
    cal:SetWidth(1)
    cal:SetHeight(1)
    cal:SetPoint("CENTER", container, "BOTTOMLEFT", 100, 100)
    self.calProbe = cal
    if CT.OnProbe then CT.OnProbe(cal) end
  end
  local X, Y = cal:GetCenter()
  if not (X and Y and l) then return 1 end
  local m = ((X - l) + (Y - b)) / 2
  if m < 10 or m > 1000 then return 1 end
  return 100 / m
end
-- the seat of a unit whose plate went less than SEATKEEP seconds ago
function CT:LastSeat(guid)
  local seat = guid and self.seats[guid]
  if seat and GetTime() - seat.at <= SEATKEEP + (B.db.sct.hitDelay or 0) then return seat end
end
-- every plate on the screen noted while you fight, so a mob dead in one hit has a seat as well
-- (24 Dec 2026, "1000 adds": all plates in one frame was the biggest spike of the fight) max: so many plates now, the
-- next ones on the next call; a new round starts .2 s after the last one began
local seatAt, roundAt
function CT:NoteSeats(max)
  local now = GetTime()
  if max and not seatAt and roundAt and now >= roundAt and now - roundAt < .2 then return end
  if not max then seatAt = nil end
  if not seatAt then
    roundAt = now
    for guid, seat in pairs(self.seats) do
      if now - seat.at > 5 then self.seats[guid] = nil end
    end
  end
  if not B.db or not B.db.sct.enabled then return end
  if not (UnitAffectingCombat("player") or UnitExists("target")) then return end
  local reg = pfUI.nameplates and pfUI.nameplates.registry
  if not reg then return end
  if seatAt and not reg[seatAt] then seatAt = nil end
  local n = 0
  repeat
    seatAt = next(reg, seatAt)
    if seatAt and seatAt:IsVisible() then self:Seat(seatAt, self:PlateGuid(seatAt), now) end
    n = n + 1
  until not seatAt or max and n >= max
end

function CT:PlateGuid(f)
  local ok, g = pcall(f.GetName, f, 1)
  if ok and type(g) == "string" and string.sub(g, 1, 2) == "0x" then return g end
  return nil
end

-- ---------------------------------------------------------------- texts

local function Acquire()
  local o = table.remove(CT.pool)
  if o then return o end
  o = {}
  o.fs = container:CreateFontString(nil, "OVERLAY")
  o.icon = container:CreateTexture(nil, "OVERLAY")
  o.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
  -- the flash behind crits and "big" messages (burst.tga, tinted, added light)
  o.glow = container:CreateTexture(nil, "ARTWORK")
  o.glow:SetTexture(U.MEDIA .. "burst")
  o.glow:SetBlendMode("ADD")
  o.glow:SetPoint("CENTER", o.fs, "CENTER", 0, 0)
  o.glow:Hide()
  return o
end

local function Release(i)
  local o = CT.live[i]
  o.fs:Hide()
  if o.skull then o.skull:Hide() end
  o.serial, o.kill = nil, nil
  o.icon:Hide()
  o.glow:Hide()
  if o.stickySlot then CT.sticky[o.stickyKey][o.stickySlot] = nil end
  o.plate, o.guid, o.stickySlot, o.stickyKey = nil, nil, nil, nil
  o.mergeKey, o.rebuild, o.team, o.lane, o.mark, o.hasGlow = nil, nil, nil, nil, nil, nil
  table.remove(CT.live, i)
  CT.nlive = CT.nlive - 1
  table.insert(CT.pool, o)
end

function CT:Drop(i) Release(i) end

-- ---------------------------------------------------------------- sharp letters (22 Dec 2026)
-- User: "have all fonts pixel perfect not outdated piceld messes". Sizes used to be changed with SetTextHeight, which
-- stretches the picture of letters already drawn: soft or blocky, worst on crits. Now every size is drawn by SetFont at
-- a whole number of screen pixels, a crit's entrance goes through a few such sizes (steps of 8 %, so the client keeps
-- few letter sets), and texts are placed on whole pixels.
local pxAt, pxFrame, pxVal = -10, nil, nil
function CT.Pixel(frame)
  local now = GetTime()
  if frame == container and pxFrame == container and now - pxAt < 2 and now >= pxAt then return pxVal end
  local sp = pfUI.api.ScreenPixel
  local ok, v = pcall(sp or error, frame:GetEffectiveScale())
  v = ok and type(v) == "number" and v > .05 and v < 20 and v or nil
  if frame == container then pxAt, pxFrame, pxVal = now, frame, v end
  return v
end
-- o.font, o.outline, o.size (units) at this scale; true when the letters changed
function CT.Letters(o, px, scale)
  local size
  if px then
    local b = math.max(6, floor(o.size / px + .5))
    local n = b
    if scale ~= 1 then
      local st = math.max(1, floor(b * .08 + .5))
      n = math.max(5, b + st * floor((b * scale - b) / st + .5))
    end
    size = n * px
  else
    size = math.max(4, floor(o.size * scale + .5))
  end
  if size == o.fsSize and o.font == o.fsFont and o.outline == o.fsOut then return false end
  o.fs:SetFont(o.font, size, o.outline)
  o.fsSize, o.fsFont, o.fsOut = size, o.font, o.outline
  return true
end
-- x, y moved to the nearest whole pixel; ox, oy = where the letters' corner is when x, y are 0
function CT.Snap(px, x, y, ox, oy)
  if not px then return x, y end
  ox, oy = ox or 0, oy or 0
  return floor((x + ox) / px + .5) * px - ox, floor((y + oy) / px + .5) * px - oy
end
-- where a text's lower left corner is at offset 0: its anchor point on the screen, less half its width
local function Corner(o)
  local w = o.fs:GetStringWidth() or 0
  local x, y = o.ax or 0, o.ay or 0
  if o.fsPoint == "RIGHT" then x = x - w elseif o.fsPoint ~= "LEFT" then x = x - w / 2 end
  if o.fsPoint ~= "BOTTOM" then y = y - (o.fsSize or o.size) / 2 end
  o.ox, o.oy = x, y
end

-- A skull beside the number that killed (EV:Kill): no message of its own needed
function CT:MarkKill(o)
  if not o.skull then
    o.skull = container:CreateTexture(nil, "OVERLAY")
    o.skull:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcons")
    o.skull:SetTexCoord(.75, 1, .25, .5)
  end
  local px = o.pxl
  local s = o.size * 1.05
  if px then s = floor(s / px + .5) * px end
  o.skull:SetWidth(s)
  o.skull:SetHeight(s)
  o.skull:ClearAllPoints()
  if o.hasIcon and o.iconSide == "RIGHT" then o.skull:SetPoint("RIGHT", o.fs, "LEFT", -3, 0)
  else o.skull:SetPoint("LEFT", o.fs, "RIGHT", 3, 0) end
  o.skull:SetAlpha(o.lastA or 1)
  o.skull:Show()
  o.kill = true
end

-- A free sticky-crit slot of an area: 0, then alternately above and below.
local function StickySlot(key)
  local s = CT.sticky[key]
  if not s then
    s = {}
    CT.sticky[key] = s
  end
  for i = 0, 7 do
    if not s[i] then return i end
  end
  return random(0, 7)
end

local function Side(sideType, isHeal)
  if sideType == "left" then return -1 end
  if sideType == "right" then return 1 end
  if sideType == "dmgLeft" then return isHeal and 1 or -1 end
  if sideType == "dmgRight" then return isHeal and -1 or 1 end
  if sideType == "random" then return (random() < 0.5) and -1 or 1 end
  CT.alt = -CT.alt
  return CT.alt
end

-- Turns a text the way its settings say (t: area or plate settings, crit: read
-- its own crit keys first): o.d up / down, o.s side, o.lean / o.tilt / o.flat
-- for diagonals. Returns the direction for Origin.
function CT.Aim(o, t, crit, move, isHeal)
  t = t or {}
  local function V(k, ck) return crit and t[ck] or t[k] end
  local dir, side = V("dir", "critDir") or t.dir, V("side", "critSide") or t.side
  local lean, amt = V("lean", "critLean") or t.lean, V("leanAmt", "critLeanAmt") or t.leanAmt or 0.58
  if dir == "alt" then
    CT.altD = -(CT.altD or -1)
    o.d = CT.altD
  else
    o.d = (dir == "down") and -1 or 1
  end
  o.side = Side(side or "alt", isHeal)
  o.s = o.side
  o.lean, o.tilt, o.flat = nil, nil, nil
  local aim = CT.AIM[move]
  if aim and aim.flow == "lean" then
    local L = (lean == "left" and -1) or (lean == "right" and 1) or (lean == "side" and o.s) or nil
    if L then o.lean = L * amt end
  elseif aim and aim.flow == "drift" and (lean == "level" or lean == "rise" or lean == "fall") then
    o.flat = true
    if lean == "rise" then o.tilt = amt elseif lean == "fall" then o.tilt = -amt end
  end
  return dir
end

-- A diagonal on top of a movement's path.
function CT.Bend(o, x, y)
  if o.lean then x = x + o.lean * abs(y) end
  if o.tilt then y = y + o.tilt * abs(x) end
  return x, y
end

-- Older messages of a static area move one line along; more than six: the oldest goes.
local function StackStatic(key, plate)
  local n = 0
  for i = CT.nlive, 1, -1 do
    local o = CT.live[i]
    if o.areaKey == key and o.move == "static" and o.plate == plate then
      o.slot = (o.slot or 0) + 1
      n = n + 1
      if n >= 6 then Release(i) end
    end
  end
end

-- Straight movements in one lane keep a line's height apart: the ones on
-- screen are pushed on when a new one appears too soon (SCT's MinPoint,
-- AnySCT's line tower on nameplates). Lanes: an area and side, or a plate
-- (your texts and teammates' texts apart).
-- (22 Dec 2026, user's picture: "300 (Corruption)" on top of a crit) crits that go the way of the hits are in the line
-- too (o.solo = a crit with a movement of its own, or one that stands still); two lines are as far apart as the bigger
-- of the two needs, and each text moves on by the same distance, not the same time.
local function Push(lane, size, pad, plate)
  local newest
  for i = 1, CT.nlive do
    local o = CT.live[i]
    if o.lane == lane and not o.solo and (o.H or 0) > 0 then
      if not newest or o.start > newest.start or (o.start == newest.start and o.serial > newest.serial) then newest = o end
    end
  end
  if not newest then return end
  local now = GetTime()
  local gap = (plate and math.max(size, newest.size) or (size + newest.size) / 2) + pad
  local moved = (now - newest.start) / newest.dur * newest.H
  if moved >= gap then return end
  for i = 1, CT.nlive do
    local o = CT.live[i]
    if o.lane == lane and not o.solo and (o.H or 0) > 0 and o.move ~= "static" then
      o.start = o.start - (gap - moved) / o.H * o.dur
    end
  end
end

-- An identical hit on the same plate within mergeTime: added to the text
-- already there (opts.mergeKey, opts.amount, opts.rebuild(total, count)).
-- (22 Dec 2026) in screen areas too: rewards add up in the line already there, the same message counts ("x2")
local function MergeInto(plate, opts, areaKey)
  local now = GetTime()
  local window = opts.window or B.db.sct.mergeTime
  for i = CT.nlive, 1, -1 do
    local o = CT.live[i]
    if o.mergeKey == opts.mergeKey and o.plate == plate and (not areaKey or o.areaKey == areaKey) and now - o.start <= window then
      o.mtotal, o.mcount = o.mtotal + (opts.amount or 0), o.mcount + 1
      o.fs:SetText(CT.Mark(o.mark, o.rebuild(o.mtotal, o.mcount)))
      Corner(o)
      -- (a standing line stays its full time after the last one)
      if o.move == "static" and now - o.start > .1 then o.start = now - .1 end
      return o
    end
  end
  return nil
end

-- Shows a text. where: an area key or "plate" (then opts.guid names the unit).
-- opts: crit, icon, guid, kind ("hit" | "crit" | "miss" | "heal"), heal, small, target,
-- team (a teammate's hit: smaller, beside yours, never on a screen area),
-- mergeKey + amount + rebuild(total, count) (identical hits add up on a plate).
function CT:Show(text, r, g, b, where, opts)
  local db = B.db.sct
  if not db.enabled or not text or text == "" then return end
  opts = opts or {}
  self.scrAt = nil
  local plate, a, areaKey
  if where == "plate" then
    plate = self:Plate(opts.guid) or self:LastSeat(opts.guid)
    -- (16 Dec 2026, user: "if a nameplate goes off screen it goes back to scrolling text area") opt-in: a plate past
    -- the screen edge counts as no plate, so its text goes where "No plate showing" sends it
    if plate and not plate.seat and not opts.team and db.plates.offScreen and self:PlateOffScreen(plate) then plate = nil end
    if not plate then
      if opts.team then return end
      where = db.plates.fallback
      if where == "hide" then return end
    end
  end
  -- (16 Dec 2026) "No plate showing: Nowhere (hide)" also for messages that never had a plate (no GUID)
  if where == "hide" then return end
  if plate and opts.mergeKey and db.plates.merge then
    local m = MergeInto(plate, opts)
    if m then return m end
  end
  if not plate then
    if not db.areas[where] then where = "out" end
    a = db.areas[where]
    if not a.enabled then return end
    -- (12 Nov 2026, Lobo: "Hide" on the Notes box in layout mode, and "KILLING BLOW" still showed - the
    -- texts are drawn on one shared frame, not inside the area's box) the box's Hide stops its texts too
    local UH = pfUI.unlockHidden
    local panel = self.panels and self.panels[db.areas[where] and where or "out"]
    if UH and UH.IsHidden and panel and UH.IsHidden(panel) then return end
    areaKey = where
    if opts.mergeKey and opts.window then
      local m = MergeInto(nil, opts, areaKey)
      if m then return m end
    end
  end
  if self.nlive >= (db.maxLive or MAX_LIVE) then Release(1) end
  local team = opts.team and true or nil
  if plate then
    -- at most plates.max texts per plate (yours and teammates' counted apart)
    local n, oldest = 0, nil
    for i = 1, self.nlive do
      local o = self.live[i]
      if o.plate == plate and o.team == team then
        n = n + 1
        if not oldest then oldest = i end
      end
    end
    if n >= db.plates.max and oldest then Release(oldest) end
  end
  local o = Acquire()
  local P = db.plates
  local crit = opts.crit and true or false
  local size, alpha, move, critStyle, dur
  if plate and team then
    -- teammates: a straight column beside yours, smaller and dimmer; crits just bigger
    local T = db.team
    move, critStyle = "vertical", nil
    size = P.size * T.scale * (crit and 1.3 or 1)
    alpha = T.alpha
    dur = P.time
    o.H, o.W = P.height, P.width
    o.areaKey = "plate"
  elseif plate then
    local kind = opts.kind or (crit and "crit" or "hit")
    if kind == "crit" then move = P.hit else move = P[kind] or P.hit end
    critStyle = crit and P.crit or nil
    size = P.size * (crit and P.critScale or 1)
    alpha = 1
    dur = P.time
    if opts.guid and opts.target == false then
      size, alpha = size * P.offScale, P.offAlpha
    elseif opts.target then
      size = size * P.targetScale
    end
    o.H, o.W = P.height, P.width
    o.areaKey = "plate"
  else
    move, critStyle = a.anim, crit and a.crit or nil
    size = a.size * (crit and a.critScale or 1)
    alpha = a.alpha
    dur = a.time
    o.H, o.W = a.height, a.width
    o.areaKey = areaKey
  end
  -- (26 Oct 2026) a crit moves its own way: same as the hits, stays put, or
  -- any movement; with critOwn its own time, travel and direction
  local critT = crit and not team and (plate and P or a) or nil
  local critAim   -- crits with a movement of their own turn their own way
  if critT then
    local path = CT.CritPath(critT, plate and true)
    critAim = critT.critOwn or path ~= "same"
    if path == "still" then move = "pin" elseif path ~= "same" then move = path end
    -- (a notification-style area: crits and big messages take its lines too, or a
    -- killing blow and the XP line under it sat on each other - GratisNinja, 1 Nov 2026)
    if not plate and a and a.anim == "static" and (move == "pin" or move == "static") then move = "static" end
    if critT.critOwn then
      dur = critT.critTime or dur
      o.H, o.W = critT.critHeight or o.H, critT.critWidth or o.W
    end
  end
  if opts.small then size = size * db.smallScale end
  size = size * (db.scale or 1)
  -- Blizzard numbers: straight up from the plate, crits pop and move on
  local blizz = db.style == "blizzard"
  -- (16 Dec 2026) on screen areas too, as Style says - but a Static (notification) area keeps stacking
  if blizz and not team and (plate or (a and a.anim ~= "static")) then
    move = "vertical"
    if crit then critStyle = "blizzard" end
  end
  local L = db.critLook
  local critLook = crit and not team
  local solo = crit and not team and (move == "pin" or critAim and (not blizz or critT.critOwn)) or nil
  if critLook then
    dur = dur * (L.hold or 1)
    -- (a crit in the line of the hits stays longer by going further at their speed: slower, the next hits ran into it)
    if not solo and STRAIGHT[move] then o.H = o.H * (L.hold or 1) end
  end
  if opts.big then size = size * (db.bigScale or 1.4) end
  if move == "random" then move = RANDOM_POOL[random(1, table.getn(RANDOM_POOL))] end
  o.move, o.crit, o.critStyle, o.solo = move, crit, critStyle, solo
  -- (16 Nov 2026) how the movement feels (CT.FEELS), and the fade-out read once, not every frame
  local feelT = (plate and P) or a
  o.feel = (not team) and feelT and feelT.feel or "steady"
  o.fo = math.max(0.05, math.min(0.9, db.fade or 0.25))
  o.guidAt = 0
  o.size, o.alpha = math.max(6, floor(size + 0.5)), alpha
  o.dur = dur / math.max(0.25, db.speed or 1)
  -- which way: the area's (or plate's) direction, side and diagonal; a crit with its own travel uses its own
  local dir = CT.Aim(o, (not team) and (plate and P or a) or nil, critAim, move, opts.heal)
  o.r1, o.r2, o.r3 = random(), random(), random()
  o.spr = self.spr
  if move == "sprinkler" then
    self.spr = self.spr - 3
    if self.spr < -18 then self.spr = 18 end
  end
  o.plate, o.guid = plate, plate and opts.guid or nil
  o.team = team
  -- (one lane per screen area, not per side: a straight movement puts both sides
  -- on one line, so two texts on different sides overlapped - user, 1 Nov 2026)
  -- (and areas that start at the same spot share one: the mana gain and the heal of one
  -- Vampiric Touch tick went to two areas placed on each other - user, 1 Nov 2026)
  local spot = a and a.x and a.y and (floor(a.x / 24) .. ":" .. floor(a.y / 24)) or areaKey
  o.lane = plate and (tostring(plate) .. (team and ":team" or ":you")) or spot
  o.mergeKey, o.rebuild, o.mtotal, o.mcount = opts.mergeKey, opts.rebuild, opts.amount or 0, 1
  o.clamp = plate and P.clamp
  o.xv = (plate and not team and P.xVariance > 0) and (random() - 0.5) * 2 * P.xVariance or 0
  o.px = team and db.team.x or 0
  -- the anchor point inside the area / above the plate
  -- (15 Dec 2026, FilotiKilla again: "still having the same issue with the nameplate combat text") the numbers stand on
  -- the plate you SEE: pfUI's own nameplate (parent.nameplate) moves away from the game's plate frame with Vertical
  -- offset, overlapping plates and clean friendly names, and text on the game's frame then sat on the body
  local seen = plate and plate.nameplate
  o.anchor = (seen and seen.IsVisible and seen:IsVisible() and seen) or plate or self.panels[areaKey]
  o.point = plate and "TOP" or Origin(a, move, dir)
  if plate and plate.seat then o.anchor, o.point = container, "BOTTOMLEFT" end
  o.py = plate and P.yOffset or 0
  local fs = o.fs
  local font = (a and a.font ~= "" and a.font) or db.font
  local outline = (a and a.outline ~= "" and a.outline) or db.outline
  if blizz then font, outline = GameDamageFont(), "OUTLINE" end
  o.mark = nil
  if critLook then
    if L.font ~= "" then font = L.font end
    if L.outline ~= "same" then outline = L.outline end
    r, g, b = CT.CritColour(plate and P or a, r, g, b)
    o.mark = L.mark
    if (not o.mark or o.mark == "none") and db.critMark then o.mark = "stars" end
    text = CT.Mark(o.mark, text)
  end
  local px = CT.Pixel(container)
  o.font, o.outline, o.pxl = B.SpyData.Font(font, db.font), outline, px
  CT.Letters(o, px, 1)
  -- (a text engine or another font set since: always the letters asked for)
  o.scale, o.lastA, o.lx = nil, nil, nil
  fs:ClearAllPoints()
  o.glow:SetWidth(1)
  if db.shadow then
    fs:SetShadowColor(0, 0, 0, 1)
    fs:SetShadowOffset(1, -1)
  else
    fs:SetShadowOffset(0, 0)
  end
  fs:SetText(text)
  fs:SetTextColor(r or 1, g or 1, b or 1)
  -- the flash behind crits / big messages, sized to the text
  local glows, gs = false, 1
  if not team then glows, gs = CT.GlowOf(plate and P or a, critLook, opts.big) end
  if glows then
    o.glowW = math.max((fs:GetStringWidth() or 0) * 1.35, o.size * 2.5) * gs
    o.glowH = o.size * 2.4 * gs
    o.gr, o.gg, o.gb = r or 1, g or 1, b or 1
    o.hasGlow = true
  else
    o.hasGlow = nil
  end
  o.fsPoint = (a and (a.align == "LEFT" or a.align == "RIGHT")) and a.align or "CENTER"
  -- (16 Dec 2026, FilotiKilla on 1.4.71: numbers started "on or under" the name and bar) a plate text stands with its
  -- FOOT on the plate's top: centred there, half of a big crit covered the name, and Height above the plate was the
  -- gap from the plate to the middle of the number instead of to its bottom
  if plate then o.fsPoint = "BOTTOM" end
  -- (20 Nov 2026, Javelin: "No icon here" on every box and plate text still had icons - plate text has no area)
  local iconSide = (a and a.icon) or (plate and P.icon) or "LEFT"
  if opts.icon and (db.icons or opts.itemIcon) and iconSide ~= "NONE" then
    o.icon:SetTexture(opts.icon)
    local is = o.size * db.iconScale
    if px then is = math.max(1, floor(is / px + .5)) * px end
    o.iconSide = iconSide
    o.icon:SetWidth(is)
    o.icon:SetHeight(is)
    o.icon:ClearAllPoints()
    if iconSide == "RIGHT" then o.icon:SetPoint("LEFT", fs, "RIGHT", 3, 0) else o.icon:SetPoint("RIGHT", fs, "LEFT", -3, 0) end
    o.hasIcon = true
  else
    o.hasIcon = false
    o.icon:Hide()
  end
  if move == "pin" then
    o.stickyKey = plate and tostring(plate) or areaKey
    o.stickySlot = StickySlot(o.stickyKey)
    self.sticky[o.stickyKey][o.stickySlot] = true
    local row = math.ceil(o.stickySlot / 2)
    if math.mod(o.stickySlot, 2) == 0 then row = -row end
    o.pinY = row * (o.size + 6)
    if not plate then o.point = "CENTER" end
  elseif move == "static" then
    StackStatic(o.areaKey, plate)
    -- (14 Dec 2026, FilotiKilla: static hits sat on the dummy's body) on a plate the older lines step UP, per plate
    -- (16 Dec 2026) Direction Down on a plate is kept: lines then step down (it was forced up)
    if plate and o.d ~= -1 then o.d = 1 end
    o.slot = 0
  -- (1 Nov 2026, GratisNinja: "multiple messages in one area at the same time ... all
  -- lying on top of each other ... like MSBT": every moving style keeps them a line
  -- apart now, not only the straight ones)
  elseif not solo and (STRAIGHT[move] or (o.H or 0) > 0) and (not plate or P.stack ~= false) then
    Push(o.lane, o.size, plate and 2 or 4, plate)
  end
  o.start = GetTime()
  -- where its anchor is on the screen (screen areas stand still: letters land on whole pixels)
  o.ax, o.ay = 0, 0
  if not plate and px then
    local X, Y = self:Measure(o.anchor, o.point)
    local l, b0 = self:Measure(container, "BOTTOMLEFT")
    if X and l then o.ax, o.ay = X - l, Y - b0 end
  end
  Corner(o)
  self.serial = (self.serial or 0) + 1
  o.serial = self.serial
  table.insert(self.live, o)
  self.nlive = self.nlive + 1
  self:Step(o, o.start)
  fs:Show()
  if o.hasIcon then o.icon:Show() end
  if o.hasGlow then o.glow:Show() else o.glow:Hide() end
  container:SetScript("OnUpdate", CT.OnUpdate)
  return o
end

-- Places one text for the time now; false when it is over.
function CT:Step(o, now)
  local e = now - o.start
  if e >= o.dur then return false end
  local t = e / o.dur
  local x, y
  local cs = o.critStyle
  -- size and shake of a crit's entrance (CT.Entrance: one place for the engine and the preview)
  local scale, dx = 1, 0
  if cs then scale, dx = CT.Entrance(cs, e) end
  if o.move == "pin" then
    x, y = dx, o.pinY or 0
  else
    local f = MOVE[o.move] or MOVE.vertical
    local te = t
    if o.feel ~= "steady" and o.move ~= "static" then te = CT.Ease(o.feel, t) end
    x, y = CT.Bend(o, f(o, te))
    x = x + dx
  end
  -- (drawn again only when the size really changes: CT.Letters)
  if scale ~= o.scale then
    if CT.Letters(o, o.pxl, scale) then Corner(o) end
    o.scale = scale
  end
  -- fade in quickly, hold, fade out over the last part (a quarter unless set)
  local a = o.alpha
  local fo = o.fo or 0.25
  if e < 0.06 then a = a * e / 0.06 elseif t > 1 - fo then a = a * (1 - t) / fo end
  if o.hasGlow then
    -- a bright flash for half a second, then a soft glow until the text fades
    local ga = a * ((e < 0.5) and (0.95 - e * 0.9) or 0.5)
    o.glow:SetWidth(o.glowW * scale)
    o.glow:SetHeight(o.glowH * scale)
    o.glow:SetVertexColor(o.gr, o.gg, o.gb, ga)
  end
  if o.plate then
    -- plates are pooled: gone, or showing someone else now - the text goes on where its plate stood (CT:Seat)
    if not o.plate.seat then
      local gone = not o.plate:IsVisible()
      -- (whose plate it is: looked up 7 times a second, not every frame - the lookup is the costly part)
      if not gone and o.guid and now >= (o.guidAt or 0) then
        o.guidAt = now + 0.15
        local pg = self:PlateGuid(o.plate)
        gone = pg and pg ~= o.guid
      end
      if gone then
        local seat = o.guid and self.seats[o.guid]
        if not seat then return false end
        o.plate, o.anchor, o.point = seat, container, "BOTTOMLEFT"
        o.lane = tostring(seat) .. (o.team and ":team" or ":you")
      else
        self:Seat(o.plate, o.guid, now)
      end
    end
  end
  -- (most of a text's life its opacity stands still: nothing to tell the game then)
  if a ~= o.lastA then
    o.lastA = a
    o.fs:SetAlpha(a)
    if o.hasIcon then o.icon:SetVertexColor(1, 1, 1, a) end
    if o.kill then o.skull:SetAlpha(a) end
  end
  x, y = x + (o.xv or 0) + (o.px or 0), y + (o.py or 0)
  -- (16 Dec 2026, FilotiKilla: "Vertical" stood still, "Rainbow arc" only went sideways) the text ALWAYS stays on its
  -- anchor and moves by its own offsets; the edge keeper only adds a nudge (CT:EdgeNudge). It used to place the text in
  -- screen coordinates worked out from the plate's measured top and scale - in game that height came out wrong, hit the
  -- top-edge limit every frame and froze the rise while the sideways part still moved.
  -- (the nudge comes from the text's START spot on the plate, not where it is now: the whole path shifts as one, so
  -- the movement itself can never be flattened)
  if o.clamp and o.plate then
    local dx, dy = self:EdgeNudge(o, (o.xv or 0) + (o.px or 0), o.py or 0)
    x, y = x + dx, y + dy
  end
  if o.plate and o.plate.seat then x, y = x + o.plate.x * o.plate.k, y + o.plate.y * o.plate.k end
  x, y = CT.Snap(o.pxl, x, y, o.ox, o.oy)
  -- (and only moved when it reaches the next pixel)
  if x ~= o.lx or y ~= o.ly or o.anchor ~= o.la or o.point ~= o.lp then
    if o.anchor ~= o.la then o.fs:ClearAllPoints() end
    o.lx, o.ly, o.la, o.lp = x, y, o.anchor, o.point
    o.fs:SetPoint(o.fsPoint or "CENTER", o.anchor, o.point, x, y)
  end
  return true
end

-- A plate near the screen edge: how far (container units) its text must shift to stay EDGE px inside (AnySCT's
-- clamp). 0, 0 when it is on screen or the plate cannot be measured sensibly; never more than MAXNUDGE, so a bad
-- measurement can push a text a little but never pin it or stop it moving.
local MAXNUDGE = 150
-- true when the plate (the one you see) sits outside the screen; a nonsense reading counts as on screen
function CT:PlateOffScreen(plate)
  local seen = plate.nameplate
  if seen and seen.IsVisible and seen:IsVisible() then plate = seen end
  local X, Y = self:Measure(plate, "CENTER")
  local l, b, w, h = self:Screen()
  if not (X and Y and l) then return false end
  X, Y = X - l, Y - b
  if X < -w or X > 2 * w or Y < -h or Y > 2 * h then return false end
  return X < 0 or X > w or Y < 0 or Y > h
end
-- the screen measured the SAME way as the plates (probes on the container's corners), so any unit or scale quirk
-- of the client hits both alike (16 Dec 2026, FilotiKilla at 4K on 1.4.74: numbers "back on the head of the dummy" -
-- the plate was measured by probe but the screen by GetWidth / GetHeight, and the edge keeper pushed the text down)
function CT:Screen()
  -- (once a frame is enough: every text over a plate asks)
  local now = GetTime()
  if self.scrAt == now and self.scrL then return self.scrL, self.scrB, self.scrW, self.scrH end
  local l, b = self:Measure(container, "BOTTOMLEFT")
  local r, t = self:Measure(container, "TOPRIGHT")
  if not (l and b and r and t) then return nil end
  local w, h = r - l, t - b
  if w <= 0 or h <= 0 then return nil end
  self.scrAt, self.scrL, self.scrB, self.scrW, self.scrH = now, l, b, w, h
  return l, b, w, h
end
-- where a frame's point sits, in the container's units (nil when the game cannot place it)
-- (16 Dec 2026, FilotiKilla on 1.4.72: with 2+ targets nothing showed on plates) ONE probe moved from plate to plate
-- read back its last layout - the PREVIOUS plate's spot. Each frame + point now has its own probe, pinned once and
-- left there, so the game keeps it laid out on that plate.
function CT:Measure(f, point)
  if not f or not f.GetCenter then return nil end
  local probes = f.pfctProbes
  if not probes then probes = {} f.pfctProbes = probes end
  local pr = probes[point]
  if not pr then
    pr = CreateFrame("Frame", nil, container)
    pr:SetWidth(1)
    pr:SetHeight(1)
    pr:SetPoint("CENTER", f, point, 0, 0)
    probes[point] = pr
    if CT.OnProbe then CT.OnProbe(pr) end -- tests give it the game's anchoring
  end
  local X, Y = pr:GetCenter()
  if not (X and Y) then return nil end
  return X, Y
end
function CT:EdgeNudge(o, x, y)
  local plate = o.anchor or o.plate
  if not plate then return 0, 0 end
  local l, b, w, h = self:Screen()
  if not l then return 0, 0 end
  local X, Y
  if o.plate and o.plate.seat then
    X, Y = o.plate.x + x, o.plate.y + y
  else
    local cx, top = self:Measure(plate, "TOP")
    if not (cx and top) then return 0, 0 end
    X, Y = cx - l + x, top - b + y
  end
  -- a plate measured far off the screen is a bad reading, not a plate at the edge
  if X < -w or X > 2 * w or Y < -h or Y > 2 * h then return 0, 0 end
  local half = (o.fs:GetStringWidth() or 0) / 2 + EDGE
  local dx, dy = 0, 0
  if X < half then dx = half - X elseif X > w - half then dx = (w - half) - X end
  if Y < EDGE then dy = EDGE - Y elseif Y > h - o.size - EDGE then dy = (h - o.size - EDGE) - Y end
  if dx > MAXNUDGE then dx = MAXNUDGE elseif dx < -MAXNUDGE then dx = -MAXNUDGE end
  if dy > MAXNUDGE then dy = MAXNUDGE elseif dy < -MAXNUDGE then dy = -MAXNUDGE end
  -- pushed down at most to the plate's own top: the text never lands on the body or the head
  local lowest = -(y > 0 and y or 0)
  if dy < lowest then dy = lowest end
  return dx, dy
end

function CT.OnUpdate()
  local now = GetTime()
  local i = 1
  while i <= CT.nlive do
    local o = CT.live[i]
    if CT:Step(o, now) then i = i + 1 else Release(i) end
  end
  if CT.nlive == 0 then container:SetScript("OnUpdate", nil) end
end

-- Everything off the screen (zone change, switched off).
function CT:Clear()
  while self.nlive > 0 do Release(self.nlive) end
  self.sticky = {}
  self.seats = {}
end

-- ---------------------------------------------------------------- layout mode

-- In Arrange panels every area shows a sample text so it can be placed.
local samples = { inc = { "-1234", 1, 0.2, 0.2 }, out = { "2468", 1, 1, 1 }, heal = { "+850", 0.2, 1, 0.2 },
                  note = { "Killing Blow!", 1, 0.3, 0.3 }, extra = { "Extra", 0.7, 0.7, 1 } }
B:Every(1.2, function()
  if not B.test or not B.db.sct.enabled then return end
  for i = 1, table.getn(CT.AREA_ORDER) do
    local key = CT.AREA_ORDER[i]
    local s = samples[key] or { CT.AREA_LABEL[key], 0.7, 0.7, 1 }
    if B.db.sct.areas[key].enabled then CT:Show(s[1], s[2], s[3], s[4], key, { crit = math.random() < 0.25 }) end
  end
end)

B:Every(0.05, function() CT:NoteSeats(40) end)
B:On("OBG_ZONE", function() CT:Clear() end)
B:On("OBG_INIT", function() CT:BuildPanels() end)
