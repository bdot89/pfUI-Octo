-- OctoAccounts login screen (patch-l.mpq). Replaces Patch-c's Autologin list.
-- Lua 5.0, glue screen: only GetSavedAccountName / SetSavedAccountName are certain here.
-- GetCVar / SetCVar / RegisterCVar come from ClassicAPI when it is loaded; every use is guarded.
--
-- accountName keeps Patch-c's format ("name password [charIndex];", "~N" = same password as entry N)
-- so deleting patch-l.mpq gives the old list back unharmed.
-- octoAcctMap (written here at character select): which characters live on which account.
-- octoAcctInfo (written in game by AddOns\OctoAccounts): gold, new mail, guild, faction per character.

Autologin_Table = {}
Autologin_SelectedIdx = nil;
Autologin_CurrentPage = 0;
Autologin_PageSize = 6;
Autologin_LimitReached = false;

OctoAcct = { top = 0, rows = 6, chars = 10, map = {}, info = {}, current = nil, removeArmed = nil, saveFailed = false }
local OA = OctoAcct

local function trim(s) return (string.gsub(s or "", "^%s*(.-)%s*$", "%1")) end
local function clean(s) return (string.gsub(s or "", "[;=,:|\"\r\n]", "")) end
local function lower(s) return string.lower(s or "") end

-- CVar helpers (ClassicAPI on the glue screen); nil / false when the client has no such call
-- The game keeps at most 128 letters of a CVar in Config.wtf (12 Dec 2026: longer lists came back cut or empty
-- after a restart), so every value is stored in pieces: name1..nameN of 120 letters, nameN holds the count.
local CHUNK, MAXCHUNKS = 120, 80
local function rawGet(name)
  if type(RegisterCVar) == "function" then pcall(RegisterCVar, name, "") end
  local ok, v = pcall(GetCVar, name)
  if ok and type(v) == "string" then return v end
  return nil
end
local function rawSet(name, value)
  if type(RegisterCVar) == "function" then pcall(RegisterCVar, name, "") end
  return (pcall(SetCVar, name, value))
end
local function cvGet(name)
  if type(GetCVar) ~= "function" then return nil end
  local n = tonumber(rawGet(name .. "N") or "")
  if not n then return rawGet(name) end          -- old single-line value (may be cut)
  local parts = {}
  for i = 1, math.min(n, MAXCHUNKS) do table.insert(parts, rawGet(name .. i) or "") end
  return table.concat(parts, "")
end
local function cvSet(name, value)
  if type(SetCVar) ~= "function" then return false end
  value = value or ""
  local n = math.min(math.ceil(string.len(value) / CHUNK), MAXCHUNKS)
  local oldn = tonumber(rawGet(name .. "N") or "") or 0
  for i = 1, n do rawSet(name .. i, string.sub(value, (i - 1) * CHUNK + 1, i * CHUNK)) end
  for i = n + 1, oldn do rawSet(name .. i, "") end
  rawSet(name, "")
  return rawSet(name .. "N", tostring(n))
end
function OctoAcct_HasCVars() return type(GetCVar) == "function" and type(SetCVar) == "function" end

---------------------------------------------------------------------------
-- saved accounts (never crashes on bad entries: they are skipped)
---------------------------------------------------------------------------
function Autologin_Load()
  Autologin_Table = {};
  local ok, val = pcall(GetSavedAccountName)
  if not ok or type(val) ~= "string" then val = "" end
  local seen = {}
  for entry in string.gfind(val .. ";", "([^;]*);") do
    local words = {}
    for w in string.gfind(entry, "(%S+)") do table.insert(words, w) end
    local n, p, c = words[1], words[2], words[3]
    if n and p and string.sub(p, 1, 1) == "~" then
      local ref = tonumber(string.sub(p, 2))
      local r = ref and Autologin_Table[ref]
      p = r and r.password or nil
    elseif p then
      p = OctoAcct_Decode(p)
    end
    if n then n = OctoAcct_Decode(n) end
    if c and not string.find(c, "^%d+$") then c = nil end
    if n and p and p ~= "" and not seen[lower(n)] then
      seen[lower(n)] = true
      table.insert(Autologin_Table, { name = n, password = p, character = c or "-" });
    end
  end
end

