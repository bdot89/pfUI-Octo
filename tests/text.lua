-- pfUI Octo: text engine, Text page and whole pixels (10 Dec 2026), run by tests\run.lua
local ok = octo_ok
local C = pfUI_config
local E, N = pfUI.text, pfUI.pixelsnap
ok(E and N, "text engine and pixelsnap are there")
ok(C.text.all.font == "" and C.text.player.size == "0" and not E.Active(), "nothing is set on a new install")

-- every place has settings, and names land in the right place
do
  local all = true
  for _, p in ipairs(E.PLACES) do if type(C.text[p[1]]) ~= "table" then all = false end end
  ok(all, "every place has its settings")
  for name, want in pairs({ pfPlayer = "player", pfTarget = "target", pfTargetTarget = "others", pfFocus = "others", pfParty1 = "party",
    pfRaid12 = "raid", pfRaidChat = "chat", pfRaidTools = "windows", pfPlayerCastbar = "cast", pfNamePlate3 = "nameplates", pfActionBarMain = "bars",
    pfCooldownFrame = "cooldowns", pfBuffFrame = "buffs", pfMeterDetails = "meters", pfCombatTextContainer = "combat",
    ChatFrame1 = "chat", pfMail = "windows", pfExperienceBar = "panels", pfBag = "bags" }) do
    ok(E.PlaceOf(name) == want, name .. " -> " .. tostring(E.PlaceOf(name)))
  end
  ok(E.PlaceOf("pfConfigGUI") == false and E.PlaceOf("pfUnlock") == false, "options and layout mode are left alone")
  ok(E.PlaceOf("CharacterFrame") == nil, "a game window has no place of its own")
end

-- one text
local FIRA = pfUI_DIR .. "fonts\\FiraSansCondensed-SemiBold.ttf"
do
  local log = {}
  local function Text(parent)
    local t = { font = { "base.ttf", 12, "OUTLINE" }, sh = { 0, 0 }, col = { 0, 0, 0, 1 } }
    function t:SetFont(f, s, fl) self.font = { f, s, fl } log.n = (log.n or 0) + 1 return 1 end
    function t:GetFont() return self.font[1], self.font[2], self.font[3] end
    function t:SetShadowOffset(x, y) self.sh = { x, y } end
    function t:GetShadowOffset() return self.sh[1], self.sh[2] end
    function t:SetShadowColor(r, g, b, a) self.col = { r, g, b, a } end
    function t:GetShadowColor() return unpack(self.col) end
    function t:GetParent() return parent end
    function t:GetObjectType() return "FontString" end
    function t:GetHeight() return self.h or 0 end
    function t:SetHeight(h) self.h = h end
    return t
  end
  local a, b = Text(UIParent), Text(UIParent)
  E.Tag(a, "player") E.Tag(b, "bars")
  ok(a.font[1] == "base.ttf" and a.font[2] == 12 and (log.n or 0) == 0, "nothing set: the text is not touched")
  a:SetFont("mod.ttf", 10, "")
  ok(a.font[1] == "mod.ttf" and a.font[2] == 10, "and its module still sets its font")

  C.text.all.font, C.text.all.style = FIRA, "3d"
  E.Apply()
  ok(a.font[1] == FIRA and b.font[1] == FIRA and a.font[3] == "OUTLINE", "Everything changes both")
  ok(a.sh[1] > 0 and a.sh[2] < 0 and a.col[4] == 1, "3D: a solid side down and right")
  local px = pfUI.api.ScreenPixel(1)
  local n = a.sh[1] / px
  ok(math.abs(n - math.floor(n + .5)) < .001, "the 3D side is whole pixels")
  n = a.font[2] / px
  ok(math.abs(n - math.floor(n + .5)) < .001, "letters are whole pixels high")
  a:SetShadowOffset(0, 0)
  ok(a.sh[1] > 0, "a module cannot switch the 3D side off")
  local f, s = a:GetFont()
  ok(f == "mod.ttf" and s == 10, "GetFont answers with the module's own")
  for _ = 1, 5 do a:SetFont(a:GetFont()) end
  f, s = a:GetFont()
  ok(s == 10, "read and set again never adds up")

  C.text.bars.font, C.text.bars.style, C.text.bars.size = "own", "own", "3"
  E.Apply()
  ok(b.font[1] == "base.ttf" and b.font[2] > 14 and b.sh[1] == 0, "a place on its own: UpsiUI's font, its own size, no 3D")
  ok(a.font[1] == FIRA, "the other one keeps Everything's")
  C.text.bars.style = "pixel"
  E.Apply()
  ok(b.font[3] == "MONOCHROME", "its own style")
  b.h = nil
  local low = Text(UIParent)
  low.h = 12
  C.text.bars.size = "6"
  E.Apply()
  E.Tag(low, "bars")
  ok(low.h > 18, "a box too low for bigger letters grows (else it shows ...)")

  -- (22 Dec 2026, Anasterian) quest and gossip text is black on parchment: your font, never a black edge
  local quest = Text(UIParent)
  quest.font[3] = ""
  E.Tag(quest, "game", E.PAPER.QuestFont)
  ok(E.PAPER.QuestFont and quest.font[1] == FIRA and quest.font[3] == "" and quest.sh[1] == 0, "parchment text: your font, no outline, no 3D side")
  quest:SetFont("mod.ttf", 13, "")
  ok(quest.font[1] == FIRA and quest.font[3] == "", "also when a module sets it again")

  E.Reset()
  ok(quest.font[1] == "mod.ttf", "and Reset gives it back")
  ok(a.font[1] == "mod.ttf" and a.font[2] == 10 and a.sh[1] == 0, "Reset: the module's own font and shadow are back")
  ok(b.font[1] == "base.ttf" and b.font[2] == 12 and low.h == 12 and not E.Active(), "everywhere, boxes too")
