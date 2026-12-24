if UpsiUI_Skip then return end pfUI:RegisterModule("chat-bar", "vanilla:tbc", function ()
  -- pfUI Octo :: the NEW chat (23 Nov 2026; user: "combine the chats so you can quick toggle between this window and
  -- the original window ... with a new top bar on the chat", then "keep this optional in chat options make it clear at
  -- the top OLD CHAT OR NEW STYLE"). C.chat.style = "old" (pfUI's chat + the floating whisper window) | "new": buttons
  -- for the left chat in place of the tab strip that only showed on mouse-over:
  --     [General v]    your chat. Click: pick a docked window (back to chat while a conversation shows);
  --                    right-click: the game's window menu (filters, channels, colours) - 27 Nov 2026, see CB.WindowMenu
  --     [Whispers +3]  the whisper window over the chat (chat-whispers.lua WH.Embed): the oldest new one first
  --     G O P R B S    guild / officer / party / raid / battleground / say history (chat-history.lua), live, talk there
  --     History v      old whispers
  --     <              folds the buttons to one small arrow, > brings them back
  -- (24 Nov 2026, user: "the text is overlapping it looks cheap") buttons are chained, so a longer label pushes the rest
  -- along; the room is measured from the chat panel's own width (at login nothing has a size yet).
  --
  -- LAYOUTS x FRAMES (28 Nov 2026; Javelin on Discord: can the bar be see-through like the window? User, in rounds: "a
  -- full sharp restyle ... HD high prof chat window", "Create 5 different designs", "i wanted full remodels different
  -- styles of layout different text styles and tab styles ... within each layout there is the framing option", "use ANY
  -- ART YOU CAN FIND OR MAKE SIMILAR ... not cheap looking", then "make sure these are TIDY! ... 4 more of each design
  -- ... custom glows and effects ... for the new chat alerts ... text glow ... The side bar also looks amazing more of
  -- this").
  --   LAYOUT (C.chat.bar.layout; CB.LAYOUTS, rules in CB.L): where the buttons are and what they are
  --     bar      one row inside the top of the chat            folder   tabs standing on top of the window
  --     under    tabs hanging under the window                 chips    floating capsules above the chat
  --     header   a big title, icon buttons, # channel menu     rail     square icon buttons in a column beside it
  --     slim     a thin rail fixed to the chat's edge          sidebar  a labelled list beside the chat
  --     dock     a floating dock above the chat
  --   Each layout keeps "<layout>_frame" ("" = C.chat.bar.look), "<layout>_case" (normal | upper | spaced) and
  --   "<layout>_title" (the small title line); rail_side (left | right) for every column layout.
  --   FRAME (CB.DESIGNS, how each draws in CB.V): hd glass minimal tabs(Boxed) royal classic neon aurora elevated stone.
  --   Each keeps "<frame>_<key>" (tint alpha stripalpha strip accent font fontsize edge icons; api/config.lua).
  -- Rows fit themselves (CB.Draw, Labels level 0-4: no carets, History as an icon, Whispers as an icon with a count
  -- badge, the chat's name shortened), so nothing overlaps however narrow.
  -- One CB.New instance = a set of buttons on a host window, drawn by CB.Draw: the real one on the left chat (CB.R) and
  -- every preview on the Design tab (same code, a fixed state), so a preview is the real thing.
  -- Shared settings: fade when idle (fade / fadealpha / fadedelay); alerts (alert pulse | glow | shine | flash | none,
  -- alertcolor, alertspeed, alertchan = channels too) and text glow (textglow frame | off | lit | alerts | both).
  -- The chat's own background: CB.SetChatBG (colour + opacity, also the open conversation's). The info strips under
  -- the chats: frame colours on the left one while the new chat is on; their words (font, size, edge, colour, label /
  -- value colours, capitals, glow, dividers - C.panel.ot*) on the Panels tab, for both, old chat too.
  local CB = {}
  local function S() return C.chat end
  local function B() return C.chat.bar or {} end
  local chat = pfUI.chat and pfUI.chat.left
  -- (17 Dec 2026, Лев: "chat-options.lua:799: attempt to call field `LayoutName'") with pfUI's chat off this module
  -- stops here: it is only offered to the options (pfUI.chatBar) once it is whole, below
  if not chat then return end
  pfUI.chatBar = CB

  local function WH() return pfUI.whispers end
  local function CHH() return pfUI.chatHistory end
  function CB.On()
    if pfUI.blizz and pfUI.blizz.IsBlizz and pfUI.blizz.IsBlizz("chat") then return false end
    return S().style == "new" and WH() and WH().Embed and true or false
  end
  local WHITE = "Interface\\Buttons\\WHITE8X8"
  local ORB = pfUI.media["img:plates\\cp-orb"]
  local NOTE, LETTER, BOOK = "Interface\\Icons\\INV_Misc_Note_01", "Interface\\Icons\\INV_Letter_15", "Interface\\Icons\\INV_Misc_Book_09"
  -- our own art (tools\MakeChatArt.ps1): white shapes the game tints - glyph icons, a circle for round pills / chips /
  -- caps, a diamond for gems, a soft glow, Glass's frosted grain
  local ART = {}
  for _, n in ipairs({ "chat", "whisper", "history", "hash", "left", "down", "circle", "diamond", "glow", "frost", "raid" }) do
    ART[n] = pfUI.media["img:chat\\" .. n]
  end
  CB.ART = ART
  -- the game's own art for the Stone frame (dialog marble, tooltip edge)
  CB.STONE = { bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background", tile = true, tileSize = 16,
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 12, insets = { left = 3, right = 3, top = 3, bottom = 3 } }

  -- (28 Nov 2026: the first build of the frames went out to the user's game with icons "1" and pfUI's font. Once,
  -- those untouched values move to the new art's defaults; anything changed by hand stays.)
  if C.chat.bar and C.chat.bar.artv ~= "2" then
    local new = { hd = { "glyph", "fira" }, glass = { "glyph", "expressway" }, minimal = { "0", "myriad" }, tabs = { "glyph", "ptsans" } }
    for k, d in pairs(new) do
      if C.chat.bar[k .. "_icons"] == "1" then C.chat.bar[k .. "_icons"] = d[1] end
      if C.chat.bar[k .. "_font"] == "default" then C.chat.bar[k .. "_font"] = d[2] end
    end
    C.chat.bar.artv = "2"
  end
  -- (28 Nov 2026, user: columns "should only ever be as tall as the chat unless they purposley change it" - growing was
  -- on by default for one build; once, it goes off)
  if C.chat.bar and C.chat.bar.artv == "2" then
    C.chat.bar.railgrow = "0"
    C.chat.bar.artv = "3"
  end

  -- ---------------------------------------------------------------- layouts

  CB.LAYOUTS = {
    { key = "bar", name = "Top bar", desc = "One row inside the top of the chat: your chat, Whispers, the channels and History." },
    { key = "folder", name = "Folder tabs", desc = "Real tabs standing on top of the chat window. The open one joins the window." },
    { key = "under", name = "Under tabs", desc = "Tabs hanging under the chat window, out of your way. The open one joins it." },
    { key = "chips", name = "Chips", desc = "Separate floating capsules above the chat, the open one in your accent colour." },
    { key = "header", name = "Header", desc = "A big title of what you read, small icon buttons, the channels in a # menu." },
    { key = "rail", name = "Side rail", desc = "A column of icon buttons beside the chat. Nothing over your text." },
    { key = "slim", name = "Slim rail", desc = "A thin column of icons fixed to the chat's edge, full height." },
    { key = "sidebar", name = "Sidebar", desc = "A labelled list beside the chat: every channel by name, with its count." },
    { key = "dock", name = "Dock", desc = "A floating dock of icon buttons above the chat, a small title inside." },
  }
  -- mode = button style (text / title / icon / list); place = where (inside / above / below / float / column / dock);
  -- nobg = no bar behind the buttons; boxed = a line all round; lit = the open one always marked this way;
  -- vertical = a column (rail_side); title = the small title line; attached = no gap to the chat
  CB.L = {
    bar = { mode = "text", place = "inside" },
    folder = { mode = "text", place = "above", nobg = true, lit = "tab", gap = 2 },
    under = { mode = "text", place = "below", nobg = true, lit = "tabdown", gap = 2 },
    chips = { mode = "text", place = "float", nobg = true, lit = "chip", gap = 4 },
    header = { mode = "title", place = "inside" },
    rail = { mode = "icon", place = "column", boxed = true, vertical = true, title = true },
    slim = { mode = "icon", place = "column", vertical = true, title = true, attached = true },
    sidebar = { mode = "list", place = "column", boxed = true, vertical = true },
    dock = { mode = "icon", place = "dock", boxed = true, title = true, gap = 3 },
  }
  CB.LBYKEY = {}
  for _, l in ipairs(CB.LAYOUTS) do CB.LBYKEY[l.key] = l end
  CB.CASES = { { key = "normal", label = "Normal" }, { key = "upper", label = "CAPITALS" }, { key = "spaced", label = "S P A C E D" } }
  function CB.LayoutKey() return CB.L[B().layout or ""] and B().layout or "bar" end
  function CB.LayoutName(k) local l = CB.LBYKEY[k or CB.LayoutKey()] return l and l.name or "Top bar" end
  function CB.LGet(key, layout) return B()[(layout or CB.LayoutKey()) .. "_" .. key] end
  function CB.LSet(key, v, layout) C.chat.bar[(layout or CB.LayoutKey()) .. "_" .. key] = v end
  local function RightSide() return B().rail_side ~= "left" end
  -- (28 Nov 2026, user with the Slim rail in game: "it only has the guild tab ther for history ? could we add the rest
  -- ... add our raid chat to the option bar ... make all channels a toggle option ... full words ... or just single
  -- letters") what the buttons show: show_<key> per button (whispers, history, raid, each channel), chanlabels
  -- letter | word, "<layout>_chanmenu" = the channels in the # menu (tidier), titlemenu = the title opens a menu
  function CB.ShowKey(k) return B()["show_" .. k] ~= "0" end
  local function ChansInMenu(layout) return layout == "header" or CB.LGet("chanmenu", layout) == "1" end
  CB.ChansInMenu = ChansInMenu
  local RAIDICON = "Interface\\Icons\\Ability_Warrior_BattleShout"

  -- ---------------------------------------------------------------- frames

  CB.DESIGNS = {
    { key = "hd", name = "HD", desc = "Flat and razor sharp: 1px lines, crisp text, an accent underline." },
    { key = "glass", name = "Glass", desc = "Frosted and see-through, a bright edge, soft round pills." },
    { key = "minimal", name = "Minimal", desc = "Nothing behind the buttons: words over your chat, a dot under the open one." },
    { key = "tabs", name = "Boxed", desc = "Every button in its own box; the open one lighter with an accent top." },
    { key = "royal", name = "Royal", desc = "Dark and gold with the game's own lettering, gems and a soft glow." },
    { key = "classic", name = "Classic", desc = "The first NEW STYLE look: a gradient with glowing underlines." },
    { key = "neon", name = "Neon", desc = "Near black with glowing accent lines and glowing words." },
    { key = "aurora", name = "Aurora", desc = "A soft wash of your accent colour fading into the dark, white pills." },
    { key = "elevated", name = "Elevated", desc = "A raised card with a soft shadow; the open one solid in your accent." },
    { key = "stone", name = "Stone", desc = "The game's own marble and tooltip edge, warm gold lettering." },
  }
  CB.BYKEY = {}
  for _, d in ipairs(CB.DESIGNS) do CB.BYKEY[d.key] = d end
  -- how each draws. base = the fill alpha at 100% opacity; top = how much lighter its top is; shine / rule / divs = top
  -- line, bottom line, dividers ({ r, g, b, a } or { "accent", a }); lit = what marks the open one (underline / pill /
  -- dot / tab / glow / solid); chip = channel badge (square / round / text / orb); pad = room either side of a label;
  -- strip = the info strip's edge and top line; extras: round (round dock ends), frost / sheen (Glass), gems / glowLit
  -- (a gem at the ends, a halo under the open one), glowLine (a glowing bottom line), textGlow (the open one's words
  -- glow), aurora (accent wash), shadow (a drop shadow), stone (the game's marble)
  CB.V = {
    hd = { base = .94, top = .025, rule = { 1, 1, 1, .10 }, divs = { 1, 1, 1, .10 }, lit = "underline", tint = .13,
      unlit = { .68, .68, .72 }, chip = "square", pad = 8, hover = .05, sheen = .035,
      strip = { edge = { 0, 0, 0, .95 }, top = { 1, 1, 1, .06 } } },
    glass = { base = .20, top = .10, shine = { 1, 1, 1, .30 }, rule = { 1, 1, 1, .14 }, divs = { 1, 1, 1, .20 }, lit = "pill",
      unlit = { .88, .9, .94 }, chip = "round", pad = 9, hover = .08, round = true, frost = .09, sheen = .14,
      strip = { edge = { 1, 1, 1, .16 }, top = { 1, 1, 1, .26 } } },
    minimal = { base = .6, top = 0, lit = "dot", unlit = { .64, .64, .68 }, chip = "text", pad = 7, hover = .04,
      strip = {} },
    tabs = { base = .94, top = 0, rule = { 1, 1, 1, .09 }, lit = "tab", unlit = { .66, .66, .7 }, chip = "square", pad = 10,
      hover = .04, strip = { edge = { 1, 1, 1, .08 } } },
    royal = { base = .94, top = .035, shine = { "accent", .55 }, rule = { "accent", .55 }, divs = { "accent", .25 },
      lit = "underline", tint = .08, litText = "accent", unlit = { .84, .78, .64 }, chip = "round", pad = 8, hover = .05,
      gems = true, glowLit = .45, strip = { edge = { "accent", .45 }, top = { "accent", .22 } } },
    classic = { base = .96, top = .08, shine = { 1, 1, 1, .07 }, rule = { "accent", .45 }, divs = { 1, 1, 1, .12 }, lit = "glow",
      unlit = "own", chip = "orb", pad = 7, hover = .07, strip = "pfui" },
    neon = { base = .92, top = .01, shine = { "accent", .30 }, rule = { "accent", .90 }, divs = { "accent", .30 },
      lit = "underline", tint = .10, litText = "accent", unlit = { .76, .8, .86 }, chip = "round", pad = 8, hover = .06,
      glowLine = .5, glowLit = .55, textGlow = true, strip = { edge = { "accent", .6 }, top = { "accent", .25 } } },
    aurora = { base = .88, top = 0, aurora = .55, rule = { 1, 1, 1, .12 }, divs = { 1, 1, 1, .16 }, lit = "pill",
      pill = { 1, 1, 1, .22 }, unlit = { .9, .9, .95 }, chip = "round", pad = 9, hover = .07, round = true, sheen = .08,
      strip = { edge = { 1, 1, 1, .10 }, top = { "accent", .40 } } },
    elevated = { base = .97, top = .035, shine = { 1, 1, 1, .08 }, rule = { 0, 0, 0, .7 }, divs = { 1, 1, 1, .08 }, lit = "solid",
      unlit = { .74, .74, .78 }, chip = "square", pad = 10, hover = .05, shadow = true,
      strip = { edge = { 1, 1, 1, .10 }, top = { 1, 1, 1, .05 } } },
    stone = { base = .95, top = 0, stone = true, lit = "underline", tint = .06, litText = "accent", unlit = { .93, .85, .62 },
      chip = "round", pad = 9, hover = .06, glowLit = .35, divs = { "accent", .30 },
      strip = { edge = { "accent", .5 } } },
  }
  -- the frame a layout uses (its own pick, else the one picked before layouts came)
  function CB.LookFor(layout)
    local f = CB.LGet("frame", layout)
    if CB.V[f or ""] then return f end
    return CB.V[B().look or ""] and B().look or "hd"
  end
  function CB.Look() return CB.LookFor(CB.LayoutKey()) end
  function CB.Name(look) local d = CB.BYKEY[look or CB.Look()] return d and d.name or "HD" end
  -- a frame's own setting
  function CB.Get(key, look) return B()[(look or CB.Look()) .. "_" .. key] end
  function CB.Set(key, v, look) C.chat.bar[(look or CB.Look()) .. "_" .. key] = v end
  local function Num(key, d, look)
    local v = tonumber(CB.Get(key, look))
    if not v then return d end
    return v
  end
  local function Clamp(v) if v < 0 then return 0 elseif v > 1 then return 1 end return v end
  local function RGB(s, dr, dg, db)
    if type(s) ~= "string" or s == "" then return dr, dg, db end
    local r, g, b = GetStringColor(s)
    return tonumber(r) or dr, tonumber(g) or dg, tonumber(b) or db
  end
  local function Hex(r, g, b)
    local function H(v) return math.floor(math.max(0, math.min(1, v or 0)) * 255 + .5) end
    return string.format("|cff%02x%02x%02x", H(r), H(g), H(b))
  end
  CB.Hex = Hex
  -- the frame's accent: its own colour, else the UI's
  function CB.Accent(look)
    local own = CB.Get("accent", look)
    if type(own) == "string" and own ~= "" then return RGB(own, .2, .55, .9) end
    if GetAccentColor then return GetAccentColor() end
    return .2, .55, .9
  end
  -- { r, g, b, a } or { "accent", a } -> r, g, b, a
  local function Col(c, look, mul)
    if not c then return nil end
    if c[1] == "accent" then
      local r, g, b = CB.Accent(look)
      return r, g, b, c[2] * (mul or 1)
    end
    return c[1], c[2], c[3], c[4] * (mul or 1)
  end
  -- the game's fonts and the clean ones pfUI ships (fonts\)
  CB.FONTS = {
    { key = "default", label = "UpsiUI's font" },
    { key = "fira", label = "Fira Sans Condensed", path = pfUI.media["font:FiraSansCondensed-SemiBold.ttf"] },
    { key = "expressway", label = "Expressway", path = pfUI.media["font:Expressway.ttf"] },
    { key = "ptsans", label = "PT Sans Narrow", path = pfUI.media["font:PT-Sans-Narrow-Bold.ttf"] },
    { key = "myriad", label = "Myriad Pro Condensed", path = pfUI.media["font:MyriadPro-Cond.ttf"] },
    { key = "roboto", label = "Roboto", path = pfUI.media["font:Roboto.ttf"] },
    { key = "noodle", label = "Big Noodle Titling", path = pfUI.media["font:BigNoodleTitling.ttf"] },
    { key = "continuum", label = "Continuum", path = pfUI.media["font:Continuum.ttf"] },
    { key = "friz", label = "Friz Quadrata (the game's)", path = "Fonts\\FRIZQT__.TTF" },
    { key = "arial", label = "Arial Narrow (the game's)", path = "Fonts\\ARIALN.TTF" },
    { key = "morpheus", label = "Morpheus (the game's)", path = "Fonts\\MORPHEUS.TTF" },
  }
  function CB.FontPath(k)
    for _, f in ipairs(CB.FONTS) do if f.key == k and f.path then return f.path end end
    return pfUI.font_default
  end
  function CB.Font(look) return CB.FontPath(CB.Get("font", look)) end
  -- icons: "glyph" our sharp line icons tinted like the words, "game" the game's pictures, "0" none (an icon-only
  -- button still shows its glyph); "1" was the setting's old "on"
  function CB.IconStyle(look)
    local v = CB.Get("icons", look)
    if v == "glyph" or v == "0" then return v end
    return "game"
  end
  local function Edge(fs, edge)
    if edge == "shadow" then
      fs:SetShadowColor(0, 0, 0, 1)
      fs:SetShadowOffset(1, -1)
    else
      fs:SetShadowOffset(0, 0)
    end
  end
  -- font, size and edge on a font string, the frame's way (add = size added)
  local function StyleText(fs, look, add)
    local size = math.max(8, math.min(20, Num("fontsize", 11, look) + (add or 0)))
    local edge = CB.Get("edge", look)
    fs:SetFont(CB.Font(look), size, edge == "outline" and "OUTLINE" or "")
    Edge(fs, edge)
  end

  -- text styles: CAPITALS keep colour codes working; S P A C E D puts a space between letters (not inside codes)
  function CB.Case(t, case)
    if type(t) ~= "string" or case == "normal" or not case then return t end
    local up = string.upper(t)
    up = string.gsub(up, "|C(%x%x%x%x%x%x%x%x)", function(h) return "|c" .. string.lower(h) end)
    up = string.gsub(up, "|R", "|r")
    if case ~= "spaced" then return up end
    local out, i, n = "", 1, string.len(up)
    while i <= n do
      local ch = string.sub(up, i, i)
      if ch == "|" and string.sub(up, i + 1, i + 1) == "c" then
        out = out .. string.sub(up, i, i + 9)
        i = i + 10
      elseif ch == "|" then
        out = out .. string.sub(up, i, i + 1)
        i = i + 2
      else
        out = out .. ch
        local nx = string.sub(up, i + 1, i + 1)
        if ch ~= " " and nx ~= "" and nx ~= " " and nx ~= "|" then out = out .. " " end
        i = i + 1
      end
    end
    return out
  end
  local function Plain(t)
    if type(t) ~= "string" then return "" end
    t = string.gsub(t, "|c%x%x%x%x%x%x%x%x", "")
    return (string.gsub(t, "|r", ""))
  end

  -- one real screen pixel in a frame's own units (its scale and the UI scale counted), so a 1px line is never
  -- smeared over two
  function CB.Px(f)
    local h = 768
    local res = GetCVar and GetCVar("gxResolution")
    if type(res) == "string" then
      local _, _, y = string.find(res, "%d+x(%d+)")
      if tonumber(y) then h = tonumber(y) end
    end
    local s = f and f.GetEffectiveScale and tonumber(f:GetEffectiveScale()) or 1
    if not s or s <= 0 then s = 1 end
    local px = 768 / h / s
    if px <= 0 or px > 4 then px = 1 end
    return px
  end
  local function Snap(v, px) return math.floor(v / px + .5) * px end

  -- ---------------------------------------------------------------- the bar frame

  -- (the room above the chat's first line - pfUI keeps font size x 1.5 + borders there)
  CB.H = math.max(18, math.floor((tonumber(C.global.font_size) or 12) * 1.5 + 2))

  function CB.MakeBar(parent, name)
    local bar = CreateFrame("Frame", name, parent)
    bar:SetHeight(CB.H)
    bar.bg = bar:CreateTexture(nil, "BACKGROUND")
    bar.bg:SetAllPoints(bar)
    bar.bg:SetTexture(WHITE)
    -- Glass: a frosted grain and a soft sheen on the top half; round ends (circle halves) on a dock
    bar.frost = bar:CreateTexture(nil, "BORDER")
    bar.frost:SetTexture(ART.frost)
    bar.frost:SetAllPoints(bar.bg)
    bar.frost:Hide()
    bar.sheen = bar:CreateTexture(nil, "BORDER")
    bar.sheen:SetTexture(WHITE)
    bar.sheen:SetPoint("TOPLEFT", bar.bg, "TOPLEFT", 0, 0)
    bar.sheen:SetPoint("BOTTOMRIGHT", bar.bg, "RIGHT", 0, 0)
    bar.sheen:Hide()
    bar.capA = bar:CreateTexture(nil, "BACKGROUND")
    bar.capA:SetTexture(ART.circle)
    bar.capA:Hide()
    bar.capB = bar:CreateTexture(nil, "BACKGROUND")
    bar.capB:SetTexture(ART.circle)
    bar.capB:Hide()
    -- Royal: a gem at each end; Neon: a glow along the bottom line
    bar.gemL = bar:CreateTexture(nil, "OVERLAY")
    bar.gemL:SetTexture(ART.diamond)
    bar.gemL:Hide()
    bar.gemR = bar:CreateTexture(nil, "OVERLAY")
    bar.gemR:SetTexture(ART.diamond)
    bar.gemR:Hide()
    bar.glowLine = bar:CreateTexture(nil, "BORDER")
    bar.glowLine:SetTexture(ART.glow)
    bar.glowLine:SetBlendMode("ADD")
    bar.glowLine:Hide()
    local function Line(a1, a2)
      local t = bar:CreateTexture(nil, "ARTWORK")
      t:SetTexture(WHITE)
      t:SetPoint(a1, bar, a1, 0, 0)
      t:SetPoint(a2, bar, a2, 0, 0)
      return t
    end
    bar.shine = Line("TOPLEFT", "TOPRIGHT")
    bar.shine:SetHeight(1)
    bar.rule = Line("BOTTOMLEFT", "BOTTOMRIGHT")
    bar.rule:SetHeight(1)
    bar.sideL = Line("TOPLEFT", "BOTTOMLEFT")
    bar.sideL:SetWidth(1)
    bar.sideR = Line("TOPRIGHT", "BOTTOMRIGHT")
    bar.sideR:SetWidth(1)
    -- thin dividers between the groups
    bar.divs = {}
    for i = 1, 3 do
      local d = bar:CreateTexture(nil, "ARTWORK")
      d:SetTexture(WHITE)
      d:SetWidth(1)
      d:SetHeight(CB.H - 8)
      d:Hide()
      bar.divs[i] = d
    end
    -- Elevated: a soft drop shadow (pfUI's own glow edge) behind the bar
    bar.shadow = CreateFrame("Frame", nil, bar)
    bar.shadow:SetPoint("TOPLEFT", bar, "TOPLEFT", -5, 5)
    bar.shadow:SetPoint("BOTTOMRIGHT", bar, "BOTTOMRIGHT", 5, -5)
    if pfUI.backdrop_shadow then bar.shadow:SetBackdrop(pfUI.backdrop_shadow) end
    bar.shadow:Hide()
    return bar
  end

  -- the bar's look and opacity (opacity scales its fill and lines; the buttons and text stay).
  -- L = the layout's rules (nobg: nothing behind the buttons; boxed: a line all round)
  function CB.SkinBar(bar, look, L)
    look = look or CB.Look()
    L = L or CB.L.bar
    local v = CB.V[look]
    local a = Clamp(Num("alpha", 1, look))
    local px = (look == "classic") and 1 or CB.Px(bar)
    local r, g, b = RGB(CB.Get("tint", look), .035, .035, .043)
    local t = v.top or 0
    local fa = L.nobg and 0 or v.base * a
    -- the fill: a gradient (Aurora: the accent washing down into the colour); Stone: the game's marble instead
    local tr, tg, tb = math.min(1, r + t), math.min(1, g + t), math.min(1, b + t)
    if v.aurora then
      local ar, ag, ab = CB.Accent(look)
      tr, tg, tb = r + (ar - r) * v.aurora, g + (ag - g) * v.aurora, b + (ab - b) * v.aurora
    end
    if v.stone and not L.nobg then
      bar:SetBackdrop(CB.STONE)
      bar:SetBackdropColor(math.min(1, r * 2.2), math.min(1, g * 2.2), math.min(1, b * 2.2), fa)
      local er, eg, eb = CB.Accent(look)
      bar:SetBackdropBorderColor(er, eg, eb, .85 * a)
      bar.bg:SetGradientAlpha("VERTICAL", r, g, b, 0, r, g, b, 0)
    else
      if bar.stoned ~= false then bar:SetBackdrop(nil) end
      bar.bg:SetGradientAlpha("VERTICAL", r, g, b, fa, tr, tg, tb, fa)
    end
    bar.stoned = (v.stone and not L.nobg) and true or false
    -- round ends (a dock in a round frame): circle halves in the fill's middle colour, the straight lines step in
    bar.round = (not L.nobg) and L.place == "dock" and v.round and true or false
    for _, c in ipairs({ bar.capA, bar.capB }) do
      c:SetVertexColor((r + tr) / 2, (g + tg) / 2, (b + tb) / 2, fa)
      c:Hide()
    end
    if v.frost and fa > 0 then
      bar.frost:SetVertexColor(1, 1, 1, v.frost * a)
      bar.frost:Show()
    else
      bar.frost:Hide()
    end
    if v.sheen and fa > 0 then
      bar.sheen:SetGradientAlpha("VERTICAL", 1, 1, 1, 0, 1, 1, 1, v.sheen * a)
      bar.sheen:Show()
    else
      bar.sheen:Hide()
    end
    if v.gems and not L.nobg and not L.vertical then
      local gr, gg, gb = CB.Accent(look)
      local gs = Snap(7, px)
      for _, gem in ipairs({ bar.gemL, bar.gemR }) do
        gem:SetWidth(gs) gem:SetHeight(gs)
        gem:SetVertexColor(gr, gg, gb, math.max(.6, a))
        gem:ClearAllPoints()
        gem:Show()
      end
      bar.gemL:SetPoint("CENTER", bar, "BOTTOMLEFT", 0, 0)
      bar.gemR:SetPoint("CENTER", bar, "BOTTOMRIGHT", 0, 0)
    else
      bar.gemL:Hide()
      bar.gemR:Hide()
    end
    bar.glowLine:ClearAllPoints()
    if v.glowLine and not L.nobg then
      local gr, gg, gb = CB.Accent(look)
      if L.vertical then
        local side = RightSide() and "LEFT" or "RIGHT"
        bar.glowLine:SetPoint("TOP" .. side, bar, "TOP" .. side, side == "LEFT" and -5 or 5, 0)
        bar.glowLine:SetPoint("BOTTOM" .. side, bar, "BOTTOM" .. side, side == "LEFT" and 5 or -5, 0)
        bar.glowLine:SetWidth(10)
      else
        bar.glowLine:SetPoint("BOTTOMLEFT", bar, "BOTTOMLEFT", 0, -5)
        bar.glowLine:SetPoint("TOPRIGHT", bar, "BOTTOMRIGHT", 0, 5)
      end
      bar.glowLine:SetVertexColor(gr, gg, gb, v.glowLine * math.max(.4, a))
      bar.glowLine:Show()
    else
      bar.glowLine:Hide()
    end
    if v.shadow and not L.nobg then
      bar.shadow:SetFrameLevel(math.max(0, bar:GetFrameLevel() - 1))
      bar.shadow:SetBackdropBorderColor(0, 0, 0, .75 * a)
      bar.shadow:Show()
    else
      bar.shadow:Hide()
    end
    local edge = (not L.nobg) and L.boxed and (v.rule or v.shine or v.divs)
    if v.stone then edge = nil end
    local shine = (not L.nobg) and not v.stone and (edge or v.shine)
    local rule = (not L.nobg) and not v.stone and (edge or v.rule)
    bar.noShine, bar.noRule = not shine, not rule
    bar.noDivs = (L.nobg or not v.divs) and true or false
    for _, p in ipairs({ { bar.shine, shine, "h" }, { bar.rule, rule, "h" }, { bar.sideL, edge, "v" }, { bar.sideR, edge, "v" } }) do
      local tex, c = p[1], p[2]
      if c then
        if p[3] == "h" then tex:SetHeight(px) else tex:SetWidth(px) end
        tex:SetVertexColor(Col(c, look, a))
        tex:Show()
      else
        tex:Hide()
      end
    end
    for _, d in ipairs(bar.divs) do
      if v.divs then d:SetVertexColor(Col(v.divs, look)) end
      d.px = px
    end
  end

  -- ---------------------------------------------------------------- buttons

  -- a button: [icon or badge] text; the open one marked the frame's way (CB.Light). Skinned by CB.SkinButton.
  function CB.MakeButton(parent, label, r, g, b, icon, badge, glyph)
    local x = CreateFrame("Button", nil, parent)
    x:SetHeight(CB.H)
    x:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    local function Tex(layer, tex)
      local t = x:CreateTexture(nil, layer)
      t:SetTexture(tex or WHITE)
      t:Hide()
      return t
    end
    -- the box (Boxed, folder / under tabs): 1px sides, top and bottom (one goes on the open tab so it joins)
    x.box, x.bt, x.bl, x.br, x.bb = Tex("BACKGROUND"), Tex("BORDER"), Tex("BORDER"), Tex("BORDER"), Tex("BORDER")
    x.hl = x:CreateTexture(nil, "BACKGROUND")
    x.hl:SetTexture(WHITE)
    x.hl:SetVertexColor(1, 1, 1, 0)
    x.fill = Tex("BACKGROUND")
    -- a pill's round ends (Glass, Aurora, chips)
    x.capL, x.capR = Tex("BACKGROUND", ART.circle), Tex("BACKGROUND", ART.circle)
    x.capL:SetTexCoord(0, .5, 0, 1)
    x.capR:SetTexCoord(.5, 1, 0, 1)
    x.glow = x:CreateTexture(nil, "BORDER")
    x.glow:SetTexture(pfUI.media["img:honor\\spark"])
    x.glow:SetBlendMode("ADD")
    x.glow:SetHeight(14)
    x.glow:Hide()
    -- a soft halo (the open one on Royal / Neon / Stone, the glow alert) and a sweeping shine (the shine alert)
    x.halo = Tex("BORDER", ART.glow)
    x.halo:SetBlendMode("ADD")
    x.shine = Tex("OVERLAY", ART.glow)
    x.shine:SetBlendMode("ADD")
    x.line = Tex("OVERLAY")
    x.dot = Tex("OVERLAY")
    x.gameIcon, x.glyph = icon, glyph
    if icon or glyph then
      x.icon = x:CreateTexture(nil, "ARTWORK")
      x.icon:SetTexture(icon or glyph)
    elseif badge then
      x.badge = x:CreateTexture(nil, "ARTWORK")
    end
    x.chip = { r or 1, g or 1, b or 1 }
    -- the words, and their glow (the same words in a thick coloured outline under them)
    x.ghost = x:CreateFontString(nil, "ARTWORK")
    x.ghost:Hide()
    x.text = x:CreateFontString(nil, "OVERLAY")
    x.text:SetJustifyH("LEFT")
    -- a count badge (icon / list buttons, a squeezed Whispers)
    x.countBg = Tex("OVERLAY", ART.circle)
    x.count = x:CreateFontString(nil, "OVERLAY")
    x.count:SetFont(pfUI.font_default, 8, "OUTLINE")
    x.color = { r or .78, g or .78, b or .78 }
    x.pad, x.lead, x.iconGap = 7, 7, 0
    -- its width follows its words in the text / title styles (a chained neighbour moves along)
    function x:SetLabel(t)
      if self.lblText == t and not self.dirty then return end
      self.lblText = t
      self.dirty = nil
      self.text:SetText(t)
      self.ghost:SetText(Plain(t))
      if self.mode == "icon" or self.mode == "list" then return end
      local tw = self.text:GetStringWidth() or 0
      if tw < 1 then tw = string.len(t or "") * 6 end
      local w = self.lead + tw + self.pad
      if t == "" then w = self.lead - self.iconGap + self.pad - 2 end
      if self.maxW and w > self.maxW then w = self.maxW end
      if self.px then w = Snap(math.ceil(w), self.px) else w = math.floor(w) end
      self:SetWidth(w)
      self.glow:SetWidth(math.max(20, tw + 16))
    end
    x.label = label
    CB.SkinButton(x)
    x:SetLabel(label)
    return x
  end

  -- a count on a badge: n > 0 shows it; where = the corner / side it sits in
  function CB.SetCount(x, n, r, g, b, where)
    if not n or n <= 0 then
      x.count:SetText("")
      x.countBg:Hide()
      return
    end
    x.count:SetText(n > 99 and "99+" or tostring(n))
    x.count:SetTextColor(r or 1, g or 1, b or 1)
    local tw = x.count:GetStringWidth() or 6
    if tw < 1 then tw = 5 end
    x.count:ClearAllPoints()
    x.countBg:ClearAllPoints()
    if where == "RIGHT" then
      x.count:SetPoint("RIGHT", x, "RIGHT", -7, 0)
    else
      x.count:SetPoint("TOPRIGHT", x, "TOPRIGHT", -1, -1)
    end
    x.countBg:SetPoint("CENTER", x.count, "CENTER", 0, 0)
    x.countBg:SetWidth(math.max(11, tw + 6))
    x.countBg:SetHeight(11)
    x.countBg:SetVertexColor(0, 0, 0, .78)
    x.countBg:Show()
  end

  -- a button's look. mode: text (icon / badge + words), title (bigger words), icon (a square: picture or letter, a
  -- count badge), list (picture + words + count, a row of a sidebar). h = its height; side = where its mark sits in a
  -- column ("LEFT" / "RIGHT", else under it); litOver = the layout's own mark (tab / tabdown / chip)
  function CB.SkinButton(x, look, mode, h, side, litOver)
    look = look or CB.Look()
    mode = mode or "text"
    h = h or CB.H
    local v = CB.V[look]
    local mark = litOver or v.lit
    local classic = look == "classic"
    local px = classic and 1 or CB.Px(x)
    x.px = (not classic) and px or nil
    x.look, x.mode, x.side, x.mark = look, mode, side, mark
    x.pad = v.pad
    x.maxW = nil
    x:SetHeight(h)
    for _, t in ipairs({ x.hl, x.line, x.dot, x.fill, x.box, x.bt, x.bl, x.br, x.bb, x.glow, x.capL, x.capR, x.halo, x.shine }) do
      t:ClearAllPoints()
    end
    if classic and mode ~= "icon" and not side then
      x.hl:SetPoint("TOPLEFT", x, "TOPLEFT", 1, -2)
      x.hl:SetPoint("BOTTOMRIGHT", x, "BOTTOMRIGHT", -1, 2)
    else
      x.hl:SetAllPoints(x)
    end
    -- the mark: under it, or in a column the side facing the chat
    local thick = classic and 2 or 2 * px
    if side then
      x.line:SetPoint("TOP" .. side, x, "TOP" .. side, 0, -3)
      x.line:SetPoint("BOTTOM" .. side, x, "BOTTOM" .. side, 0, 3)
      x.line:SetWidth(thick)
      x.glow:SetPoint(side, x, side, side == "LEFT" and -4 or 4, 0)
    else
      local inset = classic and 3 or (mode == "icon" and 5 or 4)
      x.line:SetPoint("BOTTOMLEFT", x, "BOTTOMLEFT", inset, 0)
      x.line:SetPoint("BOTTOMRIGHT", x, "BOTTOMRIGHT", -inset, 0)
      x.line:SetHeight(thick)
      x.glow:SetPoint("BOTTOM", x, "BOTTOM", 0, -4)
    end
    x.fill:SetAllPoints(x)
    local ds = Snap(4, px)
    x.dot:SetWidth(ds)
    x.dot:SetHeight(ds)
    if side then
      x.dot:SetPoint(side, x, side, side == "LEFT" and Snap(2, px) or -Snap(2, px), 0)
    else
      x.dot:SetPoint("BOTTOM", x, "BOTTOM", 0, Snap(2, px))
    end
    -- a pill / capsule: a middle and two round ends inside its height
    if mark == "pill" or mark == "chip" then
      local inset = (mark == "chip") and 1 or 3
      local ch = h - 2 * inset
      local cw = ch / 2
      x.fill:ClearAllPoints()
      x.fill:SetPoint("TOPLEFT", x, "TOPLEFT", 2 + cw, -inset)
      x.fill:SetPoint("BOTTOMRIGHT", x, "BOTTOMRIGHT", -2 - cw, inset)
      x.capL:SetPoint("TOPLEFT", x, "TOPLEFT", 2, -inset)
      x.capR:SetPoint("TOPRIGHT", x, "TOPRIGHT", -2, -inset)
      for _, c in ipairs({ x.capL, x.capR }) do c:SetWidth(cw) c:SetHeight(ch) end
    end
    -- the box: 1px inside its width, so boxes side by side have a gap
    local top = (mode == "icon" or mode == "list" or mark == "tabdown") and -px or -3
    local bottom = (mode == "icon" or mode == "list" or mark == "tab") and px or 3
    if mark == "tab" then bottom = 0 end
    if mark == "tabdown" then top = 0 bottom = 3 end
    x.box:SetPoint("TOPLEFT", x, "TOPLEFT", px, top)
    x.box:SetPoint("BOTTOMRIGHT", x, "BOTTOMRIGHT", -px, bottom)
    x.bt:SetPoint("TOPLEFT", x.box, "TOPLEFT", 0, 0)
    x.bt:SetPoint("TOPRIGHT", x.box, "TOPRIGHT", 0, 0)
    x.bl:SetPoint("TOPLEFT", x.box, "TOPLEFT", 0, 0)
    x.bl:SetPoint("BOTTOMLEFT", x.box, "BOTTOMLEFT", 0, 0)
    x.br:SetPoint("TOPRIGHT", x.box, "TOPRIGHT", 0, 0)
    x.br:SetPoint("BOTTOMRIGHT", x.box, "BOTTOMRIGHT", 0, 0)
    x.bb:SetPoint("BOTTOMLEFT", x.box, "BOTTOMLEFT", 0, 0)
    x.bb:SetPoint("BOTTOMRIGHT", x.box, "BOTTOMRIGHT", 0, 0)
    x.bl:SetWidth(px) x.br:SetWidth(px) x.bb:SetHeight(px) x.bt:SetHeight(px)
    for _, t in ipairs({ x.box, x.bl, x.br, x.bb, x.bt, x.capL, x.capR, x.halo, x.shine }) do t:Hide() end
    x.halo:SetPoint("TOPLEFT", x, "TOPLEFT", -8, 6)
    x.halo:SetPoint("BOTTOMRIGHT", x, "BOTTOMRIGHT", 8, -6)
    x.shine:SetWidth(h)
    x.shine:SetHeight(h * 1.5)
    -- the picture: the game's, our glyph (sharp, tinted like the words), or none
    local style = CB.IconStyle(look)
    local path
    if x.gameIcon and style == "game" then path = x.gameIcon
    elseif x.glyph and not (classic and not x.gameIcon) then path = x.glyph end
    if mode == "text" and style == "0" and x.gameIcon then path = nil end
    if mode == "title" then path = nil end
    x.isGlyph = path ~= nil and path ~= x.gameIcon
    x.glyphOnly = path ~= nil and not x.gameIcon
    if x.icon then
      if path then
        x.icon:SetTexture(path)
        if not x.isGlyph then x.icon:SetTexCoord(.08, .92, .08, .92)
        elseif x.flip and x.glyph == ART.down then x.icon:SetTexCoord(0, 1, 1, 0)
        elseif x.flip then x.icon:SetTexCoord(1, 0, 0, 1)
        else x.icon:SetTexCoord(0, 1, 0, 1) end
      else
        x.icon:Hide()
      end
    end
    x.text:ClearAllPoints()
    CB.SetCount(x, 0)
    x.iconGap = 0
    if mode == "icon" then
      -- a square: the picture, or the letter in the middle
      x:SetWidth(h)
      if x.badge then x.badge:Hide() end
      if x.icon and path then
        local sz = x.isGlyph and Snap(math.floor(h * .56), px) or (classic and (h - 8) or Snap(h - 8, px))
        x.icon:SetWidth(sz)
        x.icon:SetHeight(sz)
        x.icon:ClearAllPoints()
        x.icon:SetPoint("CENTER", x, "CENTER", 0, 0)
        x.icon:Show()
      end
      StyleText(x.text, look, 1)
      x.text:SetJustifyH("CENTER")
      x.text:SetPoint("CENTER", x, "CENTER", 0, 0)
      x.lead = 0
    elseif mode == "title" then
      if x.badge then x.badge:Hide() end
      StyleText(x.text, look, 3)
      x.text:SetJustifyH("LEFT")
      x.lead = x.pad + 2
      x.text:SetPoint("LEFT", x, "LEFT", x.lead, 0)
    else
      -- text and list: picture or badge, then the words
      local lead = x.pad
      if mode == "list" then lead = 8 end
      if x.icon then
        if not path then
          x.icon:Hide()
        else
          local sz = x.isGlyph and Snap(math.max(10, math.min(14, h - 7)), px) or (classic and (h - 6) or Snap(h - 8, px))
          x.icon:SetWidth(sz)
          x.icon:SetHeight(sz)
          x.icon:ClearAllPoints()
          x.icon:SetPoint("LEFT", x, "LEFT", lead - 1, 0)
          x.icon:Show()
          x.iconGap = x.glyphOnly and 0 or 5
          lead = lead - 1 + sz + x.iconGap
        end
      elseif x.badge then
        if v.chip == "text" and mode ~= "list" then
          x.badge:Hide()
        else
          local chip = (v.chip == "text") and "round" or v.chip
          local sz = (chip == "square") and Snap(6, px) or (chip == "orb" and 9 or Snap(7, px))
          x.badge:SetTexture(chip == "square" and WHITE or (chip == "orb" and ORB or ART.circle))
          x.badge:SetWidth(sz)
          x.badge:SetHeight(sz)
          x.badge:ClearAllPoints()
          local bx = (mode == "list") and (lead + 2) or (classic and 5 or 6)
          x.badge:SetPoint("LEFT", x, "LEFT", bx, 0)
          x.badge:SetVertexColor(x.chip[1], x.chip[2], x.chip[3], 1)
          x.badge:Show()
          lead = bx + sz + (classic and 3 or 5)
          if mode == "list" then lead = lead + 3 end
        end
      end
      StyleText(x.text, look)
      x.text:SetJustifyH("LEFT")
      x.lead = lead
      x.text:SetPoint("LEFT", x, "LEFT", lead, 0)
    end
    -- the glow under the words: the same words, a thick outline, coloured by CB.Light / CB.Animate
    local fn, fs = x.text:GetFont()
    if fn then x.ghost:SetFont(fn, fs or 11, "THICKOUTLINE") end
    x.ghost:ClearAllPoints()
    x.ghost:SetAllPoints(x.text)
    x.ghost:SetJustifyH(mode == "icon" and "CENTER" or "LEFT")
    x.ghost:Hide()
    x.dirty = true
    if x.lblText then x:SetLabel(x.lblText) end
  end

  -- text glow: the frame's way, off, on the open one, on new messages, or both
  local function GlowOn(v, lit, alerting)
    local tg = B().textglow or "frame"
    if tg == "off" then return false end
    if tg == "frame" then return lit and v.textGlow and true or false end
    if tg == "lit" then return lit end
    if tg == "alerts" then return alerting and true or false end
    return lit or (alerting and true or false)
  end

  -- lit = the open one; marks it the frame's / layout's way (x.mark from CB.SkinButton)
  function CB.Light(x, lit, look)
    look = look or x.look or CB.Look()
    local v = CB.V[look]
    local mark = x.mark or v.lit
    -- (14 Dec 2026, user: "this blue glow we should have option to change this to whichever colour we like ... add
    -- options for highlights") the open button's highlight: the frame's own (as it comes), or a style picked on the
    -- Design page (B().litmark), as strong as B().litalpha. Folder / under tabs keep their tab shape.
    local lm = B().litmark
    if lm and lm ~= "" and lm ~= "frame" and mark ~= "tab" and mark ~= "tabdown" and mark ~= "chip" then
      mark = (lm ~= "none") and lm or "-"
    end
    local la = tonumber(B().litalpha) or 1
    local ar, ag, ab = CB.Accent(look)
    for _, t in ipairs({ x.glow, x.line, x.fill, x.dot, x.capL, x.capR, x.halo, x.shine }) do t:Hide() end
    local ur, ug, ub
    if v.unlit == "own" or (v.chip == "text" and x.badge and x.mode ~= "list") or (x.mode == "icon" and x.badge) then
      ur, ug, ub = x.color[1], x.color[2], x.color[3]
    else
      ur, ug, ub = v.unlit[1], v.unlit[2], v.unlit[3]
    end
    local tr, tg, tb = ur, ug, ub
    if lit then
      if (v.litText == "accent" or mark == "dot") and mark ~= "solid" and mark ~= "chip" then tr, tg, tb = ar, ag, ab else tr, tg, tb = 1, 1, 1 end
    end
    if mark == "chip" and not lit then tr, tg, tb = .9, .9, .93 end
    -- (icon-only buttons in a column / dock: a brighter glyph, so they read against the world)
    if not lit and x.mode == "icon" and x.isGlyph and v.unlit ~= "own" then
      tr, tg, tb = math.max(tr, .8), math.max(tg, .82), math.max(tb, .86)
    end
    x.text:SetTextColor(tr, tg, tb)
    if x.icon then
      -- a glyph takes the words' colour; the game's picture is dimmed when not open
      if x.isGlyph then x.icon:SetVertexColor(tr, tg, tb, 1)
      elseif lit then x.icon:SetVertexColor(1, 1, 1)
      else x.icon:SetVertexColor(.72, .72, .72) end
    end
    if lit and v.glowLit and mark ~= "-" then
      x.halo:SetVertexColor(ar, ag, ab, math.min(1, v.glowLit * la))
      x.halo:Show()
    end
    if GlowOn(v, lit, false) then
      x.ghost:SetTextColor(ar, ag, ab)
      x.ghost:SetAlpha(.55)
      x.ghost:Show()
    else
      x.ghost:Hide()
    end
    if mark == "glow" then
      if lit then
        x.line:SetVertexColor(ar, ag, ab, 1)
        x.line:Show()
        x.glow:SetVertexColor(ar, ag, ab, math.min(1, .55 * la))
        x.glow:Show()
      end
    elseif mark == "underline" then
      if lit then
        x.line:SetVertexColor(ar, ag, ab, 1)
        x.line:Show()
        x.fill:SetVertexColor(ar, ag, ab, math.min(1, (v.tint or .13) * la))
        x.fill:Show()
      end
    elseif mark == "solid" then
      if lit then
        x.fill:SetVertexColor(ar * .85, ag * .85, ab * .85, math.min(1, .92 * la))
        x.fill:Show()
      end
    elseif mark == "pill" then
      if lit then
        local pr, pg, pb, pa = ar, ag, ab, .34
        if v.pill then pr, pg, pb, pa = v.pill[1], v.pill[2], v.pill[3], v.pill[4] end
        for _, t in ipairs({ x.fill, x.capL, x.capR }) do t:SetVertexColor(pr, pg, pb, pa) t:Show() end
      end
    elseif mark == "chip" then
      -- every button its own capsule: the frame's colour, the open one the accent
      local r, g, b = RGB(CB.Get("tint", look), .035, .035, .043)
      local a = math.max(.6, v.base) * Clamp(Num("alpha", 1, look))   -- (29 Nov, Javelin) 0% opacity = see-through
      local cr, cg, cb, ca = math.min(1, r + .07), math.min(1, g + .07), math.min(1, b + .08), a
      if lit then cr, cg, cb, ca = ar * .8, ag * .8, ab * .8, .95 end
      for _, t in ipairs({ x.fill, x.capL, x.capR }) do t:SetVertexColor(cr, cg, cb, ca) t:Show() end
    elseif mark == "dot" then
      if lit then
        x.dot:SetVertexColor(ar, ag, ab, 1)
        x.dot:Show()
      end
    elseif mark == "tab" or mark == "tabdown" then
      for _, t in ipairs({ x.box, x.bl, x.br, x.bb, x.bt }) do t:Show() end
      local r, g, b = RGB(CB.Get("tint", look), .02, .02, .025)
      local px = x.px or 1
      local own = (mark == "tabdown") or (x.mark ~= v.lit)
      if own then
        -- folder / under tabs: boxes in the frame's own colour over the world
        local a = math.max(.35, v.base) * Clamp(Num("alpha", 1, look))   -- (29 Nov, Javelin) 0% = see-through
        if lit then
          x.box:SetVertexColor(math.min(1, r + .07), math.min(1, g + .07), math.min(1, b + .08), math.max(a, .85))
        else
          x.box:SetVertexColor(r, g, b, a * .8)
        end
      elseif lit then
        x.box:SetVertexColor(math.min(1, r + .09), math.min(1, g + .09), math.min(1, b + .1), 1)
      else
        x.box:SetVertexColor(1, 1, 1, .035)
      end
      -- the accent edge: on top (folder, Boxed), at the bottom (under tabs); the edge toward the chat goes when open
      local acc, join = x.bt, x.bb
      if mark == "tabdown" then acc, join = x.bb, x.bt end
      for _, t in ipairs({ x.bt, x.bb }) do t:SetHeight(px) end
      x.bl:SetVertexColor(1, 1, 1, lit and .14 or .08)
      x.br:SetVertexColor(1, 1, 1, lit and .14 or .08)
      if lit then
        acc:SetHeight(2 * px)
        acc:SetVertexColor(ar, ag, ab, 1)
        join:Hide()
      else
        acc:SetVertexColor(1, 1, 1, .08)
        join:SetVertexColor(1, 1, 1, .08)
      end
    end
  end

  -- the alert effects on buttons with something new (CB.Draw sets x.alerting); called every frame while any is on
  function CB.Animate(I, now)
    local style = B().alert or "pulse"
    local sp = tonumber(B().alertspeed) or 1
    local r, g, b = RGB(B().alertcolor, .3, 1, .4)
    -- (12 Dec 2026, user: "Our glows should work here also for new chats") "g:<style>" = one of the UI's ten glows
    local gk = string.sub(style, 1, 2) == "g:" and string.sub(style, 3)
    local GL = gk and pfUI.glow
    for _, x in pairs(I.btns) do
      if x.uiglow and not (GL and x.alerting and x:IsShown()) then GL = GL or pfUI.glow if GL then GL.Light(x.uiglow, false) end end
      if x.alerting and x:IsShown() then
        local ph = math.abs(math.sin(now * 3 * sp))
        if GL then
          x.uiglow = x.uiglow or GL.New(x)
          GL.Light(x.uiglow, true, gk, { r, g, b })
        elseif style == "pulse" then
          x.hl:SetVertexColor(r, g, b, .06 + .16 * ph)
        elseif style == "flash" then
          x.hl:SetVertexColor(r, g, b, (math.mod(math.floor(now * 2 * sp), 2) == 0) and .3 or 0)
        elseif style == "glow" then
          x.halo:SetVertexColor(r, g, b, .2 + .6 * ph)
          x.halo:Show()
        elseif style == "shine" then
          local w = x:GetWidth() or 40
          local band = x:GetHeight() or 18
          local pos = math.mod(now * 70 * sp, w + band * 3) - band
          x.shine:ClearAllPoints()
          x.shine:SetPoint("CENTER", x, "LEFT", pos, 0)
          x.shine:SetVertexColor(r, g, b, .8)
          x.shine:Show()
        end
        local v = CB.V[x.look or "hd"]
        if GlowOn(v, false, true) then
          x.ghost:SetTextColor(r, g, b)
          x.ghost:SetAlpha(.25 + .6 * ph)
          x.ghost:Show()
        end
      end
    end
  end

  -- ---------------------------------------------------------------- an instance (real or preview)

  local FALLBACK_KINDS = {
    { key = "guild", name = "Guild", short = "G", color = { .25, 1, .25 } },
    { key = "officer", name = "Officer", short = "O", color = { .2, .85, .8 } },
    { key = "party", name = "Party", short = "P", color = { .6, .65, 1 } },
  }
  -- o: name (the bar's frame name), layout / look (fixed; else the ones in use), st (the state, see CB.realState),
  -- passive (no mouse), width / height (a size when the game has given none)
  function CB.New(host, o)
    o = o or {}
    local I = { host = host, o = o, btns = {}, chans = {}, st = o.st }
    -- the chat's top room: the conversation view hangs under it, the small title sits in it
    I.room = CreateFrame("Frame", o.name and (o.name .. "Room") or nil, host)
    I.room:SetPoint("TOPLEFT", host, "TOPLEFT", 2, -2)
    I.room:SetPoint("TOPRIGHT", host, "TOPRIGHT", -2, -2)
    I.room:SetHeight(CB.H)
    I.room:SetFrameLevel(host:GetFrameLevel() + 8)
    I.title = I.room:CreateFontString(nil, "OVERLAY")
    I.title:SetPoint("LEFT", I.room, "LEFT", 6, 0)
    I.title:SetJustifyH("LEFT")
    -- the small title as a button: a menu of everything to read (CB.ViewMenu)
    I.titleBtn = CreateFrame("Button", nil, I.room)
    I.titleBtn:SetPoint("LEFT", I.room, "LEFT", 2, 0)
    I.titleBtn:SetHeight(CB.H)
    I.titleBtn:SetWidth(60)
    I.titleBtn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    I.titleBtn:Hide()
    I.bar = CB.MakeBar(host, o.name)
    I.bar:SetFrameLevel(host:GetFrameLevel() + 8)
    local b = I.btns
    b.chat = CB.MakeButton(I.bar, "Chat", .85, .85, .88, NOTE, nil, ART.chat)
    b.whispers = CB.MakeButton(I.bar, "Whispers", .92, .6, 1, LETTER, nil, ART.whisper)
    b.chanmenu = CB.MakeButton(I.bar, "#", .85, .85, .88, nil, nil, ART.hash)
    b.history = CB.MakeButton(I.bar, "History", .85, .85, .88, BOOK, nil, ART.history)
    b.fold = CB.MakeButton(I.bar, "<", nil, nil, nil, nil, nil, ART.left)
    b.raid = CB.MakeButton(I.bar, "Raid", 1, .55, .15, RAIDICON, nil, ART.raid)
    b.chat.label, b.whispers.label, b.chanmenu.label, b.history.label, b.fold.label = "Chat", "Whispers", "Channels", "History", "Fold"
    b.raid.label = "Raid chat"
    local kinds = (CHH() and CHH().KINDS) or FALLBACK_KINDS
    for _, k in ipairs(kinds) do
      local x = CB.MakeButton(I.bar, k.short, k.color[1], k.color[2], k.color[3], nil, true)
      x.label = k.name
      x.histKind = k
      b["#" .. k.key] = x
      table.insert(I.chans, x)
    end
    for _, x in pairs(b) do x:SetFrameLevel(I.bar:GetFrameLevel() + 2) end
    if o.passive then
      for _, x in pairs(b) do x:EnableMouse(false) end
      I.titleBtn:EnableMouse(false)
    end
    return I
  end
  -- what an instance shows of the channels (history kept for it, its button on)
  local function ChanVisible(I, x) return I.st.ChanOn(x.histKind.key) and CB.ShowKey(x.histKind.key) end
  -- (22 Dec 2026, user: "in a menu together ... but you can choose which to load") one button for our own windows:
  -- the raid chat and Adverts. One of them on: it opens that one. Both: a menu of the two
  local function RaidHas(I) return I.st.RaidAvail() and CB.ShowKey("raidchat") end
  local function RaidVisible(I) return RaidHas(I) or I.st.AdvertsOn() end
  local function RaidWord(I, long)
    if not I.st.AdvertsOn() then return long and "Raid chat" or "Raid" end
    return RaidHas(I) and "Tools" or "Adverts"
  end

  local function HostW(I)
    local l, r = I.host:GetLeft(), I.host:GetRight()
    if l and r and r - l > 50 then return r - l end
    -- (no size from the game yet - at login: a preview its own width, the real chat the panel's set width)
    if I.o.width then return I.o.width end
    local cw = tonumber(C.chat.left.width)
    if cw and cw > 50 then return cw end
    local w = tonumber(I.host:GetWidth())
    if w and w > 50 then return w end
    return 380
  end
  local function HostH(I)
    local t, bt = I.host:GetTop(), I.host:GetBottom()
    if t and bt and t - bt > 40 then return t - bt end
    if I.o.height then return I.o.height end
    local h = tonumber(I.host:GetHeight())
    if h and h > 40 then return h end
    return tonumber(C.chat.left.height) or 180
  end
  CB.HostW, CB.HostH = HostW, HostH

  -- what the instance shows: the name of the open view and whether it is a channel
  local function ViewName(I)
    local st = I.st
    local s = st.Showing()
    if not s then return st.ChatName(), nil end
    if st.IsChan(s) then
      local k = I.btns[s] and I.btns[s].histKind
      return k and k.name or s, k
    end
    return s, nil
  end

  -- the labels, as the layout shows them. level (rows): 0 all; 1 no carets; 2 History as an icon; 3 Whispers as an
  -- icon with a count badge; 4 the chat's name shortened
  local CARET = "  |cff6a6a72v|r"
  local GREEN = { .4, 1, .45 }
  local function Labels(I, layout, case, level)
    local st, b = I.st, I.btns
    local L = CB.L[layout]
    local total = st.Unread()
    local chanTotal = 0
    for _, x in ipairs(I.chans) do chanTotal = chanTotal + (st.ChanUnread(x.histKind.key) or 0) end
    local arrow = st.Folded() and ">" or "<"
    if layout == "dock" then arrow = st.Folded() and "^" or "v" end
    local foldText = b.fold.glyphOnly and "" or arrow
    local hashText = b.chanmenu.glyphOnly and "" or "#"
    local words = B().chanlabels == "word"
    b.chat.maxW = nil
    b.raid.label = RaidWord(I, true)
    if L.mode == "icon" or L.mode == "list" then
      local list = L.mode == "list"
      b.chat:SetLabel(list and CB.Case(st.ChatName(), case) or "")
      b.whispers:SetLabel(list and CB.Case("Whispers", case) or "")
      b.history:SetLabel(list and CB.Case("History", case) or "")
      b.raid:SetLabel(list and CB.Case(RaidWord(I, true), case) or "")
      b.chanmenu:SetLabel(list and CB.Case("Channels", case) or hashText)
      b.fold:SetLabel(list and CB.Case(st.Folded() and "Open" or "Fold", case) or foldText)
      for _, x in ipairs(I.chans) do x:SetLabel(list and CB.Case(x.histKind.name, case) or x.histKind.short) end
      local where = list and "RIGHT" or nil
      CB.SetCount(b.whispers, total, GREEN[1], GREEN[2], GREEN[3], where)
      for _, x in ipairs(I.chans) do CB.SetCount(x, st.ChanUnread(x.histKind.key) or 0, .9, .9, .9, where) end
      CB.SetCount(b.chanmenu, chanTotal, .9, .9, .9, where)
      return total
    end
    -- (rows: the raid button's word, the channels as letters or full words)
    b.raid:SetLabel(level >= 2 and b.raid.icon and b.raid.icon:IsShown() and "" or CB.Case(RaidWord(I), case))
    CB.SetCount(b.chanmenu, chanTotal, .9, .9, .9)
    local caret = (level >= 1 or layout == "folder" or layout == "under" or layout == "chips") and "" or CARET
    if L.mode == "title" then
      local name, kind = ViewName(I)
      b.chat:SetLabel(CB.Case(name, case) .. caret)
      b.chat.viewKind = kind
      b.whispers:SetLabel("")
      b.history:SetLabel("")
      b.raid:SetLabel("")
      b.chanmenu:SetLabel(hashText)
      b.fold:SetLabel(foldText)
      CB.SetCount(b.whispers, total, GREEN[1], GREEN[2], GREEN[3])
      CB.SetCount(b.chanmenu, chanTotal, .9, .9, .9)
      return total
    end
    b.chat:SetLabel(CB.Case(st.ChatName(), case) .. caret)
    if level >= 3 and b.whispers.icon and b.whispers.icon:IsShown() then
      b.whispers:SetLabel("")
      CB.SetCount(b.whispers, total, GREEN[1], GREEN[2], GREEN[3])
    else
      b.whispers:SetLabel(CB.Case("Whispers", case) .. (total > 0 and ("  |cff66ff66" .. total .. "|r") or ""))
      CB.SetCount(b.whispers, 0)
    end
    if level >= 2 and b.history.icon and b.history.icon:IsShown() then
      b.history:SetLabel("")
    else
      b.history:SetLabel(CB.Case("History", case) .. caret)
    end
    b.fold:SetLabel(foldText)
    b.chanmenu:SetLabel(hashText)
    for _, x in ipairs(I.chans) do
      local n = st.ChanUnread(x.histKind.key) or 0
      local name = (words and level < 2) and CB.Case(x.histKind.name, case) or x.histKind.short
      x:SetLabel(name .. (n > 0 and (" |cff8a8a8a" .. (n > 99 and "+" or n) .. "|r") or ""))
    end
    return total
  end

  -- ---------------------------------------------------------------- placing, per layout

  local function HideAll(I)
    for _, x in pairs(I.btns) do x:ClearAllPoints() x:Hide() end
    for _, d in ipairs(I.bar.divs) do d:Hide() end
    local bar = I.bar
    bar.bg:ClearAllPoints()
    bar.bg:SetAllPoints(bar)
    bar.shine:ClearAllPoints()
    bar.shine:SetPoint("TOPLEFT", bar, "TOPLEFT", 0, 0)
    bar.shine:SetPoint("TOPRIGHT", bar, "TOPRIGHT", 0, 0)
    bar.rule:ClearAllPoints()
    bar.rule:SetPoint("BOTTOMLEFT", bar, "BOTTOMLEFT", 0, 0)
    bar.rule:SetPoint("BOTTOMRIGHT", bar, "BOTTOMRIGHT", 0, 0)
    bar.capA:Hide()
    bar.capB:Hide()
  end
  local function Div(I, i, vertical)
    local d = I.bar.divs[i]
    if I.bar.noDivs then return d end
    d:ClearAllPoints()
    if vertical then
      d:SetHeight(d.px or 1)
      d:SetWidth(math.max(8, (I.colW or CB.H) - 8))
    else
      d:SetWidth(d.px or 1)
      d:SetHeight(math.max(6, CB.H - 10))
    end
    d:Show()
    return d
  end
  -- folded: only the arrow, on the bar's start
  local function Folded(I, at)
    local bar, f = I.bar, I.btns.fold
    f:SetPoint(at or "LEFT", bar, at or "LEFT", 0, 0)
    f:Show()
    bar.bg:ClearAllPoints()
    bar.bg:SetAllPoints(f)
    bar.rule:Hide() bar.shine:Hide() bar.sideL:Hide() bar.sideR:Hide()
  end

  -- one row: inside the top, tabs on top of / under the window, or floating chips. Returns whether it all fits.
  local function PlaceRow(I, L)
    local bar, b, st = I.bar, I.btns, I.st
    bar:ClearAllPoints()
    local w = HostW(I)
    local where = L.place
    if where == "above" or where == "float" then
      local lift = (where == "float") and 4 or 0
      bar:SetPoint("BOTTOMLEFT", I.host, "TOPLEFT", (where == "float") and 0 or 4, lift)
      bar:SetPoint("BOTTOMRIGHT", I.host, "TOPRIGHT", (where == "float") and 0 or -4, lift)
      bar:SetHeight(CB.H + 2)
      w = w - ((where == "float") and 0 or 8)
    elseif where == "below" then
      bar:SetPoint("TOPLEFT", I.host, "BOTTOMLEFT", 4, 0)
      bar:SetPoint("TOPRIGHT", I.host, "BOTTOMRIGHT", -4, 0)
      bar:SetHeight(CB.H + 2)
      w = w - 8
    else
      bar:SetPoint("TOPLEFT", I.host, "TOPLEFT", 2, -2)
      bar:SetPoint("TOPRIGHT", I.host, "TOPRIGHT", -2, -2)
      bar:SetHeight(CB.H)
      w = w - 4
    end
    if st.Folded() then Folded(I) return true end
    local gap = L.gap or 0
    local chips = where == "float"
    local inside = where == "inside"
    local showH = CB.ShowKey("history")
    local raid = RaidVisible(I)
    -- right: the arrow and History (chips: everything from the left)
    local rw, prev = 0, nil
    local right = { b.fold }
    if showH then table.insert(right, b.history) end
    if not chips then
      for _, x in ipairs(right) do
        if prev then x:SetPoint("RIGHT", prev, "LEFT", -gap, 0) else x:SetPoint("RIGHT", bar, "RIGHT", 0, 0) end
        x:Show()
        rw = rw + x:GetWidth() + gap
        prev = x
      end
    else
      for _, x in ipairs(right) do rw = rw + x:GetWidth() + gap end
    end
    local rightEdge = prev
    -- left: your chat, Whispers
    b.chat:SetPoint("LEFT", bar, "LEFT", 0, 0)
    b.chat:Show()
    local last, used = b.chat, b.chat:GetWidth()
    if CB.ShowKey("whispers") then
      b.whispers:SetPoint("LEFT", last, "RIGHT", gap, 0)
      b.whispers:Show()
      used = used + gap + b.whispers:GetWidth()
      last = b.whispers
    end
    local raidW = raid and (b.raid:GetWidth() + gap + 2) or 0
    local fits = used + rw + raidW + 6 <= w
    -- the channels, then Raid chat; channels that do not fit (or all, "in a # menu") go into the # menu
    local list = {}
    for _, x in ipairs(I.chans) do if ChanVisible(I, x) then table.insert(list, x) end end
    local menu = ChansInMenu(I.layout) and table.getn(list) > 0
    local room = w - rw - 8 - raidW
    local first = inside and 7 or gap
    if inside then Div(I, 1):SetPoint("LEFT", last, "RIGHT", 3, 0) end
    used = used + first
    local lastX = first
    local placed = 0
    if not menu then
      local need = 0
      for _, x in ipairs(list) do need = need + x:GetWidth() + (inside and 0 or gap) end
      local cap = room
      if used + need > room then cap = room - b.chanmenu:GetWidth() - gap menu = true end
      for _, x in ipairs(list) do
        if used + x:GetWidth() <= cap then
          x:SetPoint("LEFT", last, "RIGHT", lastX, 0)
          x:Show()
          used = used + x:GetWidth() + (inside and 0 or gap)
          last, lastX = x, inside and 0 or gap
          placed = placed + 1
        end
      end
    end
    if menu and table.getn(list) > placed then
      b.chanmenu:SetPoint("LEFT", last, "RIGHT", lastX, 0)
      b.chanmenu:Show()
      last, lastX = b.chanmenu, inside and 0 or gap
    end
    if raid then
      b.raid:SetPoint("LEFT", last, "RIGHT", lastX + (inside and 3 or 0), 0)
      b.raid:Show()
      last, lastX = b.raid, gap
    end
    if chips then
      local anchor = last
      if showH then
        b.history:SetPoint("LEFT", anchor, "RIGHT", gap + 4, 0)
        b.history:Show()
        anchor = b.history
      end
      b.fold:SetPoint("LEFT", anchor, "RIGHT", gap, 0)
      b.fold:Show()
    elseif inside then
      Div(I, 2):SetPoint("RIGHT", rightEdge, "LEFT", -3, 0)
    end
    return fits
  end

  -- a big title left, icon buttons right
  local function PlaceHeader(I)
    local bar, b, st = I.bar, I.btns, I.st
    bar:ClearAllPoints()
    bar:SetPoint("TOPLEFT", I.host, "TOPLEFT", 2, -2)
    bar:SetPoint("TOPRIGHT", I.host, "TOPRIGHT", -2, -2)
    bar:SetHeight(CB.H)
    if st.Folded() then Folded(I) return true end
    local prev, rw = nil, 0
    local right = { b.fold }
    if CB.ShowKey("history") then table.insert(right, b.history) end
    local any = false
    for _, x in ipairs(I.chans) do if ChanVisible(I, x) then any = true end end
    if any then table.insert(right, b.chanmenu) end
    if RaidVisible(I) then table.insert(right, b.raid) end
    if CB.ShowKey("whispers") then table.insert(right, b.whispers) end
    for _, x in ipairs(right) do
      if prev then x:SetPoint("RIGHT", prev, "LEFT", -2, 0) else x:SetPoint("RIGHT", bar, "RIGHT", 0, 0) end
      x:Show()
      rw = rw + x:GetWidth() + 2
      prev = x
    end
    Div(I, 1):SetPoint("RIGHT", prev, "LEFT", -4, 0)
    b.chat.maxW = HostW(I) - 4 - rw - 12
    b.chat.dirty = true
    b.chat:SetLabel(b.chat.lblText)
    b.chat:SetPoint("LEFT", bar, "LEFT", 0, 0)
    b.chat:Show()
    return true
  end

  -- a column beside the chat: square icons (rail), thin icons fixed to the edge (slim) or a labelled list (sidebar)
  local function PlaceColumn(I, layout)
    local bar, b, st = I.bar, I.btns, I.st
    local L = CB.L[layout]
    local right = RightSide()
    local list = L.mode == "list"
    local sz = (layout == "slim") and (CB.H - 2) or (CB.H + 4)
    local colW = list and (I.o.small and 84 or 112) or (sz + ((layout == "slim") and 2 or 4))
    I.colW = colW
    local gap = L.attached and 0 or 3
    local step = list and (CB.H + 2) or sz
    local sp = (layout == "slim") and 0 or 2
    local h = HostH(I)
    -- (28 Nov 2026, user: the Slim rail "only has the guild tab" - a short chat had room for one channel.) What the
    -- column holds; taller than the chat, it grows up past the chat's top (railgrow), so every channel shows.
    local chans = {}
    for _, x in ipairs(I.chans) do if ChanVisible(I, x) then table.insert(chans, x) end end
    local n = table.getn(chans)
    local slots = 1 + (CB.ShowKey("whispers") and 1 or 0) + (RaidVisible(I) and 1 or 0) + 1 + (CB.ShowKey("history") and 1 or 0)
    local chanSlots = ChansInMenu(I.layout) and ((n > 0) and 1 or 0) or n
    local need = 2 + (slots + chanSlots) * (step + sp) + 4 + 4 + 6
    -- (previews never grow: in a small tile the column climbed out over the options window - in game, 28 Nov 2026)
    local grow = need > h and B().railgrow ~= "0" and not st.Folded() and not I.o.nogrow
    if grow then h = need end
    local anchor = grow and "BOTTOM" or "TOP"
    bar:ClearAllPoints()
    if right then
      bar:SetPoint(anchor .. "LEFT", I.host, anchor .. "RIGHT", gap, 0)
    else
      bar:SetPoint(anchor .. "RIGHT", I.host, anchor .. "LEFT", -gap, 0)
    end
    bar:SetWidth(colW)
    if st.Folded() then
      bar:ClearAllPoints()
      if right then bar:SetPoint("TOPLEFT", I.host, "TOPRIGHT", gap, 0) else bar:SetPoint("TOPRIGHT", I.host, "TOPLEFT", -gap, 0) end
      bar:SetHeight(step + 4)
      b.fold:SetPoint("TOP", bar, "TOP", 0, -2)
      b.fold:Show()
      return true
    end
    bar:SetHeight(h)
    local used, prev = 2, nil
    local function Down(x, extra)
      if prev then x:SetPoint("TOP", prev, "BOTTOM", 0, -(sp + (extra or 0))) else x:SetPoint("TOP", bar, "TOP", 0, -2) end
      if list then x:SetWidth(colW - 4) end
      x:Show()
      used = used + step + sp + (extra or 0)
      prev = x
    end
    Down(b.chat)
    if CB.ShowKey("whispers") then Down(b.whispers) end
    local d = Div(I, 1, true)
    d:SetPoint("TOP", prev, "BOTTOM", 0, -3)
    used = used + 4
    -- the bottom: the arrow, History above it when there is room
    b.fold:SetPoint("BOTTOM", bar, "BOTTOM", 0, 2)
    if list then b.fold:SetWidth(colW - 4) end
    b.fold:Show()
    local bottom = 1
    local low = b.fold
    if CB.ShowKey("history") and h >= 4 * (step + sp) + 8 then
      b.history:SetPoint("BOTTOM", b.fold, "TOP", 0, sp)
      if list then b.history:SetWidth(colW - 4) end
      b.history:Show()
      bottom = 2
      low = b.history
    end
    -- (14 Dec 2026, user: "add a tab under the # on our bar that will load up [the raid chat] once you close it its
    -- closed into there until you click it again") the raid chat's button sits low, under the channels and #: its
    -- window's x closes it into this button, a click brings it back
    if RaidVisible(I) then
      b.raid:ClearAllPoints()
      b.raid:SetPoint("BOTTOM", low, "TOP", 0, sp)
      if list then b.raid:SetWidth(colW - 4) end
      b.raid:Show()
      bottom = bottom + 1
    end
    -- the channels: all of them when they fit; else as many as fit and the # menu for the rest (or all in the menu)
    local room = h - bottom * (step + sp) - 6
    if n == 0 then return true end
    -- (28 Nov 2026, user: "they should only ever be as tall as the chat ... make the button clickable so u can toggle
    -- channels") More channels than room: the spots show a window of them that turns (mouse wheel over the column, or
    -- right-click a channel), and with three or more spots the last one is # for the full list.
    local menu = ChansInMenu(I.layout)
    local fit = math.floor((room - used - 4) / (step + sp))
    if menu then fit = 0 end
    local over = not menu and fit < n
    local hash = menu or (over and fit <= 0)
    if over and fit >= 3 then fit = fit - 1 hash = true end
    fit = math.max(0, math.min(n, fit))
    -- (5 Dec 2026, Discord: # and History overlapped on a short chat) No room left for #: History gives up its spot,
    -- so # never draws on top of it (a taller chat brings History back).
    if hash and fit == 0 and bottom == 2 and (room - used - 4) < (step + sp) then
      b.history:Hide()
      bottom = 1
    end
    I.chanFit, I.chanN = fit, n
    local off = 0
    if fit > 0 and fit < n then off = math.mod(math.mod(I.chanOff or 0, n) + n, n) end
    local first = true
    for i = 1, fit do
      Down(chans[math.mod(off + i - 1, n) + 1], first and 4 or 0)
      first = false
    end
    if hash then Down(b.chanmenu, first and 4 or 0) end
    return true
  end

  -- a dock above the chat, centred
  local function PlaceDock(I)
    local bar, b, st = I.bar, I.btns, I.st
    local sz = CB.H + 2
    bar:ClearAllPoints()
    bar:SetPoint("BOTTOM", I.host, "TOP", 0, 5)
    bar:SetHeight(sz + 6)
    if st.Folded() then
      bar:SetWidth(sz + 6)
      b.fold:SetPoint("CENTER", bar, "CENTER", 0, 0)
      b.fold:Show()
      return true
    end
    local maxW = HostW(I) - 10
    local showW, showH, raid = CB.ShowKey("whispers"), CB.ShowKey("history"), RaidVisible(I)
    local count = 2 + (showW and 1 or 0) + (showH and 1 or 0) + (raid and 1 or 0)
    local need = count * (sz + 3) + 8 + 12 + 12
    -- the channels: those that fit; the rest (or all, "in a # menu") behind #
    local all = {}
    for _, x in ipairs(I.chans) do if ChanVisible(I, x) then table.insert(all, x) end end
    local chans = {}
    local menu = ChansInMenu(I.layout)
    if not menu then
      if need + table.getn(all) * (sz + 3) > maxW then menu = true need = need + sz + 3 end
      for _, x in ipairs(all) do
        if need + sz + 3 <= maxW then
          table.insert(chans, x)
          need = need + sz + 3
        end
      end
    elseif table.getn(all) > 0 then
      need = need + sz + 3
    end
    local prev
    local hh = bar.round and ((sz + 6) / 2 - 4) or 0
    local function Right(x, extra)
      if prev then x:SetPoint("LEFT", prev, "RIGHT", 3 + (extra or 0), 0) else x:SetPoint("LEFT", bar, "LEFT", 4 + hh, 0) end
      x:Show()
      prev = x
    end
    Right(b.chat)
    if showW then Right(b.whispers) end
    Div(I, 1):SetPoint("LEFT", prev, "RIGHT", 3, 0)
    for i, x in ipairs(chans) do Right(x, i == 1 and 6 or 0) end
    if menu and table.getn(all) > table.getn(chans) then Right(b.chanmenu, table.getn(chans) == 0 and 6 or 0) end
    Div(I, 2):SetPoint("LEFT", prev, "RIGHT", 3, 0)
    if raid then Right(b.raid, 6) end
    if showH then Right(b.history, raid and 0 or 6) end
    Right(b.fold)
    bar:SetWidth(math.min(maxW, need + 2 * hh))
    -- round ends: the fill between two half circles, the top and bottom lines between them, no side lines
    if bar.round then
      local cap = (sz + 6) / 2
      bar.bg:ClearAllPoints()
      bar.bg:SetPoint("TOPLEFT", bar, "TOPLEFT", cap, 0)
      bar.bg:SetPoint("BOTTOMRIGHT", bar, "BOTTOMRIGHT", -cap, 0)
      bar.capA:ClearAllPoints()
      bar.capA:SetPoint("TOPLEFT", bar, "TOPLEFT", 0, 0)
      bar.capA:SetPoint("BOTTOMRIGHT", bar.bg, "BOTTOMLEFT", 0, 0)
      bar.capA:SetTexCoord(0, .5, 0, 1)
      bar.capB:ClearAllPoints()
      bar.capB:SetPoint("TOPLEFT", bar.bg, "TOPRIGHT", 0, 0)
      bar.capB:SetPoint("BOTTOMRIGHT", bar, "BOTTOMRIGHT", 0, 0)
      bar.capB:SetTexCoord(.5, 1, 0, 1)
      bar.capA:Show()
      bar.capB:Show()
      for _, ln in ipairs({ bar.shine, bar.rule }) do
        local p1 = ln == bar.shine and "TOP" or "BOTTOM"
        ln:ClearAllPoints()
        ln:SetPoint(p1 .. "LEFT", bar, p1 .. "LEFT", cap, 0)
        ln:SetPoint(p1 .. "RIGHT", bar, p1 .. "RIGHT", -cap, 0)
      end
      bar.sideL:Hide()
      bar.sideR:Hide()
    end
    return true
  end

  -- everything for one instance: skin, labels (squeezed until the row fits), places, what is lit, alerts, the title
  function CB.Draw(I)
    local layout = I.o.layout or CB.LayoutKey()
    local look = I.o.look or CB.LookFor(layout)
    local L = CB.L[layout]
    I.layout, I.look = layout, look
    local case = CB.LGet("case", layout) or "normal"
    local b, st = I.btns, I.st
    CB.SkinBar(I.bar, look, L)
    local side
    if L.vertical then side = RightSide() and "LEFT" or "RIGHT" end
    local isz = (layout == "rail") and (CB.H + 4) or ((layout == "slim") and (CB.H - 2) or ((layout == "dock") and (CB.H + 2) or CB.H))
    -- the fold chevron: v / ^ on the dock, < / > elsewhere (mirrored when folded; a column folds toward the chat)
    b.fold.glyph = (layout == "dock") and ART.down or ART.left
    b.fold.flip = st.Folded()
    if L.vertical and not RightSide() then b.fold.flip = not b.fold.flip end
    local rowH = (L.place == "above" or L.place == "below" or L.place == "float") and (CB.H + 2) or CB.H
    for k, x in pairs(b) do
      local mode = L.mode
      if mode == "title" then mode = (k == "chat") and "title" or "icon" end
      local h = (mode == "icon") and isz or ((mode == "list") and (CB.H + 2) or rowH)
      CB.SkinButton(x, look, mode, h, side, L.lit)
    end
    local total, level = 0, 0
    while true do
      total = Labels(I, layout, case, level)
      HideAll(I)
      local fits
      if L.place == "dock" then fits = PlaceDock(I)
      elseif L.place == "column" then fits = PlaceColumn(I, layout)
      elseif layout == "header" then fits = PlaceHeader(I)
      else fits = PlaceRow(I, L) end
      if fits or level >= 4 then break end
      level = level + 1
      if level == 4 then
        -- the last step: the chat's name gets what is left
        local rest = HostW(I) - 12 - b.whispers:GetWidth() - (L.place == "float" and 0 or (b.fold:GetWidth() + b.history:GetWidth()))
        b.chat.maxW = math.max(40, rest)
      end
    end
    I.level = level
    -- what is lit, what has something new
    local showing = st.Showing()
    local chan = showing and st.IsChan(showing)
    local alertChan = B().alertchan ~= "0"
    local any = false
    for k, x in pairs(b) do
      local lit = (k == "chat" and not showing)
        or (k == "whispers" and showing and not chan)
        or (k == "chanmenu" and chan)
        or (k == "raid" and (st.RaidOn() or st.AdvertsShown()))
        or (string.sub(k, 1, 1) == "#" and showing == k)
      local n = 0
      if k == "whispers" then n = total
      elseif string.sub(k, 1, 1) == "#" and alertChan and x.histKind then n = st.ChanUnread(x.histKind.key) or 0
      elseif k == "chanmenu" and alertChan then
        for _, c in ipairs(I.chans) do n = n + (st.ChanUnread(c.histKind.key) or 0) end
      end
      x.alerting = (B().alert ~= "none") and n > 0 and not lit
      if x.alerting then any = true end
      if layout == "header" and k == "chat" then
        CB.Light(x, false, look)
        local kind = x.viewKind
        if kind then x.text:SetTextColor(kind.color[1], kind.color[2], kind.color[3]) else x.text:SetTextColor(1, 1, 1) end
      else
        CB.Light(x, lit and true or false, look)
      end
      if not x.alerting and not x.hovered then x.hl:SetVertexColor(1, 1, 1, 0) end
      if not x.alerting and x.uiglow and pfUI.glow then pfUI.glow.Light(x.uiglow, false) end
    end
    I.alerting = any
    -- the small title (column and dock layouts)
    if L.title and CB.LGet("title", layout) ~= "0" and not st.Folded() then
      local name, kind = ViewName(I)
      StyleText(I.title, look)
      local clickable = B().titlemenu ~= "0" and not I.o.passive
      I.title:SetText(CB.Case(name, case) .. (B().titlemenu ~= "0" and CARET or ""))
      if kind then I.title:SetTextColor(kind.color[1], kind.color[2], kind.color[3]) else I.title:SetTextColor(.82, .82, .86) end
      I.title:Show()
      -- (28 Nov 2026, user: "make it clickable and changeable") the title opens a menu of everything to read
      if clickable then
        I.titleBtn:SetWidth(math.max(40, (I.title:GetStringWidth() or 60) + 10))
        I.titleBtn:Show()
      else
        I.titleBtn:Hide()
      end
    else
      I.title:Hide()
      I.titleBtn:Hide()
    end
    return total
  end

  -- ---------------------------------------------------------------- the real one

  local function ChatName()
    local f = _G.SELECTED_CHAT_FRAME or _G.ChatFrame1
    local name = f and f.GetID and GetChatWindowInfo and GetChatWindowInfo(f:GetID())
    return (name and name ~= "") and name or "Chat"
  end
  CB.realState = {
    -- (a floating whisper window leaves the chat and its title as they are)
    Showing = function() local w = WH() return w and w.embedded and w.Showing() or nil end,
    IsChan = function(s) local w = WH() return s and w and w.windows[s] and w.windows[s].chan and true or false end,
    Unread = function() local w = WH() return w and w.Unread and w.Unread() or 0 end,
    ChanUnread = function(key) local w = WH() local c = w and w.windows["#" .. key] return c and c.unread or 0 end,
    ChanOn = function(key) return CHH() and CHH().On(key) end,
    ChatName = ChatName,
    Folded = function() return S().barfolded == "1" end,
    -- our raid chat window (chat-raid.lua; it loads after this module)
    RaidAvail = function() return pfUI.raidchat and pfUI.raidchat.Show and not (C.disabled and C.disabled["chat-raid"] == "1") and true or false end,
    RaidOn = function() local RC = pfUI.raidchat return RC and RC.frame and RC.frame:IsShown() and true or false end,
    AdvertsOn = function() return pfUI.adverts and pfUI.adverts.On() or false end,
    AdvertsShown = function() return pfUI.adverts and pfUI.adverts.Shown() or false end,
  }
  local R = CB.New(chat, { name = "pfChatTopBar", st = CB.realState })
  CB.R = R
  local bar = R.bar
  CB.bar = bar
  bar:Hide()
  R.room:Hide()
  local btns = R.btns
  CB.btns = btns
  CB.chanBtns = R.chans

  -- tooltips and clicks on the real buttons
  local function Wire(x, tip, onClick)
    x.tip = tip
    x:SetScript("OnClick", function() onClick(this, arg1) end)
    x:SetScript("OnEnter", function()
      local v = CB.V[CB.Look()]
      this.hovered = true
      this.hl:SetVertexColor(1, 1, 1, v and v.hover or .06)
      GameTooltip:SetOwner(this, "ANCHOR_TOP")
      GameTooltip:SetText(this.label or "", 1, 1, 1)
      if this.tip then GameTooltip:AddLine(type(this.tip) == "function" and this.tip() or this.tip, .75, .75, .75, 1) end
      GameTooltip:Show()
    end)
    x:SetScript("OnLeave", function() this.hovered = nil this.hl:SetVertexColor(1, 1, 1, 0) GameTooltip:Hide() end)
  end

  -- the docked chat windows (General, Combat Log, ...): the name of the shown one, and a menu
  function CB.Docked()
    local out = {}
    for i = 1, (_G.NUM_CHAT_WINDOWS or 7) do
      local f = _G["ChatFrame" .. i]
      local name = GetChatWindowInfo and GetChatWindowInfo(i)
      if f and name and name ~= "" and (i == 1 or f.isDocked) then table.insert(out, { key = i, label = name, frame = f }) end
    end
    return out
  end
  function CB.ShowChat(i)
    local w = WH()
    if w and w.embedded and w.HideView then w.HideView() end
    local f = i and _G["ChatFrame" .. i]
    if f then
      _G.SELECTED_CHAT_FRAME = f
      if FCF_SelectDockFrame then FCF_SelectDockFrame(f) end
    end
    CB.Paint()
  end

  -- shut the conversation, inside the chat or floating
  function CB.Back()
    local w = WH()
    if w and w.HideView then w.HideView() end
    CB.ShowChat()
  end

  -- (27 Nov 2026, Javelin on Discord: no way to the channel settings / colours in the new chat. His fix, taken:
  -- left-click = pick a chat window (Whispers left out, it has its own button), right-click = the game's own window
  -- menu (lock, rename, font size, filters, channels, colours) - the menu the hidden tab strip used to give.)
  function CB.WindowMenu(self)
    local frame = _G.SELECTED_CHAT_FRAME or _G.ChatFrame1
    local id = frame and frame.GetID and frame:GetID()
    local dd = id and _G["ChatFrame" .. id .. "TabDropDown"]
    if not dd or not _G.ToggleDropDownMenu then return false end
    if CB.menu then CB.menu:Hide() end
    ToggleDropDownMenu(1, nil, dd, "cursor", 0, 0)
    return true
  end
  local function Menu(self, list, fn)
    local W = pfUI.octoui and pfUI.octoui.W
    if not W or not W.Menu then return false end
    if CB.menu and CB.menu:IsShown() then CB.menu:Hide() return true end
    if CB.menu then CB.menu:Hide() end
    CB.menu = W.Menu(self, list, 150, fn)
    if CB.menu then CB.menu:Show() end
    return true
  end
  Wire(btns.chat, function()
    return "Left-click: pick a chat window (General, Combat Log ...) - or, while a conversation shows, back to chat.\n"
      .. "Right-click: the chat window's settings (font size, filters, channels, colours, lock, rename)."
  end, function(self, button)
    local w = WH()
    if button == "RightButton" then CB.WindowMenu(self) return end
    -- (the Header's big title: everything to read, as the small title does)
    if CB.LayoutKey() == "header" and B().titlemenu ~= "0" then CB.ViewMenu(self) return end
    if w and w.embedded and w.Showing() then CB.ShowChat() return end
    if _G.CloseDropDownMenus then CloseDropDownMenus() end
    local list = {}
    local whispers = pfUI.chatOcto and pfUI.chatOcto.WHISPERS or "Whispers"
    for _, e in ipairs(CB.Docked()) do if e.label ~= whispers then table.insert(list, e) end end
    if table.getn(list) < 2 or not Menu(self, list, function(k) CB.ShowChat(k) end) then CB.ShowChat() end
  end)
  Wire(btns.whispers, function()
    local w = WH()
    local total, people = 0, 0
    if w and w.Unread then total, people = w.Unread() end
    if w and not w.embedded then
      return (total > 0 and (total .. " new from " .. people .. (people == 1 and " person" or " people") .. ". ") or "")
        .. "Click: open or shut the whisper window. Right-click: the Whispers page, to whisper someone new."
    end
    if total > 0 then return total .. " new from " .. people .. (people == 1 and " person" or " people") .. ". Click: the Whispers page, new ones on top." end
    return "The Whispers page: everyone you talk to, and a box to whisper someone new. Click again while talking to someone: the list opens over the conversation."
  end, function(self, button)
    local w = WH()
    if not w then return end
    -- (10 Dec 2026) the floating window: open on the oldest new one, or shut; right-click (or nobody yet) the Whispers page
    if not w.embedded and button ~= "RightButton" then
      local name = w.Showing()
      if name and string.sub(name, 1, 1) ~= "#" and (not w.Oldest or not w.Oldest()) then w.HideView() CB.Paint() return end
      if w.ShowWhispers() then CB.Paint() return end
    end
    -- (5 Dec 2026, user: clicking Whispers brings up the whispers page) a conversation showing: back to chat first
    -- (5 Dec 2026, user: "Once you have a live whisper window clicking whisper again shouldnt close it should just bring
    -- up the whisper list") the conversation stays open; the list opens over it
    if w.TogglePage then w.TogglePage(R.host) elseif not w.ShowWhispers() then w.HistoryMenu(btns.history) end
    CB.Paint()
  end)
  for _, xx in ipairs(R.chans) do
    local x = xx
    local kind = x.histKind
    Wire(x, function()
      local n = CHH() and table.getn(CHH().Lines(kind.key)) or 0
      local turn = (R.chanFit or 0) > 0 and (R.chanFit or 0) < (R.chanN or 0)
      return kind.name .. " history (" .. n .. " lines). Read it here and talk there from the box. Click again: back to chat."
        .. (turn and "\nRight-click or mouse wheel: the next channels here." or "")
    end, function(self, button)
      -- (a column with more channels than spots: right-click turns them)
      if button == "RightButton" and (R.chanFit or 0) > 0 and (R.chanFit or 0) < (R.chanN or 0) then
        CB.TurnChannels(1)
        return
      end
      local w = WH()
      if not w then return end
      if w.Showing() == "#" .. kind.key then CB.Back() else w.OpenChannel(kind.key) end
      CB.Paint()
    end)
  end
  -- turn the channels a column shows (wheel over it, right-click a channel)
  function CB.TurnChannels(d)
    if not R.chanN or (R.chanFit or 0) >= R.chanN then return end
    R.chanOff = (R.chanOff or 0) + d
    CB.Paint()
  end
  -- (5 Dec 2026, user: the conversation's Days / + / T / ? "to top bar give them the layouts style you have picked for
  -- your chat frame", and "a quick add player ... a + with add player") while a whisper conversation shows inside the
  -- chat, its buttons sit in the chat's top room, made and skinned like the bar's own buttons
  -- (10 Dec 2026, dennis on Discord: they overlapped the bar) where the bar itself sits in the top room (Top bar and
  -- Header) they get a row of their own under it, and the conversation starts below that row
  R.cv = {}
  R.cvRow = CreateFrame("Frame", nil, R.room)
  R.cvRow:SetHeight(CB.H)
  R.cvRow:SetPoint("TOPLEFT", R.room, "BOTTOMLEFT", 0, -1)
  R.cvRow:SetPoint("TOPRIGHT", R.room, "BOTTOMRIGHT", 0, -1)
  local function Conv(key, label, tip, fn)
    local x = CB.MakeButton(R.room, label, .85, .85, .88)
    x.label = label
    x:SetFrameLevel(R.room:GetFrameLevel() + 4)
    -- (over the chat window's own lines, which lie under the second row: the layer the conversation is in)
    x:SetFrameStrata("MEDIUM")
    Wire(x, tip, fn)
    x:Hide()
    R.cv[key] = x
    return x
  end
  local function Them() local w = WH() return w and w.Showing() end
  Conv("add", "+ Add player", "Whisper someone new: the Whispers list opens with its name box ready. Type a name, then Enter.",
    function() local w = WH() if w and w.AddPlayer then w.AddPlayer(R.host) end end)
  Conv("days", "Days v", "Jump to a day in this conversation.\nShift + wheel down on the lines: back to now.",
    function(self) local w = WH() if w and w.DaysMenu then w.DaysMenu(self) end end)
  Conv("invite", "Invite", "Invite them to your group.", function() local n = Them() if n then InviteByName(n) end end)
  Conv("target", "Target", "Target them (when they are near).", function() local n = Them() if n then TargetByName(n, true) end end)
  Conv("who", "Who", "/who: their level, guild and zone.", function() local n = Them() if n then SendWho("n-" .. n) end end)
  function CB.PaintConvo()
    local w = WH()
    if w then w.barButtons = true end
    local name = w and w.embedded and w.Showing()
    local c = name and w.windows and w.windows[name]
    local on = c and not c.chan and R.room:IsShown()
    for _, x in pairs(R.cv) do x:Hide() end
    local own = on and CB.L[CB.LayoutKey()].place == "inside"
    if w and w.Drop then w.Drop(own and CB.H + 1 or 0) end
    if not on then return end
    local row = own and R.cvRow or R.room
    local look = CB.Look()
    local h = math.max(14, CB.H - 4)
    local left = (R.title and R.title:IsShown()) and R.title or nil
    local add = R.cv.add
    CB.SkinButton(add, look, "text", h)
    add:SetLabel("+ Add player")
    add:ClearAllPoints()
    if left then add:SetPoint("LEFT", left, "RIGHT", 10, 0) else add:SetPoint("LEFT", row, "LEFT", 4, 0) end
    add:Show()
    local prev
    local used = 0
    for _, k in ipairs({ "who", "target", "invite", "days" }) do
      local x = R.cv[k]
      if k ~= "days" or table.getn(c.days or {}) > 0 then
        CB.SkinButton(x, look, "text", h)
        x:SetLabel(x.label == "Days v" and "Days v" or x.label)
        x:ClearAllPoints()
        if prev then x:SetPoint("RIGHT", prev, "LEFT", -2, 0) else x:SetPoint("RIGHT", row, "RIGHT", -4, 0) end
        x:Show()
        used = used + (x:GetWidth() or 0) + 2
        prev = x
      end
    end
    -- a narrow chat: just the +
    local room = HostW(R) - 4 - 8 - used - (left and ((left:GetStringWidth() or 0) + 16) or 0)
    if (add:GetWidth() or 0) > room then add:SetLabel("+") end
  end

  local function Wheel() CB.TurnChannels(arg1 > 0 and -1 or 1) end
  bar:SetScript("OnMouseWheel", Wheel)
  for _, x in pairs(btns) do x:SetScript("OnMouseWheel", Wheel) end
  Wire(btns.chanmenu, "Guild, officer, party, raid, battleground and say history. Pick one to read it here and talk there.",
    function(self)
      local w = WH()
      if not w then return end
      local list = {}
      for _, x in ipairs(R.chans) do
        local k = x.histKind
        if CB.realState.ChanOn(k.key) and CB.ShowKey(k.key) then
          local n = CB.realState.ChanUnread(k.key)
          table.insert(list, { key = k.key, label = k.name .. (n > 0 and ("  |cff66ff66" .. n .. "|r") or "") })
        end
      end
      Menu(self, list, function(k)
        if w.Showing() == "#" .. k then CB.Back() else w.OpenChannel(k) end
        CB.Paint()
      end)
    end)
  -- our raid chat window: open / shut (lit while it shows)
  function CB.ToggleRaid()
    local RC = pfUI.raidchat
    if not RC then return end
    if RC.frame and RC.frame:IsShown() then RC.Hide() elseif RC.Open then RC.Open() else RC.Show() end
    CB.HookRaid()
    CB.Paint()
  end
  function CB.HookRaid()
    local RC = pfUI.raidchat
    if not RC or CB.rcHooked or not RC.frame or not HookScript then return end
    CB.rcHooked = true
    HookScript(RC.frame, "OnShow", function() if bar:IsShown() then CB.Paint() end end)
    HookScript(RC.frame, "OnHide", function() if bar:IsShown() then CB.Paint() end end)
  end
  function CB.ToolLines()
    local st, list = CB.realState, {}
    local function State(on, shown) return shown and "  |cff66ff66open|r" or not on and "  |cff888888off|r" or "" end
    if st.RaidAvail() then
      table.insert(list, { key = "raid", label = "|cffff8c26Raid chat|r" .. State(true, st.RaidOn()),
        tip = "Raid calls, taunts, overaggro, healer mana and loot. Click to open or shut it." })
    end
    if pfUI.adverts then
      table.insert(list, { key = "adverts", label = "|cffffd100Adverts|r" .. State(st.AdvertsOn(), st.AdvertsShown()),
        tip = st.AdvertsOn() and "Groups, PvP, trade and guild adverts from your chat channels, sorted. Click to open or shut it."
          or "Groups, PvP, trade and guild adverts from your chat channels, sorted. It is off: click to switch it on and open it." })
    end
    return list
  end
  function CB.PickTool(k) if k == "raid" then CB.ToggleRaid() elseif pfUI.adverts then pfUI.adverts.Toggle() end end
  Wire(btns.raid, function()
    local both = RaidHas(R) and CB.realState.AdvertsOn()
    return both and "Raid chat and Adverts. Click: pick which one to open."
      or "Click: open or shut it. Right-click: pick between Raid chat and Adverts."
  end, function(self, button)
    local raid, adv = RaidHas(R), CB.realState.AdvertsOn()
    if (button == "RightButton" or (raid and adv)) and Menu(self, CB.ToolLines(), CB.PickTool) then return end
    CB.PickTool(raid and "raid" or "adverts")
  end)

  -- (28 Nov 2026, user: "make it clickable and changeable") everything to read in one menu: your chat windows,
  -- Whispers, every channel's history, the raid chat. The small title and the Header's big one open it.
  function CB.ViewMenu(self)
    local w = WH()
    local list = {}
    local whispers = pfUI.chatOcto and pfUI.chatOcto.WHISPERS or "Whispers"
    for _, e in ipairs(CB.Docked()) do
      if e.label ~= whispers then table.insert(list, { key = "w" .. e.key, label = e.label }) end
    end
    if w then
      local total = w.Unread and w.Unread() or 0
      table.insert(list, { key = "whispers", label = "Whispers" .. (total > 0 and ("  |cff66ff66" .. total .. "|r") or "") })
    end
    for _, x in ipairs(R.chans) do
      local k = x.histKind
      if CB.realState.ChanOn(k.key) then
        local n = CB.realState.ChanUnread(k.key)
        table.insert(list, { key = "#" .. k.key, label = Hex(k.color[1], k.color[2], k.color[3]) .. k.name .. "|r"
          .. (n > 0 and ("  |cff66ff66" .. n .. "|r") or "") })
      end
    end
    for _, l in ipairs(CB.ToolLines()) do table.insert(list, l) end
    Menu(self, list, function(k)
      if string.sub(k, 1, 1) == "w" and k ~= "whispers" then CB.ShowChat(tonumber(string.sub(k, 2)))
      elseif k == "whispers" then btns.whispers:GetScript("OnClick")()
      elseif k == "raid" or k == "adverts" then CB.PickTool(k)
      elseif w then
        if w.Showing() == k then CB.Back() else w.OpenChannel(string.sub(k, 2)) end
        CB.Paint()
      end
    end)
  end
  R.titleBtn:SetScript("OnClick", function()
    if arg1 == "RightButton" then CB.WindowMenu(this) else CB.ViewMenu(this) end
  end)
  R.titleBtn:SetScript("OnEnter", function()
    GameTooltip:SetOwner(this, "ANCHOR_TOP")
    GameTooltip:SetText("What you read", 1, 1, 1)
    GameTooltip:AddLine("Left-click: pick it - a chat window, Whispers, a channel's history or the raid chat.\n"
      .. "Right-click: the chat window's settings.", .75, .75, .75, 1)
    GameTooltip:Show()
  end)
  R.titleBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)

  Wire(btns.history, "Everyone you whispered with in the kept days. Pick one for the whole conversation.",
    function(self) if WH() then WH().HistoryMenu(self) end CB.Paint() end)
  Wire(btns.fold, "Fold the buttons to a small arrow (your chat stays as it is).", function()
    S().barfolded = S().barfolded == "1" and "0" or "1"
    CB.Layout()
  end)

  -- the bar's width (tests and old callers)
  function CB.Width() return HostW(R) - 4 end

  function CB.Layout()
    if not CB.On() then bar:Hide() R.room:Hide() return end
    bar:Show()
    R.room:Show()
    CB.Paint()
  end
  function CB.Paint()
    if not bar:IsShown() then return end
    CB.Draw(R)
    if CB.PaintConvo then CB.PaintConvo() end
    CB.pulse = R.alerting
    bar:SetScript("OnUpdate", CB.Tick)
    -- (the wheel turns a column's channels when it has more than spots; anywhere else the wheel is left alone)
    local turn = (R.chanFit or 0) > 0 and (R.chanFit or 0) < (R.chanN or 0) and CB.L[CB.LayoutKey()].place == "column"
    if bar.EnableMouseWheel then
      bar:EnableMouseWheel(turn and true or false)
      for _, x in pairs(btns) do x:EnableMouseWheel(turn and true or false) end
    end
  end
  -- something new: its alert runs every frame; the first second after it shows, everything lays itself out again
  -- once the game has given the chat its size
  function CB.Tick()
    local now = GetTime()
    if CB.relayAt and now >= CB.relayAt then
      CB.relayAt = nil
      CB.Paint()
      return
    end
    if not CB.pulse then
      if not CB.relayAt then this:SetScript("OnUpdate", nil) end
      return
    end
    if (this.t or 0) > now then return end
    this.t = now + .03
    CB.Animate(R, now)
  end
  bar:SetScript("OnShow", function()
    CB.relayAt = GetTime() + .3
    this:SetScript("OnUpdate", CB.Tick)
  end)

  -- ---------------------------------------------------------------- the chat's own background

  -- (28 Nov 2026, user: "Make a simple slider aswell which changes the background opacity and colour the one atm doesn't
  -- seem to work") The Windows page's Background only counted with "My own colours" ticked, and an open conversation
  -- drew its own fixed dark colour over the chat. One colour + opacity now, live, on both chats and the conversation.
  function CB.ChatBG()
    local G = C.chat.global
    local s = (G.custombg == "1") and G.background or C.appearance.border.background
    local r, g, b, a = GetStringColor(s or "0,0,0,.8")
    return tonumber(r) or 0, tonumber(g) or 0, tonumber(b) or 0, tonumber(a) or .8
  end
  function CB.ApplyChatBG()
    local r, g, b, a = CB.ChatBG()
    local G = C.chat.global
    local er, eg, eb, ea = GetStringColor((G.custombg == "1" and G.border) or C.appearance.border.color or "0,0,0,1")
    for _, p in ipairs({ pfUI.chat and pfUI.chat.left, pfUI.chat and pfUI.chat.right }) do
      if p and p.backdrop then
        p.backdrop:SetBackdropColor(r, g, b, a)
        p.backdrop:SetBackdropBorderColor(tonumber(er) or 0, tonumber(eg) or 0, tonumber(eb) or 0, tonumber(ea) or 1)
      end
    end
    local w = WH()
    if w and w.embedded and w.hub and w.hub.SetBackdropColor then w.hub:SetBackdropColor(r, g, b, a) end
    for _, pv in ipairs(CB.previews or {}) do if pv:IsVisible() then pv.Draw() end end
  end
  function CB.SetChatBG(r, g, b, a)
    local G = C.chat.global
    if G.custombg ~= "1" then
      -- (keep the border as it looked)
      G.border = C.appearance.border.color or G.border
      G.custombg = "1"
    end
    local cr, cg, cb, ca = CB.ChatBG()
    G.background = string.format("%.3f,%.3f,%.3f,%.2f", r or cr, g or cg, b or cb, a or ca)
    CB.ApplyChatBG()
  end

  -- ---------------------------------------------------------------- the info strips

  -- the strips' words (Panels tab, C.panel.ot*): font, size, edge, colour, label / value colours, capitals, glow;
  -- "auto" = the new chat's frame (pfUI's own on the old chat)
  local function PN() return C.panel or {} end
  -- the words as they are shown: capitals, then label and value colours ("Guild: 10" -> label "Guild:", value "10";
  -- "100% Armor" -> the numbers are values). Words that carry their own colour codes keep them.
  function CB.StripWords(t)
    if type(t) ~= "string" then return t end
    local p = PN()
    if p.otcase == "upper" then t = CB.Case(t, "upper") end
    local lab, val = p.otlabel or "", p.otvalue or ""
    if (lab ~= "" or val ~= "") and not string.find(t, "|", 1, true) then
      local lc = lab ~= "" and Hex(RGB(lab, 1, 1, 1)) or "|cffffffff"
      local vc = val ~= "" and Hex(RGB(val, 1, 1, 1)) or lc
      local _, _, l, rest = string.find(t, "^([^:]+:)%s*(.*)$")
      if l then
        t = lc .. l .. "|r " .. vc .. rest .. "|r"
      else
        t = lc .. string.gsub(t, "(%d[%d%.,%%]*)", function(n) return vc .. n .. lc end) .. "|r"
      end
    end
    return t
  end
  local function StripText(fs, look)
    if not fs or not fs.GetFont then return end
    if not fs.cbFont then
      local fn, sz, fl = fs:GetFont()
      if fn then fs.cbFont = { fn, sz, fl or "" } end
    end
    local o = fs.cbFont or { pfUI.font_default, 12, "OUTLINE" }
    local font, size, edge = o[1], o[2], nil
    local flags = o[3]
    if look and look ~= "classic" then
      font = CB.Font(look)
      size = Num("fontsize", 11, look)
      -- (a small preview tile: small words, so the three slots never cut off)
      if fs.cbSmall then size = math.min(size, 9) end
      edge = CB.Get("edge", look)
    end
    local p = PN()
    if p.otfont and p.otfont ~= "auto" then font = CB.FontPath(p.otfont) end
    if tonumber(p.otsize) and tonumber(p.otsize) > 0 then size = tonumber(p.otsize) end
    if fs.cbSmall then size = math.min(size, 10) end
    if p.otedge and p.otedge ~= "auto" then edge = p.otedge end
    if edge then flags = (edge == "outline") and "OUTLINE" or "" end
    fs:SetFont(font, size, flags)
    Edge(fs, edge)
    if p.otcolor and p.otcolor ~= "" then
      fs:SetTextColor(RGB(p.otcolor, 1, 1, 1))
      fs.cbColored = true
    elseif fs.cbColored then
      fs:SetTextColor(1, 1, 1)
      fs.cbColored = nil
    end
    -- the glow: the same words under them in a thick coloured outline
    local glow = p.otglow or "0"
    if glow ~= "0" then
      if not fs.cbGhost then
        fs.cbGhost = fs:GetParent():CreateFontString(nil, "BACKGROUND")
        fs.cbGhost:SetAllPoints(fs)
      end
      local gr, gg, gb = RGB(p.otglowcolor, CB.Accent(look))
      fs.cbGhost:SetFont(font, size, "THICKOUTLINE")
      fs.cbGhost:SetJustifyH((fs.GetJustifyH and fs:GetJustifyH()) or "CENTER")
      fs.cbGhost:SetTextColor(gr, gg, gb)
      fs.cbGhost:SetAlpha(glow == "strong" and .85 or .45)
      fs.cbGhost:Show()
    elseif fs.cbGhost then
      fs.cbGhost:Hide()
    end
    -- the panel module sets the words every update: its SetText goes through CB.StripWords (and the glow copies them)
    if not fs.cbSetText and (p.otcase == "upper" or (p.otlabel or "") ~= "" or (p.otvalue or "") ~= "" or glow ~= "0") then
      fs.cbSetText = fs.SetText
      fs.SetText = function(self, t)
        self.cbRaw = t
        self:cbSetText(CB.StripWords(t))
        if self.cbGhost then self.cbGhost:SetText(Plain(t)) end
      end
    end
    if fs.cbSetText then fs:SetText(fs.cbRaw or fs:GetText()) end
  end
  CB.StripTextStyle = StripText

  -- the frame of a strip (pfPanelLeft or a preview's): look = nil puts pfUI's own colours back
  function CB.SkinStrip(f, texts, look, shadow)
    local bd = f and (f.backdrop or f)
    if not bd or not bd.SetBackdropColor then return end
    local v = look and CB.V[look]
    local a = v and Clamp(Num("stripalpha", 1, look)) or 1
    local own = v and v.strip ~= "pfui" and CB.Get("strip", look) ~= "0"
    local br, bg, bb, ba, er, eg, eb, ea
    if own then
      br, bg, bb = RGB(CB.Get("tint", look), .035, .035, .043)
      ba = v.base
      er, eg, eb, ea = Col(v.strip.edge or { 0, 0, 0, 0 }, look)
    else
      br, bg, bb, ba = GetStringColor(C.appearance.border.background)
      er, eg, eb, ea = GetStringColor(C.appearance.border.color)
    end
    bd:SetBackdropColor(tonumber(br) or 0, tonumber(bg) or 0, tonumber(bb) or 0, (tonumber(ba) or 1) * a)
    bd:SetBackdropBorderColor(tonumber(er) or 0, tonumber(eg) or 0, tonumber(eb) or 0, (tonumber(ea) or 1) * a)
    if shadow and shadow.SetBackdropBorderColor then
      local sa = (tonumber(C.appearance.border.shadow_intensity) or .35) * a
      if own and v.base < .5 then sa = 0 end
      shadow:SetBackdropBorderColor(0, 0, 0, sa)
    end
    if not f.cbTop then
      f.cbTop = bd:CreateTexture(nil, "OVERLAY")
      f.cbTop:SetTexture(WHITE)
      f.cbDivs = {}
      for i = 1, 2 do
        local d = bd:CreateTexture(nil, "OVERLAY")
        d:SetTexture(WHITE)
        f.cbDivs[i] = d
      end
    end
    local px = CB.Px(bd)
    f.cbTop:ClearAllPoints()
    if own and v.strip.top then
      f.cbTop:SetPoint("TOPLEFT", bd, "TOPLEFT", px, -px)
      f.cbTop:SetPoint("TOPRIGHT", bd, "TOPRIGHT", -px, -px)
      f.cbTop:SetHeight(px)
      local r, g, b, ta = Col(v.strip.top, look, a)
      f.cbTop:SetVertexColor(r, g, b, ta)
      f.cbTop:Show()
    else
      f.cbTop:Hide()
    end
    -- dividers between the three slots (Panels tab)
    local w = bd:GetWidth() or 0
    for i, d in ipairs(f.cbDivs) do
      d:ClearAllPoints()
      if PN().otdivs == "1" and w > 30 then
        d:SetWidth(px)
        d:SetPoint("TOP", bd, "TOPLEFT", math.floor(w * i / 3), -4)
        d:SetPoint("BOTTOM", bd, "BOTTOMLEFT", math.floor(w * i / 3), 4)
        local r, g, b, da = 1, 1, 1, .14
        if v and v.divs then r, g, b, da = Col(v.divs, look) end
        d:SetVertexColor(r, g, b, da)
        d:Show()
      else
        d:Hide()
      end
    end
    for _, fs in ipairs(texts or {}) do StripText(fs, look) end
  end
  local function Strip() return pfUI.panel and pfUI.panel.left end
  local function StripTexts(p)
    local out = {}
    for _, k in ipairs({ "left", "center", "right" }) do
      if p and p[k] and p[k].text then table.insert(out, p[k].text) end
    end
    return out
  end
  local function TextsTouched()
    local p = PN()
    return (p.otfont and p.otfont ~= "auto") or (tonumber(p.otsize) or 0) > 0 or (p.otedge and p.otedge ~= "auto")
      or (p.otcolor and p.otcolor ~= "") or p.otcase == "upper" or (p.otlabel or "") ~= "" or (p.otvalue or "") ~= ""
      or (p.otglow or "0") ~= "0" or p.otdivs == "1"
  end
  function CB.ApplyStrip()
    local p = Strip()
    local on = CB.On()
    if p and (on or p.cbTouched or TextsTouched()) then
      p.cbTouched = true
      CB.SkinStrip(p, StripTexts(p), on and CB.Look() or nil, p.backdrop_shadow)
    end
    -- the right strip: the same look as the left one (7 Dec 2026, Rcee on Discord: "the right chat bottom bar does not
    -- change to match the left chat bottom bar" - it used to get the words and dividers only)
    local rp = pfUI.panel and pfUI.panel.right
    local b = B()
    local rOwn = (b.rstriptint or "") ~= "" or (tonumber(b.rstripalpha) or 1) < 1
    if rp and (on or rp.cbTouched or TextsTouched() or rOwn) then
      rp.cbTouched = true
      CB.SkinStrip(rp, StripTexts(rp), on and CB.Look() or nil, rp.backdrop_shadow)
    end
    -- (29 Nov 2026, user after Javelin's black bars: "the top and bottom bars and even the bottom bar on the right all
    -- have background colour changes and faders ... easily found") a colour of their own for either strip, and the
    -- right strip's opacity (the left's is the frame's "stripalpha"); set in the Design and Panels tabs' "Bar
    -- backgrounds" card. "" = as before.
    local function Own(f, tint, alpha)
      local bd = f and (f.backdrop or f)
      if not (bd and bd.SetBackdropColor) then return end
      -- the colour the strip has now (its look), then ours on top: colour, and the fill's opacity
      local r, g, bb, a = bd:GetBackdropColor()
      if (tint or "") ~= "" then r, g, bb = RGB(tint, r, g, bb) end
      if alpha then a = alpha end
      bd:SetBackdropColor(r or 0, g or 0, bb or 0, a or 1)
      if alpha then
        -- the edge and shadow fade with it, so 0% leaves only the words
        local er, eg, eb, ea = bd:GetBackdropBorderColor()
        bd:SetBackdropBorderColor(er or 0, eg or 0, eb or 0, math.min(ea or 1, alpha))
        if f.backdrop_shadow and f.backdrop_shadow.SetBackdropBorderColor then
          f.backdrop_shadow:SetBackdropBorderColor(0, 0, 0, (tonumber(C.appearance.border.shadow_intensity) or .35) * alpha)
        end
      end
    end
    if p and (b.lstriptint or "") ~= "" then Own(p, b.lstriptint, nil) end
    if rp and rOwn then Own(rp, b.rstriptint, tonumber(b.rstripalpha) or 1) end
    CB.SkinArrow()
  end

  -- (14 Dec 2026, user: "could we make the end arrow match the layout we pick looks off") the panel arrow at the
  -- strip's end (panel.lua, pfUI.panel.right.hide): its box takes the strip's own fill and edge, its arrow the frame's
  -- accent. Off the new chat: pfUI's look and the lighter grey arrow (panel.lua) again.
  -- (14 Dec 2026, user: "only one side has done it") both strips' arrows: the left strip has pfUI's own one too
  function CB.SkinArrow()
    local P = pfUI.panel
    if not P then return end
    if P.left and P.left.hide then CB.SkinOneArrow(P.left.hide) end
    if P.right and P.right.hide then CB.SkinOneArrow(P.right.hide) end
  end
  function CB.SkinOneArrow(arrow)
    local bd = arrow.backdrop or arrow
    local strip = arrow:GetParent()
    local sbd = strip and (strip.backdrop or strip)
    local on = CB.On()
    if on and bd.SetBackdropColor and sbd and sbd.GetBackdropColor then
      local r, g, b, a = sbd:GetBackdropColor()
      bd:SetBackdropColor(r or 0, g or 0, b or 0, a or 1)
      local er, eg, eb, ea = sbd:GetBackdropBorderColor()
      bd:SetBackdropBorderColor(er or 0, eg or 0, eb or 0, ea or 1)
      arrow.cbSkinned = true
    elseif arrow.cbSkinned and bd.SetBackdropColor then
      arrow.cbSkinned = nil
      local br, bg, bb, ba = GetStringColor(C.appearance.border.background)
      local er, eg, eb, ea = GetStringColor(C.appearance.border.color)
      bd:SetBackdropColor(tonumber(br) or 0, tonumber(bg) or 0, tonumber(bb) or 0, tonumber(ba) or 1)
      bd:SetBackdropBorderColor(tonumber(er) or 0, tonumber(eg) or 0, tonumber(eb) or 0, tonumber(ea) or 1)
    end
    if arrow.texture then
      if on then
        local r, g, b = CB.Accent()
        arrow.texture:SetVertexColor(r or .65, g or .65, b or .65, 1)
      else
        arrow.texture:SetVertexColor(.65, .65, .65, 1)
      end
    end
  end

  -- ---------------------------------------------------------------- fade when idle

  -- busy = the mouse on the chat, its buttons or the strip, typing, a menu open, a new whisper waiting
  function CB.Busy()
    if CB.pulse then return true end
    if _G.ChatFrameEditBox and ChatFrameEditBox:IsVisible() then return true end
    if CB.menu and CB.menu:IsShown() then return true end
    if _G.DropDownList1 and DropDownList1:IsShown() then return true end
    if MouseIsOver then
      if chat:IsVisible() and MouseIsOver(chat) then return true end
      if bar:IsVisible() and MouseIsOver(bar) then return true end
      local p = Strip()
      if p and p:IsVisible() and MouseIsOver(p) then return true end
    end
    return false
  end
  CB.alphaNow = 1
  local fader = CreateFrame("Frame")
  CB.fader = fader
  local function SetFaded(a)
    CB.alphaNow = a
    bar:SetAlpha(a)
    R.room:SetAlpha(a)
    local p = Strip()
    if not p then return end
    if CB.On() and a < 1 then
      p:SetAlpha(a)
      CB.stripFaded = true
    elseif CB.stripFaded then
      p:SetAlpha(1)
      CB.stripFaded = nil
    end
  end
  local function FadeNum(k, d) return tonumber(B()[k]) or d end
  function CB.FadeTick()
    local now = GetTime()
    if (this.t or 0) > now then return end
    this.t = now + .03
    local on = B().fade == "1" and CB.On()
    local want = 1
    if on then
      if CB.Busy() then CB.lastBusy = now end
      if now - (CB.lastBusy or 0) > FadeNum("fadedelay", 4) then want = FadeNum("fadealpha", 0) end
    end
    local cur = CB.alphaNow
    if math.abs(cur - want) > .001 then
      -- out slowly (about a second), back quickly
      if want > cur then cur = math.min(want, cur + .2) else cur = math.max(want, cur - .05) end
      SetFaded(cur)
    elseif not on then
      this:SetScript("OnUpdate", nil)
    end
  end
  function CB.ApplyFade()
    CB.lastBusy = GetTime()
    fader:SetScript("OnUpdate", CB.FadeTick)
  end

  -- ---------------------------------------------------------------- picking, all at once

  CB.previews = {}
  function CB.ApplyLook()
    CB.ApplyStrip()
    CB.ApplyFade()
    if bar:IsShown() then CB.Paint() end
    for _, pv in ipairs(CB.previews) do if pv:IsVisible() then pv.Draw() end end
  end
  -- pick a layout / a frame for the layout in use (each layout keeps its own frame)
  function CB.SetLayout(layout)
    if not CB.L[layout] then return end
    C.chat.bar.layout = layout
    CB.ApplyLook()
  end
  function CB.SetLook(look, layout)
    if not CB.V[look] then return end
    CB.LSet("frame", look, layout)
    CB.ApplyLook()
  end
  -- a frame's settings back to how it came
  CB.KEYS = { "tint", "alpha", "stripalpha", "strip", "accent", "font", "fontsize", "edge", "icons" }
  function CB.ResetLook(look)
    look = look or CB.Look()
    for _, k in ipairs(CB.KEYS) do
      local key = look .. "_" .. k
      local d = pfUI.ConfigDefault and pfUI.ConfigDefault(C.chat.bar, key)
      if d then C.chat.bar[key] = d end
    end
    CB.ApplyLook()
  end

  -- ---------------------------------------------------------------- old / new

  -- the tab strip that only showed on mouse-over is kept away while the new chat stands in its place
  local top = chat.panelTop
  local function HoldTabs(hold)
    if not top then return end
    if hold then
      if not top.pfShow then top.pfShow = top.Show end
      top.Show = function() end
      top:Hide()
    elseif top.pfShow then
      top.Show = top.pfShow
      top.pfShow = nil
    end
  end
  function CB.Apply()
    local on = CB.On()
    local w = WH()
    HoldTabs(on)
    -- (the conversation view hangs under the chat's top room)
    if w then w.embedTop = on and R.room or nil end
    if w and w.Embed then
      local inside = on and (not w.WantsChat or w.WantsChat())
      if inside and not w.embedded then w.Embed(true) elseif not inside and w.embedded then w.Embed(false) end
    end
    CB.ApplyStrip()
    -- (the raid chat button lights while its window shows, opened by us, by the raid or its own buttons)
    local RC = pfUI.raidchat
    if RC and not CB.rcShowHook and hooksecurefunc then
      CB.rcShowHook = true
      hooksecurefunc(RC, "Show", function() CB.HookRaid() if bar:IsShown() then CB.Paint() end end)
    end
    CB.HookRaid()
    if pfUI.adverts then pfUI.adverts.onChange = function() if CB.On() then CB.Layout() end end end
    if on then
      if w then w.onChange = CB.Paint end
      CB.Layout()
      CB.relayAt = GetTime() + 1
      bar:SetScript("OnUpdate", CB.Tick)
    else
      bar:Hide()
      R.room:Hide()
      if CB.PaintRight then CB.PaintRight() end
      SetFaded(1)
    end
    CB.ApplyFade()
  end
  -- (placed again when the chat changes size; a hook, so the chat's own script stays)
  if HookScript then HookScript(chat, "OnSizeChanged", function() if bar:IsShown() then CB.Paint() end end) end

  local ev = CreateFrame("Frame")
  ev:RegisterEvent("PLAYER_ENTERING_WORLD")
  ev:RegisterEvent("UPDATE_CHAT_WINDOWS")
  ev:SetScript("OnEvent", function()
    if event == "PLAYER_ENTERING_WORLD" then CB.Apply() elseif bar:IsShown() then CB.Paint() end
  end)
  -- (a picked chat window changes the Chat button's name)
  if _G.FCF_SelectDockFrame and hooksecurefunc then hooksecurefunc("FCF_SelectDockFrame", function() if bar:IsShown() then CB.Paint() end end) end

  -- ---------------------------------------------------------------- the right chat's copy
  -- (5 Dec 2026, Rcee on Discord: "is there a way to get the right chat bar to mirror the left?") C.chat.bar.right:
  -- the same bar, same frame and buttons, on the right chat. Its buttons do what the left ones do (conversations
  -- and histories open in the left chat); its Chat button is the right chat's own window (ChatFrame3): left-click
  -- shows it, right-click its settings. Columns and the dock stay on the left: the right one is then a top row.
  local rightState = {}
  for k, v in pairs(CB.realState) do rightState[k] = v end
  rightState.Showing = function() return nil end
  rightState.ChatName = function()
    local name = GetChatWindowInfo and GetChatWindowInfo(3)
    return (name and name ~= "") and name or "Chat"
  end
  local RR
  function CB.RightOn()
    return CB.On() and B().right == "1" and C.chat.right and C.chat.right.enable == "1"
      and pfUI.chat and pfUI.chat.right and true or false
  end
  local function RightBuild()
    if RR then return RR end
    RR = CB.New(pfUI.chat.right, { name = "pfChatTopBarRight", st = rightState })
    CB.RR = RR
    for kk, xx in pairs(RR.btns) do
      local k, x = kk, xx
      local left = btns[k]
      x.label = left and left.label or x.label
      x.tip = left and left.tip
      if k == "chat" then
        x.tip = "The right chat's window. Right-click: its settings (font size, filters, channels, colours)."
        x:SetScript("OnClick", function()
          local f = _G.ChatFrame3
          if arg1 == "RightButton" then
            local dd = _G.ChatFrame3TabDropDown
            if dd and _G.ToggleDropDownMenu then ToggleDropDownMenu(1, nil, dd, "cursor", 0, 0) end
          elseif f and f.ScrollToBottom then
            f:ScrollToBottom()
          end
        end)
      elseif k == "fold" then
        x:SetScript("OnClick", function()
          S().rbarfolded = S().rbarfolded == "1" and "0" or "1"
          CB.Paint()
        end)
      elseif left then
        x:SetScript("OnClick", function()
          local fn = left:GetScript("OnClick")
          if fn then fn() end
          CB.Paint()
        end)
      end
      x:RegisterForClicks("LeftButtonUp", "RightButtonUp")
      x:SetScript("OnEnter", function()
        this.hovered = true
        GameTooltip:SetOwner(this, "ANCHOR_TOP")
        GameTooltip:SetText(this.label or "", 1, 1, 1)
        if this.tip then GameTooltip:AddLine(type(this.tip) == "function" and this.tip() or this.tip, .75, .75, .75, 1) end
        GameTooltip:Show()
      end)
      x:SetScript("OnLeave", function() this.hovered = nil this.hl:SetVertexColor(1, 1, 1, 0) GameTooltip:Hide() end)
    end
    rightState.Folded = function() return S().rbarfolded == "1" end
    RR.titleBtn:SetScript("OnClick", function() RR.btns.chat:GetScript("OnClick")() end)
    if HookScript then HookScript(pfUI.chat.right, "OnSizeChanged", function() if RR.bar:IsShown() then CB.Paint() end end) end
    return RR
  end
  function CB.PaintRight()
    if not CB.RightOn() then
      if RR then RR.bar:Hide() RR.room:Hide() end
      return
    end
    RightBuild()
    local layout = CB.LayoutKey()
    local L = CB.L[layout]
    RR.o.layout = (L.vertical or L.place == "column" or L.place == "dock") and "bar" or nil
    RR.bar:Show()
    RR.room:Show()
    CB.Draw(RR)
  end
  local paintLeft = CB.Paint
  CB.Paint = function()
    paintLeft()
    CB.PaintRight()
  end
  local layoutLeft = CB.Layout
  CB.Layout = function()
    layoutLeft()
    CB.PaintRight()
  end

  -- switch from the options: "old" | "new", at once
  function CB.SetStyle(style)
    S().style = style
    CB.Apply()
    -- (whispers kept out of the chat windows or not: follows old / new while the Whisper Window part is off)
    if WH() and WH().ApplyChat then WH().ApplyChat() end
  end

  -- ---------------------------------------------------------------- previews (the Design and Panels tabs)

  -- A small chat on a bright piece of Elwynn (so see-through shows), drawn by CB.Draw on an instance of its own: the
  -- real thing, with a new whisper (its alert runs). o.layout / o.look fixed (the tiles), else the ones in use;
  -- o.passive = clicks go to the parent (a tile); o.nofade = never fades; o.small = smaller lines. The live one fades
  -- like the real chat while the mouse is off it. Only as many chat lines as fit between the top and the strip.
  CB.previewState = {
    Showing = function() return nil end,
    IsChan = function() return false end,
    Unread = function() return 3 end,
    ChanUnread = function(key) return key == "guild" and 2 or 0 end,
    ChanOn = function(key) return key == "guild" or key == "officer" or key == "party" end,
    ChatName = function() return "General" end,
    Folded = function() return false end,
    RaidAvail = function() return true end,
    RaidOn = function() return false end,
    AdvertsOn = function() return CB.realState.AdvertsOn() end,
    AdvertsShown = function() return false end,
  }
  function CB.Preview(parent, width, height, o)
    o = o or {}
    local pv = CreateFrame("Frame", nil, parent)
    pv:SetPoint("TOPLEFT", parent, "TOPLEFT", o.x or 0, o.y or 0)
    pv:SetWidth(width)
    pv:SetHeight(height)
    if not o.passive then pv:EnableMouse(true) end
    local scene = pv:CreateTexture(nil, "BACKGROUND")
    scene:SetAllPoints(pv)
    scene:SetTexture("Interface\\WorldMap\\Elwynn\\Elwynn6")
    scene:SetTexCoord(0, 1, .2, math.min(1, .2 + height / width))
    local win = CreateFrame("Frame", nil, pv)
    win:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1 })
    local I = CB.New(win, { layout = o.layout, look = o.look, st = CB.previewState, passive = o.passive, nogrow = true,
      width = width - 20, height = height - 12, small = o.small })
    pv.inst = I
    local sample = {
      "|cff40ff40[G] [Elaron]: anyone for Strat?|r",
      "|cffff80ff[W] [Ohnedich]: ty anyways <3|r",
      "|cffffc0c0[1] [Nidee]: WTB|r |cff1eff00[Arcanum of Focus]|r",
    }
    local lineH = o.small and 12 or 15
    local lines = {}
    for i = 1, 3 do
      local fs = win:CreateFontString(nil, "OVERLAY")
      fs:SetFont(pfUI.font_default, o.small and 10 or 12, "OUTLINE")
      fs:SetJustifyH("LEFT")
      fs:SetText(sample[i])
      lines[i] = fs
    end
    local stripH = o.small and 16 or math.floor((tonumber(C.global.font_size) or 12) * 1.5)
    local strip = CreateFrame("Frame", nil, win)
    strip:SetPoint("BOTTOMLEFT", win, "BOTTOMLEFT", 2, 2)
    strip:SetPoint("BOTTOMRIGHT", win, "BOTTOMRIGHT", -2, 2)
    strip:SetHeight(stripH)
    strip:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1 })
    -- (three thirds, centred, as pfUI's own strip)
    local st = {}
    local words = { "Guild: 10", "100% Armor", "Ammo: 1781" }
    for i = 1, 3 do
      local cell = CreateFrame("Frame", nil, strip)
      local fs = cell:CreateFontString(nil, "OVERLAY")
      local fsz = o.small and 10 or (tonumber(C.global.font_size) or 12)
      fs:SetFont(pfUI.font_default, fsz, "OUTLINE")
      fs:SetAllPoints(cell)
      fs:SetJustifyH("CENTER")
      fs.cbFont = { pfUI.font_default, fsz, "OUTLINE" }
      fs.cbSmall = o.small
      fs:SetText(words[i])
      fs.cell = cell
      st[i] = fs
    end
    function pv.Draw()
      local layout = o.layout or CB.LayoutKey()
      local look = o.look or CB.LookFor(layout)
      local L = CB.L[layout]
      -- room round the window for what stands outside it
      local l, t, r, bm = 10, 7, 10, 7
      if o.small then l, r = 6, 6 end
      if L.place == "above" then t = CB.H + 5
      elseif L.place == "float" then t = CB.H + 9
      elseif L.place == "dock" then t = CB.H + 14
      elseif L.place == "below" then bm = CB.H + 5
      elseif L.place == "column" then
        local need = (L.mode == "list") and ((o.small and 84 or 112) + 8) or (CB.H + 12)
        if RightSide() then r = need else l = need end
      end
      win:ClearAllPoints()
      win:SetPoint("TOPLEFT", pv, "TOPLEFT", l, -t)
      win:SetPoint("BOTTOMRIGHT", pv, "BOTTOMRIGHT", -r, bm)
      I.o.width, I.o.height = width - l - r, height - t - bm
      local cr, cg, cb, ca = CB.ChatBG()
      win:SetBackdropColor(cr, cg, cb, ca)
      local G = C.chat.global
      local er, eg, eb, ea = GetStringColor((G.custombg == "1" and G.border) or C.appearance.border.color or "0,0,0,1")
      win:SetBackdropBorderColor(tonumber(er) or 0, tonumber(eg) or 0, tonumber(eb) or 0, tonumber(ea) or 1)
      I.bar:Show()
      I.room:Show()
      CB.Draw(I)
      -- the chat lines: as many as fit between the top line and the strip
      local top = CB.H + 4
      local fit = math.floor((I.o.height - top - stripH - 4) / lineH)
      for i, fs in ipairs(lines) do
        fs:ClearAllPoints()
        fs:SetPoint("TOPLEFT", win, "TOPLEFT", 6, -top - (i - 1) * lineH)
        fs:SetWidth(I.o.width - 10)
        if i <= fit then fs:Show() else fs:Hide() end
      end
      local third = math.floor((I.o.width - 4) / 3)
      for i, fs in ipairs(st) do
        fs.cell:SetWidth(third)
        fs.cell:ClearAllPoints()
        fs.cell:SetPoint("TOPLEFT", strip, "TOPLEFT", (i - 1) * third, 0)
        fs.cell:SetPoint("BOTTOMLEFT", strip, "BOTTOMLEFT", (i - 1) * third, 0)
      end
      CB.SkinStrip(strip, st, look)
    end
    pv:SetScript("OnUpdate", function()
      local now = GetTime()
      if (this.t or 0) > now then return end
      this.t = now + .03
      if not o.nofade then
        local want = 1
        if B().fade == "1" then
          if MouseIsOver and MouseIsOver(this) then this.busy = now end
          if now - (this.busy or 0) > FadeNum("fadedelay", 4) then want = FadeNum("fadealpha", 0) end
        end
        -- (13 Dec 2026: alpha was never set on a new preview - "arithmetic on local `cur'" every tick)
        local cur = this.alpha or 1
        if math.abs(cur - want) > .001 then
          if want > cur then cur = math.min(want, cur + .2) else cur = math.max(want, cur - .05) end
          this.alpha = cur
          I.bar:SetAlpha(cur)
          I.room:SetAlpha(cur)
          strip:SetAlpha(cur)
        end
      end
      if I.alerting then CB.Animate(I, now) end
      if (this.drawn or 0) <= now then
        this.drawn = now + .5
        this.Draw()
      end
    end)
    pv:SetScript("OnShow", function() this.busy = GetTime() this.Draw() end)
    pv.Draw()
    table.insert(CB.previews, pv)
    return pv
  end
end)

-- pfUI Octo :: idle fade for a whole chat panel (12 Dec 2026). JCriterio asked for a fade on the chats and the bars
-- they are docked on; the user: "merge the whole panel as one and it fades out together". After the 10 Dec "solid
-- frames" clean-up (ten fades fighting over the same frames, a chat that never came back) this is the ONLY fade:
-- off by default, one per side, and each side's frames always move together. Left = the chat panel and its bar,
-- right = the right panel. Back at once on a new message, the mouse over any part, or typing (Enter).
-- Off puts everything back to full at once. tests\solid.lua guards it.
pfUI:RegisterModule("panelfade", "vanilla:tbc", function ()
  local PF = { last = {}, alpha = {} }
  pfUI.panelFade = PF
  local SIDES = {
    left = { "pfChatLeft", "pfPanelLeft" },
    right = { "pfChatRight", "pfPanelRight" },
  }
  local function S() return C.chat.panelfade end
  function PF.On(side) return S()[side] == "1" end
  function PF.Frames(side)
    local out = {}
    for _, n in ipairs(SIDES[side]) do
      local f = _G[n]
      if f and f.SetAlpha then table.insert(out, f) end
    end
    return out
  end
  function PF.Set(side, a)
    PF.alpha[side] = a
    for _, f in ipairs(PF.Frames(side)) do f:SetAlpha(a) end
  end
  function PF.Wake(side) PF.last[side] = GetTime() end

  -- a new line in a chat window wakes the side it sits on
  for i = 1, NUM_CHAT_WINDOWS or 7 do
    local cf = _G["ChatFrame" .. i]
    if cf and cf.AddMessage then
      local old = cf.AddMessage
      cf.AddMessage = function(self, a, b, c, d, e, f)
        local par = self.GetParent and self:GetParent()
        if par and par == _G.pfChatRight then PF.Wake("right") else PF.Wake("left") end
        return old(self, a, b, c, d, e, f)
      end
    end
  end

  local function Busy(side)
    for _, f in ipairs(PF.Frames(side)) do
      if f:IsVisible() and MouseIsOver(f) then return true end
    end
    if side == "left" and ChatFrameEditBox and ChatFrameEditBox:IsVisible() then return true end
  end

  local tick = 0
  local ev = CreateFrame("Frame", "pfPanelFade", UIParent)
  pfUI.api.libclient.Every(ev, .05, function()
    tick = tick + (arg1 or 0)
    if tick < .05 then return end
    local step = tick
    tick = 0
    local now = GetTime()
    for side in pairs(SIDES) do
      local cur = PF.alpha[side] or 1
      if not PF.On(side) then
        if cur ~= 1 then PF.Set(side, 1) end
      else
        if Busy(side) then PF.Wake(side) end
        local delay = tonumber(S().delay) or 10
        local low = math.max(0, math.min(1, (tonumber(S().alpha) or 0) / 100))
        local want = (now - (PF.last[side] or now) >= delay) and low or 1
        if want > cur then
          PF.Set(side, 1) -- back at once
        elseif want < cur then
          PF.Set(side, math.max(want, cur - step * 2)) -- about half a second down
        end
      end
    end
  end)
  PF.Wake("left")
  PF.Wake("right")
end)