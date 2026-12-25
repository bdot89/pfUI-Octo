if UpsiUI_Skip then return end pfUI:RegisterModule("octoshare-groupgear", "vanilla", function ()
  -- pfUI Octo :: other players' gear for the realm Armory (29 Nov 2026, user: "lets go" on the OctoWoW-Boards design).
  -- Two sources, nothing else:
  --   1 PIGGYBACK  you open an Inspect window yourself: once its items have loaded, that player's gear is noted.
  --   2 GROUP      your party / raid members, at most once a day each: only out of combat, within inspect range, never
  --                while your own Inspect window is open, one NotifyInspect at a time, at least 10 s apart.
  -- Only the realm data bot gets it (OS.EmitBot), packed small, only what changed, one pfUI user per person per day.
  --
  --   gr -> "gr^<entry>;<entry>..."  entry = "<name>=<17 x IIIEE>" (a full set)  or  "<name>+<sIIIEE...>" (changed slots)
  --         17 slots in this order: SLOTS below (shirt 4 and tabard 19 left out). III = item, EE = enchant, in the 64-sign
  --         alphabet A64 (no | ^ ~ } , ` . ; : = +). s = the slot's position (one A64 sign). An empty slot is "00000".
  --
  -- THE USER'S HARD RULE: you are never locked out of your own chat. Gear messages have their own slow lane ON TOP of
  -- the governor (OS.Send): at most one every G.GAP s and G.PERMIN a minute, only when the governor's queue is empty,
  -- never while a chat box is open or within G.TALKHOLD s of you saying anything, never in combat, while AFK or in the
  -- first G.SETTLE s after a loading screen. Any "too fast" / "muted" system line stops gear for the session and drops
  -- its queue. The queue holds G.QMAX messages' worth; past that the oldest go.
  local OS = pfUI.octoshare
  if not OS or not OS.EmitBot then return end
  local G = {}
  OS.groupgear = G

  G.SLOTS = { 1, 2, 3, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18 }
  G.A64 = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-_"
  G.GAP = 15            -- seconds between gear messages, at least
  G.PERMIN = 4          -- gear messages a minute, at most
  G.TALKHOLD = 20       -- seconds after you said anything
  G.SETTLE = 60         -- seconds after login / a loading screen
  G.QMAX = 15           -- messages' worth waiting, at most (3 players each)
  G.PER = 3             -- players per message, at most
  G.ROOM = 200          -- bytes of entries per message (the TW route leaves about 213)
  G.SCAN = false        -- (29 Nov 2026, user's tests: switching this feature on in a group ran Lua out of memory and froze /
                        -- crashed the game - lmemPool.cpp - within seconds; our quiet NotifyInspect on group members set
                        -- off a runaway loop, likely in the client's own inspect code. Off for good: gear comes only from
                        -- Inspect windows the player opens.) G.ScanGroup stays for tests only.
  G.INSPECT_GAP = 10   -- seconds between our own inspects
  G.INSPECT_WAIT = 2    -- seconds for the items to arrive after NotifyInspect / the Inspect window opening
  G.RETRY = 600         -- a member whose items did not come is tried again after this
  G.DELTA_MAX = 8       -- more changed slots than this: send the full set

  G.q = {}              -- waiting entries (strings)
  G.sentAt = {}         -- when gear messages went out (the last minute)
  G.stopped = false     -- a throttle line was seen: no more gear this session
  G.settleUntil = 0
  G.inspectAt = -100
  G.pending = nil       -- { unit, name, at } our own NotifyInspect, waiting for the items
  G.tried = {}          -- name -> when its items did not come
  G.piggy = nil         -- { name, at, done } the Inspect window you opened

  -- ---------------------------------------------------------------- saved: switch, what was sent per person, who claimed whom
  function G.DB()
    pfUI_cache = pfUI_cache or {}
    pfUI_cache.octogear = pfUI_cache.octogear or {}
    local d = pfUI_cache.octogear
    d.rows = d.rows or {}     -- name -> { day, row } the last full row sent (per realm below)
    d.claims = d.claims or {} -- name -> day another pfUI user took them
    return d
  end
  -- (29 Nov 2026, user: "a quick fix for the crashing") off for everyone until pfUI uses less memory: a game near the
  -- client's Lua memory limit (pfQuest's data) froze / crashed with this on. A new key, so the old "on" does not count.
  function G.On() return G.DB().on2 == true end
  function G.SetOn(v) G.DB().on2 = v and true or false if not v then G.q = {} end end
  local function Realm() return GetRealmName and GetRealmName() or "?" end
  function G.Today() return (date and date("%Y-%m-%d")) or "?" end
  local function Key(name) return Realm() .. "/" .. name end

  -- ---------------------------------------------------------------- packing
  function G.Enc(n, width)
    n = math.floor(tonumber(n) or 0)
    local top = 1
    for _ = 1, width do top = top * 64 end
    if n < 0 or n >= top then n = 0 end                    -- out of range (a custom enchant): sent as none
    local s = ""
    for _ = 1, width do
      local d = n - math.floor(n / 64) * 64
      s = string.sub(G.A64, d + 1, d + 1) .. s
      n = math.floor(n / 64)
    end
    return s
  end
  function G.Dec(s)
    local n = 0
    for i = 1, string.len(s) do
      local p = string.find(G.A64, string.sub(s, i, i), 1, true)
      if not p then return nil end
      n = n * 64 + p - 1
    end
    return n
  end
  -- a unit's gear as the 17-slot row (nil when nothing is readable yet)
  function G.Row(unit, old)
    if not GetInventoryItemLink then return nil end
    local parts, got = {}, 0
    for n, slot in ipairs(G.SLOTS) do
      local link = GetInventoryItemLink(unit, slot)
      local at, to, id, ench
      if link then at, to, id, ench = string.find(link, "item:(%d+):(%d+)") end
      if id then got = got + 1 end
      -- (25 Dec 2026) a DMorph look is not their gear: what was known of that slot stays (else empty)
      if id and pfUI.api.WrongItem(link, slot) == "look" then
        local was = old and string.len(old) == table.getn(G.SLOTS) * 5 and string.sub(old, n * 5 - 4, n * 5)
        table.insert(parts, was or (G.Enc(nil, 3) .. G.Enc(nil, 2)))
      else
        table.insert(parts, G.Enc(id, 3) .. G.Enc(ench, 2))
      end
    end
    if got == 0 then return nil end
    return table.concat(parts)
  end
  -- what to send for this person: a full row, a delta, or nothing (unchanged)
  function G.Entry(name, row, old)
    if not row then return nil end
    if old == row then return nil end
    if not old or string.len(old) ~= string.len(row) then return name .. "=" .. row end
    local ch = {}
    for i = 1, table.getn(G.SLOTS) do
      local a, b = string.sub(old, i * 5 - 4, i * 5), string.sub(row, i * 5 - 4, i * 5)
      if a ~= b then table.insert(ch, string.sub(G.A64, i, i) .. b) end
    end
    if table.getn(ch) > G.DELTA_MAX then return name .. "=" .. row end
    return name .. "+" .. table.concat(ch)
  end

  -- ---------------------------------------------------------------- noting a player's gear
  function G.Claimed(name)
    return G.DB().claims[Key(name)] == G.Today()
  end
  function G.DoneToday(name)
    local r = G.DB().rows[Key(name)]
    return (r and r.day == G.Today()) or G.Claimed(name)
  end
  -- queue this person's gear (once a day each, only if it changed), and tell the group so nobody else sends them
  function G.Note(unit, name)
    if not G.On() or G.stopped or not name or name == "" then return false end
    if UnitName and name == (UnitName("player")) then return false end     -- your own goes with your heartbeat (1.3.1)
    local db = G.DB()
    local k = Key(name)
    local old = db.rows[k] and db.rows[k].row
    local row = G.Row(unit, old)
    if not row then return false end
    db.rows[k] = { day = G.Today(), row = row }
    local e = G.Entry(name, row, old)
    if e then
      table.insert(G.q, e)
      while table.getn(G.q) > G.QMAX * G.PER do table.remove(G.q, 1) end   -- the oldest go
    end
    G.Claim(name)
    return true
  end
  -- "got <name>" to the raid / party (a hidden addon message through the governor, never a chat line)
  G.PREFIX = "pfOG"
  OS.OURS[G.PREFIX] = true
  function G.Claim(name)
    local chan = (GetNumRaidMembers and GetNumRaidMembers() > 0 and "RAID")
      or (GetNumPartyMembers and GetNumPartyMembers() > 0 and "PARTY") or nil
    if chan and OS.Send then OS.Send(G.PREFIX, "got^" .. name, chan) end
  end
  function G.Heard(prefix, msg, sender)
    if prefix ~= G.PREFIX or type(msg) ~= "string" then return end
    if UnitName and sender == (UnitName("player")) then return end
    local _, _, name = string.find(msg, "^got%^(.+)$")
    if name then G.DB().claims[Key(name)] = G.Today() end
  end

  -- ---------------------------------------------------------------- 1: the Inspect window you opened
  local function InspectOpen() return InspectFrame and InspectFrame.IsShown and InspectFrame:IsShown() and true or false end
  function G.Piggyback(now)
    if not InspectOpen() then G.piggy = nil return end
    local unit = InspectFrame.unit or "target"
    if not (UnitExists and UnitExists(unit) and UnitIsPlayer and UnitIsPlayer(unit)) then return end
    local name = UnitName and (UnitName(unit))
    if not name then return end
    if not G.piggy or G.piggy.name ~= name then G.piggy = { name = name, at = now } return end
    if G.piggy.done or now - G.piggy.at < G.INSPECT_WAIT then return end
    G.piggy.done = true
    if not G.DoneToday(name) then G.Note(unit, name) end
  end

  -- ---------------------------------------------------------------- 2: group members, once a day each
  function G.Members()
    local list = {}
    local raid = GetNumRaidMembers and GetNumRaidMembers() or 0
    if raid > 0 then for i = 1, raid do table.insert(list, "raid" .. i) end
    else for i = 1, (GetNumPartyMembers and GetNumPartyMembers() or 0) do table.insert(list, "party" .. i) end end
    return list
  end
  local function InCombat() return (UnitAffectingCombat and UnitAffectingCombat("player")) and true or false end
  function G.ScanGroup(now)
    if InspectOpen() then G.pending = nil return end                       -- never while YOUR Inspect window is open
    if InCombat() then return end
    if G.pending then
      if now - G.pending.at < G.INSPECT_WAIT then return end
      local p = G.pending
      G.pending = nil
      if UnitName and (UnitName(p.unit)) == p.name and not G.Note(p.unit, p.name) then G.tried[p.name] = now end
      return
    end
    if now - G.inspectAt < G.INSPECT_GAP or not NotifyInspect then return end
    for _, u in ipairs(G.Members()) do
      local name = UnitName and (UnitName(u))
      if name and name ~= (UnitName("player")) and not G.DoneToday(name)
        and not (G.tried[name] and now - G.tried[name] < G.RETRY)
        and UnitIsPlayer and UnitIsPlayer(u) and (not UnitIsConnected or UnitIsConnected(u))
        and CheckInteractDistance and CheckInteractDistance(u, 1) then
        G.inspectAt = now
        G.pending = { unit = u, name = name, at = now }
        pcall(NotifyInspect, u)
        return
      end
    end
  end

  -- ---------------------------------------------------------------- the slow lane
  function G.CanSend(now)
    if G.stopped or not G.On() or table.getn(G.q) == 0 then return false end
    if not OS.Enabled() or not OS.Master() then return false end
    if now < G.settleUntil then return false end
    if InCombat() or now < (OS.combatUntil or 0) then return false end
    if OS.IsAfk and OS.IsAfk() then return false end
    if now - (OS.userChatAt or 0) < G.TALKHOLD then return false end
    if OS.UserBusy and OS.UserBusy(now) then return false end                 -- a chat box open
    if (OS.qn or 0) > 0 then return false end                                 -- the governor has its own work: wait
    if now < (OS.silentUntil or 0) then return false end
    local recent = {}
    for _, t in ipairs(G.sentAt) do if now - t < 60 then table.insert(recent, t) end end
    G.sentAt = recent
    if table.getn(recent) >= G.PERMIN then return false end
    if table.getn(recent) > 0 and now - recent[table.getn(recent)] < G.GAP then return false end
    return true
  end
  -- up to G.PER entries that fit G.ROOM, as one "gr" record
  function G.TakeMessage()
    local take, len = {}, 0
    while table.getn(G.q) > 0 and table.getn(take) < G.PER do
      local e = G.q[1]
      local add = string.len(e) + (len > 0 and 1 or 0)
      if len > 0 and len + add > G.ROOM then break end
      table.insert(take, table.remove(G.q, 1))
      len = len + add
    end
    if table.getn(take) == 0 then return nil end
    return table.concat(take, ";")
  end
  function G.Tick(now)
    if not G.CanSend(now) then return false end
    local msg = G.TakeMessage()
    if not msg then return false end
    table.insert(G.sentAt, now)
    OS.EmitBot("gr", msg)
    return true
  end
  -- any throttle / mute line: no more gear this session
  local THROTTLE = { "too quickly", "too fast", "wait a", "being muted", "you are muted", "spamming", "throttl" }
  function G.System(text)
    text = string.lower(text or "")
    for _, s in ipairs(THROTTLE) do
      if string.find(text, s, 1, true) then G.stopped = true G.q = {} G.pending = nil return true end
    end
    return false
  end

  -- ---------------------------------------------------------------- events
  local f = CreateFrame("Frame")
  f:RegisterEvent("PLAYER_ENTERING_WORLD")
  f:RegisterEvent("CHAT_MSG_SYSTEM")
  f:RegisterEvent("CHAT_MSG_ADDON")
  f:SetScript("OnEvent", function()
    if event == "PLAYER_ENTERING_WORLD" then
      -- (who was taken on another day no longer matters: they piled up in the saved file)
      local claims, today = G.DB().claims, G.Today()
      for name, day in pairs(claims) do if day ~= today then claims[name] = nil end end
      G.settleUntil = (GetTime and GetTime() or 0) + G.SETTLE
    elseif event == "CHAT_MSG_SYSTEM" then if G.On() then G.System(arg1) end
    elseif event == "CHAT_MSG_ADDON" then G.Heard(arg1, arg2, arg4) end
  end)
  pfUI.api.libclient.Every(f, .2, function()
    if not G.On() or G.stopped or not OS.Enabled() then return end
    local now = GetTime and GetTime() or 0
    if (this.at or 0) > now then return end
    this.at = now + 0.5
    G.Piggyback(now)
    if G.SCAN and now >= G.settleUntil then G.ScanGroup(now) end
    G.Tick(now)
  end)
end)
