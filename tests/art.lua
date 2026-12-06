-- pfUI Octo: art sets (modules/art.lua, art-options.lua), run by tests\run.lua:
-- the picture names for marks and crests, the defaults, and the Art page.
local ok = octo_ok
local A = pfUI.art
ok(A and A.MarkSheet and A.Crest, "art loaded (pfUI.art)")
if not A then return end
local S = pfUI_config.art
ok(S and S.marks == "pfui" and S.elite == "classic", "art defaults: stock marks, classic crest")
ok(A.MarkSheet("pfui") == nil, "the stock set leaves pfUI's sheet alone")
ok(string.find(A.MarkSheet("gloss") or "", "marks\\gloss", 1, true), "glossy marks sheet")
ok(A.MarkSheet("blizzard") == "Interface\\TargetingFrame\\UI-RaidTargetingIcons", "the game's own marks")
ok(A.Crest("classic", "elite") == nil, "classic crest = the old art")
ok(string.find(A.Crest("arachnid_widow", "boss") or "", "crests\\boss\\arachnid_widow", 1, true), "a crest style picture name")
local O = pfUI.octoui and pfUI.octoui.Options
ok(O and O.BUILD and O.BUILD.art, "options page Art registered")
local good, e = pcall(function() O:Page("art") end)
ok(good, "the Art page builds" .. (good and "" or (": " .. tostring(e))))
-- (6 Dec 2026) Art > Frames: the picture frames, on for every install, their pictures there
ok(O.BUILD.artframes, "options page Frames (artframes) registered")
local fgood, fe = pcall(function() O:Page("artframes") end)
ok(fgood, "the Frames page builds" .. (fgood and "" or (": " .. tostring(fe))))
-- (6 Dec 2026) the art manager: Overview first in the Art tabs, the Unit frames tab edits a frame's art
do
  local AM = pfUI.artManager
  ok(AM and O.BUILD.artoverview and O.BUILD.artunits, "art manager pages registered")
  local first
  for _, s in ipairs(O.octo or {}) do if s[1] == "Art" then first = s[2][1] and s[2][1][1] end end
  ok(first == "artoverview", "Overview is the first Art tab (" .. tostring(first) .. ")")
  local g1, e1 = pcall(function() O:Page("artoverview") end)
  ok(g1, "the Overview page builds" .. (g1 and "" or (": " .. tostring(e1))))
  local g2, e2 = pcall(function() O:Page("artunits") end)
  ok(g2, "the Unit frames art page builds" .. (g2 and "" or (": " .. tostring(e2))))
  if AM and AM.TABS then
    ok(table.getn(AM.FAMILIES) >= 9, "nine art families in the inventory")
    for _, f in ipairs(AM.FAMILIES) do
      local good3, n = pcall(f.count)
      ok(good3 and type(n) == "number", "family " .. f.key .. " counts")
      local good4 = pcall(f.using)
      local good5, pics = pcall(f.pics)
      ok(good4 and good5 and type(pics) == "table", "family " .. f.key .. " shows")
    end
    -- a click sets the frame's own setting; dragons switch the badge
    local c = pfUI_config.unitframes.target
    local keep = {}
    for _, k in ipairs(AM.KEYS) do keep[k] = c[k] end
    local keepElite = c.o_elite
    AM.TABS.hpfill.set(c, "13")
    AM.TABS.pwframe.set(c, "void")
    ok(c.o_hpfill == "13" and c.o_pwframe == "void", "gallery picks set the frame's bar art")
    ok(AM.Label("hpfill", c) == "Lava" and AM.Label("pwframe", c) == "Void crystals", "the table names them")
    AM.TABS.dragon.set(c, "overlay")
    ok(c.o_elite == "dragon" and c.o_dragon == "overlay", "a dragon pick turns the badge to Dragon")
    AM.TABS.dragon.set(c, "")
    ok(c.o_elite == "graphic", "Off goes back to the crest")
    ok(table.getn(AM.TABS.hpframe.list()) == 34 and table.getn(AM.TABS.pwframe.list()) == 34
      and table.getn(AM.TABS.hpfill.list()) == 33, "galleries list every picture")
    -- the border mirror: same slice widths in the opposite order, the picture read right to left
    local X = pfUI.ufExtras
    local s = X and X.BORDERS and X.BORDERS[1]
    if s then
      local a = X.BorderSlices(s, 200, 40)
      local m = X.BorderSlices(X.MirrorStyle(s), 200, 40)
      local same = table.getn(a) == table.getn(m)
      for i = 1, table.getn(a) do
        if math.abs(a[i][2] - m[table.getn(m) + 1 - i][2]) > .01 then same = false end
      end
      ok(same, "a mirrored border has the same slices in the opposite order")
      ok(math.abs((a[1][1]) - (200 - (m[table.getn(m)][1] + m[table.getn(m)][2]))) < .01, "and its overhang on the other side")
    end
    ok(pfUI_config.unitframes.player.o_borderflip == "0", "border mirror off by default, per frame")
    AM.unit = "target"
    c.o_border = s and s.key or ""
    c.o_borderflip = "1"
    if AM.PaintPreview then
      local g6, e6 = pcall(AM.PaintPreview)
      ok(g6, "the preview paints with art on" .. (g6 and "" or (": " .. tostring(e6))))
    end
    c.o_borderflip = "0"
    for _, k in ipairs(AM.KEYS) do c[k] = keep[k] end
    c.o_elite = keepElite
    AM.unit = "player"
  end