-- (11 Dec 2026, user: an account typed in and logged into was never kept) the password box can hand back null
-- bytes, and the old format can't hold a space or ";": the save refused such an account WITHOUT A WORD. Now null
-- bytes are dropped, and space, ";", "%" and a leading "~" are stored as %20 %3B %25 %7E (Patch-c, after an undo,
-- only gets those few passwords wrong - it never crashes on them). A refusal is shown in the panel.
function OctoAcct_Encode(s)
  s = string.gsub(s, "%%", "%%25")
  s = string.gsub(s, " ", "%%20")
  s = string.gsub(s, ";", "%%3B")
  s = string.gsub(s, "^~", "%%7E")
  return s
end
function OctoAcct_Decode(s)
  return (string.gsub(s, "%%(%x%x)", function(h) return string.char(tonumber(h, 16)) end))
end

function Autologin_Save(name, password)
  OA.saveProblem = nil
  if name then name = string.gsub(trim(name), "%z", "") end
  if password then password = string.gsub(password, "%z", "") end
  if name and string.find(name, "[%s;]") then
    OA.saveProblem = "Not saved: an account name has no spaces."
    name = nil
  end
  if name and name ~= "" and (not password or password == "") then
    OA.saveProblem = "Not saved: the game gave no password for " .. name .. ". Type it again and press Login."
  end
  if name and password and name ~= "" and password ~= "" then
    local exists = false;
    for i = 1, table.getn(Autologin_Table) do
      if lower(Autologin_Table[i].name) == lower(name) then
        exists = true;
        Autologin_Table[i].name = name;
        Autologin_Table[i].password = password;
      end
    end
    if not exists then
      table.insert(Autologin_Table, { name = name, password = password, character = "-" });
    end
  end

  if table.getn(Autologin_Table) == 0 then
    pcall(SetSavedAccountName, '');
    OA.saveFailed = false
    return;
  end

  local parts = {}
  for i = 1, table.getn(Autologin_Table) do
    local r = Autologin_Table[i];
    local pw = r.password;
    -- Patch-c reads "~N" with two digits at most, so only point at entries 1..99
    for j = 1, math.min(i - 1, 99) do
      if Autologin_Table[j].password == r.password then pw = '~' .. j; break end
    end
    if string.sub(pw, 1, 1) ~= '~' or pw == r.password then pw = OctoAcct_Encode(r.password) end
    local s = OctoAcct_Encode(r.name) .. ' ' .. pw
    if r.character ~= "-" and r.character then s = s .. ' ' .. r.character end
    table.insert(parts, s .. ';')
  end
  local savedVar = table.concat(parts, "")
  pcall(SetSavedAccountName, savedVar);
  local ok, back = pcall(GetSavedAccountName)
  OA.saveFailed = not (ok and back == savedVar)
  Autologin_LimitReached = OA.saveFailed
end

---------------------------------------------------------------------------
-- character map (account -> characters) and in-game info
---------------------------------------------------------------------------
local HORDE = { ["Orc"] = 1, ["Undead"] = 1, ["Scourge"] = 1, ["Tauren"] = 1, ["Troll"] = 1, ["Goblin"] = 1 }
local CLASS_COLOR = {
  ["Warrior"] = "c79c6e", ["Paladin"] = "f58cba", ["Hunter"] = "abd473", ["Rogue"] = "fff569",
  ["Priest"] = "ffffff", ["Shaman"] = "0070de", ["Mage"] = "69ccf0", ["Warlock"] = "9482c9", ["Druid"] = "ff7d0a",
}

function OctoAcct_LoadData()
  OA.map, OA.info = {}, {}
  local m = cvGet("octoAcctMap") or ""
  for entry in string.gfind(m, "([^;]+)") do
    local _, _, acct, rest = string.find(entry, "^([^=]+)=(.*)$")
    if acct then
      local list = {}
      for ch in string.gfind(rest, "([^,]+)") do
        local f = {}
        for v in string.gfind(ch .. ":", "([^:]*):") do table.insert(f, v) end
        if f[2] and f[2] ~= "" then
          table.insert(list, { realm = f[1], name = f[2], race = f[3] or "", class = f[4] or "", level = tonumber(f[5]) or 0 })
        end
      end
      OA.map[lower(acct)] = list
    end
  end
  local s = cvGet("octoAcctInfo") or ""
  for entry in string.gfind(s, "([^;]+)") do
    local f = {}
    for v in string.gfind(entry .. ":", "([^:]*):") do table.insert(f, v) end
    if f[2] and f[2] ~= "" then
      OA.info[lower(f[1]) .. "/" .. lower(f[2])] = {
        faction = f[3], money = tonumber(f[4]) or 0, mail = (f[5] == "1"), guild = f[6] or "",
        class = f[7], level = tonumber(f[8]), time = tonumber(f[9]) or 0,
      }
      OA.info["*/" .. lower(f[2])] = OA.info[lower(f[1]) .. "/" .. lower(f[2])]
    end
  end
