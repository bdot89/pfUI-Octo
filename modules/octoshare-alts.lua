if UpsiUI_Skip then return end pfUI:RegisterModule("octoshare-alts", "vanilla", function ()
  -- pfUI Octo :: OctoShare characters (DRAFT, client side). Which characters belong together, for the realm's data bot
  -- (OS.EmitBot: no guild / raid copy). Three stages:
  --   1 one-sided       a character reports the others it knows
  --   2 both sides      the other one reports it back: the bot compares the two lists (the sender is the reporter)
  --   3 across accounts with SuperWoW the accounts playing from one WoW folder share imports\pfui_octoalts.txt
  --   al  ->  "al^<run>^<part>^<parts>^<name.faction.level.class.guild.source,...>"
  --           faction = H | A | ?,  source = a (this account) | p (another account, shared file)
  --   al  ->  "al^<run>^1^1^-"    nothing (any more): the bot drops this character's list
  local OS = pfUI.octoshare
  if not OS or not OS.EmitBot then return end
  local A = {}
  OS.alts = A
  -- (29 Nov 2026, user: "make it on by default on all installs and updates" + "include stage 3") both ON until the
  -- player switches them off on the Data sharing page. Links are shown only on the private page of the boards (the
  -- user and emp), never on Discord or the public pages; stage-3 links are marked "found by SuperWoW (same WoW folder)".
  A.DEFAULT = true      -- stages 1 + 2
  A.DEFAULT_PC = true   -- stage 3 (needs SuperWoW's ImportFile / ExportFile)
  A.FILE = "pfui_octoalts"
  A.KEEP = 90 * 86400   -- a character not played for 90 days drops out
  A.MAX = 20            -- newest first
  A.PART = 180          -- bytes of entries per message (the TW route to a bot leaves about 213)
  A.REPEAT = 7 * 86400  -- an unchanged list is sent again once a week
  A.shared = {}         -- characters of other accounts, read from the shared file (never saved)

  -- keep our own separators and the transport's ("}" bundles, "|" is dropped by the server) out of a value
  local function Clean(s) return (string.gsub(s or "", "[%^|,`%.}~%c]", " ")) end
  local function Realm() return GetRealmName and GetRealmName() or "?" end

  -- account wide, per realm: { on, pc, chars = { [name] = { f, l, c, g, at } }, own = { [name] = see Own } }
  function A.DB()
    pfUI_cache = pfUI_cache or {}
    pfUI_cache.octoalts = pfUI_cache.octoalts or {}
    local r = Realm()
    local d = pfUI_cache.octoalts[r]
    if type(d) ~= "table" then d = {} pfUI_cache.octoalts[r] = d end
    d.chars = d.chars or {}
    return d
  end
  -- per character: what it last sent { text, at } and whether it is left out (skip)
  local function Own()
    local d, me = A.DB(), UnitName("player")
    d.own = d.own or {}
    d.own[me] = d.own[me] or {}
    return d.own[me]
  end
  local function Flag(v, default) if v == nil then return default and true or false end return v and true or false end
  function A.On() return Flag(A.DB().on, A.DEFAULT) end
  function A.PC() return A.On() and Flag(A.DB().pc, A.DEFAULT_PC) and ImportFile ~= nil and ExportFile ~= nil end
  function A.Skipped() return Own().skip and true or false end

  -- note this character; false while the guild name is still loading
  function A.Note()
    if not A.On() or A.Skipped() then return true end
    local g = ""
    if IsInGuild and IsInGuild() then
      g = GetGuildInfo and GetGuildInfo("player")
      if not g or g == "" then return false end
    end
    local f = UnitFactionGroup and UnitFactionGroup("player")
    local _, class = UnitClass("player")
    A.DB().chars[UnitName("player")] = { f = (f == "Horde" and "H") or (f == "Alliance" and "A") or "?",
      l = UnitLevel("player") or 0, c = Clean(class or "?"), g = Clean(g), at = time() }
    return true
  end

  local function Prune(t)
    for name, e in pairs(t) do if time() - (e.at or 0) > A.KEEP then t[name] = nil end end
  end

  -- ------------------------------------------------------------------ stage 3: the shared file
  -- one line "realm|name|faction|level|class|guild|epoch". Every account rewrites its own characters and keeps the other
  -- lines; drop = names of this account to take out (switched off, character left out).
  function A.SyncFile(drop)
    A.shared = {}
    if not ImportFile or not ExportFile then return end
    local pc = A.PC()
    if not pc and not drop then return end
    local ok, text = pcall(ImportFile, A.FILE)
    if not ok or type(text) ~= "string" then text = "" end
    local chars, realm, out, seen = A.DB().chars, Clean(Realm()), {}, {}
    for line in string.gfind(text, "[^\r\n]+") do
      local _, _, r, name, f, l, c, g, at = string.find(line, "^([^|]*)|([^|]+)|([HA?])|(%d+)|([^|]*)|([^|]*)|(%d+)$")
      at = tonumber(at)
      if r and r ~= realm then table.insert(out, line)
      elseif r and not (drop and drop[name]) and not (pc and chars[name]) and not seen[name] and string.len(name) <= 24
        and string.len(g) <= 32 and time() - at <= A.KEEP then
        seen[name] = true
        table.insert(out, line)
        if pc and not A.DB().chars[name] then A.shared[name] = { f = f, l = tonumber(l), c = c, g = g, at = at } end
      end
    end
    if pc then
      for name, e in pairs(chars) do
        table.insert(out, realm .. "|" .. name .. "|" .. e.f .. "|" .. (e.l or 0) .. "|" .. e.c .. "|" .. e.g .. "|" .. math.floor(e.at))
      end
    end
    local new = table.concat(out, "\n")
    if new ~= text then pcall(ExportFile, A.FILE, new) end
  end

  -- ------------------------------------------------------------------ stages 1 + 2: the list for the bot
  function A.Entries()
    local d, me, rows = A.DB(), UnitName("player"), {}
    Prune(d.chars)
    local function Take(t, src)
      for name, e in pairs(t) do
        if name ~= me and not (src == "p" and d.chars[name]) then table.insert(rows, { n = name, e = e, s = src }) end
      end
    end
    Take(d.chars, "a")
    if A.PC() then Take(A.shared, "p") end
    table.sort(rows, function(a, b) if a.e.at ~= b.e.at then return a.e.at > b.e.at end return a.n < b.n end)
    local out = {}
    for i = 1, math.min(table.getn(rows), A.MAX) do
      local e = rows[i].e
      table.insert(out, Clean(rows[i].n) .. "." .. e.f .. "." .. (e.l or 0) .. "." .. Clean(e.c) .. "." .. Clean(e.g) .. "." .. rows[i].s)
    end
    table.sort(out)
    return out
  end

  function A.Parts(entries)
    local parts, cur = {}, ""
    for i = 1, table.getn(entries) do
      local add = entries[i]
      if cur == "" then cur = add
      elseif string.len(cur) + 1 + string.len(add) > A.PART then table.insert(parts, cur) cur = add
      else cur = cur .. "," .. add end
    end
    if cur ~= "" then table.insert(parts, cur) end
    if table.getn(parts) == 0 then parts[1] = "-" end
    return parts
  end

  -- send this character's list when it changed or the last one is a week old; "-" only to withdraw an earlier list
  function A.Report()
    if not (OS.Enabled() and OS.Master()) then return nil end   -- tried again at the next check
    local s, parts = Own(), { "-" }
    if A.On() and not A.Skipped() then parts = A.Parts(A.Entries()) end
    local text = table.concat(parts, ";")
    if text == "-" and (s.text == nil or s.text == "-") then return nil end
    if text == s.text and time() - (s.at or 0) < A.REPEAT then return nil end
    local run, n = time(), table.getn(parts)
    for i = 1, n do OS.EmitBot("al", run .. "^" .. i .. "^" .. n .. "^" .. parts[i]) end
    s.text, s.at = text, run
    return n
  end

  function A.Check()
    if not A.Note() then return nil end
    A.SyncFile()
    A.Report()
    return true
  end

  -- ------------------------------------------------------------------ switches (Data sharing page)
  function A.SetOn(v)
    local d = A.DB()
    local old = d.chars
    d.on = v and true or false
    if not v then
      d.chars = {}                   -- every other character withdraws its own list at its next login
      A.SyncFile(old)
    end
    A.Check()
  end
  function A.SetPC(v)
    A.DB().pc = v and true or false
    if not v then A.SyncFile(A.DB().chars) end
    A.Check()
  end
  function A.SetSkip(v)
    Own().skip = v and true or nil
    if v then
      local me = UnitName("player")
      A.DB().chars[me] = nil
      A.SyncFile({ [me] = true })
    end
    A.Check()
  end

  local ev = CreateFrame("Frame", "pfOctoShareAlts")
  ev.wait = 60                       -- a minute after login, then every ten minutes
  pfUI.api.libclient.Every(ev, 1, function()
    this.wait = this.wait - arg1
    if this.wait > 0 then return end
    this.wait = A.Check() and 600 or 10
  end)
end)
