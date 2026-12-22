-- pfUI Octo: Adverts (modules/adverts.lua, adverts-words.lua), run by tests\run.lua
local ok = octo_ok
local A = pfUI.adverts
ok(A and A.Take and pfUI.BuildAdvertWords, "adverts loaded")
if not A then return end
local cfg = pfUI_config.chat.adverts
local keep = {}
for k, v in pairs(cfg) do keep[k] = v end
local sv = { GetTime = rawget(_G, "GetTime"), SendChatMessage = rawget(_G, "SendChatMessage"), ChatFrame_OpenChat = rawget(_G, "ChatFrame_OpenChat"),
  PlaySound = rawget(_G, "PlaySound"), MouseIsOver = rawget(_G, "MouseIsOver"), OnEvent = rawget(_G, "ChatFrame_OnEvent") }
local now, sounds, sent, typed = 5000, 0, nil, nil
_G.GetTime = function() return now end
_G.PlaySound = function() sounds = sounds + 1 end
_G.SendChatMessage = function(t, kind, _, who) sent = { t, kind, who } end
local envSend = rawget(pfUI.env, "SendChatMessage")
pfUI.env.SendChatMessage = _G.SendChatMessage
_G.ChatFrame_OpenChat = function(t) typed = t end
_G.MouseIsOver = function() return false end
local CB = pfUI.chatBar

-- off: no words made, no events
cfg.enable = "0"
A.Apply()
ok(not A.words and not A.ear.events.CHAT_MSG_CHANNEL and not A.Shown(), "off: nothing listens, no word lists in memory")

cfg.enable, cfg.alert = "1", "0"
A.Apply()
ok(A.words and A.ear.events.CHAT_MSG_CHANNEL, "on: listens to the channels")
ok(rawget(_G, "OCS") == nil, "OctoScanner's own table is not made or touched")
ok(rawget(_G, "ChatFrame_OnEvent") == sv.OnEvent, "the chat's own code is left alone")

local function Case(text, tab, side, what, role)
  A.Clear()
  local r = A.Take("Someone", text)
  ok(r and r.tab == tab and r.side == side and (not what or string.find(r.what, what, 1, true)) and (not role or r[role]),
    text .. " (" .. (r and (r.tab .. " " .. r.side .. " " .. r.what .. " / " .. r.need) or "nothing") .. ")")
end
Case("LFM MC need 2 healers, 31/40", "PVE", "LFM", "Molten Core", "heal")
Case("60 warrior tank LFG BRD", "PVE", "LFG", "Blackrock Depths", "tank")
Case("LF1M DM need dps", "PVE", "LFM", "The Deadmines", "damage")
Case("LFM Dire Maul Tribute need tank", "PVE", "LFM", "Tribute", "tank")
Case("LFM kara10 need heal", "PVE", "LFM", "Lower Karazhan", "heal")
Case("LFM Crescent Grove", "PVE", "LFM", "Crescent Grove")
Case("LFM WSG premade", "PVP", "LFM", "Warsong Gulch")
Case("WTS |cffffffff|Hitem:13510:0:0:0|h[Flask of the Titans]|h|r 80g", "TRADE", "WTS", "Consumable")
Case("WTB Arcane Crystal", "TRADE", "WTB")
Case("Enchanter LFW your mats", "TRADE", "WTS", "Enchanting")
Case("<Night Shift> guild recruiting healers for BWL", "GUILD", "", "Guild")
A.Clear()
ok(not A.Take("Chatty", "i think warriors are the best class tbh") and not A.Take("Chatty", "hello everyone") and not A.rows[1], "talk is no advert")
ok(not A.Take("Odd", "%d+ [ ( %") or true, "odd letters do no harm")
ok(not A.errors, "no errors reading (" .. tostring(A.lastError) .. ")")

-- through the event: queued, read, own lines and combat
A.Clear()
local function Ear(e, a, b)
  local o = { _G.this, _G.event, _G.arg1, _G.arg2, _G.arg3, _G.arg9 }
  _G.this, _G.event, _G.arg1, _G.arg2, _G.arg3, _G.arg9 = A.ear, e, a, b, "Common", "World"
  A.ear:GetScript("OnEvent")()
  _G.this, _G.event, _G.arg1, _G.arg2, _G.arg3, _G.arg9 = o[1], o[2], o[3], o[4], o[5], o[6]
end
local function Say(who, text) if A.ear.events.CHAT_MSG_CHANNEL then Ear("CHAT_MSG_CHANNEL", text, who) end end
local function Tick() now = now + 1 local o = _G.this _G.this = A.ear A.ear:GetScript("OnUpdate")() _G.this = o end
Say("Alda", "LFM ZG need tank")
ok(table.getn(A.queue) == 1 and A.ear:IsShown(), "a line waits its turn")
Tick()
ok(A.rows[1] and A.rows[1].what == "Zul'Gurub" and not A.ear:IsShown(), "read, and the reader sleeps again")
Say(UnitName("player"), "LFM ZG need tank")
ok(not A.queue[1], "your own adverts are left out")
Ear("PLAYER_REGEN_DISABLED")
for i = 1, 50 do Say("Spam" .. i, "LFM ZG need healer " .. i) end
ok(not A.ear:IsShown() and table.getn(A.queue) == 40 and table.getn(A.rows) == 1, "in a fight nothing is read, the newest 40 wait")
Ear("PLAYER_REGEN_ENABLED")
ok(A.ear:IsShown(), "read after the fight")
for i = 1, 40 do Tick() end
ok(table.getn(A.rows) == 41 and not A.queue[1], "all of them")

