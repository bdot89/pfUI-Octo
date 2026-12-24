if UpsiUI_Skip then return end pfUI:RegisterModule("octoshare-feeds", "vanilla:tbc", function ()
  -- pfUI Octo :: OctoShare feeds (27 Nov 2026, phase 2). The NEW crowd data that nothing shared before, each one a tiny
  -- record through OctoShare.Emit (prefix pfOS) - so it rides the same throttle-safe governor (paced, silent in combat)
  -- and the same realm channel, and is collected by the master the same way. Off unless C.octoshare.enable = "1".
  --   bgq  a battleground queue popped: how long you waited  ->  "bgq^<map>^<faction>^<seconds>"
  --   bgr  a battleground ended: did your side win            ->  "bgr^<map>^<faction>^<1|0>"
  --   pop  where you are, now and then: an activity heatmap   ->  "pop^<zone>^<faction>"
  --   death  you died: where, your level, what hit you last   ->  "death^<zone>^<level>^<killer>"   (28 Nov 2026)
  --   crit   you beat your own biggest crit / crit heal       ->  "crit^<amount>^<spell>^<dmg|heal>"
  --   hb     heartbeat with the zone ping, realm data bot ONLY ->  "hb^<zone>^<level>^<class>^<ms>^<version>^<status>^<dlls>"
  --          (also sent when the realm bot pings the guild - emp's ping, 28 Nov 2026)
  --   gear   your own worn items, realm data bot ONLY        ->  "gear^<stamp>^<part>^<parts>^<slot>:<item>:<enchant>:<suffix>,..."
  --   sg     players seen nearby, realm data bot ONLY            ->  "sg^<zone>^<guilds>^<name.level.class.race.guild#,...>"
  -- The master turns these into "queues are fast now", realm PvP win rates and a where-is-everyone heatmap.
  local OS = pfUI.octoshare
  if not OS or not OS.Emit then return end

  local function Faction() return (UnitFactionGroup and UnitFactionGroup("player")) or "?" end
  local function Clean(s) return (string.gsub(s or "", "[%^|,`]", " ")) end   -- keep our separators out of a value

  -- ---------------------------------------------------------------- battlegrounds
  local F = { status = {}, reported = nil }
  OS.feeds = F

  -- queue pop: the moment a queue turns to "confirm", read how long it waited
  -- (28 Nov 2026, user: "BGs have been popping all day" - yet not one queue time reached the boards) this client already
  -- reports 0 waited the moment a queue pops ("confirm"), so the wait is remembered WHILE queued: the game's own
  -- figure when it gives one, else our own clock from the moment the queue started.
  F.queuedAt, F.waited, F.waitedAt = {}, {}, {}
  function F.CheckQueues()
    local now = GetTime and GetTime() or 0
    for i = 1, 3 do
      local ok, status, map = pcall(GetBattlefieldStatus, i)
      if not ok then status = nil end
      local was = F.status[i]
      if status == "queued" then
        if was ~= "queued" or not F.queuedAt[i] then F.queuedAt[i] = now end
        local ok2, ms = pcall(GetBattlefieldTimeWaited, i)
        if ok2 and ms and ms > 0 then F.waited[i], F.waitedAt[i] = ms / 1000, now end
      elseif status == "confirm" and was ~= "confirm" then
        local secs = 0
        if F.waited[i] then secs = F.waited[i] + (now - (F.waitedAt[i] or now))    -- the game's figure, brought up to now
        elseif F.queuedAt[i] then secs = now - F.queuedAt[i] end                 -- or our own clock
        secs = math.floor(secs)
        if map and secs > 0 and secs < 36000 then
          OS.Emit("bgq", Clean(map) .. "^" .. Faction() .. "^" .. secs)
        end
      end
      if status ~= "queued" then F.queuedAt[i], F.waited[i], F.waitedAt[i] = nil, nil, nil end
      F.status[i] = status
    end
  end

  -- result: when a battleground has a winner, report win / loss once for this match
  function F.InBattleground()
    for i = 1, 3 do
      local ok, status = pcall(GetBattlefieldStatus, i)
      if ok and status == "active" then return true end
    end
    return false
  end
  function F.CheckResult()
    local ok, winner = pcall(GetBattlefieldWinner)
    if not ok or winner == nil then F.reported = nil return end
    if F.reported then return end
    F.reported = true
    local map = (GetRealZoneText and GetRealZoneText()) or (GetZoneText and GetZoneText()) or "?"
    -- winner: 0 = Horde, 1 = Alliance (vanilla). Our side won when it matches our faction.
    local mine = Faction() == "Alliance" and 1 or 0
    OS.Emit("bgr", Clean(map) .. "^" .. Faction() .. "^" .. (winner == mine and 1 or 0))
  end

  -- ---------------------------------------------------------------- population heatmap
  -- one small ping of your zone now and then (default every 6 min). The governor holds it in combat, so it only ever
  -- goes out while you are idle - never in a fight. The master counts pings per zone per hour.
  F.POP_EVERY = 360
  function F.Ping()
    local zone = (GetRealZoneText and GetRealZoneText()) or (GetZoneText and GetZoneText())
    if not zone or zone == "" then return end
    OS.Emit("pop", Clean(zone) .. "^" .. Faction())
    F.Heartbeat(zone)
  end

  -- ---------------------------------------------------------------- heartbeat (28 Nov 2026)
  -- User (after emp's SuperWoW "ping the guild, clients answer" test): every pfUI Octo player reports, realm-wide, to the
  -- realm's data bot only - pushed with the zone ping, never asked for. pfUI never takes commands from anyone: it only
  -- reports. No machine / account data, just what other players could see or ask: where, level, class, the game's own
  -- latency, the pfUI Octo version and a status.
  --   hb  ->  "hb^<zone>^<level>^<class>^<latency ms>^<pfUI Octo version>^<status>"   status = afk,dnd,bgq,inst or ""
  local function Try(fn, a) if type(fn) ~= "function" then return nil end local ok, r = pcall(fn, a) if ok then return r end end
  -- 1.12 has no UnitIsAFK / UnitIsDND (not in WoW.exe; a DLL may add them): the game's own system lines say it too
  F.afk, F.dnd = false, false
  function F.System(msg)
    if type(msg) ~= "string" then return end
    local m = string.lower(msg)
    if string.find(m, "you are now afk", 1, true) then F.afk = true
    elseif string.find(m, "no longer afk", 1, true) then F.afk = false
    elseif string.find(m, "you are now dnd", 1, true) then F.dnd = true
    elseif string.find(m, "no longer marked dnd", 1, true) or string.find(m, "no longer dnd", 1, true) then F.dnd = false end
  end
  function F.Status()
    local s = {}
    if F.afk or Try(UnitIsAFK, "player") then table.insert(s, "afk") end
    if F.dnd or Try(UnitIsDND, "player") then table.insert(s, "dnd") end
    for i = 1, 3 do
      local ok, st = pcall(GetBattlefieldStatus, i)
      if ok and (st == "queued" or st == "confirm") then table.insert(s, "bgq") break end
    end
    if Try(IsInInstance) then table.insert(s, "inst") end
    return table.concat(s, ",")
  end
  function F.Latency()
    if type(GetNetStats) ~= "function" then return "" end
    local ok, _, _, lat = pcall(GetNetStats)
    lat = ok and tonumber(lat)
    return lat and lat > 0 and lat < 100000 and tostring(math.floor(lat)) or ""
  end
  -- (28 Nov 2026) which client DLLs this game runs, as letters: S SuperWoW, N nampower, C ClassicAPI, U UnitXP SP3.
  -- Only "is it there" (no versions, paths or machine data) - so the boards can show who has what.
  function F.Dlls()
    local s = ""
    if rawget(_G, "SUPERWOW_VERSION") then s = s .. "S" end
    if rawget(_G, "GetNampowerVersion") then s = s .. "N" end
    if rawget(_G, "C_UnitAuras") then s = s .. "C" end
    local lc = pfUI.api and pfUI.api.libclient
    if lc and lc.hasSP3 == nil and lc.Distance then pcall(lc.Distance, "player") end
    if lc and lc.hasSP3 then s = s .. "U" end
    return s
  end
  F.hbAt = 0
  function F.Heartbeat(zone)
    if not OS.EmitBot then return end
    zone = zone or (GetRealZoneText and GetRealZoneText()) or (GetZoneText and GetZoneText()) or ""
    local _, class
    if UnitClass then _, class = UnitClass("player") end
    local ver = pfUI.version and pfUI.version.octo or "?"
    F.hbAt = GetTime and GetTime() or 0
    -- the 7th field (DLL letters) is new in 1.2.90; older workers read only the first six
    OS.EmitBot("hb", Clean(zone) .. "^" .. (UnitLevel and UnitLevel("player") or 0) .. "^" .. Clean(class or "")
      .. "^" .. F.Latency() .. "^" .. Clean(tostring(ver)) .. "^" .. F.Status() .. "^" .. F.Dlls())
  end

  -- ---------------------------------------------------------------- emp's ping (28 Nov 2026)
  -- User: merge emp's "a ping goes out, clients answer" with the heartbeat. The realm data bot sends "ping^<n>" on the
  -- guild addon channel every few minutes; pfUI answers with a heartbeat. Rules: only the realm's hard-set bot is
  -- answered (OS.RealmBot - nobody else can make the guild send), at most once a minute, after a random 2-20 s so a
  -- whole guild does not answer at once, through the governor (never in combat). It only REPORTS: a ping can make pfUI
  -- do nothing else.
  F.pingDue = nil
  function F.Pinged(prefix, msg, chan, sender)
    if prefix ~= OS.PREFIX or chan ~= "GUILD" or type(msg) ~= "string" or string.sub(msg, 1, 5) ~= "ping^" then return end
    local bot = OS.RealmBot and OS.RealmBot()
    if not bot or sender ~= bot then return end
    local now = GetTime and GetTime() or 0
    if now - F.hbAt < 60 or F.pingDue then return end
    F.pingDue = now + 2 + math.random() * 18
  end

  -- ---------------------------------------------------------------- players seen nearby: REMOVED (1.2.97)
  -- (29 Nov 2026, user: "Do we need the player nameplate scan anymore really") No. The realm bots' /who sweep sees
  -- everyone online on every realm and faction and they ask talents themselves, so pfUI no longer scans nameplates,
  -- target, mouseover or party for the boards. Nothing about other players is sent any more.

  -- ---------------------------------------------------------------- deaths
  -- the last thing that hurt you (combat log, 1.12 English lines), kept 15 s; PLAYER_DEAD reports it. Sent through the
  -- governor, so it waits until you are out of combat like everything else.
  F.lastHit, F.lastHitAt = nil, 0
  function F.Hurt(msg)
    if type(msg) ~= "string" then return end
    local _, _, who = string.find(msg, "^(.+)'s .+ hits you for")
    if not who then _, _, who = string.find(msg, "^(.+)'s .+ crits you for") end
    if not who then _, _, who = string.find(msg, "^(.+) hits you for") end
    if not who then _, _, who = string.find(msg, "^(.+) crits you for") end
    if not who then _, _, who = string.find(msg, "^You suffer %d+ .- damage from (.+)'s ") end
    if who and string.len(who) < 60 then
      F.lastHit, F.lastHitAt = who, (GetTime and GetTime() or 0)
    end
  end
  function F.Died()
    local zone = (GetRealZoneText and GetRealZoneText()) or (GetZoneText and GetZoneText()) or "?"
    local killer = ""
    if F.lastHit and (GetTime and GetTime() or 0) - F.lastHitAt < 15 then killer = F.lastHit end
    OS.Emit("death", Clean(zone) .. "^" .. (UnitLevel and UnitLevel("player") or 0) .. "^" .. Clean(killer))
    F.lastHit = nil
  end

  -- ---------------------------------------------------------------- personal crit records
  -- only a NEW best is sent (kept in pfUI_cache.octoshare.rec), so this is rare: a handful of lines a week
  function F.Records()
    -- (never assign the saved variable itself here: modules run in pfUI's environment, so it would shadow the real one)
    if type(pfUI_cache) ~= "table" then F.recTmp = F.recTmp or {} return F.recTmp end
    if type(pfUI_cache.octoshare) ~= "table" then pfUI_cache.octoshare = {} end
    local d = pfUI_cache.octoshare
    d.rec = type(d.rec) == "table" and d.rec or {}
    return d.rec
  end
  function F.Crit(msg, heal)
    if type(msg) ~= "string" then return end
    local _, spell, amount
    if heal then
      _, _, spell, amount = string.find(msg, "^Your (.+) critically heals .- for (%d+)")
    else
      _, _, spell, amount = string.find(msg, "^Your (.+) crits .- for (%d+)")
      if not spell then
        _, _, amount = string.find(msg, "^You crit .- for (%d+)")
        if amount then spell = "Melee" end
      end
    end
    amount = tonumber(amount)
    if not spell or not amount or amount <= 0 or amount > 100000 then return end
    local kind = heal and "heal" or "dmg"
    local rec = F.Records()
    if amount <= (tonumber(rec[kind]) or 0) then return end
    rec[kind] = amount
    OS.Emit("crit", amount .. "^" .. Clean(spell) .. "^" .. kind)
  end

  -- ---------------------------------------------------------------- your own gear (29 Nov 2026, emp's plan "A")
  -- For the boards' Armory: what YOU wear (the 19 equipment slots: item, enchant, random suffix), to the realm data bot
  -- only. Never anyone else's, never bags or bank. Sent 8 s after the last gear change (a set swap = one report), only
  -- when it differs from the last one sent, and through the governor like everything else (never in combat).
  --   "gear^<stamp>^<part>^<parts>^<slot>:<item>:<enchant>:<suffix>,..."   (a full set is usually 2 parts)
  F.GEAR_WAIT = 8
  F.GEAR_PART = 150            -- slot text per record, so each fits the bot's whisper room with the header
  F.gearDue, F.gearSent = nil, nil
  function F.GearText()
    local list = {}
    for slot = 1, 19 do
      local link = GetInventoryItemLink and GetInventoryItemLink("player", slot)
      if link then
        local _, _, id, ench, suffix = string.find(link, "item:(%d+):(%d+):(%-?%d+)")
        if id then table.insert(list, slot .. ":" .. id .. ":" .. ench .. ":" .. suffix) end
      end
    end
    return list
  end
  function F.GearParts(list)
    local parts, cur = {}, ""
    for _, e in ipairs(list) do
      if cur ~= "" and string.len(cur) + string.len(e) + 1 > F.GEAR_PART then table.insert(parts, cur) cur = "" end
      cur = cur == "" and e or (cur .. "," .. e)
    end
    if cur ~= "" then table.insert(parts, cur) end
    return parts
  end
  function F.SendGear(force)
    if not OS.EmitBot then return end
    local list = F.GearText()
    if table.getn(list) == 0 then return end
    local all = table.concat(list, ",")
    if not force and all == F.gearSent then return end      -- nothing changed since the last report
    F.gearSent = all
    local parts = F.GearParts(list)
    local stamp = time and time() or 0
    local n = table.getn(parts)
    for i = 1, n do OS.EmitBot("gear", stamp .. "^" .. i .. "^" .. n .. "^" .. parts[i]) end
  end
  function F.GearChanged(unit)
    if unit and unit ~= "player" then return end
    F.gearDue = (GetTime and GetTime() or 0) + F.GEAR_WAIT
  end

  -- ---------------------------------------------------------------- events + tick
  local ev = CreateFrame("Frame")
  ev:RegisterEvent("UNIT_INVENTORY_CHANGED")
  ev:RegisterEvent("PLAYER_ENTERING_WORLD")
  ev:RegisterEvent("UPDATE_BATTLEFIELD_STATUS")
  ev:RegisterEvent("UPDATE_BATTLEFIELD_SCORE")
  ev:RegisterEvent("PLAYER_DEAD")
  ev:RegisterEvent("CHAT_MSG_COMBAT_CREATURE_VS_SELF_HITS")
  ev:RegisterEvent("CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE")
  ev:RegisterEvent("CHAT_MSG_COMBAT_HOSTILEPLAYER_HITS")
  ev:RegisterEvent("CHAT_MSG_SPELL_HOSTILEPLAYER_DAMAGE")
  ev:RegisterEvent("CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE")
  ev:RegisterEvent("CHAT_MSG_COMBAT_SELF_HITS")
  ev:RegisterEvent("CHAT_MSG_SPELL_SELF_DAMAGE")
  ev:RegisterEvent("CHAT_MSG_SPELL_SELF_BUFF")
  ev:RegisterEvent("CHAT_MSG_SYSTEM")
  ev:RegisterEvent("CHAT_MSG_ADDON")
  -- the DLLs' own events (a plain client has neither; registering an unknown event is harmless, pcall for safety)
  ev:SetScript("OnEvent", function()
    if event == "CHAT_MSG_SYSTEM" then F.System(arg1) return end
    if not OS.Enabled() then return end
    if event == "UNIT_INVENTORY_CHANGED" then F.GearChanged(arg1)
    elseif event == "PLAYER_ENTERING_WORLD" then if not F.gearSent then F.GearChanged("player") end
    elseif event == "CHAT_MSG_ADDON" then F.Pinged(arg1, arg2, arg3, arg4)
    elseif event == "UPDATE_BATTLEFIELD_STATUS" then F.CheckQueues()
    elseif event == "UPDATE_BATTLEFIELD_SCORE" then F.CheckResult()
    elseif event == "PLAYER_DEAD" then F.Died()
    elseif event == "CHAT_MSG_COMBAT_SELF_HITS" or event == "CHAT_MSG_SPELL_SELF_DAMAGE" then F.Crit(arg1, false)
    elseif event == "CHAT_MSG_SPELL_SELF_BUFF" then F.Crit(arg1, true)
    else F.Hurt(arg1) end
  end)
  pfUI.api.libclient.Every(ev, .2, function()
    if not OS.Enabled() then return end
    local now = GetTime and GetTime() or 0
    -- the bot's ping, answered after its random delay
    if F.pingDue and now >= F.pingDue then
      F.pingDue = nil
      F.Heartbeat()
    end
    -- (28 Nov 2026) battleground results: the scoreboard event only fires when someone opens it, so while inside a
    -- battleground the winner is checked every 3 s (one report per match, F.reported)
    if F.gearDue and now >= F.gearDue and not (UnitAffectingCombat and UnitAffectingCombat("player")) then
      F.gearDue = nil
      F.SendGear()
    end
    if (this.bgAt or 0) <= now then
      this.bgAt = now + 3
      if F.InBattleground() then F.CheckResult() end
    end
    if (this.popAt or 0) > now then return end
    this.popAt = now + F.POP_EVERY + math.random() * 60   -- jitter so a whole guild logging in together does not ping at once
    F.Ping()
  end)
end)
