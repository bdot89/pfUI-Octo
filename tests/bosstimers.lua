-- pfUI Octo: world boss timers (modules/bosstimers.lua), run by tests\run.lua.
local ok = octo_ok
local BT = pfUI.bosstimers
ok(BT and BT.Receive and BT.Dead, "world boss timers loaded (pfUI.bosstimers)")
if BT then
  local S = pfUI_config.bosstimers
  local names = { "GetGuildInfo", "IsInGuild", "GetRealmName", "GetRealZoneText", "SendAddonMessage", "UnitName", "GetTime", "time",
    "UnitIsPlayer", "UnitPlayerControlled", "UnitIsDead", "event", "arg1", "arg2", "arg3", "arg4" }
  local keep, keepEnv = {}, {}
  for _, n in ipairs(names) do keep[n], keepEnv[n] = rawget(_G, n), rawget(pfUI.env, n) end
  local keepCache, keepS = pfUI_cache.bosstimers, { S.enable, S.window, S.tell }
  local function Put(n, v) _G[n] = v if keepEnv[n] ~= nil then pfUI.env[n] = v end end
  local guild, zone, target, now, clock, sent = "Alpha", "Azshara", nil, 1000000, 5000, {}
  Put("GetGuildInfo", function() return guild end)
  Put("IsInGuild", function() return guild and 1 or nil end)
  Put("GetRealmName", function() return "Realm" end)
  Put("GetRealZoneText", function() return zone end)
  Put("SendAddonMessage", function(p, m, c) table.insert(sent, { p, m, c }) end)
  Put("UnitName", function(u) if u == "player" then return "Me" end return target end)
  Put("GetTime", function() return clock end)
  Put("time", function() return now end)
  for _, n in ipairs({ "UnitIsPlayer", "UnitPlayerControlled", "UnitIsDead" }) do Put(n, function() return nil end) end
  pfUI_cache.bosstimers = nil
  S.enable, S.window, S.tell = "1", "1", "0"
  BT.Apply()
  local function Run(n) for i = 1, n do clock = clock + 1 now = now + 1 BT.Tick() end end
  local function Kills() local d = BT.Store() return d and d.kills or {} end

  Run(25)
  ok(sent[1] and sent[1][2] == "Q" and sent[1][3] == "GUILD" and table.getn(sent) == 1, "asks the guild once after login")
  sent = {}
  BT.Dead("Azuregos dies.")
  Run(3)
  ok(Kills().azuregos and sent[1] and string.find(sent[1][2], "^K%^azuregos%^%d%^Me%^0%^0$"), "a kill is noted and told")
  BT.Dead("Azuregos is slain by Someone!")
  Run(2)
  ok(table.getn(sent) == 1, "the same kill is told once")
  zone = "Ruins of Ahn'Qiraj"
  BT.Dead("Kurinnaxx dies.")
  BT.Dead("Moonkin dies.")
  ok(not Kills().kurinnaxx and not Kills().moo, "the raid's Kurinnaxx and a Moonkin are no world bosses")
  for _, m in ipairs(sent) do ok(m[3] == "GUILD" and not string.find(m[2], "|", 1, true), "only ever to the guild: " .. m[2]) end

  -- from others: guild chat only, and only what makes sense
  BT.Receive("K^kazzak^60^Bob^72^96", "PARTY", "Bob")
  BT.Receive("K^kazzak^60^Bob^72^96", "RAID", "Bob")
  ok(not Kills().kazzak, "nothing is taken from party or raid")
  BT.Receive("K^kazzak^99999999^Bob^0^0", "GUILD", "Bob")
  BT.Receive("K^nobody^60^Bob^0^0", "GUILD", "Bob")
  BT.Receive("K^kazzak^60^|cffff0000x^0^0", "GUILD", "Bob")
  ok(not Kills().kazzak, "nonsense is refused")
  BT.Receive("K^kazzak^3600^Bob^72^96", "GUILD", "Bob")
  local d = BT.Store()
  ok(d.kills.kazzak and d.kills.kazzak.by == "Bob" and d.win.kazzak[1] == 72, "a guild member's kill comes with its respawn times")
  ok((BT.State(d.kills.kazzak, d.win.kazzak, now)) == "in 2d 23h", "counts to the earliest: " .. (BT.State(d.kills.kazzak, d.win.kazzak, now)))
  ok(string.find((BT.State(d.kills.kazzak, d.win.kazzak, now + 80 * 3600)), "^can be up"), "then says it can be up")
  ok((BT.State(d.kills.kazzak, d.win.kazzak, now + 200 * 3600)) == "should be up", "then that it should be")
  ok((BT.State(d.kills.azuregos, nil, now + 7200)) == "dead for 2h 0m", "without times: how long it is dead")

  -- a question: everyone waits, and stays quiet when another said it
  sent = {}
  BT.Receive("Q", "GUILD", "Newbie")
  BT.Receive("K^kazzak^" .. (now - d.kills.kazzak.t) .. "^Bob^72^96", "GUILD", "Bob")
  Run(20)
  ok(table.getn(sent) == 1 and string.find(sent[1][2], "^K%^azuregos"), "answers only what nobody else has said")

  -- alive, then taken out
  zone, target = "Blasted Lands", "Lord Kazzak"
  _G.event = "PLAYER_TARGET_CHANGED"
  now = now + 100 * 3600
  BT.events:GetScript("OnEvent")()
  ok(string.find((BT.State(Kills().kazzak, d.win.kazzak, now)), "^up, seen"), "seen alive")
  ok(BT.List(now)[1].key == "kazzak" and BT.frame:IsShown(), "on top of the list, window shown")
  BT.Remove("kazzak")
  BT.Receive("K^kazzak^7200^Bob^72^96", "GUILD", "Bob")
  ok(not Kills().kazzak, "taken out: an old one does not come back from others")
  BT.Receive("K^kazzak^0^Bob^72^96", "GUILD", "Bob")
  now = now + 5
  BT.Receive("K^kazzak^0^Bob^72^96", "GUILD", "Bob")
  ok(Kills().kazzak, "a new kill does")

  -- another guild: a clean page, and nothing waiting goes to it
  sent = {}
  BT.Receive("Q", "GUILD", "Newbie")
  BT.Dead("Teremus the Devourer dies.")
  guild = "Beta"
  ok(not next(Kills()) and not BT.out[1], "a new guild gets none of the old one's timers")
  Run(20)
  ok(table.getn(sent) == 0, "and nothing of the old guild is sent to it")
  guild = nil
  BT.Dead("Teremus the Devourer dies.")
  Run(3)
  ok(table.getn(sent) == 0, "no guild: nothing kept, nothing sent")
  guild = "Alpha"
  S.enable = "0"
  BT.Apply()
  ok(not BT.frame:IsShown() and not BT.events.octoJob, "off: no window, no clock")

  pfUI_cache.bosstimers = keepCache
  S.enable, S.window, S.tell = keepS[1], keepS[2], keepS[3]
  for _, n in ipairs(names) do _G[n] = keep[n] if keepEnv[n] ~= nil then pfUI.env[n] = keepEnv[n] end end
  BT.id = nil
  BT.Apply()
end
