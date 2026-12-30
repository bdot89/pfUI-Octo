-- UpsiUI: the chat translator (ondemand\UpsiUI_Translate, 25 Dec 2026). Run by tests\run.lua. The DLL is a stand-in with
-- the real one's letterbox: "translate_async" -> "ok", "poll" -> "id|translation|error" or "".
local ok = octo_ok
local DIR = octo_dir
local function is(got, want, what) ok(got == want, what .. ": got '" .. tostring(got) .. "', want '" .. tostring(want) .. "'") end

-- switched off, UpsiUI carries one page entry: nothing of the translator in the files everybody loads
for _, f in ipairs(Mock.Files(DIR, "pfUI.toc")) do ok(not string.find(f, "ranslate") or string.find(f, "api/translate") or string.find(f, "api\\translate"), "not in the toc: " .. f) end
local carried = 0
for _, f in ipairs({ "modules/chat-options.lua", "modules/chat-plus.lua", "api/config.lua" }) do
  for l in io.lines(DIR .. "/" .. f) do if string.find(l, "chatTranslate") or string.find(l, "UpsiUI_Translate") then carried = carried + 1 end end
end
ok(carried <= 6, "UpsiUI itself carries " .. carried .. " lines of it")

-- who never switched it on: not read at login; who did: read at every login
do
  local real, asked, was = pfUI.lang.Load, {}, pfUI_cache.translate
  pfUI.lang.Load = function(name) table.insert(asked, name) return true end
  pfUI_cache.translate = nil
  pfUI.chatPlus.Translator()
  pfUI_cache.translate = { enable = "0" }
  pfUI.chatPlus.Translator()
  is(table.getn(asked), 0, "off: its files are never read")
  pfUI_cache.translate = { enable = "1" }
  pfUI.chatPlus.Translator()
  is(asked[1], "UpsiUI_Translate", "on: read at login")
  pfUI.lang.Load, pfUI_cache.translate = real, was
  local n = 0
  for l in io.lines(DIR .. "/modules/chat-plus.lua") do if string.find(l, "    P.Translator()", 1, true) then n = n + 1 end end
  is(n, 1, "and login asks")
end
-- the server's own address is in no file players or GitHub get (25 Dec 2026, user: "hide the server address")
do
  local bad = {}
  for _, f in ipairs({ "ondemand/UpsiUI_Translate/translate.lua", "ondemand/UpsiUI_Translate/options.lua", "docs/claude/history.md", "README.md", "CLAUDE.md" }) do
    for l in io.lines(DIR .. "/" .. f) do
      if string.find(l, "sslip%.io") or string.find(l, "https?://%d+[%.%-]%d+[%.%-]%d+") then table.insert(bad, f) end
    end
  end
  is(table.getn(bad), 0, "the server's own address is written nowhere (" .. tostring(bad[1]) .. ")")
end
local T = pfUI.chatTranslate
ok(T, "its page was opened by the run: the add-on is there")
if not T then return end
local realXP, rivalFn, inFight = _G.UnitXP, _G.IsAddOnLoaded, _G.UnitAffectingCombat
local envCombat = rawget(pfUI.env, "UnitAffectingCombat")
ok(not T.on and next(T.ev.events) == nil and not T.tick:IsShown(), "a new character: off, no events, no timer")
ok(pfUI_config.chat.translate == nil, "nothing of it among the settings a layout carries")
is(T.State(), "dll", "without the DLL it says so")

-- the stand-in for the DLL
local box, sent, dead, calls = {}, {}, false, 0
local ANSWER, setup, oldDll = {}, nil, true
_G.UnitXP = function(who, what, a, b, c, d)
  if who ~= "WoWTranslate" then return realXP(who, what, a, b) end
  calls = calls + 1
  if what == "ping" then return "pong" end
  -- (30 Dec 2026: this said "ok" to everything, and the real DLL of that time did not know the command: nobody could translate.
  -- It answers like ~/tools/UpsiTranslate now: a command the DLL lacks is an error, and another address than ours too)
  if what == "configure_custom" and not oldDll then
    if not string.find(a or "", "^https://[%w%-]+%.bdot18989%.workers%.dev/") then return "error|not our translation service" end
    setup = { a, b, c, d }
    return "ok"
  end
  if what == "poll" then return table.remove(box, 1) or "" end
  if what == "translate_async" then
    table.insert(sent, { id = a, text = b, from = c, to = d })
    if dead then table.insert(box, a .. "||rate limited") else table.insert(box, a .. "|" .. (ANSWER[b] or ("<" .. b .. ">")) .. "|") end
    return "ok"
  end
  return "error|unknown command"
