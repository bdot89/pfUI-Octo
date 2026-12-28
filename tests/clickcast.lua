-- pfUI Octo: click casting and Puppeteer (24 Nov 2026, Khijazi), run by tests\run.lua.
-- "Left-click spells also target", and SuperCleveRoidMacros keeping Puppeteer's mouseover.
local ok = octo_ok
local UF = pfUI.uf
ok(UF and UF.ClickAction, "pfUI.uf:ClickAction")
ok(pfUI_config.unitframes.clickcasttarget == "0", "default: a left-click spell leaves your target alone")
if not (UF and UF.ClickAction) then return end

local env = getfenv(UF.ClickAction)
local names = { "CastSpellByName", "TargetUnit", "TargetLastTarget", "UnitIsUnit", "SpellIsTargeting", "CursorHasItem",
  "IsAltKeyDown", "IsControlKeyDown", "IsShiftKeyDown", "superwow_active", "RunMacroText" }
local keepG, keepE = {}, {}
for _, k in ipairs(names) do keepG[k] = rawget(_G, k) keepE[k] = env ~= _G and rawget(env, k) or nil end
local log, target = {}, "party2"
local stubs = {
  CastSpellByName = function(s, u) table.insert(log, "cast " .. s .. (u and (" on " .. u) or "")) end,
  TargetUnit = function(u) target = u table.insert(log, "target " .. u) end,
  TargetLastTarget = function() target = "party2" table.insert(log, "back") end,
  UnitIsUnit = function(a, b) return (a == "target" and b or a) == target end,
  SpellIsTargeting = function() return nil end,
  CursorHasItem = function() return nil end,
  IsAltKeyDown = function() return nil end,
  IsControlKeyDown = function() return nil end,
  IsShiftKeyDown = function() return nil end,
  RunMacroText = function() end,
}
for k, v in pairs(stubs) do _G[k] = v if env ~= _G and rawget(env, k) ~= nil then rawset(env, k, v) end end

local f = { label = "raid", id = 3, clickactions = { LeftButton = "Flash Heal", RightButton = "Renew" } }
local function Click(btn)
  log, target = {}, "party2"
  _G.this = f
  UF:ClickAction(btn)
  return table.concat(log, ", ")
end

-- SuperWoW: the spell goes on the frame's unit
_G.superwow_active = true
if env ~= _G then rawset(env, "superwow_active", true) end
pfUI_config.unitframes.clickcasttarget = "0"
ok(Click("LeftButton") == "cast Flash Heal on raid3" and target == "party2", "SuperWoW, off: cast on them, target kept (" .. table.concat(log, ", ") .. ")")
pfUI_config.unitframes.clickcasttarget = "1"
ok(Click("LeftButton") == "cast Flash Heal on raid3, target raid3" and target == "raid3", "SuperWoW, on: cast, and they are your target")
ok(Click("RightButton") == "cast Renew on raid3" and target == "party2", "on: a right-click spell still leaves the target alone")

-- plain client: target swap for the cast, kept when the switch is on
_G.superwow_active = nil
if env ~= _G then rawset(env, "superwow_active", nil) end
pfUI_config.unitframes.clickcasttarget = "0"
ok(Click("LeftButton") == "target raid3, cast Flash Heal, back" and target == "party2", "no SuperWoW, off: target swapped back")
pfUI_config.unitframes.clickcasttarget = "1"
ok(Click("LeftButton") == "target raid3, cast Flash Heal" and target == "raid3", "no SuperWoW, on: stays on them")

pfUI_config.unitframes.clickcasttarget = "0"
for _, k in ipairs(names) do
  _G[k] = keepG[k]
  if env ~= _G and keepE[k] ~= nil then rawset(env, k, keepE[k]) end
end

-- SuperCleveRoidMacros: a Puppeteer frame under the mouse is a real mouseover (only when the built-in copy loaded)
local CR = rawget(_G, "CleveRoids")
if CR and CR.PuppeteerHover then
  local hadPT, hadUE = rawget(_G, "Puppeteer"), rawget(_G, "UnitExists")
  _G.UnitExists = function(u) return u == "raid5" end
  local fr = { hovered = true, GetResolvedUnit = function() return "raid5" end }
  _G.Puppeteer = { MouseoverFrame = fr }
  ok(CR.PuppeteerHover() == "raid5", "SCRM: Puppeteer's hovered frame counts as the mouseover")
  fr.hovered = false
  ok(CR.PuppeteerHover() == nil, "SCRM: leaving it (hovered off) clears it")
  _G.Puppeteer, _G.UnitExists = hadPT, hadUE
else
  -- the copy needs ClassicAPI 1.15.8+ to load; check the code is there
  local h = io.open("scrm/Utility.lua", "rb") or io.open((rawget(_G, "DIR") or ".") .. "/scrm/Utility.lua", "rb")
  local t = h and h:read("*a") or ""
  if h then h:close() end
  ok(string.find(t, "function CleveRoids.PuppeteerHover", 1, true) and string.find(t, "\"puppeteer\", u", 1, true),
    "SCRM: Puppeteer's hover is a mouseover source (code present)")
