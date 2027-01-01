-- UpsiUI: the DLL pages (modules/dll-options.lua) and what they switch on (modules/dll-extras.lua), run by tests\run.lua
local ok = octo_ok
local X, R, D = pfUI.dlloptions, pfUI.groundring, pfUI.mapdots
local O = pfUI.octoui and pfUI.octoui.Options
local W = pfUI.octoui and pfUI.octoui.W
ok(X and R and D and O, "the DLL pages are loaded")
if not (X and R and D and O) then return end
local KEYS = { "dlls", "dllsuper", "dllcapi", "dlltarget", "dllpad", "dllrings" }

-- ---- without one DLL: every page builds, nothing runs
ok(not R.f:IsShown() and not D.f:IsShown(), "off: no timer runs")
ok(not R.f:IsEventRegistered("PLAYER_TARGET_CHANGED") and not D.f:IsEventRegistered("PLAYER_ENTERING_WORLD"), "off: no events")

local keepGet, keepSet = rawget(_G, "GetCVar"), rawget(_G, "SetCVar")
local cv, writes = {}, {}
local function Names(cards) for _, c in ipairs(cards) do for _, r in ipairs(c[4]) do if r[4] and r[1] ~= "Clickthrough" then cv[r[1]] = r[4] end end end end
local function Mine(n) return rawget(cv, n) ~= nil end
_G.GetCVar = function(n)
  if Mine(n) then return cv[n] end
  if string.find(n, "^SoftTarget") or string.find(n, "^GamePad") or string.find(n, "^NP_Chat") then error("Couldn't find CVar named '" .. n .. "'") end
  return keepGet(n)
end
_G.SetCVar = function(n, v) writes[n] = v if Mine(n) then cv[n] = tostring(v) else return keepSet(n, v) end end
local function Build(key)
  if O.pages[key] then O.pages[key].frame:Hide() end
  O.pages[key] = nil
  local fine, err = pcall(O.Page, O, key)
  ok(fine, "the " .. key .. " page builds" .. (fine and "" or (": " .. tostring(err))))
  local seen, p = {}, O.pages[key]
  local n = 0
  for _, e in ipairs(W.index) do if e.page == p and e.label then seen[e.label] = e n = n + 1 end end
  return seen, n
end
for _, k in ipairs(KEYS) do Build(k) end

-- ---- every setting: a default its own list or slider knows, and a name of its own on the page
for name, cards in pairs({ super = X.SUPER, capi = X.CAPI, target = X.TARGET, pad = X.PAD }) do
  local bad, labels = {}, {}
  for _, c in ipairs(cards) do
    for _, r in ipairs(c[4]) do
      if labels[r[2]] then table.insert(bad, r[2] .. " twice") end
      labels[r[2]] = true
      if type(r[5]) == "table" then
        local hit
        for _, o in ipairs(r[5]) do if o[1] == r[4] then hit = true end end
        if not hit then table.insert(bad, r[2] .. ": default not in the list") end
      elseif r[5] then
        local v = tonumber(r[4])
        if not v or v < r[5] or v > r[6] or not r[7] or not r[8] then table.insert(bad, r[2] .. ": default off the slider") end
      end
    end
  end
  ok(table.getn(bad) == 0, name .. ": settings in order " .. table.concat(bad, "; "))
end

-- ---- with the DLLs: all rows there, normal = nothing changed
Names(X.SUPER) Names(X.CAPI) Names(X.TARGET) Names(X.PAD)
local want = { dllsuper = X.SUPER, dllcapi = X.CAPI, dlltarget = X.TARGET, dllpad = X.PAD }
for key, cards in pairs(want) do
  local seen = Build(key)
  local gone = {}
  for _, c in ipairs(cards) do for _, r in ipairs(c[4]) do if not r.show and not seen[r[2]] then table.insert(gone, r[2]) end end end
  ok(table.getn(gone) == 0, key .. ": every setting has its row " .. table.concat(gone, ", "))
  ok(X.Changed(cards) == 0, key .. ": as the game comes = nothing changed")
end
cv.SoftTargetEnemy, cv.targetNearestDistance = "3", "20"
ok(X.Changed(X.TARGET) == 2, "two changes are counted")
writes = {}
X.Defaults(X.TARGET)
local n = 0
for _ in pairs(writes) do n = n + 1 end
ok(n == 2 and cv.SoftTargetEnemy == "1" and cv.targetNearestDistance == "41", "Back to normal writes only what was changed")

local function Find(cards, name) for _, c in ipairs(cards) do for _, r in ipairs(c[4]) do if r[1] == name then return r end end end end
Find(X.CAPI, "test_cameraOverShoulder").set("1.5")
ok(cv.test_cameraOverShoulder == "1.5" and cv.CameraKeepCharacterCentered == "0", "the action camera lets the character off the middle")
Find(X.SUPER, "UncapSounds").set("1")
ok(writes.SoundSoftwareChannels == "64" and writes.SoundMaxHardwareChannels == "64", "more sounds: channels raised")
Find(X.SUPER, "UncapSounds").set("0")
ok(writes.SoundSoftwareChannels == "12", "and back")
do -- nameplate movement and our own Overlap are one switch
  local C = pfUI_config
  local had = C.nameplates.overlap
  Find(X.SUPER, "NameplateMotion").set("0")
  ok(C.nameplates.overlap == "1", "Overlap picked: ours is on")
  Find(X.SUPER, "NameplateMotion").set("2")
  ok(C.nameplates.overlap == "0" and cv.NameplateMotion == "2", "Smart picked: ours is off, the game's is set")
  C.nameplates.overlap = had
