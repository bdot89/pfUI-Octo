if UpsiUI_Skip then return end -- load pfUI environment
setfenv(1, pfUI:GetEnvironment())
if pfUI.expansion ~= "vanilla" then return end

-- [[ Constants ]]--
CASTBAR_EVENT_CAST_DELAY = "SPELLCAST_DELAYED"
CASTBAR_EVENT_CHANNEL_DELAY = "SPELLCAST_CHANNEL_UPDATE"
CASTBAR_EVENT_CAST_START = "SPELLCAST_START"
CASTBAR_EVENT_CHANNEL_START = "SPELLCAST_CHANNEL_START"

EVENTS_MINIMAP_ZONE_UPDATE = {"PLAYER_ENTERING_WORLD", "MINIMAP_ZONE_CHANGED"}

MICRO_BUTTONS = {
  'CharacterMicroButton', 'SpellbookMicroButton', 'TalentMicroButton',
  'QuestLogMicroButton', 'SocialsMicroButton', 'WorldMapMicroButton',
  'MainMenuMicroButton', 'HelpMicroButton',
}

NAMEPLATE_OBJECTORDER = { "border", "glow", "name", "level", "levelicon", "raidicon" }

NAMEPLATE_FRAMETYPE = "Button"

MINIMAP_TRACKING_FRAME = _G.MiniMapTrackingFrame

FRIENDS_NAME_LOCATION = "ButtonTextNameLocation"

COOLDOWN_FRAME_TYPE = "Model"
LOOT_BUTTON_FRAME_TYPE = "LootButton"

PLAYER_BUFF_START_ID = -1

ACTIONBAR_SECURE_TEMPLATE_BAR = nil
ACTIONBAR_SECURE_TEMPLATE_BUTTON = nil
UNITFRAME_SECURE_TEMPLATE = nil

--[[ Vanilla API Extensions ]]--
function hooksecurefunc(tbl, name, func, prepend)
  if type(tbl) == "string" then
    prepend, func, name, tbl = func, name, tbl, _G
  end

  if not tbl or not tbl[name] then return end

  -- (12 Dec 2026, Big Ouwl + Origummy: "QuestFrame.lua:620: attempt to index local 'fontString'") Each hook keeps
  -- its own old / new in the closure. They used to live in pfUI.hooks[tostring(func)], so one handler hooked onto
  -- two functions made every wrapper call the LAST function's original (1.4.44's quest skin hooked 8 with one
  -- handler: every quest panel ran QuestFrame_SetTextColor with no text). pfUI.hooks still lists them.
  local old, new = tbl[name], func
  local hook

  if prepend then
    hook = function(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16)
      new(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16)
      return old(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16)
    end
  else
    hook = function(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16)
      local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16 = old(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16)
      new(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16)
      return r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16
    end
  end

  pfUI.hooks[tostring(func)] = { old = old, new = new, ["function"] = hook }
  tbl[name] = hook
end

do -- GetItemInfo
  -- (25 Dec 2026: the equipment slot and the icon went missing here, so nobody in this environment could ask for them)
  function GetItemInfo(item)
    if not item then return end
    local name, link, rarity, minlevel, itype, isubtype, stack, equip, texture = _G.GetItemInfo(item)
    return name, link, rarity, nil, minlevel, itype, isubtype, stack, equip, texture
  end
end

do -- RunMacroText
  local obj = { ["GetText"] = function(self) return self.text end }
  obj = setmetatable(obj, {__index = function(tab,key)
    local value = function() return end
    rawset(tab,key,value)
    return value
  end})

  function RunMacroText(text)
    obj.text = text
    ChatEdit_ParseText(obj, 1)
  end
end

do -- octo (29 Oct 2026): OctoWoW's own TargetFrame.lua decodes the server's "TW_Debuff"
  -- addon messages with its FrameXML json.lua. A message without text made it print
  -- "expected argument of type string, got nil" / "json.lua:166 ... strlen" in chat
  -- (reported in group combat). Empty or broken ones are skipped now.
  local handle = _G.HandleMessage
  if type(handle) == "function" and _G.json and _G.json.decode then
    _G.HandleMessage = function(msg)
      if type(msg) ~= "string" or msg == "" then return end
      local ok, decoded = pcall(_G.json.decode, msg)
      if not ok or type(decoded) ~= "table" then return end
      return handle(msg)
    end
  end
end
