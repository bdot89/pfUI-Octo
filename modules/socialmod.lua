if UpsiUI_Skip then return end pfUI:RegisterModule("socialmod", "vanilla:tbc", function ()
  local playerdb = _G.pfUI_playerDB
  pfUI.socialmod = CreateFrame("Frame", "pfSocialMod", UIParent)
  pfUI.socialmod:RegisterEvent("CHAT_MSG_SYSTEM")
  pfUI.socialmod:SetScript("OnEvent", function()
    local name = cmatch(arg1, _G.ERR_FRIEND_ONLINE_SS) or cmatch(arg1, _G.ERR_FRIEND_OFFLINE_S)
    if name and playerdb[name] and playerdb[name].cname then
      playerdb[name].lastseen = date("%a %d-%b-%Y")
    end
  end)
  do -- add colors to guild list
    hooksecurefunc("GuildStatus_Update", function()
      local playerzone = GetRealZoneText()
      local off = FauxScrollFrame_GetOffset(GuildListScrollFrame)
      for i=1, GUILDMEMBERS_TO_DISPLAY, 1 do
        local name, _, _, level, class, zone, _, _, online = GetGuildRosterInfo(off + i)
        class = L["class"][class]

        if name then
          if class then
            local color = RAID_CLASS_COLORS[class]
            local classicon = _G["GuildFrameButton"..i].classicon
            local coords = CLASS_ICON_TCOORDS[class]

            -- do we have classicons? (skin enabled?)
            if classicon then
              _G["GuildFrameButton"..i.."Class"]:SetTextColor(0,0,0,0)

              if coords then
                classicon:Show()
                classicon:SetTexCoord(unpack(coords))
              else
                classicon:Hide()
              end

              if online then
                _G["GuildFrameButton"..i.."Name"]:SetTextColor(color.r,color.g,color.b,1)
              else
                _G["GuildFrameButton"..i.."Name"]:SetTextColor(color.r,color.g,color.b,.5)
              end
            else
              if online then
                _G["GuildFrameButton"..i.."Class"]:SetTextColor(color.r,color.g,color.b,1)
              else
                _G["GuildFrameButton"..i.."Class"]:SetTextColor(color.r,color.g,color.b,.5)
              end
            end
          end

          if level then
            local color = GetDifficultyColor(level)
            if online then
              _G["GuildFrameButton"..i.."Level"]:SetTextColor(color.r + .2, color.g + .2, color.b + .2, 1)
            else
              _G["GuildFrameButton"..i.."Level"]:SetTextColor(color.r + .2, color.g + .2, color.b + .2, .5)
            end
          end

          if zone and zone == playerzone then
            if online then
              _G["GuildFrameButton"..i.."Zone"]:SetTextColor(.5, 1, 1, 1)
            else
              _G["GuildFrameButton"..i.."Zone"]:SetTextColor(.5, 1, 1, .5)
            end
          end
        end
      end
    end)
  end

  -- friend number "index" on line i of the list, in colours; false: no friend there (yet)
  local PaintFriend
  do -- add colors to friend list
    PaintFriend = function(i, index)
        local playerzone  = GetRealZoneText()
        local name, level, class, zone, connected, status = GetFriendInfo(index)
        if not name or name == _G.UNKNOWN then return false end
        local friendName = _G["FriendsFrameFriendButton"..i.."ButtonTextName"]
        local friendLoc = _G["FriendsFrameFriendButton"..i..FRIENDS_NAME_LOCATION]
        local friendInfo = _G["FriendsFrameFriendButton"..i.."ButtonTextInfo"]
        local caption = friendName or friendLoc

        if connected then
          if not class or class == _G.UNKNOWN then return false end
          local ccolor = RAID_CLASS_COLORS[L["class"][class]] or { 1, 1, 1 }
          local lcolor = GetDifficultyColor(tonumber(level)) or { 1, 1, 1 }

          zone = ( zone == playerzone and "|cffffffff" or "|cffcccccc" ) .. zone .. "|r"
          local cname = rgbhex(ccolor) .. name .. "|r"
          if playerdb[name] then
            playerdb[name].lastseen = date("%a %d-%b-%Y")
            playerdb[name].cname = cname
          end

          if friendName then
            friendName:SetText(cname)
            friendLoc:SetText(format(TEXT(FRIENDS_LIST_TEMPLATE), zone, status))
          else
            friendLoc:SetText(format(TEXT(FRIENDS_LIST_TEMPLATE), cname, zone, status))
          end

          friendInfo:SetText(format(TEXT(FRIENDS_LEVEL_TEMPLATE), level, class))
          caption:SetVertexColor(1,1,1,.9)
          friendInfo:SetVertexColor(1,1,1,.9)
        else
          if playerdb[name] and playerdb[name].cname and playerdb[name].level and playerdb[name].lastseen then
            caption:SetText(format(TEXT(FRIENDS_LIST_OFFLINE_TEMPLATE), playerdb[name].cname))
            friendInfo:SetText(format(TEXT(FRIENDS_LEVEL_TEMPLATE), playerdb[name].level, playerdb[name].lastseen))
          else
            caption:SetText(format(TEXT(FRIENDS_LIST_OFFLINE_TEMPLATE), name.."|r"))
            friendInfo:SetText(TEXT(UNKNOWN))
          end

          caption:SetVertexColor(1,1,1,.4)
          friendInfo:SetVertexColor(1,1,1,.4)
        end
        return true
    end
    hooksecurefunc("FriendsList_Update", function()
      if GetNumFriends() == 0 then return end
      local off = FauxScrollFrame_GetOffset(FriendsFrameFriendsScrollFrame)
      for i=1, FRIENDS_TO_DISPLAY do
        if not PaintFriend(i, off + i) then break end
      end
    end)
  end

  do -- add colors to who list
    hooksecurefunc("WhoList_Update", function()
      local num, max = GetNumWhoResults()
      local off = FauxScrollFrame_GetOffset(WhoListScrollFrame)

      local playerzone  = GetRealZoneText()
      local playerrace  = UnitRace("player")
      local playerguild = GetGuildInfo("player")

      for i=1, WHOS_TO_DISPLAY do
        local name, guild, level, race, class, zone = GetWhoInfo(off + i)
        local displayedText = ""

        if num + 1 >= MAX_WHOS_FROM_SERVER then
          displayedText = format(WHO_FRAME_SHOWN_TEMPLATE, MAX_WHOS_FROM_SERVER)
          WhoFrameTotals:SetText("|cffffffff" .. format(GetText("WHO_FRAME_TOTAL_TEMPLATE", nil, num), max).."  |cffaaaaaa"..displayedText)
        else
          displayedText = format(WHO_FRAME_SHOWN_TEMPLATE, num)
          WhoFrameTotals:SetText("|cffffffff" .. format(GetText("WHO_FRAME_TOTAL_TEMPLATE", nil, num), num).."  |cffaaaaaa"..displayedText)
        end

        class = L["class"][class]

        _G["WhoFrameButton"..i.."Name"]:SetTextColor(NORMAL_FONT_COLOR.r, NORMAL_FONT_COLOR.g, NORMAL_FONT_COLOR.b)

        if (UIDropDownMenu_GetSelectedID(WhoFrameDropDown) == 1) then
          if (zone == playerzone) then
            _G["WhoFrameButton"..i.."Variable"]:SetTextColor(.5, 1, 1)
          else
            _G["WhoFrameButton"..i.."Variable"]:SetTextColor(1, 1, 1)
          end

        elseif (UIDropDownMenu_GetSelectedID(WhoFrameDropDown) == 2) then
          if (guild == playerguild) then
            _G["WhoFrameButton"..i.."Variable"]:SetTextColor(.5, 1, 1)
          else
            _G["WhoFrameButton"..i.."Variable"]:SetTextColor(1, 1, 1)
          end

        elseif (UIDropDownMenu_GetSelectedID(WhoFrameDropDown) == 3) then
          if (race == playerrace) then
            _G["WhoFrameButton"..i.."Variable"]:SetTextColor(.5, 1, 1)
          else
            _G["WhoFrameButton"..i.."Variable"]:SetTextColor(1, 1, 1)
          end
        end

        if class then
          local classicon = _G["WhoFrameButton"..i].classicon
          local coords = CLASS_ICON_TCOORDS[class]
          local color = RAID_CLASS_COLORS[class]

          -- do we have classicons? (skin enabled?)
          if classicon then
            _G["WhoFrameButton"..i.."Class"]:SetTextColor(0,0,0,0)
            _G["WhoFrameButton"..i.."Name"]:SetTextColor(color.r,color.g,color.b,1)

            if coords then
              classicon:Show()
              classicon:SetTexCoord(unpack(coords))
            else
              classicon:Hide()
            end
          else
            _G["WhoFrameButton"..i.."Class"]:SetTextColor(color.r,color.g,color.b,1)
          end
        end

        local color = GetDifficultyColor(level)
        _G["WhoFrameButton"..i.."Level"]:SetTextColor(color.r, color.g, color.b)
      end
    end)
  end

  -- octo: notes on friends (from the ClassicAPI pfUI fork). "Note" in a
  -- friend's right-click menu; the note shows when you hover the friend.
  -- ClassicAPI keeps them in its friend list (C_FriendList notes); without
  -- it they are kept in pfUI_cache.friendnotes (per realm).
  if FriendsFrame and UnitPopupMenus and UnitPopupMenus["FRIEND"] then
    local TOKEN = "PFUI_FRIEND_NOTE"
    local capi = C_UnitAuras and C_FriendList and C_FriendList.SetFriendNotes and C_FriendList.GetFriendInfo

    local function Key(name) return (GetRealmName() or "") .. ":" .. string.lower(name or "") end
    local function GetNote(name)
      if not name then return end
      if capi then
        local ok, info = pcall(C_FriendList.GetFriendInfo, name)
        if ok and info then return info.notes end
      end
      return pfUI_cache.friendnotes and pfUI_cache.friendnotes[Key(name)]
    end
    local function SetNote(name, text)
      if not name then return end
      if text == "" then text = nil end
      if capi and pcall(C_FriendList.SetFriendNotes, name, text or "") then return end
      pfUI_cache.friendnotes = pfUI_cache.friendnotes or {}
      pfUI_cache.friendnotes[Key(name)] = text
    end

    StaticPopupDialogs["PFUI_FRIEND_NOTE"] = {
      text = T["Note for %s:"],
      button1 = OKAY,
      button2 = CANCEL,
      hasEditBox = 1,
      maxLetters = 128,
      OnShow = function()
        local box = _G[this:GetName() .. "EditBox"]
        box:SetText(GetNote(pfUI.socialmod.noteFor) or "")
        box:HighlightText()
        box:SetFocus()
      end,
      OnAccept = function()
        SetNote(pfUI.socialmod.noteFor, _G[this:GetParent():GetName() .. "EditBox"]:GetText())
      end,
      EditBoxOnEnterPressed = function()
        SetNote(pfUI.socialmod.noteFor, this:GetText())
        this:GetParent():Hide()
      end,
      EditBoxOnEscapePressed = function() this:GetParent():Hide() end,
      timeout = 0, whileDead = 1, hideOnEscape = 1,
    }

    UnitPopupButtons[TOKEN] = { text = T["Note"], dist = 0 }
    local menu = UnitPopupMenus["FRIEND"]
    table.insert(menu, math.max(1, table.getn(menu)), TOKEN)

    hooksecurefunc("UnitPopup_OnClick", function()
      if not this or this.value ~= TOKEN then return end
      local dropdown = _G[UIDROPDOWNMENU_INIT_MENU]
      local name = dropdown and dropdown.name
      if not name or name == "" then return end
      pfUI.socialmod.noteFor = name
      StaticPopup_Show("PFUI_FRIEND_NOTE", name)
    end)

    -- the note under the friend's name when hovered
    for i = 1, FRIENDS_TO_DISPLAY or 10 do
      local button = _G["FriendsFrameFriendButton" .. i]
      if button then
        HookScript(button, "OnEnter", function()
          if this.octoHead then return end
          local name = GetFriendInfo(this:GetID())
          local note = GetNote(name)
          if not note or note == "" then return end
          GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
          GameTooltip:SetText(name)
          GameTooltip:AddLine(note, 1, 1, 1, 1)
          GameTooltip:Show()
        end)
        HookScript(button, "OnLeave", function() GameTooltip:Hide() end)
      end
    end
  end

  -- (30 Dec 2026, Bread: "any chance of getting a nesting option for friends so you can categorise them?") Groups in the
  -- friends list: a heading for each with how many are online, folded with a click, its own menu on a right-click. A
  -- friend is put in one from their right-click menu. The game has nothing of the kind, so they are kept here
  -- (pfUI_cache.friendgroups[realm]: every character on the realm shares them). While there is no group, or the switch
  -- is off (Quality of Life > Friend groups), the game's own list draws as it always did.
  if FriendsFrame and type(_G.FriendsList_Update) == "function" then
    local FG = {}
    pfUI.friendgroups = FG
    local MAXG, NAMELEN = 20, 24
    local function UI() return pfUI.octoui and pfUI.octoui.W end
    function FG.On() return C.friendgroups and C.friendgroups.enable == "1" end
    function FG.Store()
      pfUI_cache.friendgroups = pfUI_cache.friendgroups or {}
      local r = GetRealmName() or "?"
      local s = pfUI_cache.friendgroups[r]
      if type(s) ~= "table" then s = {} pfUI_cache.friendgroups[r] = s end
      s.order, s.of, s.fold = s.order or {}, s.of or {}, s.fold or {}
      return s
    end
    local function At(name)
      for i, g in ipairs(FG.Store().order) do if string.lower(g) == string.lower(name or "") then return i, g end end
    end
    function FG.Active() return FG.On() and table.getn(FG.Store().order) > 0 end
    -- the group a friend is in ("" = none)
    function FG.Of(name)
      local g = FG.Store().of[string.lower(name or "")]
      return g and At(g) and g or ""
    end
    function FG.Redraw() if FriendsFrame:IsVisible() then _G.FriendsList_Update() end end
    function FG.Clean(text)
      text = string.gsub(text or "", "[|%c]", "")
      text = string.gsub(string.gsub(text, "^%s+", ""), "%s+$", "")
      return string.sub(text, 1, NAMELEN)
    end
    -- makes a group (or finds the one of that name); a friend named with it goes in
    function FG.New(name, friend)
      name = FG.Clean(name)
      if name == "" then return end
      local s = FG.Store()
      local _, have = At(name)
      if not have then
        if table.getn(s.order) >= MAXG then return end
        table.insert(s.order, name)
        have = name
      end
      if friend then s.of[string.lower(friend)] = have end
      FG.Redraw()
      return have
    end
    function FG.Move(friend, group)
      FG.Store().of[string.lower(friend)] = group ~= "" and group or nil
      FG.Redraw()
    end
    function FG.Rename(old, new)
      new = FG.Clean(new)
      local s, i = FG.Store(), At(old)
      local j = At(new)
      if new == "" or not i or (j and j ~= i) then return end
      s.order[i] = new
      for k, g in pairs(s.of) do if g == old then s.of[k] = new end end
      if new ~= old then s.fold[new], s.fold[old] = s.fold[old], nil end
      FG.Redraw()
      return true
    end
    function FG.Shift(name, d)
      local o, i = FG.Store().order, At(name)
      if not i or not o[i + d] then return end
      o[i], o[i + d] = o[i + d], o[i]
      FG.Redraw()
    end
    -- the group goes, its friends stay friends
    function FG.Drop(name)
      local s, i = FG.Store(), At(name)
      if not i then return end
      table.remove(s.order, i)
      s.fold[name] = nil
      local gone = {}
      for k, g in pairs(s.of) do if g == name then table.insert(gone, k) end end
      for _, k in ipairs(gone) do s.of[k] = nil end
      FG.Redraw()
    end
    function FG.Fold(name)
      local s = FG.Store()
      s.fold[name] = not s.fold[name] and true or nil
      FG.Redraw()
    end

    -- the lines of the list: { head, on, all } or { id = the friend's place in the game's list }
    function FG.Rows()
      local s, by = FG.Store(), { [""] = { on = 0 } }
      for _, g in ipairs(s.order) do by[g] = { on = 0 } end
      for i = 1, GetNumFriends() do
        local name, _, _, _, online = GetFriendInfo(i)
        local t = by[name and FG.Of(name) or ""]
        table.insert(t, i)
        if online then t.on = t.on + 1 end
      end
      local rows = {}
      local function Add(g)
        local t = by[g]
        local n = table.getn(t)
        if g == "" and n == 0 then return end
        table.insert(rows, { head = g, on = t.on, all = n })
        if not s.fold[g] then for _, id in ipairs(t) do table.insert(rows, { id = id }) end end
      end
      for _, g in ipairs(s.order) do Add(g) end
      Add("")
      return rows
    end

    local function Bare(b)
      b.octoHead = nil
      if b.octoHeadText then b.octoHeadText:Hide() b.octoHeadBack:Hide() end
    end
    local function Head(b, i, row)
      local n = "FriendsFrameFriendButton" .. i
      for _, part in ipairs({ "ButtonTextName", FRIENDS_NAME_LOCATION or "ButtonTextNameLocation", "ButtonTextInfo" }) do
        local fs = _G[n .. part]
        if fs then fs:SetText("") end
      end
      if not b.octoHeadText then
        b.octoHeadBack = b:CreateTexture(nil, "BACKGROUND")
        b.octoHeadBack:SetTexture(1, 1, 1, .06)
        b.octoHeadBack:SetPoint("TOPLEFT", b, "TOPLEFT", 0, -2)
        b.octoHeadBack:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -5, 3)
        b.octoHeadText = b:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        b.octoHeadText:SetPoint("LEFT", b, "LEFT", 8, 0)
      end
      b.octoHead = row
      b.octoHeadText:SetText((FG.Store().fold[row.head] and "+  " or "-  ") .. (row.head == "" and T["Other friends"] or row.head)
        .. "  |cffaaaaaa(" .. row.on .. "/" .. row.all .. ")|r")
      b.octoHeadText:Show()
      b.octoHeadBack:Show()
      b:SetID(0)
      b:UnlockHighlight()
      b:Show()
    end

    local orig = _G.FriendsList_Update
    _G.FriendsList_Update = function()
      if FG.busy then return end
      if not FG.Active() or GetNumFriends() == 0 then
        for i = 1, FRIENDS_TO_DISPLAY do
          local b = _G["FriendsFrameFriendButton" .. i]
          if b then Bare(b) end
        end
        return orig()
      end
      -- the buttons under the list, as the game does it
      local sel = GetSelectedFriend()
      if sel == 0 then SetSelectedFriend(1) sel = GetSelectedFriend() end
      FriendsFrame.selectedFriend = sel
      local _, _, _, _, online = GetFriendInfo(sel)
      if online then FriendsFrameSendMessageButton:Enable() FriendsFrameGroupInviteButton:Enable()
      else FriendsFrameSendMessageButton:Disable() FriendsFrameGroupInviteButton:Disable() end
      FriendsFrameRemoveFriendButton:Enable()
      local rows = FG.Rows()
      local n = table.getn(rows)
      -- (the scroll bar first: a folded group makes the list shorter, and it then asks for this very function again)
      FG.busy = true
      pcall(FauxScrollFrame_Update, FriendsFrameFriendsScrollFrame, n, FRIENDS_TO_DISPLAY, FRIENDS_FRAME_FRIEND_HEIGHT)
      FG.busy = nil
      local off = math.max(0, math.min(FauxScrollFrame_GetOffset(FriendsFrameFriendsScrollFrame) or 0, n - FRIENDS_TO_DISPLAY))
      for i = 1, FRIENDS_TO_DISPLAY do
        local b, row = _G["FriendsFrameFriendButton" .. i], rows[off + i]
        if b then
          Bare(b)
          if not row then b:Hide()
          elseif row.head then Head(b, i, row)
          else
            b:SetID(row.id)
            PaintFriend(i, row.id)
            if row.id == sel then b:LockHighlight() else b:UnlockHighlight() end
            b:Show()
          end
        end
      end
    end

    -- the name of a group is asked for in the game's own little window
    local ask
    local function Named(text)
      if not ask then return end
      if ask.old then FG.Rename(ask.old, text) else FG.New(text, ask.friend) end
      ask = nil
    end
    StaticPopupDialogs["PFUI_FRIEND_GROUP"] = {
      text = T["Name of the group:"], button1 = OKAY, button2 = CANCEL, hasEditBox = 1, maxLetters = NAMELEN,
      OnShow = function()
        local box = _G[this:GetName() .. "EditBox"]
        box:SetText(ask and ask.old or "")
        box:HighlightText()
        box:SetFocus()
      end,
      OnAccept = function() Named(_G[this:GetParent():GetName() .. "EditBox"]:GetText()) end,
      EditBoxOnEnterPressed = function() Named(this:GetText()) this:GetParent():Hide() end,
      EditBoxOnEscapePressed = function() this:GetParent():Hide() end,
      timeout = 0, whileDead = 1, hideOnEscape = 1,
    }
    local function Ask(old, friend)
      StaticPopup_Hide("PFUI_FRIEND_GROUP")
      ask = { old = old, friend = friend }
      StaticPopup_Show("PFUI_FRIEND_GROUP")
    end

    -- right-click on a heading
    function FG.HeadLines(g)
      local out = { { label = g == "" and T["Other friends"] or g, head = true } }
      if g ~= "" then
        table.insert(out, { label = "Rename", close = true, fn = function() Ask(g) end })
        table.insert(out, { label = "Move up", close = true, fn = function() FG.Shift(g, -1) end })
        table.insert(out, { label = "Move down", close = true, fn = function() FG.Shift(g, 1) end })
        table.insert(out, { label = "Remove this group", red = true, close = true, tip = "Its friends stay in your list, under Other friends.",
          fn = function() FG.Drop(g) end })
        table.insert(out, { rule = true })
      end
      table.insert(out, { label = "New group", close = true, fn = function() Ask() end })
      return out
    end
    -- "Move to group" in a friend's own menu
    function FG.MoveLines(friend)
      local out = { { label = friend, head = true } }
      for _, name in ipairs(FG.Store().order) do
        local g = name
        table.insert(out, { label = g, on = FG.Of(friend) == g, close = true, fn = function() FG.Move(friend, g) end })
      end
      if FG.Of(friend) ~= "" then table.insert(out, { label = "No group", close = true, fn = function() FG.Move(friend, "") end }) end
      table.insert(out, { rule = true })
      table.insert(out, { label = "New group", close = true, fn = function() Ask(nil, friend) end })
      return out
    end

    local click = _G.FriendsFrameFriendButton_OnClick
    _G.FriendsFrameFriendButton_OnClick = function(button)
      local row = _G.this and _G.this.octoHead
      if not row then return click(button) end
      if button == "RightButton" then
        local W = UI()
        if W and W.TreeMenu then W.TreeMenu(function() return FG.HeadLines(row.head) end) end
      else
        FG.Fold(row.head)
      end
    end

    if UnitPopupMenus and UnitPopupMenus["FRIEND"] then
      local MOVE = "PFUI_FRIEND_GROUP_MOVE"
      UnitPopupButtons[MOVE] = { text = T["Move to group"], dist = 0 }
      local menu = UnitPopupMenus["FRIEND"]
      table.insert(menu, math.max(1, table.getn(menu)), MOVE)
      function FG.IsFriend(name)
        for i = 1, GetNumFriends() do
          if string.lower(GetFriendInfo(i) or "") == string.lower(name or "-") then return true end
        end
      end
      -- (the same menu opens for guild members and names in chat: only friends can be in a group)
      hooksecurefunc("UnitPopup_HideButtons", function()
        local d = _G[UIDROPDOWNMENU_INIT_MENU]
        if not d or d.which ~= "FRIEND" or type(UnitPopupShown) ~= "table" then return end
        for i, v in ipairs(UnitPopupMenus["FRIEND"]) do
          if v == MOVE and not (FG.On() and FG.IsFriend(d.name)) then UnitPopupShown[i] = 0 end
        end
      end)
      hooksecurefunc("UnitPopup_OnClick", function()
        if not this or this.value ~= MOVE then return end
        local d = _G[UIDROPDOWNMENU_INIT_MENU]
        local name, W = d and d.name, UI()
        if name and name ~= "" and W and W.TreeMenu then W.TreeMenu(function() return FG.MoveLines(name) end) end
      end)
    end
  end
end)
