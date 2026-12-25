-- Key Map (25 Dec 2026): keys light up while held, UpsiUI's own bars, the main bar's page, the rank you chose, macros by
-- name, and keys of its own for a layout (pfUI.keys).
local ok = octo_ok
do
  local KM, KS, L = pfUI.keymap, pfUI.keys, pfUI.layouts
  local G = _G
  local names = { "SetBinding", "GetBindingAction", "GetBindingKey", "SaveBindings", "HasAction", "GetActionTexture", "GetActionText",
    "IsKeyDown", "GetSpellName", "GetSpellTexture", "IsPassiveSpell", "SetBindingSpell", "SetBindingItem", "SetBindingMacro", "GetCursorInfo", "ClearCursor",
    "PickupSpell", "GetMacroInfo", "GetMacroIndexByName", "SetOverrideBinding", "ClearOverrideBindings", "GetPetActionInfo",
    "GetShapeshiftFormInfo", "GetNumShapeshiftForms", "GetContainerNumSlots", "GetContainerItemLink", "GetContainerItemInfo", "CreateQuestionDialog" }
  local old = {}
  for _, n in ipairs(names) do old[n] = rawget(G, n) end
  local oldKeys = pfUI_cache.layoutkeys
  pfUI_cache.layoutkeys = nil
  local actionSpell, store = KM.ActionSpell, KM.Store()
  local wasHide, wasTab, wasOpen = store.hidePanel, store.tab, KM.frame and KM.frame:IsShown()
  store.hidePanel, store.tab = nil, "unbound"

  local binds, saves, over, cursor = { ["1"] = "ACTIONBUTTON1", F = "MULTIACTIONBAR1BUTTON5", BUTTON4 = "PFPAGING4" }, 0, {}, nil
  G.SetBinding = function(k, a) binds[k] = a return 1 end
  G.GetBindingAction = function(k) return binds[k] or "" end
  G.GetBindingKey = function(a)
    local ks = {}
    for k, v in pairs(binds) do if v == a then table.insert(ks, k) end end
    table.sort(ks)
    return ks[1], ks[2]
  end
  G.SaveBindings = function() saves = saves + 1 end
  G.SetOverrideBinding = function(_, _, k, c) over[k] = c end
  G.ClearOverrideBindings = function() for k in pairs(over) do over[k] = nil end end
  local act = { [1] = "Smite", [16] = "Will of the Forsaken", [75] = "Shadow Bolt", [37] = "Psychic Scream" }
  G.HasAction = function(s) return act[s] and true or nil end
  G.GetActionTexture = function(s) return act[s] and "Interface\\Icons\\" .. act[s] end
  G.GetActionText = function() end
  KM.ActionSpell = function(s) return s and act[s] end
  local book = { { "Flash Heal", "Rank 1" }, { "Flash Heal", "Rank 2" }, { "Flash Heal", "Rank 3" },
    { "Faerie Fire (Feral)", "Rank 1" }, { "Faerie Fire (Feral)", "Rank 2" }, { "Will of the Forsaken", "Racial" } }
  G.GetSpellName = function(i) local s = book[i] if s then return s[1], s[2] end end
  G.GetSpellTexture = function(i) return book[i] and "tex" .. i end
  G.IsPassiveSpell = function() end
  G.PickupSpell = function(i) cursor = { "spell", i, "spell" } end
  G.ClearCursor = function() cursor = nil end
  G.GetCursorInfo = function() if cursor then return cursor[1], cursor[2], cursor[3] end end
  G.SetBindingSpell = function(k, n) binds[k] = "SPELL " .. n end
  G.SetBindingItem = function(k, n) binds[k] = "ITEM " .. n end
  G.SetBindingMacro = function(k, n) binds[k] = "MACRO " .. n end
  local macros = { "Alpha", "Burst" }
  G.GetMacroInfo = function(i) if macros[i] then return macros[i], "macro" .. i end end
  G.GetMacroIndexByName = function(n) for i, m in ipairs(macros) do if m == n then return i end end return 0 end
  local down = {}
  G.IsKeyDown = function(k) return down[k] or false end

  KM.scope, KM.layer, KM.locked = nil, "", ""
  if wasOpen then KM.frame:Hide() end
  KM:Toggle()
  KM:Layout()
  local function Cell(key) for _, c in ipairs(KM.cells) do if c.key == key and c:IsShown() then return c end end end
  local function Mod(m, nth) for _, c in ipairs(KM.cells) do if c.modifier == m and c:IsShown() then nth = nth - 1 if nth == 0 then return c end end end end
  local function Tick(t) Mock.now = Mock.now + (t or .05) Mock.Run(KM.frame, "OnUpdate", t or .05) end

  -- a held key lights up
  local one, f, m4 = Cell("1"), Cell("F"), Cell("BUTTON4")
  Tick()
  ok(not one.lit:IsShown(), "no key is lit on its own")
  down["1"], down.Button4 = true, true
  Tick()
  ok(one.lit:IsShown() and m4.lit:IsShown() and not f.lit:IsShown(), "held keys light up on the board, mouse buttons too")
  down["1"], down.Button4 = nil, nil
  Tick(.05)
  ok(one.lit:IsShown(), "a quick tap stays lit for a moment")
  Tick(.3)
  ok(not one.lit:IsShown() and not m4.lit:IsShown(), "...then goes out")
  down.RSHIFT = true
  Tick()
  ok(Mod("SHIFT", 2).lit:IsShown() and not Mod("SHIFT", 1).lit:IsShown(), "the right Shift lights the right one")
  down.RSHIFT = nil
  Tick(.3)
  G.IsKeyDown = nil
  ok(pcall(KM.Lights), "a client without IsKeyDown is fine")
  G.IsKeyDown = function(k) return down[k] or false end
  Mock.ctrl, Mock.shift = true, true
  Tick()
  ok(KM.layer == "CTRL-SHIFT-", "two modifiers together show their own layer, written as the game does (" .. KM.layer .. ")")
  Mock.ctrl, Mock.shift = nil, nil
  Tick()

  -- UpsiUI's own bars
  ok(KM.SlotOf("PFPAGING4") == 16 and KM.SlotOf("PFSTANCEONE3") == 75, "UpsiUI's own bars are known")
  ok(m4.icon:IsShown() and KM.Describe("PFPAGING4") == "Interface\\Icons\\Will of the Forsaken", "a key on the paging bar shows its spell")
  local tex, name = KM.Describe("SELFACTIONBUTTON1")
  ok(tex == "Interface\\Icons\\Smite" and string.find(name, "on yourself"), "a key that casts on yourself shows the spell")
  G.GetPetActionInfo = function(n) if n == 1 then return "PET_ACTION_ATTACK", nil, "PET_ATTACK_TEXTURE", 1 end end
  G.PET_ATTACK_TEXTURE, G.PET_ACTION_ATTACK = "atk", "Attack"
  tex, name = KM.Describe("BONUSACTIONBUTTON1")
  ok(tex == "atk" and name == "Attack", "a pet key shows the pet's action")
  G.PET_ATTACK_TEXTURE, G.PET_ACTION_ATTACK = nil, nil
  G.GetNumShapeshiftForms = function() return 1 end
  G.GetShapeshiftFormInfo = function() return "form", "Shadowform" end
  ok(KM.Describe("SHAPESHIFTBUTTON1") == "form" and KM.Describe("SHAPESHIFTBUTTON5") ~= "form", "a stance key shows its form")
  G.GetContainerNumSlots = function(b) return b == 0 and 1 or 0 end
  G.GetContainerItemLink = function() return "|Hitem:1:0:0:0|h[Healthstone]|h" end
  G.GetContainerItemInfo = function() return "stone" end
  ok(KM.Describe("ITEM Healthstone") == "stone", "an item on a key shows its picture")
  -- the main bar on another page
  local b1 = pfUI.bars and pfUI.bars[1] and pfUI.bars[1][3]
  if b1 then
    local id = b1.id
    b1.id = 75
    ok(KM.SlotOf("ACTIONBUTTON3") == 75 and KM.Describe("ACTIONBUTTON3") == "Interface\\Icons\\Shadow Bolt",
      "in a stance the main bar's key shows what it casts now")
    ok(KM.CommandOf(75) == "ACTIONBUTTON3" or pfUI.bars[7]:IsShown(), "...and that button is still the main bar's")
    b1.id = id
  end

  -- ranks and macros
  KM.GiveSpell("Y", 1)
  ok(binds.Y == "SPELL Flash Heal(Rank 1)", "the rank you chose is the one the key casts (" .. tostring(binds.Y) .. ")")
  KM.GiveSpell("Y", 3)
  ok(binds.Y == "SPELL Flash Heal", "the highest goes by its name alone: a better rank later counts at once")
  KM.GiveSpell("H", 6)
  ok(binds.H == "SPELL Will of the Forsaken", "a racial goes by its name")
  KM.GiveSpell("J", 4)
  ok(binds.J == "SPELL Faerie Fire (Feral)(Rank 1)", "brackets in a name and a rank")
  tex, name = KM.Describe("SPELL Faerie Fire (Feral)")
  ok(tex == "tex5" and name == "Faerie Fire (Feral)", "a name that ends in brackets keeps its picture")
  tex, name = KM.Describe("SPELL Flash Heal(Rank 2)")
  ok(tex == "tex2" and name == "Flash Heal (Rank 2)", "the board says which rank")
  Mock.Run(Cell("Y"), "OnClick", "MiddleButton")
  ok(KM.rankMenu and KM.rankMenu:IsShown(), "middle-click picks the rank of a spell on a key too")
  KM.rankMenu:Hide()
  cursor = { "macro", 2 }
  KM.Drop("U")
  ok(binds.U == "MACRO Burst" and KM.Describe("MACRO Burst") == "macro2", "a macro goes by its name")
  ok(KM.Describe("MACRO 1") == "macro1", "an older key with the macro's number shows it as well")

  -- the list of buttons without a key scrolls, and knows the extra bars
  binds.BUTTON4 = nil
  local bar2 = pfUI.bars and pfUI.bars[2]
  if bar2 then
    local shown = bar2:IsShown()
    bar2:Show()
    local has
    for _, s in ipairs(KM.Unbound()) do if s == 16 then has = true end end
    ok(has, "a paging bar button without a key is in the list while the bar shows")
    bar2:Hide()
    has = nil
    for _, s in ipairs(KM.Unbound()) do if s == 16 then has = true end end
    ok(not has, "...and not while it is hidden")
    if shown then bar2:Show() end
  end
  KM:Refresh()
  ok(KM.abilScroll:IsShown() and KM.abilities[1] and KM.abilities[1]:GetParent() == KM.abilList, "the list scrolls")
  binds.BUTTON4 = "PFPAGING4"

  -- keys per layout
  local cur, other = L.Store().current, nil
  for _, n in ipairs(L.NAMES) do if n ~= cur then other = other or n end end
  ok(KS.Can() and KM.strip:IsShown() and KM.scope == nil, "the board opens on the keys for every layout")
  ok(string.find(KM.strip.text:GetText(), "every layout"), "and says so")
  saves = 0
  KM.Scope(cur)
  ok(string.find(KM.strip.text:GetText(), cur, 1, true) and string.find(KM.layerText:GetText(), cur, 1, true), "a layout picked: its name on the strip and in the title")
  KM.GiveSpell("F", 2)
  ok(binds.F == "MULTIACTIONBAR1BUTTON5" and saves == 0, "a key for one layout leaves your saved keys alone")
  ok(over.F == "SPELL Flash Heal(Rank 2)" and KS.Action("F") == "SPELL Flash Heal(Rank 2)", "it works at once in the layout you are in")
  ok(KS.Action("F", false) == "MULTIACTIONBAR1BUTTON5" and KS.Action("F", other) == "MULTIACTIONBAR1BUTTON5", "every other layout keeps the shared key")
  ok(Cell("F").own:IsShown() and KS.Count(cur) == 1 and KM.strip.back:IsShown(), "the key wears the layout's colour")
  ok(KS.For("MULTIACTIONBAR1BUTTON5") == nil and KS.For("MULTIACTIONBAR1BUTTON5", false) == "F", "the button's corner shows no key while the layout uses it for something else")
  ok(KS.For("SPELL Flash Heal(Rank 2)") == "F", "a command knows the layout's key")
  Mock.Run(Cell("1"), "OnClick", "RightButton")
  ok(over["1"] == "CLICK pfKeysNothing:LeftButton" and binds["1"] == "ACTIONBUTTON1" and _G.pfKeysNothing, "a key can do nothing in one layout only")
  ok(KS.Action("1") == "", "...and the board shows it empty")
  Mock.Run(Cell("1"), "OnClick", "RightButton")
  ok(over["1"] == nil and KS.Action("1") == "ACTIONBUTTON1", "right-click again: back to the key every layout has")
  Mock.Run(Cell("F"), "OnEnter")
  KM.Scope(nil)
  ok(Cell("F").own:IsShown() and string.find(KM.strip.text:GetText(), "has 1 of its own"), "All layouts marks the keys a layout has changed")
  Mock.Run(Cell("F"), "OnEnter")
  Mock.Run(Cell("F"), "OnLeave")
  Mock.Run(Cell("1"), "OnClick", "RightButton")
  ok(binds["1"] == nil and saves > 0, "All layouts: the saved key changes")
  binds["1"] = "ACTIONBUTTON1"
  -- the same as everywhere is not a key of its own
  KS.Put("F", "MULTIACTIONBAR1BUTTON5", cur)
  ok(KS.Count(cur) == 0, "set back to the shared key: no longer its own")
  -- swapping inside a layout
  KM.Scope(cur)
  Mock.Run(Cell("1"), "OnClick", "LeftButton")
  Mock.Run(Cell("F"), "OnClick", "LeftButton")
  ok(KS.Action("F") == "ACTIONBUTTON1" and KS.Action("1") == "MULTIACTIONBAR1BUTTON5" and binds["1"] == "ACTIONBUTTON1", "two keys swap in one layout only")
  -- hover binding and the key list
  KS.Set("F", "JUMP")
  ok(KS.Action("F") == "JUMP" and binds.F == "MULTIACTIONBAR1BUTTON5", "a layout's own key set elsewhere changes in that layout")
  KS.Set("Z", "JUMP")
  ok(binds.Z == "JUMP" and KS.Own(cur).Z == nil, "any other key changes for every layout")
  -- switching layouts
  local sw = {}
  for _, n in ipairs({ "SaveCurrent", "ApplyCfg", "Place" }) do sw[n] = L[n] end
  KS.Put("Q", "SPELL Flash Heal", other)
  local s = L.Store()
  s.current = other KS.Apply()
  ok(over.Q == "SPELL Flash Heal" and over.F == nil, "another layout brings its own keys and leaves the first one's behind")
  s.current = cur KS.Apply()
  ok(over.Q == nil and over.F == "JUMP", "and back")
  -- the real switch, with everything else it does left out
  sw.CfgCopy, sw.WriteBars = L.CfgCopy, L.WriteBars
  local keepSaved, combat, keepPos = s.saved, UnitAffectingCombat, pfUI_config.position
  s.saved = { [cur] = {}, [other] = { pos = keepPos } }
  L.SaveCurrent, L.ApplyCfg = function() end, function() end
  G.UnitAffectingCombat = function() end
  L.Switch(other)
  ok(s.current == other and over.Q == "SPELL Flash Heal" and over.F == nil, "switching layouts switches the keys")
  s.saved[cur] = { pos = keepPos }
  L.Switch(cur)
  ok(s.current == cur and over.Q == nil and over.F == "JUMP", "and switching back brings yours again")
  for k, v in pairs(sw) do L[k] = v end
  s.saved, G.UnitAffectingCombat, s.current = keepSaved, combat, cur
  KS.Follow(other, "Renamed")
  ok(KS.Count("Renamed") == 1 and KS.Count(other) == 0, "a renamed layout keeps its keys")
  KS.Follow("Renamed", "Copy", true)
  ok(KS.Count("Renamed") == 1 and KS.Count("Copy") == 1, "a copy brings them along")
  KS.Follow("Renamed", nil) KS.Follow("Copy", nil)
  ok(KS.Count("Renamed") == 0, "a deleted layout's keys go with it")
  -- all of its own keys gone, after a question
  local asked
  G.CreateQuestionDialog = function(_, fn) asked = fn end
  KM.Scope(cur)
  Mock.Run(KM.strip.back, "OnClick", "LeftButton")
  ok(KS.Count(cur) > 0 and (asked or _G.pfQuestionDialog), "Remove its own keys asks first")
  if asked then asked() else KS.Drop(cur) KS.Apply() end
  ok(KS.Count(cur) == 0 and over.F == nil, "then the layout uses the shared keys")
  if _G.pfQuestionDialog then _G.pfQuestionDialog:Hide() end
  -- without ClassicAPI: one set of keys, as before
  G.SetOverrideBinding = nil
  ok(not KS.Can() and KS.Current() == nil and KS.Action("F") == "MULTIACTIONBAR1BUTTON5" and pcall(KM.Refresh, KM), "without ClassicAPI there is one set for all")

  KM.scope = nil
  KM.frame:Hide()
  if wasOpen then KM.frame:Show() end
  KM.ActionSpell = actionSpell
  store.hidePanel, store.tab = wasHide, wasTab
  for _, n in ipairs(names) do G[n] = old[n] end
  pfUI_cache.layoutkeys = oldKeys
end
