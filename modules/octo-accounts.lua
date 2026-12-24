if UpsiUI_Skip then return end -- pfUI Octo: login screen account panel, in-game half (11 Dec 2026, from AddOns\OctoAccounts).
-- The login screen (Data\patch-l.mpq, put in by tools\Sync-LoginScreen.ps1 before the game starts) can't run addons;
-- it reads the CVar octoAcctInfo, which the game saves to WTF\Config.wtf. One line per character:
--   realm:name:faction(A/H):copper:newmail(0/1):guild:class:level:time   lines joined with ";"
-- Nothing is written at PLAYER_LOGOUT (on a disconnect unit calls there crash the client). No account names or
-- passwords are touched here: those stay in the game's own accountName CVar on this PC.
pfUI:RegisterModule("octoaccounts", "vanilla:tbc", function ()
  -- the standalone OctoAccounts addon does the same job: let it, if it is on
  if _G.SLASH_OCTOACCOUNTS1 then return end

  local CVAR = "octoAcctInfo"
  local MAX = 200

  local function clean(s) return (string.gsub(s or "", "[;:|\"\r\n]", "")) end

  -- the game keeps at most 128 letters per CVar, so the list is stored in 120-letter pieces octoAcctInfo1..N,
  -- with the count in octoAcctInfoN (same as tools\loginscreen\AccountLogin.lua)
  local CHUNK, MAXCHUNKS = 120, 80
  local function rawGet(n)
    if type(_G.RegisterCVar) == "function" then pcall(_G.RegisterCVar, n, "") end
    local ok, v = pcall(_G.GetCVar, n)
    if ok and type(v) == "string" then return v end
    return nil
  end
  local function rawSet(n, v)
    if type(_G.RegisterCVar) == "function" then pcall(_G.RegisterCVar, n, "") end
    pcall(_G.SetCVar, n, v)
  end

  local function current()
    local n = tonumber(rawGet(CVAR .. "N") or "")
    if not n then return rawGet(CVAR) end
    local parts = {}
    for i = 1, math.min(n, MAXCHUNKS) do table.insert(parts, rawGet(CVAR .. i) or "") end
    return table.concat(parts, "")
  end

  local function store(value)
    local n = math.min(math.ceil(string.len(value) / CHUNK), MAXCHUNKS)
    local oldn = tonumber(rawGet(CVAR .. "N") or "") or 0
    for i = 1, n do rawSet(CVAR .. i, string.sub(value, (i - 1) * CHUNK + 1, i * CHUNK)) end
    for i = n + 1, oldn do rawSet(CVAR .. i, "") end
    rawSet(CVAR, "")
    rawSet(CVAR .. "N", tostring(n))
  end

  local function write()
    if C.global.loginpanel ~= "1" then return end
    local old = current()
    if not old then return end
    local name = (UnitName("player"))
    if not name or name == "" or name == UNKNOWNOBJECT then return end
    local me = clean(GetRealmName()) .. ":" .. clean(name)
    local faction = (UnitFactionGroup("player") == "Horde") and "H" or "A"
    local line = me .. ":" .. faction .. ":" .. (GetMoney() or 0) .. ":" .. (HasNewMail() and "1" or "0")
      .. ":" .. clean((GetGuildInfo("player"))) .. ":" .. clean((UnitClass("player"))) .. ":" .. (UnitLevel("player") or 0)
      .. ":" .. time()
    local lines = { line }
    local key = string.lower(me .. ":")
    for entry in string.gfind(old, "([^;]+)") do
      if string.lower(string.sub(entry, 1, string.len(key))) ~= key then table.insert(lines, entry) end
    end
    while table.getn(lines) > MAX do table.remove(lines) end
    store(table.concat(lines, ";"))
  end

  local f = CreateFrame("Frame")
  local due
  f:RegisterEvent("PLAYER_ENTERING_WORLD")
  f:RegisterEvent("PLAYER_MONEY")
  f:RegisterEvent("UPDATE_PENDING_MAIL")
  f:RegisterEvent("MAIL_CLOSED")
  f:RegisterEvent("PLAYER_GUILD_UPDATE")
  f:RegisterEvent("PLAYER_LEVEL_UP")
  f:RegisterEvent("PLAYER_LOGOUT")
  f:SetScript("OnEvent", function()
    if event == "PLAYER_LOGOUT" then due = nil return end
    due = GetTime() + 2
  end)
  f:SetScript("OnUpdate", function()
    if due and GetTime() >= due then due = nil write() end
  end)

  pfUI.octoAccountsWrite = write
end)
