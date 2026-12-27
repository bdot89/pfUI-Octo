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

-- (27 Dec 2026, Lobo: the bags and other windows showed through each other) A window that opens over others needs
-- SetToplevel(true): without it the game mixes its parts with those of the next window in the same layer. Every window that
-- closes with Escape has it, and so must every new one.
do
  local DIFFERENT = { WorldMapFrame = 1, pfUnlock = 1, pfConfigGUI = 1, pfAddons = 1, pfUIScaleConfirm = 1 } -- (alone on the screen, or see gui.lua)
  local seen, bad = 0, {}
  local all = { "pfquest/browser.lua", "pfquest/changelog.lua", "pfquest/config.lua", "pfquest/journal.lua" }
  for _, f in ipairs(octo_files) do table.insert(all, f) end
  for _, f in ipairs(all) do
    local h = io.open(octo_dir .. "/" .. f, "r")
    local src = h and h:read("*a") or ""
    if h then h:close() end
    for name in string.gfind(src, 'UISpecialFrames, ?"([%w_]+)"') do
      if not DIFFERENT[name] then
        seen = seen + 1
        local _, at = string.find(src, '"' .. name .. '", UIParent%)')
        if not at or not string.find(string.sub(src, at, at + 1200), "SetToplevel%(true%)") then table.insert(bad, name) end
      end
    end
  end
  ok(seen > 25 and not bad[1], "every window comes to the front as a whole (" .. seen .. "): " .. table.concat(bad, ", "))
end
