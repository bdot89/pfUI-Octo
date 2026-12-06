pfUI:RegisterModule("spellframe-art", "vanilla:tbc", function ()
  -- pfUI Octo :: the user's picture frame round the spellbook (6 Dec 2026; user, with "newmainprof.png", a green-screen
  -- spellbook mock-up: "for our general window make sure it fits and covers the WHOLE green background!"). The same
  -- method as the talent / character / profession frames: fixed numbers only, nothing measured in game.
  -- The picture's opening is its green AND the black Prev / Next bar under it (both cleared): the window's backdrop below
  -- its 30 px header (octo-windows.lua's grid and footer), so the spell cards fill the green and the window's own
  -- Prev / Page / Next bar sits where the painted one was.
  -- img\octo\spellframe.tga (512 x 512) is the user's 1024 x 1024 picture cropped to 952 x 918, "General" wiped off the
  -- top bar, the 8 side-tab icons blanked, the bottom tab cut off; img\octo\spelltab.tga is that tab, text wiped.
  -- Both made by tools\MakeTalentFrameArt.ps1 -Kind spellbook.
  --   top bar       the open tab's name where the picture said "General"; the "Spellbook" plate stays painted
  --   red X         the picture's close button closes the book
  --   side slots    the book's own tabs (General, the class trees, ...) in the picture's 8 slots
  --   bottom tab    Spellbook / Pet in the picture's tab art
  --   frame         solid: drags the window, takes every click
  -- C.charframe.spellart, "1" on every install (picture frames are on as standard); switch: Art > Frames.
  local SA = {}
  pfUI.spellart = SA
  -- in the picture's own pixels (after the crop): size, the opening (l, t, r, b), the tab name's left / centre, the red
  -- X, the side slots' icons (centre x, centre y, size; the first slot is larger), the bottom tab
  -- (6 Dec 2026, user: "fix the empty button slots on the side") the 8 painted slots are off the picture (its right edge
  -- rebuilt under them); img\octo\spellslot.tga, one slot (134 x 88, its icon 56 at 57 / 42 inside), is drawn behind each
  -- tab the book has, so a book with 5 tabs shows 5 slots. Slot i's icon centre: x, y0 + (i - 1) * step.
  SA.ART = { w = 912, h = 918, l = 112, t = 154, r = 774, b = 847, nameX = 155, nameY = 112,
    xX = 827, xY = 73, xSize = 50,
    slot = { x = 876, y0 = 211, step = 84, icon = 56, left = 57, top = 42, w = 134, h = 88 }, slots = 8,
    tabX = 79, tabY = 904, tabW = 184, tabH = 46 }
  local A = SA.ART
  -- the spellbook's backdrop (skins\blizzard\spellbook.lua: 384 x 512 inset 12 / 12 / 30 / 72 = 342 x 428); the opening is
  -- that width, from SA.TOP below its top (octo-windows.lua's header bar + rule) to its bottom
  SA.BW, SA.BH, SA.TOP = 342, 428, 31
  local PATH = "Interface\\AddOns\\pfUI\\img\\octo\\"

  function SA.On() return C.charframe and C.charframe.spellart == "1" end
  function SA.Shown() return SA.art and SA.art:IsShown() and SA.On() end
  local function Frame() return _G.SpellBookFrame end
  local function Vis(r, v) if r then if v then r:Show() else r:Hide() end end end
  local function SavePoint(r)
    if not r or r.saHome or not r.GetPoint then return end
    local p, rel, rp, x, y = r:GetPoint()
    if p then r.saHome = { p, rel, rp, x, y, r:GetScale(), r:GetWidth(), r:GetHeight() } end
  end
  local function RestorePoint(r)
    local h = r and r.saHome
    if not h then return end
    r:ClearAllPoints()
    r:SetPoint(h[1], h[2], h[3], h[4], h[5])
    if h[6] then r:SetScale(h[6]) end
    if h[7] and h[7] > 0 then r:SetWidth(h[7]) end
    if h[8] and h[8] > 0 then r:SetHeight(h[8]) end
  end

  function SA.Build(f)
    local bd = f and f.backdrop
    if not bd or SA.art then return SA.art end
    local art = CreateFrame("Frame", nil, f)
    art:SetFrameLevel(f:GetFrameLevel() + 12)
    local tex = art:CreateTexture(nil, "ARTWORK")
    tex:SetTexture(PATH .. "spellframe")
    tex:SetAllPoints(art)
    SA.art = art
    art.bd = bd
    -- the frame's slate-and-purple ripple at the opening's edge, as on the character window
    art.glow = bd:CreateTexture(nil, "BORDER")
    art.glow:SetTexture(PATH .. "charglow")
    art.glow:SetPoint("TOPLEFT", bd, "TOPLEFT", 0, -SA.TOP)
    art.glow:SetPoint("BOTTOMRIGHT", bd, "BOTTOMRIGHT", 0, 0)
    -- the open tab's name on the top bar
    art.name = art:CreateFontString(nil, "OVERLAY")
    art.name:SetJustifyH("LEFT")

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
    Part(20, 40, 860, A.t)              -- top bar, plate and corners
    Part(260, 0, 640, 40)               -- the plate's raised top
    Part(20, A.t, A.l, A.b)             -- left side
    Part(A.r, A.t, 852, A.b)            -- right side (the slots stay free for the tabs)
    Part(20, A.b, 860, 910)             -- bottom bar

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

    -- the bottom tabs (Spellbook / Pet) in the picture's tab art: on the tab itself, under its text (6 Dec 2026, in game:
    -- on pfUI's tab backdrop it never showed), pfUI's flat backdrop hidden while framed; kept the picture's size when
    -- pfUI's skin (SkinTab's OnShow) sizes them to their text again
    art.tabs = {}
    for i = 1, 3 do
      local tab = _G["SpellBookFrameTabButton" .. i]
      if tab then
        local t = tab:CreateTexture(nil, "BACKGROUND")
        t:SetTexture(PATH .. "spelltab")
        t:SetAllPoints(tab)
        art.tabs[i] = t
        SavePoint(tab)
        if HookScript then HookScript(tab, "OnShow", function() if SA.Shown() then SA.SizeTab(this) end end) end
      end
    end
    -- a slot behind every side tab (only the tabs the book has show one)
    art.slots = {}
    for i = 1, A.slots do
      local s = art:CreateTexture(nil, "OVERLAY")
      s:SetTexture(PATH .. "spellslot")
      s:Hide()
      art.slots[i] = s
      SavePoint(_G["SpellBookSkillLineTab" .. i])
    end

    -- the top bar's name follows the open tab; the slots follow the tabs shown; the tabs back in their slots and under
    -- the frame if the client puts them back (6 Dec 2026, in game: the first side tab sat above its slot, where pfUI's
    -- skin anchors it, and the bottom tab hung below the frame)
    local last
    art:SetScript("OnUpdate", function()
      local n = SA.TabName()
      if n ~= last then
        last = n
        art.name:SetText(n)
      end
      local t1, b1 = _G.SpellBookSkillLineTab1, _G.SpellBookFrameTabButton1
      local _, r1 = t1 and t1:GetPoint()
      local _, r2 = b1 and b1:GetPoint()
      if (t1 and r1 ~= art) or (b1 and r2 ~= art.bd) then SA.Tabs(true) end
      for i = 1, A.slots do
        local tab = _G["SpellBookSkillLineTab" .. i]
        Vis(art.slots[i], tab and tab:IsShown())
      end
    end)
    return art
  end

  -- the open tab's name: octo-windows.lua's header label (it knows the pet book too), else the skill line's name
  function SA.TabName()
    local f = Frame()
    local ow = f and f.backdrop and f.backdrop.octowin
    local t = ow and ow.label and ow.label:GetText()
    if t and t ~= "" then return t end
    if GetSpellTabInfo and f then
      local name = GetSpellTabInfo(f.selectedSkillLine or 1)
      if name then return name end
    end
    return ""
  end

  function SA.Layout()
    local art = SA.art
    local bd = art and art.bd
    if not bd then return end
    local sx = SA.BW / (A.r - A.l)
    local sy = (SA.BH - SA.TOP) / (A.b - A.t)
    SA.sx, SA.sy = sx, sy
    art:ClearAllPoints()
    art:SetWidth(A.w * sx)
    art:SetHeight(A.h * sy)
    art:SetPoint("TOPLEFT", bd, "TOPLEFT", -A.l * sx, -SA.TOP + A.t * sy)
    art.name:SetFont(pfUI.font_default, 15, "OUTLINE")
    art.name:SetTextColor(.82, .82, .86)
    art.name:ClearAllPoints()
    art.name:SetPoint("LEFT", art, "TOPLEFT", A.nameX * sx, -A.nameY * sy)
    for _, p in ipairs(art.parts) do
      local b = p.box
      p:ClearAllPoints()
      p:SetPoint("TOPLEFT", art, "TOPLEFT", b[1] * sx, -b[2] * sy)
      p:SetWidth((b[3] - b[1]) * sx)
      p:SetHeight((b[4] - b[2]) * sy)
    end
    art.close:ClearAllPoints()
    art.close:SetWidth(A.xSize * sx)
    art.close:SetHeight(A.xSize * sy)
    art.close:SetPoint("CENTER", art, "TOPLEFT", A.xX * sx, -A.xY * sy)
  end

  -- the side tabs in the slots, the bottom tabs under the frame (or all back where pfUI's skin had them)
  function SA.Tabs(on)
    local art = SA.art
    if not art then return end
    local sx, sy = SA.sx or 1, SA.sy or 1
    local k = (sx + sy) / 2
    local S = A.slot
    for i = 1, A.slots do
      local tab, slot = _G["SpellBookSkillLineTab" .. i], art.slots[i]
      local cx, cy = S.x * sx, -(S.y0 + (i - 1) * S.step) * sy
      slot:ClearAllPoints()
      slot:SetPoint("TOPLEFT", art, "TOPLEFT", cx - S.left * sx, cy + S.top * sy)
      slot:SetWidth(S.w * sx)
      slot:SetHeight(S.h * sy)
      Vis(slot, on and tab and tab:IsShown())
      if tab then
        if on then
          tab:SetScale(1)
          tab:ClearAllPoints()
          tab:SetPoint("CENTER", art, "TOPLEFT", cx, cy)
          tab:SetWidth(S.icon * k)
          tab:SetHeight(S.icon * k)
          tab:SetFrameLevel(art:GetFrameLevel() + 2)
        else
          RestorePoint(tab)
        end
      end
    end
    for i = 1, 3 do
      local tab, t = _G["SpellBookFrameTabButton" .. i], art.tabs[i]
      Vis(t, on)
      if tab and tab.backdrop then Vis(tab.backdrop, not on) end
      if tab and on then
        SA.SizeTab(tab)
        if i == 1 then
          tab:ClearAllPoints()
          tab:SetPoint("TOPLEFT", art.bd, "BOTTOMLEFT", (A.tabX - A.l) * sx, -(A.tabY - A.b) * sy)
        end
      elseif tab then
        RestorePoint(tab)
      end
    end
  end

  -- (6 Dec 2026, user: "look at the bottom under engineering and dodge the gap needs to be made up for here make them fit
  -- the WHOLE area") the gap between the spell rows (octo-windows.lua's grid asks): the 6 rows spread from under the
  -- header to the footer, the same margin above the first card as below the last; nil when not framed (its own 14)
  function SA.Gap()
    if not SA.Shown() then return nil end
    local OW = pfUI.octowin
    local S = OW and OW.SPELL
    local b = _G.SpellButton1
    if not S or not b then return nil end
    local h = b:GetHeight() or 0
    if h <= 0 then return nil end
    local rows = math.ceil((tonumber(SPELLS_PER_PAGE) or 12) / 2)
    local first = SA.TOP + S.top + 6              -- the first button's top (its card reaches 6 above)
    local last = SA.BH - 1 - S.foot - S.top - 6   -- the last button's bottom (same margin over the footer)
    local gap = (last - first - rows * h) / (rows - 1)
    if gap < S.gap then return nil end
    return gap
  end

  -- a bottom tab at the picture's tab size (wider for a long name)
  function SA.SizeTab(tab)
    local sx, sy = SA.sx or 1, SA.sy or 1
    local w = (tab.GetTextWidth and tab:GetTextWidth() or 50) + 40
    if w < A.tabW * sx then w = A.tabW * sx end
    tab:SetWidth(w)
    tab:SetHeight(A.tabH * sy)
    local fs = tab.GetFontString and tab:GetFontString()
    if fs then
      fs:ClearAllPoints()
      fs:SetPoint("CENTER", tab, "CENTER", 0, -2)
    end
  end

  -- octo-windows.lua's header strip, crest, title and outline under the frame's top bar: hidden while the picture is on
  function SA.Cover(f)
    if f ~= Frame() or not SA.art or not SA.On() then return end
    local ow = f.backdrop and f.backdrop.octowin
    if ow then
      Vis(ow.head, false) Vis(ow.rule, false) Vis(ow.shade, false) Vis(ow.crest, false)
      for _, t in ipairs(ow.outline or {}) do t:Hide() end
    end
    Vis(_G.SpellBookTitleText, false)
    Vis(_G.SpellBookCloseButton, false)
  end

  function SA.Paint()
    local f = Frame()
    if not f then return end
    local on = SA.On()
    if on then SA.Build(f) end
    local art = SA.art
    if not art then return end
    if on then
      SA.Layout()
      f:SetScale(tonumber(C.charframe.spellscale) or 1)
    elseif SA.scaled then
      f:SetScale(1)
    end
    SA.scaled = on
    Vis(art, on)
    Vis(art.glow, on)
    Vis(_G.SpellBookTitleText, not on)
    Vis(_G.SpellBookCloseButton, not on)
    SA.Tabs(on)
    -- the spell grid again with (or without) the frame's row gap
    local OW = pfUI.octowin
    if OW and OW.SpellLayout and OW.On then pcall(OW.SpellLayout, OW.On()) end
    SA.Cover(f)
    if not on and pfUI.octowin and pfUI.octowin.Paint then pcall(pfUI.octowin.Paint, f) end
  end

  local f = Frame()
  if f and HookScript then HookScript(f, "OnShow", function() SA.Paint() end) end
end)
