pfUI:RegisterModule("talentframe-art", "vanilla:tbc", function ()
  -- pfUI Octo :: the user's picture frame round the talent window (6 Dec 2026; user, with their framed talent
  -- mock-up: "fit this around our ... window like you did the UI frame", then "talent frame"). Done like the options
  -- window's frame (octo-options.lua, window-frame.tga): the whole picture, its opening filled exactly by the window.
  -- img\octo\talentframe.tga (512 x 1024) is the user's 896 x 1200 picture cropped to 861 x 1091, its baked title text
  -- wiped and its three baked tabs cut off; img\octo\talenttab.tga is one of those tabs, text wiped, for our own tabs.
  -- Both made by tools\MakeTalentFrameArt.ps1, which prints the numbers in TA.ART.
  --   title plate   "<tree>  N points  Talents" in the picture's three colours (the window's own title is hidden)
  --   red X         the picture's own close button closes the window
  --   tabs          the tree tabs in the picture's tab art, under the frame, picked one white, the others gold
  --   frame         solid: drags the window, takes every click (nothing under it gets one)
  -- C.charframe.talentart, "1" on every install (user: frames are on as standard); switch: Art > Frames.
  local TA = {}
  pfUI.talentart = TA
  -- in the picture's own pixels (after the crop): size, the opening (l, t, r, b), the plate's centre, the red X
  TA.ART = { w = 861, h = 1091, l = 120, t = 192, r = 775, b = 1017, plateX = 432, plateY = 74, xX = 829, xY = 84,
    xSize = 28, tabX = 83, barX = 447, barY = 1050 }
  local A = TA.ART
  -- the talent window's backdrop width (skins\blizzard\talents.lua: 384 wide, 10 in on the left, 32 on the right);
  -- the opening is drawn this wide and the backdrop made exactly the opening's size (430 tall at this scale)
  TA.BW = 342
  local PATH = "Interface\\AddOns\\pfUI\\img\\octo\\"
  local CREAM, GREY, GOLD = "|cffe8ddb5", "|cffa8a8a8", "|cffd9b26b"

  function TA.On() return C.charframe and C.charframe.talentart == "1" end
  local function Frame() return _G.PlayerTalentFrame or _G.TalentFrame end

  local function SavePoint(r)
    if not r or r.taHome or not r.GetPoint then return end
    local p, rel, rp, x, y = r:GetPoint()
    if p then r.taHome = { p, rel, rp, x, y } end
  end
  local function RestorePoint(r)
    local h = r and r.taHome
    if not h then return end
    r:ClearAllPoints()
    r:SetPoint(h[1], h[2], h[3], h[4], h[5])
  end

  -- made the first time the window opens with the picture on (pfUI's skin has made its backdrop by then)
  function TA.Build(f)
    local bd = f and f.backdrop
    if not bd or TA.art then return TA.art end
    local name = f:GetName()
    -- sizes and places are set by TA.Layout from the backdrop's size as it is when shown (6 Dec 2026, user's
    -- screenshot: measured once at the first open the frame came out two thirds too small - the window had not
    -- reached its final size yet)
    local art = CreateFrame("Frame", nil, f)
    art:SetFrameLevel(f:GetFrameLevel() + 12)
    local tex = art:CreateTexture(nil, "ARTWORK")
    tex:SetTexture(PATH .. "talentframe")
    tex:SetAllPoints(art)
    TA.art = art
    art.bd = bd

    -- the title on the plate
    art.title = art:CreateFontString(nil, "OVERLAY")
    art.title:SetFont(pfUI.font_default, 15, "OUTLINE")
    art.title:SetJustifyH("CENTER")

    -- solid frame parts: catchers over the painted picture that drag the window (pfUI's own drag scripts, so its
    -- position is kept as before) - top (plate, bar and the band under it), the sides and the bottom bar
    local function Drag(script)
      local s = f:GetScript(script)
      if s then
        local old = _G.this
        _G.this = f
        s()
        _G.this = old
      elseif script == "OnDragStart" then f:StartMoving() else f:StopMovingOrSizing() end
    end
    art.parts = {}
    local function Part(x1, y1, x2, y2)
      local p = CreateFrame("Frame", nil, art)
      p:SetFrameLevel(art:GetFrameLevel() - 1)
      p.box = { x1, y1, x2, y2 }
      p:EnableMouse(true)
      p:RegisterForDrag("LeftButton")
      p:SetScript("OnDragStart", function() Drag("OnDragStart") end)
      p:SetScript("OnDragStop", function() Drag("OnDragStop") end)
      p:SetScript("OnHide", function() f:StopMovingOrSizing() end)
      table.insert(art.parts, p)
      return p
    end
    Part(40, 40, 821, A.t)            -- plate, top bar and the band under it
    Part(205, 4, 655, 40)              -- the plate's crown
    Part(14, A.t, A.l, A.b)            -- left side
    Part(A.r, A.t, 845, A.b)           -- right side
    Part(14, A.b, 845, A.h)            -- bottom bar

    -- the picture's red X closes the window; the skinned close button stays hidden while the picture is on
    local x = CreateFrame("Button", nil, art)
    x:SetFrameLevel(art:GetFrameLevel() + 2)
    local hi = x:CreateTexture(nil, "HIGHLIGHT")
    hi:SetTexture("Interface\\Buttons\\WHITE8X8")
    hi:SetVertexColor(1, .35, .25, .25)
    hi:SetAllPoints(x)
    x:SetScript("OnClick", function() HideUIPanel(f) end)
    x:SetScript("OnEnter", function()
      GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
      GameTooltip:SetText(CLOSE or "Close", 1, 1, 1)
      GameTooltip:Show()
    end)
    x:SetScript("OnLeave", function() GameTooltip:Hide() end)
    art.close = x

    -- "Talent Points: N" on the frame's bottom bar (user: "move the talent points 0 onto the bottom bar")
    art.points = art:CreateFontString(nil, "OVERLAY")
    art.points:SetFont(pfUI.font_default, 13, "OUTLINE")
    art.points:SetJustifyH("CENTER")

    -- the tree tabs in the picture's tab art (on each tab's backdrop, under its text)
    art.tabs = {}
    for i = 1, 5 do
      local tab = _G[name .. "Tab" .. i]
      if tab and tab.backdrop then
        local t = tab.backdrop:CreateTexture(nil, "ARTWORK")
        t:SetTexture(PATH .. "talenttab")
        t:SetAllPoints(tab.backdrop)
        art.tabs[i] = t
        SavePoint(tab)
        tab.taHeight = tab:GetHeight()
        if HookScript then
          HookScript(tab, "OnShow", function() if TA.art and TA.art:IsShown() then TA.SizeTab(this) end end)
        end
      end
    end
    SavePoint(_G[name .. "CloseButton"])
    -- fitted again whenever the window's size changes
    return art
  end

  -- the picture at its fixed size, the window's backdrop made exactly its opening
  function TA.Layout()
    local art = TA.art
    local bd = art and art.bd
    if not bd then return false end
    -- (6 Dec 2026, user after two wrong fits: "do it like we did before make our UI frame fit inside it then we can
    -- simply make it bigger when we want") nothing is measured in game: like the options window's frame, fixed numbers.
    -- The picture is drawn at one fixed scale (its opening = the talent window's own 342 x 430) and the window's
    -- backdrop is set to exactly that opening; "Talent window size" (Art > Frames) scales the whole window.
    local sx = TA.BW / (A.r - A.l)
    local sy = sx
    TA.sx, TA.sy = sx, sy
    local f = Frame()
    bd:ClearAllPoints()
    bd:SetPoint("TOPLEFT", f, "TOPLEFT", 10, -10)
    bd:SetWidth((A.r - A.l) * sx)
    bd:SetHeight((A.b - A.t) * sy)
    art:ClearAllPoints()
    art:SetWidth(A.w * sx)
    art:SetHeight(A.h * sy)
    art:SetPoint("TOPLEFT", bd, "TOPLEFT", -A.l * sx, A.t * sy)
    art.title:SetFont(pfUI.font_default, math.floor(29 * sy + .5), "OUTLINE")
    art.title:ClearAllPoints()
    art.title:SetPoint("CENTER", art, "TOPLEFT", A.plateX * sx, -A.plateY * sy)
    for _, p in ipairs(art.parts) do
      local b = p.box
      p:ClearAllPoints()
      p:SetPoint("TOPLEFT", art, "TOPLEFT", b[1] * sx, -b[2] * sy)
      p:SetWidth((b[3] - b[1]) * sx)
      p:SetHeight((b[4] - b[2]) * sy)
    end
    art.points:ClearAllPoints()
    art.points:SetPoint("CENTER", art, "TOPLEFT", A.barX * sx, -A.barY * sy)
    art.close:ClearAllPoints()
    art.close:SetWidth(A.xSize * sx)
    art.close:SetHeight(A.xSize * sy)
    art.close:SetPoint("CENTER", art, "TOPLEFT", A.xX * sx, -A.xY * sy)
    return true
  end

  -- (6 Dec 2026, user: "get rid of some of the black ... rescale the talent bit inside to make them fit better", "move
  -- the talent points 0 onto the bottom bar and silder can hide under the side") the tree fills the opening. From the
  -- client's own Blizzard_TalentUI.xml / .lua: the scroll frame is 296 x 332 at TOPRIGHT -65, -77 (the black band
  -- above it), the four tree pictures 320 x 384 from TOPLEFT 23, -77, the talents placed from the globals
  -- _G.INITIAL_TALENT_OFFSET_X / _Y (35 / 20), 63 apart, 32 wide - four columns = 221 wide.
  -- Now: talents 12 / 10 in, the scroll frame just wide enough for them and scaled up to the opening's height, the
  -- pictures stretched over it, its scrollbar under the frame's right side (the mouse wheel scrolls), the points on
  -- the bottom bar. Off: everything back where the game had it.
  TA.IN = { scale = 1.25, w = 248, top = 17, offx = 12, offy = 10 }
  function TA.Inner(f, on)
    local name = f:GetName()
    local sf = _G[name .. "ScrollFrame"]
    local tl = _G[name .. "BackgroundTopLeft"]
    local tr = _G[name .. "BackgroundTopRight"]
    local bl = _G[name .. "BackgroundBottomLeft"]
    local br = _G[name .. "BackgroundBottomRight"]
    local pt, ptl = _G[name .. "TalentPointsText"], _G[name .. "TalentPoints"]
    if not sf then return end
    SavePoint(sf)
    SavePoint(tl)
    local I = TA.IN
    -- new talent offsets take effect on the game's next update of the tree (asked for once, after this paint)
    local ox, oy = 35, 20
    if on then ox, oy = I.offx, I.offy end
    if _G.INITIAL_TALENT_OFFSET_X ~= ox or _G.INITIAL_TALENT_OFFSET_Y ~= oy then
      _G.INITIAL_TALENT_OFFSET_X, _G.INITIAL_TALENT_OFFSET_Y = ox, oy
      TA.relayout = true
    end
    if on then
      local s = I.scale
      local w, h = I.w * s, 332 * s
      local x = 10 + (TA.BW - w) / 2
      sf:SetScale(s)
      sf:SetWidth(I.w)
      sf:ClearAllPoints()
      -- a scaled frame's offsets count in its own scale
      sf:SetPoint("TOPLEFT", f, "TOPLEFT", x / s, -I.top / s)
      if tl then
        local kx, ky = w / 320, h / 384
        tl:ClearAllPoints()
        tl:SetPoint("TOPLEFT", f, "TOPLEFT", x, -I.top)
        tl:SetWidth(256 * kx) tl:SetHeight(256 * ky)
        if tr then tr:SetWidth(64 * kx) tr:SetHeight(256 * ky) end
        if bl then bl:SetWidth(256 * kx) bl:SetHeight(128 * ky) end
        if br then br:SetWidth(64 * kx) br:SetHeight(128 * ky) end
      end
      if pt then pt:Hide() end
      if ptl then ptl:Hide() end
    else
      sf:SetScale(1)
      sf:SetWidth(296)
      RestorePoint(sf)
      if tl then
        RestorePoint(tl)
        tl:SetWidth(256) tl:SetHeight(256)
        if tr then tr:SetWidth(64) tr:SetHeight(256) end
        if bl then bl:SetWidth(256) bl:SetHeight(128) end
        if br then br:SetWidth(64) br:SetHeight(128) end
      end
      if pt then pt:Show() end
      if ptl then ptl:Show() end
    end
  end

  function TA.SizeTab(tab)
    local w = (tab.GetTextWidth and tab:GetTextWidth() or 50) + 40
    if w < 86 then w = 86 end
    tab:SetWidth(w)
    tab:SetHeight(28)
  end

  local function Vis(r, v) if r then if v then r:Show() else r:Hide() end end end

  -- octo-windows.lua's header strip and crest would repeat the title just under the plate, its outline under the
  -- picture's bevel: hidden while the picture is on (octo-windows.lua's Paint calls this after it shows them)
  function TA.Cover(f)
    if f ~= Frame() or not TA.art or not TA.On() then return end
    local ow = f.backdrop and f.backdrop.octowin
    if not ow then return end
    Vis(ow.head, false) Vis(ow.rule, false) Vis(ow.shade, false) Vis(ow.crest, false)
    for _, t in ipairs(ow.outline or {}) do t:Hide() end
  end

  -- on every open, tab change and talent point
  function TA.Paint()
    local f = Frame()
    if not f then return end
    local on = TA.On()
    if on then TA.Build(f) end
    local art = TA.art
    if not art then return end
    local name = f:GetName()
    if on then
      TA.Layout()
      TA.Inner(f, true)
      f:SetScale(tonumber(C.charframe.talentscale) or 1)
    elseif TA.scaled then
      -- pfUI's own backdrop again, the window at its normal size
      local bd = f.backdrop
      bd:ClearAllPoints()
      bd:SetPoint("TOPLEFT", f, "TOPLEFT", 10, -10)
      bd:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -32, 72)
      f:SetScale(1)
      TA.Inner(f, false)
    end
    TA.scaled = on
    if TA.relayout then
      TA.relayout = nil
      local upd = _G[name .. "_Update"]
      if type(upd) == "function" then pcall(upd) end
    end
    Vis(art, on)
    Vis(_G[name .. "TitleText"], not on)
    Vis(_G[name .. "SpentPoints"], not on)
    local close = _G[name .. "CloseButton"]
    if close then
      if on then close:Hide() else close:Show() end
    end
    TA.Cover(f)

    local sel = PanelTemplates_GetSelectedTab and PanelTemplates_GetSelectedTab(f) or 1
    for i = 1, 5 do
      local tab = _G[name .. "Tab" .. i]
      local t = art.tabs[i]
      if tab and t then
        Vis(t, on)
        local fs = tab.GetFontString and tab:GetFontString()
        if on then
          TA.SizeTab(tab)
          t:SetVertexColor(i == sel and 1 or .72, i == sel and 1 or .72, i == sel and 1 or .72, 1)
          if fs then
            if i == sel then fs:SetTextColor(.95, .95, .95) else fs:SetTextColor(.85, .7, .42) end
          end
        else
          if tab.taHeight then tab:SetHeight(tab.taHeight) end
          if tab.GetTextWidth then tab:SetWidth(tab:GetTextWidth() + 20) end
          if fs then fs:SetTextColor(1, .82, 0) end
        end
      end
    end
    -- the first tab under the frame's bottom bar, where the picture had its tabs (the others follow it)
    local tab1 = _G[name .. "Tab1"]
    if tab1 then
      if on then
        tab1:ClearAllPoints()
        tab1:SetPoint("TOPLEFT", f.backdrop, "BOTTOMLEFT", (A.tabX - A.l) * TA.sx, -(A.h - A.b) * TA.sy + 3)
      else
        RestorePoint(tab1)
      end
    end
    if not on then return end

    local tree, points = "", 0
    if GetTalentTabInfo then
      local n, _, p = GetTalentTabInfo(sel)
      tree, points = n or "", tonumber(p) or 0
    end
    art.title:SetText(CREAM .. tree .. "|r  " .. GREY .. points .. " points|r  " .. GOLD .. (TALENTS or "Talents") .. "|r")
    local free = UnitCharacterPoints and UnitCharacterPoints("player") or 0
    art.points:SetText(GOLD .. "Talent Points:|r  |cffffffff" .. (tonumber(free) or 0) .. "|r")
  end

  -- the talent window loads on demand; its update runs on every tab change and spent point
  local hooked
  HookAddonOrVariable("Blizzard_TalentUI", function()
    local f = Frame()
    if not f or hooked then return end
    hooked = true
    if HookScript then HookScript(f, "OnShow", function() TA.Paint() end) end
    for _, fname in ipairs({ "TalentFrame_Update", "PlayerTalentFrame_Update" }) do
      local orig = _G[fname]
      if type(orig) == "function" then
        _G[fname] = function(a1, a2, a3, a4)
          local r1, r2 = orig(a1, a2, a3, a4)
          if TA.art or TA.On() then
            local ff = Frame()
            if ff and ff:IsVisible() then TA.Paint() end
          end
          return r1, r2
        end
      end
    end
  end)
end)
