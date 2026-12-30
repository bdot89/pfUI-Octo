-- pfUI Octo: the Christmas skin (modules/xmas-skin.lua, home-options.lua and the header / footer bars in
-- octo-options.lua), run by tests\run.lua: every button does its job, the lights fade slowly, the online count.
local ok = octo_ok
local X = pfUI.xmas
local O = pfUI.octoui and pfUI.octoui.Options
ok(X and X.art and O and O.header and O.quick, "Christmas skin loaded, header and footer bars built")
if not X or not O or not O.header then return end
local gui = pfUI.gui

for _, n in ipairs({ "frame1", "frame2", "frame3", "frame4", "hand-hour", "hand-minute", "bg", "button", "plate", "tick-off", "tick-on", "flake", "glow" }) do
  local f = io.open(octo_dir .. "/img/xmas/" .. n .. ".tga", "rb")
  if f then f:close() end
  ok(f ~= nil, "skin picture exists: " .. n)
end
ok(math.abs((X.MapX(X.R) - X.MapX(X.L)) * X.FS - X.WIDTH) < 1 and math.abs((X.MapY(X.B) - X.MapY(X.T)) * X.FS - X.HEIGHT) < 1,
  "the wide frame's opening is the window")
do
  local good, was = true, -1
  for x = 0, 1024, 4 do local m = X.MapX(x, 300) if m <= was then good = false end was = m end
  was = -1
  for y = 0, 1024, 4 do local m = X.MapY(y) if m <= was then good = false end was = m end
  ok(good, "the wide frame's pieces keep their order")
end

-- buttons: not over each other, inside the picture's bars
local function Row(list, from, to, what)
  local last, good = from, true
  for _, b in ipairs(list) do
    local p = b.points and b.points[1]
    local x = p and p[4] / X.FS or 0
    if x < last - .01 then good = false end
    last = x + b:GetWidth() / X.FS
  end
  ok(good and last <= to, what .. " buttons side by side (end at " .. math.floor(last) .. " of " .. to .. ")")
end
Row(O.headButtons, 270, 814 + X.EX, "header")
-- (none over the crest and its clock in the middle)
do
  local mid, good = (1024 + X.EX) / 2, true
  for _, b in ipairs(O.headButtons) do
    local x = b.points[1][4] / X.FS
    if x < mid + 80 and x + b:GetWidth() / X.FS > mid - 80 then good = false end
  end
  ok(good, "no header button over the clock")
end
Row({ O.reload, O.moveButton, O.addonsButton }, 58, 380, "left footer")
Row({ O.saveButton }, 762 + X.EX, 864 + X.EX, "Save Layout")

local function Click(b) Mock.Run(b, "OnClick") end
local function Section() local g = O.groupOf[O.current] return g and g.name end
gui:Show()
local h = O.headButtons
Click(h[5])
ok(Section() == "Home" and O.pages.home and O.pages.home.frame:IsShown(), "Home opens the Home page")
Click(h[4])
ok(Section() == "Quality of Life", "Quality of Life opens its section (" .. tostring(Section()) .. ")")
Click(h[3])
ok(O.current == "o:stgeneral", "Profiles opens the Profiles card's page (" .. tostring(O.current) .. ")")
Click(O.addonsButton)
ok(Section() == "Add-ons", "Add-ons opens its section (" .. tostring(Section()) .. ")")
Click(h[2])
ok(h[2].menu and h[2].menu:IsShown(), "Keybinds opens its menu")
Click(h[2])
ok(not h[2].menu:IsShown(), "and closes it")
Click(h[1])
ok(h[1].menu and h[1].menu:IsShown(), "Leaderboards & OctoRanks opens its menu")
local kids = { h[1].menu:GetChildren() }
Mock.Run(kids[2], "OnClick")
ok(Section() == "OctoRanks", "OctoRanks from the menu (" .. tostring(Section()) .. ")")
do
  local keep, shown = pfUI.boards, nil
  pfUI.boards = { Show = function(w) shown = w end }
  Mock.Run(kids[1], "OnClick")
  pfUI.boards = keep
  ok(shown == "realm", "Realm Leaderboards from the menu")
  gui:Show()
  local ku, n = pfUI.unlock, 0
  pfUI.unlock = { Show = function() n = n + 1 end }
  Click(O.moveButton)
  pfUI.unlock = ku
  ok(n == 1, "Move Frames starts layout mode")
  local L = pfUI.layouts
  local ks, s = L.SaveCurrent, 0
  L.SaveCurrent = function() s = s + 1 end
  Click(O.saveButton)
  L.SaveCurrent = ks
  ok(s == 1 and O.saveButton.label:GetText() == "Saved!", "Save Layout saves the layout you are in and says so")
