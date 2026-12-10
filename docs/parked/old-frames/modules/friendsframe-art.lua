pfUI:RegisterModule("friendsframe-art", "vanilla:tbc", function ()
  -- pfUI Octo :: the user's painted "Friends List" window round the friends list (6 Dec 2026; after the character,
  -- talent, profession and spellbook frames). The same method as profframe-art.lua: fixed numbers only, measured on
  -- the picture (tools\MakeFriendsArt.ps1 prints them), nothing measured in game. The picture is drawn at ONE scale
  -- both ways (no stretch): its green opening is FA.W wide, the friends / ignore list sits in it.
  -- Only on the Friends tab (friends and ignore lists): the picture's buttons and tabs are painted for it. Who, Guild
  -- and Raid show pfUI's plain window as before.
  --   painted buttons   Add Friend / Send Message / Remove Friend / Group Invite: clicks go to the real buttons
  --                     (hidden, alpha 0); a greyed one is dimmed. On the Ignore list friendbutton.tga covers them:
  --                     Ignore Player / Stop Ignoring on the top row, the bottom row dimmed
  --   painted tabs      Friends / Ignore at the top (the Ignore list lays friendtab-on / -off over them), Friends /
  --                     Who / Guild / Raid below: clicks go to the real tabs
  --   red X             closes the window
  --   stone             drags the window
  -- img\octo\friendframe.tga (512 x 1024), friendbutton.tga, friendtab-on.tga, friendtab-off.tga.
  -- C.charframe.friendart, "1" on every install (picture frames are on as standard); switch: Art > Frames.
  local FA = {}
  pfUI.friendart = FA
  -- in the picture's own pixels, relative to its opaque box: size, the opening (l, t, r, b), the spots (x1, y1, x2, y2)
  FA.ART = { w = 876, h = 1140, l = 129, t = 191, r = 769, b = 880,
    addfriend = { 141, 899, 440, 957 }, sendmsg = { 459, 899, 760, 957 },
    removefr = { 141, 967, 440, 1025 }, invite = { 459, 967, 760, 1025 },
    tabfriends = { 136, 132, 262, 189 }, tabignore = { 271, 132, 397, 189 },
    btfriends = { 76, 1059, 255, 1140 }, btwho = { 259, 1059, 410, 1131 },
    btguild = { 414, 1059, 567, 1131 }, btraid = { 571, 1059, 720, 1131 },
    close = { 800, 47, 851, 98 } }
  local A = FA.ART
  -- the opening's width in game: the list (298) + its scroll bar + a little room; one scale for x and y
  FA.W = 340
  FA.PAD = 6
  local PATH = "Interface\\AddOns\\pfUI\\img\\octo\\"

  function FA.On() return C.charframe and C.charframe.friendart == "1" end
  function FA.Scale() return FA.W / (A.r - A.l) end

  local function Vis(r, v) if r then if v then r:Show() else r:Hide() end end end
  local function SavePoint(r)
    if not r or r.faHome or not r.GetPoint then return end
    local p, rel, rp, x, y = r:GetPoint()
    if p then r.faHome = { p, rel, rp, x, y, r:GetHeight(), r:GetWidth() } end
  end
  local function RestorePoint(r)
    local h = r and r.faHome
    if not h then return end
    r:ClearAllPoints()
    r:SetPoint(h[1], h[2], h[3], h[4], h[5])
    if h[6] and h[6] > 0 then r:SetHeight(h[6]) end
    if h[7] and h[7] > 0 then r:SetWidth(h[7]) end
  end
  local function Enabled(b)
    if not b then return false end
    if b.IsEnabled then return b:IsEnabled() and b:IsEnabled() ~= 0 end
    return true
  end

  -- which list is up: "friends", "ignore" or nil (Who / Guild / Raid)
  function FA.View()
    local fl, il = _G.FriendsListFrame, _G.IgnoreListFrame
    if fl and fl:IsVisible() then return "friends" end
    if il and il:IsVisible() then return "ignore" end
    if not fl and not il and _G.FriendsFrame and _G.FriendsFrame.selectedTab == 1 then return "friends" end
  end

  -- what each painted spot clicks, per view
  local SLOTS = { "addfriend", "sendmsg", "removefr", "invite" }
  FA.BUTTONS = {
    friends = { addfriend = "FriendsFrameAddFriendButton", sendmsg = "FriendsFrameSendMessageButton",
      removefr = "FriendsFrameRemoveFriendButton", invite = "FriendsFrameGroupInviteButton" },
    ignore = { addfriend = "FriendsFrameIgnorePlayerButton", sendmsg = "FriendsFrameStopIgnoreButton" },
  }
  FA.TABS = {
    friends = { tabfriends = "FriendsFrameToggleTab1", tabignore = "FriendsFrameToggleTab2" },
    ignore = { tabfriends = "IgnoreFrameToggleTab1", tabignore = "IgnoreFrameToggleTab2" },
  }
  local BOTTOM = { btfriends = 1, btwho = 2, btguild = 3, btraid = 4 }
  -- every real control the picture stands in for (hidden while it is up, given back after)
  local function Reals()
    local out = {}
    for _, v in pairs(FA.BUTTONS) do for _, n in pairs(v) do table.insert(out, n) end end
    for _, v in pairs(FA.TABS) do for _, n in pairs(v) do table.insert(out, n) end end
    for i = 1, 4 do table.insert(out, "FriendsFrameTab" .. i) end
    return out
  end

  function FA.Build()
    local f = _G.FriendsFrame
    if not f then return end
    if FA.art then return FA.art end
    local art = CreateFrame("Frame", nil, f)
    art:SetFrameLevel(f:GetFrameLevel() + 12)
    local tex = art:CreateTexture(nil, "ARTWORK")
    tex:SetTexture(PATH .. "friendframe")
    tex:SetAllPoints(art)
    -- hidden, and FA.art only set once the build is complete: a half-built frame never gets painted
    art:Hide()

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
    Part(30, 20, 846, A.t)              -- top bar, plate and the tabs' strip
    Part(20, A.t, A.l, A.b)             -- left side
    Part(A.r, A.t, 856, A.b)            -- right side
    Part(A.l, A.b, A.r, 1059)           -- the buttons' bar

    -- covers for the Ignore list: its tabs (lit Ignore, dark Friends) and its two buttons over the painted four
    art.cover = CreateFrame("Frame", nil, art)
    art.cover:SetFrameLevel(art:GetFrameLevel() + 1)
    art.cover:SetAllPoints(art)
    art.cv = {}
    local function Cover(key, file, text)
      local t = art.cover:CreateTexture(nil, "ARTWORK")
      t:SetTexture(PATH .. file)
      local fs = art.cover:CreateFontString(nil, "OVERLAY")
      -- 1.12 refuses SetText on a font string with no font ("Font not set"): that stopped the build here and every
      -- paint after it failed on art.dim (6 Dec 2026, friendsframe-art.lua:287 in game). Layout sets the real size.
      fs:SetFont(pfUI.font_default or STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF", 14, "OUTLINE")
      fs:SetJustifyH("CENTER")
      fs:SetText(text or "")
      art.cv[key] = { t = t, fs = fs }
    end
    Cover("tabfriends", "friendtab-off", FRIENDS or "Friends")
    Cover("tabignore", "friendtab-on", IGNORE or "Ignore")
    for _, s in ipairs(SLOTS) do Cover(s, "friendbutton") end

    -- a dark wash over a painted button whose real one is greyed out
    art.dim = {}
    for _, s in ipairs(SLOTS) do
      local d = art.cover:CreateTexture(nil, "OVERLAY")
      d:SetTexture("Interface\\Buttons\\WHITE8X8")
      d:SetVertexColor(0, 0, 0, .5)
      art.dim[s] = d
    end

    -- click spots over the painted parts
    art.hot = {}
    local function Hot(key, hiFile, click)
      local b = CreateFrame("Button", nil, art)
      b:SetFrameLevel(art:GetFrameLevel() + 3)
      local hi = b:CreateTexture(nil, "HIGHLIGHT")
      if hiFile then
        hi:SetTexture(PATH .. hiFile)
        hi:SetBlendMode("ADD")
        hi:SetVertexColor(.35, .3, .45, 1)
      else
        hi:SetTexture("Interface\\Buttons\\WHITE8X8")
        hi:SetVertexColor(.5, .9, 1, .12)
      end
      hi:SetAllPoints(b)
      b:SetScript("OnClick", function()
        local r = click()
        if r and Enabled(r) and r.Click then r:Click() end
      end)
      art.hot[key] = b
      return b
    end
    for _, ss in ipairs(SLOTS) do
      local s = ss
      Hot(s, "friendbutton", function()
        local v = FA.View()
        return v and FA.BUTTONS[v][s] and _G[FA.BUTTONS[v][s]]
      end)
    end
    for _, tt in ipairs({ "tabfriends", "tabignore" }) do
      local t = tt
      Hot(t, nil, function()
        local v = FA.View()
        return v and _G[FA.TABS[v][t]]
      end)
    end
    for kk, ii in pairs(BOTTOM) do
      local i = ii
      Hot(kk, nil, function() return _G["FriendsFrameTab" .. i] end)
    end
    local x = Hot("close", nil, function() return nil end)
    x:SetScript("OnClick", function() HideUIPanel(f) end)
    x:SetScript("OnEnter", function()
      GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
      GameTooltip:SetText(CLOSE or "Close", 1, 1, 1)
      GameTooltip:Show()
    end)
    x:SetScript("OnLeave", function() GameTooltip:Hide() end)

    for _, n in ipairs(Reals()) do SavePoint(_G[n]) end
    for _, n in ipairs({ "FriendsFrameFriendsScrollFrame", "FriendsFrameIgnoreScrollFrame",
        "FriendsFrameFriendButton1", "FriendsFrameIgnoreButton1" }) do SavePoint(_G[n]) end
    for i = 1, (FRIENDS_TO_DISPLAY or 10) do SavePoint(_G["FriendsFrameFriendButton" .. i]) end

    -- greyed buttons follow the selection
    if hooksecurefunc then
      for _, fn in ipairs({ "FriendsList_Update", "IgnoreList_Update", "FriendsFrame_Update", "FriendsFrame_ShowSubFrame" }) do
        if _G[fn] then hooksecurefunc(fn, function() pcall(FA.Paint) end) end
      end
    end
    FA.art = art
    return art
  end

  local function Place(r, s, sc, art)
    r:ClearAllPoints()
    r:SetPoint("TOPLEFT", art, "TOPLEFT", s[1] * sc, -s[2] * sc)
    r:SetWidth((s[3] - s[1]) * sc)
    r:SetHeight((s[4] - s[2]) * sc)
  end

  -- the picture at its one scale on the window, every part on its spot
  function FA.Layout()
    local f, art = _G.FriendsFrame, FA.art
    if not f or not art then return end
    local sc = FA.Scale()
    art:ClearAllPoints()
    art:SetWidth(A.w * sc)
    art:SetHeight(A.h * sc)
    art:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0)
    for _, p in ipairs(art.parts) do Place(p, p.box, sc, art) end
    for k, b in pairs(art.hot) do Place(b, A[k], sc, art) end
    for k, c in pairs(art.cv) do
      Place(c.t, A[k], sc, art)
      c.fs:SetFont(pfUI.font_default, string.find(k, "^tab") and 13 or 14, "OUTLINE")
      c.fs:ClearAllPoints()
      c.fs:SetPoint("CENTER", c.t, "CENTER", 0, 0)
    end
    for k, d in pairs(art.dim) do Place(d, A[k], sc, art) end
    -- (6 Dec 2026, user's screenshot: "fix the friends frame to fit" - the real Friends / Ignore tabs showed on the
    -- frame's top-left stone and the Friends / Who / Guild / Raid tabs hung below the picture) every real tab and
    -- button sits exactly on its painted spot too, invisible, so nothing can show off the art
    local function OnSpot(n, key)
      local r = _G[n]
      if not r or not A[key] then return end
      Place(r, A[key], sc, art)
      r:SetFrameLevel(art:GetFrameLevel() + 2)
    end
    for _, v in pairs(FA.TABS) do for key, n in pairs(v) do OnSpot(n, key) end end
    for _, v in pairs(FA.BUTTONS) do for key, n in pairs(v) do OnSpot(n, key) end end
    for key, i in pairs(BOTTOM) do OnSpot("FriendsFrameTab" .. i, key) end
    -- the lists in the opening
    local ox, oy = A.l * sc + FA.PAD, -(A.t * sc + FA.PAD)
    local oh = (A.b - A.t) * sc - 2 * FA.PAD
    for _, n in ipairs({ "FriendsFrameFriendsScrollFrame", "FriendsFrameIgnoreScrollFrame" }) do
      local s = _G[n]
      if s then
        s:ClearAllPoints()
        s:SetPoint("TOPLEFT", art, "TOPLEFT", ox, oy)
        s:SetHeight(oh)
      end
    end
    local fb, ib = _G.FriendsFrameFriendButton1, _G.FriendsFrameIgnoreButton1
    if fb and _G.FriendsFrameFriendsScrollFrame then
      fb:ClearAllPoints()
      fb:SetPoint("TOPLEFT", _G.FriendsFrameFriendsScrollFrame, "TOPLEFT", 0, 0)
    end
    if ib and _G.FriendsFrameIgnoreScrollFrame then
      ib:ClearAllPoints()
      ib:SetPoint("TOPLEFT", _G.FriendsFrameIgnoreScrollFrame, "TOPLEFT", 0, -2)
    end
    -- the friend rows share the opening's height
    local n = FRIENDS_TO_DISPLAY or 10
    local rowh = math.floor(oh / n)
    for i = 1, n do
      local b = _G["FriendsFrameFriendButton" .. i]
      if b then b:SetHeight(rowh) end
    end
  end

  -- the Ignore list's covers, greyed buttons
  function FA.Texts(view)
    local art = FA.art
    if not art then return end
    local ign = view == "ignore"
    for k, c in pairs(art.cv) do
      Vis(c.t, ign) Vis(c.fs, ign)
    end
    if ign then
      local ip, si = _G.FriendsFrameIgnorePlayerButton, _G.FriendsFrameStopIgnoreButton
      art.cv.addfriend.fs:SetText(ip and ip:GetText() or (IGNORE_PLAYER or "Ignore Player"))
      art.cv.sendmsg.fs:SetText(si and si:GetText() or (STOP_IGNORE or "Stop Ignoring"))
      art.cv.removefr.fs:SetText("")
      art.cv.invite.fs:SetText("")
      art.cv.tabignore.fs:SetTextColor(1, 1, 1)
      art.cv.tabfriends.fs:SetTextColor(.62, .62, .62)
      art.cv.addfriend.fs:SetTextColor(.88, .72, .44)
      art.cv.sendmsg.fs:SetTextColor(.88, .72, .44)
    end
    for _, s in ipairs(SLOTS) do
      local n = view and FA.BUTTONS[view][s]
      local r = n and _G[n]
      Vis(art.dim[s], view ~= nil and not Enabled(r))
      if art.hot[s] then Vis(art.hot[s], r ~= nil) end
    end
  end

  -- octo-windows.lua's header and outline would show round the picture: hidden while it is up
  function FA.Cover(f)
    if not f or f ~= _G.FriendsFrame or not FA.art or not FA.art:IsShown() then return end
    local ow = f.backdrop and f.backdrop.octowin
    if ow then
      Vis(ow.head, false) Vis(ow.rule, false) Vis(ow.shade, false) Vis(ow.crest, false)
      for _, t in ipairs(ow.outline or {}) do t:Hide() end
    end
  end

  local painting
  local Paint
  -- an error inside must not leave `painting` set, or the frame would never paint again
  function FA.Paint()
    if painting then return end
    local good, e = pcall(Paint)
    painting = nil
    if not good then error(e, 0) end
  end
  Paint = function()
    local f = _G.FriendsFrame
    if not f then return end
    local view = FA.On() and f:IsShown() and FA.View() or nil
    if view then FA.Build() end
    local art = FA.art
    if not art then return end
    painting = true
    local on = view ~= nil
    if on then FA.Layout() end
    for _, n in ipairs(Reals()) do
      local r = _G[n]
      if r then
        r:SetAlpha(on and 0 or 1)
        if r.EnableMouse then r:EnableMouse(not on) end
        if not on and f.faPainted then RestorePoint(r) end
        -- shown again by the game (tab switches): stays invisible while the picture is up
        if not r.faWatch then
          r.faWatch = true
          local rr = r
          HookScript(rr, "OnShow", function() if FA.art and FA.art:IsShown() then rr:SetAlpha(0) end end)
        end
      end
    end
    if not on and f.faPainted then
      for _, n in ipairs({ "FriendsFrameFriendsScrollFrame", "FriendsFrameIgnoreScrollFrame",
          "FriendsFrameIgnoreButton1" }) do RestorePoint(_G[n]) end
      for i = 1, (FRIENDS_TO_DISPLAY or 10) do RestorePoint(_G["FriendsFrameFriendButton" .. i]) end
    end
    f.faPainted = on
    Vis(art, on)
    if f.backdrop then Vis(f.backdrop, not on) end
    Vis(_G.FriendsFrameTitleText, not on)
    Vis(_G.FriendsFrameCloseButton, not on)
    Vis(art.cover, on)
    FA.Texts(view)
    if on then FA.Cover(f) end
    painting = nil
  end

  -- the window paints on every open and every list change
  if _G.FriendsFrame then
    HookScript(_G.FriendsFrame, "OnShow", function() pcall(FA.Paint) end)
  end
end)
