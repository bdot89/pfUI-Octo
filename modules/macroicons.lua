if UpsiUI_Skip then return end pfUI:RegisterModule("macroicons", "vanilla", function ()
  -- pfUI Octo :: macros saved with a NUMBER for an icon (21 Dec 2026, Big Ouwl: "macro buttons show a blank icon").
  -- OctoWoW's WoW.exe keeps a macro's icon as the file name it is given, and takes a number for a name: CreateMacro /
  -- EditMacro with an icon number (Blizzard's old macro window, many add-ons) save the icon "3", which draws as the
  -- missing picture Interface\Icons\3. ClassicAPI shows a #showtooltip macro's spell only over the question mark
  -- icon, so such a macro stays blank on every bar. Here:
  --   MI.Fix()      gives those macros a real icon again: the question mark for #show / #showtooltip macros (the
  --                 spell shows), else the icon that number stands for in the game's list
  --   MI.Slot(slot) an action's picture for pfUI's own bars, never a number
  local MI = {}
  pfUI.macroicons = MI

  local QUESTION = "INV_Misc_QuestionMark"
  local PATH = "Interface\\Icons\\"
  local MAX = 36 -- 18 for the account, then 18 for the character

  -- the number a picture's path ends in, or nil. The answers are kept: the bars ask on every redraw.
  local seen = {}
  function MI.Number(texture)
    if type(texture) ~= "string" then return nil end
    local n = seen[texture]
    if n == nil then
      local _, _, d = string.find(texture, "^[Ii]nterface\\[Ii]cons\\(%d+)$")
      n = tonumber(d) or false
      seen[texture] = n
    end
    return n or nil
  end

  -- the icon's file name for a number of the game's icon list
  function MI.NameOf(number)
    local t = number and number > 0 and GetMacroIconInfo and GetMacroIconInfo(number)
    if type(t) ~= "string" or t == "" or MI.Number(t) then return nil end
    return (string.gsub(t, "^[Ii][Nn][Tt][Ee][Rr][Ff][Aa][Cc][Ee]\\[Ii][Cc][Oo][Nn][Ss]\\", ""))
  end

  -- an own picture really called "3" (dropped into Interface\Icons) is in the game's list: left alone
  local function RealFile(texture)
    if not (GetNumMacroIcons and GetMacroIconInfo) then return nil end
    local want = string.lower(texture)
    for i = 1, (GetNumMacroIcons() or 0) do
      local t = GetMacroIconInfo(i)
      if t and string.lower(t) == want then return true end
    end
  end

  local function Shows(body)
    return body and string.find("\n" .. string.lower(body), "\n%s*#show") and true or false
  end

  -- a macro this client would not mend is not tried again this session
  local tried = {}
  function MI.Fix()
    if MI.busy or not GetMacroInfo then return 0 end
    local fixed = 0
    MI.busy = true -- (an edit tells every listener, us too)
    for i = 1, MAX do
      local name, texture, body = GetMacroInfo(i)
      local number = name and MI.Number(texture)
      if number and not tried[name .. number] then
        if RealFile(texture) then
          tried[name .. number] = true
        else
          local native = type(rawget(_G, "C_Macro")) == "table" and _G.C_Macro
          local icon = native and native.SetMacroDisplay and Shows(body) and QUESTION or MI.NameOf(number) or QUESTION
          -- (only the icon is given: name and text stay as they are)
          if native and native.EditMacro then
            pcall(native.EditMacro, i, nil, icon)
          elseif EditMacro then
            pcall(EditMacro, i, nil, icon)
          end
          local _, now = GetMacroInfo(i)
          if MI.Number(now) then tried[name .. number] = true else fixed = fixed + 1 end
        end
      end
    end
    MI.busy = nil
    if fixed > 0 and pfUI.bars and pfUI.bars.update then
      for slot = 1, 120 do pfUI.bars.update[slot] = true end
    end
    return fixed
  end

  -- an action's picture: what SuperCleveRoidMacros chose for the macro, or the question mark, over a number
  function MI.Slot(slot)
    local texture = GetActionTexture(slot)
    if not (texture and MI.Number(texture) and GetActionText(slot)) then return texture end
    local cr = rawget(_G, "CleveRoids")
    local actions = type(cr) == "table" and type(cr.Actions) == "table" and cr.Actions[slot]
    local active = type(actions) == "table" and actions.active
    return type(active) == "table" and active.texture or (PATH .. (MI.NameOf(MI.Number(texture)) or QUESTION))
  end

  -- macros are there from the first PLAYER_ENTERING_WORLD on; a macro window or add-on that saves a number is
  -- followed by UPDATE_MACROS. Mended a moment later, never inside the edit that is going on.
  local f = CreateFrame("Frame")
  f:Hide()
  f:RegisterEvent("PLAYER_ENTERING_WORLD")
  f:RegisterEvent("UPDATE_MACROS")
  f:SetScript("OnEvent", function()
    if MI.busy then return end
    this.at = GetTime() + .3
    this:Show()
  end)
  f:SetScript("OnUpdate", function()
    if GetTime() < (this.at or 0) then return end
    this:Hide()
    MI.Fix()
  end)
end)
