if UpsiUI_Skip then return end pfUI:RegisterModule("chat-whispers", "vanilla:tbc", function ()
  -- pfUI Octo :: whisper window (chat phase 3, docs\chat-spec.md, 23 Oct
  -- 2026; the user asked for "automatic whisper window options" from Prat -
  -- Prat hands this to WIM; both are other people's code, nothing copied).
  -- (20 Nov 2026, user: "it is highly spammed and when doing masterlooting ... it opens 10 windows at once when people
  -- bid with a whisper to me ... make one window with tabs in for people one bar that controls them all make it simple
  -- and easy to navigate") ONE window: a tab per person down the left (class icon, name in class colour, unread
  -- count), the conversation of the picked one on the right with a box to answer in, and one bar on top that works
  -- on the picked person (invite / target / who / close) and the window (fold). A new whisper never steals the
  -- tab you are on or your typing: its tab lights up and counts. Tab in the answer box jumps to the next unread one.
  -- Right-click a tab to close it; shift-click the bar's x to close them all. In combat a new whisper can wait
  -- until it ends, or open folded. The last lines per person are kept (pfUI_cache.whispers) for next time.
  -- Settings C.chat.whisper; options: Chat > Whispers.
  local WH = { windows = {}, order = {}, queue = {}, scroll = 0 }
  pfUI.whispers = WH
  local function S() return C.chat.whisper end
  local ME = UnitName("player")
  local TABH = 20

  local function Accent()
    if GetAccentColor then return GetAccentColor() end
    return .2, .55, .9
  end
  local function Font() return pfUI.font_default, tonumber(S().fontsize) or 12 end
  local function Store()
    pfUI_cache.whispers = pfUI_cache.whispers or {}
    local key = (ME or "?") .. "-" .. (GetRealmName and GetRealmName() or "")
    pfUI_cache.whispers[key] = pfUI_cache.whispers[key] or {}
    return pfUI_cache.whispers[key]
  end

  -- who someone is: class, level, guild (pfUI's unit scan; asks for it)
  local function Who(name)
    local class, level, _, _, guild
    if GetUnitData then class, level, _, _, guild = GetUnitData(name, true) end
    if (not level or level == 0) and pfUI.chatPlus and pfUI.chatPlus.levels then level = pfUI.chatPlus.levels[name] end
    return class, level, guild
  end
  WH.Who = Who
  local function Hex(class)
    local c = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
    if not c then return nil end
    return string.format("|cff%02x%02x%02x", math.floor(c.r * 255), math.floor(c.g * 255), math.floor(c.b * 255))
  end
  local function SetIcon(tex, class)
    local coords = class and CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[class]
    if coords then
      tex:SetTexture(pfUI.media["img:classicons"])
      tex:SetTexCoord(coords[1], coords[2], coords[3], coords[4])
      tex:Show()
    else
      tex:Hide()
    end
  end

  local function Btn(parent, label, tip, fn)
    local b = CreateFrame("Button", nil, parent)
    b:SetWidth(18)
    b:SetHeight(18)
    b:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
    b:SetBackdropColor(.1, .1, .12, 1)
    b:SetBackdropBorderColor(.25, .25, .28, 1)
    b.text = b:CreateFontString(nil, "OVERLAY")
    b.text:SetFont(pfUI.font_default, 10, "OUTLINE")
    b.text:SetPoint("CENTER", b, "CENTER", 0, 0)
    b.text:SetText(label)
    b:SetScript("OnClick", fn)
    b:SetScript("OnEnter", function()
      local r, g, bb = Accent()
      this:SetBackdropBorderColor(r, g, bb, 1)
      GameTooltip:SetOwner(this, "ANCHOR_TOP")
      GameTooltip:SetText(tip, 1, 1, 1)
      GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() this:SetBackdropBorderColor(.25, .25, .28, 1) GameTooltip:Hide() end)
    return b
  end

  -- ---------------------------------------------------------------- the one window

  local H
  local function Hub()
    if H then return H end
    H = CreateFrame("Frame", "pfWhisperHub", UIParent)
    H:SetFrameStrata("MEDIUM")
    H:SetWidth(tonumber(S().hubwidth) or 440)
    H:SetHeight(tonumber(S().hubheight) or 230)
    H:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
    H:SetMovable(true)
    H:SetResizable(true)
    H:EnableMouse(true)
    H:SetClampedToScreen(true)
    if H.SetMinResize then H:SetMinResize(280, 130) end
    H:SetScript("OnMouseDown", function() WH.Seen(WH.windows[WH.active]) end)

    -- the bar: drag to move, click to fold; its buttons work on the picked person
    local bar = CreateFrame("Button", nil, H)
    bar:SetPoint("TOPLEFT", H, "TOPLEFT", 1, -1)
    bar:SetPoint("TOPRIGHT", H, "TOPRIGHT", -1, -1)
    bar:SetHeight(22)
    bar.bg = bar:CreateTexture(nil, "BACKGROUND")
    bar.bg:SetAllPoints(bar)
    bar.bg:SetTexture("Interface\\Buttons\\WHITE8X8")
    bar:RegisterForDrag("LeftButton")
    bar:SetScript("OnDragStart", function() H:StartMoving() end)
    bar:SetScript("OnDragStop", function()
      H:StopMovingOrSizing()
      S().x, S().y = tostring(math.floor(H:GetLeft() + .5)), tostring(math.floor(H:GetTop() + .5))
    end)
    bar:SetScript("OnClick", function() WH.Fold() end)
    H.bar = bar
    H.icon = bar:CreateTexture(nil, "ARTWORK")
    H.icon:SetWidth(16)
    H.icon:SetHeight(16)
    H.icon:SetPoint("LEFT", bar, "LEFT", 4, 0)
    H.title = bar:CreateFontString(nil, "OVERLAY")
    H.title:SetFont(pfUI.font_default, 12, "OUTLINE")
    H.title:SetPoint("LEFT", H.icon, "RIGHT", 4, 0)
    H.title:SetJustifyH("LEFT")

    local function Who_() return WH.active end
    H.close = Btn(bar, "x", "Close this conversation (it is kept)\nShift-click: close them all", function()
      if IsShiftKeyDown() then WH.CloseAll() else WH.Close(Who_()) end
    end)
    H.close:SetPoint("RIGHT", bar, "RIGHT", -2, 0)
    H.fold = Btn(bar, "_", "Fold / unfold the window", function() WH.Fold() end)
    H.fold:SetPoint("RIGHT", H.close, "LEFT", -2, 0)
    H.whob = Btn(bar, "?", "/who - level, guild and zone", function() if Who_() then SendWho("n-" .. Who_()) end end)
    H.whob:SetPoint("RIGHT", H.fold, "LEFT", -8, 0)
    H.target = Btn(bar, "T", "Target them (when near)", function() if Who_() then TargetByName(Who_(), true) end end)
    H.target:SetPoint("RIGHT", H.whob, "LEFT", -2, 0)
    H.invite = Btn(bar, "+", "Invite to your group", function() if Who_() then InviteByName(Who_()) end end)
    H.invite:SetPoint("RIGHT", H.target, "LEFT", -2, 0)
    -- (24 Nov 2026, user: "add date picker also to make it easier to look back in time") the days this page has lines
    -- for, newest first: pick one and the page scrolls to it (Shift + wheel down: back to now)
    H.days = Btn(H, "Days  v", "Jump to a day", function() WH.DaysMenu(this) end)
    H.days:SetWidth(56)
    H.days:Hide()
    -- the green "+3": new messages waiting; click it to go to the oldest one
    local badge = CreateFrame("Button", nil, bar)
    badge:SetHeight(18)
    badge:SetWidth(1)
    badge:SetPoint("RIGHT", H.invite, "LEFT", -8, 0)
    badge:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
    badge:SetBackdropColor(.05, .45, .12, 1)
    badge:SetBackdropBorderColor(.3, 1, .4, 1)
    badge.text = badge:CreateFontString(nil, "OVERLAY")
    badge.text:SetFont(pfUI.font_default, 12, "OUTLINE")
    badge.text:SetPoint("CENTER", badge, "CENTER", 0, 0)
    badge.text:SetTextColor(.6, 1, .6)
    badge:SetScript("OnClick", function() WH.GoNew() end)
    badge:SetScript("OnEnter", function()
      GameTooltip:SetOwner(this, "ANCHOR_TOP")
      GameTooltip:SetText("New messages", .4, 1, .5)
      -- oldest first: the order Tab and this button take them in
      local list = {}
      for _, n in ipairs(WH.order) do
        local c = WH.windows[n]
        if c.open and (c.unread or 0) > 0 then table.insert(list, c) end
      end
      table.sort(list, function(a, b) return (a.since or 0) < (b.since or 0) end)
      for _, c in ipairs(list) do
        GameTooltip:AddDoubleLine((Hex(Who(c.who)) or "|cffffffff") .. c.who .. "|r  " .. (c.last or ""), "+" .. c.unread, 1, 1, 1, .4, 1, .5)
      end
      GameTooltip:AddLine("Click: go to the oldest one (Tab in the box: the next)", .7, .7, .7)
      GameTooltip:Show()
    end)
    badge:SetScript("OnLeave", function() GameTooltip:Hide() end)
    badge:Hide()
    H.badge = badge
    H.title:SetPoint("RIGHT", badge, "LEFT", -4, 0)

    -- the tabs down the left (the mouse wheel scrolls them when there are many)
    local list = CreateFrame("Frame", nil, H)
    list:SetPoint("TOPLEFT", bar, "BOTTOMLEFT", 2, -3)
    list:SetPoint("BOTTOMLEFT", H, "BOTTOMLEFT", 3, 4)
    list:SetWidth(tonumber(S().tabwidth) or 120)
    list:EnableMouseWheel(true)
    list:SetScript("OnMouseWheel", function()
      WH.scroll = WH.scroll - arg1
      WH.Layout()
    end)
    H.list = list
    -- (5 Dec 2026) the list can change height on its own (inside the chat): fit the names again
    list:SetScript("OnSizeChanged", function() if WH.Layout then WH.Layout() end end)
    list.more = list:CreateFontString(nil, "OVERLAY")
    list.more:SetFont(pfUI.font_default, 10, "OUTLINE")
    list.more:SetPoint("BOTTOM", list, "BOTTOM", 0, 0)
    list.more:SetTextColor(.6, .6, .6)
    local line = H:CreateTexture(nil, "ARTWORK")
    line:SetTexture("Interface\\Buttons\\WHITE8X8")
    line:SetVertexColor(.2, .2, .24, 1)
    line:SetWidth(1)
    line:SetPoint("TOPLEFT", list, "TOPRIGHT", 2, 0)
    line:SetPoint("BOTTOMLEFT", list, "BOTTOMRIGHT", 2, 0)
    H.line = line

    -- (23 Nov 2026, user: old whispers "in a drop down menu", guild and raid history, "a really good navigation system
    -- ... hidden and brought back with a small arrow") the top of the list: everyone whispered with in the kept days
    local hist = Btn(list, "History", "Old whispers", function() WH.HistoryMenu(this) end)
    hist:SetHeight(18)
    hist:SetPoint("TOPLEFT", list, "TOPLEFT", 0, 0)
    hist:SetPoint("TOPRIGHT", list, "TOPRIGHT", 0, 0)
    hist.text:SetFont(pfUI.font_default, 11, "OUTLINE")
    hist.text:SetText("History  |cff888888v|r")
    hist:SetScript("OnEnter", function()
      local r, g, b = Accent()
      this:SetBackdropBorderColor(r, g, b, 1)
      GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
      GameTooltip:SetText("Old whispers", 1, 1, 1)
      GameTooltip:AddLine("Everyone you whispered with in the last " .. (C.chat.history and C.chat.history.days or 30)
        .. " days, newest first. Pick one to open the whole conversation.", .7, .7, .7, 1)
      GameTooltip:Show()
    end)
    H.hist = hist
    -- the bottom of the list: a button per kept channel (guild, officer, party, raid, battleground, say)
    H.chans = {}
    local CHH = pfUI.chatHistory
    for i, k in ipairs(CHH and CHH.KINDS or {}) do
      local kind = k
      local b = Btn(list, k.short, k.name .. " history", function() WH.OpenChannel(kind.key) end)
      b.text:SetTextColor(k.color[1], k.color[2], k.color[3])
      b.histKind = k
      b:SetScript("OnEnter", function()
        local r, g, bb = Accent()
        this:SetBackdropBorderColor(r, g, bb, 1)
        GameTooltip:SetOwner(this, "ANCHOR_TOP")
        GameTooltip:SetText(this.histKind.name, this.histKind.color[1], this.histKind.color[2], this.histKind.color[3])
        local n = table.getn(CHH.Lines(this.histKind.key))
        GameTooltip:AddLine(n .. " lines kept. Click: read it, and talk there from the box.", .7, .7, .7, 1)
        GameTooltip:Show()
      end)
      b:SetScript("OnLeave", function() WH.PaintChans() GameTooltip:Hide() end)
      H.chans[i] = b
    end
    -- the arrow on the dividing line: the list folds away and comes back
    local arrow = CreateFrame("Button", nil, H)
    arrow:SetWidth(10)
    arrow:SetHeight(26)
    arrow:SetFrameLevel(H:GetFrameLevel() + 5)
    arrow:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
    arrow:SetBackdropColor(.1, .1, .12, 1)
    arrow:SetBackdropBorderColor(.25, .25, .28, 1)
    arrow.text = arrow:CreateFontString(nil, "OVERLAY")
    arrow.text:SetFont(pfUI.font_default, 10, "OUTLINE")
    arrow.text:SetPoint("CENTER", arrow, "CENTER", 1, 0)
    arrow:SetPoint("CENTER", line, "CENTER", 0, 0)
    arrow:SetScript("OnClick", function()
      S().listhidden = S().listhidden == "1" and "0" or "1"
      WH.ApplyList()
    end)
    arrow:SetScript("OnEnter", function()
      local r, g, b = Accent()
      this:SetBackdropBorderColor(r, g, b, 1)
      GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
      GameTooltip:SetText(S().listhidden == "1" and "Show the list" or "Hide the list", 1, 1, 1)
      GameTooltip:Show()
    end)
    arrow:SetScript("OnLeave", function() this:SetBackdropBorderColor(.25, .25, .28, 1) GameTooltip:Hide() end)
    H.arrow = arrow

    -- the picked conversation goes here
    local page = CreateFrame("Frame", nil, H)
    page:SetPoint("TOPLEFT", list, "TOPRIGHT", 6, 0)
    page:SetPoint("BOTTOMRIGHT", H, "BOTTOMRIGHT", -4, 26)
    H.page = page

    -- the box to answer in (one, for whoever is picked)
    local eb = CreateFrame("EditBox", nil, H)
    -- (an edit box with no font shows no text and errors on typing in 1.12)
    if eb.SetFontObject and ChatFontNormal then eb:SetFontObject(ChatFontNormal) end
    if eb.SetFont then eb:SetFont(Font()) end
    eb:SetPoint("BOTTOMLEFT", page, "BOTTOMLEFT", -2, -22)
    eb:SetPoint("BOTTOMRIGHT", H, "BOTTOMRIGHT", -16, 4)
    eb:SetHeight(18)
    eb:SetAutoFocus(false)
    if eb.SetTextInsets then eb:SetTextInsets(4, 4, 0, 0) end
    eb:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
    eb:SetBackdropColor(0, 0, 0, .6)
    eb:SetBackdropBorderColor(.25, .25, .28, 1)
    eb:SetScript("OnEnterPressed", function()
      local text = this:GetText()
      if text and text ~= "" and WH.active then WH.Send(WH.active, text) end
      this:SetText("")
    end)
    eb:SetScript("OnEscapePressed", function() this:ClearFocus() end)
    -- Tab: the next one with something unread (or just the next one); Shift-Tab goes back
    eb:SetScript("OnTabPressed", function() WH.Next(IsShiftKeyDown() and -1 or 1) end)
    eb:SetScript("OnEditFocusGained", function() this.focused = true WH.Seen(WH.windows[WH.active]) end)
    -- (1.12 edit boxes have no HasFocus: the focus is noted here)
    eb:SetScript("OnEditFocusLost", function() this.focused = nil end)
    H.edit = eb
    -- (3 Dec 2026, Discord) shift-clicking an item, a link or a name pastes into the game's chat box only while it is
    -- shown: while you type in a whisper, the paste goes into the whisper instead
    if ChatFrameEditBox and not ChatFrameEditBox.pfWhisperPaste then
      ChatFrameEditBox.pfWhisperPaste = true
      local insert, visible = ChatFrameEditBox.Insert, ChatFrameEditBox.IsVisible
      ChatFrameEditBox.Insert = function(self, text)
        if H.edit and H.edit.focused and H:IsShown() then return H.edit:Insert(text) end
        return insert(self, text)
      end
      ChatFrameEditBox.IsVisible = function(self)
        if H.edit and H.edit.focused and H:IsShown() then return 1 end
        return visible(self)
      end
    end

    -- the corner grip: drag to size
    local grip = CreateFrame("Button", nil, H)
    grip:SetWidth(12)
    grip:SetHeight(12)
    grip:SetPoint("BOTTOMRIGHT", H, "BOTTOMRIGHT", -1, 1)
    grip.tex = grip:CreateTexture(nil, "OVERLAY")
    grip.tex:SetAllPoints(grip)
    grip.tex:SetTexture("Interface\\Buttons\\WHITE8X8")
    grip.tex:SetVertexColor(.4, .4, .45, .6)
    grip:SetScript("OnMouseDown", function() H:StartSizing("BOTTOMRIGHT") end)
    grip:SetScript("OnMouseUp", function()
      H:StopMovingOrSizing()
      S().hubwidth, S().hubheight = tostring(math.floor(H:GetWidth() + .5)), tostring(math.floor(H:GetHeight() + .5))
      if H:GetLeft() and H:GetTop() then S().x, S().y = tostring(math.floor(H:GetLeft() + .5)), tostring(math.floor(H:GetTop() + .5)) end
      WH.Layout()
    end)
    H.grip = grip

    -- unread tabs (and the window edge, while you are not typing in it) pulse
    -- (green, like the "+3" badge, which pulses with them)
    H:SetScript("OnUpdate", function()
      local r, g, b = .3, 1, .4
      local a = .55 + .45 * math.abs(math.sin(GetTime() * 3))
      if H.badge:IsShown() then
        H.badge:SetBackdropBorderColor(r, g, b, a)
        H.badge:SetBackdropColor(.05, .3 + .2 * a, .12, 1)
      end
      local any
      for _, c in pairs(WH.windows) do
        if c.unread and c.unread > 0 and c.tab:IsShown() then
          any = true
          c.tab:SetBackdropBorderColor(r, g, b, a)
        end
      end
      local lit = any and not H.edit.focused
      if lit then H:SetBackdropBorderColor(r, g, b, a)
      elseif this.lit then H:SetBackdropBorderColor(.2, .2, .24, 1) end
      this.lit = lit
    end)
    H:SetScript("OnSizeChanged", function() WH.Layout() end)
    -- (19 Nov 2026: "no window opens with the test") a new frame counts as shown in the real client: made hidden,
    -- it is placed and shown like any other
    H:Hide()
    WH.hub = H
    return H
  end

  local function Place()
    local x, y = tonumber(S().x), tonumber(S().y)
    H:ClearAllPoints()
    if x and y then H:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x, y)
    elseif pfUI.chat and pfUI.chat.left and pfUI.chat.left:IsShown() then
      -- (10 Dec 2026, dennis: "id love when it would open above the chatpanel") over the chat, clear of its typing box
      H:SetPoint("BOTTOMLEFT", pfUI.chat.left, "TOPLEFT", 0, 36)
    else H:SetPoint("CENTER", UIParent, "CENTER", 200, 80) end
  end
  -- (10 Dec 2026, user: "bring back the floating whisper window AS AN OPTION") C.chat.whisper.place = "chat" (inside the
  -- new chat) | "float" (a window of its own in front of the rest, moved and sized freely). The old chat always floats.
  function WH.WantsChat() return S().place ~= "float" end
  -- (20 Dec 2026, Antimuggles with a video: picking a chat design "never changes" the chat) the new chat needs this
  -- module, but it was not even started with the part "Whisper Window" off - as it is on every new character - and the
  -- chat stayed as it was without a word. It always starts now; with the part off, whispers are left alone unless the
  -- new chat shows them inside it.
  function WH.Quiet()
    if not (C.disabled and C.disabled["chat-whispers"] == "1") then return false end
    return not (C.chat.style == "new" and WH.WantsChat())
  end
  -- the window and all in it on one layer (a 1.12 child keeps the layer it was made on)
  local function Layer(f, strata)
    f:SetFrameStrata(strata)
    for _, k in ipairs({ f:GetChildren() }) do Layer(k, strata) end
  end
  function WH.ApplyPlace()
    local CBm = pfUI.chatBar
    local was = H and H:IsShown() and WH.active
    if CBm and CBm.Apply then CBm.Apply() end
    if was and WH.windows[was] then WH.Open(was, true) end
  end
  -- back to its spot above the chat
  function WH.ResetPlace()
    S().x, S().y = "", ""
    if H and not WH.embedded then Place() end
  end

  -- one person: a tab and a page of lines
  local function Make(name)
    Hub()
    local c = { who = name, unread = 0 }
    local tab = CreateFrame("Button", nil, H.list)
    tab:SetHeight(TABH)
    tab:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
    tab:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    tab:EnableMouse(true)
    tab:SetFrameLevel(H.list:GetFrameLevel() + 3)
    tab.icon = tab:CreateTexture(nil, "ARTWORK")
    tab.icon:SetWidth(14)
    tab.icon:SetHeight(14)
    -- (5 Dec 2026, user: "add a red x at the end square to all to remove them") a small red square with an x closes it
    tab.x = CreateFrame("Button", nil, tab)
    tab.x:SetWidth(14)
    tab.x:SetHeight(14)
    tab.x:SetPoint("RIGHT", tab, "RIGHT", -3, 0)
    tab.x:SetFrameLevel(tab:GetFrameLevel() + 2)
    tab.x:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
    tab.x:SetBackdropColor(.55, .08, .08, .9)
    tab.x:SetBackdropBorderColor(.9, .2, .2, 1)
    tab.x.t = tab.x:CreateFontString(nil, "OVERLAY")
    tab.x.t:SetFont(pfUI.font_default, 10, "OUTLINE")
    tab.x.t:SetPoint("CENTER", tab.x, "CENTER", 1, 0)
    tab.x.t:SetText("x")
    tab.x.who = name
    tab.x:SetScript("OnClick", function() WH.Close(this.who) end)
    tab.x:SetScript("OnEnter", function()
      this:SetBackdropColor(.85, .12, .12, 1)
      GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
      GameTooltip:SetText("Close " .. this.who, 1, .4, .4)
      GameTooltip:AddLine("The conversation is kept (History).", .7, .7, .7)
      GameTooltip:Show()
    end)
    tab.x:SetScript("OnLeave", function() this:SetBackdropColor(.55, .08, .08, .9) GameTooltip:Hide() end)
    tab.icon:SetPoint("LEFT", tab, "LEFT", 3, 0)
    tab.count = tab:CreateFontString(nil, "OVERLAY")
    tab.count:SetFont(pfUI.font_default, 10, "OUTLINE")
    tab.count:SetPoint("RIGHT", tab, "RIGHT", -20, 0)
    tab.count:SetTextColor(.4, 1, .5)
    tab.text = tab:CreateFontString(nil, "OVERLAY")
    tab.text:SetFont(pfUI.font_default, 11, "OUTLINE")
    tab.text:SetPoint("LEFT", tab.icon, "RIGHT", 3, 0)
    tab.text:SetPoint("RIGHT", tab.count, "LEFT", -2, 0)
    tab.text:SetJustifyH("LEFT")
    tab.who = name
    tab:SetScript("OnClick", function()
      if arg1 == "RightButton" then WH.Close(this.who) else WH.Select(this.who) end
    end)
    tab:SetScript("OnEnter", function()
      GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
      GameTooltip:SetText(this.who, 1, 1, 1)
      GameTooltip:AddLine("Click: show   Right-click or the red x: close (it is kept)", .7, .7, .7)
      GameTooltip:Show()
    end)
    tab:SetScript("OnLeave", function() GameTooltip:Hide() end)
    tab:Hide()
    c.tab = tab

    local msg = CreateFrame("ScrollingMessageFrame", nil, H.page)
    -- (19 Nov 2026, mechanism: "new whisper window per person seems to not be working") a font straight away: the 1.12
    -- client refuses AddMessage on a message frame with none, and the kept conversation goes in before WH.Paint
    if msg.SetFontObject and ChatFontNormal then msg:SetFontObject(ChatFontNormal) end
    if msg.SetFont then msg:SetFont(Font()) end
    msg:SetAllPoints(H.page)
    if msg.SetFading then msg:SetFading(false) end
    if msg.SetMaxLines then msg:SetMaxLines(200) end
    if msg.SetJustifyH then msg:SetJustifyH("LEFT") end
    msg:EnableMouseWheel(true)
    -- (24 Nov 2026, user: "shift scroll down will take you to the current time of chat no matter how far you have
    -- scrolled") Shift + wheel: down = the newest line, up = the oldest kept
    msg:SetScript("OnMouseWheel", function()
      if IsShiftKeyDown() then
        if arg1 > 0 then if this.ScrollToTop then this:ScrollToTop() end
        elseif this.ScrollToBottom then this:ScrollToBottom() end
        return
      end
      if arg1 > 0 then if this.ScrollUp then this:ScrollUp() end elseif this.ScrollDown then this:ScrollDown() end
    end)
    -- every line counted, so the day picker knows how far back a day starts
    c.count, c.days = 0, {}
    local add = msg.AddMessage
    msg.AddMessage = function(self, text, r, g, b, id, hold)
      c.count = c.count + 1
      return add(self, text, r, g, b, id, hold)
    end
    msg:SetScript("OnMouseDown", function() WH.Seen(WH.windows[WH.active]) end)
    -- (3 Dec 2026, Discord, Wolfahrt: "can't click on loot and can't shift+click on a loot to put it on the chat
    -- window") links in a whisper are clickable like in chat: the game's SetItemRef shows them / shift-click pastes
    msg:EnableMouse(true)
    msg:SetScript("OnHyperlinkClick", function() SetItemRef(arg1, arg2, arg3) end)
    msg:Hide()
    c.msg = msg
    c.edit = H.edit
    function c:IsShown() return self.open and H:IsShown() end
    return c
  end

  -- the tabs in order, the ones that do not fit scrolled away
  -- the channel row along the bottom of the list (only the kept kinds), the picked one lit
  function WH.ChanRow()
    if not H then return 0 end
    -- (inside the chat the top bar has these)
    if WH.embedded then for _, b in ipairs(H.chans) do b:Hide() end return 0 end
    local shown = {}
    local CHH = pfUI.chatHistory
    for _, b in ipairs(H.chans) do
      if S().channels ~= "0" and CHH and CHH.On(b.histKind.key) then table.insert(shown, b) else b:Hide() end
    end
    local n = table.getn(shown)
    if n == 0 then return 0 end
    local w = H.list:GetWidth() or 120
    local each = (w - (n - 1) * 2) / n
    for i, b in ipairs(shown) do
      b:ClearAllPoints()
      b:SetWidth(math.max(8, each))
      b:SetHeight(18)
      b:SetPoint("BOTTOMLEFT", H.list, "BOTTOMLEFT", (i - 1) * (each + 2), 0)
      b:Show()
    end
    WH.PaintChans()
    return 22
  end
  function WH.PaintChans()
    if not H then return end
    local r, g, b = Accent()
    for _, btn in ipairs(H.chans) do
      if WH.active == "#" .. btn.histKind.key then
        btn:SetBackdropColor(r * .35, g * .35, b * .35, 1)
        btn:SetBackdropBorderColor(r, g, b, 1)
      else
        btn:SetBackdropColor(.1, .1, .12, 1)
        btn:SetBackdropBorderColor(.25, .25, .28, 1)
      end
    end
  end
  -- the list shown, or folded to nothing by the arrow on the dividing line
  function WH.ApplyList()
    if not H then return end
    -- (24 Nov 2026, user: "what is this side bar for in guild chat") the list is the people you whisper with: on a
    -- channel's page (guild, raid ...) it has no use and goes, the page takes the whole width
    local chanPage = WH.active and WH.windows[WH.active] and WH.windows[WH.active].chan
    local hide = S().listhidden == "1" or H.folded or chanPage
    if hide then
      H.list:Hide()
      H.list:SetWidth(1)
    else
      H.list:SetWidth(tonumber(S().tabwidth) or 120)
      if not H.folded then H.list:Show() end
    end
    if H.folded or chanPage then H.line:Hide() H.arrow:Hide() else H.line:Show() H.arrow:Show() end
    H.arrow.text:SetText(S().listhidden == "1" and ">" or "<")
    WH.Layout()
  end

  function WH.Layout()
    if not H then return end
    local open = {}
    -- (a channel's page has no tab of its own: its button in the row below is its tab)
    for _, name in ipairs(WH.order) do
      local c = WH.windows[name]
      if c.open and not c.chan then table.insert(open, name) end
    end
    local below = WH.ChanRow()
    H.list.more:ClearAllPoints()
    H.list.more:SetPoint("BOTTOM", H.list, "BOTTOM", 0, below)
    -- (5 Dec 2026, user: "make this show 6 names not only 3 make them fit nice") rows shrink (down to 15 px) so at least
    -- 6 names fit; the "more" line only takes room when some are scrolled away
    local room = (H.list:GetHeight() or 0) - (WH.embedded and 0 or 20) - below
    local n = table.getn(open)
    local rowh = TABH
    local fit = math.floor(room / (rowh + 1))
    if n > fit then
      room = room - 12
      local want = math.min(n, 6)
      if math.floor(room / (rowh + 1)) < want then rowh = math.max(15, math.floor(room / want) - 1) end
      fit = math.floor(room / (rowh + 1))
    end
    fit = math.max(1, fit)
    if n <= fit then fit = n end
    WH.fit = fit
    local most = math.max(0, table.getn(open) - fit)
    if WH.scroll > most then WH.scroll = most end
    if WH.scroll < 0 then WH.scroll = 0 end
    local y = WH.embedded and 0 or 20
    if WH.embedded then H.hist:Hide() else H.hist:Show() end
    for i, name in ipairs(open) do
      local tab = WH.windows[name].tab
      tab:ClearAllPoints()
      if i > WH.scroll and i <= WH.scroll + fit then
        tab:SetPoint("TOPLEFT", H.list, "TOPLEFT", 0, -y)
        tab:SetPoint("TOPRIGHT", H.list, "TOPRIGHT", 0, -y)
        tab:SetHeight(rowh)
        tab:Show()
        y = y + rowh + 1
      else
        tab:Hide()
      end
    end
    -- how many are scrolled away, with their unread count
    local hidden, waiting = 0, 0
    for i, name in ipairs(open) do
      if i <= WH.scroll or i > WH.scroll + fit then
        hidden = hidden + 1
        waiting = waiting + (WH.windows[name].unread or 0)
      end
    end
    if hidden > 0 then
      H.list.more:SetText(hidden .. " more" .. (waiting > 0 and ("  |cff66ff66+" .. waiting .. "|r") or "") .. "  (scroll)")
    else
      H.list.more:SetText("")
    end
    WH.PaintBadge()
  end

  -- a tab's look, and the bar when it is the picked one
  function WH.Paint(c)
    if not c then return end
    if c.chan then
      -- a channel's page: its name in its colour, how far back it goes; the person buttons stand aside
      local font, size = Font()
      if c.msg.SetFont then c.msg:SetFont(font, size, "") end
      if WH.active ~= c.who then return end
      H.icon:Hide()
      local k = c.chan
      local hex = string.format("|cff%02x%02x%02x", math.floor(k.color[1] * 255), math.floor(k.color[2] * 255), math.floor(k.color[3] * 255))
      local CHH = pfUI.chatHistory
      local n = CHH and table.getn(CHH.Lines(k.key)) or 0
      H.title:SetText(hex .. k.name .. "|r |cff888888history - " .. n .. " lines, " .. (C.chat.history.days or 30) .. " days|r")
      H.invite:Hide() H.target:Hide() H.whob:Hide()
      H:SetBackdropColor(.06, .06, .08, .94)
      H.bar.bg:SetVertexColor(.12, .12, .15, 1)
      if H.edit.SetFont then H.edit:SetFont(font, size, "") end
      WH.PaintChans()
      return
    end
    if WH.active == c.who then H.invite:Show() H.target:Show() H.whob:Show() WH.PaintChans() end
    local class, level, guild = Who(c.who)
    local hex = Hex(class)
    local active = WH.active == c.who
    SetIcon(c.tab.icon, class)
    c.tab.text:SetText((hex or "|cffffffff") .. c.who .. "|r")
    c.tab.count:SetText((c.unread or 0) > 0 and ("+" .. c.unread) or "")
    local r, g, b = Accent()
    if active then
      c.tab:SetBackdropColor(r * .35, g * .35, b * .35, 1)
      c.tab:SetBackdropBorderColor(r, g, b, 1)
    else
      c.tab:SetBackdropColor(.1, .1, .12, 1)
      if (c.unread or 0) == 0 then c.tab:SetBackdropBorderColor(.2, .2, .24, 1) end
    end
    local font, size = Font()
    if c.msg.SetFont then c.msg:SetFont(font, size, "") end
    if not active then return end
    SetIcon(H.icon, class)
    local extra = ""
    if level and level ~= 0 then extra = " |cff999999" .. level .. "|r" end
    if guild and guild ~= "" then extra = extra .. " |cff66cc66<" .. guild .. ">|r" end
    if c.test then extra = extra .. " |cff888888(test)|r" end
    H.title:SetText((hex or "|cffffffff") .. c.who .. "|r" .. extra)
    local bg = c.test and .1 or .06
    H:SetBackdropColor(bg, bg, .08, .94)
    H.bar.bg:SetVertexColor(.12, .12, .15, 1)
    if H.edit.SetFont then H.edit:SetFont(font, size, "") end
  end
  function WH.PaintAll() for _, c in pairs(WH.windows) do WH.Paint(c) end WH.PaintBadge() end

  -- ---------------------------------------------------------------- messages

  local function Stamp(t) return "|cff888888" .. date("%H:%M", t) .. "|r " end
  -- one line in someone's page (dir: "in", "out", "sys")
  local function Line(c, dir, text, t)
    local r, g, b = 1, .5, 1
    local who
    if dir == "out" then
      r, g, b = .75, .55, .9
      who = "|cff999999" .. (ME or "Me") .. ":|r "
    elseif dir == "sys" then
      r, g, b = .7, .7, .7
      who = ""
    else
      who = (Hex(Who(c.who)) or "|cffffffff") .. c.who .. ":|r "
    end
    c.msg:AddMessage(Stamp(t) .. who .. text, r, g, b)
  end

  -- keep the conversation (the last lines per person)
  local function Keep(name, dir, text, t)
    -- (the made-up test conversations are not kept)
    if WH.windows[name] and WH.windows[name].test then return end
    -- (24 Dec 2026) the chat history keeps it already
    if pfUI.chatHistory and pfUI.chatHistory.On("whisper") then return end
    local s = Store()
    s[name] = s[name] or {}
    table.insert(s[name], { t = t, dir = dir, msg = text })
    local keep = tonumber(S().history) or 50
    while table.getn(s[name]) > keep do table.remove(s[name], 1) end
    -- (25 Nov 2026, code review: the lines per name were capped, the names never) now and then: names silent for
    -- WH.KEEP_DAYS go, and the quietest beyond WH.MAXNAMES
    WH.keepN = (WH.keepN or 0) + 1
    if WH.keepN >= 50 then WH.keepN = 0 WH.Prune() end
  end
  WH.KEEP_DAYS, WH.MAXNAMES = 60, 300
  function WH.Prune()
    local s = Store()
    local now, list = time(), {}
    for who, lines in pairs(s) do
      local last = lines[table.getn(lines)]
      local t = last and last.t or 0
      if now - t > WH.KEEP_DAYS * 86400 then s[who] = nil else table.insert(list, { who, t }) end
    end
    if table.getn(list) > WH.MAXNAMES then
      table.sort(list, function(a, b) return a[2] > b[2] end)
      for i = WH.MAXNAMES + 1, table.getn(list) do s[list[i][1]] = nil end
    end
  end

  -- a dividing line when a new day starts in a page ("- Monday 23 November -")
  local function DayLine(c, t)
    local d = date("%Y-%m-%d", t or time())
    if c.day ~= d then
      c.day = d
      -- (where this day starts, for the day picker)
      if c.days then table.insert(c.days, { d = d, t = t or time(), at = (c.count or 0) + 1 }) end
      c.msg:AddMessage("|cff8a7a55--  " .. date("%A %d %B", t or time()) .. "  --|r")
    end
  end
  WH.DayLine = DayLine
  -- one channel line: "12:04 Name: text" in the channel's colour, the name in its class colour
  local function ChanLine(c, sender, text, t)
    DayLine(c, t)
    local k = c.chan
    local hex = Hex(Who(sender)) or "|cffffffff"
    c.msg:AddMessage(Stamp(t) .. hex .. (sender or "?") .. ":|r " .. (text or ""), k.color[1], k.color[2], k.color[3])
  end
  -- the lines kept by the chat history (chat-history.lua), or the window's own last lines before it existed;
  -- skip = the line that is arriving right now (it is added by WH.Add after this)
  local function Fill(c, skip)
    local CHH = pfUI.chatHistory
    local lines
    if CHH then lines = c.chan and CHH.Lines(c.chan.key) or CHH.Lines("whisper", c.who) end
    if lines and table.getn(lines) > 0 then
      local n = table.getn(lines)
      if skip then
        local lt, _, text = CHH.Unpack(lines[n])
        if text == skip and lt and lt >= time() - 2 then n = n - 1 end
      end
      -- (the page holds the newest ones: its message frame keeps MAXLINES)
      local from = math.max(1, n - WH.MAXLINES + 20)
      for i = from, n do
        local t, who, text = CHH.Unpack(lines[i])
        if t then
          if c.chan then
            ChanLine(c, who, text, t)
          else
            DayLine(c, t)
            Line(c, string.sub(who or "", 1, 1) == ">" and "out" or "in", text, t)
          end
        end
      end
      if n > 0 then c.msg:AddMessage("|cff666666- earlier -|r") end
      return
    end
    for _, e in ipairs(Store()[c.who] or {}) do Line(c, e.dir, e.msg, e.t) end
    if table.getn(Store()[c.who] or {}) > 0 then c.msg:AddMessage("|cff666666- earlier -|r") end
  end
  WH.MAXLINES = 1500

  -- someone's tab: made (with the kept lines) and in the list; name "#guild" etc. = a channel's page
  -- (23 Dec 2026) a frame can never be freed, and every new person made ten: someone new takes over a closed
  -- conversation's window (its lines are kept, History). More than MAXOPEN tabs: the oldest one you have read closes.
  WH.MAXOPEN = 30
  local function Reuse(name)
    local people, closed = 0, nil
    for i = table.getn(WH.order), 1, -1 do
      local n = WH.order[i]
      local c = WH.windows[n]
      if c and not c.chan and not c.test then
        if c.open then people = people + 1 elseif not closed then closed = n end
      end
    end
    if not closed and people >= WH.MAXOPEN then
      for i = table.getn(WH.order), 1, -1 do
        local n = WH.order[i]
        local c = WH.windows[n]
        if not closed and c and c.open and not c.chan and not c.test and (c.unread or 0) == 0 and WH.active ~= n then
          WH.Close(n)
          closed = n
        end
      end
    end
    if not closed then return end
    local c = WH.windows[closed]
    WH.windows[closed] = nil
    for i, n in ipairs(WH.order) do if n == closed then table.remove(WH.order, i) break end end
    c.day, c.since, c.last, c.chan, c.open = nil, nil, nil, nil, nil
    c.who, c.unread, c.count, c.days = name, 0, 0, {}
    c.tab.who, c.tab.x.who = name, name
    if c.msg.Clear then c.msg:Clear() end
    return c
  end
  local function Ensure(name, skip)
    local c = WH.windows[name]
    if not c then
      c = string.sub(name, 1, 1) ~= "#" and Reuse(name) or Make(name)
      WH.windows[name] = c
      table.insert(WH.order, name)
      local CHH = pfUI.chatHistory
      if string.sub(name, 1, 1) == "#" and CHH then c.chan = CHH.BYKEY[string.sub(name, 2)] end
      if c.msg.SetMaxLines then c.msg:SetMaxLines(WH.MAXLINES) end
      Fill(c, skip)
      if WH.Lift then WH.Lift() end
    end
    if not c.open then
      c.open = true
      WH.Layout()
    end
    return c
  end

  -- (23 Nov 2026, user: "combine the chats so you can quick toggle between this window and the original window ... with
  -- a new top bar on the chat", NEW STYLE in Chat options) the window can sit INSIDE the left chat, under the new top
  -- bar (chat-bar.lua): no title bar of its own, not moved or sized, and a new whisper never covers your chat - it
  -- counts on the top bar until you open it. WH.Embed(false) puts the floating window back.
  -- (10 Dec 2026, dennis: fps, clock and friends drew through the typing box) the info strip along the chat's foot
  -- keeps its room, as it does under the chat's own lines (chat.lua)
  function WH.BottomRoom()
    local strip = pfUI.panel and pfUI.panel.left
    if strip and strip:IsShown() and not (pfUI_config.position and pfUI_config.position["pfPanelLeft"]) then
      return (tonumber(strip:GetHeight()) or 20) + 5
    end
    return 3
  end
  -- (10 Dec 2026, dennis on Discord: the conversation's buttons lay on the chat bar) room between the chat bar and an
  -- open conversation, for a second row of buttons (chat-bar.lua CB.PaintConvo)
  function WH.Drop(d)
    if (WH.drop or 0) == d then return end
    WH.drop = d
    if WH.embedded and H and WH.embedTop then H:SetPoint("TOPLEFT", WH.embedTop, "BOTTOMLEFT", 0, -1 - d) end
  end
  function WH.Embed(on)
    Hub()
    local chat = pfUI.chat and pfUI.chat.left
    if on and chat then
      WH.embedded = true
      -- (24 Nov 2026, user in game: clicking G O P R B "does not filter them down or bring up only that chat" - the view
      -- opened UNDER the chat's own text: parented into the chat panel, its layer was a guess.) It stays on UIParent in
      -- the MEDIUM layer, above every chat window, pinned over the chat panel's area; it goes when the chat panel goes.
      H:SetParent(UIParent)
      Layer(H, "MEDIUM")
      H:SetToplevel(false)
      -- (24 Nov 2026, in game: every line faint - "nothing shows") NO SetFrameLevel here: on 1.12 it raises the window
      -- but not what is in it, so its own dark backdrop covered its text, list and lines. MEDIUM alone is above the chat.
      if not chat.pfWhisperHook and HookScript then
        chat.pfWhisperHook = true
        HookScript(chat, "OnHide", function() if WH.embedded and H then H:Hide() if WH.onChange then WH.onChange() end end end)
      end
      H:ClearAllPoints()
      -- (under the chat bar when NEW STYLE has one: chat-bar.lua sets WH.embedTop)
      local top = WH.embedTop or chat.panelTop
      if top then
        H:SetPoint("TOPLEFT", top, "BOTTOMLEFT", 0, -1 - (WH.drop or 0))
      else
        H:SetPoint("TOPLEFT", chat, "TOPLEFT", 3, -24)
      end
      H:SetPoint("BOTTOMRIGHT", chat, "BOTTOMRIGHT", -3, WH.BottomRoom())
      H.bar:SetHeight(1)
      H.bar:Hide()
      H.grip:Hide()
      H:SetMovable(false)
      H:SetBackdropBorderColor(0, 0, 0, 0)
      H.folded = nil
      -- (24 Nov 2026, user: opening Whispers "bumps off the R and B and brings up group invite etc") invite / target /
      -- who sit in the conversation's top-right corner, not on the chat bar
      for i, b in ipairs({ H.whob, H.target, H.invite }) do
        b:SetParent(H)
        b:SetFrameLevel(H:GetFrameLevel() + 20)
        b:ClearAllPoints()
        b:SetPoint("TOPRIGHT", H, "TOPRIGHT", -4 - (i - 1) * 20, -4)
      end
      -- (24 Nov 2026, user: "they are hiding under everything its impossible to see") the chat's own lines drew through
      -- an open conversation: while one shows, the chat windows of the left panel are made invisible (they still
      -- take every message) and come back when you return to chat
      if not H.pfCoverHooks and HookScript then
        H.pfCoverHooks = true
        HookScript(H, "OnShow", function() if WH.embedded then WH.CoverChat(true) end end)
        HookScript(H, "OnHide", function() WH.CoverChat(false) end)
      end
      H:Hide()
    elseif WH.embedded then
      WH.embedded = nil
      H:Hide()
      WH.CoverChat(false)
      H:SetParent(UIParent)
      -- (the person buttons back on the window's own bar)
      for _, b in ipairs({ H.whob, H.target, H.invite }) do b:SetParent(H.bar) b:ClearAllPoints() end
      H.whob:SetPoint("RIGHT", H.fold, "LEFT", -8, 0)
      H.target:SetPoint("RIGHT", H.whob, "LEFT", -2, 0)
      H.invite:SetPoint("RIGHT", H.target, "LEFT", -2, 0)
      H.bar:SetHeight(22)
      H.bar:Show()
      H.grip:Show()
      H:SetMovable(true)
      H:SetBackdropBorderColor(.2, .2, .24, 1)
      H:SetWidth(tonumber(S().hubwidth) or 440)
      H:SetHeight(tonumber(S().hubheight) or 230)
    end
    WH.ApplyList()
    if WH.onChange then WH.onChange() end
  end
  -- what is in the window always above its own backdrop: list and page one level up, the lines and tabs two
  function WH.Lift()
    if not H then return end
    local base = H:GetFrameLevel() or 1
    H.list:SetFrameLevel(base + 1)
    H.page:SetFrameLevel(base + 1)
    if H.edit then H.edit:SetFrameLevel(base + 2) end
    for _, c in pairs(WH.windows) do
      if c.msg then c.msg:SetFrameLevel(base + 2) end
      if c.tab then c.tab:SetFrameLevel(base + 2) end
    end
    if H.arrow then H.arrow:SetFrameLevel(base + 5) end
  end
  -- the left chat's windows invisible (true) or back (false); they keep every message meanwhile
  function WH.CoverChat(on)
    local chat = pfUI.chat and pfUI.chat.left
    if not chat then return end
    for i = 1, (_G.NUM_CHAT_WINDOWS or 7) do
      local f = _G["ChatFrame" .. i]
      if f and f.GetParent and f:GetParent() == chat then
        if on then
          if not f.pfCovered then f.pfCovered = f:GetAlpha() or 1 end
          f:SetAlpha(0)
        elseif f.pfCovered then
          f:SetAlpha(f.pfCovered)
          f.pfCovered = nil
        end
      end
    end
    WH.covered = on and true or nil
  end
  -- the embedded window's colour: the chat's own, solid enough to cover the chat under it
  -- (28 Nov 2026: the chat's own colour and opacity, chat-bar.lua CB.ChatBG - the background slider showed no change
  -- while a conversation was open)
  local function EmbedLook()
    local CBm = pfUI.chatBar
    if CBm and CBm.ChatBG and C.chat.global.custombg == "1" then
      H:SetBackdropColor(CBm.ChatBG())
    else
      H:SetBackdropColor(.05, .05, .06, .97)
    end
    H:SetBackdropBorderColor(0, 0, 0, 0)
  end

  local function ShowHub()
    if WH.embedded then
      local chat = pfUI.chat and pfUI.chat.left
      if chat then H:SetPoint("BOTTOMRIGHT", chat, "BOTTOMRIGHT", -3, WH.BottomRoom()) end
      if not H:IsShown() then H:Show() WH.ApplyList() end
      EmbedLook()
      WH.Lift()
      if WH.onChange then WH.onChange() end
      return
    end
    if not H:IsShown() then
      H:SetWidth(tonumber(S().hubwidth) or 440)
      H:SetHeight(H.folded and 24 or (tonumber(S().hubheight) or 230))
      Place()
      -- (27 Dec 2026, Lobo: "bag and the popup chat still seems to comingle") it was in the bags' own layer: now with the
      -- other windows, under the bags, and to the front when it opens or is clicked
      Layer(H, "MEDIUM")
      H:SetToplevel(true)
      H:Show()
      WH.ApplyList()
    end
  end

  -- pick whose conversation is shown
  function WH.Select(name)
    local c = WH.windows[name]
    if not c then return end
    local old = WH.active and WH.windows[WH.active]
    WH.active = name
    if not c.chan then WH.lastPerson = name end
    WH.lastView = name
    for _, o in pairs(WH.windows) do if o ~= c then o.msg:Hide() end end
    -- (the people list only on a whisper's page; the day picker on every page)
    if WH.listChan ~= (c.chan and true or false) then
      WH.listChan = c.chan and true or false
      WH.ApplyList()
    end
    if WH.PaintDays then WH.PaintDays() end
    -- (24 Nov 2026, user: "like a conversation just carrying on from the last time you spoke") always at its newest line
    if not H.folded then
      c.msg:Show()
      if c.msg.ScrollToBottom then c.msg:ScrollToBottom() end
    end
    if old and old ~= c then WH.Paint(old) end
    -- scrolled away? bring its tab into view
    local i = 0
    for _, n in ipairs(WH.order) do
      if WH.windows[n].open and not WH.windows[n].chan then i = i + 1 end
      if n == name then break end
    end
    if c.chan then i = WH.scroll + 1 end
    if i <= WH.scroll then WH.scroll = i - 1 WH.Layout()
    elseif i > WH.scroll + (WH.fit or 1) then WH.scroll = i - (WH.fit or 1) WH.Layout() end
    WH.Seen(c)
  end

  -- open someone's tab, pick it and show the window
  function WH.Open(name, quiet)
    if not name then return end
    local c = Ensure(name)
    ShowHub()
    WH.Select(name)
    if not quiet and not H.folded then H.edit:SetFocus() end
    return c
  end

  function WH.Add(name, dir, text, t)
    t = t or time()
    if not (name and text) then return end
    Keep(name, dir, text, t)
    local c = WH.windows[name]
    if not (c and c:IsShown()) and UnitAffectingCombat("player") and S().combat == "wait" then
      -- (a tab made earlier keeps its lines: this one goes in it too)
      if c then
        if dir == "in" and (c.unread or 0) == 0 then c.msg:AddMessage("|cff33ff33--------  new  --------|r") end
        Line(c, dir, text, t)
        if dir == "in" then WH.Mark(c, text) end
      end
      WH.queue[name] = true
      return
    end
    local fresh = not c
    -- (a new tab: the kept lines go in first, without this one - it follows below)
    c = Ensure(name, text)
    local wasHidden = not H:IsShown()
    -- (20 Nov 2026, user: "it shows on this bar with green +1 ... when you open it will go to the new message. Or start
    -- in order of oldest new message to newest") unread unless it is the conversation you are looking at
    local viewing = WH.active == name and H:IsShown() and not H.folded
    local unread = dir == "in" and not viewing
    -- a "new" line where the unread part starts
    if not fresh and unread and (c.unread or 0) == 0 then c.msg:AddMessage("|cff33ff33--------  new  --------|r") end
    if fresh and dir == "in" and unread then c.msg:AddMessage("|cff33ff33--------  new  --------|r") end
    -- (5 Dec 2026, user: "If a player whispers you naturally they go to the top of the list")
    if dir == "in" then
      for i, n in ipairs(WH.order) do if n == name then table.remove(WH.order, i) break end end
      table.insert(WH.order, 1, name)
    end
    DayLine(c, t)
    Line(c, dir, text, t)
    -- (inside the chat - NEW STYLE - and not open: it waits on the top bar, your chat stays in view)
    local quiet = WH.embedded and wasHidden
    if wasHidden and not quiet then
      if UnitAffectingCombat("player") and S().combat == "fold" then H.folded = true H.combatFolded = true WH.ApplyFold() end
      ShowHub()
    end
    -- a new whisper never takes the tab you are on: it is picked only when nothing is, or the window was shut
    if quiet then
      -- (nothing picked: the bar's Whispers button goes to the oldest new one)
    elseif wasHidden or not WH.active or not WH.windows[WH.active].open then
      WH.Select(name)
    elseif WH.active == name and dir == "out" then
      WH.Seen(c)
    end
    if unread then WH.Mark(c, text) end
    WH.lastT[name] = t
    WH.Paint(c)
    WH.Layout()
    if WH.PaintPage then WH.PaintPage() end
    return c
  end

  -- one more unread line for someone (the oldest new one is answered first)
  WH.seq = 0
  function WH.Mark(c, text)
    if (c.unread or 0) == 0 then
      WH.seq = WH.seq + 1
      c.since = WH.seq
    end
    c.unread = (c.unread or 0) + 1
    c.last = text
  end

  function WH.Seen(c)
    if not c then return end
    c.unread = 0
    c.since = nil
    WH.Paint(c)
    WH.Layout()
  end

  -- the open tab waiting longest with something new
  function WH.Oldest(skip)
    local best
    for _, n in ipairs(WH.order) do
      local c = WH.windows[n]
      if c.open and not c.chan and n ~= skip and (c.unread or 0) > 0 and (not best or (c.since or 0) < (WH.windows[best].since or 0)) then best = n end
    end
    return best
  end
  function WH.Unread()
    local total, people = 0, 0
    for _, c in pairs(WH.windows) do
      if c.open and not c.chan and (c.unread or 0) > 0 then total = total + c.unread people = people + 1 end
    end
    return total, people
  end

  -- Tab: the oldest new message first (or just the next tab); Shift-Tab: the tab before
  function WH.Next(dir)
    if dir == 1 then
      local o = WH.Oldest(WH.active)
      if o then WH.Select(o) return o end
    end
    local open = {}
    local at = 1
    for _, n in ipairs(WH.order) do
      if WH.windows[n].open and not WH.windows[n].chan then
        table.insert(open, n)
        if n == WH.active then at = table.getn(open) end
      end
    end
    local n = table.getn(open)
    if n < 2 then return end
    local i = math.mod(at - 1 + dir + n * 2, n) + 1
    WH.Select(open[i])
    return open[i]
  end

  -- the green "+3" on the bar, and while folded the newest line in the title
  function WH.PaintBadge()
    if not H then return end
    -- (the chat's top bar shows the same counts)
    if WH.onChange then WH.onChange() end
    local total, people = WH.Unread()
    local b = H.badge
    if total == 0 then
      b:Hide()
      b:SetWidth(1)
      if H.folded and WH.active then WH.Paint(WH.windows[WH.active]) end
      return
    end
    b.text:SetText("+" .. total .. (people > 1 and ("  |cffccffcc" .. people .. " people|r") or ""))
    b:SetWidth(math.floor((b.text:GetStringWidth() or 20) + 14))
    b:Show()
    if H.folded then
      -- the newest of the new lines
      local newest
      for _, c in pairs(WH.windows) do
        if c.open and not c.chan and (c.unread or 0) > 0 and (not newest or (c.since or 0) > (newest.since or 0)) then newest = c end
      end
      if newest then
        SetIcon(H.icon, (Who(newest.who)))
        H.title:SetText((Hex(Who(newest.who)) or "|cffffffff") .. newest.who .. ":|r |cffffffff" .. (newest.last or "") .. "|r")
      end
    end
  end

  -- open on the oldest new message
  function WH.GoNew()
    if not H then return end
    if H.folded then H.folded = false WH.ApplyFold() end
    local o = WH.Oldest()
    if o then WH.Select(o) end
    H.edit:SetFocus()
  end

  function WH.ApplyFold()
    if not H then return end
    if H.folded then
      H:SetHeight(24)
      H.list:Hide() H.page:Hide() H.edit:Hide() H.grip:Hide()
    else
      H:SetHeight(tonumber(S().hubheight) or 230)
      H.page:Show() H.edit:Show() H.grip:Show()
      local c = WH.active and WH.windows[WH.active]
      if c then c.msg:Show() end
    end
    -- (the list, its dividing line and arrow as the arrow left them)
    WH.ApplyList()
  end

  -- ---------------------------------------------------------------- the day picker

  -- a day's name in the menu: Today, Yesterday, else "Mon 22 Nov"
  function WH.DayName(t)
    local d = date("%Y-%m-%d", t)
    if d == date("%Y-%m-%d", time()) then return "Today" end
    if d == date("%Y-%m-%d", time() - 86400) then return "Yesterday" end
    return date("%a %d %b", t)
  end
  -- scroll page c so that day entry e (its divider line) is at the top
  function WH.JumpDay(c, e)
    if not (c and c.msg) then return end
    c.msg:ScrollToBottom()
    if not e then return end
    local up = (c.count or 0) - (e.at or 0)
    for _ = 1, math.min(up, WH.MAXLINES) do c.msg:ScrollUp() end
  end
  -- the menu: "Now" first, then every day of the page, newest first
  function WH.DaysMenu(anchor)
    local c = WH.active and WH.windows[WH.active]
    local W = pfUI.octoui and pfUI.octoui.W
    if not (c and W and W.Menu) then return end
    if WH.dmenu and WH.dmenu:IsShown() then WH.dmenu:Hide() return end
    local opts = { { key = 0, label = "|cff66ff66Now|r  (the newest line)" } }
    for i = table.getn(c.days or {}), 1, -1 do
      table.insert(opts, { key = i, label = WH.DayName(c.days[i].t) })
    end
    WH.dmenu = W.Menu(anchor, opts, 150, function(i)
      if WH.dmenu then WH.dmenu:Hide() end
      WH.JumpDay(c, i and i > 0 and c.days[i] or nil)
    end)
    if WH.dmenu then WH.dmenu:Show() end
    return opts
  end
  -- the button: at the top right of the page, left of + T ? on a whisper's page; only with more than one day
  function WH.PaintDays()
    if not H or not H.days then return end
    -- (5 Dec 2026, user: move them "to top bar give them the layouts style you have picked for your chat frame") inside
    -- the chat, the chat's own top bar carries Days / Invite / Target / Who (chat-bar.lua CB.PaintConvo)
    if WH.embedded and WH.barButtons then
      for _, b in ipairs({ H.days, H.whob, H.target, H.invite }) do b:Hide() end
      if WH.onChange then WH.onChange() end
      return
    end
    for _, b in ipairs({ H.whob, H.target, H.invite }) do b:Show() end
    local c = WH.active and WH.windows[WH.active]
    if not c or H.folded or table.getn(c.days or {}) < 1 then H.days:Hide() return end
    H.days:ClearAllPoints()
    H.days:SetFrameLevel((H:GetFrameLevel() or 1) + 20)
    if c.chan or not WH.embedded then
      H.days:SetPoint("TOPRIGHT", H, "TOPRIGHT", c.chan and -4 or -4, WH.embedded and -4 or -28)
    else
      H.days:SetPoint("TOPRIGHT", H, "TOPRIGHT", -4 - 3 * 20 - 4, -4)
    end
    H.days:Show()
  end

  -- the chat's top bar: is a conversation showing, and which
  function WH.Showing() return H and H:IsShown() and WH.active or nil end
  function WH.HideView() if H then H:Hide() end if WH.onChange then WH.onChange() end end
  -- whispers: the oldest new one, else the last person you were talking to, else the first open tab
  function WH.ShowWhispers()
    local name = WH.Oldest()
    if not name and WH.lastPerson and WH.windows[WH.lastPerson] then name = WH.lastPerson end
    if not name then
      for _, n in ipairs(WH.order) do
        local c = WH.windows[n]
        if c.open and not c.chan then name = n break end
      end
    end
    if not name then return nil end
    WH.Open(name, true)
    return name
  end

  -- a channel's history page (guild, officer, party, raid, bg, say); the box below talks there
  function WH.OpenChannel(key)
    local CHH = pfUI.chatHistory
    if not (CHH and CHH.BYKEY[key]) then return end
    local name = "#" .. key
    local c = Ensure(name)
    c.unread = 0
    ShowHub()
    if H.folded then H.folded = false WH.ApplyFold() end
    WH.Select(name)
    WH.Paint(c)
    return c
  end
  -- a new channel line while its page is made: added (counted, never pulsing, when you look elsewhere)
  function WH.ChannelLine(key, sender, text, t)
    local c = WH.windows["#" .. key]
    if not c then return end
    ChanLine(c, sender, text, t or time())
    if WH.active ~= c.who then c.unread = (c.unread or 0) + 1 end
  end

  -- old whispers: everyone in the kept days, newest first; picking one opens the whole conversation
  function WH.HistoryMenu(anchor)
    local CHH = pfUI.chatHistory
    local W = pfUI.octoui and pfUI.octoui.W
    if not CHH then return end
    -- (23 Nov 2026, user: "clicking on history again should hide" it) a second click shuts it
    if WH.menu and WH.menu:IsShown() then
      WH.menu:Hide()
      return
    end
    local opts = {}
    for _, p in ipairs(CHH.People()) do
      local hex = Hex(Who(p.name)) or "|cffffffff"
      table.insert(opts, { key = p.name, label = hex .. p.name .. "|r  |cff888888" .. date("%d %b %H:%M", p.t) .. "  -  " .. p.n .. " lines|r" })
    end
    if table.getn(opts) == 0 then
      DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r: no old whispers kept yet.")
      return
    end
    local function Pick(name)
      if WH.menu then WH.menu:Hide() end
      if name then WH.Open(name, true) end
    end
    if W and W.LongMenu then
      if WH.menu then WH.menu:Hide() end
      WH.menu = W.LongMenu(anchor, opts, 260, Pick)
      if WH.menu then WH.menu:Show() end
    else
      Pick(opts[1].key)
    end
    return opts
  end
  -- fold (true), unfold (false) or flip (nil) the window
  function WH.Fold(_, fold)
    if not H then return end
    if fold == nil then fold = not H.folded end
    local was = H.folded
    H.folded = fold
    -- (your own fold or unfold: the fight no longer decides)
    H.combatFolded = nil
    WH.ApplyFold()
    -- unfolding goes to the oldest new message
    if was and not fold then
      local o = WH.Oldest()
      if o then WH.Select(o) end
    end
    WH.Layout()
  end

  -- ---------------------------------------------------------------- the Whispers page
  -- (5 Dec 2026, user: "when i click whispers it should bring up the whispers page and make it easy to add people to
  -- it. New whispers will go to the top and be flagged ... Scrollable if many and easy to close with a right click the
  -- window should be NEAT and easy to read") Everyone you talk to in one list over the chat: new ones on top with a
  -- green flag and count, then the rest newest first. The box on top finds a name or starts a new whisper (Enter).
  -- Left-click a row: that conversation. Right-click anywhere, Esc or x: shut.
  local PROW, PROWS = 26, 9
  WH.lastT = {}
  local P
  local function PageRows()
    local CHH = pfUI.chatHistory
    local seen, out = {}, {}
    local function Put(name, t, n)
      if not name or seen[name] or string.sub(name, 1, 1) == "#" then return end
      seen[name] = true
      local c = WH.windows[name]
      table.insert(out, { name = name, t = math.max(t or 0, WH.lastT[name] or 0), n = n or 0,
        unread = c and (c.unread or 0) or 0, since = c and c.since or 0, last = c and c.last })
    end
    if CHH and CHH.People then for _, p in ipairs(CHH.People()) do Put(p.name, p.t, p.n) end end
    for _, n in ipairs(WH.order) do Put(n, 0, 0) end
    local filter = P and P.box:GetText() or ""
    if filter ~= "" then
      local f, kept = string.lower(filter), {}
      for _, e in ipairs(out) do if string.find(string.lower(e.name), f, 1, true) then table.insert(kept, e) end end
      out = kept
    end
    -- new ones first (the newest new on top), then the rest by last time
    table.sort(out, function(a, b)
      if (a.unread > 0) ~= (b.unread > 0) then return a.unread > 0 end
      if a.unread > 0 then return a.since > b.since end
      return a.t > b.t
    end)
    return out
  end

  local function PageWhen(t)
    if not t or t == 0 then return "" end
    if date("%Y-%m-%d", t) == date("%Y-%m-%d", time()) then return date("%H:%M", t) end
    return date("%d %b", t)
  end

  local function BuildPage()
    if P then return P end
    P = CreateFrame("Frame", "pfWhisperPage", UIParent)
    P:SetToplevel(true)
    table.insert(UISpecialFrames, "pfWhisperPage")
    P:SetFrameStrata("DIALOG")
    P:SetClampedToScreen(true)
    P:EnableMouse(true)
    P:EnableMouseWheel(true)
    P:SetHeight(34 + 28 + PROWS * PROW + 22)
    P:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
    P:SetBackdropColor(.06, .07, .08, .97)
    P:SetBackdropBorderColor(.22, .24, .27, 1)
    P.off = 0
    P:SetScript("OnMouseUp", function() if arg1 == "RightButton" then P:Hide() end end)
    P:SetScript("OnMouseWheel", function()
      P.off = P.off - (arg1 or 0) * 3
      WH.PaintPage()
    end)
    P:SetScript("OnHide", function() P.box:ClearFocus() if WH.onChange then WH.onChange() end end)

    local r, g, b = Accent()
    P.title = P:CreateFontString(nil, "OVERLAY")
    P.title:SetFont(pfUI.font_default, 14, "OUTLINE")
    P.title:SetPoint("TOPLEFT", P, "TOPLEFT", 10, -10)
    P.title:SetText("Whispers")
    P.title:SetTextColor(1, 1, 1)
    P.sub = P:CreateFontString(nil, "OVERLAY")
    P.sub:SetFont(pfUI.font_default, 11, "")
    P.sub:SetPoint("LEFT", P.title, "RIGHT", 8, -1)
    P.close = Btn(P, "x", "Close (or right-click anywhere)", function() P:Hide() end)
    P.close:SetPoint("TOPRIGHT", P, "TOPRIGHT", -6, -7)
    P.rule = P:CreateTexture(nil, "ARTWORK")
    P.rule:SetTexture(r, g, b, .6)
    P.rule:SetHeight(1)
    P.rule:SetPoint("TOPLEFT", P, "TOPLEFT", 8, -31)
    P.rule:SetPoint("TOPRIGHT", P, "TOPRIGHT", -8, -31)

    -- find / add someone
    local box = CreateFrame("EditBox", "pfWhisperPageBox", P)
    box:SetHeight(22)
    box:SetPoint("TOPLEFT", P, "TOPLEFT", 8, -37)
    box:SetPoint("TOPRIGHT", P, "TOPRIGHT", -8, -37)
    box:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
    box:SetBackdropColor(.1, .11, .13, 1)
    box:SetBackdropBorderColor(.25, .25, .28, 1)
    box:SetTextInsets(8, 8, 0, 0)
    box:SetFont(pfUI.font_default, 12, "")
    box:SetTextColor(1, 1, 1)
    box:SetAutoFocus(false)
    box:SetMaxLetters(24)
    box.hint = box:CreateFontString(nil, "OVERLAY")
    box.hint:SetFont(pfUI.font_default, 11, "")
    box.hint:SetTextColor(.5, .5, .55)
    box.hint:SetPoint("LEFT", box, "LEFT", 8, 0)
    box.hint:SetText("+  Type a name to find or whisper someone new, then Enter")
    box:SetScript("OnTextChanged", function()
      if this:GetText() == "" then this.hint:Show() else this.hint:Hide() end
      P.off = 0
      WH.PaintPage()
    end)
    box:SetScript("OnEnterPressed", function()
      local name = this:GetText()
      name = string.gsub(name or "", "%s", "")
      if name == "" then this:ClearFocus() return end
      name = string.upper(string.sub(name, 1, 1)) .. string.lower(string.sub(name, 2))
      this:SetText("")
      this:ClearFocus()
      P:Hide()
      WH.Open(name)
    end)
    box:SetScript("OnEscapePressed", function()
      if this:GetText() ~= "" then this:SetText("") else this:ClearFocus() P:Hide() end
    end)
    box:SetScript("OnEditFocusGained", function() local ar, ag, ab = Accent() this:SetBackdropBorderColor(ar, ag, ab, 1) end)
    box:SetScript("OnEditFocusLost", function() this:SetBackdropBorderColor(.25, .25, .28, 1) end)
    P.box = box

    P.rows = {}
    for i = 1, PROWS do
      local row = CreateFrame("Button", nil, P)
      row:SetHeight(PROW - 2)
      row:SetPoint("TOPLEFT", P, "TOPLEFT", 8, -64 - (i - 1) * PROW)
      row:SetPoint("TOPRIGHT", P, "TOPRIGHT", -16, -64 - (i - 1) * PROW)
      row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
      row.bg = row:CreateTexture(nil, "BACKGROUND")
      row.bg:SetAllPoints(row)
      row.flag = row:CreateTexture(nil, "ARTWORK")
      row.flag:SetTexture(.3, 1, .4, 1)
      row.flag:SetWidth(3)
      row.flag:SetPoint("TOPLEFT", row, "TOPLEFT", 0, 0)
      row.flag:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 0, 0)
      row.icon = row:CreateTexture(nil, "ARTWORK")
      row.icon:SetWidth(16)
      row.icon:SetHeight(16)
      row.icon:SetPoint("LEFT", row, "LEFT", 8, 0)
      row.name = row:CreateFontString(nil, "OVERLAY")
      row.name:SetFont(pfUI.font_default, 12, "")
      row.name:SetPoint("LEFT", row, "LEFT", 30, 0)
      row.pill = row:CreateFontString(nil, "OVERLAY")
      row.pill:SetFont(pfUI.font_default, 10, "OUTLINE")
      row.pill:SetPoint("LEFT", row.name, "RIGHT", 8, 0)
      row.pill:SetTextColor(.4, 1, .5)
      row.when = row:CreateFontString(nil, "OVERLAY")
      row.when:SetFont(pfUI.font_default, 11, "")
      row.when:SetTextColor(.55, .55, .6)
      row.when:SetPoint("RIGHT", row, "RIGHT", -6, 0)
      row.last = row:CreateFontString(nil, "OVERLAY")
      row.last:SetFont(pfUI.font_default, 11, "")
      row.last:SetTextColor(.62, .62, .66)
      row.last:SetJustifyH("LEFT")
      row.last:SetPoint("LEFT", row.pill, "RIGHT", 8, 0)
      row.last:SetPoint("RIGHT", row.when, "LEFT", -8, 0)
      row:SetScript("OnEnter", function() this.bg:SetTexture(1, 1, 1, .07) end)
      row:SetScript("OnLeave", function() WH.PaintRowBg(this) end)
      row:SetScript("OnClick", function()
        if arg1 == "RightButton" then P:Hide() return end
        local name = this.who
        P:Hide()
        if name then WH.Open(name, true) end
      end)
      P.rows[i] = row
    end

    -- a slim scroll thumb
    P.track = P:CreateTexture(nil, "ARTWORK")
    P.track:SetTexture(1, 1, 1, .05)
    P.track:SetWidth(4)
    P.track:SetPoint("TOPRIGHT", P, "TOPRIGHT", -7, -64)
    P.track:SetHeight(PROWS * PROW - 2)
    P.thumb = P:CreateTexture(nil, "OVERLAY")
    P.thumb:SetTexture(r, g, b, .9)
    P.thumb:SetWidth(4)

    P.foot = P:CreateFontString(nil, "OVERLAY")
    P.foot:SetFont(pfUI.font_default, 10, "")
    P.foot:SetTextColor(.5, .5, .55)
    P.foot:SetPoint("BOTTOMLEFT", P, "BOTTOMLEFT", 10, 7)
    P.foot:SetText("Click: open    Right-click: close    Wheel: scroll")
    P.empty = P:CreateFontString(nil, "OVERLAY")
    P.empty:SetFont(pfUI.font_default, 12, "")
    P.empty:SetTextColor(.55, .55, .6)
    P.empty:SetPoint("TOP", P, "TOP", 0, -100)
    P:Hide()
    return P
  end

  function WH.PaintRowBg(row)
    if row.unread then row.bg:SetTexture(.3, 1, .4, .09)
    elseif row.odd then row.bg:SetTexture(1, 1, 1, .025)
    else row.bg:SetTexture(0, 0, 0, 0) end
  end

  function WH.PaintPage()
    if not (P and P:IsShown()) then return end
    local list = PageRows()
    local n = table.getn(list)
    local maxOff = math.max(0, n - PROWS)
    P.off = math.max(0, math.min(maxOff, math.floor(P.off or 0)))
    local total, people = WH.Unread()
    if total > 0 then
      P.sub:SetText("|cff66ff66" .. total .. " new|r  |cff888888from " .. people .. (people == 1 and " person" or " people") .. "|r")
    else
      P.sub:SetText("|cff888888" .. n .. (n == 1 and " person" or " people") .. "|r")
    end
    for i = 1, PROWS do
      local row, e = P.rows[i], list[i + P.off]
      if e then
        local class = Who(e.name)
        SetIcon(row.icon, class)
        row.who = e.name
        row.name:SetText((Hex(class) or "|cffffffff") .. e.name .. "|r")
        row.unread = e.unread > 0
        row.odd = math.mod(i + P.off, 2) == 0
        if row.unread then
          row.flag:Show()
          row.pill:SetText("NEW " .. e.unread)
          row.last:SetText(e.last or "")
        else
          row.flag:Hide()
          row.pill:SetText("")
          row.last:SetText(e.n > 0 and (e.n .. " lines") or "")
        end
        row.when:SetText(PageWhen(e.t))
        WH.PaintRowBg(row)
        row:Show()
      else
        row.who = nil
        row:Hide()
      end
    end
    if n == 0 then
      P.empty:SetText(P.box:GetText() ~= "" and "Nobody by that name yet - press Enter to whisper them" or "No whispers yet")
      P.empty:Show()
    else
      P.empty:Hide()
    end
    if maxOff > 0 then
      local h = PROWS * PROW - 2
      local th = math.max(16, h * PROWS / n)
      P.thumb:SetHeight(th)
      P.thumb:ClearAllPoints()
      P.thumb:SetPoint("TOP", P.track, "TOP", 0, -(h - th) * P.off / maxOff)
      P.track:Show() P.thumb:Show()
    else
      P.track:Hide() P.thumb:Hide()
    end
  end

  function WH.PageShown() return P and P:IsShown() end
  -- show / shut the page over the chat (host = the chat window it sits on)
  function WH.TogglePage(host)
    BuildPage()
    if P:IsShown() then P:Hide() return end
    -- (5 Dec 2026, user: "clicking whisper again shouldnt close it should just bring up the whisper list") inside the chat
    -- the conversation stays open under the list
    if H and H:IsShown() and not WH.embedded then WH.HideView() end
    P:ClearAllPoints()
    host = host or DEFAULT_CHAT_FRAME
    P:SetWidth(math.max(320, math.min(460, host:GetWidth() or 360)))
    P:SetPoint("BOTTOMLEFT", host, "TOPLEFT", 0, 6)
    P.off = 0
    P.box:SetText("")
    P:Show()
    WH.PaintPage()
  end
  -- (5 Dec 2026, user: "a quick add player ... a + with add player") the Whispers list with its name box ready to type in
  function WH.AddPlayer(host)
    BuildPage()
    if not P:IsShown() then WH.TogglePage(host) end
    P.box:SetFocus()
  end

  -- close someone's tab (the conversation is kept); the window goes with the last one
  function WH.Close(name)
    local c = name and WH.windows[name]
    if not c then return end
    c.open = nil
    c.unread = 0
    c.tab:Hide()
    c.msg:Hide()
    if WH.active == name then
      WH.active = nil
      for _, n in ipairs(WH.order) do if WH.windows[n].open then WH.Select(n) break end end
    end
    if not WH.active then H:Hide() end
    WH.Layout()
  end
  function WH.CloseAll()
    for name in pairs(WH.windows) do WH.Close(name) end
    if H then H:Hide() end
  end

  -- send from the window (the test conversation only talks to itself)
  function WH.Send(name, text)
    local c = WH.windows[name]
    if c and c.chan then
      SendChatMessage(text, c.chan.send)
      return
    end
    if c and c.test then
      WH.Add(name, "out", text)
      WH.Add(name, "in", "(test) You said: " .. text)
      return
    end
    SendChatMessage(text, "WHISPER", nil, name)
  end

  -- made-up conversations to try the window (nothing is sent): one picked, two waiting
  WH.TEST = "Thrall"
  WH.TESTS = { "Bidwell", "Needsalot" }
  function WH.Test()
    local c = Ensure(WH.TEST)
    c.test = true
    WH.Open(WH.TEST, true)
    WH.Add(WH.TEST, "in", "Hey, are you coming to Onyxia tonight?")
    WH.Add(WH.TEST, "out", "Yes, after dinner")
    WH.Add(WH.TEST, "in", "Great - bring fire resistance gear (this is a test: type here, nothing is sent)")
    for i, who in ipairs(WH.TESTS) do
      Ensure(who).test = true
      WH.Add(who, "in", i == 1 and "bid 50" or "need for main spec pls")
    end
    WH.Seen(c)
    WH.Paint(c)
    return c
  end

  -- ---------------------------------------------------------------- whispers in the main chat

  -- with "also in chat" off, the chat windows stop listening to whispers
  -- (and listen again when it is back on)
  function WH.ApplyChat()
    local off = S().mode == "window" and S().alsochat == "0" and not WH.Quiet()
    WH.removed = WH.removed or {}
    for i = 1, (tonumber(NUM_CHAT_WINDOWS) or 7) do
      local f = _G["ChatFrame" .. i]
      if f and f.messageTypeList then
        local has
        for _, m in pairs(f.messageTypeList) do if m == "WHISPER" then has = true end end
        if off and has then
          ChatFrame_RemoveMessageGroup(f, "WHISPER")
          WH.removed[i] = true
        elseif not off and WH.removed[i] and not has then
          ChatFrame_AddMessageGroup(f, "WHISPER")
          WH.removed[i] = nil
        end
      end
    end
  end

  -- ---------------------------------------------------------------- events

  local ev = CreateFrame("Frame")
  for _, e in ipairs({ "CHAT_MSG_WHISPER", "CHAT_MSG_WHISPER_INFORM", "CHAT_MSG_AFK", "CHAT_MSG_DND",
                       "PLAYER_REGEN_ENABLED", "PLAYER_ENTERING_WORLD", "WHO_LIST_UPDATE" }) do ev:RegisterEvent(e) end
  function WH.OnEvent(evt, a1, a2)
    if evt == "PLAYER_ENTERING_WORLD" then WH.ApplyChat() return end
    if evt == "PLAYER_REGEN_ENABLED" then
      -- the ones that waited for the fight to end
      for name in pairs(WH.queue) do
        local c = Ensure(name)
        -- (inside the chat: they wait on the top bar instead of opening)
        if not WH.embedded then
          ShowHub()
          if not WH.active or not WH.windows[WH.active].open then WH.Select(name) end
        end
        WH.Paint(c)
      end
      WH.queue = {}
      -- (21 Nov 2026, Lobo: "with one minimized waiting for them to come back, and it pops up open again with no new
      -- replies or me touching it") only a window folded BY the fight opens again when it ends, never one you folded
      if H and H.folded and H.combatFolded and H:IsShown() then WH.Fold(nil, false) end
      if H then H.combatFolded = nil end
      WH.Layout()
      return
    end
    if evt == "WHO_LIST_UPDATE" then WH.PaintAll() return end
    if S().mode ~= "window" or WH.Quiet() then return end
    -- (28 Nov 2026) pfUI Octo's own data whispers to the realm data bot ("~OS~...", octoshare.lua): never a window
    if (evt == "CHAT_MSG_WHISPER" or evt == "CHAT_MSG_WHISPER_INFORM") and type(a1) == "string"
      and (string.sub(a1, 1, 4) == "~OS~" or string.sub(a1, 1, 4) == "~O2~") then return end   -- "~O2~" = a bundle
    if evt == "CHAT_MSG_WHISPER" then
      local c = WH.Add(a2, "in", a1)
      if c and S().sound and S().sound ~= "none" then
        local CT = pfUI.sctB and pfUI.sctB.SCT
        if CT and CT.PlaySound then CT.PlaySound(S().sound) else PlaySound(S().sound) end
      end
    elseif evt == "CHAT_MSG_WHISPER_INFORM" then
      WH.Add(a2, "out", a1)
    elseif (evt == "CHAT_MSG_AFK" or evt == "CHAT_MSG_DND") and WH.windows[a2] then
      WH.Add(a2, "sys", (evt == "CHAT_MSG_AFK" and "is away: " or "does not want to be disturbed: ") .. (a1 or ""))
    end
  end
  ev:SetScript("OnEvent", function() WH.OnEvent(event, arg1, arg2) end)

  -- live channel lines into an open channel page (chat-history.lua calls this for every line it keeps)
  if pfUI.chatHistory then
    pfUI.chatHistory.onAdd = function(kind, who, text, t)
      if kind ~= "whisper" then WH.ChannelLine(kind, who, text, t) end
    end
  end
  -- /chathistory [guild|officer|party|raid|bg|say]: the window on a channel's history (guild when none is named)
  _G.SLASH_OCTOCHATHISTORY1 = "/chathistory"
  _G.SLASH_OCTOCHATHISTORY2 = "/chist"
  _G.SlashCmdList.OCTOCHATHISTORY = function(msg)
    local key = string.lower(msg or "")
    if key == "" then key = "guild" end
    if not WH.OpenChannel(key) then
      DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r: /chathistory guild | officer | party | raid | bg | say")
    end
  end

  _G.SLASH_OCTOWHISPERS1 = "/whispers"
  _G.SlashCmdList.OCTOWHISPERS = function(msg)
    if msg == "close" then WH.CloseAll() return end
    if msg == "test" then WH.Test() return end
    -- reopen everyone you talked to (the kept conversations)
    local first
    local seen = {}
    if pfUI.chatHistory then
      for _, p in ipairs(pfUI.chatHistory.People()) do seen[p.name] = true Ensure(p.name) first = first or p.name end
    end
    for name in pairs(Store()) do if not seen[name] then Ensure(name) first = first or name end end
    if not first then
      DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r: no whispers yet (/whispers test shows a test window).")
      return
    end
    WH.Open(WH.active or first, true)
  end
end)
