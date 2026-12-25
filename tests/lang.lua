-- UpsiUI: the translator (api\translate.lua) on its own, with small stand-ins for the game's font strings, tooltip and
-- chat, and every Russian word file there is. Run by itself: LuaHost tests/lang.lua (a second)
local bad, n = 0, 0
local function ok(c, what) n = n + 1 if not c then bad = bad + 1 print("FAIL: " .. what) end end
local function is(got, want, what) ok(got == want, what .. ": got '" .. tostring(got) .. "', want '" .. tostring(want) .. "'") end
if not string.gfind then string.gfind = string.gmatch end
if not table.getn then table.getn = function(t) return #t end end

-- the stand-ins. As in the game (WoW.exe 0x7039E0): ONE metatable for every widget, and its __index is a FUNCTION
local METHODS = {}
local META = { __index = function(self, key)
  assert(type(self) == "table" and type(key) == "string")
  local kind = rawget(self, "kind")
  if key == "GetObjectType" then return function() return kind end end
  return METHODS[kind][key]
end }
local FS, BT, TT = {}, {}, {}
METHODS.FontString, METHODS.GameTooltip, METHODS.Frame, METHODS.Button, METHODS.CheckButton = FS, TT, BT, BT, BT
function FS:SetText(s) self.text = s end
function FS:GetText() return self.text end
function FS:SetFont(p, s) self.font, self.size = p, s end
function FS:GetFont() return self.font, self.size, "" end
BT.SetText, BT.GetText = FS.SetText, FS.GetText
function BT:CreateFontString() return setmetatable({ kind = "FontString", font = "Fonts\\FRIZQT__.TTF", size = 12 }, META) end
function BT:RegisterEvent() end
function BT:SetScript(k, f) self[k] = f end
for k, v in pairs(BT) do TT[k] = v end
function TT:NumLines() return self.n end
function TT:GetObjectType() return "GameTooltip" end
function TT:IsShown() return true end
function TT:Show() self.shows = (self.shows or 0) + 1 end
function TT:Line(s, r)
  self.n = self.n + 1
  getglobal("GameTooltipTextLeft" .. self.n).text = s
  getglobal("GameTooltipTextRight" .. self.n).text = r
end
function TT:SetText(s) self.n = 0 self:Line(s) end
function TT:AddLine(s) self:Line(s) end
function TT:AddDoubleLine(l, r) self:Line(l, r) end
function TT:SetBagItem() self.n = 0 self:Line("Soulbound") self:Line("Head", "Plate") return true, 5 end
function getglobal(k) return rawget(_G, k) end
function setglobal(k, v) rawset(_G, k, v) end
function CreateFrame(kind) return setmetatable({ kind = kind, n = 0 }, META) end
GameTooltip = CreateFrame("GameTooltip")
for i = 1, 30 do
  for _, s in ipairs({ "Left", "Right" }) do _G["GameTooltipText" .. s .. i] = GameTooltip:CreateFontString() end
end
ChatFrame1 = { AddMessage = function(self, s) self.last = s end }
UIErrorsFrame = { AddMessage = function(self, s) self.last = s end }
NUM_CHAT_WINDOWS = 7
pfUI_DIR = "Interface\\AddOns\\UpsiUI\\"

function GetLocale() return "enUS" end
pfUI = { LANGS = { ruRU = 1 } }
pfUI_translation = { ruRU = {} }
function pfUI_LangFile(lang, kind, src)
  if lang ~= "ruRU" then return end
  local f, err = loadstring(src, "ruRU")
  ok(f, "a Russian word file compiles: " .. tostring(err))
  if f then f() end
end
dofile("api/translate.lua")
local TL = pfUI.lang
LoadAddOn = dofile("tests/langaddon.lua")

-- drawn while the files load, before the language is known
local early = CreateFrame("Button"):CreateFontString()
early:SetText("Close")
is(early.text, "Close", "before the language is known a text stays as given")
GameMenuButtonOptions = CreateFrame("Button")
GameMenuButtonOptions.text = "Video Options"