end

-- no row for what moved onto the bars
for _, n in ipairs({ "Home", "Quality of Life", "OctoRanks", "Add-ons" }) do
  for _, g in ipairs(O.groups) do if g.name == n then ok(not g.header:IsShown(), n .. " has no sidebar row") end end
end

-- the lights
local lo, hi, step = 1, 0, 0
for i = 0, 200 do
  local a, b = X.Glow(i * .05, 0, X.SPEED.slow), X.Glow((i + 1) * .05, 0, X.SPEED.slow)
  if a < lo then lo = a end
  if a > hi then hi = a end
  if math.abs(a - b) > step then step = math.abs(a - b) end
end
ok(lo < .12 and hi > .97 and step < .06, "lights fade slowly, right down and right up (" .. string.format("%.2f %.2f %.3f", lo, hi, step) .. ")")
ok(math.abs(X.Glow(1, 0, 5) - X.Glow(1, 1, 5)) > .1 or math.abs(X.Glow(1, 0, 5) - X.Glow(1, 2, 5)) > .1, "the groups take turns")
local A = pfUI_config.art
ok(A.xmaslights == "faster" and A.xmascolor == "party", "faster lights in red, green, gold and blue by default")
for _, m in ipairs({ "faster", "steady", "off", "slow" }) do
  A.xmaslights = m
  local good, e = pcall(X.PaintLights)
  if good and m ~= "off" then X.lights.at = nil good, e = pcall(Mock.Run, X.lights, "OnUpdate", .05) end
  ok(good and (X.lights:IsShown() and true or false) == (m ~= "off"), "lights " .. m .. (good and "" or (": " .. tostring(e))))
end

-- players online: the server's answer is read and kept out of the chat, nothing else is
X.wait, X.online = GetTime() + 8, nil
ok(X.Reply("Players online: 1127.") and X.online == 1127 and X.Thousands(X.online) == "1,127", "online count read")
ok(not X.Reply("You have learned a new spell: Frostbolt."), "other system lines stay in the chat")
X.wait = GetTime() - 1
ok(not X.Reply("Players online: 1387. Max online: 1421.") and X.online == 1387, "asked by the player: read, not hidden")
ok(not X.Reply("Bob: how many players online: 5") and X.online == 1387, "somebody else's words are not read")
local clockWas = X.clockAt
ok(not X.Reply("Server Time: Wed, 30.12.2026 15:16:22"), "server time stays in the chat too when the player asked")
local hh, mm = X.ServerTime()
ok(hh == 15 and mm == 16, "the time comes from the server's answer: " .. hh .. ":" .. mm)
X.clockAt[2] = X.clockAt[2] - 9 * 3600
hh = X.ServerTime()
ok(hh == 0, "it runs on, past midnight")
X.wait = GetTime() + 8
ok(X.Reply("Server Time: Wed, 30.12.2026 15:16:22"), "hidden when we asked")
X.wait, X.clockAt = nil, clockWas

-- (24 Dec 2026) the UpsiUI skin: its emblem is a picture of its own, only on that skin, its side points on the top gold line
do
  local st = pfUI.octoui.Store()
  local was = st.skin
  st.skin = "upsi" X.Restyle()
  ok(X.Skin() == "upsi" and X.emblem and X.emblem:IsShown() and X.SKIN_ORDER[1] == "upsi", "UpsiUI skin shows its emblem")
  local e = X.Def().emblem
  ok(math.abs(e[2] - e[3] * 8 / 512 - 84) < .6, "the emblem's side points lie on the window's top line")
  st.skin = "octo" X.Restyle()
  ok(not X.emblem:IsShown(), "no emblem left on another skin")
  st.skin = was X.Restyle()