end

local function saveMap()
  local parts = {}
  for acct, list in pairs(OA.map) do
    local chars = {}
    for i = 1, table.getn(list) do
      local c = list[i]
      table.insert(chars, clean(c.realm) .. ":" .. clean(c.name) .. ":" .. clean(c.race) .. ":" .. clean(c.class) .. ":" .. (c.level or 0))
    end
    table.insert(parts, clean(acct) .. "=" .. table.concat(chars, ","))
  end
  cvSet("octoAcctMap", table.concat(parts, ";"))
end

-- called at character select: remember this account's characters (no game addon needed for this part)
function OctoAcct_RecordCharacters()
  if not OA.current or type(GetNumCharacters) ~= "function" then return end
  OctoAcct_LoadData()
  local realm = GetServerName() or ""
  local keep = {}
  local old = OA.map[lower(OA.current)] or {}
  for i = 1, table.getn(old) do
    if old[i].realm ~= realm then table.insert(keep, old[i]) end   -- other realms stay
  end
  for i = 1, GetNumCharacters() do
    local name, race, class, level = GetCharacterInfo(i)
    if name and name ~= "" then
      table.insert(keep, { realm = realm, name = name, race = race or "", class = class or "", level = level or 0 })
    end
  end
  OA.map[lower(OA.current)] = keep
  saveMap()
end

local function charInfo(c)
  return OA.info[lower(c.realm) .. "/" .. lower(c.name)] or OA.info["*/" .. lower(c.name)]
end
local function charFaction(c)
  local i = charInfo(c)
  if i and (i.faction == "H" or i.faction == "A") then return i.faction end
  if HORDE[c.race] then return "H" end
  if c.race and c.race ~= "" then return "A" end
  return nil
end

function OctoAcct_Money(copper)
  copper = copper or 0
  local g = math.floor(copper / 10000)
  local s = math.floor(math.mod(copper, 10000) / 100)
  local c = math.mod(copper, 100)
  local t = ""
  if g > 0 then t = g .. "|cffffd700g|r " end
  if g > 0 or s > 0 then t = t .. s .. "|cffc7c7cfs|r " end
  return t .. c .. "|cffeda55fc|r"
end

local function setCrest(tex, f)
  if f == "H" then
    tex:SetTexture("Interface\\TargetingFrame\\UI-PVP-Horde"); tex:SetTexCoord(0.03, 0.66, 0, 0.62); tex:Show()
  elseif f == "A" then
    tex:SetTexture("Interface\\TargetingFrame\\UI-PVP-Alliance"); tex:SetTexCoord(0.03, 0.66, 0, 0.62); tex:Show()
  else
    tex:Hide()
  end
end

local function summary(acct)
  local list = OA.map[lower(acct)] or {}
  local h, a, gold, mail = 0, 0, 0, false
  local known = false
  for i = 1, table.getn(list) do
    local f = charFaction(list[i])
    if f == "H" then h = h + 1 elseif f == "A" then a = a + 1 end
    local inf = charInfo(list[i])
    if inf then gold = gold + inf.money; known = true; if inf.mail then mail = true end end
  end
  return list, h, a, gold, mail, known
end

---------------------------------------------------------------------------
-- UI
---------------------------------------------------------------------------
function Autologin_SelectAccount(idx)
  local r = Autologin_Table[idx]
  if not r then return end
  AccountLoginAccountEdit:SetText(r.name);
  AccountLoginPasswordEdit:SetText(r.password);
end

function Autologin_OnNameUpdate(name)
  Autologin_SelectedIdx = nil;
  for i = 1, table.getn(Autologin_Table) do
    if lower(Autologin_Table[i].name) == lower(name) then Autologin_SelectedIdx = i; end
  end
  if Autologin_SelectedIdx then
    if Autologin_SelectedIdx <= OA.top then OA.top = Autologin_SelectedIdx - 1 end
    if Autologin_SelectedIdx > OA.top + OA.rows then OA.top = Autologin_SelectedIdx - OA.rows end
  end
  OA.removeArmed = nil
  Autologin_UpdateUI();