end
local S = T.S()
is(T.State(), "off", "with the DLL: off until you switch it on")
ok(calls <= 1 or not T.on, "and it asks nothing")
S.enable = "1"
T.Apply()
ok(not T.on and T.State() == "engine", "a DLL from before our server: it says so and stays off")
oldDll = false
T.Apply()
ok(T.on and T.State() == "on", "switched on")
ok(setup and string.find(setup[1], "^https://") and setup[2] == "", "our own server, no key")
ok(not string.find(T.SERVER, "PENDING"), "the go-between's address is filled in")
local OWN = T.SERVER
ok(T.ev.events.CHAT_MSG_CHANNEL and T.ev.events.CHAT_MSG_SAY and not T.ev.events.CHAT_MSG_GUILD and not T.ev.events.CHAT_MSG_WHISPER,
  "guild chat and whispers are not even heard until you tick them")
ok(not T.tick:IsShown(), "on and quiet: no timer")

-- which language a line is in
for _, c in ipairs({
  { "ищем хила в мк", "en", "ru" }, { "LF хил на SM", "en", "ru" }, { "привет всім, є хто живий?", "en", "uk" }, { "да", "en", "ru" },
  { "LFM UBRS need tank and healer", "en" }, { "hello everyone, who can port me to darnassus", "en" }, { "WTS [Thunderfury] 5g", "en" }, { "lol", "en" },
  { "suche noch einen heiler für die todesminen", "en", "de" }, { "je cherche un groupe pour les mortemines", "en", "fr" },
  { "busco grupo para las minas de la muerte", "en", "es" }, { "求组 死亡矿井", "en", "zh" }, { "파티 구합니다", "en", "ko" }, { "こんにちは", "en", "ja" },
  { "привет, кто на некрополь", "ru" }, { "looking for a healer for deadmines", "ru", "en" }, { "LFM UBRS", "ru" }, { "WTS 5g", "ru" },
  { "gg wp", "ru" }, { "ich suche eine gruppe für ubrs", "ru", "de" }, { "who can help me with this quest", "de", "en" }, { "ich brauche hilfe bei der quest", "de" },
  -- Hungarian: our alphabet, with its own words and letters
  { "keresünk healert a Deadminesba", "en", "hu" }, { "kell egy tank SM-be", "en", "hu" }, { "köszi a csapatot", "en", "hu" }, { "sziasztok, van valaki magyar?", "en", "hu" },
  { "hányas szintű vagy?", "en", "hu" }, { "eladó egy jó kard 5g", "ru", "hu" }, { "LFM UBRS need tank and healer", "hu" }, { "who can help me with this quest", "hu", "en" }, { "can you open a portal to Stormwind", "hu", "en" },
  { "keresünk healert a Deadminesba", "hu" }, { "köszi", "hu" }, { "ищем хила в мк", "hu", "ru" }, { "ich brauche hilfe für das quest", "en", "de" }, { "is it ok if I bring a friend", "en" },
  { "no", "en" }, { "la la la", "en" }, { "Ragnaros is up", "en" }, { "need more dps for BRD", "en" }, { "5", "ru" }, { "", "en" },
  { "|cff0070dd|Hitem:18832:0:0:0|h[Brutality Blade]|h|r", "ru" },
}) do
  local got = T.Detect(c[1], c[2])
  if got == c[2] then got = nil end -- (your own language: left alone, like one it cannot tell)
  is(got, c[3], "'" .. c[1] .. "' read by " .. c[2]) end
