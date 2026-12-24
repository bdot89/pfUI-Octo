if UpsiUI_Skip then return end -- load pfUI environment
setfenv(1, pfUI:GetEnvironment())

--[[ libclient ]]--
-- What this client's DLLs add over the plain 1.12 API, behind one set of calls.
-- Every call checks that the DLL function is there and falls back to the plain
-- 1.12 answer (or nil) when it is not, so nothing needs SuperWoW, ClassicAPI or
-- nampower to work - they only make the data better.
--
--  libclient.GUID(unit)
--    The unit's GUID ("0x..."): ClassicAPI UnitGUID, nampower GetUnitGUID or
--    SuperWoW's second UnitExists return. nil without any of them.
--
--  libclient.Aura(unit, index, harmful, texture)
--    ClassicAPI's data for UnitBuff / UnitDebuff(unit, index):
--    name, duration, timeleft, caster, spellId, dispelType, stacks.
--    timeleft / caster are nil when the client did not see the cast.
--    `texture` (the plain UnitBuff texture) guards against index drift: on
--    Turtle-style servers extra debuffs can sit in buff slots, which the plain
--    UnitBuff counts as buffs and ClassicAPI does not.
--
--  libclient.Cast(unit)
--    ClassicAPI's cast or channel of a unit token or GUID:
--    name, texture, startMs, endMs, channel, notInterruptible, delayMs.
--
--  libclient.Distance(unit)
--    Yards from the player (centre to centre): ClassicAPI UnitDistanceSquared,
--    SuperWoW UnitPosition, UnitXP_SP3. nil when none can tell.
--
--  libclient.InRange(unit, yards)
--    true / false when a DLL can tell, nil when not (yards defaults to 40;
--    40 uses ClassicAPI's reach-aware UnitInRange).
--
--  libclient.Stealthed()
--    ClassicAPI IsStealthed(), nil without it.
--
--  libclient.PlayerAura(spellId)
--    true when ClassicAPI finds that spell id among the player's auras.

-- return instantly when another libclient is already active
if pfUI.api.libclient then return end

local libclient = {}

-- names of real unit tokens (C_Spell / C_UnitAuras raise "Unknown unit" on names)
local function IsToken(unit)
  if type(unit) ~= "string" then return nil end
  if pfValidUnits and pfValidUnits[unit] then return true end
  if string.find(unit, "^0x") or string.find(unit, "^nameplate%d+$") then return true end
  return nil
end
libclient.IsToken = IsToken

function libclient.HasSuperWoW()
  return SUPERWOW_VERSION and true or nil
end

function libclient.HasClassicAPI()
  return (C_UnitAuras or C_Spell) and true or nil
end

function libclient.GUID(unit)
  if not unit then return end
  if C_UnitAuras and _G.UnitGUID then
    local ok, guid = pcall(_G.UnitGUID, unit)
    if ok and guid and guid ~= "" then return guid end
  end
  if _G.GetUnitGUID then
    local ok, guid = pcall(_G.GetUnitGUID, unit)
    if ok and guid and guid ~= "" then return guid end
  end
  if SUPERWOW_VERSION then
    local _, guid = UnitExists(unit)
    if guid and guid ~= "" then return guid end
  end
end

function libclient.Aura(unit, index, harmful, texture)
  if not (C_UnitAuras and C_UnitAuras.UnitAura) or not IsToken(unit) or not index then return end
  local ok, name, icon, stacks, dtype, duration, expires, source, _, _, spellId =
    pcall(C_UnitAuras.UnitAura, unit, index, harmful and "HARMFUL" or "HELPFUL")
  if not ok or not name then return end
  if texture and icon and string.lower(icon) ~= string.lower(texture) then return end

  local timeleft
  if expires and expires > 0 and duration and duration > 0 then
    timeleft = expires - GetTime()
    if timeleft < 0 then timeleft = 0 end
  end

  local caster = source
  if caster and caster ~= "player" and UnitIsUnit(caster, "player") then caster = "player" end

  return name, duration, timeleft, caster, spellId, dtype, stacks
end

function libclient.Cast(unit)
  if not C_Spell or not IsToken(unit) then return end
  if C_Spell.UnitCastingInfo then
    local ok, name, _, texture, startMs, endMs, _, _, noint, _, _, delay = pcall(C_Spell.UnitCastingInfo, unit)
    if ok and name and startMs and endMs then return name, texture, startMs, endMs, nil, noint, delay end
  end
  if C_Spell.UnitChannelInfo then
    local ok, name, _, texture, startMs, endMs, _, noint = pcall(C_Spell.UnitChannelInfo, unit)
    if ok and name and startMs and endMs then return name, texture, startMs, endMs, true, noint end
  end
end

-- is UnitXP_SP3 here? (the game's own UnitXP returns experience, a number, for anything: only UnitXP SP3 knows its
-- build time, or answers "inSight" with true / false. brues-code's v90 has no "nop" command - testing with it took
-- everyone's SP3 for missing, 1 Nov 2026.) EVERY use of UnitXP("distanceBetween" ...) asks this first: 10 Dec 2026,
-- plates, OctoDoTs and Auto Attack took your experience for yards without the DLL.
function libclient.HasSP3()
  if libclient.hasSP3 == nil then
    local fn = _G.UnitXP
    if type(fn) ~= "function" then return false end
    local ok, t = pcall(fn, "version", "coffTimeDateStamp")
    if ok and type(t) == "number" and t > 1000000000 then
      libclient.hasSP3 = true
    elseif UnitExists("player") then
      local ok2, r = pcall(fn, "inSight", "player", "player")
      libclient.hasSP3 = ok2 and type(r) == "boolean"
    end
  end
  return libclient.hasSP3 and true or false
end

function libclient.Distance(unit)
  -- (1 Nov 2026, Fresnel: crash to desktop with UnitXP SP3, no log - a DLL
  -- reading a unit that is not there crashes outside Lua, where pcall cannot
  -- catch it: ask the DLLs only about units that exist)
  if not unit or not UnitExists(unit) then return end
  if C_UnitAuras and _G.UnitDistanceSquared then
    local ok, sq, checked = pcall(_G.UnitDistanceSquared, unit)
    if ok and checked and sq then return math.sqrt(sq) end
  end
  if SUPERWOW_VERSION and _G.UnitPosition then
    local x1, y1, z1 = _G.UnitPosition("player")
    local x2, y2, z2 = _G.UnitPosition(unit)
    if x1 and y1 and z1 and x2 and y2 and z2 then
      return ((x2 - x1)^2 + (y2 - y1)^2 + (z2 - z1)^2)^.5
    end
  end
  if libclient.HasSP3() then
    local ok, d = pcall(_G.UnitXP, "distanceBetween", "player", unit)
    if ok and type(d) == "number" and d >= 0 then return d end
  end
end

function libclient.InRange(unit, yards)
  yards = yards or 40
  if not unit or not UnitExists(unit) then return end
  if UnitIsUnit(unit, "player") then return true end
  if yards == 40 and C_UnitAuras and _G.UnitInRange then
    local ok, inrange, checked = pcall(_G.UnitInRange, unit)
    if ok and checked then return inrange and true or false end
  end
  local d = libclient.Distance(unit)
  if d then return d <= yards end
end

function libclient.Stealthed()
  if C_UnitAuras and _G.IsStealthed then
    local ok, s = pcall(_G.IsStealthed)
    if ok then return s and true or false end
  end
end

function libclient.PlayerAura(spellId)
  if not (C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID) or not spellId then return end
  local ok, data = pcall(C_UnitAuras.GetPlayerAuraBySpellID, spellId)
  return ok and data and true or nil
end

-- ---------------------------------------------------------------- 25 Oct 2026
-- (user: "I have updated classic api use this wherever we can"; shapes from
-- brues-code/ClassicAPI docs/API.md of that day - NOT seen in game yet)

--  libclient.ItemGUID(bag, slot) / libclient.ItemGUID(nil, invSlot)
--    The item instance's GUID ("0x..."): the very copy, through moves between
--    bags and the character. nil without ClassicAPI or for an empty place.
function libclient.ItemGUID(bag, slot)
  if not (C_Item and C_Item.GetItemGUID) then return end
  local loc = bag and { bagID = bag, slotIndex = slot } or { equipmentSlotIndex = slot }
  local ok, guid = pcall(C_Item.GetItemGUID, loc)
  if ok and guid and guid ~= "" then return guid end
end

--  libclient.IsBound(bag, slot)
--    true / false from ClassicAPI's soulbound bit; nil without it (the caller
--    reads the tooltip then).
function libclient.IsBound(bag, slot)
  if not (C_Item and C_Item.IsBound) then return end
  local ok, bound = pcall(C_Item.IsBound, { bagID = bag, slotIndex = slot })
  if ok then return bound and true or false end
end

--  libclient.LineOfSight(unit)
--    true / false when ClassicAPI can tell (terrain, buildings), nil when not.
function libclient.LineOfSight(unit)
  if not (C_UnitAuras and _G.UnitInLineOfSight) or not unit or not UnitExists(unit) then return end
  local ok, los = pcall(_G.UnitInLineOfSight, unit)
  if ok and los ~= nil then return los and true or false end
end

--  libclient.Copy(text [, plain])
--    Puts text on the Windows clipboard (ClassicAPI CopyToClipboard); plain =
--    without colour codes and links. Returns true when it was copied.
function libclient.Copy(text, plain)
  if not _G.CopyToClipboard or not text then return end
  local ok, n = pcall(_G.CopyToClipboard, text, plain and true or nil)
  return ok and n and n > 0 or nil
end

--  libclient.SwingEvents()
--    true when the client sends PLAYER_SWING (each reset of an attack timer,
--    arg1 = seconds to the next swing, arg2 = 0 main hand / 1 off hand / 2 ranged).
function libclient.SwingEvents()
  if not C_SwingTimer then return end
  if C_EventUtils and C_EventUtils.IsEventValid then
    local ok, valid = pcall(C_EventUtils.IsEventValid, "PLAYER_SWING")
    if ok and not valid then return end
  end
  return true
end

--  libclient.SpellIcon(spellId)
--    The spell's icon path: ClassicAPI C_Spell.GetSpellTexture, else SuperWoW
--    SpellInfo (name, rank, texture). nil when neither is there.
function libclient.SpellIcon(id)
  if not id then return end
  if C_Spell and C_Spell.GetSpellTexture then
    local ok, tex = pcall(C_Spell.GetSpellTexture, id)
    if ok and tex then return tex end
  end
  if SUPERWOW_VERSION and _G.SpellInfo then
    local ok, _, _, tex = pcall(_G.SpellInfo, id)
    if ok and tex then return tex end
  end
end

-- ---------------------------------------------------------------- ClassicAPI's change events
-- (17 Nov 2026, user: use the DLLs wherever they take work off the game.) ClassicAPI sends events for things
-- pfUI otherwise looks at on its own clock (casts, action range, moving, modifier keys). One frame registers
-- each once, counts what really arrives (libclient.Seen: the /pfperf events probe) and hands it on.
--
--  libclient.On(event, fn)   fn(event, arg1, arg2, arg3, arg4) on each one (registered on first use)
--  libclient.Seen(event)     how many have arrived since login (nil = none yet: keep the old way)
libclient.seen, libclient.subs = {}, {}
libclient.startAt = GetTime and GetTime() or 0
local hub = CreateFrame("Frame", "pfClientEvents")
libclient.hub = hub
hub:SetScript("OnEvent", function()
  local ev = _G.event
  libclient.seen[ev] = (libclient.seen[ev] or 0) + 1
  local list = libclient.subs[ev]
  if not list then return end
  for i = 1, table.getn(list) do list[i](ev, _G.arg1, _G.arg2, _G.arg3, _G.arg4) end
end)
function libclient.On(ev, fn)
  local list = libclient.subs[ev]
  if not list then
    list = {}
    libclient.subs[ev] = list
    pcall(hub.RegisterEvent, hub, ev)
  end
  table.insert(list, fn)
end
function libclient.Seen(ev) return libclient.seen[ev] end

-- ---------------------------------------------------------------- one clock for everything that is not drawn every frame
--  libclient.Every(frame, secs, fn)
--    Runs fn every secs seconds while the frame can be seen, with `this` = the frame and arg1 = the seconds since its
--    last run, as an OnUpdate has them. libclient.Stop(frame) ends it.
--  (22 Dec 2026, user: "deep search and find EVERY SINGLE LEAK AND PLACE WE CAN CUT MEMORY AND PROCESSOR WORK") some 160
--  parts were called on every single frame, nearly all of them only to ask "is it time yet?" and go. Now one frame,
--  pfUIClock, asks that once for all of them; with ClassicAPI and without. The parts are spread over the frames, so they
--  do not all come due on the same one.
local function Report(err)
  local h = _G.geterrorhandler and _G.geterrorhandler()
  if h then h(err) elseif DEFAULT_CHAT_FRAME then DEFAULT_CHAT_FRAME:AddMessage("|cffff5555UpsiUI|r " .. tostring(err)) end
end
-- how it stays cheap with 130 parts on it: a ring of 128 places, each a sixtieth of a second. A part hangs at the place
-- of its next turn, so a frame only touches the parts due now, never the others.
local RING, RATE = 128, 60
local jobs, ring, done = {}, {}, 0
-- (time is counted from the login, not from when the PC was started: small numbers stay exact)
local base = GetTime and GetTime() or 0
for i = 0, RING - 1 do ring[i] = false end
libclient.jobs = jobs
local floor, mod, pcall = math.floor, math.mod, pcall
local function Place(j)
  local k = floor(j.at * RATE) + 1
  if k <= done then k = done + 1 elseif k >= done + RING then k = done + RING - 1 end
  k = mod(k, RING)
  j.nxt = ring[k]
  ring[k] = j
end
local clock = CreateFrame("Frame", "pfUIClock")
libclient.clock = clock
clock:Hide()
clock:SetScript("OnUpdate", function()
  local now = GetTime() - base
  local tick = floor(now * RATE)
  if tick == done then return end
  if tick < done then
    -- (the time went back: never in the game, often in the tests)
    base, now, done = base + now, 0, 0
    for i = 0, RING - 1 do ring[i] = false end
    for _, j in ipairs(jobs) do
      if j.at < 1e6 then j.at = 0 end
      j.last = false
      Place(j)
    end
    return
  end
  -- the places since the last frame, never more than once round
  local places = tick - done
  if places > RING then places = RING end
  done = tick
  local G = _G
  local keepThis, keepArg = G.this, G.arg1
  -- (never write to a for loop's own counter: the game's Lua 5.0 counts on with it, so this ran for ever and froze
  -- the login, 22 Dec 2026. The test host keeps its own counter and cannot show it: tests\loopvars.lua looks for it)
  for i = 1, places do
    local k = mod(tick - places + i, RING)
    local j = ring[k]
    ring[k] = false
    while j do
      local nxt = j.nxt
      local f = j.frame
      -- (a stopped one is not hung up again)
      if f.octoJob == j then
        local at = j.at
        if at <= now then
          -- (its place between the others: set once, after the first run)
          at = at + j.secs
          if at <= now then at = now + (j.spread or j.secs) end
          j.at, j.spread = at, false
          if f:IsVisible() then
            local last = j.last
            G.this, G.arg1 = f, last and last < now and now - last or 0
            j.last = now
            local good, err = pcall(f.octoEvery)
            if not good then Report(err) end
          elseif j.secs < .1 then
            -- (hidden: ten looks a second are enough to see it come back)
            j.at = now + .1
          end
        end
        if f.octoJob == j then
          -- (Place, written out: this is the part that runs a thousand times a second)
          local n = floor(j.at * RATE) + 1
          if n <= tick then n = tick + 1 elseif n >= tick + RING then n = tick + RING - 1 end
          n = mod(n, RING)
          j.nxt = ring[n]
          ring[n] = j
        end
      end
      j = nxt
    end
  end
  G.this, G.arg1 = keepThis, keepArg
end)
function libclient.Every(frame, secs, fn)
  if not frame or not fn then return end
  frame.octoEvery = fn
  local j = frame.octoJob
  if j then
    j.secs = secs
  else
    j = { frame = frame, secs = secs, at = 0, last = false, spread = false, nxt = false }
    frame.octoJob = j
    table.insert(jobs, j)
    j.spread = secs * (.5 + .5 * mod(table.getn(jobs) * .618, 1))
    Place(j)
  end
  frame:SetScript("OnUpdate", nil)
  clock:Show()
end
-- its next turn within two seconds (once round the ring), not when it is due; with secs: that many seconds from now
function libclient.Soon(frame, secs)
  local j = frame and frame.octoJob
  if j then j.at = secs and GetTime() - base + secs or 0 end
end
function libclient.Stop(frame)
  local j = frame and frame.octoJob
  if not j then return end
  frame.octoJob, frame.octoEvery = nil, nil
  for i = 1, table.getn(jobs) do if jobs[i] == j then table.remove(jobs, i) break end end
end

-- ---------------------------------------------------------------- moving and standing (ClassicAPI)
--  libclient.Moving()  true / false from PLAYER_STARTED_MOVING / STOPPED_MOVING, nil until one has arrived
libclient.On("PLAYER_STARTED_MOVING", function() libclient.moving = true end)
libclient.On("PLAYER_STOPPED_MOVING", function() libclient.moving = false end)
function libclient.Moving() return libclient.moving end

-- (24 Dec 2026, 100 adds: 129 KB of garbage a frame, most of it these lists, a new table for every aura of every plate)
-- ClassicAPI's C_UnitAuras.GetUnitAuras(unit, filter) into buf, a table of the caller's that is filled again each time;
-- nil without ClassicAPI. An older ClassicAPI may not know buf: the first list with auras in it is read both ways, and
-- unless they agree the plain call stays. What is in buf is only good until the next call with it.
local aurasOf, aurasReuse
function libclient.UnitAuras(unit, filter, buf)
  local get = C_UnitAuras and C_UnitAuras.GetUnitAuras
  if not get then return end
  if get ~= aurasOf then aurasOf, aurasReuse = get, nil end
  if aurasReuse and buf then
    local ok, list = pcall(get, unit, filter, nil, nil, nil, buf)
    if ok and type(list) == "table" then return list end
    return
  end
  local ok, list = pcall(get, unit, filter)
  if not ok or type(list) ~= "table" then return end
  if aurasReuse == nil and buf and type(list[1]) == "table" and list[1].spellId then
    local ok2, again = pcall(get, unit, filter, nil, nil, nil, buf)
    local same = ok2 and again == buf and table.getn(buf) == table.getn(list)
    for i = 1, same and table.getn(list) or 0 do
      if type(buf[i]) ~= "table" or buf[i].spellId ~= list[i].spellId or buf[i].name ~= list[i].name then same = false end
    end
    aurasReuse = same and true or false
  end
  return list
end

-- add libclient to pfUI API
pfUI.api.libclient = libclient