end

function Autologin_UpdateUI()
  local n = table.getn(Autologin_Table)
  if OA.top > n - OA.rows then OA.top = math.max(0, n - OA.rows) end
  local total = 0
  for i = 1, n do
    local _, _, _, gold = summary(Autologin_Table[i].name)
    total = total + gold
  end
  OctoAcctCount:SetText(n == 1 and "1 account" or (n .. " accounts"))
  OctoAcctTotal:SetText(total > 0 and OctoAcct_Money(total) or "")

  for i = 1, OA.rows do
    local row = getglobal("OctoAcctRow" .. i)
    local idx = OA.top + i
    local r = Autologin_Table[idx]
    if not r then
      row:Hide()
    else
      row.index = idx
      row:Show()
      local list, h, a, gold, mail = summary(r.name)
      getglobal(row:GetName() .. "Name"):SetText(r.name)
      local sub = ""
      local nc = table.getn(list)
      if nc == 0 then
        sub = "|cff808080no characters seen yet|r"
      else
        sub = nc .. (nc == 1 and " character" or " characters")
        if r.character ~= "-" then sub = sub .. "  |cff80c0ffauto-enter|r" end
      end
      getglobal(row:GetName() .. "Sub"):SetText(sub)
      getglobal(row:GetName() .. "Gold"):SetText(gold > 0 and OctoAcct_Money(gold) or "")
      local ch = getglobal(row:GetName() .. "CrestH")
      local ca = getglobal(row:GetName() .. "CrestA")
      if h > 0 then setCrest(ch, "H"); getglobal(row:GetName() .. "CountH"):SetText(h) else ch:Hide(); getglobal(row:GetName() .. "CountH"):SetText("") end
      if a > 0 then setCrest(ca, "A"); getglobal(row:GetName() .. "CountA"):SetText(a) else ca:Hide(); getglobal(row:GetName() .. "CountA"):SetText("") end
      if idx > 1 then getglobal(row:GetName() .. "MoveUp"):Enable() else getglobal(row:GetName() .. "MoveUp"):Disable() end
      if idx < n then getglobal(row:GetName() .. "MoveDown"):Enable() else getglobal(row:GetName() .. "MoveDown"):Disable() end
      if mail then getglobal(row:GetName() .. "Mail"):Show() else getglobal(row:GetName() .. "Mail"):Hide() end
      if Autologin_SelectedIdx == idx then
        getglobal(row:GetName() .. "Sel"):Show(); getglobal(row:GetName() .. "Bar"):Show()
      else
        getglobal(row:GetName() .. "Sel"):Hide(); getglobal(row:GetName() .. "Bar"):Hide()
      end
    end
  end
  if OA.top > 0 then OctoAcctUp:Enable() else OctoAcctUp:Disable() end
  if OA.top + OA.rows < n then OctoAcctDown:Enable() else OctoAcctDown:Disable() end

  OctoAcct_UpdateDetail()

  local note = ""
  if OA.saveProblem then
    note = "|cffff5050" .. OA.saveProblem .. "|r"
  elseif OA.saveFailed then
    note = "|cffff5050The game did not keep the whole account list. Remove an account you no longer use.|r"
  elseif not OctoAcct_HasCVars() then
    note = "|cffffc040Characters, gold and mail need ClassicAPI on the login screen.|r"
  elseif n == 0 then
    note = "Type an account name and password, then Login. It is remembered here."
  end
  OctoAcctNote:SetText(note)
  if OA.removeArmed then OctoAcctRemove:SetText("Sure? Click again") else OctoAcctRemove:SetText("Remove") end
end

