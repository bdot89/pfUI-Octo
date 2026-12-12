-- Offline test of the login screen code: run tests\run.ps1 (DmorphOcto's LuaHost).
local saved = ""
local cvars = {}
function GetSavedAccountName() return saved end
function SetSavedAccountName(v) saved = v end
function GetCVar(n) return cvars[n] end
function SetCVar(n, v) cvars[n] = string.sub(v or "", 1, 128) end   -- the game keeps 128 letters at most
function RegisterCVar(n, d) if cvars[n] == nil then cvars[n] = d end end
function GetServerName() return "Octo" end
local function widget(name)
  local w = { text = "", shown = true }
  function w:SetText(t) self.text = t end
  function w:GetText() return self.text end
  function w:Show() self.shown = true end
  function w:Hide() self.shown = false end
  function w:Enable() end
  function w:Disable() end
  function w:SetTexture() end
  function w:SetTexCoord() end
  function w:SetFocus() end
  function w:GetName() return name end
  return w
end
setmetatable(_G, { __index = function(t, k)
  if type(k) == "string" and (string.find(k, "^OctoAcct") or string.find(k, "^AccountLogin")) then
    local w = widget(k); rawset(t, k, w); return w
  end
end })
function getglobal(n) return _G[n] end

dofile("AccountLogin.lua")

local fails = 0
local function check(ok, msg) if not ok then fails = fails + 1; print("FAIL " .. msg) else print("ok   " .. msg) end end

-- bad data: name without password, ~ to a missing entry, ~ with junk, empty entries
saved = "alpha secret1;bravo;charlie ~1 2;delta ~9;;echo ~x;foxtrot pw2 abc;alpha dup;"
check(pcall(Autologin_Load), "bad entries do not crash")
check(table.getn(Autologin_Table) == 3, "kept alpha, charlie, foxtrot (" .. table.getn(Autologin_Table) .. ")")
check(Autologin_Table[2].password == "secret1" and Autologin_Table[2].character == "2", "~1 resolves, char kept")
check(Autologin_Table[3].character == "-", "junk char index dropped")

-- many accounts
for i = 1, 150 do Autologin_Save("acct" .. i, "pw" .. math.mod(i, 7)) end
Autologin_Load()
check(table.getn(Autologin_Table) == 153, "150 more accounts saved (" .. table.getn(Autologin_Table) .. ")")
check(not string.find(saved, "~1%d%d"), "no ~ reference above 99 (Patch-c reads two digits)")
-- Patch-c's own parser must still read our string without errors
local old = {}
local okOld = pcall(function()
  for n, p, c in string.gfind(saved, "(%S+) (%S+) *(%d*);") do
    if string.find(p, "~%d") == 1 then p = old[tonumber(string.sub(p, 2, 3))].password end
    table.insert(old, { name = n, password = p })
  end
end)
check(okOld and table.getn(old) == 153, "Patch-c parser still reads it after undo")

-- awkward passwords are kept (11 Dec 2026: a typed account was silently refused)
local before = table.getn(Autologin_Table)
Autologin_Save("bank1", "pass\0\0\0"); Autologin_Save("bank2", "a b;c%d"); Autologin_Save("bank3", "~7x")
Autologin_Load()
local got = {}
for i = 1, table.getn(Autologin_Table) do got[Autologin_Table[i].name] = Autologin_Table[i].password end
check(got.bank1 == "pass", "null bytes dropped, account kept")
check(got.bank2 == "a b;c%d", "space ; % kept")
check(got.bank3 == "~7x", "leading ~ kept")
check(table.getn(Autologin_Table) == before + 3, "all three saved")
Autologin_Save("bank4", "\0\0"); check(OctoAcct.saveProblem ~= nil, "empty password is reported, not silent")
for _, n in ipairs({ "bank1", "bank2", "bank3" }) do
  for i = 1, table.getn(Autologin_Table) do if Autologin_Table[i].name == n then table.remove(Autologin_Table, i) break end end
end
Autologin_Save()
-- refuse spaces
Autologin_Save("bad name", "x"); Autologin_Load()
check(table.getn(Autologin_Table) == 153, "name with a space refused")

-- UI + character map + in-game info
check(pcall(Autologin_UpdateUI), "UpdateUI runs")
OctoAcct.current = "alpha"
GetNumCharacters = function() return 2 end
GetCharacterInfo = function(i) if i == 1 then return "Thrall", "Orc", "Shaman", 60 end return "Jaina", "Human", "Mage", 42 end
check(pcall(OctoAcct_RecordCharacters), "record characters")
cvars.octoAcctInfo = "Octo:Thrall:H:1234567:1:Horde Guild:Shaman:60:1;Octo:Jaina:A:50:0::Mage:42:1"
OctoAcct_LoadData()
Autologin_OnNameUpdate("alpha")
check(OctoAcctChar1Name.text ~= "" and OctoAcctChar1Gold.text ~= "", "character line filled")
check(OctoAcctChar1Guild.text == "<Horde Guild>", "guild shown")
check(OctoAcctRow1CountH.text == 1 and OctoAcctRow1CountA.text == 1, "crest counts")
check(string.find(OctoAcctTotal.text, "123") ~= nil, "total gold " .. OctoAcctTotal.text)
-- reorder
local first, second = Autologin_Table[1].name, Autologin_Table[2].name
OctoAcct_Move(1, 1)
Autologin_Load()
check(Autologin_Table[1].name == second and Autologin_Table[2].name == first, "move down swaps and saves")
check(pcall(OctoAcct_Move, 1, -1) and pcall(OctoAcct_Move, 999, 1) and pcall(OctoAcct_Move, nil, 1), "moves past the ends are ignored")
-- many accounts x 10 characters survive the 128-letter CVar limit
GetNumCharacters = function() return 10 end
GetCharacterInfo = function(i) return "Longcharactername" .. i, "Orc", "Warrior", 60 end
for a = 1, 12 do OctoAcct.current = "account" .. a; OctoAcct_RecordCharacters() end
OctoAcct_LoadData()
local all = true
for a = 1, 12 do local l = OctoAcct.map["account" .. a]; if not l or table.getn(l) ~= 10 then all = false end end
check(all and OctoAcct.map["alpha"] ~= nil, "12 accounts x 10 characters kept after reload")
-- broken map / info strings
cvars.octoAcctMap = "=;x=::::,;;=="; cvars.octoAcctInfo = ":::;;a"
check(pcall(OctoAcct_LoadData) and pcall(Autologin_UpdateUI), "broken map/info do not crash")
-- no ClassicAPI on the glue screen
GetCVar, SetCVar, RegisterCVar = nil, nil, nil
check(pcall(OctoAcct_LoadData) and pcall(Autologin_UpdateUI) and pcall(OctoAcct_RecordCharacters), "works without GetCVar")
print(fails == 0 and "ALL PASSED" or (fails .. " FAILED"))