-- (30 Dec 2026, Apollyx, whispers) everyday Hungarian, and one known word is enough from somebody who wrote Hungarian before
for _, c in ipairs({ { "hello meg tudod érteni?", "hu", "hu" }, { "meg ám", "hu", "hu" }, { "nem értem", "hu", "hu" }, { "jol vagy?", "hu", "hu" }, { "persze", nil, "hu" }, { "ok köszi", nil, "hu" },
  { "csapassuk gyorsan", "hu", "hu" }, { "zsir volt", "hu", "hu" }, { "ich brauche hilfe", "de", "de" }, { "huzzuk mar", nil, "hu" }, { "megy a kanyarba", "hu", "hu" },
  { "nice one bro", nil, nil }, { "thanks for the run", nil, nil }, { "lol", nil, nil }, { "LFM UBRS", nil, nil }, { "the canyon energy strategy", nil, nil },
  { "sadly yes", nil, nil }, { "most people know", nil, nil }, { "end of the world coming and people still working", nil, nil }, { "hello", nil, nil } }) do
  local got, hinted = T.Detect(c[1], "en"), T.Detect(c[1], "en", "hu")
  is(got, c[2], "whisper: " .. c[1])
  is(hinted, c[3], "whisper from a Hungarian: " .. c[1])
end
S.latin = "0"
is(T.Detect("suche noch einen heiler für die todesminen", "en"), nil, "your own alphabet switched off")
is(T.Detect("ищем хила", "en"), "ru", "another alphabet still")
S.latin = "1"

-- links go out as addresses and come back whole; shorthand in full words
local link = "|cff0070dd|Hitem:18832:0:0:0|h[Brutality Blade]|h|r"
is(T.Pack("ищем хил " .. link .. " лс", "ru"), "ищем хил http://ph.wt/1 лс", "our server knows the shorthand itself")
T.SERVER = "" -- Google, which does not
local packed, links = T.Pack("продам " .. link .. " хил пишите в лс", "ru")
is(packed, "продам http://ph.wt/1 лекарь пишите в личные сообщения", "a link travels as an address, shorthand in full")
is(T.Unpack("selling http://ph.wt/1 write me", links), "selling " .. link .. " write me", "and is a link again")
is(T.Unpack("selling Http: //ph.wt/ 1 now", links), "selling " .. link .. " now", "even when the engine bent it")
is(T.Unpack("selling now", links), "selling now " .. link, "or lost it")
T.SERVER = OWN
ok(not string.find((T.Pack("a|b\nc", "en")), "[|\n]"), "nothing that breaks the letterbox goes out")

-- the clock, for the translator only
local clock, realTime = GetTime(), _G.GetTime
local envTime = rawget(pfUI.env, "GetTime")
_G.GetTime = function() return clock end
if envTime ~= nil then pfUI.env.GetTime = _G.GetTime end
-- (only the translator hears it, and only what it asked for)
local function Fire(e, a, b, c, d, f, g, h, i, j)
  if not T.ev.events[e] then return end
  local o = { this, event, arg1, arg2, arg3, arg7, arg8, arg9 }
  _G.this, _G.event, _G.arg1, _G.arg2, _G.arg3, _G.arg7, _G.arg8, _G.arg9 = T.ev, e, a, b, c, h, i, j
  T.ev.scripts.OnEvent()
  _G.this, _G.event, _G.arg1, _G.arg2, _G.arg3, _G.arg7, _G.arg8, _G.arg9 = o[1], o[2], o[3], o[4], o[5], o[6], o[7], o[8]
end
local function Tick(sec, dt)
  local stop = clock + sec
  while clock < stop do
    clock = clock + (dt or .05)
    if T.tick:IsShown() then Mock.Run(T.tick, "OnUpdate", dt or .05) end
  end