function OctoAcct_UpdateDetail()
  local r = Autologin_SelectedIdx and Autologin_Table[Autologin_SelectedIdx]
  local list = r and (OA.map[lower(r.name)] or {}) or {}
  if not r then
    OctoAcctDetailTitle:SetText("|cff808080Pick an account|r")
  elseif table.getn(list) == 0 then
    OctoAcctDetailTitle:SetText(r.name .. "  |cff808080- log in once to see its characters|r")
  else
    OctoAcctDetailTitle:SetText(r.name)
  end
  for i = 1, OA.chars do
    local line = getglobal("OctoAcctChar" .. i)
    local c = list[i]
    if not c then
      line:Hide()
    else
      line:Show()
      local inf = charInfo(c)
      setCrest(getglobal(line:GetName() .. "Crest"), charFaction(c))
      local col = CLASS_COLOR[c.class] or "ffffff"
      local lvl = (inf and inf.level) or c.level or 0
      getglobal(line:GetName() .. "Name"):SetText("|cff" .. col .. c.name .. "|r |cffa0a0a0" .. lvl .. "|r")
      local g = (inf and inf.guild ~= "") and ("<" .. inf.guild .. ">") or ""
      getglobal(line:GetName() .. "Guild"):SetText(g)
      getglobal(line:GetName() .. "Gold"):SetText(inf and OctoAcct_Money(inf.money) or "|cff606060?|r")
      if inf and inf.mail then getglobal(line:GetName() .. "Mail"):Show() else getglobal(line:GetName() .. "Mail"):Hide() end
    end
  end
end

function OctoAcctRow_OnClick()
  local idx = this.index
  if not idx then return end
  Autologin_SelectAccount(idx)
end

function OctoAcctRow_Play()
  local idx = this:GetParent().index
  if not idx then return end
  Autologin_SelectAccount(idx)
  AccountLogin_Login()
end

-- swaps an account with its neighbour (dir -1 = up, 1 = down) and saves the new order
function OctoAcct_Move(idx, dir)
  local n = table.getn(Autologin_Table)
  if not idx or not dir then return end
  local to = idx + dir
  if idx < 1 or idx > n or to < 1 or to > n then return end
  local selName = Autologin_SelectedIdx and Autologin_Table[Autologin_SelectedIdx] and Autologin_Table[Autologin_SelectedIdx].name
  Autologin_Table[idx], Autologin_Table[to] = Autologin_Table[to], Autologin_Table[idx]
  Autologin_Save()
  Autologin_SelectedIdx = nil
  for i = 1, n do
    if selName and Autologin_Table[i].name == selName then Autologin_SelectedIdx = i end
  end
  if to <= OA.top then OA.top = to - 1 end
  if to > OA.top + OA.rows then OA.top = to - OA.rows end
  OA.removeArmed = nil
  Autologin_UpdateUI()
end

-- hover tooltips (GlueTooltip from GlueTooltip.xml; plain text with colour codes, one string)
local TIPS = {
  Play = { "Play", "Log in to this account now." },
  MoveUp = { "Move up", "Moves this account one place up the list." },
  MoveDown = { "Move down", "Moves this account one place down the list." },
  OctoAcctAdd = { "Add account", "Clears the boxes. Type the account name and password, then Login: it is remembered here." },
  OctoAcctClearChar = { "No auto-enter", "Stops this account going straight into the game with its saved character. You pick at character select again." },
  OctoAcctRemove = { "Remove", "Forgets the picked account and its password on this PC. Click twice to be sure." },
  OctoAcctUp = { "Scroll up", "Or use the mouse wheel." },
  OctoAcctDown = { "Scroll down", "Or use the mouse wheel." },
}

function OctoAcct_ShowTip(title, body)
  if not GlueTooltip then return end
  local text = "|cffffd100" .. title .. "|r"
  if body and body ~= "" then text = text .. "\n|cffffffff" .. body .. "|r" end
  GlueTooltip:ClearAllPoints()
  GlueTooltip:SetPoint("BOTTOMLEFT", this, "TOPRIGHT", 4, 4)
  local fs = getglobal(GlueTooltip:GetName() .. "TextLeft1")
  if fs.SetWidth then fs:SetWidth(0) end
  fs:SetText(text)
  if fs:GetWidth() > 260 and fs.SetWidth then fs:SetWidth(260); fs:SetText(text) end
  fs:Show()
  GlueTooltip:SetWidth(fs:GetWidth() + 25)
  GlueTooltip:SetHeight(fs:GetHeight() + 20)
  GlueTooltip:Show()
end

function OctoAcct_OnEnter()
  local name = this:GetName() or ""
  local key = TIPS[name] and name or string.gsub(name, "^OctoAcctRow%d+", "")
  local t = TIPS[key]
  if t then OctoAcct_ShowTip(t[1], t[2]) end
end

