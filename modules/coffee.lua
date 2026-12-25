if UpsiUI_Skip then return end pfUI:RegisterModule("coffee", "vanilla:tbc", function ()
  -- UpsiUI :: the coffee button in the options window's header, left of the cog (25 Dec 2026, user: "a coffee icon and a
  -- button putting on the top of our addon"). The same icon (img\octo\coffee.tga = OctoBG\media\coffee.tga), words and
  -- link in UpsiUI, OctoBG and DMorph: change them together.
  -- Mouse over = a big panel, click = a small box with the link. Nothing opens or prints by itself, nothing is locked.
  -- The game cannot open a browser: the link is copied (ClassicAPI) or marked for Ctrl+C.
  local B = pfUI.octoui
  local W = B and B.W
  if not W then return end
  local K = W.C
  local CO = {}
  pfUI.coffee = CO

  CO.LINK = "https://buymeacoffee.com/bdot89" -- (the one place; empty = no button)
  CO.ICON = pfUI_DIR .. "img\\octo\\coffee"
  CO.TITLE = "Enjoying UpsiUI?"
  CO.TEXT = "I make my add-ons in my free time, and they are free and will stay free. If they make your game better, "
    .. "a coffee helps me keep building and fixing them. Thank you for your support!"
  -- (25 Dec 2026, user: "add here maybe when im active ? and replying how many hours the addon has been worked on")
  -- Hours of work, from the times of our saves and work logs: tools/WorkHours.pl writes this line, run it before a release.
  CO.HOURS, CO.SINCE = 330, "October 2026"
  -- When the maker is around most (user: "I'm on all day but this is when im heavy online"), in hours of UTC
  -- (winter; an hour earlier in summer). Shown in the player's own clock: worked out on this PC, nothing is asked or sent.
  CO.FROM, CO.TO = 20, 24

  -- text for the active hours, and true while it is that time now (the line is green then)
  function CO.Active()
    local now, utc, mon = date and date("%H:%M"), date and date("!%H:%M"), date and tonumber(date("!%m"))
    local _, _, h, m = string.find(now or "", "^(%d+):(%d+)")
    local _, _, uh, um = string.find(utc or "", "^(%d+):(%d+)")
    if not (h and uh and mon) then return "Active and replying all day" end
    local mine, theirs = h * 60 + m, uh * 60 + um
    local off = mine - theirs - ((mon > 3 and mon < 11) and 60 or 0)
    local from, to = math.mod(CO.FROM * 60 + off + 2880, 1440), math.mod(CO.TO * 60 + off + 2880, 1440)
    local function Clock(t) return string.format("%02d:%02d", math.floor(t / 60), math.mod(t, 60)) end
    local on = math.mod(mine - from + 1440, 1440) < math.mod(to - from + 1440, 1440)
    return "Active and replying all day, most of all " .. Clock(from) .. " - " .. Clock(to), on
  end

  -- text (or a function giving text, and a colour of its own), size, colour, room above it
  CO.HOVER = {
    { "Support our projects!", 22, 1, .87, 0 },
    { "Support your future!", 18, 1, 1, 1 },
    { "Highly active!", 15, .55, .9, .55, 8 },
    { "Fast response to requests!", 15, .55, .9, .55 },
    { "Even faster bug fixing!", 15, .55, .9, .55 },
    { function() return "About " .. CO.HOURS .. " hours of work since " .. CO.SINCE end, 15, 1, 1, 1, 8 },
    { CO.Active, 15, 1, 1, 1 },
    { "Look at our page for future projects!", 15, 1, .87, 0, 8 },
    { "UpsiUI is free and stays free.", 12, .75, .77, .82, 8 },
    { "Click if you would like to support it.", 12, .75, .77, .82 },
  }

  local function Icon(parent, size, layer)
    local t = parent:CreateTexture(nil, layer or "ARTWORK")
    t:SetTexture(CO.ICON)
    t:SetWidth(size)
    t:SetHeight(size)
    return t
  end
  local function Words(parent, text, size, r, g, b)
    local fs = W.Font(parent:CreateFontString(nil, "OVERLAY"), size, r, g, b)
    fs:SetJustifyH("LEFT")
    fs:SetText(text)
    return fs
  end
  -- a panel under the button, right edges in line, over everything on the page
  local function Panel(strata)
    local p = CreateFrame("Frame", nil, CO.button)
    p:SetFrameStrata(strata)
    p:SetPoint("TOPRIGHT", CO.button, "BOTTOMRIGHT", 0, -6)
    p:SetClampedToScreen(true)
    W.Flat(p, K.panel, 1, K.lineHi)
    p:Hide()
    return p
  end

  -- what the mouse-over says (our own panel: the game's tooltip has one small letter size)
  function CO.Hover()
    if not CO.hover then
      local h = Panel("TOOLTIP")
      Icon(h, 56):SetPoint("TOPLEFT", h, "TOPLEFT", 14, -14)
      h.lines = {}
      for i, l in ipairs(CO.HOVER) do h.lines[i] = Words(h, type(l[1]) == "string" and l[1] or "", l[2], l[3], l[4], l[5]) end
      CO.hover = h
    end
    local h, s = CO.hover, W.TextScale()
    local said = ""
    for i, l in ipairs(CO.HOVER) do
      if type(l[1]) == "function" then
        local text, on = l[1]()
        h.lines[i]:SetText(text)
        if on then h.lines[i]:SetTextColor(.55, .9, .55) else h.lines[i]:SetTextColor(l[3], l[4], l[5]) end
        said = said .. text
      end
    end
    -- (laid out again when the window's text size or the changing lines are not the ones it was made for)
    if h.scaled ~= s or h.said ~= said then
      h.said = said
      h.scaled = s
      local y, wide = 14, 0
      for i, l in ipairs(CO.HOVER) do
        local x = i <= 2 and 82 or 14
        y = y + (l[6] or 0)
        local fs = h.lines[i]
        fs:SetPoint("TOPLEFT", h, "TOPLEFT", x, -y)
        wide = math.max(wide, x + (fs:GetStringWidth() or 0))
        y = y + math.ceil(l[2] * s) + 7
        if i == 2 then y = math.max(y, 76) end -- (below the icon)
      end
      h:SetWidth(math.max(330, math.ceil(wide) + 14))
      h:SetHeight(y + 7)
    end
    h:Show()
  end

  -- the link on the clipboard, or marked for Ctrl+C
  function CO.Copy()
    local box, lc = CO.box, pfUI.api.libclient
    box.link:SetFocus()
    box.link:HighlightText()
    if lc and lc.Copy(CO.LINK, true) then
      box.said:SetText("|cff66dd66Copied.|r Paste it in your browser with Ctrl+V.")
    else
      box.said:SetText("Press Ctrl+C, then paste it in your browser.")
    end
  end

  local function Box()
    local box = Panel("FULLSCREEN_DIALOG")
    box:EnableMouse(true)
    box:SetWidth(440)
    local icon = Icon(box, 40)
    icon:SetPoint("TOPLEFT", box, "TOPLEFT", 12, -10)
    Words(box, CO.TITLE, 20, K.text[1], K.text[2], K.text[3]):SetPoint("LEFT", icon, "RIGHT", 10, 0)
    local text = Words(box, CO.TEXT, 14, K.text[1], K.text[2], K.text[3])
    text:SetPoint("TOPLEFT", box, "TOPLEFT", 14, -60)
    text:SetWidth(412)
    box.text = text
    local link = W.EditBox(box, 312)
    link:SetHeight(24)
    link:SetText(CO.LINK)
    link:SetScript("OnTextChanged", function() -- (to copy from, not to type in)
      if this:GetText() ~= CO.LINK then
        this:SetText(CO.LINK)
        this:HighlightText()
      end
    end)
    link:SetScript("OnEscapePressed", function() box:Hide() end)
    box.link = link
    local copy = W.Button(box, "Copy link", 92, 24)
    W.Font(copy.label, 13)
    copy:SetPoint("LEFT", link, "RIGHT", 8, 0)
    copy:SetScript("OnClick", CO.Copy)
    box.copy = copy
    box.said = Words(box, "", 13, K.dim[1], K.dim[2], K.dim[3])
    box.said:SetPoint("BOTTOMLEFT", box, "BOTTOMLEFT", 14, 12)
    box:SetScript("OnHide", function()
      link:ClearFocus()
      this:Hide() -- (closed with the window: not open again with it)
    end)
    CO.box = box
  end

  function CO.Toggle()
    if CO.box and CO.box:IsShown() then CO.box:Hide() return end
    if CO.hover then CO.hover:Hide() end
    if not CO.box then Box() end
    -- the text (a bit over four lines of our font), the link, the note
    local s = W.TextScale()
    local under = 12 + math.ceil(13 * s) + 9
    CO.box.link:SetFont(W.UIFont(), 13 * s, "") -- (the whole address has to fit: its start scrolled away at 220 px)
    CO.box.link:SetPoint("BOTTOMLEFT", CO.box, "BOTTOMLEFT", 14, under)
    CO.box:SetHeight(60 + math.ceil(math.ceil(4.4 * s) * 14 * s * 1.2) + 8 + 24 + under)
    CO.box.said:SetText("Copy the link and open it in your browser.")
    CO.box:Show()
    -- (the link is marked at once, and Escape closes the box)
    CO.box.link:SetFocus()
    CO.box.link:HighlightText()
  end

  -- left of the cog, at the height of its picture (that sits 2 px above its button's middle); a skin that paints its own big cog plate gets more room (again after a skin swap,
  -- xmas-skin.lua)
  function CO.Place()
    local X = pfUI.xmas
    if not CO.button or not CO.beside then return end
    CO.button:ClearAllPoints()
    CO.button:SetPoint("RIGHT", CO.beside, "LEFT", X and X.Def().cog and -24 or -8, 2)
  end

  -- the button in window f, left of `beside` (octo-options.lua O:Build)
  function CO.Attach(f, beside)
    if CO.LINK == "" or CO.button then return end
    local b = CreateFrame("Button", nil, f)
    b:SetWidth(22)
    b:SetHeight(22)
    b:SetFrameLevel(beside:GetFrameLevel() + 1)
    Icon(b, 22):SetPoint("CENTER", b, "CENTER", 0, 0)
    local hl = Icon(b, 22, "HIGHLIGHT")
    hl:SetPoint("CENTER", b, "CENTER", 0, 0)
    hl:SetBlendMode("ADD")
    hl:SetAlpha(.35)
    b:SetScript("OnEnter", function() if not (CO.box and CO.box:IsShown()) then CO.Hover() end end)
    b:SetScript("OnLeave", function() if CO.hover then CO.hover:Hide() end end)
    b:SetScript("OnHide", function() if CO.hover then CO.hover:Hide() end end)
    b:SetScript("OnClick", CO.Toggle)
    CO.button, CO.beside = b, beside
    CO.Place()
    return b
  end
end)
