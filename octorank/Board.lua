if ORANK_SKIP then return end --[[--------------------------------------------------------------------
	OctoRank - rankings board: boss kill times and full instance clears

	Records come from fights OctoRank records itself:
	  - kill time  = the boss fight's duration (first hit -> kill)
	  - clear time = first combat in the instance -> last required boss
	    (Data.lua D.clears) killed in the same run
	The guild of a record is the raid's majority guild (>= half the raid).

	Every guild's times on the boards come only from the maintainer's master
	feed and the download (Chronicle's logs). A time your own OctoRank
	records is kept on your PC (your own board and personal bests); players
	don't share raid times with each other.
----------------------------------------------------------------------]]

local W = OctoRank
local B = {}
W.Board = B

local getn = table.getn
local floor = math.floor

local CHANNEL = "WDIBoard"
local PROTO   = "WDIB1"
local SEP     = "~"
local FEED    = "WDIF1"   -- (the master feed's messages; see "master feed" below)

local KILL_MIN, KILL_MAX   = 5, 3600
local CHRON_KILL_MIN = 10   -- Chronicle logs with a boss "killed" faster than this are broken
local CLEAR_MIN, CLEAR_MAX = 120, 8 * 3600

------------------------------------------------------------------ basics

function B.Realm() return GetRealmName() or "Unknown" end
function B.Faction() return UnitFactionGroup("player") or "Neutral" end
function B.MyGuild() return (GetGuildInfo("player")) end

local function charKey()
	return (UnitName("player") or "?") .. "-" .. B.Realm()
end

-- m:ss.s for kills, h:mm:ss for clears
function B.Fmt(secs)
	if not secs then return "-" end
	if secs >= 3600 then
		return string.format("%d:%02d:%02d", floor(secs / 3600), floor(math.mod(secs, 3600) / 60), floor(math.mod(secs, 60)))
	end
	return string.format("%d:%04.1f", floor(secs / 60), math.mod(secs, 60))
end

function B.Date(epoch)
	return epoch and W.LDate("%d %b %Y", epoch) or "?"
end

function B:DB(realm)
	if type(OctoRankDB.board) ~= "table" then OctoRankDB.board = {} end
	realm = realm or B.Realm()
	local r = OctoRankDB.board[realm]
	if not r then
		r = { kills = {}, clears = {} }
		OctoRankDB.board[realm] = r
	end
	return r
end

-- this character's personal bests
function B:PB()
	if type(OctoRankDB.pb) ~= "table" then OctoRankDB.pb = {} end
	local k = charKey()
	local p = OctoRankDB.pb[k]
	if not p then
		p = { kills = {}, clears = {} }
		OctoRankDB.pb[k] = p
	end
	return p
end

------------------------------------------------------------------ Chronicle data
-- tools/OctoRank-Sync.ps1 pulls Chronicle's public External API and writes
-- CustomData/WhoDidIt_Chronicle.txt; Nampower lets us read it while playing.
--   WDICHRON|1|<synced epoch>|<server>|<days>|<status>
--   C|realm|instance|guild|faction|secs|ended|players|slug       (full clear)
--   K|realm|instance|boss|guild|faction|secs|ended|players|slug  (boss kill)

local CHRON_FILE = "WhoDidIt_Chronicle.txt"
local CHRON_ZONE = { ["Temple of Ahn'Qiraj"] = "Ahn'Qiraj" }   -- Chronicle name -> OctoRank zone
-- (24 Dec 2026, memory) Every guild's times were unpacked at login into 27,000 tables (7 MB of memory, half of all
-- pfUI used) and stayed there all session, though only the Rankings window reads them; and the download's lines were
-- copied into the save (2 MB of memory more, 1.7 MB of the saved file). Now the text stays the one text it is:
--   B.src    where the times come from and how fresh they are: { synced, server, days, status, file }. A few bytes.
--   B.chron  the boards made from it (chron() makes them when something asks), let go 2 minutes after the last look.
B.src, B.chron = nil, nil
local chronHead

-- a guild name as WoW allows it: letters and spaces, 24 characters at most.
-- Anything else (links, colour codes, digits, symbols) is dropped on arrival.
local function okGuild(g)
	return g and g ~= "" and string.len(g) <= 24 and not string.find(g, "[%c%d%p]") and true or false
end
B.OkGuild = okGuild

local function splitBar(line)
	local out = {}
	for part in string.gfind(line .. "|", "(.-)|") do tinsert(out, part) end
	return out
end

-- The sync file is about 1 MB: read every minute, that was 1 MB of garbage a minute. The helper
-- rewrites its status line (WhoDidIt_SyncStatus.txt, a few bytes) whenever it works and when it
-- finishes, and never writes the file without it, so lazy (the minute timer) reads the big file
-- only when that line changed (its heartbeat time aside). No status line: read it every time.
local chronFileKey   -- the status line when the file was last read
-- the file's text now, nil without one (1.2 MB: read when something needs it, never kept)
local function chronFile()
	if not ReadCustomFile then return nil end
	local ok, v = pcall(ReadCustomFile, CHRON_FILE)
	return ok and type(v) == "string" and v ~= "" and v or nil
end
-- the same, or false = nothing changed since the last look (lazy)
local function readChronFile(lazy)
	if not ReadCustomFile then return nil end
	local ok, st = pcall(ReadCustomFile, "WhoDidIt_SyncStatus.txt")
	local key = ok and type(st) == "string" and st ~= "" and string.gsub(st, "^WDISYNC|%d+|%d+|", "") or nil
	if lazy and key and key == chronFileKey then return false end
	chronFileKey = key
	return chronFile()
end

-- the raid times that ship with the add-on (RaidTimes.lua): the text, and when it was made (0 = not there)
local function download()
	local s = WDI_RAIDTIMES
	if type(s) == "table" and type(s.text) == "string" and tonumber(s.synced) then return s.text, tonumber(s.synced), s.server end
	return nil, 0
end
-- What the master feed brought since the download (players): OctoRankDB.newTimes = { base = the download it goes on top of,
-- synced, part, server, from, cut, text = C / K lines in pieces, logs = { slug -> line }, logAt, asked }
local function newTimes()
	local f = OctoRankDB and OctoRankDB.newTimes
	return type(f) == "table" and f or nil
end
local newRev = 0   -- goes up with every change of it
-- a time line's identity: C|realm|instance|guild, K|realm|instance|boss|guild (C2 / K2 the same)
local function timeKey(line)
	local _, e = string.find(line, "^C2?|[^|]*|[^|]*|[^|]*")
	if not e then _, e = string.find(line, "^K2?|[^|]*|[^|]*|[^|]*|[^|]*") end
	return e and string.sub(line, 1, e)
end
-- its lines, identity -> line; and back into pieces of whole lines (no single text in the saved file grows huge)
local function newLines(f)
	local out = {}
	for i = 1, getn(f and f.text or {}) do
		for line in string.gfind(f.text[i], "[^\r\n]+") do
			local key = timeKey(line)
			if key then out[key] = line end
		end
	end
	return out
end
local function packLines(lines)
	local out, buf, len = {}, {}, 0
	for _, line in pairs(lines) do
		if len + string.len(line) > 8000 and len > 0 then
			tinsert(out, table.concat(buf, "\n"))
			buf, len = {}, 0
		end
		tinsert(buf, line)
		len = len + string.len(line) + 1
	end
	if len > 0 then tinsert(out, table.concat(buf, "\n")) end
	return out
end

-- look for newer raid times; true if there are any. Nothing is unpacked here (chron() does it when Rankings asks)
local fileInfo   -- the sync helper's file as last read: its first line
function B:LoadChronicle(lazy)
	-- the sync helper's file on this PC, or the download with the master's feed on top (whichever is newer)
	local s = readChronFile(lazy)
	if s ~= false then
		fileInfo = nil
		if s then
			local _, _, head = string.find(s, "^([^\n]*)")
			local _, _, line = string.find(s, "^(WDICHRON[^\r\n]*)")
			local p = splitBar(line or "")
			fileInfo = { head = head, synced = tonumber(p[3] or ""), server = p[4], days = tonumber(p[5] or ""), status = p[6], file = true }
		end
	end
	local src, head
	local f, fs = newTimes(), B.FeedSynced()
	if fs > 0 and not (OctoRankDB.opts and OctoRankDB.opts.noFeed) and (not fileInfo or fs > (fileInfo.synced or 0)) then
		local _, _, server = download()
		src = { synced = fs, server = f and f.server or server or "?", days = 90, status = "ok" }
		head = "feed|" .. fs .. "|" .. newRev
	elseif fileInfo then
		src, head = fileInfo, fileInfo.head
	end
	if not src then
		local had = B.src ~= nil
		B.src, B.chron, chronHead, B.chronFeed, B.chronFrom = nil, nil, nil, nil, nil
		return had
	end
	if head == chronHead then return false end
	chronHead = head
	B.src, B.chron = src, nil
	B.chronFeed = not src.file
	B.chronFrom = (not src.file) and (f and f.from or "the OctoRank download") or nil
	-- the master notes which times are new or changed, so updates send only those
	if src.file and B.CanMaster and B.CanMaster() then B.NoteMasterLines(s or chronFile(), src.synced) end
	return true
end

-- the boards from the text: { realms[realm][kind][key][guild] = { t, d, f, n, slug, chron }, bosses, zones, me }
local function unpackTimes()
	local src = B.src
	local data = { realms = {}, bosses = {}, zones = {}, me = {}, synced = src.synced, server = src.server, days = src.days, status = src.status }
	local since = W.Data.SCALING and W.Data.SCALING.at
	local good = {}   -- guild -> is it a name the game allows
	local cut, newer = 0, nil
	-- one C / K line: t = "C" ..., rest = the line after it
	local function add(t, rest)
		-- C2 / K2: a guild's best since the raid scaling change, on the "+" boards
		local post = (t == "C2" or t == "K2")
		local kind, realm, zone, key, guild, fac, secs, d, n, slug
		if t == "C" or t == "C2" then
			local _, e
			_, e, realm, zone, guild, fac, secs, d, n, slug = string.find(rest, "^([^|]*)|([^|]*)|([^|]*)|([^|]*)|([^|]*)|([^|]*)|([^|]*)|([^|]*)")
			if not e then
				local p = splitBar(rest)
				realm, zone, guild, fac, secs, d, n, slug = p[1], p[2], p[3], p[4], p[5], p[6], p[7], p[8]
			end
			if newer and newer[t .. "|" .. realm .. "|" .. (zone or "") .. "|" .. (guild or "")] then return end
			zone = CHRON_ZONE[zone or ""] or zone
			kind, key = "clears", zone
		else
			local _, e
			_, e, realm, zone, key, guild, fac, secs, d, n, slug = string.find(rest, "^([^|]*)|([^|]*)|([^|]*)|([^|]*)|([^|]*)|([^|]*)|([^|]*)|([^|]*)|([^|]*)")
			if not e then
				local p = splitBar(rest)
				realm, zone, key, guild, fac, secs, d, n, slug = p[1], p[2], p[3], p[4], p[5], p[6], p[7], p[8], p[9]
			end
			if newer and newer[t .. "|" .. realm .. "|" .. (zone or "") .. "|" .. (key or "") .. "|" .. (guild or "")] then return end
			zone = CHRON_ZONE[zone or ""] or zone
			if not zone or not key or (tonumber(d or "") or 0) < cut then return end
			kind = "kills"
			data.bosses[zone] = data.bosses[zone] or {}
			data.bosses[zone][key] = true
		end
		secs, d, n = tonumber(secs or ""), tonumber(d or ""), tonumber(n or "")
		if (d or 0) < cut then return end
		-- broken logs (a "clear" spanning days, a 4-second boss) would wreck the boards
		local maxSecs = (kind == "clears") and CLEAR_MAX or KILL_MAX
		local minSecs = (kind == "clears") and CLEAR_MIN or CHRON_KILL_MIN
		if not guild or realm == "" or not secs or secs < minSecs or secs > maxSecs then return end
		if good[guild] == nil then good[guild] = okGuild(guild) end
		if not good[guild] then return end
		local r = data.realms[realm]
		if not r then
			r = { kills = {}, clears = {} }
			data.realms[realm] = r
		end
		-- the all-time board, and the "since the scaling change" one: C2 / K2 lines, and any all-time best that's
		-- itself from since then
		local rec
		for i = 1, 2 do
			local k = (i == 1) and not post and kind or (i == 2) and (post or (d and since and d >= since)) and (kind .. "+")
			if k then
				r[k] = r[k] or {}
				local list = r[k][key]
				if not list then
					list = {}
					r[k][key] = list
				end
				local old = list[guild]
				if not old or secs < old.t then
					rec = rec or { t = secs, d = d, f = fac, n = n, slug = slug, chron = true }
					list[guild] = rec
				end
			end
		end
		data.zones[zone] = true
	end
	local function all(text)
		if not text then return end
		-- (a text that starts with a time instead of a line end)
		local _, _, t, rest = string.find(text, "^([CK]2?)|([^\r\n]+)")
		if t then add(t, rest) end
		for t2, rest2 in string.gfind(text, "\n([CK]2?)|([^\r\n]+)") do add(t2, rest2) end
	end
	if not src.file then
		-- the feed's newer lines first; the download's own line of the same time then doesn't count
		local f = newTimes()
		local lines = newLines(f)
		if next(lines) then
			for _, line in pairs(lines) do
				local _, _, t, rest = string.find(line, "^([CK]2?)|(.+)$")
				if t then add(t, rest) end
			end
			newer = lines
		end
		cut = f and f.cut or 0
		all((download()))
		return data
	end
	local s = chronFile()
	all(s)
	-- your characters' bests:  PC|realm|char|instance|secs|ended|guild|slug
	--                          PK|realm|char|instance|boss|secs|ended|guild|slug
	for t, rest in string.gfind(s or "", "\n(P[CK])|([^\r\n]+)") do
		local p = splitBar(rest)
		local realm, char = p[1], strlower(p[2] or "")
		data.me[realm] = data.me[realm] or {}
		local me = data.me[realm][char]
		if not me then
			me = { kills = {}, clears = {} }
			data.me[realm][char] = me
		end
		local zone = CHRON_ZONE[p[3] or ""] or p[3]
		if t == "PC" then
			local secs = tonumber(p[4] or "")
			if zone and secs and secs >= CLEAR_MIN and secs <= CLEAR_MAX then me.clears[zone] = { t = secs, d = tonumber(p[5] or ""), g = p[6], slug = p[7], chron = true } end
		else
			local secs = tonumber(p[5] or "")
			if p[4] and secs and secs >= CHRON_KILL_MIN and secs <= KILL_MAX then me.kills[p[4]] = { t = secs, d = tonumber(p[6] or ""), g = p[7], slug = p[8], chron = true } end
		end
	end
	return data
end

-- the boards, made now if nobody has asked for them lately; nil without any raid times
local chronUsed
local function chron()
	chronUsed = true
	if not B.chron and B.src then B.chron = unpackTimes() end
	return B.chron
end
B.Boards = chron

-- a whole raid's line by its log slug: from the feed's asked ones, the download or the sync helper's file
--   L|slug|realm|instance|guild|faction|ended|players|Boss=secs=into raid=wipes;...
local function logLine(slug)
	if not slug or slug == "" or not B.src then return nil end
	local text
	if B.src.file then text = chronFile() else
		local f = newTimes()
		local line = f and f.logs and f.logs[slug]
		if line then return line end
		text = download()
	end
	local at, e = string.find(text or "", "\nL|" .. slug .. "|", 1, true)
	if not at then return nil end
	return string.sub(text, at + 1, (string.find(text, "[\r\n]", e) or (string.len(text) + 1)) - 1)
end

-- a whole raid from Chronicle (every boss kill in order), by its log slug: read when a raid is opened, the last one kept
local logSlug, logHead, logData
function B:Log(slug)
	if not slug then return nil end
	local head = tostring(chronHead) .. "|" .. newRev
	if slug == logSlug and head == logHead then return logData end
	local line = logLine(slug)
	local log
	if line then
		local p = splitBar(line)
		local kills = {}
		for part in string.gfind((p[9] or "") .. ";", "(.-);") do
			local _, _, n, secs, at, w = string.find(part, "^(.-)=([%d%.]*)=([%d%.]*)=(%d*)$")
			if n and n ~= "" then tinsert(kills, { n = n, s = tonumber(secs), a = tonumber(at), w = tonumber(w) }) end
		end
		log = { realm = p[3], zone = CHRON_ZONE[p[4]] or p[4], guild = p[5], f = p[6], d = tonumber(p[7]), n = tonumber(p[8]), kills = kills }
	end
	logSlug, logHead, logData = slug, head, log
	return log
end

function B.LogURL(slug)
	return "https://legacy.chronicleclassic.com/instances/" .. slug
end

-- a raid's player details from the download (tools\Raid-Stats.ps1), or nil: only the top raids
-- have them. Read when a raid is opened; nothing is kept.
--   { players = { { n, c, d, h, x }, ... }, deaths = { { boss, n, at, by }, ... } }
function B:RaidStats(slug)
	local s = WDI_RAIDTIMES
	if not slug or type(s) ~= "table" or type(s.text) ~= "string" then return nil end
	local function line(kind)
		local tag = "\n" .. kind .. "|" .. slug .. "|"
		local _, e = string.find(s.text, tag, 1, true)
		if not e then return nil end
		local stop = string.find(s.text, "\n", e + 1, true)
		return string.sub(s.text, e + 1, (stop or 0) - 1)
	end
	local p = line("P")
	if not p then return nil end
	local out = { players = {}, deaths = {} }
	for n, c, d, h, x in string.gfind(p, "([^:;]+):(%a%a):(%-?%d+):(%-?%d+):(%d+)") do
		tinsert(out.players, { n = n, c = c, d = tonumber(d), h = tonumber(h), x = tonumber(x) })
	end
	for part in string.gfind(line("X") or "", "[^;]+") do
		local _, _, boss, list = string.find(part, "^(.-)>(.*)$")
		for n, at, by in string.gfind(list or "", "([^=,]+)=(%d+)=([^,]*)") do
			tinsert(out.deaths, { boss = boss, n = n, at = tonumber(at), by = by })
		end
	end
	return out
end

-- where a time ranks on a realm's board (1 = fastest), and how many guilds are on it. Counted
-- straight from the two record sets B:Board merges (yours, Chronicle's: a guild's faster one),
-- without building and sorting a board: the fight list asks for every fight on each refresh.
function B:Place(realm, kind, key, secs)
	if realm == B.ALL then
		local list = B:Board(realm, kind, key, "All")
		local place = 1
		for i = 1, getn(list) do
			if list[i][2].t < secs then place = place + 1 end
		end
		return place, getn(list)
	end
	local mine = OctoRankDB.board and OctoRankDB.board[realm]
	mine = mine and mine[kind] and mine[kind][key]
	local c = chron()
	c = c and c.realms[realm]
	c = c and c[kind] and c[kind][key]
	local place, n = 1, 0
	if mine then
		for g, rec in pairs(mine) do
			local o = c and c[g]
			local t = (o and o.t < rec.t) and o.t or rec.t
			n = n + 1
			if t < secs then place = place + 1 end
		end
	end
	if c then
		for g, rec in pairs(c) do
			if not (mine and mine[g]) then
				n = n + 1
				if rec.t < secs then place = place + 1 end
			end
		end
	end
	return place, n
end

-- Chronicle bosses seen for a zone (names as Chronicle writes them)
function B:ChronBosses(zone)
	local out = {}
	local c = chron()
	local set = c and c.bosses[zone]
	if set then
		for name in pairs(set) do tinsert(out, name) end
		table.sort(out)
	end
	return out
end

-- every zone with data: OctoRank's raids, then Chronicle-only ones (Karazhan towers...)
function B:Zones()
	local list, have = {}, {}
	for i = 1, getn(W.Data.clearOrder) do
		tinsert(list, W.Data.clearOrder[i])
		have[W.Data.clearOrder[i]] = true
	end
	if chron() then
		local extra = {}
		for zone in pairs(B.chron.zones) do
			if not have[zone] then tinsert(extra, zone) end
		end
		table.sort(extra)
		for i = 1, getn(extra) do tinsert(list, extra[i]) end
	end
	return list
end

-- realms we have data for (current realm first)
function B:Realms()
	local list, have = { B.Realm() }, {}
	have[list[1]] = true
	for realm in pairs(OctoRankDB.board or {}) do
		if not have[realm] then tinsert(list, realm); have[realm] = true end
	end
	if chron() then
		for realm in pairs(B.chron.realms) do
			if not have[realm] then tinsert(list, realm); have[realm] = true end
		end
	end
	return list
end

-- the sync helper's progress (CustomData\WhoDidIt_SyncStatus.txt, rewritten
-- at least every 30 seconds while it runs):
--   WDISYNC|1|<now>|<state>|<step>|<steps>|<what>|<done>|<total>|<seconds left>|<next sync>
-- nil = it has never run here. alive = false: it was closed.
local SYNC_FILE, SYNC_ASK = "WhoDidIt_SyncStatus.txt", "WhoDidIt_SyncRequest.txt"
function B:SyncStatus()
	if not ReadCustomFile then return nil end
	local ok, s = pcall(ReadCustomFile, SYNC_FILE)
	if not ok or type(s) ~= "string" or s == "" then return nil end
	local p = splitBar((string.gsub(s, "[\r\n]", "")))
	if p[1] ~= "WDISYNC" then return nil end
	local st = { at = tonumber(p[3]) or 0, state = p[4] or "", step = tonumber(p[5]) or 0, steps = tonumber(p[6]) or 0,
		what = p[7] or "", done = tonumber(p[8]) or 0, total = tonumber(p[9]) or 0, eta = tonumber(p[10]) or 0, next = tonumber(p[11]) or 0 }
	st.alive = (st.state ~= "stopped") and (time() - st.at) < 120
	return st