end

-- the page
do
  local O = pfUI.octoui.Options
  ok(O.BUILD.sttext, "Text & fonts page")
  O:Open("sttext")
  _G.SlashCmdList["PFTEXT"]()
  ok(pfUI.gui:IsShown(), "/fonts opens it")
  if Mock.Shot and os.getenv("PFUI_SHOT") then
    C.text.all.font, C.text.all.style = FIRA, "3d"
    C.text.raid.size = "2"
    E.Apply()
    O:Refresh()
    local pg = O.pages and O.pages.sttext
    for _ = 1, 4 do if pg and pg.body then Mock.Run(pg.body, "OnUpdate") end end
    Mock.Shot("text", pfUI.gui)
    pfUI.octoui.W.SetOpen(pg.cards[1], false)
    pfUI.octoui.W.SetOpen(pg.cards[2], false)
    C.text.all.font, C.text.all.style, C.text.all.shade = pfUI_DIR .. "custommedia\\fonts\\Cinzel-Bold.ttf", "3dbig", ".35,.1,.02,1"
    E.Apply()
    O:Refresh()
    for _ = 1, 4 do Mock.Run(pg.body, "OnUpdate") end
    Mock.Shot("text2", pfUI.gui)
    E.Reset()
  end
  for _, g in ipairs(E.GALLERY) do
    for _, f in ipairs(g[2]) do
      if not string.find(f[1], "\\") then
        local h = io.open(octo_dir .. string.gsub(string.gsub(E.Path(f[1]), "^Interface\\AddOns\\" .. UpsiUI_Folder, ""), "\\", "/"), "rb")
        ok(h, "font file " .. f[1])
        if h then h:close() end
      end
    end
  end
end

