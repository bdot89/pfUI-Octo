pfUI:RegisterModule("logsnotice", "vanilla:tbc", function ()
  -- pfUI Octo :: Logs folder notice (3 Dec 2026, Rag: "2.5g on logs", all combat logs - WoWCombatLog, SuperWoW's
  -- WoWRawCombatLog and ClassicAPI's one file per session). User: "when people update can we make them aware of the
  -- log folder with a popup". Shown ONCE per account, a little after login, never in combat. The game cannot read
  -- file sizes (no Lua or DLL call for it), so it says what fills the folder instead of a number, shows whether
  -- combat logging is on right now, and has a button to switch it off.
  local NOTICE = 1   -- raise to show it again to everyone

  local function Seen()
    return type(pfUI_cache) == "table" and pfUI_cache.logsNotice == NOTICE
  end
  local function MarkSeen()
    pfUI_cache = pfUI_cache or {}
    pfUI_cache.logsNotice = NOTICE
  end
  local function Logging()
    return type(LoggingCombat) == "function" and LoggingCombat() and true or false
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
    bt:SetScript("OnEnter", function() this:SetBackdropColor(.12, .22, .32, 1) end)
    bt:SetScript("OnLeave", function() this:SetBackdropColor(.07, .12, .18, 1) end)
    return bt
  end

  local N = {}
  pfUI.logsnotice = N

  function N.Status(f)
    if Logging() then
      f.status:SetText("Combat logging is |cffff5555ON|r right now - the log grows every fight.")
      f.off:Show()
    else
      f.status:SetText("Combat logging is |cff55ff55off|r right now.")
      f.off:Hide()
    end
  end

  function N.Build()
    if N.frame then return N.frame end
    local f = CreateFrame("Frame", "pfOctoLogsNotice", UIParent)
    N.frame = f
    f:SetWidth(420)
    f:SetHeight(250)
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
    title:SetText("Check your Logs folder")

    local body = Font(f, 11, .88, .89, .92)
    body:SetPoint("TOPLEFT", 14, -52)
    body:SetWidth(392)
    body:SetText("Combat logs are saved in the |cffffd24dLogs|r folder inside your game folder, and they are never "
      .. "cleaned up. One player's folder had grown to |cffffd24d2.5 GB|r.\n\n"
      .. "Files to look for: |cffffd24dWoWCombatLog|r, |cffffd24dWoWRawCombatLog|r and "
      .. "|cffffd24dWoWCombatLog-date|r files.\n\n"
      .. "With the game closed they are all safe to delete. If you upload raid logs, upload them first.")

    f.status = Font(f, 11, .88, .89, .92)
    f.status:SetPoint("TOPLEFT", body, "BOTTOMLEFT", 0, -10)
    f.status:SetWidth(392)

    f.off = Button(f, "Turn combat logging off", 170)
    f.off:SetPoint("BOTTOMLEFT", 14, 12)
    f.off:SetScript("OnClick", function()
      if type(LoggingCombat) == "function" then LoggingCombat(0) end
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
  end

  -- /pflogs shows it again any time
  _G.SLASH_PFLOGS1 = "/pflogs"
  _G.SlashCmdList["PFLOGS"] = function() N.Show() end

  if Seen() then return end
  local t = CreateFrame("Frame")
  t.wait = 12
  t:SetScript("OnUpdate", function()
    this.wait = this.wait - arg1
    if this.wait > 0 then return end
    if UnitAffectingCombat and UnitAffectingCombat("player") then this.wait = 5 return end
    this:SetScript("OnUpdate", nil)
    if not Seen() then N.Show() end
  end)
end)
