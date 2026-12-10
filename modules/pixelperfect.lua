pfUI:RegisterModule("pixelperfect", "vanilla:tbc", function ()
  -- pre-calculated min values
  local statics = {
    [4] = 1.4222222222222,
    [5] = 1.1377777777778,
    [6] = 0.94814814814815,
    [7] = 0.81269841269841,
    [8] = 0.71111111111111,
  }

  -- octo (31 Oct 2026, user: "a UI scale slider like in the original pfUI"):
  -- C.global.uiscale = an exact scale picked on Settings > General; it wins
  -- over the presets above. The game's own uiScale CVar only takes .64 - 1,
  -- so the exact number is set on UIParent at every login by us.
  local function Perfect()
    local _, _, w, h = string.find(GetCVar("gxResolution") or "", "(%d+)x(%d+)")
    h = tonumber(h)
    return h and h > 0 and 768 / h or nil
  end
  -- (10 Dec 2026, dennis: reputation names were only "...") The scale is kept with 3 digits, and .711 is not the
  -- .711111 a 1080p screen needs. Letters are whole pixels, so at .711 a size 10 text is 10.0016 high in its box of 10.
  -- WoW.exe takes the box's height when the two are within 1e-5 (0x771FB8), then says a line more than 9.5e-7 higher
  -- than the box does not fit (0x5C22C2): no letter fits, only "..." is left. So a rounded pixel perfect scale is
  -- made exact again here.
  local function own()
    local v = tonumber(C.global.uiscale or "")
    if not v or v < .3 or v > 2 then return end
    local p = Perfect()
    if p and math.abs(p - v) < .00051 then return p end
    for _, s in pairs(statics) do
      if math.abs(s - v) < .00051 then return s end
    end
    return v
  end

  -- (26 Nov 2026, Wolfahrt's /pfload: pixelperfect 80 ms at login) a new scale makes the client lay out every frame on
  -- UIParent again, and it ran at load and again at entering the world: the scale and the CVars are only set when they
  -- differ from what they already are
  local function SetScaleIf(v)
    local now = UIParent:GetScale()
    if not now or math.abs(now - v) > .000002 then UIParent:SetScale(v) end
  end
  local function CVarIf(name, v)
    local cur = tonumber(GetCVar(name))
    if not cur or math.abs(cur - tonumber(v)) > .000002 then SetCVar(name, v) end
  end
  local PPhint -- the /fixtext hint, once a session
  -- pixel perfect
  local function pixelperfect()
    local mine = own()
    if mine then
      CVarIf("uiScale", math.max(.64, math.min(1, mine)))
      CVarIf("useUiScale", 1)
      SetScaleIf(mine)
      return
    end
    local conf = tonumber(C.global.pixelperfect) or 0
    if conf < 4 then
      -- restore gamesettings (octo: pfUI compared the CVar string with the
      -- number 1 and set the scale to that "1" - every login went to .9)
      local scale = tonumber(GetCVar("uiScale"))
      if GetCVar("useUiScale") == "1" and scale then
        SetScaleIf(scale)
      else
        SetScaleIf(.9)
      end
    else
      local scale = conf and statics[conf] or 1

      CVarIf("uiScale", scale)
      CVarIf("useUiScale", 1)

      SetScaleIf(scale)
    end
  end

  -- pixelperfect: native UIScale listener
  local f = CreateFrame("Frame")
  f:RegisterEvent("PLAYER_ENTERING_WORLD")
  f:SetScript("OnEvent", function()
    if own() or (tonumber(C.global.pixelperfect) or 0) > 0 then pixelperfect() end
  end)
  if own() or (tonumber(C.global.pixelperfect) or 0) > 0 then pixelperfect() end

  pfUI.pixelperfect = {
    UpdateConfig = pixelperfect,
    -- the scale that fits one game pixel to one screen pixel
    Perfect = Perfect,
    -- an exact scale (nil = back to the presets / the game's own)
    Set = function(v)
      local was = UIParent:GetScale()
      C.global.uiscale = v and string.format("%.3f", v) or ""
      pixelperfect()
      if not PPhint and was and math.abs(was - UIParent:GetScale()) > .0005 then
        PPhint = true
        DEFAULT_CHAT_FRAME:AddMessage("|cff33ffccpf|cffffffffUI|r: " .. T["new UI scale set. Letters missing from texts? Type /fixtext."])
      end
    end,
  }

  -- (10 Dec 2026, dennis: after a new UI scale single letters were gone - Q in the options, J in chat - with their
  -- space still there.) Read in WoW.exe: each font size keeps its drawn letters on 256x256 pictures. A new letter is
  -- drawn in memory, the picture is sent to the graphics card once (0x5CFC50) and marked as done without looking
  -- whether it arrived: a send that fails leaves that letter empty until another new one comes along. So: a nudge of
  -- the scale makes every text measure and take its letters anew, and RestartGx (what the Video menu does) sends
  -- every picture again. Why a send fails is not known (short on memory is likely).
  local fix = CreateFrame("Frame")
  fix:Hide()
  pfUI.pixelperfect.fix = fix
  fix:SetScript("OnUpdate", function()
    if GetTime() < this.at then return end
    this.at = GetTime() + .2
    if this.back then
      UIParent:SetScale(this.back)
      this.back = nil
    else
      this:Hide()
      if type(_G.RestartGx) == "function" then pcall(_G.RestartGx) end
    end
  end)
  function pfUI.pixelperfect.FixText()
    if UnitAffectingCombat("player") then
      DEFAULT_CHAT_FRAME:AddMessage("|cff33ffccpf|cffffffffUI|r: " .. T["not in a fight - try again after it."])
      return false
    end
    if fix:IsShown() then return false end
    local s = UIParent:GetScale()
    fix.back, fix.at = s, GetTime() + .2
    UIParent:SetScale(s * .97)
    fix:Show()
    return true
  end
  _G.SLASH_PFFIXTEXT1, _G.SLASH_PFFIXTEXT2 = "/fixtext", "/pffixtext"
  _G.SlashCmdList["PFFIXTEXT"] = pfUI.pixelperfect.FixText
end)
