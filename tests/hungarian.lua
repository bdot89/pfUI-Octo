-- UpsiUI: Hungarian quests (30 Dec 2026, vibraloop's translation; tools\QuestTsv.pl, tools\MakeLangPack.pl huHU own). Run by itself:
-- LuaHost tests/hungarian.lua (seconds). Every title and text of lang\huHU is asked for as the game would show it.
local bad, n = 0, 0
local function ok(c, what) n = n + 1 if not c then bad = bad + 1 if bad < 20 then print("FAIL: " .. what) end end end
if not string.gfind then string.gfind = string.gmatch end
if not table.getn then table.getn = function(t) return #t end end
if not table.setn then table.setn = function() end end
function getglobal(k) return rawget(_G, k) end
function setglobal(k, v) rawset(_G, k, v) end
function UnitName() return "Upsilon" end
function UnitRace() return "Night Elf" end
function UnitClass() return "Warrior" end
function UnitSex() return 2 end
function CreateFrame() error("no frames here") end
function GetLocale() return "enUS" end
pfUI, pfUI_DIR, pfUI_translation = { LANGS = { huHU = 1 } }, "", { huHU = {} }
dofile("api/translate.lua")
local TL = pfUI.lang
local loads, load = {}, dofile("tests/langaddon.lua")
LoadAddOn = function(name) table.insert(loads, name) return load(name) end
TL.lang, TL.into = "huHU", pfUI_translation.huHU
event = "PLAYER_LOGIN"
ok(TL.Load("UpsiUI_huHU"), "the titles' add-on loads")
TL.Words(pfUI_translation.huHU)
ok(TL.Tr("Sharptalon's Claw") ~= "Sharptalon's Claw" or TL.Tr("The Defias Brotherhood") ~= "The Defias Brotherhood", "a quest's title")
for _, s in ipairs({ "Fireball", "Linen Cloth", "Ashenvale", "Kobold Vermin" }) do
  ok(TL.Tr(s) == s, "'" .. s .. "' stays English, got " .. TL.Tr(s))
end
for en, hu in pairs({ ["Settings"] = "Beállítások", ["Reset"] = "Visszaállítás", ["Rogue"] = "Tolvaj", ["Night Elf"] = "Éjelf" }) do ok(TL.Tr(en) == hu, en .. " = " .. TL.Tr(en)) end
ok(table.getn(loads) == 1, "the texts are not read before somebody talks")
ok(TL.Upper("hűvös ő") == "HŰVÖS Ő" and TL.Lower("HŰVÖS Ő") == "hűvös ő", "capitals with the long letters")
-- (30 Dec 2026, user: "why are the quest tooltips not translated") the pointer over Grull Hawkwind right after login: no quest opened yet
do
  local s = "Grull Hawkwind in Camp Narache wants you to kill 6 Bristleback Quilboars and 4 Bristleback Shamans."
  ok(TL.Tr(s) == s and table.getn(loads) == 1, "a line that is no quest's reads nothing")
  TL.shown = s -- (pfDatabase:FormatQuestText)
  ok(string.find(TL.Tr(s), "^A Camp Narache%-ben") and table.getn(loads) == 2, "a quest's goal in a tooltip, although it was looked for before: " .. TL.Tr(s))
  TL.shown = nil
end
event = "QUEST_DETAIL"
local function Shown(s, name)
  s = string.gsub(string.gsub(s, "\\n", "\n"), "%$[gG]%s*([^:;]*):([^;]*);", "%1")
  return (string.gsub(s, "%$([nNcCrR])", function(c)
    if c == "n" or c == "N" then return "Upsilon" end
    local w = (c == "c" or c == "C") and "Warrior" or "Night Elf"
    return name and (c == "c" or c == "r") and string.lower(w) or w
  end))
end
local c, miss = { 0, 0 }, 0
for i, f in ipairs({ "names", "texts" }) do
  for l in io.lines("lang/huHU/" .. f .. ".tsv") do
    local _, _, en, hu = string.find(l, "^([^\t]*)\t(.*)$")
    local got
    if i == 1 then got = string.len(en) >= 3 and string.len(en) <= 120 and TL.PackName(en)
    else got = TL.PackText(Shown(en)) end
    c[i] = c[i] + 1
    -- ($T, "$g a : b" and the like: what the makers left behind; a very short line is not packed)
    if not got then miss = miss + 1 if os.getenv("HU_MISS") then print("miss: " .. string.sub(en, 1, 150)) end
    elseif i == 1 and got ~= hu and os.getenv("HU_MISS") then print("title " .. en .. " = " .. got) end
    if got then ok(string.len(got) > 0 and not string.find(got, "[\1-\8\11-\31]"), "readable: " .. string.sub(en, 1, 80)) end
  end
end
local quest = TL.PackText("Bring Sharptalon's Claw to Senani Thunderheart at Splintertree Post, Ashenvale.")
ok(quest == "Vidd el Sharptalon karmát Senani Thunderhearthoz a Splintertree Poston, Ashenvale-ben.", "one quest's text, letter by letter: " .. tostring(quest))
ok(table.getn(loads) == 2, "the texts are read once")
ok(miss < (c[1] + c[2]) * .01, miss .. " of " .. (c[1] + c[2]) .. " not found")
local f = TL.FONTS.huHU
ok(string.find("fő", f.letters) and io.open(f.font:gsub("\\", "/"), "rb"), "its font is there")
print(string.format("hungarian: %d titles, %d texts, %d not found", c[1], c[2], miss))
print(string.format("hungarian: %d checks, %d failed", n, bad))
os.exit(bad == 0 and 0 or 1)
