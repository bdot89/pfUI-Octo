if UpsiUI_Skip then return end pfUI:RegisterModule("mcrunes", "vanilla", function ()
  -- pfUI Octo :: Molten Core runes (20 Dec 2026). Divinefail's MCRunes ("we often miss douses"), built in and fixed:
  --   * The rune is told by the douse's TARGET: SuperWoW gives the rune's GUID, and a game object's GUID carries its entry
  --     (Rune of Kress = 176956). Only without one, the last boss killed whose rune is still lit (no maps in dungeons).
  --   * Each rune is asked for when its boss dies, Rune of Kress also when the Molten Giant 0xF130002D8A00DD83 does
  --     (Big Ouwl, the author: the server keeps a spawn's GUID in every lockout, as Automarker relies on).
  --   * A new lockout is told by the game's lock number for Molten Core (GetSavedInstanceInfo), not by "a week without
  --     activity" (a Tuesday raid then a Monday raid kept last week's runes).
  --   * When the rune is unknown it says "a rune" and how to mark it, instead of naming a guessed one.
  --   * Someone who joins or reloads asks the raid for the runes done; marks, unmarks and resets go to everyone.
  -- Needs SuperWoW (UNIT_CASTEVENT) to see douses; without it, /douse mark. Settings C.mcrunes: enable, mode, ask.
  -- Progress in pfUI_cache.mcrunes[character]: doused[rune] = who, kills = { boss, ... }, asked[rune], lock, last.
  local MR = { PREFIX = "pfMCR", TOTAL = 7, ZONE = "Molten Core", pending = {}, lastCast = {} }
  pfUI.mcrunes = MR
  local function S() return C.mcrunes end

  MR.RUNES = {
    { name = "Rune of Kress", boss = "Magmadar" },
    { name = "Rune of Mohn",  boss = "Gehennas" },
    { name = "Rune of Blaz",  boss = "Garr" },
    { name = "Rune of Mazj",  boss = "Shazzrah" },
    { name = "Rune of Zeth",  boss = "Baron Geddon" },
    { name = "Rune of Theri", boss = "Golemagg the Incinerator" },
    { name = "Rune of Koro",  boss = "Sulfuron Harbinger" },
  }
  MR.BOSS = {}
  for _, r in ipairs(MR.RUNES) do MR.BOSS[r.boss] = r.name end
  -- Aqual / Eternal Quintessence - Dowse Molten Core Rune
  MR.SPELLS = { [21358] = true, [45304] = true }
  -- the runes' game object entries (pfQuest's object list)
  MR.ENTRY = { [176951] = "Rune of Koro", [176952] = "Rune of Zeth", [176953] = "Rune of Mazj", [176954] = "Rune of Theri",
    [176955] = "Rune of Blaz", [176956] = "Rune of Kress", [176957] = "Rune of Mohn" }
  -- (the rune the giant asks for: C.mcrunes.first, /douse first <rune>)
  MR.GIANT = "0xF130002D8A00DD83"
  function MR.GiantRune() return MR.Find(S().first) or "Rune of Kress" end
  local function Debug(msg) if MR.debug then DEFAULT_CHAT_FRAME:AddMessage("|cffff7f00Runes debug:|r " .. msg) end end
  -- a douse: one of the two spell numbers, or (a server with other numbers) a spell named "... Molten Core Rune"
  function MR.IsDouse(id)
    if MR.SPELLS[id] then return true end
    local name = SpellInfo and id and SpellInfo(id)
    return type(name) == "string" and string.find(name, "Molten Core Rune", 1, true) and true or false
  end
  -- a rune from its GUID: "0xF110" .. 6 hex digits of entry .. 6 of spawn
  function MR.FromGuid(guid)
    if type(guid) ~= "string" or string.len(guid) ~= 18 then return nil end
    return MR.ENTRY[tonumber(string.sub(guid, 7, 12), 16) or 0]
  end

  local function Print(msg) DEFAULT_CHAT_FRAME:AddMessage("|cffff7f00Runes:|r " .. msg) end

  function MR.DB()
    pfUI_cache.mcrunes = pfUI_cache.mcrunes or {}
    local me = UnitName("player") or "?"
    local d = pfUI_cache.mcrunes[me]
    if not d then
      d = {}
      pfUI_cache.mcrunes[me] = d
    end
    d.doused, d.kills, d.asked, d.last = d.doused or {}, d.kills or {}, d.asked or {}, d.last or 0
    return d
  end
  function MR.Count()
    local d, n = MR.DB(), 0
    for _, r in ipairs(MR.RUNES) do if d.doused[r.name] then n = n + 1 end end
    return n
  end
  function MR.Find(text)
    text = string.lower(text or "")
    if text == "" then return nil end
    for _, r in ipairs(MR.RUNES) do
      if string.find(string.lower(r.name), text, 1, true) or string.find(string.lower(r.boss), text, 1, true) then return r.name end
    end
  end
  function MR.InMC() return GetRealZoneText() == MR.ZONE end
  function MR.Reset(quiet)
    local d = MR.DB()
    d.doused, d.kills, d.asked, d.lock, d.last = {}, {}, {}, nil, time()
    MR.pending = {}
    if not quiet then Print("rune progress reset (0/" .. MR.TOTAL .. ").") end
  end

  -- the game's lock number for Molten Core, nil while not saved to one
  function MR.Lock()
    if not GetNumSavedInstances then return nil end
    for i = 1, GetNumSavedInstances() do
      local name, id = GetSavedInstanceInfo(i)
      if name == MR.ZONE and id then return tostring(id) end
    end
  end
  -- a different lock than the runes were counted in, or none while they were: a new lockout
  function MR.CheckLock()
    local d = MR.DB()
    local lock = MR.Lock()
    if lock then
      if d.lock and d.lock ~= lock then
        MR.Reset(true)
        Print("new Molten Core lockout - rune progress reset.")
      end
      d.lock = lock
    elseif d.lock and MR.InMC() then
      -- (in Molten Core and saved to none: the old lock ran out)
      MR.Reset(true)
      Print("new Molten Core lockout - rune progress reset.")
    elseif not d.lock and d.last > 0 and time() - d.last > 7 * 24 * 3600 then
      MR.Reset(true)
    end
  end

  local function Chat(msg)
    if GetNumRaidMembers() > 0 then SendChatMessage(msg, "RAID")
    elseif GetNumPartyMembers() > 0 then SendChatMessage(msg, "PARTY")
    else Print(msg) end
  end
  local function Sync(msg)
    if GetNumRaidMembers() > 0 then SendAddonMessage(MR.PREFIX, msg, "RAID")
    elseif GetNumPartyMembers() > 0 then SendAddonMessage(MR.PREFIX, msg, "PARTY") end
  end
  -- the raid leader posts at once, others a moment later, only if nobody else did (the "A:"/"Q:" message cancels it)
  local function Later() return IsRaidLeader() and 0 or (0.5 + math.random() * 1.5) end

  function MR.Mark(rune, who)
    local d = MR.DB()
    if d.doused[rune] then return false end
    d.doused[rune] = who or "?"
    d.last = time()
    return true
  end

  function MR.Ask(rune, boss)
    local d = MR.DB()
    if S().ask ~= "1" or not rune or d.doused[rune] or d.asked[rune] then return end
    d.asked[rune] = true
    MR.pending["Q:" .. rune] = { at = GetTime() + Later(), sync = "Q:" .. rune, rune = rune, ask = true,
      text = boss .. " is dead - please douse " .. rune .. "! (" .. MR.Count() .. "/" .. MR.TOTAL .. " done)" }
  end

  -- the rune of the last boss killed that is still lit
  function MR.Guess()
    local d = MR.DB()
    for i = table.getn(d.kills), 1, -1 do
      local rune = MR.BOSS[d.kills[i]]
      if rune and not d.doused[rune] then return rune end
    end
  end

  function MR.OnDouse(guid, now, target)
    if MR.lastCast[guid] and now - MR.lastCast[guid] < 3 then return end
    MR.lastCast[guid] = now
    local who = (UnitName(guid)) or "Someone"
    local rune = MR.FromGuid(target)
    if rune then Debug(who .. " doused " .. rune .. " (from its GUID " .. tostring(target) .. ")")
    else
      rune = MR.Guess()
      Debug(who .. " doused, target " .. tostring(target) .. ": " .. (rune and (rune .. " from the last boss killed") or "rune unknown"))
    end
    if not rune then
      -- (no boss of a lit rune killed yet: say so, never a made-up name)
      if S().mode ~= "off" then
        MR.pending["?:" .. guid] = { at = now + Later(), text = "A rune was doused by " .. who .. " (/douse mark <rune> to count it)." }
      else
        Print("a rune was doused by " .. who .. " - /douse mark <rune> to count it.")
      end
      return
    end
    if not MR.Mark(rune, who) then return end
    local msg = rune .. " doused by " .. who .. "! (" .. MR.Count() .. "/" .. MR.TOTAL .. ")"
    if MR.Count() == MR.TOTAL then msg = msg .. " All runes doused - Majordomo is up!" end
    if S().mode == "off" then
      Sync("A:" .. rune .. ":" .. who)
      Print(msg)
      return
    end
    MR.pending["A:" .. rune] = { at = now + ((S().mode == "on") and 0 or Later()), sync = "A:" .. rune .. ":" .. who, text = msg }
  end

  -- everything done as one addon message: "F:Rune of Kress=Name;Rune of Blaz=Name"
  function MR.State()
    local d, out = MR.DB(), {}
    for _, r in ipairs(MR.RUNES) do
      if d.doused[r.name] then table.insert(out, r.name .. "=" .. d.doused[r.name]) end
    end
    return "F:" .. table.concat(out, ";")
  end

  function MR.OnAddon(msg, sender)
    if sender == UnitName("player") then return end
    local d = MR.DB()
    local _, _, rune, who = string.find(msg, "^A:(.-):(.*)$")
    if rune then
      MR.pending["A:" .. rune], MR.pending["Q:" .. rune] = nil, nil
      MR.Mark(rune, who)
      return
    end
    local _, _, asked = string.find(msg, "^Q:(.+)$")
    if asked then
      MR.pending["Q:" .. asked] = nil
      d.asked[asked] = true
      return
    end
    local _, _, lit = string.find(msg, "^U:(.+)$")
    if lit then d.doused[lit] = nil return end
    if msg == "R" then MR.Reset(true) Print(sender .. " reset the rune count (0/" .. MR.TOTAL .. ").") return end
    if msg == "S?" then
      -- someone joined or reloaded: one answer, from whoever is first
      if MR.Count() > 0 then MR.pending["F"] = { at = GetTime() + Later(), sync = MR.State() } end
      return
    end
    local _, _, list = string.find(msg, "^F:(.*)$")
    if list then
      MR.pending["F"] = nil
      for pair in string.gfind(list, "[^;]+") do
        local _, _, r, w = string.find(pair, "^(.-)=(.*)$")
        if r then MR.Mark(r, w) end
      end
    end
  end

  -- the giant's death message has no GUID: look it up (SuperWoW takes a GUID as a unit)
  function MR.CheckGiant()
    if S().ask ~= "1" or not SUPERWOW_VERSION or not MR.InMC() then return end
    if UnitExists(MR.GIANT) and UnitIsDead(MR.GIANT) then MR.Ask(MR.GiantRune(), "Molten Giant") end
  end

  local f = CreateFrame("Frame")
  MR.frame = f
  local inside
  pfUI.api.libclient.Every(f, .1, function()
    if not next(MR.pending) then return end
    local now = GetTime()
    for k, p in pairs(MR.pending) do
      if now >= p.at then
        MR.pending[k] = nil
        if not (p.ask and MR.DB().doused[p.rune]) then
          if p.sync then Sync(p.sync) end
          if p.text then
            Chat(p.text)
            if p.ask then Chat(p.text) end -- (asks go twice, so they are not missed)
          end
        end
      end
    end
  end)
  f:RegisterEvent("PLAYER_ENTERING_WORLD")
  f:RegisterEvent("UPDATE_INSTANCE_INFO")
  f:RegisterEvent("UNIT_CASTEVENT")
  f:RegisterEvent("CHAT_MSG_COMBAT_HOSTILE_DEATH")
  f:RegisterEvent("CHAT_MSG_ADDON")
  local died = (type(UNITDIESOTHER) == "string" and string.find(UNITDIESOTHER, "%s", 1, true)) and UNITDIESOTHER or "%s dies."
  local DIES = string.gsub(string.gsub(died, "%.", "%%."), "%%s", "(.+)")
  f:SetScript("OnEvent", function()
    if S().enable ~= "1" then return end
    if event == "PLAYER_ENTERING_WORLD" then
      if RequestRaidInfo then RequestRaidInfo() end
      local was = inside
      inside = MR.InMC()
      if inside and not was then
        MR.CheckLock()
        Print("douses " .. (SUPERWOW_VERSION and "are seen" or "|cffff4040can't be seen without SuperWoW|r - /douse mark <rune>")
          .. ", " .. MR.Count() .. "/" .. MR.TOTAL .. " doused. /douse for the list.")
        Sync("S?")
      end
    elseif event == "UPDATE_INSTANCE_INFO" then
      MR.CheckLock()
    elseif event == "UNIT_CASTEVENT" then
      if arg3 == "CAST" and MR.InMC() and MR.IsDouse(arg4) then MR.OnDouse(arg1, GetTime(), arg2) end
    elseif event == "CHAT_MSG_COMBAT_HOSTILE_DEATH" then
      if not MR.InMC() then return end
      local _, _, mob = string.find(arg1 or "", "^" .. DIES .. "$")
      if mob and MR.BOSS[mob] then
        local d = MR.DB()
        table.insert(d.kills, mob)
        d.last = time()
        MR.Ask(MR.BOSS[mob], mob)
        if RequestRaidInfo then RequestRaidInfo() end -- (the first kill saves you to a lock)
      elseif mob == "Molten Giant" then
        MR.CheckGiant()
      end
    elseif event == "CHAT_MSG_ADDON" then
      if arg1 == MR.PREFIX then MR.OnAddon(arg2 or "", arg4) end
    end
  end)

  _G.SLASH_PFMCRUNES1, _G.SLASH_PFMCRUNES2 = "/douse", "/runes"
  SlashCmdList["PFMCRUNES"] = function(msg)
    if S().enable ~= "1" then
      Print("off - switch it on in Quality of Life > Raid Tools > Molten Core runes.")
      return
    end
    local _, _, cmd, rest = string.find(msg or "", "^%s*(%S*)%s*(.-)%s*$")
    cmd = string.lower(cmd or "")
    local d = MR.DB()
    if cmd == "reset" then
      MR.Reset()
      Sync("R")
    elseif cmd == "mark" or cmd == "unmark" then
      local rune = MR.Find(rest)
      if not rune then Print("which rune? A rune or its boss, e.g. /douse " .. cmd .. " garr") return end
      if cmd == "mark" then
        if MR.Mark(rune, UnitName("player")) then Sync("A:" .. rune .. ":" .. UnitName("player")) end
      else
        d.doused[rune] = nil
        Sync("U:" .. rune)
      end
      Print(rune .. (cmd == "mark" and " doused" or " lit again") .. " (" .. MR.Count() .. "/" .. MR.TOTAL .. ").")
    elseif cmd == "first" then
      local rune = MR.Find(rest)
      if rune then S().first = rune end
      Print("the Molten Giant's death asks for " .. MR.GiantRune() .. "  (/douse first <rune or boss>)")
    elseif cmd == "mode" then
      rest = string.lower(rest or "")
      if rest == "auto" or rest == "on" or rest == "off" then S().mode = rest end
      Print("say it: " .. S().mode .. "  (auto = leader first, on = always me, off = only my chat)")
    elseif cmd == "ask" then
      rest = string.lower(rest or "")
      if rest == "on" then S().ask = "1" elseif rest == "off" then S().ask = "0" end
      Print("ask for douses after kills: " .. (S().ask == "1" and "on" or "off") .. "  (/douse ask on|off)")
    elseif cmd == "debug" then
      MR.debug = not MR.debug
      Print("debug " .. (MR.debug and "on: each douse prints how its rune was found" or "off"))
    elseif cmd == "report" then
      Chat("Runes doused: " .. MR.Count() .. "/" .. MR.TOTAL)
    elseif cmd == "help" then
      Print("/douse - the seven runes and who doused them")
      Print("/douse report - the count in raid chat")
      Print("/douse mark <rune or boss> / unmark <rune or boss> - set one by hand")
      Print("/douse reset - start again (for everyone with UpsiUI)")
      Print("/douse mode auto|on|off - who posts; /douse ask on|off - ask after kills")
      Print("/douse first <rune> - the rune the Molten Giant's death asks for; /douse debug - how each rune was found")
      Print("Settings: Quality of Life > Raid Tools > Molten Core runes")
    else
      Print(MR.Count() .. "/" .. MR.TOTAL .. " doused" .. (SUPERWOW_VERSION and "" or " |cffff4040(no SuperWoW: douses can't be seen)|r") .. ". /douse help")
      for _, r in ipairs(MR.RUNES) do
        local by = d.doused[r.name]
        Print("  " .. r.name .. " (" .. r.boss .. "): " .. (by and ("|cff00ff00doused|r by " .. by) or "|cffff4040lit|r"))
      end
    end
  end
end)
