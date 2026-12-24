if UpsiUI_Skip then return end pfUI:RegisterModule("weirdutils-bar", "vanilla", function ()
  -- pfUI Octo :: a small on-screen bar for WeirdUtils' world markers
  -- (29 Oct 2026; user: "a small UI for the marks that you can move and lock
  -- ... clickable marks that you can place on yourself or on your cursor").
  -- Left-click a mark = on you; right-click = armed, your next left-click on
  -- the ground puts it there; Shift-click = remove that mark. Off by default:
  -- C.weirdutils.bar, lock in C.weirdutils.lock (WeirdUtils page).
  -- WeirdUtils functions are called directly, never through pcall (that
  -- crashed the client, see weirdutils-options.lua).
  C.weirdutils = C.weirdutils or {}
  local S = C.weirdutils
  if S.bar == nil then S.bar = "0" end
  if S.lock == nil then S.lock = "0" end
  -- (5 Dec 2026, user: "add options to make this bar show on hover etc bigger smaller all the stuff ... right click in
  -- move frames to find options") the look: mark size, gap, vertical, backdrop, the remove-all button, and when it shows
  -- (always / hover = faded to barfade until the mouse is on it / group = in a party or raid / lead = leader or assist)
  if S.size == nil then S.size = "24" end
  if S.gap == nil then S.gap = "3" end
  if S.vertical == nil then S.vertical = "0" end
  if S.barbg == nil then S.barbg = "1" end
  if S.clearbtn == nil then S.clearbtn = "1" end
  if S.show == nil then S.show = "always" end
  if S.barfade == nil then S.barfade = "0" end
  if S.barscale == nil then S.barscale = "1" end

  local MB = {}
  pfUI.markbar = MB
  -- WorldMarker index -> raid icon cell (UI-RaidTargetingIcons, 4 x 4) and colour
  MB.MARKS = {
    { "Blue square", 6, 0, .44, 1 },
    { "Green triangle", 4, .2, 1, .2 },
    { "Purple diamond", 3, .8, .3, 1 },
    { "Red cross", 7, 1, .2, .2 },
    { "Yellow star", 1, 1, .9, .1 },
  }

  -- WeirdUtils' Lua helpers when there, else the DLL's plain WorldMarker / ClearWorldMarker globals
  -- (5 Dec 2026, user: "where is the world marker bar for bigwigs" - DucielPerf gives only the globals,
  -- so with WeirdUtils gone the bar never showed)
  local function UI() return type(_G.WorldMarkers) == "table" and type(_G.WorldMarkers.UI_WorldMarker) == "function" end
  local function Raw() return type(_G.WorldMarker) == "function" and type(_G.ClearWorldMarker) == "function" end
  function MB.Available() return UI() or Raw() end
  function MB.Place(i, unit)
    if UI() then _G.WorldMarkers.UI_WorldMarker(i, unit) return end
    if not Raw() then return end
    local x
    if unit then x = _G.WorldMarker(i, unit) else x = _G.WorldMarker(i) end
    if x == nil then UIErrorsFrame:AddMessage("World markers: you must be the group leader or an assistant.", 1, .4, .2) end
  end
  function MB.Clear(i)
    if type(_G.WorldMarkers) == "table" and _G.WorldMarkers.UI_ClearWorldMarker then _G.WorldMarkers.UI_ClearWorldMarker(i)
    elseif Raw() then if i then _G.ClearWorldMarker(i) else _G.ClearWorldMarker() end end
  end

  local SIZE, GAP = 24, 3
  local f = CreateFrame("Frame", "pfWorldMarkerBar", UIParent)
  MB.frame = f
  f:SetFrameStrata("MEDIUM")
  f:SetWidth(6 * SIZE + 5 * GAP + 8)
  f:SetHeight(SIZE + 8)
  f:SetPoint("TOP", UIParent, "TOP", 0, -120)
  f:EnableMouse(true)
  f:SetMovable(true)
  f:RegisterForDrag("LeftButton")
  CreateBackdrop(f, nil, true)
  f:Hide()

  local function DragStart(frame)
    if S.lock == "1" then return end
    frame:SetMovable(true)
    pfUI.api.DragStart(frame)
    frame.moving = true
  end
  local function DragStop(frame)
    if not frame.moving then return end
    pfUI.api.DragStop(frame)
    frame.moving = nil
    SaveMovable(frame)
  end
  f:SetScript("OnDragStart", function() DragStart(this) end)
  f:SetScript("OnDragStop", function() DragStop(this) end)

  -- the mark waiting for a click on the ground
  MB.armed = nil
  local function Paint()
    for i, b in ipairs(MB.buttons) do
      if MB.armed == i then b.glow:Show() else b.glow:Hide() end
    end
  end
  function MB.Arm(i)
    if MB.armed == i then MB.armed = nil else MB.armed = i end
    Paint()
  end

  MB.buttons = {}
  local function Button(i, x)
    local b = CreateFrame("Button", nil, f)
    b:SetWidth(SIZE)
    b:SetHeight(SIZE)
    b:SetPoint("LEFT", f, "LEFT", x, 0)
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    b:RegisterForDrag("LeftButton")
    b:SetScript("OnDragStart", function() DragStart(f) end)
    b:SetScript("OnDragStop", function() DragStop(f) end)
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetAllPoints(b)
    b.glow = b:CreateTexture(nil, "OVERLAY")
    b.glow:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
    b.glow:SetBlendMode("ADD")
    b.glow:SetPoint("CENTER", b, "CENTER", 0, 0)
    b.glow:SetWidth(SIZE * 1.8)
    b.glow:SetHeight(SIZE * 1.8)
    b.glow:Hide()
    local hl = b:CreateTexture(nil, "HIGHLIGHT")
    hl:SetTexture("Interface\\Buttons\\ButtonHilight-Square")
    hl:SetBlendMode("ADD")
    hl:SetAllPoints(b)
    return b
  end

  for i, m in ipairs(MB.MARKS) do
    local b = Button(i, 4 + (i - 1) * (SIZE + GAP))
    local cell = m[2] - 1
    local cx, cy = math.mod(cell, 4) * .25, math.floor(cell / 4) * .25
    b.icon:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcons")
    b.icon:SetTexCoord(cx, cx + .25, cy, cy + .25)
    b.glow:SetVertexColor(m[3], m[4], m[5])
    b.id = i
    b:SetScript("OnClick", function()
      if IsShiftKeyDown() then MB.Clear(this.id) MB.armed = nil Paint()
      elseif arg1 == "RightButton" then MB.Arm(this.id)
      else MB.armed = nil Paint() MB.Place(this.id, "player") end
    end)
    b:SetScript("OnEnter", function()
      GameTooltip:SetOwner(this, "ANCHOR_BOTTOM")
      local mm = MB.MARKS[this.id]
      GameTooltip:AddLine(mm[1], mm[3], mm[4], mm[5])
      GameTooltip:AddLine("Left-click: on you", 1, 1, 1)
      GameTooltip:AddLine("Right-click: then click the ground to put it there", 1, 1, 1)
      GameTooltip:AddLine("Shift-click: remove it", 1, 1, 1)
      if S.lock ~= "1" then GameTooltip:AddLine("Drag: move the bar", .6, .6, .6) end
      GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    MB.buttons[i] = b
  end

  local clear = Button(6, 4 + 5 * (SIZE + GAP))
  MB.clear = clear
  clear.icon:SetTexture("Interface\\Buttons\\UI-GroupLoot-Pass-Up")
  clear:SetScript("OnClick", function() MB.armed = nil Paint() MB.Clear() end)
  clear:SetScript("OnEnter", function()
    GameTooltip:SetOwner(this, "ANCHOR_BOTTOM")
    GameTooltip:AddLine("Remove all markers")
    GameTooltip:Show()
  end)
  clear:SetScript("OnLeave", function() GameTooltip:Hide() end)

  -- an armed mark goes where the next left-click on the world lands: the
  -- world frame's own mouse-down script, chained
  local oldDown = WorldFrame:GetScript("OnMouseDown")
  WorldFrame:SetScript("OnMouseDown", function()
    if MB.armed and arg1 == "LeftButton" then
      local i = MB.armed
      MB.armed = nil
      Paint()
      MB.Place(i)
    end
    if oldDown then oldDown() end
  end)

  -- back to the top middle of the screen (saved, so Move Frames and the next login agree)
  function MB.Reset()
    f:ClearAllPoints()
    f:SetPoint("TOP", UIParent, "TOP", 0, -120)
    if SaveMovable then SaveMovable(f) end
  end
  -- (5 Dec 2026, user: "The world marker bar isnt showing") a bar switched on but placed off the screen (an old saved
  -- spot, a layout from a bigger screen) is shown yet unseen: put it back where it can be seen
  function MB.OnScreen()
    local l, r, t, b = f:GetLeft(), f:GetRight(), f:GetTop(), f:GetBottom()
    local sw, sh = pfUI.api.ScreenSize()
    if sw <= 0 then return true end
    local fs, us = f:GetEffectiveScale() or 1, UIParent:GetEffectiveScale() or 1
    if l and us > 0 then l, r, t, b = l * fs / us, r * fs / us, t * fs / us, b * fs / us end
    if not l or r < 20 or l > sw - 20 or t < 20 or b > sh - 20 then MB.Reset() return false end
    return true
  end
  -- (5 Dec 2026, user: "its there when i do move frames but not when i turn it off") Move Frames' Hide parks a frame
  -- under a hidden holder (C.unlock.hidden), and shows everything again while Move Frames is open. The bar's own
  -- switch is the one control: on = that Hide is cleared.
  local function Unpark()
    local U = pfUI.unlockHidden
    if C.unlock and C.unlock.hidden and C.unlock.hidden.pfWorldMarkerBar then C.unlock.hidden.pfWorldMarkerBar = nil end
    if U and U.Back then U.Back(f) end
    if f:GetParent() ~= UIParent then f:SetParent(UIParent) end
  end
  -- size, gap, direction, backdrop and the remove-all button
  function MB.Layout()
    local size = math.max(12, math.min(64, tonumber(S.size) or 24))
    local gap = math.max(0, math.min(20, tonumber(S.gap) or 3))
    local pad = S.barbg == "1" and 4 or 0
    local list = {}
    for _, b in ipairs(MB.buttons) do table.insert(list, b) end
    if S.clearbtn == "1" then table.insert(list, clear) clear:Show() else clear:Hide() end
    local n = table.getn(list)
    for i, b in ipairs(list) do
      b:SetWidth(size) b:SetHeight(size)
      b.glow:SetWidth(size * 1.8) b.glow:SetHeight(size * 1.8)
      b:ClearAllPoints()
      local o = pad + (i - 1) * (size + gap)
      if S.vertical == "1" then b:SetPoint("TOP", f, "TOP", 0, -o) else b:SetPoint("LEFT", f, "LEFT", o, 0) end
    end
    local long = n * size + (n - 1) * gap + 2 * pad
    if S.vertical == "1" then f:SetWidth(size + 2 * pad) f:SetHeight(long) else f:SetWidth(long) f:SetHeight(size + 2 * pad) end
    local bd = f.backdrop or f
    if S.barbg == "1" then bd:SetAlpha(1) else bd:SetAlpha(0) end
    f:SetScale(math.max(.5, math.min(2, tonumber(S.barscale) or 1)))
  end
  -- when it shows: group / lead hide it outside a group / without the lead; hover fades it until the mouse is on it
  local function Wanted()
    if S.show == "group" then return (GetNumRaidMembers() or 0) > 0 or (GetNumPartyMembers() or 0) > 0 end
    if S.show == "lead" then
      if (GetNumRaidMembers() or 0) > 0 then return IsRaidLeader() or IsRaidOfficer() end
      return (GetNumPartyMembers() or 0) > 0 and IsPartyLeader()
    end
    return true
  end
  MB.Wanted = Wanted
  local fader = CreateFrame("Frame", nil, f)
  fader:SetScript("OnUpdate", function()
    if S.show ~= "hover" or (pfUI.unlock and pfUI.unlock:IsShown()) then
      if f:GetAlpha() ~= 1 then f:SetAlpha(1) end
      return
    end
    local want = (MouseIsOver(f) or MB.armed) and 1 or math.max(0, math.min(1, tonumber(S.barfade) or 0))
    local a = f:GetAlpha()
    if math.abs(a - want) > .02 then f:SetAlpha(a + (want - a) * math.min(1, arg1 * 10)) end
  end)

  function MB.Apply()
    MB.Layout()
    local moving = pfUI.unlock and pfUI.unlock:IsShown()
    if S.bar == "1" and MB.Available() and (moving or Wanted()) then
      Unpark()
      f:SetAlpha(S.show == "hover" and not moving and (tonumber(S.barfade) or 0) or 1)
      f:Hide() f:Show()   -- (1.12: out of a hidden parent it is seen again only after hide + show)
      MB.OnScreen()
    else
      f:Hide() MB.armed = nil Paint()
    end
  end
  -- why it is not there, in words (nil = it is showing)
  function MB.Why()
    if S.bar ~= "1" then return "switched off" end
    if not MB.Available() then return "no world markers: DucielPerf or WeirdUtils with world markers on is needed" end
    if not Wanted() then return S.show == "lead" and "set to show only when you lead or assist" or "set to show only in a group" end
    if C.unlock and C.unlock.hidden and C.unlock.hidden.pfWorldMarkerBar == "1" then return "hidden with Hide in Move Frames" end
    if not f:IsVisible() then return "hidden by another frame or layout" end
  end
  _G.SLASH_PFMARKBAR1 = "/pfmarkbar"
  _G.SlashCmdList.PFMARKBAR = function(msg)
    msg = string.lower(msg or "")
    if msg == "reset" then S.bar = "1" MB.Apply() MB.Reset()
    elseif msg == "off" then S.bar = "0" MB.Apply()
    else S.bar = "1" MB.Apply() end
    local why = MB.Why()
    DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r world marker bar: " .. (why and ("|cffff5555not shown|r - " .. why) or "|cff55ff55on screen|r (top middle after a reset; drag it to move it)")
      .. ". /upsimarkbar reset | off")
  end

  UpdateMovable(f)
  local ev = CreateFrame("Frame")
  ev:RegisterEvent("PLAYER_ENTERING_WORLD")
  -- (the DLL's marker calls can come after this file: look again once the world is up)
  ev:RegisterEvent("PLAYER_LOGIN")
  -- (show only in a group / when leading)
  ev:RegisterEvent("PARTY_MEMBERS_CHANGED")
  ev:RegisterEvent("RAID_ROSTER_UPDATE")
  ev:RegisterEvent("PARTY_LEADER_CHANGED")
  ev:SetScript("OnEvent", function() MB.Apply() end)
  -- Move Frames opening / closing: a bar set to show only in a group still shows while frames are being moved
  pfUI.api.libclient.Every(ev, .2, function()
    local m = (pfUI.unlock and pfUI.unlock:IsShown()) and true or false
    if m ~= ev.moving then ev.moving = m if S.show ~= "always" then MB.Apply() end end
  end)
  MB.Apply()
end)
