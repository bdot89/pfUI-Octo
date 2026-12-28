-- (27 Dec 2026, Morlitanan) the gap between the party frames (group.lua Gap), and a mob's nameplate in a battleground
-- (plates.lua): hidden by the filter, back while it is your target. Run by tests\run.lua.
local ok = octo_ok
local G, P = pfUI.uf and pfUI.uf.group, pfUI_config.position
ok(G and G.Gap, "party gap: group:Gap")
if G and G.Gap then
  local oldself, keep = pfUI_config.unitframes.selfingroup, {}
  for i = 0, 4 do keep[i] = P["pfGroup" .. i] end
  pfUI_config.unitframes.selfingroup = "0"
  G:Build()
  local _, border = pfUI.api.GetBorderSize("unitframes")
  for i = 1, 4 do G[i]:SetWidth(200) G[i]:SetHeight(40) end
  local oldsize = pfUI.api.ScreenSize
  pfUI.api.ScreenSize = function() return 1366, 768 end
  local H = 768
  local function At(i, a, x, y) P["pfGroup" .. i] = { anchor = a, xpos = x, ypos = y, parent = "UIParent" } end
  local function Is(i, x, y) local p = P["pfGroup" .. i] return p.xpos == x and p.ypos == y and p.anchor == P.pfGroup1.anchor end
  -- (places are whole numbers, a border need not be one)
  local function h(v) return pfUI.api.round(40 + 2 * border + v) end
  local function w(v) return pfUI.api.round(200 + 2 * border + v) end

  for i = 1, 4 do At(i, "TOPLEFT", 20, -100 - (i - 1) * 75) end
  ok(G:Gap() == pfUI.api.round(75 - 40 - 2 * border), "a column: the gap is measured (" .. G:Gap() .. ")")
  G:Gap(3)
  ok(P.pfGroup1.ypos == -100 and Is(2, 20, -100 - h(3)) and Is(4, 20, -100 - 3 * h(3)) and G:Gap() == 3, "a column: closer, the first one stays")
  G:Gap(0)
  ok(Is(3, 20, -100 - 2 * h(0)) and G:Gap() == 0, "0 = border on border")
  for i = 1, 4 do At(i, "TOPLEFT", 20, -500 + (i - 1) * 75) end
  G:Gap(5)
  ok(Is(2, 20, -500 + h(5)) and Is(4, 20, -500 + 3 * h(5)), "a column that grows up keeps growing up")
  for i = 1, 4 do At(i, "TOPLEFT", 20 + (i - 1) * 260, -100) end
  G:Gap(4)
  ok(Is(2, 20 + w(4), -100) and Is(4, 20 + 3 * w(4), -100) and G:Gap() == 4, "side by side stays side by side")
  At(1, "TOPLEFT", 20, -100) At(2, "TOPLEFT", 300, -100) At(3, "TOPLEFT", 20, -200) At(4, "TOPLEFT", 300, -200)
  G:Gap(6)
  ok(Is(2, 20 + w(6), -100) and Is(3, 20, -100 - h(6)) and Is(4, 20 + w(6), -100 - h(6)), "two by two stays two by two")
  -- moved by hand: the boxes are saved on the corner of their third of the screen
  At(1, "TOPLEFT", 20, -100) At(2, "BOTTOMLEFT", 23, H - 100 - 80 - 40) At(3, "LEFT", 20, H / 2 - 100 - 160 - 20) At(4, "BOTTOMLEFT", 18, H - 100 - 240 - 40)
  G:Gap(2)
  ok(Is(2, 20, -100 - h(2)) and Is(3, 20, -100 - 2 * h(2)) and Is(4, 20, -100 - 3 * h(2)), "frames saved on different corners come into one column")
  P.pfGroup2.scale = 1
  G:Gap(9)
  ok(P.pfGroup2.scale == 1 and G:Gap() == 9, "a frame's own size is kept")
  for i = 0, 4 do P["pfGroup" .. i] = keep[i] end
  pfUI_config.unitframes.selfingroup = oldself
  pfUI.api.ScreenSize = oldsize
  G:UpdateConfig()
end

