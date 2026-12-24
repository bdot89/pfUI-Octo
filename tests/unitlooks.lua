-- pfUI Octo: clean unit frame looks (modules/unitframes-clean.lua, unitframes-looks.lua), run by tests\run.lua
local ok = octo_ok
local CL, LK, UF = pfUI.ufClean, pfUI.ufLooks, pfUI.ufOcto
ok(CL and LK and UF, "clean looks loaded")
if not CL or not LK then return end
local U = pfUI_config.unitframes
local function Keep()
  local s = {}
  for k, v in pairs(U) do if type(v) == "table" then s[k] = {} for a, b in pairs(v) do s[k][a] = b end else s[k] = v end end
  return s
end
local function Same(a, b)
  for k, v in pairs(a) do
    if type(v) == "table" then for x, y in pairs(v) do if b[k][x] ~= y then return false, k .. "." .. x end end
    elseif b[k] ~= v then return false, k end
  end
  return true
end
local before = Keep()
ok(U.player.o_clean == "", "default: no clean look")

-- every look x portrait side x frame lays out with room for its bars
local made = 0
for _, s in ipairs(CL.STYLES) do
  for _, side in ipairs({ "off", "left", "right", "bar" }) do
    for _, u in ipairs({ "player", "target", "raid", "ptarget", "pet" }) do
      local f = LK.Sample(UIParent)
      for k, v in pairs(U[u]) do f.config[k] = v end
      f.config.o_clean, f.config.portrait = s.key, side
      local good, e = pcall(CL.Lay, f)
      if not good then ok(false, s.key .. " " .. side .. " " .. u .. ": " .. tostring(e)) end
      if s.key ~= "" and f.octoCleanOn then
        made = made + 1
        if not (f.octoBarW and f.octoBarW > 10) then ok(false, "bar width " .. s.key .. side .. u) end
      end
    end
  end
end
ok(made >= 128, "every look lays out on every kind of frame (" .. made .. ")")

-- the 3D portrait: every plate piece lies on a frame under the model (a black square in game, 10 Dec 2026)
do
  for _, s in ipairs(CL.STYLES) do
    if s.key ~= "" then
      local f = LK.Sample(UIParent)
      for k, v in pairs(U.player) do f.config[k] = v end
      f.portrait:SetFrameLevel(3)
      f.portrait.model = CreateFrame("PlayerModel", nil, f.portrait)
      f.portrait.model:SetFrameLevel(1)
      f.config.o_clean, f.config.portrait = s.key, "left"
      CL.Lay(f)
      local bad
      for n, t in pairs(f.octoC) do
        if string.find(n, "^pt") and not string.find(n, "^ptc") and t._parent ~= f.octoPtBack then bad = n end
      end
      ok(not bad and f.octoPtBack:GetFrameLevel() < f.portrait.model:GetFrameLevel(), s.key .. ": the plate lies under the 3D model " .. tostring(bad or ""))
    end
  end
end

-- back to pfUI's own: its boxes come back, ours go
do
  local f = LK.Sample(UIParent)
  for k, v in pairs(U.player) do f.config[k] = v end
  f.hp.backdrop, f.power.backdrop = CreateFrame("Frame", nil, f.hp), CreateFrame("Frame", nil, f.power)
  f.config.o_clean, f.config.portrait = "inset", "left"
  CL.Lay(f)
  ok(not f.hp.backdrop:IsShown() and f.power:GetFrameLevel() > f.hp.bar:GetFrameLevel(), "inset: UpsiUI's box away, power over health")
  f.config.o_clean = ""
  CL.Lay(f)
  local left = 0
  for _, t in pairs(f.octoC) do if t:IsShown() then left = left + 1 end end
  ok(f.hp.backdrop:IsShown() and left == 0 and f.power:GetFrameLevel() <= f.hp.bar:GetFrameLevel(), "standard again: nothing of the look is left")
  f.config.o_clean, f.config.o_bz = "card", "1"
  CL.Lay(f)
  ok(not f.octoCleanOn, "Blizzard's ring and a look do not mix")
end

