if UpsiUI_Skip then return end pfUI:RegisterModule("focus", "vanilla:tbc", function ()
  -- do not go further on disabled UFs
  if C.unitframes.disable == "1" then return end

  pfUI.uf.focus = pfUI.uf:CreateUnitFrame("Focus", nil, C.unitframes.focus, .2)
  pfUI.uf.focus:UpdateFrameSize()
  pfUI.uf.focus:SetPoint("BOTTOMLEFT", UIParent, "BOTTOM", 220, 220)
  UpdateMovable(pfUI.uf.focus)
  pfUI.uf.focus:Hide()

  pfUI.uf.focustarget = pfUI.uf:CreateUnitFrame("FocusTarget", nil, C.unitframes.focustarget, .2)
  pfUI.uf.focustarget:UpdateFrameSize()
  pfUI.uf.focustarget:SetPoint("BOTTOMLEFT", pfUI.uf.focus, "TOP", 0, 10)
  UpdateMovable(pfUI.uf.focustarget)
  pfUI.uf.focustarget:Hide()

  -- octo: ClassicAPI's real focus unit (FocusUnit / ClearFocus, its own /focus,
  -- PLAYER_FOCUS_CHANGED, kept over /reload; the ClassicAPI pfUI fork is built
  -- on it). The frames show "focus" / "focustarget" whichever /focus set it.
  -- SuperWoW's GUID focus and the name emulation stay for clients without it.
  if C_UnitAuras and _G.FocusUnit and _G.ClearFocus then
    local function Follow()
      local f, ft = pfUI.uf.focus, pfUI.uf.focustarget
      if UnitExists("focus") then
        f.unitname, f.label, f.id = nil, "focus", ""
        ft.unitname, ft.label, ft.id = nil, "focustarget", ""
      elseif f.label == "focus" then
        f.unitname, f.label, f.id = nil, nil, nil
        ft.unitname, ft.label, ft.id = nil, nil, nil
        return
      else
        return
      end
      f.instantRefresh, ft.instantRefresh = true, true
      pfUI.uf:RefreshUnit(f, "all")
      pfUI.uf:RefreshUnit(ft, "all")
    end
    -- (6 Dec 2026, Discord exotico: "/focus ... the frame doesn't show up at all ... after /rl the focus appears")
    -- PLAYER_FOCUS_CHANGED did not reach this frame when /focus was typed, so the frame only caught up at the next
    -- loading screen. Now /focus and /clearfocus call Follow themselves, and a light watcher (5 times a second,
    -- one UnitExists) catches a focus set or lost any other way (ClassicAPI's own /focus, the unit going away).
    pfUI.uf.focus.octoFollow = Follow
    local follow = CreateFrame("Frame")
    pcall(follow.RegisterEvent, follow, "PLAYER_FOCUS_CHANGED")
    follow:RegisterEvent("PLAYER_ENTERING_WORLD")
    follow:SetScript("OnEvent", Follow)
    local had, wait = nil, 0
    follow:SetScript("OnUpdate", function()
      wait = wait - (arg1 or 0)
      if wait > 0 then return end
      wait = .2
      local has = UnitExists("focus") and true or false
      if has ~= had then
        had = has
        Follow()
      end
    end)
  end
end)