end

-- Sync now: ask the helper (it checks every few seconds while it waits)
function B:RequestSync()
	if not WriteCustomFile then return false end
	local ok = pcall(WriteCustomFile, SYNC_ASK, tostring(time()), "w")
	if ok then B.asked = time() end
	return ok
end

-- re-read the sync file every minute; refresh the window when it changed
W:Every(60, function()
	if not OctoRankDB then return end
	if B:LoadChronicle(true) and W.UI and W.UI.mode == "rankings" then W.UI:Refresh() end
	-- nobody has looked at the boards for a minute or two: their memory goes back (reading them again takes a moment)
	local win = getglobal("OctoRankFrame")
	if win and win:IsVisible() then chronUsed = true end
	if chronUsed then chronUsed = nil else B.chron, logSlug, logHead, logData = nil, nil, nil, nil end
end)

-- keep a record if it's that guild's best; true if it improved
function B:Merge(kind, realm, key, guild, rec)
	local r = B:DB(realm)
	-- a time since the raid scaling change also goes on the "since" board
	local s = W.Data.SCALING
	if s and string.sub(kind, -1) ~= "+" and rec.d and rec.d >= s.at then
		B:Merge(kind .. "+", realm, key, guild, rec)
	end
	r[kind] = r[kind] or {}
	local list = r[kind][key]
	if not list then
		list = {}
		r[kind][key] = list
	end
	local old = list[guild]
	if old and old.t <= rec.t then return false end
	list[guild] = rec
	-- keep the 60 fastest guilds per board, so the saved boards can't grow forever
	local n, slowest, slowT, mine = 0, nil, -1, B.MyGuild()
	for g, r2 in pairs(list) do
		n = n + 1
		if g ~= mine and r2.t > slowT then slowest, slowT = g, r2.t end
	end
	if n > 60 and slowest then
		list[slowest] = nil
		if slowest == guild then return false end
	end
	return true