end
-- a line in chat
local lines = {}
local cf, cf2 = ChatFrame1, ChatFrame2
local keep = { cf.AddMessage, cf.channelList, cf.zoneChannelList, cf.messageTypeList, cf2 and cf2.AddMessage, rawget(_G, "ChatTypeGroup"), rawget(_G, "GetNumLaguages"), rawget(_G, "GetLanguageByIndex") }
cf.AddMessage = function(self, text, r, g, b) table.insert(lines, text) end
cf.channelList, cf.zoneChannelList, cf.messageTypeList = { "World" }, { 0 }, { "SAY", "PARTY" }
_G.ChatTypeGroup = { SAY = { "CHAT_MSG_SAY" }, PARTY = { "CHAT_MSG_PARTY" }, GUILD = { "CHAT_MSG_GUILD", "CHAT_MSG_OFFICER" } }
_G.GetNumLaguages = function() return 1 end
_G.GetLanguageByIndex = function() return "Common" end
local fight = false
_G.UnitAffectingCombat = function() return fight end
if envCombat ~= nil then pfUI.env.UnitAffectingCombat = _G.UnitAffectingCombat end
local function Chan(text, who) Fire("CHAT_MSG_CHANNEL", text, who or "Lev", "", "4. World", nil, nil, 0, 4, "World") end
ANSWER["ищем хил в Мёртвые копи"] = "looking for a healer in the Deadmines"
sent, lines = {}, {}
Chan("LFM Deadmines need healer")
ok(table.getn(sent) == 0 and not T.tick:IsShown(), "a line in your own language: nothing asked, no timer")
Chan("ищем хил в Мёртвые копи")
ok(T.tick:IsShown(), "another language: on its way")
Tick(1)
is(table.getn(lines), 1, "one line in the window that shows the channel")
ok(lines[1] and string.find(lines[1], "RU", 1, true) and string.find(lines[1], "|Hplayer:Lev|h[Lev]|h: looking for a healer in the Deadmines", 1, true), "who and what: " .. tostring(lines[1]))
ok(sent[1].from == "ru" and sent[1].to == "en", "from Russian to English")
ok(not T.tick:IsShown(), "and the timer is asleep again")
local n = table.getn(sent)
Chan("ищем хил в Мёртвые копи", "Oleg")
ok(table.getn(sent) == n and table.getn(lines) == 2, "said again: from memory, not asked again")
Chan("suche noch einen heiler für die todesminen")
Tick(1)
ok(table.getn(sent) == n and T.State() == "on" and T.fails == 0, "a language our server does not have: not sent, and no failure")
Chan("ищем хил в Мёртвые копи", (UnitName("player")))
is(table.getn(lines), 2, "your own lines are left alone")
Fire("CHAT_MSG_GUILD", "всем привет сегодня рейд", "Lev", "")
Fire("CHAT_MSG_WHISPER", "привет как дела", "Lev", "")
Tick(1)
ok(table.getn(sent) == n, "guild chat and whispers do not leave the PC")
Fire("CHAT_MSG_SAY", "ко мне все сюда", "Grom", "Orcish")
Tick(1)
is(table.getn(sent), n, "a tongue you do not speak is only noises")
fight = true
Chan("нужен танк на онью срочно")
Tick(1)
is(table.getn(sent), n, "public chat waits for the end of the fight")
Fire("CHAT_MSG_PARTY", "бегите к выходу", "Lev", "Common")
Tick(1)
is(table.getn(sent), n + 1, "party chat does not")
fight = false
local hid = pfUI_config.chat.plus.hide
pfUI_config.chat.plus.hide = "gold"
Chan("продаю золото быстро GOLD дешево")
Tick(1)
is(table.getn(sent), n + 1, "a line with one of your hidden words stays hidden")
pfUI_config.chat.plus.hide = hid

-- a flood: at most T.PERMINUTE a minute, the memory stays small
sent = {}
Tick(61, 1)
for i = 1, 300 do Chan("привет всем номер " .. i) if math.mod(i, 5) == 0 then Tick(.4) end end
Tick(3)
ok(table.getn(sent) <= T.PERMINUTE * 2 and table.getn(sent) > 5, "300 lines in half a minute: " .. table.getn(sent) .. " asked")
ok(not T.tick:IsShown(), "nothing left waiting")