function OctoAcctRow_OnEnter()
  local r = this.index and Autologin_Table[this.index]
  if not r then return end
  local list, h, a, gold, mail = summary(r.name)
  local body = "Click to pick it, double-click or Play to log in."
  local nc = table.getn(list)
  if nc > 0 then
    body = body .. "\n\n" .. nc .. (nc == 1 and " character" or " characters")
    if h > 0 then body = body .. "  |cffff5050" .. h .. " Horde|r" end
    if a > 0 then body = body .. "  |cff4f9dff" .. a .. " Alliance|r" end
    if gold > 0 then body = body .. "\nGold: " .. OctoAcct_Money(gold) end
    if mail then body = body .. "\n|cff40ff40New mail waiting|r" end
  end
  if r.character ~= "-" then body = body .. "\n|cff80c0ffGoes straight into the game (auto-enter).|r" end
  OctoAcct_ShowTip(r.name, body)
end

function OctoAcct_HideTip() if GlueTooltip then GlueTooltip:Hide() end end

function OctoAcct_Scroll(delta)
  OA.top = OA.top - delta
  if OA.top < 0 then OA.top = 0 end
  Autologin_UpdateUI()
end

function OctoAcct_Add()
  Autologin_SelectedIdx = nil
  AccountLoginAccountEdit:SetText("")
  AccountLoginPasswordEdit:SetText("")
  AccountLogin_FocusAccountName()
  Autologin_UpdateUI()
end

function Autologin_OnLogin()
  local name = trim(AccountLoginAccountEdit:GetText());
  local password;
  -- GetText() on the password box can return null bytes on this client: use the stored one for saved accounts
  local sel = Autologin_SelectedIdx and Autologin_Table[Autologin_SelectedIdx]
  if sel and lower(sel.name) == lower(name) then
    password = sel.password;
  else
    password = AccountLoginPasswordEdit:GetText();
  end
  OA.current = name
  OA.currentPassword = password
  Autologin_Save(name, password);
  Autologin_OnNameUpdate(name);
  DefaultServerLogin(name, password);
  Autologin_Load();
  Autologin_UpdateUI();
end

function AutologinAccountButton_OnClick() OctoAcctRow_OnClick() end
function AutologinAccountButton_OnDoubleClick() OctoAcctRow_OnClick(); AccountLogin_Login() end

function Autologin_RemoveAccount()
  if not Autologin_SelectedIdx then return end
  if not OA.removeArmed then
    OA.removeArmed = Autologin_SelectedIdx
    Autologin_UpdateUI()
    return
  end
  local r = Autologin_Table[Autologin_SelectedIdx]
  table.remove(Autologin_Table, Autologin_SelectedIdx);
  if r and OA.map[lower(r.name)] then OA.map[lower(r.name)] = nil; saveMap() end
  OA.removeArmed = nil
  Autologin_SelectedIdx = nil
  Autologin_Save();
  AccountLoginAccountEdit:SetText("");
  AccountLoginPasswordEdit:SetText("");
  Autologin_UpdateUI();
end

function Autologin_ClearCharacter()
  if not Autologin_SelectedIdx or not Autologin_Table[Autologin_SelectedIdx] then return end
  Autologin_Table[Autologin_SelectedIdx].character = '-';
  Autologin_Save();
  Autologin_UpdateUI();
end

function Autologin_NextPage() OctoAcct_Scroll(-OA.rows) end
function Autologin_PrevPage() OctoAcct_Scroll(OA.rows) end

-- CharacterSelect.lua (Patch-c) defines Autologin_OnCharactersLoad; record characters before it runs
local function hookCharSelect()
  if OA.hooked or type(Autologin_OnCharactersLoad) ~= "function" then return end
  OA.hooked = true
  local orig = Autologin_OnCharactersLoad
  Autologin_OnCharactersLoad = function()
    pcall(OctoAcct_RecordCharacters)
    -- Patch-c's version reloads the table; keep the selection pointing at the account we logged in with
    Autologin_Load()
    -- the login worked: save the list once more, so this account stays for good (only Remove takes it out)
    if OA.current and OA.currentPassword then pcall(Autologin_Save, OA.current, OA.currentPassword) end
    if OA.current then
      for i = 1, table.getn(Autologin_Table) do
        if lower(Autologin_Table[i].name) == lower(OA.current) then Autologin_SelectedIdx = i end
      end
    end
    return orig()
  end
