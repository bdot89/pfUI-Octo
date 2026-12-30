-- UpsiUI: "Overlap - no jumping" also drives SuperWoW's and ClassicAPI's own plate layout (modules/nameplates.lua; 30 Dec 2026, Khijazi)
local ok = octo_ok
local NP, E = pfUI.nameplates, pfUI.env
ok(NP and NP.Motion, "plate motion loaded")
if not (NP and NP.Motion) then return end
local keep = { overlap = pfUI_config.nameplates.overlap, cache = pfUI_cache.platemotion, g = rawget(E, "GetCVar"), s = rawget(E, "SetCVar"),
  api = rawget(_G, "C_CVar"), aura = rawget(_G, "C_UnitAuras") }
local cv, bits, writes = {}, {}, 0
E.GetCVar = function(n) if cv[n] == nil then error("Couldn't find CVar named '" .. n .. "'") end return cv[n] end
E.SetCVar = function(n, v) if cv[n] == nil then error("Couldn't find CVar named '" .. n .. "'") end cv[n] = v writes = writes + 1 end
_G.C_UnitAuras = _G.C_UnitAuras or {}
_G.C_CVar = { GetCVarBitfield = function(_, i) return bits[i] or false end, SetCVarBitfield = function(_, i, v) bits[i] = v writes = writes + 1 return true end }
local function Set(v) pfUI_config.nameplates.overlap = v NP.Motion() end
pfUI_cache.platemotion = nil
cv.NameplateMotion, bits[1] = "2", true
Set("0")
ok(writes == 0 and cv.NameplateMotion == "2", "switch off: a mode picked elsewhere is left alone")
Set("1")
ok(cv.NameplateMotion == "0" and not bits[1], "on: SuperWoW overlaps, ClassicAPI stacks nothing")
local n = writes
NP.Motion()
ok(writes == n, "nothing written again while it is right")
Set("0")
ok(cv.NameplateMotion == "2" and bits[1] and not bits[2] and not pfUI_cache.platemotion, "off again: both as they were")
cv.NameplateMotion = "0"
Set("1") Set("0")
ok(cv.NameplateMotion == "1", "it was on overlap already: off makes room the game's way")
cv.NameplateMotion = "0"
NP.MotionLogin()
ok(pfUI_config.nameplates.overlap == "1", "SuperWoW on overlap at login: the switch shows it")
Set("0")
NP.MotionLogin()
ok(pfUI_config.nameplates.overlap == "0" and cv.NameplateMotion == "1", "clicked off: plates make room, also after the next login")
cv, _G.C_CVar = {}, nil
ok(pcall(Set, "1") and pcall(Set, "0"), "without SuperWoW 2 or ClassicAPI: no error")
pfUI_config.nameplates.overlap, pfUI_cache.platemotion = keep.overlap, keep.cache
E.GetCVar, E.SetCVar, _G.C_CVar, _G.C_UnitAuras = keep.g, keep.s, keep.api, keep.aura