-- the service says no: it rests, says so once, and tries again later
Tick(61, 1)
dead, sent, lines = true, {}, {}
local said = {}
Chan("проверка связи номер один")
Tick(1)
is(T.State(), "resting", "refused: it rests")
local told = 0
for _, l in ipairs(lines) do if string.find(l, "does not answer") then told = told + 1 end end
is(told, 1, "and says so once")
n = table.getn(sent)
for i = 1, 20 do Chan("ещё одна строка " .. i) end
Tick(2)
is(table.getn(sent), n, "nothing is asked while it rests")
dead = false
Tick(70, 1)
Chan("снова тут всем привет")
Tick(1)
ok(table.getn(sent) == n + 1 and T.State() == "on", "after the rest it goes on")

-- made-up players in your own window
sent, lines = {}, {}
local outside = rawget(_G, "SendChatMessage")
local wrote = 0
_G.SendChatMessage = function() wrote = wrote + 1 end
T.Test()
T.Test()
Tick(6)
is(table.getn(lines), 18, "nine test lines, Russian, Chinese and Hungarian, and their translations")
ok(string.find(lines[1] or "", "[Test]", 1, true) and string.find(lines[2] or "", "RU", 1, true), "marked as a test: " .. tostring(lines[2]))
ok(string.find(lines[8] or "", "ZH", 1, true), "then Chinese: " .. tostring(lines[8]))
ok(string.find(lines[4] or "", "|Hitem:6948", 1, true), "the link is whole in the translation too: " .. tostring(lines[4]))
ok(wrote == 0 and not T.testing and not T.tick:IsShown(), "nobody else hears them, nothing left running")
_G.SendChatMessage = outside

-- what you write: turned in the box, never sent by itself
local eb = ChatFrameEditBox
local was = { eb.GetText, eb.SetText, eb.IsVisible, eb.chatType, eb.tellTarget, rawget(_G, "SendChatMessage") }
local typed, out = "", 0
eb.GetText = function() return typed end
eb.SetText = function(_, s) typed = s end
eb.IsVisible = function() return 1 end
_G.SendChatMessage = function() out = out + 1 end
ok(T.chatButton and T.chatButton:IsShown(), "the button at the typing box")
eb.chatType, eb.tellTarget = "WHISPER", "Pierre"
T.heard.Pierre = "fr"
is(T.Target("WHISPER", "Pierre"), "ru", "a language our server does not have: not offered")
T.SERVER = ""
is(T.Target("WHISPER", "Pierre"), "fr", "the language he wrote in")
T.SERVER = OWN
is(T.Target("PARTY"), "ru", "nothing heard: English readers write Russian, everybody else English")
T.heard.Pierre = "ru"
ANSWER["hello friend " .. "http://ph.wt/1"] = "привет друг http://ph.wt/1"
typed = "hello friend " .. link
T.Swap(eb, "ru")
Tick(1)
is(typed, "привет друг " .. link, "your line in his language, the link whole")
T.Swap(eb, "ru")
is(typed, "hello friend " .. link, "again: your own words")
typed = "/dance"
n = table.getn(sent)
T.Swap(eb, "ru")
is(table.getn(sent), n, "a command is not translated")
typed = "hello again my friend"
T.Swap(eb, "ru")
typed = "hello again my friend and"
Tick(1)
is(typed, "hello again my friend and", "typed on meanwhile: hands off")
typed = "a very long line"
ANSWER["a very long line"] = string.rep("да", 90)
T.Swap(eb, "ru")
Tick(1)
is(typed, "a very long line", "too long for one message: your text stays")
is(out, 0, "nothing was sent by itself")

-- Chinese: seen by the server's list, and its letters shown
sent = {}
Chan("黑石塔上层来个坦克，密我")
Tick(1)
ok(sent[1] and sent[1].from == "zh" and sent[1].to == "en" and sent[1].text == "黑石塔上层来个坦克，密我", "Chinese goes out as it was written")
local offers = {}
for _, l in ipairs(T.Offers()) do table.insert(offers, l[1]) end
is(table.concat(offers, " "), "en ru hu zh", "only languages the server has can be picked")
local function Fonty(o, file)
  local f = { file, 13, "OUTLINE" }
  local was = { o.GetFont, o.SetFont }
  o.GetFont = function() return f[1], f[2], f[3] end
  o.SetFont = function(_, a, b, c) f = { a, b, c } return 1 end
  return function() return f[1], f[2], f[3] end, function() o.GetFont, o.SetFont = was[1], was[2] end
