-- Skin any add-on (21 Dec 2026, vibraloop / user): the saved list, which windows are allowed, and a skin that never
-- errors on a window with odd parts. Run by tests\run.lua.
local ok = octo_ok
local C = pfUI_config
local AS = pfUI.addonskin
ok(AS and AS.Read and AS.Skin, "add-on skinner loaded")
if not (AS and AS.Read and AS.Skin) then return end

local keepList, keepOn = C.addonskin.list, C.addonskin.enable

-- the list keeps order and on / off
C.addonskin.list = ""
AS.Add("TestAddonFrame")
AS.Add("OtherAddonFrame")
AS.SetOn("OtherAddonFrame", false)
AS.Add("TestAddonFrame") -- twice: still one entry
local list = AS.Read()
ok(table.getn(list) == 2, "two windows kept, no double (" .. tostring(C.addonskin.list) .. ")")
ok(list[1].name == "TestAddonFrame" and list[1].on and list[2].name == "OtherAddonFrame" and not list[2].on,
  "order and on / off kept: " .. tostring(C.addonskin.list))
AS.Forget("OtherAddonFrame")
ok(C.addonskin.list == "TestAddonFrame:1", "forget takes it off: " .. tostring(C.addonskin.list))
-- an old plain entry (no :1) counts as on
C.addonskin.list = "PlainName"
ok(AS.Read()[1] and AS.Read()[1].on, "a name without :1 reads as on")

-- never pfUI's own, the screen, or chat
ok(not AS.Allowed(UIParent), "UIParent is never skinned")
local own = CreateFrame("Frame", "pfTestOwnFrame", UIParent)
ok(not AS.Allowed(own), "UpsiUI's own frames (pf...) are never skinned")

-- a window with a button, a tick and an unnamed child: skinned without an error, and kept by name
local win = CreateFrame("Frame", "OctoTestAddonWindow", UIParent)
local btn = CreateFrame("Button", "OctoTestAddonWindowOk", win, "UIPanelButtonTemplate")
local chk = CreateFrame("CheckButton", "OctoTestAddonWindowCheck", win, "UICheckButtonTemplate")
local plain = CreateFrame("Frame", nil, win)
C.addonskin.list, C.addonskin.enable = "", "0"
local fine, name = pcall(AS.Take, win)
ok(fine and name == "OctoTestAddonWindow", "picking a window skins it without an error (" .. tostring(name) .. ")")
ok(C.addonskin.enable == "1", "picking a window switches the skinner on")
ok(AS.Find("OctoTestAddonWindow"), "the picked window is on the list")
ok(pcall(AS.Skin, win), "skinning it again is harmless")
-- the top of a child is its window
ok(AS.TopOf(plain) == win, "a part inside leads to its window")
-- an unnamed window cannot be kept
local anon = CreateFrame("Frame", nil, UIParent)
local n1, why = AS.Take(anon)
ok(n1 == nil and type(why) == "string", "an unnamed window is refused with a reason")
-- the slash command with a name that does not exist only says so
ok(pcall(SlashCmdList.PFADDONSKIN, "NoSuchWindowAtAll"), "/pfskin with a missing name does not error")
ok(pcall(SlashCmdList.PFADDONSKIN, "list"), "/pfskin list does not error")
ok(pcall(AS.Apply), "login apply does not error")

C.addonskin.list, C.addonskin.enable = keepList, keepOn
