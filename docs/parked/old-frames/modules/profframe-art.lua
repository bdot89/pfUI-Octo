pfUI:RegisterModule("profframe-art", "vanilla:tbc", function ()
  -- pfUI Octo :: the user's picture frame round the profession windows (6 Dec 2026; user, with "prof window.png" after
  -- the talent and character frames: "Profession window time make them all fit snug"). Both windows - trade skills
  -- (TradeSkillFrame) and Enchanting / pet training (CraftFrame) - the same method as talentframe-art.lua and
  -- charframe-art.lua: fixed numbers only, nothing measured in game. The picture's opening is exactly the window
  -- (professions-octo.lua's 720 wide, below its 26 px header strip); the window is made taller to fill the opening
  -- (PO.Height asks PA.Height), the picture a little squashed (sy / sx = .9). "Profession window size" (Art > Frames)
  -- scales the whole window.
  -- img\octo\profframe.tga (512 x 512) is the user's 1024 x 1024 picture cropped to 1009 x 958, "Profession" wiped off
  -- its plate and its three painted buttons cloned over with the bar's stone; img\octo\profbutton.tga is its Exit
  -- button, text wiped, for the windows' own buttons. Both made by tools\MakeTalentFrameArt.ps1 -Kind profession.
  --   title plate   the profession's name (the window's own title hidden)
  --   red X         the picture's close button closes the window
  --   bottom bar    Create / Enchant, how many, Create all, Exit - the window's own buttons in the picture's button art
  --   frame         solid: drags the window, takes every click
  -- C.charframe.profart, "1" on every install (picture frames are on as standard); switch: Art > Frames.
  local PA = {}
  pfUI.profart = PA
  -- in the picture's own pixels (after the crop): size, the opening (l, t, r, b), the plate's centre, the red X, the
  -- bar's buttons (centre x, width) and their row's centre y, the count box's centre x
  PA.ART = { w = 1009, h = 958, l = 103, t = 168, r = 911, b = 851, plateX = 498, plateY = 69,
    xX = 957, xY = 72, xSize = 24, btnY = 894, btnH = 42,
    create = { 396, 145 }, createall = { 696, 141 }, cancel = { 837, 122 }, countX = 547 }
  local A = PA.ART
  -- the opening: professions-octo.lua's window width, from PA.TOP below the window's top (its header strip, now under
  -- the frame's top bar) down to its bottom, PA.BH tall - the window is PA.TOP + PA.BH tall inside the frame
  PA.W, PA.TOP, PA.BH = 720, 26, 546
  local PATH = "Interface\\AddOns\\pfUI\\img\\octo\\"

  function PA.On() return C.charframe and C.charframe.profart == "1" and C.charframe.prof ~= "0" end
  function PA.Height() if PA.On() then return PA.TOP + PA.BH end end

  local function Vis(r, v) if r then if v then r:Show() else r:Hide() end end end
  local function SavePoint(r)
    if not r or r.paHome or not r.GetPoint then return end
    local p, rel, rp, x, y = r:GetPoint()
    if p then r.paHome = { p, rel, rp, x, y } end
  end
  local function RestorePoint(r)
    local h = r and r.paHome
    if not h then return end
    r:ClearAllPoints()
    r:SetPoint(h[1], h[2], h[3], h[4], h[5])
  end
  local function Kind(f)
    local PO = pfUI.professionsOcto
    for _, k in pairs(PO and PO.KINDS or {}) do
      if _G[k.frame] == f then return k end
    end
  end

  -- made the first time a window opens with the picture on
  function PA.Build(k)
    local f = _G[k.frame]
    if not f then return end
    if f.paArt then return f.paArt end
    local art = CreateFrame("Frame", nil, f)
    art:SetFrameLevel(f:GetFrameLevel() + 12)
    local tex = art:CreateTexture(nil, "ARTWORK")
    tex:SetTexture(PATH .. "profframe")
    tex:SetAllPoints(art)
    f.paArt = art
    -- the frame's slate-and-purple ripple at the opening's edge, as on the character window (on the window's backdrop,
    -- under the wells, the list and the recipe)
    local bd = f.backdrop or f
    art.glow = bd:CreateTexture(nil, "BORDER")
    art.glow:SetTexture(PATH .. "charglow")
    art.glow:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -PA.TOP)
    art.glow:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 0, 0)
    -- the profession's name on the plate
    art.title = art:CreateFontString(nil, "OVERLAY")
    art.title:SetJustifyH("CENTER")

    -- solid frame parts over the painted picture: they drag the window (pfUI's own drag scripts)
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
    Part(20, 50, 990, A.t)              -- top bar and corners
    Part(280, 0, 720, 50)               -- the plate's raised top
    Part(20, A.t, A.l, A.b)             -- left side
    Part(A.r, A.t, 1000, A.b)           -- right side (with its tentacle)
    Part(20, A.b, 1000, 940)            -- bottom bar (the buttons sit above it)

    -- the picture's red X closes the window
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

    -- the window's buttons in the picture's button art (under their text, over pfUI's skin), lit on hover
    art.btns = {}
    for _, key in ipairs({ "create", "createall", "cancel" }) do
      local b = k[key] and _G[k[key]]
      if b then
        SavePoint(b)
        local t = b:CreateTexture(nil, "BACKGROUND")
        t:SetTexture(PATH .. "profbutton")
        t:SetAllPoints(b)
        local h = b:CreateTexture(nil, "HIGHLIGHT")
        h:SetTexture(PATH .. "profbutton")
        h:SetAllPoints(b)
        h:SetBlendMode("ADD")
        h:SetVertexColor(.35, .3, .45, 1)
        art.btns[key] = { b = b, t = t, h = h, w = b:GetWidth(), ht = b:GetHeight() }
      end
    end
    for _, n in ipairs({ "InputBox", "DecrementButton", "IncrementButton" }) do
      SavePoint(_G[(k.frame == "CraftFrame" and "Craft" or "TradeSkill") .. n])
    end
    SavePoint(_G[k.frame .. "TitleText"])

    -- the plate follows the profession (a second profession opened while the window is up)
    if hooksecurefunc and _G[k.update] then
      hooksecurefunc(k.update, function() pcall(PA.Texts, k) end)
    end
    return art
  end

  -- the picture at its fixed size round the window
  function PA.Layout(k)
    local f = _G[k.frame]
    local art = f and f.paArt
    if not art then return end
    local sx = PA.W / (A.r - A.l)
    local sy = PA.BH / (A.b - A.t)
    art.sx, art.sy = sx, sy
    art:ClearAllPoints()
    art:SetWidth(A.w * sx)
    art:SetHeight(A.h * sy)
    art:SetPoint("TOPLEFT", f, "TOPLEFT", -A.l * sx, -PA.TOP + A.t * sy)
    art.title:SetFont(pfUI.font_default, 17, "OUTLINE")
    art.title:ClearAllPoints()
    art.title:SetPoint("CENTER", art, "TOPLEFT", A.plateX * sx, -A.plateY * sy)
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

  -- the plate's name: the profession (the client's own title line as the fallback)
  function PA.Texts(k)
    local f = _G[k.frame]
    local art = f and f.paArt
    if not art then return end
    local name = k.line and k.line()
    if not name or name == "" or name == "UNKNOWN" then
      local tt = _G[k.frame .. "TitleText"]
      name = tt and tt:GetText() or ""
    end
    art.title:SetText(name)
    art.title:SetTextColor(.88, .72, .44)
  end

  -- the buttons on the bottom bar: true when placed (professions-octo.lua's PO.Buttons then leaves them)
  function PA.Buttons(k)
    local f = _G[k.frame]
    local art = f and f.paArt
    local on = PA.On() and art ~= nil
    if art then
      for _, e in pairs(art.btns) do Vis(e.t, on) Vis(e.h, on) end
    end
    if not on then return false end
    local sx, sy = art.sx or 1, art.sy or 1
    local lvl = art:GetFrameLevel() + 2
    local y = -A.btnY * sy
    for key, e in pairs(art.btns) do
      local b, spot = e.b, A[key]
      b:ClearAllPoints()
      b:SetPoint("CENTER", art, "TOPLEFT", spot[1] * sx, y)
      b:SetWidth(spot[2] * sx)
      b:SetHeight(A.btnH * sy)
      b:SetFrameLevel(lvl)
      if key == "create" then b:Show() end
    end
    -- how many (trade skills only): the count box between Create and Create all, its arrows either side
    local pre = k.frame == "CraftFrame" and "Craft" or "TradeSkill"
    local box, dec, inc = _G[pre .. "InputBox"], _G[pre .. "DecrementButton"], _G[pre .. "IncrementButton"]
    if box then
      box:ClearAllPoints()
      box:SetPoint("CENTER", art, "TOPLEFT", A.countX * sx, y)
      box:SetFrameLevel(lvl)
      if dec then dec:ClearAllPoints() dec:SetPoint("RIGHT", box, "LEFT", -6, 0) dec:SetFrameLevel(lvl) end
      if inc then inc:ClearAllPoints() inc:SetPoint("LEFT", box, "RIGHT", 6, 0) inc:SetFrameLevel(lvl) end
    end
    -- the search box and the filter ticks above the art too (as PO.Buttons does)
    for _, n in ipairs({ k.mats, k.skill, k.search }) do
      local b = n and _G[n]
      if b and b.SetFrameLevel then b:SetFrameLevel(lvl) end
    end
    return true
  end

  -- octo-windows.lua's header strip, crest, title and outline would show under / beside the plate: hidden while the
  -- picture is on (octo-windows.lua's Paint calls this for every window)
  function PA.Cover(f)
    if not f or not f.paArt or not PA.On() or not Kind(f) then return end
    local ow = f.backdrop and f.backdrop.octowin
    if ow then
      Vis(ow.head, false) Vis(ow.rule, false) Vis(ow.shade, false) Vis(ow.crest, false)
      for _, t in ipairs(ow.outline or {}) do t:Hide() end
    end
  end

  -- on every open (professions-octo.lua's OnShow, after its own setup and before its paint)
  function PA.Paint(k)
    local f = k and _G[k.frame]
    if not f or not f.octoProf then return end
    local on = PA.On()
    if on then PA.Build(k) end
    local art = f.paArt
    if not art then return end
    if on then
      PA.Layout(k)
      f:SetScale(tonumber(C.charframe.profscale) or .85)
    elseif f.paScaled then
      f:SetScale(1)
      for _, e in pairs(art.btns) do
        RestorePoint(e.b)
        if e.w then e.b:SetWidth(e.w) end
        if e.ht then e.b:SetHeight(e.ht) end
      end
      local pre = k.frame == "CraftFrame" and "Craft" or "TradeSkill"
      for _, n in ipairs({ "InputBox", "DecrementButton", "IncrementButton" }) do RestorePoint(_G[pre .. n]) end
    end
    f.paScaled = on
    Vis(art, on)
    Vis(art.glow, on)
    Vis(_G[k.frame .. "TitleText"], not on)
    Vis(_G[k.frame .. "CloseButton"], not on)
    PA.Cover(f)
    if on then PA.Texts(k) end
    PA.Buttons(k)
    -- octo-windows.lua's header and outline back when the picture is switched off
    if not on and pfUI.octowin and pfUI.octowin.Paint then pcall(pfUI.octowin.Paint, f) end
  end

  -- every profession window that is open (the Art > Frames switch and slider)
  function PA.PaintAll()
    local PO = pfUI.professionsOcto
    if not PO then return end
    for _, k in pairs(PO.KINDS) do
      local f = _G[k.frame]
      if f and f.octoProf and f:IsShown() then
        PO.Size(k)
        PA.Paint(k)
        PO.Paint(k)
      end
    end
  end
end)
