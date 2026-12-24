if UpsiUI_Skip then return end pfUI:RegisterModule("addonskin", "vanilla", function ()
  -- pfUI Octo :: skin any add-on's window (21 Dec 2026; vibraloop: "any generic pfui standard ... to adapt my addons
  -- themes to yours", user: "is there not an easy way for him to do this if we make it into our addon"). Point at a
  -- window (/pfskin, or "Pick a window" on Add-ons > Skin any add-on): that ONE window and what is inside it get pfUI's
  -- look - its art stripped, pfUI's background and border, and its buttons, ticks, drop-downs, scroll bars, sliders,
  -- tabs, text boxes and close button skinned. Kept by name in C.addonskin.list ("Name:1,Other:0") and done again at
  -- every login, when a late window turns up, and each time it is shown (parts added later).
  -- Only the picked window is walked (never all of UIParent: crash #132, see CLAUDE.md), at most DEPTH deep and MAX
  -- parts. Each part goes through pcall, so one odd part never stops the rest. Undo = untick + /reload (the old art
  -- cannot be put back without one; the page says so).
  local AS = {}
  pfUI.addonskin = AS
  local DEPTH, MAX = 8, 600

  local function On(k) return C.addonskin and C.addonskin[k] == "1" end

  -- ---------------------------------------------------------------- the saved list

  -- { { name = "MyAddonFrame", on = true }, ... } in the order they were added
  function AS.Read()
    local out = {}
    local s = C.addonskin and C.addonskin.list or ""
    for entry in string.gfind(s, "[^,]+") do
      local _, _, name, flag = string.find(entry, "^(.-):([01])$")
      if not name then name, flag = entry, "1" end
      if name ~= "" then table.insert(out, { name = name, on = flag == "1" }) end
    end
    return out
  end
  function AS.Write(list)
    local parts = {}
    for _, e in ipairs(list) do table.insert(parts, e.name .. ":" .. (e.on and "1" or "0")) end
    C.addonskin.list = table.concat(parts, ",")
  end
  function AS.Find(name)
    for i, e in ipairs(AS.Read()) do if e.name == name then return i, e end end
  end
  function AS.Add(name)
    local list = AS.Read()
    for _, e in ipairs(list) do if e.name == name then e.on = true AS.Write(list) return end end
    table.insert(list, { name = name, on = true })
    AS.Write(list)
  end
  function AS.SetOn(name, on)
    local list = AS.Read()
    for _, e in ipairs(list) do if e.name == name then e.on = on and true or false end end
    AS.Write(list)
  end
  function AS.Forget(name)
    local list, out = AS.Read(), {}
    for _, e in ipairs(list) do if e.name ~= name then table.insert(out, e) end end
    AS.Write(out)
  end

  -- ---------------------------------------------------------------- which window

  -- frames that are never skinned: the screen itself, pfUI's own, the game's world
  local NEVER = { UIParent = true, WorldFrame = true, Minimap = true, MinimapCluster = true, GameTooltip = true }
  function AS.Allowed(f)
    if not f or type(f) ~= "table" or not f.GetName then return false end
    local n = f:GetName()
    if n and (NEVER[n] or string.find(n, "^pf") or string.find(n, "^ChatFrame")) then return false end
    if pfUI.octoui and pfUI.octoui.Options and f == pfUI.octoui.Options.frame then return false end
    return true
  end

  -- the add-on window a frame belongs to: walk up to the last parent under UIParent; a named one is needed to keep it
  function AS.TopOf(f)
    local top, named = nil, nil
    local n = 0
    while f and f ~= UIParent and f ~= WorldFrame and n < 30 do
      top = f
      if f.GetName and f:GetName() then named = f end
      f = f.GetParent and f:GetParent() or nil
      n = n + 1
    end
    -- the outermost named frame is the window (an unnamed holder at the very top cannot be kept)
    if top and top.GetName and top:GetName() then return top end
    return named
  end

  function AS.UnderMouse()
    local f = GetMouseFocus and GetMouseFocus()
    if not f then return nil end
    return AS.TopOf(f)
  end

  -- ---------------------------------------------------------------- skinning

  local function Tex(t)
    if not t or not t.GetTexture then return "" end
    local p = t:GetTexture()
    return type(p) == "string" and string.lower(p) or ""
  end
  local function NormalTex(b) return b.GetNormalTexture and Tex(b:GetNormalTexture()) or "" end
  local function Has(s, what) return string.find(s, what, 1, true) ~= nil end

  -- the window's own art goes; icons and portraits stay
  local function StripArt(f)
    for _, r in ipairs({ f:GetRegions() }) do
      if r and r.SetTexture and r.GetObjectType and r:GetObjectType() == "Texture" then
        local p = Tex(r)
        if not (Has(p, "\\icons\\") or Has(p, "portrait")) then r:SetTexture(nil) end
      end
    end
  end

  local function Font(fs)
    if not (On("fonts") and fs and fs.GetFont and pfUI.font_default) then return end
    local _, size, flags = fs:GetFont()
    if size then fs:SetFont(pfUI.font_default, size, flags) end
  end

  -- one part, by what it looks like; returns true when it was skinned
  function AS.SkinPart(o)
    if o.pfASdone then return end
    local kind = o.GetObjectType and o:GetObjectType()
    local name = o.GetName and o:GetName() or ""
    local api = pfUI.api
    if kind == "Button" then
      local nt = NormalTex(o)
      if Has(nt, "ui-panel-minimizebutton") then
        api.SkinCloseButton(o)
      elseif Has(nt, "ui-panel-button") or (name ~= "" and _G[name .. "Left"] and _G[name .. "Middle"] and _G[name .. "Right"]
        and Has(Tex(_G[name .. "Middle"]), "button")) then
        api.SkinButton(o)
      elseif string.find(name, "Tab%d+$") and _G[name .. "Middle"] and Has(Tex(_G[name .. "Middle"]), "tab") then
        api.SkinTab(o, true)
      else
        return
      end
    elseif kind == "CheckButton" then
      local nt = NormalTex(o)
      if not Has(nt, "checkbox") then return end
      api.SkinCheckbox(o)
    elseif kind == "Slider" then
      if name ~= "" and _G[name .. "ScrollUpButton"] and _G[name .. "ScrollDownButton"] and o.GetThumbTexture and o:GetThumbTexture() then
        api.SkinScrollbar(o)
      elseif o.GetThumbTexture and o:GetThumbTexture() and o.GetOrientation then
        api.SkinSlider(o)
      else
        return
      end
    elseif kind == "EditBox" then
      if name ~= "" and _G[name .. "Left"] and _G[name .. "Middle"] and _G[name .. "Right"] then
        api.StripTextures(o)
        api.CreateBackdrop(o, nil, true)
      elseif o.GetBackdrop and o:GetBackdrop() then
        api.CreateBackdrop(o, nil, true)
      else
        return
      end
    elseif kind == "Frame" then
      -- a drop-down (UIDropDownMenuTemplate): <name>Button + <name>Text + <name>Middle
      if name ~= "" and _G[name .. "Button"] and _G[name .. "Text"] and _G[name .. "Middle"] and Has(Tex(_G[name .. "Middle"]), "dropdown") then
        api.SkinDropDown(o, nil, nil, nil, true) -- true: never opens their list to measure it
      elseif o.GetBackdrop and o:GetBackdrop() then
        -- an inner panel with the game's dialog border
        api.CreateBackdrop(o, nil, true)
      else
        return
      end
    else
      return
    end
    o.pfASdone = true
    return true
  end

  -- the window and everything in it; returns how many parts were skinned
  function AS.Skin(f)
    if not AS.Allowed(f) then return 0 end
    local count, seen = 0, 0
    if not f.pfASdone then
      pcall(StripArt, f)
      pcall(pfUI.api.CreateBackdrop, f)
      pcall(pfUI.api.CreateBackdropShadow, f)
      f.pfASdone = true
      count = 1
    end
    local function Walk(o, depth)
      if depth > DEPTH or seen > MAX then return end
      if o.GetRegions then
        for _, r in ipairs({ o:GetRegions() }) do
          if r and r.GetObjectType and r:GetObjectType() == "FontString" and not r.pfASfont then
            r.pfASfont = true
            pcall(Font, r)
          end
        end
      end
      if not o.GetChildren then return end
      for _, c in ipairs({ o:GetChildren() }) do
        seen = seen + 1
        if seen > MAX then return end
        if c ~= f.backdrop and c ~= f.backdrop_shadow then
          local okay, did = pcall(AS.SkinPart, c)
          if okay and did then count = count + 1 end
          Walk(c, depth + 1)
        end
      end
    end
    Walk(f, 1)
    -- parts an add-on adds when the window opens: looked at again each time it is shown
    if not f.pfAShooked and f.GetScript and f.SetScript then
      f.pfAShooked = true
      local old = f:GetScript("OnShow")
      f:SetScript("OnShow", function()
        if old then old() end
        if On("enable") then AS.Skin(this) end
      end)
    end
    return count
  end

  -- every ticked window that exists now; the rest wait (AS.pending) for their add-on to make them
  function AS.Apply()
    AS.pending = {}
    if not On("enable") then return end
    for _, e in ipairs(AS.Read()) do
      if e.on then
        local f = _G[e.name]
        if type(f) == "table" and f.GetObjectType then AS.Skin(f) else AS.pending[e.name] = true end
      end
    end
  end

  -- ---------------------------------------------------------------- picking

  local function Say(msg) DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r " .. msg) end

  -- skin a window and keep it; returns its name or nil and why not
  function AS.Take(f)
    if not f then return nil, "There is no window under the mouse." end
    if not AS.Allowed(f) then return nil, "That one is UpsiUI's own or the game's screen - it can't be skinned this way." end
    local name = f:GetName()
    if not name then return nil, "That window has no name, so it can't be kept. Try pointing at its title or border." end
    C.addonskin.enable = "1"
    AS.Add(name)
    local n = AS.Skin(f)
    return name, n
  end

  function AS.Pick(f)
    local name, n = AS.Take(f)
    if name then
      Say("skinned |cffffd100" .. name .. "|r (" .. tostring(n) .. " parts). It is skinned at every login now. "
        .. "Undo: untick it on Add-ons > Skin any add-on, then /reload.")
    else
      Say(n)
    end
    local O = pfUI.octoui and pfUI.octoui.Options
    if AS.reopen and O and O.Open then
      AS.reopen = nil
      pcall(O.Open, O, "addonskin")
    end
    if O and O.Rebuild and O.pages and O.pages.addonskin then pcall(O.Rebuild, O, "addonskin") end
    return name
  end

  -- "Pick a window": a few seconds to point at it, with its name shown live; Cancel stops it (no chat needed)
  function AS.Countdown(secs)
    local b = AS.picker
    if not b then
      b = CreateFrame("Frame", "pfAddonSkinPicker", UIParent)
      AS.picker = b
      b:SetWidth(360)
      b:SetHeight(64)
      b:SetPoint("TOP", UIParent, "TOP", 0, -90)
      b:SetFrameStrata("TOOLTIP")
      if pfUI.api.CreateBackdrop then pfUI.api.CreateBackdrop(b) end
      b.text = b:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
      b.text:SetPoint("TOP", b, "TOP", 0, -10)
      b.text:SetWidth(340)
      local c = CreateFrame("Button", nil, b, "UIPanelButtonTemplate")
      c:SetWidth(90)
      c:SetHeight(20)
      c:SetPoint("BOTTOM", b, "BOTTOM", 0, 6)
      c:SetText(CANCEL or "Cancel")
      c:SetScript("OnClick", function()
        AS.picker:Hide()
        local O = pfUI.octoui and pfUI.octoui.Options
        if AS.reopen and O and O.Open then AS.reopen = nil pcall(O.Open, O, "addonskin") end
      end)
      if pfUI.api.SkinButton then pcall(pfUI.api.SkinButton, c) end
      b:SetScript("OnUpdate", function()
        local left = this.at - GetTime()
        local f = AS.UnderMouse()
        local over = f and f:GetName() and AS.Allowed(f) and ("|cffffd100" .. f:GetName() .. "|r") or "|cff999999nothing yet|r"
        if left <= 0 then
          this:Hide()
          AS.Pick(f)
          return
        end
        this.text:SetText("Point at the add-on window to skin: " .. math.ceil(left) .. "\nUnder the mouse: " .. over)
      end)
    end
    b.at = GetTime() + (secs or 5)
    b:Show()
  end

  _G.SLASH_PFADDONSKIN1 = "/pfskin"
  _G.SlashCmdList.PFADDONSKIN = function(msg)
    msg = msg and string.gsub(msg, "^%s*(.-)%s*$", "%1") or ""
    if msg == "" then
      AS.Pick(AS.UnderMouse())
    elseif msg == "list" then
      local list = AS.Read()
      if table.getn(list) == 0 then Say("no add-on windows skinned yet. Point at one and type /upsiskin.") end
      for _, e in ipairs(list) do Say((e.on and "|cff59d973on|r  " or "|cff999999off|r  ") .. e.name) end
    elseif msg == "pick" then
      AS.Countdown(5)
    else
      local f = _G[msg]
      if type(f) ~= "table" or not f.GetObjectType then
        Say("no window called |cffffd100" .. msg .. "|r right now. Open it first, or point at it and type /upsiskin.")
        return
      end
      AS.Pick(f)
    end
  end

  -- ---------------------------------------------------------------- when

  local ev = CreateFrame("Frame")
  ev:RegisterEvent("PLAYER_ENTERING_WORLD")
  ev:RegisterEvent("ADDON_LOADED")
  ev:SetScript("OnEvent", function()
    if event == "PLAYER_ENTERING_WORLD" then
      this:UnregisterEvent("PLAYER_ENTERING_WORLD")
      AS.Apply()
    elseif AS.pending and next(AS.pending) then
      this.check = 0 -- a new add-on: look for the waiting windows next frame
    end
  end)
  -- windows that are made late (on first open, or by a load-on-demand add-on): looked for every 2 s until they exist
  -- (a few name look-ups; nothing at all once every ticked window is found)
  pfUI.api.libclient.Every(ev, .2, function()
    if not AS.pending or not next(AS.pending) then return end
    local now = GetTime()
    if (this.check or 0) > now then return end
    this.check = now + 2
    for name in pairs(AS.pending) do
      local f = _G[name]
      if type(f) == "table" and f.GetObjectType then
        AS.pending[name] = nil
        AS.Skin(f)
      end
    end
  end)

  -- ---------------------------------------------------------------- the options page

  local B = pfUI.octoui
  local W = B and B.W
  local O = B and B.Options
  if W and O and O.AddPage then
    O:AddPage("Addon Skins", "addonskin", "Skin any add-on", function(p)
      AS.page = p
      W.Heading(p, "Skin any add-on", { about = "Give another add-on's window UpsiUI's look: its background, border, buttons, "
        .. "ticks, drop-downs, scroll bars, sliders, tabs and text." })
      W.Card(p, "Pick a window")
      W.Note(p, "Open the add-on's window, press |cffffd100Pick a window|r, then point at it with the mouse: after 5 seconds "
        .. "it is skinned, and again at every login. Or point at it and type |cffffd100/upsiskin|r.", 10)
      W.Buttons(p, { { "Pick a window", function()
        AS.reopen = true
        if O.frame and O.frame.Hide then O.frame:Hide() end
        AS.Countdown(5)
      end, 150, "This window closes; point at the add-on's window within 5 seconds.", role = "go" } })
      W.Check(p, "Skin the windows below", "Off: nothing is skinned at login (a /reload puts the old look back on "
        .. "windows skinned already).", function() return On("enable") end, function(v) C.addonskin.enable = v and "1" or "0" end)
      W.Check(p, "UpsiUI's font on their text", "Their text in UpsiUI's font, at its own size. Off: their own font.",
        function() return On("fonts") end, function(v) C.addonskin.fonts = v and "1" or "0" end)

      W.Card(p, "Skinned windows")
      local list = AS.Read()
      if table.getn(list) == 0 then
        W.Note(p, "|cff999999None yet.|r", 10)
      end
      for _, ee in ipairs(list) do
        local e = ee
        local here = type(_G[e.name]) == "table" and "" or "  |cff999999(not open yet - skinned when it turns up)|r"
        W.Check(p, e.name .. here, "Untick, then /reload, to give it back its own look.",
          function() local _, x = AS.Find(e.name) return x and x.on end,
          function(v)
            AS.SetOn(e.name, v)
            if v and On("enable") and type(_G[e.name]) == "table" then AS.Skin(_G[e.name]) end
          end, true)
      end
      if table.getn(list) > 0 then
        W.Buttons(p, { { "Forget the unticked ones", function()
          for _, e in ipairs(AS.Read()) do if not e.on then AS.Forget(e.name) end end
          if O.Rebuild then O:Rebuild("addonskin") end
        end, 190, "Takes the unticked windows off this list." } })
      end
      W.Note(p, "|cff999999Windows drawn with their own pictures instead of the game's parts can't be cleaned fully. Tell us "
        .. "which add-on on Discord and we can make it a skin of its own. Add-on authors: pfUI:RegisterSkin works too.|r", 10)
    end)
  end
end)
