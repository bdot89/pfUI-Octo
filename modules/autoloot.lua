if UpsiUI_Skip then return end pfUI:RegisterModule("autoloot", "vanilla", function ()
  -- pfUI Octo :: automatic area looting (4 Nov 2026; user: the AutoAreaLoot
  -- addon "same features ... but make it better", in our UI). AutoAreaLoot has
  -- no licence, so this is written fresh from its feature list: ClassicAPI's
  -- C_Loot.LootAllCorpses does the looting; this module decides WHEN.
  --   triggers  a mob dies within loot range (nampower UNIT_DIED, else the
  --             combat log's death line), you stop moving, combat ends
  --   waits     while you move, cast, channel, are dead, hold a loot window
  --             open yourself, or a scan is still running; one request per
  --             burst (the strongest reason wins), a settle time after a scan
  --   keys      DucielPerf's / WeirdUtils' / ClassicAPI's loot keys and our own run a pass at once (AL.Key)
  --   master    the master looter's corpses are opened one by one to hand out (AL.HandWindow)
  --   click     a corpse you right-click opens, pass or no pass (AL.OnClick)
  --   log       items from your own loot messages + money gained, in a small
  --             window (pfAutoLootLog) with combine / timestamps / tooltips
  -- Settings: C.autoloot (strings "1" / "0", numbers); page "Auto Loot".
  local AL = {}
  pfUI.autoloot = AL
  local st = { events = {}, items = {}, money = 0, count = 0, settleUntil = 0, recordUntil = 0, known = {} }
  AL.state = st
  local function G() return C.autoloot end
  local function On(key) return G()[key] == "1" end
  local function Num(key, d) return tonumber(G()[key]) or d end

  local PRIORITY = { retry = 1, stop = 2, death = 3, pile = 4, key = 9 }
  local SETTLE_MIN, SETTLE_MAX = .35, 1.25
  local WALK_TIMEOUT = 6

  -- ------------------------------------------------------------ what is there
  function AL.Available() return type(_G.C_Loot) == "table" and type(_G.C_Loot.LootAllCorpses) == "function" end
  local function Scanning()
    local c = _G.C_Loot
    if type(c) ~= "table" or type(c.IsScanInProgress) ~= "function" then return false end
    local ok, r = pcall(c.IsScanInProgress)
    return ok and r and true or false
  end
  local function Pos(unit)
    if type(_G.UnitPosition) ~= "function" then return nil end
    local ok, x, y, z = pcall(_G.UnitPosition, unit)
    x, y, z = tonumber(x), tonumber(y), tonumber(z) or 0
    if ok and x and y then return x, y, z end
  end
  local function Dist(a, b, c, x, y, z)
    if not a or not x then return nil end
    return math.sqrt((a - x) * (a - x) + (b - y) * (b - y) + (c - z) * (c - z))
  end
  -- movement: the client's speed (ClassicAPI) when there, else the position
  -- changing between two looks
  local lastX, lastY, lastZ
  local function Moving()
    if type(_G.GetUnitSpeed) == "function" then
      local ok, s = pcall(_G.GetUnitSpeed, "player")
      s = tonumber(s)
      if ok and s then return s > .01 end
    end
    local x, y, z = Pos("player")
    local m = false
    if x and lastX and Dist(x, y, z, lastX, lastY, lastZ) > .05 then m = true end
    lastX, lastY, lastZ = x, y, z
    return m
  end
  local function Dead() return _G.UnitIsDeadOrGhost and _G.UnitIsDeadOrGhost("player") and true or false end
  local function Combat() return _G.UnitAffectingCombat and _G.UnitAffectingCombat("player") and true or false end
  local function Busy(now)
    if st.cast and (now or GetTime()) - st.cast < 15 then return true end
    return false
  end
  local function SettleTime()
    local lat
    if type(_G.GetNetStats) == "function" then
      local _, _, a, b = _G.GetNetStats()
      lat = tonumber(b) or tonumber(a)
    end
    local d = SETTLE_MIN
    if lat and lat >= 0 then d = .25 + lat / 1000 * 2 end
    if d < SETTLE_MIN then d = SETTLE_MIN end
    if d > SETTLE_MAX then d = SETTLE_MAX end
    return d
  end

  -- ----------------------------------------------------------------- the log
  local function Money(c)
    c = c or 0
    local g, s, k = math.floor(c / 10000), math.floor(math.mod(c, 10000) / 100), math.mod(c, 100)
    local out = ""
    if g > 0 then out = out .. "|cffffd700" .. g .. "g|r " end
    if s > 0 or g > 0 then out = out .. "|cffc7c7cf" .. s .. "s|r " end
    return out .. "|cffeda55f" .. k .. "c|r"
  end
  AL.Money = Money
  local function Add(ev)
    ev.t = ev.t or time()
    table.insert(st.events, ev)
    if table.getn(st.events) > 500 then table.remove(st.events, 1) end
    if ev.kind == "money" then
      st.money = st.money + ev.amount
    else
      local k = ev.name
      local e = st.items[k]
      if not e then e = { name = ev.name, link = ev.link, tex = ev.tex, count = 0 } st.items[k] = e end
      e.count = e.count + ev.count
      st.count = st.count + ev.count
    end
    st.walkItems = (st.walkItems or 0) + (ev.kind == "money" and 0 or ev.count)
    st.walkMoney = (st.walkMoney or 0) + (ev.kind == "money" and ev.amount or 0)
    if AL.RefreshLog then AL.RefreshLog() end
  end
  function AL.Clear()
    st.events, st.items, st.money, st.count = {}, {}, 0, 0
    if AL.RefreshLog then AL.RefreshLog() end
  end

  -- "You receive loot: %s." etc, turned into patterns
  local patterns
  local function Patterns()
    if patterns then return patterns end
    patterns = {}
    for _, g in ipairs({ "LOOT_ITEM_SELF_MULTIPLE", "LOOT_ITEM_SELF", "LOOT_ITEM_PUSHED_SELF_MULTIPLE", "LOOT_ITEM_PUSHED_SELF" }) do
      local f = _G[g]
      if type(f) == "string" then
        local p = string.gsub(f, "([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1")
        p = string.gsub(p, "%%%%s", "(.+)")
        p = string.gsub(p, "%%%%d", "(%%d+)")
        table.insert(patterns, { "^" .. p .. "$", string.find(f, "%%d") and true or false })
      end
    end
    return patterns
  end
  local function ItemTexture(link)
    local _, _, id = string.find(link, "item:(%d+)")
    if not id then return nil end
    local a, b, c, d, e, f, g, h, i, j = _G.GetItemInfo(tonumber(id))
    if type(j) == "string" and string.find(j, "Interface") then return j end
    if type(i) == "string" and string.find(i, "Interface") then return i end
  end
  function AL.OnLootMessage(msg)
    if type(msg) ~= "string" then return end
    local link, count
    for _, p in ipairs(Patterns()) do
      local a, b, c1, c2 = string.find(msg, p[1])
      if a then
        link, count = c1, c2
        break
      end
    end
    if not link then return end
    local _, _, name = string.find(link, "%[(.-)%]")
    if not name then return end
    Add({ kind = "item", link = link, name = name, count = tonumber(count) or 1, tex = ItemTexture(link) })
  end

  -- ------------------------------------------------------------ what to do
  local function Say(msg)
    if _G.UIErrorsFrame and _G.UIErrorsFrame.AddMessage then _G.UIErrorsFrame:AddMessage(msg, .2, .8, 1, 1) end
  end
  local function Lag()
    local lat
    if type(_G.GetNetStats) == "function" then
      local _, _, a, b = _G.GetNetStats()
      lat = tonumber(b) or tonumber(a)
    end
    lat = (lat or 100) / 1000
    if lat < 0 then lat = 0 elseif lat > .4 then lat = .4 end
    return lat
  end
  -- a GUID as a table key (the DLLs do not agree on capital letters)
  local function Key(g) return type(g) == "string" and string.lower(g) or g end
  -- (10 Dec 2026) what the looting did, the last 300 steps: pfUI_cache.loottrace (kept over a /reload), /autoloot trace
  local function Trace(what, guid, more)
    local c = rawget(_G, "pfUI_cache")
    if type(c) ~= "table" then return end
    c.loottrace = c.loottrace or {}
    local t = c.loottrace
    table.insert(t, string.format("%.2f %s %s %s", GetTime(), what, guid and string.sub(tostring(guid), -6) or "-", tostring(more or "")))
    while table.getn(t) > 300 do table.remove(t, 1) end
  end
  -- what the open window holds, for the trace: item number, quality, "coin", "?" = not known to the client yet
  local function Holds()
    local s = ""
    for i = 1, (_G.GetNumLootItems and _G.GetNumLootItems() or 0) do
      if _G.LootSlotIsCoin and _G.LootSlotIsCoin(i) then s = s .. " coin"
      else
        local tex, _, _, q = _G.GetLootSlotInfo(i)
        local link = _G.GetLootSlotLink and _G.GetLootSlotLink(i)
        local _, _, id = string.find(type(link) == "string" and link or "", "item:(%d+)")
        s = s .. " " .. (id and (id .. "q" .. tostring(q)) or tex and "?" or "gone")
      end
    end
    return s
  end
  -- (22 Dec 2026, user's trace: looted, .1 s later a pass asked the same corpse again, no answer, and for a second the
  -- client refused every other loot) the server takes a moment to say a corpse is empty: until then it is left alone.
  -- Still lootable after that (a full bag): asked again as before.
  local function Rest(guid, sec)
    if not guid then return end
    local g, till = Key(guid), GetTime() + sec
    if not st.known[g] or st.known[g] < till then st.known[g] = till end
  end
  -- A loot request the server never answers stays held by the client: with no window open CloseLoot does not free it, and
  -- it refuses every later loot (ClassicAPI issue #113). ClassicAPI's LootUnitItem frees it: asked for an item that is
  -- not there it waits, then releases what went unanswered.
  local function Unstick(guid)
    local c = _G.C_Loot
    if not guid or type(c) ~= "table" or type(c.LootUnitItem) ~= "function" then return end
    Trace("unstick", guid)
    pcall(c.LootUnitItem, guid, 0)
  end

  -- Want: ask for a pass; the strongest reason is kept, and the wait is how
  -- long after the trigger it may start
  function AL.Want(reason, delay)
    if (PRIORITY[reason] or 0) >= (PRIORITY[st.want] or 0) then st.want = reason end
    local due = GetTime() + (delay or .1)
    if not st.due or due < st.due then st.due = due end
  end

  -- why a pass may not start now (nil = it may). A key press (st.want "key") is asked for by hand: it also
  -- works with automatic looting off, in combat and right after another pass.
  function AL.Blocked(now)
    now = now or GetTime()
    local key = st.want == "key"
    if not key and (not On("enable") or st.conflict) then return "off" end
    if not AL.Available() then return "no ClassicAPI" end
    if Dead() then return "dead" end
    if Busy(now) or st.lost then return "casting" end
    if type(_G.IsMounted) == "function" and _G.IsMounted() then return "mounted" end
    if st.manual then return "your loot window is open" end
    if st.click then return "opening the corpse you clicked" end
    if st.walking or st.opening or Scanning() then return "a scan is running" end
    if not key then
      if st.hand then return "handing out loot" end
      if now < st.settleUntil then return "settling" end
      if Combat() and not On("combat") then return "combat" end
    end
  end

  -- the corpses in reach that still hold something for you: { [guid in small letters] = guid }, how many
  -- (nil without ClassicAPI's list)
  function AL.Near()
    local c = _G.C_Loot
    if type(c) ~= "table" or type(c.GetNearbyLootableUnits) ~= "function" then return nil end
    local ok, r = pcall(c.GetNearbyLootableUnits)
    if not ok or type(r) ~= "table" then return nil end
    local set, n = {}, 0
    for _, u in pairs(r) do
      local g = type(u) == "table" and u.guid or u
      if type(g) == "string" then
        set[Key(g)] = g
        n = n + 1
      end
    end
    return set, n
  end

  -- ------------------------------------------------- item by item (9 Nov 2026)
  -- Upsilon: "when masterlooting it is struggling a little and confuses itself
  -- with item quality". In a group with master loot, group loot or need
  -- before greed, items at or over the loot threshold are not yours to take:
  -- the master looter hands them out or they are rolled for. LootAllCorpses
  -- goes for everything. So in a group (and whenever the loot filter has
  -- rules) a pass scans first (C_Loot.ScanNearbyLoot), then takes each item
  -- that may and should be taken (C_Loot.LootUnitItem); a corpse whose every
  -- item is taken is looted whole (C_Loot.LootUnit, coins too).
  local function Grouped()
    local raid = _G.GetNumRaidMembers and _G.GetNumRaidMembers() or 0
    local party = _G.GetNumPartyMembers and _G.GetNumPartyMembers() or 0
    return raid > 0 or party > 0
  end
  -- the loot threshold in force, nil when every item is yours to take
  function AL.Threshold()
    if not Grouped() or type(_G.GetLootMethod) ~= "function" then return nil end
    local method = _G.GetLootMethod()
    if not method or method == "freeforall" then return nil end
    return tonumber(_G.GetLootThreshold and _G.GetLootThreshold()) or 2
  end
  -- (26 Nov 2026, user: "before it looted everything in range in one") a group no longer means corpse by corpse:
  -- LootAllCorpses sweeps everything in one go (the server keeps threshold items back for the master looter / the
  -- roll by itself); only loot filter rules need the corpse-by-corpse pass
  -- (11 Dec 2026, Big Ouwl: "a lot of odds and ends from the autoloot") in a group everything under the loot threshold
  -- is anyone's, so Auto Loot filled the bags with it. C.autoloot.grouptake, for items under the threshold, only in a
  -- group: "all", "green" = greens and better + quest items, "coins" = coins + quest items. nil = everything.
  function AL.GroupTake()
    local v = G().grouptake
    if (v == "green" or v == "coins") and Grouped() then return v end
  end
  local function QuestItem(it)
    local R = pfUI.rules
    local fn = R and R.Compile and R.Compile("Quest()")
    return fn and R.Match(fn, R.Info(it.link or it.id, nil, nil, it.count)) and true or false
  end
  function AL.ItemMode()
    local LF = pfUI.lootfilter
    if LF and LF.Active and LF.Active() and (not LF.Leaves or LF.Leaves()) then return true end
    if AL.GroupTake() then return true end
    -- the master looter leaves blues but the threshold is epic: a sweep would take them
    local th = AL.Threshold()
    return th and AL.IAmMaster() and AL.LeaveQ(th) < th or false
  end
  -- (10 Dec 2026, user: "make it leave BoE Epics only and blues if we choose") master looter: items that don't bind,
  -- from this quality up, are not given to you but left to hand out. C.autoloot.mlleave: "0" none, "4" epics,
  -- "3" blues and epics, "all" everything at or over the threshold
  function AL.LeaveQ(threshold)
    local v = G().mlleave
    if v == "0" then return 99 end
    if v == "all" then return threshold or 2 end
    return tonumber(v) or 4
  end
  local QCOL = { ["9d9d9d"] = 0, ["ffffff"] = 1, ["1eff00"] = 2, ["0070dd"] = 3, ["a335ee"] = 4, ["ff8000"] = 5, ["e6cc80"] = 6 }
  local function QualityOf(e)
    local q = tonumber(e.quality or e.rarity or e.itemQuality)
    if q then return q end
    if type(e.link) == "string" then
      local _, _, hex = string.find(e.link, "|c%x%x(%x%x%x%x%x%x)")
      if hex and QCOL[string.lower(hex)] then return QCOL[string.lower(hex)] end
    end
    if e.id and type(_G.GetItemInfo) == "function" then
      local _, _, q2 = _G.GetItemInfo(e.id)
      return tonumber(q2)
    end
  end
  -- whatever shape the scan answers in, as { { guid, id, link, count, quality } }
  -- plus the corpses: { [guid] = { n = items, money = copper } }
  function AL.Normalize(res)
    local items, units = {}, {}
    local function Unit(g)
      units[g] = units[g] or { n = 0 }
      return units[g]
    end
    local function Item(g, e)
      if type(e) ~= "table" then return end
      local link = e.link or e.itemLink or e.hyperlink
      local id = tonumber(e.itemID or e.itemId or e.id or e.item)
      if not id and type(link) == "string" then
        local _, _, x = string.find(link, "item:(%d+)")
        id = tonumber(x)
      end
      g = g or e.guid or e.unit or e.unitGUID or e.corpse or e.source
      if not g then return end
      local u = Unit(g)
      if (tonumber(e.coin or e.money or e.copper) or 0) > 0 and not id then u.money = (u.money or 0) + tonumber(e.coin or e.money or e.copper) return end
      if not id then return end
      local it = { guid = g, id = id, link = link, count = tonumber(e.count or e.quantity or e.stackCount) or 1 }
      it.quality = QualityOf({ quality = e.quality or e.rarity or e.itemQuality, link = link, id = id })
      u.n = u.n + 1
      table.insert(items, it)
    end
    if type(res) ~= "table" then return items, units end
    for k, v in pairs(res) do
      if type(v) == "table" then
        local list = v.items or v.loot
        if type(list) == "table" then
          local g = v.guid or v.unit or v.unitGUID or (type(k) == "string" and k) or nil
          if g then
            local u = Unit(g)
            -- (ClassicAPI's name is coin: 0 = the corpse has none)
            local m = tonumber(v.coin or v.money or v.copper)
            if m then u.money = (u.money or 0) + m end
          end
          for _, e in pairs(list) do Item(g, e) end
        elseif type(k) == "string" and v[1] then
          for _, e in ipairs(v) do Item(k, e) end
        else
          Item(nil, v)
        end
      end
    end
    return items, units
  end
  -- may this item be taken, and should it? -> keep, why. (26 Nov 2026, user: "take everything it can under normal
  -- rules unless its BoP") At or over the group's threshold only the master looter takes it (given to himself),
  -- never under group loot / need before greed (the roll has it); bind on pickup there is always left to hand out.
  -- Other bind on pickup loot is left in a group unless a Take rule of the loot filter names it; alone it is taken,
  -- as a sweep does (10 Dec 2026: with the filter on, quest drops that bind stayed on the corpse).
  function AL.Decide(it, threshold, master)
    local over = threshold and it.quality and it.quality >= threshold
    if over and not master then return false, "group" end
    if over and it.bop then return false, "bind on pickup" end
    -- (18 Dec 2026, Лев: "doesn't take loot (especially quests)") your quest items always come, before the loot
    -- filter and also when they bind. In a group that is the white ones (your own drops): a green or better quest
    -- item that binds there is one for the whole group (a boss' head) and stays to be decided.
    if not over and (not it.bop or not Grouped() or (it.quality or 1) < 2) and (it.quest or QuestItem(it)) then return true end
    if master and threshold and not it.bop and it.quality and it.quality >= AL.LeaveQ(threshold) then return false, "to hand out" end
    local LF, rule = pfUI.lootfilter, nil
    if LF and LF.Active and LF.Active() then
      local keep, name = LF.Keep(it)
      if not keep then return false, name or "filter" end
      rule = name
    end
    -- (a Take rule of the loot filter goes first; an item whose quality is not known yet counts as good)
    local gt = not over and not rule and AL.GroupTake()
    if gt then
      if QuestItem(it) then rule = "quest"
      elseif gt == "coins" or (it.quality and it.quality < 2) then return false, "not for groups" end
    end
    if it.bop and not rule and Grouped() then return false, "bind on pickup" end
    return true
  end
  -- are you the master looter?
  function AL.IAmMaster()
    if type(_G.GetLootMethod) ~= "function" then return false end
    local method, party, raid = _G.GetLootMethod()
    if method ~= "master" then return false end
    if tonumber(party) == 0 then return true end
    if tonumber(raid) and _G.UnitIsUnit then return _G.UnitIsUnit("raid" .. raid, "player") and true or false end
    return false
  end
  -- WhoDidIt's auto master looting hands loot out itself when a corpse opens: then nothing is given here
  function AL.HandTool()
    local A = type(_G.WhoDidIt) == "table" and _G.WhoDidIt.AutoML
    if type(A) ~= "table" or type(A.On) ~= "function" then return false end
    local ok, on = pcall(A.On, A)
    return ok and on and true or false
  end
  -- free bag slots (nil = can't tell)
  function AL.FreeSlots()
    if type(_G.GetContainerNumSlots) ~= "function" or type(_G.GetContainerItemLink) ~= "function" then return nil end
    local free, all = 0, 0
    for bag = 0, 4 do
      local n = tonumber((_G.GetContainerNumSlots(bag))) or 0
      all = all + n
      for slot = 1, n do if not _G.GetContainerItemLink(bag, slot) then free = free + 1 end end
    end
    if all == 0 then return nil end
    return free
  end

  -- (10 Dec 2026, user: "recheck the looting its still iffy") Item by item used to scan first (C_Loot.ScanNearbyLoot:
  -- every corpse opened and shut unseen), then open the corpses again. A corpse you clicked while that scan ran or
  -- waited had its window hidden and shut with nothing taken, the scan could not be stopped, and a cast begun
  -- meanwhile was broken. Now there is no scan: each corpse is opened once (st.queue), read (AL.ReadWindow), emptied by
  -- the rules (AL.TakeWindow) and shut, and between two corpses your click, your cast or your feet come first.
  function AL.ReadWindow(guid)
    local e = { guid = guid, coin = 0, items = {} }
    for i = 1, (_G.GetNumLootItems and _G.GetNumLootItems() or 0) do
      if _G.LootSlotIsCoin and _G.LootSlotIsCoin(i) then e.coin = 1
      else
        local tex, _, count, quality = _G.GetLootSlotInfo(i)
        local link = _G.GetLootSlotLink and _G.GetLootSlotLink(i)
        if tex or link then
          local id
          if type(link) == "string" then
            local _, _, x = string.find(link, "item:(%d+)")
            id = tonumber(x)
          end
          -- (an item the client has never seen has no link yet)
          quality = link and tonumber(quality) or nil
          if quality and quality < 0 then quality = nil end
          table.insert(e.items, { itemID = id or 0, count = tonumber(count) or 1, link = link, quality = quality })
        end
      end
    end
    return e
  end
  -- a window pfUI opened for itself and shuts at once: the loot window (modules/loot.lua) stays away from it,
  -- whichever of the two hears of it first
  function AL.Unseen()
    return (st.opening and st.openKind == "take" and not (st.click and Key(st.click.guid) == Key(st.opening)))
      or st.shutAt == GetTime()
  end
  -- corpses still holding something at or over the threshold -> how many are in st.hand. An item the client has
  -- never seen has no quality yet: that corpse is looked at too. all: also the ones handed out before. mine: only
  -- corpses with something you may give yourself (what is left to hand out needs no opening then).
  function AL.MasterQueue(res, all, now, mine)
    local items = AL.Normalize(res)
    local th, seen, list = AL.Threshold(), {}, {}
    local leave = th and AL.LeaveQ(th) or 99
    local from = th and math.min(th, leave)
    now = now or GetTime()
    for i = 1, table.getn(items) do
      local it = items[i]
      local done = not all and st.known[Key(it.guid)]
      local q = it.quality
      if th and (not q or (q >= from and not (mine and q >= leave))) and not seen[it.guid] and not (done and done > now) then
        seen[it.guid] = true
        table.insert(list, it.guid)
      end
    end
    st.handTotal, st.handNo, st.handAt = table.getn(list), 0, now
    st.hand = st.handTotal > 0 and list or nil
    return st.handTotal
  end
  -- open the next corpse of a list (the far and the empty ones are passed over)
  function AL.OpenNext(now, q, kind)
    local near = q and table.getn(q) > 0 and AL.Near()
    while q and table.getn(q) > 0 do
      local g = table.remove(q, 1)
      if kind == "hand" then st.handNo = (st.handNo or 0) + 1 end
      if (not near or near[Key(g)]) and pcall(_G.C_Loot.LootUnit, g) then
        st.opening, st.openAt, st.openKind = g, now or GetTime(), kind or "take"
        Trace("ask", g, st.openKind)
        return true
      end
    end
    st.opening = nil
    return false
  end

  -- is loot slot i bind on pickup? (a hidden tooltip of the slot)
  local scan
  function AL.SlotBoP(i)
    st.slotQuest = nil -- the same tooltip also says "Quest Item" / "This Item Begins a Quest"
    if type(_G.ITEM_BIND_ON_PICKUP) ~= "string" then return false end
    if not scan then
      scan = CreateFrame("GameTooltip", "pfAutoLootScan", nil, "GameTooltipTemplate")
    end
    if not scan.SetLootItem then return false end
    scan:SetOwner(_G.WorldFrame, "ANCHOR_NONE")
    scan:ClearLines()
    scan:SetLootItem(i)
    local bop = false
    for l = 2, (scan.NumLines and tonumber(scan:NumLines())) or 6 do
      local fs = _G["pfAutoLootScanTextLeft" .. l]
      local t = fs and fs.GetText and fs:GetText()
      if t and t == _G.ITEM_BIND_ON_PICKUP then bop = true
      elseif t and (t == _G.ITEM_BIND_QUEST or t == _G.ITEM_STARTS_QUEST) then st.slotQuest = true end
    end
    return bop
  end
  -- your own index in the master loot list
  local function MyCandidate()
    if type(_G.GetMasterLootCandidate) ~= "function" then return nil end
    local me = _G.UnitName and (_G.UnitName("player"))
    for c = 1, 40 do
      if _G.GetMasterLootCandidate(c) == me then return c end
    end
  end
  -- (22 Dec 2026, user: "this rule should pop up and remind you once a session as it leaves loot. As masterloot i
  -- change this alot but should be OFF as standard") the settings of yours that leave loot right now -> lines of
  -- text, what switches them all back to the standard
  local TAKE = { green = "In a group: only greens and better", coins = "In a group: only coins and quest items" }
  local HAND = { ["3"] = "Master looter: blues and epics are left", all = "Master looter: everything is left" }
  function AL.LeftBy()
    local out, off = {}, {}
    local LF = pfUI.lootfilter
    if LF and LF.Leaves and LF.Leaves() then
      local list = LF.List()
      for i = 1, table.getn(list) do
        local r = list[i]
        if r.on == "1" and r.act == "skip" then
          table.insert(out, "Loot Filter: " .. (r.name or "Rule"))
          table.insert(off, function() r.on = "0" end)
        end
      end
    end
    if AL.GroupTake() then
      table.insert(out, TAKE[G().grouptake])
      table.insert(off, function() G().grouptake = "all" end)
    end
    if AL.Threshold() and AL.IAmMaster() and HAND[G().mlleave] then
      table.insert(out, HAND[G().mlleave])
      table.insert(off, function() G().mlleave = "4" end)
    end
    return out, function() for i = 1, table.getn(off) do off[i]() end end
  end
  -- once a session: a /reload goes on with the same one (the last time we were in the world is remembered)
  local function Reminded(set)
    local c = rawget(_G, "pfUI_cache")
    if type(c) ~= "table" then return st.reminded end
    local me = (_G.UnitName("player")) or "?"
    c.lootremind = c.lootremind or {}
    if set then
      st.reminded = true
      c.lootremind[me] = time()
    end
    return st.reminded
  end
  function AL.RemindSession(leaving)
    local c = rawget(_G, "pfUI_cache")
    if type(c) ~= "table" or type(c.lootremind) ~= "table" then return end
    -- (st.me: no unit is asked for while the world goes away)
    if leaving then
      if st.reminded and st.me then c.lootremind[st.me] = time() end
      return
    end
    st.me = (_G.UnitName("player"))
    local at = st.me and tonumber(c.lootremind[st.me])
    if at and time() - at >= 0 and time() - at < 120 then st.reminded = true end
  end
  local function StepRemind()
    if not st.remind or st.walking or st.opening or st.manual or st.handWin or Combat() then return end
    local d = rawget(_G, "pfQuestionDialog")
    if d and d.IsShown and d:IsShown() then return end -- (another question is up: after it)
    st.remind = nil
    if Reminded() or not On("remind") then return end
    local lines, off = AL.LeftBy()
    if table.getn(lines) == 0 then return end
    st.me = st.me or (_G.UnitName("player"))
    Reminded(true)
    CreateQuestionDialog("|cff33ffccAuto Loot|r is leaving loot behind.\n\n|cffffffff" .. table.concat(lines, "\n") .. "|r\n",
      { "Switch off", function()
        off()
        st.known, st.tried = {}, {} -- (what was left comes now)
        AL.Want("pile", .1)
      end }, { "Keep it" })
  end
  -- something stayed because of a rule: why = AL.Decide's answer
  function AL.LeftOne(why)
    if st.reminded or st.remind or why == "group" or why == "bind on pickup" then return end
    if why == "to hand out" and not HAND[G().mlleave] then return end
    st.remind = true
  end

  -- the open loot window: take what the rules allow -> how many slots were taken, how many wait for the master
  -- looter's hand, how many bind on pickup items were left. noself: give yourself nothing over the threshold.
  -- guid: the corpse, when it is known (bind on pickup is then taken without the question)
  -- 4th: slots the client can't name yet (an item it has never seen has no link until the server has told it); they
  -- are looked at again a moment later, force = take them now. 5th: slots left by the rules.
  function AL.TakeWindow(noself, guid, force)
    if type(_G.GetNumLootItems) ~= "function" or type(_G.LootSlot) ~= "function" then return 0, 0, 0, 0, 0 end
    local threshold, master = AL.Threshold(), AL.IAmMaster()
    local free = AL.FreeSlots() or 1000
    local give = not noself
    local n, left, bop, unknown, refused = 0, 0, 0, 0, 0
    st.bind = nil
    for i = (_G.GetNumLootItems() or 0), 1, -1 do
      if _G.LootSlotIsCoin and _G.LootSlotIsCoin(i) then
        _G.LootSlot(i)
        n = n + 1
      else
        local tex, _, count, quality = _G.GetLootSlotInfo(i)
        local link = _G.GetLootSlotLink and _G.GetLootSlotLink(i)
        local id
        if type(link) == "string" then
          local _, _, x = string.find(link, "item:(%d+)")
          id = tonumber(x)
        end
        if id then
          quality = tonumber(quality)
          if quality and quality < 0 then quality = nil end
          local it = { id = id, link = link, count = tonumber(count) or 1, quality = quality or QualityOf({ link = link, id = id }) }
          st.slotQuest = nil
          it.bop = AL.SlotBoP(i)
          it.quest = st.slotQuest
          local keep, why = AL.Decide(it, threshold, master)
          local over = threshold and it.quality and it.quality >= threshold
          if keep and over then
            local me = give and free > 0 and MyCandidate()
            if me and _G.GiveMasterLoot then
              _G.GiveMasterLoot(i, me)
              n, free = n + 1, free - 1
            else left = left + 1 end
          elseif keep then
            local done
            if it.bop and guid and type(_G.C_Loot) == "table" and type(_G.C_Loot.LootUnitItem) == "function" then
              local ok, r = pcall(_G.C_Loot.LootUnitItem, guid, id)
              done = ok and r
            end
            if not done then
              -- (the game asks before it binds: yes to our own, see LOOT_BIND_CONFIRM)
              if it.bop then
                st.bind = st.bind or {}
                st.bind[i] = GetTime()
              end
              _G.LootSlot(i)
            end
            n = n + 1
          else
            refused = refused + 1
            st.skipped = (st.skipped or 0) + 1
            st.lastSkip = { name = link or ("item " .. id), why = why }
            AL.LeftOne(why)
            if (over and master) or why == "to hand out" then left = left + 1
            elseif why == "bind on pickup" then bop = bop + 1 end
          end
        elseif tex and threshold and master then
          left = left + 1 -- not known to the client yet: yours to look at
        elseif tex then
          if force then
            _G.LootSlot(i)
            n = n + 1
          else unknown = unknown + 1 end
        end
      end
    end
    return n, left, bop, unknown, refused
  end

  -- a loot window you opened yourself: its coins are taken at once (the area loot cannot take coins alone
  -- from a corpse that keeps an item; coins are always yours - in a group the game shares them)
  function AL.TakeCoins()
    if type(_G.GetNumLootItems) ~= "function" or type(_G.LootSlotIsCoin) ~= "function" or type(_G.LootSlot) ~= "function" then
      return 0
    end
    local n = 0
    for i = (_G.GetNumLootItems() or 0), 1, -1 do
      if _G.LootSlotIsCoin(i) then
        _G.LootSlot(i)
        n = n + 1
      end
    end
    return n
  end
  local function Close() if type(_G.CloseLoot) == "function" then _G.CloseLoot() end end

  -- --------------------------------------------------------- the loot keys
  -- (10 Dec 2026, user: "update our autoloot feature to work with ducieperfs loot all mobs keybind ... it should also
  -- work when people are masterlooting seemlessly") DucielPerf's "Loot All Corpses" / "Loot Corpse" keys (and
  -- WeirdUtils', the same code) call the global LootAllCorpses([max]). On its own that right-clicks each corpse: your
  -- target changes, the loot filter is not asked, and for a master looter each window is gone after 1.5 s. The global
  -- is ours now, so the key runs one of our passes; ClassicAPI's own AoE loot key (C_Loot.LootAllCorpses) too.
  -- Without ClassicAPI, or with C.autoloot.key off, the DLL's own function runs as before.
  function AL.GlobalKey(max)
    if On("key") and AL.Key(max) then return end
    if AL.origGlobal then return AL.origGlobal(max) end
  end
  function AL.CapiKey(max)
    if On("key") and not st.conflict and AL.Key(max) then return true end
    if AL.origCapi then return AL.origCapi(max) end
    return false
  end
  function AL.Hook()
    local g = rawget(_G, "LootAllCorpses")
    if type(g) == "function" and g ~= AL.GlobalKey then
      AL.origGlobal = g
      _G.LootAllCorpses = AL.GlobalKey
    end
    local c = rawget(_G, "C_Loot")
    if type(c) == "table" and type(c.LootAllCorpses) == "function" and c.LootAllCorpses ~= AL.CapiKey then
      AL.origCapi = c.LootAllCorpses
      c.LootAllCorpses = AL.CapiKey
    end
  end
  local function Sweep(max)
    local fn = _G.C_Loot.LootAllCorpses
    if fn == AL.CapiKey then fn = AL.origCapi end
    return fn(max)
  end

  -- the key: loot everything in reach now. With a corpse open to hand out: on to the next one.
  function AL.Key(max)
    if not AL.Available() then return false end
    local now = GetTime()
    if st.handWin then Close() return true end
    if st.manual then
      local _, left, bop, unknown = AL.TakeWindow()
      if left + bop + unknown > 0 then return true end -- something to decide: it stays open
      Close()
      st.manual = false
    end
    st.click, st.hand = nil, nil
    if st.walking then st.passKey = true return true end
    max = tonumber(max)
    st.max = max and max >= 1 and max or nil
    st.want, st.keyAt, st.due = "key", now, now
    if not Moving() and not AL.Blocked(now) then AL.Run(now) end
    return true
  end

  -- ----------------------------------------------------------- one click
  -- (10 Dec 2026, user: "while masterlooting sometimes i have to right click loot a few times to get it to show up
  -- i want it PERFECT") Two reasons: our own code shut every window that opened during a pass and for up to a second
  -- after it (gone: ClassicAPI's walks never open a window, so it only ever shut yours), and the client refuses a
  -- loot request while another one is out, so a click during a pass did nothing. Now the corpse you right-clicked is
  -- remembered (ClassicAPI's GLOBAL_MOUSE events), and if its window is not there after a moment it is asked for
  -- again - until it opens, is empty or you walk off.
  -- A corpse a few steps away (dead: it is one): the game walks you up to it and asks for its loot by itself. Our pass
  -- for "you stopped moving" came at that very moment, and ClassicAPI's walk took the answer for its own: the window
  -- was hidden and shut, you only knelt for a blink (10 Dec 2026, user: "it just glitches down and loots nothing opens
  -- no window"). So that click is remembered as well (far) and no pass starts until its window is there.
  function AL.OnClick(guid, now, dead)
    if not On("click") or type(guid) ~= "string" or not AL.Available() or type(_G.C_Loot.LootUnit) ~= "function" then return end
    local near = AL.Near()
    if not near then return end
    now = now or GetTime()
    Trace("click", guid, near[Key(guid)] and "near" or (dead and "far" or "not lootable"))
    if not near[Key(guid)] then
      if dead then
        st.late, st.hand = nil, nil -- the window that comes is yours
        st.click = { guid = guid, from = now, next = now, tries = 0, far = now, old = st.manual and true or nil }
      end
      return
    end
    if st.manual and Key(st.winGuid) == Key(guid) then return end
    st.hand = nil
    st.click = { guid = guid, from = now, next = now + .3 + 2 * Lag(), tries = 0, old = st.manual and true or nil }
  end
  local function StepClick(now, moving)
    local c = st.click
    if not c then return end
    if c.far then
      -- on the way there: given up when you stand still somewhere else, or after 10 seconds
      if st.manual and not c.old then st.click = nil return end
      if moving then c.far = now end
      local near = AL.Near()
      if near and near[Key(c.guid)] then
        -- there: the game's own request goes first, ours only when no window came of it
        if not moving then c.far, c.from, c.next = nil, now, now + .3 + 2 * Lag() end
      elseif now - c.far > 1 or now - c.from > 10 then st.click = nil end
      return
    end
    if (st.manual and not c.old) or now - c.from > 3 or c.tries >= 5 then st.click = nil return end
    if Scanning() or st.opening then
      -- a pass is at it: the moment it lets go
      c.from, c.next = now, now + .05
      return
    end
    if moving or now < c.next or Busy(now) or Dead() then return end
    local near = AL.Near()
    if near and not near[Key(c.guid)] then st.click = nil return end
    -- an old window that did not go, or a request the server never answered, holds everything up
    if st.manual then Close() end
    c.old = nil
    c.tries, c.next = c.tries + 1, now + .3 + 2 * Lag()
    Trace("click ask", c.guid, c.tries)
    if c.tries == 2 then Unstick(st.lastAsk or c.guid)
    elseif c.tries == 3 and st.lastAsk and Key(st.lastAsk) ~= Key(c.guid) then Unstick(c.guid) end
    pcall(_G.C_Loot.LootUnit, c.guid)
  end

  -- ---------------------------------------------------------------- a pass
  function AL.Run(now)
    now = now or GetTime()
    local reason = st.want
    local key = reason == "key"
    st.want, st.due, st.queue, st.took = nil, nil, nil, nil
    if not key then st.max = nil end
    -- nothing there, or only what was left for the group before: no need to ask the server again
    local near, count = AL.Near()
    if near then
      if count == 0 then
        if key then Say("Nothing to loot here.")
        elseif reason == "death" and (st.deathTries or 0) < 3 then
          -- the corpse can take a moment to become lootable
          st.deathTries = (st.deathTries or 0) + 1
          AL.Want("death", .4)
        end
        return false
      end
      if not key then
        local fresh
        for g in pairs(near) do if not st.known[g] or st.known[g] <= now then fresh = true end end
        if not fresh then return false end
      end
    end
    st.walking, st.walkAt, st.passKey = true, now, key or nil
    st.walkItems, st.walkMoney = 0, 0
    local C_Loot = _G.C_Loot
    local ok, started
    Trace("pass", nil, tostring(reason) .. " " .. tostring(count))
    for g in pairs(near or {}) do AL.Tried(g, now) end
    if near and AL.ItemMode() and type(C_Loot.LootUnit) == "function" then
      st.itemPass, st.queue, st.seen = true, {}, {}
      for k, g in pairs(near) do
        if (key or not st.known[k] or st.known[k] <= now) and (not st.max or table.getn(st.queue) < st.max) then
          table.insert(st.queue, g)
        end
      end
      ok, started = true, AL.OpenNext(now, st.queue, "take")
    else
      ok, started = pcall(Sweep, st.max)
    end
    if not (ok and started) then
      st.walking, st.itemPass, st.queue, st.passKey = false, nil, nil, nil
      if key then Say("You can't loot right now.") end
    end
    st.runs = (st.runs or 0) + 1
    return ok and started and true or false
  end

  -- the key took nothing: say why
  function AL.SayLeft(items, threshold, master)
    local why, s = {}, ""
    for i = 1, table.getn(items) do
      local it = items[i]
      local _, w = AL.Decide(it, AL.Threshold(), master)
      if threshold and it.quality and it.quality >= threshold then w = "for the group" end
      if w == "group" then w = "for the group" end
      if w then why[w] = (why[w] or 0) + 1 end
    end
    for w, c in pairs(why) do s = s .. (s ~= "" and ", " or "") .. c .. "x " .. w end
    if s ~= "" then Say("Left on the corpses: " .. s .. ". Right-click a corpse to open it.") end
    return s
  end
  local function Done(now, res)
    now = now or GetTime()
    if st.itemPass then res, st.seen = st.seen or {}, nil end
    Trace("done", nil, st.itemPass and (table.getn(res) .. " opened, took " .. (st.took or 0)) or "sweep")
    if res == nil and type(_G.C_Loot) == "table" and type(_G.C_Loot.GetLastScanResults) == "function" then
      local ok, r = pcall(_G.C_Loot.GetLastScanResults)
      if ok then res = r end
    end
    st.lastScan = res
    local key, threshold, master = st.passKey, AL.Threshold(), AL.IAmMaster()
    local itemPass, took = st.itemPass, st.took or 0
    local later = master and not key and On("mlopen") and Combat()
    st.walking, st.queue, st.passKey, st.itemPass, st.max = false, nil, nil, nil, nil
    st.settleUntil = now + SettleTime()
    st.recordUntil = now + 3
    st.summary = On("chat") and true or nil
    -- master looter: what is at or over the threshold is handed out, corpse by corpse (StepHand)
    st.hand = nil
    if threshold and master and not st.click and not st.manual then
      -- (in a fight nothing is opened for you to hand out: it was opened and shut again and again)
      if later then st.later = true end
      AL.MasterQueue(res, key, now, not (key or (On("mlopen") and not later) or AL.HandTool()))
      st.handKey = key
    end
    if threshold and master and HAND[G().mlleave] then
      -- (an area loot opens no window for what it leaves to hand out)
      local items, leave = AL.Normalize(res), AL.LeaveQ(threshold)
      for i = 1, table.getn(items) do
        if items[i].quality and items[i].quality >= leave then AL.LeftOne("to hand out") break end
      end
    end
    if threshold and master then threshold = math.min(threshold, AL.LeaveQ(threshold)) end
    -- what was left for the group (or by the filter) is not looked at again for a minute; full bags: it is
    if (AL.FreeSlots() or 1) > 0 then
      local items, units = AL.Normalize(res)
      -- a corpse with nothing in it for you stays lootable (its loot is someone else's): every look at it is a kneel
      for u, what in pairs(units) do
        local g = Key(u)
        if what.n == 0 and (what.money or 0) == 0 and (not st.known[g] or st.known[g] < now + 60) then st.known[g] = now + 60 end
      end
      if key and itemPass and took == 0 and not st.hand then AL.SayLeft(items, threshold, master) end
      -- (18 Dec 2026) only a corpse where the rules left something: one with an item that should have come but did
      -- not (unknown to the client, refused by the server) was ignored for a minute as well
      local fine = {}
      if itemPass then
        for _, e in ipairs(res) do if type(e) == "table" and e.guid and e.refused == 0 and ((st.tried and st.tried[Key(e.guid)] or {}).n or 1) < 3 then fine[Key(e.guid)] = true end end
      end
      for i = 1, table.getn(items) do
        local it = items[i]
        if (itemPass and not fine[Key(it.guid)]) or (threshold and (not it.quality or it.quality >= threshold)) then
          local g = Key(it.guid)
          if not st.known[g] or st.known[g] < now + 60 then st.known[g] = now + 60 end
        end
      end
    end
  end

  -- a corpse of the master looter's round is open
  function AL.HandWindow(guid, now)
    local tool, key = AL.HandTool(), st.handKey
    local _, left = AL.TakeWindow(tool, guid)
    st.known[Key(guid)] = now + 600
    st.handAt, st.recordUntil = now, now + 3
    if left == 0 and not tool then Close() return end
    local open = key or On("mlopen")
    if open and (key or not Combat()) and left > 0 then
      st.manual, st.winGuid = true, guid
      st.handWin = { guid = guid, at = now }
      if (st.handTotal or 0) > 1 then Say("Loot to hand out: corpse " .. (st.handNo or 1) .. " of " .. st.handTotal) end
    elseif tool then
      -- WhoDidIt gives it out: a moment for that, then on
      st.manual, st.winGuid = true, guid
      st.handWin = { guid = guid, at = now, till = now + .5 + 2 * Lag() }
    else
      if open then st.later = true end -- in combat: again when the fight is over
      Close()
    end
  end
  local function WindowEmpty()
    if type(_G.GetNumLootItems) ~= "function" or type(_G.GetLootSlotInfo) ~= "function" then return false end
    for i = 1, (_G.GetNumLootItems() or 0) do if _G.GetLootSlotInfo(i) then return false end end
    return true
  end
  local function StepHand(now, moving)
    local w = st.handWin
    if w then
      if (w.till and now >= w.till) or (now - w.at > .3 and WindowEmpty()) then Close() end
      return
    end
    if not st.hand or st.walking or st.opening or st.manual or st.click then return end
    if now - (st.handAt or now) > 30 then st.hand = nil return end
    if moving or now < (st.nextAt or 0) or Dead() or Busy(now) or Scanning() then return end
    if not AL.OpenNext(now, st.hand, "hand") then st.hand = nil end
  end

  -- (10 Dec 2026) twice a second, standing still: is there a corpse nobody asked about yet? One that became lootable
  -- late, or fell to your feet while a pass ran, waited for your next step before. Three tries each, ten seconds apart.
  function AL.Tried(guid, now)
    st.tried = st.tried or {}
    local t = st.tried[Key(guid)]
    if not t then t = { n = 0 } st.tried[Key(guid)] = t end
    t.n, t.till = t.n + 1, now + 10
  end
  function AL.Look(now, moving)
    if now < (st.lookAt or 0) then return end
    st.lookAt = now + .5
    if moving or st.want or st.walking or not (On("death") and On("stop")) or AL.Blocked(now) then return end
    local near, n = AL.Near()
    if not near or n == 0 then return end
    for k in pairs(near) do
      local t = st.tried and st.tried[k]
      if (not st.known[k] or st.known[k] <= now) and (not t or (t.n < 3 and t.till <= now)) then AL.Want("retry", .1) return end
    end
  end

  -- the heart: called every .05 s (and by the tests with a time)
  function AL.Step(now, moving)
    if moving == nil then moving = Moving() end
    if st.want == "key" and now - (st.keyAt or now) > 6 then st.want, st.due, st.max = nil, nil, nil end
    if moving then
      st.due = nil
      st.wasMoving = true
    else
      if st.wasMoving then
        st.wasMoving = false
        if On("stop") then
          local x, y, z = Pos("player")
          local far = Dist(x, y, z, st.stopX, st.stopY, st.stopZ)
          local near = (not far or far < 5) and st.stopAt and now - st.stopAt < .5
          if not near then
            st.stopAt, st.stopX, st.stopY, st.stopZ = now, x, y, z
            AL.Want(far and far >= 5 and "stop" or "retry", Num("stopdelay", .15))
          end
        elseif st.want then
          st.due = now + Num("stopdelay", .15)
        end
      elseif st.want and not st.due then
        st.due = now + Num("stopdelay", .15)
      end
    end
    -- a corpse that did not open in time (its window may still come: st.late)
    if st.opening and now - st.openAt > 1 + 2 * Lag() then
      st.late = { guid = st.opening, kind = st.openKind, till = now + 2 }
      Trace("no answer", st.opening)
      st.lastAsk, st.opening = st.opening, nil
      Unstick(st.lastAsk)
    end
    StepClick(now, moving)
    AL.Look(now, moving)
    if st.walking and (st.opening or st.queue) then
      -- corpses being opened one by one: the next when this one is done
      if not st.opening and (st.click or st.manual) then
        Done(now) -- you took over
      elseif not st.opening and (moving or Busy(now) or Dead()) then
        -- (a loot request breaks a cast: it waits; after a while the rest is for the next pass)
        if now - st.walkAt > WALK_TIMEOUT then Done(now) end
      elseif not st.opening and now >= (st.nextAt or 0) then
        st.walkAt = now
        if not AL.OpenNext(now, st.queue, "take") then Done(now) end
      end
    elseif st.walking and (now - st.walkAt > 60 or (now - st.walkAt > .3 and not Scanning())) then
      -- a scan that finished without telling us (a big pile takes longer than a few seconds: as long as it runs, it runs)
      Done(now)
    end
    StepHand(now, moving)
    StepRemind()
    if st.want and st.due and now >= st.due and not moving and not AL.Blocked(now) then AL.Run(now) end
    if st.summary and now >= st.recordUntil and not st.walking then
      st.summary = nil
      if (st.walkItems or 0) > 0 or (st.walkMoney or 0) > 0 then
        DEFAULT_CHAT_FRAME:AddMessage("|cff33ffccAuto loot:|r " .. (st.walkItems or 0) .. " items, " .. Money(st.walkMoney or 0))
      end
    end
  end

  -- a death near you: only mobs within loot range count
  function AL.OnDeath(guid)
    if type(guid) == "string" then -- up again and dead again: new loot
      st.known[Key(guid)] = nil
      if st.tried then st.tried[Key(guid)] = nil end
    end
    if not On("death") then return end
    if type(guid) == "string" then
      local d
      if type(_G.UnitDistanceSquared) == "function" then
        local ok, sq, checked = pcall(_G.UnitDistanceSquared, guid)
        sq = tonumber(sq)
        if ok and checked and sq and sq >= 0 then d = math.sqrt(sq) end
      end
      if not d then
        local x, y, z = Pos(guid)
        local a, b, c = Pos("player")
        d = Dist(x, y, z, a, b, c)
      end
      if d and d > Num("deathdist", 8) then return end
    end
    st.deathTries = 0
    AL.Want("death", Num("deathdelay", .25))
  end

  -- a loot window opened: ours (a corpse we asked for), or yours
  function AL.OnOpened(now)
    local guid, kind = st.opening, st.openKind
    if not guid and not st.click and st.late and now < st.late.till then guid, kind = st.late.guid, st.late.kind end
    st.late = nil
    -- our request had no answer for long and you clicked another corpse since: this window is that one, not ours
    -- (it was taken for ours, hidden and shut)
    if guid and st.opening and st.click and not st.click.far and Key(st.click.guid) ~= Key(guid)
      and st.click.from > st.openAt and now - st.openAt > .3 + 2 * Lag() then
      Trace("yours, not", guid)
      guid, st.opening = nil, nil
    end
    st.lookedAt = now
    Trace("window", guid or (st.click and st.click.guid), (guid and kind or "yours") .. ", " .. tostring(_G.GetNumLootItems and _G.GetNumLootItems()) .. " slots:" .. Holds())
    -- the very corpse you clicked meanwhile: yours
    if guid and st.click and Key(st.click.guid) == Key(guid) then guid, st.opening = nil, nil end
    if guid then
      st.opening, st.nextAt = nil, now + .15
      if kind == "hand" then
        AL.HandWindow(guid, now)
        if not st.manual then st.shutAt = GetTime() end
      else
        -- take it by the rules, shut it, then the next (the server takes them in the order they are sent)
        local e = AL.ReadWindow(guid)
        if st.seen then table.insert(st.seen, e) end
        st.shutAt = GetTime()
        local t = st.tried and st.tried[Key(guid)]
        local n, left, bop, unknown, refused = AL.TakeWindow(true, guid, t and t.n >= 3 and not Grouped())
        st.took = (st.took or 0) + n
        -- (refused counts the hand-out ones too; an unknown one for the master looter is in left)
        e.refused = refused + left + bop
        Trace("took", guid, n .. " of " .. (table.getn(e.items) + e.coin) .. ", left " .. e.refused .. ", unknown " .. unknown)
        if unknown > 0 and t and t.n < 3 then
          e.refused = 0 -- (not finished here, whatever else the rules leave)
          -- the server is telling the client about it right now: this corpse again in a moment
          t.till = now + .5
          AL.Want("retry", .5)
        elseif unknown == 0 and e.refused == 0 and n > 0 then Rest(guid, 2) end
        Close()
        st.nextAt = now
      end
      return
    end
    -- yours: it stays open
    st.again, st.shutYours = nil, nil
    if st.veiled then AL.Veil(false) end
    st.winGuid = st.click and st.click.guid or nil
    st.click, st.hand = nil, nil
    st.manual = true
    -- (16 Dec 2026, user + Deathanu: "it's not picking loot up, the loot window stays open and you have to press
    -- escape") a window you opened is looted by the same rules as ours and shut when nothing is left in it. Hold
    -- Shift to keep it open and pick by hand; the master looter's window stays open while it holds items to hand out.
    if On("enable") then
      if _G.IsShiftKeyDown and _G.IsShiftKeyDown() then AL.TakeCoins() return end
      -- (22 Dec 2026, user: "kill 5 mobs in a pile one auto loot should loot EVERYTHING IN ONE") the corpses around
      -- it come too, in one area loot, as soon as this window is shut (OnClosed)
      st.pile = true
      AL.TakeYours(now)
    end
  end
  -- the window you opened, looted by the rules; an item the client can't name yet is tried again until it can
  function AL.TakeYours(now, try)
    do
      try = try or 1
      local n, left, bop, unknown, refused = AL.TakeWindow(true, st.winGuid, try >= 8 and not Grouped())
      Trace("took", st.winGuid or "-", n .. " (yours), left " .. left .. ", bop " .. bop .. ", unknown " .. unknown)
      st.again = unknown > 0 and try < 8 and { at = now + .25, try = try + 1 } or nil
      if left == 0 and bop == 0 and unknown == 0 and refused == 0 then
        -- (nothing in it at all: what is left there is someone else's)
        Rest(st.winGuid, n > 0 and 2 or 10)
        st.shutYours = now + .3
        st.shutLast = now + .5 + 2 * Lag() -- (a slow connection: the slots empty later than .3 s)
        -- (17 Dec 2026, Dziovanis: "while mining it opens loot table and closes it again") everything goes: the
        -- window stays invisible until it is shut; it shows again if something is still in it then (full bags)
        AL.Veil(true)
      elseif unknown == 0 and st.winGuid then
        -- (what stays was your choice to look at: the area loot after it does not open this one again)
        st.known[Key(st.winGuid)] = now + 60
      end
    end
  end
  -- the loot window (pfUI's and the game's) invisible or back; never shut or moved by this
  function AL.Veil(on)
    st.veiled = on and true or nil
    for _, n in ipairs({ "pfLootFrame", "LootFrame" }) do
      local w = _G[n]
      if w and w.SetAlpha then w:SetAlpha(on and 0 or 1) end
    end
  end
  -- slots still holding something
  function AL.LeftInWindow()
    local n, left = _G.GetNumLootItems and _G.GetNumLootItems() or 0, 0
    for i = 1, n do
      local tex = _G.GetLootSlotInfo and _G.GetLootSlotInfo(i)
      if tex then left = left + 1 end
    end
    return left
  end
  function AL.OnClosed(now)
    if st.veiled then AL.Veil(false) end
    st.manual, st.handWin, st.winGuid, st.shutYours = false, nil, nil, nil
    st.again, st.bind = nil, nil
    st.nextAt, st.handAt = now + .2, now
    if st.click then st.click.old = nil end
    if st.pile then
      st.pile = nil
      -- (a moment for the server to say that this corpse is empty)
      if On("enable") then AL.Want("pile", .1 + 2 * Lag()) end
    end
  end

  -- --------------------------------------------------------------- the money line
  -- (28 Dec 2026, Eldriq: "looted money never shows in chat or combat text") alone, the game writes "You loot ..." itself when
  -- a loot window's coins are clicked; an area loot opens no window, so nobody wrote it. What came in during a pass and was not
  -- named by the game within .4 s gets its line from us: one for the whole pile, wherever the game's own line would go.
  local COIN = { { "GOLD", "Gold", 10000 }, { "SILVER", "Silver", 100 }, { "COPPER", "Copper", 1 } }
  function AL.CoinsIn(msg)
    local c = 0
    for i = 1, 3 do
      local _, _, n = string.find(msg or "", "(%d+) " .. (rawget(_G, COIN[i][1]) or COIN[i][2]))
      if n then c = c + tonumber(n) * COIN[i][3] end
    end
    return c
  end
  function AL.CoinText(c)
    local s = ""
    for i = 1, 3 do
      local n = math.floor(c / COIN[i][3])
      c = c - n * COIN[i][3]
      if n > 0 then s = s .. (s ~= "" and ", " or "") .. n .. " " .. (rawget(_G, COIN[i][1]) or COIN[i][2]) end
    end
    return s
  end
  function AL.MoneyLine(c)
    local msg = string.format(rawget(_G, "YOU_LOOT_MONEY") or "You loot %s", AL.CoinText(c))
    local e = "CHAT_MSG_MONEY"
    if pfUI.sctB then pfUI.sctB:Fire(e, msg) end
    if pfUI.boards and pfUI.boards.OnEvent then pfUI.boards.OnEvent(e, msg) end
    if type(_G.ChatFrame_OnEvent) ~= "function" then return end
    -- (through the chat's own door, so that filters and colours count)
    local keep = { _G.this, _G.event }
    local args = {}
    for i = 1, 9 do args[i] = _G["arg" .. i] end
    for i = 1, (rawget(_G, "NUM_CHAT_WINDOWS") or 7) do
      local cf = _G["ChatFrame" .. i]
      local has
      for _, m in pairs(cf and cf.messageTypeList or {}) do if m == "LOOT" then has = true end end
      if has then
        _G.this, _G.event = cf, e
        for a = 2, 9 do _G["arg" .. a] = "" end
        _G.arg1, _G.arg7, _G.arg8 = msg, 0, 0
        pcall(_G.ChatFrame_OnEvent, e)
      end
    end
    _G.this, _G.event = keep[1], keep[2]
    for i = 1, 9 do _G["arg" .. i] = args[i] end
  end
  -- money the game has named itself (looted, a share, a quest's reward): before or after it came in
  function AL.Heard(c, now)
    local use = math.min(st.cash or 0, c)
    if use > 0 then st.cash = st.cash - use end
    st.heard = (st.heardAt and now - st.heardAt < 2 and st.heard or 0) + c - use
    st.heardAt = now
  end
  function AL.Gained(c, now)
    if st.heardAt and now - st.heardAt < 2 then
      local use = math.min(st.heard or 0, c)
      c, st.heard = c - use, st.heard - use
    end
    -- (a vendor, the mailbox, a trade or the auction house: not looted)
    if c <= 0 or st.shop or now - (st.shopAt or -9) < 1.5 or not (st.walking or now < st.recordUntil) then return end
    st.cash, st.cashAt = (st.cash or 0) + c, now
  end
  function AL.TellCash(now)
    if now - st.cashAt < .4 then return end
    local c = st.cash
    st.cash = nil
    if c > 0 then AL.MoneyLine(c) end
  end
  local SHOP = { MERCHANT_SHOW = true, MAIL_SHOW = true, TRADE_SHOW = true, AUCTION_HOUSE_SHOW = true,
    MERCHANT_CLOSED = false, MAIL_CLOSED = false, TRADE_CLOSED = false, AUCTION_HOUSE_CLOSED = false }

  -- --------------------------------------------------------------- events
  local f = CreateFrame("Frame", "pfAutoLootDriver", UIParent)
  AL.driver = f
  local events = { "LOOT_OPENED", "LOOT_CLOSED", "LOOT_BIND_CONFIRM", "PLAYER_ENTERING_WORLD", "PLAYER_LEAVING_WORLD", "PLAYER_REGEN_ENABLED",
    "CHAT_MSG_LOOT", "PLAYER_MONEY", "SPELLCAST_START", "SPELLCAST_CHANNEL_START", "SPELLCAST_STOP", "SPELLCAST_CHANNEL_STOP",
    "SPELLCAST_INTERRUPTED", "SPELLCAST_FAILED", "PARTY_LOOT_METHOD_CHANGED", "UI_ERROR_MESSAGE", "CHAT_MSG_MONEY", "CHAT_MSG_SYSTEM" }
  for _, e in ipairs(events) do f:RegisterEvent(e) end
  for e in pairs(SHOP) do f:RegisterEvent(e) end
  local reward = "^" .. string.gsub(string.gsub(rawget(_G, "ERR_QUEST_REWARD_MONEY_S") or "Received %s.", "%.", "%%."), "%%s", ".+")
  local function Valid(e) return _G.C_EventUtils and type(_G.C_EventUtils.IsEventValid) == "function" and _G.C_EventUtils.IsEventValid(e) end
  if Valid("UNIT_DIED") then f:RegisterEvent("UNIT_DIED") else f:RegisterEvent("CHAT_MSG_COMBAT_HOSTILE_DEATH") end
  if Valid("LOOT_SCAN_COMPLETED") then f:RegisterEvent("LOOT_SCAN_COMPLETED") end
  if Valid("PLAYER_CONTROL_LOST") then f:RegisterEvent("PLAYER_CONTROL_LOST") f:RegisterEvent("PLAYER_CONTROL_GAINED") end
  if Valid("GLOBAL_MOUSE_DOWN") and Valid("GLOBAL_MOUSE_UP") then f:RegisterEvent("GLOBAL_MOUSE_DOWN") f:RegisterEvent("GLOBAL_MOUSE_UP") end

  f:SetScript("OnEvent", function()
    local e = _G.event
    if e == "UNIT_DIED" then AL.OnDeath(_G.arg1)
    elseif e == "CHAT_MSG_COMBAT_HOSTILE_DEATH" then AL.OnDeath(nil)
    elseif e == "LOOT_OPENED" then AL.OnOpened(GetTime())
    elseif e == "LOOT_CLOSED" then AL.OnClosed(GetTime())
    elseif e == "LOOT_BIND_CONFIRM" then
      -- an item our rules took from a window: yes (on 1.12 the same slot looted again is the yes). Never for yours.
      local i = tonumber(_G.arg1)
      if i and st.bind and st.bind[i] and GetTime() - st.bind[i] < 2 then
        st.bind[i] = nil
        _G.LootSlot(i)
        if _G.StaticPopup_Hide then _G.StaticPopup_Hide("LOOT_BIND") end
      end
    elseif e == "GLOBAL_MOUSE_DOWN" then
      -- the corpse under the mouse now: while the button is down (turning the camera) the game names none
      st.down = nil
      if _G.arg1 == "RightButton" and On("click") and _G.UnitExists("mouseover") then
        local lib = pfUI.api and pfUI.api.libclient
        local guid = lib and lib.GUID and lib.GUID("mouseover")
        if guid then
          st.down = { guid = guid, at = GetTime(), dead = _G.UnitIsDead and _G.UnitIsDead("mouseover") and true or false }
        end
      end
    elseif e == "GLOBAL_MOUSE_UP" then
      if _G.arg1 == "RightButton" and st.down then
        local d = st.down
        st.down = nil
        if GetTime() - d.at < .4 then AL.OnClick(d.guid, GetTime(), d.dead) end
      end
    elseif e == "LOOT_SCAN_COMPLETED" then
      if st.walking and not st.itemPass then Done(nil, type(_G.arg1) == "table" and _G.arg1 or nil) end
    elseif e == "CHAT_MSG_LOOT" then
      if On("log") and (st.walking or GetTime() < st.recordUntil) then AL.OnLootMessage(_G.arg1) end
    elseif e == "PLAYER_MONEY" then
      local m = _G.GetMoney and _G.GetMoney() or 0
      if st.moneyBase and m > st.moneyBase and On("log") and (st.walking or GetTime() < st.recordUntil) then
        Add({ kind = "money", amount = m - st.moneyBase })
      end
      if st.moneyBase and m > st.moneyBase then AL.Gained(m - st.moneyBase, GetTime()) end
      st.moneyBase = m
    elseif e == "CHAT_MSG_MONEY" then AL.Heard(AL.CoinsIn(_G.arg1), GetTime())
    elseif e == "CHAT_MSG_SYSTEM" then
      if type(_G.arg1) == "string" and string.find(_G.arg1, reward) then
        local c = AL.CoinsIn(_G.arg1)
        if c > 0 then AL.Heard(c, GetTime()) end
      end
    elseif SHOP[e] ~= nil then
      st.shop, st.shopAt = SHOP[e] or nil, GetTime()
    elseif e == "SPELLCAST_START" or e == "SPELLCAST_CHANNEL_START" then st.cast = GetTime()
    elseif e == "SPELLCAST_STOP" or e == "SPELLCAST_CHANNEL_STOP" or e == "SPELLCAST_INTERRUPTED" or e == "SPELLCAST_FAILED" then
      st.cast = nil
    elseif e == "UI_ERROR_MESSAGE" then
      -- (why the server kept something back: in the trace)
      if st.lookedAt and GetTime() - st.lookedAt < 1.5 then Trace("error", nil, _G.arg1) end
    elseif e == "PLAYER_CONTROL_LOST" then st.lost = true
    elseif e == "PLAYER_CONTROL_GAINED" then st.lost = nil
    elseif e == "PARTY_LOOT_METHOD_CHANGED" then st.known = {}
    elseif e == "PLAYER_REGEN_ENABLED" then
      -- one last pass after the fight; what had to wait for its end is looked at again
      if st.later then st.later, st.known = nil, {} end
      if st.want or On("death") then AL.Want("retry", .5) end
    elseif e == "PLAYER_LEAVING_WORLD" then
      AL.RemindSession(true)
      st.remind = nil
      st.want, st.due, st.walking, st.manual, st.cast, st.lost, st.wasMoving = nil, nil, nil, nil, nil, nil, nil
      st.queue, st.opening, st.hand, st.handWin, st.click, st.late, st.down = nil, nil, nil, nil, nil, nil, nil
      st.seen, st.itemPass, st.passKey, st.max, st.winGuid, st.pile = nil, nil, nil, nil, nil, nil
      st.known, st.tried, st.lastAsk, st.lookAt, st.shutAt = {}, {}, nil, nil, nil
    elseif e == "PLAYER_ENTERING_WORLD" then
      AL.Hook()
      AL.RemindSession()
      st.moneyBase = _G.GetMoney and _G.GetMoney() or 0
      st.cash, st.heard, st.heardAt, st.shop = nil, nil, nil, nil
      lastX = nil
      -- the AutoAreaLoot addon does the same job: only one may loot
      st.conflict = _G.IsAddOnLoaded and _G.IsAddOnLoaded("AutoAreaLoot") and On("enable") and true or nil
      if st.conflict and not st.warned then
        st.warned = true
        DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsiUI:|r the AutoAreaLoot addon is on too, so UpsiUI's Auto Loot stands aside. Switch one off.")
      end
      if On("loginopen") and AL.ShowLog then AL.ShowLog(true) end
    end
  end)
  AL.Hook()
  -- our own key, for when no DLL brings one (Bindings.xml)
  _G.BINDING_HEADER_PFAUTOLOOT = "UpsiUI: Auto Loot"
  _G.BINDING_NAME_PFLOOTALL = "Loot everything around me"
  function AL.OwnKey()
    if AL.Key() then return end
    if AL.origGlobal then AL.origGlobal() else Say("The loot key needs the ClassicAPI DLL.") end
  end
  local acc = 0
  pfUI.api.libclient.Every(f, .05, function()
    acc = acc + (_G.arg1 or 0)
    if acc < .05 then return end
    acc = 0
    if st.cash then AL.TellCash(GetTime()) end
    -- (shut the moment the server has given everything: the rest of the pile waits for it)
    if st.shutYours and (GetTime() >= st.shutYours or (st.manual and AL.LeftInWindow() == 0)) then
      local left = st.manual and AL.LeftInWindow() or 0
      if left > 0 and GetTime() < (st.shutLast or 0) then st.shutYours = GetTime() + .1
      else
      st.shutYours = nil
      -- (something stayed - a full bag: the window shows and stays for you)
      if st.manual and left > 0 then AL.Veil(false)
      elseif st.manual then Close() end
      if st.veiled and not st.manual then AL.Veil(false) end
      end
    end
    if st.again and GetTime() >= st.again.at then
      local a = st.again
      st.again = nil
      if st.manual and not (_G.IsShiftKeyDown and _G.IsShiftKeyDown()) then AL.TakeYours(GetTime(), a.try) end
    end
    AL.Step(GetTime())
  end)

  -- sample rows for the options and tests
  function AL.Sample()
    Add({ kind = "item", name = "Linen Cloth", link = "|cffffffff|Hitem:2589:0:0:0|h[Linen Cloth]|h|r", count = 3, tex = "Interface\\Icons\\INV_Fabric_Linen_01" })
    Add({ kind = "item", name = "Copper Bar", link = "|cffffffff|Hitem:2840:0:0:0|h[Copper Bar]|h|r", count = 1, tex = "Interface\\Icons\\INV_Ingot_02" })
    Add({ kind = "item", name = "Tough Jerky", link = "|cff1eff00|Hitem:117:0:0:0|h[Tough Jerky]|h|r", count = 2, tex = "Interface\\Icons\\INV_Misc_Food_54" })
    Add({ kind = "money", amount = 1234 })
  end

  -- /autoloot
  _G.SLASH_PFAUTOLOOT1 = "/autoloot"
  _G.SLASH_PFAUTOLOOT2 = "/pfal"
  _G.SlashCmdList["PFAUTOLOOT"] = function(msg)
    msg = string.lower(msg or "")
    if msg == "on" or msg == "off" then
      G().enable = msg == "on" and "1" or "0"
      DEFAULT_CHAT_FRAME:AddMessage("|cff33ffccAuto loot:|r " .. msg)
    elseif msg == "log" then
      if AL.ShowLog then AL.ShowLog() end
    elseif msg == "trace" then
      local t = pfUI_cache and pfUI_cache.loottrace or {}
      for i = math.max(1, table.getn(t) - 24), table.getn(t) do DEFAULT_CHAT_FRAME:AddMessage(t[i]) end
    elseif msg == "scan" then
      -- the raw shape of the last scan (ClassicAPI does not document it)
      local out = DEFAULT_CHAT_FRAME
      local res = st.lastScan
      if res == nil and _G.C_Loot and type(_G.C_Loot.GetLastScanResults) == "function" then
        local ok, r = pcall(_G.C_Loot.GetLastScanResults)
        if ok then res = r end
      end
      local lines = 0
      local function Dump(v, pre, depth)
        if lines > 25 then return end
        if type(v) ~= "table" or depth > 3 then
          out:AddMessage(pre .. tostring(v)) lines = lines + 1 return
        end
        for k, x in pairs(v) do
          if type(x) == "table" then
            out:AddMessage(pre .. tostring(k) .. " =") lines = lines + 1
            Dump(x, pre .. "  ", depth + 1)
          else
            out:AddMessage(pre .. tostring(k) .. " = " .. tostring(x)) lines = lines + 1
          end
          if lines > 25 then return end
        end
      end
      out:AddMessage("|cff33ffccAuto loot:|r last scan (" .. (AL.ItemMode() and "item by item" or "whole corpses")
        .. ", threshold " .. tostring(AL.Threshold()) .. "):")
      Dump(res, "  ", 0)
      local items = AL.Normalize(res)
      out:AddMessage("  read as " .. table.getn(items) .. " items; skipped this session: " .. (st.skipped or 0))
    elseif msg == "status" then
      DEFAULT_CHAT_FRAME:AddMessage("|cff33ffccAuto loot:|r " .. (On("enable") and "on" or "off") .. ", "
        .. (AL.Available() and "ClassicAPI loot found" or "ClassicAPI loot MISSING") .. ", "
        .. (AL.Blocked() and ("waiting: " .. AL.Blocked()) or "ready") .. ", passes " .. (st.runs or 0))
    else
      if pfUI.octoui and pfUI.octoui.Options and pfUI.octoui.Options.Open then pfUI.octoui.Options:Open("autoloot") end
    end
  end
end)
