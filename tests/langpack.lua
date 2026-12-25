-- UpsiUI: the language's own add-ons (tools\MakeLangPack.pl, api\translate.lua "names of things"), Russian. Run by itself:
-- LuaHost tests/langpack.lua (seconds). PACK_DUMP=<file written by MakeLangPack.pl>: every text that went in must come out.
local bad, n = 0, 0
local function ok(c, what) n = n + 1 if not c then bad = bad + 1 if bad < 40 then print("FAIL: " .. what) end end end
local function is(got, want, what) ok(got == want, what .. ": got '" .. tostring(got) .. "', want '" .. tostring(want) .. "'") end
local function has(got, want, what) ok(type(got) == "string" and string.find(got, want, 1, true), what .. ": got '" .. tostring(got) .. "', want '" .. want .. "' in it") end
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
pfUI, pfUI_DIR, pfUI_translation = { LANGS = { ruRU = 1 } }, "", { ruRU = {} }
-- (as in pfUI.lua: a file's words join the list that is there)
function pfUI_LangFile(lang, kind, src)
  if lang ~= "ruRU" then return end
  local t = pfUI_translation.ruRU
  assert(loadstring(src))()
  for k, v in pairs(pfUI_translation.ruRU) do if t[k] == nil then t[k] = v end end
  pfUI_translation.ruRU = t
end
dofile("api/translate.lua")
local TL = pfUI.lang
local loads = {}
local load = dofile("tests/langaddon.lua")
LoadAddOn = function(name) table.insert(loads, name) return load(name) end
collectgarbage() collectgarbage()
local before = collectgarbage("count")
TL.lang, TL.into, TL.UNITS = "ruRU", pfUI_translation.ruRU, TL.UNITWORDS.ruRU
event, arg1 = "PLAYER_LOGIN", "kept"
ok(TL.Load("UpsiUI_ruRU"), "the names' add-on loads")
is(event, "PLAYER_LOGIN", "the event is what it was before") is(arg1, "kept", "its argument too")
TL.Words(pfUI_translation.ruRU)
local T = TL.Tr
collectgarbage() collectgarbage()
local withNames = collectgarbage("count")

is(T("Fireball"), "Огненный шар", "a spell")
is(T("Valley of Strength"), "Аллея Силы", "a part of a city")
is(T("Linen Cloth"), "Льняной материал", "an item")
is(T("Gossamer Tunic of the Bear"), "Паутинный мундир Медведя", "an item with a random half")
has(T("Level 60 Night Elf Warrior (Player)"), "(Игрок)", "who somebody is")
ok(not string.find(T("Level 60 Night Elf Warrior (Player)"), "%a%a"), "... all of it: " .. T("Level 60 Night Elf Warrior (Player)"))
ok(not string.find(T("Level 60 Tauren Warrior (Player)"), "%a%a"), "... a Tauren: " .. T("Level 60 Tauren Warrior (Player)"))
is(T("Hurls a fiery ball that causes 14 to 22 Fire damage and an additional 2 Fire damage over 4 sec."),
  "Бросок огненного шара, который наносит 14-22 ед. урона от огня и дополнительно 2 ед. урона от огня в течение 4 сек.", "a spell's text with its numbers")
is(TL.SpellText("Hurls something nobody knows for 14 damage."), nil, "an unknown one stays English")
local use = T("Use: Restores 70 to 90 health. (2 Min Cooldown)")
has(use, "Использование: ", "what an item does") has(use, "70-90", "... its numbers") ok(not string.find(use, "%a%a"), "... nothing English left: " .. use)
local eq = T("Equip: Increases damage and healing done by magical spells and effects by up to 30.")
ok(not string.find(eq, "%a%a") and string.find(eq, "30"), "Equip: " .. eq)
local set = T("(3) Set: Increases damage and healing done by magical spells and effects by up to 12.")
ok(not string.find(set, "%a%a") and string.find(set, "12"), "a set's bonus: " .. set)
local q = T("Kobold Vermin slain: 3/10")
ok(not string.find(q, "%a%a"), "a quest's count: " .. q)
q = T("Linen Cloth: 3/10")
is(q, "Льняной материал: 3/10", "a quest's items")
is(T("|cff9d9d9dBent Staff|r"), "|cff9d9d9dГнутый посох|r", "a coloured name")

-- names of players and guilds are no words
TL.Name("Thrall") is(T("Thrall"), "Thrall", "a player called like a creature")
TL.Name("ERROR") TL.Name("<ERROR>") is(T("<ERROR>"), "<ERROR>", "a guild's name")

-- quest texts only when somebody talks
is(table.getn(loads), 1, "the texts are not read yet")
local TEXT = "Your previous task was one of remedial purpose, but here is the first of many proper ones."
event = "CHAT_MSG_SYSTEM"
T("Some line of the chat that nobody has ever translated")
is(table.getn(loads), 1, "... nor by any other line")
event, arg1, arg2 = "GOSSIP_SHOW", nil, nil
local v = T("Garrick Padfoot - a cutthroat who's plagued our farmers and merchants for weeks - was seen at a shack near the vineyards, which lies "
  .. "east of the Abbey and across the bridge.  Bring me the villain's head, and earn his bounty!\n\nBut be wary, Upsilon.  Garrick has "
  .. "gathered a gang of thugs around him.  He will not be an easy man to reach.")
is(table.getn(loads), 2, "the first talk reads them") is(event, "GOSSIP_SHOW", "... inside the event")
has(v, "Upsilon", "a quest's text with the player's name") ok(not string.find(string.gsub(v, "Upsilon", ""), "%a%a"), "... all of it: " .. v)
collectgarbage() collectgarbage()
local all = collectgarbage("count")

-- what creatures say in the chat
event, arg1, arg2 = "CHAT_MSG_MONSTER_YELL", "Help help! I'm being repressed!", "Hogg"
v = TL.Line("Hogg кричит: Help help! I'm being repressed!")
is(v, "Hogg кричит: Помогите! Хулиганы зрения лишают!", "a creature's words")
arg1, arg2 = "Help help! I'm being repressed!", "Kobold Vermin"
v = TL.Line("Kobold Vermin says: Help help! I'm being repressed!")
is(v, "Кобольд-вредитель says: Помогите! Хулиганы зрения лишают!", "... and its name")
-- links: shown in the language, clicked in English
event, arg1, arg2 = "CHAT_MSG_CHANNEL", nil, nil
v = TL.Line("[|Hplayer:Bob|h[Bob]|h]: WTS |cff9d9d9d|Hitem:35:0:0:0|h[Bent Staff]|h|r cheap")
is(v, "[|Hplayer:Bob|h[Bob]|h]: WTS |cff9d9d9d|Hitem:35:0:0:0|h[Гнутый посох]|h|r cheap", "a player's line: only the link")
is(TL.Back("item:35:0:0:0", "|cff9d9d9d|Hitem:35:0:0:0|h[Гнутый посох]|h|r"), "|cff9d9d9d|Hitem:35:0:0:0|h[Bent Staff]|h|r", "a clicked link is English again")

-- everything that went in
local dump = os.getenv("PACK_DUMP")
if dump then
  local c = { N = 0, S = 0, T = 0 }
  for l in io.lines(dump) do
    local _, _, k, en, ru = string.find(l, "^(%u)\t([^\t]*)\t(.*)$")
    if k == "N" and string.len(en) <= 120 and en ~= "Thrall" then c.N = c.N + 1 is(TL.PackName(en), ru, "name " .. en) end
  end
  print(string.format("langpack: %d names compared", c.N))
end
local t0 = os.clock()
for i = 1, 5000 do TL.Does("Use: Restores " .. i .. " to 90 health.") end
local a = (os.clock() - t0) / 5000 * 1e6
t0 = os.clock()
for i = 1, 5000 do TL.PackName("Nobody " .. i) end
print(string.format("langpack: %.0f us for a spell's text, %.1f us for a name; memory: words + names %.1f MB, quest texts and talk %.1f MB", a,
  (os.clock() - t0) / 5000 * 1e6, (withNames - before) / 1024, (all - withNames) / 1024))
print(string.format("langpack: %d checks, %d failed", n, bad))
os.exit(bad == 0 and 0 or 1)
