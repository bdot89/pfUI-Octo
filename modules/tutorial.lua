if UpsiUI_Skip then return end pfUI:RegisterModule("tutorial", "vanilla:tbc", function ()
  -- pfUI Octo :: "First steps" (24 Dec 2026, Bread: "not very intuitive to the uninitiated ... a more in-depth tutorial
  -- would be good too"; user: "Build it"). A small card at the side that has a new player DO the five things everything
  -- else rests on, and ticks each one off when it was done: open the options, move a frame, right-click a preview, add
  -- an extra, and where to go when it is too much. It never moves on by itself and changes no setting.
  -- Shown once, after the installer of a new character (firstrun.lua, pfUI_init.tour); never by itself on a character
  -- that had pfUI before. Again: Home > First steps, /pfui tutorial.
  -- pfUI_init.tourstep = the step it is on: kept over a reload (picking parts reloads), nil = closed or finished.
  local B = pfUI.octoui
  local W = B and B.W
  if not W then return end
  local O = B.Options
  local TU = { at = 0 }
  pfUI.tutorial = TU

  local function Options(key)
    if pfUI.unlock and pfUI.unlock:IsShown() then pfUI.unlock:Hide() end
    if O and O.Open then O:Open(key) end
  end
  local function OptionsShown() return pfUI.gui and pfUI.gui:IsShown() and true or false end
  local function LayoutShown() return pfUI.unlock and pfUI.unlock:IsShown() and true or false end

  -- key, title, text, button + what it does, done() = true once the player has done it, start() when the step comes up
  TU.STEPS = {
    { key = "open", title = "Open the options",
      text = "Type |cffffffff/upsiui|r in chat, or click the UpsiUI button at your minimap.\n\nEverything can be changed in that window.",
      button = "Open it for me", go = function() Options("home") end, done = OptionsShown },
    { key = "move", title = "Move something",
      text = "Click |cffffffffMove Frames|r, then drag any box where you want it. Close it again when you are happy.\n\n"
        .. "|cffffffff/moveui|r does the same.",
      button = "Move frames", go = function() if O and O.MoveFrames then O.MoveFrames() end end,
      start = function() TU.moving = nil end,
      done = function()
        if LayoutShown() then TU.moving = true return false end
        return TU.moving and true or false
      end },
    { key = "preview", title = "Right-click a preview",
      text = "Most pages show a picture of what they change. |cffffffffRight-click|r a part of it, like the health bar, "
        .. "and its settings open right there.\n\nA left click goes to its full settings.",
      button = "Show me one", go = function() Options("ufframes") end,
      start = function() W.menuSeen = nil end,
      done = function() return W.menuSeen and true or false end },
    { key = "parts", title = "Add only what you want",
      text = "A new character starts with the extras off. Meters, cooldowns, totems and the rest wait under "
        .. "|cffffffffHome > Quick setup > Pick parts|r.\n\nAdd one at a time, whenever you like.",
      button = "Show me where", go = function() Options("home") end },
    { key = "help", title = "Lost, or too much?",
      text = "The |cffffffffsearch box|r in the options finds any setting by name.\n\n|cffffffffHome > Quick setup > Minimal|r "
        .. "turns every extra part off again.\n\nSee these steps again: |cffffffff/upsiui tutorial|r" },
  }

  local function Build()
    local f = CreateFrame("Frame", "pfTutorial", UIParent)
    f:SetWidth(300)
    f:SetHeight(216)
    f:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 20, -130)
    -- (over the options window and layout mode: both are used while it is up)
    f:SetFrameStrata("FULLSCREEN_DIALOG")
    f:SetFrameLevel(60)
    f:SetToplevel(true)
    f:SetClampedToScreen(true)
    f:EnableMouse(true)
    f:SetMovable(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function() this:StartMoving() end)
    f:SetScript("OnDragStop", function() this:StopMovingOrSizing() end)
    local C = W.C
    W.Flat(f, C.panel, 1, C.accent)
    f.count = W.Font(f:CreateFontString(nil, "OVERLAY"), 10, C.dim[1], C.dim[2], C.dim[3])
    f.count:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -10)
    f.title = W.Font(f:CreateFontString(nil, "OVERLAY"), 14, C.accent[1], C.accent[2], C.accent[3])
    f.title:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -26)
    f.text = W.Font(f:CreateFontString(nil, "OVERLAY"), 11, C.text[1], C.text[2], C.text[3])
    f.text:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -50)
    f.text:SetWidth(276)
    f.text:SetJustifyH("LEFT")
    f.text:SetJustifyV("TOP")
    f.ok = W.Font(f:CreateFontString(nil, "OVERLAY"), 11, .33, .87, .4)
    f.ok:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 12, 44)
    f.close = W.Button(f, "x", 18, 18)
    f.close:SetPoint("TOPRIGHT", f, "TOPRIGHT", -8, -8)
    f.close:SetScript("OnClick", function() TU.Stop() end)
    f.back = W.Button(f, "Back", 60, 22)
    f.back:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 12, 12)
    f.back:SetScript("OnClick", function() TU.Step(TU.at - 1) end)
    f.go = W.Button(f, "", 126, 22)
    f.go:SetPoint("LEFT", f.back, "RIGHT", 8, 0)
    f.go:SetScript("OnClick", function() local s = TU.STEPS[TU.at] if s and s.go then s.go() end end)
    f.next = W.Button(f, "Next", 74, 22)
    f.next:SetPoint("LEFT", f.go, "RIGHT", 8, 0)
    f.next:SetScript("OnClick", function() TU.Step(TU.at + 1) end)
    -- (only while the card is up)
    f:SetScript("OnUpdate", function()
      this.wait = (this.wait or 0) + (arg1 or 0)
      if this.wait < .25 then return end
      this.wait = 0
      TU.Check()
    end)
    f:Hide()
    TU.frame = f
  end

  -- was this step done? Ticked once, and stays ticked
  function TU.Check()
    local s, f = TU.STEPS[TU.at], TU.frame
    if not s or not f or TU.did or not s.done or not s.done() then return end
    TU.did = true
    f.ok:SetText("Done! Click Next.")
    f.ok:Show()
    W.Pick(f.next, true)
  end

  function TU.Step(i)
    if i > table.getn(TU.STEPS) then TU.Stop() return end
    if i < 1 then i = 1 end
    if not TU.frame then Build() end
    local s, f = TU.STEPS[i], TU.frame
    TU.at, TU.did = i, nil
    pfUI_init.tourstep = i
    if s.start then s.start() end
    f.count:SetText(W.T("First steps") .. "  " .. i .. " / " .. table.getn(TU.STEPS))
    f.title:SetText(s.title)
    f.text:SetText(s.text)
    -- (bigger window text, /pfui text: fewer words a line and higher lines)
    local big = W.TextScale()
    f.text:SetHeight(98 * big * big)
    f:SetHeight(118 + 98 * big * big)
    f.ok:Hide()
    W.Pick(f.next, false)
    f.next.label:SetTextColor(W.C.text[1], W.C.text[2], W.C.text[3])
    f.next:SetText(i == table.getn(TU.STEPS) and "Finish" or "Next")
    if i == 1 then f.back:Hide() else f.back:Show() end
    if s.button then f.go:SetText(s.button) f.go:Show() else f.go:Hide() end
    f:Show()
    TU.Check()
  end

  function TU.Start() TU.Step(1) end
  function TU.Stop()
    pfUI_init.tourstep = nil
    if TU.frame then TU.frame:Hide() end
  end

  -- a reload in the middle of it (picked parts, a setting that needs one): on where it was
  local late = CreateFrame("Frame")
  late:RegisterEvent("PLAYER_ENTERING_WORLD")
  late:SetScript("OnEvent", function()
    this:UnregisterAllEvents()
    local i = tonumber(pfUI_init.tourstep)
    if i and not (TU.frame and TU.frame:IsShown()) then TU.Step(i) end
  end)
end)