-- register focus emulation commands for vanilla
if pfUI.client > 11200 then return end
SLASH_PFFOCUS1, SLASH_PFFOCUS2 = '/focus', '/pffocus'
function SlashCmdList.PFFOCUS(msg)
  if not pfUI.uf or not pfUI.uf.focus then return end

  -- ClassicAPI: the real focus. (6 Dec 2026) The frame is updated at once; /focus with no target, or on the unit
  -- that is already the focus, takes the focus away (as the player expected: "you can't remove it by typing /focus
  -- again").
  -- (6 Dec 2026, user: "worked once ... when i tryed to change to another focus it vanished") The same-unit check
  -- no longer asks UnitIsUnit("target", "focus") and the frame no longer waits for ClassicAPI to report the new focus:
  -- it compares what the frame shows (GUIDs with SuperWoW, else names) and points the frame at the target itself -
  -- ClassicAPI's "focus" when that already is the target, else the target's GUID (SuperWoW), else its name.
  if msg == "" and C_UnitAuras and _G.FocusUnit then
    local f, ft = pfUI.uf.focus, pfUI.uf.focustarget
    if not UnitExists("target") then
      SlashCmdList.PFCLEARFOCUS("")
      return
    end
    local _, tguid = UnitExists("target")
    local shown = f:IsShown() and (f.label or f.unitname) and (f.label and (f.label .. (f.id or "")) or nil)
    local same = false
    if shown then
      local _, fguid = UnitExists(shown)
      if tguid and fguid then same = tguid == fguid
      else same = UnitName(shown) ~= nil and UnitName(shown) == UnitName("target") end
    elseif f:IsShown() and f.unitname then
      same = strlower(UnitName("target") or "") == f.unitname
    end
    if same then
      SlashCmdList.PFCLEARFOCUS("")
      return
    end
    pcall(_G.FocusUnit, "target")
    local _, fguid = UnitExists("focus")
    if UnitExists("focus") and (not tguid or not fguid or fguid == tguid) then
      f.unitname, f.label, f.id = nil, "focus", ""
      ft.unitname, ft.label, ft.id = nil, "focustarget", ""
    elseif tguid then
      f.unitname, f.label, f.id = nil, tguid, ""
      ft.unitname, ft.label, ft.id = nil, tguid .. "target", ""
    else
      f.label, f.id = nil, nil
      ft.label, ft.id = nil, nil
      f.unitname = strlower(UnitName("target"))
    end
    f.instantRefresh, ft.instantRefresh = true, true
    pfUI.uf:RefreshUnit(f, "all")
    pfUI.uf:RefreshUnit(ft, "all")
    return
  end

  if msg ~= "" then
    pfUI.uf.focus.unitname = strlower(msg)
  elseif UnitName("target") then
    pfUI.uf.focus.unitname = strlower(UnitName("target"))
  else
    pfUI.uf.focus.unitname = nil
    pfUI.uf.focus.label = nil
  end
end

SLASH_PFCLEARFOCUS1, SLASH_PFCLEARFOCUS2 = '/clearfocus', '/pfclearfocus'
function SlashCmdList.PFCLEARFOCUS(msg)
  if C_UnitAuras and _G.ClearFocus then _G.ClearFocus() end
  if pfUI.uf and pfUI.uf.focus then
    pfUI.uf.focus.unitname = nil
    pfUI.uf.focus.label = nil
    pfUI.uf.focus.id = nil
  end

  if pfUI.uf and pfUI.uf.focustarget then
    pfUI.uf.focustarget.unitname = nil
    pfUI.uf.focustarget.label = nil
    pfUI.uf.focustarget.id = nil
  end
  -- (6 Dec 2026) hide them now, not at the next refresh
  if pfUI.uf and pfUI.uf.focus then pfUI.uf.focus:Hide() end
  if pfUI.uf and pfUI.uf.focustarget then pfUI.uf.focustarget:Hide() end
end

SLASH_PFCASTFOCUS1, SLASH_PFCASTFOCUS2 = '/castfocus', '/pfcastfocus'
function SlashCmdList.PFCASTFOCUS(msg)
  if not pfUI.uf.focus or not pfUI.uf.focus:IsShown() then
    UIErrorsFrame:AddMessage(SPELL_FAILED_BAD_TARGETS, 1, 0, 0)
    return
  end

  local skiptarget = false
  local player = UnitIsUnit("target", "player")
  local unitname = ""

  if pfUI.uf.focus.label and UnitIsUnit("target", pfUI.uf.focus.label .. pfUI.uf.focus.id) then
    skiptarget = true
  else
    pfScanActive = true
    if pfUI.uf.focus.label and pfUI.uf.focus.id then
      unitname = UnitName(pfUI.uf.focus.label .. pfUI.uf.focus.id)
      TargetUnit(pfUI.uf.focus.label .. pfUI.uf.focus.id)
    else
      unitname = pfUI.uf.focus.unitname
      TargetByName(pfUI.uf.focus.unitname, true)
    end

    if strlower(UnitName("target")) ~= strlower(unitname) then
      pfScanActive = nil
      TargetLastTarget()
      UIErrorsFrame:AddMessage(SPELL_FAILED_BAD_TARGETS, 1, 0, 0)
      return
    end
  end

  local func = loadstring(msg or "")
  if func then
    func()
  else
    CastSpellByName(msg)
  end

  if skiptarget == false then
    pfScanActive = nil
    if player then
      TargetUnit("player")
    else
      TargetLastTarget()
    end
  end
end

SLASH_PFSWAPFOCUS1, SLASH_PFSWAPFOCUS2 = '/swapfocus', '/pfswapfocus'
function SlashCmdList.PFSWAPFOCUS(msg)
  if not pfUI.uf or not pfUI.uf.focus then return end

  local oldunit = UnitExists("target") and strlower(UnitName("target"))
  if oldunit and pfUI.uf.focus.unitname then
    TargetByName(pfUI.uf.focus.unitname)
    pfUI.uf.focus.unitname = oldunit
  end
end
