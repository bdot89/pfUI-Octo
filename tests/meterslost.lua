-- (17 Dec 2026) meter windows lost by a saved spot without numbers come back; SaveMovable never writes one again
local ok = octo_ok
local C = pfUI_config
local M = pfUI.meters
ok(M and M.FindMeters and M.Lost, "meters: FindMeters and Lost exist")
if M and M.windows and M.windows[1] then
  local win = M.windows[1]
  local name = win:GetName()
  local keep = C.position[name]
  -- a frame with no point saves nothing
  local f = CreateFrame("Frame", "pfTestNoPoint", UIParent)
  f:ClearAllPoints()
  C.position["pfTestNoPoint"] = nil
  pfUI.api.SaveMovable(f)
  ok(C.position["pfTestNoPoint"] == nil, "SaveMovable writes nothing for a frame with no point")
  -- a broken save from before is dropped and the window placed
  C.position[name] = { parent = "UIParent" }
  M.ResetPosition(win)
  ok(win:GetPoint() ~= nil, "a window with a broken save is placed again")
  M.FindMeters()
  ok(C.meters.hidden == "0", "Find my meters shows the windows")
  C.position[name] = keep
end

-- (17 Dec 2026) micro menu / bag bar visibility rules
local VIS = pfUI.panel and pfUI.panel.vis
ok(VIS and VIS.Want, "panel visibility loaded")
if VIS then
  ok(VIS.Want({ vis = "always" }) == true, "always shows")
  ok(VIS.Want({ vis = "hidden" }) == false, "hidden hides")
  ok(VIS.Want({ vis = "mouseover" }) == true, "mouse-over stays shown (faded)")
end
