-- UpsiUI: the talents page of the game's inspect window with no target (26 Dec 2026, Лев: InspectTalentsFrame.lua:34).
-- modules\turtle-wow.lua's own lines, with a stand-in for the game's file that asks what the real one asks. Run by tests\run.lua.
-- PFUI_INSPECTFILE = the game's real InspectTalentsFrame.lua (out of patch-4.mpq): used instead of the stand-in.
local ok = rawget(_G, "octo_ok") or ok
local h = io.open((rawget(_G, "octo_dir") or ".") .. "/modules/turtle-wow.lua", "r")
local src = string.gsub(h:read("*a"), "\r", "")
h:close()
local _, _, body = string.find(src, "(HookAddonOrVariable%(\"Blizzard_InspectUI\", function%(%)\n    local show.-\n  end%))")
ok(body, "turtle-wow.lua: the talents page's guard is there")
if body then
  local who, sent, hidden = nil, 0, 0
  local CLASS = { Anna = "MAGE", Odd = "TINKER" }
  local E = { string = string, table = table, type = type, pairs = pairs, ipairs = ipairs, tonumber = tonumber, tostring = tostring,
    strfind = string.find, format = string.format, IsAddOnLoaded = function() return 1 end,
    UnitName = function() return who end, UnitClass = function() if who then return CLASS[who], CLASS[who] end end,
    SendAddonMessage = function() sent = sent + 1 end, CreateFrame = function() return {} end,
    TWTalentFrame = { Show = function() end, Hide = function() hidden = hidden + 1 end },
    Turtle_TalentsData = { MAGE = { { name = "Arcane" }, { name = "Fire" }, { name = "Frost" } } } }
  E._G = E
  local real = os.getenv("PFUI_INSPECTFILE")
  local game = real and assert(loadfile(real)) or assert(loadstring([[
    local loadedFor = ""
    function InspectTalentsFrame_OnShow()
      if loadedFor ~= UnitName("target") then
        local _, class = UnitClass("target")
        local a = Turtle_TalentsData[class][1].name
        SendAddonMessage("x", "INSTalentShow", "GUILD")
      else
        TWTalentFrame:Show()
      end
    end]]))
  setfenv(game, E)()
  ok(not pcall(E.InspectTalentsFrame_OnShow), "the game's own talents page fails with no target")
  E.HookAddonOrVariable = function(_, f) f() end
  setfenv(assert(loadstring(body)), E)()
  ok(pcall(E.InspectTalentsFrame_OnShow) and sent == 0 and hidden == 1, "no target: no error, nothing asked, no old talents left on the page")
  who = "Odd"
  ok(pcall(E.InspectTalentsFrame_OnShow) and sent == 0, "a class the game has no talents for: no error")
  who = "Anna"
  ok(pcall(E.InspectTalentsFrame_OnShow) and sent == 1, "a player as the target: the talents are asked for as before")
  E.Turtle_TalentsData = nil
  ok(pcall(E.InspectTalentsFrame_OnShow) and sent == 1, "no talent list at all: no error")
end
