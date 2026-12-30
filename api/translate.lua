if UpsiUI_Skip then return end -- UpsiUI :: every text on the screen in the chosen language (25 Dec 2026, Лев: "dedicate some time to translation for
-- the Russian-speaking community"; user: "we make every single thing in the UI Russian if selected").
--
-- The words are in env\*_<lang>.lua (English text -> the language's). This file puts them on the screen, so no other
-- file has to know about it: with a language other than English picked, the text setters of every font string, button
-- and tooltip pass their text through pfUI.lang.Tr. English: none of this runs.
--
-- Tr(text) looks for, in this order:
--   1. the whole text
--   2. a line with holes: the key "%s is on %s" fits every text of that shape (%s, %d, %.1f; the language may turn
--      them round with %2$s, or leave one out). What was in a hole is looked up too.
--   3. its parts: between colour codes, lines and double spaces; a text in capitals from its normal spelling
-- Whatever has no words stays English, whole.
--
-- The English stays readable for the code: GetText answers with the English a text was given (many files compare it, or
-- read a tooltip's lines), so nothing behaves differently in another language.
pfUI.lang = {}
local TL = pfUI.lang

local find, sub, len, gsub, upper, lower = string.find, string.sub, string.len, string.gsub, string.upper, string.lower
local insert, getn, concat = table.insert, table.getn, table.concat

-- fonts without the language's letters: such a text is drawn in this font instead (fonts\ and custommedia\fonts\, read
-- with a script; every other font there has them). letters = how one of the language's letters starts in UTF-8.
TL.FONTS = {
  ruRU = { letters = "[\208\209]", font = "fonts\\PT-Sans-Narrow-Bold.ttf", without = "baloobhaina londrinasolid share "
    .. "sharebold sniglet squadaone acme-regular almendra-regular atkinsonhyperlegible-regular averialibre-regular "
    .. "bangers-regular barlowcondensed-medium barlowcondensed-regular bubblegumsans-regular bungee caesardressing "
    .. "cinzel-bold cinzel-regular coveredbyyourgrace fty fjallaone-regular grandstander-regular "
    .. "ibmplexsanscondensed-regular ibmplexsanscondensed-semibold jotione lato-bold lato-regular lexend-regular "
    .. "librebaskerville-regular marcellus-regular marcellussc-regular medievalsharp-regular metamorphous-regular "
    .. "nicedamage novaflat pathwaygothicone-regular pirataone-regular rajdhani-bold rajdhani-regular roadrage-regular "
    .. "sedgwickavedisplay signika-regular signika-semibold us101 uncialantiqua-regular im-fell-english-sc" },
  -- (30 Dec 2026) Hungarian's long o and u (\197): the client's own fonts have none either. "+" = a space in the name. A text
  -- with any accent changes as a whole, else one quest would be in two fonts
  huHU = { letters = "[\195\197]", font = "fonts\\Myriad-Pro.ttf", without = "frizqt__ morpheus skurri bignoodletitling "
    .. "diediedie homespun hooge londrinasolid share sharebold sniglet squadaone acme-regular averialibre-regular "
    .. "bubblegumsans-regular caesardressing exocetblizzardmedium kingthings+foundation lato-bold lato-regular nicedamage us101" },
}

------------------------------------------------------------------ capitals

-- string.upper only knows A-Z: Russian letters and the accented ones of the West too
local CAPS
local function MakeCaps()
  CAPS = {}
  for b = 176, 191 do CAPS["\208" .. string.char(b)] = "\208" .. string.char(b - 32) end
  for b = 128, 143 do CAPS["\209" .. string.char(b)] = "\208" .. string.char(b + 32) end
  CAPS["\209\145"] = "\208\129"
  CAPS["\197\145"], CAPS["\197\177"] = "\197\144", "\197\176"
  for b = 160, 190 do if b ~= 183 then CAPS["\195" .. string.char(b)] = "\195" .. string.char(b - 32) end end
end
-- (colour codes stay as they are: |cff.. and |r)
function TL.Upper(s)
  if not CAPS then MakeCaps() end
  s = gsub(upper(s), "([\195\197\208\209][\128-\191])", function(c) return CAPS[c] or c end)
  s = gsub(s, "|C(%x%x%x%x%x%x%x%x)", function(c) return "|c" .. lower(c) end)
  return (gsub(s, "|R", "|r"))
end

-- (for searching: what the player types against what is written, capitals or not)
local SMALL
function TL.Lower(s)
  s = lower(s)
  if not find(s, "[\195\197\208\209]") then return s end
  if not CAPS then MakeCaps() end
  if not SMALL then
    SMALL = {}
    for small, big in pairs(CAPS) do SMALL[big] = small end
  end
  return (gsub(s, "([\195\197\208\209][\128-\191])", function(c) return SMALL[c] or c end))
end

------------------------------------------------------------------ names of things, spells, quest texts and talk

-- (25 Dec 2026, "100% translation ... code our translation database like the quests, super light, never loaded unless
-- needed, only 1 language ever") Names of items, creatures, objects, quests, zones and spells, and what spells do, come from
-- an add-on of their own, UpsiUI_<lang>; what quests, creatures and books say from UpsiUI_<lang>_Texts, read when somebody
-- first talks. Both load on demand: other players never read a letter of them. Made by tools\MakeLangPack.pl (how it is packed:
-- there) from OctoWoW's own translation. No English is in it: a text is found by the key of its English.
local strbyte, strchar, floor = string.byte, string.char, math.floor
local D64 = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz+-"
local DIG = {}
for i = 1, 64 do DIG[i - 1] = sub(D64, i, i) end
-- the block's number (two characters' worth) and the five characters after them
function TL.Key(s)
  local a, b = 7, 11
  for i = 1, len(s) do
    local c = strbyte(s, i)
    a = a * 31 + c
    a = a - floor(a / 16777213) * 16777213
    b = b * 37 + c
    b = b - floor(b / 16777199) * 16777199
  end
  local q = floor(a / 4096)
  local r = floor(q / 64)
  local x = floor(b / 64)
  local y = floor(x / 64)
  local z = floor(y / 64)
  return a - q * 4096, DIG[q - r * 64] .. DIG[r] .. DIG[b - x * 64] .. DIG[x - y * 64] .. DIG[y - z * 64]
end

-- (30 Dec 2026) languages whose items, creatures and places stay English. free = verbs that may stand before any name
TL.NAMESEN = { huHU = 1, free = { Learn = 1, Requires = 1, Level = 1, Whisper = 1, From = 1, To = 1, Lasts = 1, Since = 1, Forget = 1,
  Dispelled = 1, Object = 1, Recorded = 1, Mostly = 1, Rank = 1 } }
TL.UNITWORDS = { ruRU = { sec = "сек", min = "мин", hrs = "ч", days = "д" }, huHU = { sec = "mp", min = "perc", hrs = "óra", days = "nap" } }
-- said when the language's add-on is not there (an update through OctoLauncher only brings the UpsiUI folder: the language
-- add-ons are inside it, in ondemand\, and "Add languages.bat" or the Octo Installer puts them where the game looks)
TL.WANTS = {
  deDE = "Die deutschen Texte fehlen noch.\n\nSpiel schließen, im Ordner Interface\\AddOns\\UpsiUI doppelt auf \"Add languages.bat\" klicken und das Spiel neu starten. Das ist nur einmal nötig.",
  esES = "Faltan los textos en español.\n\nCierra el juego, haz doble clic en \"Add languages.bat\" en la carpeta Interface\\AddOns\\UpsiUI y vuelve a iniciar el juego. Solo hace falta una vez.",
  frFR = "Les textes français manquent encore.\n\nFerme le jeu, double-clique sur \"Add languages.bat\" dans le dossier Interface\\AddOns\\UpsiUI, puis relance le jeu. Une seule fois suffit.",
  huHU = "A magyar szövegek még hiányoznak.\n\nLépj ki a játékból, kattints duplán az \"Add languages.bat\" fájlra az Interface\\AddOns\\UpsiUI mappában, majd indítsd újra a játékot. Ezt csak egyszer kell megtenned.",
  koKR = "한국어 텍스트가 아직 없습니다.\n\n게임을 종료하고 Interface\\AddOns\\UpsiUI 폴더의 \"Add languages.bat\"을 더블 클릭한 다음 게임을 다시 시작하세요. 한 번만 하면 됩니다.",
  ruRU = "Русских текстов пока нет.\n\nЗакройте игру, дважды щёлкните \"Add languages.bat\" в папке Interface\\AddOns\\UpsiUI и запустите игру снова. Это нужно сделать только один раз.",
  zhCN = "还没有中文文本。\n\n请关闭游戏，双击 Interface\\AddOns\\UpsiUI 文件夹中的 \"Add languages.bat\"，然后重新启动游戏。只需操作一次。",
  zhTW = "還沒有中文文字。\n\n請關閉遊戲，雙擊 Interface\\AddOns\\UpsiUI 資料夾中的 \"Add languages.bat\"，然後重新啟動遊戲。只需操作一次。",
}

local pack             -- { names = { n = blocks, code = pieces, [block] = records }, spells = ..., texts = ... }
local asked = {}       -- add-ons asked for: true = there, false = not installed

function TL.NewPack(lang)
  if lang ~= TL.lang then return end
  pack = pack or {}
  local one, two, now = {}, {}, nil
  return function(what, v)
    if type(what) == "string" then
      now = { n = v, one = one, two = two }
      pack[what] = now
      return now
    end
    local t = one
    if what > 0 then t = {} two[strchar(what)] = t end
    for c, piece in string.gfind(v, "(.)([^\1]+)\1") do t[c] = piece end
  end
end

local function Raw(kind, s)
  local list = pack and pack[kind]
  if not list then return end
  local at, key = TL.Key(s)
  local block = list[at - floor(at / list.n) * list.n]
  if not block then return end
  local _, a = find(block, "\1" .. key, 1, true)
  if not a then return end
  local stop = find(block, "\1", a + 1, true)
  local one, two = list.one, list.two
  local v = gsub(sub(block, a + 1, stop and stop - 1 or -1), "([\014-\031]?)([\032-\255\n])", function(l, c)
    if l ~= "" then return two[l] and two[l][c] or "" end
    return one[c] or c
  end)
  if find(v, "\5", 1, true) then v = gsub(v, "\5(%x%x)", function(h) return strchar(tonumber(h, 16)) end) end
  return v
end

-- (26 Dec 2026, Лев: "Why is this addon translating my entire game? I only installed the Russian language for the addon";
-- user: "options ingame ... what you can choose to translate") Settings > General > What to translate. UpsiUI itself always is;
-- off[..] = left in English: game (the game's windows, tooltips and lines), names (items, spells, creatures ...), quests
-- (quest texts and talk), addons (other add-ons). Read once, when the language starts: a change takes a reload.
local off, limited = {}, nil
TL.off = off
function TL.Choose()
  local g = pfUI_config and pfUI_config.global or {}
  off.game, off.names = g.langgame == "0" or nil, g.langnames == "0" or nil
  off.quests, off.addons = g.langquests == "0" or nil, g.langaddons == "0" or nil
  limited = off.game or off.addons
end
-- what is not wanted need not stay in memory
local function Drop()
  if pack and off.names then pack.names, pack.spells = nil, nil end
end

-- the name of an item, a creature, an object, a quest, a zone, a spell ("Gossamer Tunic of the Bear" too)
function TL.PackName(s)
  if not pack or len(s) < 3 or len(s) > 120 then return end
  local v = Raw("names", s)
  if v then return v end
  local _, _, base, suf = find(s, "^(.-) (of .+)$")
  if suf and not find(suf, "[%.!%?]") then
    base, suf = Raw("names", base), Raw("names", suf)
    if base and suf then return base .. " " .. suf end
  end
end

-- "$l единица:единицы:единиц;" after a number
local function Plural(n, forms)
  local f = {}
  for w in string.gfind(forms, "([^:;]+)") do insert(f, w) end
  local v = tonumber((gsub(n or "", ",", "."))) or 5
  local i = v == 1 and 1 or 2
  if f[3] then
    local whole = floor(v)
    local ten, hun = whole - floor(whole / 10) * 10, whole - floor(whole / 100) * 100
    if whole ~= v then i = 2
    elseif ten == 1 and hun ~= 11 then i = 1
    elseif ten >= 2 and ten <= 4 and (hun < 12 or hun > 14) then i = 2
    else i = 3 end
  end
  return f[i] or f[1] or ""
end

-- what a spell does: the text without its numbers is the key, the numbers go where the translation wants them
local UNIT = { sec = "sec", min = "min", hr = "hrs", hrs = "hrs", hour = "hrs", hours = "hrs", day = "days", days = "days" }
function TL.SpellText(s)
  if not pack or not pack.spells or len(s) < 6 then return end
  local got, unit = {}, {}
  local at = 1
  while true do
    local a, b = find(s, "%d[%d%.,]*", at)
    if not a then break end
    while find(sub(s, b, b), "[%.,]") do b = b - 1 end
    local v = sub(s, a, b)
    local _, e, w = find(s, "^ to (%d[%d%.,]*)", b + 1)
    if e then
      while find(sub(w, -1), "[%.,]") do w = sub(w, 1, -2) e = e - 1 end
      v, b = v .. "-" .. w, e
    end
    insert(got, v)
    local _, _, u = find(s, "^ (%a+)", b + 1)
    unit[getn(got)] = u and UNIT[u]
    at = b + 1
  end
  local k = lower(s)
  k = gsub(k, "(%d) to (%d)", "%1-%2")
  k = gsub(k, "(%d) (%a+)", function(d, w) return UNIT[w] and d or d .. " " .. w end)
  local v = Raw("spells", (gsub(k, "[^%a]", "")))
  if not v then return end
  local last
  return (gsub(v, "([\2-\4])([^;])([^\2-\4]*)", function(kind, c, rest)
    if kind == "\4" then
      local e = find(rest, ";", 1, true)
      if not e then return rest end
      return Plural(last, sub(rest, 1, e - 1)) .. sub(rest, e + 1)
    end
    local i = strbyte(c) - 47
    last = got[i] or ""
    local u = kind == "\3" and unit[i]
    return last .. (u and " " .. (TL.UNITS and TL.UNITS[u] or u) or "") .. rest
  end))
end

-- the texts' own add-on. Read the first time the game shows a quest, somebody's talk or a book, never before
local TALK = { QUEST_DETAIL = 1, QUEST_PROGRESS = 1, QUEST_COMPLETE = 1, QUEST_GREETING = 1, GOSSIP_SHOW = 1, ITEM_TEXT_BEGIN = 1,
  ITEM_TEXT_READY = 1, CHAT_MSG_MONSTER_SAY = 1, CHAT_MSG_MONSTER_YELL = 1, CHAT_MSG_MONSTER_EMOTE = 1,
  CHAT_MSG_MONSTER_WHISPER = 1, CHAT_MSG_RAID_BOSS_EMOTE = 1 }
function TL.Load(name, again)
  if again and not asked[name] then asked[name] = nil end
  if asked[name] ~= nil then return asked[name] end
  asked[name] = false
  if not LoadAddOn then return false end
  -- (the files run inside whatever event is being handled: its arguments must be the same afterwards)
  local e = event
  local a, b, c, d, f, g, h, i, j = arg1, arg2, arg3, arg4, arg5, arg6, arg7, arg8, arg9
  local ok, loaded, why = pcall(LoadAddOn, name)
  -- (its box in the game's AddOns list is not ticked: the game refuses it. Who picked the language or switched the translator on
  -- wants it: ticked here, which counts at once - WoW.exe 0x51E470 reads the same list 0x51EA20 writes)
  if ok and not loaded and why == "DISABLED" and EnableAddOn then
    EnableAddOn(name)
    ok, loaded = pcall(LoadAddOn, name)
  end
  setglobal("event", e)
  setglobal("arg1", a) setglobal("arg2", b) setglobal("arg3", c) setglobal("arg4", d) setglobal("arg5", f)
  setglobal("arg6", g) setglobal("arg7", h) setglobal("arg8", i) setglobal("arg9", j)
  asked[name] = ok and loaded and true or false
  return asked[name]
end
-- (30 Dec 2026: UpsiQuest shows a quest's goal in tooltips long before a quest or the quest log is opened: "wants you to kill 6 ..." stayed
-- English. TL.shown = the last text it made ready, so those are read when one of them is really drawn)
local function Texts(s)
  if pack.texts then return true end
  local name = "UpsiUI_" .. TL.lang .. "_Texts"
  if asked[name] == false then return end
  if s == TL.shown or TALK[getglobal("event") or ""] or (QuestLogFrame and QuestLogFrame:IsVisible()) then
    if not TL.Load(name) or not pack.texts then return end
    if TL.Fresh then TL.Fresh() end -- (what was looked for before has its text now)
    return true
  end
end

-- a quest's text that was looked for before its file was read: worth a second look, once
local function Unread(s)
  return s == TL.shown and pack and not pack.texts and not off.quests and TL.lang and asked["UpsiUI_" .. TL.lang .. "_Texts"] == nil
end

-- the game's own words (spells, debuffs, item types) of a client that is not English: at once, the files after this one use them
local client = GetLocale()
if not pfUI.LANGS[client] or client == "zhTW" then client = nil end
if client then TL.Load("UpsiUI_Client") end
-- what is missing, in the player's language: a window with the way to get it, once a session
local said = TL.WANTS -- (TL itself is emptied in English)
local function Wants(lang)
  local text = said[lang]
  if not text or not (pfUI.api and pfUI.api.CreateQuestionDialog) then return end
  pfUI.api.CreateQuestionDialog(text, { OKAY or "OK" })
  local d = getglobal("pfQuestionDialog")
  if not d then return end
  local W = pfUI.octoui and pfUI.octoui.W
  if d.text and W and W.UIFont then d.text:SetFont(W.UIFont(), 13) end
  if d.no and d.yes then
    d.no:Hide()
    d.yes:ClearAllPoints()
    d.yes:SetPoint("TOP", d.text, "BOTTOM", 0, -15)
  end
end
TL.Wants = Wants
-- run at login: true = everything the client and the picked language need is there
local function Missing()
  local lang = TL.lang and not TL.Load("UpsiUI_" .. TL.lang, true) and TL.lang or client and not TL.Load("UpsiUI_Client") and client
  if lang then Wants(lang) end
  return not lang
end

-- a quest's text, whatever its line breaks and marks
function TL.Bare(s) return (gsub(lower(s), "[^%a%d%$]", "")) end
-- what a quest, a creature or a book says: the game put the player's name, class and race into it
local me
function TL.PackText(s)
  if not pack or off.quests or len(s) < 8 or not Texts(s) then return end
  if not me then
    if not UnitName or not UnitName("player") then return end
    me = { name = UnitName("player"), race = UnitRace("player") or "", class = UnitClass("player") or "", her = UnitSex("player") == 3 }
  end
  -- whole words only: "Orc" is no part of "force"
  local function Out(t, w)
    if w == "" then return t end
    w = lower(w)
    local _, _, one, two = find(w, "^(%a+) (%a+)$")
    if one then return (gsub(t, "(%a+) (%a+)", function(x, y) if lower(x) == one and lower(y) == two then return "$" end return x .. " " .. y end)) end
    return (gsub(t, "%a+", function(x)
      x = lower(x)
      if x == w then return "$" elseif x == w .. "s" then return "$s" end
      return x
    end))
  end
  local plain, v = Out(s, me.name), nil
  for i = 0, 3 do
    local t = plain
    if i == 1 or i == 3 then t = Out(t, me.class) end
    if i >= 2 then t = Out(t, me.race) end
    if i == 0 or t ~= plain then v = Raw("texts", TL.Bare(t)) end
    if v then break end
  end
  if not v then return end
  v = gsub(v, "%$[gG]%s*([^:;]*):([^;]*);", function(a, b) return me.her and b or a end)
  return (gsub(v, "%$([nNcCrR])", function(c)
    if c == "n" or c == "N" then return me.name end
    local w = TL.Tr((c == "c" or c == "C") and me.class or me.race)
    return (c == "c" or c == "r") and TL.Lower(w) or w
  end))
end

-- the lines of a thing's tooltip: "Use: Restores 70 to 90 health. (2 Min Cooldown)", "(3) Set: ...", a spell's own text
local function Does(s)
  if not pack or not pack.spells then return end
  local v = TL.SpellText(s)
  if v then return v end
  local _, _, head, rest = find(s, "^(%(?%d*%)? ?%a[%a ]-: )(.+)$")
  if not rest or len(head) > 24 then head, rest = "", s end
  local _, _, what, tail = find(rest, "^(.+)( %([^%(%)]+%))$")
  v = TL.SpellText(rest) or TL.PackName(rest)
  if v then tail = "" elseif what then v = TL.SpellText(what) or TL.PackName(what) end
  if not v or (head == "" and tail == "") then return v end
  local function Mark(m) if m == "" then return m end return TL.Mark and TL.Mark(m) or m end
  local first = Mark(head)
  -- (true: the beginning has no words of its own - "Discovered: Feralas" is a whole line with a hole)
  return first .. v .. Mark(tail), first == head and find(head, "%a%a") and true or nil
end
TL.Does = Does
------------------------------------------------------------------ the words

local words            -- English -> the language's text
local shapes           -- a word of the shape -> { shapes }; [""] = those without a whole word ("%d death%s")
local caps             -- ENGLISH IN CAPITALS -> its key
local heads, tails     -- pieces of joined texts ("Turns off " .. name .. " in raids"): first / last word -> { keys }
local memo, memos = {}, 0
function TL.Fresh() memo, memos = {}, 0 end
local names = {}       -- players called like one of the words ("Shadow", "Reset"): theirs stays as it is

local SPEC = "%%%d*%$?[%-%+ #0]*%d*%.?%d*[sdfiugxc]"
local function Plain(s) return (gsub(s, "([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1")) end

local SMALL = {}
for w in string.gfind("of the and a an for in to with from on by at or no his her new", "%a+") do SMALL[w] = true end

-- "%s is on %d" as a pattern, its plain pieces, how many plain letters it has
local function Shape(en, ru)
  local pat, pieces, letters, holes, at = "^", {}, 0, 0, 1
  local glued -- holes right behind a letter: only an ending goes in there ("death%s"), "Up%s" is not "UpsiUI"
  while true do
    local a, b = find(en, "%%[^%%]?", at)
    -- a "%" that is no hole ("5% more", "%%")
    while a do
      local sa, sb = find(en, SPEC, a)
      if sa == a then b = sb break end
      if sub(en, a + 1, a + 1) == "%" then b = -(a + 1) break end
      a, b = find(en, "%%[^%%]?", a + 1)
    end
    local plain = sub(en, at, a and a - 1 or -1)
    if b and b < 0 then plain = plain .. "%" end
    if plain ~= "" then
      if b and b < 0 or pieces.open then
        pieces[getn(pieces) + (pieces.open and 0 or 1)] = (pieces.open and pieces[getn(pieces)] or "") .. plain
      else
        insert(pieces, plain)
      end
      pat = pat .. Plain(plain)
    end
    pieces.open = b and b < 0 or nil
    if not a then break end
    if b < 0 then
      at = -b + 1
    else
      holes = holes + 1
      if sub(en, b, b) == "s" and find(plain, "%a$") and not find(plain, "|r$") and not find(plain, "|c%x%x%x%x%x%x%x%x$") then
        glued = glued or {}
        glued[holes] = true
      end
      pat = pat .. (sub(en, b, b) == "s" and "(.-)" or "(%-?[%d%.,]+)")
      at = b + 1
    end
  end
  if holes == 0 or holes > 20 then return end
  for _, p in ipairs(pieces) do
    p = gsub(p, "|c%x%x%x%x%x%x%x%x", "")
    p = gsub(p, "|r", "")
    p = gsub(p, "[^%a]", "")
    letters = letters + len(p)
  end
  -- "%s of the %s": every second item and spell is called like that, so such a line only fits numbers ("3 of 5")
  local weak = true
  for _, p in ipairs(pieces) do
    p = gsub(p, "|c%x%x%x%x%x%x%x%x", " ")
    for w in string.gfind(p, "%a%a+") do if not SMALL[lower(w)] then weak = false end end
  end
  -- "Bag %s", "Spell %s", "%s Stats": where names stay English that would also catch "Bag of the Vast Conscious"
  local _, _, one = find(en, "^(%a+) %%s$")
  if not one then _, _, one = find(en, "^%%s (%a+)$") end
  local known = one and TL.NAMESEN[TL.lang or ""] and not TL.NAMESEN.free[one] or nil
  return { en = en, ru = ru, pat = pat .. "$", known = known, pieces = pieces, letters = letters, holes = holes, weak = weak, glued = glued }
end
TL.Shape = Shape

-- every whole word of a shape (not one that touches a hole: "kill%s")
local function WordsOf(sh)
  local out, n = {}, getn(sh.pieces)
  for i, p in ipairs(sh.pieces) do
    p = gsub(p, "|c%x%x%x%x%x%x%x%x", "|")
    p = gsub(p, "|r", "|")
    local first = i > 1 or sub(sh.pat, 2, 2) == "("
    local last = i < n or sub(sh.pat, -2, -2) == ")"
    local at = 1
    while true do
      local a, b = find(p, "%a%a+", at)
      if not a then break end
      if not (first and a == 1) and not (last and b == len(p)) then out[sub(p, a, b)] = true end
      at = b + 1
    end
  end
  return out
end

-- the words' index, made at the first text that needs it
local function Index()
  shapes, caps, heads, tails = {}, {}, {}, {}
  local list, count = {}, {}
  for en, ru in pairs(words) do
    if type(ru) == "string" and ru ~= en then
      if find(en, SPEC) then
        local sh = Shape(en, ru)
        if sh and sh.letters >= 2 then
          sh.words = WordsOf(sh)
          insert(list, sh)
          for w in pairs(sh.words) do count[w] = (count[w] or 0) + 1 end
        end
      else
        if len(en) <= 48 and find(en, "%l") then caps[upper(en)] = en end
        if len(en) >= 7 and find(en, "%l%l%l") then
          local _, _, w = find(en, "^[^%a|]*(%a%a+)[%A].*[ %(:]$")
          if w then heads[w] = heads[w] or {} insert(heads[w], en) end
          _, _, w = find(en, "^[ %)%.,].-(%a%a+)%A*$")
          if w then tails[w] = tails[w] or {} insert(tails[w], en) end
        end
      end
    end
  end
  -- each one filed under its rarest word
  shapes[""] = {}
  for _, sh in ipairs(list) do
    local best
    for w in pairs(sh.words) do
      if not best or count[w] < count[best] or (count[w] == count[best] and w < best) then best = w end
    end
    sh.words = nil
    if best then
      shapes[best] = shapes[best] or {}
      insert(shapes[best], sh)
    else
      insert(shapes[""], sh)
    end
  end
  TL.unfiled = getn(shapes[""])
end

local function Fill(ru, got)
  local n = 0
  return (gsub(ru, "%%([^%a]*)([%a%%]?)", function(mid, c)
    if c == "%" or (mid == "" and c == "") then return "%" .. mid end
    if not find(c, "[sdfiugxc]") then return "%" .. mid .. c end
    local _, _, at = find(mid, "^(%d+)%$")
    if not at and find(mid, " ") then return "%" .. mid .. c end
    if at then at = tonumber(at) else n = n + 1 at = n end
    return got[at] or ""
  end))
end

local Look

local function FitShape(s, depth)
  local best, seen
  local at = 1
  while at do
    local a, b = find(s, "%a%a+", at)
    local here = shapes[a and sub(s, a, b) or ""]
    if here and not (seen and seen[here]) then
      seen = seen or {}
      seen[here] = true
      for _, sh in ipairs(here) do
        if not best or sh.letters > best.letters or (sh.letters == best.letters and sh.holes < best.holes) then
          local fits = true
          for _, p in ipairs(sh.pieces) do if not find(s, p, 1, true) then fits = false break end end
          if fits and sh.weak then
            local got = { find(s, sh.pat) }
            for i = 3, getn(got) do if find(got[i], "%a%a") then fits = false break end end
          end
          if fits and sh.known then
            local _, _, g = find(s, sh.pat)
            if g and find(g, "%a%a") and not rawget(words, g) then fits = false end
          end
          if fits and sh.glued then
            local got = { find(s, sh.pat) }
            for i in pairs(sh.glued) do
              local g = got[i + 2]
              if g and g ~= "s" and g ~= "es" and find(g, "^%a") then fits = false break end
            end
          end
          if fits and find(s, sh.pat) then best = sh end
        end
      end
    end
    at = a and b + 1
  end
  if not best then return end
  local got = { find(s, best.pat) }
  table.remove(got, 1)
  table.remove(got, 1)
  for i, g in ipairs(got) do
    -- an English plural in a hole of its own ("%d death%s") has no place in another language
    if g == "s" or g == "es" then got[i] = "" elseif find(g, "%a%a") then got[i] = Look(g, depth + 1) or g end
  end
  return Fill(best.ru, got)
end

-- "Level 60 Night Elf Warrior (Player)", "Level 12 Beast", "Level ?? Elite Humanoid (Boss)"
local function Level(s)
  local _, _, n, rest = find(s, "^Level ([%d%?]+) (.+)$")
  local lv = n and rawget(words, "Level")
  if not lv then return end
  local tail, _, _, a, b = "", find(rest, "^(.-) %(([^%(%)]+)%)$")
  if a then rest, tail = a, " (" .. (rawget(words, b) or b) .. ")" end
  local out, at = {}, 1
  -- the longest known words from the left: "Night Elf", "Warrior"
  while at <= len(rest) do
    local stop, v = len(rest), nil
    while stop do
      v = rawget(words, sub(rest, at, stop))
      if v then break end
      local cut
      local from = at
      while true do
        local x = find(rest, " ", from, true)
        if not x or x > stop then break end
        cut, from = x - 1, x + 1
      end
      stop = cut
    end
    if not stop then return end
    insert(out, v)
    at = stop + 2
  end
  return lv .. " " .. n .. " " .. concat(out, ", ") .. tail
end

-- one part without colours in it: exact, in capitals, or with a mark before or after it ("- x", "x:", "(x)", "x...")
local function Part(s, depth)
  if names[s] then return end
  local v = rawget(words, s) or TL.PackName(s) or Level(s)
  if v then return v end
  if not find(s, "%l") then
    local key = caps[s]
    if key then return TL.Upper(rawget(words, key)) end
  end
  v = FitShape(s, depth)
  if v then return v end
  local _, _, a, mid, b = find(s, "^([%s%p%d]*)(.-)([%s%p%d]*)$")
  if mid and names[mid] then return end
  if mid and mid ~= "" and mid ~= s and find(mid, "%a%a") then
    -- as much of the mark as belongs to it: "x..." has its own words, "(x" does not
    local _, _, stop = find(b, "^([%.%!%?%)%%]+)")
    if stop and rawget(words, mid .. stop) then return a .. rawget(words, mid .. stop) .. sub(b, len(stop) + 1) end
    v = rawget(words, mid) or TL.PackName(mid)
    if not v and not find(mid, "%l") and caps[mid] then v = TL.Upper(rawget(words, caps[mid])) end
    if not v and depth < 3 then v = FitShape(mid, depth) end
    if v then return a .. v .. b end
  end
end

-- a list ("Armor, Stamina / Ice"): only when every part of it is known
local LISTS = { ", ", " / ", ": ", " - ", " + ", "/", " | ", "; ", ". " }
local function List(s, depth)
  -- "Thunder skull (Skulls)"
  local _, _, a, b = find(s, "^([^%(]+) %(([^%(%)]+)%)$")
  if a and find(a, "%a%a") and find(b, "%a%a") then
    local x, y = Part(a, depth), Part(b, depth)
    if x and y then return x .. " (" .. y .. ")" end
  end
  for _, mark in ipairs(LISTS) do
    local a, b = find(s, mark, 1, true)
    if a then
      local out, at, ok = {}, 1, true
      while true do
        local piece = sub(s, at, a and a - 1 or -1)
        if mark == ". " and a then piece = piece .. "." end
        if find(piece, "%a%a") then
          local v = Part(piece, depth) or (depth < 3 and List(piece, depth + 1))
          if not v then ok = false break end
          piece = v
        end
        insert(out, piece)
        if not a then break end
        at = b + 1
        a, b = find(s, mark, at, true)
      end
      if ok then return concat(out, mark == ". " and " " or mark) end
    end
  end
end

-- a text with colours, lines or gaps: part by part
local function Pieces(s, depth)
  local out, at, hit = {}, 1, false
  while true do
    local a, b
    local n = len(s) + 1
    -- the next cut: |cxxxxxxxx, |r, a new line, two spaces, a picture or link
    a, b = find(s, "|c%x%x%x%x%x%x%x%x", at)
    local x, y = find(s, "|r", at, true)
    if x and (not a or x < a) then a, b = x, y end
    x, y = find(s, "\n+", at)
    if x and (not a or x < a) then a, b = x, y end
    x, y = find(s, "   *", at)
    if x and y > x and (not a or x < a) then a, b = x, y end
    x, y = find(s, "|[HT].-|[ht]", at)
    if x and (not a or x < a) then a, b = x, y end
    local piece = sub(s, at, (a or n) - 1)
    if piece ~= "" then
      if find(piece, "%a%a") then
        local v = Part(piece, depth) or List(piece, depth)
        if v then piece, hit = v, true end
      end
      insert(out, piece)
    end
    if not a then break end
    insert(out, sub(s, a, b))
    at = b + 1
  end
  return hit and concat(out) or nil
end

-- a joined text: the longest beginning and the longest end that have words, what is between them on its own
local function Joined(s, depth)
  local _, _, w = find(s, "^[^%a|]*(%a%a+)")
  local head, tail
  for _, k in ipairs(w and heads[w] or {}) do
    if len(k) < len(s) and sub(s, 1, len(k)) == k and not (head and len(head) >= len(k)) then head = k end
  end
  local rest = head and sub(s, len(head) + 1) or s
  _, _, w = find(rest, "(%a%a+)%A*$")
  for _, k in ipairs(w and tails[w] or {}) do
    if len(k) < len(rest) and sub(rest, -len(k)) == k and not (tail and len(tail) >= len(k)) then tail = k end
  end
  if not head and not tail then return end
  if tail then rest = sub(rest, 1, len(rest) - len(tail)) end
  if find(rest, "%a%a") then rest = Look(rest, depth + 1) or rest end
  head, tail = head and rawget(words, head) or "", tail and rawget(words, tail) or ""
  if head ~= "" and not find(head, "%s$") and find(rest, "^%w") then head = head .. " " end
  return head .. rest .. tail
end

Look = function(s, depth)
  if names[s] then return end
  local v = rawget(words, s)
  if v then return v end
  if depth > 3 then return end
  if not shapes then Index() end
  if pack and find(s, " ", 1, true) then
    v = TL.PackText(s)
    if v then return v end
    local half
    v, half = TL.Does(s)
    if v then return half and Part(s, depth) or v end
  end
  v = Part(s, depth)
  if v then return v end
  if find(s, "[|\n]") or find(s, "  ", 1, true) then
    -- a coloured mark in front (UpsiUI's name, a time stamp), then a whole line
    local _, _, head, rest = find(s, "^(|cff33b3ffUpsi|cffffffffUI|r:? ?)(.+)$")
    if not head then _, _, head, rest = find(s, "^(|c%x%x%x%x%x%x%x%x[^%a|]*|r%s*)(.+)$") end
    if head and rest then
      v = Look(rest, depth + 1)
      if v then return head .. v end
    end
    -- line by line first: a line is a sentence, its colours are not
    if find(s, "\n", 1, true) then
      local out, at, hit = {}, 1, false
      while true do
        local a = find(s, "\n", at, true)
        local line = sub(s, at, a and a - 1 or -1)
        if find(line, "%a%a") then
          local t = Look(line, depth + 1)
          if t then line, hit = t, true end
        end
        insert(out, line)
        if not a then break end
        at = a + 1
      end
      return hit and concat(out, "\n") or nil
    end
    return Joined(s, depth) or Pieces(s, depth)
  end
  return List(s, depth) or Joined(s, depth)
end

-- the first error of the translation, for /upsiui check
function TL.Broke(err, s)
  TL.broke = TL.broke or string.sub(tostring(err), 1, 200) .. " <- " .. string.sub(gsub(tostring(s), "|", "||"), 1, 120)
end
function TL.Tr(s)
  if not words or type(s) ~= "string" or names[s] then return s end
  local v = rawget(words, s)
  if v then return v end
  if not find(s, "%a%a") then return s end
  v = memo[s]
  if v or v == false and not Unread(s) then return v or s end
  -- (26 Dec 2026, Лев) a text that cannot be read stays English: an error here went up into whoever was drawing it
  local ok
  ok, v = pcall(Look, s, 0)
  if not ok then TL.Broke(v, s) v = false end
  v = v or false
  if memos >= 2000 then memo, memos = {}, 0 end
  memo[s], memos = v, memos + 1
  return v or s
end
local Tr = TL.Tr

-- the first n letters of a text in the picked language (a Russian letter is two bytes). English: string.sub
function TL.Cut(s, n)
  if not TL.lang then return sub(s, 1, n) end
  s = Tr(s)
  local at, left = 1, n
  while at <= len(s) and left > 0 do
    local _, b = find(s, "^[%z\1-\127\192-\255][\128-\191]*", at)
    at, left = (b or at) + 1, left - 1
  end
  return sub(s, 1, at - 1)
end

-- a player's name is no word to translate
local checked = {}
-- an add-on's name either (modules\addons.lua)
function TL.Keep(s)
  if type(s) == "string" and s ~= "" and words then names[s] = true end
end
-- (a head of its own in front of what a spell does: "Use: ", " (2 Min Cooldown)")
function TL.Mark(m)
  local _, _, a, mid, b = find(m, "^(%s*)(.-)(%s*)$")
  return a .. TL.Tr(mid) .. b
end
function TL.Name(n)
  if type(n) ~= "string" or not words or names[n] or checked[n] then return end
  checked[n] = true
  if rawget(words, n) or not find(n, "%l") or TL.PackName(n) then
    names[n] = true
    memo, memos = {}, 0
    for o, s in pairs(TL.English) do if s == n then pcall(o.SetText, o, n) end end
  end
end
local Names
do
  -- (his guild's name too: "<ERROR>" was shown as "<Ошибка>")
  local function Unit(u)
    if UnitExists(u) and UnitIsPlayer(u) then
      TL.Name((UnitName(u)))
      local g = GetGuildInfo and GetGuildInfo(u)
      if g and g ~= "" then TL.Name(g) TL.Name("<" .. g .. ">") end
    end
  end
  TL.NameUnit = Unit
  Names = function()
  if event == "PLAYER_TARGET_CHANGED" then Unit("target") Unit("targettarget")
  elseif event == "UPDATE_MOUSEOVER_UNIT" then Unit("mouseover")
  -- lists of players: what they show is filled in by the same event, so a name that was taken for a creature's is put right
  elseif event == "FRIENDLIST_UPDATE" then for i = 1, GetNumFriends() or 0 do TL.Name((GetFriendInfo(i))) end
  elseif event == "WHO_LIST_UPDATE" then
    for i = 1, GetNumWhoResults() or 0 do
      local n, g = GetWhoInfo(i)
      TL.Name(n)
      if g and g ~= "" then TL.Name(g) end
    end
  elseif event == "MAIL_INBOX_UPDATE" then
    for i = 1, GetInboxNumItems() or 0 do
      local _, _, n = GetInboxHeaderInfo(i)
      TL.Name(n)
    end
  elseif event == "GUILD_ROSTER_UPDATE" then
    for i = 1, GetNumGuildMembers() or 0 do TL.Name((GetGuildRosterInfo(i))) end
  else
    Unit("player")
    for i = 1, 4 do Unit("party" .. i) end
    for i = 1, GetNumRaidMembers() or 0 do Unit("raid" .. i) end
  end
  end
end

------------------------------------------------------------------ on the screen

local english = {}   -- font string or button -> the English it was given (only while it shows another text)
local shown = {}     -- ... and what it shows instead
TL.English = english -- (for the tests)
------------------------------------------------------------------ whose text it is

-- Only asked while the game's windows or other add-ons are to stay English, and only for a text that has a translation: the
-- file that set it. ours: files of our own that only pass a text on (the chat's hooks)
local PASS = { ["translate.lua"] = 1 }
local HOOKS = { ["chat.lua"] = 1, ["chat-bar.lua"] = 1, ["chat-plus.lua"] = 1, ["chatcopy.lua"] = 1, ["chat-whispers.lua"] = 1, ["client.lua"] = 1 }
local home
local function Whose(chat)
  if type(debugstack) ~= "function" then return "ui" end
  local ok, st = pcall(debugstack, 2, 14, 0)
  if not ok or type(st) ~= "string" then return "ui" end
  if not home then
    local _, _, dir = find(pfUI_DIR or "", "([^\\/]+)[\\/]*$")
    home = lower(dir or "UpsiUI") .. "\\"
  end
  local seen
  for line in string.gfind(st, "[^\n]+") do
    line = lower(line)
    local _, _, path, file = find(line, "^(.-([%w_%-%.]+%.[lx][um][al])):")
    if path and not PASS[file] then
      if find(path, home, 1, true) then
        if not (chat and HOOKS[file]) then return "ui" end
        seen = true
      elseif find(path, "framexml", 1, true) or find(path, "blizzard_", 1, true) then return "game"
      else return "addons" end
    end
  end
  return seen and "ui" or "game"
end
TL.Whose = Whose
-- a text of the game's while its windows stay English: the names, spells and quests in it still go their own way
local function OnlyNames(s)
  return TL.PackName(s) or TL.PackText(s) or TL.Does(s) or s
end
local owner = setmetatable({}, { __mode = "k" })
local function May(who, s, v)
  if not off[who] then return v end
  if who == "game" then return OnlyNames(s) end
  return s
end

local bad, good, letters
local rawSetFont, rawGetFont

-- a font without the language's letters: the text is drawn in one that has them
local function FitFont(fs, text)
  if not letters or not text or not rawGetFont or not find(text, letters) then return end
  local ok, path, size, flags = pcall(rawGetFont, fs)
  if not ok or not path then return end
  local _, _, name = find(lower(path), "([^\\/]+)%.%a+$")
  if name and bad[name] then pcall(rawSetFont, fs, good, size, flags or "") end
end

-- (25 Dec 2026, "wtf": in game nothing was translated) In this client EVERY widget has the same metatable, and its __index is
-- a C function (WoW.exe 0x7039E0, 0x7020B0: widget, method name -> method), no table of methods. So that one function is
-- changed for ours: it asks the game's, and answers with ours where kinds[<type>] holds one. Never write into an "__index table".
local WATCH = {}         -- method names we have for some kind of widget: only those cost more than a look
local kinds = {}         -- "FontString" -> { SetText = ours, ... }; what it does not hold is the game's
local kindOf = setmetatable({}, { __mode = "k" })
local meta, rawIndex, hooked
local function Kind(obj)
  local k = kindOf[obj]
  if not k then
    local f = rawIndex(obj, "GetObjectType")
    k = f and f(obj) or "?"
    kindOf[obj] = k
  end
  return k
end
local function Lookup(self, key)
  local m = rawIndex(self, key)
  if m and WATCH[key] then
    local t = kinds[Kind(self)]
    return t and rawget(t, key) or m
  end
  return m
end
local function Hook()
  if meta then return hooked end
  meta = getmetatable(CreateFrame("Frame"))
  rawIndex = meta and meta.__index
  if type(rawIndex) ~= "function" then meta = {} return end
  meta.__index = Lookup
  hooked = true
  return true
end
-- the game's own again (English players)
local function Unhook()
  if hooked and meta.__index == Lookup then meta.__index = rawIndex end
  hooked = nil
  kindOf = setmetatable({}, { __mode = "k" })
end
-- the methods of obj's kind: reading gives ours or the game's, writing makes one ours
local function Index_(obj)
  if type(obj) ~= "table" or not Hook() then return end
  local k = Kind(obj)
  if not kinds[k] then
    kinds[k] = setmetatable({}, { __index = function(_, key) return rawIndex(obj, key) end,
      __newindex = function(t, key, v) rawset(t, key, v) WATCH[key] = true end })
  end
  return kinds[k]
end

local function WrapText(idx, isFont)
  if not idx or type(idx.SetText) ~= "function" or idx.octoSetText then return end
  local set, get = idx.octoRawSetText or idx.SetText, idx.GetText
  idx.octoSetText = set
  idx.SetText = function(self, s, a, b, c, d, e)
    local v = s
    if type(s) == "string" then
      v = Tr(s)
      if limited and v ~= s then
        if not owner[self] then owner[self] = Whose() end
        v = May(owner[self], s, v)
      end
      if v ~= s then english[self], shown[self] = s, v
      elseif english[self] then english[self], shown[self] = nil, nil end
      if TL.missed and v == s then TL.missed[self] = s end
    elseif english[self] then
      english[self], shown[self] = nil, nil
    end
    set(self, v, a, b, c, d, e)
    if isFont and v ~= s then FitFont(self, v) end
  end
  if type(get) == "function" then
    idx.octoGetText = get
    idx.GetText = function(self)
      local v = get(self)
      if v and shown[self] == v then return english[self] end
      return v
    end
  end
end

-- the texts drawn before the language was known (the add-on's own files, while they load): written down from the first
-- file on, put right by Start. For English players the list is dropped and the setters are the game's own again.
local early, probes = {}, {}
local function Record(kind)
  local ok, obj = pcall(function()
    if kind == "FontString" then return CreateFrame("Frame"):CreateFontString(nil, "ARTWORK") end
    return CreateFrame(kind)
  end)
  local idx = ok and Index_(obj)
  if not idx or type(idx.SetText) ~= "function" or idx.octoRawSetText then return end
  local set = idx.SetText
  idx.octoRawSetText = set
  idx.SetText = function(self, s, a, b, c, d, e)
    if early then
      if type(s) == "string" and find(s, "%a%a") then early[self] = s end
    else
      -- (who took this setter while the files loaded - W.Font puts its own on every text - still has it)
      local now = rawget(idx, "SetText")
      if now then return now(self, s, a, b, c, d, e) end
    end
    return set(self, s, a, b, c, d, e)
  end
  insert(probes, { idx, set, kind })
end
Record("FontString")
Record("Button")
Record("CheckButton")

-- a tooltip the game filled itself (an item, a spell, a unit): its lines, once it is there
local TIPS = { "GameTooltip", "ItemRefTooltip", "ShoppingTooltip1", "ShoppingTooltip2", "WorldMapTooltip" }
local own = {}
local kept = {}          -- a line that stays English -> its text (another call's lines are not asked again)
function TL.Tip(tip, who, fresh)
  local name = own[tip]
  local n = name and tip.NumLines and tip:NumLines()
  if type(n) ~= "number" then return end
  local changed
  for i = 1, n do
    for _, side in ipairs({ "TextLeft", "TextRight" }) do
      local fs = getglobal(name .. side .. i)
      local idx = fs and Index_(fs)
      if idx and idx.octoGetText then
        local s = idx.octoGetText(fs)
        if fresh then kept[fs] = nil end
        if s and s ~= "" and shown[fs] ~= s and kept[fs] ~= s then
          local v = Tr(s)
          if limited and v ~= s then
            who = who or Whose()
            v = May(who, s, v)
            if v == s then kept[fs] = s end
          end
          if v ~= s then
            english[fs], shown[fs] = s, v
            idx.octoSetText(fs, v)
            changed = true
          end
        end
      end
    end
  end
  return changed
end

local SETTERS = { "SetBagItem", "SetInventoryItem", "SetHyperlink", "SetAction", "SetSpell", "SetTalent", "SetUnitBuff",
  "SetUnitDebuff", "SetPlayerBuff", "SetLootItem", "SetLootRollItem", "SetMerchantItem", "SetQuestItem", "SetQuestLogItem",
  "SetTradePlayerItem", "SetTradeTargetItem", "SetTradeSkillItem", "SetCraftItem", "SetCraftSpell", "SetTrainerService",
  "SetAuctionItem", "SetAuctionSellItem", "SetInboxItem", "SetSendMailItem", "SetShapeshift", "SetPetAction", "SetUnit",
  "SetTracking", "SetBuybackItem", "SetQuestRewardSpell", "SetQuestLogRewardSpell", "SetAuctionCompareItem",
  "SetMerchantCompareItem", "SetHyperlinkCompareItem" }

local ITEMS = {}
for m in string.gfind("SetBagItem SetInventoryItem SetHyperlink SetLootItem SetLootRollItem SetMerchantItem SetQuestItem SetQuestLogItem "
  .. "SetTradePlayerItem SetTradeTargetItem SetTradeSkillItem SetCraftItem SetAuctionItem SetAuctionSellItem SetInboxItem "
  .. "SetSendMailItem SetBuybackItem", "%S+") do ITEMS[m] = true end
local rawAddLine

-- an item's English name, small and grey under the lines: the auction house and other players only know that one
local function EnglishName(tip)
  if not pack or not TL.showenglish or not rawAddLine then return end
  local s = english[getglobal(own[tip] .. "TextLeft1")]
  if s and TL.PackName(s) then rawAddLine(tip, s, .55, .55, .55) return true end
end

local function WrapTips()
  for _, name in ipairs(TIPS) do
    local tip = getglobal(name)
    if tip and tip.GetObjectType then own[tip] = name end
  end
  local idx = GameTooltip and Index_(GameTooltip)
  if not idx or idx.octoTips then return end
  idx.octoTips = true
  for _, m in ipairs({ "SetText", "AddLine" }) do
    local raw, fresh = idx[m], m == "SetText"
    if m == "AddLine" then rawAddLine = raw end
    if type(raw) == "function" then
      idx[m] = function(self, s, a, b, c, d, e)
        raw(self, s, a, b, c, d, e)
        if own[self] then TL.Tip(self, nil, fresh) end
      end
    end
  end
  local dbl = idx.AddDoubleLine
  if type(dbl) == "function" then
    idx.AddDoubleLine = function(self, l, r, a, b, c, d, e, f, g)
      dbl(self, l, r, a, b, c, d, e, f, g)
      if own[self] then TL.Tip(self) end
    end
  end
  for _, m in ipairs(SETTERS) do
    local raw, method = idx[m], m
    if type(raw) == "function" then
      idx[m] = function(self, a, b, c, d, e)
        local r1, r2, r3, r4 = raw(self, a, b, c, d, e)
        if own[self] and TL.Tip(self, "game", true) then
          if ITEMS[method] then EnglishName(self) end
          if self:IsShown() then self:Show() end
        end
        return r1, r2, r3, r4
      end
    end
  end
  -- what the mouse points at in the world: the game fills it without a call
  local f = CreateFrame("Frame", nil, GameTooltip)
  f:RegisterEvent("UPDATE_MOUSEOVER_UNIT")
  local function Now()
    -- (who it is comes first: his name and guild are no words)
    if TL.NameUnit then TL.NameUnit("mouseover") end
    if TL.Tip(GameTooltip, "game", event == "UPDATE_MOUSEOVER_UNIT") and GameTooltip:IsShown() then GameTooltip:Show() end
  end
  f:SetScript("OnEvent", Now)
  f:SetScript("OnShow", Now)
end

------------------------------------------------------------------ chat, red errors

-- what players and creatures say stays as they said it; the game's and the add-ons' own lines are translated
-- Links show the item's, spell's or quest's name in the language; clicked, they carry the English one again (TL.Back):
-- shift-clicked into a line the server refuses a link whose name is not its own.
local LINKS = { item = 1, spell = 1, enchant = 1, quest = 1 }
local rev, revs = {}, 0
local function Links(s)
  if not pack or not find(s, "|H", 1, true) then return s end
  return (gsub(s, "|H((%a+):[^|]*)|h%[([^%]]+)%]|h", function(link, kind, name)
    local v = LINKS[kind] and TL.PackName(name)
    if not v then return "|H" .. link .. "|h[" .. name .. "]|h" end
    if revs > 1000 then rev, revs = {}, 0 end
    if not rev[link] then revs = revs + 1 end
    rev[link] = name
    return "|H" .. link .. "|h[" .. v .. "]|h"
  end))
end
function TL.Back(link, text)
  local name = link and rev[link]
  if not name or type(text) ~= "string" then return text end
  return (gsub(text, "%[[^%]]+%]", function() return "[" .. name .. "]" end))
end

-- what a creature says, with its name in front or in it
local function Says(s)
  local a, who = getglobal("arg1"), getglobal("arg2")
  if type(a) ~= "string" or a == "" then return end
  local v = TL.PackText(a)
  local name = type(who) == "string" and who ~= "" and TL.PackName(who)
  if not v and not name then return end
  local function Put(t, old, new)
    local x, y = find(t, old, 1, true)
    if x then return sub(t, 1, x - 1) .. new .. sub(t, y + 1) end
    return t
  end
  if v then
    local said = a
    if find(a, "%s", 1, true) and who then
      local x, y = find(a, "%s", 1, true)
      said = sub(a, 1, x - 1) .. who .. sub(a, y + 1)
      x, y = find(v, "%s", 1, true)
      if x then v = sub(v, 1, x - 1) .. (name or who) .. sub(v, y + 1) end
    end
    if find(s, said, 1, true) then
      s = Put(s, said, "\1")
      if name then s = Put(s, who, name) end
      return Put(s, "\1", v)
    end
  end
  return name and Put(s, who, name) or nil
end

function TL.Line(s)
  if type(s) ~= "string" or not find(s, "%a%a") then return s end
  local _, _, who = find(s, "|Hplayer:([^|:]+)")
  if who then TL.Name(who) end
  if find(s, "|Hplayer:[^|]*|h.-|h[^:]*:") then return Links(s) end
  local e = getglobal("event")
  if pack and type(e) == "string" and (sub(e, 1, 16) == "CHAT_MSG_MONSTER" or e == "CHAT_MSG_RAID_BOSS_EMOTE") then
    local v = Says(s)
    if v then return v end
  end
  local v = Tr(s)
  if limited and v ~= s then v = May(Whose(true), s, v) end
  return Links(v)
end
local function WrapLines(frame)
  if not frame or frame.octoLines or type(frame.AddMessage) ~= "function" then return end
  frame.octoLines = frame.AddMessage
  frame.AddMessage = function(self, s, a, b, c, d, e)
    -- (a line that cannot be translated is still a line: shown as it came)
    local ok, v = pcall(TL.Line, s)
    if not ok then TL.Broke(v, s) v = s end
    return self:octoLines(v, a, b, c, d, e)
  end
end

-- texts the game's own Lua puts together itself (chat lines, "5 Min 3 Sec"): only ever shown, nothing reads them back.
-- (Before modules\chat.lua, which has shorter ones of its own.)
local GLOBALS = "CHAT_AFK_GET CHAT_BATTLEGROUND_GET CHAT_BATTLEGROUND_LEADER_GET CHAT_DND_GET CHAT_GUILD_GET CHAT_HARDCORE_GET "
  .. "CHAT_MONSTER_SAY_GET CHAT_MONSTER_WHISPER_GET CHAT_MONSTER_YELL_GET CHAT_OFFICER_GET CHAT_PARTY_GET CHAT_RAID_GET "
  .. "CHAT_RAID_LEADER_GET CHAT_RAID_WARNING_GET CHAT_SAY_GET CHAT_WHISPER_GET CHAT_WHISPER_INFORM_GET CHAT_YELL_GET "
  .. "DAYS_ABBR DAYS_ABBR_P1 HOURS_ABBR HOURS_ABBR_P1 MINUTES_ABBR MINUTES_ABBR_P1 SECONDS_ABBR SECONDS_ABBR_P1 "
  .. "DAY_ONELETTER_ABBR HOUR_ONELETTER_ABBR MINUTE_ONELETTER_ABBR SECOND_ONELETTER_ABBR"
local function Globals()
  for name in string.gfind(GLOBALS, "%S+") do
    local s = getglobal(name)
    local v = type(s) == "string" and rawget(words, s)
    -- the same holes in the same places, or the game's format() stops
    if v and not find(v, "%$") and gsub(v, "[^%%]", "") == gsub(s, "[^%%]", "") then setglobal(name, v) end
  end
end

------------------------------------------------------------------ the game's own windows

-- TL.game (env\game_names.lua): the names of the game's texts and buttons, "" = the client's own files, else the add-on
-- that brings them (Blizzard_TalentUI ...). The game wrote them before we were there.
function TL.GameTexts(addon)
  if off.game then return end
  local src = TL.game and TL.game[addon]
  if not src then return end
  TL.game[addon] = nil
  local n = 0
  for name in string.gfind(src, "%S+") do
    local o = getglobal(name)
    if type(o) == "table" and type(o.GetText) == "function" and type(o.SetText) == "function" then
      local ok, s = pcall(o.GetText, o)
      if ok and type(s) == "string" and find(s, "%a%a") and Tr(s) ~= s then
        o:SetText(s)
        n = n + 1
        if find(name, "Tab%d+$") and PanelTemplates_TabResize then pcall(PanelTemplates_TabResize, 0, o) end
      end
    end
  end
  return n
end

-- the Escape menu: its title has no name, and other add-ons put buttons in (ClassicAPI's "AddOn Options")
local function Menu()
  for _, list in ipairs({ { GameMenuFrame:GetRegions() }, { GameMenuFrame:GetChildren() } }) do
    for _, o in ipairs(list) do
      local kind = o:GetObjectType()
      if kind == "FontString" or kind == "Button" then
        local s = o:GetText()
        if type(s) == "string" and find(s, "%a%a") and Tr(s) ~= s then o:SetText(s) end
      end
    end
  end
end

-- the names of things: an add-on of their own, read once everything else is there (and again when the switch is turned on)
function TL.LoadPack()
  local g = pfUI_config and pfUI_config.global or {}
  TL.showenglish = g.langenglish == "1" or nil
  if not TL.lang then return end
  -- (normally read in Start. A client that refuses it that early: now, and what was drawn since is put right)
  local name = "UpsiUI_" .. TL.lang
  local missed = TL.missed
  TL.missed = nil
  local had = TL.Load(name)
  Drop()
  if Missing() and not had then
    TL.Words(words)
    for o, s in pairs(missed or {}) do if Tr(s) ~= s then pcall(o.SetText, o, s) end end
    TL.GameTexts("")
  end
  TL.into = nil
  memo, memos, checked = {}, 0, {}
end
-- the language's words that came after UpsiUI's own files (words.lua in that add-on)
function TL.AddWords(lang, more)
  if lang ~= TL.lang or not TL.into then return end
  for en, v in pairs(more) do
    local h = rawget(TL.into, en)
    if h == nil or h == en then TL.into[en] = v end
  end
end

-- a clicked link carries its English name again (once more from modules\questing.lua, when UpsiQuest is switched off)
function TL.WrapRef()
  if type(SetItemRef) ~= "function" then return end
  local ref = SetItemRef
  setglobal("SetItemRef", function(link, text, button) return ref(link, TL.Back(link, text), button) end)
end

-- the language is known (pfUI.lua GetEnvironment, before the first module starts): its add-on is read. English = nothing
function TL.Start(lang)
  if TL.started then return end
  TL.started = true
  local list = early
  early = nil
  -- the game's own setters again
  for _, p in ipairs(probes) do rawset(p[1], "SetText", nil) end
  local quest = TL.quest and TL.quest[lang]
  TL.quest = nil
  if not pfUI.LANGS[lang] then
    Unhook()
    -- (a client in another language that plays UpsiUI in English still needs its own words)
    if client and not TL.Load("UpsiUI_Client") then
      local late = CreateFrame("Frame")
      late:RegisterEvent("PLAYER_LOGIN")
      late:SetScript("OnEvent", function() Wants(client) end)
    end
    -- (25 Dec 2026, user: "anyone who isn't translating anything runs nothing extra ... memory and fps") nothing here is
    -- needed in English: all of it goes, but for the few small things other files call
    local keep = { Lower = TL.Lower, Upper = TL.Upper, Load = TL.Load, Cut = function(s, n) return string.sub(s, 1, n) end,
      Tr = function(s) return s end, started = true }
    for k in pairs(TL) do TL[k] = nil end
    for k, v in pairs(keep) do TL[k] = v end
    return
  end
  -- the language's own add-on: its words, all the names and spells
  local t = pfUI_translation[lang] or {}
  pfUI_translation[lang], pfUI.langpick = t, lang
  TL.lang, TL.into = lang, t
  TL.UNITS = TL.UNITWORDS[lang]
  TL.missed = {}
  TL.Choose()
  if TL.Load("UpsiUI_" .. lang) then TL.missed = nil end
  Drop()
  -- UpsiQuest's words (pfquest\locales.lua); UpsiUI's own go first
  local make = quest and loadstring("return {" .. quest .. "}")
  if make then for en, v in pairs(make()) do if rawget(t, en) == nil then t[en] = v end end end
  TL.Words(t)
  if not hooked then (DEFAULT_CHAT_FRAME or ChatFrame1):AddMessage("|cff33b3ffUpsi|cffffffffUI|r: the texts cannot be translated on this client. Please tell us which one you use.") end
  local f = TL.FONTS[lang]
  if f then
    letters, bad, good = f.letters, {}, pfUI_DIR .. f.font
    for n in string.gfind(f.without, "%S+") do bad[(gsub(n, "%+", " "))] = true end
  end
  for _, p in ipairs(probes) do
    local idx = p[1]
    if p[3] == "FontString" then
      rawSetFont, rawGetFont = idx.SetFont, idx.GetFont
      if letters and type(rawSetFont) == "function" then
        idx.SetFont = function(self, a, b, c)
          local r = rawSetFont(self, a, b, c)
          if shown[self] then FitFont(self, shown[self]) end
          return r
        end
      end
    end
    WrapText(idx, p[3] == "FontString")
  end
  if not off.game then Globals() end
  local who = CreateFrame("Frame")
  for _, e in ipairs({ "PLAYER_ENTERING_WORLD", "PLAYER_TARGET_CHANGED", "UPDATE_MOUSEOVER_UNIT", "PARTY_MEMBERS_CHANGED",
    "RAID_ROSTER_UPDATE", "GUILD_ROSTER_UPDATE", "FRIENDLIST_UPDATE", "WHO_LIST_UPDATE", "MAIL_INBOX_UPDATE" }) do who:RegisterEvent(e) end
  who:SetScript("OnEvent", Names)
  WrapTips()
  for i = 1, NUM_CHAT_WINDOWS or 7 do WrapLines(getglobal("ChatFrame" .. i)) end
  WrapLines(UIErrorsFrame)
  WrapLines(getglobal("RaidWarningFrame"))
  WrapLines(getglobal("RaidBossEmoteFrame"))
  TL.WrapRef()
  for o, s in pairs(list) do if Tr(s) ~= s then pcall(o.SetText, o, s) end end
  TL.GameTexts("")
  if GameMenuFrame and not off.game then
    local on = CreateFrame("Frame", nil, GameMenuFrame)
    on:SetScript("OnShow", function() pcall(Menu) end)
    pcall(Menu)
  end
  local late = CreateFrame("Frame")
  late:RegisterEvent("ADDON_LOADED")
  late:RegisterEvent("PLAYER_LOGIN")
  late:SetScript("OnEvent", function()
    if event == "PLAYER_LOGIN" then TL.LoadPack() return end
    if TL.game and TL.game[arg1] then TL.GameTexts(arg1) end
  end)
  for name in pairs(TL.game or {}) do if IsAddOnLoaded and IsAddOnLoaded(name) then TL.GameTexts(name) end end
end

-- (its own function for the tests)
function TL.Words(t)
  words, shapes, caps, memo, memos, names = t, nil, nil, {}, 0, {}
end
