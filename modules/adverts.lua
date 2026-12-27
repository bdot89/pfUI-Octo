if UpsiUI_Skip then return end pfUI:RegisterModule("adverts", "vanilla:tbc", function ()
  -- pfUI Octo :: Adverts (22 Dec 2026, Bread: "check out octoscanner ... it's been great"; user: "a button on a bar that
  -- will load this up like our raid chat ... in a menu together ... but you can choose which to load").
  -- Group, PvP, trade and guild adverts from the chat channels you are in, sorted into one window of its own. It only
  -- listens (CHAT_MSG_CHANNEL on its own frame): no chat window, tab or chat function is touched. The reading is
  -- OctoScanner's (adverts-words.lua). Off (C.chat.adverts.enable "0"): no events, no word lists, nothing kept.
  -- In a fight lines wait (the newest FIGHTMAX) and are read afterwards, one per READ seconds.
  -- Opened by the chat bar's button (shared with the raid chat, chat-bar.lua), /adverts, or Chat > Adverts.
  local A = { rows = {}, by = {}, last = {}, lastN = 0, queue = {}, told = {}, tab = "PVE", side = "", role = "", find = "" }
  pfUI.adverts = A
  local function S() return C.chat.adverts end
  function A.On() return S().enable == "1" end
  local MAXROWS, FIGHTMAX, READ = 200, 40, .05
  local WHITE = "Interface\\Buttons\\WHITE8X8"
  local floor = math.floor

  A.TABS = { { "PVE", "Groups", .4, .9, .4 }, { "PVP", "PvP", 1, .4, .35 }, { "TRADE", "Trade", 1, .82, .3 }, { "GUILD", "Guild", .45, .7, 1 } }
  A.SIDES = {
    PVE = { { "", "All" }, { "LFM", "Need players" }, { "LFG", "Want a group" } },
    PVP = { { "", "All" }, { "LFM", "Need players" }, { "LFG", "Want a group" } },
    TRADE = { { "", "All" }, { "WTS", "Selling" }, { "WTB", "Buying" } },
    GUILD = { { "", "All" } },
  }
  A.ROLES = { { "", "Any role" }, { "tank", "Tank" }, { "heal", "Healer" }, { "damage", "Damage" } }
  local SIDEWORD = { LFM = "Needs", LFG = "Is", WTS = "Selling", WTB = "Buying" }

  local function Accent()
    if GetAccentColor then return GetAccentColor() end
    return .2, .55, .9
  end
  local function Size() return tonumber(S().fontsize) or 11 end
  local function Trim(s) return (string.gsub(string.gsub(s or "", "^%s+", ""), "%s+$", "")) end

  -- ---------------------------------------------------------------- reading

  -- the word lists, made on first use
  function A.Words()
    if not A.words and pfUI.BuildAdvertWords then
      A.words = pfUI.BuildAdvertWords()
      A.words.SelectPack()
    end
    return A.words
  end

  -- what a search or alert word means: "mc" = Molten Core
  function A.Target(word)
    local w = A.Words()
    if not w or word == "" then return end
    local _, _, _, target = w.MatchActivity(w.Normalize(word))
    return target and w.PrettyName(target) or nil
  end

  local function Drop(row)
    A.by[row.key] = nil
    for i, r in ipairs(A.rows) do
      if r == row then table.remove(A.rows, i) return end
    end
  end
  function A.Purge(now)
    local keep = (tonumber(S().keep) or 30) * 60
    for i = table.getn(A.rows), 1, -1 do
      local r = A.rows[i]
      if now - r.at > keep or i > MAXROWS then
        A.by[r.key] = nil
        table.remove(A.rows, i)
      end
    end
  end

  -- one chat line. Said again word for word (most adverts are): only its time moves, nothing is read twice
  function A.Take(name, text)
    if not name or name == "" or not text or text == "" then return end
    local now = GetTime()
    local old = A.last[name]
    if old and old.text == text then
      if old.row and A.by[old.row.key] == old.row then
        Drop(old.row)
        old.row.at = now
        A.by[old.row.key] = old.row
        table.insert(A.rows, 1, old.row)
        A.dirty = true
      end
      if not old.row or A.by[old.row.key] == old.row then return old.row or nil end
    end
    local w = A.Words()
    if not w then return end
    local good, p, norm = pcall(w.Parse, text)
    if not good then
      A.errors, A.lastError = (A.errors or 0) + 1, p
      p = nil
    end
    if A.lastN > 300 then A.last, A.lastN = {}, 0 end
    if not A.last[name] then A.lastN = A.lastN + 1 end
    if not p then A.last[name] = { text = text } return end
    local tab = p.route or "PVE"
    local side = tab == "TRADE" and p.tradeIntent or p.intent
    if tab == "GUILD" or not SIDEWORD[side or ""] then side = "" end
    local what = p.target or p.profession or p.activityName or "Group"
    local roles = p.roleSet or {}
    local row = { key = name .. ":" .. tab, name = name, tab = tab, side = side, at = now, target = p.target,
      what = what .. (p.prog and ("  " .. p.prog) or ""), text = w.DisplayText(text), raw = text,
      tank = roles.tank, heal = roles.heal, damage = roles.damage,
      need = tab ~= "TRADE" and tab ~= "GUILD" and p.roleText ~= "?" and w.RoleDisplay(p.roleText) or "" }
    if tab == "TRADE" then row.need = SIDEWORD[side] or "" end
    row.low = string.lower(row.what .. " " .. row.text .. " " .. name)
    if A.by[row.key] then Drop(A.by[row.key]) end
    A.by[row.key] = row
    table.insert(A.rows, 1, row)
    A.last[name] = { text = text, row = row }
    A.Purge(now)
    A.dirty = true
    if A.Hit(row, norm or "") then A.Alert(row) end
    return row
  end

  -- ---------------------------------------------------------------- alerts

  local compiled, compiledFor
  local function AlertWords()
    local src = S().alertwords or ""
    if compiledFor ~= src then
      compiled, compiledFor = {}, src
      local w = A.Words()
      for part in string.gfind(src, "[^,]+") do
        local word = Trim(part)
        if word ~= "" and w then table.insert(compiled, { norm = w.Normalize(word), target = A.Target(word) }) end
      end
    end
    return compiled
  end
  -- does an advert ask for you: your role and / or one of your words
  function A.Hit(row, norm)
    if S().alert ~= "1" then return false end
    local words, role = AlertWords(), S().alertrole or ""
    local said = false
    for _, w in ipairs(words) do
      if string.find(norm, w.norm, 1, true) or (w.target and row.target and string.find(row.target, w.target, 1, true) == 1) then said = true end
    end
    local any = table.getn(words) == 0
    if row.tab == "PVE" or row.tab == "PVP" then
      if role ~= "" then return row.side == "LFM" and row[role] and (any or said) and true or false end
    end
    return said
  end
  function A.Alert(row)
    local now = GetTime()
    -- the same player with new words: not again for five minutes
    if not row.test and A.told[row.key] and now - A.told[row.key] < 300 then return end
    A.told[row.key] = now
    if S().alertsound == "1" and now - (A.soundAt or -100) > 3 then
      A.soundAt = now
      PlaySound("TellMessage")
    end
    if S().alertpopup == "1" then A.Toast(row) end
    return true
  end

  local toast
  function A.Toast(row)
    if not toast then
      toast = CreateFrame("Button", "pfAdvertsAlert", UIParent)
      toast:SetFrameStrata("HIGH")
      toast:SetWidth(360)
      toast:SetHeight(44)
      toast:SetPoint("TOP", UIParent, "TOP", 0, -140)
      toast:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1 })
      toast:SetBackdropColor(.05, .05, .07, .95)
      toast:RegisterForClicks("LeftButtonUp", "RightButtonUp")
      toast.head = toast:CreateFontString(nil, "OVERLAY")
      toast.head:SetFont(pfUI.font_default, 12, "OUTLINE")
      toast.head:SetPoint("TOPLEFT", toast, "TOPLEFT", 8, -6)
      toast.head:SetWidth(344)
      toast.head:SetHeight(14)
      toast.head:SetJustifyH("LEFT")
      toast.body = toast:CreateFontString(nil, "OVERLAY")
      toast.body:SetFont(pfUI.font_default, 11, "")
      toast.body:SetPoint("TOPLEFT", toast, "TOPLEFT", 8, -23)
      toast.body:SetWidth(344)
      toast.body:SetHeight(13)
      toast.body:SetJustifyH("LEFT")
      toast.body:SetTextColor(.8, .8, .82)
      toast:SetScript("OnClick", function()
        if arg1 ~= "RightButton" then A.Whisper(this.row) end
        this:Hide()
      end)
      toast:SetScript("OnEnter", function()
        this.till = GetTime() + 10
        GameTooltip:SetOwner(this, "ANCHOR_BOTTOM")
        GameTooltip:SetText(this.row.name, 1, 1, 1)
        GameTooltip:AddLine(this.row.raw, .9, .9, .9, 1)
        GameTooltip:AddLine("Click: whisper. Right-click: close.", .6, .6, .6)
        GameTooltip:Show()
      end)
      toast:SetScript("OnLeave", function() GameTooltip:Hide() end)
      toast:SetScript("OnUpdate", function() if GetTime() > (this.till or 0) then this:Hide() end end)
      if UpdateMovable then UpdateMovable(toast) end
      A.toast = toast
    end
    local r, g, b = Accent()
    toast:SetBackdropBorderColor(r, g, b, 1)
    toast.row = row
    toast.head:SetText(row.name .. "  |cffffd100" .. row.what .. "|r" .. (row.need ~= "" and ("  |cff66ff66" .. row.need .. "|r") or ""))
    toast.body:SetText(row.text)
    toast.till = GetTime() + 10
    toast:Show()
  end

  -- ---------------------------------------------------------------- whispering

  function A.Line(row)
    local t = row.tab == "TRADE" and S().whispertrade or S().whispergroup
    local put = { name = row.name, level = tostring(UnitLevel("player") or ""), class = (UnitClass("player")) or "", what = row.target or row.what }
    return Trim((string.gsub(t or "", "{(%a+)}", function(k) return put[k] or ("{" .. k .. "}") end)))
  end
  -- your line in the typing box, sent when you press Enter (or at once, if asked)
  function A.Whisper(row)
    if not row then return end
    local line = A.Line(row)
    if S().sendnow == "1" and line ~= "" then
      SendChatMessage(line, "WHISPER", nil, row.name)
    elseif ChatFrame_OpenChat then
      ChatFrame_OpenChat("/w " .. row.name .. " " .. line, DEFAULT_CHAT_FRAME)
    end
    row.done = true
    A.Paint(true)
  end

  -- ---------------------------------------------------------------- the window

  -- what the window lists now
  function A.List()
    local out = {}
    local find = string.lower(Trim(A.find))
    if A.findFor ~= find then A.findFor, A.findTarget = find, A.Target(find) end
    local target = A.findTarget
    local group = A.tab == "PVE" or A.tab == "PVP"
    for _, r in ipairs(A.rows) do
      local show = r.tab == A.tab and (A.side == "" or r.side == A.side) and (A.role == "" or not group or r[A.role])
      if show and find ~= "" then
        if target and group then show = r.target and string.find(r.target, target, 1, true) == 1
        else show = string.find(r.low, find, 1, true) end
      end
      if show then table.insert(out, r) end
    end
    return out
  end

  local function Ago(s)
    if s < 60 then return "now" end
    return floor(s / 60) .. " min"
  end

  local F
  local function Btn(parent, label, fn, tip)
    local b = CreateFrame("Button", nil, parent)
    b:SetHeight(18)
    b:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1 })
    b.text = b:CreateFontString(nil, "OVERLAY")
    b.text:SetFont(pfUI.font_default, 11, "OUTLINE")
    b.text:SetPoint("CENTER", b, "CENTER", 0, 0)
    b.tip = tip
    function b.Say(t)
      b.text:SetText(t)
      b:SetWidth(math.max(18, floor((b.text:GetStringWidth() or 0) + 14.5)))
    end
    function b.Lit(on)
      b.on = on
      local r, g, bb = Accent()
      b:SetBackdropColor(on and r * .3 or .1, on and g * .3 or .1, on and bb * .3 or .12, 1)
      if on then b:SetBackdropBorderColor(r, g, bb, 1) else b:SetBackdropBorderColor(.25, .25, .28, 1) end
      b.text:SetTextColor(on and 1 or .75, on and 1 or .75, on and 1 or .78)
    end
    b.Say(label)
    b.Lit(false)
    b:SetScript("OnClick", fn)
    b:SetScript("OnEnter", function()
      this.text:SetTextColor(1, 1, 1)
      if not this.tip then return end
      GameTooltip:SetOwner(this, "ANCHOR_TOP")
      GameTooltip:SetText(this.tip, 1, 1, 1)
      GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() this.Lit(this.on) GameTooltip:Hide() end)
    return b
  end

  local function MakeRow(i)
    local r = CreateFrame("Button", nil, F.body)
    r:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    r.bg = r:CreateTexture(nil, "BACKGROUND")
    r.bg:SetAllPoints(r)
    r.bg:SetTexture(WHITE)
    r.bg:SetVertexColor(1, 1, 1, math.mod(i, 2) == 0 and .03 or 0)
    local hl = r:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints(r)
    hl:SetTexture(WHITE)
    hl:SetVertexColor(1, 1, 1, .08)
    r.cell = {}
    for c = 1, 5 do
      local t = r:CreateFontString(nil, "OVERLAY")
      t:SetFont(pfUI.font_default, Size(), "")
      t:SetJustifyH("LEFT")
      r.cell[c] = t
    end
    r.w = Btn(r, "W", function() A.Whisper(this:GetParent().row) end, "Whisper them. The line is yours to change: Chat > Adverts.")
    r.w:SetPoint("RIGHT", r, "RIGHT", 0, 0)
    r:SetScript("OnClick", function()
      local row = this.row
      if not row then return end
      if arg1 == "RightButton" and FriendsFrame_ShowDropdown then FriendsFrame_ShowDropdown(row.name, 1)
      else A.Whisper(row) end
    end)
    r:SetScript("OnEnter", function()
      local row = this.row
      if not row then return end
      GameTooltip:SetOwner(this, "ANCHOR_CURSOR")
      GameTooltip:SetText(row.name, 1, 1, 1)
      GameTooltip:AddLine(row.what .. (row.need ~= "" and ("  -  " .. row.need) or ""), 1, .82, 0)
      GameTooltip:AddLine(row.raw, .9, .9, .9, 1)
      GameTooltip:AddLine("Click: whisper. Right-click: player menu.", .6, .6, .6)
      GameTooltip:Show()
    end)
    r:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return r
  end

  -- the columns, from the window's width
  local function Layout()
    local width, size = floor(F:GetWidth() + .5) - 12, Size()
    local k = size / 11
    local cols = { floor(42 * k), floor(88 * k), floor(150 * k), floor(98 * k) }
    local rh = math.max(18, size + 7)
    cols[5] = math.max(60, width - 26 - cols[1] - cols[2] - cols[3] - cols[4])
    F.rowH = rh
    F.fit = math.max(1, floor((floor(F:GetHeight() + .5) - 92) / rh))
    for i = 1, F.fit do
      local r = F.rows[i] or MakeRow(i)
      F.rows[i] = r
      r:ClearAllPoints()
      r:SetPoint("TOPLEFT", F.body, "TOPLEFT", 0, -(i - 1) * rh)
      r:SetWidth(width)
      r:SetHeight(rh)
      local x = 2
      for c = 1, 5 do
        local t = r.cell[c]
        t:SetFont(pfUI.font_default, size, "")
        t:ClearAllPoints()
        t:SetPoint("LEFT", r, "LEFT", x, 0)
        t:SetWidth(cols[c] - 6)
        t:SetHeight(size + 2)
        x = x + cols[c]
      end
    end
    for i = F.fit + 1, table.getn(F.rows) do F.rows[i]:Hide() end
    local x = 8
    for c = 1, 5 do
      F.heads[c]:ClearAllPoints()
      F.heads[c]:SetPoint("TOPLEFT", F, "TOPLEFT", x, -72)
      x = x + cols[c]
    end
  end

  local function Window()
    if F then return F end
    F = CreateFrame("Frame", "pfAdverts", UIParent)
    F:SetToplevel(true)
    F:SetFrameStrata("MEDIUM")
    F:SetWidth(tonumber(S().width) or 640)
    F:SetHeight(tonumber(S().height) or 320)
    F:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1 })
    F:SetBackdropColor(.05, .05, .07, .95)
    F:SetBackdropBorderColor(.2, .2, .24, 1)
    F:SetMovable(true)
    F:SetResizable(true)
    F:EnableMouse(true)
    F:SetClampedToScreen(true)
    if F.SetMinResize then F:SetMinResize(480, 170) end
    F.rows, F.heads = {}, {}

    local bar = CreateFrame("Frame", nil, F)
    bar:SetPoint("TOPLEFT", F, "TOPLEFT", 1, -1)
    bar:SetPoint("TOPRIGHT", F, "TOPRIGHT", -1, -1)
    bar:SetHeight(22)
    bar:EnableMouse(true)
    bar.bg = bar:CreateTexture(nil, "BACKGROUND")
    bar.bg:SetAllPoints(bar)
    bar.bg:SetTexture(WHITE)
    bar.bg:SetVertexColor(.12, .12, .15, 1)
    bar:RegisterForDrag("LeftButton")
    bar:SetScript("OnDragStart", function() F:StartMoving() end)
    bar:SetScript("OnDragStop", function()
      F:StopMovingOrSizing()
      S().x, S().y = tostring(floor(F:GetLeft() + .5)), tostring(floor(F:GetTop() + .5))
    end)
    F.title = bar:CreateFontString(nil, "OVERLAY")
    F.title:SetFont(pfUI.font_default, 12, "OUTLINE")
    F.title:SetPoint("LEFT", bar, "LEFT", 6, 0)
    F.close = Btn(bar, "x", function() A.Hide() end, "Close. It keeps listening; the chat bar's button or /adverts opens it again.")
    F.close:SetPoint("RIGHT", bar, "RIGHT", -2, 0)
    F.clear = Btn(bar, "Clear", function() A.Clear() end, "Empty all four lists")
    F.clear:SetPoint("RIGHT", F.close, "LEFT", -4, 0)
    F.set = Btn(bar, "Settings", function()
      local O = pfUI.octoui
      if pfUI.gui and not pfUI.gui:IsShown() then pfUI.gui:Show() end
      if O and O.Select then O:Select("o:chadverts") end
    end)
    F.set:SetPoint("RIGHT", F.clear, "LEFT", -4, 0)

    -- the four lists, and the search
    F.tabs = {}
    local prev
    for _, t in ipairs(A.TABS) do
      local key = t[1]
      local b = Btn(F, t[2], function() A.tab, A.side, A.offset = key, "", 0 A.Paint(true) end)
      if prev then b:SetPoint("LEFT", prev, "RIGHT", 4, 0) else b:SetPoint("TOPLEFT", F, "TOPLEFT", 6, -28) end
      prev = b
      F.tabs[key] = b
    end
    local eb = CreateFrame("EditBox", nil, F)
    eb:SetFontObject(ChatFontNormal)
    eb:SetFont(pfUI.font_default, 11, "")
    eb:SetAutoFocus(false)
    eb:SetWidth(130)
    eb:SetHeight(18)
    eb:SetPoint("TOPRIGHT", F, "TOPRIGHT", -6, -28)
    eb:SetTextInsets(5, 5, 0, 0)
    eb:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1 })
    eb:SetBackdropColor(0, 0, 0, .6)
    eb:SetBackdropBorderColor(.25, .25, .28, 1)
    eb.hint = eb:CreateFontString(nil, "OVERLAY")
    eb.hint:SetFont(pfUI.font_default, 11, "")
    eb.hint:SetPoint("LEFT", eb, "LEFT", 6, 0)
    eb.hint:SetTextColor(.5, .5, .55)
    eb.hint:SetText("Search, like mc")
    eb:SetScript("OnTextChanged", function()
      A.find, A.offset = this:GetText() or "", 0
      if A.find == "" then this.hint:Show() else this.hint:Hide() end
      A.Paint(true)
    end)
    eb:SetScript("OnEscapePressed", function() this:SetText("") this:ClearFocus() end)
    eb:SetScript("OnEnterPressed", function() this:ClearFocus() end)
    F.search = eb

    -- who is asking, and for which role
    F.sides = {}
    for i = 1, 3 do
      local n = i
      local b = Btn(F, "All", function() A.side, A.offset = this.key, 0 A.Paint(true) end)
      if n == 1 then b:SetPoint("TOPLEFT", F, "TOPLEFT", 6, -50) else b:SetPoint("LEFT", F.sides[n - 1], "RIGHT", 4, 0) end
      F.sides[n] = b
    end
    F.role = Btn(F, "Any role", function()
      local at = 1
      for i, r in ipairs(A.ROLES) do if r[1] == A.role then at = i end end
      at = at + (arg1 == "RightButton" and -1 or 1)
      if at > 4 then at = 1 elseif at < 1 then at = 4 end
      A.role, A.offset = A.ROLES[at][1], 0
      A.Paint(true)
    end, "Only adverts with this role. Click for the next one.")
    F.role:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    F.role:SetPoint("TOPRIGHT", F, "TOPRIGHT", -6, -50)

    for c, word in ipairs({ "When", "Name", "For", "Role", "Message" }) do
      local h = F:CreateFontString(nil, "OVERLAY")
      h:SetFont(pfUI.font_default, 10, "")
      h:SetTextColor(.55, .55, .6)
      h:SetText(word)
      F.heads[c] = h
    end
    F.body = CreateFrame("Frame", nil, F)
    F.body:SetPoint("TOPLEFT", F, "TOPLEFT", 6, -86)
    F.body:SetPoint("BOTTOMRIGHT", F, "BOTTOMRIGHT", -6, 6)
    F.empty = F:CreateFontString(nil, "OVERLAY")
    F.empty:SetFont(pfUI.font_default, 12, "")
    F.empty:SetPoint("CENTER", F.body, "CENTER", 0, 0)
    F.empty:SetTextColor(.6, .6, .65)
    F:EnableMouseWheel(true)
    F:SetScript("OnMouseWheel", function()
      A.offset = (A.offset or 0) - arg1 * (IsShiftKeyDown() and 100 or 3)
      A.Paint(true)
    end)

    local grip = CreateFrame("Button", nil, F)
    grip:SetFrameLevel(F:GetFrameLevel() + 6)
    grip:SetWidth(12)
    grip:SetHeight(12)
    grip:SetPoint("BOTTOMRIGHT", F, "BOTTOMRIGHT", -1, 1)
    grip.tex = grip:CreateTexture(nil, "OVERLAY")
    grip.tex:SetAllPoints(grip)
    grip.tex:SetTexture(WHITE)
    grip.tex:SetVertexColor(.4, .4, .45, .6)
    grip:SetScript("OnMouseDown", function() F:StartSizing("BOTTOMRIGHT") end)
    grip:SetScript("OnMouseUp", function()
      F:StopMovingOrSizing()
      S().width, S().height = tostring(floor(F:GetWidth() + .5)), tostring(floor(F:GetHeight() + .5))
      Layout()
      A.Paint(true)
    end)

    F:Hide()
    A.frame = F
    Layout()
    -- new adverts wait while the mouse is on the list, so no line moves away under a click
    pfUI.api.libclient.Every(F, .5, function()
      if not F:IsShown() then return end
      local now = GetTime()
      if (A.dirty or now >= (A.agoAt or 0)) and not MouseIsOver(F.body) then A.Paint(true) end
    end)
    return F
  end

  function A.Paint(force)
    if not F or not (F:IsShown() or force == "all") then return end
    A.dirty = nil
    local now = GetTime()
    A.agoAt = now + 15
    A.Purge(now)
    local count = {}
    for _, r in ipairs(A.rows) do count[r.tab] = (count[r.tab] or 0) + 1 end
    for _, t in ipairs(A.TABS) do
      local b = F.tabs[t[1]]
      b.Say(t[2] .. (count[t[1]] and ("  |cff999999" .. count[t[1]] .. "|r") or ""))
      b.Lit(A.tab == t[1])
    end
    local sides = A.SIDES[A.tab]
    for i = 1, 3 do
      local b, s = F.sides[i], sides[i]
      if s and sides[2] then
        b.key = s[1]
        b.Say(s[2])
        b.Lit(A.side == s[1])
        b:Show()
      else
        b:Hide()
      end
    end
    local group = A.tab == "PVE" or A.tab == "PVP"
    if group then
      for _, r in ipairs(A.ROLES) do if r[1] == A.role then F.role.Say(r[2]) end end
      F.role.Lit(A.role ~= "")
      F.role:Show()
    else
      F.role:Hide()
    end
    F.heads[4]:SetText(group and "Role" or A.tab == "TRADE" and "Deal" or "")
    local list = A.List()
    local n = table.getn(list)
    A.offset = math.max(0, math.min(A.offset or 0, n - F.fit))
    F.title:SetText("|cffffd100Adverts|r" .. (A.testing and "  |cff888888(test)|r" or "")
      .. (n > F.fit and ("  |cff999999" .. (A.offset + 1) .. " - " .. math.min(n, A.offset + F.fit) .. " of " .. n .. "|r") or ""))
    for i = 1, F.fit do
      local r, row = F.rows[i], list[i + A.offset]
      r.row = row
      if row then
        local c = r.cell
        c[1]:SetText(Ago(now - row.at))
        c[2]:SetText(row.name)
        c[3]:SetText(row.what)
        c[4]:SetText(row.need)
        c[5]:SetText(row.text)
        c[1]:SetTextColor(.55, .55, .6)
        if row.done then
          for k = 2, 5 do c[k]:SetTextColor(.5, .5, .5) end
        else
          c[2]:SetTextColor(1, 1, 1)
          c[3]:SetTextColor(1, .82, .3)
          c[4]:SetTextColor(.5, .95, .55)
          c[5]:SetTextColor(.82, .82, .85)
        end
        r:Show()
      else
        r:Hide()
      end
    end
    if n > 0 then F.empty:Hide() else
      F.empty:SetText((count[A.tab] or 0) > 0 and "Nothing matches your filters" or "Listening to the channels you are in")
      F.empty:Show()
    end
  end

  local function Changed() if A.onChange then A.onChange() end end
  function A.Shown() return F and F:IsShown() and true or false end
  function A.Show()
    if not A.On() then S().enable = "1" A.Apply() end
    Window()
    F:SetWidth(tonumber(S().width) or 640)
    F:SetHeight(tonumber(S().height) or 320)
    local x, y = tonumber(S().x), tonumber(S().y)
    F:ClearAllPoints()
    if x and y then F:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x, y)
    else F:SetPoint("CENTER", UIParent, "CENTER", 0, 60) end
    F:Show()
    Layout()
    A.Paint(true)
    Changed()
  end
  function A.Hide()
    if F then F.search:ClearFocus() F:Hide() end
    Changed()
  end
  function A.Toggle() if A.Shown() then A.Hide() else A.Show() end end
  -- the options' size and text sliders, live
  function A.Resize()
    if not F then return end
    F:SetWidth(tonumber(S().width) or 640)
    F:SetHeight(tonumber(S().height) or 320)
    Layout()
    A.Paint(true)
  end
  function A.Clear()
    A.rows, A.by, A.last, A.lastN, A.queue, A.offset, A.testing = {}, {}, {}, 0, {}, 0, nil
    A.Paint(true)
  end

  -- ---------------------------------------------------------------- listening

  local ear = CreateFrame("Frame")
  A.ear = ear
  ear:Hide()
  ear:SetScript("OnEvent", function()
    if event == "PLAYER_REGEN_DISABLED" then
      A.fight = true
      this:Hide()
    elseif event == "PLAYER_REGEN_ENABLED" then
      A.fight = nil
      if A.queue[1] then this:Show() end
    elseif arg2 and arg2 ~= "" and arg2 ~= UnitName("player") and not A.words.IsAddonTraffic(arg1, arg9, arg3) then
      table.insert(A.queue, { arg2, arg1 })
      if table.getn(A.queue) > FIGHTMAX then table.remove(A.queue, 1) end
      if not A.fight then this:Show() end
    end
  end)
  -- (shown only while lines wait: between adverts it costs nothing)
  ear:SetScript("OnUpdate", function()
    local now = GetTime()
    if now < (this.nextAt or 0) then return end
    this.nextAt = now + READ
    local line = table.remove(A.queue, 1)
    if line then A.Take(line[1], line[2]) end
    if not A.queue[1] then this:Hide() end
  end)

  function A.Apply()
    if A.On() then
      if not A.Words() then return end
      A.fight = UnitAffectingCombat("player") and true or nil
      ear:RegisterEvent("CHAT_MSG_CHANNEL")
      ear:RegisterEvent("PLAYER_REGEN_DISABLED")
      ear:RegisterEvent("PLAYER_REGEN_ENABLED")
    else
      ear:UnregisterEvent("CHAT_MSG_CHANNEL")
      ear:UnregisterEvent("PLAYER_REGEN_DISABLED")
      ear:UnregisterEvent("PLAYER_REGEN_ENABLED")
      ear:Hide()
      A.Clear()
      if toast then toast:Hide() end
      if F then F:Hide() end
      A.words, A.told, compiled, compiledFor = nil, {}, nil, nil
    end
    Changed()
  end

  -- made-up adverts, to see the window and place the popup
  function A.Test()
    A.Show()
    A.Clear()
    A.testing = true
    for _, l in ipairs({
      { "Brannoc", "LFM MC need 2 healers and tank, 31/40, MS>OS" }, { "Selwyna", "60 holy priest LFG BRD or UBRS" },
      { "Torvik", "LF1M Scholomance need dps then go" }, { "Mirelle", "LFM Strat UD need tank" },
      { "Kazrik", "LFM WSG premade need healer" }, { "Ondara", "WTS [Flask of the Titans] 80g each" },
      { "Pellam", "WTB Large Brilliant Shard x20" }, { "Fenwick", "Enchanter LFW your mats, crusader and healing power" },
      { "Halvard", "<Night Shift> guild recruiting healers for BWL, raids Wed and Sun" },
    }) do A.Take(l[1], l[2]) end
    A.Toast(A.rows[table.getn(A.rows)])
    A.Paint(true)
  end
  function A.EndTest()
    if not A.testing then return end
    A.Clear()
    if toast then toast:Hide() end
  end

  A.Apply()

  _G.SLASH_OCTOADVERTS1 = "/adverts"
  _G.SlashCmdList["OCTOADVERTS"] = function(msg)
    if string.lower(Trim(msg)) == "test" then A.Test() else A.Toggle() end
  end
end)
