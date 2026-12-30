if UpsiUI_Skip or not (pfUI and pfUI.GetEnvironment) then return end
-- UpsiUI :: the chat translator (25 Dec 2026, user: "could we make a live chat translator that is connected" and "none of this
-- shall put extra load on our addon"). An add-on of its own that loads on demand: UpsiUI holds one page entry and nothing else
-- until it is switched on (modules\chat-options.lua, modules\chat-plus.lua). Switched on:
--   it hears only the kinds of chat that are ticked; a line in your own language costs one look at its letters and is dropped;
--   the timer runs only while a translation is on its way; nothing is saved to disk.
-- The game's Lua has no internet: WoWTranslate.dll (ours since 30 Dec 2026: ~/tools/UpsiTranslate; it speaks to our server only) asks on a thread of its own:
--   UnitXP("WoWTranslate", "translate_async", id, text, from, to) and UnitXP("WoWTranslate", "poll") -> "id|translation|error".
setfenv(1, pfUI:GetEnvironment())

-- (kept in pfUI_cache, not with the other settings: a saved, imported or shared layout must never switch this on for somebody
-- or send his guild chat away)
local DEFAULT = { enable = "0", lang = "", out = "", engine = "auto", say = "1", channel = "1", party = "1", raid = "1", bg = "1",
  guild = "0", whisper = "0", latin = "1", rest = "1", button = "1", asian = "0", color = ".62,.8,1,1" }
local function S()
  if type(pfUI_cache.translate) ~= "table" then pfUI_cache.translate = {} end
  return pfUI_cache.translate
end
for k, v in pairs(DEFAULT) do if type(S()[k]) ~= "string" then S()[k] = v end end

local T = { S = S, DEFAULT = DEFAULT }
pfUI.chatTranslate = T
local find, sub, gsub, len, lower, getn, insert, remove = string.find, string.sub, string.gsub, string.len, string.lower,
  table.getn, table.insert, table.remove
local ME = (UnitName("player"))

-- our own translation server, reached through a go-between: set = used first, Google only when picked. Empty = there is none.
-- (25 Dec 2026, user: "hide the server address": the server's own address is never written in this add-on)
T.SERVER = "https://upsi-translate.bdot18989.workers.dev/"
-- what it can translate so far; a line in another language is left alone, never sent somewhere else instead
T.PAIRS = { ruen = 1, enru = 1, zhen = 1, enzh = 1, ruzh = 1, zhru = 1, huen = 1, enhu = 1, huru = 1, ruhu = 1, huzh = 1, zhhu = 1 }

-- ---------------------------------------------------------------- languages

T.LANGS = { { "en", "English" }, { "ru", "Russian" }, { "hu", "Hungarian" }, { "de", "German" }, { "fr", "French" }, { "es", "Spanish" }, { "pt", "Portuguese" },
  { "pl", "Polish" }, { "it", "Italian" }, { "uk", "Ukrainian" }, { "zh", "Chinese" }, { "ko", "Korean" }, { "ja", "Japanese" } }
local LATIN = { en = 1, de = 1, fr = 1, es = 1, pt = 1, pl = 1, it = 1, hu = 1 }
local UI = { ruRU = "ru", deDE = "de", frFR = "fr", esES = "es", esMX = "es", ptBR = "pt", ptPT = "pt", plPL = "pl", itIT = "it", huHU = "hu",
  zhCN = "zh", zhTW = "zh", koKR = "ko" }
function T.Mine()
  if S().lang and S().lang ~= "" then return S().lang end
  return UI[C.global.language or GetLocale()] or "en"
end

-- the small words each language is full of: enough to tell which one a line is, without asking anybody
local WORDS = {
  en = "the and you for are with have this that not what need any can will just from your how who does anyone looking please where is to of in it me my we be at on do if but or so no yes get got one want still more "
    .. "most people they was were all good bad there then when could would should been about hello hi yes doing going know think "
    .. "about above after again ago ah all alone already also always am an another around as ask away back bad because been before being best better big both boss bring brother bro but buy by bye call came care cause change cheap "
    .. "chat check city class clear close cool could cut damn day dead did die died different does done dont don drop dude each easy else end enough even ever every everyone everybody fast few fight find fine first follow food found free "
    .. "friend friends fuck full fun game gave gear give gives go goes gold gone great group guess guys had half hard has haven he head hear hell help her here hey him his hit home hope hour hours idea into item its job join kill killed "
    .. "last late later least leave left less let lets level like line little live long look lost lot love low mage made make many map maybe mean might min mind mine minute minutes money month much must name near never new next nice night "
    .. "nobody nope nothing now number off often oh old once only open or other others our out over own part pay people play player players playing point probably pull put quest quests quick quite raid ready real really remember rest right rip "
    .. "same say says sec see seems sell send server she shit should show side sleep slow small some someone something soon sorry sounds spot start stay stop stuff such sucks sure take talk team tell than thank thanks that thats their them "
    .. "these they thing things those though thought through till time times today together told tomorrow tonight too took top true try trying turn two under until up us use used wait walk wanna wants was way week well went were whats when "
    .. "which while whole whos why wife win work working works world worry worth would wow wrong yeah year years yep yet your yours yup",
  de = "der die das und ich nicht ist ein eine einen wir ihr sie mit auf für von noch wie was wer kann jemand suche suchen brauche brauchen bitte danke hallo hat habe haben aber auch oder nur schon wo zum zur bei dem den gerade dann mal",
  fr = "le la les des une est pas je tu nous vous il elle qui que pour avec dans sur cherche besoin bonjour merci salut quelqu un du au ce cette mais ou où sont suis plus tout bien oui non comment encore",
  es = "el la los las una es no que por para con en yo tu busco necesito alguien hola gracias donde como pero muy todo bien si soy estoy esta este hay quien puede tengo vamos del al",
  pt = "o os as uma um não que por para com em eu você preciso alguem alguém ola obrigado onde como mas muito tudo bem sim sou estou esta este tem quem pode tenho vamos do da no na",
  pl = "nie jest to na się czy jak co kto ja ty mam potrzebuje szukam dzięki cześć gdzie ale tak dla do za już jeszcze ktoś moze może trzeba mnie",
  hu = "és egy nem van vagyok vagy hogy ez az mit kell keresek keresünk kérek szia sziasztok köszi köszönöm köszönjük kérlek légyszi valaki hol ki meg csak már még most igen "
    .. "nincs lesz volt jó jól én te mi ti nekem neked eladó eladom veszek vennék csapat csapatot csapatba küldetés magyar magyarok mennyi mennyiért hívj hívjatok írj írjatok gyere gyertek "
    .. "tud tudna tudsz valahol miért mikor szeretnék megyünk megy jövök várj várjatok segítség segítene mindenki tankot healert céh céhbe akkor utána vele "
    -- (30 Dec 2026: "hello meg tudod érteni?", "meg ám") talk between two, also typed without the accents
    .. "ám tudod tudom tudok tudunk érted értem érti érteni értek ertem erted jössz jön jövünk jöttök jöttem mész megyek mentem menjünk mindjárt persze rendben szerintem talán lehet lesz leszek "
    .. "voltam voltál vagytok vagyunk vannak csinálsz csinálok csináljuk látod látom nézd nézem várok várlak hallod gondolom akarod akarok akarsz szeretnék szeretnél kérsz kérdés szoktam működik "
    .. "itt ott ide oda innen onnan honnan hova hová merre melyik milyen mennyit hány hányas hányan miatt nélkül között előtt után alatt vissza együtt egyedül magyarul angolul szervusz helló "
    .. "haver tesó barátom holnap tegnap most később majd mindig soha néha nagyon kicsit sok kevés elég jól rosszul szuper király pont ugyan ugye azért ezért mert hanem pedig viszont bár amíg "
    .. "engem téged neki nekünk velem veled nálam nálad tőled tőlem rám rád enyém tiéd ennyi annyi ilyen olyan ezt azt ezek azok valami semmi senki minden másik "
    .. "jol hogyan miert szoval jovok jossz koszi koszonom kerlek segitseg nezd latod varj mindjart talan nalam veled holnap",
  it = "il lo gli una non che per con sono sei cerco bisogno qualcuno ciao grazie dove come ma molto tutto bene si anche questo quello chi posso della di nel",
}
local MARKS = { ["\195\159"] = "de", ["\195\188"] = "de hu", ["\195\182"] = "de hu", ["\197\145"] = "hu", ["\197\177"] = "hu", ["\197\144"] = "hu", ["\197\176"] = "hu", ["\195\164"] = "de", ["\195\177"] = "es", ["\194\191"] = "es",
  ["\194\161"] = "es", ["\195\163"] = "pt", ["\195\181"] = "pt", ["\197\130"] = "pl", ["\197\188"] = "pl", ["\197\155"] = "pl",
  ["\196\153"] = "pl", ["\196\133"] = "pl", ["\195\168"] = "fr", ["\195\170"] = "fr" }
-- group and trade shorthand is no language
local JARGON = {}
for w in string.gfind("lf lfm lfg lfr lf1m lf2m lf3m lf4m wts wtb wtt wtf inv dps tank heal healer heals aoe spam run runs pst pm lol gg gl hf ty thx np "
  .. "ok afk brb omw full need all sm dm brd ubrs lbrs st zg mc bwl ony aq aq20 aq40 naxx rfc wc sfk bfd rfk rfd zf ulda mara scholo strat strath dme dmn "
  .. "dmw kara es hr sr bis ms os id cd ah gs summ summs sum port hc wb g s c xd haha hahaha", "%S+") do JARGON[w] = true end

local seek -- word -> list of languages; made at the first line that needs it
local function Seek()
  seek = {}
  for l, list in pairs(WORDS) do
    for w in string.gfind(list, "%S+") do
      local t = seek[w]
      if not t then t = {} seek[w] = t end
      if t[getn(t)] ~= l then insert(t, l) end -- (once, also when the list has it twice)
    end
  end
  WORDS = nil
end

-- only what somebody wrote: no links, colours, addresses
function T.Bare(s)
  s = gsub(s, "|c%x%x%x%x%x%x%x%x", "")
  s = gsub(s, "|H.-|h.-|h", " ")
  s = gsub(s, "|r", "")
  s = gsub(s, "|", " ")
  s = gsub(s, "%a+://%S+", " ")
  return (gsub(s, "www%.%S+", " "))
end
local function Count(s, pat)
  local _, n = gsub(s, pat, "")
  return n
end

-- (30 Dec 2026, user: "it should know all slang all words") a word no list has, by its letters: "gyertek", "csapassuk", "zsir" can only be Hungarian here
local function Looks(w)
  return find(w, "gy[aeiou\195\197]") or find(w, "^cs[aeiou\195\197]") or find(w, "zs[aeiou\195\197]") or find(w, "sz[aeiou\195\197]") or find(w, "[\195\197][\128-\191]tt") or find(w, "ny[aeu\195\197]")
    or len(w) > 6 and (find(w, "[aeo]kat$") or find(w, "nak$") or find(w, "nek$") or find(w, "unk$") or find(w, "\195\188nk$"))
end
-- the language a line is written in, nil = it cannot be told (or there is nothing to translate)
-- (hint: the language this player wrote before: then all of theirs counts that is not plainly yours, slang and misspelt words too)
function T.Detect(text, mine, hint)
  local s = T.Bare(text)
  if find(s, "[\208\209\210][\128-\191]") then
    local n = Count(s, "[\208\209\210][\128-\191]")
    if n >= 2 and (n >= 4 or n >= Count(s, "%a")) then
      if find(s, "\209[\148\150\151]") or find(s, "\208[\132\134\135]") or find(s, "\210[\144\145]") then return "uk" end
      return "ru"
    end
  end
  if find(s, "\227[\129-\131][\128-\191]") then return "ja" end
  if find(s, "[\234-\237][\128-\191][\128-\191]") then return "ko" end
  if find(s, "[\228-\233][\128-\191][\128-\191]") then return "zh" end
  if S().latin ~= "1" and LATIN[mine] then return end
  if not find(s, "%a%a") then return end
  if not seek then Seek() end
  local score, words, had, odd = {}, 0, {}, 0
  for w in string.gfind(pfUI.lang.Lower(s), "[%a\128-\255]+") do
    if not JARGON[w] and len(w) > 1 then words = words + 1 end
    -- (a word counts once: "la la la" is a song)
    for _, l in ipairs(not had[w] and seek[w] or {}) do score[l] = (score[l] or 0) + 1 end
    if not had[w] and not seek[w] and not JARGON[w] and Looks(w) then odd = odd + 1 end
    had[w] = true
  end
  if hint == mine or not LATIN[hint or ""] then hint = nil end
  if words < (hint and 1 or 2) then return end
  for mark, list in pairs(MARKS) do
    if find(s, mark, 1, true) then for l in string.gfind(list, "%a+") do score[l] = (score[l] or 0) + 1.5 end end
  end

  if odd > 0 and not score.pl then score.hu = (score.hu or 0) + math.min(odd, 2) end
  local best, most, second = nil, 0, 0
  for l, n in pairs(score) do
    if n > most then best, most, second = l, n, most elseif n > second then second = n end
  end
  if LATIN[mine] then
    -- your own alphabet: only when it is plain
    if hint and (score[mine] or 0) == 0 and (best == hint or most < 2) then return hint end
    if hint and best == hint and most > (score[mine] or 0) and most > second then return hint end
    if best and best ~= mine and most >= 2 and most > (score[mine] or 0) + .5 then return best end
    return
  end
  if most >= 1 and most > second then return best end
  return "en"
end

-- ---------------------------------------------------------------- what players write short

-- said in full before it is sent, or no engine makes sense of it
local SHORT = {
  ru = "хил=лекарь хилл=лекарь хила=лекаря хилов=лекарей хилы=лекари дд=боец танка=танка рога=разбойник рогу=разбойника прист=жрец приста=жреца "
    .. "лок=чернокнижник лока=чернокнижника шам=шаман шама=шамана пал=паладин пала=паладина вар=воин вара=воина хант=охотник ханта=охотника "
    .. "маг=маг друль=друид дру=друид инст=подземелье инсте=подземелье инсту=подземелье данж=подземелье данжа=подземелья го=пойдём пж=пожалуйста "
    .. "плиз=пожалуйста спс=спасибо пасиб=спасибо прив=привет ку=привет лс=личные_сообщения личку=личные_сообщения ги=гильдия гильда=гильдия "
    .. "гильду=гильдию нид=нужен инвайт=приглашение инв=пригласите инвайте=пригласите куплю=куплю продам=продам аук=аукцион ауке=аукционе "
    .. "бг=поле_боя кач=прокачка квест=задание квесты=задания непись=персонаж реса=воскрешение ресни=воскреси реснуть=воскресить",
  en = "lfm=looking_for_more_players lfg=looking_for_a_group lf=looking_for wts=selling wtb=buying wtt=trading inv=invite_me omw=on_my_way "
    .. "ty=thank_you thx=thank_you tyvm=thank_you_very_much np=no_problem pls=please plz=please brb=be_right_back afk=away gz=congratulations "
    .. "grats=congratulations pst=whisper_me rez=resurrect res=resurrect oom=out_of_mana dps=damage_dealer u=you ur=your r=are idk=I_don't_know",
}
local full = {}
local function Full(text, from)
  if SHORT[from] then
    local t = {}
    for k, v in string.gfind(SHORT[from], "(%S-)=(%S+)") do t[k] = gsub(v, "_", " ") end
    full[from], SHORT[from] = t, nil
  end
  local t = full[from]
  if not t then return text end
  return (gsub(text, "[%w\128-\255]+", function(w) return t[pfUI.lang.Lower(w)] or w end))
end

-- links travel as an address with a number: engines leave addresses alone (the DLL's own add-on does the same)
-- (our own server knows the shorthand itself, and more of it)
function T.Pack(text, from)
  local links = {}
  local function Hold(l)
    insert(links, l)
    return " http://ph.wt/" .. getn(links) .. " "
  end
  text = gsub(text, "|c%x%x%x%x%x%x%x%x|H.-|h.-|h|r", Hold)
  text = gsub(text, "|H.-|h.-|h", Hold)
  text = gsub(gsub(text, "|c%x%x%x%x%x%x%x%x", ""), "|r", "")
  text = gsub(text, "[|%c]", " ")
  -- (the shorthand is put in full between the addresses only)
  local out, pos = "", 1
  while true do
    local s, e = find(text, "%a+://%S+", pos)
    local words = sub(text, pos, (s or 0) - 1)
    out = out .. (T.Engine() == "server" and words or Full(words, from))
    if not s then break end
    out = out .. sub(text, s, e)
    pos = e + 1
  end
  out = gsub(gsub(gsub(out, "%s+", " "), "^ ", ""), " $", "")
  return out, links
end
function T.Unpack(text, links)
  local had = {}
  text = gsub(gsub(text, "|", ""), "%c", " ")
  text = gsub(text, "[hH]?[tT]?[tT]?[pP]?[sS]?:?%s?/?/?%s?[pP][hH]%s?%.%s?[wW][tT]%s?/%s?(%d+)/?", function(n)
    n = tonumber(n)
    if not links[n] or had[n] then return "" end
    had[n] = true
    return links[n]
  end)
  for i = 1, getn(links) do if not had[i] then text = text .. " " .. links[i] end end
  return (gsub(gsub(gsub(text, "%s+", " "), "^ ", ""), " $", ""))
end

-- ---------------------------------------------------------------- the DLL

local function Ask(a, b, c, d, e, f, g)
  if type(_G.UnitXP) ~= "function" then return end
  local ok, r = pcall(_G.UnitXP, "WoWTranslate", a, b, c, d, e, f, g)
  return ok and type(r) == "string" and r or nil
end
function T.Here() return Ask("ping") == "pong" end
-- the DLL's own add-on takes the answers out of the same letterbox
function T.Rival() return _G.IsAddOnLoaded and IsAddOnLoaded("WoWTranslate") and true or false end
function T.Engine()
  if S().engine == "google" or T.SERVER == "" then return "google" end
  return "server"
end
function T.Can(from, to) return T.Engine() == "google" or T.PAIRS[from .. to] end
-- the languages to pick from: only what the server can do
function T.Offers()
  local t = {}
  for _, l in ipairs(T.LANGS) do if T.Engine() == "google" or l[1] == "en" or T.PAIRS[l[1] .. "en"] then insert(t, l) end end
  return t
end
function T.SetEngine()
  local r
  if T.Engine() == "server" then r = Ask("configure_custom", T.SERVER, "", "", "", '{"text":"{text}","source":"{source}","target":"{target}"}', "translation")
  else r = Ask("configure_google_free", "gtx") end
  T.engineOk = r == "ok"
  return T.engineOk
end

T.FLIGHT, T.QUEUE, T.PERMINUTE, T.PATIENCE, T.KEEP = 3, 12, 30, 20, 200
local waiting, flying, inAir, nextId = {}, {}, 0, 0
local cache, cached = {}, 0
local minute, thisMinute = 0, 0
T.fails, T.restUntil = 0, 0
T.asked, T.answered = 0, 0

local tick = CreateFrame("Frame")
tick:Hide()
T.tick = tick

local function Done(job, text, why)
  if text then
    if cached >= T.KEEP then cache, cached = {}, 0 end
    if not cache[job.key] then cached = cached + 1 end
    cache[job.key] = text
  end
  for _, fn in ipairs(job.fns) do pcall(fn, text and T.Unpack(text, job.links), why) end
end
local function Failed(why)
  T.lastError = why
  T.fails = T.fails + 1
  local blocked = find(lower(why or ""), "rate") or find(why or "", "429")
  if blocked or T.fails >= 3 then
    -- it said no: leave it alone, longer every time
    T.pause = math.min((T.pause or 30) * 2, 900)
    T.restUntil = GetTime() + T.pause
    for _, job in ipairs(waiting) do Done(job, nil, "resting") end
    waiting = {}
    if not T.told then
      T.told = true
      DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r: the translation service does not answer. The translator rests and tries again by itself (Chat > Translator).")
    end
  end
end
local function Launch()
  local now = GetTime()
  while inAir < T.FLIGHT and getn(waiting) > 0 do
    local job = remove(waiting, 1)
    if not job.must and now - job.t > T.PATIENCE then Done(job, nil, "late")
    else
      nextId = nextId + 1
      local id = "u" .. nextId
      local r = Ask("translate_async", id, job.text, job.from, job.to)
      if r == "ok" then
        job.t = now
        flying[id] = job
        inAir = inAir + 1
        T.asked = T.asked + 1
      else
        Done(job, nil, r or "no DLL")
        Failed(r or "no DLL")
      end
    end
  end
end
local function Poll()
  for i = 1, 10 do
    local r = Ask("poll")
    if not r or r == "" then break end
    local _, _, id, text, why = find(r, "^([^|]*)|(.*)|([^|]*)$")
    local job = id and flying[id]
    if job then
      flying[id] = nil
      inAir = inAir - 1
      if text ~= "" and why == "" then
        T.fails, T.pause, T.told, T.lastError = 0, nil, nil, nil
        T.answered = T.answered + 1
        Done(job, text)
      else
        Done(job, nil, why)
        Failed(why)
      end
    end
  end
  local now = GetTime()
  for id, job in pairs(flying) do
    if now - job.t > 30 then
      flying[id] = nil
      inAir = inAir - 1
      Done(job, nil, "timeout")
      Failed("timeout")
      break
    end
  end
end
tick:SetScript("OnUpdate", function()
  local now = GetTime()
  if now < (this.at or 0) then return end
  this.at = now + .15
  Poll()
  Launch()
  if inAir == 0 and getn(waiting) == 0 then this:Hide() end
end)

-- text from one language to another; fn(translation) or fn(nil, why). must = you asked for it yourself
function T.Translate(text, from, to, fn, must)
  if not T.Can(from, to) then return fn(nil, "language") end
  local packed, links = T.Pack(text, from)
  if not find(gsub(packed, "%a+://%S+", ""), "[%a\128-\255]") then return fn(nil, "nothing to translate") end
  local key = from .. to .. "\1" .. packed
  if cache[key] then return fn(T.Unpack(cache[key], links)) end
  local now = GetTime()
  if now < T.restUntil then return fn(nil, "resting") end
  -- the same line twice (a macro in two channels): asked once
  for _, job in pairs(flying) do if job.key == key then insert(job.fns, fn) return end end
  for _, job in ipairs(waiting) do if job.key == key then insert(job.fns, fn) return end end
  if not must then
    local m = math.floor(now / 60)
    if m ~= minute then minute, thisMinute = m, 0 end
    if thisMinute >= T.PERMINUTE then return fn(nil, "busy") end
    thisMinute = thisMinute + 1
  end
  local job = { key = key, text = packed, links = links, from = from, to = to, fns = { fn }, t = now, must = must }
  if must then insert(waiting, 1, job) else insert(waiting, job) end
  if getn(waiting) > T.QUEUE then
    for i, j in ipairs(waiting) do if not j.must then remove(waiting, i) Done(j, nil, "busy") break end end
  end
  tick:Show()
end

-- ---------------------------------------------------------------- chat you read

-- event -> { switch, the colour's name, the whisper window's page }
local EVENTS = {
  CHAT_MSG_SAY = { "say", "SAY", "say" }, CHAT_MSG_YELL = { "say", "YELL", "say" }, CHAT_MSG_CHANNEL = { "channel", "CHANNEL" },
  CHAT_MSG_PARTY = { "party", "PARTY", "party" }, CHAT_MSG_RAID = { "raid", "RAID", "raid" }, CHAT_MSG_RAID_LEADER = { "raid", "RAID_LEADER", "raid" },
  CHAT_MSG_RAID_WARNING = { "raid", "RAID_WARNING", "raid" }, CHAT_MSG_BATTLEGROUND = { "bg", "BATTLEGROUND", "bg" },
  CHAT_MSG_BATTLEGROUND_LEADER = { "bg", "BATTLEGROUND_LEADER", "bg" }, CHAT_MSG_GUILD = { "guild", "GUILD", "guild" },
  CHAT_MSG_OFFICER = { "guild", "OFFICER", "officer" }, CHAT_MSG_WHISPER = { "whisper", "WHISPER" },
}
-- can wait until the fight is over
local PUBLIC = { say = 1, channel = 1, guild = 1 }
-- the last other language heard: per whisper partner, channel and kind of chat
T.heard = {}
-- the language each player was last heard in (in memory only, 200 of them)
T.speaks, T.known = {}, 0

-- does this chat window show that kind of message? (the game's own rule, ChatFrame_OnEvent)
local function Listens(f, evt, name, zone)
  if evt == "CHAT_MSG_CHANNEL" then
    for i, v in pairs(f.channelList or {}) do
      if (zone or 0) > 0 and f.zoneChannelList and f.zoneChannelList[i] == zone or string.upper(v) == string.upper(name or "") then return true end
    end
    return
  end
  for _, m in pairs(f.messageTypeList or {}) do
    for _, e in pairs(_G.ChatTypeGroup and ChatTypeGroup[m] or {}) do if e == evt then return true end end
  end
end

local function Tag(from) return "|cff7f9fbf" .. string.upper(from) .. "|r " end
function T.Show(evt, who, text, from, name, zone, num)
  local e = EVENTS[evt]
  local tag = Tag(from)
  local r, g, b = GetStringColor(S().color)
  r, g, b = tonumber(r) or .62, tonumber(g) or .8, tonumber(b) or 1
  local line = tag .. "|Hplayer:" .. who .. "|h[" .. who .. "]|h: " .. text
  for i = 1, NUM_CHAT_WINDOWS or 7 do
    local f = _G["ChatFrame" .. i]
    if f and not f.pfCombatLog and Listens(f, evt, name, zone) then f:AddMessage(line, r, g, b) end
  end
  -- UpsiUI's whisper window and raid chat
  local WH = pfUI.whispers
  for page, c in pairs(WH and WH.windows or {}) do
    if c.msg and (evt == "CHAT_MSG_WHISPER" and page == who and not c.chan or c.chan and e[3] and c.chan.key == e[3]) then
      c.msg:AddMessage(tag .. (c.chan and who .. ": " or "") .. text, r, g, b)
    end
  end
  local RC = pfUI.raidchat
  if RC and RC.frame and RC.frame:IsShown() and e[1] == "raid" and C.chat.raidchat and C.chat.raidchat.raid == "1" then
    RC.Add(tag .. who .. ": " .. text, r, g, b, true)
  end
end

-- made-up players in your own chat window, one after the other: to see it work without anybody there. Nobody else sees them
local LINK = "|cffffffff|Hitem:6948:0:0:0|h[Hearthstone]|h|r"
local TEST = {
  ru = { { "Lev", "ищем хила в мк, пишите в лс" }, { "Lev", "продам " .. LINK .. " за 5 золота" }, { "Olga", "спасибо за группу, было весело!" } },
  zh = { { "Meili", "死矿来个奶妈，密我" }, { "Meili", "出 " .. LINK .. " 5金" }, { "Jun", "灭了，跑尸吧" } },
  hu = { { "Bence", "keresünk healert a Deadminesba, írj rám" }, { "Bence", "eladó " .. LINK .. " 5g" }, { "Anna", "köszi a csapatot, jó móka volt!" } },
  en = { { "Tom", "LF2M Deadmines, need healer, pst" }, { "Tom", "wts " .. LINK .. " 5g" }, { "Ann", "ty for the group, that was fun!" } },
}
function T.Test(done)
  if not T.on then T.Say("the translator is off (Chat > Translator).") return end
  if T.testing then return end
  local mine = T.Mine()
  local list = {}
  for _, from in ipairs({ "en", "ru", "zh", "hu" }) do
    if from ~= mine and T.Can(from, mine) then for _, l in ipairs(TEST[from]) do insert(list, { l[1], l[2], from }) end end
  end
  local r, g, b = GetStringColor(S().color)
  r, g, b = tonumber(r) or .62, tonumber(g) or .8, tonumber(b) or 1
  T.testing = true
  T.restUntil = 0
  local function Line(i)
    local l = list[i]
    if not l or not T.on then T.testing = nil if done then done() end return end
    DEFAULT_CHAT_FRAME:AddMessage("[Test] [" .. l[1] .. "]: " .. l[2], 1, .75, .75)
    T.Translate(l[2], l[3], mine, function(t, why)
      if not t then T.testing = nil if done then done() end T.Say(T.WHY[why or ""] or "that line could not be translated just now.") return end
      DEFAULT_CHAT_FRAME:AddMessage(Tag(l[3]) .. "[" .. l[1] .. "]: " .. t, r, g, b)
      Line(i + 1)
    end, true)
  end
  Line(1)
end

-- a tongue your character does not speak is only noises
local function Understood(tongue)
  if not tongue or tongue == "" or type(_G.GetNumLaguages) ~= "function" then return true end
  -- (the game spells it that way)
  for i = 1, tonumber((_G.GetNumLaguages())) or 0 do if GetLanguageByIndex(i) == tongue then return true end end
  return false
end

function T.OnMessage(evt, text, who, tongue, num, zone, name)
  local e = EVENTS[evt]
  local s = S()
  if not e or s[e[1]] ~= "1" or not text or not who or who == "" or who == ME then return end
  if s.rest == "1" and PUBLIC[e[1]] and UnitAffectingCombat("player") then return end
  local mine = T.Mine()
  local from = T.Detect(text, mine, T.speaks[who])
  if not from or from == mine then return end
  if not Understood(tongue) then return end
  if not T.speaks[who] then
    T.known = T.known + 1
    if T.known > 200 then T.speaks, T.known = {}, 1 end
  end
  T.speaks[who] = from
  -- a line you have hidden stays hidden
  local P = pfUI.chatPlus
  if P and C.chat.plus.hide ~= "" then
    local low = lower(text)
    for _, w in ipairs(P.List(C.chat.plus.hide)) do if find(low, lower(w), 1, true) then return end end
  end
  T.heard[evt == "CHAT_MSG_WHISPER" and who or evt == "CHAT_MSG_CHANNEL" and "#" .. (num or 0) or e[2]] = from
  T.Translate(text, from, mine, function(t)
    if t and t ~= T.Bare(text) and T.on then T.Show(evt, who, t, from, name, zone, num) end
  end)
end

-- ---------------------------------------------------------------- chat you write

-- the language to write in: what was last heard there, else the one picked
function T.Target(kind, who)
  local h = kind == "WHISPER" and T.speaks[who or ""] or T.heard[kind == "WHISPER" and who or kind == "CHANNEL" and "#" .. (who or 0) or kind or ""]
  if S().out ~= "" then return S().out end
  if h and T.Can(T.Mine(), h) then return h end
  return T.Mine() == "en" and "ru" or "en"
end
local function Say(text) DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r: " .. text) end
local WHY = { resting = "the translation service does not answer. The translator rests and tries again by itself.",
  language = "our translation service speaks only Russian, Chinese, Hungarian and English so far.",
  ["nothing to translate"] = "there is nothing to translate in that line." }
T.Say, T.WHY = Say, WHY
-- Chinese, Japanese and Korean letters: UpsiUI's own fonts have none, OctoWoW's standard ones do (its patch-5, 41,000 letters each)
T.FONT = "Fonts\\ARIALN.TTF"
local ASIAN = { zh = 1, ja = 1, ko = 1 }
local function Font(o, on)
  if not o or not o.GetFont or not o.SetFont then return end
  local file, size, flags = o:GetFont()
  if on and not o.octoOwnFont and type(file) == "string" and (tonumber(size) or 0) > 0 then
    o.octoOwnFont = file
    o:SetFont(T.FONT, size, flags)
  elseif not on and o.octoOwnFont then
    o:SetFont(o.octoOwnFont, tonumber(size) or 12, flags)
    o.octoOwnFont = nil
  end
end
-- chat windows, whisper windows, raid chat and the typing boxes: the switch, or because you read such a language
function T.Fonts()
  local on = T.on and (S().asian == "1" or ASIAN[T.Mine()]) and true or false
  if not on and not T.fontsOn then return end
  T.fontsOn = on
  for i = 1, NUM_CHAT_WINDOWS or 7 do Font(_G["ChatFrame" .. i], on) end
  local WH, RC = pfUI.whispers, pfUI.raidchat
  for _, c in pairs(WH and WH.windows or {}) do Font(c.msg, on) end
  Font(WH and WH.hub and WH.hub.edit, on)
  Font(RC and RC.frame and RC.frame.msg, on)
  Font(RC and RC.frame and RC.frame.edit, on)
  Font(ChatFrameEditBox, on)
end
-- the text in a typing box, turned into the other language. You read it, then press Enter: nothing is sent by itself.
-- Again: your own words come back
function T.Swap(box, to)
  local text = box:GetText()
  if not text or text == "" or sub(text, 1, 1) == "/" then return end
  if box.octoWas and text == box.octoIs then
    box:SetText(box.octoWas)
    box.octoWas, box.octoIs = nil, nil
    if not T.fontsOn then Font(box, false) end
    return
  end
  local mine = T.Mine()
  if to == mine then return end
  T.Translate(text, mine, to, function(t, why)
    if not t then Say(WHY[why or ""] or "that line could not be translated just now.") return end
    -- (typed on meanwhile: hands off)
    if not box:IsVisible() or box:GetText() ~= text then return end
    if len(t) > 255 then Say("translated, that line is too long for one message: write it in two.") return end
    box.octoWas, box.octoIs = text, t
    if ASIAN[to] then Font(box, true) end
    box:SetText(t)
  end, true)
end

local buttons = {}
local function Button(box, target, place)
  local b = CreateFrame("Button", nil, box)
  b:SetWidth(24)
  b:SetHeight(16)
  place(b)
  b:SetFrameLevel(box:GetFrameLevel() + 5)
  b:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
  b:SetBackdropColor(.08, .1, .14, 1)
  b:SetBackdropBorderColor(.25, .4, .55, 1)
  b.text = b:CreateFontString(nil, "OVERLAY")
  b.text:SetFont(pfUI.font_default, 11, "OUTLINE")
  b.text:SetPoint("CENTER", b, "CENTER", 0, 0)
  b.text:SetTextColor(.62, .8, 1)
  b.Label = function() b.text:SetText(string.upper(target())) end
  b:SetScript("OnShow", function() if not T.fontsOn then Font(box, false) end b.Label() end)
  b:SetScript("OnClick", function() b.Label() T.Swap(box, target()) end)
  b:SetScript("OnEnter", function()
    b.Label()
    GameTooltip:SetOwner(this, "ANCHOR_TOP")
    GameTooltip:SetText("Translate what you typed", 1, 1, 1)
    GameTooltip:AddLine("Click: your line in the language on the button. Read it, then press Enter to send it.", .8, .8, .8, 1)
    GameTooltip:AddLine("Click again: your own words back.", .8, .8, .8, 1)
    GameTooltip:Show()
  end)
  b:SetScript("OnLeave", function() GameTooltip:Hide() end)
  insert(buttons, b)
  return b
end
local function ChatTarget()
  local box = ChatFrameEditBox
  local kind = box.chatType
  return T.Target(kind, kind == "WHISPER" and box.tellTarget or kind == "CHANNEL" and box.channelTarget or nil)
end
local function HubTarget()
  local WH = pfUI.whispers
  local c = WH and WH.windows and WH.windows[WH.active or ""]
  if c and c.chan then return T.Target(c.chan.send) end
  return T.Target("WHISPER", WH and WH.active)
end
function T.Buttons()
  local on = T.on and S().button == "1"
  if on and ChatFrameEditBox and not T.chatButton then
    -- (over the right end of the box: inside it would cover the end of a long line)
    T.chatButton = Button(ChatFrameEditBox, ChatTarget, function(b) b:SetPoint("BOTTOMRIGHT", ChatFrameEditBox, "TOPRIGHT", 0, 2) end)
    if type(_G.ChatEdit_UpdateHeader) == "function" then
      hooksecurefunc("ChatEdit_UpdateHeader", function() if T.on and T.chatButton:IsShown() then T.chatButton.Label() end end)
    end
  end
  local H = pfUI.whispers and pfUI.whispers.hub
  if on and H and H.edit and not T.hubButton then
    T.hubButton = Button(H.edit, HubTarget, function(b) b:SetPoint("RIGHT", H.edit, "RIGHT", -1, 0) end)
  end
  if T.hubButton and H.edit.SetTextInsets then H.edit:SetTextInsets(4, on and 28 or 4, 0, 0) end
  for _, b in ipairs(buttons) do if on then b:Show() b.Label() else b:Hide() end end
end

-- ---------------------------------------------------------------- on and off

local ev = CreateFrame("Frame")
T.ev = ev
ev:SetScript("OnEvent", function()
  if event == "CHAT_MSG_WHISPER" then
    if not T.hubButton then T.Buttons() end
    if T.fontsOn then T.Fonts() end -- (a whisper window made just now)
  end
  T.OnMessage(event, arg1, arg2, arg3, arg8, arg7, arg9)
end)
function T.Apply()
  ev:UnregisterAllEvents()
  -- (25 Dec 2026, user: "easy and bullet proof") the DLL's own add-on reads the same answers: who turns ours on needs no second step
  if S().enable == "1" and T.Rival() and DisableAddOn then
    DisableAddOn("WoWTranslate")
    if pfUI.gui then pfUI.gui.settingChanged = true end
  end
  T.on = S().enable == "1" and T.Here() and not T.Rival() and T.SetEngine() or nil
  if T.on then
    for e, d in pairs(EVENTS) do if S()[d[1]] == "1" then ev:RegisterEvent(e) end end
  else
    -- off: nothing left running, nothing kept
    tick:Hide()
    T.testing = nil
    waiting, flying, inAir, cache, cached, T.heard = {}, {}, 0, {}, 0, {}
  end
  T.fails, T.restUntil, T.pause, T.told = 0, 0, nil, nil
  T.Buttons()
  T.Fonts()
  return T.on
end

-- /translate words: the typing box opens with them in the other language
_G.SLASH_UPSITRANSLATE1, _G.SLASH_UPSITRANSLATE2 = "/translate", "/trl"
_G.SlashCmdList.UPSITRANSLATE = function(msg)
  if not msg or msg == "" then
    local O = pfUI.octoui and pfUI.octoui.Options
    if O and O.Open then O:Open("chtranslate") end
    return
  end
  if not T.on then Say("the translator is off (Chat > Translator).") return end
  T.Translate(msg, T.Mine(), T.Target(ChatFrameEditBox and ChatFrameEditBox.chatType), function(t, why)
    if t and _G.ChatFrame_OpenChat then ChatFrame_OpenChat(t)
    else Say(WHY[why or ""] or "that line could not be translated just now.") end
  end, true)
end

-- how it is doing, for the page
function T.State()
  if not T.Here() then return "dll" end
  if T.Rival() then return "rival" end
  if S().enable ~= "1" then return "off" end
  if not T.on then return "engine" end
  if GetTime() < T.restUntil then return "resting" end
  return "on"
end
T.Apply()
