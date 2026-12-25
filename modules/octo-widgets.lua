if UpsiUI_Skip then return end -- pfUI Octo :: option widgets (OctoBG's look)
-- Copied from OctoBG's core\Widgets.lua (the user's own addon) at the user's
-- request (20 Oct 2026: "copy Octo BGS style of UI and update PFUI"): a page
-- is a title (with an ON / OFF switch where the feature has one), a one-line
-- summary and a stack of folding cards. Inside a card the small controls
-- (tick boxes, sliders, dropdowns, colours) sit two to a row; text boxes,
-- buttons, key bindings and notes take the whole row. What a setting does is
-- in its tooltip (hover it), not under it.
--
-- Flat look: dark panels with 1 px borders, slim toggle switches, square tick
-- boxes, thin sliders, blue for what is on or picked - drawn from a white
-- texture and the disc / tri textures in img\octo, no game artwork.
--
-- Layout flows: each widget is anchored under the one before it (or beside
-- it, for the right-hand column), cards under each other, so a folded card
-- pulls everything below it up. Fonts are set by path. After a page is drawn,
-- open cards and the scroll height are measured (a frame each). Every widget
-- has a Refresh that re-reads its setting, and every labelled one goes into
-- W.index for the window's "Find a setting" box.
--
-- Differences from OctoBG's file: pfUI paths, wider pages (the window is
-- pfUI's), folded cards saved in pfUI_cache.octoui.cards, the font list is
-- the game's fonts and pfUI's fonts folder, no game-art helpers.

pfUI.octoui = pfUI.octoui or {}
local B = pfUI.octoui
local U = {}
B.U = U
local W = { menus = {}, index = {} }
B.W = W

U.WHITE = "Interface\\ChatFrame\\ChatFrameBackground"
U.FONT = "Fonts\\FRIZQT__.TTF"

-- Texture rotation by angle a (radians) around the middle: 8-value SetTexCoord.
function U.Rotate(tex, a)
  local s, c = math.sin(a) * 0.5, math.cos(a) * 0.5
  tex:SetTexCoord(0.5 - c + s, 0.5 - s - c,
                  0.5 - c - s, 0.5 - s + c,
                  0.5 + c + s, 0.5 + s - c,
                  0.5 + c - s, 0.5 + s + c)
end

function B:Print(msg)
  DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r: " .. tostring(msg))
end

-- what the window remembers (folded cards, background): per account
function B.Store()
  if type(pfUI_cache) ~= "table" then pfUI_cache = {} end
  if type(pfUI_cache.octoui) ~= "table" then pfUI_cache.octoui = {} end
  if type(pfUI_cache.octoui.cards) ~= "table" then pfUI_cache.octoui.cards = {} end
  return pfUI_cache.octoui
end

-- (octo, 22 Oct 2026: wider, so the options breathe - "easier on the eye")
local X = 6        -- page margin
local COLS, CGAP = 3, 14 -- (22 Dec 2026, the wide window) settings side by side in a card, and the room between them
local HALF         -- the width of one of them (a cell of the grid)
local COL2         -- from one column's left edge to the next
-- w = page body width; W.CW = width inside a card; W.PW = a card's own width, which a pinned preview has too
function W.SetWidth(w)
  W.WIDTH = w
  W.CW = w - 32
  W.PW = w - 2 * X
  HALF = math.floor((W.CW - (COLS - 1) * CGAP) / COLS)
  COL2 = HALF + CGAP
end
W.SetWidth(1212)
local CTRL = 196   -- whole-row controls start here, after their label
local CARD_HEAD = 26 -- the card's label line (30 with a stone plate behind it, 6 - 22 Dec 2026)
local CARD_TOP = 30 -- card top to its first control
local PIN_HEAD = 16 -- (24 Nov 2026) the pinned preview's top line: only a quiet "Hide preview" at the right
local ROW = 32      -- (8 Nov 2026) every setting row: label left, control right (32: more air, EllesmereUI-like)

local MEDIA = pfUI_DIR .. "img\\octo\\"
local XMAS = pfUI_DIR .. "img\\xmas\\" -- the window skin's parts (tools\MakeXmasArt.ps1)
local FONTS = pfUI_DIR .. "fonts\\"

-- The flat palette.
local C = {
  -- (10 Dec 2026, the Christmas skin) pine green, old gold and cream, measured on the user's picture; the greys and
  -- purple before it are in git (8 Nov - 9 Dec 2026)
  bg = { 0.04, 0.085, 0.09 },       -- the window
  panel = { 0.05, 0.1, 0.1 },       -- top bar, topic list, page
  card = { 0.06, 0.125, 0.12 },
  head = { 0.08, 0.17, 0.16 },      -- card bars
  field = { 0.025, 0.055, 0.06 },   -- boxes you type or pick in
  btn = { 0.085, 0.18, 0.17 },
  line = { 0.3, 0.29, 0.2 },        -- borders
  lineHi = { 0.6, 0.49, 0.28 },
  text = { 0.95, 0.93, 0.88 },
  dim = { 0.63, 0.68, 0.64 },
  accent = { 0.9, 0.71, 0.36 },     -- old gold
  on = { 0.22, 0.72, 0.42 },
  off = { 0.24, 0.31, 0.3 },
  label = { 0.84, 0.77, 0.6 },      -- the capitals card labels
  cardLine = { 0.2, 0.21, 0.16 },   -- card panels and the line beside a label
  rowLine = { 0.1, 0.17, 0.16 },    -- the faint line under each setting row
  title = { 1, 0.87, 0.6 },         -- titleHex for |c codes
  titleHex = "|cffffde99",
}
W.C = C