-- whole pixels
do
  local keepP, keepB = pfUI.pixel, pfUI.borders
  local cv = Mock.cvars
  local res, sc, use = cv.gxResolution, cv.uiScale, cv.useUiScale
  local own, pre = C.global.uiscale, C.global.pixelperfect
  local function At(r, v, exact)
    cv.gxResolution, cv.uiScale, cv.useUiScale = r, v, "1"
    C.global.uiscale, C.global.pixelperfect = exact or "", "0"
    pfUI.pixel, pfUI.borders = nil, nil
    return pfUI.api.GetPerfectPixel()
  end
  ok(math.abs(At("1920x1080", ".64") - 768 / 1080 / .64) < 1e-6, "1080p at .64: a pixel is 1.11, not capped at 1")
  ok(math.abs(At("2560x1440", ".64", ".533") - 1) < 1e-6, "1440p at an exact .533: the real scale counts, not the CVar's .64")
  At("2560x1600", ".711111")
  local px = pfUI.realpixel
  local v = pfUI.api.Px("20") / px
  ok(math.abs(v - math.floor(v + .5)) < 1e-6 and math.abs(pfUI.api.Px("20") - 20) <= px / 2 + 1e-6, "Px: whole pixels, nearest size")
  ok(pfUI.api.Px("-1") == -1 and pfUI.api.Px("0") == 0, "Px leaves -1 (as the frame) and 0 alone")
  ok(pfUI.api.Px("0.1") == px, "Px: never less than a pixel")

  local f = { es = pfUI.api.UIScale() * 1.3, bd = { edgeFile = "Interface\\BUTTONS\\WHITE8X8", edgeSize = pfUI.pixel, insets = { left = -px, right = -px, top = -px, bottom = -px } } }
  function f:GetBackdrop() return self.bd end
  function f:SetBackdrop(b) self.bd = b end
  function f:GetEffectiveScale() return self.es end
  function f:GetBackdropColor() return 0, 0, 0, 1 end
  function f:GetBackdropBorderColor() return .2, .2, .2, 1 end
  function f:SetBackdropColor() end
  function f:SetBackdropBorderColor(r) self.er = r end
  pfUI.edges[f] = true
  N.Edge(f)
  ok(math.abs(f.bd.edgeSize - pfUI.api.ScreenPixel(f.es)) < 1e-6 and f.bd.insets.left < 0 and f.er == .2, "a bigger frame's border is one pixel at its own scale, colours kept")
  -- (26 Dec 2026) another add-on's frame that answers every unknown field with a function stopped the whole pass
  f.octoEdge, f.bd.edgeSize = nil, pfUI.pixel
  setmetatable(f, { __index = function() return function() end end })
  ok(pcall(N.Edge, f) and math.abs(f.bd.edgeSize - pfUI.api.ScreenPixel(f.es)) < 1e-6, "a frame whose unknown fields are functions gets its border too")
  f.octoEdge = function() end
  ok(pcall(N.Edge, f), "a function in the place of the border's width is no error")
  pfUI.pixel = function() end
  ok(pcall(N.Edge, f) and type(pfUI.pixel) == "number", "a pixel that is no number is worked out anew")
  pfUI.edges[f] = nil

  local m = { x = 10.3, y = -20.2 }
  function m:GetName() return "pfSnapTest" end
  function m:GetNumPoints() return 1 end
  function m:GetPoint() return "TOPLEFT", UIParent, "TOPLEFT", self.x, self.y end
  function m:GetLeft() return self.x end
  function m:GetTop() return 1000 + self.y end
  function m:GetEffectiveScale() return 1 end
  function m:ClearAllPoints() end
  function m:SetPoint(a, r, rp, x, y) self.x, self.y = x, y self.moved = (self.moved or 0) + 1 end
  N.Place(m)
  N.Place(m)
  local p1 = pfUI.api.ScreenPixel(1)
  local q = m.x / p1
  ok(m.moved == 1 and math.abs(q - math.floor(q + .5)) < 1e-4 and math.abs(m.x - 10.3) < p1, "a moved frame sits on a whole pixel, once")

  cv.gxResolution, cv.uiScale, cv.useUiScale = res, sc, use
  C.global.uiscale, C.global.pixelperfect = own, pre
  pfUI.pixel, pfUI.borders = keepP, keepB
  pfUI.api.GetPerfectPixel()
end
