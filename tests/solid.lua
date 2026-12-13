-- pfUI Octo: fades (13 Dec 2026, user: "add all the fades back") - the 1.4.42 removal undone; run by tests\run.lua.
local ok = octo_ok
local C = pfUI_config
ok(pfUI.framefade ~= nil, "Frame Fade is back")
ok(C.panel.hide_leftchat == "0" and C.panel.hide_rightchat == "0" and C.panel.hide_minimap == "0" and C.panel.hide_microbar == "0",
  "panel hide-when-not-used settings back, off by default")
ok(C.chat.global.tabmouse ~= nil and C.chat.global.fadeout ~= nil and C.chat.bar.fade ~= nil, "chat fade settings back (" .. tostring(C.chat.global.tabmouse) .. tostring(C.chat.global.fadeout) .. tostring(C.chat.bar.fade) .. ")")
local CB = pfUI.chatBar
ok(CB and CB.fader ~= nil and type(CB.FadeTick) == "function", "the chat's buttons and strip can fade again")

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

-- the one idle fade (12 Dec 2026, JCriterio): a whole panel together, off by default, back at once, off = full
do
  local PF = pfUI.panelFade
  ok(PF and C.chat.panelfade and C.chat.panelfade.left == "0" and C.chat.panelfade.right == "0", "panel fade exists and is off by default")
  if PF then
    local keepT, keepO = _G.GetTime, rawget(_G, "MouseIsOver")
    local t, over = 9000, false
    _G.GetTime = function() return t end
    _G.MouseIsOver = function() return over end
    local ev = _G.pfPanelFade
    local function Run(n) for _ = 1, n do t = t + .1 _G.this = ev _G.arg1 = .1 ev:GetScript("OnUpdate")() end end
    local L = PF.Frames("left")
    if ChatFrameEditBox then ChatFrameEditBox:Hide() end
    for _, f in ipairs(L) do f:Show() end
    Run(200)
    local solid = true
    for _, f in ipairs(L) do if f:GetAlpha() ~= 1 then solid = false end end
    ok(solid, "off: the chat panel never fades")
    C.chat.panelfade.left, C.chat.panelfade.delay, C.chat.panelfade.alpha = "1", "5", "0"
    PF.Wake("left")
    Run(80)
    local same, a1 = true, L[1] and L[1]:GetAlpha()
    for _, f in ipairs(L) do if f:GetAlpha() ~= a1 then same = false end end
    ok(table.getn(L) > 0 and a1 == 0 and same, "on: the whole panel fades out together (" .. table.getn(L) .. " frames)")
    if ChatFrame1 then ChatFrame1:AddMessage("hello") end
    Run(1)
    ok(L[1] and L[1]:GetAlpha() == 1, "a new message brings it back at once")
    Run(80)
    over = true
    Run(1)
    ok(L[1] and L[1]:GetAlpha() == 1, "the mouse brings it back at once")
    over = false
    Run(80)
    C.chat.panelfade.left = "0"
    Run(1)
    ok(L[1] and L[1]:GetAlpha() == 1, "switched off: solid again at once")
    _G.GetTime, _G.MouseIsOver = keepT, keepO
  end
end