end
-- PFUI_SHOT=<dir>: pictures of the window (tests\windowshot.lua)
if Mock.Shot then
  -- (21 Dec 2026) PFUI_SHOT_PAGES="abbuttons:glow npgeneral ..." = just these pages (":glow" = that tab of Action bars >
  -- Buttons), else the usual three
  local shots = { { "home", "o:home" }, { "layouts", "o:layouts" }, { "settings", "o:stgeneral" } }
  if os.getenv("PFUI_SHOT_PAGES") then
    shots = {}
    for w in string.gfind(os.getenv("PFUI_SHOT_PAGES"), "%S+") do
      local _, _, key, tab = string.find(w, "^([^:]+):?(.*)$")
      table.insert(shots, { key .. (tab ~= "" and "-" .. tab or ""), "o:" .. key, tab })
    end
  end
  -- (PFUI_SHOT_SIMPLE=1: as in Simple mode, what most people see)
  -- (PFUI_SHOT_LUA=<file>: run first, for a spell book or action buttons in the pictures)
  if os.getenv("PFUI_SHOT_LUA") then dofile(os.getenv("PFUI_SHOT_LUA")) end
  if os.getenv("PFUI_SHOT_SIMPLE") then pfUI.octoui.W.SetSimple(true) end
  -- (22 Dec 2026) PFUI_SHOT_SKIN="octo gothic ...": the first page in each of these skins instead
  if os.getenv("PFUI_SHOT_SKIN") then
    local key = shots[1]
    shots = {}
    for w in string.gfind(os.getenv("PFUI_SHOT_SKIN"), "%S+") do table.insert(shots, { "skin-" .. w, key[2], key[3], w }) end
  end
  -- (PFUI_SHOT_IN=<skin>: all the pages in that skin)
  if os.getenv("PFUI_SHOT_IN") then 
    pfUI.octoui.Store().skin = os.getenv("PFUI_SHOT_IN")
    pfUI.octoui.W.ApplyLive()
    for _, sl in ipairs(X.sliders) do X.KnobLook(sl) end
  end
  for _, s in ipairs(shots) do
    if s[4] then pfUI.octoui.Store().skin = s[4] X.Restyle() end
    O:Select(s[2])
    if s[3] and s[3] ~= "" and pfUI.barsOcto.BSetSection then pfUI.barsOcto.BSetSection(s[3]) end
    -- (the other pages with tabs: UI look, "stlook:glow")
    local tabbed = O.pages[s[2]] or O.pages[string.sub(s[2], 3)]
    if s[3] and s[3] ~= "" and tabbed and tabbed.tabs then O.TabSet(tabbed, s[3]) end
    -- (the cards take their height on the next frames, as in game)
    for _ = 1, 8 do
      Mock.shotTick = Mock.shotTick + 1
      local page = O.pages[s[2]] or O.pages[string.sub(s[2], 3)]
      if page and page.body then Mock.Run(page.body, "OnUpdate", .05) end
    end
    if s[2] == "o:tttips" and pfUI.tooltipOcto.mob then -- (its samples show only on a real screen)
      pfUI.tooltipOcto.mob:GetParent():Show()
      pfUI.tooltipOcto.Draw()
    end
    X.lights.at = nil
    Mock.Run(X.lights, "OnUpdate", .05)
    X.online = 1127
    X.PaintHeader()
    -- (PFUI_SHOT_NEW=1: with the NEW marks and their glow, as someone sees who just updated)
    if os.getenv("PFUI_SHOT_NEW") and pfUI.octonew.Paint then
      local st = pfUI.octonew.Store()
      st.seen, st.tab, st.hdr, st.off = {}, {}, {}, nil
      pfUI.octonew.Paint()
      for g in pairs(pfUI.glow.lit) do
        local p = g.frame:GetParent()
        if p.GetRight and p:GetRight() and p:GetLeft() then
          g.frame:SetWidth(p:GetRight() - p:GetLeft()) g.frame:SetHeight(p:GetTop() - p:GetBottom())
        end
        g:Draw(tonumber(os.getenv("PFUI_SHOT_NEW")) or 1, g.style, g.colour)
      end
    end
    -- (PFUI_SHOT_MENU="Buffs": the right-click menu of that card open over the page; a second word after "/" = that list)
    -- (PFUI_SHOT_FIND="we": that typed in Find a setting)
    local typed = os.getenv("PFUI_SHOT_FIND")
    if typed then
      O:Search(typed)
      for _ = 1, 8 do Mock.shotTick = Mock.shotTick + 1 Mock.Run(O.searchPage.body, "OnUpdate", .05) end
    end
    -- (PFUI_SHOT_AREA="Glow": the right-click menu of the Outgoing combat text area, that list open)
    local area = os.getenv("PFUI_SHOT_AREA")
    if area then
      local W, CT = pfUI.octoui.W, pfUI.sctB.SCT
      CT.AreaMenu({ Refresh = function() end }, "out")
      for _, m in ipairs({ W.tree, W.tree.sub }) do m:SetParent(gui) end
      W.tree:ClearAllPoints()
      W.tree:SetPoint("TOPLEFT", gui, "TOPLEFT", 420, -150)
      for _, r in ipairs(W.tree.rows) do if r.d and r.d.label == area then W.TreeSub(r) end end
    end
    local want = os.getenv("PFUI_SHOT_MENU")
    if want then
      local W = pfUI.octoui.W
      local _, _, card, line = string.find(want, "^([^/]*)/?(.*)$")
      local extra = card == "Buffs" and pfUI.ufOcto and pfUI.ufOcto.Quick and pfUI.ufOcto.Quick("buffs") or nil
      W.PartMenu(string.sub(s[2], 3), card ~= "" and card or nil, { back = function() end, extra = extra })
      for _, m in ipairs({ W.tree, W.tree.sub }) do m:SetParent(gui) end
      W.tree:ClearAllPoints()
      W.tree:SetPoint("TOPLEFT", gui, "TOPLEFT", 420, -150)
      for _, r in ipairs(W.tree.rows) do if line ~= "" and r.d and r.d.label == line then W.TreeSub(r) end end
    end
    Mock.Shot(s[1], gui)
  end