end

-- Vanilla code

FADE_IN_TIME = 2;
DEFAULT_TOOLTIP_COLOR = { 0.8, 0.8, 0.8, 0.09, 0.09, 0.09 };
MAX_PIN_LENGTH = 10;

function AccountLogin_OnLoad()
  this:SetSequence(0);
  this:SetCamera(0);

  this:RegisterEvent("SHOW_SERVER_ALERT");
  this:RegisterEvent("SHOW_SURVEY_NOTIFICATION");

  local versionType, buildType, version, internalVersion, date = GetBuildInfo();
  AccountLoginVersion:SetText(format(TEXT(VERSION_TEMPLATE), versionType,
                                     version, internalVersion, buildType, date));

  local backdropColor = DEFAULT_TOOLTIP_COLOR;
  AccountLoginAccountEdit:SetBackdropBorderColor(backdropColor[1], backdropColor[2], backdropColor[3]);
  AccountLoginAccountEdit:SetBackdropColor(backdropColor[4], backdropColor[5], backdropColor[6]);
  AccountLoginPasswordEdit:SetBackdropBorderColor(backdropColor[1], backdropColor[2], backdropColor[3]);
  AccountLoginPasswordEdit:SetBackdropColor(backdropColor[4], backdropColor[5], backdropColor[6]);

  OctoAcctFrame:SetBackdropColor(0.04, 0.04, 0.06, 0.9);
  OctoAcctFrame:SetBackdropBorderColor(0.85, 0.68, 0.25, 0.9);
end

function AccountLogin_OnShow()
  CurrentGlueMusic = "Sound\\Music\\GlueScreenMusic\\wow_main_theme.mp3";

  AcceptTOS();
  AcceptEULA();
  local serverName = GetServerName();
  if (serverName) then
    AccountLoginRealmName:SetText(serverName);
  else
    AccountLoginRealmName:Hide()
  end

  hookCharSelect()
  pcall(OctoAcct_LoadData)
  Autologin_Load();
  if table.getn(Autologin_Table) ~= 0 then
    local pick = 1
    if OA.current then
      for i = 1, table.getn(Autologin_Table) do
        if lower(Autologin_Table[i].name) == lower(OA.current) then pick = i end
      end
    end
    Autologin_SelectAccount(pick);
  end
  Autologin_UpdateUI();

  if (table.getn(Autologin_Table) == 0) then
    AccountLogin_FocusAccountName();
  else
    AccountLogin_FocusPassword();
  end
end

function AccountLogin_FocusPassword() AccountLoginPasswordEdit:SetFocus(); end

function AccountLogin_FocusAccountName() AccountLoginAccountEdit:SetFocus(); end

function AccountLogin_OnChar() end

function AccountLogin_OnKeyDown()
  if (arg1 == "ESCAPE") then
    if (ConnectionHelpFrame:IsVisible()) then
      ConnectionHelpFrame:Hide();
      AccountLoginUI:Show();
    elseif (SurveyNotificationFrame:IsVisible()) then
      -- do nothing
    else
      AccountLogin_Exit();
    end

  elseif (arg1 == "ENTER") then
    if (not TOSAccepted()) then
      return;
    elseif (TOSFrame:IsVisible() or ConnectionHelpFrame:IsVisible()) then
      return;
    elseif (SurveyNotificationFrame:IsVisible()) then
      AccountLogin_SurveyNotificationDone(1);
    end
    AccountLogin_Login();
  elseif (arg1 == "PRINTSCREEN") then
    Screenshot();
  end
end

function AccountLogin_OnEvent(event)
  if (event == "SHOW_SERVER_ALERT") then
    ServerAlertText:SetText(arg1);
    ServerAlertScrollFrame:UpdateScrollChildRect();
    ServerAlertFrame:Show();
  elseif (event == "SHOW_SURVEY_NOTIFICATION") then
    AccountLogin_ShowSurveyNotification();
  end
end

function AccountLogin_Login()
  PlaySound("gsLogin");
  Autologin_OnLogin();
end

function AccountLogin_Turtle_Armory_Website()
  PlaySound("gsLoginNewAccount");
  LaunchURL(TURTLE_ARMORY_WEBSITE);
end

function AccountLogin_Turtle_Website()
  PlaySound("gsLoginNewAccount");
  LaunchURL(AUTH_TURTLE_WEBSITE);
