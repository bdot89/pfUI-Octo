if UpsiUI_Skip then return end pfUI:RegisterModule("clickcheck", "vanilla:tbc", function ()
  -- /pfclick (6 Dec 2026, user: "my left click keeps bugging out i have to relog to fix it when it bugs only lets me
  -- click their name platers"). Clicks on the world stop when an invisible frame with the mouse on lies over it
  -- (nameplates sit higher, so they still work). Point at the ground and type /pfclick: it names the frame under the
  -- mouse (GetMouseFocus) and its parents, and /pfclick fix hides it (or takes its mouse off) - no relog needed.
  -- /pfclick world: also gives the world its own mouse-down / up back if they are missing.
  local function Say(t) DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r: " .. t) end
  local function Name(f)
    if not f then return "nothing" end
    local n = f.GetName and f:GetName()
    if n and n ~= "" then return n end
    local p = f.GetParent and f:GetParent()
    return "a nameless " .. ((f.GetObjectType and f:GetObjectType()) or "frame") .. " in " .. ((p and p.GetName and p:GetName()) or "?")
  end
  local function Chain(f)
    local out, n = {}, 0
    while f and n < 6 do
      table.insert(out, Name(f) .. ((f.GetFrameStrata and (" [" .. tostring(f:GetFrameStrata()) .. "]")) or ""))
      f = f.GetParent and f:GetParent()
      n = n + 1
    end
    return table.concat(out, " < ")
  end
  _G.SLASH_PFCLICK1 = "/pfclick"
  _G.SlashCmdList.PFCLICK = function(msg)
    msg = string.lower(msg or "")
    local f = _G.GetMouseFocus and _G.GetMouseFocus()
    if msg == "world" then
      if _G.WorldFrame then _G.WorldFrame:EnableMouse(true) end
      Say("the world takes clicks again.")
      return
    end
    if not f or f == _G.WorldFrame then
      Say("the mouse is on the world itself - nothing is in the way. (Point at the ground where clicks fail, then type /upsiclick.)")
      return
    end
    if msg == "fix" then
      if f == _G.UIParent then Say("that is the whole interface - not hidden.") return end
      local was = Chain(f)
      if f.EnableMouse then f:EnableMouse(false) end
      if f.GetAlpha and f:GetAlpha() < .05 and f.Hide then f:Hide() end
      Say("took the mouse off " .. was .. ". Clicks on the world should work now - please send this line to bdot89 so it gets fixed for good.")
      return
    end
    Say("the mouse is on: " .. Chain(f) .. ". If that is not something you can see, type |cffffd24d/upsiclick fix|r.")
  end
end)