end
ok(S.optframe == "1" and pfUI_config.charframe.talentart == "1" and pfUI_config.charframe.charart == "1"
  and pfUI_config.charframe.profart == "1", "picture frames on by default")
ok(pfUI.charart and pfUI.charart.Paint and pfUI.talentart and pfUI.talentart.Paint and pfUI.profart and pfUI.profart.Paint,
  "frame modules loaded")
-- the profession frame makes the window taller (its opening's height) and hands the buttons to the frame's bar
do
  local PA, PO = pfUI.profart, pfUI.professionsOcto
  if PA and PO then
    local h, framed = PO.Height()
    ok(framed and h == PA.TOP + PA.BH, "profession window inside the frame is " .. tostring(h) .. " tall")
    pfUI_config.charframe.profart = "0"
    h, framed = PO.Height()
    ok(not framed and h == 490, "and 490 without it")
    pfUI_config.charframe.profart = "1"
    local A = PA.ART
    local sx, sy = PA.W / (A.r - A.l), PA.BH / (A.b - A.t)
    ok(sy / sx > .85 and sy / sx < 1.05, "the profession picture is squashed little: " .. string.format("%.2f", sy / sx))
  end
end
-- the spellbook frame: on by default, its opening the backdrop below the header, little stretch, all 8 side slots
do
  local SA = pfUI.spellart
  ok(SA and SA.Paint and pfUI_config.charframe.spellart == "1", "spellbook frame loaded and on by default")
  if SA then
    local A = SA.ART
    local sx, sy = SA.BW / (A.r - A.l), (SA.BH - SA.TOP) / (A.b - A.t)
    ok(sy / sx > .9 and sy / sx < 1.15, "the spellbook picture is stretched little: " .. string.format("%.2f", sy / sx))
    ok(A.slots == 8 and A.slot and A.slot.step > 0, "a slot for every side tab")
    local good, e = pcall(SA.Paint)
    ok(good, "spellbook frame paints" .. (good and "" or (": " .. tostring(e))))
  end
end
-- the friends list frame: on by default, one scale both ways (no stretch), every painted spot inside the picture,
-- paints with the friends list up and with it switched off
do
  local FA = pfUI.friendart
  ok(FA and FA.Paint and pfUI_config.charframe.friendart == "1", "friends list frame loaded and on by default")
  if FA then
    local A = FA.ART
    ok(math.abs(FA.Scale() * (A.r - A.l) - FA.W) < .01, "the friends opening is " .. FA.W .. " wide")
    local inside = true
    for _, k in ipairs({ "addfriend", "sendmsg", "removefr", "invite", "tabfriends", "tabignore", "btfriends", "btwho",
        "btguild", "btraid", "close" }) do
      local s = A[k]
      if not s or s[1] < 0 or s[2] < 0 or s[3] > A.w or s[4] > A.h or s[3] <= s[1] or s[4] <= s[2] then inside = false end
    end
    ok(inside, "every painted friends spot lies inside the picture")
    local oh = (A.b - A.t) * FA.Scale() - 2 * FA.PAD
    ok(oh / (FRIENDS_TO_DISPLAY or 10) >= 28, "friend rows fill the opening: " .. string.format("%.1f", oh / 10))
    local gb, eb = pcall(function() FA.Build() FA.Layout() FA.Texts("ignore") end)
    ok(gb and FA.art, "friends frame builds and lays out" .. (gb and "" or (": " .. tostring(eb))))
    local keep = FA.View
    FA.View = function() return "friends" end
    local good, e = pcall(FA.Paint)
    ok(good, "friends frame paints" .. (good and "" or (": " .. tostring(e))))
    FA.View = function() return "ignore" end
    good, e = pcall(FA.Paint)
    ok(good, "friends frame paints the ignore list" .. (good and "" or (": " .. tostring(e))))
    pfUI_config.charframe.friendart = "0"
    good, e = pcall(FA.Paint)
    ok(good, "friends frame switches off" .. (good and "" or (": " .. tostring(e))))
    pfUI_config.charframe.friendart = "1"
    FA.View = keep
  end
end
for _, n in ipairs({ "window-frame", "talentframe", "talenttab", "charframe", "chartab", "charglow", "profframe", "profbutton",
    "spellframe", "spelltab", "spellslot", "friendframe", "friendbutton", "friendtab-on", "friendtab-off" }) do
  local f = io.open(octo_dir .. "/img/octo/" .. n .. ".tga", "rb")
  if f then f:close() end
  ok(f ~= nil, "frame picture exists: " .. n)
end
-- the files the sets name exist
local function exists(path)
  local rel = string.gsub(string.gsub(path, "Interface\\AddOns\\pfUI\\", ""), "\\", "/")
  local f = io.open(octo_dir .. "/" .. rel .. ".tga", "rb")
  if f then f:close() end
  return f ~= nil
end
for _, m in ipairs(A.MARKS) do
  if m.tex and string.find(m.tex, "AddOns", 1, true) then ok(exists(m.tex), "picture exists: " .. m.key) end
end
for _, s in ipairs(A.ELITE) do
  if s.key ~= "classic" then
    for _, t in ipairs(A.TIERS) do
      local p = A.Crest(s.key, "elite", t.key)
      if not exists(p) then ok(false, "crest exists: " .. s.key .. " " .. t.key) end
    end
  end
end

-- (6 Dec 2026) the painted crests: 80 in 5 colours, a colour per unit kind, old keys fall back
ok(table.getn(A.ELITE) == 89 and table.getn(A.TIERS) == 5, "80 coloured crests + 8 painted sets + classic, 5 pieces each")
local _, w, h = A.Crest("arachnid_widow", "elite")
ok(w == 32 and h == 32, "crests are square")
ok(string.find(A.Crest("arachnid_widow", "rareelite"), "crests\\mythic\\arachnid_widow", 1, true)
  and string.find(A.Crest("arachnid_widow", "worldboss"), "crests\\boss\\", 1, true)
  and string.find(A.Crest("arachnid_widow", "rare"), "crests\\rare\\", 1, true), "each kind its default colour")
S.tier_boss = "void"
ok(string.find(A.Crest("arachnid_widow", "worldboss"), "crests\\void\\", 1, true), "a kind takes the picked colour")
S.tier_boss = ""
ok(string.find(A.Crest("wings", "elite") or "", "crests\\elite\\pfui_octo_classic", 1, true)
  and string.find(A.Crest("gi-lorc-wyvern", "elite") or "", "pfui_octo_classic", 1, true), "an old crest key shows the classic crest")
ok(table.getn(pfUI.artMarkSets or {}) == 27 and A.MarkSheet("waxseals") and A.MarkSheet("moltencore") and A.MarkSheet("relics"), "27 painted mark sets, every one on a tab")
ok(A.MarkSheet("emblems") and A.MarkSheet("fantasy"), "two game-icons raid mark sets")
-- (6 Dec 2026) nameplates can show our crest, each kind its own piece; classic falls back to a crest
do
  local P = pfUI.plates
  if P and P.MarkArt then
    S.elite = "gemstar"
    ok(string.find(P.MarkArt("crest", "worldboss") or "", "crests\\boss\\gemstar", 1, true)
      and string.find(P.MarkArt("crest", "rare") or "", "crests\\rare\\gemstar", 1, true), "plate mark \"Our crest\" per kind")
    S.elite = "classic"
    ok(P.MarkArt("crest", "elite") ~= nil, "plate crest with classic picked still shows a crest")
    local was = {}
    for _, k in ipairs({ "markelite", "markrare", "markrareelite", "markboss" }) do was[k] = pfUI_config.plates[k] end
    ok(P.UseCrestSet, "plates offer the crest set")
    if P.UseCrestSet then
      P.UseCrestSet("dragonkin")
      ok(S.elite == "dragonkin" and pfUI_config.plates.markelite == "crest" and pfUI_config.plates.markboss == "crest"
        and pfUI_config.plates.markrare == "crest" and pfUI_config.plates.markrareelite == "crest", "picking a crest set puts it on all four marks")
    end
    for k, v in pairs(was) do pfUI_config.plates[k] = v end
    S.elite = "classic"
    local pg, pe = pcall(function() O:Page("npquest") end)
    ok(pg, "the nameplate Extras page builds with the crest set menu" .. (pg and "" or (": " .. tostring(pe))))
  end
end
ok(string.find(A.Crest("gemstar", "worldboss") or "", "crests\\boss\\gemstar", 1, true)
  and string.find(A.Crest("gemstar", "rareelite") or "", "crests\\mythic\\gemstar", 1, true)
  and A.PIECES.gemstar.elite == "Ruby Sunburst" and A.PIECES.gemstar.boss == "Blood Thorn", "a painted set: one piece per kind, named")
for _, pick in ipairs({ "arachnid_widow", "gi-lorc-wyvern", "beastlords" }) do
  S.elite = pick
  S.marks = "cyberhud"
  good, e = pcall(function() O:Page("art") O:Rebuild("art") end)
  ok(good, "the Art page builds with " .. pick .. " picked" .. (good and "" or (": " .. tostring(e))))
end
S.elite, S.marks = "classic", "pfui"

-- gryphon pictures brought by other add-ons (pfUI-CustomMedia) join the Gryphons page's list
do
  local GR = pfUI.gryphons
  ok(GR and GR.MergeTextures, "gryphons can take other add-ons' pictures")
  if GR then
    local n = table.getn(GR.art)
    GR.textures["Custom Phoenix"] = "Interface\\AddOns\\pfUI-CustomMedia\\gryphons\\phoenix"
    ok(GR.MergeTextures() == 1 and table.getn(GR.art) == n + 1 and GR.Art("Custom Phoenix") and GR.Art("Custom Phoenix").coords, "a new picture is added once")
    ok(GR.MergeTextures() == 0, "and not twice")
    GR.textures["Custom Phoenix"] = nil
    table.remove(GR.art, table.getn(GR.art))
  end
end

-- (6 Dec 2026) painted bar outlines and fills: every picture there, off by default, and a frame takes them and lets go
do
  local UO = pfUI.ufExtras
  ok(UO and UO.BarArt and UO.BARFRAMES and UO.BARFILLS, "bar art loaded")
  if UO and UO.BARFRAMES then
    local missing = {}
    for _, kind in ipairs({ "hp", "pw" }) do
      for _, s in ipairs({ "gold", "steel", "frost", "lava" }) do
        local m = UO.BARFRAMES[kind][s]
        local f = io.open(octo_dir .. "/img/bars/frame-" .. kind .. "-" .. s .. ".tga", "rb")
        if f then f:close() else table.insert(missing, kind .. "-" .. s) end
        if not (m and m.l > 0 and m.r < m.w and m.t > 0 and m.b < m.h) then table.insert(missing, "opening " .. kind .. "-" .. s) end
      end
    end
    for n = 1, 32 do
      local f = io.open(octo_dir .. "/img/bars/fill-" .. n .. ".tga", "rb")
      if f then f:close() else table.insert(missing, "fill-" .. n) end
    end
    -- every power outline in the menu has its picture and an opening inside it; every drained panel is there
    for _, e in ipairs(UO.PWSTYLES or {}) do
      local m = UO.BARFRAMES.pw[e.key]
      if e.key ~= "none" then
        local f = m and io.open(octo_dir .. "/img/bars/" .. (m.tex or ("frame-pw-" .. e.key)) .. ".tga", "rb")
        if f then f:close() else table.insert(missing, "pw outline " .. e.key) end
        if not (m and m.l > 0 and m.r < m.w and m.t > 0 and m.b < m.h) then table.insert(missing, "opening pw-" .. e.key) end
      end
    end
    for _, d in pairs(UO.DRAINED or {}) do
      if d ~= "" then
        local f = io.open(octo_dir .. "/img/bars/" .. d .. ".tga", "rb")
        if f then f:close() else table.insert(missing, d) end
      end
    end
    local function BarPic(t) local f = io.open(octo_dir .. "/img/bars/" .. t .. ".tga", "rb") if f then f:close() return true end end
    ok(table.getn(UO.PWSTYLES or {}) == 34 and table.getn(UO.BARSTYLES or {}) == 34 and table.getn(UO.BARFILLS) == 33, "33 outlines on each bar and 32 fills in the menus")
    for _, e in ipairs(UO.BARSTYLES) do
      if e.key ~= "none" then ok(UO.BARFRAMES.hp[e.key] and e.tex and BarPic(e.tex), "health outline " .. e.key .. " has its picture") end
    end
    for _, e in ipairs(UO.PWSTYLES) do
      if e.key ~= "none" then ok(UO.BARFRAMES.pw[e.key] and e.tex and BarPic(e.tex), "power outline " .. e.key .. " has its picture") end
    end
    ok(table.getn(missing) == 0, "bar art pictures and openings" .. (table.getn(missing) > 0 and (": " .. table.concat(missing, ", ")) or ""))
    ok(pfUI_config.unitframes.player.o_hpframe == "none" and pfUI_config.unitframes.player.o_hpfill == "none", "bar art off by default")
    local fr = pfUI.uf and pfUI.uf.frames and pfUI.uf.frames[1]
    if fr and fr.config then
      local c = fr.config
      c.o_hpframe, c.o_hpfill, c.o_pwframe, c.o_pwfill = "frost", "9", "gold", "1"
      local good, e = pcall(UO.BarArt, fr)
      ok(good and fr.hp.bar.octoCrop, "a frame takes the bar art" .. (good and "" or (": " .. tostring(e))))
      c.o_hpframe, c.o_hpfill, c.o_pwframe, c.o_pwfill = "none", "none", "none", "none"
      good, e = pcall(UO.BarArt, fr)
      ok(good and not fr.hp.bar.octoCrop, "and lets it go" .. (good and "" or (": " .. tostring(e))))
    end
  end
end