local PL, NP = pfUI.plates, pfUI.nameplates
if PL and PL.ApplyFilter and NP and NP.OnCreate then
  local oldZone, oldT, oldThis = pfUI.context.Zone, Mock.target, _G.this
  local function Real(guid, name)
    Mock.Enemy(guid, name, "WARRIOR", 5, 5, { npc = true, level = 60, hp = 100 }).near = true
    local game = Mock.Plate(guid)
    local hb = CreateFrame("StatusBar", nil, game)
    CreateFrame("StatusBar", nil, game)
    hb:SetMinMaxValues(0, 100) hb.value = 100 hb:SetStatusBarColor(1, 0, 0, 1)
    local regions = {}
    for _, k in ipairs(pfUI.env.NAMEPLATE_OBJECTORDER) do
      local text = k == "name" or k == "level"
      local o = text and game:CreateFontString(nil, "OVERLAY") or game:CreateTexture(nil, "OVERLAY")
      o.GetObjectType = function() return text and "FontString" or "Texture" end
      o.GetTextColor = function() return 1, 1, 1 end
      if k == "levelicon" or k == "glow" or k == "raidicon" then o.shown = false end
      o.text = k == "name" and name or k == "level" and "60" or nil
      table.insert(regions, o)
    end
    game.GetRegions = function() return unpack(regions) end
    NP.OnCreate(game)
    return game
  end
  -- (earlier tests leave these two empty)
  local E = pfUI.env
  local uci, uch = rawget(E, "UnitCastingInfo"), rawget(E, "UnitChannelInfo")
  E.UnitCastingInfo, E.UnitChannelInfo = function() end, function() end
  local a, b = Real("0xF1300000AA000001", "Stormpike Guard"), Real("0xF1300000AA000002", "Stormpike Ranger")
  local function Draw(target)
    Mock.target = target and "0xF1300000AA000001" or nil
    PL.crowd.target, PL.crowd.sleep = target, nil
    for _ = 1, 40 do
      Mock.now, Mock.clock = Mock.now + .05, Mock.clock + .05
      a.alpha, b.alpha = 1, target and .5 or 1
      _G.this = a NP.OnUpdate(a)
      _G.this = b NP.OnUpdate(b)
    end
  end
  pfUI.context.Zone = function() return "world" end
  Draw() ok(a.nameplate:GetAlpha() == 1, "world: a mob's plate shows")
  pfUI.context.Zone = function() return "bg" end
  Draw() ok(a.nameplate:GetAlpha() == 0 and b.nameplate:GetAlpha() == 0, "battleground: mobs' plates hidden (Enemy NPCs on)")
  Draw(true) ok(a.nameplate:GetAlpha() == 1 and b.nameplate:GetAlpha() == 0, "battleground: the mob you target has its plate")
  Draw() ok(a.nameplate:GetAlpha() == 0, "and loses it again")
  local S = pfUI_config.plates
  local was = S.bg_enemynpc
  S.bg_enemynpc = "0"
  Draw() ok(a.nameplate:GetAlpha() == 1 and b.nameplate:GetAlpha() == 1, "Enemy NPCs off: every mob's plate shows there")
  S.bg_enemynpc = was
  -- (user: "we need it optional") Alterac Valley alone, by its own box
  local zone, rz = "Alterac Valley", _G.GetRealZoneText
  _G.GetRealZoneText = function() return zone end
  ok(S.bg_avmobs == "0", "mobs in Alterac Valley: off until ticked")
  Draw() ok(a.nameplate:GetAlpha() == 0, "Alterac Valley, box off: mobs hidden as before")
  S.bg_avmobs = "1"
  Draw() ok(a.nameplate:GetAlpha() == 1 and b.nameplate:GetAlpha() == 1, "Alterac Valley, box on: mobs show")
  ok(not PL.Filtered(a.nameplate) and S.bg_enemynpc == "1", "and the Enemy NPCs box is untouched")
  zone = "Warsong Gulch"
  Draw() ok(a.nameplate:GetAlpha() == 0, "box on, another battleground: mobs hidden")
  S.bg_avmobs, _G.GetRealZoneText = "0", rz
  pfUI.context.Zone, Mock.target = oldZone, oldT
  _G.this = oldThis
  E.UnitCastingInfo, E.UnitChannelInfo = uci, uch
  a:Hide() b:Hide()
end
