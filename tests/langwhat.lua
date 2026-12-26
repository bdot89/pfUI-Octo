-- UpsiUI: "What to translate" (26 Dec 2026, Лев: "Why is this addon translating my entire game?"). By itself, one choice a run:
-- LANGWHAT=all | ui | names, LuaHost tests/langwhat.lua. debugstack answers as the client writes it (long paths cut in front).
local what = os.getenv("LANGWHAT") or "ui"
local bad, n = 0, 0
local function is(got, want, t) n = n + 1 if got ~= want then bad = bad + 1 print("FAIL (" .. what .. "): " .. t .. ": got '" .. tostring(got) .. "', want '" .. tostring(want) .. "'") end end
local src = io.open("tests/lang.lua", "r"):read("*a")
-- the stand-ins of tests\lang.lua, up to where it starts the language
local a = string.find(src, "TL.quest = {", 1, true)
local pre = string.gsub(string.sub(src, 1, a - 1), "local bad, n = 0, 0", "local bad, n = 0, 0", 1)
pfUI_config = { global = {} }
if what ~= "all" then
  pfUI_config.global = { langgame = "0", langaddons = "0", langnames = what == "ui" and "0" or "1", langquests = "0" }
end
local TL, ru = assert(loadstring(pre .. "\nreturn TL, ru"))()
TL.Start("ruRU")
local HERE = "...\\AddOns\\UpsiUI\\api\\translate.lua:900: in function `SetText'\n"
local UI, GAME = "Interface\\AddOns\\UpsiUI\\modules\\gui.lua:12: in function `x'", "Interface\\FrameXML\\UIParent.lua:9: in function `y'"
local ADDON, BLIZ = "Interface\\AddOns\\Questie-Octo\\Main Window.lua:5: in main chunk", "Interface\\AddOns\\Blizzard_TalentUI\\Blizzard_TalentUI.lua:5: in function `z'"
local at
debugstack = function() return HERE .. at end
local function Draw(who, s) at = who local fs = CreateFrame("Button"):CreateFontString() fs:SetText(s) return fs.text end
local all, names = what == "all", what ~= "ui"
is(Draw(UI, "Close"), ru["Close"], "UpsiUI's own text")
is(Draw(GAME, "Close"), all and ru["Close"] or "Close", "a text of the game's")
is(Draw(BLIZ, "Close"), all and ru["Close"] or "Close", "a text of one of the game's own add-ons")
is(Draw(ADDON, "Close"), all and ru["Close"] or "Close", "another add-on's text")
is(Draw(GAME, "Valley of Strength"), names and "Аллея Силы" or "Valley of Strength", "a place's name in the game's window")
is(Draw(UI, "Valley of Strength"), names and "Аллея Силы" or "Valley of Strength", "a place's name in ours")
is(GameMenuButtonOptions.text, all and ru["Video Options"] or "Video Options", "a button the game drew before us")
-- tooltips: ours, the game's, and the same one again
at = UI GameTooltip:SetText("Close")
is(GameTooltipTextLeft1.text, ru["Close"], "our tooltip")
at = GAME GameTooltip:SetText("Close")
is(GameTooltipTextLeft1.text, all and ru["Close"] or "Close", "the game's tooltip")
at = UI GameTooltip:AddLine("Close")
is(GameTooltipTextLeft2.text, ru["Close"], "our line under it")
is(GameTooltipTextLeft1.text, all and ru["Close"] or "Close", "... leaves the game's line alone")
at = GAME GameTooltip:SetBagItem(0, 1)
is(GameTooltipTextLeft1.text, all and ru["Soulbound"] or "Soulbound", "an item's tooltip")
-- chat: through our own hook in modules\chat.lua
local ten = "You can only be in 10 channels at a time"
at = "Interface\\AddOns\\UpsiUI\\modules\\chat.lua:1060: in function `AddMessage'\n" .. GAME
ChatFrame1:AddMessage(ten)
is(ChatFrame1.last, all and ru[ten] or ten, "a line of the game's in chat")
at = "Interface\\AddOns\\UpsiUI\\modules\\chat.lua:1060: in function `AddMessage'\n" .. UI
ChatFrame1:AddMessage("Close")
is(ChatFrame1.last, ru["Close"], "a line of ours in chat")
-- an add-on's name, and "Up%s" (runs out in ...) is no part of every word that starts with Up
is(TL.Tr("|cff33b3ffUpsi|cffffffffUI"), "|cff33b3ffUpsi|cffffffffUI", "our own name")
is(TL.Tr("Up 3 min") ~= "Up 3 min", true, "... the text it is meant for")
is(TL.Tr("|cffffd200Map|cff00ff00Target") ~= "|cffffd200Map|cff00ff00Target", true, "(an add-on called like two words)")
TL.Keep("|cffffd200Map|cff00ff00Target")
is(TL.Tr("|cffffd200Map|cff00ff00Target"), "|cffffd200Map|cff00ff00Target", "an add-on's name stays")
print("langwhat " .. what .. ": " .. n - bad .. " passed, " .. bad .. " failed")
os.exit(bad == 0 and 0 or 1)