end

-- (25 Dec 2026) the spell picker on the Click casting page: every spell and rank of the spell book, no typing
do
  local CC, U, O = pfUI.clickPicker, pfUI_config.unitframes, pfUI.octoui.Options
  local book = {}
  local function Add(name, ranks, sub, passive)
    if ranks == 0 then table.insert(book, { name, sub or "", passive }) end
    for r = 1, ranks do table.insert(book, { name, "Rank " .. r }) end
  end
  Add("Attack", 0) Add("Dodge", 0, "Passive", true) Add("First Aid", 0, "Artisan")
  local general = table.getn(book)
  Add("Flash Heal", 7) Add("Greater Heal", 5) Add("Power Infusion", 0) Add("Fireball", 12) Add("Faerie Fire (Feral)", 4)
  for i = 1, 9 do Add("Filler " .. i, 1) end
  local swap = {
    GetNumSpellTabs = function() return 2 end,
    GetSpellTabInfo = function(t)
      if t == 1 then return "General", "g", 0, general end
      return "Holy", "h", general, table.getn(book) - general
    end,
    GetSpellName = function(i) local s = book[i] if s then return s[1], s[2] end end,
    GetSpellTexture = function(i) return "tex" .. i end,
    IsPassiveSpell = function(i) return book[i] and book[i][3] end,
  }
  local old, saved = {}, {}
  for k, v in pairs(swap) do old[k] = rawget(_G, k) _G[k] = v end
  for _, bt in ipairs(CC.BUTTONS) do for _, m in ipairs(CC.KEYS) do local k = "clickcast" .. bt[1] .. m[1] saved[k] = U[k] end end
  local raidOn, playerOn = U.raid.clickcast, U.player.clickcast

  pfUI.gui:Show()
  O:Select("o:ufclick")
  CC.book = nil
  CC.PaintCells()
  ok(table.getn(CC.cells) == 20, "click casting: a box for each of 5 buttons x 4 keys")
  local function CellOf(key) for _, b in ipairs(CC.cells) do if b.key == key then return b end end end
  local function Press(b, btn)
    _G.this, _G.arg1 = b, btn or "LeftButton"
    b:GetScript("OnClick")()
  end
  local shift = CellOf("_shift")

  -- the picker lists each spell once with all its ranks; passives stay out, the General tab comes last
  Press(shift)
  ok(CC.win:IsShown() and CC.key == "_shift", "a click on a box opens the picker for it")
  local seen, names = 0, {}
  for i, s in ipairs(CC.list) do names[s.name] = i seen = seen + table.getn(s.ranks) end
  ok(names["Flash Heal"] == 1 and names["Attack"] and not names["Dodge"], "every spell is listed, class spells first, passives not")
  ok(seen == 7 + 5 + 12 + 4 + 9, "every rank is there (" .. seen .. ")")
  local function RowOf(name) for _, r in ipairs(CC.rows) do if r:IsShown() and r.spell.name == name then return r end end end
  local row = RowOf("Flash Heal")
  local n = 0
  for _, c in ipairs(row.chips) do if c:IsShown() then n = n + 1 end end
  ok(n == 7, "Flash Heal: a button for each of its 7 ranks")
  ok(RowOf("Fireball").chips[12]:IsShown(), "12 ranks fit on a line too")
  ok(table.getn(RowOf("Power Infusion").chips) == 0 or not RowOf("Power Infusion").chips[1]:IsShown(), "a spell without ranks has none")

  -- a rank
  Press(row.chips[4])
  ok(U.clickcast_shift == "Flash Heal(Rank 4)", "rank 4 is stored the way the game wants it (" .. tostring(U.clickcast_shift) .. ")")
  ok(not CC.win:IsShown(), "...and the picker closes")
  ok(shift.name:GetText() == "Flash Heal" and shift.sub:GetText() == "Rank 4", "the box shows the spell and its rank")
  -- the highest rank = the name alone
  Press(shift)
  Press(RowOf("Greater Heal").high)
  ok(U.clickcast_shift == "Greater Heal" and shift.sub:GetText() == "Highest rank", "Highest stores the name alone")
  -- the search, and Enter for the first one found
  Press(shift)
  CC.win.search:SetText("fire")
  _G.this = CC.win.search
  CC.win.search:GetScript("OnTextChanged")()
  ok(table.getn(CC.list) == 2, "the search box finds by part of the name")
  CC.win.search:GetScript("OnEnterPressed")()
  ok(U.clickcast_shift == "Fireball", "Enter takes the first spell found")
  -- your own text, as before
  Press(shift)
  CC.win.own:SetText("  /cast [@mouseover] Renew ")
  _G.this = CC.win.own
  CC.win.own:GetScript("OnEnterPressed")()
  ok(U.clickcast_shift == "/cast [@mouseover] Renew" and shift.name:GetText() == "Your own macro", "a macro line can still be typed")
  -- a tab of the spell book
  Press(shift)
  for _, b in ipairs(CC.tabs) do if b.tab == 1 then Press(b) break end end
  ok(table.getn(CC.list) == 2, "a tab shows only its spells")
  CC.tab = nil
  Press(shift)
  ok(not CC.win:IsShown(), "a second click on the box closes the picker")
  -- the wheel stops at both ends
  Press(shift)
  _G.arg1 = -1
  for _ = 1, 30 do CC.win:GetScript("OnMouseWheel")() end
  ok(CC.top == table.getn(CC.list) - 11, "the list stops at its last spell")
  CC.win:Hide()

  -- texts from before are understood
  ok(CC.Read("flash heal( rank 2)") == "unknown" and CC.Read("flash heal(rank 2)") == "spell", "typed in small letters: found too")
  local _, _, r = CC.Read("Faerie Fire (Feral)(Rank 3)")
  ok(r and r[3] == 3, "a name with brackets of its own keeps its rank apart")
  ok(CC.Read("Healing Touch(Rank 3)") == "unknown" and CC.Read("target") == "target" and CC.Read("menu") == "menu" and CC.Read("") == "none",
    "another class's spell is marked, target / menu / empty are known")
  U.clickcast_shift = "Healing Touch(Rank 3)"
  CC.PaintCells()
  ok(shift.sub:GetText() == "Not in your spell book", "...and the box says so")

  -- it works at once, and an emptied click is gone at once (it used to wait for a reload)
  local f = { label = "raid", id = 3, config = { clickcast = "1" }, EnableClickCast = UF.EnableClickCast }
  table.insert(UF.frames, f)
  CC.Set("_shift", "Flash Heal(Rank 4)")
  ok(f.clickactions and f.clickactions.shiftLeftButton == "Flash Heal(Rank 4)", "a picked spell works at once")
  Press(shift, "RightButton")
  ok(U.clickcast_shift == "" and not f.clickactions.shiftLeftButton, "right-click empties the box and the click")
  f.config.clickcast = "0"
  CC.Apply()
  ok(not f.clickactions, "a frame switched off lets go of its clicks")
  table.remove(UF.frames)

  -- names with brackets of their own are cast with their highest rank
  ok(UF.SpellText("Faerie Fire (Feral)") == "Faerie Fire (Feral)(Rank 4)", "Faerie Fire (Feral): cast with its highest rank")
  ok(UF.SpellText("Flash Heal(Rank 4)") == "Flash Heal(Rank 4)" and UF.SpellText("Flash Heal") == "Flash Heal", "every other name stays as it is")

  -- no frame has it on: the page says so
  local on = {}
  for _, u in ipairs(pfUI.ufOcto.UNITS) do on[u[1]] = U[u[1]].clickcast U[u[1]].clickcast = "0" end
  ok(not CC.AnyFrame(), "it knows when no frame uses the clicks")
  -- (27 Dec 2026, user: spells picked, every frame off, "not working at all")
  local wasShift = U.clickcast_shift
  CC.Set("_shift", "") CC.Set("_shift", "target")
  ok(not CC.AnyFrame(), "emptying a click or setting \"target\" switches nothing on")
  local rf = { label = "raid", id = 3, config = U.raid, EnableClickCast = UF.EnableClickCast }
  table.insert(UF.frames, rf)
  CC.Set("_shift", "Flash Heal(Rank 4)")
  ok(U.player.clickcast == "1" and U.group.clickcast == "1" and U.raid.clickcast == "1" and U.ptarget.clickcast == "0"
    and rf.clickactions and rf.clickactions.shiftLeftButton == "Flash Heal(Rank 4)", "a spell picked while no frame is on switches your friends' frames on, at once")
  for _, u in ipairs(pfUI.ufOcto.UNITS) do U[u[1]].clickcast = "0" end
  U.player.clickcast = "1"
  CC.Set("_shift", "Flash Heal(Rank 5)")
  ok(U.raid.clickcast == "0", "with one frame on, the others stay as you set them")
  U.player.clickcast = "0"
  CC.FramesOn()
  ok(CC.AnyFrame() and rf.clickactions.shiftLeftButton == "Flash Heal(Rank 5)", "the button switches them on for spells already set")
  table.remove(UF.frames)
  U.clickcast_shift = wasShift
  for k, v in pairs(on) do U[k].clickcast = v end

  for k, v in pairs(saved) do U[k] = v end
  U.raid.clickcast, U.player.clickcast = raidOn, playerOn
  for k in pairs(swap) do _G[k] = old[k] end
  CC.book, CC.byName = nil, nil
  CC.Apply()
  pfUI.gui:Hide()
end
