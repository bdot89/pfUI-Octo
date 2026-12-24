if UpsiUI_Skip then return end pfUI:RegisterModule("dll-check", "vanilla", function ()
  -- pfUI Octo :: are your DLLs up to date (10 Dec 2026, user: "add a warning in the pfUI, UI that warns people if
  -- anything in their dlls is out of date"). Each DLL that tells the game its version is held against the one this
  -- pfUI Octo was made with (DC.NEWEST = the pins in tools\install_dlls.ps1; tests\dllcheck.lua fails when they
  -- differ, so raise both together). Warned by: a box after login, a red card on the Home page, Settings > DLLs.
  -- An add-on cannot read files, so a DLL that does not tell its version (AuctionQueryThrottle) is only
  -- listed. A DLL that is not there is never a warning: all of them are optional.
  local DC = {}
  pfUI.dllcheck = DC
  local LINK = "https://github.com/bdot89/OctoInstaller"

  DC.NEWEST = { DucielPerf = "1.0.1", ClassicAPI = "1.25.2", SuperWoW = "2.2", nampower = "5.0.1", UnitXP_SP3 = "94" }

  -- -1 a is older, 0 the same, 1 newer ("1.0" = "1.0.0")
  function DC.Compare(a, b)
    local pa, pb = {}, {}
    for n in string.gfind(tostring(a), "%d+") do table.insert(pa, tonumber(n)) end
    for n in string.gfind(tostring(b), "%d+") do table.insert(pb, tonumber(n)) end
    for i = 1, math.max(table.getn(pa), table.getn(pb)) do
      local x, y = pa[i] or 0, pb[i] or 0
      if x ~= y then return x < y and -1 or 1 end
    end
    return 0
  end

  local function Fn(name) return type(_G[name]) == "function" end
  -- here() = the DLL is in the game; ver() = its version, "old" when it is from before it had one, nil = cannot say
  DC.LIST = {
    { name = "DucielPerf", what = "BigWigs' danger areas, faster loading, crash fixes",
      here = function() return pfUI.perf and pfUI.perf.HasDuciel and pfUI.perf.HasDuciel() end,
      ver = function() return pfUI.perf.DucielVersion() end },
    { name = "ClassicAPI", what = "auras, casts, gear and the combat log",
      here = function() return _G.C_UnitAuras ~= nil end,
      ver = function()
        local v = _G.CLASSIC_API_VERSION
        if v == nil then return "old" end
        if type(v) == "string" and string.find(v, "%d+%.%d+") then return v end
        v = tonumber(v)
        if v then return string.format("%d.%d.%d", math.floor(v / 10000), math.floor(math.mod(v, 10000) / 100), math.mod(v, 100)) end
      end },
    { name = "SuperWoW", what = "focus and casts of everyone around you",
      here = function() return _G.SUPERWOW_VERSION ~= nil end,
      ver = function() return tostring(_G.SUPERWOW_VERSION) end },
    { name = "nampower", what = "spell queueing, no gap from your ping",
      here = function() return Fn("QueueSpellByName") or Fn("GetNampowerVersion") end,
      ver = function()
        if not Fn("GetNampowerVersion") then return "old" end
        local a, b, c = _G.GetNampowerVersion()
        if tonumber(a) then return a .. "." .. (b or 0) .. "." .. (c or 0) end
      end },
    { name = "UnitXP_SP3", what = "exact range and line of sight", here = function() return pfUI.unitxp and pfUI.unitxp.Here() end,
      ver = function() return pfUI.unitxp.Version() end },
  }

  -- one line per DLL: { name, what, state = "ok" | "old" | "unknown" | "none", ver, newest }
  function DC.Scan()
    local out = {}
    for _, d in ipairs(DC.LIST) do
      local r = { name = d.name, what = d.what, newest = DC.NEWEST[d.name], state = "none" }
      if d.here() then
        local ok, v = true, nil
        if d.ver then ok, v = pcall(d.ver) end
        if not ok or type(v) ~= "string" or (v ~= "old" and not string.find(v, "%d")) then r.state = "unknown"
        elseif v == "old" then r.state, r.ver = "old", "very old"
        else
          r.ver = v
          r.state = DC.Compare(v, r.newest) < 0 and "old" or "ok"
        end
      end
      table.insert(out, r)
    end
    return out
  end
  function DC.Old()
    local out = {}
    for _, r in ipairs(DC.Scan()) do if r.state == "old" then table.insert(out, r) end end
    return out
  end
  function DC.Line(r)
    return "|cffffffff" .. r.name .. "|r  |cffff6655" .. r.ver .. "|r  ->  |cff59d973" .. r.newest .. "|r"
  end

  function DC.HowTo()
    local PC = pfUI.perfpc or (pfUI.perf and pfUI.perf.pc)
    if PC and PC.OnMac and PC.OnMac() then
      return "Close the game, run |cffffd100install-linux.sh|r from the Octo Installer in Terminal (it works on a Mac), then start the game again. "
        .. "The line to paste is on the Octo Installer's page, under Mac."
    end
    if PC and PC.OnLinux and PC.OnLinux() then
      return "Close the game, run |cffffd100install-linux.sh|r from the Octo Installer, then start the game again."
    end
    return "Close the game, open the |cffffd100Octo Installer|r, press Install on its DLLs tab, then start the game again. "
      .. "No Octo Installer? Run |cffffd100Install UpsiUI DLLs.bat|r in your Interface\\AddOns\\UpsiUI (or pfUI) folder. "
      .. "Mac or Linux? Use |cffffd100install-linux.sh|r: how is on the Octo Installer's page."
  end

  -- ---------------------------------------------------------------- the options

  local B = pfUI.octoui
  local W = B and B.W
  local O = B and B.Options
  function DC.OpenPage() if O and O.Open then O:Open("stdlls") end end

  -- the red card, for the Home page and this page (nothing when all is well)
  function DC.Card(p)
    local old = DC.Old()
    if table.getn(old) == 0 then return end
    W.Card(p, "Your DLLs are out of date", { icon = "Interface\\Icons\\INV_Misc_Bomb_04" })
    for _, r in ipairs(old) do W.Note(p, DC.Line(r), 10, true) end
    W.Note(p, "Old DLLs are a common cause of crashes and of things not working. " .. DC.HowTo(), 10)
    return true
  end

  if W and O and O.AddPage then
    O:AddPage("Settings", "stdlls", "DLLs", function(p)
      W.Heading(p, "DLLs", { about = "The small game files UpsiUI works with. All are optional; what is here should be up to date." })
      if DC.Card(p) and W.EditBox then
        W.Buttons(p, { { "Link to the Octo Installer", function()
          local eb = DC.link
          if eb:IsShown() then eb:Hide() else eb:Show() eb:SetText(LINK) eb:SetFocus() eb:HighlightText() end
        end, 200, "Shows its address: press Ctrl+C to copy it.", role = "go" } })
        local row = W.Row(p, 24, 0, 6)
        DC.link = W.EditBox(row, 420)
        DC.link:SetPoint("LEFT", row, "LEFT", 4, 0)
        DC.link:SetScript("OnEscapePressed", function() this:ClearFocus() this:Hide() end)
        DC.link:Hide()
      end
      -- (21 Dec 2026, Tripd: "not showing me the dlls, like they are not loading at all") with none found, say the
      -- usual reason: the game was started by WoW.exe, so VanillaFixes never read dlls.txt.
      local scan, found = DC.Scan(), 0
      for _, r in ipairs(scan) do if r.state ~= "none" then found = found + 1 end end
      if found == 0 then
        W.Card(p, "No DLLs loaded", { icon = "Interface\\Icons\\INV_Misc_QuestionMark" })
        W.Note(p, "None of the DLLs is running in this game. Installed ones load only when the game is started through "
          .. "|cffffd100VanillaFixes|r: start it with the |cffffd100OctoLauncher|r's Play button or the |cffffd100Play OctoWoW|r "
          .. "shortcut on your desktop, never by opening WoW.exe itself. Started it that way already? Then check: "
          .. "|cffffd100dlls.txt|r next to WoW.exe lists them and the .dll files are there; your antivirus did not "
          .. "quarantine them (Windows Security > Protection history); and when VanillaFixes asks about a changed DLL "
          .. "list, answer Yes. Not installed yet? " .. DC.HowTo(), 10)
      end
      W.Card(p, "What is in your game")
      for _, r in ipairs(scan) do
        local s
        if r.state == "ok" then s = "|cff59d973up to date|r  |cff999999" .. r.ver .. "|r"
        elseif r.state == "old" then s = "|cffff6655out of date|r  |cff999999" .. r.ver .. ", the new one is " .. r.newest .. "|r"
        elseif r.state == "unknown" then s = "|cffffd24dfound|r  |cff999999it does not tell its version: the Octo Installer checks it|r"
        else s = "|cff999999not in your game (optional)|r" end
        W.Note(p, "|cffffffff" .. r.name .. "|r  " .. s .. "\n|cff999999" .. r.what .. "|r", 10)
      end
      W.Check(p, "Warn me about old DLLs", "A box after you log in when one of your DLLs is older than the one this UpsiUI was "
        .. "made with. At most once a day.", function() return C.perf.dllalert ~= "0" end, function(v) C.perf.dllalert = v and "1" or "0" end)
    end)
  end

  -- ---------------------------------------------------------------- the box after login

  function DC.Toast(old)
    local b = DC.toast
    if not b then
      b = CreateFrame("Frame", "pfOctoDllAlert", UIParent)
      DC.toast = b
      b:SetWidth(400)
      b:SetPoint("TOP", UIParent, "TOP", 0, -140)
      b:SetFrameStrata("DIALOG")
      if pfUI.api.CreateBackdrop then pfUI.api.CreateBackdrop(b) end
      b.text = b:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
      b.text:SetPoint("TOP", b, "TOP", 0, -12)
      b.text:SetWidth(376)
      local function Btn(label, x, fn)
        local bt = CreateFrame("Button", nil, b, "UIPanelButtonTemplate")
        bt:SetWidth(150)
        bt:SetHeight(24)
        bt:SetPoint("BOTTOM", b, "BOTTOM", x, 12)
        bt:SetText(label)
        bt:SetScript("OnClick", fn)
        if pfUI.api.SkinButton then pcall(pfUI.api.SkinButton, bt) end
        return bt
      end
      b.show = Btn("How to update", -80, function() DC.toast:Hide() DC.OpenPage() end)
      b.later = Btn("Later", 80, function() DC.toast:Hide() end)
    end
    local t = "|cff33b3ffUpsi|cffffffffUI|r: your DLLs are out of date\n"
    for _, r in ipairs(old) do t = t .. "\n" .. DC.Line(r) end
    b.text:SetText(t .. "\n\nOld DLLs can crash your game.")
    b:SetHeight(104 + 14 * table.getn(old))
    b:Show()
  end
  -- once a day for the same DLLs; something new out of date is told at once
  function DC.Alert()
    if C.perf.dllalert == "0" then return end
    local old = DC.Old()
    _G.pfUI_cache = _G.pfUI_cache or {}
    if table.getn(old) == 0 then _G.pfUI_cache.dllalert = nil return end
    local sig = _G.date("%Y-%m-%d")
    for _, r in ipairs(old) do sig = sig .. "," .. r.name .. " " .. r.ver .. " " .. r.newest end
    if _G.pfUI_cache.dllalert == sig then return end
    _G.pfUI_cache.dllalert = sig
    DC.Toast(old)
    return true
  end
  local ev = CreateFrame("Frame")
  ev:RegisterEvent("PLAYER_ENTERING_WORLD")
  ev:SetScript("OnEvent", function()
    this:UnregisterEvent("PLAYER_ENTERING_WORLD")
    this.at = GetTime() + 12
    this:SetScript("OnUpdate", function()
      if GetTime() < this.at then return end
      -- (not in a fight, and not over the update window or the performance box)
      local other = _G.pfOctoPerfAlert
      if (UnitAffectingCombat and UnitAffectingCombat("player")) or (other and other:IsShown()) then this.at = GetTime() + 15 return end
      this:SetScript("OnUpdate", nil)
      pcall(DC.Alert)
    end)
  end)
end)
