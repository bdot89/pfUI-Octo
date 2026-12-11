-- pfUI Octo: solid frames (10 Dec 2026, user: "no fading"), run by tests\run.lua. A frame is there or it is gone;
-- nothing dims by itself, and chat and panels never hide themselves.
local ok = octo_ok
local C = pfUI_config
ok(pfUI.framefade == nil and rawget(_G, "pfFrameFade") == nil and rawget(_G, "SLASH_PFFRAMEFADE1") == nil, "Frame Fade is gone")
local O = pfUI.octoui and pfUI.octoui.Options
ok(not (O and O.BUILD and O.BUILD.framefade), "and its page")
ok(C.panel.hide_leftchat == nil and C.panel.hide_rightchat == nil and C.chat.global.tabmouse == nil
  and C.chat.global.fadeout == nil and C.chat.bar.fade == nil, "no hiding / fading settings for chat and panels")

local CB = pfUI.chatBar
ok(CB and CB.fader == nil and CB.FadeTick == nil, "the chat's buttons and strip never fade")

-- mouse-over frames: there at once, gone at once
do
  local keepT, keepO = _G.GetTime, rawget(_G, "MouseIsOver")
  local t, over = 5000, true
  _G.GetTime = function() return t end
  _G.MouseIsOver = function() return over end
  local f = CreateFrame("Frame", "pfSolidTest", UIParent)
  f:SetAlpha(1)
  pfUI.api.EnableAutohide(f, 1)
  local seen = {}
  local function Run(n)
    for _ = 1, n do
      t = t + .06
      _G.this = f.hover
      f.hover:GetScript("OnUpdate")()
      seen[f:GetAlpha()] = true
    end
  end
  Run(3)
  ok(f:GetAlpha() == 1, "mouse on it: shown")
  over = false
  Run(30)
  ok(f:GetAlpha() == 0, "mouse away: gone")
  over = true
  Run(1)
  ok(f:GetAlpha() == 1, "mouse back: there at once")
  local n = 0
  for a in pairs(seen) do n = n + 1 end
  ok(n == 2, "never anything between shown and gone (" .. n .. " opacities seen)")
  pfUI.api.DisableAutohide(f)
  f:Hide()
  _G.GetTime, _G.MouseIsOver = keepT, keepO
end

-- HookScript: a script this client does not have is passed over (11 Dec 2026, Snijah)
do
  local hook, n = pfUI.env.HookScript, 0
  local f = { GetScript = function(_, s) if s == "OnTooltipSetItem" then error("GameTooltip doesn't have a \"OnTooltipSetItem\" script") end return function() n = n + 1 end end,
    SetScript = function(self, s, fn) self[s] = fn end }
  local good = pcall(hook, f, "OnTooltipSetItem", function() end)
  ok(good and f.OnTooltipSetItem == nil, "HookScript: no error for a script the game does not have")
  hook(f, "OnShow", function() n = n + 10 end)
  f.OnShow()
  ok(n == 11, "HookScript: the old handler runs, then the new one")
end

-- options window size: never bigger than the screen, /pfui size resets it (11 Dec 2026, Javelin)
do
  local O = pfUI.octoui and pfUI.octoui.Options
  if O and O.MaxScale and O.frame then
    local m = O.MaxScale()
    O:ApplyScale(9)
    ok(math.abs(O.frame:GetScale() - m) < .001 and m <= 1.6, "window scale capped at the screen (" .. m .. ")")
    pfUI_cache.octoui.winscale = 3
    _G.SlashCmdList.PFUI("size")
    ok(pfUI_cache.octoui.winscale ~= 3 and O.frame:GetScale() <= 1, "/pfui size: back to normal")
  else
    ok(false, "options window not built in the test")
  end
end
