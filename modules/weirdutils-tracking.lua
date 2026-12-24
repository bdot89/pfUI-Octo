if UpsiUI_Skip then return end pfUI:RegisterModule("weirdutils-tracking", "vanilla", function ()
  -- pfUI Octo :: (5 Dec 2026, user after weeks of tracking-icon reports from Discord - dennis, Javelin, Лев:
  -- "DELETE THE FUCKING THING USE WHAT WE HAD BEFORE") the game's tracking button, which weirdutils.dll
  -- puts its menu on, is kept hidden for good. pfUI's own button (modules\tracking.lua) is the only tracking
  -- button, with or without WeirdUtils. Never bring this frame back.
  local f = MiniMapTrackingFrame
  if not f then return end
  f:Hide()
  f:SetAlpha(0)
  f:EnableMouse(false)
  f:SetScript("OnShow", function() this:Hide() end)
end)
