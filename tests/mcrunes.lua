-- pfUI Octo: Molten Core runes (modules/mcrunes.lua), run by tests\run.lua.
-- (20 Dec 2026, Divinefail's MCRunes built in: each boss asks for its own rune, a new lock resets, no guessed names)
local ok = octo_ok
local MR = pfUI.mcrunes
ok(MR and MR.OnDouse and MR.CheckLock, "Molten Core runes loaded (pfUI.mcrunes)")
if MR then
  local S = pfUI_config.mcrunes
  ok(S and S.enable == "0" and S.mode == "auto" and S.ask == "0", "off by default (it posts in raid chat)")
  local keep = { zone = rawget(_G, "GetRealZoneText"), chat = rawget(_G, "SendChatMessage"), add = rawget(_G, "SendAddonMessage"),
    raid = rawget(_G, "GetNumRaidMembers"), lead = rawget(_G, "IsRaidLeader"), un = rawget(_G, "UnitName"), gt = rawget(_G, "GetTime"),
    ns = rawget(_G, "GetNumSavedInstances"), si = rawget(_G, "GetSavedInstanceInfo"), ev = rawget(_G, "event"),
    a1 = rawget(_G, "arg1"), a2 = rawget(_G, "arg2"), a3 = rawget(_G, "arg3"), a4 = rawget(_G, "arg4") }
  local said, synced, now, lock = {}, {}, 500, nil
  _G.GetRealZoneText = function() return "Molten Core" end
  _G.SendChatMessage = function(m) table.insert(said, m) end
  local envChat = rawget(pfUI.env, "SendChatMessage")
  pfUI.env.SendChatMessage = _G.SendChatMessage
  _G.SendAddonMessage = function(p, m) table.insert(synced, m) end
  _G.GetNumRaidMembers = function() return 20 end
  _G.IsRaidLeader = function() return 1 end
  _G.UnitName = function(u) if u == "player" then return "Me" end return "Dousy" end
  _G.GetTime = function() return now end
  _G.GetNumSavedInstances = function() return lock and 1 or 0 end
  _G.GetSavedInstanceInfo = function() return "Molten Core", lock end
  S.enable, S.ask = "1", "1"
  local onEv, onUp = MR.frame:GetScript("OnEvent"), MR.frame:GetScript("OnUpdate")
  local function Fire(e, a, b, c, d) _G.event, _G.arg1, _G.arg2, _G.arg3, _G.arg4 = e, a, b, c, d onEv() end
  local function Tick() now = now + 3 onUp() end
  local function Said(text) for _, m in ipairs(said) do if string.find(m, text, 1, true) then return true end end end
  MR.Reset(true)
  -- Magmadar asks for Rune of Kress (MCRunes never did: it waited for one giant's GUID)
  Fire("CHAT_MSG_COMBAT_HOSTILE_DEATH", "Magmadar dies.")
  Tick()
  ok(Said("Magmadar is dead - please douse Rune of Kress!"), "Magmadar's death asks for Rune of Kress")
  -- a douse after it: Rune of Kress, by name
  said = {}
  Fire("UNIT_CASTEVENT", "0xGUID1", nil, "CAST", 21358)
  Tick()
  ok(Said("Rune of Kress doused by Dousy! (1/7)"), "the douse is posted with the right rune and the count")
  ok(MR.DB().doused["Rune of Kress"] == "Dousy", "and counted")
  -- the douse's target is the rune itself: its GUID names it for certain, whatever boss died last
  said = {}
  Fire("UNIT_CASTEVENT", "0xGUID9", "0xF11002B33B00ABCD", "CAST", 21358)
  Tick()
  ok(Said("Rune of Blaz doused by Dousy! (2/7)"), "the rune is told by its GUID (176955 = Rune of Blaz)")
  MR.DB().doused["Rune of Blaz"] = nil
  ok(MR.FromGuid("0xF11002B33C00DD01") == "Rune of Kress" and MR.FromGuid("0xF130002D8A00DD83") == nil and MR.FromGuid(nil) == nil, "rune GUIDs read, anything else not")
  -- a douse with no boss of a lit rune down: "a rune", never a guessed name
  said = {}
  Fire("UNIT_CASTEVENT", "0xGUID2", nil, "CAST", 45304)
  Tick()
  ok(Said("A rune was doused by Dousy") and MR.Count() == 1, "an unknown rune is said as unknown, not counted under a guess")
  -- someone else's announcement counts here and stops our own post
  said = {}
  _G.IsRaidLeader = function() return nil end
  Fire("CHAT_MSG_COMBAT_HOSTILE_DEATH", "Garr dies.")
  MR.pending = {}
  Fire("UNIT_CASTEVENT", "0xGUID3", nil, "CAST", 21358)
  Fire("CHAT_MSG_ADDON", MR.PREFIX, "A:Rune of Blaz:Dousy", "RAID", "Leader")
  Tick()
  ok(not Said("Rune of Blaz doused") and MR.Count() == 2, "another pfUI Octo posted it first: counted, not posted twice")
  -- a newcomer asks, one of us answers with the whole list, and the newcomer takes it
  synced = {}
  Fire("CHAT_MSG_ADDON", MR.PREFIX, "S?", "RAID", "Newbie")
  Tick()
  local full
  for _, m in ipairs(synced) do if string.find(m, "^F:") then full = m end end
  ok(full and string.find(full, "Rune of Kress=Dousy", 1, true) and string.find(full, "Rune of Blaz=Dousy", 1, true), "the runes done go to someone who joins")
  ok(not string.find(full or "", "|", 1, true), "no | in addon messages")
  MR.Reset(true)
  Fire("CHAT_MSG_ADDON", MR.PREFIX, full, "RAID", "Other")
  ok(MR.Count() == 2, "and someone who joins takes them")
  -- the commands MCRunes has: first, mode, ask, debug; and a douse told by the spell's name
  local slash = SlashCmdList["PFMCRUNES"]
  slash("first garr")
  ok(MR.GiantRune() == "Rune of Blaz", "/douse first garr: the giant asks for Rune of Blaz")
  slash("first kress")
  slash("mode off") local m1 = S.mode slash("mode auto")
  slash("ask off") local a1 = S.ask slash("ask on")
  ok(m1 == "off" and S.mode == "auto" and a1 == "0" and S.ask == "1", "/douse mode and /douse ask set the options")
  slash("debug")
  ok(MR.debug, "/douse debug")
  slash("debug")
  local si = rawget(_G, "SpellInfo")
  _G.SpellInfo = function(id) if id == 99999 then return "Odd Quintessence - Dowse Molten Core Rune" end return "Fireball" end
  ok(MR.IsDouse(99999) and MR.IsDouse(21358) and not MR.IsDouse(133), "a douse by its spell number, or by its name")
  _G.SpellInfo = si
  -- a new lockout: the lock number changes
  lock = 111
  MR.CheckLock()
  ok(MR.Count() == 2 and MR.DB().lock == "111", "the lock is noted")
  lock = 222
  MR.CheckLock()
  ok(MR.Count() == 0, "a new lock number: a new lockout, count reset (Tuesday then Monday no longer carries over)")
  MR.Mark("Rune of Mohn", "X")
  lock = nil
  MR.CheckLock()
  ok(MR.Count() == 0, "in Molten Core and saved to no lock: the old one ran out, count reset")
  S.enable, S.ask = "0", "0"
  MR.Reset(true)
  MR.pending = {}
  _G.GetRealZoneText, _G.SendChatMessage, _G.SendAddonMessage, _G.GetNumRaidMembers = keep.zone, keep.chat, keep.add, keep.raid
  _G.IsRaidLeader, _G.UnitName, _G.GetTime, _G.GetNumSavedInstances, _G.GetSavedInstanceInfo = keep.lead, keep.un, keep.gt, keep.ns, keep.si
  pfUI.env.SendChatMessage = envChat
  _G.event, _G.arg1, _G.arg2, _G.arg3, _G.arg4 = keep.ev, keep.a1, keep.a2, keep.a3, keep.a4
end
