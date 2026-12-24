-- pfUI Octo: art sets (modules/art.lua, art-options.lua), run by tests\run.lua:
-- the picture names for marks and crests, the defaults, and the Art page.
local ok = octo_ok
local A = pfUI.art
ok(A and A.MarkSheet and A.Crest, "art loaded (pfUI.art)")
if not A then return end
local S = pfUI_config.art
ok(S and S.marks == "pfui" and S.elite == "classic", "art defaults: stock marks, classic crest")
ok(A.MarkSheet("pfui") == nil, "the stock set leaves UpsiUI's sheet alone")
ok(string.find(A.MarkSheet("gloss") or "", "marks\\gloss", 1, true), "glossy marks sheet")
ok(A.MarkSheet("blizzard") == "Interface\\TargetingFrame\\UI-RaidTargetingIcons", "the game's own marks")
ok(A.Crest("classic", "elite") == nil, "classic crest = the old art")
ok(string.find(A.Crest("arachnid_widow", "boss") or "", "crests\\boss\\arachnid_widow", 1, true), "a crest style picture name")
local O = pfUI.octoui and pfUI.octoui.Options
ok(O and O.BUILD and O.BUILD.art, "options page Art registered")
local good, e = pcall(function() O:Page("art") end)
ok(good, "the Art page builds" .. (good and "" or (": " .. tostring(e))))
-- (10 Dec 2026) the old window frames are parked (docs\parked\old-frames), their tab with them
ok(not O.BUILD.artframes, "no Frames tab any more")
-- (6 Dec 2026) the art manager: Overview first in the Art tabs, the Unit frames tab edits a frame's art
do
  local AM = pfUI.artManager
  ok(AM and O.BUILD.artoverview and not O.BUILD.artunits and O.ALIAS.artunits == "ufframes", "the art overview; unit frame art is on the Unit Frames page")
  local first
  for _, s in ipairs(O.octo or {}) do if s[1] == "Art" then first = s[2][1] and s[2][1][1] end end
  ok(first == "stlook", "Window skins is the first Art tab (" .. tostring(first) .. ")")
  local g1, e1 = pcall(function() O:Page("artoverview") end)
  ok(g1, "the Overview page builds" .. (g1 and "" or (": " .. tostring(e1))))
  local g2, e2 = pcall(function() AM.Open("border", "target") end)
  ok(g2, "the Overview opens a frame's painted art" .. (g2 and "" or (": " .. tostring(e2))))
  if AM and AM.TABS then
    ok(table.getn(AM.FAMILIES) >= 8, "eight art families in the inventory")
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
    -- every painted dragon in every colour, after the by-kind ones; a colour tile sets o_dragoncol
    local painted = 0
    for _, d in ipairs(pfUI.ufExtras.DRAGONS) do if d.tex then painted = painted + 1 end end
    local ncol = table.getn(pfUI.ufExtras.DRAGONCOLOURS or {})
    ok(ncol >= 12 and table.getn(AM.TABS.dragon.list()) == 1 + table.getn(pfUI.ufExtras.DRAGONS) + ncol * painted,
      "dragon gallery: Off, each dragon by kind, then each painted dragon in " .. ncol .. " colours")
    AM.TABS.dragon.set(c, "skullking:purple")
    ok(c.o_dragoncol == "purple" and AM.Label("dragon", c) == "Purple Skull King", "a made colour picks too")
    AM.TABS.dragon.set(c, "bonewyrm:boss")
    ok(c.o_elite == "dragon" and c.o_dragon == "bonewyrm" and c.o_dragoncol == "boss"
      and AM.TABS.dragon.get(c) == "bonewyrm:boss" and AM.Label("dragon", c) == "Red Bone Wyrm", "a colour tile picks dragon and colour")
    AM.TABS.dragon.set(c, "bonewyrm")
    ok(c.o_dragoncol == "" and AM.TABS.dragon.get(c) == "bonewyrm", "the by-kind tile clears the colour")
    for _, e in ipairs(AM.TABS.dragon.list()) do
      if e.col then
        local f = io.open(octo_dir .. "/img/dragons/" .. e.dragon.key .. "-" .. e.col .. ".tga", "rb")
        if f then f:close() else ok(false, "dragon picture exists: " .. e.key) end
      end
    end
    AM.TABS.dragon.set(c, "")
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
    c.o_border = s and s.key or ""
    c.o_borderflip = "1"
    ok(pfUI.ufOcto.cur == "target" and pfUI.ufOcto.sec == "art" and AM.tab == "border", "...on that frame, at its borders")
    -- (22 Dec 2026, Lurtzimus: "Not enough memory") only the pictures in view are loaded
    do
      local function Loaded() local l = 0 for _, set in pairs(AM.tiles) do for _, b in pairs(set) do if b.loaded then l = l + 1 end end end return l end
      AM.tab = "dragon"
      AM.Refresh()
      local all = 0
      for _ in pairs(AM.tiles.dragon) do all = all + 1 end
      local first = Loaded()
      ok(all > 90 and first > 0 and first < 60, "dragons: " .. first .. " of " .. all .. " pictures loaded")
      local g, get = AM.galleryScroll, AM.galleryScroll.GetVerticalScroll
      g.GetVerticalScroll = function() return 600 end
      AM.InView()
      ok(Loaded() > 0 and Loaded() < 60, "scrolled down: the ones in view, the others let go (" .. Loaded() .. ")")
      g.GetVerticalScroll = get
      g:GetScript("OnHide")()
      ok(Loaded() == 0, "gallery closed: none kept")
      AM.tab = "border"
      AM.Refresh()
      ok(Loaded() > 0 and Loaded() <= table.getn(AM.TABS.border.list()), "another tab: only its own (" .. Loaded() .. ")")
    end
    local g6, e6 = pcall(pfUI.ufOcto.Apply, "target")
    ok(g6, "the preview paints with art on" .. (g6 and "" or (": " .. tostring(e6))))
    c.o_borderflip = "0"
    for _, k in ipairs(AM.KEYS) do c[k] = keep[k] end
    c.o_elite = keepElite
    pfUI.ufOcto.Pick("player")
    pfUI.ufOcto.SetSection("looks")
  end
end
ok(not (pfUI.charart or pfUI.talentart or pfUI.profart or pfUI.spellart or pfUI.friendart), "no old window frame runs")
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
