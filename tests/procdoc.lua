-- pfUI Octo: ProcDoc's "Lacerate is ready" at every target, mining, smelting (22 Dec 2026, Morlitanan), modules\addoncompat.lua.
-- A stand-in does what ProcDoc 2.5.10 does (ProcDoc itself is not loaded). Run by tests\run.lua.
local ok = octo_ok
local PD = pfUI.procdocfix
ok(PD and PD.Answer and PD.Hook, "ProcDoc fix loaded")
if not PD then return end
local keep = {}
for _, k in ipairs({ "IsUsableAction", "GetActionTexture", "GetActionText", "HasAction", "GetSpellName", "GetSpellCooldown", "GetTime",
  "C_Spell", "ProcDocActionFrame", "event" }) do keep[k] = rawget(_G, k) end
local spells, since, done = PD.SPELLS, PD.since, PD.done
PD.SPELLS = { spell_lacerate_1c = { "Lacerate", 4 } }
PD.since, PD.done, PD.book = {}, nil, nil
local now, can, cd, plain = 100, false, 0, false
_G.GetTime = function() return now end
_G.GetSpellName = function(i) if i == 1 then return "Lacerate" end end
_G.GetSpellCooldown = function() return cd > 0 and now or 0, cd, 1 end
_G.HasAction = function(s) return s == 5 or s == 7 or (plain and s == 9) end
_G.GetActionText = function(s) return s == 5 and "Lac" or nil end
_G.GetActionTexture = function(s)
  if s == 5 or (plain and s == 9) then return "Interface\\Icons\\Spell_Lacerate_1c" end
  if s == 7 then return "Interface\\Icons\\Other" end
end
_G.IsUsableAction = function(s) if s == 9 then return can and 1 or nil end return 1 end -- a macro: always yes
_G.C_Spell = { IsSpellUsable = function() return can end }
-- what ProcDoc does: up while its button is usable, its alert gone by itself after 4 s, asked again at every event
local shows, up, upAt = 0, false, 0
local f = CreateFrame("Frame")
_G.ProcDocActionFrame = f
f:SetScript("OnEvent", function()
  if up and now - upAt >= 4 then up = false end
  if IsUsableAction(5) then
    if not up then up, upAt, shows = true, now, shows + 1 end
  else up = false end
  if _G.event == "BAD" then error("theirs") end
end)
local game = _G.IsUsableAction
local function Do(n)
  for _ = 1, n do now = now + 1 f:GetScript("OnEvent")() end
end
Do(20)
ok(shows == 4 or shows == 5, "without the fix a macro pops again and again (" .. shows .. " times in 20 s)")
shows, up = 0, false
PD.Hook()
Do(20)
ok(shows == 0, "with it: targeting, mining, smelting say nothing")
can = true
Do(1)
ok(shows == 1 and up, "a real Lacerate shows at once")
Do(20)
ok(shows == 1 and not up, "once, and gone after its 4 seconds even if it can still be cast")
can = false
Do(1)
can = true
Do(1)
ok(shows == 2, "the next one shows again")
cd = 8
Do(1)
ok(not up, "cast: gone")
cd = 0
ok(_G.IsUsableAction == game, "every other add-on gets the game's own answer")
_G.event = "BAD"
local good = pcall(f:GetScript("OnEvent"))
ok(not good and _G.IsUsableAction == game, "an error of theirs leaves nothing behind")
_G.event = nil
PD.game = game
ok(PD.Answer(7) == 1, "other buttons as before")
_G.C_Spell = nil
PD.since = {}
can = false
ok(PD.Answer(5) == nil, "no ClassicAPI, only a macro: no alert")
plain, can = true, true
ok(PD.Answer(5) == 1, "no ClassicAPI: the spell's own button is asked")
PD.SPELLS, PD.since, PD.done, PD.book = spells, since, done, nil
for _, k in ipairs({ "IsUsableAction", "GetActionTexture", "GetActionText", "HasAction", "GetSpellName", "GetSpellCooldown", "GetTime",
  "C_Spell", "ProcDocActionFrame", "event" }) do rawset(_G, k, keep[k]) end