end

-- the watch: where each hand points (the picture's hand tip, .34 up from its middle, found on the turned square)
do
  local function Points(deg)
    local t, c = X.hands[2], nil
    local keep = rawget(t, "SetTexCoord")
    rawset(t, "SetTexCoord", function(_, a, b, d, e, f, g, h, i) c = { a, b, d, e, f, g, h, i } end)
    X.Turn(t, deg)
    rawset(t, "SetTexCoord", keep)
    -- square (u right, v down, 0-1) -> picture: UL + u (UR - UL) + v (LL - UL); solve for picture (.5, .16)
    local ax, ay, bx, by = c[5] - c[1], c[6] - c[2], c[3] - c[1], c[4] - c[2]
    local px, py = .5 - c[1], .16 - c[2]
    local det = ax * by - bx * ay
    local u, v = (px * by - bx * py) / det, (ax * py - px * ay) / det
    return u - .5, v - .5
  end
  local x, y = Points(0)
  ok(math.abs(x) < .01 and y < -.4, "watch: 0 minutes points up")
  x, y = Points(90)
  ok(x > .4 and math.abs(y) < .01, "15 minutes points right")
  x, y = Points(240)
  ok(x < -.3 and y > .2, "40 minutes points down left")
  X.watchAt = nil
  X.PaintHeader()
  ok(X.watchAt ~= nil, "the header sets the hands to the server's time")
end

-- no picture over 512 x 512 goes out (10 Dec 2026): the game unpacks every one into a 512 x 512 buffer without a check
-- (#132 at 004492E5 for .tga, 005A87F1 for .blp) unless ClassicAPI or DucielPerf is loaded
do
  local p = io.popen('dir /s /b "' .. string.gsub(octo_dir, "/", "\\") .. '\\*.tga" "' .. string.gsub(octo_dir, "/", "\\") .. '\\*.blp"')
  local n, big = 0, nil
  for f in p:lines() do
    if not string.find(f, "\\docs\\", 1, true) then
      local h = io.open(f, "rb")
      local s = h and h:read(20)
      if h then h:close() end
      if s and string.len(s) == 20 then
        n = n + 1
        local at = string.find(string.lower(f), "%.tga$") and { 13, 15 } or { 13, 17 }
        local area = 1
        for _, a in ipairs(at) do area = area * (string.byte(s, a) + 256 * string.byte(s, a + 1)) end
        if area > 512 * 512 then big = f end -- (1024 x 64 fits that buffer)
      end
    end
  end
  p:close()
  ok(n > 500, "the pictures were read (" .. n .. ")")
  ok(not big, "no picture is bigger than 512 x 512 (" .. tostring(big) .. ")")
end