for _, f in ipairs({ "translations_ruRU", "octo_ruRU", "octo2_ruRU", "octo3_ruRU", "octo4_ruRU", "octo5_ruRU" }) do
  local h = io.open("ondemand/UpsiUI_ruRU/" .. f .. ".lua", "r")
  if h then h:close() dofile("ondemand/UpsiUI_ruRU/" .. f .. ".lua") end
end
local ru = pfUI_translation.ruRU
local function Word(en, v) ru[en] = v end
Word("Zz is on %s", "Zz на %s")
Word("%s casts %s (%d%%)", "%2$s: %1$s, %d%%")
Word("Raid zmarks", "Рейдовые зметки")
Word("Zshield", "Щит")
Word("%d zpoints left", "Осталось очков: %d")
Word("%s (%d zpoints)", "%s, очков: %d")
TL.quest = { ruRU = [[ ["Zquest word"] = "Слово", ["Zshield"] = "НЕ ТО", ]] }
TL.Start("ruRU", ru)

ok(ru["Valley of Strength"] == nil and ru["(%d) Set: %s"], "the add-on's words are in, names stay packed")
is(early.text, ru["Close"], "Start puts an early text right")
is(early:GetText(), "Close", "the code still reads the English")
is(GameMenuButtonOptions.text, ru["Video Options"], "a button of the game's own window")
local T = TL.Tr
is(T("Zquest word"), "Слово", "UpsiQuest's words are in")
is(T("Zshield"), "Щит", "UpsiUI's own word goes before UpsiQuest's")
is(T("Zz is on Zshield"), "Zz на Щит", "a line with a hole, the hole translated too")
is(T("|cffff0000Zshield|r"), "|cffff0000Щит|r", "a coloured word")
is(T("RAID ZMARKS"), "РЕЙДОВЫЕ ЗМЕТКИ", "a text in capitals")
is(T("Zshield:"), "Щит:", "a word with a mark")
is(T("3 zpoints left"), "Осталось очков: 3", "a number")
is(T("Zshield (3 zpoints)"), "Щит, очков: 3", "a hole and a number")
Word("%d zdeath%s", "Смертей: %d%s")
TL.Words(ru)
is(T("3 zdeaths"), "Смертей: 3", "an English plural s goes")
Word("Turns zoff ", "Отключает: ") Word(" in zraids.", " в рейдах.")
TL.Words(ru)
is(T("Turns zoff Bobby in zraids."), "Отключает: Bobby в рейдах.", "a joined text round a name")
is(T("Zshield\nRaid zmarks"), "Щит\nРейдовые зметки", "two lines")
is(T("Zshield, Raid zmarks"), "Щит, Рейдовые зметки", "a list")
is(T("Zshield, nobody knows"), "Zshield, nobody knows", "a list with an unknown part stays English, whole")
is(T("12:34"), "12:34", "a number stays")
is(T(nil), nil, "nil stays")
is(TL.Cut("Raid zmarks", 7), "Рейдовы", "cut by letters, not bytes")
is(TL.Upper("|cffaabbccщит ёж|r"), "|cffaabbccЩИТ ЁЖ|r", "capitals")

local fs = CreateFrame("Button"):CreateFontString()
fs:SetFont("Interface\\AddOns\\UpsiUI\\custommedia\\fonts\\Bungee.ttf", 14)
fs:SetText("Zshield")
ok(string.find(fs.font, "PT-Sans-Narrow-Bold", 1, true) and fs.size == 14, "a font without Russian letters is swapped")
is(fs:GetText(), "Zshield", "GetText of a translated text")
fs:SetText("Щит")
is(fs:GetText(), "Щит", "GetText of a text that was Russian already")
fs:SetText(5)
is(fs:GetText(), 5, "a number")

-- a player called like a word
TL.Name("Zshield")
is(T("Zshield"), "Zshield", "a player's name stays")
is(T("|cffff0000Zshield|r"), "|cffff0000Zshield|r", "... in colour too")
TL.Words(ru)