-- (12 Dec 2026, UI settings as OctoOps' Settings > Colours) the palette the window uses, worked out in this order:
--   1. W.C's own colours           2. the picked skin's palette (pfUI.xmas.SKINS[skin].palette)
--   3. the picked colour profile    (B.Store().paint: hue, strength, bright, blend, trim - OctoOps' Paint.lua model:
--      one colour makes every shade, each role keeps its own brightness so dark stays dark)
--   4. single colours from the Text tab (B.Store().colors)
-- Changed in place, so every `K = W.C` sees it.
local BASE = {}
for k, v in pairs(C) do if type(v) == "table" then BASE[k] = { v[1], v[2], v[3] } end end
W.BASE = BASE
W.ROLES = { "accent", "title", "text", "label", "dim", "bg", "panel", "card", "head", "btn", "field", "line", "lineHi" }

local P = {}
W.Paint = P
local mod = math.mod or math.fmod
function P.ToHSV(r, g, b)
  local hi, lo = math.max(r, g, b), math.min(r, g, b)
  local d, h = hi - lo, 0
  if d > 0 then
    if hi == r then h = mod((g - b) / d + 6, 6) elseif hi == g then h = (b - r) / d + 2 else h = (r - g) / d + 4 end
  end
  return h * 60, hi > 0 and d / hi or 0, hi
end
function P.FromHSV(h, s, v)
  h = mod(mod(h, 360) + 360, 360) / 60
  local i = math.floor(h)
  local f = h - i
  local p, q, t = v * (1 - s), v * (1 - s * f), v * (1 - s * (1 - f))
  if i == 0 then return v, t, p elseif i == 1 then return q, v, p elseif i == 2 then return p, v, t
  elseif i == 3 then return p, q, v elseif i == 4 then return t, p, v end
  return v, p, q
end
local function Luma(r, g, b) return .3 * r + .59 * g + .11 * b end
-- a colour of this hue and strength exactly this bright to the eye
function P.Shade(h, s, bright)
  local r, g, b = P.FromHSV(h, math.min(1, math.max(0, s)), 1)
  local l = Luma(r, g, b)
  if l >= bright then local k = bright / l return r * k, g * k, b * k end
  local t = math.min(1, (bright - l) / (1 - l))
  return r + (1 - r) * t, g + (1 - g) * t, b + (1 - b) * t
end
P.PRESETS = {
  { name = "As painted", original = true, hue = 40, strength = .6, bright = .5, tip = "The colours the skin was painted in." },
  { name = "Emerald", hue = 148, strength = .85, bright = .5, blend = "one", trim = "gold" },
  { name = "Deep sea", hue = 182, strength = .8, bright = .5, blend = "opposite", trim = "bronze" },
  { name = "Ocean", hue = 212, strength = .8, bright = .5, blend = "opposite", trim = "silver" },
  { name = "Royal", hue = 268, strength = .7, bright = .5, blend = "one", trim = "gold" },
  { name = "Orchid", hue = 306, strength = .6, bright = .5, blend = "near", trim = "silver" },
  { name = "Crimson", hue = 354, strength = .8, bright = .45, blend = "one", trim = "gold" },
  { name = "Ember", hue = 22, strength = .85, bright = .5, blend = "near", trim = "bronze" },
  { name = "Sunken gold", hue = 44, strength = .75, bright = .5, blend = "three", trim = "gold" },
  { name = "Steel", hue = 210, strength = .18, bright = .5, blend = "classic", trim = "silver" },
}
P.BLENDS = {
  { key = "classic", name = "As painted", tip = "Buttons keep the skin's own colour." },
  { key = "one", name = "One colour", tip = "Buttons are a deeper, calmer shade of the main colour." },
  { key = "near", name = "Neighbours", turn = 38, tip = "Buttons take the colour next to the main one. Soft and warm." },
  { key = "opposite", name = "Opposite", turn = 180, tip = "Buttons take the opposite colour, so they stand out the most." },
  { key = "three", name = "Three-way", turn = 120, tip = "Buttons sit a third of the colour wheel away. Lively but balanced." },
}
P.TRIMS = {
  { key = "gold", name = "Gold", hue = 43, strength = .62 },
  { key = "bronze", name = "Bronze", hue = 24, strength = .55 },
  { key = "silver", name = "Silver", hue = 210, strength = .10 },
  { key = "match", name = "Match", strength = .45 },
}
local NAMES = { { 14, "Red" }, { 38, "Orange" }, { 66, "Gold" }, { 88, "Lime" }, { 158, "Green" }, { 196, "Teal" },
  { 248, "Blue" }, { 288, "Purple" }, { 334, "Pink" }, { 361, "Red" } }
function P.ColourName(hue, strength)
  if (strength or 1) < .12 then return "Grey" end
  for _, n in ipairs(NAMES) do if hue < n[1] then return n[2] end end
  return "Red"
end
function P.Copy(p) local c = {} for k, v in pairs(p) do c[k] = v end return c end
-- which family each role belongs to
P.FAMILY = { bg = "main", panel = "main", card = "main", head = "main", field = "main", line = "main",
  btn = "button", lineHi = "trim", accent = "trim", label = "trim", title = "trim" }
P.LUMA = { field = .035, bg = .055, panel = .085, card = .1, head = .17, line = .26, btn = .2,
  lineHi = .42, accent = .58, label = .7, title = .86 }
-- the frame picture's tint for a profile: white = as painted; else the picture leans to the profile's colour
function P.Tint(profile)
  if not profile or profile.original then return 1, 1, 1 end
  local r, g, b = P.FromHSV(profile.hue, 1, 1)
  local m = math.min(.75, (profile.strength or .7) * .7)
  local k = .7 + (profile.bright or .5) * .6
  return math.min(1, ((1 - m) + m * r) * k), math.min(1, ((1 - m) + m * g) * k), math.min(1, ((1 - m) + m * b) * k)
end
-- the layer colours of a skin's frame (tone2 = how far its second painted tone sits from the main one): main (octopus, slate) and trim (bronze), as OctoOps tints its art
function P.LayerTints(profile, tone2)
  local ar, ag, ab = P.FromHSV(profile.hue, math.min(1, (profile.strength or .7) * 1.1), math.min(1, .6 + (profile.bright or .5) * .8))
  local trim
  for _, tr in ipairs(P.TRIMS) do if tr.key == profile.trim then trim = tr end end
  trim = trim or P.TRIMS[1]
  local cr, cg, cb = P.FromHSV(trim.hue or profile.hue, trim.strength, 1)
  -- the second tone (painted teal next to the purple): the colour's neighbour, so the blend stays a blend
  local br, bg, bb = P.FromHSV(profile.hue + (tone2 or -50), math.min(1, (profile.strength or .7) * 1.1), math.min(1, .65 + (profile.bright or .5) * .8))
  return ar, ag, ab, cr, cg, cb, br, bg, bb
end
-- the palette a profile makes, from `from` (the skin's colours): every role keeps its own brightness
function P.Build(profile, from)
  local out = {}
  local k = (profile.bright or .5) / .5
  local trim
  for _, tr in ipairs(P.TRIMS) do if tr.key == profile.trim then trim = tr end end
  trim = trim or P.TRIMS[1]
  local blend
  for _, b in ipairs(P.BLENDS) do if b.key == profile.blend then blend = b end end
  blend = blend or P.BLENDS[2]
  for role, fam in pairs(P.FAMILY) do
    local c = from[role]
    if c then
      -- each role its own brightness, as OctoOps' Paint.lua (dark stays dark, glows stay bright), not the skin's
      local l = P.LUMA[role] or Luma(c[1], c[2], c[3])
      local r, g, b
      if fam == "main" then
        r, g, b = P.Shade(profile.hue, profile.strength * (role == "line" and .55 or .9), math.min(.95, l * k))
      elseif fam == "button" then
        if blend.key == "classic" then r, g, b = c[1], c[2], c[3]
        else r, g, b = P.Shade(profile.hue + (blend.turn or 0), profile.strength * (blend.key == "one" and .7 or .85), math.min(.95, l * k)) end
      else
        r, g, b = P.Shade(trim.hue or profile.hue, trim.strength, l * (trim.key == "match" and 1 or 1))
      end
      out[role] = { r, g, b }
    end
  end
  return out
end
function P.Profile()
  local p = B.Store().paint
  if type(p) == "table" and p.hue then return p end
  return P.PRESETS[1]
end
-- the skin's palette over W.C's own
function P.SkinColours()
  local X = pfUI.xmas
  local skin = X and X.SKINS and X.SKINS[X.Skin()]
  local pal = skin and skin.palette or {}
  local o = {}
  for k, v in pairs(BASE) do o[k] = pal[k] or v end
  return o
end
-- the colour a role ends with under this profile (for the shade swatches and profile cards)
function P.Colour(role, profile)
  local from = P.SkinColours()
  if profile and not profile.original then
    local built = P.Build(profile, from)
    if built[role] then return built[role][1], built[role][2], built[role][3] end
  end
  local c = from[role] or BASE[role]
  return c[1], c[2], c[3]
end

function W.ApplyPalette()
  local from = P.SkinColours()
  local profile = P.Profile()
  local built = (not profile.original) and P.Build(profile, from) or {}
  local mine = B.Store().colors
  for k in pairs(BASE) do
    local c = (type(mine) == "table" and type(mine[k]) == "table" and mine[k]) or built[k] or from[k]
    C[k][1], C[k][2], C[k][3] = c[1], c[2], c[3]
  end
  local t = C.title
  C.titleHex = string.format("|cff%02x%02x%02x", math.floor(t[1] * 255 + .5), math.floor(t[2] * 255 + .5), math.floor(t[3] * 255 + .5))
end

-- (12 Dec 2026, live colours the OctoOps way) W.Font / W.Flat / W.Fill remember what they coloured, here (weak keys).
-- A colour change walks only these, never the frame tree: walking the window's children with GetChildren/GetRegions
-- crashed the client (#132, call to address 0 under ClassicAPI.dll) on 12 Dec 2026.
local PAINTED = setmetatable({}, { __mode = "k" })
W.PAINTED = PAINTED
function W.Remember(obj, kind) if obj then PAINTED[obj] = kind end end
local SHADES = { 1, .45, .85, .7 }
-- which tables are the palette's own (W.C.bg ...): what Flat / Fill were given is checked against these
local ROLE_OF = {}
for _, role in ipairs(W.ROLES) do ROLE_OF[C[role]] = role end
function W.Recolor(list, old, new)
  local pairsList = {}
  for _, role in ipairs(W.ROLES) do
    local o, n = old[role], new[role]
    if o and n and (o[1] ~= n[1] or o[2] ~= n[2] or o[3] ~= n[3]) then
      for _, k in ipairs(SHADES) do
        table.insert(pairsList, { o[1] * k, o[2] * k, o[3] * k, n[1] * k, n[2] * k, n[3] * k })
      end
    end
  end
  if table.getn(pairsList) == 0 then return 0 end
  local n = 0
  local function Map(r, g, b)
    if type(r) ~= "number" then return end
    for _, q in ipairs(pairsList) do
      if math.abs(r - q[1]) < .006 and math.abs(g - q[2]) < .006 and math.abs(b - q[3]) < .006 then
        return q[4], q[5], q[6]
      end
    end
  end
  for obj, kind in pairs(list or PAINTED) do
    if type(kind) == "table" and ROLE_OF[kind[2]] then
      -- drawn in a palette colour: take that colour as it is now
      local c, l = kind[2], kind[3]
      if kind[1] == "flat" then
        obj:SetBackdropColor(c[1], c[2], c[3], kind[4])
        if l and ROLE_OF[l] then obj:SetBackdropBorderColor(l[1], l[2], l[3], 1) end
      else
        obj:SetVertexColor(c[1], c[2], c[3], kind[4])
      end
      n = n + 1
    elseif type(kind) == "table" then
      kind = kind[1]
    end
    if kind == "text" then
      local r, g, b, a = obj:GetTextColor()
      local nr, ng, nb = Map(r, g, b)
      if nr then obj:SetTextColor(nr, ng, nb, a) n = n + 1 end
    elseif kind == "fill" then
      local r, g, b, a = obj:GetVertexColor()
      local nr, ng, nb = Map(r, g, b)
      if nr then obj:SetVertexColor(nr, ng, nb, a) n = n + 1 end
    elseif kind == "flat" then
      local r, g, b, a = obj:GetBackdropColor()
      local nr, ng, nb = Map(r, g, b)
      if nr then obj:SetBackdropColor(nr, ng, nb, a) n = n + 1 end
      r, g, b, a = obj:GetBackdropBorderColor()
      nr, ng, nb = Map(r, g, b)
      if nr then obj:SetBackdropBorderColor(nr, ng, nb, a) n = n + 1 end
    end
  end
  return n
end

-- the palette as it is now, copied (for W.Recolor's "old")
function W.PaletteCopy()
  local o = {}
  for _, role in ipairs(W.ROLES) do local c = C[role] o[role] = { c[1], c[2], c[3] } end
  return o
end

-- apply the saved choices and repaint what we coloured with them
function W.ApplyLive()
  local old = W.PaletteCopy()
  W.ApplyPalette()
  if pfUI.xmas and pfUI.xmas.Restyle then pfUI.xmas.Restyle() end
  return W.Recolor(nil, old, C)
end
local ART = { disc = MEDIA .. "disc", tri = MEDIA .. "tri", grip = MEDIA .. "resize-bottomright" }
W.ART = ART

-- ---------------------------------------------------------------- fonts

-- Does a font file load? Tried once on a hidden font string: after a failed
-- SetFont the string keeps the font it had.
local probe, fontOK = nil, {}
function W.FontOK(path)
  if not path or path == "" then return false end
  local known = fontOK[path]
  if known ~= nil then return known end
  if not probe then
    local f = CreateFrame("Frame", nil, UIParent)
    probe = f:CreateFontString(nil, "OVERLAY")
  end
  probe:SetFont("Fonts\\FRIZQT__.TTF", 12, "")
  local base = probe:GetFont()
  probe:SetFont(path, 12, "")
  local now = probe:GetFont()
  local ok = true
  if type(base) == "string" then
    local function N(s) return string.lower(string.gsub(s or "", "/", "\\")) end
    ok = (type(now) == "string") and N(now) == N(path)
  end
  fontOK[path] = ok
  return ok
end

-- Every font a menu can offer: the game's and pfUI's fonts folder. Each is
-- shown in its own face in the menus.
W.FONTS = {
  { key = "Fonts\\FRIZQT__.TTF", label = "Friz Quadrata (game)" },
  { key = "Fonts\\ARIALN.TTF", label = "Arial Narrow (game)" },
  { key = "Fonts\\skurri.ttf", label = "Skurri (game)" },
  { key = "Fonts\\MORPHEUS.ttf", label = "Morpheus (game)" },
  { key = FONTS .. "Expressway.ttf", label = "Expressway" },
  { key = FONTS .. "MyriadPro-Cond.ttf", label = "Myriad Condensed" },
  { key = FONTS .. "Myriad-Pro.ttf", label = "Myriad Pro" },
  { key = FONTS .. "BigNoodleTitling.ttf", label = "Big Noodle Titling" },
  { key = FONTS .. "PT-Sans-Narrow-Regular.ttf", label = "PT Sans Narrow" },
  { key = FONTS .. "PT-Sans-Narrow-Bold.ttf", label = "PT Sans Narrow Bold" },
  { key = FONTS .. "FiraSansCondensed-Regular.ttf", label = "Fira Sans Condensed" },
  { key = FONTS .. "FiraSansCondensed-SemiBold.ttf", label = "Fira Sans Condensed Bold" },
  { key = FONTS .. "Roboto.ttf", label = "Roboto" },
  { key = FONTS .. "RobotoMono.ttf", label = "Roboto Mono" },
  { key = FONTS .. "Share.ttf", label = "Share" },
  { key = FONTS .. "ShareBold.ttf", label = "Share Bold" },
  { key = FONTS .. "SquadaOne.ttf", label = "Squada One" },
  { key = FONTS .. "LondrinaSolid.ttf", label = "Londrina Solid" },
  { key = FONTS .. "BalooBhaina.ttf", label = "Baloo Bhaina" },
  { key = FONTS .. "Sniglet.ttf", label = "Sniglet" },
  { key = FONTS .. "DieDieDie.ttf", label = "Die Die Die" },
  { key = FONTS .. "Continuum.ttf", label = "Continuum" },
  { key = FONTS .. "Hooge.ttf", label = "Hooge" },
  { key = FONTS .. "Homespun.ttf", label = "Homespun" },
}
for i = 1, table.getn(W.FONTS) do W.FONTS[i].font = W.FONTS[i].key end

-- The fonts that load on this install (for menus).
function W.Fonts()
  local out = {}
  for i = 1, table.getn(W.FONTS) do
    -- (trusted: shipped fonts are not loaded just to be tried - 72 of them would stall the first menu)
    if W.FONTS[i].trusted or W.FontOK(W.FONTS[i].key) then table.insert(out, W.FONTS[i]) end
  end
  return out
end

-- Fonts set by path, never by font object. The options use Roboto once it is
-- known to load; Friz Quadrata until then / if not.
W.FONT = U.FONT
local ROBOTO = FONTS .. "Roboto.ttf"
local fontChecked
-- Language (4 Nov 2026, user: translated pfUI was "just half of it"). Every text
-- Octo draws goes through W.T: an exact English text is looked up in
-- pfUI_translation[language] (env\octo_<locale>.lua add Octo's words to pfUI's
-- own table); no entry = the English text. W.seen collects what was asked for
-- (tests\run.lua with PFUI_DUMP_STRINGS=<file> writes it: the list to translate).
W.seen = {}
function W.Lang()
  local g = pfUI_config and pfUI_config.global
  local l = g and g.language
  if l and pfUI_translation and pfUI_translation[l] then return l end
  return GetLocale()
end
function W.T(s)
  if type(s) ~= "string" or s == "" then return s end
  if _G.PFUI_COLLECT then W.seen[s] = true end
  local t = pfUI_translation and pfUI_translation[W.Lang()]
  local v = t and rawget(t, s)
  if v then return v end
  return s
end

-- (27 Nov 2026, a Russian player: "66% are not translated") only text drawn through W.Font went through W.T, so
-- pfUI Octo's own windows (OctoBoards, OctoRinse, OctoLoot, the auction and mail windows, meter breakdowns...) and
-- their tooltips stayed English even where a translation exists. For any language but English the text setters of
-- every font string, button and the game tooltip look the exact English text up in the same table at login. Only
-- an exact key is replaced, so the game's own (already translated) text is never touched. English: nothing hooked.
function W.HookAll()
  if W.hooked then return end
  local lang = W.Lang()
  local t = pfUI_translation and pfUI_translation[lang]
  if lang == "enUS" or lang == "enGB" or not t then return end
  W.hooked = true
  local function Tr(s)
    if type(s) ~= "string" then return s end
    local v = rawget(t, s)
    return v or s
  end
  W.Tr = Tr
  local function Wrap(obj, name)
    local mt = obj and getmetatable(obj)
    local idx = mt and mt.__index
    if type(idx) ~= "table" or type(idx[name]) ~= "function" or idx["octo" .. name] then return end
    local raw = idx[name]
    idx["octo" .. name] = raw
    idx[name] = function(self, s, a, b, c, d, e) return raw(self, Tr(s), a, b, c, d, e) end
  end
  local probe = CreateFrame("Frame")
  Wrap(probe:CreateFontString(), "SetText")
  Wrap(CreateFrame("Button"), "SetText")
  local tips = { GameTooltip }
  for _, tip in ipairs(tips) do
    if tip then
      for _, m in ipairs({ "SetText", "AddLine" }) do
        local raw = tip[m]
        if type(raw) == "function" then tip[m] = function(self, s, a, b, c, d, e) return raw(self, Tr(s), a, b, c, d, e) end end
      end
      local dbl = tip.AddDoubleLine
      if type(dbl) == "function" then
        tip.AddDoubleLine = function(self, l, r, a, b, c, d, e, f, g) return dbl(self, Tr(l), Tr(r), a, b, c, d, e, f, g) end
      end
    end
  end
end
do
  local hookFrame = CreateFrame("Frame")
  hookFrame:RegisterEvent("PLAYER_LOGIN")
  hookFrame:SetScript("OnEvent", function() pcall(W.HookAll) end)
end

function W.UIFont()
  if not fontChecked then
    fontChecked = true
    if W.FontOK(ROBOTO) then W.FONT = ROBOTO end
  end
  -- Roboto has neither Cyrillic nor the Asian scripts: Russian uses pfUI's PT Sans,
  -- Korean / Chinese the client's own font for the game's language
  local l = W.Lang()
  if l == "ruRU" then return FONTS .. "PT-Sans-Narrow-Bold.ttf" end
  if (l == "koKR" or l == "zhCN" or l == "zhTW") and STANDARD_TEXT_FONT then return STANDARD_TEXT_FONT end
  return W.FONT
end
-- (15 Dec 2026, Ervi: "the text is just too narrow" - with the window scaled down to fit the screen its words are too
-- small to read) the text of pfUI Octo's own windows can be bigger on its own, the boxes staying as they are:
-- B.Store().textscale, 1 to 1.4. Each text keeps the size it was given (octoBase), so a change shows at once.
W.TEXT_MIN, W.TEXT_MAX = 1, 1.4
function W.TextScale()
  local s = tonumber(B.Store().textscale) or 1
  return math.max(W.TEXT_MIN, math.min(W.TEXT_MAX, s))
end
function W.SetTextScale(s)
  local old = W.TextScale()
  s = math.max(W.TEXT_MIN, math.min(W.TEXT_MAX, math.floor((tonumber(s) or 1) * 20 + .5) / 20))
  B.Store().textscale = s ~= 1 and s or nil
  if s == old then return s end
  for obj, kind in pairs(PAINTED) do
    local base = kind == "text" and obj.octoBase
    if base and obj.GetFont then
      local path, size, flags = obj:GetFont()
      -- only a text still at the size W.Font gave it (one set to its own size later is left alone)
      if path and size and math.abs(size - base * old) < .6 then obj:SetFont(path, base * s, flags or "") end
    end
  end
  return s
end
function W.Font(fs, size, r, g, b)
  fs.octoBase = size or 12
  fs:SetFont(W.UIFont(), fs.octoBase * W.TextScale(), "")
  if not fs.octoText then
    -- every text set on it is translated
    fs.octoText = true
    local raw = fs.SetText
    fs.SetText = function(self, t) return raw(self, W.T(t)) end
  end
  fs:SetShadowColor(0, 0, 0, 0.8)
  fs:SetShadowOffset(1, -1)
  if r then fs:SetTextColor(r, g, b) end
  PAINTED[fs] = "text"
  return fs
end

-- ---------------------------------------------------------------- flat parts

-- A flat panel: one colour inside, a 1 px border.
function W.Flat(f, col, alpha, line)
  -- (10 Dec 2026) whole screen pixels: at 1.5 pixels a line came out 1 wide here and 2 there (pixelsnap.lua)
  local N = pfUI.pixelsnap
  local e = N and f.GetEffectiveScale and pfUI_config.appearance.border.pixelperfect == "1" and N.Width(f:GetEffectiveScale(), true) or 1
  f.octoEdge = e
  if pfUI.edges then pfUI.edges[f] = "flat" end
  f:SetBackdrop({ bgFile = U.WHITE, edgeFile = U.WHITE, tile = false, tileSize = 0, edgeSize = e,
                  insets = { left = e, right = e, top = e, bottom = e } })
  col = col or C.panel
  line = line or C.line
  f:SetBackdropColor(col[1], col[2], col[3], alpha or 1)
  f:SetBackdropBorderColor(line[1], line[2], line[3], 1)
  -- (12 Dec 2026) the palette colours themselves are remembered (not their values): a skin swap repaints from them,
  -- so two roles that happen to share a value in one palette never stay stuck together in the next
  PAINTED[f] = { "flat", col, line, alpha or 1 }
  -- (12 Dec 2026) a skin may add to it (KeenhoofArtERROR's glowing edges, xmas-skin.lua X.EdgeGlow)
  if W.OnFlat then W.OnFlat(f, col) end
end

-- A plain colour texture.
function W.Fill(parent, col, alpha, layer)
  local t = parent:CreateTexture(nil, layer or "BACKGROUND")
  t:SetTexture(U.WHITE)
  t:SetVertexColor(col[1], col[2], col[3], alpha or 1)
  PAINTED[t] = { "fill", col, nil, alpha or 1 }
  return t
end

-- The mouse-over light on a button.
local function Hover(b, alpha)
  local hl = b:CreateTexture(nil, "HIGHLIGHT")
  hl:SetTexture(U.WHITE)
  hl:SetVertexColor(1, 1, 1, alpha or 0.07)
  hl:SetPoint("TOPLEFT", b, "TOPLEFT", 1, -1)
  hl:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -1, 1)
  return hl
end
W.Hover = Hover

-- A small triangle pointing "up", "down", "right" or "left".
local TURN = { up = 0, left = 1.5708, down = 3.1416, right = -1.5708 }
function W.Arrow(parent, size, way, col)
  local t = parent:CreateTexture(nil, "OVERLAY")
  t:SetTexture(ART.tri)
  t:SetWidth(size)
  t:SetHeight(size)
  col = col or C.dim
  t:SetVertexColor(col[1], col[2], col[3], 1)
  U.Rotate(t, TURN[way or "down"])
  return t
end
function W.Turn(t, way) U.Rotate(t, TURN[way]) end

-- Hover help: the setting's name, what it does in white.
function W.Tip(frame, title, text)
  if not title and not text then return end
  frame.tipTitle, frame.tipText = title, text
  frame:SetScript("OnEnter", function()
    GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
    if this.tipTitle then GameTooltip:AddLine(W.T(this.tipTitle)) end
    if this.tipText then GameTooltip:AddLine(W.T(this.tipText), 1, 1, 1, 1) end
    GameTooltip:Show()
  end)
  frame:SetScript("OnLeave", function() GameTooltip:Hide() end)
end

local count = 0
local function Name(kind)
  count = count + 1
  return "pfOctoOpt" .. kind .. count
end
W.Name = Name

local function Track(p, item)
  table.insert(p.items, item)
  return item
end

-- Labelled widgets are found by the window's search box.
local function Index(p, label, desc, region, button)
  if not label or not p.key then return end
  -- (found by the words on screen: the search box matches the translated text)
  table.insert(W.index, { page = p, card = p.cur, label = W.T(label), desc = W.T(desc), region = region,
    button = button })   -- (button: one of several in its row; the NEW mark goes on it, not on the whole row)
end

local function Changed()
  if B.Options then B.Options:Refresh() end
end
W.Changed = Changed

-- (22 Dec 2026, user: "all menus can use right click options on preview") every setting of a card is kept in its list
-- (card.ctls), so a right-click on a preview can show the same settings in a menu (W.PartMenu). While W.rec is a list
-- nothing is drawn: W.Ctls(build) gives the settings a builder would make.
local function Ctl(p, d)
  if W.rec then table.insert(W.rec, d) return true end
  local c = p.cur
  if c and c.title then
    c.ctls = c.ctls or {}
    table.insert(c.ctls, d)
  end
end
function W.Ctls(build)
  local was, list = W.rec, {}
  W.rec = list
  local good, err = pcall(build, {})
  W.rec = was
  if not good then error(err, 0) end
  return list
end

-- A flat button; b:SetText works (its font string is the button's).
function W.Button(parent, text, width, height, name)
  local b = CreateFrame("Button", name, parent)
  b:SetWidth(width or 120)
  b:SetHeight(height or 22)
  W.Flat(b, C.btn, 1, C.line)
  local fs = W.Font(b:CreateFontString(nil, "OVERLAY"), 11, C.text[1], C.text[2], C.text[3])
  fs:SetPoint("CENTER", b, "CENTER", 0, 0)
  b:SetFontString(fs)
  b.label = fs
  b:SetText(text)
  Hover(b)
  b:SetScript("OnMouseDown", function() this:SetBackdropBorderColor(C.accent[1], C.accent[2], C.accent[3], 1) end)
  b:SetScript("OnMouseUp", function() if not this.picked then this:SetBackdropBorderColor(C.line[1], C.line[2], C.line[3], 1) end end)
  return b
end

-- A button shown as the picked one of a row (tabs).
function W.Pick(b, on)
  b.picked = on
  local l = on and C.accent or C.line
  b:SetBackdropBorderColor(l[1], l[2], l[3], 1)
  if on then b.label:SetTextColor(1, 1, 1) else b.label:SetTextColor(C.dim[1], C.dim[2], C.dim[3]) end
  -- (the picked one is filled with the accent too: clear at a glance)
  if on then
    b:SetBackdropColor(C.accent[1] * .45, C.accent[2] * .45, C.accent[3] * .45, 1)
  else
    b:SetBackdropColor(C.btn[1], C.btn[2], C.btn[3], 1)
  end
end

-- A square tick box: blue inside when ticked.
function W.CheckBox(parent, size)
  local cb = CreateFrame("CheckButton", nil, parent)
  cb:SetWidth(size or 16)
  cb:SetHeight(size or 16)
  -- (6 Dec 2026, user's button sheet, "1 and 2") a picture tick box, empty and ticked
  -- (img\xmas\tick-off / tick-on), drawn a bit bigger than the box so the tick reads
  local big = (size or 16) * 1.5
  local off = cb:CreateTexture(nil, "ARTWORK")
  off:SetTexture(XMAS .. "tick-off")
  off:SetTexCoord(0, 1, 0, 1)
  off:SetWidth(big)
  off:SetHeight(big)
  off:SetPoint("CENTER", cb, "CENTER", 0, 0)
  cb:SetCheckedTexture(XMAS .. "tick-on")
  local t = cb:GetCheckedTexture()
  if t then
    t:ClearAllPoints()
    t:SetTexCoord(0, 1, 0, 1)
    t:SetWidth(big)
    t:SetHeight(big)
    t:SetPoint("CENTER", cb, "CENTER", 0, 0)
    t:SetDrawLayer("OVERLAY")
  end
  return cb
end

-- A slim toggle switch: a pill (disc caps and a bar) with a knob; green and
-- the knob right when on. b.Set(on) paints it.
function W.Toggle(parent)
  local b = CreateFrame("Button", nil, parent)
  b:SetWidth(32)
  b:SetHeight(16)
  local function Disc(size, layer)
    local t = b:CreateTexture(nil, layer or "ARTWORK")
    t:SetTexture(ART.disc)
    t:SetWidth(size)
    t:SetHeight(size)
    return t
  end
  local l, r = Disc(18), Disc(18)
  l:SetPoint("LEFT", b, "LEFT", -1, 0)
  r:SetPoint("RIGHT", b, "RIGHT", 1, 0)
  local m = b:CreateTexture(nil, "ARTWORK")
  m:SetTexture(U.WHITE)
  m:SetPoint("TOPLEFT", b, "TOPLEFT", 8, -1)
  m:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -8, 1)
  local knob = Disc(14, "OVERLAY")
  knob:SetVertexColor(0.95, 0.95, 0.96, 1)
  function b.Set(on)
    local col = on and C.on or C.off
    l:SetVertexColor(col[1], col[2], col[3], 1)
    r:SetVertexColor(col[1], col[2], col[3], 1)
    m:SetVertexColor(col[1], col[2], col[3], 1)
    knob:ClearAllPoints()
    if on then knob:SetPoint("RIGHT", b, "RIGHT", -1, 0) else knob:SetPoint("LEFT", b, "LEFT", 1, 0) end
    -- (6 Dec 2026, user's button sheet, "1 and 2") the switch shows as the frame's stone tick box
    l:Hide() r:Hide() m:Hide() knob:Hide()
    b.tickOff:SetShown(not on)
    b.tickOn:SetShown(on)
    b.on = on
  end
  local function Tick(file, used)
    local t = b:CreateTexture(nil, "OVERLAY")
    t:SetTexture(XMAS .. file)
    t:SetTexCoord(0, used / 64, 0, 1)
    t:SetWidth(24 * used / 64)
    t:SetHeight(24)
    t:SetPoint("RIGHT", b, "RIGHT", 0, 0)
    t.SetShown = function(self, show) if show then self:Show() else self:Hide() end end
    return t
  end
  b.tickOff, b.tickOn = Tick("tick-off", 64), Tick("tick-on", 64)
  b.Set(false)
  return b
end

-- A thin slider: grey track, the part up to the knob in blue, a round knob.
-- Call W.SliderPaint(s) after its value changes.
function W.SliderBar(parent, width, name)
  local s = CreateFrame("Slider", name, parent)
  s:SetOrientation("HORIZONTAL")
  s:SetWidth(width)
  s:SetHeight(16)
  s:EnableMouse(true)
  s:SetThumbTexture(ART.disc)
  local th = s:GetThumbTexture()
  if th then
    th:SetWidth(14)
    th:SetHeight(14)
    th:SetVertexColor(0.95, 0.95, 0.96, 1)
  end
  local track = W.Fill(s, C.off, 1, "BACKGROUND")
  track:SetHeight(4)
  track:SetPoint("LEFT", s, "LEFT", 3, 0)
  track:SetPoint("RIGHT", s, "RIGHT", -3, 0)
  s.fill = W.Fill(s, C.accent, 1, "BORDER")
  s.fill:SetHeight(4)
  s.fill:SetPoint("LEFT", s, "LEFT", 3, 0)
  s.fill:SetWidth(1)
  s.width = width
  W.FillToThumb(s)
  return s
end

-- The blue part ends at the knob: anchored to the thumb, so it follows it
-- wherever the slider's real width ends up (user, 20 Oct 2026: "the blue on
-- the bars isnt following the dragger" - a width worked out from GetWidth
-- was wrong on sliders stretched by two anchors).
function W.FillToThumb(s)
  local th = s:GetThumbTexture()
  if not th or not s.fill then return end
  s.fill:SetPoint("RIGHT", th, "CENTER", 0, 0)
  s.fillToThumb = true
end
function W.SliderPaint(s)
  local lo, hi = s:GetMinMaxValues()
  local f = 0
  if hi and lo and hi > lo then f = (s:GetValue() - lo) / (hi - lo) end
  if not s.fillToThumb then s.fill:SetWidth(math.max(1, f * (s.width - 14) + 4)) end
end

-- A flat text box. Focus is tracked (1.12 has no EditBox:HasFocus()) and
-- lights the border; eb.OnFocus(on) is called if set.
function W.EditBox(parent, width, name)
  local eb = CreateFrame("EditBox", name, parent)
  eb:SetWidth(width)
  eb:SetHeight(20)
  W.Flat(eb, C.field, 1, C.line)
  eb:SetTextInsets(6, 6, 0, 0)
  eb:SetFont(W.UIFont(), 12, "")
  eb:SetTextColor(C.text[1], C.text[2], C.text[3])
  eb:SetAutoFocus(false)
  eb:EnableMouse(true)
  eb:SetScript("OnEscapePressed", function() this:ClearFocus() end)
  eb:SetScript("OnEditFocusGained", function()
    this.typing = true
    this:SetBackdropBorderColor(C.accent[1], C.accent[2], C.accent[3], 1)
    if this.OnFocus then this.OnFocus(true) end
  end)
  eb:SetScript("OnEditFocusLost", function()
    this.typing = nil
    this:SetBackdropBorderColor(C.line[1], C.line[2], C.line[3], 1)
    if this.OnFocus then this.OnFocus(false) end
  end)
  return eb
end

-- ---------------------------------------------------------------- page and flow

-- A container is the page body or a card's inside: where its last widget is
-- (and how far right), and a left cell waiting for its right-hand neighbour.
local function Cur(p) return p.cur or p end

-- The scroll bar of a UIPanelScrollFrameTemplate made flat: no arrow buttons,
-- a thin track down the right edge and a plain thumb. Mouse wheel still scrolls.
function W.FlatScroll(sf)
  local n = sf:GetName()
  local sb = n and getglobal(n .. "ScrollBar")
  if not sb then return end
  local up, down = getglobal(n .. "ScrollBarScrollUpButton"), getglobal(n .. "ScrollBarScrollDownButton")
  if up then up:Hide() up:SetAlpha(0) end
  if down then down:Hide() down:SetAlpha(0) end
  sb:ClearAllPoints()
  sb:SetPoint("TOPLEFT", sf, "TOPRIGHT", 10, 0)
  sb:SetPoint("BOTTOMLEFT", sf, "BOTTOMRIGHT", 10, 0)
  sb:SetWidth(6)
  local track = W.Fill(sb, C.field, 1, "BACKGROUND")
  track:SetAllPoints(sb)
  sb:SetThumbTexture(U.WHITE)
  local th = sb:GetThumbTexture()
  if th then
    th:SetWidth(6)
    th:SetHeight(40)
    th:SetVertexColor(C.lineHi[1], C.lineHi[2], C.lineHi[3], 1)
  end
end

function W.Page(parent)
  local sf = CreateFrame("ScrollFrame", Name("Scroll"), parent, "UIPanelScrollFrameTemplate")
  sf:SetPoint("TOPLEFT", parent, "TOPLEFT", 8, -8)
  sf:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -24, 8)
  W.FlatScroll(sf)
  local body = CreateFrame("Frame", nil, sf)
  body:SetWidth(W.WIDTH)
  body:SetHeight(20)
  sf:SetScrollChild(body)
  sf:Hide()
  return { frame = sf, body = body, items = {}, cards = {},
           parent = body, x0 = X, y0 = 0, width = W.WIDTH - 2 * X, lastX = 0 }
end

-- A pinned strip at the top of a page (user, 22 Oct 2026: "hard lock the
-- preview window like a header and everything scrolls underneath"): it sits
-- above the page's scrolling part, which starts below it. build(p) fills it
-- with the usual widgets (they go into the strip while it runs). A title bar
-- folds it away; folded or not is kept per page (B.Store().pins).
-- lead (22 Dec 2026): { height, build } - settings above the preview that stay when it is folded away
W.PINHOW = {} -- page key -> what the mouse does on its preview (octo-options.lua)
function W.Pin(p, title, tip, build, lead)
  local sf = p.frame
  local panel = sf:GetParent()
  local pin = CreateFrame("Frame", nil, sf)
  pin.octoPinned = true
  pin:SetPoint("TOPLEFT", panel, "TOPLEFT", 8, -8)
  pin:SetWidth(W.WIDTH)
  pin:SetHeight(PIN_HEAD)
  -- (24 Nov 2026, user with EllesmereUI's nameplate page: "his preview box is ... just the frames on top rather
  -- than a big box") No label bar, no panel and no box: the sample frames stand on the page itself, a quiet
  -- "Hide preview" word at the top right and one thin line under the strip. (8 Nov - 24 Nov it was a capitals
  -- label + soft panel, with a framed box inside.)
  local head = CreateFrame("Button", nil, pin)
  local LEAD = lead and lead[1] or 0
  head:SetPoint("TOPRIGHT", pin, "TOPRIGHT", -X, -LEAD)
  head:SetWidth(130)
  head:SetHeight(PIN_HEAD)
  -- (17 Nov 2026, user: "all preview boxes should be collapsable also with easy to see collapse menu")
  local fold = CreateFrame("Button", nil, head)
  fold:SetWidth(120)
  fold:SetHeight(PIN_HEAD)
  fold:SetPoint("RIGHT", head, "RIGHT", 0, 0)
  fold.arrow = W.Arrow(fold, 7, "up", C.dim)
  fold.arrow:SetPoint("RIGHT", fold, "RIGHT", 0, 0)
  fold.t = W.Font(fold:CreateFontString(nil, "OVERLAY"), 10, C.dim[1], C.dim[2], C.dim[3])
  fold.t:SetPoint("RIGHT", fold.arrow, "LEFT", -5, 0)
  fold:SetScript("OnEnter", function() this.t:SetTextColor(C.accent[1], C.accent[2], C.accent[3]) end)
  fold:SetScript("OnLeave", function() this.t:SetTextColor(C.dim[1], C.dim[2], C.dim[3]) end)
  pin.fold = fold
  W.Tip(fold, title, (tip and (tip .. "\n\n") or "") .. "Stays here while the page scrolls. Click to fold it away.")
  local tipEnter, tipLeave = fold:GetScript("OnEnter"), fold:GetScript("OnLeave")
  fold:SetScript("OnEnter", function() this.t:SetTextColor(C.accent[1], C.accent[2], C.accent[3]) tipEnter() end)
  fold:SetScript("OnLeave", function() this.t:SetTextColor(C.dim[1], C.dim[2], C.dim[3]) tipLeave() end)
  -- the one thin line under the strip
  local rule = W.Fill(pin, C.cardLine, 1, "ARTWORK")
  rule:SetHeight(1)
  rule:SetPoint("BOTTOMLEFT", pin, "BOTTOMLEFT", X, 0)
  rule:SetPoint("BOTTOMRIGHT", pin, "BOTTOMRIGHT", -X, 0)
  local inner = CreateFrame("Frame", nil, pin)
  -- (22 Dec 2026, user: "Square up all pages") the strip starts and ends where the cards under it do
  inner:SetPoint("TOPLEFT", pin, "TOPLEFT", X, -PIN_HEAD + 4 - LEAD)
  inner:SetWidth(W.PW)
  inner:SetHeight(1)
  -- the widgets go into the strip while build runs; inPin: boxes there draw no frame of their own
  local c = { parent = inner, x0 = 0, y0 = 0, lastX = 0, width = W.PW, inPin = true }
  local was = p.cur
  if lead then
    local top = CreateFrame("Frame", nil, pin)
    top:SetPoint("TOPLEFT", pin, "TOPLEFT", X, 0)
    top:SetWidth(W.PW)
    top:SetHeight(LEAD)
    p.cur = { parent = top, x0 = 0, y0 = 0, lastX = 0, width = W.PW, inPin = true }
    lead[2](p)
  end
  p.cur = c
  p.howDone = nil
  build(p)
  if W.HowTo and not p.howDone and p.key then W.HowTo(p, W.Row(p, 26, 0, 4), W.PINHOW[p.key] or "Right-click: its options") end
  -- a right-click where nothing else takes it: every setting of the page
  inner:EnableMouse(true)
  inner:SetScript("OnMouseUp", function() if arg1 == "RightButton" and p.key then W.PartMenu(p.key) end end)
  p.cur = was
  local key = p.key or title
  local function Store() local s = B.Store() s.pins = s.pins or {} return s.pins end
  local function Layout()
    local open = not Store()[key]
    local h = LEAD + PIN_HEAD
    if open then
      inner:Show()
      local top, bottom = inner:GetTop(), c.last and c.last:GetBottom()
      local content = (top and bottom) and (top - bottom) or (pin.contentH or 200)
      pin.contentH = content
      h = LEAD + PIN_HEAD - 4 + content + 10
      W.Turn(fold.arrow, "up")
      fold.t:SetText("Hide " .. string.lower(title))
    else
      inner:Hide()
      W.Turn(fold.arrow, "down")
      fold.t:SetText("Show " .. string.lower(title))
    end
    pin:SetHeight(h)
    -- (4 Dec 2026, user with the nameplate page: "look how small the options are at the bottom ... stop this on all
    -- pages ... all options should be easily seen") a strip taller than ~45% of the page no longer stays put: it
    -- scrolls away with the options (wrap = a scroll child holding the strip, then the page body), so the options
    -- get the whole height. Short strips stay pinned as before.
    local ph = panel.GetHeight and panel:GetHeight() or 0
    local tall = open and ph > 0 and h > ph * .45
    -- (6 Dec 2026, user: "it is glitching when i scroll") only when the options under it fill the window: with a short
    -- page (cards folded) the page could not scroll past the strip, and the snap below bounced top <-> bottom
    local bh = p.body and p.body.GetHeight and p.body:GetHeight() or 0
    if tall and bh < ph - 16 then tall = false end
    -- (6 Dec 2026, user: "You cant scroll down and keep the preview") the preview stays put on every page again; only
    -- the options scroll under it (fold it with "Hide preview" for more room). The scroll-away code stays for later.
    tall = false
    pin.wasTall = tall
    sf:ClearAllPoints()
    if tall then
      if not pin.wrap then
        local wrap = CreateFrame("Frame", nil, sf)
        wrap:SetWidth(W.WIDTH)
        wrap:SetHeight(20)
        pin.wrap = wrap
        local body = p.body
        local function Fit()
          if pin.inWrap and body then wrap:SetHeight((pin:GetHeight() or 0) + 6 + (body:GetHeight() or 0)) end
          if sf.UpdateScrollChildRect then sf:UpdateScrollChildRect() end
        end
        pin.Fit = Fit
        if body and body.SetScript then
          local old = body:GetScript("OnSizeChanged")
          body:SetScript("OnSizeChanged", function() if old then old() end Fit() end)
        end
      end
      local wrap, body = pin.wrap, p.body
      -- (4 Dec 2026, user on the Tooltip page, twice: "DARK STILL") previews drawn inside the scroll frame come out
      -- dimmed in the 1.12 client. So the strip itself never goes into it: an empty spacer of its height scrolls in
      -- its place, the strip (a child of the page panel, outside the scroll frame) sits on the spacer while the page
      -- is at the top and hides once it scrolls (pin.watch below), so it never draws over the window's header.
      if not pin.spacer then
        pin.spacer = CreateFrame("Frame", nil, wrap)
        pin.spacer:SetWidth(W.WIDTH)
        pin.spacer:SetPoint("TOPLEFT", wrap, "TOPLEFT", 0, 0)
        local watch = CreateFrame("Frame", nil, sf)
        pin.watch = watch
        local function Want()
          if not pin.inWrap then return true end
          return (sf.GetVerticalScroll and sf:GetVerticalScroll() or 0) <= .5
        end
        -- (6 Dec 2026, user: "when i scroll down ... it blanks the top STOP THIS HAPPENING ANYWHERE") the strip hides
        -- as soon as the page leaves the top, so a scroll that stopped inside its spacer showed an empty band. Never
        -- rest there: scrolling down from the top jumps past the spacer, scrolling up into it goes back to the top.
        local last = 0
        watch:SetScript("OnUpdate", function()
          if pin.inWrap and sf.GetVerticalScroll and sf.SetVerticalScroll then
            local s = sf:GetVerticalScroll() or 0
            local past = (pin.spacer:GetHeight() or 0) + 6
            local max = sf.GetVerticalScrollRange and sf:GetVerticalScrollRange() or past
            local stop = math.min(past, max)
            if s > .5 and s < stop - .5 then
              local to = (s > last) and stop or 0
              local sb = sf.GetName and sf:GetName() and getglobal(sf:GetName() .. "ScrollBar")
              if sb and sb.SetValue then sb:SetValue(to) else sf:SetVerticalScroll(to) end
              s = to
            end
            last = s
          end
          local want = Want()
          if want and not pin:IsShown() then pin:Show() elseif not want and pin:IsShown() then pin:Hide() end
        end)
        -- another page: the strip (no longer under the scroll frame) goes with it
        watch:SetScript("OnHide", function() if pin.inWrap then pin:Hide() end end)
        watch:SetScript("OnShow", function() if Want() then pin:Show() end end)
      end
      pin.spacer:SetHeight(h)
      if pin:GetParent() ~= panel then
        pin:SetParent(panel)
        -- (1.12: a frame moved from one parent to another shows again only after Hide + Show)
        pin:Hide()
        pin:Show()
      end
      pin:ClearAllPoints()
      pin:SetPoint("TOPLEFT", pin.spacer, "TOPLEFT", 0, 0)
      if body then
        body:SetParent(wrap)
        body:ClearAllPoints()
        body:SetPoint("TOPLEFT", wrap, "TOPLEFT", 0, -h - 6)
      end
      pin.inWrap = true
      sf:SetScrollChild(wrap)
      sf:SetPoint("TOPLEFT", panel, "TOPLEFT", 8, -8)
    else
      if pin.inWrap then
        pin.inWrap = nil
        if pin:GetParent() ~= sf then
          pin:SetParent(sf)
          pin:Hide()
        end
        pin:Show()
        pin:ClearAllPoints()
        pin:SetPoint("TOPLEFT", panel, "TOPLEFT", 8, -8)
        if p.body then p.body:SetParent(sf) sf:SetScrollChild(p.body) end
        pin.inWrap = nil
      end
      -- the scrolling part starts under the strip
      sf:SetPoint("TOPLEFT", panel, "TOPLEFT", 8, -8 - h - 6)
    end
    sf:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -24, 8)
    if pin.inWrap and pin.Fit then pin.Fit() end
  end
  fold:SetScript("OnClick", function()
    Store()[key] = not Store()[key] or nil
    Layout()
  end)
  -- measured once it is drawn (sizes come a frame late), and on every show
  pin:SetScript("OnShow", function() this.measure = 2 end)
  pin:SetScript("OnUpdate", function()
    if not this.measure then return end
    this.measure = this.measure - 1
    if this.measure <= 0 then this.measure = nil end
    Layout()
  end)
  pin.measure = 2
  -- (6 Dec 2026, user: "glitching when i scroll where my mouse is") the wheel over the strip's empty parts scrolls the
  -- page like everywhere else (the strip lies outside the scroll frame); its own lists / zoom keep their wheel
  if pin.EnableMouseWheel then
    pin:EnableMouseWheel(true)
    pin:SetScript("OnMouseWheel", function()
      local f = sf:GetScript("OnMouseWheel")
      if not f then return end
      local old = _G.this
      _G.this = sf
      f()
      _G.this = old
    end)
  end
  -- (6 Dec 2026) a card opening or folding changes the page's height: lay out again when that decides scroll-away
  -- vs pinned (Layout reads the body's height)
  local body = p.body
  if body and body.SetScript and body.GetScript then
    local old = body:GetScript("OnSizeChanged")
    body:SetScript("OnSizeChanged", function()
      if old then old() end
      local ph = panel.GetHeight and panel:GetHeight() or 0
      local want = not Store()[key] and ph > 0 and (pin:GetHeight() or 0) > ph * .45 and (body:GetHeight() or 0) >= ph - 16
      if (want and true or false) ~= (pin.wasTall and true or false) then pin.measure = 1 end
    end)
  end
  Layout()
  p.pin = pin
  return pin
end

-- Anchors a region on a new line of container c, x from its left edge.
-- (octo) a little extra room between every row of the options. It had a
-- slider once; rebuilding every page as it moved was buggy (user, 22 Oct
-- 2026: "maybe we dont need this just make sure everything is tidy").
local SPACE = 3

local function Put(c, region, x, gap)
  x = x or 0
  region:ClearAllPoints()
  if c.last then
    region:SetPoint("TOPLEFT", c.last, "BOTTOMLEFT", x - c.lastX, -((gap or 4) + SPACE))
  else
    region:SetPoint("TOPLEFT", c.parent, "TOPLEFT", c.x0 + x, -(c.y0 + (gap or 4) + SPACE))
  end
  c.last, c.lastX, c.half = region, x, nil
  return region
end

-- every other line of settings a little lighter, so the eye keeps to its line
local function Stripe(c, cell, new)
  if new then c.odd = not c.odd end
  if cell.wash then cell.wash:SetAlpha(c.odd and .05 or .02) end
end

-- A cell of the grid: left on a new line, or right of the cells waiting there. The tallest carries the line on.
local function PutHalf(c, cell, gap)
  local left = c.half
  -- (24 Nov 2026) a "..." panel holds one column
  if c.single or not left then
    Put(c, cell, 0, gap)
    Stripe(c, cell, true)
    if not c.single and c.width >= COL2 + HALF then c.half, c.col = cell, 1 end
    return cell
  end
  cell:ClearAllPoints()
  cell:SetPoint("TOPLEFT", left, "TOPLEFT", COL2 * c.col, 0)
  Stripe(c, cell)
  if cell:GetHeight() > c.last:GetHeight() then c.last, c.lastX = cell, COL2 * c.col end
  c.col = c.col + 1
  if c.col >= COLS or COL2 * c.col + HALF > c.width + 1 then c.half = nil end
  return cell
end

-- A cell frame in the current container; half width unless full.
local function Cell(p, h, full)
  local c = Cur(p)
  local f = CreateFrame("Frame", nil, c.parent)
  -- (3 Dec 2026) a column narrower than half a card (the nameplate preview's side columns) fills its own width
  f:SetWidth((full or c.width < HALF) and c.width or HALF)
  f:SetHeight(h)
  return f, c
end

-- Anchors a region on its own line (indent from the left).
function W.Place(p, region, indent, gap)
  return Put(Cur(p), region, indent, gap)
end

-- A blank row of a fixed height for custom controls; children go relative to it.
function W.Row(p, h, indent, gap)
  local c = Cur(p)
  local r = CreateFrame("Frame", nil, c.parent)
  r:SetWidth(c.width - (indent or 0))
  r:SetHeight(h)
  return Put(c, r, indent, gap)
end

-- Open cards are measured one frame after drawing, the page the frame after
-- (its height depends on the cards'). p.after runs once everything is placed.
-- (12 Dec 2026, user screenshot: Art's raid mark pictures ran under the next cards and the page would not scroll -
-- "does this on multiple pages") a grid that lays itself out once it knows its width grows AFTER the card was
-- measured. While a page shows, its open cards are checked four times a second and measured again when one grew.
local function Watch(p)
  if p.sizeWatch or not p.body then return end
  local w = CreateFrame("Frame", nil, p.body)
  w:SetWidth(1) w:SetHeight(1)
  w:SetPoint("TOPLEFT", p.body, "TOPLEFT", 0, 0)
  w:SetScript("OnUpdate", function()
    if (this.at or 0) > GetTime() then return end
    this.at = GetTime() + .25
    for i = 1, table.getn(p.cards) do
      local c = p.cards[i]
      if c.h and c.last and not c.shid and c.card:IsVisible() and W.IsOpen(c) then
        local top, bottom = c.parent:GetTop(), c.last:GetBottom()
        if top and bottom and math.abs((top - bottom) - c.h) > 1 then
          W.Measure(p)
          return
        end
      end
    end
  end)
  p.sizeWatch = w
end
W.WatchSizes = Watch

function W.Measure(p, tries)
  if not p.body then return end
  Watch(p)
  p.body:SetScript("OnUpdate", function()
    this:SetScript("OnUpdate", nil)
    local unknown
    for i = 1, table.getn(p.cards) do
      local c = p.cards[i]
      if c.last and W.IsOpen(c) and not c.shid then
        local top, bottom = c.parent:GetTop(), c.last:GetBottom()
        if top and bottom then
          c.h = math.max(1, top - bottom)
          c.parent:SetHeight(c.h)
          c.card:SetHeight(CARD_TOP + c.h + 10)
        else
          unknown = true
        end
      end
    end
    -- (octo) positions not known yet: try again on the next frames, so no
    -- card keeps its folded height while its options show (overlapping)
    if unknown and (tries or 0) < 10 then
      W.Measure(p, (tries or 0) + 1)
      return
    end
    this:SetScript("OnUpdate", function()
      this:SetScript("OnUpdate", nil)
      local top, bottom = this:GetTop(), p.last and p.last:GetBottom()
      if top and bottom then
        this:SetHeight(math.max(20, top - bottom + 18))
        p.frame:UpdateScrollChildRect()
      end
      if pfUI.pixelsnap then pfUI.pixelsnap.Lines(p.body) end
      if p.after then
        local fn = p.after
        p.after = nil
        fn()
      end
    end)
  end)
end

function W.Done(p)
  p.cur = nil
  W.Measure(p)
end

function W.Refresh(p)
  for i = 1, table.getn(p.items) do p.items[i].Refresh() end
  W.Measure(p)
end

function W.CloseMenus()
  for i = 1, table.getn(W.menus) do W.menus[i]:Hide() end
end

function W.Space(p, h)
  if W.rec then return end
  W.Row(p, h or 6, 0, 0)
end

-- (3 Dec 2026) A scrolling column of options beside a preview (nameplates, unit frames): Show(key) builds key's
-- options the first time (build(p, key) with the widgets going into the column) and shows them; other keys' hide.
-- Narrow columns: the rows fill the column's width (Cell / Check / Slider / Dropdown read c.width < HALF).
W.sideN = 0
function W.SideColumn(p, parent, x, width, height, build)
  W.sideN = W.sideN + 1
  local sf = CreateFrame("ScrollFrame", "pfOctoSide" .. W.sideN, parent, "UIPanelScrollFrameTemplate")
  sf:SetPoint("TOPLEFT", parent, "TOPLEFT", x, 0)
  sf:SetWidth(width - 12)
  sf:SetHeight(height)
  W.FlatScroll(sf)
  local col = { sf = sf, bodies = {} }
  function col.Show(key)
    local b = col.bodies[key]
    if not b then
      b = CreateFrame("Frame", nil, sf)
      b:SetWidth(width - 14)
      b:SetHeight(10)
      local c = { parent = b, x0 = 0, y0 = 0, lastX = 0, width = width - 16, single = true, inPin = true }
      local was, n0 = p.cur, table.getn(p.items or {})
      p.cur = c
      build(p, key)
      p.cur = was
      b.c = c
      col.bodies[key] = b
      -- the new rows read their settings once
      for i = n0 + 1, table.getn(p.items or {}) do pcall(p.items[i].Refresh) end
    end
    for k, o in pairs(col.bodies) do if k ~= key then o:Hide() end end
    b:Show()
    sf:SetScrollChild(b)
    sf:SetVerticalScroll(0)
    col.cur, col.key = b, key
  end
  -- the column's height follows what is in it (sizes come a frame late); a few times a second is plenty
  sf:SetScript("OnUpdate", function()
    if (this.at or 0) > GetTime() then return end
    this.at = GetTime() + .2
    local b = col.cur
    local last = b and b.c.last
    if not last then return end
    local t, bt = b:GetTop(), last:GetBottom()
    if t and bt then
      local hh = math.max(10, t - bt + 8)
      if math.abs((b:GetHeight() or 0) - hh) > 1 then
        b:SetHeight(hh)
        this:UpdateScrollChildRect()
      end
    end
  end)
  return col
end

-- A small accent heading with a line after it, for a side column.
function W.SideHead(p, text)
  if W.rec then table.insert(W.rec, { kind = "head", label = text }) return end
  local r = W.Row(p, 20, 0, 8)
  local fs = W.Font(r:CreateFontString(nil, "OVERLAY"), 11, C.accent[1], C.accent[2], C.accent[3])
  fs:SetPoint("LEFT", r, "LEFT", 4, 0)
  fs:SetText(string.upper(text))
  local ln = W.Fill(r, C.accent, .35, "ARTWORK")
  ln:SetHeight(1)
  ln:SetPoint("LEFT", fs, "RIGHT", 6, 0)
  ln:SetPoint("RIGHT", r, "RIGHT", -4, 0)
  return r
end

-- An empty framed box for a preview; the caller fills it.
function W.Box(p, h)
  local c = Cur(p)
  local f = CreateFrame("Frame", nil, c.parent)
  f:SetWidth(c.width)
  f:SetHeight(h)
  -- (24 Nov 2026) in a pinned preview the samples stand on the page: no fill, no frame
  if not c.inPin then W.Flat(f, C.field, 0.9, C.line) end
  return Put(c, f, 0, 6)
end

-- ---------------------------------------------------------------- switches

-- An ON / OFF toggle with its word beside it (green ON, grey OFF).
function W.Switch(parent, get, set, tip)
  local f = CreateFrame("Frame", nil, parent)
  f:SetWidth(64)
  f:SetHeight(18)
  local tg = W.Toggle(f)
  tg:SetPoint("RIGHT", f, "RIGHT", 0, 0)
  local word = W.Font(f:CreateFontString(nil, "OVERLAY"), 11)
  word:SetPoint("RIGHT", tg, "LEFT", -6, 0)
  function f.Refresh()
    local on = get() and true or false
    tg.Set(on)
    word:SetText(on and "ON" or "OFF")
    if on then word:SetTextColor(C.on[1] + 0.15, C.on[2] + 0.15, C.on[3] + 0.15) else word:SetTextColor(C.dim[1], C.dim[2], C.dim[3]) end
  end
  tg:SetScript("OnClick", function()
    set(not get())
    f.Refresh()
    Changed()
  end)
  W.Tip(tg, "On / off", tip)
  f.toggle = tg
  return f
end

-- Switches: { { label, get, set, tip }, ... } (8 Nov 2026, user: "every page
-- should be inline and match the look") - the shared rows, label left and an
-- on / off pill right, two to a line; it was a line of small tick boxes.
-- Returns the last row.
function W.Toggles(p, list)
  local last
  for i = 1, table.getn(list) do
    local d = list[i]
    local cb = W.Check(p, d[1], d[4], d[2], d[3])
    last = cb and cb:GetParent() or last
  end
  return last
end

-- ---------------------------------------------------------------- text

-- Page title with a thin line under it. o (all optional):
--   text  = the one-line summary under it
--   about = the long explanation, shown when hovering "How it works"
--   on    = { get, set, tip } - the feature's ON / OFF switch, top right
--   extra = { { label, get, set, tip }, ... } - tick boxes under the summary
-- ---------------------------------------------------------------- What / Why / How (12 Dec 2026)
-- User: "TIDY THIS MENU ALL OF THEM ... EXPLAIN WHAT AND WHY AND HOW" - every page opens with three short lines: what
-- the page changes, why you would, how to do it. One place for all of them; tests\run.lua checks every page has one.
-- (21 Dec 2026, user: "simple and clean ... less cluttered") the lines are in the "How it works" tip now and the box is
-- off until it is asked for (B.Store().guides, Settings > Options window).
W.GUIDE = {
  home = { "The first page: your setup at a glance.", "Quick fixes and the things most people want first.", "Click a box to go to its page." },
  stgeneral = { "UI scale, profiles and the options window's look.", "Make UpsiUI fit your screen and keep a setup per character.", "Pick a scale, then save or load a profile." },
  stlook = { "The options window's skin and colours.", "Make the window look the way you like.", "Pick a skin, then a colour profile." },
  sttext = { "Every font and text size UpsiUI draws.", "Bigger, clearer or matching letters everywhere.", "Pick a place, then its font, style and size." },
  stperf = { "Settings that make the game run smoother.", "More frames per second and no stutters in fights.", "Press \"Set up everything for my PC\", or pick what slows you." },
  straid = { "Lighter graphics and memory rules for raids only.", "Big raids are where the game slows down most.", "Use the recommended raid settings; they switch on when you join a raid." },
  stdperf = { "DucielPerf, the speed DLL, and its switches.", "It makes the game itself faster.", "Open its window and leave the recommended parts on." },
  weirdutils = { "World markers, a marker bar and log writing.", "Mark spots on the ground for your raid.", "Use the buttons, or show the marker bar." },
  stnampower = { "nampower: spell queueing and safety switches.", "Spells go off sooner, with fewer missed key presses.", "Leave Spell queue on; change the rest only if you need to." },
  stunitxp = { "UnitXP: range and line-of-sight data.", "Range fades and distance numbers need it.", "Install it with the Octo Installer if it is missing." },
  stdlls = { "Which game DLLs you have and their versions.", "Old DLLs cause crashes and missing features.", "If one is old, run the Octo Installer." },
  themes = { "One look for every module at once: ready-made, your own, or shared.", "Change the whole UI in one click instead of page by page, and go back just as fast.", "Pick a ready-made theme, or save your look and press Share." },
  addonskin = { "Other add-ons' windows in UpsiUI's look.", "One look across your whole screen, without writing a skin.", "Press Pick a window and point at it." },
  stmovers = { "Move, fade and size any game frame.", "Put every frame exactly where you want it.", "Open layout mode, then drag the boxes." },
  blizzui = { "Each part of the UI: UpsiUI's or the game's own.", "Keep a Blizzard part you like, or go all UpsiUI.", "Flip a part's switch; it changes at once." },
  layouts = { "Different setups for the open world, raids and PvP.", "Meters, spells and gear change with where you are.", "Set each layout up, then pick when it switches." },
  artmarks = { "The look of the eight raid marks, everywhere.", "Clearer or nicer marks for you and your raid.", "Click a look, /reload; restart the game for marks over heads." },
  art = { "Elite crests, built-in media and button backgrounds.", "Pictures that make frames and buttons your own.", "Click a picture to use it." },
  artoverview = { "Every picture UpsiUI has, in one list.", "See what is there before you pick.", "Click one to go to where it is used." },
  ufframes = { "Your unit frames: player, target, party, raid and more.", "See health, power and buffs the way you like.", "Pick a frame at the top, then change it beside the preview." },
  ufclick = { "Spells cast by clicking a unit frame.", "Heal or dispel with one click, no targeting.", "Click a box, pick a spell and rank, then switch on the frames." },
  ufcastbar = { "The cast bars of you, your target and your focus.", "See what is being cast and when to interrupt.", "Pick a cast bar, then its size and text." },
  ufpower = { "Your mana, rage or energy as a bar of its own.", "Keep it in the middle of your screen, near your spells.", "Turn it on, then move it in Move Frames." },
  sharedscreens = { "Screens other players made, as pictures.", "New ones show up right away, no update needed.", "Click one to use it. Your own screen is saved first." },
  readylayouts = { "Finished layouts for your class, one per spec.", "A clean screen in one click; your own layout is kept.", "Pick a picture, then Use this layout. Your screen is saved first." },
  foreverlayouts = { "Finished layouts in the style of Forever: one per class, nine for all.", "A screen unlike any other in one click; your buttons and settings stay.", "Pick a picture, then Use this layout. Your layout is saved first." },
  foreverclassic = { "The old round portraits in Forever's calm order.", "The game you know, tidied up.", "Pick a picture, then Use this layout. Your layout is saved first." },
  classiclayouts = { "Round portraits, gryphons and gold, in twelve arrangements.", "The look of 2004 with everything UpsiUI can do.", "Pick a picture, then Use this layout. Your layout is saved first." },
  ufrange = { "A distance box near your target.", "Know when you are in range to cast or hit.", "Turn it on, then pick what it shows." },
  npgeneral = { "How nameplates look: size, names and health.", "Read every enemy at a glance in a fight.", "Set Width, Height and Raise plates by first; the rest is under More." },
  npthreat = { "Nameplate colours from threat.", "See at once who a mob is attacking.", "Pick your role; the colours follow." },
  nptarget = { "Your target's plate, range fading and cast bars.", "Find your target and its casts in a crowd.", "Pick a target marker, then the cast bar look." },
  npauras = { "Buffs and debuffs on nameplates.", "Track your DoTs and enemy buffs on the mob itself.", "Pick what shows, then the icon size." },
  npquest = { "Quest marks, crests and rules on nameplates.", "Spot quest mobs, rares and bosses.", "Turn on the marks you want." },
  npcombo = { "Combo points on the target's plate or a bar.", "Keep your eyes on the mob, not the frames.", "Pick a look and where they sit." },
  abgeneral = { "The look and behaviour of all action bars.", "One clean style for every button.", "Pick a look; then the behaviour switches." },
  abbars = { "Each bar's buttons, size and when it shows.", "Only the bars you use, where you want them.", "Pick a bar, then its layout and visibility." },
  abbuttons = { "Every button effect: borders, cooldowns, glows.", "See cooldowns and procs without looking hard.", "Pick a tab under the sample button." },
  abpaging = { "When the main bar flips to another page.", "More spells on the same keys.", "Pick a modifier key or a stance." },
  abgryphons = { "The pictures at the ends of the main bar.", "Decoration only.", "Pick a picture and its size." },
  cdmbars = { "Bars of your cooldown icons.", "See what is ready without watching the action bars.", "Make a bar, then add spells to it." },
  stbars = { "Swing timer bars for you and your target.", "Time attacks, Slam and Auto Shot.", "Turn on the bars you need, then size them." },
  gcdbar = { "A thin bar for the global cooldown.", "Know exactly when your next spell can go.", "Turn it on beside your cast bar." },
  chdesign = { "The chat's layout and frame.", "A tidy chat that matches the UI.", "Pick a layout, then a frame." },
  chpanels = { "The info strips under the chat.", "Clock, fps, bags and more at a glance.", "Pick what each slot shows." },
  chwindows = { "Chat windows, tabs and fading.", "Keep chat readable and out of the way.", "Pick a look, then size the windows." },
  chmessages = { "Timestamps, names and highlights in chat.", "Find what matters in a busy chat.", "Turn on the parts you want." },
  chwhispers = { "Whisper windows of their own.", "Never miss a whisper in a busy chat.", "Pick where whispers go." },
  chadverts = { "Group and trade adverts, sorted.", "Find a group without watching chat.", "Turn it on, then pick your role." },
  chraid = { "A raid-only chat window.", "Raid calls without the rest of chat.", "Turn on when it opens." },
  chinput = { "The typing box, bubbles and invites.", "Small chat comforts.", "Change what you like." },
  mmmap = { "The minimap's shape, size, border and glow.", "A map that fits the UI.", "Pick a look, then its size." },
  mmparts = { "The buttons and text round the minimap.", "Keep what you use, hide the rest.", "Pick each part's place." },
  bfbuffs = { "Your buffs and debuffs at the top right.", "See what is running and what is about to fall off.", "Set the size and how many per row." },
  tttips = { "What tooltips show and where.", "More useful info on players, mobs and items.", "Pick Plain, Neat or Everything, then fine-tune." },
  rinsegeneral = { "OctoRinse: debuffs you can cure, on one bar.", "Cure fast in raids and dungeons.", "Pick where it runs and its look." },
  rinsebosses = { "Which debuffs to cure on each boss.", "Cure what matters, skip the rest.", "Pick a boss, then tick its debuffs." },
  rinseeverywhere = { "Debuffs hidden or cured first everywhere.", "Less noise on the bar.", "Add a debuff to a list." },
  rinseplayers = { "Players to cure first or never.", "Look after tanks and healers first.", "Add a player or group." },
  dotgeneral = { "OctoDoTs: your DoTs on every enemy.", "Keep DoTs up on many targets.", "Pick what each bar shows." },
  dottarget = { "A bar of your spells on your target.", "See what is missing on the target at once.", "Add the spells you track." },
  dotraid = { "Raid debuffs shown on the bars.", "Check sunders, curses and vulnerability.", "Tick the debuffs to show." },
  dotclass = { "Class debuffs shown on the bars.", "Track crowd control and class debuffs.", "Tick the spells to show." },
  dotdisplay = { "OctoDoTs' size, layout and text.", "Make the window fit your screen.", "Set scale, sizes and columns." },
  dotfilter = { "Which enemies get a bar.", "Only the mobs that matter.", "Tick the filters." },
  dotprofiles = { "Saved OctoDoTs setups.", "Switch setups per character or role.", "Save, load or share a profile." },
  totembars = { "OctoTotems: your totem buttons.", "Drop the right totems fast.", "Set the bars, then each element." },
  totemsets = { "Totem sets to drop in one press.", "Swap totems for each fight.", "Make a set, then pick its totems." },
  totemalerts = { "Totem timers, alerts and reminders.", "Know when a totem runs out or dies.", "Pick the alerts and how they show." },
  totemheal = { "Smart healing wave choices.", "Heal efficiently.", "Set the health levels." },
  bulwark = { "The Earthen Bulwark bar.", "See the shield's strength.", "Turn it on and size it." },
  mtwindows = { "Meter windows: damage, healing, threat.", "See how you and your group are doing.", "Pick a look, then what a window shows." },
  mtdata = { "How the meters count.", "Accurate numbers, merged pets, trash.", "Leave the defaults unless you need more." },
  thwindow = { "The threat window.", "Stop pulling aggro.", "Turn it on and pick its lines." },
  mtthreat = { "Threat label and warnings.", "A shout before you pull.", "Set your cap and the popup." },
  ctgeneral = { "Combat text: where your numbers go and their look.", "Clear damage and healing numbers.", "Follow steps 1 to 4." },
  ctareas = { "How scrolling text moves.", "Numbers that are easy to follow.", "Pick a movement and look." },
  ctplates = { "Combat text on nameplates.", "See damage on the mob you hit.", "Turn it on, then pick the movement." },
  ctevents = { "Which messages and sounds show.", "Only the numbers you care about.", "Tick the messages you want." },
  ctfilters = { "Filters and wording for combat text.", "Less clutter.", "Hide small hits and spam." },
  consumes = { "Lists of consumables to keep on you.", "Never run out in a raid.", "Make a list, add items." },
  consumesbar = { "The consumables bar and warnings.", "A reminder when something runs low.", "Set when it warns." },
  bigwigs = { "BigWigs boss warnings.", "Know what a boss does next.", "Install BigWigs to use it." },
  bigwigsboss = { "BigWigs boss modules.", "Turn modules on per raid.", "Install BigWigs to use it." },
  bigwigsextra = { "BigWigs extras.", "More raid helpers.", "Install BigWigs to use it." },
  bagsocto = { "Your bags and bank window.", "Find items fast.", "Set columns and what it shows." },
  bagcats = { "Item categories in the bags.", "Sort bags by kind.", "Make or edit a category." },
  auction = { "The auction house window and prices.", "Sell and buy faster.", "Set undercut and the window." },
  mail = { "The mailbox: collect all and send.", "Empty the mail in one click.", "Set what is kept." },
  gearsets = { "ItemRack gear sets.", "Swap gear in one click.", "Make a set, give it a key." },
  gearslots = { "Buttons for your gear slots.", "Quick trinket and weapon swaps.", "Show them and set their size." },
  gearevents = { "Gear that swaps by itself.", "Mount, swim or raid gear on cue.", "Pick a set for each event." },
  gearqueue = { "Trinkets that rotate by themselves.", "Use every trinket on cooldown.", "Order your trinkets." },
  gearspecs = { "Talent spec switching.", "Change specs with one click.", "Save a spec." },
  talentplan = { "Planned talents.", "Level up with the right build.", "Paste a build." },
  lzrolls = { "OctoLazy: automatic loot rolls.", "No more roll popups for junk.", "Add Need, Greed or Pass rules." },
  lzgroup = { "Auto-accept invites, summons and resses.", "Fewer popups.", "Tick what is accepted." },
  lzbg = { "Battleground queue helpers.", "Enter and leave by itself.", "Tick what happens." },
  lznpc = { "Skip NPC chatter and quest clicks.", "Faster questing.", "Tick what is skipped." },
  lzmore = { "Bag, chat and camera helpers.", "Small time savers.", "Tick what you want." },
  qolgeneral = { "Small helpers: quiver, vendor, map, auto attack.", "Save clicks every day.", "Tick the helpers you want." },
  qolraid = { "The raid tools window.", "Marks, ready check and pulls in one place.", "Show it and move it." },
  qolshots = { "Automatic screenshots.", "Keep your big moments.", "Tick when one is taken." },
  enchwork = { "People in chat who want an enchant you know.", "Find work without reading every line.", "Open your Enchanting window once, then turn it on." },
  idtimer = { "Raid and dungeon lockout timers.", "Know when you can go again.", "Open it with /idt." },
  octoshare = { "Shared data with the realm bots.", "Better prices and times for everyone.", "Tick what is shared." },
  arcade = { "Minigames for flights.", "Something to do while you fly.", "Pick when it opens." },
  qolcursor = { "A ring round your mouse and a crosshair.", "Never lose your mouse in a fight.", "Turn on the ring or crosshair." },
  lootwin = { "The loot window and roll bars.", "Loot where your mouse is and see who won.", "Tick what you want; it takes a reload." },
  autoloot = { "Looting by itself.", "Loot everything without clicking.", "Pick when to loot." },
  lootfilter = { "Rules for what gets looted.", "Skip junk you do not want.", "Turn rules on or add one." },
  gather = { "A box of herbs and ore near you.", "Find gathering nodes faster.", "Tick what to look for." },
  flight = { "Flight path timers.", "Know when you land.", "Pick what the timer shows." },
  framefade = { "Parts of the screen fade while nothing is going on.", "A clean screen out of combat.", "Tick the parts, set when they come back." },
  honor = { "The Honor page and records.", "Track your PvP progress.", "Turn on the page." },
  qstpfquest = { "UpsiQuest: quest objectives on the map.", "Find quest mobs and items fast.", "Leave it on, or off to save memory." },
  qsthelpers = { "Quest marks on plates, bags and tooltips.", "Spot quest things everywhere.", "Tick where they show." },
  scrmmain = { "SCRM: smarter macros.", "Conditions in your macros.", "Change the settings if you use it." },
  orank = { "OctoRanks: run timers and best times.", "Race your dungeon runs.", "Show the timer." },
  octoloot = { "OctoLoot: the loot browser.", "See what drops where.", "Open it from the minimap." },
  demo = { "A pretend fight to try the UI.", "See everything working without a raid.", "Start a demo." },
}

local function GuideBox(p)
  local g = W.GUIDE[p.key or ""]
  if not g then return end
  local box = CreateFrame("Frame", nil, p.body)
  box:SetWidth(W.WIDTH - 2 * X)
  W.Flat(box, C.field, 1, C.line)
  local fs = W.Font(box:CreateFontString(nil, "OVERLAY"), 11, C.text[1], C.text[2], C.text[3])
  fs:SetPoint("TOPLEFT", box, "TOPLEFT", 10, -7)
  fs:SetWidth(W.WIDTH - 2 * X - 110)
  fs:SetJustifyH("LEFT")
  fs:SetSpacing(3)
  local gold = "|cffffd24d"
  fs:SetText(gold .. "What|r  " .. g[1] .. "\n" .. gold .. "Why|r  " .. g[2] .. "\n" .. gold .. "How|r  " .. g[3])
  box:SetHeight(math.max(48, (fs:GetHeight() or 40) + 14))
  local x = W.Button(box, "Hide tips", 80, 18)
  x:SetPoint("TOPRIGHT", box, "TOPRIGHT", -6, -6)
  x:SetScript("OnClick", function() W.SetGuides(false) end)
  W.Tip(x, "Hide tips", "Hides this What / Why / How box on every page. Settings > Scale, profiles and look brings them back.")
  Put(p, box, 0, 6)
  W.guideBoxes = W.guideBoxes or {}
  table.insert(W.guideBoxes, { box = box, page = p, h = box:GetHeight() })
  p.guide = box
  if not B.Store().guides then box:Hide() box:SetHeight(.001) end
end

function W.SetGuides(on)
  B.Store().noguide = nil -- (the old switch: on unless hidden)
  B.Store().guides = on and true or nil
  for _, e in ipairs(W.guideBoxes or {}) do
    if on then e.box:Show() e.box:SetHeight(e.h) else e.box:Hide() e.box:SetHeight(.001) end
    W.Measure(e.page)
  end
end

function W.Heading(p, text, o)
  o = o or {}
  p.title = text
  -- (8 Nov 2026) the window's big header names the page now; this is a slim
  -- line for its switch and "How it works" (no picture: the sidebar has it)
  local fs = W.Font(p.body:CreateFontString(nil, "OVERLAY"), 14, C.text[1], C.text[2], C.text[3])
  -- (21 Dec 2026) the section's name and the open tab are right above: the same word a third time is left out
  local O = B.Options
  local nb, gr = O and O.nav and O.nav["o:" .. (p.key or "")], O and O.groupOf and O.groupOf["o:" .. (p.key or "")]
  local tab = nb and (nb.label or (nb.text and nb.text.GetText and nb.text:GetText()))
  local function Same(a)
    return type(a) == "string" and (string.lower(a) == string.lower(text) or string.lower(W.T(a) or a) == string.lower(W.T(text) or text))
  end
  p.headingSame = Same(tab) or Same(gr and gr.name) or nil
  fs:SetText(p.headingSame and "" or text)
  if p.headingSame then fs:SetHeight(16) end
  local first = not p.last
  Put(p, fs, 0, 6)
  if p.icon and p.headingIcon then
    local ic = p.body:CreateTexture(nil, "ARTWORK")
    ic:SetTexture(p.icon)
    ic:SetTexCoord(.08, .92, .08, .92)
    ic:SetWidth(22)
    ic:SetHeight(22)
    ic:SetPoint("RIGHT", fs, "LEFT", -7, 0)
  end
  -- (octo) the summary line goes into "How it works" with the rest
  if o.text then
    o.about = o.about and (o.text .. "\n\n" .. o.about) or o.text
    o.text = nil
  end
  local guide = W.GUIDE[p.key or ""]
  if o.about or guide then
    local h = CreateFrame("Button", nil, p.body)
    h:SetWidth(90)
    h:SetHeight(18)
    if p.headingSame then h:SetPoint("LEFT", fs, "LEFT", 0, 0) else h:SetPoint("LEFT", fs, "RIGHT", 12, -1) end
    local t = W.Font(h:CreateFontString(nil, "OVERLAY"), 11, C.accent[1], C.accent[2], C.accent[3])
    t:SetPoint("LEFT", h, "LEFT", 0, 0)
    t:SetText("How it works")
    h:SetScript("OnEnter", function()
      GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
      GameTooltip:AddLine(W.T(text))
      if guide then
        for i, w in ipairs({ "What", "Why", "How" }) do
          GameTooltip:AddLine("|cffffd24d" .. W.T(w) .. "|r  " .. W.T(guide[i]), 1, 1, 1, 1)
        end
      end
      if o.about then
        if guide then GameTooltip:AddLine(" ") end
        GameTooltip:AddLine(W.T(o.about), .8, .82, .86, 1)
      end
      GameTooltip:Show()
    end)
    h:SetScript("OnLeave", function() GameTooltip:Hide() end)
    h.guide = guide
    p.howLink = h
  end
  local sw
  if o.on then
    sw = W.Switch(p.body, o.on[1], o.on[2], o.on[3])
    sw:SetPoint("TOPRIGHT", p.body, "TOPRIGHT", -X, -6)
    Track(p, { Refresh = sw.Refresh })
  end
  Index(p, text, o.about, fs)
  local line = W.Fill(p.body, C.line, 1, "ARTWORK")
  line:SetWidth(W.WIDTH - 2 * X)
  line:SetHeight(1)
  if p.headingSame then line:SetAlpha(0) end -- (nothing to underline)
  Put(p, line, 0, p.headingSame and 0 or 8)
  -- (22 Dec 2026: the Meters pages have their two big halves above the heading, and the switch lay on them)
  if sw and not first then
    sw:ClearAllPoints()
    sw:SetPoint("BOTTOMRIGHT", line, "TOPRIGHT", 0, 4)
  end
  GuideBox(p)
  if o.text then
    local n = W.Font(p.body:CreateFontString(nil, "OVERLAY"), 11, C.dim[1], C.dim[2], C.dim[3])
    n:SetWidth(W.WIDTH - 2 * X - 4)
    n:SetJustifyH("LEFT")
    n:SetJustifyV("TOP")
    n:SetSpacing(3)
    n:SetText(o.text)
    Put(p, n, 2, 8)
  end
  if o.extra then W.Toggles(p, o.extra) end
  return fs
end

-- A folding card. o (all optional):
--   folded = shut until opened (the open / shut state is remembered)
--   on     = { get, set, tip } - an ON / OFF switch in the card's bar
--   tip    = hover text for the bar
--   text   = one plain line at the top of the card: what it is for
-- Everything added after it goes inside, until the next card or W.Done.
-- The soft panel under a card's or pin's label, drawn as textures ON that
-- frame, from `top` down: a frame's own textures sit under all its children.
-- (8 Nov 2026: it was a child frame and lay OVER the pinned previews - the
-- cast bar preview came out dark, user screenshot.) :Show() / :Hide().
local function Panel(f, top)
  local parts = {}
  -- (22 Dec 2026, "as clean as" EllesmereUI's) no box round a card any more: a soft shade that keeps the words clear of
  -- a skin's painted page
  local bg = W.Fill(f, C.card, .62, "BACKGROUND")
  table.insert(parts, bg)
  bg:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -top)
  bg:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 0, 0)
  local p = {}
  function p.Show() for i = 1, table.getn(parts) do parts[i]:Show() end end
  function p.Hide() for i = 1, table.getn(parts) do parts[i]:Hide() end end
  return p
end
W.Panel = Panel

-- A pfUI backdrop (f.backdrop: a child FRAME one level under f) drawn as
-- textures on f's parent instead, for the options previews. (8 Nov 2026, user
-- after three fixes that kept the backdrop frame "one level under": "STILL
-- DARK PLEASE FIX THIS ALL PREVIEWS". In game that frame still ended up over
-- the bar at about half strength. A parent's own textures always draw under
-- its children, whatever the client does with frame levels.) The original
-- backdrop frame stays (pfUI code keeps colouring it) but draws nothing; its
-- colours and f's visibility are copied over every frame.
function W.Underlay(f)
  local b = f and f.backdrop
  local host = f and f.GetParent and f:GetParent()
  if not b or not host or f.octoUnder then return f and f.octoUnder end
  if (f:GetFrameLevel() or 0) <= (host:GetFrameLevel() or 0) then f:SetFrameLevel((host:GetFrameLevel() or 0) + 1) end
  local u = { parts = {} }
  local function Tex(layer)
    local t = host:CreateTexture(nil, layer)
    t:SetTexture(U.WHITE)
    table.insert(u.parts, t)
    return t
  end
  u.bg = Tex("BACKGROUND")
  u.bg:SetPoint("TOPLEFT", b, "TOPLEFT", 0, 0)
  u.bg:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 0, 0)
  u.edges = {}
  local function Edge(p1, p2, horiz)
    local t = Tex("BORDER")
    if horiz then t:SetHeight(1) else t:SetWidth(1) end
    t:SetPoint(p1, b, p1, 0, 0)
    t:SetPoint(p2, b, p2, 0, 0)
    table.insert(u.edges, t)
  end
  Edge("TOPLEFT", "TOPRIGHT", true)
  Edge("BOTTOMLEFT", "BOTTOMRIGHT", true)
  Edge("TOPLEFT", "BOTTOMLEFT")
  Edge("TOPRIGHT", "BOTTOMRIGHT")
  b:SetAlpha(0)
  function u.Sync()
    if b:GetAlpha() ~= 0 then b:SetAlpha(0) end
    local show = f:IsVisible() and not f.octoNoBack and true or false -- (octoNoBack: unitframes-clean.lua draws its own)
    local r, g, bl, a = b:GetBackdropColor()
    local er, eg, eb, ea = b:GetBackdropBorderColor()
    if r then u.bg:SetVertexColor(r, g, bl, a or 1) end
    if er then for _, t in ipairs(u.edges) do t:SetVertexColor(er, eg, eb, ea or 1) end end
    for _, t in ipairs(u.parts) do if show then t:Show() else t:Hide() end end
  end
  -- kept in step (pfUI recolours borders: target, threat, settings)
  local watch = CreateFrame("Frame", nil, host)
  -- (3 Dec 2026, Rag's performance report) ten times a second is enough to follow a recolour
  watch:SetScript("OnUpdate", function()
    if (this.at or 0) > GetTime() then return end
    this.at = GetTime() + .1
    u.Sync()
  end)
  u.Sync()
  f.octoUnder = u
  return u
end

-- Title text in capitals, colour codes kept working (|c / |r stay lower case).
function W.Caps(text)
  local s = string.upper(W.T(text or ""))
  s = string.gsub(s, "|C(%x%x%x%x%x%x%x%x)", "|c%1")
  s = string.gsub(s, "|R", "|r")
  return s
end

-- (8 Nov 2026, user liked EllesmereUI's calm layout; a player called ours
-- "overwhelming") A card is a small grey capitals label with a thin line to
-- its right, floating on the page, and one soft panel under it that holds the
-- rows. The label still folds the card (arrow left, the whole line clicks).
function W.Card(p, title, o)
  o = o or {}
  p.cur = nil
  -- (22 Dec 2026) where the cards start, for the section buttons (O.AutoSections); loose = something stands between them
  if table.getn(p.cards) == 0 then p.cardsFrom = p.last
  elseif p.last ~= p.cards[table.getn(p.cards)].card then p.loose = true end
  local card = CreateFrame("Frame", nil, p.body)
  card:SetWidth(W.WIDTH - 2 * X)
  card:SetHeight(CARD_HEAD)
  Put(p, card, 0, (table.getn(p.cards) == 0) and 8 or 16)
  local panel = Panel(card, 0)
  local head = CreateFrame("Button", nil, card)
  head:SetPoint("TOPLEFT", card, "TOPLEFT", 0, 0)
  head:SetPoint("TOPRIGHT", card, "TOPRIGHT", 0, 0)
  head:SetHeight(CARD_HEAD)
  -- (22 Dec 2026, user: folded lines "just feel hidden and hard to read ... overwhelming") cards do not fold any more:
  -- a gold edge, the name on a soft band, its settings under it. Long pages show one group at a time (section buttons).
  local band = W.Fill(head, C.accent, .1, "BACKGROUND")
  band:SetAllPoints(head)
  local icon = W.Fill(head, C.accent, 1, "ARTWORK")
  icon:SetWidth(3)
  icon:SetPoint("TOPLEFT", head, "TOPLEFT", 0, 0)
  icon:SetPoint("BOTTOMLEFT", head, "BOTTOMLEFT", 0, 0)
  local t = W.Font(head:CreateFontString(nil, "OVERLAY"), 14, C.title[1], C.title[2], C.title[3])
  t:SetPoint("LEFT", head, "LEFT", 12, 0)
  t:SetText(W.Caps(title))
  -- hover: the label turns white
  head:SetScript("OnEnter", function()
    t:SetTextColor(C.text[1], C.text[2], C.text[3])
    if this.tipTitle or this.tipText then
      GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
      if this.tipTitle then GameTooltip:AddLine(W.T(this.tipTitle)) end
      if this.tipText then GameTooltip:AddLine(W.T(this.tipText), 1, 1, 1, 1) end
      GameTooltip:Show()
    end
  end)
  head:SetScript("OnLeave", function()
    t:SetTextColor(C.title[1], C.title[2], C.title[3])
    GameTooltip:Hide()
  end)
  local inside = CreateFrame("Frame", nil, card)
  inside:SetPoint("TOPLEFT", card, "TOPLEFT", 10, -CARD_TOP)
  inside:SetWidth(W.CW)
  inside:SetHeight(1)
  local c = { parent = inside, x0 = 0, y0 = 0, lastX = 0, width = W.CW, card = card, icon = icon,
              title = title, page = p, key = (p.key or "?") .. ":" .. title, default = not o.folded,
              panel = panel }
  -- Simple mode (12 Dec 2026): folded cards and o.advanced ones are extras, hidden while Simple is on;
  -- o.basic keeps a folded card. The card's place is kept to put it back.
  local basics = W.SIMPLE[p.key or ""]
  if basics then
    c.advanced = not basics[title] or nil
  else
    c.advanced = o.advanced or (o.folded and not o.basic) or nil
  end
  c.pt = { card:GetPoint() }
  if not p.simpleListed then
    p.simpleListed = true
    table.insert(W.simplePages, p)
  end
  if o.on then
    local sw = W.Switch(head, o.on[1], o.on[2], o.on[3])
    sw:SetPoint("RIGHT", head, "RIGHT", -10, 0)
    Track(p, { Refresh = sw.Refresh })
  end
  -- (octo, user 20 Oct: "get rid of so much text") the card's line of
  -- explanation lives in its label's tooltip, not on the page
  local tip = o.tip
  if o.text then tip = tip and (o.text .. "\n\n" .. tip) or o.text end
  head.tipTitle, head.tipText = tip and title, tip
  head.c = c
  table.insert(p.cards, c)
  Index(p, title, o.tip or o.text, head)
  p.cur = c
  W.ApplyCard(c)
  return c
end
W.Sub = W.Card

-- (22 Dec 2026) every card is open; what was folded away has a section button now
function W.IsOpen(c) return true end

-- ---------------------------------------------------------------- Simple / All (12 Dec 2026)
-- User: "we are going to start simplifying the whole addon". Simple hides the extra cards on every page
-- (B.Store().simple; off = every card, as before, so existing setups see no change until they pick it).
W.simplePages = W.simplePages or {}

-- (12 Dec 2026, user: "every page gets its basics there in front of you") THE list of what Simple shows: page key ->
-- the cards that stay. A page not listed keeps every card but its folded / o.advanced ones (small pages). One place
-- for the whole addon: change what is basic here, never in the pages. tests\run.lua checks every title still exists.
local SIMPLE_LIST = {
  stperf = { "What slows your game", "One-click setup", "Your monitor", "Smooth fights" },
  straid = { "When you go into a raid", "Lighter graphics", "UpsiQuest in raids" },
  weirdutils = { "What WeirdUtils brings", "World markers" },
  stnampower = { "Spell queue", "Safety" },
  stgeneral = { "Options window", "UI scale", "Profiles" },
  stmovers = { "Layout mode" },
  abbars = { "Layout", "Visibility" },
  abbuttons = { "Button", "Cooldown swipe", "Proc glow", "Highlights" },
  ctgeneral = { "Ready-made looks", "Letters, size and speed", "Crit look" },
  ctplates = { "Over nameplates" },
  ctareas = { "This area" },
  ctevents = { "What shows" },
  ctfilters = { "The main ones" },
  npgeneral = { "Basics", "Show", "Looks", "Size by kind", "Name", "Health bar", "Health text" },
  npthreat = { "Bar colours come from", "Role", "Damage and healer colours", "Tank colours" },
  nptarget = { "Target", "Fade far plates", "Execute", "Cast bar", "Bar", "Cast bar text" },
  npauras = { "Enemy buffs", "What shows", "Icons" },
  npquest = { "Quests", "Elite, rare and boss marks", "Class and pet icons", "Auto", "Where", "Hide these", "Always keep",
    "How they go" },
  npcombo = { "Look", "Where", "Colours" },
  ufframes = { "Pick a look", "Portrait", "Health bar colour", "Painted art", "Icons", "Frame", "Health bar", "Texts", "Power bar", "Buffs", "Debuffs",
    "Raid layout", "All frames: text", "All frames: basics", "Try it on the preview" },
  ufcastbar = { "Bar", "Text", "Icon and lag" },
  ufpower = { "Look", "Text", "When it shows" },
  ufrange = { "Try it", "What shows" },
  gearsets = { "This set", "Buttons", "Trinket bar" },
  gearslots = { "Slot buttons" },
  dotgeneral = { "Display", "Your target", "Debuff timer" },
  dotdisplay = { "UI frame", "Layout", "Sizes" },
  dotraid = { "Raid debuffs" },
  mmmap = { "Display", "Border", "Hide by itself" },
  mmparts = { "Side bar", "Addon buttons" },
  bfbuffs = { "Buffs and debuffs", "Time left", "Weapon buffs" },
  bagsocto = { "Window", "What it shows", "Item marks" },
  mtwindows = { "Where your windows go", "Start with a look", "What it shows", "The window", "Bars", "Where they are" },
  mtdata = { "Meters", "Tracking", "Fights" },
  thwindow = { "Threat meter" },
  mtthreat = { "I am a tank", "Label", "Popups" },
  stbars = { "Look", "Spark and hit", "Text", "Your swing", "Target's swing", "Auto Shot and wand" },
  autoloot = { "When to loot", "In a group", "Loot key", "Master looter" },
  gather = { "What to look for", "Priority", "The box", "Remembered on the map" },
  lootwin = { "Loot window", "Rolls" },
  qolgeneral = { "Quiver", "World buffs", "Vendor", "Map and tooltips", "Screen and messages", "Auto attack", "Helpers" },
  chdesign = { "1   Layout", "2   Frame", "3   Sidebar", "4   Colours" },
  chwindows = { "Windows", "Looks", "Left window", "Lines", "Fade when idle" },
  chmessages = { "Timestamps", "Channel names", "Names", "Highlights" },
  chwhispers = { "Whisper windows" },
  cdmbars = { "Bars", "Layout of Cooldowns", "Look of all icons", "On Cooldowns", "Add to Cooldowns", "The picked icon" },
  rinsegeneral = { "Look", "Where it runs", "Schools to show", "The bar", "Messages and sounds" },
  totembars = { "Layout", "Each element", "Buttons", "Timers and marks" },
  totemalerts = { "Totem alerts", "How alerts show", "Shield and weapon" },
  qolcursor = { "Cursor ring", "Crosshair", "Range colours" },
  gcdbar = { "Where", "Size and look", "When it shows" },
  honor = { "The page", "Character window" },
  auction = { "Selling", "Window", "Sales, ledger and sharing" },
  tttips = { "Players and NPCs", "Items", "Sell price", "Font and box", "Where it shows" },
  flight = { "What it shows", "Look" },
  consumesbar = { "Warnings", "The bar" },
}
W.SIMPLE = {}
for key, list in pairs(SIMPLE_LIST) do
  local set = {}
  for _, t in ipairs(list) do set[t] = true end
  W.SIMPLE[key] = set
end
W.SIMPLE_LIST = SIMPLE_LIST

-- pages that are only extras: Simple leaves them out of their section's tabs (Find still reaches them)
W.SIMPLE_EXTRA_PAGES = {
  abpaging = true, abgryphons = true,                                 -- Action Bars
  chpanels = true, chraid = true, chinput = true,                     -- Chat
  dotraid = true, dotclass = true, dotfilter = true, dotprofiles = true, -- OctoDoTs
  rinseeverywhere = true, rinseplayers = true,                        -- OctoRinse
  totemheal = true,                                                   -- OctoTotems
  ctfilters = true,                                                   -- Combat Text
  bigwigsboss = true, bigwigsextra = true,                            -- BigWigs
  bagcats = true,                                                     -- Bags
  gearevents = true, gearqueue = true, talentplan = true,              -- ItemRack
  lzmore = true,                                                      -- OctoLazy
  qolshots = true, idtimer = true, octoshare = true, arcade = true,    -- Quality of Life
  lootfilter = true, honor = true,
  qsthelpers = true,                                                  -- pfQuest
  -- (stdlls stays in Simple since 21 Dec 2026: Tripd could not find his DLLs at all, the tab was hidden)
  stdperf = true, weirdutils = true, stnampower = true, stunitxp = true,  -- Settings (system pages)
  gcdbar = true,                                                      -- Swing Timer
  mtdata = true,                                                      -- Meters
}

-- Simple is the default (user: "set simple mode for the whole addon"); All options is one click away
function W.IsSimple()
  return B.Store().simple ~= false
end

function W.SimpleHidden(c)
  if not (c and c.advanced and W.IsSimple()) then return false end
  -- a section tab with no basics keeps all its cards (never an empty tab)
  local p = c.page
  local of = p and ((p.tabs and p.tabs.of) or p.sectionOf)
  local s = of and of[c.title]
  -- (sections made from a page's own cards: Simple leaves out the sections with only extras)
  if s and not (p.tabs and p.tabs.auto) then
    for _, o in ipairs(p.cards) do
      if not o.advanced and of[o.title] == s then return true end
    end
    return false
  end
  return true
end

-- pages that place their own cards (section tabs, Unit Frames' sections): Simple leaves the placing to them
function W.OwnLayout(p)
  return p and (p.tabs or p.relayout or p.ufFirst or p.abFirst) and true or false
end

function W.SetSimple(on)
  B.Store().simple = on and true or false
  for _, p in ipairs(W.simplePages) do
    for i = 1, table.getn(p.cards) do W.ApplyCard(p.cards[i]) end
    if p.relayout then p.relayout(p)
    elseif p.tabs and B.Options and B.Options.TabFilter then B.Options.TabFilter(p) end
    W.Measure(p)
  end
  if W.onSimple then W.onSimple(on) end
end

function W.ApplyCard(c)
  local card = c.card
  if W.SimpleHidden(c) then
    -- out of sight and no room taken: the next card sits where this one began
    c.shid = true
    card:Hide()
    card:SetHeight(.001)
    local pt = c.pt
    -- (tabbed pages: TabFilter lays the cards out itself)
    if pt and pt[1] and not W.OwnLayout(c.page) then
      card:ClearAllPoints()
      card:SetPoint(pt[1], pt[2], pt[3], pt[4] or 0, 0)
    end
    return
  elseif c.shid then
    c.shid = nil
    local pt = c.pt
    if pt and pt[1] and not W.OwnLayout(c.page) then
      card:ClearAllPoints()
      card:SetPoint(pt[1], pt[2], pt[3], pt[4] or 0, pt[5] or 0)
    end
    if not W.OwnLayout(c.page) then card:Show() end
  end
  c.parent:Show()
  if c.panel then c.panel:Show() end
  c.card:SetHeight(c.h and (CARD_TOP + c.h + 10) or CARD_HEAD)
end

function W.SetOpen(c, open)
  W.ApplyCard(c)
  W.CloseMenus()
  W.Measure(c.page)
end

-- A paragraph: grey by default, white when bright is set. Height follows the text.
function W.Note(p, text, indent, bright)
  indent = indent or 0
  local c = Cur(p)
  local fs = W.Font(c.parent:CreateFontString(nil, "OVERLAY"), 11)
  fs:SetWidth(c.width - indent)
  fs:SetJustifyH("LEFT")
  fs:SetJustifyV("TOP")
  fs:SetSpacing(3)
  fs:SetText(text)
  if bright then fs:SetTextColor(C.text[1], C.text[2], C.text[3]) else fs:SetTextColor(C.dim[1], C.dim[2], C.dim[3]) end
  Put(c, fs, indent, (indent > 0) and 2 or 6)
  return fs
end

-- A line whose text comes from fn() each time the page is shown.
function W.Live(p, fn, lines)
  local c = Cur(p)
  local fs = W.Font(c.parent:CreateFontString(nil, "OVERLAY"), 11, C.text[1], C.text[2], C.text[3])
  fs:SetWidth(c.width)
  fs:SetJustifyH("LEFT")
  fs:SetJustifyV("TOP")
  fs:SetSpacing(3)
  fs:SetText(" ")
  Put(c, fs, 0, 6)
  Track(p, { Refresh = function() fs:SetText(fn()) end })
  return fs
end

-- ---------------------------------------------------------------- controls

-- The label of a whole-row control (text box, key binding).
local function Label(row, text)
  local fs = W.Font(row:CreateFontString(nil, "OVERLAY"), 12, C.text[1], C.text[2], C.text[3])
  fs:SetPoint("LEFT", row, "LEFT", 2, 0)
  fs:SetWidth(CTRL - 10)
  fs:SetHeight(26)
  fs:SetJustifyH("LEFT")
  fs:SetJustifyV("MIDDLE")
  fs:SetText(text)
  return fs
end

-- A mouse area over a label, for its tooltip.
local function HoverArea(row, fs, title, desc)
  if not desc then return end
  local h = CreateFrame("Frame", nil, row)
  h:SetPoint("TOPLEFT", fs, "TOPLEFT", -2, 2)
  h:SetPoint("BOTTOMRIGHT", fs, "BOTTOMRIGHT", 2, -2)
  h:EnableMouse(true)
  W.Tip(h, title, desc)
end

-- (8 Nov 2026, the EllesmereUI-like rows) A setting row of the grid: the
-- label on the left, vertically centred, a faint line along the bottom and a
-- soft light while the mouse is on it. The caller puts its control on the
-- right. Returns the row, its container and the label.
local function SettingRow(p, label, full)
  local row, c = Cell(p, ROW, full)
  local fs = W.Font(row:CreateFontString(nil, "OVERLAY"), 12, C.text[1], C.text[2], C.text[3])
  fs:SetPoint("LEFT", row, "LEFT", 10, 0)
  fs:SetJustifyH("LEFT")
  fs:SetText(label)
  -- (8 Nov 2026, EllesmereUI-like: "subtle row backgrounds") a faint wash per row
  local wash = W.Fill(row, { 1, 1, 1 }, 1, "BACKGROUND")
  wash:SetAlpha(.03)
  wash:SetAllPoints(row)
  row.wash = wash
  row.label = fs
  return row, c, fs
end
-- how wide a label is, to give the control the rest of the row
local function LabelWidth(fs) return math.floor((fs.GetStringWidth and fs:GetStringWidth()) or 100) end
-- the label as a mouse area over the left of the row (tooltip; a click
-- does onClick when given)
local function RowHit(row, fs, label, desc, onClick)
  local hit = CreateFrame("Button", nil, row)
  hit:SetPoint("TOPLEFT", row, "TOPLEFT", 0, 0)
  hit:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 0, 0)
  hit:SetWidth(math.max(40, LabelWidth(fs) + 12))
  local hl = W.Fill(hit, { 1, 1, 1 }, 0.035, "HIGHLIGHT")
  hl:SetAllPoints(row)
  if onClick then hit:SetScript("OnClick", onClick) end
  W.Tip(hit, label, desc)
  return hit
end

-- An on / off pill that is a CheckButton (pages and tests use GetChecked /
-- SetChecked on what W.Check returns): green, knob right = on; red-grey = off.
function W.CheckPill(parent)
  local cb = CreateFrame("CheckButton", nil, parent)
  cb:SetWidth(32)
  cb:SetHeight(16)
  local function Disc(size, layer)
    local t = cb:CreateTexture(nil, layer or "ARTWORK")
    t:SetTexture(ART.disc)
    t:SetWidth(size)
    t:SetHeight(size)
    return t
  end
  local l, r = Disc(18), Disc(18)
  l:SetPoint("LEFT", cb, "LEFT", -1, 0)
  r:SetPoint("RIGHT", cb, "RIGHT", 1, 0)
  local m = cb:CreateTexture(nil, "ARTWORK")
  m:SetTexture(U.WHITE)
  m:SetPoint("TOPLEFT", cb, "TOPLEFT", 8, -1)
  m:SetPoint("BOTTOMRIGHT", cb, "BOTTOMRIGHT", -8, 1)
  local knob = Disc(14, "OVERLAY")
  knob:SetVertexColor(0.95, 0.95, 0.96, 1)
  local function Paint()
    local on = cb:GetChecked() and true or false
    local role = W.ROLE and W.ROLE[on and "on" or "off"]
    local col = role and { role[1] * (on and 1 or .7), role[2] * (on and 1 or .7), role[3] * (on and 1 or .7) } or (on and C.on or C.off)
    l:SetVertexColor(col[1], col[2], col[3], 1)
    r:SetVertexColor(col[1], col[2], col[3], 1)
    m:SetVertexColor(col[1], col[2], col[3], 1)
    knob:ClearAllPoints()
    if on then knob:SetPoint("RIGHT", cb, "RIGHT", -1, 0) else knob:SetPoint("LEFT", cb, "LEFT", 1, 0) end
  end
  local raw = cb.SetChecked
  cb.SetChecked = function(self, v) raw(self, v) Paint() end
  cb.Paint = Paint
  Paint()
  return cb
end

-- full: take the whole row (a label too long for half a row does by itself).
function W.Check(p, label, desc, get, set, full)
  if Ctl(p, { kind = "check", label = label, desc = desc, get = get, set = set }) then return end
  local row, c, fs = SettingRow(p, label, full)
  if not full and LabelWidth(fs) > HALF - 68 then full = true end
  row:SetWidth(full and math.min(c.width, COL2 + HALF) or math.min(c.width, HALF))
  local cb = W.CheckPill(row)
  cb:SetPoint("RIGHT", row, "RIGHT", -10, 0)
  local function Click()
    cb.Paint()
    set(cb:GetChecked() and true or false)
    Changed()
  end
  cb:SetScript("OnClick", Click)
  -- the label toggles too
  RowHit(row, fs, label, desc, function()
    cb:SetChecked(not cb:GetChecked() and 1 or nil)
    Click()
  end)
  W.Tip(cb, label, desc)
  c.lastRow, row.ctrlW = row, 32
  if full then Put(c, row, 0, 1) else PutHalf(c, row, 1) end
  Index(p, label, desc, row)
  Track(p, { Refresh = function() cb:SetChecked(get() and 1 or nil) end })
  return cb
end

local function Decimals(step)
  if step >= 1 then return 0 end
  if step >= 0.1 then return 1 end
  return 2
end

-- The value of a slider as a box you can type in (user, 20 Oct 2026:
-- "having the option to put numbers in also for accuracy"). It shows the
-- formatted value ("80%", "12 px"); click it, type a number, press Enter.
-- onEnter(text) gets what was typed; Escape puts the value back.
function W.NumberBox(parent, width)
  local eb = CreateFrame("EditBox", Name("Num"), parent)
  eb:SetWidth(width or 58)
  eb:SetHeight(16)
  eb:SetBackdrop({ bgFile = U.WHITE, edgeFile = U.WHITE, tile = false, tileSize = 0, edgeSize = 1,
                   insets = { left = 1, right = 1, top = 1, bottom = 1 } })
  eb:SetBackdropColor(C.field[1], C.field[2], C.field[3], 0)
  eb:SetBackdropBorderColor(C.line[1], C.line[2], C.line[3], 0)
  eb:SetTextInsets(4, 4, 0, 0)
  eb:SetFont(W.UIFont(), 12, "")
  -- (21 Dec 2026, "less cluttered") plain like the labels: with a red accent every number looked like an error
  eb:SetTextColor(C.text[1], C.text[2], C.text[3])
  eb:SetJustifyH("RIGHT")
  eb:SetAutoFocus(false)
  eb:EnableMouse(true)
  local hl = eb:CreateTexture(nil, "HIGHLIGHT")
  hl:SetTexture(U.WHITE)
  hl:SetVertexColor(1, 1, 1, 0.06)
  hl:SetAllPoints(eb)
  eb:SetScript("OnEditFocusGained", function()
    this.typing = true
    this:SetBackdropColor(C.field[1], C.field[2], C.field[3], 1)
    this:SetBackdropBorderColor(C.accent[1], C.accent[2], C.accent[3], 1)
    this:SetTextColor(1, 1, 1)
    this:HighlightText()
  end)
  eb:SetScript("OnEditFocusLost", function()
    this.typing = nil
    this:SetBackdropColor(C.field[1], C.field[2], C.field[3], 0)
    this:SetBackdropBorderColor(C.line[1], C.line[2], C.line[3], 0)
    this:SetTextColor(C.text[1], C.text[2], C.text[3])
    this:HighlightText(0, 0)
    if this.Restore then this.Restore() end
  end)
  eb:SetScript("OnEscapePressed", function() this:ClearFocus() end)
  eb:SetScript("OnEnterPressed", function()
    local text = this:GetText()
    if this.OnNumber then this.OnNumber(text) end
    this:ClearFocus()
  end)
  return eb
end

-- the first number in a typed text ("80%", "-12 px", "1.5x")
function W.ParseNumber(text)
  local _, _, n = string.find(text or "", "(%-?%d*%.?%d+)")
  return n and tonumber(n)
end

-- fmt: a function(value) -> text, or nil for a plain number
function W.Slider(p, label, desc, min, max, step, get, set, fmt)
  if Ctl(p, { kind = "slider", label = label, desc = desc, get = get, set = set, min = min, max = max, step = step, fmt = fmt }) then return end
  -- (8 Nov 2026) one line: label left, slider and its number box right
  local row, c, lab = SettingRow(p, label)
  local val = W.NumberBox(row, 52)
  val:SetPoint("RIGHT", row, "RIGHT", -10, 0)
  -- the number sits in a faint box so it reads as something to type in
  val:SetBackdropColor(C.field[1], C.field[2], C.field[3], .8)
  val:SetBackdropBorderColor(C.cardLine[1], C.cardLine[2], C.cardLine[3], 1)
  local restoreLook = val:GetScript("OnEditFocusLost")
  val:SetScript("OnEditFocusLost", function()
    restoreLook()
    this:SetBackdropColor(C.field[1], C.field[2], C.field[3], .8)
    this:SetBackdropBorderColor(C.cardLine[1], C.cardLine[2], C.cardLine[3], 1)
  end)
  W.Tip(val, label, "Click and type a number for an exact value, then press Enter.")
  -- (one width for every slider and every dropdown, so the controls line up in one column)
  local sw = 120
  -- a label too long for half a row takes the whole row
  local full = LabelWidth(lab) > HALF - 96 - sw
  if c.width < HALF then
    -- a narrow column: the slider takes what the label leaves
    full = false
    sw = math.max(50, c.width - LabelWidth(lab) - 52 - 44)
  elseif full then row:SetWidth(math.min(c.width, COL2 + HALF)) sw = 220 end
  local s = W.SliderBar(row, sw, Name("Slider"))
  s:SetPoint("RIGHT", val, "LEFT", -8, 0)
  s:SetMinMaxValues(min, max)
  s:SetValueStep(step)
  local dec = Decimals(step)
  local shown = min
  local function Text(v)
    if fmt then return fmt(v) end
    return string.format("%." .. dec .. "f", v)
  end
  local function Show(v)
    shown = v
    if not val.typing then val:SetText(Text(v)) end
    W.SliderPaint(s)
  end
  val.Restore = function() val:SetText(Text(shown)) end
  -- a typed number: a percent shown for a 0-1 value is divided by 100;
  -- it may go past the slider's ends (the slider just sits at its end)
  val.OnNumber = function(text)
    local n = W.ParseNumber(text)
    if not n then return end
    if max <= 1 and string.find(Text(max), "%%") and n > 1 then n = n / 100 end
    n = math.floor(n / step + 0.5) * step
    if dec == 0 then n = math.floor(n + 0.5) end
    set(n)
    s.loading = true
    s:SetValue(math.max(min, math.min(max, n)))
    s.loading = nil
    Show(n)
    Changed()
  end
  s:SetScript("OnValueChanged", function()
    if this.loading then return end
    local v = min + math.floor((this:GetValue() - min) / step + 0.5) * step
    if v > max then v = max end
    set(v)
    Show(v)
  end)
  W.Tip(s, label, desc)
  RowHit(row, lab, label, desc)
  c.lastRow, row.ctrlW = row, sw + 60
  if full then Put(c, row, 0, 1) else PutHalf(c, row, 1) end
  Index(p, label, desc, row)
  Track(p, { Refresh = function()
    local v = get() or min
    s.loading = true
    s:SetValue(v)
    s.loading = nil
    Show(v)
  end })
  return s
end

-- A list menu; entries light up on hover. An option with a `font` is written
-- in that font; an option with `group` starts a heading line. More than
-- MENU_ROWS lines wrap into further columns so a long list stays on screen.
local MENU_ROWS = 20
-- A long list (bar textures, fonts, gryphons: hundreds) as ONE column of LONG_ROWS rows that scrolls with
-- the wheel and has a box to type a filter in (7 Nov 2026, pfUI-CustomMedia's 400 textures). Only the rows
-- in view are made and only their pictures / fonts are loaded - the client reads those on the main thread, so
-- a menu that loaded all of them would freeze it. Same options and the same answer as W.Menu.
local LONG_ROWS = 18
local LONG_AFTER = 40
-- (21 Dec 2026, user's screenshot of the Proc glow card) an open list hangs on the screen, not on the window, so with
-- the window scaled down its words were bigger than the box they belong to and it stuck out past it: it opens at its
-- box's size now. It is solid too: the settings under it shone through at 98 %.
function W.MenuFit(menu, anchor)
  local Show = menu.Show
  menu.Show = function(self)
    local ui = UIParent:GetEffectiveScale() or 1
    local s = anchor and anchor.GetEffectiveScale and anchor:GetEffectiveScale() or ui
    if s and ui and s > 0 and ui > 0 then self:SetScale(math.max(.4, math.min(2, s / ui))) end
    return Show(self)
  end
end

function W.LongMenu(anchor, options, width, onPick)
  local w = math.max(width, 250)
  local menu = CreateFrame("Frame", nil, UIParent)
  menu:SetWidth(w)
  menu:SetHeight(LONG_ROWS * 17 + 8 + 30 + 14)
  menu:SetFrameStrata("FULLSCREEN_DIALOG")
  menu:SetClampedToScreen(true)
  menu:EnableMouse(true)
  menu:EnableMouseWheel(true)
  W.Flat(menu, C.card, 1, C.lineHi)
  menu:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -2)
  menu:Hide()
  W.MenuFit(menu, anchor)
  table.insert(W.menus, menu)
  menu.long = true
  local view, offset = {}, 0
  local box = W.EditBox(menu, w - 16, Name("MenuFilter"))
  box:SetPoint("TOPLEFT", menu, "TOPLEFT", 8, -6)
  local hint = W.Font(box:CreateFontString(nil, "OVERLAY"), 11, C.dim[1], C.dim[2], C.dim[3])
  hint:SetPoint("LEFT", box, "LEFT", 7, 0)
  hint:SetText("Type to filter...")
  local count = W.Font(menu:CreateFontString(nil, "OVERLAY"), 10, C.dim[1], C.dim[2], C.dim[3])
  count:SetPoint("BOTTOMRIGHT", menu, "BOTTOMRIGHT", -8, 4)
  local rows = {}
  -- (8 Nov 2026, user: "1 - 18 of 427 there is no way to scroll") a scroll bar to drag, arrows to click,
  -- the wheel over the menu, and Up / Down / Page keys in the box
  local bar = CreateFrame("Slider", nil, menu)
  bar:SetOrientation("VERTICAL")
  bar:SetWidth(12)
  bar:SetPoint("TOPRIGHT", menu, "TOPRIGHT", -4, -32 - 14)
  bar:SetPoint("BOTTOMRIGHT", menu, "BOTTOMRIGHT", -4, 18 + 14)
  bar.bg = bar:CreateTexture(nil, "BACKGROUND")
  bar.bg:SetAllPoints(bar)
  bar.bg:SetTexture(U.WHITE)
  bar.bg:SetVertexColor(0, 0, 0, .5)
  bar.thumb = bar:CreateTexture(nil, "OVERLAY")
  bar.thumb:SetTexture(U.WHITE)
  bar.thumb:SetVertexColor(C.accent[1], C.accent[2], C.accent[3], .9)
  bar.thumb:SetWidth(12)
  bar.thumb:SetHeight(28)
  bar:SetThumbTexture(bar.thumb)
  bar:SetValueStep(1)
  bar:SetMinMaxValues(0, 0)
  bar:SetValue(0)
  bar:EnableMouseWheel(true)
  local function Arrow(up)
    local a = CreateFrame("Button", nil, menu)
    a:SetWidth(12)
    a:SetHeight(12)
    if up then a:SetPoint("BOTTOM", bar, "TOP", 0, 1) else a:SetPoint("TOP", bar, "BOTTOM", 0, -1) end
    local t = W.Font(a:CreateFontString(nil, "OVERLAY"), 10, C.text[1], C.text[2], C.text[3])
    t:SetPoint("CENTER", a, "CENTER", 0, 0)
    t:SetText(up and "^" or "v")
    a.hl = a:CreateTexture(nil, "ARTWORK")
    a.hl:SetAllPoints(a)
    a.hl:SetTexture(U.WHITE)
    a.hl:SetVertexColor(C.accent[1], C.accent[2], C.accent[3], .35)
    a.hl:Hide()
    a:SetScript("OnEnter", function() this.hl:Show() end)
    a:SetScript("OnLeave", function() this.hl:Hide() end)
    return a
  end
  local up, down = Arrow(true), Arrow(false)
  local Refresh
  local function Scroll(by)
    offset = offset + by
    Refresh()
  end
  up:SetScript("OnClick", function() Scroll(-3) end)
  down:SetScript("OnClick", function() Scroll(3) end)
  bar:SetScript("OnValueChanged", function()
    if bar.setting then return end
    local v = math.floor((this:GetValue() or 0) + .5)
    if v ~= offset then offset = v Refresh() end
  end)
  function Refresh()
    local total = table.getn(view)
    local maxoff = math.max(0, total - LONG_ROWS)
    if offset > maxoff then offset = maxoff end
    if offset < 0 then offset = 0 end
    bar.setting = true
    bar:SetMinMaxValues(0, maxoff)
    bar:SetValue(offset)
    bar.setting = nil
    if maxoff > 0 then bar:Show() up:Show() down:Show() else bar:Hide() up:Hide() down:Hide() end
    for i = 1, LONG_ROWS do
      local e, o = rows[i], view[offset + i]
      if o then
        e.opt, e.key = o, o.key
        e.t:SetFont(o.font or W.UIFont(), o.font and 13 or 11, (o.texture and not o.font) and "OUTLINE" or "")
        e.t:SetText(o.label)
        if o.group then e.t:SetTextColor(C.accent[1], C.accent[2], C.accent[3]) else e.t:SetTextColor(C.text[1], C.text[2], C.text[3]) end
        if o.texture then e.strip:SetTexture(o.texture) e.strip:Show() else e.strip:Hide() end
        e:Show()
      else
        e.opt = nil
        e:Hide()
      end
    end
    count:SetText(total == 0 and "nothing matches" or ((offset + 1) .. " - " .. math.min(offset + LONG_ROWS, total) .. " of " .. total))
  end
  -- (8 Nov 2026, user: clicking a row after scrolling "just picks any") the click takes focus from the box,
  -- OnFocus ran Filter, which put the list back at the top before the click landed - so the row under the
  -- mouse held another texture by then. Only a changed text filters (and scrolls) again; focus just repaints
  -- the hint.
  local lastQ
  local function Filter(force)
    local q = string.lower(box:GetText() or "")
    if q == "" and not box.typing then hint:Show() else hint:Hide() end
    if q == lastQ and not force then return end
    lastQ = q
    view = {}
    for _, o in ipairs(options) do
      if q == "" or string.find(string.lower(o.label or ""), q, 1, true) then table.insert(view, o) end
    end
    offset = 0
    Refresh()
  end
  local function Wheel() Scroll(-(tonumber(_G.arg1) or 0) * 3) end
  menu:SetScript("OnMouseWheel", Wheel)
  bar:SetScript("OnMouseWheel", Wheel)
  for i = 1, LONG_ROWS do
    local e = CreateFrame("Button", nil, menu)
    e:SetWidth(w - 8 - 16)
    e:SetHeight(17)
    e:SetPoint("TOPLEFT", menu, "TOPLEFT", 4, -32 - (i - 1) * 17)
    e:EnableMouseWheel(true)
    e:SetScript("OnMouseWheel", Wheel)
    e.strip = e:CreateTexture(nil, "BORDER")
    e.strip:SetVertexColor(.82, .84, .88, 1)
    e.strip:SetPoint("TOPLEFT", e, "TOPLEFT", 1, -2)
    e.strip:SetPoint("BOTTOMRIGHT", e, "BOTTOMRIGHT", -1, 2)
    e.strip:Hide()
    e.t = W.Font(e:CreateFontString(nil, "OVERLAY"), 11, C.text[1], C.text[2], C.text[3])
    e.t:SetPoint("LEFT", e, "LEFT", 6, 0)
    e.t:SetWidth(w - 36)
    e.t:SetJustifyH("LEFT")
    -- (hover: a see-through wash UNDER the words - a HIGHLIGHT layer drew solid over them)
    e.hl = e:CreateTexture(nil, "ARTWORK")
    e.hl:SetAllPoints(e)
    e.hl:SetTexture(U.WHITE)
    e.hl:SetVertexColor(C.accent[1], C.accent[2], C.accent[3], 0.35)
    e.hl:Hide()
    e:SetScript("OnEnter", function() if this.key ~= nil then this.hl:Show() end end)
    e:SetScript("OnLeave", function() this.hl:Hide() end)
    e:SetScript("OnClick", function()
      if this.key == nil then return end
      menu:Hide()
      onPick(this.key)
    end)
    rows[i] = e
  end
  box:SetScript("OnTextChanged", function() Filter() end)
  box:SetScript("OnEscapePressed", function() menu:Hide() end)
  -- (keys in the filter box: Up / Down a line, Page Up / Down a page)
  box:SetScript("OnKeyDown", function()
    local k = _G.arg1
    if k == "UP" then Scroll(-1) elseif k == "DOWN" then Scroll(1)
    elseif k == "PAGEUP" then Scroll(-LONG_ROWS) elseif k == "PAGEDOWN" then Scroll(LONG_ROWS) end
  end)
  -- (an edit box may hand the arrow keys over this way instead; a client without it refuses the script)
  pcall(box.SetScript, box, "OnArrowPressed", function()
    if _G.arg1 == "UP" then Scroll(-1) elseif _G.arg1 == "DOWN" then Scroll(1) end
  end)
  box:SetScript("OnEnterPressed", function()
    local o = view[1]
    if o and o.key ~= nil then menu:Hide() onPick(o.key) end
  end)
  box.OnFocus = function() Filter() end
  menu:SetScript("OnShow", function()
    box:SetText("")
    Filter(true)
    box:SetFocus()
  end)
  menu:SetScript("OnHide", function() box:ClearFocus() end)
  Filter(true)
  menu.rows, menu.box = rows, box
  return menu
end

-- (22 Dec 2026, user: "right clicks on areas similar to our cdm preview") a menu at the mouse with lists beside it.
-- lines() -> { label, fn, sub (function -> lines), on (tick), head, rule, red, tip, close (the click shuts it) }.
-- A pick applies at once and the menu stays open with fresh lines; it goes when the mouse has left it for a moment.
do
  local ROW = 19
  local function Panel()
    local f = CreateFrame("Frame", nil, UIParent)
    f:SetFrameStrata("FULLSCREEN_DIALOG")
    f:SetClampedToScreen(true)
    f:EnableMouse(true)
    W.Flat(f, C.card, 1, C.lineHi)
    f.rows = {}
    f:Hide()
    return f
  end
  local function Row(f, i)
    local r = f.rows[i]
    if r then return r end
    r = CreateFrame("Button", nil, f)
    r:SetHeight(ROW)
    r:SetPoint("TOPLEFT", f, "TOPLEFT", 1, -4 - (i - 1) * ROW)
    r:SetPoint("RIGHT", f, "RIGHT", -1, 0)
    r.hl = r:CreateTexture(nil, "BACKGROUND")
    r.hl:SetAllPoints(r)
    r.hl:SetTexture(U.WHITE)
    r.hl:SetVertexColor(C.accent[1], C.accent[2], C.accent[3], .25)
    r.hl:Hide()
    r.tick = r:CreateTexture(nil, "ARTWORK")
    r.tick:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
    r.tick:SetWidth(16)
    r.tick:SetHeight(16)
    r.tick:SetPoint("LEFT", r, "LEFT", 5, 0)
    r.text = W.Font(r:CreateFontString(nil, "OVERLAY"), 12, C.text[1], C.text[2], C.text[3])
    r.text:SetPoint("LEFT", r, "LEFT", 24, 0)
    r.text:SetPoint("RIGHT", r, "RIGHT", -22, 0)
    r.text:SetJustifyH("LEFT")
    r.more = W.Font(r:CreateFontString(nil, "OVERLAY"), 12, C.dim[1], C.dim[2], C.dim[3])
    r.more:SetPoint("RIGHT", r, "RIGHT", -8, 0)
    -- (a number or a choice: - value +, the wheel too)
    local function Step(sign, x)
      local b = W.Button(r, sign, 17, 15)
      b:SetPoint("RIGHT", r, "RIGHT", x, 0)
      b.dir = sign == "+" and 1 or -1
      b:SetScript("OnClick", function()
        local d = r.d
        if not d or not d.step then return end
        d.step(this.dir)
        W.TreeRefresh()
      end)
      b:Hide()
      return b
    end
    r.plus, r.minus = Step("+", -5), Step("-", -122)
    r.val = W.Font(r:CreateFontString(nil, "OVERLAY"), 11, 1, 1, 1)
    r.val:SetPoint("LEFT", r.minus, "RIGHT", 2, 0)
    r.val:SetPoint("RIGHT", r.plus, "LEFT", -2, 0)
    r.val:SetHeight(12)
    r.val:SetJustifyH("CENTER")
    r:SetScript("OnMouseWheel", function()
      local d = this.d
      if not d or not d.step then return end
      d.step((arg1 or 0) > 0 and 1 or -1)
      W.TreeRefresh()
    end)
    r.rule = r:CreateTexture(nil, "ARTWORK")
    r.rule:SetTexture(U.WHITE)
    r.rule:SetVertexColor(C.line[1], C.line[2], C.line[3], 1)
    r.rule:SetHeight(1)
    r.rule:SetPoint("LEFT", r, "LEFT", 8, 0)
    r.rule:SetPoint("RIGHT", r, "RIGHT", -8, 0)
    r:SetScript("OnEnter", function()
      local d = this.d
      if not d or d.rule then return end
      if d.fn or d.sub then this.hl:Show() end
      if d.tip then
        GameTooltip:SetOwner(this, "ANCHOR_NONE")
        GameTooltip:SetText(d.title or d.label, C.title[1], C.title[2], C.title[3])
        GameTooltip:AddLine(d.tip, 1, 1, 1, 1)
        GameTooltip:Show()
        W.TreeTip(this:GetParent())
      end
      if not d.head then W.TreeSub(this) end
    end)
    r:SetScript("OnLeave", function() this.hl:Hide() GameTooltip:Hide() end)
    r:SetScript("OnClick", function()
      local d = this.d
      if not d or not d.fn then return end
      local m = W.tree
      if d.close then m:Hide() end
      d.fn()
      if not d.close and m:IsShown() then W.TreeRefresh() end
    end)
    f.rows[i] = r
    return r
  end
  local function Fill(f, lines, w)
    f:SetWidth(lines.w or w)
    for i, d in ipairs(lines) do
      local r = Row(f, i)
      r.d = d
      r.text:SetText(d.rule and "" or d.label)
      local c = d.head and C.accent or d.red and { 1, .4, .4 } or C.text
      r.text:SetTextColor(c[1], c[2], c[3])
      r.text:SetPoint("LEFT", r, "LEFT", d.head and 9 or 24, 0)
      if d.step then r.plus:Show() r.minus:Show() else r.plus:Hide() r.minus:Hide() end
      r:EnableMouseWheel(d.step and true or false)
      r.val:SetText(d.val or "")
      r.text:SetPoint("RIGHT", r, "RIGHT", d.val and -142 or -22, 0)
      r.text:SetHeight(13)
      r.more:SetText(d.sub and not d.step and ">" or "")
      if d.on then r.tick:Show() else r.tick:Hide() end
      if d.rule then r.rule:Show() else r.rule:Hide() end
      r:Show()
    end
    for i = table.getn(lines) + 1, table.getn(f.rows) do f.rows[i].d = nil f.rows[i]:Hide() end
    f:SetHeight(table.getn(lines) * ROW + 8)
  end
  -- the tooltip never lies on the menu: under the panel the mouse is in, over it when there is no room
  function W.TreeTip(f)
    GameTooltip:ClearAllPoints()
    local s = (f:GetEffectiveScale() or 1) / (GameTooltip:GetEffectiveScale() or 1)
    if (f:GetBottom() or 0) * s > (GameTooltip:GetHeight() or 60) + 8 then
      GameTooltip:SetPoint("TOPLEFT", f, "BOTTOMLEFT", 0, -4)
    else
      GameTooltip:SetPoint("BOTTOMLEFT", f, "TOPLEFT", 0, 4)
    end
  end
  function W.TreeSub(row)
    local m = W.tree
    if row:GetParent() ~= m then return end
    if not row.d.sub then m.subAt = nil m.sub:Hide() return end
    m.subAt = row.i
    Fill(m.sub, row.d.sub(), 250)
    m.sub:ClearAllPoints()
    -- (no room at the right edge of the screen: on the other side, never over the menu)
    if (m:GetRight() or 0) + (m.sub:GetWidth() or 0) + 4 > (UIParent:GetRight() or (pfUI.api.ScreenSize()))
      and (m:GetLeft() or 0) > (m.sub:GetWidth() or 0) then
      m.sub:SetPoint("TOPRIGHT", row, "TOPLEFT", -2, 4)
    else
      m.sub:SetPoint("TOPLEFT", row, "TOPRIGHT", 2, 4)
    end
    m.sub:Show()
  end
  function W.TreeRefresh()
    local m = W.tree
    Fill(m, m.lines(), 236)
    for i, r in ipairs(m.rows) do r.i = i end
    local r = m.subAt and m.rows[m.subAt]
    if m.sub:IsShown() and r and r.d and r.d.sub then Fill(m.sub, r.d.sub(), 250) else m.sub:Hide() end
  end
  function W.TreeMenu(lines)
    local m = W.tree
    if not m then
      m = Panel()
      m.sub = Panel()
      m.sub:SetFrameLevel(m:GetFrameLevel() + 5)
      m:SetScript("OnUpdate", function()
        if MouseIsOver(this) or (this.sub:IsShown() and MouseIsOver(this.sub)) then this.away = 0 return end
        this.away = (this.away or 0) + (arg1 or 0)
        if this.away > 1.2 then this:Hide() end
      end)
      m:SetScript("OnHide", function() this.sub:Hide() end)
      table.insert(W.menus, m)
      W.tree = m
    end
    m:Hide()
    m.lines, m.away, m.subAt = lines, 0, nil
    m.sub:Hide()
    W.TreeRefresh()
    local x, y = GetCursorPosition()
    local s = UIParent:GetEffectiveScale() or 1
    m:ClearAllPoints()
    m:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", (x or 0) / s - 6, (y or 0) / s + 6)
    m:Show()
    return m
  end
end

-- ---------------------------------------------------------------- right-click on a preview = that part's settings
-- (22 Dec 2026, user: "fully interactable like the others right click options all menus can use right click options on
-- preview to help reduce UI load and make it clear what everything does!") The menu is made from the card's own
-- settings, so it never differs from the page. A part's click handler goes through W.ByClick / W.PartClick: a left
-- click opens its card as before, a right click turns the same call (plates OpenSection, O:Open) into the menu.
do
  local LONG = 20 -- a list longer than this is stepped through or picked on the page
  local function Options(c)
    local list = c.options
    if type(list) == "function" then list = list() end
    local out = {}
    for _, o in ipairs(type(list) == "table" and list or {}) do if o.key ~= nil then table.insert(out, o) end end
    return out
  end
  local function Plain(o) return W.T(o.label or tostring(o.key)) end
  -- one setting as a menu line; top: lists may open beside it
  function W.CtlLine(c, top)
    if c.kind == "head" then return { label = string.upper(W.T(c.label)), head = true } end
    local d = { label = W.T(c.label), tip = c.desc and W.T(c.desc) or nil }
    if c.kind == "check" then
      d.val = c.get() and "|cff55dd66" .. W.T("On") .. "|r" or "|cffe07070" .. W.T("Off") .. "|r"
      d.fn = function() c.set(not c.get()) Changed() end
    elseif c.kind == "slider" then
      local step = c.step or 1
      local v = tonumber(c.get()) or c.min
      d.val = c.fmt and c.fmt(v) or string.format("%." .. Decimals(step) .. "f", v)
      -- (a wide range moves in bigger steps: about 40 clicks from end to end)
      local jump = step * math.max(1, math.floor((c.max - c.min) / step / 40))
      d.step = function(dir)
        local n = (tonumber(c.get()) or c.min) + dir * jump
        n = c.min + math.floor((n - c.min) / step + .5) * step
        c.set(math.max(c.min, math.min(c.max, n)))
        Changed()
      end
    elseif c.kind == "drop" then
      local list, at = Options(c), nil
      local cur = c.get()
      for i, o in ipairs(list) do if o.key == cur then at = i end end
      d.val = at and string.gsub(Plain(list[at]), "%s*%(.-%)", "") or "-"
      d.step = function(dir)
        local n = table.getn(list)
        if n == 0 then return end
        local i = (at or (dir > 0 and 0 or 1)) + dir
        if i > n then i = 1 elseif i < 1 then i = n end
        c.set(list[i].key)
        Changed()
      end
      if top and table.getn(list) <= LONG then
        d.sub = function()
          local out, now = {}, c.get()
          for _, o in ipairs(Options(c)) do
            local key = o.key
            table.insert(out, { label = Plain(o), on = key == now, fn = function() c.set(key) Changed() end })
          end
          return out
        end
      end
    elseif c.kind == "color" then
      d.label = "|cff" .. string.gsub(W.Hex(c.get()), "#", "") .. "\226\150\160|r " .. d.label
      d.fn, d.close = c.pick, true
      if not c.pick then return nil end
    end
    return d
  end
  local function Add(out, ctls, top)
    local has = {}
    for _, c in ipairs(ctls or {}) do
      if c.label and not has[c.label] then
        local good, d = pcall(W.CtlLine, c, top)
        if good and d then
          if not d.head then has[c.label] = true end
          table.insert(out, d)
        end
      end
    end
  end
  -- key: the page; title: its card (nil = every card of the page, each a list); opt: back = function that puts the
  -- part back where it was, extra = more settings on top (W.Ctls), name = the menu's heading
  function W.PartMenu(key, title, opt)
    local O = B.Options
    if O.ALIAS and O.ALIAS[key] then key = O.ALIAS[key] end
    if not O.BUILD[key] then return end
    W.menuSeen = true -- (the First steps card ticks "Right-click a preview" by it)
    opt = opt or {}
    local p = O:Page(key)
    local card
    for _, c in ipairs(p.cards) do if c.title == title then card = c end end
    local function Go()
      W.CloseMenus()
      if card and pfUI.plates and pfUI.plates.OpenSection then pfUI.plates.OpenSection(key, title) else O:Open(key) end
    end
    return W.TreeMenu(function()
      local out = { w = 330 }
      table.insert(out, { label = W.T(opt.name or title or "Options"), head = true })
      if card then
        local all = {}
        for _, c in ipairs(opt.extra or {}) do table.insert(all, c) end
        local mine = {}
        for _, c in ipairs(all) do mine[c.label or ""] = true end
        for _, c in ipairs(card.ctls or {}) do if not mine[c.label or ""] then table.insert(all, c) end end
        Add(out, all, true)
      else
        local many = table.getn(p.cards) > 14
        for _, c in ipairs(p.cards) do
          local cc = c
          if c.ctls and not (many and c.advanced) then
            table.insert(out, { label = W.T(c.title), sub = function()
              local list = { w = 330 }
              Add(list, cc.ctls)
              return list
            end })
          end
        end
      end
      table.insert(out, { label = "", rule = true })
      if opt.back then
        table.insert(out, { label = W.T("Put it back"), tip = W.T("Its place and size as they were at first."), fn = function() opt.back() Changed() end })
      end
      table.insert(out, { label = W.T(card and "Open its page" or "Open this page"), fn = Go, close = true })
      return out
    end)
  end
  -- runs fn; on a right click every "open this card" in it shows the menu instead
  function W.ByClick(fn, opt)
    if _G.arg1 == "RightButton" then W.rightMenu = opt or {} end
    local good, err = pcall(fn)
    W.rightMenu = nil
    if not good then error(err, 0) end
  end
  function W.PartClick(b, fn, opt)
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    b:SetScript("OnClick", function() W.ByClick(fn, opt) end)
  end
  -- true when a right click asked: the menu is up, nothing else is to open
  function W.TakeRight(key, title)
    local opt = W.rightMenu
    if not opt then return false end
    W.rightMenu = nil
    W.PartMenu(key, title, opt)
    return true
  end
end

function W.Menu(anchor, options, width, onPick)
  if table.getn(options) > LONG_AFTER then return W.LongMenu(anchor, options, width, onPick) end
  local menu = CreateFrame("Frame", nil, UIParent)
  local n = table.getn(options)
  local cols = math.ceil(n / MENU_ROWS)
  local rows = math.min(n, MENU_ROWS)
  menu:SetWidth(width * cols)
  menu:SetFrameStrata("FULLSCREEN_DIALOG")
  menu:SetClampedToScreen(true)
  W.Flat(menu, C.card, 1, C.lineHi)
  menu:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -2)
  menu:Hide()
  W.MenuFit(menu, anchor)
  table.insert(W.menus, menu)
  for i = 1, n do
    local o = options[i]
    local col = math.floor((i - 1) / MENU_ROWS)
    local row = math.mod(i - 1, MENU_ROWS)
    local e = CreateFrame("Button", nil, menu)
    e:SetWidth(width - 8)
    e:SetHeight(17)
    e:SetPoint("TOPLEFT", menu, "TOPLEFT", 4 + col * width, -4 - row * 17)
    local t = W.Font(e:CreateFontString(nil, "OVERLAY"), 11, C.text[1], C.text[2], C.text[3])
    t:SetPoint("LEFT", e, "LEFT", 6, 0)
    t:SetWidth(width - 20)
    t:SetJustifyH("LEFT")
    if o.font then t:SetFont(o.font, 13, "") end
    -- (octo) an icon shows as a small square before its name
    if o.icon then
      local ic = e:CreateTexture(nil, "ARTWORK")
      ic:SetTexture(o.icon)
      ic:SetWidth(14)
      ic:SetHeight(14)
      ic:SetPoint("LEFT", e, "LEFT", 4, 0)
      if o.iconColor then ic:SetVertexColor(o.iconColor[1], o.iconColor[2], o.iconColor[3]) end
      t:SetPoint("LEFT", e, "LEFT", 24, 0)
    end
    -- (octo) a texture shows as a strip behind its name
    if o.texture then
      local s = e:CreateTexture(nil, "BORDER")
      s:SetTexture(o.texture)
      s:SetVertexColor(.82, .84, .88, 1)
      s:SetPoint("TOPLEFT", e, "TOPLEFT", 1, -2)
      s:SetPoint("BOTTOMRIGHT", e, "BOTTOMRIGHT", -1, 2)
      t:SetFont(W.UIFont(), 11, "OUTLINE")
    end
    if o.group then t:SetTextColor(C.accent[1], C.accent[2], C.accent[3]) end
    t:SetText(o.label)
    if o.key ~= nil then
      local hl = e:CreateTexture(nil, "HIGHLIGHT")
      hl:SetAllPoints(e)
      hl:SetTexture(U.WHITE)
      hl:SetVertexColor(C.accent[1], C.accent[2], C.accent[3], 0.25)
      e.key = o.key
      e:SetScript("OnClick", function()
        menu:Hide()
        onPick(this.key)
      end)
    end
    -- (octo, 26 Oct 2026) an entry with a tip explains itself on hover
    if o.tip then
      e.tipTitle, e.tipText = o.label, o.tip
      e:SetScript("OnEnter", function()
        GameTooltip:SetOwner(menu, "ANCHOR_NONE")
        GameTooltip:SetPoint("TOPLEFT", menu, "TOPRIGHT", 4, 0)
        GameTooltip:SetText(this.tipTitle, C.title[1], C.title[2], C.title[3])
        GameTooltip:AddLine(this.tipText, 1, 1, 1, 1)
        GameTooltip:Show()
      end)
      e:SetScript("OnLeave", function() GameTooltip:Hide() end)
    end
  end
  menu:SetHeight(rows * 17 + 8)
  return menu
end

-- A flat dropdown box with a small arrow. Returns the frame, its text, and
-- the button (twice: callers may want the arrow and the box apart).
function W.DropBox(parent, width)
  local f = CreateFrame("Button", nil, parent)
  f:SetWidth(width)
  f:SetHeight(20)
  W.Flat(f, C.field, 1, C.line)
  Hover(f, 0.05)
  local text = W.Font(f:CreateFontString(nil, "OVERLAY"), 11, C.text[1], C.text[2], C.text[3])
  text:SetPoint("LEFT", f, "LEFT", 7, 0)
  text:SetPoint("RIGHT", f, "RIGHT", -20, 0)
  text:SetJustifyH("LEFT")
  local arrow = W.Arrow(f, 9, "down")
  arrow:SetPoint("RIGHT", f, "RIGHT", -7, 0)
  return f, text, f, f
end

-- A compact dropdown for custom rows: options { { key, label } }.
function W.MiniDrop(parent, width, options, get, set, menuWidth)
  local f, text, btn, hit = W.DropBox(parent, width)
  -- options may be a function: the list is read again each time the menu
  -- opens, so things made since (a new gear set) are in it (24 Oct 2026)
  local list = options
  local function Opts()
    if type(list) == "function" then return list() or {} end
    return list
  end
  local function Sig(o)
    local s = ""
    for i = 1, table.getn(o) do s = s .. tostring(o[i].key) .. "\1" .. tostring(o[i].label) .. "\2" end
    return s
  end
  local menu, sig
  local function Build()
    local o = Opts()
    local s = Sig(o)
    if menu and s == sig then return end
    if menu then menu:Hide() end
    sig = s
    -- (21 Dec 2026) as wide as its box, wider only when a name needs it
    local mw = menuWidth
    if not mw then
      mw = math.max(width, 120)
      f.measure = f.measure or W.Font(f:CreateFontString(nil, "OVERLAY"), 11, 1, 1, 1)
      for i = 1, table.getn(o) do
        f.measure:SetText(tostring(o[i].label or ""))
        mw = math.max(mw, math.min(320, (tonumber(f.measure:GetStringWidth()) or 0) + (o[i].icon and 52 or 32)))
      end
      f.measure:SetText("")
      f.measure:Hide()
    end
    menu = W.Menu(f, o, mw, function(k)
      set(k)
      Changed()
    end)
  end
  -- (22 Dec 2026) the list is made on the first click: a page used to make every list of every box on it when it opened
  -- (Messages and sounds alone: over a thousand frames nobody had asked for)
  local function Toggle()
    Build()
    local open = menu:IsShown()
    W.CloseMenus()
    if not open then menu:Show() end
  end
  btn:SetScript("OnClick", Toggle)
  f.MenuOf = function() Build() return menu end
  -- (octo) the picked texture shows in the box too
  local sample = f:CreateTexture(nil, "BORDER")
  sample:SetPoint("TOPLEFT", f, "TOPLEFT", 2, -2)
  sample:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -18, 2)
  sample:SetVertexColor(.82, .84, .88, 1)
  sample:Hide()
  local icon = f:CreateTexture(nil, "ARTWORK")
  icon:SetWidth(14)
  icon:SetHeight(14)
  icon:SetPoint("LEFT", f, "LEFT", 4, 0)
  icon:Hide()
  local function Refresh()
    local k = get()
    sample:Hide()
    icon:Hide()
    text:SetPoint("LEFT", f, "LEFT", 7, 0)
    local options = Opts()
    for i = 1, table.getn(options) do
      local o = options[i]
      if o.key == k then
        W.Font(text, 11, C.text[1], C.text[2], C.text[3])
        if o.font then text:SetFont(o.font, 12, "") end
        if o.texture then
          sample:SetTexture(o.texture)
          sample:Show()
          text:SetFont(W.UIFont(), 11, "OUTLINE")
        end
        if o.icon then
          icon:SetTexture(o.icon)
          if o.iconColor then icon:SetVertexColor(o.iconColor[1], o.iconColor[2], o.iconColor[3]) else icon:SetVertexColor(1, 1, 1) end
          icon:Show()
          text:SetPoint("LEFT", f, "LEFT", 24, 0)
        end
        text:SetText(o.label)
        return
      end
    end
    -- (8 Nov 2026: the Profiles card showed "nil") nothing picked = a grey hint
    if k == nil then
      W.Font(text, 11, C.dim[1], C.dim[2], C.dim[3])
      text:SetText("Pick one...")
      return
    end
    W.Font(text, 11, C.text[1], C.text[2], C.text[3])
    text:SetText(tostring(k))
  end
  return f, Refresh, hit
end

-- A key binding set right here: click, press a key (with Shift / Ctrl / Alt).
-- Escape cancels, right-click clears.
local nkey = 0
local function KeyName(action)
  local k = GetBindingKey and GetBindingKey(action)
  return k or "Not set"
end
function W.KeyBind(p, label, desc, action)
  local row = W.Row(p, 26, 0, 6)
  local lab = Label(row, label)
  HoverArea(row, lab, label, desc)
  nkey = nkey + 1
  local b = W.Button(row, KeyName(action), 150, 22, Name("Key" .. nkey))
  b:SetPoint("LEFT", row, "LEFT", CTRL + 2, 0)
  b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  local function Show()
    b:SetText(KeyName(action))
  end
  local function Stop()
    b.waiting = nil
    b:EnableKeyboard(false)
    W.Pick(b, false)
    b.label:SetTextColor(C.text[1], C.text[2], C.text[3])
    Show()
  end
  b:SetScript("OnClick", function()
    if arg1 == "RightButton" then
      local k1, k2 = GetBindingKey(action)
      if k1 then SetBinding(k1) end
      if k2 then SetBinding(k2) end
      SaveBindings(GetCurrentBindingSet and GetCurrentBindingSet() or 1)
      Stop()
      return
    end
    b.waiting = true
    b:EnableKeyboard(true)
    W.Pick(b, true)
    b:SetText("Press a key...")
  end)
  b:SetScript("OnKeyDown", function()
    if not this.waiting then return end
    local key = arg1
    if key == "ESCAPE" then Stop() return end
    if key == "SHIFT" or key == "CTRL" or key == "ALT" or key == "UNKNOWN" then return end
    if IsShiftKeyDown() then key = "SHIFT-" .. key end
    if IsControlKeyDown() then key = "CTRL-" .. key end
    if IsAltKeyDown() then key = "ALT-" .. key end
    local old = GetBindingAction(key)
    local k1, k2 = GetBindingKey(action)
    if k1 then SetBinding(k1) end
    if k2 then SetBinding(k2) end
    SetBinding(key, action)
    SaveBindings(GetCurrentBindingSet and GetCurrentBindingSet() or 1)
    if old and old ~= "" and old ~= action then
      B:Print(key .. " was \"" .. (GetBindingText and GetBindingText(old, "BINDING_NAME_") or old) .. "\" - it is now this key.")
    end
    Stop()
  end)
  b:SetScript("OnHide", function() if this.waiting then Stop() end end)
  W.Tip(b, label, (desc and (desc .. "\n\n") or "") .. "Click, then press the key you want (Shift, Ctrl and Alt work too). "
    .. "Escape cancels, right-click clears.")
  Index(p, label, desc, row)
  Track(p, { Refresh = Show })
  return b
end

-- options: { { key = ..., label = ... }, ... }
function W.Dropdown(p, label, desc, options, get, set)
  if Ctl(p, { kind = "drop", label = label, desc = desc, get = get, set = set, options = options }) then return end
  -- (8 Nov 2026) one line: label left, the box right
  local row, c, lab = SettingRow(p, label)
  local dw = 180 -- = slider (120) + gap + number box: right-hand controls share one left edge
  local full = LabelWidth(lab) > HALF - 36 - dw
  if c.width < HALF then
    -- a narrow column: the box takes what the label leaves
    full = false
    dw = math.max(80, c.width - LabelWidth(lab) - 36)
  elseif full then row:SetWidth(math.min(c.width, COL2 + HALF)) dw = 280 end
  RowHit(row, lab, label, desc)
  local f, Refresh, hit = W.MiniDrop(row, dw, options, get, set)
  f:SetPoint("RIGHT", row, "RIGHT", -10, 0)
  W.Tip(hit, label, desc)
  c.lastRow, row.ctrlW = row, dw
  if full then Put(c, row, 0, 1) else PutHalf(c, row, 1) end
  Index(p, label, desc, row)
  Track(p, { Refresh = Refresh })
  return f
end

-- A flat colour swatch; get() -> r, g, b, a.
function W.Swatch(parent, size)
  local sw = CreateFrame("Button", nil, parent)
  sw:SetWidth(size or 18)
  sw:SetHeight(size or 18)
  W.Flat(sw, C.field, 1, C.lineHi)
  local fill = sw:CreateTexture(nil, "ARTWORK")
  fill:SetTexture(U.WHITE)
  fill:SetPoint("TOPLEFT", sw, "TOPLEFT", 2, -2)
  fill:SetPoint("BOTTOMRIGHT", sw, "BOTTOMRIGHT", -2, 2)
  Hover(sw, 0.2)
  sw.fill = fill
  return sw
end

-- (23 Nov 2026, Javelin: "a specific default button that sets the specific color back to its default ... and/or the
-- option to set colors manually by a string like #11111") Every colour picker, ours and pfUI's, gets a strip under
-- it: a hex box (#rrggbb, follows the wheel, Enter = use it) and "Default" when whoever opened the picker said what
-- the default is (ColorPickerFrame.octoDefault = { r, g, b, a }, cleared when the picker closes). Both only move the
-- wheel: Okay keeps it, Cancel puts back what it was, as with the wheel itself.

-- "r,g,b[,a]" string, or r, g, b, a numbers -> r, g, b, a (nil when it is not a colour)
function W.ColorOf(r, g, b, a)
  if type(r) == "table" then r, g, b, a = r[1], r[2], r[3], r[4] end
  if type(r) == "string" then
    local _, _, sr, sg, sb, sa = string.find(r, "^%s*([%d%.]+)%s*,%s*([%d%.]+)%s*,%s*([%d%.]+)%s*,?%s*([%d%.]*)")
    if not sr then return nil end
    r, g, b, a = tonumber(sr), tonumber(sg), tonumber(sb), tonumber(sa)
  end
  if type(r) ~= "number" or type(g) ~= "number" or type(b) ~= "number" then return nil end
  return r, g, b, a or 1
end

function W.Hex(r, g, b)
  local function H(v) return math.floor(math.max(0, math.min(1, v or 0)) * 255 + .5) end
  return string.format("#%02x%02x%02x", H(r), H(g), H(b))
end

-- "#11aaff", "11aaff", "#1af" -> r, g, b (0-1); nil when it is not one
function W.FromHex(s)
  if type(s) ~= "string" then return nil end
  s = string.gsub(string.gsub(s, "%s", ""), "^#", "")
  s = string.gsub(s, "^0[xX]", "")
  if string.len(s) == 3 and not string.find(s, "[^%x]") then
    s = string.sub(s, 1, 1) .. string.sub(s, 1, 1) .. string.sub(s, 2, 2) .. string.sub(s, 2, 2)
      .. string.sub(s, 3, 3) .. string.sub(s, 3, 3)
  end
  if string.len(s) ~= 6 or string.find(s, "[^%x]") then return nil end
  return tonumber(string.sub(s, 1, 2), 16) / 255, tonumber(string.sub(s, 3, 4), 16) / 255,
    tonumber(string.sub(s, 5, 6), 16) / 255
end

-- puts the picker's wheel (and opacity) on r, g, b, a; its own OnColorSelect shows it live
function W.PickerSet(r, g, b, a)
  local cp = ColorPickerFrame
  if not cp or not r then return end
  cp:SetColorRGB(r, g, b)
  if cp.hasOpacity and a and OpacitySliderFrame and OpacitySliderFrame.SetValue then
    OpacitySliderFrame:SetValue(1 - a)
    if cp.opacityFunc then cp.opacityFunc() end
  end
  if cp.func then cp.func() end
  if W.pickerStrip then W.pickerStrip.Sync() end
end

-- (3 Dec 2026, user: "colour picker needs to be amazing ... it should be clear what you are editing") the strip grew
-- into a panel: EDITING <page > card > setting> on top, Was -> Now chips (click Was = undo to how it opened), the hex
-- box and Default, then one-click swatches: class colours, common colours and the last 10 colours you kept (Okay).
-- Openers say what is edited with W.PickerWhat(text) (ColorPickerFrame.octoWhat, cleared when it closes).
W.PICKER_COMMON = {
  { "Hostile red", 1, .25, .25 }, { "Neutral yellow", 1, .85, .1 }, { "Friendly green", .25, 1, .3 },
  { "Player blue", .2, .6, 1 }, { "White", 1, 1, 1 }, { "Light grey", .7, .7, .7 }, { "Dark grey", .3, .3, .3 },
  { "Black", 0, 0, 0 }, { "Gold", 1, .82, 0 }, { "Orange", 1, .5, 0 }, { "Purple", .64, .21, .93 },
  { "Pink", 1, .4, .7 }, { "Cyan", 0, .9, 1 },
}
W.PICKER_CLASSES = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" }

local function PickerStore()
  if type(pfUI_cache) ~= "table" then return { recent = {} } end
  pfUI_cache.octopicker = pfUI_cache.octopicker or {}
  pfUI_cache.octopicker.recent = pfUI_cache.octopicker.recent or {}
  return pfUI_cache.octopicker
end

-- a colour kept with Okay goes first in Recent (same colour twice = moved up, 10 kept)
function W.PickerRemember(r, g, b)
  if not r then return end
  local list = PickerStore().recent
  local hex = W.Hex(r, g, b)
  for i = table.getn(list), 1, -1 do
    if W.Hex(list[i][1], list[i][2], list[i][3]) == hex then table.remove(list, i) end
  end
  table.insert(list, 1, { r, g, b })
  while table.getn(list) > 10 do table.remove(list) end
  if W.pickerStrip and W.pickerStrip.Recent then W.pickerStrip.Recent() end
end

function W.PickerWhat(text)
  if ColorPickerFrame then ColorPickerFrame.octoWhat = text end
  if W.pickerStrip and W.pickerStrip.what then W.pickerStrip.what:SetText(text or "Pick a colour") end
end

-- "Page > Card > Setting" for the picker's EDITING line
function W.ColorWhere(p, label)
  local parts = {}
  local page = p and p.title
  local card = p and p.cur and p.cur.title
  if page and page ~= "" then table.insert(parts, W.T(page)) end
  if card and card ~= "" and card ~= page then table.insert(parts, W.T(card)) end
  table.insert(parts, "|cffffffff" .. W.T(label or "Colour") .. "|r")
  return "|cffaaaaaa" .. table.concat(parts, "  >  ") .. "|r"
end

function W.PickerExtras()
  local cp = ColorPickerFrame
  if W.pickerStrip or not cp then return W.pickerStrip end
  local s = CreateFrame("Frame", "pfOctoColorPickerStrip", cp)
  W.pickerStrip = s
  s:SetHeight(150)
  s:SetPoint("TOPLEFT", cp, "BOTTOMLEFT", 0, -4)
  s:SetPoint("TOPRIGHT", cp, "BOTTOMRIGHT", 0, -4)
  s:EnableMouse(true)
  W.Flat(s, C.panel or C.btn, 1, C.line)

  -- EDITING: what this colour is for
  local ed = W.Font(s:CreateFontString(nil, "OVERLAY"), 10, C.accent[1], C.accent[2], C.accent[3])
  ed:SetPoint("TOPLEFT", s, "TOPLEFT", 10, -9)
  ed:SetText("EDITING")
  local what = W.Font(s:CreateFontString(nil, "OVERLAY"), 12, 1, 1, 1)
  what:SetPoint("LEFT", ed, "RIGHT", 8, 0)
  what:SetPoint("RIGHT", s, "RIGHT", -10, 0)
  what:SetJustifyH("LEFT")
  s.what = what
  local sep = W.Fill(s, C.line, 1, "ARTWORK")
  sep:SetHeight(1)
  sep:SetPoint("TOPLEFT", s, "TOPLEFT", 8, -24)
  sep:SetPoint("TOPRIGHT", s, "TOPRIGHT", -8, -24)

  -- a clickable colour chip
  local function Chip(parent, w, h, name, r, g, b)
    local c = W.Swatch(parent, h)
    c:SetWidth(w)
    c.fill:SetVertexColor(r or 1, g or 1, b or 1)
    c.r, c.g, c.b, c.name = r, g, b, name
    c:SetScript("OnEnter", function()
      GameTooltip:SetOwner(this, "ANCHOR_TOP")
      GameTooltip:AddLine(this.name or "Colour", C.title[1], C.title[2], C.title[3])
      if this.r then GameTooltip:AddLine(W.Hex(this.r, this.g, this.b) .. "  -  click to use it", 1, 1, 1) end
      GameTooltip:Show()
    end)
    c:SetScript("OnLeave", function() GameTooltip:Hide() end)
    c:SetScript("OnClick", function() if this.r then W.PickerSet(this.r, this.g, this.b, nil) end end)
    return c
  end

  -- Was -> Now, hex, Default
  local wasL = W.Font(s:CreateFontString(nil, "OVERLAY"), 10, C.dim[1], C.dim[2], C.dim[3])
  wasL:SetPoint("TOPLEFT", s, "TOPLEFT", 10, -36)
  wasL:SetText("Was")
  local was = Chip(s, 34, 20, "Was (how it opened)")
  was:SetPoint("LEFT", wasL, "RIGHT", 5, 0)
  s.was = was
  local arrow = W.Font(s:CreateFontString(nil, "OVERLAY"), 12, C.dim[1], C.dim[2], C.dim[3])
  arrow:SetPoint("LEFT", was, "RIGHT", 5, 0)
  arrow:SetText(">")
  local nowL = W.Font(s:CreateFontString(nil, "OVERLAY"), 10, C.dim[1], C.dim[2], C.dim[3])
  nowL:SetPoint("LEFT", arrow, "RIGHT", 5, 0)
  nowL:SetText("Now")
  local now = W.Swatch(s, 20)
  now:SetWidth(34)
  now:SetPoint("LEFT", nowL, "RIGHT", 5, 0)
  now:EnableMouse(false)
  s.now = now
  local label = W.Font(s:CreateFontString(nil, "OVERLAY"), 10, C.dim[1], C.dim[2], C.dim[3])
  label:SetPoint("LEFT", now, "RIGHT", 10, 0)
  label:SetText("Hex")
  local box = W.EditBox(s, 74, "pfOctoColorPickerHex")
  box:SetPoint("LEFT", label, "RIGHT", 5, 0)
  box:SetMaxLetters(9)
  s.box = box
  local def = W.Button(s, "Default", 62, 20)
  def:SetPoint("TOPRIGHT", s, "TOPRIGHT", -8, -32)
  s.def = def
  local note = W.Font(s:CreateFontString(nil, "OVERLAY"), 10, 1, .35, .35)
  note:SetPoint("TOPLEFT", box, "BOTTOMLEFT", 0, -1)
  note:SetJustifyH("LEFT")
  s.note = note

  -- palettes: Class, Common, Recent
  local y = -62
  local function Line(title)
    local t = W.Font(s:CreateFontString(nil, "OVERLAY"), 10, C.dim[1], C.dim[2], C.dim[3])
    t:SetPoint("TOPLEFT", s, "TOPLEFT", 10, y - 3)
    t:SetText(title)
    local top = y
    y = y - 24
    return top
  end
  local CHIP, GAP, X0 = 18, 4, 62
  local top = Line("Class")
  local cc = RAID_CLASS_COLORS or {}
  for i = 1, table.getn(W.PICKER_CLASSES) do
    local k = W.PICKER_CLASSES[i]
    local col = cc[k]
    if col and col.r then
      local name = string.upper(string.sub(k, 1, 1)) .. string.lower(string.sub(k, 2))
      local c = Chip(s, CHIP, CHIP, name, col.r, col.g, col.b)
      c:SetPoint("TOPLEFT", s, "TOPLEFT", X0 + (i - 1) * (CHIP + GAP), top)
    end
  end
  top = Line("Common")
  for i = 1, table.getn(W.PICKER_COMMON) do
    local d = W.PICKER_COMMON[i]
    local c = Chip(s, CHIP, CHIP, d[1], d[2], d[3], d[4])
    c:SetPoint("TOPLEFT", s, "TOPLEFT", X0 + (i - 1) * (CHIP + GAP), top)
  end
  top = Line("Recent")
  local recent, none = {}, W.Font(s:CreateFontString(nil, "OVERLAY"), 10, C.dim[1], C.dim[2], C.dim[3])
  none:SetPoint("TOPLEFT", s, "TOPLEFT", X0, top - 3)
  none:SetText("colours you keep with Okay show here")
  for i = 1, 10 do
    local c = Chip(s, CHIP, CHIP, "Recent colour")
    c:SetPoint("TOPLEFT", s, "TOPLEFT", X0 + (i - 1) * (CHIP + GAP), top)
    c:Hide()
    recent[i] = c
  end
  s.recent = recent
  function s.Recent()
    local list = PickerStore().recent
    for i = 1, 10 do
      local d = list[i]
      if d then
        recent[i].r, recent[i].g, recent[i].b = d[1], d[2], d[3]
        recent[i].fill:SetVertexColor(d[1], d[2], d[3])
        recent[i]:Show()
      else
        recent[i]:Hide()
      end
    end
    if list[1] then none:Hide() else none:Show() end
  end
  s:SetHeight(-y + 6)

  function s.Sync()
    local r, g, b = cp:GetColorRGB()
    now.fill:SetVertexColor(r, g, b)
    if box.typing then return end
    box:SetText(W.Hex(r, g, b))
    box:SetTextColor(C.text[1], C.text[2], C.text[3])
    note:SetText("")
  end
  local function Use()
    local r, g, b = W.FromHex(box:GetText())
    if not r then
      box:SetTextColor(1, .35, .35)
      note:SetText("Not a colour")
      return
    end
    W.PickerSet(r, g, b, nil)
    box:ClearFocus()
    s.Sync()
  end
  box:SetScript("OnEnterPressed", Use)
  box:SetScript("OnEscapePressed", function() this:ClearFocus() s.Sync() end)
  -- (29 Nov 2026, Javelin: "trying to apply a chat color by hex ... doesnt apply the color after clicking 'okay'") the
  -- box only acted on Enter, so a typed colour and then Okay kept the old one. A full colour now shows on the wheel as
  -- it is typed (6 or 3 signs), and Okay takes what is in the box first.
  local changed = box:GetScript("OnTextChanged")
  box:SetScript("OnTextChanged", function()
    if changed then changed() end
    if not this.typing then return end
    local t = string.gsub(string.gsub(this:GetText() or "", "%s", ""), "^#", "")
    if string.len(t) ~= 6 and string.len(t) ~= 3 then return end
    local r, g, b = W.FromHex(t)
    if r then
      W.PickerSet(r, g, b, nil)
      this:SetTextColor(C.text[1], C.text[2], C.text[3])
      note:SetText("")
    end
  end)
  if ColorPickerOkayButton and not ColorPickerOkayButton.octoHex then
    ColorPickerOkayButton.octoHex = true
    local okay = ColorPickerOkayButton:GetScript("OnClick")
    ColorPickerOkayButton:SetScript("OnClick", function()
      local r, g, b = W.FromHex(box:GetText())
      if r then
        local cr, cg, cb = cp:GetColorRGB()
        if math.abs(r - cr) + math.abs(g - cg) + math.abs(b - cb) > .004 then
          box.typing = nil
          W.PickerSet(r, g, b, nil)
        end
      end
      box:ClearFocus()
      W.PickerRemember(cp:GetColorRGB())
      if okay then okay() end
    end)
  end
  was:SetScript("OnClick", function()
    if this.r then W.PickerSet(this.r, this.g, this.b, this.a) end
  end)
  W.Tip(was, "Was", "How this colour was when the picker opened. Click to go back to it.")
  W.Tip(box, "Hex colour", "Type a colour like #ff8800 (or #f80): it shows on the wheel at once, and Okay keeps it.")
  def:SetScript("OnClick", function()
    local d = cp.octoDefault
    if not d then return end
    W.PickerSet(d[1], d[2], d[3], d[4])
  end)
  W.Tip(def, "Default", "Puts this colour back to what it was when UpsiUI was new. Okay keeps it, Cancel goes back.")
  local select = cp:GetScript("OnColorSelect")
  cp:SetScript("OnColorSelect", function()
    if select then select() end
    s.Sync()
  end)
  local show = cp:GetScript("OnShow")
  -- also called by openers when the picker was open already (no OnShow then)
  function s.Opened()
    if cp.octoDefault then def:Show() else def:Hide() end
    what:SetText(cp.octoWhat or "Pick a colour")
    local r, g, b = cp:GetColorRGB()
    local a
    if cp.hasOpacity and OpacitySliderFrame and OpacitySliderFrame.GetValue then
      a = 1 - (OpacitySliderFrame:GetValue() or 0)
    end
    was.r, was.g, was.b, was.a = r, g, b, a
    was.fill:SetVertexColor(r, g, b)
    s.Recent()
    s.Sync()
  end
  cp:SetScript("OnShow", function()
    if show then show() end
    s.Opened()
  end)
  local hide = cp:GetScript("OnHide")
  cp:SetScript("OnHide", function()
    if hide then hide() end
    cp.octoDefault = nil
    cp.octoWhat = nil
    box:ClearFocus()
  end)
  return s
end

-- before ShowUIPanel(ColorPickerFrame): the strip, and the default (any form W.ColorOf reads, or nil = no button)
function W.PickerDefault(r, g, b, a)
  W.PickerExtras()
  local dr, dg, db, da = W.ColorOf(r, g, b, a)
  ColorPickerFrame.octoDefault = dr and { dr, dg, db, da } or nil
  if W.pickerStrip then
    if dr then W.pickerStrip.def:Show() else W.pickerStrip.def:Hide() end
  end
end

-- every picker gets the hex box, whoever opens it (Default only shows when the opener gave one)
pcall(W.PickerExtras)

-- def (optional): the default colour - a function returning a "r,g,b,a" string or r, g, b, a, or such a value.
-- Right-click the swatch = back to the default at once.
-- the swatch's clicks: left = the colour wheel, right = the default; returns Apply (repaint) and the tooltip text
local function BindSwatch(sw, label, desc, get, set, def, where)
  local function Apply()
    sw.fill:SetVertexColor(get())
    if sw.hex then sw.hex:SetText(string.upper(W.Hex(get()))) end
  end
  local function Def()
    if type(def) == "function" then return W.ColorOf(def()) end
    return W.ColorOf(def)
  end
  local tip = desc or "Click to pick a colour."
  if def then tip = tip .. "\n|cff999999Right-click: back to the default.|r" end
  sw:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  sw:SetScript("OnClick", function()
    if arg1 == "RightButton" then
      local dr, dg, db, da = Def()
      if dr then
        set(dr, dg, db, da)
        Apply()
      end
      return
    end
    W.PickerDefault(Def())
    W.PickerWhat(where or W.T(label or "Colour"))
    local r, g, b, a = get()
    ColorPickerFrame.func = function()
      local nr, ng, nb = ColorPickerFrame:GetColorRGB()
      set(nr, ng, nb, 1 - OpacitySliderFrame:GetValue())
      Apply()
    end
    ColorPickerFrame.opacityFunc = ColorPickerFrame.func
    ColorPickerFrame.cancelFunc = function()
      set(r, g, b, a)
      Apply()
    end
    ColorPickerFrame.hasOpacity = 1
    ColorPickerFrame.opacity = 1 - (a or 1)
    ColorPickerFrame:SetColorRGB(r, g, b)
    ColorPickerFrame:SetFrameStrata("FULLSCREEN_DIALOG")
    local open = ColorPickerFrame:IsShown()
    ShowUIPanel(ColorPickerFrame)
    if open and W.pickerStrip and W.pickerStrip.Opened then W.pickerStrip.Opened() end
  end)
  W.Tip(sw, label, tip)
  return Apply, tip
end

-- ---------------------------------------------------------------- inline extras (24 Nov 2026)
-- EllesmereUI-like rows (user: "keep all our options but make stuff just more simple"): a row can carry more than
-- its own control. W.AddColor puts a colour swatch on the row just made, left of its control ("My own colour
-- [swatch] [switch]" on one line instead of two rows); W.More puts a "..." there that opens a small panel with the
-- row's lesser settings (positions, offsets, fine tuning), built with the usual widgets. Both go on Cur(p).lastRow.
local function Inline(c, w)
  local row = c.lastRow
  if not row then return end
  local x = 10 + (row.ctrlW or 0) + 8 + (row.inlineW or 0)
  row.inlineW = (row.inlineW or 0) + w + 6
  return row, x
end

function W.AddColor(p, label, desc, get, set, def)
  local c = Cur(p)
  local row, x = Inline(c, 18)
  if not row then return end
  local sw = W.Swatch(row, 18)
  sw:SetPoint("RIGHT", row, "RIGHT", -x, 0)
  local rowName = row.label and row.label:GetText()
  local where = W.ColorWhere(p, (rowName and rowName ~= "" and rowName ~= label) and (rowName .. ": " .. W.T(label)) or label)
  local Apply = BindSwatch(sw, label, desc, get, set, def, where)
  if W.ColorMade then W.ColorMade(label, get) end
  Index(p, label, desc, row)
  Track(p, { Refresh = Apply })
  return sw
end

-- The "..." panel: build(q) adds widgets to q as to a page (one column). They are made at once (Find a setting finds
-- them, as part of the row they hang on), the panel shows under the row on a click. One panel open at a time.
function W.More(p, title, build, tip)
  local c = Cur(p)
  local row, x = Inline(c, 14)
  if not row then return end
  local b = CreateFrame("Button", nil, row)
  b:SetWidth(14)
  b:SetHeight(24)
  b:SetPoint("RIGHT", row, "RIGHT", -x, 0)
  local dots = {}
  for i = 1, 3 do
    local d = b:CreateTexture(nil, "ARTWORK")
    d:SetTexture(U.WHITE)
    d:SetWidth(3)
    d:SetHeight(3)
    d:SetPoint("CENTER", b, "CENTER", 0, (2 - i) * 5)
    dots[i] = d
  end
  local function Paint(hot)
    local col = hot and C.accent or C.dim
    for i = 1, 3 do dots[i]:SetVertexColor(col[1], col[2], col[3], 1) end
  end
  Paint()

  local pop = CreateFrame("Frame", nil, UIParent)
  pop:Hide()
  pop:SetFrameStrata("FULLSCREEN")
  pop:SetFrameLevel(40)
  pop:SetWidth(HALF + 20)
  pop:SetHeight(60)
  pop:SetClampedToScreen(true)
  pop:EnableMouse(true)
  W.Flat(pop, C.panel, .98, C.lineHi)
  local head = W.Font(pop:CreateFontString(nil, "OVERLAY"), 10, C.label[1], C.label[2], C.label[3])
  head:SetPoint("TOPLEFT", pop, "TOPLEFT", 10, -8)
  head:SetText(W.Caps(title))
  local x2 = CreateFrame("Button", nil, pop)
  x2:SetWidth(18)
  x2:SetHeight(18)
  x2:SetPoint("TOPRIGHT", pop, "TOPRIGHT", -4, -3)
  local xt = W.Font(x2:CreateFontString(nil, "OVERLAY"), 12, C.dim[1], C.dim[2], C.dim[3])
  xt:SetPoint("CENTER", x2, "CENTER", 0, 0)
  xt:SetText("x")
  x2:SetScript("OnEnter", function() xt:SetTextColor(1, 1, 1) end)
  x2:SetScript("OnLeave", function() xt:SetTextColor(C.dim[1], C.dim[2], C.dim[3]) end)
  x2:SetScript("OnClick", function() pop:Hide() end)
  local inner = CreateFrame("Frame", nil, pop)
  inner:SetPoint("TOPLEFT", pop, "TOPLEFT", 10, -20)
  inner:SetWidth(HALF)
  inner:SetHeight(1)
  local q = { body = pop, frame = pop, parent = inner, items = {}, cards = {}, x0 = 0, y0 = 0, lastX = 0,
              width = HALF, single = true, key = p.key, popup = true }
  local from = table.getn(W.index)
  build(q)
  -- what it holds belongs to the row it hangs on (Find a setting opens the page there)
  for i = from + 1, table.getn(W.index) do
    local e = W.index[i]
    if e.page == q then
      e.page, e.card, e.region = p, p.cur, row
      e.desc = (e.desc and (e.desc .. "\n") or "") .. "(behind the \"...\" on " .. W.T(row.label and row.label:GetText() or title) .. ")"
    end
  end
  local function RefreshAll() for i = 1, table.getn(q.items) do q.items[i].Refresh() end end
  pop:SetScript("OnShow", function() RefreshAll() this.measure = 2 end)
  pop:SetScript("OnUpdate", function()
    if not this.measure then return end
    this.measure = this.measure - 1
    local top, bottom = inner:GetTop(), q.last and q.last:GetBottom()
    if top and bottom then this:SetHeight(math.max(40, top - bottom + 30)) end
    if this.measure <= 0 then this.measure = nil end
  end)
  Track(p, { Refresh = function() if pop:IsShown() then RefreshAll() end end })
  -- the page (or the card) closing takes the panel with it
  if not row:GetScript("OnHide") then
    row:SetScript("OnHide", function() if this.pops then for _, f in ipairs(this.pops) do f:Hide() end end end)
  end
  row.pops = row.pops or {}
  table.insert(row.pops, pop)

  b:SetScript("OnEnter", function()
    Paint(true)
    GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
    GameTooltip:AddLine(W.T(title), C.title[1], C.title[2], C.title[3])
    GameTooltip:AddLine(W.T(tip or "More settings for this line."), 1, 1, 1, 1)
    GameTooltip:Show()
  end)
  b:SetScript("OnLeave", function() Paint() GameTooltip:Hide() end)
  b:SetScript("OnClick", function()
    if pop:IsShown() then pop:Hide() return end
    if W.openMore and W.openMore ~= pop then W.openMore:Hide() end
    pop:ClearAllPoints()
    pop:SetPoint("TOPRIGHT", row, "BOTTOMRIGHT", 0, -2)
    pop:Show()
    W.openMore = pop
  end)
  b.pop, b.q = pop, q
  row.more = b
  return b
end

function W.Color(p, label, desc, get, set, def)
  local ctl = { kind = "color", label = label, desc = desc, get = get, set = set }
  if Ctl(p, ctl) then return end
  -- (8 Nov 2026) label left, the swatch right; the whole row picks
  local row, c, fs = SettingRow(p, label)
  -- (3 Dec 2026, user: "clean and visible") a wide chip and its hex beside it, so the colour reads at a glance
  local sw = W.Swatch(row, 18)
  sw:SetWidth(40)
  sw:SetPoint("RIGHT", row, "RIGHT", -10, 0)
  local hex = W.Font(row:CreateFontString(nil, "OVERLAY"), 10, C.dim[1], C.dim[2], C.dim[3])
  hex:SetPoint("RIGHT", sw, "LEFT", -6, 0)
  sw.hex = hex
  local Apply, tip = BindSwatch(sw, label, desc, get, set, def, W.ColorWhere(p, label))
  ctl.pick = function() sw:Click() end
  RowHit(row, fs, label, tip, ctl.pick)
  c.lastRow, row.ctrlW = row, 100
  PutHalf(c, row, 1)
  Index(p, label, desc, row)
  Track(p, { Refresh = Apply })
  return sw
end

-- list: { { text, fn, width, tip }, ... } in one row
-- A button that is on (a test running, the look in use, the choice made):
-- accent edge, accent-tinted fill and white text, so what is in use is clear
-- everywhere (user, 23 Oct 2026). Off: a plain button again.
function W.Lit(b, on)
  b.picked = on
  if on then
    b:SetBackdropBorderColor(C.accent[1], C.accent[2], C.accent[3], 1)
    b:SetBackdropColor(C.accent[1] * .45, C.accent[2] * .45, C.accent[3] * .45, 1)
    b.label:SetTextColor(1, 1, 1)
  else
    b:SetBackdropBorderColor(C.line[1], C.line[2], C.line[3], 1)
    b:SetBackdropColor(C.btn[1], C.btn[2], C.btn[3], 1)
    b.label:SetTextColor(C.text[1], C.text[2], C.text[3])
  end
end

-- A row of buttons: { label, func, width, tip, on = function } - `on` (or
-- the 5th field) lights the button while it returns true. Buttons grow to
-- fit their words.
function W.Buttons(p, list)
  if W.rec then return end
  local mid = Cur(p).inPin or list.mid -- (list.mid: centred outside a preview strip too)
  local row = W.Row(p, 24, 0, 6)
  local x = 0
  local lit, all = {}, {}
  for i = 1, table.getn(list) do
    local d = list[i]
    local w = d[3] or 130
    local b = W.Button(row, d[1], w, 22, Name("Btn"))
    local tw = b.label.GetStringWidth and b.label:GetStringWidth()
    if tw and tw + 20 > w then w = math.floor(tw + 20) b:SetWidth(w) end
    b:SetPoint("LEFT", row, "LEFT", x, 0)
    b.fn = d[2]
    b.on = d.on or d[5]
    b:SetScript("OnClick", function()
      this.fn()
      if this.on then W.Lit(this, this.on() and true or false) end
      Changed()
    end)
    W.Tip(b, d[4] and d[1], d[4])
    Index(p, d[1], d[4], row, b)
    if b.on then table.insert(lit, b) end
    table.insert(all, b)
    x = x + w + 6
  end
  -- (22 Dec 2026, user: "Centre stuff") under a preview the buttons stand in the middle, like the preview over them
  -- (a row that would run past the edge closes its gaps instead)
  local over, n = (x - 6) - row:GetWidth(), table.getn(all)
  local at, gap = 0, 6
  if over > 0 and n > 1 then gap = math.max(1, 6 - over / (n - 1)) elseif mid and over < 0 then at = math.floor(-over / 2) end
  if at > 0 or gap < 6 then
    for _, b in ipairs(all) do
      b:ClearAllPoints()
      b:SetPoint("LEFT", row, "LEFT", at, 0)
      at = at + b:GetWidth() + gap
    end
  end
  if table.getn(lit) > 0 then
    local function Paint()
      for _, b in ipairs(lit) do
        local on = b.on() and true or false
        if on ~= b.picked then W.Lit(b, on) end
      end
    end
    for _, b in ipairs(lit) do W.Lit(b, b.on() and true or false) end
    row:SetScript("OnUpdate", function()
      if (this.tick or 0) > GetTime() then return end
      this.tick = GetTime() + .25
      Paint()
    end)
    if p.items then table.insert(p.items, { Refresh = Paint }) end
  end
  return row
end

function W.Edit(p, label, desc, get, set, width)
  -- (21 Dec 2026) the same row as every other setting: label on its line, the box ending where the controls end
  local row, c, lab = SettingRow(p, label, true)
  row:SetWidth(math.min(c.width, COL2 + HALF))
  Put(c, row, 0, 1)
  RowHit(row, lab, label, desc)
  local eb = W.EditBox(row, math.max(80, math.min(width or 220, c.width - LabelWidth(lab) - 36)), Name("Edit"))
  eb:SetPoint("RIGHT", row, "RIGHT", -10, 0)
  eb:SetScript("OnEnterPressed", function()
    set(this:GetText())
    this:ClearFocus()
    Changed()
  end)
  W.Tip(eb, label, (desc and (desc .. " ") or "") .. "Press Enter to save.")
  Index(p, label, desc, row)
  Track(p, { Refresh = function()
    if not eb.typing then eb:SetText(get() or "") end
  end })
  return eb
end

-- ---------------------------------------------------------------- search

-- A short glow over a region (a search result found on its page).
-- The scrolling page a region sits in (the nearest scroll frame above it).
function W.Viewport(region)
  local f = region and region:GetParent()
  while f do
    -- a pinned strip (W.Pin) does not scroll: nothing cuts it off
    if f.octoPinned then return end
    if f.GetVerticalScrollRange and f.GetObjectType and f:GetObjectType() == "ScrollFrame" then return f end
    f = f:GetParent()
  end
end

-- A region's rectangle cut to its page's visible part, in UIParent's units:
-- left, right, top, bottom, or nil when none of it shows.
function W.Visible(region, pad)
  pad = pad or 0
  -- (a zoomed preview's stage grows past its box: the box is what is seen)
  region = region.outer or region
  local l, r, t, b = region:GetLeft(), region:GetRight(), region:GetTop(), region:GetBottom()
  if not (l and r and t and b) then return end
  local k = (region:GetEffectiveScale() or 1) / (UIParent:GetEffectiveScale() or 1)
  l, r, t, b = l * k - pad, r * k + pad, t * k + pad, b * k - pad
  local v = W.Viewport(region)
  if v and v:GetLeft() then
    local vk = (v:GetEffectiveScale() or 1) / (UIParent:GetEffectiveScale() or 1)
    l, r = math.max(l, v:GetLeft() * vk), math.min(r, v:GetRight() * vk)
    t, b = math.min(t, v:GetTop() * vk), math.max(b, v:GetBottom() * vk)
  end
  if r <= l or t <= b then return end
  return l, r, t, b
end

-- A short glow over a region (a search result, a card opened from the
-- preview), only over the part of it that shows on its page: it never
-- spills out of the window (user, 22 Oct 2026), even when scrolled.
function W.Flash(region)
  -- a frame (a card, a row) glows itself: an accent wash and border drawn on
  -- it, above its controls, cut off by the page's scrolling like the rest of it
  if region and region.CreateTexture and region.GetChildren then
    local g = region.octoFlash
    if not g then
      g = CreateFrame("Frame", nil, region)
      g:SetAllPoints(region)
      g.fill = g:CreateTexture(nil, "OVERLAY")
      g.fill:SetAllPoints(g)
      g.fill:SetTexture(U.WHITE)
      g.edges = {}
      for i, pts in ipairs({ { "TOPLEFT", "TOPRIGHT", 0, 2 }, { "BOTTOMLEFT", "BOTTOMRIGHT", 0, 2 },
                             { "TOPLEFT", "BOTTOMLEFT", 2, 0 }, { "TOPRIGHT", "BOTTOMRIGHT", 2, 0 } }) do
        local e = g:CreateTexture(nil, "OVERLAY")
        e:SetTexture(U.WHITE)
        e:SetPoint(pts[1], g, pts[1], 0, 0)
        e:SetPoint(pts[2], g, pts[2], 0, 0)
        if pts[3] > 0 then e:SetWidth(pts[3]) else e:SetHeight(pts[4]) end
        g.edges[i] = e
      end
      g:SetScript("OnUpdate", function()
        this.t = (this.t or 0) - (arg1 or 0)
        if this.t <= 0 then this:Hide() return end
        -- bright, then a slow fade
        local a = math.min(1, this.t / 1.2)
        this.fill:SetVertexColor(C.accent[1], C.accent[2], C.accent[3], .22 * a)
        for _, e in ipairs(this.edges) do e:SetVertexColor(C.accent[1], C.accent[2], C.accent[3], a) end
      end)
      region.octoFlash = g
    end
    g:SetFrameLevel((region:GetFrameLevel() or 1) + 15)
    g.t = 2.4
    g:Show()
    return
  end
  local f = W.flash
  if not f then
    f = CreateFrame("Frame", nil, UIParent)
    f:SetFrameStrata("FULLSCREEN_DIALOG")
    W.Flat(f, C.accent, 0.18, C.accent)
    f:SetScript("OnUpdate", function()
      this.t = this.t - (arg1 or 0)
      local l, r, t, b = W.Visible(this.region, 3)
      if this.t <= 0 or not l or not this.region:IsVisible() then this:Hide() return end
      this:ClearAllPoints()
      this:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", l, t)
      this:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMLEFT", r, b)
      this:SetAlpha(math.min(1, this.t))
    end)
    W.flash = f
  end
  f.region = region
  f.t = 2
  f:SetAlpha(0)
  f:Show()
end

-- How well a setting matches the search (user, 26 Oct 2026: "BANG ON POINT
-- it takes you to the exact thing"): every word typed must be somewhere in
-- it; the setting's own name counts most (exact > starts with > holds the
-- whole text > holds the words), then its card / page, then its help.
-- nil = no match.
function W.Score(text, label, where, desc)
  label, where, desc = string.lower(label or ""), string.lower(where or ""), string.lower(desc or "")
  local all = label .. " " .. where .. " " .. desc
  local score = 0
  for word in string.gfind(text, "%S+") do
    if not string.find(all, word, 1, true) then return nil end
    if string.find(" " .. label, "[^%w]" .. string.gsub(word, "(%W)", "%%%1")) then score = score + 120
    elseif string.find(label, word, 1, true) then score = score + 80
    elseif string.find(where, word, 1, true) then score = score + 30
    else score = score + 5 end
  end
  local clean = string.gsub(label, "|c%x%x%x%x%x%x%x%x", "")
  if clean == text then score = score + 1000
  elseif string.sub(clean, 1, string.len(text)) == text then score = score + 600
  elseif string.find(clean, text, 1, true) then score = score + 400
  elseif string.find(where, text, 1, true) then score = score + 60 end
  -- shorter names first among equals ("Buffs" before "Buff timer colour")
  return score - string.len(clean) / 100
end
