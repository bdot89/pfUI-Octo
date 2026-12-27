if UpsiUI_Skip then return end pfUI:RegisterModule("logsnotice", "vanilla:tbc", function ()
  -- pfUI Octo :: Logs folder notice (3 Dec 2026, Rag: "2.5g on logs", all combat logs - WoWCombatLog, SuperWoW's
  -- WoWRawCombatLog and ClassicAPI's one file per session). User: "when people update can we make them aware of the
  -- log folder with a popup". Shown ONCE per account, a little after login, never in combat. The game cannot read
  -- file sizes (no Lua or DLL call for it), so it says what fills the folder instead of a number, shows whether
  -- combat logging is on right now, and has a button to switch it off.
  --
  -- 5 Dec 2026, the combat log switch (Rag again: 226 MB two days later; user: "for people without octolink which
  -- should be most it needs to be a switch"). One LoggingCombat switch drives all three files, none can be left out:
  --   C.logs.mode   keep  = leave it as it is (default, nothing changes on an update)
  --                 off   = switched off at every login / loading screen
  --                 raids = on inside a raid zone, off everywhere else
  --   With OctoLink switched on (OctoLinkDB.enabled) its raid logging wins: in a raid zone we never turn it off.
  --   C.logs.button a small red "LOG" button while logging is on, click = off (opt-in on existing installs; the
  --                 pop-up shows again once - NOTICE 2 - with the three choices, so everyone meets the switch).
  --   Sizes: ClassicAPI's C_CombatLogReplay.GetLogs lists its own WoWCombatLog-<date> files with their size (shape
  --   from the DLL's doc strings, NOT seen in game); the other two files are about as big again each.
  local NOTICE = 2   -- raise to show it again to everyone

  local function Seen()
    return type(pfUI_cache) == "table" and pfUI_cache.logsNotice == NOTICE
  end
  local function MarkSeen()
    pfUI_cache = pfUI_cache or {}
    pfUI_cache.logsNotice = NOTICE
  end
  local function Logging()
    if type(LoggingCombat) ~= "function" then return false end
    local ok, on = pcall(LoggingCombat)
    return ok and on and on ~= 0 and true or false
  end
  local function SetLogging(on)
    if type(LoggingCombat) == "function" then pcall(LoggingCombat, on and 1 or 0) end
  end
  local function Say(text)
    DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r " .. text)
  end

  local RAID_ZONES = {
    ["Molten Core"] = true, ["Onyxia's Lair"] = true, ["Blackwing Lair"] = true, ["Zul'Gurub"] = true,
    ["Ruins of Ahn'Qiraj"] = true, ["Ahn'Qiraj"] = true, ["Temple of Ahn'Qiraj"] = true, ["Naxxramas"] = true,
    ["The Upper Necropolis"] = true, ["Emerald Sanctum"] = true, ["Tower of Karazhan"] = true,
  }
  local function InRaidZone()
    if type(IsInInstance) == "function" then
      local ok, inside, kind = pcall(IsInInstance)
      if ok and inside and kind == "raid" then return true end
    end
    return RAID_ZONES[GetRealZoneText() or ""] and true or false
  end
  local function OctoLinkOn()
    return type(OctoLinkDB) == "table" and OctoLinkDB.enabled and true or false
  end

  -- ClassicAPI's own log files: count, bytes (nil without ClassicAPI or when the call is not there)
  local function ClassicAPISizes()
    local R = _G.C_CombatLogReplay
    if type(R) ~= "table" or type(R.GetLogs) ~= "function" then return end
    local ok, logs = pcall(R.GetLogs)
    if not ok or type(logs) ~= "table" then return end
    local n, bytes = 0, 0
    for _, l in pairs(logs) do
      if type(l) == "table" then
        n = n + 1
        bytes = bytes + (tonumber(l.size) or 0)
      end
    end
    return n, bytes
  end
  local function MB(bytes)
    if bytes >= 1024 * 1024 * 1024 then return string.format("%.1f GB", bytes / 1073741824) end
    return string.format("%d MB", math.floor(bytes / 1048576 + .5))
  end

  local function Font(parent, size, r, g, b)
    local t = parent:CreateFontString(nil, "OVERLAY")
    t:SetFont(pfUI.font_default, size, "")
    t:SetShadowColor(0, 0, 0, 1)
    t:SetShadowOffset(1, -1)
    t:SetTextColor(r or 1, g or 1, b or 1)
    t:SetJustifyH("LEFT")
    return t
  end
  local function Button(parent, text, w)
    local bt = CreateFrame("Button", nil, parent)
    bt:SetWidth(w)
    bt:SetHeight(22)
    bt:SetBackdrop({ bgFile = "Interface\\BUTTONS\\WHITE8X8", edgeFile = "Interface\\BUTTONS\\WHITE8X8", edgeSize = 1 })
    bt:SetBackdropColor(.07, .12, .18, 1)
    bt:SetBackdropBorderColor(.3, .55, .8, 1)
    bt.text = Font(bt, 11, .8, .9, 1)
    bt.text:SetPoint("CENTER", 0, 0)
    bt.text:SetJustifyH("CENTER")
    bt.text:SetText(text)
    bt:SetScript("OnEnter", function() if not this.picked then this:SetBackdropColor(.12, .22, .32, 1) end end)
    bt:SetScript("OnLeave", function() if not this.picked then this:SetBackdropColor(.07, .12, .18, 1) end end)
    return bt
  end

  local N = {}
  pfUI.logsnotice = N

  N.MODES = {
    { key = "keep",  label = "Leave it",    text = "Logging stays as you or your add-ons set it." },
    { key = "off",   label = "Always off",  text = "Switched off at every login and loading screen." },
    { key = "raids", label = "Raids only",  text = "On inside raids, off everywhere else." },
  }

  -- ---------------------------------------------------------------- the switch
  function N.Apply(quiet)
    local mode = C.logs and C.logs.mode or "keep"
    if mode == "keep" then return end
    local raid = InRaidZone()
    if mode == "raids" and raid then
      if not Logging() then
        SetLogging(true)
        if not quiet then Say("combat logging |cffff5555ON|r (raid). /upsilogs to change.") end
      end
      return
    end
    -- off, or raids outside a raid
    if raid and OctoLinkOn() then return end
    if Logging() then
      SetLogging(false)
      if not quiet then Say("combat logging switched |cff55ff55off|r (your Logs setting). /upsilogs to change.") end
    end
  end

  function N.SetMode(mode)
    C.logs.mode = mode
    N.Apply()
    N.Refresh()
  end

  -- ---------------------------------------------------------------- the LOG button
  function N.BuildButton()
    if N.button then return N.button end
    local b = CreateFrame("Button", "pfOctoLogButton", UIParent)
    N.button = b
    b:SetWidth(34)
    b:SetHeight(16)
    b:SetFrameStrata("MEDIUM")
    if Minimap then b:SetPoint("TOPLEFT", Minimap, "BOTTOMLEFT", 2, -4) else b:SetPoint("TOP", UIParent, "TOP", 0, -4) end
    b:SetBackdrop({ bgFile = "Interface\\BUTTONS\\WHITE8X8", edgeFile = "Interface\\BUTTONS\\WHITE8X8", edgeSize = 1 })
    b:SetBackdropColor(.25, .04, .04, .9)
    b:SetBackdropBorderColor(.9, .25, .25, 1)
    b.text = Font(b, 10, 1, .45, .45)
    b.text:SetPoint("CENTER", 0, 0)
    b.text:SetJustifyH("CENTER")
    b.text:SetText("LOG")
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    b:SetScript("OnClick", function()
      if arg1 == "RightButton" then N.Show() return end
      SetLogging(false)
      Say("combat logging switched |cff55ff55off|r. /upsilogs for the Logs settings.")
      N.Refresh()
    end)
    b:SetScript("OnEnter", function()
      GameTooltip:SetOwner(this, "ANCHOR_BOTTOMLEFT")
      GameTooltip:AddLine("Combat logging is on")
      GameTooltip:AddLine("Every fight is written to the Logs folder (three files), which grows until you delete them.", .9, .9, .9, 1)
      GameTooltip:AddLine("Click: switch it off", .4, 1, .4)
      GameTooltip:AddLine("Right-click: Logs settings", .4, .8, 1)
      GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    b:Hide()
    if pfUI.api and pfUI.api.UpdateMovable then pcall(pfUI.api.UpdateMovable, b) end
    return b
  end

  -- /combatlog and other add-ons switch it without an event: look once a second
  local watch = CreateFrame("Frame")
  watch.wait = 0
  pfUI.api.libclient.Every(watch, 1, function()
    this.wait = this.wait - arg1
    if this.wait > 0 then return end
    this.wait = 1
    local on = Logging()
    if on ~= this.last then
      this.last = on
      N.Refresh()
    end
  end)

  function N.Refresh()
    if C.logs and C.logs.button == "1" and Logging() then
      N.BuildButton():Show()
    elseif N.button then
      N.button:Hide()
    end
    if N.frame and N.frame:IsShown() then N.Status(N.frame) end
  end

  local ev = CreateFrame("Frame")
  ev:RegisterEvent("PLAYER_ENTERING_WORLD")
  ev:RegisterEvent("ZONE_CHANGED_NEW_AREA")
  ev:SetScript("OnEvent", function()
    -- a moment later, so OctoLink and the zone text are settled first
    this.wait = 2
    this:SetScript("OnUpdate", function()
      this.wait = this.wait - arg1
      if this.wait > 0 then return end
      this:SetScript("OnUpdate", nil)
      N.Apply()
      N.Refresh()
    end)
  end)

  -- ---------------------------------------------------------------- the pop-up
  function N.Status(f)
    if Logging() then
      f.status:SetText("Combat logging is |cffff5555ON|r right now - the log grows every fight.")
      f.off:Show()
    else
      f.status:SetText("Combat logging is |cff55ff55off|r right now.")
      f.off:Hide()
    end
    local n, bytes = ClassicAPISizes()
    if n and n > 0 then
      f.sizes:SetText("ClassicAPI's session logs: |cffffd24d" .. n .. " files, " .. MB(bytes) .. "|r "
        .. "|cff888888(the other two files are about as big again)|r")
    else
      f.sizes:SetText("")
    end
    local mode = C.logs and C.logs.mode or "keep"
    for _, bt in ipairs(f.modes) do
      bt.picked = bt.key == mode
      if bt.picked then
        bt:SetBackdropColor(.15, .35, .55, 1)
        bt:SetBackdropBorderColor(.5, .8, 1, 1)
        f.modetext:SetText(bt.text2)
      else
        bt:SetBackdropColor(.07, .12, .18, 1)
        bt:SetBackdropBorderColor(.3, .55, .8, 1)
      end
    end
    f.btncheck.text:SetText((C.logs and C.logs.button == "1" and "|cff55ff55[x]|r" or "|cff888888[  ]|r")
      .. " Red LOG button by the map while logging is on")
  end

  function N.Build()
    if N.frame then return N.frame end
    local f = CreateFrame("Frame", "pfOctoLogsNotice", UIParent)
    f:SetToplevel(true)
    N.frame = f
    f:SetWidth(440)
    f:SetHeight(350)
    f:SetPoint("TOP", UIParent, "TOP", 0, -120)
    f:SetFrameStrata("DIALOG")
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function() this:StartMoving() end)
    f:SetScript("OnDragStop", function() this:StopMovingOrSizing() end)
    f:SetBackdrop({ bgFile = "Interface\\BUTTONS\\WHITE8X8", edgeFile = "Interface\\BUTTONS\\WHITE8X8", edgeSize = 1 })
    f:SetBackdropColor(.05, .055, .065, .95)
    f:SetBackdropBorderColor(.3, .55, .8, 1)
    table.insert(UISpecialFrames, "pfOctoLogsNotice")

    local icon = f:CreateTexture(nil, "ARTWORK")
    icon:SetTexture("Interface\\Icons\\INV_Misc_Note_02")
    icon:SetTexCoord(.08, .92, .08, .92)
    icon:SetWidth(28)
    icon:SetHeight(28)
    icon:SetPoint("TOPLEFT", 12, -12)
    local title = Font(f, 15, .75, .88, 1)
    title:SetPoint("LEFT", icon, "RIGHT", 10, 0)
    title:SetText("Combat logging and your Logs folder")

    local body = Font(f, 11, .88, .89, .92)
    body:SetPoint("TOPLEFT", 14, -52)
    body:SetWidth(412)
    body:SetText("While combat logging is on, every fight is written to the |cffffd24dLogs|r folder three times "
      .. "(|cffffd24dWoWCombatLog|r, SuperWoW's |cffffd24dWoWRawCombatLog|r and ClassicAPI's "
      .. "|cffffd24dWoWCombatLog-date|r files). Nothing cleans them up: one raid night is often 200 MB.\n\n"
      .. "You only need it on to upload raid logs. With the game closed every file there is safe to delete "
      .. "(upload first if you upload).")

    f.status = Font(f, 11, .88, .89, .92)
    f.status:SetPoint("TOPLEFT", body, "BOTTOMLEFT", 0, -10)
    f.status:SetWidth(412)
    f.sizes = Font(f, 11, .88, .89, .92)
    f.sizes:SetPoint("TOPLEFT", f.status, "BOTTOMLEFT", 0, -4)
    f.sizes:SetWidth(412)

    local head = Font(f, 12, .75, .88, 1)
    head:SetPoint("TOPLEFT", f.sizes, "BOTTOMLEFT", 0, -12)
    head:SetText("Combat logging:")
    f.modes = {}
    local prev
    for _, m in ipairs(N.MODES) do
      local mm = m
      local bt = Button(f, mm.label, 110)
      bt.key, bt.text2 = mm.key, mm.text
      if prev then bt:SetPoint("LEFT", prev, "RIGHT", 8, 0) else bt:SetPoint("TOPLEFT", head, "BOTTOMLEFT", 0, -6) end
      bt:SetScript("OnClick", function() N.SetMode(mm.key) end)
      table.insert(f.modes, bt)
      prev = bt
    end
    f.modetext = Font(f, 11, .7, .72, .76)
    f.modetext:SetPoint("TOPLEFT", f.modes[1], "BOTTOMLEFT", 0, -6)
    f.modetext:SetWidth(412)

    f.btncheck = CreateFrame("Button", nil, f)
    f.btncheck:SetWidth(412)
    f.btncheck:SetHeight(18)
    f.btncheck:SetPoint("TOPLEFT", f.modetext, "BOTTOMLEFT", 0, -8)
    f.btncheck.text = Font(f.btncheck, 11, .88, .89, .92)
    f.btncheck.text:SetPoint("LEFT", 0, 0)
    f.btncheck:SetScript("OnClick", function()
      C.logs.button = C.logs.button == "1" and "0" or "1"
      N.Refresh()
      N.Status(f)
    end)

    f.off = Button(f, "Turn combat logging off now", 190)
    f.off:SetPoint("BOTTOMLEFT", 14, 12)
    f.off:SetScript("OnClick", function()
      SetLogging(false)
      N.Refresh()
      N.Status(f)
    end)
    local ok = Button(f, "Got it", 90)
    ok:SetPoint("BOTTOMRIGHT", -14, 12)
    ok:SetScript("OnClick", function() f:Hide() end)

    f:SetScript("OnShow", function() N.Status(this) end)
    f:Hide()
    return f
  end

  function N.Show()
    MarkSeen()
    N.Build():Show()
    N.Status(N.frame)
  end

  -- /pflogs shows it again any time; /pflogs off | raids | keep sets the switch
  _G.SLASH_PFLOGS1 = "/pflogs"
  _G.SlashCmdList["PFLOGS"] = function(msg)
    msg = string.lower(msg or "")
    if msg == "off" or msg == "raids" or msg == "keep" then
      N.SetMode(msg)
      Say("combat logging setting: |cffffd24d" .. msg .. "|r")
      return
    end
    N.Show()
  end

  if Seen() then return end
  local t = CreateFrame("Frame")
  t.wait = 12
  pfUI.api.libclient.Every(t, 1, function()
    this.wait = this.wait - arg1
    if this.wait > 0 then return end
    if UnitAffectingCombat and UnitAffectingCombat("player") then this.wait = 5 return end
    pfUI.api.libclient.Stop(this)
    if not Seen() then N.Show() end
  end)
end)