end

B.ALL = "All realms"

-- before the raid scaling change (Data.lua D.SCALING)? Rankings marks those times.
-- Every board has a twin with only the times since: kind .. "+" ("kills+", "clears+").
function B.PrePatch(rec)
	local s = W.Data.SCALING
	return s and rec and rec.d and rec.d > 0 and rec.d < s.at and true or false
end
function B.PostKind(kind) return kind .. "+" end

-- once: raid times other players' OctoRank sent before 1.23.1 go, so the boards
-- hold only the master's (Chronicle) times and your own
function B:PurgeShared()
	if not OctoRankDB or OctoRankDB.sharedPurged then return end
	for _, r in pairs(OctoRankDB.board or {}) do
		if type(r) == "table" then
			for kind, keys in pairs(r) do
				if type(keys) == "table" and (kind == "kills" or kind == "clears" or kind == "kills+" or kind == "clears+") then
					for _, list in pairs(keys) do
						for g, rec in pairs(list) do
							if type(rec) == "table" and rec.net then list[g] = nil end
						end
					end
				end
			end
		end
	end
	OctoRankDB.sharedPurged = true
end

-- once: times recorded before this version that are from since the change
-- go on the "since" boards too
function B:SplitEra()
	local s = W.Data.SCALING
	if not s or not OctoRankDB or OctoRankDB.eraSplit == s.at then return end
	for realm, r in pairs(OctoRankDB.board or {}) do
		if type(r) == "table" then
			for _, kind in ipairs({ "kills", "clears" }) do
				for key, list in pairs(r[kind] or {}) do
					for g, rec in pairs(list) do
						if rec.d and rec.d >= s.at then B:Merge(kind .. "+", realm, key, g, rec) end
					end
				end
			end
		end
	end
	OctoRankDB.eraSplit = s.at
end

-- guild -> best record on one realm, OctoRank and Chronicle merged
local function realmBoard(realm, kind, key)
	local merged = {}
	local mine = OctoRankDB.board and OctoRankDB.board[realm]
	for g, rec in pairs(mine and mine[kind] and mine[kind][key] or {}) do merged[g] = rec end
	local c = chron()
	c = c and c.realms[realm]
	if c and c[kind] and c[kind][key] then
		for g, rec in pairs(c[kind][key]) do
			local old = merged[g]
			if not old or rec.t < old.t then merged[g] = rec end
		end
	end
	return merged
end

-- sorted { guild, rec, realm } list. realm may be B.ALL; faction "All" or a
-- faction name. Cross-faction ("Mixed") guilds show in both faction views;
-- guilds of unknown faction only under "All".
function B:Board(realm, kind, key, faction)
	local realms = (realm == B.ALL) and B:Realms() or { realm }
	local list = {}
	for i = 1, getn(realms) do
		for g, rec in pairs(realmBoard(realms[i], kind, key)) do
			if faction == "All" or rec.f == faction or rec.f == "Mixed" then
				tinsert(list, { g, rec, realms[i] })
			end
		end
	end
	table.sort(list, function(a, b) return a[2].t < b[2].t end)
	return list
end

-- your current character's best: OctoRank's own record or Chronicle's
function B:MyBest(kind, key)
	local best = B:PB()[kind][key]
	local c = chron()
	local me = c and c.me[B.Realm()]
	me = me and me[strlower(UnitName("player") or "")]
	local cr = me and me[kind][key]
	if cr and (not best or cr.t < best.t) then best = cr end
	return best
end

-- your guild's best record for one board (OctoRank or Chronicle). Always
-- from your own realm, so viewing another realm compares against it.
function B:GuildBest(realm, kind, key, guild)
	realm = B.Realm()
	-- (24 Dec 2026) the "since the change" boards of your own times may not be there: "Since 6 Oct" was an error in a guild
	local best = B:DB(realm)[kind]
	best = best and best[key]
	best = best and best[guild]
	local c = chron()
	c = c and c.realms[realm]
	local cr = c and c[kind] and c[kind][key] and c[kind][key][guild]
	if cr and (not best or cr.t < best.t) then best = cr end
	return best
end

-- rank (1-based) of a guild on a board, and how many guilds are on it
-- (on the all-realms board, your guild = the one on your realm)
function B:Rank(realm, kind, key, guild, faction)
	local list = B:Board(realm, kind, key, faction)
	local home = B.Realm()
	for i = 1, getn(list) do
		if list[i][1] == guild and (realm ~= B.ALL or list[i][3] == home) then return i, getn(list) end
	end
	return nil, getn(list)
end

------------------------------------------------------------------ recording

-- the timed raid a zone text is (Data.lua D.clears), or nil. A zone text two raids
-- share (D.sharedZones: both Karazhan towers) is the timed one unless more of the raid
-- is in that zone than it lets in. (Each member's zone from the raid roster, compared
-- with your own entry there.)
function B.RunZone(zone)
	if W.Data.clears[zone] then return zone end
	local s = W.Data.sharedZones[zone]
	if not s then return nil end
	local me, mine, zs = UnitName("player"), nil, {}
	for i = 1, GetNumRaidMembers() do
		local name, _, _, _, _, _, z = GetRaidRosterInfo(i)
		zs[i] = z or false
		if name and name == me then mine = z end
	end
	local n = 0
	for i = 1, getn(zs) do
		if zs[i] and zs[i] == (mine or zone) then n = n + 1 end
	end
	if n > s.max then return nil end
	return s.timed
end

