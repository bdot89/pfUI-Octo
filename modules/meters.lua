if UpsiUI_Skip then return end pfUI:RegisterModule("meters", "vanilla", function ()
  -- pfUI Octo meters: who did what in a fight, Details!/Recount style.
  --
  -- The data comes from the combat log messages, matched against the
  -- client's own GlobalStrings templates (so it works in every language).
  -- The template matching (sanitize / captures / cfind) is ShaguDPS's, by
  -- Shagu, pfUI's author. Recorded per player (pets merged into the owner):
  -- damage done and taken, effective healing and overhealing, every spell
  -- with hits / crits / misses / max / min, interrupts (who, what, with
  -- what), dispels (what was removed, from whom), deaths with the last
  -- hits and heals, every cast, avoidance. Fights are segments: the running
  -- one, the last C.meters.history ones and "overall".
  -- Design and data sources: docs/meters-spec.md. The window is
  -- meters-window.lua, threat is meters-threat.lua.
  if C.meters.enable ~= "1" then _G.pfUI_meterDB = nil return end

  local M = {}
  pfUI.meters = M
  M.callbacks = {}

  local floor, min, max = math.floor, math.min, math.max
  local player = UnitName("player")
  local MELEE = "Melee" -- (kept in English in the data, translated when drawn)

  -- ---------------------------------------------------------------- templates

  -- template -> pattern for string.find (escape magic characters, drop
  -- capture indexes like %1$s, %s -> (.+), %d -> (%d+), anchored)
  local sanitize_cache = {}
  local function sanitize(pattern)
    if not sanitize_cache[pattern] then
      local ret = pattern
      ret = gsub(ret, "([%+%-%*%(%)%?%[%]%^%.])", "%%%1")
      ret = gsub(ret, "%d%$", "")
      ret = gsub(ret, "(%%%a)", "%(%1+%)")
      ret = gsub(ret, "%%s%+", ".+")
      ret = gsub(ret, "%(.%+%)%(%%d%+%)", "%(.-%)%(%%d%+%)")
      sanitize_cache[pattern] = "^" .. ret .. "$"
    end
    return sanitize_cache[pattern]
  end

  -- the order of %1$s style captures in a template
  local capture_cache = {}
  local function captures(pat)
    local r = capture_cache
    if not r[pat] then
      r[pat] = { nil, nil, nil, nil, nil }
      for a, b, c, d, e in string.gfind(gsub(pat, "%((.+)%)", "%1"), gsub(pat, "%d%$", "%%(.-)$")) do
        r[pat][1], r[pat][2], r[pat][3], r[pat][4], r[pat][5] = tonumber(a), tonumber(b), tonumber(c), tonumber(d), tonumber(e)
      end
    end
    return r[pat][1], r[pat][2], r[pat][3], r[pat][4], r[pat][5]
  end

  -- string.find aware of up to 5 capture indexes
  local ra, rb, rc, rd, re, ca, cb, cc, cd, ce, match, num, va, vb, vc, vd, ve
  local Needle = pfUI.api.PatternNeedle
  local function cfind(str, pat, sure)
    -- (4 Dec 2026) the template's fixed text missing from the line: no match, without running the pattern
    -- (sure: M.Read has looked for it already)
    local needle = not sure and Needle and Needle(pat)
    if needle and not string.find(str, needle, 1, true) then return nil end
    ca, cb, cc, cd, ce = captures(pat)
    match, num, va, vb, vc, vd, ve = string.find(str, sanitize(pat))
    ra = ce == 1 and ve or cd == 1 and vd or cc == 1 and vc or cb == 1 and vb or va
    rb = ce == 2 and ve or cd == 2 and vd or cc == 2 and vc or ca == 2 and va or vb
    rc = ce == 3 and ve or cd == 3 and vd or ca == 3 and va or cb == 3 and vb or vc
    rd = ce == 4 and ve or ca == 4 and va or cc == 4 and vc or cb == 4 and vb or vd
    re = ca == 5 and va or cd == 5 and vd or cc == 5 and vc or cb == 5 and vb or ve
    return match, ra, rb, rc, rd, re
  end
  M.cfind = cfind

  -- Each spec: global string name, kind, the roles of its captures in
  -- order, and fixed values. src/tgt "self" = the player.
  --   kinds: dmg heal miss interrupt cast start dispel death
  local SPECS = {
    -- interrupts first: they also come in the spell damage events
    { "SPELLINTERRUPTSELFOTHER", "interrupt", "tgt spl", src = "self" },
    { "SPELLINTERRUPTOTHERSELF", "interrupt", "src spl", tgt = "self" },
    { "SPELLINTERRUPTOTHEROTHER", "interrupt", "src tgt spl" },

    -- deaths
    { "UNITDIESSELF", "death", "", tgt = "self" },
    { "PARTYKILLOTHER", "death", "tgt src" },
    { "SELFKILLOTHER", "death", "tgt", src = "self" },
    { "UNITDIESOTHER", "death", "tgt" },

    -- dispels: "X's Y is removed." (credited to the last dispel cast on X)
    { "AURADISPELSELF", "dispel", "aura", tgt = "self" },
    { "AURADISPELOTHER", "dispel", "tgt aura" },

    -- melee
    { "COMBATHITCRITSCHOOLSELFOTHER", "dmg", "tgt amt sch", src = "self", spl = MELEE, crit = true },
    { "COMBATHITSCHOOLSELFOTHER", "dmg", "tgt amt sch", src = "self", spl = MELEE },
    { "COMBATHITCRITSELFOTHER", "dmg", "tgt amt", src = "self", spl = MELEE, crit = true },
    { "COMBATHITSELFOTHER", "dmg", "tgt amt", src = "self", spl = MELEE },
    { "COMBATHITCRITSCHOOLOTHERSELF", "dmg", "src amt sch", tgt = "self", spl = MELEE, crit = true },
    { "COMBATHITSCHOOLOTHERSELF", "dmg", "src amt sch", tgt = "self", spl = MELEE },
    { "COMBATHITCRITOTHERSELF", "dmg", "src amt", tgt = "self", spl = MELEE, crit = true },
    { "COMBATHITOTHERSELF", "dmg", "src amt", tgt = "self", spl = MELEE },
    { "COMBATHITCRITSCHOOLOTHEROTHER", "dmg", "src tgt amt sch", spl = MELEE, crit = true },
    { "COMBATHITSCHOOLOTHEROTHER", "dmg", "src tgt amt sch", spl = MELEE },
    { "COMBATHITCRITOTHEROTHER", "dmg", "src tgt amt", spl = MELEE, crit = true },
    { "COMBATHITOTHEROTHER", "dmg", "src tgt amt", spl = MELEE },

    -- spells
    { "SPELLLOGCRITSCHOOLSELFSELF", "dmg", "spl amt sch", src = "self", tgt = "self", crit = true },
    { "SPELLLOGSCHOOLSELFSELF", "dmg", "spl amt sch", src = "self", tgt = "self" },
    { "SPELLLOGCRITSELFSELF", "dmg", "spl amt", src = "self", tgt = "self", crit = true },
    { "SPELLLOGSELFSELF", "dmg", "spl amt", src = "self", tgt = "self" },
    { "SPELLLOGCRITSCHOOLSELFOTHER", "dmg", "spl tgt amt sch", src = "self", crit = true },
    { "SPELLLOGSCHOOLSELFOTHER", "dmg", "spl tgt amt sch", src = "self" },
    { "SPELLLOGCRITSELFOTHER", "dmg", "spl tgt amt", src = "self", crit = true },
    { "SPELLLOGSELFOTHER", "dmg", "spl tgt amt", src = "self" },
    { "SPELLLOGCRITSCHOOLOTHERSELF", "dmg", "src spl amt sch", tgt = "self", crit = true },
    { "SPELLLOGSCHOOLOTHERSELF", "dmg", "src spl amt sch", tgt = "self" },
    { "SPELLLOGCRITOTHERSELF", "dmg", "src spl amt", tgt = "self", crit = true },
    { "SPELLLOGOTHERSELF", "dmg", "src spl amt", tgt = "self" },
    { "SPELLLOGCRITSCHOOLOTHEROTHER", "dmg", "src spl tgt amt sch", crit = true },
    { "SPELLLOGSCHOOLOTHEROTHER", "dmg", "src spl tgt amt sch" },
    { "SPELLLOGCRITOTHEROTHER", "dmg", "src spl tgt amt", crit = true },
    { "SPELLLOGOTHEROTHER", "dmg", "src spl tgt amt" },

    -- damage over time
    { "PERIODICAURADAMAGESELFSELF", "dmg", "amt sch spl", src = "self", tgt = "self", dot = true },
    { "PERIODICAURADAMAGESELFOTHER", "dmg", "tgt amt sch spl", src = "self", dot = true },
    { "PERIODICAURADAMAGEOTHERSELF", "dmg", "amt sch src spl", tgt = "self", dot = true },
    { "PERIODICAURADAMAGEOTHEROTHER", "dmg", "tgt amt sch src spl", dot = true },

    -- damage shields (Thorns, Retribution Aura, Fire Shield...)
    { "DAMAGESHIELDSELFOTHER", "dmg", "amt sch tgt", src = "self", spl = "Damage Shield" },
    { "DAMAGESHIELDOTHERSELF", "dmg", "src amt sch", tgt = "self", spl = "Damage Shield" },
    { "DAMAGESHIELDOTHEROTHER", "dmg", "src amt sch tgt", spl = "Damage Shield" },

    -- heals
    { "HEALEDCRITSELFSELF", "heal", "spl amt", src = "self", tgt = "self", crit = true },
    { "HEALEDSELFSELF", "heal", "spl amt", src = "self", tgt = "self" },
    { "HEALEDCRITSELFOTHER", "heal", "spl tgt amt", src = "self", crit = true },
    { "HEALEDSELFOTHER", "heal", "spl tgt amt", src = "self" },
    { "HEALEDCRITOTHERSELF", "heal", "src spl amt", tgt = "self", crit = true },
    { "HEALEDOTHERSELF", "heal", "src spl amt", tgt = "self" },
    { "HEALEDCRITOTHEROTHER", "heal", "src spl tgt amt", crit = true },
    { "HEALEDOTHEROTHER", "heal", "src spl tgt amt" },
    { "PERIODICAURAHEALSELFSELF", "heal", "amt spl", src = "self", tgt = "self", dot = true },
    { "PERIODICAURAHEALSELFOTHER", "heal", "tgt amt spl", src = "self", dot = true },
    { "PERIODICAURAHEALOTHERSELF", "heal", "amt src spl", tgt = "self", dot = true },
    { "PERIODICAURAHEALOTHEROTHER", "heal", "tgt amt src spl", dot = true },

    -- resources gained (octo, phase 2): "You gain 25 Rage from Bloodrage." -
    -- credited to who gains it; the spell (and caster when told) is the source
    { "POWERGAINOTHEROTHER", "power", "tgt amt pow src spl" },
    { "POWERGAINOTHERSELF", "power", "amt pow src spl", tgt = "self" },
    { "POWERGAINSELFOTHER", "power", "tgt amt pow spl" },
    { "POWERGAINSELFSELF", "power", "amt pow spl", src = "self", tgt = "self" },

    -- auras gained and lost (buff / debuff uptime, cooldowns used)
    { "AURAAPPLICATIONADDEDOTHERHELPFUL", "aura", "tgt aura amt", up = true },
    { "AURAAPPLICATIONADDEDSELFHELPFUL", "aura", "aura amt", tgt = "self", up = true },
    { "AURAAPPLICATIONADDEDOTHERHARMFUL", "aura", "tgt aura amt", up = true, harm = true },
    { "AURAAPPLICATIONADDEDSELFHARMFUL", "aura", "aura amt", tgt = "self", up = true, harm = true },
    { "AURAADDEDOTHERHELPFUL", "aura", "tgt aura", up = true },
    { "AURAADDEDSELFHELPFUL", "aura", "aura", tgt = "self", up = true },
    { "AURAADDEDOTHERHARMFUL", "aura", "tgt aura", up = true, harm = true },
    { "AURAADDEDSELFHARMFUL", "aura", "aura", tgt = "self", up = true, harm = true },
    { "AURAREMOVEDOTHER", "aura", "aura tgt" },
    { "AURAREMOVEDSELF", "aura", "aura", tgt = "self" },

    -- melee misses and avoidance
    { "MISSEDSELFOTHER", "miss", "tgt", src = "self", spl = MELEE, how = "miss" },
    { "MISSEDOTHERSELF", "miss", "src", tgt = "self", spl = MELEE, how = "miss" },
    { "MISSEDOTHEROTHER", "miss", "src tgt", spl = MELEE, how = "miss" },
  }

  -- melee avoidance: VS<HOW><SELF|OTHER><SELF|OTHER>
  for _, how in pairs({ "DODGE", "PARRY", "BLOCK", "EVADE", "IMMUNE", "ABSORB", "RESIST" }) do
    local h = strlower(how)
    table.insert(SPECS, { "VS" .. how .. "SELFOTHER", "miss", "tgt", src = "self", spl = MELEE, how = h })
    table.insert(SPECS, { "VS" .. how .. "OTHERSELF", "miss", "src", tgt = "self", spl = MELEE, how = h })
    table.insert(SPECS, { "VS" .. how .. "OTHEROTHER", "miss", "src tgt", spl = MELEE, how = h })
  end

  -- spell misses: SPELL<HOW>SELFOTHER "Your %s ... %s." etc.
  local SPELLHOW = { MISS = "miss", DODGED = "dodge", PARRIED = "parry", BLOCKED = "block", EVADED = "evade",
                     RESIST = "resist", LOGABSORB = "absorb", REFLECT = "reflect", IMMUNE = "immune" }
  for name, h in pairs(SPELLHOW) do
    table.insert(SPECS, { "SPELL" .. name .. "SELFOTHER", "miss", "spl tgt", src = "self", how = h })
    table.insert(SPECS, { "SPELL" .. name .. "OTHERSELF", "miss", "src spl", tgt = "self", how = h })
    table.insert(SPECS, { "SPELL" .. name .. "OTHEROTHER", "miss", "src spl tgt", how = h })
  end

  -- casts (targeted forms first: "You cast X." would also match "You cast X on Y.")
  for _, spec in pairs({
    { "SPELLCASTGOSELFTARGETTED", "cast", "spl tgt", src = "self" },
    { "SPELLPERFORMGOSELFTARGETTED", "cast", "spl tgt", src = "self" },
    { "SPELLCASTGOOTHERTARGETTED", "cast", "src spl tgt" },
    { "SPELLPERFORMGOOTHERTARGETTED", "cast", "src spl tgt" },
    { "SPELLCASTGOSELF", "cast", "spl", src = "self" },
    { "SPELLPERFORMGOSELF", "cast", "spl", src = "self" },
    { "SPELLCASTGOOTHER", "cast", "src spl" },
    { "SPELLPERFORMGOOTHER", "cast", "src spl" },
    { "SPELLCASTOTHERSTART", "start", "src spl" },
    { "SPELLPERFORMOTHERSTART", "start", "src spl" },
    { "SPELLPERFORMSELFSTART", "start", "spl", src = "self" },
  }) do table.insert(SPECS, spec) end

  -- keep the specs whose template this client has, split their roles
  local ACTIVE = {}
  for i, spec in ipairs(SPECS) do
    local template = _G[spec[1]]
    if type(template) == "string" then
      spec.template = template
      spec.roles = {}
      for role in string.gfind(spec[3], "%a+") do table.insert(spec.roles, role) end
      -- fixed text: "Your %s hits %s for %d %s damage." must be tried before
      -- "%s hits %s for %d %s damage." (which would read "Your Fireball" as a name)
      spec.fixed = string.len((gsub(gsub(template, "%%%d%$[sd]", ""), "%%[sd]", "")))
      spec.index = i
      sanitize(template)
      table.insert(ACTIVE, spec)
    end
  end
  table.sort(ACTIVE, function(a, b)
    if a.fixed ~= b.fixed then return a.fixed > b.fixed end
    return a.index < b.index
  end)
  M.specs = ACTIVE

  -- the kinds tried for each combat log event (by its name)
  local function KindsFor(event)
    if strfind(event, "DEATH") then return { death = true } end
    if strfind(event, "_HITS") then return { dmg = true } end
    if strfind(event, "_MISSES") then return { miss = true } end
    if strfind(event, "DAMAGESHIELDS") then return { dmg = true, miss = true } end
    if strfind(event, "AURA_GONE") or strfind(event, "BREAK_AURA") then return { dispel = true, aura = true } end
    if strfind(event, "PERIODIC") then return { dmg = true, heal = true, power = true, aura = true } end
    if strfind(event, "_BUFF") then return { heal = true, cast = true, start = true, power = true, aura = true } end
    if strfind(event, "_DAMAGE") then return { interrupt = true, dmg = true, miss = true, cast = true, start = true, power = true, aura = true } end
    return { dmg = true, heal = true, miss = true, interrupt = true, cast = true, start = true, dispel = true, death = true,
             power = true, aura = true }
  end
  M.KindsFor = KindsFor
  -- (25 Nov 2026, code review: without ClassicAPI every combat log line made two new tables and walked all ~120
  -- templates) the templates an event can match, worked out once per event: ACTIVE's order (longest fixed text
  -- first) kept, the kinds KindsFor gives that event only. Same results, far fewer tries and no garbage.
  local SPECSBY, SPECSOF = {}, {}
  -- (24 Dec 2026, "1000 adds": 7000 lines a second, up to 48 searches each) pieces that share some letters ("hits" and
  -- " hits you") are only looked for in a line that has those letters: the same answers with about a third of the searches
  local function Group(list)
    local rest, groups, bits, bit = {}, {}, {}, 1
    for i = 1, list.nn do rest[i], bits[i], bit = true, bit, bit + bit end
    for round = 1, 8 do
      local count, best, most = {}, nil, 3
      for i in pairs(rest) do
        local s, mine = list.needles[i], {}
        for len = 3, 5 do
          for at = 1, string.len(s) - len + 1 do
            local piece = string.sub(s, at, at + len - 1)
            if not mine[piece] then
              mine[piece] = true
              local c = (count[piece] or 0) + 1
              count[piece] = c
              if c > most or c == most and best and (string.len(piece) > string.len(best) or string.len(piece) == string.len(best) and piece < best) then best, most = piece, c end
            end
          end
        end
      end
      if not best then break end
      local g = { piece = best, n = 0 }
      for i = 1, list.nn do
        if rest[i] and strfind(list.needles[i], best, 1, true) then
          g.n = g.n + 1
          g[g.n] = i
          rest[i] = nil
        end
      end
      table.insert(groups, g)
    end
    local g = { n = 0 }
    for i = 1, list.nn do if rest[i] then g.n = g.n + 1 g[g.n] = i end end
    table.insert(groups, g)
    list.groups, list.ng, list.bits = groups, table.getn(groups), bits
  end
  local function SpecsFor(event)
    local list = SPECSBY[event]
    if list then return list end
    local kinds = KindsFor(event)
    -- (events that can hold the same kinds share one list)
    local key = ""
    for _, k in ipairs({ "dmg", "heal", "miss", "interrupt", "cast", "start", "dispel", "death", "power", "aura" }) do
      if kinds[k] then key = key .. k .. " " end
    end
    if SPECSOF[key] then
      SPECSBY[event] = SPECSOF[key]
      return SPECSOF[key]
    end
    list = { n = 0 }
    for _, spec in ipairs(ACTIVE) do
      if kinds[spec[2]] then
        list.n = list.n + 1
        list[list.n] = spec
      end
    end
    -- (22 Dec 2026, "combat needs to be super smooth": ~40 searches for every line of a raid's combat log) the fixed
    -- pieces these templates share ("hits", " suffers "...), each once: which of them a line holds says which few
    -- templates can match it (Candidates), and that answer is kept
    list.needles, list.nn, list.by = {}, 0, {}
    local seen = {}
    for i = 1, list.n do
      local needle = Needle and Needle(list[i].template)
      if needle and not seen[needle] and list.nn < 48 then
        list.nn = list.nn + 1
        list.needles[list.nn] = needle
        seen[needle] = true
      end
      list[i].needle = needle or false
    end
    list.known = seen
    Group(list)
    SPECSBY[event], SPECSOF[key] = list, list
    return list
  end
  M.SpecsFor = SpecsFor
  M.GroupSearches = function(list) local n = list.ng - 1 + list.groups[list.ng].n return n, list.nn end
  local function Candidates(list, msg)
    local sig, needles, bits, groups = 0, list.needles, list.bits, list.groups
    for k = 1, list.ng do
      local g = groups[k]
      if not g.piece or strfind(msg, g.piece, 1, true) then
        for j = 1, g.n do
          local i = g[j]
          if strfind(msg, needles[i], 1, true) then sig = sig + bits[i] end
        end
      end
    end
    local c = list.by[sig]
    if c then return c end
    local has = {}
    for i = 1, list.nn do if strfind(msg, needles[i], 1, true) then has[needles[i]] = true end end
    c = { n = 0 }
    for i = 1, list.n do
      local needle = list[i].needle
      if not needle or has[needle] or not list.known[needle] then
        c.n = c.n + 1
        c[c.n] = list[i]
      end
    end
    list.by[sig] = c
    return c
  end

  local EVENTS = {
    "CHAT_MSG_COMBAT_SELF_HITS", "CHAT_MSG_COMBAT_SELF_MISSES",
    "CHAT_MSG_COMBAT_PARTY_HITS", "CHAT_MSG_COMBAT_PARTY_MISSES",
    "CHAT_MSG_COMBAT_FRIENDLYPLAYER_HITS", "CHAT_MSG_COMBAT_FRIENDLYPLAYER_MISSES",
    "CHAT_MSG_COMBAT_HOSTILEPLAYER_HITS", "CHAT_MSG_COMBAT_HOSTILEPLAYER_MISSES",
    "CHAT_MSG_COMBAT_PET_HITS", "CHAT_MSG_COMBAT_PET_MISSES",
    "CHAT_MSG_COMBAT_CREATURE_VS_SELF_HITS", "CHAT_MSG_COMBAT_CREATURE_VS_SELF_MISSES",
    "CHAT_MSG_COMBAT_CREATURE_VS_PARTY_HITS", "CHAT_MSG_COMBAT_CREATURE_VS_PARTY_MISSES",
    "CHAT_MSG_COMBAT_CREATURE_VS_CREATURE_HITS", "CHAT_MSG_COMBAT_CREATURE_VS_CREATURE_MISSES",
    "CHAT_MSG_SPELL_SELF_DAMAGE", "CHAT_MSG_SPELL_SELF_BUFF",
    "CHAT_MSG_SPELL_PARTY_DAMAGE", "CHAT_MSG_SPELL_PARTY_BUFF",
    "CHAT_MSG_SPELL_FRIENDLYPLAYER_DAMAGE", "CHAT_MSG_SPELL_FRIENDLYPLAYER_BUFF",
    "CHAT_MSG_SPELL_HOSTILEPLAYER_DAMAGE", "CHAT_MSG_SPELL_HOSTILEPLAYER_BUFF",
    "CHAT_MSG_SPELL_PET_DAMAGE", "CHAT_MSG_SPELL_PET_BUFF",
    "CHAT_MSG_SPELL_CREATURE_VS_SELF_DAMAGE", "CHAT_MSG_SPELL_CREATURE_VS_PARTY_DAMAGE",
    "CHAT_MSG_SPELL_CREATURE_VS_CREATURE_DAMAGE",
    "CHAT_MSG_SPELL_DAMAGESHIELDS_ON_SELF", "CHAT_MSG_SPELL_DAMAGESHIELDS_ON_OTHERS",
    "CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE", "CHAT_MSG_SPELL_PERIODIC_SELF_BUFFS",
    "CHAT_MSG_SPELL_PERIODIC_PARTY_DAMAGE", "CHAT_MSG_SPELL_PERIODIC_PARTY_BUFFS",
    "CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_DAMAGE", "CHAT_MSG_SPELL_PERIODIC_FRIENDLYPLAYER_BUFFS",
    "CHAT_MSG_SPELL_PERIODIC_HOSTILEPLAYER_DAMAGE", "CHAT_MSG_SPELL_PERIODIC_HOSTILEPLAYER_BUFFS",
    "CHAT_MSG_SPELL_PERIODIC_CREATURE_DAMAGE",
    "CHAT_MSG_SPELL_BREAK_AURA", "CHAT_MSG_SPELL_AURA_GONE_OTHER", "CHAT_MSG_SPELL_AURA_GONE_SELF",
    "CHAT_MSG_SPELL_AURA_GONE_PARTY", "CHAT_MSG_SPELL_PERIODIC_CREATURE_BUFFS",
    "CHAT_MSG_COMBAT_FRIENDLY_DEATH", "CHAT_MSG_COMBAT_HOSTILE_DEATH",
  }

  -- trailers: " (12 absorbed)", " (8 resisted)", " (30 blocked)", " (glancing)", " (crushing)"
  local TRAILERS = {}
  for _, name in pairs({ "ABSORB_TRAILER", "RESIST_TRAILER", "BLOCK_TRAILER", "VULNERABLE_TRAILER" }) do
    if type(_G[name]) == "string" then
      local p = sanitize(_G[name])
      table.insert(TRAILERS, string.sub(p, 2, -2) .. "$")
    end
  end
  local GLANCING = type(GLANCING_TRAILER) == "string" and GLANCING_TRAILER or " (glancing)"
  local CRUSHING = type(CRUSHING_TRAILER) == "string" and CRUSHING_TRAILER or " (crushing)"

  -- reads one combat log line: a record table or nil (reused table)
  -- (every field it ever gets is there from the start: setting one to nil and another one new made the game build the
  -- table again, for every line of a fight)
  local rec = { kind = 1, how = 1, crit = 1, dot = 1, glancing = 1, crushing = 1, src = 1, tgt = 1, spl = 1, amt = 1, sch = 1, aura = 1,
    pow = 1, up = 1, harm = 1, amt2 = 1, pow2 = 1, leech = 1 }
  -- (21 Dec 2026, "super optimize": six searches on every line for the "(12 absorbed)" kind of ending) where every
  -- one of these endings closes with a bracket, a line that does not end in one has none of them
  local BRACKET = strfind(GLANCING, "%)$") and strfind(CRUSHING, "%)$") and true or false
  for _, name in pairs({ "ABSORB_TRAILER", "RESIST_TRAILER", "BLOCK_TRAILER", "VULNERABLE_TRAILER" }) do
    if type(_G[name]) == "string" and not strfind(_G[name], "%)$") then BRACKET = false end
  end
  function M.Read(event, msg)
    if type(msg) ~= "string" then return end

    local glancing, crushing
    local plain = BRACKET and string.byte(msg, string.len(msg)) ~= 41 -- 41 = ")"
    if not plain and strfind(msg, GLANCING, 1, true) then glancing = true msg = gsub(msg, "%s?%(.-%)$", "") end
    if not plain and strfind(msg, CRUSHING, 1, true) then crushing = true msg = gsub(msg, "%s?%(.-%)$", "") end
    local n
    if not plain then repeat
      n = 0
      for _, p in pairs(TRAILERS) do
        local before = msg
        msg = gsub(msg, p, "")
        if msg ~= before then n = n + 1 end
      end
    until n == 0 end

    local list = Candidates(SpecsFor(event or ""), msg)
    for i = 1, list.n do
      local spec = list[i]
      local found, a1, a2, a3, a4, a5, _
      -- (a template whose pieces come in the usual order, all of them in English: no sorting of what was found)
      if spec.plain == nil then
        local c1, c2, c3, c4, c5 = captures(spec.template)
        spec.plain, spec.pat = not (c1 or c2 or c3 or c4 or c5), sanitize(spec.template)
      end
      if spec.plain then found, _, a1, a2, a3, a4, a5 = strfind(msg, spec.pat)
      else found, a1, a2, a3, a4, a5 = cfind(msg, spec.template, true) end
      if found then
        rec.kind, rec.how, rec.crit, rec.dot = spec[2], spec.how, spec.crit, spec.dot
        rec.glancing, rec.crushing = glancing, crushing
        rec.src, rec.tgt, rec.spl, rec.amt, rec.sch, rec.aura = nil, nil, spec.spl, nil, nil, nil
        rec.pow, rec.up, rec.harm, rec.amt2, rec.pow2, rec.leech = nil, spec.up, spec.harm, nil, nil, spec.leech
        -- (25 Nov 2026) the captures go straight to their roles: no table per line
        local r = spec.roles
        if r[1] then rec[r[1]] = a1 end
        if r[2] then rec[r[2]] = a2 end
        if r[3] then rec[r[3]] = a3 end
        if r[4] then rec[r[4]] = a4 end
        if r[5] then rec[r[5]] = a5 end
        if spec.src == "self" then rec.src = player end
        if spec.tgt == "self" then rec.tgt = player end
        rec.amt = tonumber(rec.amt)
        return rec
      end
    end
  end

  -- ---------------------------------------------------------------- who is tracked

  local units = { "player", "pet" }
  for i = 1, 4 do table.insert(units, "party" .. i) table.insert(units, "partypet" .. i) end
  for i = 1, 40 do table.insert(units, "raid" .. i) table.insert(units, "raidpet" .. i) end

  local unitcache = {}
  local function UnitByName(name)
    local u = unitcache[name]
    if u and UnitName(u) == name then return u end
    for _, unit in ipairs(units) do
      if UnitName(unit) == name then
        unitcache[name] = unit
        return unit
      end
    end
  end
  M.UnitByName = UnitByName

  -- name -> { kind = "PLAYER" | "PET" | "OTHER", class, owner }
  M.who = {}

  -- octo (29 Oct 2026; user: "all players pets should be tracked ... any summoned pets even pets from item
  -- procs ... TOTEMS TOO"): who summoned what, for creatures without a unit of their own - totems,
  -- guardians, summons, item pets. Filled from ClassicAPI's SPELL_SUMMON (meters-clog.lua), your group's
  -- guardian flags there, and the cast lines (M.Record below: "X casts Searing Totem").
  M.owners = {}
  -- summon spells whose creature has another name (item pets included)
  M.SUMMONS = {
    ["Inferno"] = "Infernal", ["Ritual of Doom"] = "Doomguard", ["Force of Nature"] = "Treant",
    ["Summon Water Elemental"] = "Water Elemental", ["Gnomish Battle Chicken"] = "Battle Chicken",
    ["Arcanite Dragonling"] = "Arcanite Dragonling", ["Mechanical Dragonling"] = "Mechanical Dragonling",
    ["Mithril Mechanical Dragonling"] = "Mithril Mechanical Dragonling", ["Lifelike Mechanical Toad"] = "Lifelike Toad",
    ["Summon Felguard"] = "Felguard", ["Eye of Kilrogg"] = "Eye of Kilrogg", ["Summon Treant Allies"] = "Treant",
    ["Summon Spirit Wolf"] = "Spirit Wolf", ["Feral Spirit"] = "Spirit Wolf", ["Summon Skeleton"] = "Skeleton",
  }
  function M.SetOwner(creature, owner)
    if not creature or not owner or creature == owner then return end
    M.owners[creature] = owner
    M.who[creature] = nil
  end
  -- a cast that makes a creature: its name -> the caster (totems are named as their spell)
  function M.SummonCast(caster, spell)
    if not caster or not spell then return end
    local creature = M.SUMMONS[spell] or (strfind(spell, "Totem") and spell)
    if creature then M.SetOwner(creature, caster) end
  end
  -- (now: the time, when the caller has it - a hit asks this up to eight times)
  local function Who(name, now)
    if not name then return end
    local w = M.who[name]
    if w and w.checked and w.checked > (now or GetTime()) - 10 then return w.kind and w end

    w = { checked = GetTime() }
    M.who[name] = w
    local unit = UnitByName(name)
    if unit then
      if strfind(unit, "pet") then
        w.kind = "PET"
        local owner = unit == "pet" and "player" or gsub(unit, "pet", "")
        w.owner = UnitName(owner)
      elseif UnitIsPlayer(unit) then
        w.kind = "PLAYER"
        local _, class = UnitClass(unit)
        w.class = class
      end
    else
      -- SuperWoW names pets "Wolf (Owner)"
      local _, _, owner = strfind(name, "%((.+)%)$")
      -- totems carry their rank: "Searing Totem III" is the Searing Totem
      local base = gsub(name, " [IVX]+$", "")
      local summoned = M.owners[name] or M.owners[base]
      if summoned and (UnitByName(summoned) or Who(summoned)) then
        w.kind, w.owner = "PET", summoned
      elseif owner and UnitByName(owner) then
        w.kind, w.owner = "PET", owner
      elseif C.meters.trackall == "1" then
        w.kind = "OTHER"
      end
    end
    return w.kind and w
  end
  M.Who = Who

  -- ---------------------------------------------------------------- segments

  -- a segment: actors = your group by name; enemies = damage each enemy took
  -- (names the fight); foes = enemies in detail (damage taken / done, by
  -- whom, with what); byspell = what hit your group, by spell
  local function NewSegment(name)
    return { name = name, start = GetTime(), last = GetTime(), actors = {}, enemies = {}, foes = {}, byspell = {} }
  end

  M.overall = NewSegment("Overall")
  M.history = {}    -- finished and running fights, newest first
  M.current = nil   -- the running fight

  -- (25 Nov 2026, code review: overall summed only the last C.meters.history fights while its damage kept them all, so
  -- overall DPS grew past fight 10; erased trash left its damage but not its time; a merged "Trash (n)" ran from the
  -- first pull's start, idle gaps included.) seg.dur = the seconds a fight really lasted, set for merged fights (the sum
  -- of their parts); M.overall.dur = every ended fight's seconds, added in EndFight, plus the running one.
  function M.Duration(seg)
    if not seg then return 1 end
    if seg == M.overall then
      local t = seg.dur or 0
      if M.current then t = t + M.Duration(M.current) end
      return max(1, t)
    end
    if seg.dur then return max(1, seg.dur) end
    return max(1, (seg.last or seg.start) - seg.start)
  end

  local function Actor(seg, name, info)
    local a = seg.actors[name]
    if not a then
      a = { name = name, class = info and info.class, damage = 0, heal = 0, overheal = 0, taken = 0,
            interrupts = 0, interrupted = 0, dispels = 0, deaths = 0, ncasts = 0, active = 0,
            spells = {}, hspells = {}, tspells = {}, targets = {}, htargets = {}, sources = {},
            casts = {}, avoid = {}, ilist = {}, dlist = {}, deathlogs = {},
            -- phase 2: friendly fire, healing taken, kills, resources, ress, cooldowns, uptime
            ff = 0, ffspells = {}, fftargets = {}, htaken = 0, hsources = {}, frags = 0, fraglist = {},
            power = {}, psources = {}, ress = 0, resslist = {}, cds = 0, cdlist = {},
            buffs = {}, debuffs = {}, buffsum = 0, debuffsum = 0,
            -- avoidable damage taken (7 Nov 2026)
            avtotal = 0, avspells = {} }
      seg.actors[name] = a
    end
    if info and info.class and not a.class then a.class = info.class end
    return a
  end
  M.Actor = Actor

  -- an enemy in detail
  local function Foe(seg, name)
    local f = seg.foes[name]
    if not f then
      f = { name = name, taken = 0, done = 0, from = {}, to = {}, tspells = {}, dspells = {} }
      seg.foes[name] = f
    end
    return f
  end
  M.Foe = Foe

  -- activity time: gaps longer than 3.5 s count as 1.5 s
  local function Active(a, now)
    if a.lastact then
      local gap = now - a.lastact
      a.active = a.active + (gap > 3.5 and 1.5 or gap)
    end
    a.lastact = now
  end

  local function Spell(list, name)
    local s = list[name]
    if not s then
      s = { total = 0, hits = 0, crits = 0, ticks = 0, misses = 0, over = 0, max = 0, min = nil, how = {} }
      list[name] = s
    end
    return s
  end

  -- every fight starts when a tracked player acts while the group is in combat
  local function GroupInCombat()
    if UnitAffectingCombat("player") or UnitAffectingCombat("pet") then return true end
    local raid, party = GetNumRaidMembers(), GetNumPartyMembers()
    if raid > 0 then
      for i = 1, raid do
        if UnitAffectingCombat("raid" .. i) or UnitAffectingCombat("raidpet" .. i) then return true end
      end
    else
      for i = 1, party do
        if UnitAffectingCombat("party" .. i) or UnitAffectingCombat("partypet" .. i) then return true end
      end
    end
  end
  M.GroupInCombat = GroupInCombat

  M.onStart = {}  -- called with the new segment (windows go back to it)
  function M.StartFight()
    local seg = NewSegment("Fight")
    M.current = seg
    table.insert(M.history, 1, seg)
    local keep = tonumber(C.meters.history) or 10
    while table.getn(M.history) > keep do table.remove(M.history) end
    for _, fn in pairs(M.onStart) do fn(seg) end
    return seg
  end

  -- one segment added into another (numbers summed, max / min kept, lists
  -- joined): trash fights merged into one
  local LISTS = { ilist = true, dlist = true, deathlogs = true, fraglist = true, resslist = true, cdlist = true }
  -- (a merged fight keeps the first fight's chart: times count from each start)
  local SKIP = { start = true, last = true, lastact = true, name = true, class = true, boss = true, trash = true,
                 timeline = true, step = true, dur = true }
  local function Merge(dst, src)
    for k, v in pairs(src) do
      local d = dst[k]
      if SKIP[k] then
        if d == nil then dst[k] = v end
      elseif type(v) == "number" then
        if k == "max" or k == "cmax" then dst[k] = max(d or 0, v)
        elseif k == "min" or k == "cmin" then dst[k] = d and min(d, v) or v
        else dst[k] = (d or 0) + v end
      elseif type(v) == "table" then
        if not d then d = {} dst[k] = d end
        if LISTS[k] then
          for _, e in ipairs(v) do table.insert(d, e) end
        else
          Merge(d, v)
        end
      elseif d == nil then
        dst[k] = v
      end
    end
  end
  M.Merge = Merge

  -- auras still up when a fight ends count up to its end
  local CloseAuras

  -- (22 Dec 2026, user: "FIND ANY OTHER LEAKS") "Overall" and the merged "Trash" fight took in every enemy and every
  -- stranger of the whole session and never let go: 10 MB after 50 fights of a battleground evening. Between fights they
  -- are cut to size, one person per frame: the biggest are kept as they are, the small rest is added up as "Others".
  M.SLIM = { people = 100, foes = 60, list = 40, log = 40 }
  local slimQ, slimmer = {}, nil
  local function Weight(v)
    if type(v) == "number" then return v end
    return (v.total or 0) + (v.damage or 0) + (v.heal or 0) + (v.taken or 0) + (v.done or 0)
  end
  local function Smaller(a, b) return a.w > b.w end
  -- keeps the `cap` heaviest of a list by name; keep(name) = never dropped
  local function Cut(list, cap, keep, noOthers)
    local n = 0
    for _ in pairs(list) do n = n + 1 end
    -- (some room to grow, so the same list is not cut after every fight)
    if n <= cap * 1.25 then return end
    local others = "Others"
    local rank = {}
    for k, v in pairs(list) do
      if k ~= others and not (keep and keep(k)) then table.insert(rank, { k = k, w = Weight(v) }) end
    end
    table.sort(rank, Smaller)
    local rest = 0
    for i = cap + 1, table.getn(rank) do
      local k = rank[i].k
      local v = list[k]
      if type(v) == "number" then rest = rest + v
      elseif not noOthers then
        if not list[others] then list[others] = {} end
        Merge(list[others], v)
      end
      list[k] = nil
    end
    if rest > 0 then list[others] = (list[others] or 0) + rest end
  end
  local BYNAME = { "targets", "htargets", "sources", "fftargets", "hsources", "tspells", "psources", "from", "to" }
  local function SlimOne(a)
    for _, k in ipairs(BYNAME) do if type(a[k]) == "table" then Cut(a[k], M.SLIM.list) end end
    for _, k in ipairs({ "spells", "hspells" }) do
      for _, s in pairs(a[k] or {}) do if type(s) == "table" and s.targets then Cut(s.targets, M.SLIM.list) end end
    end
    for k in pairs(LISTS) do
      local l = a[k]
      local n = type(l) == "table" and table.getn(l) or 0
      if n > M.SLIM.log * 1.25 then
        local new = {}
        for i = n - M.SLIM.log + 1, n do table.insert(new, l[i]) end
        a[k] = new
      end
    end
  end
  local function Slimming(seg)
    -- (your group and you are never dropped)
    Cut(seg.actors, M.SLIM.people, function(k) return k == player or UnitByName(k) end, true)
    Cut(seg.foes, M.SLIM.foes, nil, true)
    Cut(seg.enemies, M.SLIM.foes)
    for _, b in pairs(seg.byspell) do SlimOne(b) end
    local todo = {}
    for _, a in pairs(seg.actors) do table.insert(todo, a) end
    for _, f in pairs(seg.foes) do table.insert(todo, f) end
    return todo
  end
  -- all = now, in one go (tests)
  function M.Slim(seg, all)
    if not seg then return end
    if all then for _, a in ipairs(Slimming(seg)) do SlimOne(a) end return end
    for _, q in ipairs(slimQ) do if q.seg == seg then return end end
    table.insert(slimQ, { seg = seg })
    if not slimmer then
      slimmer = CreateFrame("Frame")
      slimmer:SetScript("OnUpdate", function()
        if M.current or UnitAffectingCombat("player") then return end
        local q = slimQ[1]
        if not q then this:Hide() return end
        if not q.todo then q.todo = Slimming(q.seg) return end
        local a = table.remove(q.todo)
        if a then SlimOne(a) else table.remove(slimQ, 1) M.Changed() end
      end)
    end
    slimmer:Show()
  end

  function M.EndFight()
    local seg = M.current
    if not seg then return end
    if CloseAuras then CloseAuras(seg) end
    M.current = nil
    -- name it after the boss, else the enemy that took the most damage
    local best, bestv = nil, 0
    for name, v in pairs(seg.enemies) do
      if v > bestv then best, bestv = name, v end
    end
    seg.name = seg.boss or best or "Fight"
    seg.trash = not seg.boss
    local took = M.Duration(seg)
    M.overall.dur = (M.overall.dur or 0) + took
    -- (6 Dec 2026) "Current" shows this fight alone once it ends, even when it is merged into the "Trash" fight below
    M.lastFight = seg
    -- trash fights in a row become one "Trash" fight (Details' "merge trash")
    local prev = M.history[2]
    if seg.trash and C.meters.mergetrash == "1" and prev and prev.trash and M.history[1] == seg then
      prev.dur = M.Duration(prev) + took
      Merge(prev, seg)
      prev.last = seg.last
      prev.merged = (prev.merged or 1) + 1
      prev.name = "Trash" .. " (" .. prev.merged .. ")"
      table.remove(M.history, 1)
      M.Slim(prev)
    end
    M.Slim(M.overall)
    -- or trash is not kept at all (Details' "auto erase trash segments";
    -- the overall keeps it)
    if seg.trash and C.meters.erasetrash == "1" then
      for i, s in ipairs(M.history) do
        if s.trash then table.remove(M.history, i) break end
      end
    end
    M.Changed()
  end

  function M.Reset()
    M.overall = NewSegment("Overall")
    M.history = {}
    M.current = nil
    M.lastFight = nil
    M.restored = nil
    M.Changed()
  end

  -- the segments a window can show: "overall", "current" (running or
  -- last), or a history index
  function M.Segment(key)
    if key == "overall" then return M.overall end
    if key == "current" then return M.current or M.lastFight or M.history[1] end
    return M.history[tonumber(key) or 1]
  end

  -- ---------------------------------------------------------------- death logs

  -- the last 15 things that happened to each player, for the death log
  M.recent = {}
  local function Remember(name, kind, amount, spell, other, crit)
    local ring = M.recent[name]
    if not ring then ring = { n = 0 } M.recent[name] = ring end
    ring.n = ring.n + 1
    -- (4 Dec 2026) the ring's 15 slots are reused (a death log takes the whole ring and drops it - DeathLog)
    local slot = math.mod(ring.n - 1, 15) + 1
    local entry = ring[slot]
    if not entry then entry = {} ring[slot] = entry end
    entry.t, entry.kind, entry.amount, entry.spell, entry.who, entry.crit = GetTime(), kind, amount, spell, other, crit
    entry.hp, entry.hpmax = nil, nil
    local unit = UnitByName(name)
    if unit then
      entry.hp, entry.hpmax = UnitHealth(unit), UnitHealthMax(unit)
    end
  end

  local function DeathLog(name)
    local ring = M.recent[name]
    local log = {}
    if not ring then return log end
    local first = max(1, ring.n - 14)
    for i = first, ring.n do
      local e = ring[math.mod(i - 1, 15) + 1]
      if e and GetTime() - e.t < 15 then table.insert(log, e) end
    end
    M.recent[name] = nil
    return log
  end

  -- ---------------------------------------------------------------- recording

  local DISPELS = {}
  for _, s in pairs({ "Dispel Magic", "Cleanse", "Purify", "Remove Curse", "Remove Lesser Curse", "Cure Poison",
                      "Abolish Poison", "Cure Disease", "Abolish Disease", "Purge", "Devour Magic",
                      "Tranquilizing Shot", "Poison Cleansing Totem", "Disease Cleansing Totem" }) do
    DISPELS[s], DISPELS[T[s]] = true, true
  end
  -- resurrections and cooldowns worth listing (English names, and what the client may call them)
  local RESS, COOLDOWNS = {}, {}
  for _, s in pairs({ "Resurrection", "Redemption", "Rebirth", "Ancestral Spirit" }) do RESS[s], RESS[T[s]] = true, true end
  for _, s in pairs({ "Shield Wall", "Last Stand", "Recklessness", "Retaliation", "Death Wish", "Challenging Shout",
                      "Evasion", "Vanish", "Sprint", "Adrenaline Rush", "Blade Flurry", "Cold Blood", "Preparation",
                      "Ice Block", "Arcane Power", "Combustion", "Presence of Mind", "Cold Snap", "Evocation",
                      "Divine Shield", "Divine Protection", "Blessing of Protection", "Lay on Hands", "Divine Favor",
                      "Barkskin", "Innervate", "Tranquility", "Nature's Swiftness", "Dash", "Frenzied Regeneration",
                      "Challenging Roar", "Power Infusion", "Inner Focus", "Desperate Prayer", "Mana Tide Totem",
                      "Elemental Mastery", "Deterrence", "Rapid Fire", "Bestial Wrath", "Fel Domination", "Amplify Curse",
                      "Soulstone Resurrection" }) do
    COOLDOWNS[s], COOLDOWNS[T[s]] = true, true
  end
  M.RESS, M.COOLDOWNS = RESS, COOLDOWNS

  local pendingDispel = {}  -- target -> { src, spell, t }
  local lastHit = {}        -- enemy -> { actor, t } (who killed it)
  local lastCaster = {}     -- spell -> { actor, t } (whose debuff it is)
  local open = {}           -- unit name -> { aura -> { start, caster, harm } } (uptime)
  local cdSeen = {}         -- actor .. spell -> time (a cooldown counted once)
  local pendingStart = {}   -- src .. spell -> time a cast began
  local lastSpell = {}      -- src -> { spell, t } (what an interrupt was done with)

  -- the actor names a record belongs to: a player, or a pet's owner
  -- (third: what Who() knows about that name, so the caller need not ask again)
  local function Owner(name, now)
    local w = Who(name, now)
    if not w then return end
    if w.kind == "PET" and C.meters.mergepets == "1" and w.owner then return w.owner, name, Who(w.owner, now) end
    return name, nil, w
  end

  local function Each(fn)
    fn(M.overall)
    if M.current then fn(M.current) end
  end
  -- (4 Dec 2026, "superoptimize": the fight replay showed ~1.5 KB of garbage per combat log line, mostly the
  -- closures Each(function(seg) ... end) made on every line) `for seg in NextSeg, nil, nil do` walks the same two
  -- segments, overall then the running fight, without making anything
  local function NextSeg(_, prev)
    if prev == nil then return M.overall end
    if prev == M.overall then return M.current end
  end
  -- "who / what last, and when" lists (lastSpell, lastHit, lastCaster): the entry is reused, not made anew per line
  -- (they are only ever read at once, never kept)
  local function Stamp(list, key, k, v, now)
    local e = list[key]
    if e then e[k], e.t = v, now else list[key] = { [k] = v, t = now } end
  end

  -- ---------------------------------------------------------------- avoidable damage
  -- (7 Nov 2026, user: "avoidable damage taken ... damage taken that could have been avoided by a player").
  -- What counts: damage from a spell on the list C.meters.avoidlist (names, English, separated by ;) and, with
  -- C.meters.avoidenv, the environment (falling, lava, slime, fire, drowning: a hit with a spell name and no
  -- source). The mode "Avoidable damage taken" ranks who stood in it; its breakdown names each spell. The list
  -- is yours to change on Meters > Data; "Add the last spell that hit me" puts one in from a fight.
  M.AVOID_DEFAULT = "Deep Breath; Tail Sweep; Rain of Fire; Arcane Explosion; Eruption; Blizzard; Frost Breath; "
    .. "Poison Cloud; Sand Blast; Dark Glare; Shadow Fissure; Flame Buffet; Hellfire; Fire Nova"
  local avSet, avFrom
  local function AvoidSet()
    local text = C.meters.avoidlist
    if text == nil then text = M.AVOID_DEFAULT end
    if text ~= avFrom then
      avFrom, avSet = text, {}
      for name in string.gfind(text, "[^;,]+") do
        name = string.lower((string.gsub((string.gsub(name, "^%s+", "")), "%s+$", "")))
        if name ~= "" then avSet[name] = true end
      end
    end
    return avSet
  end
  function M.Avoidable(r)
    if not r or not r.spl then return false end
    if not r.src then return C.meters.avoidenv ~= "0" end
    return AvoidSet()[string.lower(r.spl)] and true or false
  end

  -- ---------------------------------------------------------------- procs
  -- (25 Nov 2026, Lobo: "is there a way to track procs on the dps meter? ... how often my Blade of Eternal Darkness
  -- procs the Engulfing Shadows ... would be cool if it also said from where it got procced off") Each proc counted
  -- per player, by name, with what set it off: that player's own last hit, heal or cast within 1.5 s before it
  -- ("Melee", "Shadow Bolt"), and for your own procs the item or enchant that names it in its tooltip ("on Arcanite
  -- Reaper" for Crusader). One proc hitting several targets at once counts once.
  -- What is a proc (the 1.12 log does not say): for you, a hit, heal or buff of a spell not in your spell book; for
  -- anyone, a name in M.PROCS. Buffs count from the second time they come up in a fight (a potion or elixir comes up
  -- once), and never right after someone cast that spell (a Power Word: Fortitude from your priest is not a proc).
  M.PROCS = {}
  for _, n in ipairs({ "Holy Strength", "Fiery Weapon", "Life Steal", "Icy Chill", "Engulfing Shadows", "Unholy Curse",
    "Flurry", "Enrage", "Blood Craze", "Clearcasting", "Shadow Trance", "Nature's Grace", "Vengeance", "Elemental Focus",
    "Stormstrike", "Seal of Command", "Windfury Attack", "Thrash", "Sword Specialization", "Spell Vulnerability",
    "Lightning Strike", "Strength of the Champion", "Shadowburst", "Crusader's Wrath", "Magic Absorption" }) do
    M.PROCS[n] = true
  end
  local NOTPROC = { [MELEE] = true, ["Auto Shot"] = true, ["Shoot"] = true, ["Attack"] = true }
  local book, bookAt = {}, -100
  local function InBook(spell)
    local t = GetTime()
    if t - bookAt > 20 then
      bookAt, book = t, {}
      for i = 1, 500 do
        local name = GetSpellName and GetSpellName(i, BOOKTYPE_SPELL or "spell")
        if not name then break end
        book[name] = true
      end
    end
    return book[spell]
  end
  M.InBook = InBook
  function M.ForgetBook() bookAt = -100 end
  function M.IsProc(name, spell)
    if not name or not spell or NOTPROC[spell] then return false end
    if M.PROCS[spell] then return true end
    return name == player and not InBook(spell)
  end
  -- for your own procs: the worn item or enchant whose tooltip names it (cached; worn gear changes reset it)
  local procItem, procItemAt = {}, 0
  local scan
  function M.ProcItem(spell)
    if procItem[spell] ~= nil then return procItem[spell] or nil end
    procItem[spell] = false
    if not scan then
      scan = CreateFrame("GameTooltip", "pfMetersProcScan", nil, "GameTooltipTemplate")
      if scan.SetOwner then scan:SetOwner(UIParent, "ANCHOR_NONE") end
    end
    local want = strlower(spell)
    for slot = 1, 18 do
      if GetInventoryItemLink and GetInventoryItemLink("player", slot) then
        scan:ClearLines()
        pcall(scan.SetInventoryItem, scan, "player", slot)
        local first
        for i = 1, 30 do
          local line = _G["pfMetersProcScanTextLeft" .. i]
          local text = line and line.GetText and line:GetText()
          if not text then break end
          if i == 1 then first = text end
          if i > 1 and strfind(strlower(text), want, 1, true) then
            procItem[spell] = first
            return first
          end
        end
      end
    end
    return nil
  end
  function M.ForgetProcItems() procItem = {} end
  M.lastOwn = {}   -- name -> { spell, t }: the last of their own actions that was not a proc
  local recentCast = {}
  local procAt = {}
  -- counts a proc for name (dmg = its damage or healing, if any)
  function M.Proc(name, spell, now, dmg)
    local key = name .. "\031" .. spell
    local same = procAt[key] and now - procAt[key] < .3
    local last = M.lastOwn[name]
    local from = (last and now - last.t <= 1.5 and last.spell ~= spell) and last.spell or T["Unknown"]
    local item = name == player and M.ProcItem(spell)
    local label = spell .. " <- " .. from .. (item and ("  (" .. item .. ")") or "")
    for seg in NextSeg, nil, nil do
      local a = Actor(seg, name, Who(name))
      if not same then
        a.nprocs = (a.nprocs or 0) + 1
        a.procs = a.procs or {}
        a.procs[label] = (a.procs[label] or 0) + 1
        a.procnames = a.procnames or {}
        a.procnames[spell] = (a.procnames[spell] or 0) + 1
      end
      if dmg and dmg > 0 then
        a.procdmg = a.procdmg or {}
        a.procdmg[spell] = (a.procdmg[spell] or 0) + dmg
      end
    end
    procAt[key] = now
  end
  -- a buff on one of your group: a proc from its second time in a fight, not right after someone cast it
  function M.ProcAura(name, aura, now)
    if not M.IsProc(name, aura) then return end
    if recentCast[aura] and now - recentCast[aura] < 3 then return end
    local seg = M.current
    if not seg then return end
    seg.procseen = seg.procseen or {}
    local key = name .. "\031" .. aura
    local n = (seg.procseen[key] or 0) + 1
    seg.procseen[key] = n
    if n == 1 and not M.PROCS[aura] then return end
    if n == 2 and not M.PROCS[aura] then M.Proc(name, aura, now - 1) end -- the first one, counted now
    M.Proc(name, aura, now)
  end

  -- (procs) a hit, heal or cast by one of your group: a proc, or their own action (what the next proc came from)
  local function ProcOrOwn(name, spell, now, amt, dot)
    if M.IsProc(name, spell) then
      if not dot then M.Proc(name, spell, now, amt) end
      return
    end
    local lo = M.lastOwn[name]
    if lo then lo.spell, lo.t = spell, now else M.lastOwn[name] = { spell = spell, t = now } end
  end
  M.ProcOrOwn = ProcOrOwn

  function M.Record(r)
    if not r or not r.kind then return end
    local now = GetTime()
    -- (procs) a cast seen in the log: its buff is not a proc for a while
    if r.kind == "cast" and r.spl then recentCast[r.spl] = now end
    -- (a cast that summons a totem / guardian: who it belongs to, before its first hit)
    if (r.kind == "cast" or r.kind == "start") and r.src and r.spl then M.SummonCast(r.src, r.spl) end
    local srcname, srcpet, sw = Owner(r.src, now)
    local tgtname, _, tw = Owner(r.tgt, now)

    -- a fight starts with the first tracked action in combat
    if not M.current and (srcname or tgtname) and (r.kind == "dmg" or r.kind == "heal" or r.kind == "miss") then
      if GroupInCombat() or M.forceCombat then M.StartFight() end
    end
    if M.current then
      M.current.last = now
      -- (6 Dec 2026, user: "the DPS shouldnt carry over pack to pack when you have current on it should end then
      -- restart") the last damage done or taken by the group: no damage for a few seconds ends the fight even while
      -- someone is still flagged in combat, so the next pack starts a fight of its own
      if r.kind == "dmg" and (srcname or tgtname) then M.current.lastdmg = now end
    end

    local label = r.spl or MELEE
    if srcpet then label = label .. " (" .. srcpet .. ")" end
    -- what each unit last used (an interrupt names the spell it stopped, not the kick)
    local with = r.with or (r.kind == "interrupt" and r.src and lastSpell[r.src] and now - lastSpell[r.src].t < 1.5 and lastSpell[r.src].spell)
    if r.src and r.spl and r.kind ~= "interrupt" and r.kind ~= "start" then Stamp(lastSpell, r.src, "spell", r.spl, now) end

    if r.kind == "dmg" then
      if not r.amt or r.src == r.tgt then return end
      -- one of your group hitting another, OR your own unit hitting your own: friendly fire, NOT damage done, so it
      -- never inflates DPS. A Demonology warlock's Power Overwhelming (spell 51714) damages its OWN pet; with pets
      -- merged the pet's owner is you, so srcname == tgtname - that must still count as friendly fire, not your damage
      -- (Tom on Discord, 1 Jan 2027). A unit hitting its exact self (r.src == r.tgt) already returned above.
      -- (Details! counts friendly fire apart; with "everyone nearby" on, enemy players are tracked too, not as friends.)
      if sw and tw and sw.kind ~= "OTHER" and tw.kind ~= "OTHER" then
        for seg in NextSeg, nil, nil do
          local a = Actor(seg, srcname, sw)
          a.ff = a.ff + r.amt
          local s = Spell(a.ffspells, label)
          s.total = s.total + r.amt
          s.hits = s.hits + 1
          if r.amt > s.max then s.max = r.amt end
          a.fftargets[tgtname] = (a.fftargets[tgtname] or 0) + r.amt
          local t = Actor(seg, tgtname, tw)
          t.taken = t.taken + r.amt
          t.sources[r.src] = (t.sources[r.src] or 0) + r.amt
        end
        Remember(tgtname, "dmg", r.amt, label, r.src, r.crit)
        M.Changed()
        return
      end
      -- enemies in detail, what hit your group by spell, who hit last
      if srcname and r.tgt and not tgtname then
        Stamp(lastHit, r.tgt, "name", srcname, now)
        if r.spl and r.spl ~= MELEE then Stamp(lastCaster, r.spl, "name", srcname, now) end
        if M.current and not M.current.boss and M.IsBoss(r.tgt) then M.current.boss = r.tgt end
        local withsrc = label .. " - " .. srcname
        for seg in NextSeg, nil, nil do
          local f = Foe(seg, r.tgt)
          f.taken = f.taken + r.amt
          f.from[srcname] = (f.from[srcname] or 0) + r.amt
          local s = Spell(f.tspells, withsrc)
          s.total = s.total + r.amt
          s.hits = s.hits + 1
        end
      elseif tgtname and r.src and not srcname then
        for seg in NextSeg, nil, nil do
          local f = Foe(seg, r.src)
          f.done = f.done + r.amt
          f.to[tgtname] = (f.to[tgtname] or 0) + r.amt
          local s = Spell(f.dspells, label)
          s.total = s.total + r.amt
          s.hits = s.hits + 1
          if r.amt > s.max then s.max = r.amt end
          local b = seg.byspell[label]
          if not b then b = { total = 0, hits = 0, max = 0, targets = {}, from = {} } seg.byspell[label] = b end
          b.total = b.total + r.amt
          b.hits = b.hits + 1
          if r.amt > b.max then b.max = r.amt end
          b.targets[tgtname] = (b.targets[tgtname] or 0) + r.amt
          b.from[r.src] = (b.from[r.src] or 0) + r.amt
        end
        if M.current and not M.current.boss and M.IsBoss(r.src) then M.current.boss = r.src end
      end
      if srcname then
        for seg in NextSeg, nil, nil do
          local a = Actor(seg, srcname, sw)
          a.damage = a.damage + r.amt
          Active(a, now)
          local s = Spell(a.spells, label)
          s.total = s.total + r.amt
          if r.dot then
            s.ticks = s.ticks + 1
            s.ttotal = (s.ttotal or 0) + r.amt
          else
            s.hits = s.hits + 1
          end
          if r.crit then
            s.crits = s.crits + 1
            -- (crits apart: their total, max and min, for the breakdown)
            s.ctotal = (s.ctotal or 0) + r.amt
            if r.amt > (s.cmax or 0) then s.cmax = r.amt end
            if not s.cmin or r.amt < s.cmin then s.cmin = r.amt end
          end
          if r.glancing then s.how.glancing = (s.how.glancing or 0) + 1 end
          if r.crushing then s.how.crushing = (s.how.crushing or 0) + 1 end
          if r.amt > s.max then s.max = r.amt end
          if not r.dot and (not s.min or r.amt < s.min) then s.min = r.amt end
          if r.tgt then
            a.targets[r.tgt] = (a.targets[r.tgt] or 0) + r.amt
            -- (each spell's targets, for the breakdown)
            s.targets = s.targets or {}
            s.targets[r.tgt] = (s.targets[r.tgt] or 0) + r.amt
          end
          if not tgtname and r.tgt then seg.enemies[r.tgt] = (seg.enemies[r.tgt] or 0) + r.amt end
        end
        if not srcpet then ProcOrOwn(srcname, r.spl or MELEE, now, r.amt, r.dot) end
        -- a direct hit of a spell that began casting counts as its cast
        if not r.dot and r.spl and r.spl ~= MELEE then
          local key = r.src .. "\031" .. r.spl
          if pendingStart[key] then pendingStart[key] = nil elseif not r.nocast then M.Cast(srcname, r.spl, r.tgt, true) end
        end
      end
      if tgtname then
        local who = r.src or "?"
        local withwho = label .. " - " .. who
        for seg in NextSeg, nil, nil do
          local a = Actor(seg, tgtname, tw)
          a.taken = a.taken + r.amt
          a.sources[who] = (a.sources[who] or 0) + r.amt
          local s = Spell(a.tspells, withwho)
          s.total = s.total + r.amt
          s.hits = s.hits + 1
          if r.amt > s.max then s.max = r.amt end
          -- the part of it that could have been avoided
          if M.Avoidable(r) then
            a.avtotal = (a.avtotal or 0) + r.amt
            local av = Spell(a.avspells, withwho)
            av.total = av.total + r.amt
            av.hits = av.hits + 1
            if r.amt > av.max then av.max = r.amt end
          end
        end
        if tgtname == UnitName("player") and r.spl then M.lastHitSpell = r.spl end
        Remember(tgtname, "dmg", r.amt, label, r.src, r.crit)
      end

    elseif r.kind == "heal" then
      if not r.amt then return end
      local effective = r.amt
      -- (24 Dec 2026: nobody of ours in it, then the 90 units need not be gone through for it)
      local unit = (srcname or tgtname) and r.tgt and UnitByName(r.tgt)
      if unit then effective = min(r.amt, max(0, UnitHealthMax(unit) - UnitHealth(unit)))
      -- (the test fight says how much of a heal was too much)
      elseif r.over then effective = max(0, r.amt - r.over) end
      if srcname and not srcpet and r.spl then ProcOrOwn(srcname, r.spl, now, effective, r.dot) end
      if srcname then
        for seg in NextSeg, nil, nil do
          local a = Actor(seg, srcname, sw)
          a.heal = a.heal + effective
          a.overheal = a.overheal + (r.amt - effective)
          Active(a, now)
          local s = Spell(a.hspells, label)
          s.total = s.total + effective
          s.over = s.over + (r.amt - effective)
          if r.dot then
            s.ticks = s.ticks + 1
            s.ttotal = (s.ttotal or 0) + effective
          else
            s.hits = s.hits + 1
          end
          if r.crit then
            s.crits = s.crits + 1
            s.ctotal = (s.ctotal or 0) + effective
            if r.amt > (s.cmax or 0) then s.cmax = r.amt end
            if not s.cmin or r.amt < s.cmin then s.cmin = r.amt end
          end
          if r.amt > s.max then s.max = r.amt end
          if not r.dot and (not s.min or r.amt < s.min) then s.min = r.amt end
          if r.tgt then
            a.htargets[r.tgt] = (a.htargets[r.tgt] or 0) + effective
            s.targets = s.targets or {}
            s.targets[r.tgt] = (s.targets[r.tgt] or 0) + effective
          end
        end
        if r.spl then Stamp(lastCaster, r.spl, "name", srcname, now) end
        if not r.dot and r.spl then
          local key = r.src .. "\031" .. r.spl
          if pendingStart[key] then pendingStart[key] = nil elseif not r.nocast then M.Cast(srcname, r.spl, r.tgt, true) end
        end
      end
      if tgtname then
        Remember(tgtname, "heal", effective, label, r.src, r.crit)
        -- healing taken, and from whom
        for seg in NextSeg, nil, nil do
          local t = Actor(seg, tgtname, tw)
          t.htaken = t.htaken + effective
          local from = r.src or "?"
          t.hsources[from] = (t.hsources[from] or 0) + effective
        end
      end

    elseif r.kind == "miss" then
      if srcname then
        for seg in NextSeg, nil, nil do
          local a = Actor(seg, srcname, sw)
          Active(a, now)
          local s = Spell(a.spells, label)
          s.misses = s.misses + 1
          s.how[r.how or "miss"] = (s.how[r.how or "miss"] or 0) + 1
        end
      end
      if tgtname then
        for seg in NextSeg, nil, nil do
          local a = Actor(seg, tgtname, tw)
          a.avoid[r.how or "miss"] = (a.avoid[r.how or "miss"] or 0) + 1
        end
      end

    elseif r.kind == "interrupt" then
      if with == r.spl then with = nil end
      if srcname then
        for seg in NextSeg, nil, nil do
          local a = Actor(seg, srcname, sw)
          a.interrupts = a.interrupts + 1
          table.insert(a.ilist, { t = now, spell = r.spl, target = r.tgt, with = with })
        end
      end
      if tgtname then
        for seg in NextSeg, nil, nil do
          local a = Actor(seg, tgtname, tw)
          a.interrupted = a.interrupted + 1
        end
      end

    elseif r.kind == "start" then
      if r.src and r.spl then pendingStart[r.src .. "\031" .. r.spl] = now end
      if srcname then M.Cast(srcname, r.spl, nil) end

    elseif r.kind == "cast" then
      if srcname then M.Cast(srcname, r.spl, r.tgt) end
      if srcname and not srcpet and r.spl and not M.IsProc(srcname, r.spl) then ProcOrOwn(srcname, r.spl, now) end
      if r.spl and DISPELS[r.spl] and r.tgt then
        pendingDispel[r.tgt] = { src = srcname, spell = r.spl, t = now }
      end

    elseif r.kind == "dispel" then
      local p = r.tgt and pendingDispel[r.tgt]
      -- (ClassicAPI's combat log names the dispeller itself)
      if r.src and srcname then p = { src = srcname, t = now } end
      if p and p.src and now - p.t < 2 then
        for seg in NextSeg, nil, nil do
          local a = Actor(seg, p.src, Who(p.src))
          a.dispels = a.dispels + 1
          table.insert(a.dlist, { t = now, aura = r.aura, target = r.tgt, with = p.spell })
        end
      end

    elseif r.kind == "death" then
      if tgtname then
        local w = Who(r.tgt)
        if w and w.kind ~= "PET" then
          local log = DeathLog(tgtname)
          for seg in NextSeg, nil, nil do
            local a = Actor(seg, tgtname, w)
            a.deaths = a.deaths + 1
            table.insert(a.deathlogs, { t = now, killer = r.src, log = log })
          end
        end
      end
      if r.tgt and M.current then M.current.enemies[r.tgt] = M.current.enemies[r.tgt] or 0 end
      -- an enemy died: a frag for whoever killed it (the log names the
      -- killer, else the last of your group to hit it, within 10 s)
      if r.tgt and not tgtname then
        local killer = srcname
        if not killer and lastHit[r.tgt] and now - lastHit[r.tgt].t < 10 then killer = lastHit[r.tgt].name end
        if killer then
          for seg in NextSeg, nil, nil do
            local a = Actor(seg, killer, Who(killer))
            a.frags = a.frags + 1
            table.insert(a.fraglist, { t = now, target = r.tgt })
          end
        end
        lastHit[r.tgt] = nil
      end
      -- whatever was on the dead stops counting
      if r.tgt then M.AuraGone(r.tgt, nil, now) end

    elseif r.kind == "power" then
      -- resources gained: mana, rage, energy (and others by their name)
      if tgtname and r.amt and r.pow then
        local from = r.spl or "?"
        if r.src and r.src ~= r.tgt then from = from .. " (" .. r.src .. ")" end
        for seg in NextSeg, nil, nil do
          local a = Actor(seg, tgtname, tw)
          a.power[r.pow] = (a.power[r.pow] or 0) + r.amt
          a.psources[r.pow] = a.psources[r.pow] or {}
          a.psources[r.pow][from] = (a.psources[r.pow][from] or 0) + r.amt
        end
      end

    elseif r.kind == "aura" then
      if not r.tgt or not r.aura then return end
      if r.up then
        M.AuraUp(r.tgt, r.aura, r.harm, now, r.src)
        -- (procs) a buff that came up by itself (Crusader's Holy Strength, Flurry...)
        if not r.harm and tgtname and tgtname == r.tgt then M.ProcAura(tgtname, r.aura, now) end
        -- a cooldown seen as its buff (cast by the one who has it)
        if not r.harm and tgtname and COOLDOWNS[r.aura] then M.Cooldown(tgtname, r.aura, r.tgt, now) end
      else
        M.AuraGone(r.tgt, r.aura, now)
      end
      return
    end

    M.Changed()
  end

  -- ---------------------------------------------------------------- uptime

  -- Buffs on your group count for the one who has them; debuffs on enemies
  -- for the one who cast them (1.12's log does not say who: the last of
  -- your group seen using that spell, within 30 s).
  local function Credit(name, aura, harm, t0, now, onlyseg)
    if not name then return end
    local function Add(seg)
      local from = max(t0, seg.start)
      local dt = now - from
      if dt <= 0 then return end
      local a = Actor(seg, name, Who(name))
      if harm then
        a.debuffs[aura] = (a.debuffs[aura] or 0) + dt
        a.debuffsum = a.debuffsum + dt
      else
        a.buffs[aura] = (a.buffs[aura] or 0) + dt
        a.buffsum = a.buffsum + dt
      end
    end
    if onlyseg then Add(onlyseg) else Each(Add) end
  end

  function M.AuraUp(unit, aura, harm, now, by)
    local friend = Owner(unit)
    local caster
    if harm then
      if friend then return end   -- debuffs on your group are not uptime
      local lc = lastCaster[aura]
      -- (ClassicAPI says who cast it; the text lines never do)
      caster = (by and Owner(by)) or (lc and now - lc.t < 30 and lc.name)
      if not caster then return end
    else
      if not friend then return end
      caster = friend
    end
    open[unit] = open[unit] or {}
    if not open[unit][aura] then open[unit][aura] = { start = now, caster = caster, harm = harm } end
  end

  -- aura == nil: everything on that unit (it died)
  function M.AuraGone(unit, aura, now)
    local list = open[unit]
    if not list then return end
    for name, o in pairs(list) do
      if not aura or name == aura then
        Credit(o.caster, name, o.harm, o.start, now)
        list[name] = nil
      end
    end
    if not next(list) then open[unit] = nil end
    M.Changed()
  end

  -- a fight ends: what is still up counts for it up to now (the overall
  -- and the next fight get theirs when it fades)
  CloseAuras = function(seg)
    local now = GetTime()
    for unit, list in pairs(open) do
      for name, o in pairs(list) do
        Credit(o.caster, name, o.harm, o.start, now, seg)
        -- (from here the overall still counts from the start, the next
        -- fight from its own start)
      end
    end
  end

  -- a cooldown used, counted once (its cast and its buff may both show)
  function M.Cooldown(name, spell, target, now)
    local key = name .. "\031" .. spell
    if cdSeen[key] and now - cdSeen[key] < 3 then return end
    cdSeen[key] = now
    for seg in NextSeg, nil, nil do
      local a = Actor(seg, name, Who(name))
      a.cds = a.cds + 1
      table.insert(a.cdlist, { t = now, spell = spell, target = target })
    end
    M.Changed()
  end

  -- a boss: the game marks it (skull level or "worldboss") on a unit we can see
  -- (24 Dec 2026: trash never gives a boss, so every hit of the group asked this; the list was a new table each time)
  local BOSSUNITS = { "target", "targettarget", "mouseover", "pettarget", "party1target", "party2target",
                      "party3target", "party4target" }
  -- (24 Dec 2026: asked for every hit until a fight has its boss; the same name is asked about five times a second at most)
  local notBoss, notBossAt = nil, 0
  function M.IsBoss(name)
    local now = GetTime()
    if name == notBoss and now >= notBossAt and now - notBossAt < .2 then return false end
    notBoss, notBossAt = name, now
    for _, unit in ipairs(BOSSUNITS) do
      if UnitName(unit) == name then
        if UnitClassification(unit) == "worldboss" or UnitLevel(unit) == -1 then notBoss = nil return true end
        return false
      end
    end
    return false
  end

  -- a cast by an actor; counted == true when it came from its hit
  -- (with SuperWoW casts also come from its cast events - every cast, with
  -- its target; a cast seen by both the log and the event counts once)
  local castSeen = {}
  function M.Cast(name, spell, target, counted, fromCastEvent)
    if not name or not spell then return end
    local now = GetTime()
    local key = name .. "\031" .. spell
    local seen = castSeen[key]
    if seen and now - seen.t < 1 and seen.event ~= fromCastEvent then
      -- the other source already counted it; keep its target if it had none
      return
    end
    if seen then seen.t, seen.event = now, fromCastEvent else castSeen[key] = { t = now, event = fromCastEvent } end
    for seg in NextSeg, nil, nil do
      local a = Actor(seg, name, Who(name))
      a.casts[spell] = (a.casts[spell] or 0) + 1
      a.ncasts = a.ncasts + 1
      if RESS[spell] then
        a.ress = a.ress + 1
        table.insert(a.resslist, { t = now, spell = spell, target = target })
      end
    end
    Stamp(lastCaster, spell, "name", name, now)
    if COOLDOWNS[spell] then M.Cooldown(name, spell, target, now) end
  end

  -- SuperWoW: UNIT_CASTEVENT(caster GUID, target GUID, "START" / "CAST" /
  -- "CHANNEL" / "FAIL" / "MAINHAND" / "OFFHAND", spell id, duration).
  -- Names come from UnitName(GUID), spell names from SpellInfo(id).
  function M.CastEvent(casterGUID, targetGUID, kind, spellId)
    if kind ~= "CAST" and kind ~= "CHANNEL" then return end
    local caster = casterGUID and UnitName(casterGUID)
    local name = caster and Owner(caster)
    if not name then return end
    local spell = SpellInfo and spellId and SpellInfo(spellId)
    if not spell or spell == "" then return end
    local target = targetGUID and targetGUID ~= "" and UnitName(targetGUID) or nil
    M.Cast(name, spell, target, nil, true)
    if M.current then M.current.last = GetTime() end
  end

  -- a sample of the fight: { t = seconds in, d = { name = damage }, h = { name = healing } }
  function M.Sample(seg)
    seg.timeline = seg.timeline or {}
    -- (18 Dec 2026, JCriterio: "chugging memory") 40 people sampled each second for an hour held 12 MB and more. At 600
    -- samples every second one goes and the next ones come half as often (the charts are narrower than that), and
    -- nobody is written down with a zero.
    if table.getn(seg.timeline) >= 600 then
      local thin = {}
      for i = 1, table.getn(seg.timeline), 2 do table.insert(thin, seg.timeline[i]) end
      seg.timeline = thin
      seg.step = (seg.step or 1) * 2
    end
    local d, h = {}, {}
    for name, a in pairs(seg.actors) do
      if (a.damage or 0) ~= 0 then d[name] = a.damage end
      if (a.heal or 0) ~= 0 then h[name] = a.heal end
    end
    local s = { t = GetTime() - seg.start, d = d, h = h }
    -- (15 Dec 2026, Lobo) the threat on your target as the server last sent it (2 s old at most): the top 10
    -- by name, and who the mob is on (tk). The fight report's Threat tab draws it.
    local TH = M.threat
    if C.meters.threatlog == "1" and TH and TH.list and not TH.estimated and GetTime() - (TH.at or 0) <= 2 then
      local th, keep = {}, tonumber(C.meters.threatlogkeep) or 10
      for i, e in ipairs(TH.list) do
        if i > keep then break end
        th[e.name] = e.threat
        if e.tank then s.tk = e.name end
      end
      s.th = th
      seg.hasthreat = true
    end
    table.insert(seg.timeline, s)
  end

  -- per second over time for one actor (or everyone: name nil), smoothed over
  -- `span` seconds: a list of values, one per sample
  function M.Curve(seg, name, heal, span)
    local line = seg and seg.timeline or {}
    span = max(1, floor((span or 5) / (seg and seg.step or 1) + .5))
    local out = {}
    local n = table.getn(line)
    for i = 1, n do
      local j = max(1, i - span)
      local function Sum(e)
        local list = heal and e.h or e.d
        if name then return list[name] or 0 end
        local total = 0
        for _, v in pairs(list) do total = total + v end
        return total
      end
      local dt = line[i].t - line[j].t
      out[i] = dt > 0 and (Sum(line[i]) - Sum(line[j])) / dt or 0
    end
    return out
  end

  -- windows refresh at most 5 times a second
  local dirty
  function M.Changed() dirty = true end

  local f = CreateFrame("Frame", "pfMetersParser", UIParent)
  -- (24 Dec 2026) while ClassicAPI's combat log is read (meters-clog.lua) the chat lines are not even delivered here
  function M.TextLines(on)
    if M.textOn == on then return end
    M.textOn = on
    for _, event in pairs(EVENTS) do if on then f:RegisterEvent(event) else f:UnregisterEvent(event) end end
    -- (ClassicAPI's combat log has every cast: SuperWoW's are not needed beside it)
    if M.castEvents then if on then f:RegisterEvent("UNIT_CASTEVENT") else f:UnregisterEvent("UNIT_CASTEVENT") end end
  end
  M.TextLines(true)
  f:RegisterEvent("PLAYER_REGEN_DISABLED")
  f:RegisterEvent("PLAYER_REGEN_ENABLED")
  -- SuperWoW's cast events: every cast of everyone near, with its target
  -- (the combat log misses many instant casts). Without SuperWoW the casts
  -- come from the log as before.
  local lc = pfUI.api and pfUI.api.libclient
  if (lc and lc.HasSuperWoW and lc.HasSuperWoW()) or SUPERWOW_VERSION then
    f:RegisterEvent("UNIT_CASTEVENT")
    M.castEvents = true
  end
  f:RegisterEvent("UNIT_INVENTORY_CHANGED")
  f:SetScript("OnEvent", function()
    if event == "PLAYER_REGEN_DISABLED" or event == "PLAYER_REGEN_ENABLED" then
      this.check = 0
      return
    end
    -- (procs) other gear: which item names which proc is looked up again
    if event == "UNIT_INVENTORY_CHANGED" then
      if arg1 == "player" then M.ForgetProcItems() end
      return
    end
    if event == "UNIT_CASTEVENT" then
      if M.clog then return end   -- ClassicAPI's combat log has every cast
      M.CastEvent(arg1, arg2, arg3, arg4)
      return
    end
    -- (ClassicAPI's combat log events carry all of this, exactly: the text lines step aside)
    if M.clog then return end
    M.Record(M.Read(event, arg1))
  end)

  pfUI.api.libclient.Every(f, .05, function()
    if (this.tick or 0) > GetTime() then return end
    this.tick = GetTime() + (tonumber(C.meters.refresh) or .1)
    -- once a second: everyone's damage and healing so far, for the charts
    -- (Details' "timed data for charts"); an hour at most
    if M.current and (this.sample or 0) <= GetTime() then
      this.sample = GetTime() + (M.current.step or 1)
      M.Sample(M.current)
    end
    -- the fight ends a second after the whole group left combat
    if (this.check or 0) <= GetTime() then
      this.check = GetTime() + 1
      if M.current and not GroupInCombat() and not M.forceCombat then M.EndFight()
      -- (pack to pack: no damage for C.meters.packgap seconds, 0 = off; never in a boss fight, where phases go quiet)
      elseif M.current and not M.current.boss and not M.forceCombat and (tonumber(C.meters.packgap) or 0) > 0
        and M.current.lastdmg and GetTime() - M.current.lastdmg >= tonumber(C.meters.packgap) then
        M.EndFight()
      end
    end
    -- forget stale cast starts / dispel casts / last spells
    if (this.clean or 0) <= GetTime() then
      this.clean = GetTime() + 10
      local old = GetTime() - 10
      for k, t in pairs(pendingStart) do if t < old then pendingStart[k] = nil end end
      for k, p in pairs(pendingDispel) do if p.t < old then pendingDispel[k] = nil end end
      for k, p in pairs(lastSpell) do if p.t < old then lastSpell[k] = nil end end
      local older = GetTime() - 60
      for k, p in pairs(lastHit) do if p.t < older then lastHit[k] = nil end end
      for k, p in pairs(lastCaster) do if p.t < older then lastCaster[k] = nil end end
      for k, t in pairs(cdSeen) do if t < older then cdSeen[k] = nil end end
      for k, s in pairs(castSeen) do if s.t < older then castSeen[k] = nil end end
      -- (22 Dec 2026, user: "FIND ANY OTHER LEAKS") people met: these kept everyone seen since login
      for k, t in pairs(procAt) do if t < older then procAt[k] = nil end end
      for k, t in pairs(recentCast) do if t < older then recentCast[k] = nil end end
      for k, p in pairs(M.lastOwn) do if p.t < older then M.lastOwn[k] = nil end end
      for k, w in pairs(M.who) do if (w.checked or 0) < older then M.who[k] = nil end end
      for k, u in pairs(unitcache) do if UnitName(u) ~= k then unitcache[k] = nil end end
      for k, ring in pairs(M.recent) do
        local e = ring[math.mod(ring.n - 1, 15) + 1]
        if not e or e.t < older then M.recent[k] = nil end
      end
      -- (an aura whose fade was never seen, after 10 minutes)
      for unit, list in pairs(open) do
        for name, o in pairs(list) do
          if GetTime() - o.start > 600 then list[name] = nil end
        end
        if not next(list) then open[unit] = nil end
      end
    end
    -- (16 Nov 2026, Wolfahrt: FPS drops in a 30-man raid) the windows used to redraw on every frame
    -- something was recorded - in a raid that is every frame, each window sorting and painting all its
    -- bars. Now at most every C.meters.refreshrate seconds (threat windows keep their instant path).
    if dirty and GetTime() >= (this.drawAt or 0) then
      this.drawAt = GetTime() + (tonumber(C.meters.refreshrate) or .3)
      dirty = nil
      for _, fn in pairs(M.callbacks) do fn() end
    end
  end)
  M.frame = f

  -- ---------------------------------------------------------------- kept over a relog
  -- (20 Dec 2026, Lobo: "I came out of MC and had a whole lot of data and i logged off for a bit, and lost it upon
  -- reloggin") Overall and the last fights go into pfUI_meterDB (per character) at logout and /reload, and come back
  -- at login. The file they share with pfUI's settings must stay well under what Lua 5.0 can load (262144 different
  -- values in one file, else the client drops the whole file - settings too), so only KEEPMAX values are kept: Overall
  -- first, then the newest fights, a fight that does not fit without its chart, then no older ones. The live tables are
  -- handed over, not copied (a copy would double the meters' memory on the way out).
  -- (21 Dec 2026, JCriterio: "The latest patch crashes my game after 5 seconds or so, memory access violation ...
  -- Reverting to 1.4.87 fixed it") the 1.12 client dies when its Lua memory nears 256 MB, and fights brought back on top
  -- of a full game can tip it. Half as many values kept, the fights come back LOAD_DELAY seconds after login (not in
  -- the middle of every addon starting), and only when Lua uses less than MEM_LOAD KB then; none are saved above
  -- MEM_SAVE KB (gcinfo).
  M.KEEPMAX = 50000
  M.LOAD_DELAY = 8
  M.MEM_LOAD = 150000
  M.MEM_SAVE = 190000
  function M.MemKB() return type(gcinfo) == "function" and (gcinfo() or 0) or 0 end
  -- (24 Dec 2026, Lobo: "your fights from last time were left out") gcinfo counts what waits to be cleaned up too, and a
  -- login makes a lot of it: over the limit it cleans up first, only what is really in use counts. nil = it fits
  function M.TooFull(limit)
    if M.MemKB() <= limit then return end
    if type(collectgarbage) == "function" then collectgarbage() end
    local kb = M.MemKB()
    return kb > limit and kb or nil
  end
  M.KEEPLINE = 150 -- samples of each fight's chart

  -- how many values a table holds; nil when it holds something that cannot be saved. Broken numbers (nan, inf) would
  -- make the saved file unreadable: 0 instead.
  local function Weigh(t, depth)
    if depth > 10 then return end
    local n = 1
    for k, v in pairs(t) do
      local kind = type(v)
      if kind == "table" then
        local w = Weigh(v, depth + 1)
        if not w then return end
        n = n + w
      elseif kind == "number" then
        if v ~= v or v > 1e300 or v < -1e300 then t[k] = 0 end
        n = n + 1
      elseif kind == "string" or kind == "boolean" then
        n = n + 1
      else
        return
      end
    end
    return n
  end

  -- at logout: plain table work only (a unit, frame or CVar call in PLAYER_LOGOUT can crash the client)
  function M.SaveLog()
    _G.pfUI_meterDB = nil
    if C.meters.keeplog == "0" or M.testOn then return end
    -- (logged out before the saved fights came back: they stay saved as they were)
    if M.waiting then _G.pfUI_meterDB, M.waiting = M.waiting, nil return end
    if M.TooFull(M.MEM_SAVE) then return end
    local cur = M.current
    if cur then
      -- logging out in the middle of a fight: it ends here
      local best, bestv = nil, 0
      for name, v in pairs(cur.enemies) do if v > bestv then best, bestv = name, v end end
      cur.name = cur.boss or best or cur.name
      cur.trash = not cur.boss
      M.overall.dur = (M.overall.dur or 0) + M.Duration(cur)
      M.current = nil
    end
    if table.getn(M.history) == 0 and not next(M.overall.actors) then return end
    local db = { v = 1, at = GetTime(), when = time(), zone = M.lastInstance, fights = {} }
    local left = M.KEEPMAX
    local w = Weigh(M.overall, 1)
    if w and w <= left then db.overall, left = M.overall, left - w end
    for _, seg in ipairs(M.history) do
      if not seg.test then
        seg.procseen = nil
        while seg.timeline and table.getn(seg.timeline) > M.KEEPLINE do
          local thin = {}
          for i = 1, table.getn(seg.timeline), 2 do table.insert(thin, seg.timeline[i]) end
          seg.timeline, seg.step = thin, (seg.step or 1) * 2
        end
        w = Weigh(seg, 1)
        if w and w > left and seg.timeline then
          seg.timeline, seg.step, seg.hasthreat = nil, nil, nil
          w = Weigh(seg, 1)
        end
        if w and w > left then break end
        if w then
          table.insert(db.fights, seg)
          left = left - w
        end
      end
    end
    _G.pfUI_meterDB = db
  end

  -- GetTime() starts again with the PC: every moment in a saved fight moves by the same step, so the clocks in the
  -- reports stay right and new fights add on to Overall
  local function Shift(seg, by, seen)
    seg.start, seg.last, seg.lastdmg = seg.start + by, (seg.last or seg.start) + by, nil
    for _, a in pairs(seg.actors) do
      a.lastact = nil
      for key in pairs(LISTS) do
        for _, e in ipairs(a[key] or {}) do
          if e.t and not seen[e] then
            seen[e] = true
            e.t = e.t + by
            for _, h in ipairs(type(e.log) == "table" and e.log or {}) do
              if h.t and not seen[h] then seen[h] = true h.t = h.t + by end
            end
          end
        end
      end
    end
  end

  local function Whole(seg)
    return type(seg) == "table" and type(seg.start) == "number" and type(seg.actors) == "table"
      and type(seg.enemies) == "table" and type(seg.foes) == "table" and type(seg.byspell) == "table"
  end

  function M.LoadLog()
    local db = _G.pfUI_meterDB
    _G.pfUI_meterDB = nil
    if C.meters.keeplog == "0" or type(db) ~= "table" or db.v ~= 1 or type(db.fights) ~= "table" then return end
    local full = M.TooFull(M.MEM_LOAD)
    if full then
      DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r meters: your fights from last time were left out - your add-ons use "
        .. math.floor(full / 1024) .. " MB of memory, over " .. math.floor(M.MEM_LOAD / 1024) .. " MB they are not brought back. /upsiperf map shows what uses it.")
      return
    end
    local ok = pcall(function()
      local by, seen = GetTime() - (db.at or 0), {}
      local keep, list = tonumber(C.meters.history) or 10, {}
      for _, seg in ipairs(db.fights) do
        if Whole(seg) and table.getn(list) < keep then
          Shift(seg, by, seen)
          table.insert(list, seg)
        end
      end
      if Whole(db.overall) then
        Shift(db.overall, by, seen)
        db.overall.name = "Overall"
        M.overall = db.overall
      end
      M.history = list
    end)
    if not ok then M.Reset() return end
    M.restored = true
    -- back in the same raid within the hour: not asked again whether to reset
    if db.when and time() - db.when < 3600 then M.lastInstance = db.zone end
    M.Changed()
  end
  -- held until a few seconds after login (M.waiting), then brought back
  M.waiting = _G.pfUI_meterDB
  _G.pfUI_meterDB = nil
  if M.waiting then
    local wait = CreateFrame("Frame")
    local due
    wait:RegisterEvent("PLAYER_ENTERING_WORLD")
    wait:SetScript("OnEvent", function() due = due or (GetTime() + M.LOAD_DELAY) end)
    wait:SetScript("OnUpdate", function()
      if not due or GetTime() < due then return end
      this:SetScript("OnUpdate", nil)
      this:UnregisterAllEvents()
      if not M.waiting then return end
      _G.pfUI_meterDB, M.waiting = M.waiting, nil
      M.LoadLog()
    end)
  end
  local out = CreateFrame("Frame")
  out:RegisterEvent("PLAYER_LOGOUT")
  out:SetScript("OnEvent", function() pcall(M.SaveLog) end)
end)
