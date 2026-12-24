if UpsiUI_Skip then return end pfUI:RegisterModule("charpage-stats", "vanilla", function ()
  -- pfUI Octo :: the Stats tab of the character window (22 Dec 2026). User, with a picture of another addon's "Stats"
  -- tab: "could we make our own version of this and make it clean and skinned and perfect". Only the idea is theirs.
  --   numbers  most are already counted by OctoBoards (pfUI.boards: LB.Me().all / .week); what it does not have is
  --            counted here, per character, in pfUI_cache.stats[name-realm]. The rest is read from the game when the
  --            page opens (skills, reputation, mounts, honor, time played).
  --   fights   nothing is worked out in a fight: the last line that hurt you is only remembered, and read when you die.
  --   page     categories on the left, label and number on the right; drawn once a second, only while it is open.
  -- C.charframe.stats (Quality of Life > Honor, "Character window"); /pfstats. Attached at PLAYER_ENTERING_WORLD: if
  -- another addon has a "Stats" tab there by then, ours stays away. The game's own (OctoStatisticsFrame) too.
  local ST = {}
  pfUI.charstatspage = ST
  local FLAT = "Interface\\Buttons\\WHITE8X8"
  local floor = math.floor
  local function LB() return pfUI.boards end
  local function Now() return GetTime and GetTime() or 0 end
  function ST.On() return C.charframe and C.charframe.stats == "1" end
  -- the demo, the stress test and the meters' test fight count nothing
  local function Quiet() return LB() and LB().Quiet and LB().Quiet() end

  -- ------------------------------------------------------------------ storage
  -- n = plain counts, the others are name -> count (or -> true)
  local SETS = { "n", "types", "killers", "bosses", "dungeons", "raids", "zones", "rep", "prof", "bg" }
  function ST.Me()
    local all = pfUI_cache.stats
    if type(all) ~= "table" then all = {} pfUI_cache.stats = all end
    local key = ((UnitName("player")) or "?") .. "-" .. ((GetRealmName()) or "")
    local m = all[key]
    if not m then
      m = { since = time() }
      all[key] = m
      -- (OctoBoards may have counted for weeks already: no date then)
      local b = pfUI.boards and pfUI.boards.Me and pfUI.boards.Me()
      if b and next(b.all) then m.old = true end
    end
    for _, s in ipairs(SETS) do m[s] = m[s] or {} end
    return m
  end
  -- count one more; a name list keeps at most `cap` names (the rarest goes)
  function ST.Add(set, key, n, cap)
    if not key or Quiet() then return end
    local t = ST.Me()[set]
    if cap and not t[key] then
      local size, low, lowKey = 0, nil, nil
      for k, v in pairs(t) do
        size = size + 1
        if not low or v < low then low, lowKey = v, k end
      end
      if size >= cap then t[lowKey] = nil end
    end
    t[key] = (t[key] or 0) + (n or 1)
  end

  -- ------------------------------------------------------------------ counting
  -- what your targets were: name -> { type, "elite" | "boss" | nil, player }, forgotten after 80 names
  local seen, seenN = {}, 0
  ST.seen = seen
  function ST.Target()
    local name = UnitExists("target") and (UnitName("target"))
    if not name or seen[name] then return end
    if seenN >= 80 then for k in pairs(seen) do seen[k] = nil end seenN = 0 end
    local class = UnitClassification("target")
    local kind
    if class == "worldboss" or UnitLevel("target") == -1 then kind = "boss"
    elseif class == "elite" or class == "rareelite" then kind = "elite" end
    seen[name] = { (UnitCreatureType("target")), kind, UnitIsPlayer("target") and true or nil }
    seenN = seenN + 1
  end
  -- a game text ("You have slain %s!") as a pattern
  local PATS = {}
  local function Find(msg, global)
    local p = PATS[global]
    if p == nil then
      local s = rawget(_G, global)
      p = false
      if type(s) == "string" then
        s = string.gsub(s, "([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1")
        s = string.gsub(s, "%%%%%d?%%?%$?s", "(.+)")
        s = string.gsub(s, "%%%%%d?%%?%$?d", "(%%d+)")
        p = "^" .. s .. "$"
      end
      PATS[global] = p
    end
    if not p or type(msg) ~= "string" then return nil end
    return string.find(msg, p)
  end
  local function DungeonBoss(name)
    local OR = rawget(_G, "OctoRank")
    local d = type(OR) == "table" and type(OR.Data) == "table" and OR.Data.DUNGEON_BOSS
    return type(d) == "table" and d[name] and true or false
  end
  function ST.Death(msg)
    local _, _, mine = Find(msg, "SELFKILLOTHER")
    local name = mine
    if not name then _, _, name = Find(msg, "UNITDIESOTHER") end
    if not name then return end
    local s = seen[name]
    if s and s[3] then return end
    if mine then
      if s and s[1] and s[1] ~= "" then ST.Add("types", s[1]) end
      if s and s[2] then ST.Add("n", "elites") end
    end
    local inside = IsInInstance and IsInInstance()
    if s and s[2] == "boss" or (inside and DungeonBoss(name)) then
      ST.Add("bosses", name, 1, 150)
      local _, where = IsInInstance()
      ST.Add("n", where == "raid" and "raidboss" or where == "party" and "dungboss" or "worldboss")
    end
  end

  -- the last thing that hurt you: only remembered here, read when you die
  local hurt = { at = -99, self = nil, selfAt = -99 }
  ST.hurt = hurt
  local ENV = { VSENVIRONMENTALDAMAGE_FALLING_SELF = "fall", VSENVIRONMENTALDAMAGE_DROWNING_SELF = "drown",
    VSENVIRONMENTALDAMAGE_LAVA_SELF = "fire", VSENVIRONMENTALDAMAGE_FIRE_SELF = "fire", VSENVIRONMENTALDAMAGE_SLIME_SELF = "fire" }
  function ST.Killer(msg)
    if type(msg) ~= "string" then return nil end
    local _, _, who = string.find(msg, "^(.-)'s .+ %a+ you for")
    if not who then _, _, who = string.find(msg, "^(.+) %a+ you for") end
    if not who then _, _, who = string.find(msg, "^You suffer %d+ .- damage from (.-)'s ") end
    return who
  end
  function ST.Died(at)
    if hurt.self and at - hurt.selfAt < 3 and hurt.selfAt >= hurt.at then
      for g, key in pairs(ENV) do
        if Find(hurt.self, g) then ST.Add("n", key) return end
      end
    end
    if hurt.msg and at - hurt.at < 15 then
      local who = ST.Killer(hurt.msg)
      if not who then return end
      if hurt.player or (seen[who] and seen[who][3]) then
        ST.Add("n", "byplayer")
      else
        ST.Add("n", "bymob")
      end
      ST.Add("killers", who, 1, 60)
    end
  end

  -- battlegrounds: once per match, when it has a winner (0 = Horde, 1 = Alliance); arenas are not counted
  local ARENA = { ["Blood Ring"] = true, ["Lordaeron Arena"] = true, ["Sunstrider Court"] = true }
  local matchDone
  function ST.Match()
    local winner = GetBattlefieldWinner and GetBattlefieldWinner()
    if not winner then matchDone = nil return end
    if matchDone then return end
    matchDone = true
    local map = GetRealZoneText()
    if not map or map == "" or ARENA[map] then return end
    ST.Add("n", "bgs")
    ST.Add("bg", map, 1, 20)
    if winner == (UnitFactionGroup("player") == "Alliance" and 1 or 0) then ST.Add("n", "bgwon") end
  end

  local money, grouped
  function ST.Money()
    local now = GetMoney()
    if money and now ~= money then
      if now > money then ST.Add("n", "earned", now - money) else ST.Add("n", "spent", money - now) end
    end
    money = now
  end
  function ST.Place()
    local zone = GetRealZoneText()
    if not zone or zone == "" or Quiet() then return end
    local inside, kind = IsInInstance()
    if not inside then ST.Me().zones[zone] = true
    elseif kind == "party" then ST.Me().dungeons[zone] = true
    elseif kind == "raid" then ST.Me().raids[zone] = true end
  end
  function ST.Group()
    local n = GetNumPartyMembers() + GetNumRaidMembers()
    if grouped == false and n > 0 then ST.Add("n", "groups") end
    grouped = n > 0
  end

  -- quests in a day: OctoBoards already hears every hand-in
  if LB() and LB().Add then
    local add = LB().Add
    LB().Add = function(key, n)
      add(key, n)
      if key == "qd" and n and not Quiet() then
        local c, day = ST.Me().n, date("%Y-%m-%d")
        if c.qday ~= day then c.qday, c.qtoday = day, 0 end
        c.qtoday = (c.qtoday or 0) + n
        if c.qtoday > (c.qbest or 0) then c.qbest = c.qtoday end
      end
    end
  end

  local HURT = { CHAT_MSG_COMBAT_CREATURE_VS_SELF_HITS = 1, CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE = 1,
    CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE = 1, CHAT_MSG_COMBAT_HOSTILEPLAYER_HITS = 2, CHAT_MSG_SPELL_HOSTILEPLAYER_DAMAGE = 2 }
  local ev = CreateFrame("Frame", "pfStatsEvents")
  ST.events = ev
  for e in pairs(HURT) do ev:RegisterEvent(e) end
  for _, e in ipairs({ "CHAT_MSG_COMBAT_SELF_HITS", "CHAT_MSG_COMBAT_HOSTILE_DEATH", "PLAYER_TARGET_CHANGED", "PLAYER_DEAD",
    "PLAYER_MONEY", "ZONE_CHANGED_NEW_AREA", "PLAYER_ENTERING_WORLD", "PARTY_MEMBERS_CHANGED", "RAID_ROSTER_UPDATE",
    "UPDATE_BATTLEFIELD_STATUS", "TIME_PLAYED_MSG" }) do ev:RegisterEvent(e) end
  ev:SetScript("OnEvent", function()
    local e = event
    local h = HURT[e]
    if h then
      -- (lines about other players' fights come through the hostile player events too)
      if h == 1 or string.find(arg1 or "", " you ", 1, true) then
        hurt.msg, hurt.at, hurt.player = arg1, Now(), h == 2
      end
    elseif e == "CHAT_MSG_COMBAT_SELF_HITS" then hurt.self, hurt.selfAt = arg1, Now()
    elseif e == "PLAYER_TARGET_CHANGED" then ST.Target()
    elseif e == "CHAT_MSG_COMBAT_HOSTILE_DEATH" then ST.Death(arg1)
    elseif e == "PLAYER_DEAD" then
      -- the line of the last hit can come just after this: look half a second later
      ST.deadAt = Now()
      ST.later:Show()
    elseif e == "PLAYER_MONEY" then ST.Money()
    elseif e == "ZONE_CHANGED_NEW_AREA" then ST.Place()
    elseif e == "PARTY_MEMBERS_CHANGED" or e == "RAID_ROSTER_UPDATE" then ST.Group()
    elseif e == "UPDATE_BATTLEFIELD_STATUS" then ST.Match()
    elseif e == "TIME_PLAYED_MSG" then
      ST.Me().played, ST.playedAt = tonumber(arg1), Now()
      if ST.quietPlayed then _G.ChatFrame_DisplayTimePlayed, ST.quietPlayed = ST.quietPlayed, nil end
    elseif e == "PLAYER_ENTERING_WORLD" then
      money = GetMoney()
      grouped = GetNumPartyMembers() + GetNumRaidMembers() > 0
      ST.Place()
      ST.Attach()
    end
  end)
  ST.later = CreateFrame("Frame")
  ST.later:Hide()
  ST.later:SetScript("OnUpdate", function()
    if ST.deadAt and Now() - ST.deadAt < .5 then return end
    if ST.deadAt then ST.Died(ST.deadAt) end
    ST.deadAt = nil
    this:Hide()
  end)

  -- ------------------------------------------------------------------ read from the game (when the page opens)
  function ST.Read()
    local m = ST.Me()
    -- skills: a folded header hides its lines, so what was read before stays until the header is open again
    local kind
    for i = 1, (GetNumSkillLines and GetNumSkillLines() or 0) do
      local name, header, open, rank, _, _, max = GetSkillLineInfo(i)
      if header then
        local l = string.lower(name or "")
        kind = string.find(l, "secondary", 1, true) and 2 or string.find(l, "profession", 1, true) and 1
          or string.find(l, "weapon", 1, true) and 3 or nil
        if kind and open then for k, v in pairs(m.prof) do if v[3] == kind then m.prof[k] = nil end end end
      elseif name and kind then
        m.prof[name] = { tonumber(rank) or 0, tonumber(max) or 0, kind }
      end
    end
    for i = 1, (GetNumFactions and GetNumFactions() or 0) do
      local name, _, standing, _, _, _, _, _, header = GetFactionInfo(i)
      if name and not header then m.rep[name] = tonumber(standing) end
    end
    ST.mounts = nil
    for i = 1, (GetNumSpellTabs and GetNumSpellTabs() or 0) do
      local name, _, _, n = GetSpellTabInfo(i)
      if name and string.find(string.lower(name), "mount", 1, true) then ST.mounts = (ST.mounts or 0) + (tonumber(n) or 0) end
    end
    -- time played: asked once a session, without the two lines it writes in the chat
    if not ST.playedAt and not ST.quietPlayed and RequestTimePlayed and rawget(_G, "ChatFrame_DisplayTimePlayed") then
      ST.quietPlayed = _G.ChatFrame_DisplayTimePlayed
      _G.ChatFrame_DisplayTimePlayed = function() end
      RequestTimePlayed()
    end
  end

  -- ------------------------------------------------------------------ words for numbers
  function ST.Num(v, how)
    v = floor(tonumber(v) or 0)
    if how == "money" then
      local g, s, c = floor(v / 10000), floor(math.mod(v, 10000) / 100), math.mod(v, 100)
      local out = ""
      if g > 0 then out = ST.Num(g) .. "|cffffd700g|r " end
      if s > 0 or g > 0 then out = out .. s .. "|cffc7c7cfs|r" end
      if g == 0 then out = out .. (s > 0 and " " or "") .. c .. "|cffeda55fc|r" end
      return out
    elseif how == "time" then
      local d, h, mi = floor(v / 86400), floor(math.mod(v, 86400) / 3600), floor(math.mod(v, 3600) / 60)
      if d > 0 then return d .. "d " .. h .. "h" end
      return h > 0 and (h .. "h " .. mi .. "m") or (mi .. "m")
    end
    if v >= 10000000 then return string.format("%.1fM", v / 1000000) end
    local s = tostring(v)
    local len = string.len(s)
    if len > 6 then return string.sub(s, 1, len - 6) .. "," .. string.sub(s, len - 5, len - 3) .. "," .. string.sub(s, len - 2) end
    if len > 3 then return string.sub(s, 1, len - 3) .. "," .. string.sub(s, len - 2) end
    return s
  end

  -- ------------------------------------------------------------------ the pages
  -- each one fills a list of rows: { label, value text, tip, dim } or { head = text }
  local rows
  local function Head(text) table.insert(rows, { head = text }) end
  local function Row(label, v, how, tip)
    local text = v
    if type(v) == "number" then text = ST.Num(v, how) end
    table.insert(rows, { label, text or "-", tip, not v or v == 0 })
  end
  local function Mine() return LB() and LB().Me and LB().Me() end
  -- a number OctoBoards counts, with this week's in the tooltip
  local function Board(label, key, how)
    local m = Mine()
    if not m then return Row(label, nil) end
    local week = m.week[key]
    Row(label, m.all[key] or 0, how, LB().BY[key] and LB().BY[key][5] ~= "set" and ("This week: " .. ST.Num(week or 0, how)) or nil)
  end
  local function Own(label, key, how, tip) Row(label, ST.Me().n[key] or 0, how, tip) end
  local function Size(t) local n = 0 for _ in pairs(t) do n = n + 1 end return n end
  -- the biggest names of a list, under a heading
  local function Top(title, t, max)
    local list = {}
    for k, v in pairs(t) do table.insert(list, { k, v }) end
    if table.getn(list) == 0 then return end
    table.sort(list, function(a, b) if a[2] ~= b[2] then return a[2] > b[2] end return a[1] < b[1] end)
    Head(title)
    for i = 1, math.min(max, table.getn(list)) do Row(list[i][1], list[i][2]) end
  end
  local function Standing(at) local n = 0 for _, s in pairs(ST.Me().rep) do if s == at then n = n + 1 end end return n end
  local function Played()
    local p = ST.Me().played
    return p and p + (ST.playedAt and Now() - ST.playedAt or 0)
  end
  local function Skills(kind, title)
    local list = {}
    for k, v in pairs(ST.Me().prof) do if v[3] == kind then table.insert(list, { k, v[1], v[2] }) end end
    if table.getn(list) == 0 then return end
    table.sort(list, function(a, b) if a[2] ~= b[2] then return a[2] > b[2] end return a[1] < b[1] end)
    Head(title)
    for _, s in ipairs(list) do Row(s[1], s[2] .. " |cff888888/ " .. s[3] .. "|r") end
  end
  local function Life() if GetPVPLifetimeStats then return GetPVPLifetimeStats() end end
  local function Bosses(label) local n = ST.Me().n Row(label, (n.raidboss or 0) + (n.dungboss or 0) + (n.worldboss or 0)) end
  local MOVED = "Everything that came in or went out, mail and trades too."

  ST.CATS = {
    { "summary", "Summary", function()
      Row("Time played", Played(), "time")
      Own("Gold earned", "earned", "money", MOVED)
      Board("Quests completed", "qd")
      Board("Creatures killed", "kl")
      Bosses("Bosses killed")
      Board("Deaths", "dt")
      Board("Damage done", "dm")
      Board("Healing done", "hl")
      Row("Honorable kills", (Life()) or 0)
      Own("Battlegrounds played", "bgs")
      Row("Dungeons visited", Size(ST.Me().dungeons))
      Row("Raids visited", Size(ST.Me().raids))
      Row("Exalted factions", Standing(8))
      if ST.mounts then Row("Mounts", ST.mounts) end
      Board("Flights taken", "fl")
      Board("Duels won", "dw")
    end },
    { "character", "Character", function()
      Row("Level", UnitLevel("player"))
      Row("Time played", Played(), "time")
      if ST.mounts then Row("Mounts", ST.mounts) end
      Head("Gold")
      Own("Earned", "earned", "money", MOVED)
      Own("Spent", "spent", "money", MOVED)
      Board("Looted", "gl", "money")
      Board("Most held", "mg", "money")
      Head("Reputation")
      for s = 8, 5, -1 do Row(rawget(_G, "FACTION_STANDING_LABEL" .. s) or ("Standing " .. s), Standing(s)) end
    end },
    { "combat", "Combat", function()
      Board("Damage done", "dm")
      Board("Biggest crit", "bc")
      Board("Interrupts", "it")
      Head("Healing")
      Board("Healing done", "hl")
      Board("Biggest heal", "bh")
      Board("Dispels", "dp")
      Board("Bandages used", "bd")
    end },
    { "kills", "Kills", function()
      Board("Creatures killed", "kl")
      Own("Elites killed", "elites")
      Bosses("Bosses killed")
      Row("Honorable kills", (Life()) or 0)
      Top("By type", ST.Me().types, 12)
    end },
    { "deaths", "Deaths", function()
      Board("Deaths", "dt")
      Own("To creatures", "bymob")
      Own("To players", "byplayer")
      Own("Falling", "fall")
      Own("Drowning", "drown")
      Own("Fire, lava and slime", "fire")
      Top("Killed you most", ST.Me().killers, 8)
    end },
    { "quests", "Quests", function()
      local m, n = Mine(), ST.Me().n
      Board("Quests completed", "qd")
      Row("This week", m and (m.week.qd or 0))
      Row("Today", n.qday == date("%Y-%m-%d") and n.qtoday or 0)
      Own("Most in one day", "qbest")
      local _, quests = GetNumQuestLogEntries()
      Row("In your quest log", quests or 0)
    end },
    { "instances", "Dungeons & Raids", function()
      Row("Dungeons visited", Size(ST.Me().dungeons))
      Own("Dungeon bosses killed", "dungboss")
      Row("Raids visited", Size(ST.Me().raids))
      Own("Raid bosses killed", "raidboss")
      Own("World bosses killed", "worldboss")
      Board("Epic items looted", "ep")
      Top("Bosses killed most", ST.Me().bosses, 25)
    end },
    { "skills", "Skills", function()
      Skills(1, "Professions")
      Skills(2, "Secondary skills")
      Skills(3, "Weapon skills")
      Head("Gathered")
      Board("Herbs", "hb")
      Board("Ore", "or")
      Board("Fish", "fi")
    end },
    { "travel", "Travel", function()
      Board("Flights taken", "fl")
      Board("Hearthstones used", "hs")
      Row("Zones visited", Size(ST.Me().zones))
      Board("Jumps", "jp")
      Board("Hard falls", "fa")
    end },
    { "social", "Social", function()
      Own("Groups joined", "groups")
      Board("Whispers sent", "ws")
      Board("Emotes", "em")
      Board("Time away", "af", "time")
    end },
    { "pvp", "PvP", function()
      local hk, dk, best = Life()
      Row("Honorable kills", hk or 0)
      Row("Dishonorable kills", dk or 0)
      local rank = best and best > 0 and GetPVPRankInfo and GetPVPRankInfo(best)
      Row("Highest rank", rank or nil)
      Head("Battlegrounds")
      local n = ST.Me().n
      Own("Played", "bgs")
      Own("Won", "bgwon")
      Row("Win rate", (n.bgs or 0) > 0 and floor((n.bgwon or 0) / n.bgs * 100 + .5) .. "%" or nil)
      for map, c in pairs(ST.Me().bg) do Row(map, c) end
      Head("Duels")
      Board("Won", "dw")
      Board("Lost", "dl")
    end },
  }
  function ST.Rows(key)
    rows = {}
    for _, c in ipairs(ST.CATS) do if c[1] == key then c[3]() end end
    return rows
  end

  -- ------------------------------------------------------------------ the page itself
  -- (sizes are fixed numbers: the character window is 384 x 512, its panel 344 x 430)
  local W, H, SIDE, GAP, LINE, SHOWN = 328, 366, 104, 10, 18, 17
  local function Font(parent, size, justify)
    local fs = parent:CreateFontString(nil, "OVERLAY")
    fs:SetFont(pfUI.font_default, size, "OUTLINE")
    fs:SetJustifyH(justify or "LEFT")
    return fs
  end
  local function Fill(parent, layer, r, g, b, a)
    local t = parent:CreateTexture(nil, layer)
    t:SetTexture(FLAT)
    t:SetVertexColor(r, g, b, a)
    return t
  end
  local function Accent()
    if GetAccentColor then return GetAccentColor() end
    return .2, .7, 1
  end

  function ST.Build()
    if ST.page then return ST.page end
    local p = CreateFrame("Frame", "pfStatsPage", CharacterFrame)
    ST.page = p
    p:SetPoint("TOPLEFT", CharacterFrame, "TOPLEFT", 18, -66)
    p:SetWidth(W)
    p:SetHeight(H)
    p:SetFrameLevel((CharacterFrame:GetFrameLevel() or 1) + 3)
    p:Hide()
    p.cat, p.at = "summary", 0

    -- categories
    p.cats = {}
    for i, c in ipairs(ST.CATS) do
      local key = c[1]
      local b = CreateFrame("Button", nil, p)
      b:SetWidth(SIDE)
      b:SetHeight(22)
      b:SetPoint("TOPLEFT", p, "TOPLEFT", 0, -(i - 1) * 24)
      b.key = key
      b.bg = Fill(b, "BACKGROUND", 1, 1, 1, .04)
      b.bg:SetAllPoints(b)
      b.bar = Fill(b, "ARTWORK", 1, 1, 1, 1)
      b.bar:SetPoint("TOPLEFT", b, "TOPLEFT", 0, 0)
      b.bar:SetWidth(2)
      b.bar:SetHeight(22)
      b.text = Font(b, 12)
      b.text:SetPoint("LEFT", b, "LEFT", 8, 0)
      b.text:SetText(c[2])
      b:SetScript("OnClick", function()
        p.cat, p.at = key, 0
        ST.Paint()
      end)
      b:SetScript("OnEnter", function() this.over = true ST.PaintCats() end)
      b:SetScript("OnLeave", function() this.over = nil ST.PaintCats() end)
      p.cats[i] = b
    end

    -- the numbers
    local r = CreateFrame("Frame", nil, p)
    p.list = r
    local lw = W - SIDE - GAP
    r:SetPoint("TOPLEFT", p, "TOPLEFT", SIDE + GAP, 0)
    r:SetWidth(lw)
    r:SetHeight(H)
    r.title = Font(r, 14)
    r.title:SetPoint("TOPLEFT", r, "TOPLEFT", 6, -3)
    r.rule = Fill(r, "ARTWORK", 1, 1, 1, .5)
    r.rule:SetPoint("TOPLEFT", r, "TOPLEFT", 0, -22)
    r.rule:SetWidth(lw - 8)
    r.rule:SetHeight(1)
    r.rows = {}
    for i = 1, SHOWN do
      local b = CreateFrame("Frame", nil, r)
      b:SetPoint("TOPLEFT", r, "TOPLEFT", 0, -26 - (i - 1) * LINE)
      b:SetWidth(lw - 8)
      b:SetHeight(LINE)
      b.line = Fill(b, "BACKGROUND", 1, 1, 1, .06)
      b.line:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 0, 0)
      b.line:SetWidth(lw - 8)
      b.line:SetHeight(1)
      b.head = Fill(b, "BACKGROUND", 1, 1, 1, .1)
      b.head:SetAllPoints(b)
      b.value = Font(b, 12, "RIGHT")
      b.value:SetPoint("RIGHT", b, "RIGHT", -6, 0)
      b.label = Font(b, 12)
      b.label:SetPoint("LEFT", b, "LEFT", 6, 0)
      b:SetScript("OnEnter", function()
        if not this.tip then return end
        GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
        GameTooltip:SetText(this.name or "", 1, 1, 1)
        GameTooltip:AddLine(this.tip, .8, .8, .8, 1)
        GameTooltip:Show()
      end)
      b:SetScript("OnLeave", function() GameTooltip:Hide() end)
      r.rows[i] = b
    end
    -- where you are in a long list
    r.track = Fill(r, "BACKGROUND", 1, 1, 1, .06)
    r.track:SetPoint("TOPRIGHT", r, "TOPRIGHT", 0, -26)
    r.track:SetWidth(2)
    r.track:SetHeight(SHOWN * LINE)
    r.thumb = Fill(r, "ARTWORK", 1, 1, 1, .8)
    r.thumb:SetWidth(2)
    r.foot = Font(p, 10)
    r.foot:SetPoint("BOTTOMLEFT", r, "BOTTOMLEFT", 6, 4)
    r.foot:SetTextColor(.5, .5, .53)

    p:EnableMouseWheel(true)
    p:SetScript("OnMouseWheel", function()
      p.at = p.at - (arg1 or 0) * 3
      ST.Paint()
    end)
    p:SetScript("OnShow", function() ST.Read() ST.Paint() end)
    p:SetScript("OnHide", function() GameTooltip:Hide() end)
    p.next = 0
    p:SetScript("OnUpdate", function()
      if Now() < this.next then return end
      this.next = Now() + 1
      ST.Paint()
    end)
    return p
  end

  function ST.PaintCats()
    local r, g, b = Accent()
    for _, c in ipairs(ST.page.cats) do
      local on = c.key == ST.page.cat
      if on then c.bar:Show() else c.bar:Hide() end
      c.bar:SetVertexColor(r, g, b, 1)
      c.bg:SetVertexColor(1, 1, 1, on and .12 or c.over and .09 or .04)
      if on or c.over then c.text:SetTextColor(1, 1, 1) else c.text:SetTextColor(.72, .72, .75) end
    end
  end
  function ST.Paint()
    local p = ST.page
    if not p then return end
    ST.PaintCats()
    local r, g, b = Accent()
    local l = p.list
    for _, c in ipairs(ST.CATS) do if c[1] == p.cat then l.title:SetText(c[2]) end end
    l.rule:SetVertexColor(r, g, b, .6)
    local list = ST.Rows(p.cat)
    local n = table.getn(list)
    p.at = math.max(0, math.min(p.at, n - SHOWN))
    for i = 1, SHOWN do
      local f, d = l.rows[i], list[p.at + i]
      if not d then
        f:Hide()
      else
        f:Show()
        f.name, f.tip = d[1], d[3]
        f:EnableMouse(d[3] and true or false)
        if d.head then
          f.head:SetVertexColor(r, g, b, .16)
          f.head:Show() f.line:Hide()
          f.label:SetText(d.head)
          f.label:SetTextColor(r, g, b)
          f.value:SetText("")
        else
          f.head:Hide() f.line:Show()
          f.label:SetText(d[1])
          f.label:SetTextColor(.82, .82, .85)
          f.value:SetText(d[2])
          if d[4] then f.value:SetTextColor(.45, .45, .48) else f.value:SetTextColor(1, 1, 1) end
        end
      end
    end
    if n > SHOWN then
      local h = SHOWN * LINE
      l.thumb:SetHeight(floor(h * SHOWN / n))
      l.thumb:ClearAllPoints()
      l.thumb:SetPoint("TOPRIGHT", l, "TOPRIGHT", 0, -26 - floor(h * p.at / n))
      l.thumb:SetVertexColor(r, g, b, .8)
      l.thumb:Show() l.track:Show()
    else
      l.thumb:Hide() l.track:Hide()
    end
    l.foot:SetText(LB() and (ST.Me().old and "Counted by UpsiUI" or "Counted since " .. date("%d %b %Y", ST.Me().since)) or "Some counts need the UpsiUI module \"octoboards\"")
  end

  -- ------------------------------------------------------------------ the tab
  -- six tabs and a pet can be wider than the window: all give up a little of their side space then
  function ST.FitTabs()
    if not ST.tab then return end
    local rawborder, border = GetBorderSize()
    local gap, sum, n, last = border * 2 + 1, 0, 0, nil
    for i = 1, ST.id do
      local t = _G["CharacterFrameTab" .. i]
      if t and t:IsShown() then
        sum, n = sum + (t:GetTextWidth() or 0), n + 1
        if t ~= ST.tab then last = t end
      end
    end
    if n == 0 then return end
    local pad = math.min(20, (340 - (n - 1) * gap - sum) / n)
    if pad < 6 then pad = 6 end
    for i = 1, ST.id do
      local t = _G["CharacterFrameTab" .. i]
      if t and t:IsShown() then t:SetWidth(floor((t:GetTextWidth() or 0) + pad)) end
    end
    if last then
      ST.tab:ClearAllPoints()
      ST.tab:SetPoint("LEFT", last, "RIGHT", gap, 0)
    end
  end
  local fit = CreateFrame("Frame")
  fit:Hide()
  fit:SetScript("OnUpdate", function() this:Hide() ST.FitTabs() end)

  function ST.Attach()
    local cf = _G.CharacterFrame
    if not cf then return end
    -- OctoWoW has its own Stats tab since its patch of 15 Dec 2026 (skins\blizzard\character.lua dresses it): one is
    -- enough, and the realm counts better than we can. Nothing is counted here then.
    if rawget(_G, "OctoStatisticsFrame") then
      ST.game = true
      ev:UnregisterAllEvents()
      return
    end
    if not ST.On() then
      if ST.tab and ST.tab:IsShown() then
        if ST.page:IsVisible() then ToggleCharacter("PaperDollFrame") end
        ST.tab:Hide()
        fit:Show()
      end
      return
    end
    if ST.tab then ST.tab:Show() fit:Show() return end
    local id = (cf.numTabs or 5) + 1
    for i = 1, 12 do
      local t = rawget(_G, "CharacterFrameTab" .. i)
      if t and t.GetText and t:GetText() == "Stats" then ST.other = true return end
      if t and i >= id then id = i + 1 end
    end
    ST.id = id
    ST.Build():SetID(id)
    table.insert(_G.CHARACTERFRAME_SUBFRAMES, "pfStatsPage")
    local tab = CreateFrame("Button", "CharacterFrameTab" .. id, cf, "CharacterFrameTabButtonTemplate")
    ST.tab = tab
    tab:SetID(id)
    tab:SetText("Stats")
    tab:SetScript("OnClick", function()
      ToggleCharacter("pfStatsPage")
      PlaySound("igCharacterInfoTab")
    end)
    tab:SetScript("OnEnter", nil)
    tab:SetScript("OnLeave", nil)
    SkinTab(tab)
    PanelTemplates_SetNumTabs(cf, id)
    if cf.selectedTab then PanelTemplates_UpdateTabs(cf) end
    HookScript(cf, "OnShow", function() fit:Show() end)
    if rawget(_G, "PetTab_Update") then hooksecurefunc("PetTab_Update", function() fit:Show() end) end
    fit:Show()
  end

  _G.SLASH_PFSTATS1 = "/pfstats"
  _G.SlashCmdList.PFSTATS = function()
    if ST.game then ToggleCharacter("OctoStatisticsFrame") return end
    if ST.tab and ST.tab:IsShown() then ToggleCharacter("pfStatsPage") return end
    if ST.other then
      DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r: another addon already has a Stats tab in your character window.")
    else
      DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r: the Stats tab is off. Switch it on in Quality of Life > Honor, \"Stats tab\".")
    end
  end
end)