-- where a time would rank on your realm's board if it were uploaded to Chronicle:
-- since the raid scaling change (the era it's in), and of all time. nil: no board yet
function B:WouldRank(kind, key, secs)
	local realm = B.Realm()
	local p2, of2 = B:Place(realm, kind .. "+", key, secs)
	local p1, of1 = B:Place(realm, kind, key, secs)
	if of1 == 0 and of2 == 0 then return nil end
	return p2, of2, p1, of1
end

------------------------------------------------------------------ realms

-- "N'Zoth (PvE)" - realm types are set in Data.lua
function B.RealmLabel(realm)
	local t = W.Data.realmTypes and W.Data.realmTypes[realm]
	return t and (realm .. " (" .. t .. ")") or (realm or "?")
end

function B.ServerName()
	return (B.src and B.src.server) or "the server"
end

local function ago(epoch)
	if not epoch then return W.L("recently") end
	local s = time() - epoch
	if s < 3600 then return W.L("within the hour") end
	if s < 86400 then return W.LF("%sh ago", floor(s / 3600)) end
	local d = floor(s / 86400)
	return (d == 1) and W.L("yesterday") or W.LF("%s days ago", d)
end
B.Ago = ago

-- the instance a board key belongs to
function B:KeyZone(kind, key)
	if kind == "clears" then return key end
	local def = W.Data.encounters[key]
	if def then return def.zone end
	if chron() then
		for zone, set in pairs(B.chron.bosses) do
			if set[key] then return zone end
		end
	end
end

------------------------------------------------------------------ sharing (hidden realm channel)

local outq = {}
local respondAt, lastAnswer, asked

local function chanId()
	local id = GetChannelName(CHANNEL)
	if id and id > 0 then return id end
end

-- join the channel and keep it out of every chat window
function B:Join()
	if not OctoRankDB.opts.shareBoard then return end
	if not chanId() then
		-- (26 Dec 2026) all ten channels taken: the game only answers "You can only be in 10 channels at a time"
		local full = true
		for i = 1, 10 do if (GetChannelName(i) or 0) == 0 then full = false break end end
		if full then return end
		JoinChannelByName(CHANNEL)
	end
	for i = 1, NUM_CHAT_WINDOWS or 7 do
		local cf = getglobal("ChatFrame" .. i)
		if cf and ChatFrame_RemoveChannel then
			ChatFrame_RemoveChannel(cf, CHANNEL)
		elseif RemoveChatWindowChannel then
			RemoveChatWindowChannel(i, CHANNEL)
		end
	end
end

function B:Leave()
	if chanId() then LeaveChannelByName(CHANNEL) end
	outq = {}
end


-- a ready-made message for the channel (Dungeons.lua's 5-man runs)
function B.QueueOut(msg)
	if not OctoRankDB.opts.shareBoard then return end
	tinsert(outq, msg)
end

-- ask everyone online for their 5-man groups' runs
function B:Ask()
	if not OctoRankDB.opts.shareBoard then return end
	tinsert(outq, PROTO .. SEP .. "Q")
	asked = GetTime()
end

-- answer a query: our 5-man groups' bests (Dungeons.lua). Raid times only
-- come from the master, so those aren't sent.
local function answer()
	if W.Runs then W.Runs:Answer() end
end

local function split(msg)
	local out = {}
	for part in string.gfind(msg .. SEP, "(.-)" .. SEP) do tinsert(out, part) end
	return out
end



function B:Receive(msg, sender)
	local p = split(msg)
	local kind = p[2]
	if kind == "Q" then
		if sender ~= UnitName("player") and (not lastAnswer or GetTime() - lastAnswer > 600) and not respondAt then
			respondAt = GetTime() + 10 + math.random(30)
		end
		-- (a master: the runs it relayed a while ago go out again for them)
		if sender ~= UnitName("player") and W.Runs and W.Runs.RelayAsked then W.Runs:RelayAsked() end
		return
	end
	-- (1.31.0) another realm's or faction's run / withdrawal, passed on by a master (Dungeons.lua checks B.Trusted)
	if kind == "M" or kind == "X" then
		if W.Runs and W.Runs.ReceiveRelay then W.Runs:ReceiveRelay(p, sender) end
		return
	end
	-- a 5-man run: only taken from someone in that group (Dungeons.lua checks it)
	if kind == "D" then
		if W.Runs then W.Runs:Receive(p, sender) end
		return
	end
	-- a 5-man run withdrawn: only from a member of that group, rationed (Dungeons.lua)
	if kind == "W" then
		if W.Runs then W.Runs:ReceiveOut(p, sender) end
		return
	end
	-- K / C (a guild's kill / clear time) from older versions: ignored. Raid
	-- times only come from the master feed.
end

W:On("CHAT_MSG_CHANNEL", function(msg, sender, lang, chanFull, target, flags, zoneId, chanNum, chanName)
	if not msg or string.sub(msg, 1, string.len(PROTO) + 1) ~= PROTO .. SEP then return end
	local name = strlower(chanName or "")
	if name ~= strlower(CHANNEL) and not string.find(strlower(chanFull or ""), strlower(CHANNEL), 1, true) then return end
	B:Receive(msg, sender)
end)

-- Who's online with OctoRank (a number only): everyone on the hidden channel says
-- "P" when they join and every 20 minutes; anything heard from a sender counts too.
-- Someone counts as online for 25 minutes after they were last heard. The channel
-- is your realm and faction, and only users with sharing on are in it.
local ONLINE_FOR = 1500
local online, nOnline = {}, 0     -- sender -> GetTime() last heard (forgotten after 25 min, at most 3000)
local nextPresence
W:On("CHAT_MSG_CHANNEL", function(msg, sender, lang, chanFull, target, flags, zoneId, chanNum, chanName)
	if not msg or not sender then return end
	local pre = string.sub(msg, 1, 6)
	if pre ~= PROTO .. SEP and pre ~= FEED .. "~" then return end
	local name = strlower(chanName or "")
	if name ~= strlower(CHANNEL) and not string.find(strlower(chanFull or ""), strlower(CHANNEL), 1, true) then return end
	if not online[sender] then
		if nOnline >= 3000 then online, nOnline = {}, 0 end
		nOnline = nOnline + 1
	end
	online[sender] = GetTime()
end)
-- how many OctoRank users are online on your realm and faction right now (you included)
function B.OnlineCount()
	local now, n = GetTime(), 0
	for who, t in pairs(online) do
		if now - t > ONLINE_FOR then online[who] = nil; nOnline = nOnline - 1 else n = n + 1 end
	end
	if OctoRankDB and OctoRankDB.opts.shareBoard and not online[UnitName("player") or ""] then n = n + 1 end
	return n
end

-- one message every 2s; join late so the default channels keep their numbers
local joinAt
W:On("PLAYER_ENTERING_WORLD", function()
	if not joinAt then joinAt = GetTime() + 15 end
	B:PurgeShared()
	B:SplitEra()
	B:SeedSnapshot()
	B:LoadChronicle()
end)

W:Every(2, function()
	if not OctoRankDB or not OctoRankDB.opts.shareBoard then return end
	local now = GetTime()
	if joinAt and now >= joinAt then
		joinAt = nil
		B:Join()
		if not asked then B:Ask() end
	end
	if respondAt and now >= respondAt then
		respondAt = nil
		lastAnswer = now
		answer()
	end
	-- "I'm here", for the online count: after joining, then every 20 minutes or so
	if not joinAt and chanId() and (not nextPresence or now >= nextPresence) then
		nextPresence = now + 1200 + math.random(120)
		tinsert(outq, PROTO .. SEP .. "P")
	end
	-- (outq is sent by the channel sender at the end of the file, paced with the feed)
end)

------------------------------------------------------------------ master feed
-- The maintainer's character, running the sync helper, is the "master" (/orank
-- master on): while it's online, its OctoRank feeds every other OctoRank user
-- on the realm with Chronicle's raid times over the hidden channel, so nobody
-- else needs anything but the addon. Only a master ever sends times (there
-- are no relays). Every minute the master says how fresh its times are;
-- anyone behind asks, and the master streams the raw lines (all of them once,
-- then only what changed) packed into chat messages. One stream serves
-- everyone listening. A raid's boss list is only sent when someone opens that
-- raid. What arrives is saved, so it's there next login.
--   H~synced~lines~server~m            what I have (every minute; m is always 1)
-- Only the maintainer's characters (B.MASTERS) can be the master: every copy
-- of OctoRank ignores feed messages from anyone else. Character names are
-- unique per realm and the channel only reaches the sender's own realm, so
-- nobody can send as them. Someone editing their own copy only fools
-- themselves. To feed a realm, log into that realm's master character.
--   A~since                             player: please send what's new since
--   B~sid~synced~since~total~server     stream start (total D + R messages)
--   D~sid~idx=text;idx=text;...         names (realm, raid, boss, guild)
--   R~sid~rec;rec;...                   records (idx refer to D)
--   E~sid~total                         stream end
--   Q~slug / L~slug~i~n~part            a raid's boss list, asked / sent in parts
local FEED_MARGIN = 14 * 86400   -- re-send records this much older than "since" (late uploads)
local feedq = {}
local feedSent, feedTotal = 0, 0    -- master: the stream going out
local pendingSince                   -- master: an update stream to start (lowest "since" asked)
local pendingFull                    -- master: someone needs a full copy
local lastStream, lastFull = 0, -1000
-- updates (only what changed) go out at most once an hour; a full copy at most every 30 min
local lastUpdate, UPDATE_GAP = -10000, 3600
local curSince                       -- master: "since" of the stream going out
-- Anyone may ask (A, Q), and asking makes the master talk, so asking is
-- rationed: per character one ask every 5 minutes and 6 boss lists every 10
-- minutes; streams at least a minute apart; a full copy (asked from scratch,
-- or from more than 2 days back) at most every 30 minutes, however many
-- characters ask; boss lists on their own queue of at most 40 messages.
local A_EVERY, Q_MAX, Q_WINDOW = 300, 6, 600
local STREAM_GAP, FULL_GAP, FULL_AGE, LOGQ_MAX = 60, 1800, 21 * 86400, 40
local askedA, askedQ = {}, {}        -- master: sender -> last A / { since, n } of Q
local logq, logSent = {}, {}         -- master: boss list parts to send / slug -> when
local lastAsk = -1000                -- player: when I last asked for a stream
local want                           -- player: { at, since } when to ask
local recv = {}                      -- player: streams coming in, by sid
local logParts = {}                  -- player: raid boss lists coming in, by slug
local askedLog = {}
local DIG = "0123456789abcdefghijklmnopqrstuvwxyz"

local function b36(n)
	n = floor(tonumber(n) or 0)
	if n <= 0 then return "0" end
	local s = ""
	while n > 0 do
		local d = math.mod(n, 36)
		s = string.sub(DIG, d + 1, d + 1) .. s
		n = floor(n / 36)
	end
	return s
end
local function unb36(s) return tonumber(s or "", 36) end
local function clean(s) return (string.gsub(s or "", "[~;,|=\n]", " ")) end

local function opts() return OctoRankDB and OctoRankDB.opts or {} end
-- the characters allowed to be the master, per realm: only the maintainer's.
-- A player can stop trusting one (/orank master remove Name) - if one of these is
-- ever deleted or renamed and someone else takes the name - and trust it again
-- (/orank master add Name), but can't add anyone else. Custom channels are split
-- by faction, so a master only feeds its own faction. Since 1.29.1 every character
-- of the maintainer's accounts BLACKLEGEND1989 and BDOT898989 (and N'Zoth's Upsi),
-- so whichever one is logged in feeds that realm. A deleted or renamed character
-- must come off this list: someone else could take the name.
-- (25 Nov 2026) Y'Shaarj's Pfuiocto (BLACKLEGEND1989): the maintainer's Alliance character there - Y'Shaarj
-- splits the factions, so Alliance gets the feed and its 5-man runs reach the download.
-- (tools\OctoRank-Sync.ps1 and AutoSync.ps1 read this table: keep "Name = true".)
B.MASTERS = {
	["Y'Shaarj"] = {
		Able = true, Accidental = true, Agro = true, Clunge = true, Cornershop = true, Deified = true, Did = true,
		Downsilon = true, Flexible = true, Girth = true, Ible = true, Invis = true, Ira = true, Ispeed = true,
		Itscominhome = true, Iwin = true, Johnsnow = true, Jokes = true, Mclovin = true, Mybad = true, Nessingwary = true,
		Pfuiocto = true, Purpose = true, Shiitake = true, Squirter = true, Stabyou = true, Themountain = true, Tush = true, Twogirls = true,
		Upsi = true, Upsillon = true, Upsilon = true, Upsilonii = true, Upsirogue = true, Upsis = true, Upsy = true,
		Wabbit = true, Youloose = true,
	},
	["C'Thun"] = {
		Deified = true, Did = true, Flexible = true, Ira = true, Johnsnow = true, Mybad = true, Nessingwary = true,
		Themountain = true, Upsy = true, Wabbit = true,
	},
	["N'Zoth"] = {
		Accidental = true, Agro = true, Downsilon = true, Ispeed = true, Purpose = true, Shiitake = true, Stabyou = true,
		Upsi = true, Upsillon = true, Upsilonii = true, Upsirogue = true, Upsis = true,
	},
}
local function myMasters(realm)
	local m = OctoRankDB and OctoRankDB.masters
	return m and m[realm or B.Realm()]
end
local function trusted(name)
	if not name then return false end
	local list = B.MASTERS[B.Realm()]
	if not (list and list[name]) then return false end   -- only the maintainer's characters, ever
	local mine = myMasters()
	return not (mine and mine[name] == false)            -- unless you removed it
end
-- /orank master add|remove Name: your own list of who to take the feed from
function B.SetMaster(name, on)
	name = name and string.gsub(name, "^%l", string.upper)
	if not name or name == "" or string.find(name, "[^%a]") then
		W.Print("Usage: /orank master add|remove <character name> (on this realm)")
		return
	end
	OctoRankDB.masters = OctoRankDB.masters or {}
	local m = OctoRankDB.masters[B.Realm()] or {}
	OctoRankDB.masters[B.Realm()] = m
	local builtIn = B.MASTERS[B.Realm()] and B.MASTERS[B.Realm()][name]
	if not builtIn then
		m[name] = nil
		W.Print("Only the OctoRank maintainer's master characters can feed raid times: |cffffd100" .. name .. "|r can't be added. (/orank master list shows who they are.)")
		return
	end
	m[name] = (not on) and false or nil
	W.Print(name .. (on and " |cff33ff33is trusted|r for raid times on " or " |cffff9933is no longer trusted|r for raid times on ") .. B.Realm() .. ".")
end
function B.MasterList()
	local out = {}
	for n in pairs(B.MASTERS[B.Realm()] or {}) do
		if trusted(n) then tinsert(out, n) end
	end
	table.sort(out)
	return out
end
B.Trusted = trusted
-- Being the master (sending) is only for the maintainer's characters built in
-- above; nobody else's OctoRank takes the feed from anyone else.
function B.CanMaster()
	local me = UnitName("player")
	local list = B.MASTERS[B.Realm()]
	return (list and me and list[me] and trusted(me)) and true or false
end
-- the master: one of those characters, /orank master on, with the sync helper's own file on this PC
function B.IsMaster() return opts().master and B.CanMaster() and B.src ~= nil and B.src.file or false end

local servers = {}   -- other servers heard lately: name -> { name, synced, master, at }
local function better(a, b)
	if (a.master and 1 or 0) ~= (b.master and 1 or 0) then return a.master end
	if a.synced ~= b.synced then return a.synced > b.synced end
	return a.name < b.name
end
-- am I the one who talks on this realm right now? (two master characters
-- online at once: the freshest one)
local leadMe = { master = true }   -- (filled in on every ask, once a second: not a new table each time)
local function isLead()
	if not B.IsMaster() then return false end
	local me = leadMe
	me.name, me.synced = UnitName("player"), B.src and B.src.synced or 0
	local now = GetTime()
	for _, s in pairs(servers) do
		if now - s.at < 75 and better(s, me) then return false end
	end
	return true
end
B.IsLead = isLead
local function feedOn() return opts().shareBoard and not opts().noFeed end

local function feedSend(msg)
	tinsert(feedq, FEED .. "~" .. msg)
end

-- the saved feed (players), made when something arrives (what it holds: see newTimes, at the top)
local function store()
	local f = newTimes()
	if not f then
		local _, at = download()
		f = { base = at, synced = 0, text = {}, logs = {} }
		OctoRankDB.newTimes = f
	end
	return f
end

-- how fresh the raid times on this PC are: the download's, or the feed's on top. (part: a stream that missed a
-- message still counts, but the next ask starts from the same point: HaveSynced leaves it out)
function B.HaveSynced()
	local _, at = download()
	local f = newTimes()
	return math.max(at, f and f.synced or 0)
end
function B.FeedSynced()
	local f = newTimes()
	return math.max(B.HaveSynced(), f and f.part or 0)
end

-- The raid times that ship with the add-on (RaidTimes.lua, WDI_RAIDTIMES: the maintainer's last sync, published with
-- tools\Publish-RaidTimes.cmd) are read where they are, so Rankings is full at once on a fresh install, even with the
-- master offline, and the master feed only sends what's newer. Those newer lines are what is saved. This runs at
-- login and has something to do only when the download changed (an update), and once for the full copy that versions
-- before 24 Dec 2026 saved (OctoRankDB.feed): what the download has as well is not kept twice. Without that copy an
-- older version simply fills its own again.
function B:SeedSnapshot()
	if not OctoRankDB then return end
	B.PackOld()
	local text, at, server = download()
	local old, f = OctoRankDB.feed, newTimes()
	if type(old) ~= "table" or type(old.lines) ~= "table" then old = nil end
	if not old and (not f or f.base == at) then return end
	local lines, logs, asked, logAt = {}, {}, {}, {}
	local synced, part, from, srv = 0, 0, nil, nil
	-- the older of the two saves first, so the newer one's lines count
	local function take(s, sLines, sSynced, sPart)
		for key, line in pairs(sLines) do lines[key] = (string.gsub(line, "\r", "")) end
		for slug, line in pairs(s.logs or {}) do logs[slug] = (string.gsub(line, "\r", "")) end
		for slug in pairs(s.asked or {}) do
			if logs[slug] then asked[slug], logAt[slug] = true, s.logAt and s.logAt[slug] or nil end
		end
		if sSynced >= synced then synced, from, srv = sSynced, s.from or from, s.server or srv end
		part = math.max(part, sPart or 0)
	end
	-- (an older download than the one the lines go on top of: what came in between is missing, so ask for it again)
	local fits = f and at >= (f.base or 0)
	if old and fits and (old.synced or 0) < (f.synced or 0) then take(old, old.lines, old.synced or 0, old.part) old = nil end
	if f then take(f, newLines(f), fits and f.synced or 0, fits and f.part or 0) end
	if old then take(old, old.lines, old.synced or 0, old.part) end
	-- the download is newer than all of it: its times count, a line it hasn't got stays. Else only copies go.
	local wins = at >= math.max(synced, part)
	-- (the older versions' copy had lost its times of over half a year ago when the feed last came in)
	local cut = not wins and math.max(f and f.cut or 0, type(OctoRankDB.feed) == "table" and synced - 180 * 86400 or 0) or 0
	local need = {}   -- raids a time points at (its last field)
	local function had(t, rest)
		if t == "L" then
			local _, _, slug = string.find(rest, "^([^|]*)")
			if logs[slug] and (wins or logs[slug] == "L|" .. rest) then logs[slug], asked[slug], logAt[slug] = nil, nil, nil end
			return
		end
		local line = t .. "|" .. rest
		local key = timeKey(line)
		if key and lines[key] and (wins or lines[key] == line) then lines[key] = nil end
		local _, _, slug = string.find(rest, "|([^|]*)$")
		if slug then need[slug] = true end
	end
	local _, _, t, rest = string.find(text or "", "^([CKL]2?)|([^\r\n]+)")
	if t then had(t, rest) end
	for t2, rest2 in string.gfind(text or "", "\n([CKL]2?)|([^\r\n]+)") do had(t2, rest2) end
	if wins then
		-- an older download's boss list goes when no time points at its raid any more
		for _, line in pairs(lines) do
			local _, _, slug = string.find(line, "|([^|]*)$")
			if slug then need[slug] = true end
		end
		for slug in pairs(logs) do
			if not need[slug] and not asked[slug] then logs[slug] = nil end
		end
	end
	OctoRankDB.feed = nil
	if wins and not next(lines) and not next(logs) then
		OctoRankDB.newTimes = nil
	else
		OctoRankDB.newTimes = { base = at, synced = (synced > at) and synced or 0, part = (part > at) and part or nil, server = srv or server, from = from,
			cut = (cut > 0) and cut or nil, text = packLines(lines), logs = logs, asked = asked, logAt = logAt }
	end
	newRev = newRev + 1
end

------------------------------------------------------------------ master side

-- a time line's identity and what can change in it: C|realm|instance|guild|...,
-- K|realm|instance|boss|guild|... (C2 / K2 the same, since the raid scaling change)
local function lineKey(line)
	local p = splitBar(line)
	local t = p[1]
	if t == "C" or t == "C2" then
		return t .. "|" .. (p[2] or "") .. "|" .. (p[3] or "") .. "|" .. (p[4] or ""), (p[6] or "") .. "|" .. (p[7] or "") .. "|" .. (p[9] or ""), tonumber(p[7]) or 0, p[5]
	elseif t == "K" or t == "K2" then
		return t .. "|" .. (p[2] or "") .. "|" .. (p[3] or "") .. "|" .. (p[4] or "") .. "|" .. (p[5] or ""), (p[7] or "") .. "|" .. (p[8] or "") .. "|" .. (p[10] or ""), tonumber(p[8]) or 0, p[6]
	end
end

-- The master remembers when it first saw each time (the helper's sync it came
-- in with), so an update sends only what's new or changed since the asker's copy,
-- not everything from the last two weeks. The first time, a line counts from its
-- raid's date. Only on the master's characters; lines that went away are dropped.
-- (24 Dec 2026) saved as text: OctoRankDB.masterNoted = { at = the file's sync, n = its times, text = pieces of
-- "<key>^<faction>^<secs|ended|slug>^<first seen>" lines }. It was three tables with the same 7,100 names in each
-- (masterSeen): 2 MB of memory, 1.7 MB of the saved file.
local function noted()
	local out, any = {}, false
	local was = OctoRankDB.masterSeen
	if type(was) == "table" and type(was.sig) == "table" and type(was.at) == "table" then   -- (as older versions kept it)
		for key, sig in pairs(was.sig) do
			any = true
			out[key] = ((was.fac and was.fac[key]) or "") .. "^" .. sig .. "^" .. (was.at[key] or 0)
		end
		return out, any, was.fac == nil
	end
	local p = OctoRankDB.masterNoted
	p = type(p) == "table" and p.text or {}
	for i = 1, getn(p) do
		for key, rest in string.gfind(p[i], "([^\n^]+)^([^\n]+)") do out[key] = rest any = true end
	end
	return out, any, false
end
-- the old three tables into the text, on every character (only a master's own login did: the others carried 2 MB along)
local function packOld()
	local was = OctoRankDB.masterSeen
	if type(was) ~= "table" or was.fac == nil then return end
	local lines = {}
	for key, rest in pairs((noted())) do lines[key] = key .. "^" .. rest end
	OctoRankDB.masterNoted = { at = 0, text = packLines(lines) }   -- (no n: the next feed is read in full)
	OctoRankDB.masterSeen = nil
end
B.PackOld = packOld
function B.NoteMasterLines(text, synced)
	if not (B.CanMaster and B.CanMaster()) or not OctoRankDB or not synced or not text then return end
	-- (this very file was noted before: another character's login, or a reload)
	local have = OctoRankDB.masterNoted
	if type(have) == "table" and have.at == synced and have.n and not OctoRankDB.masterSeen then
		B.chronLines = have.n
		return
	end
	-- (and its faction: a corrected faction - e.g. High Elves counted as Alliance - goes out
	-- again too; the first time a line's faction is seen it's only noted, so nothing floods)
	-- (upgrade: the first time this runs on a master that has been feeding: every line goes out
	-- once, so factions corrected before now reach everyone too)
	local seen, any, upgrade = noted()
	local first = not any
	local lines, n = {}, 0
	for line in string.gfind(text, "[^\r\n]+") do
		local key, sig, ended, fac = lineKey(line)
		if key then
			local t = string.sub(key, 1, 2)
			if t == "C|" or t == "K|" then n = n + 1 end
			local at
			local _, _, wasFac, wasSig, wasAt = string.find(seen[key] or "", "^([^^]*)^([^^]*)^(%d+)$")
			local facChanged = fac and wasFac and wasFac ~= "" and wasFac ~= fac
			if wasSig ~= sig or facChanged or upgrade then at = first and ended or synced else at = wasAt end
			lines[key] = key .. "^" .. (fac or "") .. "^" .. sig .. "^" .. at
		end
	end
	OctoRankDB.masterNoted = { at = synced, n = n, text = packLines(lines) }
	OctoRankDB.masterSeen = nil
	B.chronLines = n   -- (how many times it has: said in the hello)
end
-- identity -> when the master first saw the time as it is now
local function firstSeen()
	local out = {}
	for key, rest in pairs((noted())) do
		local _, _, at = string.find(rest, "%^(%d+)$")
		out[key] = tonumber(at or "")
	end
	return out
end

-- pack the master's lines newer than "since" into a stream
local function buildStream(since)
	local raw = chronFile()
	if not raw then return end
	local first = firstSeen()
	local sid = b36(time())
	local dict, n, out, buf, names = {}, 0, {}, {}, {}
	local recs = 0
	-- new names wait in "names" and go out (packed) just before the records using them
	local function idx(s)
		s = string.sub(clean(s), 1, 100)   -- no single entry can outgrow a chat message
		if not dict[s] then
			n = n + 1
			dict[s] = b36(n)
			tinsert(names, dict[s] .. "=" .. s)
		end
		return dict[s]
	end
	local blen = 0
	local function flush()
		local pack, plen = {}, 0
		for i = 1, getn(names) do
			if plen + string.len(names[i]) + 1 > 220 then
				tinsert(out, "D~" .. sid .. "~" .. table.concat(pack, ";"))
				pack, plen = {}, 0
			end
			tinsert(pack, names[i])
			plen = plen + string.len(names[i]) + 1
		end
		if getn(pack) > 0 then tinsert(out, "D~" .. sid .. "~" .. table.concat(pack, ";")) end
		names = {}
		if getn(buf) > 0 then tinsert(out, "R~" .. sid .. "~" .. table.concat(buf, ";")) end
		buf, blen = {}, 0
	end
	for line in string.gfind(raw, "[^\r\n]+") do
		local t = string.sub(line, 1, 2)
		-- C2 / K2 (bests since the raid scaling change) go out as "c!," / "k!,": a
		-- OctoRank from before them reads "!" as an unknown name and skips them
		local post = (string.sub(line, 1, 3) == "C2|" or string.sub(line, 1, 3) == "K2|")
		if post then t = string.sub(line, 1, 1) .. "|" end
		if t == "C|" or t == "K|" then
			local p = {}
			for part in string.gfind(line .. "|", "(.-)|") do tinsert(p, part) end
			local ended = tonumber(t == "C|" and p[7] or p[8]) or 0
			-- what changed since the asker's copy (when the master noted it), else by raid date
			local key = lineKey(line)
			local seen = key and first[key]
			if since == 0 or (seen and seen > since) or (not seen and ended >= since - FEED_MARGIN) then
				local rec
				if t == "C|" then
					-- C|realm|instance|guild|faction|secs|ended|players|slug
					rec = (post and "c!," or "C") .. idx(p[2]) .. "," .. idx(p[3]) .. "," .. idx(p[4]) .. "," .. string.sub(p[5] or "?", 1, 1) .. ","
						.. (p[6] or "") .. "," .. b36(p[7]) .. "," .. b36(p[8]) .. "," .. string.sub(clean(p[9]), 1, 60)
				else
					-- K|realm|instance|boss|guild|faction|secs|ended|players|slug
					rec = (post and "k!," or "K") .. idx(p[2]) .. "," .. idx(p[3]) .. "," .. idx(p[4]) .. "," .. idx(p[5]) .. "," .. string.sub(p[6] or "?", 1, 1) .. ","
						.. (p[7] or "") .. "," .. b36(p[8]) .. "," .. b36(p[9]) .. "," .. string.sub(clean(p[10]), 1, 60)
				end
				if blen + string.len(rec) + 1 > 220 then flush() end
				tinsert(buf, rec)
				blen = blen + string.len(rec) + 1
				recs = recs + 1
			end
		end
	end
	flush()
	local c = B.src
	feedSend("B~" .. sid .. "~" .. (c and c.synced or 0) .. "~" .. since .. "~" .. getn(out) .. "~" .. clean(c and c.server or "?"))
	for i = 1, getn(out) do feedSend(out[i]) end
	feedSend("E~" .. sid .. "~" .. getn(out))
	feedSent, feedTotal = 0, getn(out) + 2
	lastStream = GetTime()
	curSince = since
	if since < (c and c.synced or 0) - FULL_AGE then lastFull = lastStream end
	return recs
end

-- a raid's boss list, in parts that fit a chat message (on its own short queue)
local function sendLog(slug)
	local now = GetTime()
	if logSent[slug] and now - logSent[slug] < 30 then return true end   -- just sent: everyone asking got it
	local line = logLine(slug)
	if not line then return false end
	if getn(logq) + floor(string.len(line) / 200) + 1 > LOGQ_MAX then return true end
	logSent[slug] = now
	local parts = {}
	local i = 1
	while i <= string.len(line) do
		tinsert(parts, string.sub(line, i, i + 199))
		i = i + 200
	end
	for k = 1, getn(parts) do
		-- chat treats | as the start of a colour / link code: send it as ^
		local part = string.gsub(string.gsub(parts[k], "~", " "), "|", "^")
		tinsert(logq, FEED .. "~L~" .. clean(slug) .. "~" .. k .. "~" .. getn(parts) .. "~" .. part)
	end
	return true
end

------------------------------------------------------------------ player side

-- a raid time's date: C|realm|instance|guild|faction|secs|ended|... / K|...|boss|...|ended|...
local function lineEnded(line)
	local p, i = {}, 0
	for part in string.gfind(line .. "|", "(.-)|") do
		i = i + 1
		p[i] = part
		if i >= 9 then break end
	end
	return tonumber((p[1] == "C" or p[1] == "C2") and p[7] or p[8]) or 0
end

-- partial: some messages went missing. Records are merged one by one, so
-- what did arrive is kept, but "synced" stays where it was and the next ask
-- starts from the same point.
local function applyStream(s, sender, partial)
	local first = B.HaveSynced() == 0 and not partial
	local f = store()
	local lines = newLines(f)
	for key, line in pairs(s.lines) do lines[key] = line end
	-- times older than half a year drop off (the helper reads 90 days); the download's own by f.cut
	local old = time() - 180 * 86400
	for key, line in pairs(lines) do
		if lineEnded(line) < old then lines[key] = nil end
	end
	f.text, f.cut = packLines(lines), old
	newRev = newRev + 1
	f.server, f.from = s.server, sender
	if partial then f.part = math.max(f.part or 0, s.synced) else f.synced = s.synced end
	local n = 0
	for _ in pairs(s.lines) do n = n + 1 end
	if first then
		W.Print("Raid times are in: |cffffffff" .. n .. "|r guild records from " .. sender .. ". Open |cffffd100Rankings|r to see them; they stay up to date while " .. sender .. " is online.")
	elseif not partial then
		B.FeedDone(sender, n)
	end
	if B:LoadChronicle() and W.UI and W.UI.mode == "rankings" then W.UI:Refresh() end
end

local function decode(s, rec)
	local p = {}
	-- "c!," / "k!,": a best since the raid scaling change (a C2 / K2 line)
	local first = string.sub(rec, 1, 1)
	local post = (first == "c" or first == "k")
	for part in string.gfind(string.sub(rec, post and 4 or 2) .. ",", "(.-),") do tinsert(p, part) end
	local tag = string.upper(first) .. (post and "2" or "")
	local d = s.dict
	local fac = { A = "Alliance", H = "Horde", M = "Mixed", U = "Unknown" }
	if first == "C" or first == "c" then
		local realm, inst, guild = d[p[1]], d[p[2]], d[p[3]]
		if not (realm and inst and guild) then return end
		s.lines[tag .. "|" .. realm .. "|" .. inst .. "|" .. guild] = tag .. "|" .. realm .. "|" .. inst .. "|" .. guild .. "|" .. (fac[p[4]] or "Unknown")
			.. "|" .. (p[5] or "") .. "|" .. (unb36(p[6]) or 0) .. "|" .. (unb36(p[7]) or 0) .. "|" .. (p[8] or "")
	else
		local realm, inst, boss, guild = d[p[1]], d[p[2]], d[p[3]], d[p[4]]
		if not (realm and inst and boss and guild) then return end
		s.lines[tag .. "|" .. realm .. "|" .. inst .. "|" .. boss .. "|" .. guild] = tag .. "|" .. realm .. "|" .. inst .. "|" .. boss .. "|" .. guild .. "|" .. (fac[p[5]] or "Unknown")
			.. "|" .. (p[6] or "") .. "|" .. (unb36(p[7]) or 0) .. "|" .. (unb36(p[8]) or 0) .. "|" .. (p[9] or "")
	end
end

-- ask the master for one raid's boss list (when someone opens it)
function B:AskLog(slug)
	-- asked in the last minute: the answer is on its way (or never coming; then ask again)
	if not slug or not B.master or (askedLog[slug] and GetTime() - askedLog[slug] < 60) then return false end
	askedLog[slug] = GetTime()
	feedSend("Q~" .. clean(slug))
	return true
end

-- what's happening, for the Rankings bar: { from, got, total } while receiving
function B:FeedStatus()
	for _, s in pairs(recv) do
		if GetTime() - s.at < 60 then return { from = s.from, got = s.got, total = s.total, t0 = s.t0 } end
	end
	if feedTotal > 0 and feedSent < feedTotal then return { master = true, got = feedSent, total = feedTotal } end
end

function B:FeedReceive(msg, sender)
	local p = {}
	for part in string.gfind(msg .. "~", "(.-)~") do tinsert(p, part) end
	local kind = p[2]
	local me = UnitName("player")
	if sender == me then return end
	-- times only ever come from the master's characters; anyone may ask (A, Q)
	if kind ~= "A" and kind ~= "Q" and not trusted(sender) then return end
	if kind == "H" then
		local s = { name = sender, synced = tonumber(p[3]) or 0, n = tonumber(p[4]) or 0, master = (p[6] == "1"), at = GetTime() }
		servers[sender] = s
		-- B.master: the best server heard lately (shown in Rankings, asked for raid details)
		if not B.master or GetTime() - B.master.at > 75 or B.master.name == sender or better(s, B.master) then B.master = s end
		if not feedOn() or B.IsMaster() then return end
		local mine = B.HaveSynced()
		-- the helper's own file counts too: no need to ask if it's as fresh
		local c = B.src
		local behind = s.synced > mine and not (c and c.file and (c.synced or 0) >= s.synced)
		B.MasterHeard(sender, behind)
		if behind and not want then want = { at = GetTime() + 3 + math.random(12), since = mine } end
	elseif kind == "A" then
		local since = tonumber(p[3]) or 0
		if want and since <= want.since then want = nil end   -- their stream will cover us
		if not isLead() then return end
		local now = GetTime()
		if askedA[sender] and now - askedA[sender] < A_EVERY then return end
		if since >= (B.src and B.src.synced or 0) then return end            -- nothing newer to send
		if curSince and getn(feedq) > 0 and since >= curSince then return end   -- the stream going out covers it
		askedA[sender] = now
		if since < (B.src and B.src.synced or 0) - FULL_AGE then pendingFull = true
		else pendingSince = math.min(pendingSince or since, since) end
	elseif kind == "Q" then
		if not isLead() or not p[3] then return end
		local now = GetTime()
		local q = askedQ[sender]
		if not q or now - q.since > Q_WINDOW then q = { since = now, n = 0 }; askedQ[sender] = q end
		if q.n >= Q_MAX then return end
		if sendLog(p[3]) then q.n = q.n + 1 end
	elseif kind == "B" then
		if not feedOn() or B.IsMaster() then return end
		local since, synced = tonumber(p[5]) or 0, tonumber(p[4]) or 0
		local mine = B.HaveSynced()
		-- only useful if it starts where we are (or from scratch) and is newer
		if synced <= mine or (since > 0 and since > mine) then return end
		recv[p[3]] = { since = since, synced = synced, total = tonumber(p[6]) or 0, server = p[7], got = 0, dict = {}, lines = {}, from = sender, at = GetTime(), t0 = GetTime() }
		want = nil
		-- the first copy takes a while: say so (once)
		if mine == 0 and not B.toldFeed then
			B.toldFeed = true
			W.Print("Getting every guild's raid times from |cffffd100" .. sender .. "|r (about " .. math.max(1, floor((tonumber(p[6]) or 0) * 1.6 / 60 + 0.5))
				.. " min, in the background). Rankings shows the progress and how the sharing works.")
		end
	elseif kind == "D" then
		local s = recv[p[3]]
		if s then
			for entry in string.gfind((p[4] or "") .. ";", "(.-);") do
				local _, _, k, v = string.find(entry, "^([^=]+)=(.*)$")
				if k then s.dict[k] = v end
			end
			s.got = s.got + 1
			s.at = GetTime()
		end
	elseif kind == "R" then
		local s = recv[p[3]]
		if s then
			for rec in string.gfind((p[4] or "") .. ";", "(.-);") do
				if rec ~= "" then decode(s, rec) end
			end
			s.got = s.got + 1
			s.at = GetTime()
		end
	elseif kind == "E" then
		local s = recv[p[3]]
		recv[p[3]] = nil
		-- a missed message: keep what arrived, ask again from the same point later
		if s then applyStream(s, sender, s.got < s.total) end
	elseif kind == "L" then
		local slug, i, n = p[3], tonumber(p[4]), tonumber(p[5])
		if not (slug and i and n) or not askedLog[slug] then return end
		local parts = logParts[slug] or {}
		logParts[slug] = parts
		parts[i] = p[6] or ""
		for k = 1, n do if not parts[k] then return end end
		local line = string.gsub(table.concat(parts, "", 1, n), "%^", "|")
		logParts[slug] = nil
		if string.sub(line, 1, 2) == "L|" then
			local f = store()
			-- (one the download didn't have: these count towards the 200 cap)
			f.logs, f.asked, f.logAt = f.logs or {}, f.asked or {}, f.logAt or {}
			f.asked[slug] = true
			f.logs[slug] = line
			f.logAt[slug] = time()
			logSlug = nil   -- (looked for a moment ago and not there)
			if B.chronFeed and W.UI and W.UI.mode == "rankings" then W.UI:Refresh() end
		end
	end
end

W:On("CHAT_MSG_CHANNEL", function(msg, sender, lang, chanFull, target, flags, zoneId, chanNum, chanName)
	if not msg or string.sub(msg, 1, string.len(FEED) + 1) ~= FEED .. "~" then return end
	local name = strlower(chanName or "")
	if name ~= strlower(CHANNEL) and not string.find(strlower(chanFull or ""), strlower(CHANNEL), 1, true) then return end
	if not OctoRankDB then return end
	B:FeedReceive(msg, sender)
end)

-- the lead's "what I have" every minute, and streams to start (the channel sender at the end sends)
-- (first one 20-40s after login, so a better server can be heard first)
local lastHello
W:Every(1, function()
	if not OctoRankDB or not opts().shareBoard then return end
	local now = GetTime()
	if not lastHello then lastHello = now - 40 + math.random(20) end
	if isLead() then
		if now - lastHello > 60 and chanId() then
			lastHello = now
			local c = B.src
			feedSend("H~" .. (c and c.synced or 0) .. "~" .. (B.chronLines or 0) .. "~" .. clean(c and c.server or "?") .. "~" .. (B.IsMaster() and "1" or "0"))
		end
		-- start a stream someone asked for: one at a time, a minute apart, a full
		-- copy (which also covers every update asked) at most every 30 minutes
		if getn(feedq) == 0 and now - lastStream > STREAM_GAP then
			if pendingFull and now - lastFull > FULL_GAP then
				pendingFull, pendingSince = nil, nil
				buildStream(0)
			elseif pendingSince and now - lastUpdate > UPDATE_GAP then
				local since = pendingSince
				pendingSince = nil
				lastUpdate = now
				buildStream(since)
			end
		end
	elseif want and now >= want.at then
		local mine = B.HaveSynced()
		want = nil
		-- the master answers one ask per 10 minutes: don't ask more than every 5
		-- the master sends updates once an hour: asking every 20 minutes is plenty
		if B.master and B.master.synced > mine and now - lastAsk > 1200 then
			lastAsk = now
			feedSend("A~" .. mine)
		end
	end

	-- (feedq and logq are sent by the channel sender below, paced with the board)
end)

-- forget askers after their window (every table keyed by a name needs eviction),
-- streams whose end never came (keep what arrived), unanswered boss list asks,
-- and keep at most 200 saved boss lists
W:Every(60, function()
	local now = GetTime()
	for sid, s in pairs(recv) do
		if now - s.at > 120 then
			recv[sid] = nil
			if s.got > 0 then applyStream(s, s.from, true) end
		end
	end
	for slug, t in pairs(askedLog) do
		if now - t > 60 then askedLog[slug] = nil; logParts[slug] = nil end
	end
	local f = newTimes()
	-- (only lists asked for over the channel are saved: the download's are read from it)
	local asked = f and f.asked
	if asked then
		local n = 0
		for slug in pairs(asked) do
			if f.logs[slug] then n = n + 1 else asked[slug] = nil end
		end
		if n > 200 then
			while n > 200 do
				local oldest, oldT
				for slug in pairs(asked) do
					local t = f.logAt and f.logAt[slug] or 0
					if not oldT or t < oldT then oldest, oldT = slug, t end
				end
				f.logs[oldest], asked[oldest] = nil, nil
				if f.logAt then f.logAt[oldest] = nil end
				n = n - 1
			end
		end
	end
	for n, t in pairs(askedA) do if now - t > A_EVERY then askedA[n] = nil end end
	for n, q in pairs(askedQ) do if now - q.since > Q_WINDOW then askedQ[n] = nil end end
	for s, t in pairs(logSent) do if now - t > 30 then logSent[s] = nil end end
end)

------------------------------------------------------------------ the channel sender
-- Everything OctoRank says on the hidden channel goes out here, one message
-- at a time: boss lists first (someone is looking at that raid), then guild
-- times, then the feed. The server has a chat limit ("You must wait 7 Seconds
-- before speaking again"), and a message sent while it applies is dropped. So
-- messages go out at most every 1.6 seconds; if the limit still hits, the
-- sender waits as long as the server says, sends the dropped message again,
-- and from then on keeps 0.4 seconds more between messages (saved, up to 4).
-- That red warning is hidden when it's about OctoRank's own message.
local lastChan, pauseUntil, lastThrottle, lastJoin = -100, 0, -100, -100
local joinTries = 0                   -- in a row without getting in: three, then only every ten minutes
local lastMsg                         -- { msg, q, at }: the last message sent
local function chanGap() return OctoRankDB and OctoRankDB.opts.chanGap or 1.6 end
B.ChanGap = chanGap

W:Every(0.2, function()
	if not OctoRankDB or not OctoRankDB.opts.shareBoard then return end
	local now = GetTime()
	if now < pauseUntil or now - lastChan < chanGap() then return end
	local q = (getn(logq) > 0 and logq) or (getn(outq) > 0 and outq) or (getn(feedq) > 0 and feedq)
	if not q then return end
	-- this character is below the server's level to talk in chat channels: it only listens
	if B.Mute() then
		while getn(q) > 0 do tremove(q) end
		return
	end
	local id = chanId()
	if not id then
		if now - lastJoin > (joinTries < 3 and 5 or 600) then lastJoin = now; joinTries = joinTries + 1; B:Join() end
		return
	end
	joinTries = 0
	local msg = tremove(q, 1)
	lastChan = now
	lastMsg = { msg = msg, q = q, at = now }
	SendChatMessage(msg, "CHANNEL", nil, id)
	if q == feedq and feedSent < feedTotal then feedSent = feedSent + 1 end
end)

-- "You must wait 7 Seconds before speaking again": ours if we just sent something
local toldLimit
local function throttled(text)
	local _, _, n = string.find(text or "", "wait (%d+) [Ss]econds? before speaking")
	if not n then return false end
	local now = GetTime()
	if now - lastChan > 3 then return false end   -- not after one of ours: leave it alone
	if now - lastThrottle < 2 then return true end -- the same one, seen twice
	lastThrottle = now
	pauseUntil = now + tonumber(n) + 1
	local o = OctoRankDB.opts
	o.chanGap = math.min(4, chanGap() + 0.4)
	-- the message that hit the limit was dropped: send it again
	if lastMsg and now - lastMsg.at < 3 then
		tinsert(lastMsg.q, 1, lastMsg.msg)
		if lastMsg.q == feedq and feedSent > 0 then feedSent = feedSent - 1 end
		lastMsg = nil
	end
	if not toldLimit then
		toldLimit = true
		W.Print("The server's chat limit kicked in, so OctoRank now sends on its hidden channel every "
			.. o.chanGap .. " seconds. Nothing to do; it remembers this.")
	end
	return true
end
-- "You are unable to speak yet." (24 Nov 2026, a low-level character): the server lets nobody under its
-- level talk in chat channels, so every message to the hidden channel was refused with that line in chat.
-- After one of ours is refused this character only listens (runs and raid times still come in; a group
-- member shares a run) and the line is hidden; it tries again when it levels up. Per character.
local function charKey() return (UnitName("player") or "?") .. "-" .. (GetRealmName() or "?") end
function B.Mute()
	local o = OctoRankDB and OctoRankDB.opts
	local lvl = o and type(o.muteAt) == "table" and o.muteAt[charKey()]
	if not lvl then return false end
	if (UnitLevel("player") or 0) > lvl then
		o.muteAt[charKey()] = nil   -- levelled up since: try again
		return false
	end
	return true
end
local toldMute, lastMute = false, -100
local function noSpeak(text)
	if not text or not string.find(text, "unable to speak", 1, true) then return false end
	local now = GetTime()
	if now - lastChan > 3 and now - lastMute > 3 then return false end   -- not after one of ours
	lastMute = now
	local o = OctoRankDB and OctoRankDB.opts
	if o then
		if type(o.muteAt) ~= "table" then o.muteAt = {} end
		o.muteAt[charKey()] = UnitLevel("player") or 0
	end
	if not toldMute then
		toldMute = true
		W.Print("This character is below the server's level for chat channels, so OctoRank only listens on its hidden channel here: "
			.. "runs and raid times still come in, and anyone in your group shares your runs. It sends again once you level up.")
	end
	return true
end
if UIErrorsFrame and UIErrorsFrame.AddMessage then
	local orig = UIErrorsFrame.AddMessage
	UIErrorsFrame.AddMessage = function(self, text, a1, a2, a3, a4, a5)
		if throttled(text) or noSpeak(text) then return end
		return orig(self, text, a1, a2, a3, a4, a5)
	end
end
W:On("CHAT_MSG_SYSTEM", function(text) throttled(text) end)
-- the refusal line itself, out of the chat windows (only right after one of ours)
if ChatFrame_OnEvent then
	local origChat = ChatFrame_OnEvent
	ChatFrame_OnEvent = function(ev)
		if (ev or event) == "CHAT_MSG_SYSTEM" and noSpeak(arg1) then return end
		return origChat(ev)
	end
end

------------------------------------------------------------------ old raid times
-- The download carries fresh raid times every day (the maintainer's helper publishes a
-- release with them). Five minutes after login (time for the master feed, if the master is
-- online on this realm), raid times older than 3 days get one line in your own chat, at most
-- once a day. Not on the master characters: they make the times.
local staleAt
W:On("PLAYER_ENTERING_WORLD", function() if not staleAt then staleAt = GetTime() + 300 end end)
W:Every(30, function()
	if not staleAt or staleAt < 0 or GetTime() < staleAt or not OctoRankDB then return end
	staleAt = -1
	if B.CanMaster() then return end
	local synced = (B.src and B.src.synced) or B.FeedSynced()
	if not synced or synced <= 0 or time() - synced < 3 * 86400 then return end
	local today = date("%Y-%m-%d")
	if OctoRankDB.opts.staleTold == today then return end
	OctoRankDB.opts.staleTold = today
	W.Print(W.LF("Your raid times were last updated %s. Each UpsiUI update brings new ones, and they also come in when the realm's ranking feed is online.", ago(synced)))
end)

------------------------------------------------------------------ "the master is online"
-- The first time a session hears one of the maintainer's characters (B.MASTERS) feeding
-- this realm: a line in chat, and on screen too when your raid times are behind and a sync
-- starts. The first finished sync after that says how much came in. Once a session each.
local heardMaster, toldDone = {}, nil   -- (only B.MASTERS names get here: a handful at most)
local function onScreen(text)
	if UIErrorsFrame and UIErrorsFrame.AddMessage then UIErrorsFrame:AddMessage(text, 1, 0.82, 0, 1, 6) end
end
function B.MasterHeard(name, behind)
	if heardMaster[name] or not OctoRankDB then return end
	heardMaster[name] = true
	if behind then
		local text = W.LF("%s (the raid times master) is online - your raid times are syncing.", name)
		onScreen(text)
		W.Print(text)
	else
		W.Print(W.LF("%s (the raid times master) is online - your raid times are up to date.", name))
	end
end
function B.FeedDone(name, n)
	if toldDone then return end
	toldDone = true
	local text = W.LF("Raid times synced from %s: %d new or changed.", name, n)
	onScreen(text)
	W.Print(text)
end
