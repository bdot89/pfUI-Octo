-- the game's LoadAddOn for the language add-ons (..\UpsiUI_<lang>, ..\UpsiUI_<lang>_Texts): runs their files in the toc's order
return function(name)
  -- (ondemand\ = the add-ons whose source is in this folder: tools\Link-OnDemand.ps1 links them beside it)
  local dir = "ondemand/" .. name .. "/"
  local h = string.find(name, "^UpsiUI_") and io.open(dir .. name .. ".toc", "r")
  if not h then
    dir = "../" .. name .. "/"
    h = string.find(name, "^UpsiUI_") and io.open(dir .. name .. ".toc", "r")
  end
  if not h then return nil, "MISSING" end
  for l in h:lines() do
    local _, _, f = string.find(l, "^([%w_%-]+%.lua)")
    if f then dofile(dir .. f) end
  end
  h:close()
  _G.event, _G.arg1 = "ADDON_LOADED", name -- (as the game may leave them)
  return 1
end