-- the same words again: one row, moved to the top, not read again
A.Clear()
A.Take("Alda", "LFM ZG need tank") A.Take("Bram", "LFM BWL need tank")
local parses, Parse = 0, A.words.Parse
A.words.Parse = function(t) parses = parses + 1 return Parse(t) end
now = now + 60
A.Take("Alda", "LFM ZG need tank")
ok(parses == 0 and table.getn(A.rows) == 2 and A.rows[1].name == "Alda" and A.rows[1].at == now, "said again: moved to the top without reading it again")
A.words.Parse = Parse
A.Take("Alda", "LFM AQ20 need tank")
ok(table.getn(A.rows) == 2 and A.rows[1].what == "Ruins of Ahn'Qiraj", "a new advert replaces the old one")
now = now + 31 * 60
A.Purge(now)
ok(not A.rows[1] and next(A.by) == nil, "old adverts go")
for i = 1, 260 do A.Take("Many" .. i, "LFM ZG need tank " .. i) end
ok(table.getn(A.rows) == 200 and A.lastN <= 301, "never more than 200 kept")

-- window, filters, search
A.Clear()
A.tab, A.side, A.role, A.find = "PVE", "", "", ""
A.Show()
local F = A.frame
ok(A.Shown() and F:GetPoint() ~= nil, "the window opens in a place")
A.Take("Alda", "LFM MC need tank") A.Take("Bram", "LFM BWL need healer") A.Take("Cato", "60 mage LFG MC") A.Take("Dina", "WTB Arcane Crystal")
A.Paint(true)
ok(F.rows[1].row and F.rows[1].row.name == "Cato" and F.rows[3].row and not F.rows[4].row, "the groups list, newest first")
A.side = "LFM"
ok(table.getn(A.List()) == 2, "only those who need players")
A.role = "heal"
ok(table.getn(A.List()) == 1 and A.List()[1].name == "Bram", "only those who need a healer")
A.side, A.role, A.find = "", "", "mc"
ok(table.getn(A.List()) == 2, "searching mc finds Molten Core")
A.find = "bram"
ok(table.getn(A.List()) == 1, "a name is found too")
A.find, A.tab = "arcane", "TRADE"
ok(table.getn(A.List()) == 1, "words are found in trade")
A.find, A.tab = "", "PVE"
A.Paint(true)
-- the list holds still under the mouse
_G.MouseIsOver = function(f) return f == F.body end
A.Take("Evan", "LFM ZG need dps")
F.octoEvery()
ok(F.rows[1].row.name == "Cato", "no line moves while the mouse is on the list")
_G.MouseIsOver = function() return false end
F.octoEvery()
ok(F.rows[1].row.name == "Evan", "the new one shows when it leaves")
-- whisper
cfg.sendnow, cfg.whispergroup = "0", "Hi {name}, level {level} for {what}"
A.Whisper(A.rows[1])
ok(not sent and typed and string.find(typed, "^/w Evan Hi Evan, level %d+ for Zul'Gurub$"), "your line waits in the typing box (" .. tostring(typed) .. ")")
cfg.sendnow = "1"
A.Whisper(A.rows[1])
ok(sent and sent[2] == "WHISPER" and sent[3] == "Evan", "or is sent at once when asked")

-- alerts
cfg.alert, cfg.alertrole, cfg.alertwords, cfg.alertpopup, cfg.alertsound = "1", "heal", "", "1", "1"
sounds = 0
A.Take("Finn", "LFM BRD need tank")
ok(sounds == 0, "no alert for another role")
A.Take("Gwen", "LFM BRD need healer")
ok(sounds == 1 and A.toast and A.toast:IsShown() and A.toast.row.name == "Gwen", "a group that needs your role: sound and popup")
now = now + 10
A.Take("Gwen", "LFM BRD need healer last spot")
ok(sounds == 1, "the same player again: not twice in five minutes")
cfg.alertwords = "mc, arcane crystal"
A.Take("Hal", "LFM ZG need healer") 
ok(sounds == 1, "with words: other dungeons stay quiet")
A.Take("Ines", "LFM Molten Core need healer")
now = now + 10
A.Take("Jory", "WTS arcane crystal 40g")
ok(sounds == 3, "mc means Molten Core, and a trade word counts by itself (" .. sounds .. ")")
cfg.alert = "0"

-- the shared chat button
if CB and CB.ToolLines then
  local st = CB.realState
  ok(st.AdvertsOn() and table.getn(CB.ToolLines()) == (st.RaidAvail() and 2 or 1), "the button's menu lists both windows")
  A.Hide()
  CB.PickTool("adverts")
  ok(A.Shown(), "picking Adverts opens it")
  CB.PickTool("adverts")
  ok(not A.Shown(), "and shuts it")
  cfg.enable = "0"
  A.Apply()
  ok(not st.AdvertsOn() and CB.ToolLines()[table.getn(CB.ToolLines())].key == "adverts", "switched off it is still in the right-click menu")
  CB.PickTool("adverts")
  ok(cfg.enable == "1" and A.Shown() and A.words, "picking it there switches it on")
end
A.Test()
ok(table.getn(A.rows) == 9, "nine test adverts (" .. table.getn(A.rows) .. ")")
A.EndTest()
ok(not A.rows[1], "and gone")
A.Hide()
pfUI.env.SendChatMessage = envSend
for k in pairs(cfg) do cfg[k] = keep[k] end
for k, v in pairs(sv) do if k == "OnEvent" then rawset(_G, "ChatFrame_OnEvent", v) else rawset(_G, k, v) end end
A.Apply()
