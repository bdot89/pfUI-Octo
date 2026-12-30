-- A stand-in for the 1.12 client (copied from OctoBG\tests\mock.lua, which
-- runs every OctoBG file offline; pfUI-specific stubs are in tests\run.lua).
-- Tools: DmorphOcto\tools\LuaHost on OBS's lua51.dll; see run.ps1.
--
-- Widgets accept any method (unknown setters are no-ops, the getters OctoBG
-- uses return sensible values) except names this client does not have
-- (SetSize, SetShown, HookScript...), which raise an error like the client.
-- Scripts run with this / event / arg1..arg9 globals, as in the client.

-- (22 Dec 2026) the game's Lua 5.0: ipairs(t, x) with a second value is a step of the loop, not its start; "ipairs(F())" with
-- an F that returns two values stopped the Layouts & Art pages in game. Here it is an error, so the tests show it.
-- (as text: "..." is Lua 5.1, the test host's)
ipairs = loadstring([[local real, count, stop = ipairs, select, error
  return function(t, ...)
    if count("#", ...) > 0 then stop("ipairs with more than one value: put the call in brackets, ipairs((F()))", 2) end
    return real(t)
  end]])()
Mock = { frames = {}, now = 1000, clock = 1700000000, sent = {}, chat = {}, sounds = {}, printed = {}, units = {} }

local NOT_IN_112 = {
  SetSize = 1, SetShown = 1, SetColorTexture = 1, SetAtlas = 1, HookScript = 1, GetOwner = 1,
  SetIgnoreParentAlpha = 1, CreateAnimationGroup = 1, SetClipsChildren = 1, SetObeyStepOnDrag = 1,
  SetMouseClickEnabled = 1, SetMouseMotionEnabled = 1, IsMouseOver = 1, SetFixedFrameStrata = 1,
  SetResizeBounds = 1,  -- GetNumPoints, SetGradientAlpha: pfUI uses them on 1.12
}

local methods = {}
local meta = {
  __index = function(w, key)
    -- 1.12 textures and font strings have no scale (23 Oct 2026: octo-blizzard
    -- called MinimapBorderTop:GetScale() and stopped in game)
    if (key == "GetScale" or key == "SetScale") and (w.kind == "Texture" or w.kind == "FontString") then return nil end
    local m = methods[key]
    if m then return m end
    -- pfUI tests "if not frame.HookScript then": look-ups give nil, a call
    -- then fails like the client's "attempt to call method"
    if NOT_IN_112[key] then return nil end
    -- unknown widget methods are no-ops; only names shaped like a method
    -- (pfUI keeps data under CamelCase keys too: gui.frames["General"])
    if type(key) == "string" and IsMethodName(key) then
      return function() end
    end
    return nil
  end,
}

local VERBS = { "Set", "Get", "Is", "Enable", "Disable", "Register", "Unregister", "Clear", "Show", "Hide",
  "Start", "Stop", "Add", "Lock", "Unlock", "Update", "Can", "Has", "Raise", "Lower", "Click", "Allow",
  "Create", "Toggle", "Scroll", "Insert", "Remove", "Highlight", "Unhighlight", "Play", "Refresh", "Pause",
  "Fade", "Load", "Move", "Reset", "Focus", "Enter", "Leave", "Disable", "Do", "Hook", "Cast", "Use" }
function IsMethodName(key)
  for _, v in ipairs(VERBS) do
    if string.sub(key, 1, string.len(v)) == v then
      local nxt = string.sub(key, string.len(v) + 1, string.len(v) + 1)
      if nxt == "" or string.find(nxt, "^[A-Z]") then return true end
    end
  end
  return false
end

-- (25 Dec 2026) As in the game: ONE metatable for every widget, its __index a function (WoW.exe 0x7039E0). A test host with
-- a table of methods per kind hid that api\translate.lua did nothing in game: do not change this.
local INLANG = os.getenv("PFUI_LANG")
local function New(kind, name, parent)
  local w = setmetatable({ kind = kind, name = name, _parent = parent, shown = true, scripts = {}, events = {},
                           _kids = {}, w = 0, h = 0, _level = 1, alpha = 1 }, meta)
  if name then _G[name] = w end
  if parent then table.insert(parent._kids, w) end
  if kind ~= "Texture" and kind ~= "FontString" then table.insert(Mock.frames, w) end
  Mock.made = (Mock.made or 0) + 1
  if Mock.onMade then Mock.onMade(kind) end
  return w
end
Mock.New = New

-- strata: a frame's own, else its parent's (as the client inherits it)
function methods:SetFrameStrata(s) self._strata = s end
function methods:GetFrameStrata()
  local f = self
  while f do
    if f._strata then return f._strata end
    f = f._parent
  end
  return "MEDIUM"
end
-- (the client takes "20" and gives back 20)
function methods:SetWidth(v) self.w = tonumber(v) or v end
function methods:SetHeight(v) self.h = tonumber(v) or v end
function methods:GetWidth() return self.w end
function methods:GetHeight() return self.h end
-- (a tooltip used as a scanner: no lines in the mock; pfUI's enemy buff detection asks)
function methods:NumLines() return 0 end
function methods:SetPoint(p, rel, rp, x, y)
  assert(type(p) == "string", "SetPoint needs a point")
  self.point = { p, rel, rp, x, y }
  self.points = self.points or {}
  table.insert(self.points, self.point)
end
function methods:GetLeft() return 100 end
function methods:GetTop() return 700 end
function methods:GetBottom() return 600 end
function methods:GetRight() return 300 end
function methods:GetCenter() return 200, 650 end
function methods:GetName(a) if a == 1 then return self.plateGuid end return self.name end
function methods:GetParent() return self._parent end
function methods:Disable() self._disabled = true end
function methods:Enable() self._disabled = nil end
function methods:IsEnabled() return (not self._disabled) and 1 or nil end
function methods:SetParent(p)
  if self._parent and self._parent._kids then
    for i, k in ipairs(self._parent._kids) do
      if k == self then table.remove(self._parent._kids, i) break end
    end
  end
  self._parent = p
  if p and p._kids then table.insert(p._kids, self) end
end
function methods:GetChildren() return unpack(self._kids) end
function methods:GetNumChildren() return table.getn(self._kids) end
function methods:IsFrameType(t) return self.kind == t end
function methods:HasScript(s) return true end
function methods:IsShown() return self.shown end
function methods:IsVisible()
  local w = self
  while w do
    if not w.shown then return false end
    w = w._parent
  end
  return true
end
local function Run(w, script, a1)
  local fn = w.scripts[script] or (script == "OnUpdate" and rawget(w, "octoEvery")) or nil
  if fn then
    local oldThis, oldArg = this, arg1
    this, arg1 = w, a1
    fn()
    this, arg1 = oldThis, oldArg
  end
end
Mock.Run = Run
-- PFUI_CAPIHOOK=1: every frame has a HookScript of its own, as with ClassicAPI (tests\barpress.lua)
if os.getenv("PFUI_CAPIHOOK") then
  NOT_IN_112.HookScript = nil
  function methods:HookScript(script, func)
    local prev = self:GetScript(script)
    self:SetScript(script, function() if prev then prev() end func() end)
    return true
  end
  Mock.capiHook = methods.HookScript
end
function methods:Show()
  if not self.shown then
    self.shown = true
    if self:IsVisible() then Run(self, "OnShow") end
  end
end
function methods:Hide()
  if self.shown then
    self.shown = false
    Run(self, "OnHide")
  end
end
function methods:SetScript(s, fn)
  assert(fn == nil or type(fn) == "function", s .. " must be a function")
  self.scripts[s] = fn
end
-- (22 Dec 2026: a part on the shared clock, libclient.Every, has no OnUpdate of its own; a test that runs one by hand gets
-- what the clock would run)
function methods:GetScript(s) return self.scripts[s] or (s == "OnUpdate" and Mock.everyAsUpdate ~= false and rawget(self, "octoEvery")) or nil end
function methods:RegisterEvent(e) self.events[e] = true end
function methods:UnregisterEvent(e) self.events[e] = nil end
function methods:UnregisterAllEvents() self.events = {} end
function methods:GetFrameLevel() return self._level end
function methods:SetToplevel(on) self._toplevel = on and true or nil end
function methods:SetFrameLevel(l) self._level = l end
function methods:GetEffectiveScale() return 1 end
function methods:GetScale() return self._scale or 1 end
function methods:SetScale(s) self._scale = tonumber(s) or 1 end
function methods:SetAlpha(a) self.alpha = a end
function methods:GetAlpha() return self.alpha or 1 end
function methods:GetObjectType() return self.kind end
function methods:CreateTexture(name, layer) return New("Texture", name, self) end
function methods:CreateFontString(name, layer, inherits) return New("FontString", name, self) end
-- (27 Nov 2026) PFUI_DUMP_ALL=<file>: every text set anywhere, with the file it came from (the full list to translate)
Mock.texts = {}
local function Saw(t)
  if not os.getenv("PFUI_DUMP_ALL") or type(t) ~= "string" or t == "" then return end
  local src = "?"
  for lvl = 3, 6 do
    local i = debug.getinfo(lvl, "S")
    if i and i.short_src and not string.find(i.short_src, "mock") then src = i.short_src break end
  end
  Mock.texts[t] = Mock.texts[t] or src
end
Mock.Saw = Saw
-- a Russian text back in English, whole or in its pieces ("Bar height: 16")
function Mock.English(s)
  local en = Mock.english
  if en[s] or not string.find(s, "[\128-\255]") then return en[s] or s end
  local out, at = "", 1
  local function Put(p)
    local _, _, a, m, z = string.find(p, "^(%s*)(.-)(%s*)$")
    out = out .. a .. (en[m] or m) .. z
  end
  while at <= string.len(s) do
    local best, stop
    for _, d in ipairs({ "|c%x%x%x%x%x%x%x%x", "|r", ": ", "  ", "\n", " %- ", "%(", "%)", ", " }) do
      local a, b = string.find(s, d, at)
      if a and (not best or a < best) then best, stop = a, b end
    end
    Put(string.sub(s, at, (best or string.len(s) + 1) - 1))
    if not best then break end
    out = out .. string.sub(s, best, stop)
    at = stop + 1
  end
  return out
end
function methods:SetText(t)
  if self.kind ~= "EditBox" then Saw(t) end
  assert(t == nil or type(t) == "string" or type(t) == "number", "SetText needs a string, got " .. type(t))
  self.text = t and tostring(t)
  -- (PFUI_LANG: the checks read the English behind a text; what the player sees is in self.drawn)
  if INLANG and self.text and pfUI and pfUI.lang and pfUI.lang.lang then
    if not Mock.english then
      Mock.english = {}
      for en, v in pairs(pfUI_translation[pfUI.lang.lang] or {}) do
        local was = Mock.english[v]
        if type(v) == "string" and (not was or string.len(en) < string.len(was) or string.len(en) == string.len(was) and en > was) then Mock.english[v] = en end
      end
    end
    self.drawn = self.text
    self.text = pfUI.lang.English[self] or Mock.English(self.text)
  end
  if self.kind == "EditBox" then Run(self, "OnTextChanged") end
end
function methods:GetText()
  if self.kind == "EditBox" then return self.text or "" end
  return self.text
end
function methods:GetStringWidth() return string.len(self.text or "") * 6 end
function methods:SetFont(f, s, fl)
  -- the client takes a numeric string for the size ("12" from pfUI_config)
  assert(type(f) == "string" and tonumber(s), "SetFont needs file and size")
  s = tonumber(s)
  self.font = { f, s, fl }
end
function methods:GetFont() local f = self.font or { "Fonts\\FRIZQT__.TTF", 12, "" } return f[1], f[2], f[3] end
function methods:SetTexture(t) self.texture = t end
function methods:GetTexture() return self.texture end
function methods:SetTexCoord(a, b, c, d, e, f, g, h)
  assert(type(a) == "number" and type(d) == "number", "SetTexCoord needs numbers")
  assert(e == nil or type(h) == "number", "SetTexCoord takes 4 or 8 numbers")
end
-- the client takes numeric strings too (pfUI passes GetStringColor's "0.7")
local function Num(v) return type(v) == "number" or (type(v) == "string" and tonumber(v) ~= nil) end
function methods:SetVertexColor(r, g, b, a)
  assert(Num(r) and Num(g) and Num(b), "SetVertexColor needs numbers")
  if Mock.keepVertex then self.vertex = { r, g, b, a } end -- (for comparing what two versions draw)
end
function methods:SetTextColor(r, g, b, a)
  assert(Num(r) and Num(g) and Num(b), "SetTextColor needs numbers")
  self.color = { r, g, b, a }
end
function methods:SetChecked(v) self.checked = v and 1 or nil end
function methods:GetChecked() return self.checked end
function methods:SetMinMaxValues(a, b) self.min, self.max = a, b end
function methods:GetMinMaxValues() return self.min or 0, self.max or 1 end
function methods:SetValue(v)
  -- the client fires OnValueChanged only when the value changes
  if self.value == v then return end
  self.value = v
  Run(self, "OnValueChanged")
end
function methods:GetValue() return self.value or 0 end
function methods:SetStatusBarColor(r, g, b, a) self.barColor = { r, g, b, a } end
function methods:GetStatusBarColor() local c = self.barColor or { 1, 1, 1, 1 } return c[1], c[2], c[3], c[4] end
-- (10 Nov 2026) a status bar keeps one fill texture, as in the client
function methods:SetStatusBarTexture(t)
  if not self.barTex then self.barTex = New("Texture", nil, self) end
  self.barTex:SetTexture(t)
end
function methods:GetStatusBarTexture() return self.barTex end
-- (the client refuses to move a frame set unmovable: "Frame X is not movable")
function methods:SetMovable(v) self._movable = v and true or false end
function methods:IsMovable() return self._movable end
function methods:StartMoving()
  if self._movable == false then error("Frame " .. tostring(self.name) .. " is not movable", 2) end
end
function methods:StopMovingOrSizing() end
function methods:IsObjectType(t) return self.kind == t end
function methods:GetModel() return self.model end
function methods:GetFacing() return 0.3 end
function methods:SetOwner(o, a) self.owner = o self.lines = {} end
function methods:AddLine(t) Saw(t) table.insert(self.lines or {}, t) end
function methods:AddDoubleLine(a, b) Saw(a) Saw(b) table.insert(self.lines or {}, tostring(a) .. " " .. tostring(b)) end
function methods:IsOwned(f) return self.owner == f end
function methods:ClearLines() self.lines = {} end
function methods:AddMessage(t) Saw(t) table.insert(Mock.printed, tostring(t)) end
function methods:GetNumRegions() return 0 end
function methods:UpdateScrollChildRect() end

function CreateFrame(kind, name, parent, template)
  local f = New(kind, name, parent)
  f.template = template
  if template == "OptionsSliderTemplate" then
    New("FontString", name .. "Low", f)
    New("FontString", name .. "High", f)
    New("FontString", name .. "Text", f)
  elseif template == "UIPanelButtonTemplate" and name then
    New("FontString", name .. "Text", f)   -- <ButtonText name="$parentText"/> (patch-4 UIPanelTemplates.xml)
  end
  return f
end

UIParent = New("Frame", "UIParent")
WorldFrame = New("Frame", "WorldFrame")
Minimap = New("Frame", "Minimap")
local arrow = New("Model", nil, Minimap)
arrow.model = "Interface\\Minimap\\MinimapArrow.mdx"
GameTooltip = New("GameTooltip", "GameTooltip", UIParent)
GameTooltip.shown = false
GameTooltipTextLeft1 = New("FontString", "GameTooltipTextLeft1", GameTooltip)
UIErrorsFrame = New("Frame", "UIErrorsFrame", UIParent)
DEFAULT_CHAT_FRAME = New("Frame", "ChatFrame1", UIParent)
WorldMapFrame = New("Frame", "WorldMapFrame", UIParent)
WorldMapFrame.shown = false
ColorPickerFrame = New("Frame", "ColorPickerFrame", UIParent)
OpacitySliderFrame = New("Slider", "OpacitySliderFrame", UIParent)
UISpecialFrames = {}
SlashCmdList = {}
StaticPopupDialogs = {}
YES, NO, ACCEPT, CANCEL = "Yes", "No", "Accept", "Cancel"
UIERRORS_HOLD_TIME = 5
RAID_CLASS_COLORS = {}
for _, c in ipairs({ "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" }) do
  RAID_CLASS_COLORS[c] = { r = 0.5, g = 0.6, b = 0.7 }
end

function getglobal(n) return _G[n] end
function GetTime() return Mock.now end
time = function() return math.floor(Mock.clock) end
date = function(fmt) return "14 Oct" end
function IsShiftKeyDown() return Mock.shift end
function IsControlKeyDown() return Mock.ctrl end
function IsAltKeyDown() return Mock.alt end
function GetCursorPosition() return Mock.cx or 0, Mock.cy or 0 end
function MouseIsOver(f) return Mock.over == f end
-- key bindings (Blizzard_BindingUI's calls)
Mock.bindings = {}
function SetBinding(key, action) Mock.bindings[key] = action return 1 end
function GetBindingKey(action)
  local a, b
  for k, v in pairs(Mock.bindings) do
    if v == action then
      if not a then a = k else b = k end
    end
  end
  return a, b
end
function GetBindingAction(key) return Mock.bindings[key] or "" end
function SaveBindings(which) Mock.bindingsSaved = (Mock.bindingsSaved or 0) + 1 end
function GetCurrentBindingSet() return 1 end
function GetBindingText(action) return action end
function PlaySound(s) table.insert(Mock.sounds, s) end
function PlaySoundFile(s) table.insert(Mock.sounds, s) end
function SendChatMessage(msg, ch) table.insert(Mock.chat, { msg, ch }) end
-- Enter in the chat box
function ChatEdit_SendText(box) if type(box) == "table" and rawget(box, "said") then SendChatMessage(box.said, "SAY") end end
function SendAddonMessage(p, msg, ch) table.insert(Mock.sent, { p, msg, ch }) end
function GetChannelName() return 0 end
function IsAddOnLoaded(n) return Mock.loaded and Mock.loaded[n] end
function DisableAddOn() end
function ReloadUI() end
function ShowUIPanel(f) f:Show() end
function StaticPopup_Show(which, a)
  Mock.popup = which
  local d = New("Frame", "StaticPopup1", UIParent)
  New("EditBox", "StaticPopup1EditBox", d)
  d.which = which
  return d
end
function UIDropDownMenu_Initialize(frame, fn, kind) Mock.menuInit = fn end
function UIDropDownMenu_AddButton(info, level)
  assert(type(info) == "table", "AddButton needs info")
  Mock.menuItems = Mock.menuItems or {}
  table.insert(Mock.menuItems, info)
end
function ToggleDropDownMenu(level, value, frame, anchor, x, y)
  Mock.menuItems = {}
  UIDROPDOWNMENU_MENU_VALUE = value
  if Mock.menuInit then Mock.menuInit(level or 1) end
end
function CloseDropDownMenus() end
function GameTooltip_SetDefaultAnchor(tip, parent) tip:SetOwner(parent, "ANCHOR_NONE") end
function KeyBindingFrame_LoadUI() end
function WorldMap_GetPOITextureCoords(i) return 0, 0.125, 0, 0.125 end

-- ---------------------------------------------------------------- the world

Mock.zone, Mock.sub, Mock.pvp = "Duskwood", "Raven Hill", "contested"
Mock.faction = "Horde"
Mock.px, Mock.py = -10500, -500     -- Duskwood, in world yards (x north, y west)
Mock.raid, Mock.party = 0, 0
Mock.scores = {}
Mock.cvars = { realmName = "Y'Shaarj", NP_EnableSpellGoEvents = "0", NP_EnableSpellStartEvents = "1",
               NP_EnableAutoAttackEvents = "1", NP_EnableAuraCastEvents = "0", farclip = "500",
               horizonfarclip = "2112", unitDrawDist = "300" }
-- Mock.np5 = true acts like nampower 5.0.0: GetCVar / SetCVar on the six event CVars it removed raise an error
Mock.NP5_GONE = { NP_EnableAuraCastEvents = true, NP_EnableAutoAttackEvents = true, NP_EnableSpellStartEvents = true,
  NP_EnableSpellGoEvents = true, NP_EnableSpellHealEvents = true, NP_EnableSpellEnergizeEvents = true }
function GetCVar(n)
  if Mock.np5 and Mock.NP5_GONE[n] then error("Couldn't find CVar named '" .. n .. "'") end
  return Mock.cvars[n]
end
function SetCVar(n, v)
  if Mock.np5 and Mock.NP5_GONE[n] then error("Couldn't find CVar named '" .. n .. "'") end
  Mock.cvars[n] = tostring(v)
end
function GetRealZoneText() return Mock.zone end
function GetZoneText() return Mock.zone end
function GetSubZoneText() return Mock.sub end
function GetZonePVPInfo() return Mock.pvp end
function IsInInstance() return Mock.instance ~= nil, Mock.instance end
function UnitOnTaxi() return Mock.taxi end
function GetNumRaidMembers() return Mock.raid end
function GetNumPartyMembers() return Mock.party end
function GetGuildInfo(u)
  local e = Mock.units[u]
  if e then return e.guild end
  return nil
end
local MAPS = { Duskwood = "Duskwood", ["Warsong Gulch"] = "WarsongGulch" }
function SetMapToCurrentZone() end
function GetMapInfo() return MAPS[Mock.zone] end
function GetPlayerMapPosition(u)
  if u == "player" then return Mock.pmx or 0.45, Mock.pmy or 0.4 end
  return 0, 0
end
function GetNumMapLandmarks() return 0 end
function GetMapLandmarkInfo() return nil end
function GetNumBattlefieldScores() return table.getn(Mock.scores) end
function GetBattlefieldScore(i)
  local s = Mock.scores[i]
  return s[1], 0, 0, 0, 0, s[2], 0, 0, s[3]
end
function RequestBattlefieldScoreData() end
function GetNumBattlefieldFlagPositions() return 0 end
function GetBattlefieldFlagPosition() return nil end
function GetAreaSpiritHealerTime() return 0 end
function GetNumWorldStateUI() return 0 end
function GetWorldStateUIInfo() return nil end
function GetNampowerVersion() return 3, 1, 0 end
SUPERWOW_VERSION = "1.5"
function SpellInfo(id) return "Spell" .. tostring(id), "", "Interface\\Icons\\Spell" end
function GetSpellIdCooldown() return 0 end
function TargetUnit(g) Mock.target = g end
function TargetByName(n) Mock.targetName = n end
function ClearTarget() Mock.target = nil end
function TargetLastTarget() end
function CastSpellByName() end

-- Units: "player", "target" and enemy GUIDs in Mock.units.
local ME = "0x0000000000000001"
local function E(u)
  if u == "target" then return Mock.units[Mock.target or ""] end
  if u == "mouseover" then return Mock.units[Mock.mouseover or ""] end
  return Mock.units[u]
end
function UnitExists(u)
  if u == "player" then return 1, ME end
  local e = E(u)
  if e and e.near then return 1, e.guid end
  return nil
end
function GetUnitGUID(u)
  if u == "player" then return ME end
  local e = E(u)
  if e and e.near then return e.guid end
  return nil
end
function UnitName(u)
  if u == "player" then return "Tester" end
  local e = E(u)
  return e and e.name
end
function UnitClass(u)
  if u == "player" then return "Warrior", "WARRIOR" end
  local e = E(u)
  if e then return e.class, e.class end
  return nil
end
function UnitLevel(u)
  if u == "player" then return 60 end
  local e = E(u)
  return e and e.level or 0
end
function UnitRace(u)
  local e = E(u)
  if e then return e.race, e.raceToken end
  return "Orc", "Orc"
end
function UnitFactionGroup(u)
  if u == "player" then return Mock.faction end
  local e = E(u)
  return e and e.faction
end
function UnitIsPlayer(u) return u == "player" or (E(u) and not E(u).npc and true) or false end
function UnitAffectingCombat(u) local e = E(u) return e and e.combat or false end
function UnitIsEnemy(a, u) local e = E(u) return e and e.faction ~= Mock.faction end
function UnitCanAttack(a, u) return UnitIsEnemy(a, u) end
function UnitIsPVP(u) if u == "player" then return 1 end local e = E(u) return e and e.pvp end
function UnitHealth(u)
  if u == "player" then return Mock.playerHp or 100 end
  local e = E(u)
  return e and e.hp or 100
end
function UnitHealthMax(u) return 100 end
function UnitIsDeadOrGhost(u) local e = E(u) return e and e.hp == 0 end
function UnitIsGhost(u) return false end
function UnitIsUnit(a, b) return a == b end
-- auras: Mock.units[guid].buffs / .debuffs = { { texture, stacks, dtype, spellId }, ... }
function UnitBuff(u, i)
  local e = E(u)
  local a = e and e.buffs and e.buffs[i]
  if a then return a[1], a[2], a[4] end
end
function UnitDebuff(u, i)
  local e = E(u)
  local a = e and e.debuffs and e.debuffs[i]
  if a then return a[1], a[2], a[3], a[4] end
end
function GetUnitField(g, key)
  local e = Mock.units[g]
  if not e then return nil end
  if key == "health" then return e.hp end
  if key == "maxHealth" then return 100 end
  if key == "aura" then return e.auras or {} end
  return nil
end
function UnitPosition(u)
  if u == "player" then return Mock.px, Mock.py, 0 end
  local e = E(u)
  if e then return Mock.px + e.x, Mock.py + e.y, 0 end
  return nil
end
function UnitXP(what, a, b)
  if what == "distanceBetween" then
    if b == "player" then return 0 end
    local e = Mock.units[b]
    if e then return math.sqrt(e.x * e.x + e.y * e.y) end
    return nil
  end
  if what == "inSight" then return true end
  return nil
end

function Mock.Enemy(guid, name, class, x, y, extra)
  local e = { guid = guid, name = name, class = class, x = x, y = y, hp = 80, level = 60, race = "Human",
              raceToken = "Human", faction = "Alliance", pvp = 1, near = true, guild = "Sample Guild" }
  for k, v in pairs(extra or {}) do e[k] = v end
  Mock.units[guid] = e
  return e
end

-- ---------------------------------------------------------------- driving

function Mock.Fire(ev, a1, a2, a3, a4, a5, a6, a7, a8, a9)
  local list = {}
  for _, f in ipairs(Mock.frames) do
    if f.events[ev] then table.insert(list, f) end
  end
  for _, f in ipairs(list) do
    local fn = f.scripts.OnEvent
    if fn then
      local o = { this, event, arg1, arg2, arg3, arg4, arg5, arg6, arg7, arg8, arg9 }
      this, event, arg1, arg2, arg3, arg4, arg5, arg6, arg7, arg8, arg9 = f, ev, a1, a2, a3, a4, a5, a6, a7, a8, a9
      fn()
      this, event, arg1, arg2, arg3, arg4, arg5, arg6, arg7, arg8, arg9 = o[1], o[2], o[3], o[4], o[5], o[6], o[7], o[8], o[9], o[10], o[11]
    end
  end
end

-- Advances the clock in steps of dt, running every visible frame's OnUpdate.
function Mock.Tick(seconds, dt)
  dt = dt or 0.05
  local t = 0
  while t < seconds do
    Mock.now = Mock.now + dt
    Mock.clock = Mock.clock + dt
    local list = {}
    for _, f in ipairs(Mock.frames) do
      if f.scripts.OnUpdate and f:IsVisible() then table.insert(list, f) end
    end
    for _, f in ipairs(list) do Run(f, "OnUpdate", dt) end
    t = t + dt
  end
end

-- Lists a toc's Lua files in load order, following <Include file="..."/> in
-- .xml entries (paths relative to the xml). skip(path) leaves a file out.
function Mock.Files(dir, toc, skip)
  local files = {}
  local function add(path)
    path = string.gsub(path, "\\", "/")
    -- fold "init/../modules/x.lua" to "modules/x.lua"
    local n
    repeat path, n = string.gsub(path, "[^/%.]+/%.%./", "") until n == 0
    if string.find(path, "%.xml$") then
      local base = string.gsub(path, "[^/]*$", "")
      -- lines inside <!-- --> are not loaded, as in the game (21 Nov 2026: OctoProcs parked that way)
      local inComment = false
      for line in io.lines(dir .. "/" .. path) do
        local open, close = string.find(line, "<!%-%-"), string.find(line, "%-%->")
        local skipLine = inComment or open
        if open and not (close and close > open) then inComment = true end
        if inComment and close and not (open and close > open) then inComment = false skipLine = true end
        local _, _, inc = string.find(line, '<Include%s+file="([^"]+)"')
        if not inc then _, _, inc = string.find(line, '<Script%s+file="([^"]+)"') end
        if inc and not skipLine then add(base .. inc) end
      end
    elseif string.find(path, "%.lua$") and not (skip and skip(path)) then
      table.insert(files, path)
    end
  end
  for line in io.lines(dir .. "/" .. toc) do
    line = string.gsub(line, "%s+$", "")
    if not string.find(line, "^##") and string.find(line, "%.[lx][um][al]$") then add(line) end
  end
  return files
end

function Mock.Load(dir, toc, skip)
  local files = Mock.Files(dir, toc, skip)
  for _, f in ipairs(files) do dofile(dir .. "/" .. f) end
  return files
end

-- ---------------------------------------------------------------- combat text helpers

BOOKTYPE_SPELL = "spell"
Mock.book = { { "Overpower", 0 }, { "Revenge", 0 }, { "Execute", 0 }, { "Recklessness", 1800 } }
function GetSpellName(i) local s = Mock.book[i] return s and s[1] end
function GetSpellTexture(i) return "Interface\\Icons\\Spell" .. tostring(i) end
function GetSpellCooldown(i)
  local s = Mock.book[i]
  if s and Mock.cdStart and s[2] > 0 then return Mock.cdStart, s[2], 1 end
  return 0, 0, 1
end
function GetComboPoints() return Mock.cp or 0 end
function UnitMana(u) return Mock.mana or 500 end
function UnitManaMax(u) return 1000 end
function UnitPowerType(u) return 0 end
function ShowNameplates() Mock.platesOn = true end

-- A nameplate for a GUID among WorldFrame's children (nampower's GetName(1)).
function Mock.Plate(guid)
  local p = New("Frame", nil, WorldFrame)
  p.plateGuid = guid
  return p
end

function methods:GetNumPoints() return self.points and table.getn(self.points) or 0 end
function methods:GetPoint(i) local p = (self.points or {})[i or 1] or {} return p[1], p[2], p[3], p[4], p[5] end
function methods:ClearAllPoints() self.points = nil self.point = nil end
function methods:SetThumbTexture(t) self.thumb = self.thumb or New("Texture", nil, self) self.thumb.texture = t end
function methods:GetThumbTexture() return self.thumb end
function methods:GetVerticalScrollRange() return 0 end
function methods:GetVerticalScroll() return self.vscroll or 0 end
function methods:SetVerticalScroll(v) self.vscroll = v end
function methods:GetFontString() self.fontstring = self.fontstring or New("FontString", nil, self) return self.fontstring end
function methods:Click() Run(self, "OnClick", "LeftButton") end
