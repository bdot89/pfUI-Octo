-- pfUI Octo: layout mode layers 1-5 (unlock.lua LayerOf), run by tests\run.lua
local ok = octo_ok
local U = pfUI.unlock
ok(U and U.LayerOf and U.LayerOn and U.ApplyView, "layout mode layers loaded")
local want = { pfPlayer = 1, pfTarget = 1, pfRaidCluster = 1, pfPlayerCastbar = 1,
               pfActionBarMain = 2, pfComboBar = 3, pfCombo1 = 3, pfMinimap = 4, pfChatLeft = 4,
               pfPlayerBuffBar = 1, pfTargetDebuffBar = 1, pfDruidMana = 1, pfBulwark = 3 }
for name, l in pairs(want) do
  ok(U.LayerOf(name) == l, "layer of " .. name .. " is " .. l .. " (got " .. tostring(U.LayerOf(name)) .. ")")
end
if os.getenv("PFUI_LAYERS") then
  local list = {}
  for name in pairs(pfUI.movables) do table.insert(list, U.LayerOf(name) .. " " .. name) end
  table.sort(list)
  print(table.concat(list, "\n"))
end