-- picking, art off, reset, undo
U.player.o_hpfill, U.player.o_border, U.player.width, U.player.txthpright = "26", "gold", "311", "healthperc"
U.player.o_elite, U.target.o_hpfill = "dragon", "3"
local art = Keep()
CL.Pick({ "player" }, "slim")
ok(U.player.o_clean == "slim" and U.player.o_hpfill == "none" and U.player.o_border == "" and U.player.o_elite ~= "dragon", "a look takes the painted art off")
ok(U.player.width == "311" and U.player.txthpright == "healthperc" and U.target.o_hpfill == "3", "...and keeps sizes, texts and other frames")
CL.Portrait({ "player", "target" }, "out")
ok(U.player.portrait == "left" and U.target.portrait == "right", "portrait beside the bars: mirrored")
CL.Picture({ "player" }, "class")
ok(CL.PictureOf("player") == "class", "class icon")
U.always2dportrait = "1"
CL.Picture({ "player" }, "3d")
ok(CL.PictureOf("player") == "3d" and CL.PictureOf("target") == "2d", "3D on one frame keeps the others flat")
CL.Undo() U.always2dportrait = art.always2dportrait
for _, e in ipairs(CL.COLOURS) do
  CL.Colour({ "player" }, e.key)
  ok(CL.ColourOf("player") == e.key, "colour " .. e.key)
end
for i = 1, 3 do CL.Undo() end
for i = 1, 3 do CL.Undo() end
local same, where = Same(art, U)
ok(same, "undo goes all the way back (" .. tostring(where) .. ")")
ok(not CL.Undo(), "nothing more to undo")
U.player.clickcast, U.player.visible = "77", "0"
CL.Reset({ "player" }, UF.KeepOnReset)
ok(U.player.width == "225" and U.player.o_hpfill == "none" and U.player.o_border == "" and U.player.o_clean == "", "reset: a standard frame")
ok(U.player.clickcast == "77" and U.player.visible == "0" and U.target.o_hpfill == "3", "...click casting, shown or not, other frames stay")
CL.Undo()
ok(U.player.width == "311" and U.player.o_hpfill == "26", "reset can be undone")

-- one page (10 Dec 2026): looks, painted art and every setting on Unit Frames > Frames
local O = pfUI.octoui.Options
local AM = pfUI.artManager
pfUI.gui:Show()
for _, old in ipairs({ "uflooks", "artunits" }) do
  O:Select("o:ufclick")
  O:Open(old)
  ok(O.current == "o:ufframes", "a link to the old " .. old .. " page opens the one page")
end
UF.Pick("player")
UF.linked = {}
UF.SetSection("looks")
ok(table.getn(LK.tiles or {}) == table.getn(CL.STYLES), "a tile per look")
for i, b in ipairs(LK.tiles or {}) do
  _G.this = b
  local g2, e2 = pcall(b:GetScript("OnClick"))
  ok(g2 and U.player.o_clean == CL.STYLES[i].key, "click on " .. CL.STYLES[i].label .. (g2 and "" or ": " .. tostring(e2)))
end
ok(U.target.o_clean == "" and U.raid.o_clean == "", "only the picked frame takes a look")
do
  local all
  for _, c in ipairs(UF.togetherChips) do if c.key == "all" then all = c end end
  _G.this = all
  all:GetScript("OnClick")()
  ok(UF.AllLinked() and table.getn(UF.Picked()) == 12, "Also change: All lights every frame")
  _G.this = LK.tiles[2]
  LK.tiles[2]:GetScript("OnClick")()
  ok(U.raid.o_clean == "split" and U.pet.o_clean == "split", "...and every frame takes the look")
  -- a picture in the gallery goes to the lit frames too
  UF.SetSection("art")
  AM.tab = "hpfill"
  AM.Refresh()
  _G.this = AM.tiles.hpfill["13"]
  _G.this:GetScript("OnClick")()
  ok(U.player.o_hpfill == "13" and U.raid.o_hpfill == "13", "a painted fill goes to the lit frames too")
  _G.this = all
  all:GetScript("OnClick")()
  ok(not next(UF.linked), "All again: only the picked frame")