end
local boxFont, boxBack = Fonty(eb, "own.ttf")
local cfFont, cfBack = Fonty(cf, "own.ttf")
typed = "hello friend"
T.Swap(eb, "ru")
Tick(1)
is(boxFont(), "own.ttf", "Russian: the typing box keeps its font")
typed = "hello friend"
T.Swap(eb, "zh")
Tick(1)
is(boxFont(), T.FONT, "turned into Chinese: a font that has the letters")
T.Swap(eb, "zh")
is(typed .. " " .. boxFont(), "hello friend own.ttf", "your own words, your own font")
is(cfFont(), "own.ttf", "chat windows keep theirs unless you tick it")
S.asian = "1"
T.Apply()
local a, b, c = cfFont()
is(a .. b .. c, T.FONT .. "13OUTLINE", "ticked: the game's font, same size and outline")
T.Apply()
S.asian = "0"
T.Apply()
is(cfFont() .. " " .. boxFont(), "own.ttf own.ttf", "unticked: as it was")
S.asian = "1"
T.Apply()
S.enable = "0"
T.Apply()
is(cfFont(), "own.ttf", "translator off: as it was")
S.enable, S.asian = "1", "0"
T.Apply()
boxBack()
cfBack()

-- another alphabet for the reader: UpsiUI in Russian
S.lang = "ru"
sent = {}
Chan("looking for a tank for scarlet monastery")
Tick(1)
ok(sent[1] and sent[1].from == "en" and sent[1].to == "ru", "a Russian reader gets English in Russian")
S.lang = ""

-- the DLL's own add-on takes the same answers: we stand back
_G.IsAddOnLoaded = function(name) if name == "WoWTranslate" then return 1 end return rivalFn and rivalFn(name) end
local envLoaded = rawget(pfUI.env, "IsAddOnLoaded")
if envLoaded ~= nil then pfUI.env.IsAddOnLoaded = _G.IsAddOnLoaded end
local offed, disable, changed = nil, rawget(_G, "DisableAddOn"), pfUI.gui.settingChanged
_G.DisableAddOn = function(name) offed = name end
pfUI.gui.settingChanged = nil
T.Apply()
ok(not T.on and T.State() == "rival" and next(T.ev.events) == nil, "the WoWTranslate add-on is on: ours stands back")
ok(offed == "WoWTranslate" and pfUI.gui.settingChanged, "and that add-on is switched off for you, the window offers the reload")
offed, S.enable = nil, "0"
T.Apply()
ok(not offed, "translator off: nobody's add-on is touched")
S.enable = "1"
_G.DisableAddOn, pfUI.gui.settingChanged = disable, changed
_G.IsAddOnLoaded = rivalFn
if envLoaded ~= nil then pfUI.env.IsAddOnLoaded = envLoaded end

-- off again: nothing left
S.enable = "0"
T.Apply()
ok(not T.on and next(T.ev.events) == nil and not T.tick:IsShown() and not T.chatButton:IsShown(), "off: no events, no timer, no button")
sent, calls = {}, 0
Chan("ищем хил в Мёртвые копи")
Tick(5, 1)
ok(table.getn(sent) == 0 and calls == 0, "off: the DLL is not touched")

eb.GetText, eb.SetText, eb.IsVisible, eb.chatType, eb.tellTarget = was[1], was[2], was[3], was[4], was[5]
_G.SendChatMessage = was[6]
cf.AddMessage, cf.channelList, cf.zoneChannelList, cf.messageTypeList = keep[1], keep[2], keep[3], keep[4]
_G.ChatTypeGroup, _G.GetNumLaguages, _G.GetLanguageByIndex = keep[6], keep[7], keep[8]
_G.UnitXP, _G.UnitAffectingCombat = realXP, inFight
_G.GetTime = realTime
if envTime ~= nil then pfUI.env.GetTime = envTime end
if envCombat ~= nil then pfUI.env.UnitAffectingCombat = envCombat end
