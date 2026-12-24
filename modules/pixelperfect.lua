if UpsiUI_Skip then return end pfUI:RegisterModule("pixelperfect", "vanilla:tbc", function ()
  -- pre-calculated min values (api.lua: the borders are worked out with the same numbers)
  local statics = pfUI.api.UISCALES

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
  local own = pfUI.api.OwnUIScale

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

  -- (14 Dec 2026, user after picking "Huge (PixelPerfect)": frames went everywhere, on top of each other - "choosing a UI
  -- scale did this shouldnt manage this") Every place is kept against UIParent's corners in UI units, so a bigger UI
  -- scale pushed every frame out from its corner as well as making it bigger. A scale picked while playing keeps each
  -- frame's middle on the same spot of the screen: only its size changes. Frames locked to another frame, under
  -- another parent, or hidden stay as they are (they follow theirs).
  local Confirm -- (below)
  -- the settings the scale on screen came from (the dropdown has written its new value before we hear of it)
  local applied = { pp = C.global.pixelperfect, us = C.global.uiscale }
  local function KeepPlaces(apply, undo)
    local before = UIParent:GetScale()
    undo = undo or { pp = applied.pp, us = applied.us, scale = before }
    -- (14 Dec 2026, user after .64: "it should keep the menu in place and bars inplace just make them smaller") each
    -- frame keeps the screen spot of its side nearest the screen's edge: a frame in the left third keeps its left edge,
    -- the right third its right edge, the middle its middle (the same up and down). The chat in the bottom left corner
    -- stays in that corner, the bars on the bottom stay on the bottom, only smaller. The options window too.
    -- (every place and the scale as they are, for layout mode's Put back)
    if pfUI.unlock and pfUI.unlock.Snapshot then pcall(pfUI.unlock.Snapshot, T["Before a UI scale change"]) end
    local es0 = UIParent:GetEffectiveScale()
    local sw, sh = pfUI.api.ScreenSize()
    sw, sh = sw * es0, sh * es0
    local keep = {}
    local function Take(frame, name)
      if type(frame) ~= "table" or not frame.GetLeft or not frame:GetLeft() then return end
      local es = frame:GetEffectiveScale()
      local l, r, t, b = frame:GetLeft() * es, frame:GetRight() * es, frame:GetTop() * es, frame:GetBottom() * es
      local cx, cy = (l + r) / 2, (t + b) / 2
      local h, x = "", cx
      if cx < sw / 3 then h, x = "LEFT", l elseif cx > sw * 2 / 3 then h, x = "RIGHT", r end
      local v, y = "", cy
      if cy < sh / 3 then v, y = "BOTTOM", b elseif cy > sh * 2 / 3 then v, y = "TOP", t end
      local point = (v .. h ~= "") and (v .. h) or "CENTER"
      keep[frame] = { point, x, y, name }
    end
    for name, frame in pairs(pfUI.movables or {}) do
      local pos = C.position[name]
      if type(frame) == "table" and frame.GetParent and frame:GetParent() == UIParent and not (pos and pos.attach) then
        Take(frame, name)
      end
    end
    if pfUI.gui and pfUI.gui.GetParent and pfUI.gui:GetParent() == UIParent and pfUI.gui:IsShown() then Take(pfUI.gui) end
    apply()
    applied.pp, applied.us = C.global.pixelperfect, C.global.uiscale
    if math.abs((UIParent:GetScale() or before) - before) < .0005 then return end
    local pes = UIParent:GetEffectiveScale()
    local pw, ph = pfUI.api.ScreenSize()
    pw, ph = pw * pes, ph * pes
    for frame, k in pairs(keep) do
      local es = frame:GetEffectiveScale()
      local p = k[1]
      -- UIParent's own point of the same name, in screen pixels
      local px = string.find(p, "LEFT") and 0 or (string.find(p, "RIGHT") and pw or pw / 2)
      local py = string.find(p, "BOTTOM") and 0 or (string.find(p, "TOP") and ph or ph / 2)
      frame:ClearAllPoints()
      frame:SetPoint(p, UIParent, p, (k[2] - px) / es, (k[3] - py) / es)
      if k[4] and pfUI.api.SaveMovable then pfUI.api.SaveMovable(frame) end
    end
    if pfUI.pixelsnap then pfUI.pixelsnap.Soon() end
    if Confirm then Confirm(undo) end
  end

  -- (14 Dec 2026, user: "add a slider and a safety to stop it breaking either way") the safety: after a new scale a
  -- box in the middle of the screen asks to keep it; nothing clicked in 15 seconds (a scale so big or small the box
  -- cannot be reached) puts the old scale back. Undo / Esc do it at once. A first change is the one to go back to.
  local ask = CreateFrame("Frame", "pfUIScaleConfirm", UIParent)
  ask:SetFrameStrata("TOOLTIP")
  ask:SetWidth(300)
  ask:SetHeight(78)
  ask:SetPoint("CENTER", UIParent, "CENTER", 0, 80)
  ask:EnableMouse(true)
  ask:Hide()
  pfUI.api.CreateBackdrop(ask, nil, true, 1)
  ask.text = ask:CreateFontString(nil, "OVERLAY")
  ask.text:SetFont(pfUI.font_default, 13, "OUTLINE")
  ask.text:SetPoint("TOP", ask, "TOP", 0, -10)
  ask.text:SetTextColor(1, .82, 0)
  ask.sub = ask:CreateFontString(nil, "OVERLAY")
  ask.sub:SetFont(pfUI.font_default, 11, "OUTLINE")
  ask.sub:SetPoint("TOP", ask.text, "BOTTOM", 0, -4)
  ask.sub:SetTextColor(.85, .85, .9)
  local function Btn(label, x, fn)
    local b = CreateFrame("Button", nil, ask)
    b:SetWidth(110)
    b:SetHeight(20)
    b:SetPoint("BOTTOM", ask, "BOTTOM", x, 8)
    pfUI.api.CreateBackdrop(b, nil, true)
    b.t = b:CreateFontString(nil, "OVERLAY")
    b.t:SetFont(pfUI.font_default, 12, "OUTLINE")
    b.t:SetAllPoints(b)
    b.t:SetText(label)
    b:SetScript("OnClick", fn)
    return b
  end
  local function Undo()
    local u = ask.undo
    ask.undo = nil
    ask:Hide()
    if not u then return end
    C.global.pixelperfect, C.global.uiscale = u.pp, u.us
    ask.restoring = true
    KeepPlaces(pixelperfect)
    ask.restoring = nil
    -- (the dropdown / slider on the page shows the old value again once it is drawn anew)
    if pfUI.gui and pfUI.gui.UpdateConfig then pcall(pfUI.gui.UpdateConfig) end
  end
  Btn(T["Keep it"], -60, function() ask.undo = nil ask:Hide() end)
  Btn(T["Undo"], 60, Undo)
  ask:SetScript("OnUpdate", function()
    local left = math.ceil((this.at or 0) - GetTime())
    if left <= 0 then Undo() return end
    this.sub:SetText(string.format(T["Goes back by itself in %d s."], left))
  end)
  table.insert(UISpecialFrames, "pfUIScaleConfirm")
  ask:SetScript("OnHide", function() if this.undo then Undo() end end)
  Confirm = function(undo)
    if ask.restoring then return end
    -- the first scale of a run of changes is the one to go back to
    if not ask:IsShown() or not ask.undo then ask.undo = undo end
    ask.text:SetText(string.format(T["Keep this UI scale (%.2f)?"], UIParent:GetScale()))
    ask.at = GetTime() + 15
    ask:SetScale(1 / math.max(.3, UIParent:GetScale()) * .8)   -- (the same size whatever the scale)
    ask:Show()
  end

  -- the slider's value is applied a moment after it stops (the screen rescales under the mouse otherwise)
  local soon = CreateFrame("Frame")
  soon:Hide()
  soon:SetScript("OnUpdate", function()
    if GetTime() < this.at then return end
    this:Hide()
    pfUI.pixelperfect.Set(this.v)
  end)

  pfUI.pixelperfect = {
    -- (the old page's dropdown: a preset picked there wins over an exact scale from the slider)
    UpdateConfig = function()
      C.global.uiscale = ""
      KeepPlaces(pixelperfect)
    end,
    -- the scale that fits one game pixel to one screen pixel
    Perfect = Perfect,
    -- an exact scale (nil = back to the presets / the game's own)
    -- (the slider: later, and never outside .5 - 1.15, where frames leave the screen or nothing can be read)
    SetSoon = function(v)
      v = tonumber(v)
      if not v then return end
      soon.v, soon.at = math.max(.5, math.min(1.15, v)), GetTime() + .6
      soon:Show()
    end,
    Set = function(v)
      if v then v = math.max(.5, math.min(1.15, v)) end
      local was = UIParent:GetScale()
      C.global.uiscale = v and string.format("%.3f", v) or ""
      KeepPlaces(pixelperfect)
      if pfUI.pixelsnap then pfUI.pixelsnap.Rescale() end
      if not PPhint and was and math.abs(was - UIParent:GetScale()) > .0005 then
        PPhint = true
        DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r: " .. T["new UI scale set. Letters missing from texts? Type /fixtext."])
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
      DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r: " .. T["not in a fight - try again after it."])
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