end
-- no option is on the page twice, and none got lost: every setting the three old pages had is on it
do
  local seen, twice = {}, {}
  local p = O.pages.ufframes
  for _, s in ipairs(UF.SECTIONS) do
    for _, t in ipairs(s[4]) do if seen[t] then table.insert(twice, t) end seen[t] = true end
  end
  ok(table.getn(twice) == 0, "no card twice " .. table.concat(twice, ", "))
  local src = ""
  for _, n in ipairs({ "unitframes-options", "unitframes-looks", "unitframes-clean", "art-manager" }) do
    local fh = io.open("modules\\" .. n .. ".lua", "rb")
    src = src .. fh:read("*a")
    fh:close()
  end
  local lost = {}
  for k in string.gmatch("visible showtooltip alpha_visible faderange alpha_outrange alpha_offline width height bartexture invert_healthbar "
    .. "verticalbar healcolor overhealperc o_healtext o_healtextsize o_fade o_fadetime o_fadecolor healthcolor powercolor levelcolor "
    .. "classcolor customfont customfont_name customfont_size customfont_style txthpsize txtpowersize pheight pwidth panchor poffx poffy "
    .. "pspace pbartexture o_hpframe o_hpfill o_pwframe o_pwfill portrait portraitwidth portraitheight buffs o_buffx o_buffy buffsize "
    .. "bufflimit buffperrow cooldown_text cooldown_anim cooldown_reverse o_flashexpire o_threatpct o_purge o_bufflist o_buffwhite "
    .. "o_buffblack debuffs o_debuffx o_debuffy debuffsize debufflimit debuffperrow selfdebuff raidicon raidiconalign raidiconsize "
    .. "raidiconoffx raidiconoffy showPVP pvpiconalign pvpiconsize pvpiconoffx pvpiconoffy leadericon looticon happinessicon "
    .. "happinesssize o_happysad o_happyflash o_skin o_grad o_gradstart o_gradend o_flash o_selhl o_hover o_hovercolor o_debuffhl "
    .. "o_curable o_classicon o_classsize o_classport o_status o_elite o_elitepos o_dragon o_dragoncol o_dragonsize o_crest o_border "
    .. "o_borderflip o_bz o_bzlevel o_bzsize o_stance o_stancepos o_stancesize glowaggro glowcombat squareaggro squarecombat squarepos "
    .. "squaresize hitindicator hitindicatorfont hitindicatorsize buff_indicator show_buffs show_hots all_hots show_procs all_procs "
    .. "show_totems indicator_time indicator_stacks indicator_size indicator_spacing indicator_pos debuff_indicator debuff_ind_class "
    .. "debuff_ind_pos debuff_ind_size defcolor custom customcolor customfade customfullhp custombg custombgcolor custompbg "
    .. "custompbgcolor manacolor ragecolor energycolor focuscolor raidlayout raidfill o_growx o_growy raidpadding raidgrouplabel "
    .. "grouplabelxoff grouplabelyoff", "%S+") do
    if not string.find(src, '[".]' .. k .. "[%s\",%)]") then table.insert(lost, k) end
  end
  ok(table.getn(lost) == 0, "every unit frame setting is still there (" .. table.concat(lost, ", ") .. ")")
end
for k, v in pairs(before) do
  if type(v) == "table" then for a in pairs(U[k]) do U[k][a] = v[a] end else U[k] = v end
end
CL.undo = {}
-- pictures of the page (tools\windowshot.html), with PFUI_SHOT set: uf-<section>.js
if Mock and Mock.Shot then
  CL.Pick({ "player" }, "card") CL.Portrait({ "player" }, "out") CL.Picture({ "player" }, "class")
  UF.Pick("player")
  UF.ApplyAll()
  for _, s in ipairs({ "looks", "art", "art2", "bars", "text", "auras", "icons", "frame", "raid", "all" }) do
    if s == "art2" then AM.tab = "crest" elseif s == "art" then AM.tab = "border" end
    UF.SetSection(s == "art2" and "art" or s)
    for _ = 1, 10 do
      Mock.shotTick = Mock.shotTick + 1
      Mock.now = (Mock.now or 0) + .3
      Mock.Run(O.pages.ufframes.body, "OnUpdate", .3)
      for _, col in ipairs(UF.sideCols) do Mock.Run(col.sf, "OnUpdate", .3) end
    end
    for _, c in ipairs(O.pages.ufframes.cards) do if c.card.octoFlash then c.card.octoFlash:Hide() end end
    Mock.Shot("uf-" .. s, pfUI.gui)
  end
  for k, v in pairs(before) do
    if type(v) == "table" then for a in pairs(U[k]) do U[k][a] = v[a] end else U[k] = v end
  end
  CL.undo = {}
end
UF.Pick("player")
UF.SetSection("looks")
