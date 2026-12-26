if UpsiUI_Skip then return end pfUI:RegisterModule("layouts-forever", "vanilla", function ()
  -- pfUI Octo :: the Forever and Classic layouts (24 Dec 2026; shiki. on Discord: "a layout that looks like wow forever ui";
  -- user: "looks for each class and 6 or 8 more ... we use and move everything ... hover overs where u need to hide ... its
  -- purely looks", then "use classic frames where needed make some classic looks also", "a forever page a classic look page
  -- we make alot for them"). They are ready-made layouts (layouts-ready.lua) with two things more:
  --   * where EVERYTHING stands is the layout's own: map, menu, buffs, chat, meters, quests, party, the game's own frames
  --   * a look: round portraits, painted frames, map shape and glow, button skins, fonts, colours, fading
  -- Never touched: what is on your buttons, macros, key binds, click casting, gear sets, totem sets, filters. The look goes
  -- through Set(), which only writes settings that exist already and never one of FV.NEVER.
  -- Ideas for the arrangements came from looking at Forever UIs; all art and code is ours or the game's own.
  local L, RL = pfUI.layouts, pfUI.readylayouts
  if not L or not RL or not RL.kit then return end
  local K = RL.kit
  local Px = K.Px
  local FV = {}
  pfUI.foreverlayouts = FV
  local floor, max, min = math.floor, math.max, math.min
  local IMG, FONT, ICON = pfUI_DIR .. "img\\", pfUI_DIR .. "fonts\\", "Interface\\Icons\\"
  local UNITS = { "player", "target", "focus", "focustarget", "group", "grouptarget", "grouppet", "raid", "ttarget", "pet", "ptarget", "fallback", "tttarget" }

  -- ---------------------------------------------------------------- the looks

  -- text / num = fonts, bar = bar texture, line = edge colour, bg = panels, accent; skin = button frame; ring = the game's
  -- round portrait on our bars (user: no painted health bars or frames of ours, "clean bars are best here"; textures and gryphons are fine); tint = your own
  -- health bar, everybody else keeps class and reaction colours; hp, hpbg = one health colour for all; shape, glow, gcol, anim, art = the map; chat = chat frame design; fade = parts that go while nothing
  -- happens; low = how much of them stays; ends = pictures at the ends of the action bars
  local function Look(d)
    -- (@ = a font of the game's own)
    local function File(v) return string.sub(v, 1, 1) == "@" and "Fonts\\" .. string.sub(v, 2) .. ".TTF" or FONT .. v .. ".ttf" end
    d.font, d.numfont = File(d.text), File(d.num)
    d.tex = IMG .. d.bar
    local e = {}
    for v in string.gfind(d.line, "[%d%.]+") do table.insert(e, tonumber(v)) end
    d.edge = e
    return d
  end
  local NATURE, HOLY, FIRE, ARCANE, FROST, DEMON = "Spells\\Nature_Rune_128", "Spells\\Holy_Rune_128", "Spells\\Fire_Rune_128", "Spells\\AuraRune256",
    "Spells\\Ice_Rune_128", "Spells\\DemonRune6"
  local LOOKS = {
    bloodforge = { tint = ".66,.16,.1,1", scene = "MoltenCore", text = "BigNoodleTitling", num = "BigNoodleTitling", bar = "bars\\bar-steel", line = ".42,.1,.07,1", bg = ".07,.03,.03,.9", accent = ".9,.2,.12,1",
      skin = "steel", shape = "octagon", glow = "tight", gcol = "1,.3,.1,.8", anim = "flicker", chat = "tabs", meter = "custom" },
    dawnhammer = { ends = "Lion Forever", tint = ".86,.66,.3,1", scene = "Scholomance", text = "FiraSansCondensed-SemiBold", num = "FiraSansCondensed-SemiBold", bar = "bars\\bar-smooth", line = ".72,.56,.24,1", bg = ".09,.07,.03,.86", accent = "1,.82,.35,1",
      skin = "gold", ring = true, shape = "round", glow = "halo", gcol = "1,.85,.4,.9", anim = "breathe", art = HOLY, artcol = "1,.85,.45,.5", chat = "royal", meter = "gold" },
    wildtrail = { tint = ".36,.56,.24,1", scene = "Enviroment", text = "ShareBold", num = "ShareBold", bar = "bars\\bar-diagonal", line = ".2,.32,.12,1", bg = ".04,.07,.03,.86", accent = ".6,.85,.3,1",
      skin = "dark", shape = "round", glow = "soft", gcol = ".5,1,.35,.6", anim = "none", art = NATURE, artcol = ".5,1,.4,.45", chat = "elevated", meter = "custom" },
    nightblade = { scene = "Deadmines", text = "SquadaOne", num = "SquadaOne", bar = "bars\\bar-minimal", line = ".05,.05,.07,1", bg = ".03,.03,.045,.8", accent = "1,.9,.3,1",
      skin = "shadow", hp = ".12,.12,.15,1", hpbg = ".5,.42,.1,1", shape = "diamond", glow = "neon", gcol = "1,.9,.3,.7", anim = "none", chat = "minimal", meter = "none",
      fade = "player,bars,buffs,minimap,chat,panels,meters", low = "0" },
    vesper = { tint = ".8,.83,.9,1", scene = "Uldaman", text = "Expressway", num = "Expressway", bar = "bars\\bar-cloud", line = ".62,.64,.72,1", bg = ".1,.1,.13,.72", accent = ".9,.92,1,1",
      skin = "glass", shape = "rounded", glow = "double", gcol = ".9,.95,1,.8", anim = "none", chat = "glass", meter = "custom" },
    stormcall = { tint = ".16,.46,.78,1", scene = "WailingCaverns", text = "Roboto", num = "Roboto", bar = "bars\\bar-pill", line = ".1,.28,.5,1", bg = ".03,.06,.1,.86", accent = ".25,.7,1,1",
      skin = "neon", shape = "squircle", glow = "neon", gcol = ".3,.7,1,.95", anim = "flicker", chat = "neon", meter = "glow" },
    runewheel = { tint = ".46,.36,.82,1", scene = "DireMaul", text = "Myriad-Pro", num = "Myriad-Pro", bar = "bars\\bar-smooth", line = ".38,.24,.6,1", bg = ".06,.04,.1,.84", accent = ".65,.5,1,1",
      skin = "outlined", ring = true, shape = "round", glow = "halo", gcol = ".6,.45,1,.95", anim = "sweep", art = ARCANE, artcol = ".6,.5,1,.8", artspeed = "18", artsize = "150", chat = "aurora", meter = "accent" },
    felpact = { tint = ".34,.62,.14,1", scene = "Naxxramas", text = "FiraSansCondensed-Regular", num = "ShareBold", bar = "bars\\bar-bevel", line = ".2,.4,.08,1", bg = ".035,.05,.03,.9", accent = ".5,1,.15,1",
      skin = "bevel", shape = "octagon", glow = "wide", gcol = ".4,1,.1,.7", anim = "pulse", art = DEMON, artcol = ".45,1,.2,.6", artspeed = "-30", chat = "neon", meter = "custom" },
    moongrove = { ends = "Leaf", tint = ".82,.46,.15,1", scene = "ZulGurub", text = "PT-Sans-Narrow-Bold", num = "PT-Sans-Narrow-Bold", bar = "bars\\bar-cloud", line = ".28,.22,.12,1", bg = ".06,.055,.04,.84", accent = "1,.55,.15,1",
      skin = "thick", shape = "corner-tr", glow = "inner", gcol = ".6,.75,1,.7", anim = "breathe", chat = "stone", meter = "none", fade = "meters", low = "0" },

    hearthring = { tint = ".2,.62,.28,1", ends = "Gryphon Forever", scene = "Enviroment", text = "Myriad-Pro", num = "Myriad-Pro", bar = "bars\\bar-smooth", line = ".5,.38,.2,1", bg = ".08,.065,.045,.85", accent = "1,.8,.4,1",
      skin = "blizz", ring = true, shape = "round", glow = "double", gcol = ".85,.65,.35,1", anim = "none", chat = "elevated", meter = "gold" },
    daybreak = { scene = "WarsongGulch", text = "FiraSansCondensed-Regular", num = "FiraSansCondensed-Regular", bar = "bars\\bar-smooth", line = ".3,.26,.45,1", bg = ".07,.06,.12,.7", accent = ".45,.9,.85,1",
      skin = "glass", ring = true, hp = ".48,.38,.78,1", hpbg = ".13,.1,.2,1", shape = "rounder", glow = "soft", gcol = ".6,.45,1,.8", gcol2 = ".3,1,.85,.8", anim = "breathe",
      chat = "aurora", meter = "none", fade = "player,bars,buffs,meters,panels", low = "0" },
    whisper = { scene = "ZulGurub", text = "Expressway", num = "Expressway", bar = "bars\\bar-minimal", line = "0,0,0,1", bg = "0,0,0,.35", accent = "1,1,1,1",
      skin = "pfui", hp = ".78,.8,.84,1", hpbg = ".1,.1,.12,1", shape = "round", glow = "none", chat = "minimal", meter = "none",
      fade = "player,bars,buffs,minimap,chat,panels,meters", low = "0", cd = "target" },
    goldwing = { ends = "Dragon Forever", tint = ".78,.6,.24,1", scene = "BlackrockSpire", text = "BalooBhaina", num = "FiraSansCondensed-SemiBold", bar = "bars\\bar-smooth", line = ".66,.5,.2,1", bg = ".06,.05,.03,.92", accent = "1,.78,.3,1",
      skin = "gold", shape = "round", glow = "halo", gcol = "1,.75,.3,1", anim = "sweep", chat = "royal", meter = "gold" },
    console = { scene = "Naxxramas", text = "Share", num = "Hooge", bar = "bars\\bar-minimal", line = "0,.55,.62,1", bg = ".015,.04,.05,.88", accent = "0,.95,1,1",
      skin = "accent", hp = ".05,.32,.37,1", hpbg = ".02,.09,.11,1", shape = "octagon", glow = "tight", gcol = "0,.9,1,.7", anim = "none", chat = "hd", meter = "accent" },
    skyglass = { tint = ".42,.68,.86,1", scene = "WarsongGulch", text = "ShareBold", num = "ShareBold", bar = "bars\\bar-pill", line = ".45,.55,.65,1", bg = ".12,.16,.2,.4", accent = ".6,.88,1,1",
      skin = "gloss", shape = "squircle", glow = "soft", gcol = ".6,.88,1,.6", anim = "none", chat = "glass", meter = "none", tall = true, fade = "bars,buffs,panels", low = "0.25" },
    harbor = { tint = ".12,.56,.52,1", scene = "Deadmines", text = "PT-Sans-Narrow-Regular", num = "BigNoodleTitling", bar = "bar_elvui", line = ".07,.2,.24,1", bg = ".03,.075,.09,.95", accent = ".1,.8,.7,1",
      skin = "shadow", shape = "square", glow = "none", chat = "tabs", meter = "custom" },
    skyline = { tint = ".86,.4,.36,1", scene = "PVPBattleground", text = "FiraSansCondensed-SemiBold", num = "SquadaOne", bar = "bar_gradient", line = ".4,.42,.46,1", bg = ".07,.08,.1,.8", accent = "1,.45,.4,1",
      skin = "outlined", ring = true, shape = "round", glow = "wide", gcol = "1,.5,.35,.6", gcol2 = ".9,.35,.8,.6", anim = "none", chat = "aurora", meter = "accent", fade = "bars,panels", low = "0" },
    monolith = { scene = "Uldaman", text = "Share", num = "Share", bar = "bar_tukui", line = ".02,.02,.02,1", bg = ".1,.1,.1,.96", accent = ".95,.55,.1,1",
      skin = "thick", hp = ".26,.26,.27,1", hpbg = ".5,.12,.08,1", shape = "square", glow = "none", chat = "hd", meter = "pfui" },
  }
  -- the Classic ones: the game's round portraits, its button frames, bar ends and lettering colours
  local function Classic(d)
    d.skin, d.classic = d.skin or "blizz", true
    d.text, d.num = d.text or "@FRIZQT__", d.num or "@ARIALN"
    d.shape, d.glow = d.shape or "round", d.glow or "double"
    d.gcol, d.anim = d.gcol or ".85,.65,.35,1", d.anim or "none"
    d.chat, d.meter = d.chat or "stone", d.meter or "gold"
    return d
  end
  local BRONZE, STONE = ".45,.35,.2,1", ".09,.075,.055,.9"
  local CLASSICS = {
    oldazeroth = { scene = "Enviroment", bar = "bars\\bar-smooth", line = BRONZE, bg = STONE, accent = "1,.82,.2,1" },
    throne = { scene = "PVPBattleground", bar = "bars\\bar-smooth", line = ".5,.5,.52,1", bg = ".09,.09,.1,.9", accent = ".9,.8,.5,1" },
    banners = { scene = "WarsongGulch", bar = "bars\\bar-smooth", line = ".5,.36,.14,1", bg = ".1,.07,.03,.9", accent = "1,.75,.25,1", chat = "royal" },
    lionskeep = { scene = "DireMaul", bar = "bars\\bar-smooth", line = ".62,.52,.25,1", bg = ".035,.055,.12,.9", accent = ".45,.65,1,1", chat = "royal" },
    campfire = { scene = "ZulGurub", bar = "bars\\bar-minimal", line = ".4,.26,.12,1", bg = ".13,.085,.05,.88", accent = "1,.6,.2,1" },
    warcamp = { scene = "MoltenCore", bar = "bars\\bar-steel", line = ".36,.09,.06,1", bg = ".09,.035,.03,.92", accent = ".95,.25,.15,1", chat = "classic" },
    scout = { scene = "PVPBattleground", bar = "bars\\bar-minimal", line = ".55,.58,.62,1", bg = ".07,.08,.09,.82", accent = ".8,.9,1,1", chat = "elevated" },
    captain = { scene = "Deadmines", bar = "bars\\bar-smooth", line = ".48,.33,.18,1", bg = ".1,.075,.05,.9", accent = ".95,.7,.35,1" },
  }
  -- Forever Classic (user: "we could even have some foreverclassic ones"): 2004's portraits and gold, Forever's order and calm
  local BOTH = {
    timeless = { scene = "Enviroment", text = "Myriad-Pro", num = "Myriad-Pro", bar = "bars\\bar-smooth", line = ".5,.4,.22,1", bg = ".08,.065,.045,.75", accent = "1,.82,.4,1", hp = ".14,.6,.22,1", hpbg = ".06,.12,.07,1", chat = "elevated", meter = "none", fade = "bars,buffs,meters,panels", low = "0" },
    lantern = { tint = ".84,.52,.2,1", scene = "Scholomance", text = "BalooBhaina", num = "Myriad-Pro", bar = "bars\\bar-cloud", line = ".5,.32,.12,1", bg = ".1,.06,.03,.8", accent = "1,.65,.25,1", glow = "halo", gcol = "1,.65,.25,.9", anim = "breathe", chat = "aurora", ends = "Gryphon Forever" },
    moonwell = { tint = ".34,.46,.8,1", ends = "Lion Dragonflight", scene = "WailingCaverns", text = "FiraSansCondensed-Regular", num = "FiraSansCondensed-SemiBold", bar = "bars\\bar-pill", line = ".32,.38,.58,1", bg = ".05,.06,.12,.78", accent = ".6,.75,1,1", skin = "glass", glow = "soft", gcol = ".5,.65,1,.9", gcol2 = ".7,.45,1,.9", art = ARCANE, artcol = ".5,.65,1,.45", artspeed = "40", chat = "glass", meter = "custom" },
    chronicle = { tint = ".66,.5,.28,1", ends = "Lion Forever", scene = "DireMaul", text = "LondrinaSolid", num = "PT-Sans-Narrow-Bold", bar = "bars\\bar-smooth", line = ".55,.42,.25,1", bg = ".15,.115,.075,.85", accent = "1,.85,.5,1", shape = "rounded", glow = "double", chat = "classic", meter = "gold" },
    ironwind = { tint = ".5,.54,.6,1", scene = "BlackrockSpire", text = "SquadaOne", num = "SquadaOne", bar = "bars\\bar-steel", line = ".38,.4,.44,1", bg = ".06,.065,.075,.85", accent = ".95,.55,.2,1", skin = "steel", glow = "tight", gcol = "1,.5,.2,.8", chat = "tabs", meter = "accent", ends = "Dragon Dragonflight" },
    homecoming = { tint = ".2,.62,.26,1", scene = "ZulGurub", text = "FiraSansCondensed-SemiBold", num = "BigNoodleTitling", bar = "bar_gradient", line = ".42,.34,.2,1", bg = ".05,.05,.045,.6", accent = ".95,.85,.55,1", gcol = ".9,.75,.45,1", chat = "minimal", meter = "none", fade = "player,bars,buffs,chat,meters,panels", low = "0" },
  }
  for k, d in pairs(BOTH) do CLASSICS[k] = d end
  for _, d in pairs(LOOKS) do Look(d) end
  for _, d in pairs(CLASSICS) do Look(Classic(d)) end

  -- ---------------------------------------------------------------- where everything stands

  -- Sizes for a screen 1125 high. pl (you) and tg (your target) = { x, how y is meant, y, w, h, side of the round portrait,
  -- from }: x from the middle; from = "L" / "R" from that edge, "bar" outside the action bars; y: "t" from the top, "b" from
  -- the bottom, "r" from the top of the spell rows, "f" from what the rows stand on.
  -- tc = target's cast bar under or over it ("o"), tot = its target: r right, l left, o over, u under.
  -- rx, ry = the rows' middle and bottom; lift = room kept under them; grid = raid frames under them.
  -- at: { corner, x, y, w, h } from that corner of the screen (T top, B bottom, C middle, L, R)
  local E = RL.EDGES
  local GAMEALL, GAMECLEAN = "unitframes,castbar,actionbars,minimap,buffs", "unitframes,castbar,minimap,buffs"
  FV.LIST = {
    FOREVER = {
      { key = "bloodforge", cls = "WARRIOR", name = "Bloodforge", icon = "Ability_Warrior_InnerRage", w = 400, rows = "own,main,power,util,save,cast", bars = "altar", lift = 84, edge = "guard",
        about = "Hot iron: the enemy on top of your strikes, you as the anvil under them, buttons as two blocks.",
        text = "burst;vertical,17,down;rocket,24,up;vertical,15,up;stamp;1.6;snappy;BigNoodleTitling;1,.35,.1;out;1.1;1",
        pl = { -200, "f", -82, 400, 78 }, tg = { -230, "r", -100, 460, 78 }, tot = "r",
        at = { map = { "TL", 24, 24, 200 }, menu = { "TL", 24, 236 }, quests = { "TL", 24, 268, 230, 250 }, buffs = { "TR", 16, 16 }, chat = { "BL", 0, 0, 400, 165 }, meter = { "BR", 0, 0, 250, 165 }, party = { "TR", 20, 170, 190, 260 } } },
      { key = "dawnhammer", cls = "PALADIN", name = "Dawnhammer", icon = "Spell_Holy_HolyBolt", w = 420, rows = "own,main,power,util,save,cast", bars = "stack", edge = "strip",
        about = "Gold light: the map as a sun over your head, both portraits looking in at eye height.",
        text = "wide;vertical,17,down;float,23,up;sway,17,up;zoom;1.5;smooth;FiraSansCondensed-SemiBold;1,.88,.4;out;.95;1",
        pl = { -480, "t", 420, 300, 88, "R" }, tg = { 180, "t", 420, 300, 88, "L" }, tot = "o",
        at = { map = { "TC", 0, 22, 176 }, menu = { "TR", 16, 10 }, quests = { "TR", 16, 44, 230, 260 }, buffs = { "TL", 16, 16 }, chat = { "BL", 0, 0, 380, 160 }, meter = { "BR", 0, 0, 240, 160 }, party = { "TL", 16, 170, 190, 260 } } },
      { key = "wildtrail", cls = "HUNTER", name = "Wildtrail", icon = "Ability_Hunter_BeastCall", w = 400, rows = "own,main,power,util,save,cast", bars = "column", lift = 76, pair = true, edge = "scope",
        about = "A big compass in the corner, chat up in the leaves, you and your pet as one pack.",
        text = "sides;vertical,16,down;zigzag,20,up;vertical,16,up;pow;1.45;steady;ShareBold;.7,1,.3;plate;1.05;",
        pl = { -200, "f", -70, 198, 62 }, tg = { -190, "t", 200, 380, 70 }, tot = "r",
        at = { map = { "BR", 14, 14, 226 }, menu = { "TR", 16, 10 }, quests = { "TR", 90, 180, 230, 250 }, buffs = { "TR", 16, 44 }, chat = { "TL", 0, 0, 400, 165 }, meter = { "BL", 0, 0, 250, 165 }, party = { "TL", 20, 230, 190, 260 } } },
      { key = "nightblade", cls = "ROGUE", name = "Nightblade", icon = "Ability_Stealth", w = 280, rows = "own,main,power,util,save,cast", bars = "low", hide = "1,3,5,6", rx = -330, ry = 760, edge = "tower",
        about = "Out of a fight there is nothing. In one: a single blade of information left of you.",
        text = "right;vertical,15,down;rocket,20,up;vertical,14,up;flash;1.5;snappy;SquadaOne;1,.9,.25;plate;1.2;",
        pl = { -470, "f", 6, 280, 34 }, tg = { -470, "r", -58, 280, 40 }, tot = "l",
        at = { map = { "BR", 24, 24, 200 }, menu = { "BR", 24, 250 }, quests = { "TR", 16, 190, 230, 260 }, buffs = { "TR", 16, 16 }, chat = { "BL", 0, 0, 360, 150 }, meter = { "BR", 250, 0, 220, 150 }, party = { "TL", 20, 60, 180, 250 } } },
      { key = "vesper", cls = "PRIEST", name = "Vesper", icon = "Spell_Holy_PowerWordShield", w = 340, rows = "cast,own,main,power,util,save", bars = "stack", grid = 8, edge = "heal",
        about = "Pale and clear as pearl: the whole raid lies under your spells, the menu floats over the sky.",
        text = "healer;vertical,17,down;float,22,up;wave,17,up;sticky;1.35;smooth;Expressway;.92,.95,1;out;.9;",
        pl = { -470, "r", 40, 270, 72 }, tg = { 200, "r", 40, 270, 72 }, tot = "o",
        at = { map = { "TR", 24, 24, 200 }, menu = { "TC", 0, 8 }, quests = { "TR", 24, 250, 230, 260 }, buffs = { "TL", 16, 16 }, chat = { "BL", 0, 0, 400, 180 }, meter = { "BR", 0, 0, 240, 180 } } },
      { key = "stormcall", cls = "SHAMAN", name = "Stormcall", icon = "Spell_Nature_Lightning", w = 320, rows = "totems,own,power,save,cast", up = 180, bars = "stack", edge = "pillars",
        about = "Spells strike down left and right of you like lightning, totems stand in the middle.",
        text = "swap;vertical,16,down;zigzag,23,up;vertical,17,up;shake;1.55;snappy;Roboto;.35,.75,1;out;1.05;1",
        pl = { -570, "t", 640, 320, 92 }, tg = { 250, "t", 640, 320, 92 }, tot = "o",
        at = { map = { "BL", 18, 18, 200 }, menu = { "BL", 18, 246 }, quests = { "TR", 16, 190, 230, 260 }, buffs = { "TL", 16, 16 }, chat = { "BL", 252, 0, 340, 165 }, meter = { "TR", 0, 0, 250, 165 }, party = { "TL", 20, 170, 190, 260 } } },
      { key = "runewheel", cls = "MAGE", name = "Runewheel", icon = "Spell_Arcane_StarFire", w = 440, rows = "own,main,power,cast", extra = true, bars = "stack", mapfoot = 168, edge = "crown",
        about = "The map is a turning rune in the middle of your spells, a portrait on either side of it.",
        text = "burst;vertical,16,down;wave,24,up;vertical,15,up;elastic;1.6;smooth;Myriad-Pro;.75,.55,1;out;.95;1",
        pl = { -440, "f", 40, 316, 92, "R" }, tg = { 124, "f", 40, 316, 92, "L" }, tot = "r",
        at = { menu = { "TR", 16, 10 }, quests = { "TR", 16, 170, 230, 260 }, buffs = { "TR", 16, 40 }, chat = { "BL", 0, 0, 380, 165 }, meter = { "BR", 0, 0, 240, 165 }, party = { "TL", 20, 150, 190, 260 } } },
      { key = "felpact", cls = "WARLOCK", name = "Felpact", icon = "Spell_Shadow_Metamorphosis", w = 440, rows = "own,power,main,util,save,cast", bars = "stack", edge = "split",
        about = "Your victim lies across the top of the world; you wait in the green dark at the left.",
        text = "wide;vertical,16,down;vertical,19,up;float,17,up;throb;1.4;smooth;ShareBold;.55,1,.2;plate;.85;",
        pl = { -560, "r", 40, 320, 84 }, tg = { -280, "t", 30, 560, 100 }, tot = "l",
        at = { map = { "TL", 24, 24, 190 }, menu = { "TL", 24, 226 }, quests = { "TL", 24, 256, 230, 250 }, buffs = { "TR", 16, 16 }, chat = { "BR", 0, 0, 400, 165 }, meter = { "BL", 0, 0, 240, 165 }, party = { "TR", 20, 170, 190, 260 } } },
      { key = "moongrove", cls = "DRUID", name = "Moongrove", icon = "Spell_Nature_Regeneration", w = 310, rows = "own,main,power,util,save,cast", bars = "wide", rx = -310, edge = "side",
        about = "The map grows out of the corner like a moon. You on the left bank, your enemy on the right.",
        text = "low;vertical,16,down;sway,21,up;wave,18,up;elastic;1.4;smooth;PT-Sans-Narrow-Bold;1,.65,.25;plate;1;",
        pl = { -465, "r", -84, 310, 76 }, tg = { 155, "r", -84, 310, 76 }, tot = "o",
        at = { map = { "TR", 0, 0, 250 }, menu = { "TR", 262, 8 }, quests = { "TR", 14, 266, 230, 260 }, buffs = { "TR", 262, 36 }, chat = { "BL", 0, 0, 370, 165 }, meter = { "BR", 0, 0, 240, 165 }, party = { "TL", 20, 150, 190, 260 } } },

      { key = "hearthring", name = "Hearthring", icon = "INV_Misc_Rune_01", w = 340, rows = "own,main,power,util,save,cast", bars = "stack", edge = "wings",
        about = "The Forever screen as you know it, better: bronze rings, small spells, the menu down right.",
        text = "sides;vertical,17,down;vertical,20,up;vertical,16,up;sticky;1.4;steady;Myriad-Pro;1,.85,.45;plate;1;",
        pl = { -520, "t", 610, 320, 90, "L" }, tg = { 200, "t", 610, 320, 90, "R" }, tot = "u",
        at = { map = { "TR", 28, 28, 200 }, menu = { "BR", 8, 4 }, quests = { "TR", 20, 262, 230, 280 }, buffs = { "TR", 280, 20 }, chat = { "BL", 0, 0, 400, 180 }, meter = { "BR", 0, 34, 240, 165 }, party = { "TL", 20, 180, 190, 260 } } },
      { key = "daybreak", name = "Daybreak", icon = "Spell_Holy_InnerFire", w = 460, rows = "own,power,main,util,save,cast", bars = "strip", edge = "base",
        about = "You and your enemy are one line that meets in your portrait. The rest fades when all is calm.",
        text = "sides;vertical,16,down;float,21,up;vertical,16,up;zoom;1.35;smooth;FiraSansCondensed-Regular;.7,.6,1;out;.9;",
        pl = { -330, "r", -96, 374, 90, "R" }, tg = { 44, "r", -96, 286, 90, nil, nil, true }, tc = "o", tot = "r",
        at = { map = { "TR", 24, 24, 210 }, menu = { "TR", 24, 246 }, quests = { "TR", 20, 280, 230, 240 }, buffs = { "TL", 16, 16 }, chat = { "BL", 0, 0, 380, 160 }, meter = { "TR", 0, 560, 250, 150, true }, party = { "TL", 20, 170, 190, 260 } } },
      { key = "whisper", name = "Whisper", icon = "Spell_Nature_Invisibilty", w = 300, rows = "own,main,power,cast", extra = true, bars = "low", hide = "3,5,6", lift = 40, edge = "tower",
        about = "Almost no screen at all. Chat, map, bars and buffs come when you point at them or fight.",
        text = "sides;vertical,14,down;vertical,16,up;vertical,14,up;normal;1.25;smooth;Expressway;1,1,1;plate;.95;",
        pl = { -150, "f", -36, 300, 28 }, tg = { -170, "t", 60, 340, 36 }, tot = "r",
        at = { map = { "BR", 24, 24, 150 }, menu = { "BR", 8, 196 }, quests = { "TR", 16, 170, 230, 260 }, buffs = { "TR", 16, 16 }, chat = { "BL", 0, 0, 360, 150 }, meter = { "BR", 210, 0, 200, 140 }, party = { "TL", 20, 60, 170, 230 } } },
      { key = "goldwing", name = "Goldwing", icon = "INV_Misc_Head_Dragon_Bronze", w = 420, rows = "own,main,power,util,save,cast", bars = "stack", edge = "strip",
        about = "Warm gold, clean lines: two wings beside the bars, a golden map in the left corner.",
        text = "burst;vertical,18,down;rocket,25,up;vertical,17,up;stamp;1.65;snappy;FiraSansCondensed-SemiBold;1,.8,.3;out;1;1",
        pl = { -565, "b", 236, 330, 78 }, tg = { 235, "b", 236, 330, 78 }, tot = "o",
        at = { map = { "BL", 26, 26, 196 }, menu = { "BL", 26, 248 }, quests = { "TR", 16, 160, 230, 280 }, buffs = { "TR", 16, 16 }, chat = { "BR", 0, 0, 380, 150 }, meter = { "TL", 0, 0, 250, 165 }, party = { "TL", 20, 210, 190, 260 } } },
      { key = "console", name = "Console", icon = "INV_Gizmo_02", w = 400, rows = "main,own,power,util,save,cast", bars = "block", edge = "side",
        about = "Thin cyan lines: a keypad of buttons in the middle, both of you plugged in at its sides.",
        text = "right;vertical,16,down;vertical,20,up;vertical,15,up;flash;1.4;snappy;Share;0,1,1;plate;1.1;",
        pl = { 8, "b", 78, 270, 70, nil, "bar" }, tg = { 8, "b", 78, 270, 70, nil, "bar" }, tc = "o", tot = "o",
        at = { map = { "TR", 20, 44, 200 }, menu = { "TL", 8, 6 }, quests = { "TR", 16, 266, 230, 260 }, buffs = { "TR", 250, 16 }, chat = { "BL", 0, 0, 400, 180 }, meter = { "BR", 0, 0, 240, 180 }, party = { "TL", 20, 60, 190, 260 } } },
      { key = "skyglass", name = "Skyglass", icon = "Spell_Frost_WindWalkOn", w = 440, rows = "own,main,power,util,save,cast", bars = "low", edge = "pillars",
        about = "Like a pilot's visor: your life and theirs stand upright beside you and drain from the top.",
        text = "low;vertical,17,down;float,21,up;vertical,16,up;elastic;1.45;smooth;ShareBold;.6,.9,1;out;1.05;",
        pl = { -190, "t", 330, 44, 270 }, tg = { 146, "t", 330, 44, 270 }, tcat = { -150, "t", 296, 300 }, tot = "r",
        at = { map = { "TL", 22, 22, 196 }, menu = { "TL", 22, 228 }, quests = { "TL", 22, 260, 230, 260 }, buffs = { "TC", 0, 14 }, chat = { "BL", 0, 0, 400, 165 }, meter = { "TR", 0, 0, 240, 170, true }, party = { "TR", 20, 380, 190, 260 } } },
      { key = "harbor", name = "Harbor", icon = "INV_Misc_Fish_02", w = 380, rows = "own,main,power,util,save,cast", bars = "strip", edge = "twin",
        about = "Everything moored along the bottom: chat, buttons, meters, map. Above it only the world.",
        text = "swap;vertical,17,down;vertical,19,up;float,16,up;punch;1.4;steady;PT-Sans-Narrow-Regular;.3,1,.85;plate;1;",
        pl = { -510, "r", 30, 312, 86 }, tg = { 198, "r", 30, 312, 86 }, tot = "o",
        at = { map = { "BR", 0, 0, 190 }, menu = { "BR", 8, 200 }, quests = { "TL", 20, 20, 230, 280 }, buffs = { "TR", 16, 16 }, chat = { "BL", 0, 0, 400, 190 }, meter = { "BR", 216, 0, 220, 190, true }, party = { "TL", 20, 330, 190, 260 } } },
      { key = "skyline", name = "Skyline", icon = "Spell_Nature_EyeOfTheStorm", w = 460, rows = "main,own,power,cast", extra = true, bars = "low", hide = "3,5,6", edge = "crown",
        about = "All frames hang from the top edge around the map. The ground is yours.",
        text = "right;vertical,16,down;sway,22,up;vertical,16,up;pow;1.5;snappy;SquadaOne;1,.55,.45;out;1;",
        pl = { -470, "t", 40, 330, 92, "R" }, tg = { 140, "t", 40, 330, 92, "L" }, tot = "u",
        at = { map = { "TC", 0, 28, 190 }, menu = { "BR", 8, 4 }, quests = { "TR", 16, 190, 230, 280 }, buffs = { "TL", 16, 180, 8, 4 }, chat = { "BL", 0, 0, 400, 165 }, meter = { "BR", 0, 34, 240, 150 }, party = { "TL", 20, 330, 190, 260 } } },
      { key = "monolith", name = "Monolith", icon = "INV_Stone_15", w = 256, rows = "main,own,power,util,save,cast", bars = "stack", rx = 26, rfrom = "R", ry = 720, edge = "split",
        about = "One solid slab down the right side: map, enemy, spells, you. Two thirds of the screen stay empty.",
        text = "low;vertical,16,down;vertical,18,up;vertical,15,up;blizzard;1.35;steady;Share;1,.6,.2;plate;1;",
        pl = { 26, "f", 4, 256, 48, nil, "R" }, tg = { 26, "r", -68, 256, 48, nil, "R" }, tot = "l",
        at = { map = { "TR", 26, 34, 232 }, menu = { "TR", 26, 8 }, quests = { "TL", 20, 180, 230, 280 }, buffs = { "TL", 16, 16 }, chat = { "BL", 0, 0, 400, 165 }, meter = { "BR", 0, 0, 240, 165 }, party = { "TL", 20, 480, 190, 260 } } },
    },
    -- (25 Dec 2026, user: "these classic ones are not that good we need to use the original blizzard style ... but move
    -- them about ... rather than trying to emulate its looks", "do plenty 8 layouts all using this classic", "look on wago")
    -- The game's own frames, the parts named in game = . pl, tg = { x, how y is meant, y, size, side }: side "L" / "R" = from
    -- that edge, "M" = x from the middle to its inner edge, nil = x from the middle; y: "t" from the top, "b" from the
    -- bottom, "r" from the top of the spell rows, "s" standing on the action bars. over = the rows stand on you.
    -- side = the third extra bar { edge, y }; deck = the main bar in the left corner; map = { corner, x, y, size }
    CLASSIC = {
      { key = "oldazeroth", name = "Old Azeroth", icon = "INV_Misc_Map_01", w = 300, rows = "own,main,util,save", even = true, game = GAMEALL, side = { "R", 236 }, edge = "twin",
        about = "2004 as you remember it: you and your target top left, gryphons below, nothing on top of anything.",
        text = "sides;vertical,18,down;vertical,20,up;vertical,17,up;blizzard;1.45;steady;PT-Sans-Narrow-Bold;1,.82,.1;plate;1;",
        pl = { 8, "t", 26, 1.3, "L" }, tg = { 306, "t", 26, 1.3, "L" },
        at = { map = { "TR", 0, 4, 1.25 }, quests = { "TR", 50, 250, 230, 280 }, buffs = { "TR", 262, 14 }, chat = { "BL", 0, 0, 400, 165 }, meter = { "BR", 0, 0, 230, 160, true }, party = { "TL", 14, 190 } } },
      { key = "throne", name = "Gryphon Throne", icon = "INV_BannerPVP_02", w = 300, rows = "own,main,util,save", even = true, game = GAMEALL, side = { "R", 236 }, edge = "strip",
        about = "Two portraits on the gryphon bar, you left, the enemy right, your spells between.",
        text = "wide;vertical,18,down;vertical,21,up;vertical,17,up;punch;1.4;steady;FiraSansCondensed-SemiBold;.95,.85,.5;plate;1;",
        pl = { 158, "s", 6, 1.35, "M" }, tg = { 158, "s", 6, 1.35, "M" },
        at = { map = { "TR", 0, 4, 1.25 }, quests = { "TR", 50, 250, 230, 280 }, buffs = { "TR", 262, 14 }, chat = { "BL", 0, 0, 400, 165 }, meter = { "BR", 0, 0, 230, 160, true }, party = { "TL", 14, 120 } } },
      { key = "banners", name = "Two Banners", icon = "INV_BannerPVP_01", w = 300, rows = "own,main,util,save", even = true, game = GAMEALL, side = { "L", 236 }, edge = "base",
        about = "You in one top corner, your enemy in the other, the map low at your right hand.",
        text = "swap;vertical,18,down;vertical,20,up;vertical,17,up;stamp;1.5;steady;PT-Sans-Narrow-Bold;1,.75,.2;out;1;",
        pl = { 8, "t", 26, 1.5, "L" }, tg = { 8, "t", 26, 1.5, "R" },
        at = { map = { "BR", 0, 4, 1.35 }, quests = { "TR", 16, 230, 230, 280 }, buffs = { "TC", 0, 14 }, chat = { "BL", 0, 0, 400, 165 }, meter = { "BR", 0, 260, 230, 165 }, party = { "TL", 60, 200 } } },
      { key = "lionskeep", name = "Eye to Eye", icon = "INV_Shield_06", w = 300, rows = "own,main,util,save", even = true, ry = 830, game = GAMEALL, side = { "R", 236 }, edge = "eyes",
        about = "Both faces at your character's shoulders, spells in between: your eyes never leave the fight.",
        text = "wide;vertical,17,down;vertical,22,up;sway,17,up;zoom;1.45;smooth;Myriad-Pro;.65,.8,1;out;1;",
        pl = { 162, "t", 660, 1.4, "M" }, tg = { 162, "t", 660, 1.4, "M" },
        at = { map = { "TR", 0, 4, 1.25 }, quests = { "TR", 50, 250, 230, 280 }, buffs = { "TR", 262, 14 }, chat = { "BL", 0, 0, 400, 165 }, meter = { "BR", 0, 0, 230, 160, true }, party = { "TL", 14, 60 } } },
      { key = "campfire", name = "Campfire", icon = "Spell_Fire_Fire", w = 300, rows = "own,main,util,save", even = true, game = GAMEALL, side = { "R", 70 }, edge = "guard",
        about = "You sit over the chat, your target over the meters, the map hangs top left.",
        text = "low;vertical,17,down;float,19,up;vertical,17,up;sticky;1.3;smooth;PT-Sans-Narrow-Bold;1,.65,.3;plate;.95;",
        pl = { 8, "b", 336, 1.35, "L" }, tg = { 8, "b", 336, 1.35, "R" },
        at = { map = { "TL", 10, 4, 1.25 }, quests = { "TL", 16, 260, 230, 280 }, buffs = { "TR", 14, 14 }, chat = { "BL", 0, 0, 400, 320 }, meter = { "BR", 0, 0, 230, 160, true }, party = { "TL", 290, 60 } } },
      { key = "warcamp", name = "Warcamp", icon = "INV_Sword_48", w = 300, rows = "own,main,util,save", even = true, over = true, game = GAMEALL, side = { "R", 230 }, edge = "cross",
        about = "The enemy rules the top of the screen, big; you hold the ground in the middle of your bars.",
        text = "burst;vertical,18,down;rocket,23,up;vertical,16,up;stamp;1.6;snappy;BigNoodleTitling;1,.25,.1;out;1.15;1",
        pl = { -140, "s", 4, 1.35 }, tg = { -158, "t", 58, 1.5 },
        at = { map = { "BL", 10, 4, 1.35 }, quests = { "TL", 16, 210, 230, 280 }, buffs = { "TR", 14, 14 }, chat = { "BR", 0, 0, 400, 165 }, meter = { "TL", 0, 0, 230, 165 }, party = { "TL", 290, 200 } } },
      { key = "scout", name = "Compass Rose", icon = "INV_Misc_Spyglass_03", w = 300, rows = "own,main,util,save", even = true, mapfoot = 1.3, game = GAMEALL, side = { "R", 236 }, edge = "crown",
        about = "The map in the middle, on the gryphon bar, a portrait at each side of it, your spells above.",
        text = "swap;vertical,16,down;zigzag,19,up;vertical,16,up;flash;1.45;snappy;Expressway;.8,.92,1;plate;1.1;",
        pl = { 142, "s", 60, 1.35, "M" }, tg = { 142, "s", 60, 1.35, "M" },
        at = { quests = { "TR", 50, 280, 230, 280 }, buffs = { "TR", 14, 14 }, chat = { "BL", 0, 0, 400, 165 }, meter = { "BR", 0, 0, 230, 160, true }, party = { "TL", 14, 60 } } },
      { key = "captain", name = "Captain's Deck", icon = "INV_Misc_Spyglass_02", w = 300, rows = "own,main,util,save", even = true, deck = true, game = GAMEALL, side = { "R", 60 }, edge = "side",
        about = "The bar in the left corner with both portraits on it, a big map and the chat at the right.",
        text = "right;vertical,17,down;sway,20,up;vertical,17,up;normal;1.4;smooth;Myriad-Pro;1,.8,.45;plate;.95;",
        pl = { 12, "s", 6, 1.35, "L" }, tg = { 330, "s", 6, 1.35, "L" },
        at = { map = { "BR", 0, 4, 1.6 }, quests = { "TL", 16, 180, 230, 280 }, buffs = { "TR", 60, 14 }, chat = { "BR", 0, 300, 400, 165 }, meter = { "TL", 0, 0, 230, 165 }, party = { "TL", 290, 200 } } },
    },
  }
  FV.LIST.FOREVERCLASSIC = {
    { key = "timeless", name = "Timeless", icon = "INV_Misc_PocketWatch_01", w = 300, rows = "own,main,util,save", even = true, bars = "low", hide = "3,5,6", over = true, game = GAMECLEAN, edge = "base",
      about = "The old portraits side by side under your spells. Everything else steps back until you need it.",
      text = "sides;vertical,17,down;float,20,up;vertical,16,up;zoom;1.4;smooth;Myriad-Pro;1,.88,.5;plate;1;",
      pl = { 6, "s", 6, 1.35, "M" }, tg = { 6, "s", 6, 1.35, "M" },
      at = { map = { "TR", 0, 4, 1.25 }, menu = { "TR", 26, 240 }, quests = { "TR", 16, 272, 230, 260 }, buffs = { "TL", 16, 16 }, chat = { "BL", 0, 0, 400, 180 }, meter = { "BR", 0, 0, 240, 165 }, party = { "TL", 20, 200, 190, 260 } } },
    { key = "lantern", name = "Lantern Road", icon = "INV_Misc_Lantern_01", w = 300, rows = "own,main,util,save", even = true, bars = "stack", game = GAMECLEAN, edge = "eyes",
      about = "Gryphons below, warm light above: the map hangs like a lantern between two faces.",
      text = "wide;vertical,17,down;float,22,up;sway,17,up;sticky;1.45;smooth;Myriad-Pro;1,.75,.35;plate;.95;",
      pl = { 140, "t", 44, 1.4, "M" }, tg = { 140, "t", 44, 1.4, "M" },
      at = { map = { "TC", 0, 4, 1.25 }, menu = { "TL", 8, 8 }, quests = { "TL", 20, 190, 230, 280 }, buffs = { "TR", 16, 14 }, chat = { "BL", 0, 0, 370, 165 }, meter = { "BR", 0, 0, 220, 165, true }, party = { "TL", 20, 480, 190, 260 } } },
    { key = "moonwell", name = "Moonwell", icon = "Spell_Nature_MoonGlow", w = 300, rows = "own,main,util,save", even = true, bars = "wide", game = GAMECLEAN, edge = "side",
      about = "Night blue glass with the old rings, one above the other at your left hand.",
      text = "swap;vertical,16,down;wave,21,up;float,17,up;elastic;1.4;smooth;FiraSansCondensed-SemiBold;.65,.8,1;out;.95;",
      pl = { -560, "t", 590, 1.35 }, tg = { -540, "t", 420, 1.35 },
      at = { map = { "BL", 10, 4, 1.25 }, menu = { "BL", 26, 240 }, quests = { "TR", 16, 170, 230, 280 }, buffs = { "TR", 16, 16 }, chat = { "BL", 260, 0, 320, 165 }, meter = { "BR", 0, 0, 240, 165 }, party = { "TL", 20, 90, 190, 260 } } },
    { key = "chronicle", name = "Chronicle", icon = "INV_Misc_Book_09", w = 300, rows = "own,main,util,save", even = true, bars = "strip", game = GAMECLEAN, edge = "wings",
      about = "An open book: your page on the left, the enemy's on the right, buttons as its spine.",
      text = "low;vertical,17,down;sway,20,up;vertical,17,up;normal;1.4;smooth;PT-Sans-Narrow-Bold;1,.9,.6;plate;.9;",
      pl = { 200, "b", 114, 1.35, "M" }, tg = { 200, "b", 114, 1.35, "M" },
      at = { map = { "TL", 10, 4, 1.25 }, menu = { "TL", 26, 236 }, quests = { "TL", 20, 268, 230, 280 }, buffs = { "TR", 16, 16 }, chat = { "BL", 0, 0, 370, 180 }, meter = { "TR", 0, 170, 240, 160, true }, party = { "TL", 270, 60, 180, 250 } } },
    { key = "ironwind", name = "Ironwind", icon = "INV_Gizmo_08", w = 300, rows = "main,own,util,save", even = true, bars = "block", game = GAMECLEAN, edge = "cross",
      about = "Steel and embers: a keypad between two iron rings, dragons at its feet.",
      text = "burst;vertical,17,down;zigzag,22,up;vertical,15,up;shake;1.55;snappy;SquadaOne;1,.6,.2;out;1.1;1",
      pl = { 106, "b", 110, 1.3, "bar" }, tg = { 106, "b", 110, 1.3, "bar" },
      at = { map = { "TR", 0, 4, 1.25 }, menu = { "TR", 26, 238 }, quests = { "TR", 16, 272, 230, 260 }, buffs = { "TR", 270, 16 }, chat = { "TL", 0, 0, 400, 165 }, meter = { "BL", 0, 0, 230, 165, true }, party = { "TL", 20, 220, 190, 260 } } },
    { key = "homecoming", name = "Homecoming", icon = "INV_Misc_Rune_06", w = 300, rows = "own,main", even = true, bars = "low", hide = "3,5,6", game = GAMECLEAN, edge = "tiny",
      about = "The top left corner you grew up with, and nothing else on the screen until something happens.",
      text = "right;vertical,17,down;vertical,19,up;vertical,16,up;normal;1.35;steady;BigNoodleTitling;1,.9,.6;plate;1;",
      pl = { 8, "t", 26, 1.3, "L" }, tg = { 28, "t", 164, 1.3, "L" },
      at = { map = { "TR", 0, 4, 1.2 }, menu = { "BR", 8, 4 }, quests = { "TR", 16, 230, 230, 280 }, buffs = { "TR", 250, 16 }, chat = { "BL", 0, 0, 380, 165 }, meter = { "BR", 0, 34, 220, 150 }, party = { "TL", 20, 290, 190, 260 } } },
  }
  FV.SETS = { "FOREVER", "FOREVERCLASSIC", "CLASSIC" }
  for _, set in ipairs(FV.SETS) do
    for _, sp in ipairs(FV.LIST[set]) do
      sp.fv, sp.class, sp.shape, sp.look = true, set, sp.key, LOOKS[sp.key] or CLASSICS[sp.key]
    end
    RL.GROUPS[set] = FV.LIST[set]
  end

  -- ---------------------------------------------------------------- the plan

  -- how far the art of a frame reaches past it: a box w x h -> left, top, right, bottom of what is art only
  function FV.Inset(look, h, face)
    if look.tall then return end
    if look.ring then
      -- (the ring is 1.3 times as high as the frame it hangs on)
      local hi = h / 1.42
      local o = (h - hi) / 2
      return { face == "L" and hi * .2 or 0, o, face == "R" and hi * .2 or 0, o }
    end
  end
  -- the same plan with every box down to the frame itself
  function RL.ForeverInner(plan)
    local out = {}
    for k, v in pairs(plan) do out[k] = v end
    for i, b in ipairs(plan) do
      if b.i then
        local c = {}
        for k, v in pairs(b) do c[k] = v end
        c.x1, c.y1, c.x2, c.y2 = floor(b.x1 + b.i[1] + .5), floor(b.y1 + b.i[2] + .5), floor(b.x2 - b.i[3] + .5), floor(b.y2 - b.i[4] + .5)
        c.i, out[i], out[b.id] = nil, c, c
      end
    end
    return FV.Stood(out)
  end

  -- the action bars: each returns what the rest stands on
  local BARS = {}
  FV.BARS = BARS
  local function Xp(g, x1, x2, y)
    local h = Px(g, g.level and 18 or 10)
    g.add("xp", x1, y - h, x2, y)
    return y - h
  end
  -- two blocks of six by two at the sides of two rows
  function BARS.altar(g)
    local c = Px(g, 36 * g.f)
    local gap = Px(g, 6)
    local y = g.H - 2 * c
    g.add("bar6", g.cx - 6 * c, y, g.cx + 6 * c, y + c)
    g.add("bar1", g.cx - 6 * c, y + c, g.cx + 6 * c, y + 2 * c)
    g.add("bar5", g.cx - 12 * c - gap, y, g.cx - 6 * c - gap, y + 2 * c, { n = 6, lines = 2 })
    g.add("bar3", g.cx + 6 * c + gap, y, g.cx + 12 * c + gap, y + 2 * c, { n = 6, lines = 2 })
    g.barhalf, g.ends = 12 * c + gap, { "pfActionBarLeft", "pfActionBarRight" }
    return Xp(g, g.cx - g.barhalf, g.cx + g.barhalf, y)
  end
  -- one long line, the other two half as big on top
  function BARS.strip(g)
    local c = Px(g, 36 * g.f)
    local s = floor(c * .6)
    local y = g.H - c
    g.add("bar1", g.cx - 12 * c, y, g.cx, g.H)
    g.add("bar6", g.cx, y, g.cx + 12 * c, g.H)
    g.add("bar5", g.cx - 12 * s, y - s, g.cx, y)
    g.add("bar3", g.cx, y - s, g.cx + 12 * s, y)
    g.barhalf, g.ends = 12 * c, { "pfActionBarMain", "pfActionBarTop" }
    return Xp(g, g.cx - 12 * s, g.cx + 12 * s, y - s)
  end
  -- a keypad: six by four, three by four at both sides
  function BARS.block(g)
    local c = Px(g, 40 * g.f)
    local y = g.H - 4 * c
    g.add("bar6", g.cx - 3 * c, y, g.cx + 3 * c, y + 2 * c, { n = 6, lines = 2 })
    g.add("bar1", g.cx - 3 * c, y + 2 * c, g.cx + 3 * c, y + 4 * c, { n = 6, lines = 2 })
    g.add("bar5", g.cx - 6 * c, y, g.cx - 3 * c, y + 4 * c, { n = 3, lines = 4 })
    g.add("bar3", g.cx + 3 * c, y, g.cx + 6 * c, y + 4 * c, { n = 3, lines = 4 })
    g.barhalf = 6 * c
    return Xp(g, g.cx - 6 * c, g.cx + 6 * c, y)
  end
  -- two rows under you, two bars standing at the right edge (or one at each)
  local function Column(g, both)
    local c = Px(g, 42 * g.f)
    local s = min(Px(g, 34 * g.f), Px(g, 31))
    local y = g.H - 2 * c
    g.add("bar6", g.cx - 6 * c, y, g.cx + 6 * c, y + c)
    g.add("bar1", g.cx - 6 * c, y + c, g.cx + 6 * c, g.H)
    local top = Px(g, 460)
    local r = g.W - g.edge
    g.add("bar3", r - s, top, r, top + 12 * s, { n = 1, lines = 12 })
    if both then g.add("bar5", g.edge, top, g.edge + s, top + 12 * s, { n = 1, lines = 12 })
    else g.add("bar5", r - 2 * s, top, r - s, top + 12 * s, { n = 1, lines = 12 }) end
    g.barhalf, g.ends = 6 * c, { "pfActionBarMain", "pfActionBarMain" }
    return Xp(g, g.cx - 6 * c, g.cx + 6 * c, y)
  end
  function BARS.column(g) return Column(g) end
  function BARS.columns(g) return Column(g, true) end
  -- The game's own: the gryphon bar with the two extra bars that stand on it, the third (and yours, if you use the fourth)
  -- standing at an edge. Sizes in its own units, from its files: MainMenuBar 1024 x 53, gryphons 96 past its ends, extra
  -- bars 500 x 38, stance and pet bar over the left one.
  local STANCES = { HUNTER = 10, WARLOCK = 10, PALADIN = 7, DRUID = 6, WARRIOR = 3, ROGUE = 1, PRIEST = 1 }
  function BARS.game(g)
    local spec, W, H = g.spec, g.W, g.H
    local u = min(1.13 * min(g.f / RL.NORMAL, 1.16) * g.k, (W - 2 * g.edge) / 1226)
    local function B(v) return floor(v * u + .5) end
    local cx = spec.deck and g.edge + B(96) + B(512) or g.cx
    local l = cx - B(512)
    local m = { game = u, level = g.level }
    g.add("bar1", l, H - B(54), cx + B(512), H, m)
    g.add("endl", l - B(96), H - B(112), l, H, { game = u })
    g.add("endr", cx + B(512), H - B(112), cx + B(608), H, { game = u })
    g.add("bar6", l + B(8), H - B(95), l + B(508), H - B(56), { game = u })
    g.add("bar5", l + B(518), H - B(95), l + B(1018), H - B(56), { game = u })
    local side, w = spec.side, B(38)
    local s = u
    local top = floor(side[2] * g.k + .5)
    -- (the game's own distance from the edge)
    local x = side[1] == "R" and W - g.edge - w - B(7) or g.edge + B(7)
    g.add("bar3", x, top, x + w, top + B(500), { game = u, up = true, n = 12 })
    if K.Kept()["4"] then
      local x4 = side[1] == "R" and x - w or x + w
      g.add("bar4", x4, top, x4 + w, top + B(500), { game = u, up = true, n = 12 })
    end
    g.barhalf = B(608)
    local n = STANCES[spec.class]
    local y = H - B(95)
    if n then
      local r = l + B(36 + 38 * n)
      g.add("stance", l + B(30), H - B(142), r, y, { n = n })
      if r > g.cx - floor(spec.w * g.k / 2 + .5) or spec.pl[2] == "s" and spec.pl[5] == "L" then y = H - B(142) end
      if spec.pl[2] == "s" and spec.pl[5] == "M" and r > g.cx - floor((spec.pl[1] + 210 * spec.pl[4]) * g.k + .5) then y = H - B(142) end
    end
    -- (the bar in the corner: its right gryphon may stand under the rows)
    local half = floor(spec.w * g.k / 2 + .5)
    if spec.deck and g.cx - half < cx + B(608) and g.cx + half > cx + B(512) then y = min(y, H - B(112)) end
    return y
  end
  local ENDS = { stack = { "pfActionBarLeft", "pfActionBarLeft" }, low = { "pfActionBarMain", "pfActionBarMain" }, wide = { "pfActionBarMain", "pfActionBarLeft" } }

  local function Is(m) return not (type(C.disabled) == "table" and C.disabled[m] == "1") end

  function RL.ForeverPlan(g, out, all, bare)
    local spec, W, H = g.spec, g.W, g.H
    local look, at = spec.look, spec.at
    local role = RL.Role(spec)
    out.fv = true
    local function P(v) return floor(v * g.k + .5) end
    local function Open(x1, y1, x2, y2)
      if x1 < 0 or y1 < 0 or x2 > W or y2 > H then return false end
      for i = 1, table.getn(out) do
        local b = out[i]
        if x1 < b.x2 and b.x1 < x2 and y1 < b.y2 and b.y1 < y2 then return false end
      end
      return true
    end
    -- the pieces { id, x1, y1, x2, y2, more } together at their place, or at the nearest where all of them fit
    local hero = { g.cx - P(58), g.cx + P(58), P(330), P(600) }
    local function Fit(list, far, over)
      local step = max(4, P(16))
      local function Try(dx, dy)
        for _, b in ipairs(list) do
          local x1, y1, x2, y2 = b[2] + dx, b[3] + dy, b[4] + dx, b[5] + dy
          if not over and x1 < hero[2] and hero[1] < x2 and y1 < hero[4] and hero[3] < y2 then return end
          if not Open(x1, y1, x2, y2) then return end
        end
        for _, b in ipairs(list) do g.add(b[1], b[2] + dx, b[3] + dy, b[4] + dx, b[5] + dy, b[6]) end
        return true
      end
      if Try(0, 0) then return true end
      for r = 1, far or 45 do
        local d = r * step
        for i = 0, r do
          local o = i * step
          if Try(o, d) or Try(o, -d) or Try(-o, d) or Try(-o, -d) or Try(d, o) or Try(-d, o) or Try(d, -o) or Try(-d, -o) then return true end
        end
      end
    end
    -- a place from a corner: { corner, x, y, w, h }
    local function Corner(a, w, h)
      local v, s = string.sub(a[1], 1, 1), string.sub(a[1], 2, 2)
      local x = s == "L" and g.edge + P(a[2]) or s == "R" and W - g.edge - P(a[2]) - w or g.cx + P(a[2]) - floor(w / 2)
      local y = v == "T" and P(a[3]) or H - P(a[3]) - h
      return x, y
    end
    -- at its corner, smaller when there is no room
    local function Stand(id, a, w, h, more, scales, far)
      for _, k in ipairs(scales or { 1 }) do
        local ww, hh = floor(P(w) * k + .5), floor(P(h) * (k + 1) / 2 + .5)
        local x, y = Corner(a, ww, hh)
        if Open(x, y, x + ww, y + hh) then g.add(id, x, y, x + ww, y + hh, more) return true end
      end
      local k = scales and scales[table.getn(scales)] or 1
      local ww, hh = floor(P(w) * k + .5), floor(P(h) * (k + 1) / 2 + .5)
      local x, y = Corner(a, ww, hh)
      return Fit({ { id, x, y, x + ww, y + hh, more } }, far)
    end

    -- the buttons, your macros on top of them
    local game = spec.game
    local how = game and string.find(game, "actionbars", 1, true) and "game" or spec.bars
    local theirs, pets = how == "game", spec.class == "HUNTER" or spec.class == "WARLOCK"
    local top
    if BARS[how] then top = BARS[how](g) else top = K.Bars(g, how) g.ends = ENDS[how] end
    for id in string.gfind(spec.hide or "", "%d+") do if out["bar" .. id] then out["bar" .. id].hide = true end end
    out.ends = g.ends
    -- (the pictures at their ends keep their room)
    if look.ends and not theirs then
      local e = P(look.ends == "Leaf" and 64 or 100)
      g.add("endl", g.cx - g.barhalf - e, H - e, g.cx - g.barhalf, H)
      g.add("endr", g.cx + g.barhalf, H - e, g.cx + g.barhalf + e, H)
    end
    local foot = K.KeepRows(g, top, out)

    -- the map: its glow, and the little buttons at its side, inside its box
    local function Map(x, y, size, side)
      local m = look.shape == "corner-tr" and 0 or (look.glow == "none" and 2 or 10)
      m = P(m)
      local d = floor(20 * size / 187 + .5) + 2
      local i = { m, m, m, m }
      if side == "left" then i[1] = m + d elseif side == "right" then i[3] = m + d else i[4] = m + d end
      g.add("map", x - i[1], y - i[2], x + size + i[3], y + size + i[4], { i = i, dock = side })
    end
    -- (the game's: 192 x 188 of its units, 24 more left of it for your add-ons' buttons; in a left corner they stand right
    -- of it, addonbuttons.lua SLOTS)
    local onleft = not spec.mapfoot and string.sub((at.map or {})[1] or "", 2, 2) == "L"
    local mw, mo = onleft and 238 or 220, onleft and 8 or 24
    local function GameMap(x, y, w, h)
      return Fit({ { "map", x, y, x + w, y + h, { game = w / mw, off = mo, dock = "left" } } }, nil, true)
    end
    if all and game then
      local s = spec.mapfoot or at.map[4] or 1.25
      local w, h = P(mw * s), P(188 * s)
      if spec.mapfoot then
        -- (its round middle over the middle of the bar)
        GameMap(g.cx - floor((mo + 105) * w / mw + .5), foot - h, w, h)
        g.rowfoot = foot - h - P(4)
      else
        local x, y = Corner(at.map, w, h)
        GameMap(x, y, w, h)
      end
      if not theirs then
        local u = 1 / (max(.2, RL.Pixel()) * g.k)
        if not (u > .5 and u < 1.7) then u = 1.1 end
        Stand("menu", at.menu, 198 * u, 20 * u)
      end
    elseif all then
      if spec.mapfoot then
        local size = P(spec.mapfoot * (g.f > .9 and .85 or 1))
        -- (its glow, and the little buttons under it)
        local m = P(look.glow == "none" and 2 or 10)
        local y = foot - size - m - floor(20 * size / 187 + .5) - 4
        Map(g.cx - floor(size / 2), y, size, "bottom")
        g.mapy = y
        g.rowfoot = y - m - P(4)
      else
        local a = at.map
        local size = P(a[4])
        local x, y = Corner(a, size, size)
        local side = string.sub(a[1], 2, 2) == "L" and "right" or "left"
        -- (nothing of it over the edge)
        if side == "right" then x = max(x, P(12)) else x = min(x, W - size - (look.shape == "corner-tr" and 0 or P(12))) end
        if look.shape ~= "corner-tr" then y = min(max(y, P(12)), H - size - P(12)) end
        Map(x, y, size, side)
      end
      -- (the small menu is drawn in UI units)
      local u = 1 / (max(.2, RL.Pixel()) * g.k)
      if not (u > .5 and u < 1.7) then u = 1.1 end
      Stand("menu", at.menu, 198 * u, 20 * u)
    end

    -- the raid under the rows
    local stand = min(foot, g.rowfoot or foot)
    if game and spec.over then 
      -- (two side by side: the target's cast bar is over them too)
      stand = foot - P(10 + (spec.pl[5] == "M" and 126 or pets and 109 or 84) * spec.pl[4])
    end
    if spec.grid then
      local n, lines = spec.grid, 40 / spec.grid
      local cw, ch = P(64), P(27)
      g.add("raid", g.cx - n * cw / 2, stand - P(4) - lines * ch, g.cx + n * cw / 2, stand - P(4), { n = n, lines = lines })
      stand = stand - P(10) - lines * ch
    end
    -- the rows
    local w = 2 * floor(spec.w * g.k / 2 + .5)
    -- (one block: the swing timer and the debuffs as wide as the longest row of spells)
    if spec.even then
      local n = 1
      for _, kind in ipairs({ "main", "util", "save" }) do if string.find(spec.rows, kind, 1, true) then n = max(n, table.getn(K.Spells(g, kind))) end end
      w = max(P(200), n * min(P(RL.WIDE.main * g.f), floor(w / n)))
    end
    -- (no wider than the bars where the pictures at their ends reach up beside the rows)
    if out.endl and not theirs and stand - P(spec.lift or 0) > out.endl.y1 then
      if not spec.rx then w = min(w, 2 * g.barhalf) else stand = min(stand, out.endl.y1) end
    end
    local cx = spec.rfrom == "R" and W - g.edge - P(spec.rx) - w / 2 or g.cx + P(spec.rx or 0)
    local keep = spec.rows
    if spec.up or spec.extra then
      -- (rows that stand elsewhere are taken out by name)
      g.spec = {}
      for k, v in pairs(spec) do g.spec[k] = v end
    end
    -- (a shaman's totems are always there, whatever spec)
    if spec.class == "SHAMAN" and Is("octototems") and not string.find(keep, "totems", 1, true) then
      if g.spec == spec then
        g.spec = {}
        for k, v in pairs(spec) do g.spec[k] = v end
      end
      g.spec.rows = "totems," .. keep
    end
    local rfoot = spec.ry and min(P(spec.ry), stand - P(60)) or stand
    rfoot = rfoot - P(spec.lift or 0) - P(6)
    local rtop = rfoot - K.Tall(g, w)
    K.Rows(g, floor(cx - w / 2), rtop, floor(cx - w / 2) + w)
    local rowfoot = spec.ry and rfoot or stand

    -- your spells left, the helpful ones right of you, standing
    if spec.up then
      local size = P(48 * g.f)
      for i, kind in ipairs({ "main", "util" }) do
        local list = K.Spells(g, kind)
        local n = table.getn(list)
        if n > 0 then
          local x = i == 1 and g.cx - P(spec.up) - size or g.cx + P(spec.up)
          local y = P(470) - floor(n * size / 2)
          Fit({ { kind, x, y, x + size, y + n * size, { n = n, spells = list, up = true } } })
        end
      end
    end

    -- you and your target
    local function Rect(d, mine)
      if game then
        -- (what can be seen of the game's: 210 x 84, with a pet under it 109, a target with its debuffs and its target 108)
        local w, h, u = P(210 * d[4]), P((mine and (pets and 109 or 84) or 108) * d[4]), P(108 * d[4])
        local x = d[5] == "L" and g.edge + P(d[1]) or d[5] == "R" and W - g.edge - P(d[1]) - w
          or (d[5] == "M" or d[5] == "bar") and (mine and g.cx - P(d[1]) - w or g.cx + P(d[1])) or g.cx + P(d[1])
        if d[5] == "bar" then x = mine and g.cx - g.barhalf - P(d[1]) - w or g.cx + g.barhalf + P(d[1]) end
        if spec.over and d[2] == "s" and d[5] ~= "M" then u = P((pets and 109 or 84) * d[4]) end
        -- (level with each other, whatever hangs under them)
        if d[2] == "s" and (not spec.over or d[5] == "M") then u = P(109 * d[4]) end
        local y = d[2] == "t" and P(d[3]) or d[2] == "b" and H - P(d[3]) - u or d[2] == "s" and foot - P(d[3]) - u or rtop + P(d[3])
        return x, y, x + w, y + h
      end
      local fw, fh = P(d[4]), P(d[5])
      -- (without a pet the pair is one frame)
      if mine and spec.pair and not (spec.class == "HUNTER" or spec.class == "WARLOCK") then fw = 2 * fw end
      local x = d[7] == "L" and g.edge + P(d[1]) or d[7] == "R" and W - g.edge - P(d[1]) - fw
        or d[7] == "bar" and (mine and g.cx - g.barhalf - P(d[1]) - fw or g.cx + g.barhalf + P(d[1])) or g.cx + P(d[1])
      local y = d[2] == "t" and P(d[3]) or d[2] == "b" and H - P(d[3]) or d[2] == "r" and rtop + P(d[3]) or rowfoot + P(d[3])
      if g.mapy and d[2] == "f" then y = g.mapy + P(d[3]) end
      -- (nothing under the edge)
      if y + fh > H then y = H - fh end
      return x, y, x + fw, y + fh
    end
    local function Art(id, d, h) return FV.Inset(look, h, d[6]) or d[8] and { 0, 0, 0, 0 } or nil end
    local x1, y1, x2, y2 = Rect(spec.pl, true)
    local gs, gt = game and P(210 * spec.pl[4]) / 210 or nil, game and P(210 * spec.tg[4]) / 210 or nil
    local mine = { { "player", x1, y1, x2, y2, { i = not game and Art("player", spec.pl, y2 - y1) or nil, game = gs, face = spec.pl[6] == "L" and "left" or spec.pl[6] == "R" and "right" or nil } } }
    if spec.pair and (spec.class == "HUNTER" or spec.class == "WARLOCK") then
      table.insert(mine, { "pet", x2 + P(4), y1, x2 + P(4) + (x2 - x1), y2, { i = Art("pet", spec.pl, y2 - y1) } })
    end
    Fit(mine)
    local a1, b1, a2, b2 = Rect(spec.tg)
    local foe = { { "target", a1, b1, a2, b2, { i = not game and Art("target", spec.tg, b2 - b1) or nil, game = gt, face = spec.tg[6] == "L" and "left" or spec.tg[6] == "R" and "right" or nil } } }
    local ch, room = P(16), P(3)
    -- (its cast bar keeps clear of the round portrait)
    local c1, c2, ring = a1, a2, floor((b2 - b1) * .95)
    if spec.tg[6] == "L" then c1 = a1 + ring elseif spec.tg[6] == "R" then c2 = a2 - ring end
    if game then
      -- (our cast bar for the target, over the bars of its frame: the game shows none)
      table.insert(foe, { "tcast", a1 + floor(3 * gt + .5), b1 - ch - room, a1 + floor(124 * gt + .5), b1 - room })
    elseif spec.tcat then
      local x, y = g.cx + P(spec.tcat[1]), P(spec.tcat[3])
      Fit({ { "tcast", x, y, x + P(spec.tcat[4]), y + ch } }, nil, true)
    elseif spec.tc == "o" then table.insert(foe, { "tcast", c1, b1 - ch - room, c2, b1 - room })
    else table.insert(foe, { "tcast", c1, b2 + room, c2, b2 + room + ch }) end
    local tw, th = P(124), P(28)
    local over = spec.tc == "o" and ch + 2 * room or room
    local under = spec.tc ~= "o" and not spec.tcat and ch + 2 * room or room
    if game then -- (its target hangs on its frame)
    elseif spec.tot == "l" then table.insert(foe, { "tot", a1 - P(6) - tw, b1 + P(4), a1 - P(6), b1 + P(4) + th })
    elseif spec.tot == "o" then table.insert(foe, { "tot", c1, b1 - over - th, c1 + tw, b1 - over })
    elseif spec.tot == "u" then table.insert(foe, { "tot", c1, b2 + under, c1 + tw, b2 + under + th })
    else table.insert(foe, { "tot", a2 + P(6), b1 + P(4), a2 + P(6) + tw, b1 + P(4) + th }) end
    Fit(foe)
    local you = out.player
    if game then
      local s = P(1.25 * 100) / 100
      local cw, hh = floor(206 * s + .5), floor(30 * s + .5)
      Fit({ { "cast", floor(cx - cw / 2), rtop - hh - P(4), floor(cx - cw / 2) + cw, rtop - P(4), { game = s } } }, nil, true)
    end
    if not game and not out.pet and (spec.class == "HUNTER" or spec.class == "WARLOCK") then
      Fit({ { "pet", you.x1, you.y2 + P(4), you.x1 + P(130), you.y2 + P(34) } })
    end
    -- the rows left out of the block: at your side and at theirs
    if spec.extra then
      for i, kind in ipairs({ "save", "util" }) do
        local list = K.Spells(g, kind)
        local n = table.getn(list)
        if n > 0 then
          local s = P(34 * g.f)
          local b = i == 1 and you or out.target
          local x = i == 1 and b.x2 - n * s or b.x1
          local y = b.y1 - s - P(6)
          -- (no room over it: under it, below its cast bar)
          if y < 0 then y = (i == 2 and out.tcast and max(out.tcast.y2, b.y2) or b.y2) + P(6) end
          Fit({ { kind, x, y, x + n * s, y + s, { n = n, spells = list } } })
        end
      end
    end
    g.spec = spec
    g.needs = RL.Needs(spec, out)
    -- (what you use stays: the cure list, the DoT lists, the shaman's parts)
    g.needs.rinse = g.needs.rinse and Is("rinse")
    out.needs, out.level = g.needs, g.level
    if bare then return out end

    -- ---- the rest of the screen
    if all then
      local n, lines, one = at.buffs[4] or 12, at.buffs[5] or 4, 31
      if game then
        -- (eight in a row, to the left; two weapon enchants before them)
        local s = P(115) / 100
        local w, h = 350 * s / g.k, 190 * s / g.k
        Stand("buffs", at.buffs, w, h, { n = 8, lines = 4, game = s })
      else Stand("buffs", at.buffs, n * one, lines * one, { n = n, lines = lines, left = string.sub(at.buffs[1], 2, 2) == "L" }) end
    end
    local c = at.chat
    -- your three small buttons (gear, meters, layouts), should they stand in the way: over the right end of the bar.
    -- (they are drawn in UI units, with a word under them)
    if theirs then
      local u = 1 / (max(.2, RL.Pixel()) * g.k)
      if not (u > .5 and u < 1.7) then u = 1.1 end
      local ww, hh = P(110 * u), P(50 * u)
      local x, y = out.endr.x2 - ww, out.endr.y1 - hh - P(4)
      Fit({ { "dock", x, y, x + ww, y + hh, { n = 3 } } }, 60)
    end
    Stand("chat", c, c[4], c[5], nil, { 1, .9, .82, .75, .68 })
    if out.chat and string.sub(c[1], 1, 1) == "B" then
      local b, h = out.chat, P(26)
      if Open(b.x1, b.y1 - h, b.x2, b.y1) then g.add("typing", b.x1, b.y1 - h, b.x2, b.y1) end
    elseif out.chat then
      local b, h = out.chat, P(26)
      if Open(b.x1, b.y2, b.x2, b.y2 + h) then g.add("typing", b.x1, b.y2, b.x2, b.y2 + h) end
    end
    local m = at.meter
    Stand("meter1", m, m[4], m[5], nil, { 1, .9, .82 })
    if out.meter1 and not g.level then
      -- the second one beside it, or under / over it (m[6])
      local b = out.meter1
      local mw, mh = b.x2 - b.x1, b.y2 - b.y1
      local left, low = string.sub(m[1], 2, 2) == "L", string.sub(m[1], 1, 1) == "T"
      local tries = { { left and mw or -mw, 0 }, { 0, low and mh or -mh } }
      if m[6] then tries[1], tries[2] = tries[2], tries[1] end
      local ok
      for _, t in ipairs(tries) do
        if not ok and Open(b.x1 + t[1], b.y1 + t[2], b.x2 + t[1], b.y2 + t[2]) then
          g.add("meter2", b.x1 + t[1], b.y1 + t[2], b.x2 + t[1], b.y2 + t[2])
          ok = true
        end
      end
      if not ok then Fit({ { "meter2", b.x1, b.y1, b.x2, b.y2 } }, 40) end
    end
    local q = at.quests
    Stand("quests", q, q[4], q[5] + (g.level and 80 or 0), nil, { 1, .9, .8, .7 }, 30)
    if not theirs then Fit({ { "stance", g.cx - g.barhalf - P(8) - 10 * P(22), H - P(22), g.cx - g.barhalf - P(8), H, { n = 10 } } }, 60) end

    -- combat text and BigWigs
    local A, S = E[spec.edge] or E.wings, RL.StyleOf(spec)
    local function Near(id, x, y, ww, hh, more, far)
      local px1, py1 = g.cx + P(x), P(y)
      return Fit({ { id, px1, py1, px1 + P(ww), py1 + P(hh), more } }, far)
    end
    Near("bwtext", -190, S.high and 60 or 128, 380, 72)
    Near("textnote", -150, S.note, 300, 104)
    for _, id in ipairs({ "textin", "textout", "textheal" }) do
      local t = S.box[id]
      Near(id, t[1], t[2], t[3], t[4])
    end
    -- (what only Move anything can move: the zone's name, the score of a capture point; the zone map if there is room)
    local mu = 1 / (max(.2, RL.Pixel()) * g.k)
    if not (mu > .5 and mu < 1.6) then mu = 1.1 end
    for _, t in ipairs(FV.MOVE) do
      local ww, hh = t[3] * mu, t[4] * mu
      if not t[8] then Near(t[1], t[5] - ww / 2, t[6], ww, hh) end
    end
    Near("bwbig", A.big[1], A.big[2], 270, 58)
    Near("procs", A.procs[1], A.procs[2], 64, 64)
    if not out.raid then
      local a = at.party
      if game then
        -- (the game's four, 83 of its units from one to the next, their pets between)
        local s = P(120) / 100
        Stand("party", a, 128 * s / g.k, 322 * s / g.k, { n = 1, lines = 4, game = s })
      else Stand("party", a, a[4], a[5], { n = 1, lines = 5 }, { 1, .9, .8 }) end
    end
    Near("bwbars", A.bars[1], A.bars[2], 220, 170)
    Near("bwsign", A.sign[1], A.sign[2], 90, 90)
    if not out.raid and not g.level and out.chat then
      local b = out.chat
      local y = string.sub(c[1], 1, 1) == "B" and b.y1 - P(26 + 176) or b.y2 + P(34)
      Fit({ { "raidside", b.x1 + P(6), y, b.x1 + P(6) + 8 * P(44), y + 5 * P(34), { n = 8, lines = 5 } } })
    end
    if out.meter1 then
      local b = out.meter1
      local y = string.sub(m[1], 1, 1) == "B" and min(b.y1, out.meter2 and out.meter2.y1 or H) - P(166) or max(b.y2, out.meter2 and out.meter2.y2 or 0) + P(6)
      Fit({ { "tip", b.x1, y, b.x1 + P(264), y + P(160) } })
    end
    Near("focus", 500, 600, 170, 34)
    if g.needs.range then
      local b = out.target
      Fit({ { "range", b.x2 - P(80), b.y1 - P(36), b.x2, b.y1 - P(4) } })
    end
    if g.needs.dots then Near("mobs", A.mobs[1], A.mobs[2], 250, 180) end
    if g.needs.rinse then
      -- (with the game's frames: at the edge, over the chat, not in the open)
      local b = game and out.chat
      if b then
        local y = (out.raidside and out.raidside.y1 or out.typing and out.typing.y1 or b.y1) - P(206)
        local x = b.x1 + b.x2 < 2 * g.cx and b.x1 + P(6) or b.x2 - P(216)
        Fit({ { "cures", x, y, x + P(210), y + P(200) } }, 100)
      else Near("cures", A.cures[1], A.cures[2], 210, 200) end
    end
    if not Near("rolls", A.rolls[1], A.rolls[2], 350, 144, { n = 1, lines = 4 }, 100) then Near("rolls", A.rolls[1], A.rolls[2], 260, 108, { n = 1, lines = 4 }, 100) end
    Near("buffdrop", -120, 40, 240, 24)
    Near("flight", -250, 80, 500, 48)
    if not g.level then
      Near("food", 300, 190, 330, 34, { n = 8 })
      Near("tools", -700, 60, 252, 130)
    end
    -- the small ones, and the game's frames only Move anything can move (UI units)
    local u = 1 / (max(.2, RL.Pixel()) * g.k)
    if not (u > .5 and u < 1.6) then u = 1.1 end
    for _, list in ipairs({ RL.SMALL }) do
      for _, t in ipairs(list) do
        -- (the bags stand on the game's bar)
        if (t[7] ~= g.level or not g.level) and not (theirs and t[1] == "bags") then
          local ww, hh = t[3] * u, t[4] * u
          local x = t[5] == "L" and 10 - (g.cx - g.edge) / g.k or t[5] == "R" and (W - g.edge - g.cx) / g.k - ww - 10 or t[5] - ww / 2
          Near(t[1], x, t[6], ww, hh)
        end
      end
    end
    for _, t in ipairs(FV.MOVE) do
      if t[8] then Near(t[1], (W - g.edge - g.cx) / g.k - t[3] * u - 10, t[6], t[3] * u, t[4] * u) end
    end
    return out
  end
  -- Where our own parts go in a layout of the game's frames, should you switch one of them back to ours: in the same places.
  -- (not in the list of boxes: nothing of it is on the screen)
  function FV.Stood(plan)
    local b = plan.bar1
    if b and b.game then
      local u, l = b.game, b.x1
      local function At(id, x1, y1, x2, y2, more)
        local c = more or {}
        c.id, c.x1, c.y1, c.x2, c.y2 = id, l + floor(x1 * u + .5), b.y2 - floor(y1 * u + .5), l + floor(x2 * u + .5), b.y2 - floor(y2 * u + .5)
        plan[id] = c
      end
      At("bar1", 8, 41, 508, 0)
      At("xp", 0, 54, 1024, 42)
      At("menu", 552, 30, 750, 8)
      if not plan.stance then At("stance", 30, 142, 410, 97, { n = 10 }) end
      for _, id in ipairs({ "bar3", "bar4" }) do
        local s = plan[id]
        if s then plan[id] = { id = id, x1 = s.x1, y1 = s.y1, x2 = s.x2, y2 = s.y2, n = 1, lines = 12, game = s.game } end
      end
    end
    local m = plan.map
    if m and m.game then
      local c = {}
      for k, v in pairs(m) do c[k] = v end
      c.x1 = m.x2 - (m.y2 - m.y1)
      plan.map = c
    end
    return plan
  end
  -- through Move anything (movers.lua): zone name, the score of a capture point, the small zone map
  FV.MOVE = {
    { "zonename", "ZoneTextFrame", 230, 48, 0, 250 }, { "capture", "WorldStateCaptureBar1", 175, 28, 420, 90 }, { "zonemap", "BattlefieldMinimap", 230, 155, "R", 420, nil, true },
  }
  for _, t in ipairs(FV.MOVE) do RL.QUIET[t[1]] = true end
  RL.QUIET.typing = true

  -- ---------------------------------------------------------------- writing the look

  -- settings a look may never write, whatever a table above says
  FV.NEVER = { "clickcast", "macro", "bind", "gear", "blizz", "autoloot", "spells", "list", "filter", "history", "disabled", "position", "layouts" }
  local function Set(cfg, path, value)
    for _, no in ipairs(FV.NEVER) do if string.find(path, no, 1, true) then return end end
    local t, last = cfg, nil
    for part in string.gfind(path, "[^/]+") do
      if last then t = type(t) == "table" and t[last] or nil end
      last = part
    end
    if type(t) == "table" and last and t[last] ~= nil and type(t[last]) ~= "table" then
      if type(t[last]) == "number" then t[last] = tonumber(value) or t[last] else t[last] = value end
      return true
    end
  end
  FV.Set = Set
  function FV.Dress(cfg, spec)
    local d = spec.look
    local function S(path, v) Set(cfg, path, v) end
    local tex, font, num = d.tex, d.font, d.numfont
    -- letters, lines and panels
    S("global/font_default", font) S("global/font_unit_name", font) S("global/font_unit", num) S("global/font_combat", num)
    S("appearance/cd/font", num) S("bars/font", num) S("tooltip/font_tooltip", font)
    S("appearance/border/color", d.line) S("appearance/border/background", d.bg)
    S("appearance/border/shadow", (d.skin == "shadow" or d.classic) and "1" or "0")
    S("appearance/accent/mode", "custom") S("appearance/accent/color", d.accent)
    -- bars of every kind
    S("appearance/castbar/texture", tex) S("appearance/castbar/castbarcolor", d.accent)
    S("tooltip/statusbar/texture", tex) S("panel/xp/texture", tex) S("panel/xp/xp_color", d.accent)
    S("powerbar/texture", tex) S("nameplates/healthtexture", tex)
    S("swing/look/bar", tex) S("swing/look/border", (d.classic or d.skin == "gold") and "gold" or d.skin == "steel" and "cdmgrey" or "pixel")
    S("cdm/bordercolor", d.line) S("cdm/glowcolor", d.accent) S("cdm/activecolor", d.accent)
    -- unit frames
    for _, u in ipairs(UNITS) do
      local b = "unitframes/" .. u .. "/"
      S(b .. "bartexture", tex) S(b .. "pbartexture", tex)
      S(b .. "defcolor", "1") S(b .. "customfont", "0") S(b .. "o_clean", "") S(b .. "o_border", "") S(b .. "o_hpframe", "none") S(b .. "o_pwframe", "none")
      S(b .. "o_hpfill", "none") S(b .. "o_pwfill", "none") S(b .. "o_bz", "0") S(b .. "o_skin", "pfui") S(b .. "o_grad", "none") S(b .. "verticalbar", "0")
    end
    S("unitframes/custom", d.hp and "1" or "0") S("unitframes/customfullhp", "0") S("unitframes/customfade", "0") S("unitframes/pastel", d.classic and "0" or "1")
    if d.hp then S("unitframes/customcolor", d.hp) end
    S("unitframes/custombg", d.hpbg and "1" or "0")
    if d.hpbg then S("unitframes/custombgcolor", d.hpbg) end
    for _, u in ipairs({ "player", "target" }) do
      local b = "unitframes/" .. u .. "/"
      local side = u == "player" and spec.pl[6] or u == "target" and spec.tg[6]
      if d.ring and side then S(b .. "o_bz", "1") S(b .. "o_bzlevel", "1") end
      if d.tall then
        S(b .. "verticalbar", "1") S(b .. "txthpleft", "none") S(b .. "txthpright", "none") S(b .. "txthpcenter", "healthperc")
      end
    end
    if d.tint then
      for _, k in ipairs({ "player", "pet" }) do
        local b = "unitframes/" .. k .. "/"
        S(b .. "defcolor", "0") S(b .. "custom", "1") S(b .. "customcolor", d.tint) S(b .. "customfullhp", "0") S(b .. "customfade", "0")
      end
    end
    -- buttons
    S("bars/skin", d.skin)
    for _, p in ipairs({ "edge", "line2", "outer", "gloss", "shade", "frame" }) do S("bars/skin_" .. p, "") S("bars/skin_" .. p .. "_class", "0") end
    if d.skin ~= "blizz" and d.skin ~= "gold" and d.skin ~= "glass" then S("bars/skin_edge", d.line) end
    if d.skin == "neon" then S("bars/skin_edge", d.accent) end
    S("bars/hover_color", d.accent) S("bars/glow_color", d.accent) S("bars/press_color", d.accent)
    S("bars/hover_color_class", "0") S("bars/glow_color_class", "0") S("bars/press_color_class", "0")
    S("bars/gryphons/texture", d.ends or "None") S("bars/gryphons/color", "1,1,1,1")
    -- chat, whichever of the two you use
    S("chat/global/custombg", "1") S("chat/global/background", d.bg) S("chat/global/border", d.line)
    S("chat/bar/look", d.chat) S("chat/bar/" .. d.chat .. "_accent", d.accent)
    -- meters
    for i = 1, 6 do
      local b = "meters/win" .. i .. "/"
      S(b .. "bg", d.bg) S(b .. "border", d.meter) S(b .. "bordercolor", d.line) S(b .. "texture", tex) S(b .. "titlecolor", d.accent)
      S(b .. "titlebg", d.meter == "none" and "0,0,0,0" or "0,0,0,.45") S(b .. "titleaccent", d.meter == "none" and "0" or "1")
    end
    -- the map
    local a = d.artspeed
    for k, v in pairs({ shape = d.shape, glow = d.glow, glowcolor = d.gcol or "1,1,1,1", glowcolormode = d.gcol2 and "shift" or "custom", glowcolor2 = d.gcol2 or "1,1,1,1",
      glowanim = d.anim or "none", glowwhen = "always", glowblend = "ADD", glowabove = "0", glowspeed = d.gcol2 and "8" or "3",
      art1 = d.art or "none", art1color = d.artcol or "1,1,1,.9", art1speed = a or "0", art1size = d.artsize or "130", art1above = "0", art1blend = "ADD", art2 = "none", art3 = "none",
      border = d.shape == "square" and "solid" or "outline", bordercolor = "custom", outlinecolor = d.line, bordersize = d.classic and "2" or "1", alpha = "1", combatalpha = "1" }) do
      S("mapstyle/" .. k, v)
    end
    -- what goes while nothing happens; a mouse over it or a fight brings it back
    S("framefade/enable", d.fade and "1" or "0")
    for _, g in ipairs({ "player", "bars", "buffs", "minimap", "chat", "panels", "meters" }) do
      S("framefade/g_" .. g, d.fade and string.find("," .. d.fade .. ",", "," .. g .. ",", 1, true) and "1" or "0")
    end
    if d.fade then
      S("framefade/alpha", d.low or "0") S("framefade/delay", "4") S("framefade/hover", "1") S("framefade/combat", "1") S("framefade/target", "1")
      S("framefade/hurt", "1") S("framefade/casting", "1")
    end
  end

  -- after RL.Write: the frames' shares, the map where this layout has it, buffs that fill towards the middle
  function RL.ForeverWrite(cfg, pos, spec, plan, p, W, H)
    if spec.game then FV.WriteGame(pos, plan, p, W) end
    local function N(v) return tostring(floor(v * p * 10000 + .5) / 10000) end
    local b = max(1, floor((pfUI.pixel or p) / p + .5))
    local d = spec.look
    FV.Dress(cfg, spec)
    for id, u in pairs({ player = "player", target = "target", pet = "pet" }) do
      local box, s = plan[id], cfg.unitframes[u]
      if box and s then
        local h = box.y2 - box.y1
        local ph = max(3, floor((d.tall and .07 or .24) * h + .5))
        s.pheight, s.height = N(ph), N(h - 3 * b - ph)
        if s.portrait ~= "off" and d.ring then s.o_bzsize = tostring(max(24, floor(h * 1.3 * p + .5))) end
      end
    end
    if spec.hide then
      for id in string.gfind(spec.hide, "%d+") do if cfg.bars["bar" .. id] then cfg.bars["bar" .. id].autohide = "1" end end
    end
    if d.cd then for _, bar in ipairs(cfg.cdm.bars) do if bar.name ~= "Macros" then bar.show = d.cd end end end
    -- (the pictures at the ends of the bars)
    if d.ends and plan.ends and plan.endl and not plan.endl.game then
      local gr = cfg.bars.gryphons
      local size = plan.endl.y2 - plan.endl.y1
      gr.anchor_left, gr.anchor_right, gr.sides, gr.mirror = plan.ends[1], plan.ends[2], "both", "0"
      gr.size, gr.offset_h, gr.offset_v = N(size), N(-size * .94), "0"
    end
    if plan.map then
      local box, m = plan.map, cfg.mapstyle
      m.dock, m.dockdist, m.dockgap = box.dock, "2", "0"
      m.docksplit = box.dock == "bottom" and "0" or "1"
      m.dockalign = box.dock == "bottom" and "center" or "start"
      m.dockshow = d.fade and "hover" or "show"
      m.zonebox, m.clock, m.clockpos = "0", "hover", "top"
      cfg.appearance.minimap.zonetext = d.fade and "mouseover" or "on"
      m.zonept, m.zonex, m.zoney = "BOTTOM", "0", "6"
      cfg.panel.other.minimap = "none"
      pos["pfPanelMinimap"] = nil
      if plan.menu then
        pos["pfPanelMicroButton"] = { anchor = "TOPLEFT", xpos = plan.menu.x1 * p, ypos = -plan.menu.y1 * p, parent = "UIParent" }
      end
      local way = plan.buffs and plan.buffs.left and "right" or "left"
      cfg.buffs.buffgrow, cfg.buffs.debuffgrow, cfg.buffs.wepgrow, cfg.buffs.rowgrow = way, way, way, "down"
    end
  end
  -- The game's own frames at their places, the way layout mode keeps them (octo-blizzard.lua BZ.FRAMES): a frame's
  -- offsets are in its own size. A frame with only a size is placed by the game: on the bar it belongs to.
  function FV.WriteGame(pos, plan, p, W)
    local function Put(name, x, y, s, right)
      pos[name] = { anchor = right and "TOPRIGHT" or "TOPLEFT", parent = "UIParent", scale = s * p, xpos = (right and x - W or x) / s, ypos = -y / s }
    end
    local b = plan.player
    if b and b.game then Put("PlayerFrame", b.x1 - 18 * b.game, b.y1 - 4 * b.game, b.game) end
    b = plan.target
    if b and b.game then Put("TargetFrame", b.x1 - 4 * b.game, b.y1 - 4 * b.game, b.game) end
    b = plan.cast
    if b and b.game then Put("CastingBarFrame", b.x1 + 5.5 * b.game, b.y1 + 8 * b.game, b.game) end
    b = plan.party
    if b and b.game then for i = 1, 4 do Put("PartyMemberFrame" .. i, b.x1, b.y1 + (i - 1) * 83 * b.game, b.game) end end
    b = plan.map
    if b and b.game then Put("MinimapCluster", b.x1 + b.off * b.game, b.y1, b.game) end
    b = plan.buffs
    if b and b.game then
      -- (the game hangs one on the other by this corner)
      Put("BuffFrame", b.x2, b.y1, b.game, true)
      Put("TemporaryEnchantFrame", b.x2, b.y1, b.game, true)
    end
    b = plan.bar6
    if b and b.game then
      local u, l = b.game, plan.endl.x2
      Put("MainMenuBar", l, plan.endl.y2 - 53 * u, u)
      for _, name in ipairs({ "MultiBarBottomLeft", "MultiBarBottomRight" }) do pos[name] = { parent = "UIParent", scale = u * p } end
      Put("MultiBarRight", plan.bar3.x1, plan.bar3.y1, u)
      if plan.bar4 then Put("MultiBarLeft", plan.bar4.x1, plan.bar4.y1, u) end
      pos.PetActionBarFrame, pos.ShapeshiftBarFrame = nil, nil
    end
    -- (not a frame: where FV.Tidy puts small buttons that stand in the way)
    b = plan.dock
    pos.pfLayoutDock = b and { anchor = "TOPLEFT", parent = "UIParent", xpos = b.x1 * p, ypos = -b.y1 * p } or nil
  end
  -- after RL.WriteAround: chat that does not stand at the bottom, the frames only Move anything can move
  function RL.ForeverAround(cfg, pos, spec, plan, p, W, H)
    for _, t in ipairs(FV.MOVE) do
      local box = plan[t[1]]
      if box then pos[t[2]] = { anchor = "TOP", xpos = ((box.x1 + box.x2) / 2 - W / 2) * p, ypos = -box.y1 * p, parent = "UIParent" } end
    end
    -- (the two halves of the zone's name go together)
    if pos.ZoneTextFrame then pos.SubZoneTextFrame = L.Copy(pos.ZoneTextFrame) end
  end
  -- Your small buttons (gear, meters, layouts) keep one place in every layout, and there the gryphon bar may stand (25 Dec
  -- 2026, user's picture). Those in its way stand side by side over its right end while it is there; your own place for
  -- them stays saved and comes back with the next layout.
  local WAY = { "MainMenuBar", "MainMenuBarLeftEndCap", "MainMenuBarRightEndCap", "MultiBarBottomLeft", "MultiBarBottomRight", "MultiBarRight", "MultiBarLeft",
    "PlayerFrame", "TargetFrame", "MinimapCluster", "CastingBarFrame" }
  function RL.Tidy()
    local pos = C.position and C.position.pfLayoutDock
    local list = {}
    for _, name in ipairs(L.FIXED) do
      local f = _G[name]
      if f and f.octoDocked then f.octoDocked = nil pfUI.api.LoadMovable(f) end
      if f and f:IsShown() then table.insert(list, f) end
    end
    if not pos or not pfUI.blizz or not pfUI.blizz.IsBlizz("actionbars") then return end
    local us = UIParent:GetEffectiveScale()
    local function Rect(f, under)
      local l, b, r, t = f:GetLeft(), f:GetBottom(), f:GetRight(), f:GetTop()
      if not l or not b or not r or not t then return end
      local s = f:GetEffectiveScale() / us
      return l * s, (b - (under or 0)) * s, r * s, t * s
    end
    local x, moved = pos.xpos + 110, {}
    for _, f in ipairs(list) do
      local l, b, r, t = Rect(f, 12)
      for _, name in ipairs(WAY) do
        local o = _G[name]
        if l and o and o:IsVisible() and not f.octoDocked then
          local l2, b2, r2, t2 = Rect(o)
          if l2 and l < r2 and l2 < r and b < t2 and b2 < t then f.octoDocked = true table.insert(moved, f) end
        end
      end
    end
    -- (level at the top, right to left)
    for _, f in ipairs(moved) do
      local s = f:GetEffectiveScale() / us
      f:ClearAllPoints()
      f:SetPoint("TOPRIGHT", UIParent, "TOPLEFT", x / s, pos.ypos / s)
      x = x - f:GetWidth() * s - 4
    end
  end
  -- (after the game's frames are up: octo-blizzard.lua, half a second after login)
  local boot = CreateFrame("Frame")
  boot:RegisterEvent("PLAYER_ENTERING_WORLD")
  boot:SetScript("OnEvent", function()
    this.at = GetTime() + 1.5
    this:SetScript("OnUpdate", function()
      if GetTime() < this.at then return end
      this:SetScript("OnUpdate", nil)
      RL.Tidy()
    end)
  end)

  -- ---------------------------------------------------------------- the picture

  -- one part of a Forever / Classic layout in RL.Paint's picture (T, Word: its brushes); true when it drew it
  local GREEN = { .2, .34, .2 }
  local function Num(str)
    local out = {}
    for v in string.gfind(str or "", "[%d%.]+") do table.insert(out, tonumber(v)) end
    return out
  end
  local function Unit(T, Word, b, x1, y1, x2, y2, px, k, spec, col, pw)
    local d = spec.look
    local i = b.i
    if i then x1, y1, x2, y2 = x1 + i[1] * k, y1 + i[2] * k, x2 - i[3] * k, y2 - i[4] * k end
    local id = b.id
    local h = y2 - y1
    local bx1, bx2 = x1, x2
    -- (textures of one layer have no order in this client: the bar ends where the portrait begins)
    local cut = d.ring and 1.12 or 1
    if b.face == "left" then bx1 = x1 + h * cut elseif b.face == "right" then bx2 = x2 - h * cut end
    local enemy = id == "target"
    local life = enemy and .72 or 1
    local hp = d.hp and Num(d.hp) or enemy and { .78, .2, .16 } or id ~= "target" and d.tint and Num(d.tint) or id == "player" and col or { .25, .6, .3 }
    local back = d.hpbg and Num(d.hpbg) or { .06, .06, .07 }
    T(bx1, y1, bx2, y2, nil, d.edge[1] * .6, d.edge[2] * .6, d.edge[3] * .6, .96, nil, "BORDER")
    if d.tall then
      local low = y2 - h * .08
      local mid = y1 + (low - y1) * (1 - life)
      T(bx1 + px, y1 + px, bx2 - px, mid, d.tex, back[1], back[2], back[3], .9)
      T(bx1 + px, mid, bx2 - px, low, d.tex, hp[1], hp[2], hp[3], .85)
      T(bx1 + px, low + px, bx2 - px, y2 - px, d.tex, pw[1], pw[2], pw[3], 1)
      Word(enemy and "72%" or "100%", 11, "CENTER", (x1 + x2) / 2, y1 + h * .5)
      return true
    end
    local bar = y1 + h * .76
    local full = bx1 + px + (bx2 - bx1 - 2 * px) * life
    T(full, y1 + px, bx2 - px, bar, d.tex, back[1], back[2], back[3], 1)
    T(bx1 + px, y1 + px, full, bar, d.tex, hp[1], hp[2], hp[3], 1)
    T(bx1 + px, bar + px, bx2 - px, y2 - px, d.tex, pw[1], pw[2], pw[3], 1)
    local mid, size = (y1 + bar) / 2, min(13, h * .42)
    local name = id == "player" and (UnitName("player") or "You") or enemy and "Ragnaros" or "Pet"
    local l, r = b.face == "left" and bx1 + h * .06 or bx1, b.face == "right" and bx2 - h * .06 or bx2
    if r - l > 60 then
      Word(name, size, "LEFT", l + 4, mid)
      Word(enemy and "72%" or "100%", size, "RIGHT", r - 4, mid)
    end
    -- the round portrait
    if d.ring and b.face then
      local side = b.face == "left"
      local cx, cy = side and x1 + h / 2 or x2 - h / 2, (y1 + y2) / 2
      local q = h * 1.3 / 64
      local face = T(cx - 31 * q, cy - 31 * q, cx + 31 * q, cy + 31 * q, IMG .. "minimap\\mask-round", enemy and .42 or col[1] * .55, enemy and .12 or col[2] * .55, enemy and .06 or col[3] * .55, 1)
      local who = enemy and "target" or "player"
      if face and SetPortraitTexture and UnitExists(who) then SetPortraitTexture(face, who) face:SetVertexColor(1, 1, 1, 1) end
      -- (texture 256 x 128, the portrait's middle at 182, 44: unitframes-blizz.lua)
      local w1, w2, t, u = -33 * q, 74 * q, -44 * q, 56 * q
      if side then T(cx - w2, cy + t, cx - w1, cy + u, "Interface\\TargetingFrame\\UI-TargetingFrame", 1, 1, 1, 1, { 1, 149 / 256, 0, 100 / 128 }, "OVERLAY")
      else T(cx + w1, cy + t, cx + w2, cy + u, "Interface\\TargetingFrame\\UI-TargetingFrame", 1, 1, 1, 1, { 149 / 256, 1, 0, 100 / 128 }, "OVERLAY") end
      Word(enemy and "63" or "60", 8, "CENTER", side and cx - 21 * q or cx + 21 * q, cy + 21 * q, 1, .82, 0)
    end
    return true
  end
  -- the game's own frames in the picture, from its own art; places and sizes from its files (PlayerFrame.xml, MainMenuBar.xml...)
  local TF, MB, BT = "Interface\\TargetingFrame\\", "Interface\\MainMenuBar\\UI-MainMenuBar-", "Interface\\Buttons\\UI-"
  local MICRO = { "Character", "Spellbook", "Talents", "Quest", "Socials", "World", "MainMenu", "Help" }
  local STRIP = { .83203125, .58203125, .33203125, .08203125 }
  local function PaintGame(T, Word, b, x1, y1, x2, y2, k, spec, col, pw)
    local id, s = b.id, b.game * k
    local ox, oy = x1, y1
    -- a piece of the frame: layer, picture, left, top, width, height in the frame's units
    local function F(layer, tex, x, y, w, h, cut, r, g, bl, a) return T(ox + x * s, oy + y * s, ox + (x + w) * s, oy + (y + h) * s, tex, r or 1, g or 1, bl or 1, a or 1, cut, layer) end
    local function Say(text, size, x, y, r, g, bl, side) Word(text, max(7, size * s), side or "CENTER", ox + x * s, oy + y * s, r or 1, g or .82, bl or 0) end
    local BAR = TF .. "UI-StatusBar"
    if id == "player" or id == "target" then
      local foe = id == "target"
      ox, oy = x1 - (foe and 4 or 18) * s, y1 - 4 * s
      local bx, px = foe and 7 or 106, foe and 126 or 42
      F("BORDER", nil, bx, 22, 119, 41, nil, .03, .03, .03, .7)
      if foe then F("ARTWORK", nil, bx, 23, 119, 18, nil, .62, .08, .06, .9) end
      F("ARTWORK", BAR, bx, 41, foe and 86 or 119, 12, nil, 0, .82, 0)
      F("ARTWORK", BAR, bx, 52, 119, 12, nil, foe and .15 or pw[1], foe and .25 or pw[2], foe and .9 or pw[3])
      local who = foe and "target" or "player"
      local face = F("ARTWORK", IMG .. "minimap\\mask-round", px, 12, 64, 64, nil, foe and .42 or col[1] * .55, foe and .12 or col[2] * .55, foe and .06 or col[3] * .55)
      if face and SetPortraitTexture and UnitExists(who) then SetPortraitTexture(face, who) face:SetVertexColor(1, 1, 1, 1) end
      F("OVERLAY", TF .. "UI-TargetingFrame", 0, 0, 232, 100, foe and { .09375, 1, 0, .78125 } or { 1, .09375, 0, .78125 })
      Say(foe and "Ragnaros" or UnitName("player") or "You", 10, foe and 66 or 166, 31)
      Say(foe and "63" or "60", 10, foe and 179 or 53, 66)
      if foe then
        -- its debuffs, and its target
        for i, ic in ipairs({ "Ability_Gouge", "Ability_Warrior_Sunder", "Spell_Shadow_CurseOfSargeras", "Spell_Fire_FlameBolt" }) do F("ARTWORK", ICON .. ic, 5 + (i - 1) * 20, 69, 17, 17, { .06, .94, .06, .94 }) end
        F("ARTWORK", IMG .. "minimap\\mask-round", 111, 71, 33, 33, nil, .4, .3, .2)
        F("ARTWORK", BAR, 149, 80, 46, 7, nil, 0, .82, 0)
        F("ARTWORK", BAR, 149, 88, 46, 7, nil, .8, .1, .1)
        F("OVERLAY", TF .. "UI-TargetofTargetFrame", 104, 65, 93, 45, { .015625, .7265625, 0, .703125 })
      end
      return
    end
    if id == "bar1" then
      oy = y2 - 53 * s
      for i = 1, 4 do
        local x = (i - 1) * 256
        F("BORDER", MB .. "Dwarf", x, 10, 256, 43, { 0, 1, STRIP[i], STRIP[i] + .16796875 })
        F("OVERLAY", MB .. "Dwarf", x, 0, 256, 10, { 0, 1, STRIP[i] - .0390625, STRIP[i] })
      end
      F("ARTWORK", BAR, 0, 0, 1024 * (b.level and .45 or 0), 10, nil, .58, 0, .55)
      for i, n in ipairs(MICRO) do
        local x = 552 + (i - 1) * 26
        if i == 1 then F("ARTWORK", IMG .. "minimap\\mask-round", x + 6, 23, 18, 25, nil, col[1] * .7, col[2] * .7, col[3] * .7)
        else F("ARTWORK", BT .. "MicroButton-" .. n .. "-Up", x, -7, 29, 58) end
      end
      F("ARTWORK", "Interface\\Buttons\\Button-Backpack-Up", 981, 14, 37, 37)
      for i = 1, 4 do F("ARTWORK", "Interface\\PaperDoll\\UI-PaperDoll-Slot-Bag", 981 - i * 42, 14, 37, 37) end
    end
    if id == "bar1" or id == "bar3" or id == "bar4" or id == "bar5" or id == "bar6" then
      local _, _, slot = string.find(id, "(%d+)")
      for i = 1, 12 do
        local x, y = 1 + (i - 1) * 42, 1
        if id == "bar1" then x, y = 8 + (i - 1) * 42, 13 elseif b.up then x, y = 1, 1 + (i - 1) * 42 end
        local pic = GetActionTexture and GetActionTexture((tonumber(slot) - 1) * 12 + i)
        if pic then
          F("ARTWORK", pic, x, y, 36, 36)
          F("OVERLAY", BT .. "Quickslot2", x - 14, y - 14, 64, 64)
        else F("ARTWORK", BT .. "Quickslot", x - 14, y - 14, 64, 64, nil, 1, 1, 1, .8) end
      end
    elseif id == "endl" or id == "endr" then
      -- (32 of it lie over the bar)
      oy = y2 - 128 * s
      ox = id == "endl" and x1 or x2 - 128 * s
      F("BORDER", MB .. "EndCap-Dwarf", 0, 0, 128, 128, id == "endr" and { 1, 0, 0, 1 } or nil)
    elseif id == "map" then
      ox = x1 + b.off * s
      F("ARTWORK", IMG .. "minimap\\mask-round", 34, 21, 142, 142, nil, GREEN[1], GREEN[2], GREEN[3])
      F("OVERLAY", "Interface\\Minimap\\UI-Minimap-Border", 0, 20, 192, 192, { .25, 1, .125, .875 })
      F("OVERLAY", "Interface\\Minimap\\UI-Minimap-Border", 0, 0, 192, 32, { .25, 1, 0, .125 })
      F("OVERLAY", "Interface\\Minimap\\UI-Minimap-ZoomInButton-Up", 157, 113, 32, 32)
      F("OVERLAY", "Interface\\Minimap\\UI-Minimap-ZoomOutButton-Up", 131, 141, 32, 32)
      F("OVERLAY", nil, 102, 89, 6, 6, nil, 1, .85, .2)
      Say("Orgrimmar", 11, 93, 13)
      -- (the round button your add-ons' buttons open from)
      local slots = pfUI.addonbuttons and pfUI.addonbuttons.SLOTS
      for i, ic in ipairs({ "INV_Misc_Bag_08" }) do
        local a = slots and slots[i]
        if a then
          local x, y = 105 + math.cos(math.rad(a[1])) * a[2], 92 - math.sin(math.rad(a[1])) * a[2]
          F("OVERLAY", ICON .. ic, x - 9, y - 9, 18, 18, { .1, .9, .1, .9 })
          F("OVERLAY", "Interface\\Minimap\\MiniMap-TrackingBorder", x - 16, y - 16, 52, 52)
        end
      end
    elseif id == "buffs" then
      ox = x2
      for i, ic in ipairs({ "Spell_Holy_WordFortitude", "Spell_Nature_Regeneration", "Spell_Holy_MagicalSentry", "Ability_Warrior_BattleShout", "Spell_Holy_PrayerofSpirit", "INV_Potion_32" }) do
        F("ARTWORK", ICON .. ic, -30 - (i - 1) * 35, 0, 30, 30)
        Say(({ "28 m", "26 m", "28 m", "90 s", "24 m", "51 m" })[i], 9, -15 - (i - 1) * 35, 37)
      end
    elseif id == "cast" then
      ox, oy = x1 + 5.5 * s, y1 + 8 * s
      F("BORDER", nil, 0, 0, 195, 13, nil, 0, 0, 0, .6)
      F("ARTWORK", BAR, 0, 0, 120, 13, nil, 1, .7, 0)
      F("OVERLAY", "Interface\\CastingBar\\UI-CastingBar-Border", -30.5, -28, 256, 64)
      Say("Hearthstone", 10, 97, 6, 1, 1, 1)
    end
  end
  function RL.ForeverPaint(T, Word, b, x1, y1, x2, y2, px, k, spec, col, pw)
    local id, d = b.id, spec.look
    if b.game then PaintGame(T, Word, b, x1, y1, x2, y2, k, spec, col, pw) return true end
    if id == "player" or id == "target" or id == "pet" and b.i then return Unit(T, Word, b, x1, y1, x2, y2, px, k, spec, col, pw) end
    if id == "map" then
      local i = b.i or { 0, 0, 0, 0 }
      local w = x2 - x1
      x1, y1, x2, y2 = x1 + i[1] * k, y1 + i[2] * k, x2 - i[3] * k, y2 - i[4] * k
      local s = x2 - x1
      if s <= 0 then return true end
      local cx, cy = (x1 + x2) / 2, (y1 + y2) / 2
      local shape = d.shape
      if d.glow and d.glow ~= "none" and pfUI.minimap and pfUI.minimap.GlowSpec and pfUI.minimap.GlowSpec(d.glow) then
        local c, f = Num(d.gcol), pfUI.minimap.GlowSpec(d.glow)[3] * s / 2
        T(cx - f, cy - f, cx + f, cy + f, pfUI.minimap.GlowTex(d.glow, shape), c[1], c[2], c[3], c[4] or 1, nil, "BORDER")
      end
      -- (a texture cannot be cut to a shape: the shape itself in the colours of a forest, a road over it)
      if shape == "square" then
        T(x1, y1, x2, y2, nil, d.edge[1], d.edge[2], d.edge[3], 1, nil, "BORDER")
        T(x1 + px, y1 + px, x2 - px, y2 - px, "Interface\\WorldMap\\Azeroth\\Azeroth6", 1, 1, 1, 1, { .1, .75, .1, .75 })
      else
        T(x1, y1, x2, y2, IMG .. "minimap\\mask-" .. shape, GREEN[1], GREEN[2], GREEN[3], 1)
        T(x1, y1, x2, y2, IMG .. "minimap\\outline-" .. shape, d.edge[1] * 1.3, d.edge[2] * 1.3, d.edge[3] * 1.3, 1, nil, "OVERLAY")
      end
      if d.art then
        local c, f = Num(d.artcol), s * .32
        T(cx - f, cy - f, cx + f, cy + f, IMG .. "minimap\\outline-round", c[1], c[2], c[3], c[4] or .6, nil, "OVERLAY")
      end
      local m = max(2, s * .03)
      T(cx - m, cy - m, cx + m, cy + m, nil, 1, .85, .2, 1, nil, "OVERLAY")
      return true
    end
    if id == "dock" then
      local s = (x2 - x1) / 3
      for i, ic in ipairs({ "INV_Chest_Plate06", "Ability_Marksmanship", "INV_Misc_Map_01" }) do
        local x = x1 + (i - 1) * s
        T(x, y1, x + s * .9, y1 + s * .9, nil, d.edge[1], d.edge[2], d.edge[3], 1, nil, "BORDER")
        T(x + px, y1 + px, x + s * .9 - px, y1 + s * .9 - px, ICON .. ic, 1, 1, 1, 1, { .08, .92, .08, .92 })
      end
      return true
    end
    if id == "endl" or id == "endr" then
      local a = pfUI.gryphons and pfUI.gryphons.Art and pfUI.gryphons.Art(d.ends)
      if a then
        local c = a.coords
        T(x1, y1, x2, y2, a.tex, 1, 1, 1, 1, id == "endl" and c or { c[2], c[1], c[3], c[4] })
      end
      return true
    end
    -- (a bar that waits for the mouse: only where it is)
    if b.hide then
      T(x1, y1, x2, y2, nil, d.edge[1], d.edge[2], d.edge[3], .3, nil, "BORDER")
      Word("mouse over", min(9, (y2 - y1) * .7), "CENTER", (x1 + x2) / 2, (y1 + y2) / 2, .8, .8, .8)
      return true
    end
    if id == "chat" or id == "meter1" or id == "meter2" then
      -- its own panel colour and line under what RL.Paint draws
      local c = Num(d.bg)
      local a = d.meter == "none" and .25 or .9
      T(x1, y1, x2, y2, nil, c[1] + .02, c[2] + .02, c[3] + .02, 1, nil, "BORDER")
      for _, l in ipairs({ { x1 - px, y1 - px, x2 + px, y1 }, { x1 - px, y2, x2 + px, y2 + px }, { x1 - px, y1, x1, y2 }, { x2, y1, x2 + px, y2 } }) do
        T(l[1], l[2], l[3], l[4], nil, d.edge[1], d.edge[2], d.edge[3], a, nil, "BORDER")
      end
    end
  end

  -- ---------------------------------------------------------------- the two pages

  local OU = pfUI.octoui
  local W = OU and OU.W
  local O = OU and OU.Options
  if not W or not O or not O.AddPage or not RL.PaintBig then return end
  local CORNER = { TL = "top left", TR = "top right", BL = "bottom left", BR = "bottom right", TC = "top middle", BC = "bottom middle" }
  local WORDS = {
    FOREVER = { title = "Forever layouts", about = "One for each class and nine for everyone. Each puts everything somewhere else: map, chat, meters, buffs, quests, bars. Any class can use any of them, with its own spells. "
      .. "Only looks and places change: buttons, macros, click casting, gear sets and totem sets stay yours. Your own layout is saved first." },
    FOREVERCLASSIC = { title = "Forever Classic layouts", about = "The game's own portraits, map, buffs and cast bar in Forever's calm, with clean buttons. Any class can use them, with its own spells. "
      .. "Only looks and places change: buttons, macros, click casting, gear sets and totem sets stay yours. Your own layout is saved first." },
    CLASSIC = { title = "Classic layouts", about = "Blizzard's own frames, nothing copied: the gryphon bar, portraits, map, buffs and cast bar, in eight arrangements the game never had. Any class can use them, with its own spells. "
      .. "Only looks and places change: buttons, macros, click casting, gear sets and totem sets stay yours. Your own layout is saved first. What you had picked on Blizzard UI comes back when you leave." },
  }
  FV.pages = {}
  local function Colour(sp)
    local c = sp.cls and RAID_CLASS_COLORS and RAID_CLASS_COLORS[sp.cls]
    if c then return c.r, c.g, c.b end
    return 1, .82, .3
  end
  function FV.Facts(sp)
    local a, d, out = sp.at, sp.look, {}
    if sp.game then table.insert(out, string.find(sp.game, "actionbars", 1, true) and "Blizzard's own frames, bars, map and buffs." or "Blizzard's own frames, map and buffs, clean buttons.") end
    table.insert(out, "Map " .. (sp.mapfoot and "over the action bars" or CORNER[a.map[1]]) .. ", chat " .. CORNER[a.chat[1]] .. ", meters " .. CORNER[a.meter[1]] .. ".")
    if d.fade then table.insert(out, "Fades while nothing happens; a fight or the mouse brings it back.")
    elseif sp.hide then table.insert(out, "Some bars wait for the mouse.") end
    return table.concat(out, " ")
  end
  -- (the PvP page is one of these too, layouts-pvp.lua: words = its texts; list = its layouts; sets, now, pick = the row of
  -- choices on top; lines = room for that many rows of tiles)
  local function Page(set)
    local st = { tiles = {}, buttons = {} }
    local words = WORDS[set]
    FV.pages[set] = st
    local function Build(p)
      st.tiles, st.buttons = {}, {}
      W.Heading(p, words.title, { about = words.about })
      local list = words.list and words.list() or FV.LIST[set]
      local wide = W.Box(p, 10)
      local px = pfUI.api.ScreenPixel and pfUI.api.ScreenPixel(wide:GetEffectiveScale()) or 1
      if not (px > .01 and px < 10) then px = 1 end
      local function P(v) return floor(v / px + .5) * px end
      local GAP = P(8)
      local full = P(wide:GetWidth())
      local COLS = 6
      local LINES = words.lines or math.ceil(table.getn(list) / COLS)
      local TW = floor((full - (COLS + 1) * GAP) / COLS / px) * px
      local PH = P((TW - 2 * px) * 9 / 16)
      local TH = PH + P(26) + 2 * px
      -- (the big picture is as wide as three tiles, the words and buttons take the other three)
      local BW = 3 * TW + 2 * GAP
      local BH = P(BW * 9 / 16)
      local HEAD = words.sets and P(28) + GAP or 0
      wide:SetHeight(HEAD + GAP + BH + LINES * (TH + GAP) + GAP)
      local shot = CreateFrame("Frame", nil, wide)
      st.shot = shot
      shot:SetPoint("TOPLEFT", wide, "TOPLEFT", GAP, -GAP - HEAD)
      shot:SetWidth(BW)
      shot:SetHeight(BH)
      local info = CreateFrame("Frame", nil, wide)
      local IW = 3 * TW + 2 * GAP
      info:SetPoint("TOPLEFT", wide, "TOPLEFT", GAP + BW + GAP, -GAP - HEAD)
      info:SetWidth(IW)
      info:SetHeight(BH)
      local icon = info:CreateTexture(nil, "ARTWORK")
      icon:SetTexCoord(.07, .93, .07, .93)
      icon:SetWidth(P(44))
      icon:SetHeight(P(44))
      icon:SetPoint("TOPLEFT", info, "TOPLEFT", 0, 0)
      local name = W.Font(info:CreateFontString(nil, "OVERLAY"), 20, 1, 1, 1)
      name:SetPoint("TOPLEFT", icon, "TOPRIGHT", 10, -2)
      local state = W.Font(info:CreateFontString(nil, "OVERLAY"), 12, .8, .82, .86)
      state:SetPoint("TOPLEFT", name, "BOTTOMLEFT", 0, -3)
      local about = W.Font(info:CreateFontString(nil, "OVERLAY"), 13, .92, .93, .95)
      about:SetPoint("TOPLEFT", icon, "BOTTOMLEFT", 0, -10)
      about:SetWidth(IW)
      about:SetJustifyH("LEFT")
      local facts = W.Font(info:CreateFontString(nil, "OVERLAY"), 12, .66, .7, .76)
      facts:SetPoint("TOPLEFT", about, "BOTTOMLEFT", 0, -8)
      facts:SetWidth(IW)
      facts:SetJustifyH("LEFT")
      local function Seen() return wide:IsVisible() end
      local function Button(i, text, tip, fn)
        local b = st.buttons[i]
        if not b then
          b = W.Button(info, "", IW, 28)
          st.buttons[i] = b
          b:SetScript("OnClick", function() GameTooltip:Hide() this.fn() end)
        end
        b:SetWidth(IW)
        b.fn = fn
        b.label:SetText(text)
        W.Tip(b, text, tip)
        b:Show()
      end
      local function Show(sp)
        st.picked = sp.key
        local r = RL.Store()
        local on = RL.Now()
        local live = on == sp.key
        if Seen() then RL.PaintBig(shot, sp, BW, BH, live) end
        icon:SetTexture(ICON .. sp.icon)
        name:SetText(sp.name)
        name:SetTextColor(Colour(sp))
        state:SetText(live and "|cff55ff78On now|r" or words.state and words.state(sp) or sp.cls and "Made for the " .. RL.CLASSNAME[sp.cls] or "For everyone")
        about:SetText(sp.about)
        facts:SetText(live and "Click a part of the picture for its settings, right-click to move it." or words.facts and words.facts(sp) or FV.Facts(sp))
        for _, b in ipairs(st.buttons) do b:Hide() end
        local n = 0
        local function Add(text, tip, fn) n = n + 1 Button(n, text, tip, fn) end
        local other = live and RL.OtherSize()
        if other then Add("Use these choices", "Arranged anew with the button size and level picked on Ready-made layouts. A copy of it as it is now is saved first.", function() RL.Resize() end) end
        if live then
          Add("Move things", "Every part becomes a box you can drag. It is kept in this layout.", function() O.MoveFrames() end)
          if not other then Add("Arrange anew", "Back to how it came. A copy of it as you have it now is saved first.", function() RL.Redo(sp) end) end
        else Add("Use this layout", "Your own layout is saved first, under a name you pick.", function() RL.Use(sp) end) end
        if on and r.from and L.Has(r.from) then Add("Back to " .. r.from, "Your layout from before, exactly as it was.", function() RL.Back() end) end
        Add("Button size and more", "How big the buttons are, leveling or level 60, combat text: on Ready-made layouts.", function() O:Open("readylayouts") end)
        -- (from the bottom up, the main one on top)
        for i = 1, n do
          st.buttons[i]:ClearAllPoints()
          st.buttons[i]:SetPoint("BOTTOMLEFT", info, "BOTTOMLEFT", 0, (n - i) * P(34))
        end
        for _, t in ipairs(st.tiles) do
          local c = t.spec == sp and W.C.accent or W.C.line
          t:SetBackdropBorderColor(c[1], c[2], c[3], 1)
        end
      end
      st.Show = Show
      local function Stamp()
        local like = RL.MySpec()
        return RL.Size() .. (RL.Now() or "") .. RL.Choice() .. (like and like.key or "")
      end
      local function Tile(i)
        local t = CreateFrame("Button", nil, wide)
        st.tiles[i] = t
        W.Flat(t, W.C.card, 1, W.C.line)
        t:SetWidth(TW)
        t:SetHeight(TH)
        t:SetPoint("TOPLEFT", wide, "TOPLEFT", GAP + math.mod(i - 1, COLS) * (TW + GAP), -(HEAD + GAP + BH + GAP + floor((i - 1) / COLS) * (TH + GAP)))
        local small = CreateFrame("Frame", nil, t)
        small:SetPoint("TOPLEFT", t, "TOPLEFT", px, -px)
        small:SetWidth(TW - 2 * px)
        small:SetHeight(PH)
        t.small = small
        local ic = t:CreateTexture(nil, "ARTWORK")
        t.icon = ic
        ic:SetTexCoord(.07, .93, .07, .93)
        ic:SetWidth(P(18))
        ic:SetHeight(P(18))
        ic:SetPoint("BOTTOMLEFT", t, "BOTTOMLEFT", 5, 4)
        t.name = W.Font(t:CreateFontString(nil, "OVERLAY"), 13, 1, 1, 1)
        t.name:SetPoint("LEFT", ic, "RIGHT", 7, 0)
        W.Hover(t, .06)
        t:SetScript("OnClick", function() Show(this.spec) end)
        return t
      end
      -- the tiles of a list; those left over from a longer one are put away
      local function Fill()
        st.n = table.getn(list)
        for i, raw in ipairs(list) do
          local t = st.tiles[i] or Tile(i)
          t.raw, t.drawn = raw, nil
          t.icon:SetTexture(ICON .. raw.icon)
          t.name:SetText(raw.name)
          t.name:SetTextColor(Colour(raw))
          W.Tip(t, raw.name, raw.about)
          t:Show()
        end
        for i = st.n + 1, table.getn(st.tiles) do st.tiles[i]:Hide() end
      end
      Fill()
      -- one small picture a frame, each only when something about it is new
      local painter = CreateFrame("Frame", nil, wide)
      painter:Hide()
      painter:SetScript("OnUpdate", function()
        local key, book = Stamp(), pfUI.cdm and pfUI.cdm.book
        for i = 1, st.n do
          local t = st.tiles[i]
          if t.drawn ~= key or t.book ~= book then
            t.drawn, t.book = key, book
            RL.Paint(t.small, t.spec, TW - 2 * px, PH)
            return
          end
        end
        this:Hide()
      end)
      st.painter = painter
      local seen, seenbook
      local function Look()
        local book, key = pfUI.cdm and pfUI.cdm.book, Stamp()
        if Seen() and seen == key and seenbook == book then return end
        if Seen() then seen, seenbook = key, book end
        local first
        local _, me = UnitClass("player")
        local on = RL.Now()
        for i = 1, st.n do
          local t = st.tiles[i]
          t.spec = RL.ForMe(t.raw)
          if t.spec.key == on then first = t.spec end
        end
        for i = 1, st.n do
          if not first and st.tiles[i].spec.key == st.picked then first = st.tiles[i].spec end
        end
        -- (then one for your class, of your spec if there is one)
        local like = RL.MySpec()
        for n = 1, 2 do
          for i = 1, st.n do
            local raw = st.tiles[i].raw
            if not first and raw.cls == me and (n == 2 or like and raw.of == like.key) then first = st.tiles[i].spec end
          end
        end
        Show(first or st.tiles[1].spec)
        if Seen() then painter:Show() end
      end
      st.Look = Look
      -- the row on top: whose layouts are shown
      if words.sets then
        local all = words.sets()
        local n = table.getn(all)
        local bw = floor((full - (n + 1) * GAP) / n / px) * px
        st.sets = {}
        local function Mark()
          for _, b in ipairs(st.sets) do
            local c = b.key == words.now() and W.C.accent or W.C.line
            b:SetBackdropBorderColor(c[1], c[2], c[3], 1)
          end
        end
        for i, one in ipairs(all) do
          local b = CreateFrame("Button", nil, wide)
          st.sets[i] = b
          b.key = one.key
          W.Flat(b, W.C.card, 1, W.C.line)
          b:SetWidth(bw)
          b:SetHeight(P(28))
          b:SetPoint("TOPLEFT", wide, "TOPLEFT", GAP + (i - 1) * (bw + GAP), -GAP)
          b.name = W.Font(b:CreateFontString(nil, "OVERLAY"), 13, one.r or 1, one.g or .82, one.b or .3)
          b.name:SetPoint("CENTER", b, "CENTER", 0, 0)
          b.name:SetText(one.name)
          W.Hover(b, .06)
          if one.tip then W.Tip(b, one.name, one.tip) end
          b:SetScript("OnClick", function()
            words.pick(this.key)
            list = words.list()
            st.picked, seen = nil, nil
            Fill()
            Mark()
            Look()
          end)
        end
        Mark()
      end
      wide:SetScript("OnShow", Look)
      Look()
    end
    return Build
  end
  O.TABFIRST["UI layouts"] = { "readylayouts", "pvplayouts", "foreverlayouts", "foreverclassic", "classiclayouts", "sharedscreens", "layouts" }
  function FV.AddPage(key, title, words)
    WORDS[key] = words
    O:AddPage("UI layouts", key, title, Page(key))
  end
  O:AddPage("UI layouts", "foreverlayouts", "Forever", Page("FOREVER"))
  O:AddPage("UI layouts", "foreverclassic", "Forever Classic", Page("FOREVERCLASSIC"))
  O:AddPage("UI layouts", "classiclayouts", "Classic", Page("CLASSIC"))
end)
