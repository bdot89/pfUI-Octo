if UpsiUI_Skip then return end pfUI:RegisterModule("rares", "vanilla", function ()
  -- Rare spawn tracker, Phase 1 (1 Jan 2027; Discord - Fqte: "Auto marker that targets rare mobs in the zone ... a voice
  -- alert", "Kill/spawn tracking ... if you are trying to farm"; user: "full tracking ... when in the zone the best alert
  -- we can do"). The spawn data is already here: pfQuest's bundled DB holds 453 rares (440 with coords, custom OctoWoW
  -- rares included, ids up to 92212) in pfDB.meta.rares + pfDB.units[id].coords{ x, y, zone, respawn }. We read it live.
  --
  -- LIGHT (user rule): we keep only a name<->id map (a few hundred small strings), NOT every rare's coords; a rare's
  -- record is fetched from pfQuest only when needed (a due-time, the map). Detection is by NAME off the nameplate scan we
  -- already run for DoTs (no tab-targeting), so it needs no zone lookup. The scan loop runs ONLY while the tracker is on.
  -- Phase 2 (realm-wide live timers over the bots) and the map pins / arrow are separate slices.

  local C = pfUI_config
  local lower, find, getn = string.lower, string.find, table.getn
  local R = { lastalert = {}, kids = {}, nkids = -1, alertgap = 45, scangap = 1 }
  pfUI.rares = R

  -- ---------------------------------------------------------------- seams (the game by default; tests swap these)
  R.pfdb = _G.pfDB
  function R.now() return _G.GetTime and _G.GetTime() or 0 end
  function R.On() return R.force == true or (R.force ~= false and C and C.rares and C.rares.enable == "1") end
  -- every setting is read here, with a safe default, so the tracker runs fully even before its page writes a value
  local function opt(k, default)
    local g = C and C.rares
    if g and g[k] ~= nil and g[k] ~= "" then return g[k] end
    return default
  end
  R.opt = opt
  -- the master switch was turned off: drop any pins/arrow we put up
  function R.Switched() if not R.On() then R.Unpin() end end
  -- the player's current pfQuest zone id, or nil when we cannot tell (then we never block on it)
  function R.CurZone()
    local m = _G.pfMap
    if m and m.GetPlayerMapID then local ok, z = pcall(function() return m:GetPlayerMapID() end) if ok then return z end end
    return nil
  end
  -- rare vs rare-elite: pfQuest rank 2 = rare-elite, 4 = rare. "Only rares" drops the elites.
  function R.RankOK(id)
    if opt("elites", "1") ~= "0" then return true end
    local rec = R.Rec(id)
    return not (rec and rec.rnk == 2)
  end
  -- "only this zone's rares": skip a rare with no spawn in the zone you are standing in
  function R.ZoneOK(id)
    if opt("zoneonly", "0") == "0" then return true end
    local here = R.CurZone()
    if not here then return true end
    local rec = R.Rec(id)
    if not rec or not rec.coords then return true end
    for i = 1, getn(rec.coords) do if rec.coords[i][3] == here then return true end end
    return false
  end

  function R.Store()
    if type(_G.pfUI_cache) ~= "table" then _G.pfUI_cache = {} end
    if type(_G.pfUI_cache.rares) ~= "table" then _G.pfUI_cache.rares = {} end
    return _G.pfUI_cache.rares
  end

  -- ---------------------------------------------------------------- the rare list, from pfQuest (built once, on first use)
  -- R.byId[id] = name, R.byName[lowername] = id. Coords stay in pfQuest; R.Rec fetches one only when asked.
  function R.Build()
    if R.byId then return R.byId end
    R.byId, R.byName = {}, {}
    local db = R.pfdb
    local meta = db and db.meta and db.meta.rares
    local units = db and db.units
    if not meta or not units then return R.byId end
    for id in pairs(meta) do
      local nm = (units.enUS and units.enUS[id]) or (units.loc and units.loc[id])
      if type(nm) == "string" and nm ~= "" then
        R.byId[id] = nm
        R.byName[lower(nm)] = id
      end
    end
    return R.byId
  end
  function R.Rec(id)
    local db = R.pfdb
    return db and db.units and db.units.data and db.units.data[id]
  end
  -- the shortest real respawn among a rare's spawns (seconds), or nil
  function R.Respawn(id)
    local rec = R.Rec(id)
    if not rec or not rec.coords then return nil end
    local best
    for i = 1, getn(rec.coords) do
      local r = rec.coords[i][4]
      if r and r > 0 and (not best or r < best) then best = r end
    end
    return best
  end
  -- seconds until it is due back (negative = already due), or nil when we have no kill time / no timer
  function R.DueIn(id, now)
    local s = R.Store()[id]
    local resp = R.Respawn(id)
    if not s or not s.killed or not resp then return nil end
    return (s.killed + resp) - (now or R.now())
  end

  -- ---------------------------------------------------------------- tracking
  function R.Sighted(id, guid)
    local now = R.now()
    local s = R.Store()
    local rec = s[id] or {}
    s[id] = rec
    rec.seen, rec.guid = now, guid
    if R.Report then R.Report(id, "s") end
    local gap = tonumber(opt("alertgap", R.alertgap)) or R.alertgap
    if not R.lastalert[id] or now - R.lastalert[id] > gap then
      R.lastalert[id] = now
      R.Alert(id, guid)
      if opt("autopin", "0") ~= "0" then R.Pin(id) end
    end
  end
  function R.Killed(id)
    R.Build()
    local now = R.now()
    local s = R.Store()
    local rec = s[id] or {}
    s[id] = rec
    rec.killed, rec.seen = now, now
    R.lastalert[id] = nil
    if R.Report then R.Report(id, "k") end
    R.Flash((R.byId[id] or "Rare") .. " down - respawn timer started", 1, .82, 0)
  end

  -- ---------------------------------------------------------------- the alert (effects; tests override these)
  function R.Flash(text, r, g, b)
    if _G.UIErrorsFrame then _G.UIErrorsFrame:AddMessage(text, r or .2, g or .9, b or 1, 1, 6) end
    if _G.DEFAULT_CHAT_FRAME then _G.DEFAULT_CHAT_FRAME:AddMessage("|cff55ddffRare|r " .. text) end
  end
  -- the alert sounds you can pick on the page (a packaged "Rare!" voice clip can be added later as another entry)
  R.SOUNDS = {
    { key = "alarm",  label = "Raid warning",  snd = "RaidWarning" },
    { key = "queue",  label = "Queue pop",     snd = "PVPTHROUGHQUEUE" },
    { key = "ding",   label = "Level-up ding", snd = "LEVELUP" },
    { key = "murloc", label = "Murloc",        file = "Sound\\Creature\\Murloc\\MurlocAggroOld.wav" },
  }
  function R.Sound()
    local id, s = opt("soundid", "alarm"), nil
    for i = 1, getn(R.SOUNDS) do if R.SOUNDS[i].key == id then s = R.SOUNDS[i] break end end
    s = s or R.SOUNDS[1]
    if s.file and _G.PlaySoundFile then pcall(_G.PlaySoundFile, s.file) return end
    if _G.PlaySound then pcall(_G.PlaySound, s.snd or "RaidWarning") end
  end
  function R.Mark(guid)
    -- auto raid-marker: only when you can (grouped) and the rare is your target. Never steals an existing mark blindly.
    if not (_G.GetNumPartyMembers and (_G.GetNumPartyMembers() > 0 or (_G.GetNumRaidMembers and _G.GetNumRaidMembers() > 0))) then return end
    if not _G.SetRaidTarget or not _G.UnitExists or not _G.UnitExists("target") then return end
    if guid then local _, tg = _G.UnitExists("target") if tg and guid ~= tg then return end end
    if _G.GetRaidTargetIndex and _G.GetRaidTargetIndex("target") and _G.GetRaidTargetIndex("target") > 0 then return end
    pcall(_G.SetRaidTarget, "target", tonumber(opt("markicon", 8)) or 8)
  end
  function R.Alert(id, guid)
    local nm = (R.byId and R.byId[id]) or "rare"
    if opt("alert", "1") ~= "0" then R.Flash("nearby: " .. nm .. "!", 1, .3, .3) end
    if opt("sound", "1") ~= "0" then R.Sound() end
    if opt("marker", "1") ~= "0" then R.Mark(guid) end
  end

  -- ---------------------------------------------------------------- detection: the nameplates on screen (SuperWoW GUIDs)
  -- mirrors modules/dots.lua ScanPlates: a visible WorldFrame child whose GetName(1) is a "0x" GUID is a nameplate.
  function R.ReadPlates()
    local out = {}
    local wf = _G.WorldFrame
    if not wf or not wf.GetNumChildren then return out end
    local n = wf:GetNumChildren()
    if n ~= R.nkids then R.kids = { wf:GetChildren() } R.nkids = n end
    for i = 1, getn(R.kids) do
      local f = R.kids[i]
      if f and f.IsVisible and f:IsVisible() then
        local ok, g = pcall(f.GetName, f, 1)
        if ok and type(g) == "string" and find(g, "^0x") and _G.UnitName then
          local nm = (_G.UnitName(g))
          if nm then table.insert(out, { guid = g, name = nm }) end
        end
      end
    end
    return out
  end
  R.platesrc = R.ReadPlates
  function R.Scan()
    R.Build()
    if not R.byName then return end
    local plates = R.platesrc()
    for i = 1, (plates and getn(plates) or 0) do
      local p = plates[i]
      local id = p.name and R.byName[lower(p.name)]
      if id and R.RankOK(id) and R.ZoneOK(id) then R.Sighted(id, p.guid) end
    end
  end

  -- ---------------------------------------------------------------- kills, from the combat log
  R.DEATH = { "^(.+) dies%.$", "^You have slain (.+)!$" }
  function R.OnDeath(msg)
    if not msg then return end
    if opt("killtrack", "1") == "0" then return end
    R.Build()
    if not R.byName then return end
    for i = 1, getn(R.DEATH) do
      local _, _, who = find(msg, R.DEATH[i])
      if who then
        local id = R.byName[lower(who)]
        if id then R.Killed(id) return id end
      end
    end
  end

  -- ---------------------------------------------------------------- what is tracked now (for the list / slash)
  local function Ago(secs)
    if not secs then return "?" end
    if secs < 60 then return math.floor(secs) .. "s" end
    if secs < 3600 then return math.floor(secs / 60) .. "m" end
    return math.floor(secs / 3600) .. "h"
  end
  R.Ago = Ago
  -- a one-line read of a rare's state (what the list and Phase-2 feed will show)
  function R.Line(id, now)
    now = now or R.now()
    local s = R.Store()[id]
    local nm = (R.byId and R.byId[id]) or ("#" .. id)
    -- what the realm (everyone's shared data, via the bots) says, if we have it for this rare
    local realm = ""
    local rdue = R.RealmDueIn and R.RealmDueIn(id, now)
    if rdue ~= nil then
      realm = rdue <= 0 and "  |cff88ccffrealm: due now|r" or ("  |cff88ccffrealm: due in " .. Ago(rdue) .. "|r")
    end
    if not s then return nm .. (realm ~= "" and realm or " - not seen") end
    local due = R.DueIn(id, now)
    if due == nil then
      return nm .. (s.seen and (" - seen " .. Ago(now - s.seen) .. " ago") or " - tracked") .. realm
    end
    if due <= 0 then return nm .. " - DUE NOW (up to " .. Ago(-due) .. " over)" .. realm end
    return nm .. " - due in " .. Ago(due) .. realm
  end

  -- ---------------------------------------------------------------- realm-wide live timers (Phase 2, over the bots)
  -- Opt-in, and only while Data sharing (OctoShare) is on. We REPORT a sighting / kill as a light pfOS "rs" feed, and on
  -- a zone change we ASK the realm bot for that zone's timers; the bot answers "~LK~rare^<zone>^id:killedAgo:seenAgo;..."
  -- (exactly OctoLink's request/reply). So "when it was last killed, shared and made live via our bots" - your own data
  -- plus everyone else's and the roaming bots'. None of this runs without Data sharing on and a realm bot, so solo play
  -- pays nothing. The boards store the feed (rare_timers) and the realm bot hands the live timers back (LinkDesk).
  R.realm = {}           -- id -> { k = seconds-since-killed at the reply, s = seconds-since-seen, at = when we heard }
  R.lastreport = {}
  R.MARK = "~LK~"
  local function OS() return pfUI.octoshare end
  function R.ShareOn()
    local o = OS()
    return opt("share", "1") ~= "0" and o and o.Enabled and o.Enabled() and true or false
  end
  local function MapXY()
    if not _G.GetPlayerMapPosition then return 0, 0 end
    local ok, x, y = pcall(_G.GetPlayerMapPosition, "player")
    if not ok or type(x) ~= "number" or (x == 0 and (y == 0 or type(y) ~= "number")) then return 0, 0 end
    return math.floor(x * 1000), math.floor((y or 0) * 1000)
  end
  -- share that we saw ("s") or killed ("k") a rare; throttled per rare+event so it never spams the bot
  function R.Report(id, ev)
    if not R.ShareOn() then return end
    local o = OS()
    if not o.Emit then return end
    local now, key = R.now(), id .. ev
    if R.lastreport[key] and now - R.lastreport[key] < 30 then return end
    R.lastreport[key] = now
    local x, y = MapXY()
    o.Emit("rs", (R.CurZone() or 0) .. "^" .. id .. "^" .. x .. "^" .. y .. "^" .. ev)
  end
  -- ask the realm bot for this zone's live timers, at most once a minute per zone
  function R.AskRealm(z)
    if not R.ShareOn() then return end
    local o = OS()
    if not o.EmitBot or not o.RealmBot or not o.RealmBot() then return end
    z = z or R.CurZone()
    if not z then return end
    local now = R.now()
    if R.askedZone == z and R.askedAt and now - R.askedAt < 60 then return end
    R.askedZone, R.askedAt = z, now
    o.EmitBot("rare", "get^" .. z)
  end
  -- the bot's reply: "~LK~rare^<zone>^id:killedAgo:seenAgo;id:killedAgo:seenAgo;..." (ago in seconds, -1 = unknown)
  function R.Receive(body, sender)
    local o = OS()
    local bot = o and o.RealmBot and o.RealmBot()
    if not bot or sender ~= bot then return end
    body = string.gsub(body or "", "^%s+", "")
    if string.sub(body, 1, 4) ~= R.MARK then return end
    local f, n = {}, 0
    for v in string.gfind(string.sub(body, 5) .. "^", "([^%^]*)%^") do n = n + 1 f[n] = v end
    if f[1] ~= "rare" then return end
    local now = R.now()
    for e in string.gfind((f[3] or "") .. ";", "([^;]*);") do
      local _, _, sid, ka, sa = find(e, "^(%d+):(%-?%d+):(%-?%d+)$")
      if sid then R.realm[tonumber(sid)] = { k = tonumber(ka), s = tonumber(sa), at = now } end
    end
  end
  -- seconds until the realm says it is due back (negative = already due), or nil when nobody has killed it / no timer
  function R.RealmDueIn(id, now)
    local r = R.realm[id]
    if not r or not r.k or r.k < 0 then return nil end
    local resp = R.Respawn(id)
    if not resp then return nil end
    local since = r.k + ((now or R.now()) - (r.at or 0))   -- seconds since the shared kill, brought up to now
    return resp - since
  end

  -- ---------------------------------------------------------------- the loop + events (game only; harmless in tests)
  if _G.CreateFrame then
    local ev = _G.CreateFrame("Frame")
    ev:RegisterEvent("CHAT_MSG_COMBAT_HOSTILE_DEATH")
    ev:RegisterEvent("CHAT_MSG_COMBAT_FRIENDLY_DEATH")
    ev:RegisterEvent("CHAT_MSG_ADDON")            -- the realm bot's replies (~LK~) arrive as addon whispers
    ev:RegisterEvent("ZONE_CHANGED_NEW_AREA")     -- ask the bot for this zone's live timers when we move
    ev:RegisterEvent("PLAYER_ENTERING_WORLD")
    ev:SetScript("OnEvent", function()
      local e = _G.event
      if e == "CHAT_MSG_ADDON" then
        local o = pfUI.octoshare
        if o and o.TW and type(_G.arg1) == "string" and string.sub(_G.arg1, 1, string.len(o.TW)) == o.TW then R.Receive(_G.arg2, _G.arg4) end
        return
      end
      if not R.On() then return end
      if e == "ZONE_CHANGED_NEW_AREA" or e == "PLAYER_ENTERING_WORLD" then R.AskRealm() return end
      R.OnDeath(_G.arg1)
    end)
    -- the proximity scan: only while the tracker is on, at most every scangap seconds
    local Every = pfUI.api and pfUI.api.libclient and pfUI.api.libclient.Every
    local tick = _G.CreateFrame("Frame")
    local runner = function()
      if not R.On() then return end
      local now = R.now()
      if R.lastscan and now - R.lastscan < R.scangap then return end
      R.lastscan = now
      pcall(R.Scan)
      pcall(R.AskRealm)   -- keeps this zone's realm timers fresh (self-throttled to once a minute per zone)
    end
    if Every then Every(tick, .25, runner)
    else tick:SetScript("OnUpdate", function() runner() end) end
  end

  -- ---------------------------------------------------------------- map pins + arrow (reuse pfQuest)
  -- A rare's spawns go on the world map + minimap through pfQuest's own nodes, under our own key so we can clear them;
  -- pfQuest's route arrow then points at the nearest, exactly as its database search does. Nothing of pfQuest's own is
  -- touched. These no-op cleanly when pfQuest is absent (guarded), so the tracker still alerts without it.
  function R.Find(partial)
    R.Build()
    if not R.byName or not partial or partial == "" then return nil end
    partial = lower(partial)
    if R.byName[partial] then return R.byName[partial] end
    for nm, rid in pairs(R.byName) do
      if find(nm, partial, 1, true) then return rid end
    end
  end
  function R.Unpin(keep)
    local m = _G.pfMap
    if m and m.DeleteNode then pcall(function() m:DeleteNode("UPSIRARE") end) end
    if m and m.UpdateNodes then pcall(function() m:UpdateNodes() end) end
    if _G.pfQuest and _G.pfQuest.route and _G.pfQuest.route.SetTarget then pcall(_G.pfQuest.route.SetTarget, nil) end
    if not keep then R.pinned = nil end
  end
  function R.Pin(id)
    if not id then return false end
    local db, m = _G.pfDatabase, _G.pfMap
    if not (db and m and db.SearchMobID) then return false end
    R.Unpin(true)
    pcall(function() db:SearchMobID(id, { addon = "UPSIRARE" }) end)
    if m.UpdateNodes then pcall(function() m:UpdateNodes() end) end
    R.pinned = id
    return true
  end
  -- pin + arrow to the tracked rare that is soonest due (your next farm target)
  function R.ShowDue()
    R.Build()
    local s, now, best, bestid = R.Store(), R.now(), nil, nil
    for id in pairs(s) do
      local due = R.DueIn(id, now)
      if due ~= nil and (not best or due < best) then best, bestid = due, id end
    end
    if bestid then R.Pin(bestid) end
    return bestid
  end

  -- ---------------------------------------------------------------- slash
  local function Cmd(msg)
    local _, _, word, rest = find(msg or "", "^%s*(%S*)%s*(.-)%s*$")
    word = lower(word or "")
    if word == "on" then R.force = true R.Flash("tracker on", 1, .82, 0)
    elseif word == "off" then R.force = false R.Unpin() R.Flash("tracker off", 1, .82, 0)
    elseif word == "clean" then R.Unpin() R.Flash("rare pins cleared", 1, .82, 0)
    elseif word == "due" then
      local id = R.ShowDue()
      R.Flash(id and ("arrow to " .. ((R.byId and R.byId[id]) or "?") .. " (soonest due)") or "nothing due yet", 1, .82, 0)
    elseif word == "show" then
      local id = R.Find(rest)
      if id then
        R.Pin(id)
        R.Flash("arrow to " .. ((R.byId and R.byId[id]) or rest), 1, .82, 0)
        if _G.pfQuest_config and _G.pfQuest_config.arrow == "0" then R.Flash("(turn UpsiQuest's arrow on to see it)", 1, .82, 0) end
      else R.Flash("no rare found for '" .. tostring(rest) .. "'", 1, .5, .5) end
    else -- "" or "list"
      R.Build()
      local s, now, any = R.Store(), R.now(), false
      R.Flash("tracked rares (/rares show <name>, /rares due, /rares clean):", 1, .82, 0)
      for id in pairs(s) do any = true if _G.DEFAULT_CHAT_FRAME then _G.DEFAULT_CHAT_FRAME:AddMessage("  " .. R.Line(id, now)) end end
      if not any and _G.DEFAULT_CHAT_FRAME then _G.DEFAULT_CHAT_FRAME:AddMessage("  (none yet - kill or pass a rare, or /rares show <name>)") end
    end
  end
  R.Toggle = Cmd
  _G.SLASH_UPSIRARES1, _G.SLASH_UPSIRARES2 = "/upsirares", "/rares"
  if _G.SlashCmdList then _G.SlashCmdList.UPSIRARES = Cmd end
end)