end
_G.GetCVar, _G.SetCVar = keepGet, keepSet

-- ---- the rings
local C = pfUI_config
local shapes, nid = {}, 0
local function Count() local k = 0 for _ in pairs(shapes) do k = k + 1 end return k end
_G.DP_AttachGroundShape = function(spec, unit) nid = nid + 1 shapes[nid] = { spec = spec, unit = unit } return nid end
_G.DP_UpdateGroundShape = function(id, spec) if shapes[id] then shapes[id].spec = spec return 1 end end
_G.DP_RemoveModel = function(id) shapes[id] = nil end
C.groundring.me = "1"
R.Apply()
ok(Count() == 1 and shapes[nid].spec.radius == 10 and shapes[nid].spec.dash, "a dashed ring of 10 yards round you")
C.groundring.me_radius = "30"
R.Apply()
ok(Count() == 1, "a new size: still one ring")
C.groundring.me_combat = "1"
R.Apply()
ok(Count() == 0 or UnitAffectingCombat("player"), "only in combat: gone outside it")
C.groundring.me, C.groundring.me_combat, C.groundring.me_radius = "0", "0", "10"
R.Apply()
ok(Count() == 0 and not R.f:IsEventRegistered("PLAYER_REGEN_DISABLED"), "off: no ring, no events")
ok(R.Spec("target").radius == 2 and R.Spec("target").r, "the target ring has a colour")
-- a DLL that raises an error must not take us along
_G.DP_AttachGroundShape = function() error("not in world") end
C.groundring.me = "1"
ok(pcall(R.Apply) and R.f:IsShown(), "the DLL says no: we wait and try again")
C.groundring.me = "0"
R.Apply()
R.f:Hide()
_G.DP_AttachGroundShape, _G.DP_UpdateGroundShape, _G.DP_RemoveModel = nil, nil, nil

-- ---- the dots
local kinds = {}
_G.SetUnitBlip = function() end
_G.SetObjectTypeBlip = function(kind, tex) kinds[kind] = tex end
if not D.Taken() then
  C.mapdots.mailbox = "red"
  D.Apply()
  ok(kinds.Mailbox and string.find(kinds.Mailbox, "red%.tga"), "mailboxes get a red dot")
  C.mapdots.mailbox = "off"
  D.Apply()
  ok(not kinds.Mailbox and not D.f:IsEventRegistered("PLAYER_ENTERING_WORLD"), "off: taken away, no events")
end
_G.SetUnitBlip, _G.SetObjectTypeBlip = nil, nil
for _, c in ipairs(D.COLOURS) do
  local f = io.open(octo_dir .. "/img/blips/" .. c[1] .. ".tga", "rb")
  ok(f, "a picture for " .. c[1])
  if f then f:close() end
end

-- ---- one tab in Quality of Life, a row of its own behind it
if O.groups then
  local function Tabs(page)
    O:Open(page)
    local t = {}
    for _, grp in ipairs(O.groups) do for _, b in ipairs(grp.buttons or {}) do if b:IsShown() then t[string.gsub(b.key or "", "^o:", "")] = true end end end
    return t
  end
  local q = Tabs("qolgeneral")
  ok(q.dlls and q.qolcursor and not q.dllsuper and not q.stunitxp, "Quality of Life: one DLLs tab, its pages behind it")
  local d = Tabs("dllsuper")
  ok(d.dlls and d.dllsuper and d.dllcapi and d.dlltarget and d.dllpad and d.dllrings and d.stnampower and d.stunitxp and d.qolgeneral and not d.qolcursor,
    "inside: the DLL pages and the way back")
  local st = Tabs("stdperf")
  ok(st.stdperf and st.stdlls and not st.stunitxp and not st.dlls, "Settings keeps its own")
  if Mock and Mock.Shot then
    local get = _G.GetCVar
    _G.GetCVar = function(n) if rawget(cv, n) ~= nil then return cv[n] end return get(n) end
    for _, k in ipairs({ "dlls", "dllsuper", "dllcapi", "dlltarget", "dllpad", "dllrings" }) do O:Select("o:" .. k) O:Rebuild(k)
      -- (the cards take their height on the next frames, as in game)
      for _ = 1, 8 do Mock.shotTick = (Mock.shotTick or 0) + 1 Mock.Run(O.pages[k].body, "OnUpdate", .05) end
      Mock.Shot("dll-" .. k, pfUI.gui) end
    _G.GetCVar = get
  end
end
for _, k in ipairs(KEYS) do if O.pages[k] then O.pages[k].frame:Hide() end O.pages[k] = nil end