end

function AccountLogin_Turtle_Knowledge_Database()
  PlaySound("gsLoginNewAccount");
  LaunchURL(TURTLE_KNOWLEDGE_DATABASE_WEBSITE);
end

function AccountLogin_Turtle_Community_Forum()
  PlaySound("gsLoginNewAccount");
  LaunchURL(TURTLE_COMMUNITY_FORUM_WEBSITE);
end

function AccountLogin_Turtle_Discord()
  PlaySound("gsLoginNewAccount");
  LaunchURL(TURTLE_DISCORD_WEBSITE);
end

function AccountLogin_Credits()
  if (not GlueDialog:IsVisible()) then
    PlaySound("gsTitleCredits");
    SetGlueScreen("credits");
  end
end

function AccountLogin_Cinematics()
  if (not GlueDialog:IsVisible()) then
    PlaySound("gsTitleIntroMovie");
    SetGlueScreen("movie");
  end
end

function AccountLogin_Options() PlaySound("gsTitleOptions"); end

function AccountLogin_Exit()
  PlaySound("gsTitleQuit");
  QuitGame();
end

function AccountLogin_ShowSurveyNotification()
  GlueDialog:Hide();
  AccountLoginUI:Hide();
  SurveyNotificationAccept:Enable();
  SurveyNotificationDecline:Enable();
  SurveyNotificationFrame:Show();
end

function AccountLogin_SurveyNotificationDone(accepted)
  SurveyNotificationFrame:Hide();
  SurveyNotificationAccept:Disable();
  SurveyNotificationDecline:Disable();
  SurveyNotificationDone(accepted);
  AccountLoginUI:Show();
end

-- Virtual keypad functions
function VirtualKeypadFrame_OnEvent(event)
  if (event == "PLAYER_ENTER_PIN") then
    for i = 1, 10 do
      getglobal("VirtualKeypadButton" .. i):SetText(getglobal("arg" .. i));
    end
  end
  local xPadding = 5;
  local yPadding = 10;
  local xPos = random(xPadding, GlueParent:GetWidth() - VirtualKeypadFrame:GetWidth() - xPadding);
  local yPos = random(yPadding, GlueParent:GetHeight() - VirtualKeypadFrame:GetHeight() - yPadding);
  VirtualKeypadFrame:SetPoint("TOPLEFT", GlueParent, "TOPLEFT", xPos, -yPos);

  VirtualKeypadFrame:Show();
  VirtualKeypad_UpdateButtons();
end

function VirtualKeypadButton_OnClick()
  local text = VirtualKeypadText:GetText();
  if (not text) then text = ""; end
  VirtualKeypadText:SetText(text .. "*");
  VirtualKeypadFrame.PIN = VirtualKeypadFrame.PIN .. this:GetID();
  VirtualKeypad_UpdateButtons();
end

function VirtualKeypadOkayButton_OnClick()
  local PIN = VirtualKeypadFrame.PIN;
  local numNumbers = strlen(PIN);
  local pinNumber = {};
  for i = 1, MAX_PIN_LENGTH do
    if (i <= numNumbers) then
      pinNumber[i] = strsub(PIN, i, i);
    else
      pinNumber[i] = nil;
    end
  end
  PINEntered(pinNumber[1], pinNumber[2], pinNumber[3], pinNumber[4],
             pinNumber[5], pinNumber[6], pinNumber[7], pinNumber[8],
             pinNumber[9], pinNumber[10]);
  VirtualKeypadFrame:Hide();
end

function VirtualKeypad_UpdateButtons()
  local numNumbers = strlen(VirtualKeypadFrame.PIN);
  if (numNumbers >= 4 and numNumbers <= MAX_PIN_LENGTH) then
    VirtualKeypadOkayButton:Enable();
  else
    VirtualKeypadOkayButton:Disable();
  end
  if (numNumbers == 0) then
    VirtualKeypadBackButton:Disable();
  else
    VirtualKeypadBackButton:Enable();
  end
  if (numNumbers >= MAX_PIN_LENGTH) then
    for i = 1, MAX_PIN_LENGTH do
      getglobal("VirtualKeypadButton" .. i):Disable();
    end
  else
    for i = 1, MAX_PIN_LENGTH do
      getglobal("VirtualKeypadButton" .. i):Enable();
    end
  end
end
