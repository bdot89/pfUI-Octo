if UpsiUI_Skip then return end pfUI:RegisterSkin("Gossip and Quest", "vanilla:tbc", function ()
  local frames = {'Quest', 'Gossip'}
  local panels = {'Greeting', 'Detail', 'Progress', 'Reward'}
  local buttons = {
    QuestFrameGreetingGoodbyeButton, GossipFrameGreetingGoodbyeButton,
    QuestFrameDeclineButton, QuestFrameAcceptButton,
    QuestFrameGoodbyeButton, QuestFrameCompleteButton,
    QuestFrameCancelButton, QuestFrameCompleteQuestButton
  }

  for _, button in pairs(buttons) do
    SkinButton(button)
  end

  do -- quest gossip
    StripTextures(QuestGreetingScrollChildFrame)

    QuestTitleText:SetPoint("TOPLEFT", 10, -10)
    QuestProgressTitleText:SetPoint("TOPLEFT", 10, -10)

    StripTextures(QuestRewardItemHighlight)
    local QuestRewardItemHighlight = CreateFrame("Frame", nil, QuestRewardScrollChildFrame)
    local QuestRewardItemHighlightBG = QuestRewardItemHighlight:CreateTexture(nil, "OVERLAY")
    QuestRewardItemHighlightBG:SetTexture(1,1,1,.2)
    QuestRewardItemHighlightBG:SetAllPoints()

    hooksecurefunc("QuestFrameItems_Update", function()
      QuestRewardItemHighlight:Hide()
    end)

    hooksecurefunc("QuestRewardItem_OnClick", function()
      if this.type == "choice" then
        QuestRewardItemHighlight:SetAllPoints(this.backdrop)
        QuestRewardItemHighlight:Show()
      end
    end)

    for _, name in pairs({ "QuestProgressItem", "QuestDetailItem", "QuestRewardItem" }) do
      for i = 1, 6 do
        local name = name .. i
        local item = _G[name]
        local icon = _G[name.."IconTexture"]
        local count = _G[name.."Count"]
        local title = _G[name.."Name"]

        local xsize = item:GetWidth() -12
        local ysize = item:GetHeight() -12

        item:SetWidth(xsize)
        StripTextures(item)
        CreateBackdrop(item, nil, nil, .75)
        SetAllPointsOffset(item.backdrop, item, 4)
        SetHighlight(item)

        icon:SetWidth(ysize)
        icon:SetHeight(ysize)
        icon:ClearAllPoints()
        icon:SetPoint("LEFT", 6, 0)
        icon:SetTexCoord(.08, .92, .08, .92)
        icon:SetParent(item.backdrop)
        icon:SetDrawLayer("OVERLAY")

        count:SetParent(item.backdrop)
        count:SetDrawLayer("OVERLAY")

        title:SetParent(item.backdrop)
        title:SetDrawLayer("OVERLAY")
      end
    end
  end

  -- (12 Dec 2026, JCriterio on Discord: the light brown parchment "sears my retinas" with a dark setup) Dark page:
  -- C.appearance.questdark = "1" puts a dark fill behind quest and gossip text and turns the text light. Read each
  -- time a page shows, so the switch works the next time the window opens. Item boxes (own backdrop) keep their look.
  local function Dark() return C.appearance and C.appearance.questdark == "1" end
  local PAGE = "Interface\\Stationery\\StationeryTest1"
  local TITLE = { 1, .82, 0 }
  local BODY = { .9, .9, .88 }

  local function Paint(bg, material)
    if Dark() then
      bg:SetTexture(.07, .07, .07, .95)
    else
      bg:SetTexture(material or PAGE)
    end
  end

  local function IsTitle(fs)
    local n = fs.GetName and fs:GetName()
    return n and string.find(n, "Title") and true or false
  end

  local function Recolor(frame)
    if not frame or not Dark() then return end
    local regions = { frame:GetRegions() }
    for _, r in pairs(regions) do
      if r.GetObjectType and r:GetObjectType() == "FontString" then
        local c = IsTitle(r) and TITLE or BODY
        r:SetTextColor(c[1], c[2], c[3])
      end
    end
    local kids = { frame:GetChildren() }
    for _, k in pairs(kids) do
      if not k.backdrop then
        local fs = k.GetFontString and k:GetFontString()
        if fs then fs:SetTextColor(BODY[1], BODY[2], BODY[3]) end
        Recolor(k)
      end
    end
  end

  local function RecolorAll()
    if not Dark() then return end
    for _, f in pairs(frames) do
      for _, p in pairs(panels) do
        local scroll = _G[f..p.."ScrollFrame"]
        local child = scroll and scroll.GetScrollChild and scroll:GetScrollChild()
        if child then Recolor(child) end
      end
    end
  end

  for _, fn in pairs({ "GossipFrameUpdate", "QuestFrameGreetingPanel_OnShow", "QuestFrameDetailPanel_OnShow",
      "QuestFrameProgressPanel_OnShow", "QuestFrameRewardPanel_OnShow", "QuestFrameItems_Update",
      "QuestFrame_SetTitleTextColor", "QuestFrame_SetTextColor" }) do
    -- (12 Dec 2026) each hook its own handler: never one function hooked onto several (see compat\vanilla.lua)
    if _G[fn] then hooksecurefunc(fn, function() RecolorAll() end) end
  end

  for _, f in pairs(frames) do
    local frameName = f
    local frame = _G[frameName.."Frame"]
    local NPCName = _G[frame:GetName().."NpcNameText"]
    CreateBackdrop(frame, nil, nil, .75)
    CreateBackdropShadow(frame)

    frame.backdrop:SetPoint("TOPLEFT", 12, -18)
    frame.backdrop:SetPoint("BOTTOMRIGHT", -28, 66)
    frame:SetHitRectInsets(12,28,18,66)
    EnableMovable(frame)

    SkinCloseButton(_G[frame:GetName()..'CloseButton'], frame.backdrop, -6, -6)

    _G[frame:GetName()..'Portrait']:Hide()

    NPCName:ClearAllPoints()
    NPCName:SetPoint("TOP", frame.backdrop, "TOP", 0, -10)

    for _, v in pairs(panels) do
      local panel = v
      if frameName == 'Gossip' and panel ~= 'Greeting' then break end

      local fname = frame:GetName()..panel.."Panel"
      StripTextures(_G[fname])
      -- (13 Dec 2026, FilotiKilla: a flight master's gossip came out as a narrow parchment with its text cut off and
      -- black blocks round it) the game's own page art is hidden as well as emptied, so nothing can paint it again
      StripTextures(_G[fname], true)

      local scroll = _G[frameName..panel.."ScrollFrame"]
      scroll:SetHeight(330)
      -- the page always fills the window: placed and sized here, and again each time it shows, so nothing that
      -- squeezed it (a scale, another add-on) can leave the text cut off at the page's edge
      local function Place()
        scroll:ClearAllPoints()
        scroll:SetPoint("TOPLEFT", frame.backdrop, "TOPLEFT", 12, -42)
        scroll:SetWidth(296)
        scroll:SetHeight(330)
        local child = scroll.GetScrollChild and scroll:GetScrollChild()
        if child then child:SetWidth(296) end
        local bar = _G[scroll:GetName().."ScrollBar"]
        if bar then
          bar:ClearAllPoints()
          bar:SetPoint("TOPLEFT", scroll, "TOPRIGHT", 8, -16)
          bar:SetPoint("BOTTOMLEFT", scroll, "BOTTOMRIGHT", 8, 16)
        end
      end
      Place()
      HookScript(scroll, "OnShow", Place)
      SkinScrollbar(_G[scroll:GetName().."ScrollBar"])
      CreateBackdrop(scroll, nil, true, .75)

      local bg = scroll:CreateTexture(nil, "LOW")
      bg:SetAllPoints()
      bg:SetTexCoord(.1,1,0,1)
      Paint(bg)

      -- assign material backgrounds to the default one (the dark page wins over them)
      _G[fname.."MaterialTopLeft"].SetTexture = function(self, texture)
        Paint(bg, texture)
      end

      _G[fname.."MaterialTopLeft"].Hide = function()
        Paint(bg)
      end

      HookScript(_G[fname], "OnShow", function()
        if Dark() then Paint(bg) end
        RecolorAll()
      end)

      -- disable meterial backgrounds
      _G[fname.."MaterialTopLeft"].Show = function() return end
      _G[fname.."MaterialTopRight"].Show = function() return end
      _G[fname.."MaterialBotLeft"].Show = function() return end
      _G[fname.."MaterialBotRight"].Show = function() return end
      _G[fname.."MaterialTopLeft"]:Hide()
      _G[fname.."MaterialTopRight"]:Hide()
      _G[fname.."MaterialBotLeft"]:Hide()
      _G[fname.."MaterialBotRight"]:Hide()

      if panel ~= 'Greeting' then
        local num_items, hook_func
        if panel == 'Progress' then
          num_items = MAX_REQUIRED_ITEMS
          hook_func = "QuestFrameProgressItems_Update"
          else
          num_items = MAX_NUM_ITEMS
          hook_func = "QuestFrameItems_Update"
        end
      end
    end
  end
end)