ChatFrame1:AddMessage("Zz is on Zshield")
is(ChatFrame1.last, "Zz на Щит", "an add-on's own chat line")
ChatFrame1:AddMessage("|Hplayer:Bob|h[Bob]|h says: Zshield")
is(ChatFrame1.last, "|Hplayer:Bob|h[Bob]|h says: Zshield", "what a player says stays")
local _, five = GameTooltip:SetBagItem()
is(five, 5, "a tooltip's setter still answers")
ok(GameTooltipTextLeft1.text ~= "Soulbound", "an item's tooltip: Soulbound")
is(GameTooltipTextLeft1:GetText(), "Soulbound", "... and the code still reads the English")
GameTooltip:SetText("Zshield")
GameTooltip:AddDoubleLine("Raid zmarks", "Zshield")
is(GameTooltipTextRight2.text, "Щит", "a double line")

-- every line with holes keeps them: as many values as the English gives, or fewer
local lines, wrong = 0, 0
for en, v in pairs(ru) do
  if type(v) ~= "string" then ok(false, "not a text: " .. tostring(en)) else
    lines = lines + 1
    local sh = TL.Shape(en, v)
    if sh then
      local most, count = 0, 0
      local s = string.gsub(v, "%%%%", "")
      for at in string.gfind(s, "%%(%d*%$?)[%-%+ #0]*%d*%.?%d*[sdfiugxc]") do
        local _, _, k = string.find(at, "^(%d+)%$")
        count = count + 1
        most = math.max(most, tonumber(k) or count)
      end
      if most > sh.holes then wrong = wrong + 1 if wrong < 20 then print("FAIL: more holes than the English: " .. en .. " -> " .. v) end end
    end
  end
end
ok(wrong == 0, wrong .. " lines with more holes than the English")

-- fast enough for text that changes all the time
local t0 = os.clock()
for i = 1, 20000 do T("Fireball " .. i) end
local us = (os.clock() - t0) / 20000 * 1e6
ok(us < 400, string.format("a new text takes %.0f us", us))

-- the language's add-on is not there (OctoLauncher brings one folder): a window says how to get it, nothing breaks
do
  local asked, said, login
  local create, load = CreateFrame, LoadAddOn
  CreateFrame = function(k) local f = create(k) f.SetScript = function(_, _, fn) login = fn end return f end
  LoadAddOn = function(name) table.insert(asked, name) return nil, "MISSING" end
  local function Try(client, lang)
    asked, said, login = {}, nil, nil
    GetLocale = function() return client end
    pfUI = { LANGS = { deDE = 1, frFR = 1 }, api = { CreateQuestionDialog = function(t) said = t end } }
    pfUI_translation = {}
    dofile("api/translate.lua")
    pfUI.lang.Start(lang)
    event = "PLAYER_LOGIN"
    if login then login() end
    return asked[1]
  end
  is(Try("enUS", "deDE"), "UpsiUI_deDE", "German picked: its add-on is asked for")
  ok(said and string.find(said, "Add languages.bat"), "not there: a window tells how to add it")
  is(Try("enUS", "enUS"), nil, "English: no add-on is asked for")
  ok(not said and not login, "and nothing waits for anything")
  is(Try("frFR", "enUS"), "UpsiUI_Client", "a French client with UpsiUI in English: the game's own words are asked for")
  ok(said and string.find(said, "Add languages.bat"), "and missed aloud")
  -- (25 Dec 2026, user's AddOns list: every language unticked) an unticked add-on is ticked and read; a missing one is not ticked
  local enable, ticked, tries = rawget(_G, "EnableAddOn"), {}, 0
  _G.EnableAddOn = function(name) table.insert(ticked, name) end
  LoadAddOn = function(name) tries = tries + 1 if ticked[1] then return 1 end return nil, "DISABLED" end
  ok(TL.Load("UpsiUI_Unticked") == true and ticked[1] == "UpsiUI_Unticked" and tries == 2, "an unticked add-on that is wanted: ticked and read")
  ticked = {}
  LoadAddOn = function() return nil, "MISSING" end
  ok(TL.Load("UpsiUI_Gone") == false and not ticked[1], "one that is not there: nothing ticked")
  _G.EnableAddOn = enable
  CreateFrame, LoadAddOn = create, load
end
print(string.format("lang: %d words, %d lines without an index word, %.1f us for a new text", lines, TL.unfiled or 0, us))
print(string.format("lang: %d checks, %d failed", n, bad))
os.exit(bad == 0 and 0 or 1)
