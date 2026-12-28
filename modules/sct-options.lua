if UpsiUI_Skip then return end pfUI:RegisterModule("sct-options", "vanilla", function ()
-- pfUI Octo :: combat text options
-- OctoBG's combat text pages (its SCTOptions.lua, the user's own addon) as
-- they were in OctoBG, in pfUI's window: basics, the five scroll areas,
-- nameplates (and teammates' damage on them), crits and sounds, every message
-- type in one grid (on, colour, where it scrolls from, always-crit, big,
-- sound), text and filters (formats, buff / proc / cooldown lists). Every
-- page's ON / OFF switch is combat text's master switch.
-- User, 20 Oct 2026: "PLEASE GET SCROLLING COMBAT TEXT OPTION PANEL IT WAS IN
-- OCTO BG". The threat page stays in OctoBG (Setup > Threat label).

local B = pfUI.sctB
local CT = B and B.SCT
local OU = pfUI.octoui
local W = OU and OU.W
local O = OU and OU.Options
if not CT or not W or not O or not O.AddPage then return end
-- (21 Dec 2026, Nyctanassa: sct-options.lua:182 "index field db" while typing in Find a setting)
-- combat text did not start (module off or failed): the pages and the search
-- still read B.db, so give them the saved settings with every default filled
local function EnsureDB()
  if B.db and B.db.sct then return end
  if type(pfUI_config.sct) ~= "table" then pfUI_config.sct = {} end
  local function F(dst, src)
    for k, v in pairs(src or {}) do
      if type(v) == "table" then
        if type(dst[k]) ~= "table" then dst[k] = {} end
        F(dst[k], v)
      elseif dst[k] == nil then dst[k] = v end
    end
  end
  F(pfUI_config.sct, B.DEFAULTS and B.DEFAULTS.sct)
  B.db = B.db or { pos = {}, locked = true }
  B.db.sct = pfUI_config.sct
end
EnsureDB()
local U = B.U
local BUILD = {}
local Chk, Sld, Drop, Pct, Px, On = O.Chk, O.Sld, O.Drop, O.Pct, O.Px, O.On

-- the message groups; OctoBG's alerts only while OctoBG is installed
local function GROUPS()
  local out = {}
  for _, grp in ipairs(CT.GROUPS) do
    if grp[1] ~= "obg" or IsAddOnLoaded("OctoBG") then table.insert(out, grp) end
  end
  return out
end

-- every default the settings table lacks (the Defaults button)
local function Fill(dst, src)
  for k, v in pairs(src) do
    if type(v) == "table" then
      if type(dst[k]) ~= "table" then dst[k] = {} end
      Fill(dst[k], v)
    elseif dst[k] == nil then
      dst[k] = v
    end
  end
end

local function DB() return B.db.sct end
local function PL() return B.db.sct.plates end
local SayRows
local function Sec1(v) return string.format("%.1f s", v) end
local function Times(v) return string.format("%.2fx", v) end

-- Where a message can go: the screen areas and the nameplate.
local function Wheres(withPlate, withHide)
  CT:Order()
  local list = {}
  for i = 1, table.getn(CT.AREA_ORDER) do
    local k = CT.AREA_ORDER[i]
    table.insert(list, { key = k, label = CT.AREA_LABEL[k] })
  end
  if withPlate then table.insert(list, { key = "plate", label = "Nameplate" }) end
  if withHide then table.insert(list, { key = "hide", label = "Nowhere (hide)" }) end
  return list
end

-- The master switch on every combat text page: off hands the game's own numbers back.
local MASTER = { function() return CT.IsOn() end, function(v) CT:SetEnabled(v) end,
                 "Combat text on or off. Off: UpsiUI shows none, and the game's own numbers are as they were before. Same on every combat text page." }

-- (16 Nov 2026, user: "it should be clear if we have name plate or scrolling enabled or a mixture ... the settings
-- together and easy to see") Where text goes is each message's own setting (Messages page); these read it back as
-- one of three setups and set one in a click.
local DMG = { "outMelee", "outSpell", "outDot", "outPet", "outTotem", "outShield", "outMiss" }
local HEALS = { "outHeal", "outHot" }
local SHORT = { ["in"] = "damage you take", heal = "heals and power you get", out = "your damage", outheal = "your healing",
                warn = "alerts", reward = "rewards", obg = "OctoBG alerts" }
-- every place in use: place -> { n = messages, groups = { "your damage", ... } } (messages switched on only)
function CT.Usage()
  -- (26 Nov 2026, Wolfahrt: Find a setting threw line 88 every key press) combat text switched off: no B.db
  if not (B.db and B.db.sct and B.db.sct.events) then return {} end
  local ev, use = B.db.sct.events, {}
  for _, e in ipairs(CT.EVENTS) do
    local s = ev[e.key]
    if s and s.on and (e.group ~= "obg" or IsAddOnLoaded("OctoBG")) then
      local u = use[s.area or "out"] or { n = 0, groups = {}, seen = {} }
      use[s.area or "out"] = u
      u.n = u.n + 1
      if not u.seen[e.group] then
        u.seen[e.group] = true
        table.insert(u.groups, SHORT[e.group] or e.group)
      end
    end
  end
  return use
end
local function AreaOf(key)
  local s = B.db and B.db.sct and B.db.sct.events and B.db.sct.events[key]
  return s and s.area
end
-- "plates" | "screen" | "mix" | "own"
function CT.Setup()
  local dmgP, healP, other = true, true, false
  for _, k in ipairs(DMG) do if AreaOf(k) ~= "plate" then dmgP = false end end
  for _, k in ipairs(HEALS) do if AreaOf(k) ~= "plate" then healP = false end end
  local anyP = false
  for _, e in ipairs(CT.EVENTS) do
    local a = AreaOf(e.key)
    if a == "plate" then
      anyP = true
      local isD, isH = false, false
      for _, k in ipairs(DMG) do if k == e.key then isD = true end end
      for _, k in ipairs(HEALS) do if k == e.key then isH = true end end
      if not isD and not isH then other = true end
    end
  end
  if not anyP then return "screen" end
  if other then return "own" end
  if dmgP and healP then return "plates" end
  if dmgP then return "mix" end
  return "own"
end
function CT.SetSetup(which)
  local ev = B.db.sct.events
  local def = B.DEFAULTS.sct.events
  for _, e in ipairs(CT.EVENTS) do
    local s = ev[e.key]
    if s then
      local isD, isH = false, false
      for _, k in ipairs(DMG) do if k == e.key then isD = true end end
      for _, k in ipairs(HEALS) do if k == e.key then isH = true end end
      if isD then
        s.area = (which == "screen") and "out" or "plate"
      elseif isH then
        s.area = (which == "plates") and "plate" or "out"
      elseif s.area == "plate" then
        -- anything else on a plate goes back to its own screen area
        s.area = (def[e.key] and def[e.key].area ~= "plate" and def[e.key].area) or "out"
      end
    end
  end
  -- an area messages now go to is switched on
  for area in pairs(CT.Usage()) do
    local a = B.db.sct.areas[area]
    if a and not a.enabled then a.enabled = true CT:PlaceArea(area) end
  end
end
-- (22 Dec 2026, user: "2 options. OVER NAMEPLATES / SCROLLING AREAS") where your damage shows. Only what stands on the
-- other side moves, and it comes back to the area it had.
function CT.OnPlates()
  for _, k in ipairs(DMG) do if AreaOf(k) == "plate" then return true end end
  return false
end
function CT.SetWhere(plates)
  local db = B.db.sct
  db.was = db.was or {}
  for _, k in ipairs(DMG) do
    local s = db.events[k]
    if s and plates and s.area ~= "plate" then
      db.was[k], s.area = s.area, "plate"
    elseif s and not plates and s.area == "plate" then
      s.area = db.was[k] and db.areas[db.was[k]] and db.was[k] or "out"
    end
  end
  for _, k in ipairs(HEALS) do
    local s = db.events[k]
    if s and not plates and s.area == "plate" then
      db.was[k], s.area = "plate", "out"
    elseif s and plates and db.was[k] == "plate" then
      db.was[k], s.area = nil, "plate"
    end
  end
  for area in pairs(CT.Usage()) do
    local a = db.areas[area]
    if a and not a.enabled then a.enabled = true CT:PlaceArea(area) end
  end
end
local SETUPS = {
  { "plates", "On nameplates", "Your damage and your heals rise from whoever you hit or heal. What happens to you (damage taken, "
    .. "heals you get, alerts) still shows on screen near your character." },
  { "mix", "Mix", "Your damage rises from the enemy you hit; your heals and everything else scroll on screen. (The default.)" },
  { "screen", "Scrolling on screen", "Everything scrolls in the screen areas, nothing on nameplates - like the classic SCT add-on." },
}
-- the three setups as buttons, the one in use lit
local function SetupButtons(p)
  local list = {}
  for _, s in ipairs(SETUPS) do
    local key = s[1]
    table.insert(list, { s[2], function() CT.SetSetup(key) O:Refresh() end, 170, s[3],
      on = function() return CT.Setup() == key end })
  end
  W.Buttons(p, list)
end
-- one line per place in use: where each kind of message goes now
local function UsageText()
  local use = CT.Usage()
  local lines = {}
  local function Line(place, label)
    local u = use[place]
    if not u then return end
    local off = place ~= "plate" and B.db.sct.areas[place] and not B.db.sct.areas[place].enabled
    table.insert(lines, "|cffffd100" .. label .. "|r  " .. table.concat(u.groups, ", ")
      .. (off and "  |cffff5555(this area is switched off!)|r" or ""))
  end
  Line("plate", "Nameplates")
  for _, k in ipairs(CT.AREA_ORDER) do Line(k, CT.AREA_LABEL[k]) end
  local setup = CT.Setup()
  local head = setup == "own" and "Now: |cffffffffyour own mix|r (changed on Messages and sounds)"
    or ("Now: |cff40d977" .. ((setup == "plates" and "On nameplates") or (setup == "mix" and "Mix") or "Scrolling on screen") .. "|r")
  return head .. "\n" .. table.concat(lines, "\n")
end
-- (14 Dec 2026, user: "it makes no sense still to quickly understand when and what is enabled ? the menu is messy")
-- THE answer to "what is on and where does it go", at the top of Over nameplates and Scrolling areas: one line per kind
-- of message - a tick (all its messages on / off), its name, and where it goes, changeable right there. Never folded.
local GROUP_TEXT
local function GroupState(gk)
  local on, where, mixed = false, nil, false
  for _, e in ipairs(CT.EVENTS) do
    local s = e.group == gk and B.db.sct.events[e.key]
    if s then
      if s.on then
        on = true
        if where and where ~= s.area then mixed = true end
        where = where or s.area
      end
    end
  end
  return on, mixed and "mixed" or where
end
local function StatusBoard(p)
  -- (14 Dec 2026, user: "add hover overs to everything explaining what each does")
  local WHERE_TIP = {
    inc = "Incoming: a scrolling area for what happens TO you (left of your character by default).",
    out = "Outgoing: a scrolling area for what YOU do to others (right of your character by default).",
    heal = "Healing and power: a scrolling area for heals, mana, rage and energy you get.",
    note = "Messages: lines that stand still and fade, above your character - killing blows, procs, warnings.",
    extra = "Extra: a spare area, off until something is sent to it. Place it anywhere in Move Frames.",
    plate = "Nameplate: rises from the nameplate of whoever it is about (the enemy you hit, who hit you). "
      .. "Enemy nameplates must be showing (V).",
    mixed = "These messages go to different places. Set each one on the Messages and sounds page. "
      .. "Picking a place here sends them all there.",
  }
  -- (read again each time: areas come and go)
  local function Where()
    local l = Wheres(true, false)
    for _, w in ipairs(l) do w.tip = WHERE_TIP[w.key] or "An area of your own." end
    return l
  end
  local mixedOpt = { key = "mixed", label = "Different places" }
  mixedOpt.tip = WHERE_TIP.mixed
  local line
  -- the headline: master, plates, how many areas in use
  W.Live(p, function()
    if B.db.sct.testOnly then return "|cffffd24dCombat text is OFF|r - on for this test only." end
    if not CT.IsOn() then return "|cffff5555Combat text is OFF|r - switch it on with the ON box above." end
    local use, n = CT.Usage(), 0
    for _, k in ipairs(CT.AREA_ORDER) do if use[k] and B.db.sct.areas[k].enabled then n = n + 1 end end
    return "|cff40d977Combat text is ON|r     Over nameplates: " .. (use.plate and "|cff40d977on|r" or "|cff8a8f99off|r")
      .. "     Scrolling areas in use: |cffffffff" .. n .. "|r"
  end)
  for g = 1, table.getn(GROUPS()) do
    local gk, gl = GROUPS()[g][1], GROUPS()[g][2]
    -- (22 Dec 2026, the wide window) two to a line
    if math.mod(g, 2) == 1 then line = W.Row(p, 24, 0, 1) end
    local row = CreateFrame("Frame", nil, line)
    local half = math.floor((line:GetWidth() - 14) / 2)
    row:SetWidth(half)
    row:SetHeight(24)
    row:SetPoint("LEFT", line, "LEFT", math.mod(g, 2) == 1 and 0 or half + 14, 0)
    local cb = W.CheckBox(row, 16)
    cb:SetPoint("LEFT", row, "LEFT", 4, 0)
    cb:SetScript("OnClick", function()
      local v = this:GetChecked() and true or false
      for _, e in ipairs(CT.EVENTS) do
        if e.group == gk and B.db.sct.events[e.key] then B.db.sct.events[e.key].on = v end
      end
      O:Refresh()
    end)
    local label = W.Font(row:CreateFontString(nil, "OVERLAY"), 12, W.C.text[1], W.C.text[2], W.C.text[3])
    label:SetPoint("LEFT", row, "LEFT", 28, 0)
    label:SetWidth(220)
    label:SetJustifyH("LEFT")
    local arrow = W.Font(row:CreateFontString(nil, "OVERLAY"), 12, W.C.dim[1], W.C.dim[2], W.C.dim[3])
    arrow:SetPoint("LEFT", row, "LEFT", 252, 0)
    arrow:SetText("goes to")
    -- ("Different places" is only in the list while these messages really go to different places)
    local function Opts()
      local _, w = GroupState(gk)
      local l = Where()
      if w == "mixed" then table.insert(l, mixedOpt) end
      return l
    end
    local wf, wRefresh = W.MiniDrop(row, 170, Opts, function() local _, w = GroupState(gk) return w end, function(v)
      if v == "mixed" then return end
      for _, e in ipairs(CT.EVENTS) do
        local s = e.group == gk and B.db.sct.events[e.key]
        if s then s.area = v end
      end
      local a = B.db.sct.areas[v]
      if a and not a.enabled then a.enabled = true CT:PlaceArea(v) end
      O:Refresh()
    end, 200)
    wf:SetPoint("LEFT", row, "LEFT", 310, 0)
    local warn = W.Font(row:CreateFontString(nil, "OVERLAY"), 11, 1, .35, .35)
    warn:SetPoint("LEFT", wf, "RIGHT", 10, 0)
    W.Tip(cb, gl, ((GROUP_TEXT and GROUP_TEXT[gk]) or "") .. "\nTick: show them. Untick: hide them all.")
    W.Tip(row, gl, ((GROUP_TEXT and GROUP_TEXT[gk]) or "") .. "\nThe tick shows or hides all of them; \"goes to\" picks where they show.")
    W.Tip(wf, gl, "Where these show: over the enemy's nameplate, or one of the scrolling areas on screen.")
    local function Paint()
      local on, w = GroupState(gk)
      cb:SetChecked(on and 1 or nil)
      label:SetText(on and gl or ("|cff8a8f99" .. gl .. "  (off)|r"))
      if on then wf:Show() arrow:Show() else wf:Hide() arrow:Hide() end
      wRefresh()
      local a = w and B.db.sct.areas[w]
      warn:SetText((on and a and not a.enabled) and "area switched off!" or "")
    end
    Paint()
    table.insert(p.items, { Refresh = Paint })
  end
end

-- one-shot tests light up for a moment after the click
local shotAt = {}
local function Shot(key, fn) return function() shotAt[key] = GetTime() fn() end end
local function Shooting(key) return function() return shotAt[key] and GetTime() - shotAt[key] < 2.5 end end

-- The combat text test (it used to sit in the window's top bar; user 17 Oct 2026:
-- "test mode is only for combat text ? this could be moved").
local TEST = { "Test combat text", function() CT:TestMode(not CT:Testing()) end, 130,
  "For a minute, sample texts keep coming in every area and on every nameplate on screen (V shows enemy "
    .. "nameplates, Shift-V friendly ones). Click again to stop.", on = function() return CT:Testing() end }

-- Step 1 of the setup: nameplates, mix or screen, and what goes where now
local function WhereCard(p, title)
  W.Card(p, title or "Where your numbers go", { text = "Pick one: the lit one is what you have now. The lines under it say "
    .. "where each kind of message shows.", tip = "Every message can also pick its own place on Messages and sounds." })
  SetupButtons(p)
  -- (a fixed height for the head line + nameplates + five areas, so the card never jumps)
  local fs = W.Live(p, UsageText)
  if fs and fs.SetHeight then fs:SetHeight(100) end
end

-- the area picked on Scroll areas (a click on an area in the preview picks it)
local AREA = { cur = "inc" }
-- made further down (crits), used by the pages above them
local CritCards, CritLookCards

-- the choice at the very top of Over nameplates and Scrolling areas: two big buttons, the one in use lit
local function WhereLead(p)
  local row = W.Row(p, 42, 0, 0)
  local w = math.floor((W.PW - 8) / 2)
  local two = {}
  for i, d in ipairs({
    { true, "OVER NAMEPLATES", "Your damage rises from the enemy you hit", "ctplates" },
    { false, "SCROLLING AREAS", "Your damage scrolls beside your character", "ctareas" },
  }) do
    local plates, page = d[1], d[4]
    local b = W.Button(row, d[2], w, 42)
    W.Font(b.label, 15, 1, 1, 1)
    b.label:ClearAllPoints()
    b.label:SetPoint("TOP", b, "TOP", 0, -6)
    b.sub = W.Font(b:CreateFontString(nil, "OVERLAY"), 12, W.C.text[1], W.C.text[2], W.C.text[3])
    b.sub:SetPoint("BOTTOM", b, "BOTTOM", 0, 6)
    b:SetPoint("TOPLEFT", row, "TOPLEFT", (i - 1) * (w + 8), 0)
    b.plates, b.subText = plates, d[3]
    b:SetScript("OnClick", function()
      if CT.OnPlates() ~= plates then CT.SetWhere(plates) end
      if p.key ~= page then O:Open(page) end
      O:Refresh()
      for _, f in pairs(CT.wherePaint) do f() end
    end)
    W.Tip(b, d[2], d[3] .. ".\nClick to use this and see its settings. What happens to you always shows in the scrolling areas.")
    two[i] = b
  end
  local function Paint()
    local on = CT.OnPlates()
    for _, b in ipairs(two) do
      W.Pick(b, b.plates == on)
      b.sub:SetText((b.plates == on and "|cff40d977In use:|r " or "") .. b.subText)
    end
  end
  Paint()
  table.insert(p.items, { Refresh = Paint })
  CT.whereButtons, CT.wherePaint = CT.whereButtons or {}, CT.wherePaint or {}
  CT.wherePaint[p.key or "?"] = Paint
  CT.whereButtons[p.key or "?"] = two
end
local LEAD_AREAS = { 48, WhereLead }
local LEAD_PLATES = { 82, function(p)
  WhereLead(p)
  W.Space(p, 4)
  W.Check(p, "Plate off screen? Show it in a scrolling area", "When the enemy's nameplate is not on your screen, the number scrolls in an "
    .. "area beside your character, so you never miss it (Basics > No plate showing picks the area).\nOff: the number stays at the plate, where you may not see it.",
    function() return PL().offScreen and PL().fallback ~= "hide" end, function(v)
      PL().offScreen = v
      if v and PL().fallback == "hide" then PL().fallback = "out" end
      O:Refresh()
    end, true)
end }

-- A small copy of your screen with every area and sample texts moving as set
-- (sct-preview.lua): click an area for its options, drag to move it, Shift +
-- wheel for its text size, right-click to put it back.
local function Preview(p)
  if not CT.Mini then return end
  -- (22 Dec 2026, user: "unique to their page") over plates = a big nameplate; looks and letters = the letters
  local mode = p.key == "ctplates" and "plate" or p.key == "ctgeneral" and "letters" or nil
  if mode then
    W.Pin(p, "Preview", mode == "plate" and "An enemy's nameplate with your numbers rising from it, as you set them below."
      or "Hits, crits, healing and alerts in your letters, sizes and movements.", function(p)
      local mini = CT.Mini((W.ZoomBox or W.Box)(p, mode == "plate" and 150 or 200), nil, mode)
      table.insert(p.items, { Refresh = function() mini.Refresh() end })
    end, mode == "plate" and LEAD_PLATES or nil)
    return
  end
  -- (pinned at the top of the page: the options scroll under it)
  W.Pin(p, "Preview", "A small copy of your screen: every scroll area where it sits, an enemy nameplate, and "
    .. "sample texts moving as you set them. Click an area for its options, drag it to move it, hold Shift and scroll "
    .. "the mouse wheel over it for its text size, right-click it to pick what shows there. Right-click an empty spot for an area of your own. Click this bar to fold it away.", function(p)
  local mini = CT.Mini((W.ZoomBox or W.Box)(p, 210, nil, 1.2), function(key)
    if key == "plate" then
      O:Open("ctplates")
    else
      AREA.cur = key
      O:Open("ctareas")
      O:Refresh()
    end
  end)
  table.insert(p.items, { Refresh = function() mini.Refresh() end })
  -- what the mouse does, in an accent band
  local band = W.Row(p, 20, 0, 3)
  local bg = band:CreateTexture(nil, "BACKGROUND")
  bg:SetAllPoints(band)
  bg:SetTexture("Interface\\Buttons\\WHITE8X8")
  local ar, ag, ab = 0.2, 0.55, 0.9
  if GetAccentColor then ar, ag, ab = GetAccentColor() end
  bg:SetVertexColor(ar, ag, ab, .22)
  local how = band:CreateFontString(nil, "OVERLAY")
  how:SetFont(W.UIFont(), 11, "OUTLINE")
  how:SetPoint("LEFT", band, "LEFT", 12, 0)
  how:SetPoint("RIGHT", band, "RIGHT", -8, 0)
  how:SetJustifyH("LEFT")
  local key = string.format("|cff%02x%02x%02x", math.floor(ar * 255), math.floor(ag * 255), math.floor(ab * 255))
  how:SetText(key .. "Right-click|r  messages / new area     " .. key .. "Click|r  options     "
    .. key .. "Drag|r  move     " .. key .. "Shift + wheel|r  text size")
  W.HowTo(p, band, how:GetText(), nil, 0)
  end, LEAD_AREAS)
end

-- every movement and crit entrance with what it does, in one folded card
-- (user, 26 Oct 2026: "hard to understand what does what"); and every way they can turn
local function StyleGuide(p, entrances)
  local function Lines(list)
    local s = ""
    for _, e in ipairs(list) do
      if e.tip then s = s .. "|cffffd100" .. e.label .. "|r  " .. e.tip .. "\n" end
    end
    return s
  end
  W.Card(p, "Every movement explained", { folded = true, text = "What each movement in the lists does (the same for hits, crits, areas and nameplates)." })
  W.Note(p, Lines(CT.MOVES), 0, true)
  W.Card(p, "Every way to turn them", { folded = true, text = "The choices under a movement: which of them show depends on the movement picked." })
  W.Note(p, "|cff73bfffDirection|r\n" .. Lines(CT.DIRS) .. "\n|cff73bfffSide|r\n" .. Lines(CT.SIDES)
    .. "\n|cff73bfffStraight or diagonal|r (movements that rise or fall)\n" .. Lines(CT.LEANS)
    .. "\n|cff73bfffHeight as it goes|r (movements that go sideways)\n" .. Lines(CT.DRIFTS)
    .. "\n|cff73bfffAngle|r  How steep a diagonal is: 15, 30, 45 or 60 degrees.", 0, true)
  if entrances then
    W.Card(p, "Every crit entrance explained", { folded = true, text = "How each crit entrance looks." })
    W.Note(p, Lines(CT.CRITS), 0, true)
  end
end

-- The ways the picked movement can turn, as up to four small lists in one row
-- that change with the movement (user, 26 Oct 2026: "horizontal choice should
-- show left and right options after you select it vertical should show up and
-- down"): direction, straight / diagonal (or height for sideways ones), side,
-- angle - only the ones that movement uses (CT.AimControls).
-- T() = the settings table, Move() = the movement, crit = the crit keys, after = run on a pick.
local function MoveName(m)
  for _, e in ipairs(CT.CRIT_PATHS) do if e.key == m then return e.label end end
  return tostring(m)
end
local function AimRow(p, T, Move, crit, after, sameText)
  W.Live(p, function()
    local m = Move()
    local list = CT.AimControls(m, T(), crit)
    if table.getn(list) == 0 then
      if m == "same" then return "|cff999999" .. (sameText or "Crits go the same way as the hits here.") .. "|r" end
      if m == "still" then return "|cff999999Crits stay where they appear: no way to turn them.|r" end
      if m == "fireworks" then return "|cff999999Fireworks burst out every way: no way to turn them.|r" end
      return "|cff999999" .. MoveName(m) .. " has no way to turn it.|r"
    end
    local words = {}
    for _, c in ipairs(list) do table.insert(words, string.lower(c.label)) end
    return "Which way |cffffd100" .. MoveName(m) .. "|r goes - " .. table.concat(words, ", ") .. ":"
  end)
  local row = W.Row(p, 42, 0, 2)
  local slots = {}
  for i = 1, 4 do
    local s = CreateFrame("Frame", nil, row)
    s:SetWidth(184)
    s:SetHeight(42)
    s:SetPoint("TOPLEFT", row, "TOPLEFT", (i - 1) * 192, 0)
    s.label = W.Font(s:CreateFontString(nil, "OVERLAY"), 12)
    s.label:SetPoint("TOPLEFT", s, "TOPLEFT", 2, -1)
    local box, Refresh, hit = W.MiniDrop(s, 180, function() return s.ctl and s.ctl.options or {} end,
      function() return s.ctl and s.ctl.value end, function(v)
        if not s.ctl then return end
        T()[s.ctl.key] = v
        if after then after() end
      end, 200)
    box:SetPoint("TOPLEFT", s, "TOPLEFT", 2, -18)
    W.Tip(hit, " ", " ")
    s.Refresh, s.hit = Refresh, hit
    slots[i] = s
  end
  table.insert(p.items, { Refresh = function()
    local list = CT.AimControls(Move(), T(), crit)
    for i, s in ipairs(slots) do
      s.ctl = list[i]
      if s.ctl then
        s.label:SetText(s.ctl.label)
        s.hit.tipTitle, s.hit.tipText = s.ctl.label, s.ctl.tip .. " Point at a choice in the list to see what it does."
        s.Refresh()
        s:Show()
      else
        s:Hide()
      end
    end
  end })
  for _, w in ipairs({ { "Direction", "Up, down, or up and down taking turns - for movements that rise or fall." },
                       { "Side", "Left, right, alternate, random, or damage one way and heals the other." },
                       { "Straight or diagonal", "Movements that rise or fall can slant left, right or to the side." },
                       { "Height as it goes", "Sideways movements can go level, at random heights, rising or falling." },
                       { "Angle", "How steep a diagonal is: 15 to 60 degrees." } }) do
    if p.key then table.insert(W.index, { page = p, card = p.cur, label = w[1], desc = w[2], region = row }) end
  end
  return row
end

-- One-click looks for all combat text: { key, label, top keys, every area's keys, plate keys, area keys by area }
-- 5th field = what the look is like, for its tooltip. (16 Nov 2026: five more looks with the new movements,
-- entrances and feels; every look sets the feel too, so picking one always gives exactly that look.)
-- (22 Dec 2026, user: "make new system for sct look online how others do it") Clean is the new standard: as MSBT, xCT+
-- and NameplateSCT are set up by most - numbers without spell names, the icon beside them, one tidy column that never
-- overlaps, crits a little bigger with a short pop, no flashes, small messages.
-- 8th field = what a look sets besides (crit look, area / plate extras); looks without one get BASE_LOOK's.
local WEST = { enUS = true, enGB = true, deDE = true, frFR = true, esES = true, esMX = true, itIT = true, ptBR = true }
local CLEANFONT = WEST[GetLocale and GetLocale() or "enUS"] and pfUI_DIR .. "fonts\\Expressway.ttf"
  or "Fonts\\FRIZQT__.TTF"
local BASE_LOOK = { spellNames = true, critScale = 1.5, noteCrit = 1.25, note = 22, plateCrit = 1.6,
  critLook = { font = "", outline = "THICKOUTLINE", tint = false, glow = true, glowSize = 1, mark = "none", hold = 1.25, numberOnly = false } }
local LOOKS = {
  { "clean", "Clean", { style = "octo", font = CLEANFONT, outline = "OUTLINE", speed = 1, icons = true },
    { anim = "vertical", crit = "sticky", critPath = "same", feel = "steady" },
    { hit = "vertical", crit = "sticky", critPath = "same", feel = "steady" }, { note = { anim = "static" } },
    "The new standard: tidy columns, sharp letters, a short pop on crits, small messages.",
    { spellNames = false, critScale = 1.3, noteCrit = 1.1, note = 18, plateCrit = 1.35,
      critLook = { font = "", outline = "same", tint = false, glow = false, glowSize = 1, mark = "none", hold = 1.15, numberOnly = true } } },
  { "octo", "Fountain Octo", { style = "octo", font = "Fonts\\FRIZQT__.TTF", outline = "OUTLINE", speed = 1, icons = true },
    { anim = "vertical", crit = "sticky", feel = "steady" }, { hit = "fountain", crit = "pow", feel = "steady" }, { note = { anim = "static" } },
    "The old standard: straight lines on screen, a fountain off the enemy, crits that slam in." },
  { "sct", "Classic SCT", { style = "octo", font = "Fonts\\FRIZQT__.TTF", outline = "OUTLINE", speed = 1, icons = false },
    { anim = "vertical", crit = "flash", feel = "steady" }, { hit = "vertical", crit = "flash", feel = "steady" }, { note = { anim = "static" } },
    "The old SCT add-on: everything straight up, crits shrink in from big." },
  { "msbt", "MSBT", { style = "octo", font = "Fonts\\FRIZQT__.TTF", outline = "THICKOUTLINE", speed = 1, icons = true },
    { anim = "parabola", crit = "pow", feel = "steady" }, { hit = "parabola", crit = "pow", feel = "steady" }, { note = { anim = "static" } },
    "Mik's Scrolling Battle Text: curved paths and Pow crits." },
  { "fountain", "Fountain", { style = "octo", font = "Fonts\\FRIZQT__.TTF", outline = "OUTLINE", speed = 1.1, icons = true },
    { anim = "fountain", crit = "shake", feel = "steady" }, { hit = "fountain", crit = "shake", feel = "steady" }, { note = { anim = "static" } },
    "Numbers spray up and out like a fountain; crits shake." },
  { "blizzard", "Blizzard", { style = "blizzard", outline = "OUTLINE", speed = 1, icons = false },
    { anim = "vertical", crit = "blizzard", feel = "steady" }, { hit = "vertical", crit = "blizzard", feel = "steady" }, { note = { anim = "static" } },
    "The game's own damage numbers." },
  { "minimal", "Minimal", { style = "octo", font = "Fonts\\FRIZQT__.TTF", outline = "", speed = 1.25, icons = false },
    { anim = "vertical", crit = "normal", feel = "steady" }, { hit = "vertical", crit = "normal", feel = "steady" }, { note = { anim = "static" } },
    "Quiet: thin letters, quick, no effects." },
  { "smooth", "Silky smooth", { style = "octo", font = "Fonts\\FRIZQT__.TTF", outline = "OUTLINE", speed = 0.9, icons = true },
    { anim = "float", crit = "zoom", feel = "smooth" }, { hit = "float", crit = "zoom", feel = "smooth" }, { note = { anim = "static" } },
    "Everything eases in and out: soft floating numbers, crits that grow in." },
  { "arcade", "Arcade", { style = "octo", font = "Fonts\\FRIZQT__.TTF", outline = "THICKOUTLINE", speed = 1.1, icons = true },
    { anim = "scatter", crit = "punch", feel = "snappy" }, { hit = "scatter", crit = "stamp", feel = "snappy" }, { note = { anim = "static" } },
    "Punchy: numbers burst out of the hit, crits punch and stamp." },
  { "juicy", "Juicy", { style = "octo", font = "Fonts\\FRIZQT__.TTF", outline = "OUTLINE", speed = 1, icons = true },
    { anim = "fountain", crit = "elastic", feel = "snappy" }, { hit = "fountain", crit = "elastic", feel = "snappy" }, { note = { anim = "static" } },
    "Springy fountains with elastic crits, like modern action games." },
  { "party", "Party", { style = "octo", font = "Fonts\\FRIZQT__.TTF", outline = "OUTLINE", speed = 1, icons = true },
    { anim = "boomerang", crit = "heartbeat", feel = "smooth" }, { hit = "orbit", crit = "jiggle", feel = "smooth" }, { note = { anim = "static" } },
    "Playful: boomerangs and orbits, crits with a heartbeat or a jiggle." },
  { "rocket", "Rocket", { style = "octo", font = "Fonts\\FRIZQT__.TTF", outline = "OUTLINE", speed = 1.15, icons = false },
    { anim = "rocket", crit = "pow", feel = "steady" }, { hit = "rocket", crit = "pow", feel = "steady" }, { note = { anim = "static" } },
    "Numbers hang for a beat, then blast off upwards." },
}

-- a place's own glow and crit colour: a look or a crit style starts clean
local function NoOwn(t) t.glow, t.glowSize, t.critTint = nil, nil, nil end
local function HasOwn(t) return (t.glow or "") ~= "" or (t.critTint or "") ~= "" end
local function ApplyLook(key)
  local db = B.db.sct
  for _, l in ipairs(LOOKS) do
    if l[1] == key then
      for k, v in pairs(l[3]) do db[k] = v end
      local more = l[8] or BASE_LOOK
      for k, v in pairs(more.critLook) do db.critLook[k] = v end
      db.spellNames = more.spellNames
      db.areas.note.size, db.plates.critScale = more.note, more.plateCrit
      CT:Order()
      for _, ak in ipairs(CT.AREA_ALL) do
        db.areas[ak].critScale = ak == "note" and more.noteCrit or more.critScale
        -- (a look's crits move its way: no own crit movement left over)
        db.areas[ak].critPath, db.areas[ak].critOwn = nil, nil
        NoOwn(db.areas[ak])
        db.areas[ak].spellNames = nil
        for k, v in pairs(l[4]) do db.areas[ak][k] = v end
        for k, v in pairs((l[6] and l[6][ak]) or {}) do db.areas[ak][k] = v end
        CT:PlaceArea(ak)
      end
      db.plates.critPath, db.plates.critOwn = nil, nil
      NoOwn(db.plates)
      db.plates.spellNames = nil
      for k, v in pairs(l[5]) do db.plates[k] = v end
    end
  end
end

-- the look whose settings all still match (nil = your own mix)
local function CurrentLook()
  local db = B.db.sct
  for _, l in ipairs(LOOKS) do
    local same = true
    for k, v in pairs(l[3]) do if db[k] ~= v then same = false end end
    for _, ak in ipairs(CT.AREA_ALL) do
      local want = {}
      for k, v in pairs(l[4]) do want[k] = v end
      for k, v in pairs((l[6] and l[6][ak]) or {}) do want[k] = v end
      for k, v in pairs(want) do if db.areas[ak][k] ~= v then same = false end end
      if db.areas[ak].critPath ~= want.critPath or db.areas[ak].critOwn or HasOwn(db.areas[ak]) then same = false end
    end
    for k, v in pairs(l[5]) do if db.plates[k] ~= v then same = false end end
    if db.plates.critPath ~= l[5].critPath or db.plates.critOwn or HasOwn(db.plates) then same = false end
    for k, v in pairs(l[8] and l[8].critLook or {}) do if db.critLook[k] ~= v then same = false end end
    if same then return l[1], l[2] end
  end
end

CT.ApplyLook, CT.CurrentLook, CT.LOOKS = ApplyLook, CurrentLook, LOOKS

-- (22 Dec 2026) once per character set: a new one, or one still on the old standard, gets Clean; anyone who picked or
-- changed a look keeps it. The big flashing killing blow goes for everyone (a skull on the last hit instead).
local function Untouched()
  local db, D = B.db.sct, B.DEFAULTS.sct
  if CurrentLook() == "octo" and db.critLook.glow and db.critLook.mark == "none" and not db.critLook.tint then return true end
  for _, k in ipairs({ "style", "font", "outline", "speed", "scale", "icons", "spellNames" }) do if db[k] ~= D[k] then return false end end
  for k, v in pairs(D.critLook) do if db.critLook[k] ~= v then return false end end
  for _, k in ipairs({ "hit", "crit", "size", "critScale", "feel", "critPath", "critOwn" }) do if db.plates[k] ~= D.plates[k] then return false end end
  for _, ak in ipairs({ "inc", "out", "heal", "note" }) do
    for _, k in ipairs({ "anim", "crit", "size", "critScale", "font", "outline", "feel", "critPath", "critOwn" }) do
      if db.areas[ak][k] ~= D.areas[ak][k] then return false end
    end
  end
  return true
end
function CT.Upgrade()
  local db = B.db and B.db.sct
  if not db or db.system == 3 then return end
  local was = db.system
  db.system = 3
  if was == 2 then
    -- (22 Dec 2026) Clean's and Pop's crits stood still in the middle and the hits ran through them: they go along now
    if not db.critLook.glow then
      local list = { db.plates }
      for _, a in pairs(db.areas) do table.insert(list, a) end
      for _, t in ipairs(list) do if t.crit == "sticky" and not t.critPath and not t.critOwn then t.critPath = "same" end end
    end
    return
  end
  local k = db.events.killBlow
  if k.big and k.crit then k.big, k.crit = false, false end
  if Untouched() then ApplyLook("clean") end
end
CT.Upgrade()

-- the looks, six to a row; the picked one is lit
local function Looks(p)
  local btns, rows = {}, {}
  for r = 1, math.ceil(table.getn(LOOKS) / 6) do rows[r] = W.Row(p, 24, 0, 6) end
  local function Paint()
    local cur = CurrentLook()
    for _, b in ipairs(btns) do W.Pick(b, b.key == cur) end
  end
  local lw = (rows[1]:GetWidth() - 30) / 6 -- (six to a line, to the card's edge)
  for i, l in ipairs(LOOKS) do
    local b = W.Button(rows[math.floor((i - 1) / 6) + 1], l[2], lw, 22)
    b:SetPoint("LEFT", b:GetParent(), "LEFT", math.mod(i - 1, 6) * (lw + 6), 0)
    b.key = l[1]
    b:SetScript("OnClick", function()
      ApplyLook(this.key)
      Paint()
      O:Refresh()
    end)
    W.Tip(b, l[2], (l[7] and (l[7] .. " ") or "") .. "Letters, movements, feel and crit style for all combat text in one click.")
    btns[i] = b
  end
  W.Live(p, function()
    local _, label = CurrentLook()
    return label and ("Look: |cffffffff" .. label .. "|r") or "Look: |cffffffffyour own mix|r (a setting was changed after picking a look)"
  end)
  rows[1]:SetScript("OnUpdate", function()
    if (this.tick or 0) > GetTime() then return end
    this.tick = GetTime() + .5
    Paint()
  end)
  Paint()
end

-- ---------------------------------------------------------------- basics

-- (27 Nov 2026, tuki on Discord: "Test" put text on plates, real hits showed nothing) your damage, heals and misses
-- come only from nampower's events; without nampower only the test, messages and alerts show. "" when all is well.
function CT.NeedsNampower()
  if rawget(_G, "GetNampowerVersion") then return "" end
  -- (14 Dec 2026) ClassicAPI's combat log feeds it too (sct-events.lua, as MSBT's ClassicAPI Edition does)
  if type(rawget(_G, "CombatLogGetCurrentEventInfo")) == "function" then return "" end
  return "|cffff6a55nampower is not installed|r - your hits, heals and misses come from it, so only Test, messages and "
    .. "alerts show. Install it with the UpsiUI DLL installer (or the Octo Installer), then restart the game."
end

BUILD.ctgeneral = function(p)
  W.Heading(p, "Combat text", {
    on = MASTER,
    text = "Scrolling combat text in five screen areas you place - or rising from nameplates: your damage from the enemy you hit.",
    about = "Everything SCT and SCT - Damage showed (and Mik's Scrolling Battle Text, NameplateSCT, the game's own "
      .. "options over the years). Test combat text sends sample texts everywhere for a minute; Move frames shows "
      .. "the areas as blue boxes to drag and size.\n\nThe other combat text pages: Scroll areas (where and how text "
      .. "moves, how crits appear there), Nameplates (crits and teammates' damage too), Messages and sounds (what shows, its colour, where "
      .. "it comes from), Text and filters, Threat." })
  W.Live(p, function() return CT.NeedsNampower() end)
  W.Live(p, function()
    local s = {}
    if CT:Testing() then table.insert(s, "|cff55ff55Test running|r (" .. math.ceil(CT.testUntil - GetTime()) .. " s)") end
    if pfUI.unlock and pfUI.unlock:IsShown() then table.insert(s, "|cff73bfffMoving frames|r - click Done when finished") end
    local n = table.getn(CT:Plates())
    table.insert(s, n .. " nameplate" .. ((n == 1) and "" or "s") .. " on screen" .. ((n == 0) and " - V shows enemy plates, Shift-V friendly" or ""))
    return table.concat(s, "    ")
  end)
  -- (16 Nov 2026, user: "layout is a bit confusing") the page reads as steps: 1 where, 2 look, 3 crits, then fine-tuning
  -- (14 Dec 2026) where numbers go is the switch on Over nameplates now
  W.Buttons(p, { TEST })
  W.Card(p, "Ready-made looks", { tip = "Ready-made styles for all combat text: letters, how each area moves, how crits appear. "
    .. "Colours, messages and places stay as they are." })
  Looks(p)
  Preview(p)
  W.Card(p, "Letters, size and speed", { tip = "The letters, size, outline and speed of every combat text. Areas can pick their own on Scroll areas." })
  Drop(p, "Style", "Blizzard numbers: the game's own damage-number look - its font, plain numbers, white melee and "
    .. "yellow spells, straight up, crits that pop - still placed and filtered by these pages.", CT.STYLES, DB, "style")
  Drop(p, "Font", "Shown in its own letters. Areas can pick their own on Scroll areas.", W.Fonts(), DB, "font")
  Drop(p, "Outline", "A dark edge around the letters makes them easier to read.", CT.OUTLINES, DB, "outline")
  Sld(p, "Text size", "Every combat text this much bigger or smaller.", 0.5, 2, 0.05, DB, "scale", nil, Pct)
  Sld(p, "Speed", "How fast all texts move: below 1 they stay longer, above 1 they pass quicker.", 0.5, 2, 0.05, DB, "speed", nil, Times)
  Sld(p, "Delay my hits", "Your damage, misses and heals show this much later, so the number lands with the swing instead of "
    .. "before it. 0 = at once. Damage over time is never held back.", 0, 1, 0.05, DB, "hitDelay", nil,
    function(v) return (v == 0) and "at once" or string.format("%.2f s", v) end)
  Sld(p, "Fade out over", "The last part of a text's time it fades away in.", 0.05, 0.9, 0.05, DB, "fade", nil, Pct)
  Sld(p, "Most on screen", "When more texts than this are showing, the oldest goes first.", 10, 150, 5, DB, "maxLive")
  Chk(p, "Shadow", "A soft shadow behind the letters.", DB, "shadow")
  Chk(p, "Spell icons", "The spell's icon next to its number.", DB, "icons")
  Sld(p, "Icon size", "Next to the text, relative to its height.", 0.5, 2, 0.1, DB, "iconScale", nil, Pct)
  CritLookCards(p)
  W.Card(p, "The game's own numbers", { folded = true,
    tip = "The ON / OFF switch swaps these for you; here they can be set one by one." })
  W.Check(p, "Game damage numbers", "The client's floating damage over targets (CombatDamage).",
    function() return CT:GameNumbersOn("dmg") end, function(v) CT:GameNumbers("dmg", v) end)
  W.Check(p, "Game pet damage numbers", "PetMeleeDamage.",
    function() return CT:GameNumbersOn("pet") end, function(v) CT:GameNumbers("pet", v) end)
  W.Check(p, "Game healing numbers", "SuperWoW's healing text (HealingText).",
    function() return CT:GameNumbersOn("heal") end, function(v) CT:GameNumbers("heal", v) end)
  W.Check(p, "Game scrolling text over you", "Blizzard's own combat text that floats over your character: heals you "
    .. "get (\"+954\"), damage you take. The same box as the game's Interface Options - Show Scrolling Combat Text.",
    function() return CT:GameNumbersOn("fct") end, function(v) CT:GameNumbers("fct", v) end, true)
  StyleGuide(p, true)
end

-- ---------------------------------------------------------------- areas

local AREA_TAB = { heal = "Healing" }
local function TabName(k) return (B.db.sct.areaNames or {})[k] or AREA_TAB[k] or CT.AREA_LABEL[k] or k end
local AREA_INFO = {
  inc = "damage, misses and debuffs you take start here.",
  out = "your damage when it is not on nameplates, and your heals on others.",
  heal = "heals and power you get, combat start and end, combo points.",
  note = "messages - killing blows, warnings, procs, honor, loot (they stand still and fade).",
  extra = "a spare area: pick it for any message on the Messages page.",
}

BUILD.ctareas = function(p)
  local function A()
    -- (the picked area was removed, or another set of settings came in)
    if not B.db.sct.areas[AREA.cur] then AREA.cur = "inc" end
    return B.db.sct.areas[AREA.cur]
  end
  local function Place() CT:PlaceArea(AREA.cur) end
  W.Heading(p, "Scrolling areas", {
    on = MASTER,
    text = "Places on the screen text scrolls in: Incoming, Outgoing, Messages - and areas of your own. Right-click one in the preview to pick what shows there.",
    about = "Move frames at the top shows the areas as blue boxes to drag and size. Each message type picks an area "
      .. "(Messages page) or the nameplate of the other unit." })
  StatusBoard(p)
  local row = W.Row(p, 26, 0, 8)
  -- (22 Dec 2026) a tab per area there is now, and one that makes a new one; they share the whole line
  local tabs = {}
  local add
  local function Tab(i)
    if tabs[i] then return tabs[i] end
    local b = W.Button(row, "", 96, 22, "pfOctoCtTab" .. i)
    b:SetScript("OnClick", function()
      AREA.cur = this.key
      O:Refresh()
    end)
    tabs[i] = b
    return b
  end
  add = W.Button(row, "+ New area", 96, 22)
  add:SetScript("OnClick", function()
    local key = CT:NewArea(0, -60)
    if key then AREA.cur = key end
    O:Refresh()
  end)
  W.Tip(add, "New area", "An area of your own. Then right-click it in the preview to pick what shows in it. Up to " .. CT.MAX_OWN .. ".")
  -- (16 Nov 2026) each tab says how many kinds of message come to it; an area nothing uses is greyed
  local function PaintTabs()
    CT:Order()
    if not B.db.sct.areas[AREA.cur] or (AREA.cur == "heal" and B.db.sct.gone.heal) then AREA.cur = "inc" end
    local use = CT.Usage()
    local n = table.getn(CT.AREA_ORDER)
    local more = table.getn(B.db.sct.own) < CT.MAX_OWN
    local cells = n + (more and 1 or 0)
    local w = math.min(120, math.floor((row:GetWidth() + 5) / cells) - 5)
    for i = 1, n do
      local b, k = Tab(i), CT.AREA_ORDER[i]
      b.key = k
      b:SetWidth(w)
      b:ClearAllPoints()
      b:SetPoint("LEFT", row, "LEFT", (i - 1) * (w + 5), 0)
      local u = use[k]
      local on = B.db.sct.areas[k].enabled
      b:SetText((u and on) and (TabName(k) .. "  |cff40d977" .. u.n .. "|r") or ("|cff8a8f99" .. TabName(k) .. "|r"))
      W.Pick(b, k == AREA.cur)
      b:Show()
    end
    for i = n + 1, table.getn(tabs) do tabs[i]:Hide() end
    if more then
      add:SetWidth(w)
      add:ClearAllPoints()
      add:SetPoint("LEFT", row, "LEFT", n * (w + 5), 0)
      add:Show()
    else add:Hide() end
  end
  table.insert(p.items, { Refresh = PaintTabs })
  row:SetScript("OnUpdate", function()
    if (this.tick or 0) > GetTime() then return end
    this.tick = GetTime() + 1
    PaintTabs()
  end)
  -- in use or not, in words, right under the tabs
  W.Live(p, function()
    local a = A()
    local u = CT.Usage()[AREA.cur]
    local head = "|cffffd100" .. CT.AREA_LABEL[AREA.cur] .. "|r  "
    if u and not a.enabled then
      return head .. "|cffff5555Switched off|r - but " .. table.concat(u.groups, ", ") .. " are sent here and do not show. Switch it on under Movement."
    elseif u then
      return head .. "|cff40d977In use|r - shows " .. table.concat(u.groups, ", ") .. " (" .. u.n .. " kinds of message)."
    end
    return head .. "|cff8a8f99Not in use|r - nothing is sent here yet. Right-click it in the preview and pick what shows here."
      .. (AREA_INFO[AREA.cur] and (" (" .. AREA_INFO[AREA.cur] .. ")") or "")
  end)
  W.Buttons(p, { TEST, { "Test this area", Shot("area", function()
    CT:Show("1234", 1, 1, 1, AREA.cur, {})
    CT:Show("5678", 1, 0.3, 0.3, AREA.cur, { crit = true })
  end), 120, "A hit and a crit in the area picked above.", on = Shooting("area") },
    { "Remove this area", function()
      if not CT:CanRemove(AREA.cur) then return end
      CT:RemoveArea(AREA.cur)
      AREA.cur = "inc"
      O:Refresh()
    end, 130, "Healing, Extra and your own areas can go; their messages return to their usual places. Incoming, Outgoing and Messages always stay." } })
  Preview(p)
  -- (14 Dec 2026, user: "get it simple") the picked area's few main settings; the rest folds away
  W.Card(p, "This area", { basic = true, text = "Pick an area with the tabs above (or click it in the preview). Drag it in the preview to move it.",
    on = { function() return A().enabled end, function(v) A().enabled = v end,
    "Use this area. Off: messages sent here are not shown." } })
  W.Edit(p, "Name", "What this area is called here and in Move Frames. Empty: its usual name.",
    function() A() return CT.AREA_LABEL[AREA.cur] end, function(v)
      CT:RenameArea(AREA.cur, v)
      O:Refresh()
    end, 180)
  Drop(p, "Movement", "The way the text travels: straight up, in an arc, sideways, bouncing... Point at a name in the list to see what it does.",
    CT.MOVES, A, "anim", Place)
  AimRow(p, A, function() return A().anim end, false, Place)
  Sld(p, "Text size", "How big the text is in this area.", 8, 48, 1, A, "size", Place, Px)
  Sld(p, "Time on screen", "How long each text stays.", 0.5, 8, 0.1, A, "time", nil, Sec1)
  SayRows(p, function() return AREA.cur end, A)
  W.Dropdown(p, "Crits", "How every crit looks, here and over plates.", CT.CRIT_STYLES, function() return CT.CritStyleNow() end,
    function(v) CT.CritPreset(v) O:Refresh() end)
  W.Card(p, "Movement in detail", { folded = true, text = "How far the text travels and how the movement feels." })
  Sld(p, "Travel height", "How far up (or down) the text travels.", 40, 600, 10, A, "height", Place, Px)
  Sld(p, "Travel width", "How far sideways the text can travel.", 20, 600, 10, A, "width", Place, Px)
  Drop(p, "Feel", "How the movement feels: an even pace (classic), smooth, snappy (fast then gliding - easiest to read) or lazy.",
    CT.FEELS, A, "feel")
  CritCards(p, A, false, function() SampleCritIn(AREA.cur) end)
  W.Card(p, "Look in detail", { folded = true, text = "Opacity, alignment, icon and letters of the text in this area." })
  Sld(p, "Opacity", "How solid the text is. Lower = more see-through.", 0.1, 1, 0.05, A, "alpha", nil, Pct)
  Drop(p, "Text alignment", "Line the texts up on the left, middle or right.", CT.ALIGNS, A, "align")
  Drop(p, "Spell icon", "Show the spell icon, and on which side. Text on nameplates has its own: Nameplates > Look.", CT.ICONS, A, "icon")
  local fonts = { { key = "", label = "Same as all" } }
  local flist = W.Fonts()
  for f = 1, table.getn(flist) do table.insert(fonts, flist[f]) end
  Drop(p, "Font", "Letters just for this area. 'Same as all' uses the one on General.", fonts, A, "font")
  Drop(p, "Outline", "A dark edge just for this area.", { { key = "", label = "Same as all" }, { key = "OUTLINE", label = "Outline" },
    { key = "THICKOUTLINE", label = "Thick outline" } }, A, "outline")
  W.Card(p, "Place", { folded = true, text = "Where the area sits on screen. Easier: tick Move frames at the top and drag it." })
  Sld(p, "X", "From the middle of the screen.", -900, 900, 5, A, "x", Place)
  Sld(p, "Y", "From the middle of the screen.", -600, 600, 5, A, "y", Place)
  StyleGuide(p)
end

-- ---------------------------------------------------------------- nameplates

local function TM() return B.db.sct.team end
local WHO = { { key = "party", label = "My party (and its pets)" }, { key = "raid", label = "My whole raid" } }

BUILD.ctplates = function(p)
  local function Roster() CT.EV:Roster() end
  W.Heading(p, "Over nameplates", {
    on = MASTER,
    text = "Text set to \"Nameplate\" rises from the other unit's plate and follows it - and your team's damage can too.",
    about = "The damage you deal rises from the enemy you hit (every enemy, not just your target), the damage you take "
      .. "from whoever hit you. Your damage starts that way; any message can (Messages page).\n\nA plate has to be on "
      .. "screen: enemy nameplates on (V), within nameplate range. With no plate the text goes "
      .. "to the fallback area. Works with UpsiUI's nameplates.\n\nTeammates: the damage your party deals rises from the "
      .. "plate of whoever they hit - smaller, in their class colour, in a column beside your own numbers. Your own "
      .. "damage is never shown twice, and teammates' text never goes to the screen areas." })
  -- (27 Nov 2026, tuki: "test" showed text on plates, real hits nothing) your hits come only from nampower's events
  W.Live(p, function() return CT.NeedsNampower() end)
  StatusBoard(p)
  W.Buttons(p, {
    { "Test on nameplates", Shot("plates", function() CT:TestPlates() end), 140, "A hit, a crit, a miss and a heal on every nameplate on screen.", on = Shooting("plates") },
    TEST,
  })
  Preview(p)
  -- (14 Dec 2026, user: "the SCT is shit to setup ... get it simple") everything most people change, in one card;
  -- the fine detail folds away under it
  W.Card(p, "Over nameplates", { basic = true, text = "Numbers rise from whoever you hit. These are all most people need." })
  W.Dropdown(p, "Heals too", "Your heals on others: over their plate, or scrolling on screen.",
    { { key = "plates", label = "Over the plate", tip = "Your heals rise from the nameplate of whoever you healed (friendly plates: Shift-V)." },
      { key = "mix", label = "Scrolling on screen", tip = "Your heals scroll in the Outgoing area on screen." } },
    function() return CT.Setup() == "plates" and "plates" or "mix" end,
    function(v) CT.SetSetup(v) O:Refresh() end)
  W.Dropdown(p, "Movement", "How your numbers move away from the plate (hits, misses and heals together). "
    .. "Point at a name in the list to see what it does.", CT.MOVES, function() return PL().hit end,
    function(v) local t = PL() t.hit, t.miss, t.heal = v, v, v CT:TestPlates() end)
  Sld(p, "Text size", "How big the numbers are.", 8, 40, 1, PL, "size", nil, Px)
  Sld(p, "Height above the plate", "Where the numbers start.", -40, 120, 1, PL, "yOffset", nil, Px)
  W.Dropdown(p, "Crits", "How every crit looks, here and on screen.", CT.CRIT_STYLES, CT.CritStyleNow,
    function(v) CT.CritPreset(v) O:Refresh() end)
  Chk(p, "Numbers on every enemy", "Off: only your target's plate shows numbers.", PL, "offTarget")
  W.Check(p, "Teammates' damage", "Your party's damage too: smaller, in their class colour, beside yours.",
    function() return TM().on end, function(v) TM().on = v and true or false CT.EV:Roster() end)
  W.Card(p, "Basics", { folded = true, text = "Plates at login, and where text goes when there is no plate." })
  Chk(p, "Show plates when I log in", "Switches the enemy plates on (V) - turn them off yourself (SCT - Damage did the same).", PL, "autoShow")
  Drop(p, "No plate showing", "Where nameplate messages go when the unit has no plate.", function() return Wheres(false, true) end, PL, "fallback")
  W.Card(p, "Movement in detail", { folded = true, text = "Hits, misses and heals each their own way, time, travel and feel." })
  Drop(p, "Hits", "How your hits move. The choices under the lists change to the ways it can go.", CT.MOVES, PL, "hit")
  Drop(p, "Misses", "How Dodge, Parry, Resist and the like move.", CT.MOVES, PL, "miss")
  Drop(p, "Heals", "How heals move.", CT.MOVES, PL, "heal")
  AimRow(p, PL, function() return PL().hit end, false)
  Sld(p, "Time on screen", "How long each text stays.", 0.5, 5, 0.1, PL, "time", nil, Sec1)
  Sld(p, "Travel height", "How far up the text travels.", 20, 300, 5, PL, "height", nil, Px)
  Sld(p, "Travel width", "How far sideways the text can travel.", 20, 300, 5, PL, "width", nil, Px)
  Sld(p, "Random spread", "Each text starts a little left or right at random, so they don't sit on top of each other.", 0, 60, 1, PL, "xVariance", nil, Px)
  Drop(p, "Feel", "How the movement feels: an even pace (classic), smooth, snappy (fast then gliding - easiest to read) or lazy.",
    CT.FEELS, PL, "feel")
  CritCards(p, PL, true, function() SampleCritIn("plate") end)
  W.Card(p, "Look in detail", { folded = true, text = "Icons, your target bigger, and how other enemies' text looks." })
  Drop(p, "Spell icon", "Show the spell icon on nameplate text, and on which side. (The scroll areas each have their own.)", CT.ICONS, PL, "icon")
  Sld(p, "Your target bigger by", "Text on your target is this much bigger.", 1, 2, 0.05, PL, "targetScale", nil, Times)
  Sld(p, "Other enemies' size", "Text on enemies you are not targeting is this size.", 0.4, 1, 0.05, PL, "offScale", nil, Pct)
  Sld(p, "Other enemies' opacity", "Text on enemies you are not targeting is this see-through.", 0.1, 1, 0.05, PL, "offAlpha", nil, Pct)
  Sld(p, "Most texts per plate", "Yours and teammates' are counted apart.", 1, 20, 1, PL, "max")
  W.Card(p, "Keep it tidy", { folded = true, text = "Stops lots of numbers piling on top of each other." })
  Chk(p, "Stack lines", "Fast hits in a straight movement (Vertical, Parabola, Sway, Wave, Zigzag) push the ones above them up a line, never on top of each other.", PL, "stack")
  Chk(p, "Add up the same attack", "The same attack on the same enemy within the merge window (Text and filters) adds "
    .. "to the number already there: \"1840 x3\" instead of three lines.", PL, "merge")
  Chk(p, "Keep text on screen", "Text of a nameplate at the screen edge stays inside the screen.", PL, "clamp")
  W.Card(p, "Teammates in detail", { folded = true, text = "Whose damage, pets, misses, DoTs and extra names." })
  Drop(p, "Whose damage", "A raid in a battleground is a lot of numbers - your party is the tidy choice.", WHO, TM, "who", Roster)
  W.Space(p, 2)
  Chk(p, "Their pets too", "Pets' damage as well.", TM, "pets", Roster)
  Chk(p, "Only on my target", "Teammates' numbers only on the enemy you are targeting.", TM, "onlyTarget")
  Chk(p, "Their misses", "Dodge, Parry, Resist... as words.", TM, "misses")
  Chk(p, "Their damage over time", "Ticks of DoTs too - busy with several warlocks or priests.", TM, "dots")
  W.Edit(p, "Also these players", "Names, comma separated - anyone, in your group or not, on any side.",
    function() return B.db.sct.team.names end, function(v)
      B.db.sct.team.names = v or ""
      Roster()
    end, 220)
  W.Card(p, "Teammates' look", { folded = true, text = "Colour, size and position of your team's numbers." })
  Chk(p, "Class colours", "Off: every teammate in the colour beside it.", TM, "classColor")
  W.Color(p, "Colour", "The colour used when class colours are off.", function() local t = B.db.sct.team return t.r, t.g, t.b end,
    function(r, g, b) local t = B.db.sct.team t.r, t.g, t.b = r, g, b end,
    function() local t = B.DEFAULTS.sct.team return t.r, t.g, t.b, 1 end)
  Chk(p, "Name of who hit", "\"512 Bob\" - the teammate's name after the number.", TM, "sourceName")
  W.Space(p, 2)
  Sld(p, "Size", "Of your own nameplate text size.", 0.4, 1.2, 0.05, TM, "scale", nil, Pct)
  Sld(p, "Opacity", "How solid your team's numbers are.", 0.2, 1, 0.05, TM, "alpha", nil, Pct)
  Sld(p, "Beside yours by", "How far right of the middle of the plate their column is (negative: left).", -120, 120, 2, TM, "x", nil, Px)
  StyleGuide(p)
  O.TabFilter(p)
end

-- ---------------------------------------------------------------- crits and sounds

local function CL() return B.db.sct.critLook end
local CRIT_OUTLINES = { { key = "same", label = "Same as the text" }, { key = "", label = "None" },
                        { key = "OUTLINE", label = "Outline" }, { key = "THICKOUTLINE", label = "Thick outline" } }

-- (16 Nov 2026, user: "crits should be merged into the tab and made easy to setup") no Crits page any more:
-- each scroll area's tab and the Nameplates page have a Crits card for that place (CritCards), and the crit
-- look for every crit sits on General. A crit sample in a place: an area key, or "plate" (your target's plate).
local function SampleCritIn(where)
  if where ~= "plate" then
    CT:Show("2468", 1, 1, 1, where, { crit = true })
    CT:Show("1357", 1, 1, 1, where, { crit = true })
  else
    local tg = U.GuidOf("target")
    if tg and CT:Plate(tg) then
      CT:Show("3579", 1, 0.85, 0.2, "plate", { guid = tg, target = true, crit = true, kind = "crit" })
    else
      CT:Show("2468", 1, 1, 1, "out", { crit = true })
    end
  end
end
local function SampleCrit()
  SampleCritIn("out")
  SampleCritIn("plate")
end
-- the old Crits page's links land on the place's own tab now
O.tabs = O.tabs or {}

-- A place's crits: entrance, size, movement and its turns, and (folded) their own time and travel.
-- T() = the area's or the plates' settings, plate = true for nameplates, sample() = show one.
local function CritRows(p, T, plate, sample)
  Drop(p, "Entrance", "How a crit appears: slam in, pop, spring in, punch, heartbeat, jiggle... Point at a name to see what it does.",
    CT.CRITS, T, "crit", sample)
  Sld(p, "Crit size", "How much bigger crits are than normal hits here.", 1, 3, 0.05, T, "critScale", nil, Times)
  W.Dropdown(p, "Crit movement", "The same as the hits here, staying in place, or any other movement.",
    CT.CRIT_PATHS, function() return CT.CritPath(T(), plate) end, function(v)
      T().critPath = v
      sample()
    end)
end
-- a place's own glow and crit colour (CT.GlowOf, CT.CritColour)
local function GlowRows(p, T, sample)
  W.Dropdown(p, "Glow", "What gets a flash behind it here: nothing, crits, or every message.", CT.GLOWS,
    function() return T().glow or "" end, function(v) T().glow = v ~= "" and v or nil sample() end)
  W.Slider(p, "Glow size", "How big the flash is here.", 0.5, 2, 0.1, function() return T().glowSize or CL().glowSize or 1 end,
    function(v) T().glowSize = v end, Pct)
end
local function CritColourRows(p, T, sample)
  W.Dropdown(p, "Crit colour here", "Crits here: as all crits, in their message's colour, or one colour of their own.", CT.CRIT_COLOURS,
    function() return T().critTint or "" end, function(v) T().critTint = v ~= "" and v or nil sample() end)
end
local function SetOwnCrit(T) return function(r, g, b) local t = T() t.critR, t.critG, t.critB, t.critTint = r, g, b, "own" end end
local function CritDefault() local L = B.DEFAULTS.sct.critLook return L.r, L.g, L.b, 1 end
-- one place's crits, glow and crit colour as settings for its right-click menu: the page's own rows, nothing drawn
-- what a place writes next to the number: the same two ticks as its right-click menu
function SayRows(p, key, T)
  W.Check(p, "Mob or player name", "\"Elder Mottled Boar: 133\" here.", function() return CT.EV.Says(key(), "names") end,
    function(v) T().names = v end)
  W.Check(p, "Spell name", "\"133 (Shoot)\" here.", function() return CT.EV.Says(key(), "spellNames") end,
    function(v) T().spellNames = v end)
end
function CT.PlaceCtls(what, key)
  local function T() return key == "plate" and PL() or B.db.sct.areas[key] or {} end
  local function Sample() SampleCritIn(key) end
  return W.Ctls(function(p)
    if what == "crits" then CritRows(p, T, key == "plate", Sample)
    elseif what == "glow" then GlowRows(p, T, Sample)
    else CritColourRows(p, T, Sample) end
  end)
end
function CT.PickOwnCrit(key, after)
  local function T() return key == "plate" and PL() or B.db.sct.areas[key] or {} end
  local r, g, b = CT.OwnCrit(T())
  local how = T().critTint
  CT.PickRGB("Crit colour here", r, g, b, SetOwnCrit(T), CritDefault, after, function() T().critTint = how end)
end

function CritCards(p, T, plate, sample)
  W.Card(p, "Crits in detail", { folded = true, text = "How crits appear and move here. Point at a name in a list to see what it does.",
    tip = "The crit look for every crit (letters, colour, flash, mark) is on the General tab." })
  CritRows(p, T, plate, sample)
  AimRow(p, T, function() return CT.CritPath(T(), plate) end, true, sample,
    "Crits go the same way as the hits here. Pick a crit movement above to turn crits their own way.")
  W.Card(p, "Crits: own time and travel", { folded = true,
    text = "Off: crits stay as long and travel as far as the hits here. On: the settings below are just for crits.",
    on = { function() return T().critOwn end, function(v)
      local t = T()
      t.critOwn = v and true or nil
      -- (starts from the hits' values, so switching it on changes nothing yet)
      if v then
        t.critTime = t.critTime or t.time
        t.critHeight = t.critHeight or t.height
        t.critWidth = t.critWidth or t.width
      end
    end, "Crits get their own time on screen and travel here." } })
  W.Slider(p, "Time on screen", "How long a crit stays here ('Crits stay longer' on General still adds to it).", 0.5, 8, 0.1,
    function() return T().critTime or T().time end, function(v) T().critTime = v end, Sec1)
  W.Slider(p, "Travel height", "How far up (or down) crits travel.", 20, 600, 5,
    function() return T().critHeight or T().height end, function(v) T().critHeight = v end, Px)
  W.Slider(p, "Travel width", "How far sideways crits can travel.", 20, 600, 5,
    function() return T().critWidth or T().width end, function(v) T().critWidth = v end, Px)
  W.Card(p, "Glow and crit colour", { folded = true, text = "Just for this place. 'Same as all' follows Looks and letters. Each message's own colour is on Messages and sounds." })
  GlowRows(p, T, sample)
  CritColourRows(p, T, sample)
  W.Color(p, "Own crit colour", "The colour of crits here. Picking one switches it on.", function() return CT.OwnCrit(T()) end, SetOwnCrit(T), CritDefault)
end

-- One-click looks for crits.
local function CritPreset(which)
  local L, P = B.db.sct.critLook, B.db.sct.plates
  local path = which == "pop" and "same" or nil -- (in the line of the hits; the others as their entrance goes)
  P.critPath, P.critOwn = path, nil
  NoOwn(P)
  -- (16 Dec 2026) only Blizzard turns "Only the number" on: every other look turns it back off
  L.numberOnly = false
  for _, k in ipairs(CT.AREA_ALL) do
    B.db.sct.areas[k].critPath, B.db.sct.areas[k].critOwn = path, nil
    NoOwn(B.db.sct.areas[k])
  end
  if which == "loud" then
    L.outline, L.tint, L.r, L.g, L.b, L.glow, L.glowSize, L.mark, L.hold = "THICKOUTLINE", true, 1, 0.82, 0.1, true, 1.3, "bang", 1.4
    P.crit, P.critScale = "pow", 1.8
    for _, k in ipairs(CT.AREA_ALL) do B.db.sct.areas[k].crit, B.db.sct.areas[k].critScale = "pow", 1.7 end
  elseif which == "pop" then
    L.outline, L.tint, L.glow, L.mark, L.hold, L.numberOnly = "same", false, false, "none", 1.15, true
    P.crit, P.critScale = "sticky", 1.35
    for _, k in ipairs(CT.AREA_ALL) do B.db.sct.areas[k].crit, B.db.sct.areas[k].critScale = "sticky", k == "note" and 1.1 or 1.3 end
  elseif which == "clean" then
    L.outline, L.tint, L.glow, L.mark, L.hold = "same", false, false, "none", 1
    P.crit, P.critScale = "normal", 1.4
    for _, k in ipairs(CT.AREA_ALL) do B.db.sct.areas[k].crit, B.db.sct.areas[k].critScale = "normal", 1.4 end
  elseif which == "springy" then
    L.outline, L.tint, L.r, L.g, L.b, L.glow, L.glowSize, L.mark, L.hold = "THICKOUTLINE", true, 1, 0.82, 0.1, true, 1, "none", 1.25
    P.crit, P.critScale = "elastic", 1.7
    for _, k in ipairs(CT.AREA_ALL) do B.db.sct.areas[k].crit, B.db.sct.areas[k].critScale = "elastic", 1.6 end
  else   -- the game's
    L.outline, L.tint, L.glow, L.mark, L.hold, L.numberOnly = "same", false, false, "none", 1, true
    P.crit, P.critScale = "blizzard", 1.5
    for _, k in ipairs(CT.AREA_ALL) do B.db.sct.areas[k].crit = "blizzard" end
  end
  SampleCrit()
end
CT.CritPreset = CritPreset

-- (14 Dec 2026) the four crit looks as one list for the simple cards; "own" when something was changed by hand
CT.CRIT_STYLES = { { key = "pop", label = "Pop (a little bigger, short pop)", tip = "Crits pop in a little bigger and settle at once: no flash, no colour change." }, { key = "loud", label = "Loud (gold, slams in, flash)", tip = "Thick gold numbers that slam in with a starburst and a !" }, { key = "clean", label = "Clean (just bigger)", tip = "Crits are only bigger: no flash, no colour change." },
  { key = "blizzard", label = "Blizzard (the game's pop)", tip = "Like the game's own crits: the number pops big and moves on." }, { key = "springy", label = "Springy (elastic, flash)", tip = "Gold crits that spring in with a bounce and a flash." },
  { key = "own", label = "Your own mix", tip = "You changed crit settings by hand (Crits in detail). Pick a style to replace them." } }
CT.CritPreset = function(v) if v ~= "own" then CritPreset(v) end end
CT.CritStyleNow = function()
  local P, L = B.db.sct.plates, B.db.sct.critLook
  if P.crit == "pow" and L.mark == "bang" then return "loud" end
  if P.crit == "normal" and not L.glow then return "clean" end
  if P.crit == "blizzard" then return "blizzard" end
  if P.crit == "sticky" and not L.glow then return "pop" end
  if P.crit == "elastic" then return "springy" end
  return "own"
end

local function PlaySnd(v) CT.PlaySound(v) end

-- General's crit cards: one-click crit styles, the crit look for every crit, big messages.
function CritLookCards(p)
  W.Card(p, "Crit look", { text = "One click for every crit, then the letters, colour, flash and mark every crit gets.",
    tip = "How crits appear and move in each place is on that place's tab: Scroll areas (each area) and Nameplates." })
  W.Buttons(p, {
    { "Show a crit", Shot("crit", SampleCrit), 100, "A crit in the Outgoing area and on your target's nameplate.", on = Shooting("crit") },
    { "Pop", function() CritPreset("pop") end, 70, "A little bigger with a short pop, no flash.",
      on = function() return B.db.sct.plates.crit == "sticky" and not B.db.sct.critLook.glow end },
    { "Loud", function() CritPreset("loud") end, 70, "Thick gold numbers that slam in with a flash and a !",
      on = function() return B.db.sct.plates.crit == "pow" and B.db.sct.critLook.mark == "bang" end },
    { "Clean", function() CritPreset("clean") end, 70, "Just bigger, no flash.",
      on = function() return B.db.sct.plates.crit == "normal" and not B.db.sct.critLook.glow end },
    { "Blizzard", function() CritPreset("blizzard") end, 80, "The game's crit: the number pops and moves on.",
      on = function() return B.db.sct.plates.crit == "blizzard" end },
    { "Springy", function() CritPreset("springy") end, 80, "Gold crits that spring in elastic, with a flash.",
      on = function() return B.db.sct.plates.crit == "elastic" end },
  })
  local fonts = { { key = "", label = "Same as the text" } }
  local list = W.Fonts()
  for i = 1, table.getn(list) do table.insert(fonts, list[i]) end
  Drop(p, "Crit font", "A bold one stands out: Die Die Die, Londrina Solid, Squada One, Big Noodle Titling...", fonts, CL, "font", SampleCrit)
  Drop(p, "Crit outline", "A dark edge around crit numbers.", CRIT_OUTLINES, CL, "outline", SampleCrit)
  Chk(p, "Crits in their own colour", "Instead of the message's colour.", CL, "tint", SampleCrit)
  W.Color(p, "Crit colour", "The colour crits use when 'Crits in their own colour' is ticked.", function() local L = CL() return L.r, L.g, L.b end,
    function(r, g, b) local L = CL() L.r, L.g, L.b = r, g, b end,
    function() local L = B.DEFAULTS.sct.critLook return L.r, L.g, L.b, 1 end)
  Chk(p, "Flash behind crits", "A starburst in the crit's colour that flares and fades.", CL, "glow", SampleCrit)
  Chk(p, "Only the number", "No spell name, school or names on crits - shorter and punchier.", CL, "numberOnly")
  Sld(p, "Flash size", "How big the flash behind crits is.", 0.5, 2, 0.1, CL, "glowSize", nil, Pct)
  Sld(p, "Crits stay longer", "Time on screen of a crit compared with a hit.", 1, 2.5, 0.05, CL, "hold", nil, Times)
  Drop(p, "Mark crits", "A sign beside crit numbers, like ! or *", CT.MARKS, CL, "mark", SampleCrit)
  W.Card(p, "Big messages", { folded = true, text = "Messages ticked 'big' on the Messages page show bigger with a flash.",
    tip = "On the Messages page any message can be ticked big: it shows bigger, with the same flash." })
  Sld(p, "Big size", "How much bigger big messages are.", 1, 2.5, 0.05, DB, "bigScale", nil, Times)
  Chk(p, "Flash behind big ones", "The same flash crits get.", DB, "bigGlow")
end

-- Sounds and warnings (on Messages and sounds)
local function SoundCards(p)
  W.Card(p, "Warnings", { tip = "Big text when your health or mana gets low." })
  Sld(p, "Low health under", "A warning when your health drops below this.", 5, 90, 5, DB, "lowHp", nil, function(v) return v .. "%" end)
  Sld(p, "Low mana under", "A warning when your mana drops below this.", 5, 90, 5, DB, "lowMana", nil, function(v) return v .. "%" end)
  W.Card(p, "Sounds", { text = "Sounds for killing blows and big crits. Picking a sound plays it." })
  Drop(p, "Killing blow", "Plays when you get a killing blow.", CT.SOUNDS, DB, "killSound", PlaySnd)
  W.Space(p, 2)
  Drop(p, "Crit sound", "Plays on crits at least as big as the number beside it.", CT.SOUNDS, DB, "critSoundKey", PlaySnd)
  Sld(p, "...for crits from", "Your crits at least this big (0 = off).", 0, 10000, 100, DB, "critSound")
  Drop(p, "Huge crit sound", "Plays on crits at least as big as the number beside it (instead of the crit sound).", CT.SOUNDS, DB, "hugeCritKey", PlaySnd)
  Sld(p, "...for huge crits from", "0 = off. Wins over the crit sound.", 0, 20000, 100, DB, "hugeCrit")
  W.Card(p, "Your own sounds", { folded = true, text = "Use up to four sound files of your own (see the tooltip on this bar for where to put them).",
    tip = "Put .wav or .mp3 files in Interface\\AddOns\\UpsiUI (or pfUI)\\img\\sct\\sounds\\custom\\ and type their names here "
      .. "(finishhim.mp3). New files are read when the game starts, not on /reload." })
  for i = 1, 4 do
    local n = i
    W.Edit(p, "Your sound " .. n, nil, function() return B.db.sct.mySounds[n] end, function(v)
      B.db.sct.mySounds[n] = v or ""
      CT.PlaySound("my" .. n)
    end, 170)
  end
  W.Buttons(p, {
    { "Play 1", function() CT.PlaySound("my1") end, 64 }, { "Play 2", function() CT.PlaySound("my2") end, 64 },
    { "Play 3", function() CT.PlaySound("my3") end, 64 }, { "Play 4", function() CT.PlaySound("my4") end, 64 },
  })
end

-- ---------------------------------------------------------------- messages (grid)

local COL = { check = 0, label = 22, color = 172, where = 198, crit = 314, big = 342, sound = 370 }

-- the colour picker for one colour: set(r, g, b) live, def() its default, after() when it changed; Cancel puts it back
-- (undo: what else to put back then)
function CT.PickRGB(what, r, g, b, set, def, after, undo)
  local function Go(nr, ng, nb)
    set(nr, ng, nb)
    if after then after() end
  end
  if W.PickerDefault then W.PickerDefault(def()) end
  if W.PickerWhat then W.PickerWhat("Combat text  >  " .. W.T(what)) end
  ColorPickerFrame.func = function() Go(ColorPickerFrame:GetColorRGB()) end
  ColorPickerFrame.opacityFunc = nil
  ColorPickerFrame.cancelFunc = function()
    Go(r, g, b)
    if undo then undo() end
  end
  ColorPickerFrame.hasOpacity = nil
  ColorPickerFrame:SetColorRGB(r, g, b)
  ColorPickerFrame:SetFrameStrata("FULLSCREEN_DIALOG")
  ShowUIPanel(ColorPickerFrame)
end
function CT.MessageDefault(key)
  local d = B.DEFAULTS.sct.events[key]
  if d and d.r then return d.r, d.g, d.b, 1 end
end
function CT.PickMessage(key, after)
  local s = B.db.sct.events[key]
  CT.PickRGB(CT.EVENT[key].label or "Colour", s.r, s.g, s.b, function(r, g, b) s.r, s.g, s.b = r, g, b end,
    function() return CT.MessageDefault(key) end, after)
end

local function EventRow(p, key)
  local e = CT.EVENT[key]
  local function S() return B.db.sct.events[key] end
  local row = W.Row(p, 24, 0, 1)
  local cb = W.CheckBox(row, 16)
  cb:SetPoint("LEFT", row, "LEFT", COL.check + 2, 0)
  cb:SetScript("OnClick", function() S().on = this:GetChecked() and true or false end)
  local label = W.Font(row:CreateFontString(nil, "OVERLAY"), 11, W.C.text[1], W.C.text[2], W.C.text[3])
  label:SetPoint("LEFT", row, "LEFT", COL.label, 0)
  label:SetWidth(COL.color - COL.label - 6)
  label:SetHeight(24)
  label:SetJustifyH("LEFT")
  label:SetText(e.label)
  -- colour swatch
  local sw = W.Swatch(row, 16)
  sw:SetPoint("LEFT", row, "LEFT", COL.color, 0)
  local fill = sw.fill
  -- (23 Nov 2026, Javelin) right-click = the message's default colour; the picker has Default and a hex box
  sw:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  W.Tip(sw, e.label, "Click: pick its colour (Default and a hex box are under the picker).\nRight-click: back to the default colour.")
  sw:SetScript("OnClick", function()
    local function Paint() local s = S() fill:SetVertexColor(s.r, s.g, s.b) end
    if arg1 == "RightButton" then
      local s, dr, dg, db = S(), CT.MessageDefault(key)
      if dr then s.r, s.g, s.b = dr, dg, db Paint() end
      return
    end
    CT.PickMessage(key, Paint)
  end)
  -- where it scrolls from
  local wf, whereRefresh = W.MiniDrop(row, 104, function() return Wheres(true, false) end, function() return S().area end,
    function(v) S().area = v end, 140)
  wf:SetPoint("LEFT", row, "LEFT", COL.where + 4, 0)
  -- always crit
  local cc = W.CheckBox(row, 16)
  cc:SetPoint("LEFT", row, "LEFT", COL.crit + 3, 0)
  cc:SetScript("OnClick", function() S().crit = this:GetChecked() and true or false end)
  -- big: bigger, with the flash (Crits sets how much)
  local bg = W.CheckBox(row, 16)
  bg:SetPoint("LEFT", row, "LEFT", COL.big + 3, 0)
  bg:SetScript("OnClick", function() S().big = this:GetChecked() and true or false end)
  -- sound
  local sf, soundRefresh = W.MiniDrop(row, 120, CT.SOUNDS, function() return S().sound end, function(v)
    S().sound = v
    CT.PlaySound(v)
  end, 170)
  sf:SetPoint("LEFT", row, "LEFT", COL.sound + 6, 0)
  table.insert(p.items, { Refresh = function()
    local s = S()
    cb:SetChecked(s.on and 1 or nil)
    cc:SetChecked(s.crit and 1 or nil)
    bg:SetChecked(s.big and 1 or nil)
    fill:SetVertexColor(s.r, s.g, s.b)
    whereRefresh()
    soundRefresh()
  end })
  W.Tip(cb, e.label, "Tick to show this message.")
  W.Tip(sw, e.label, "Its colour. Click to pick another.")
  W.Tip(wf, e.label, "Where it comes from: one of the screen areas, or the nameplate of the other person.")
  W.Tip(cc, e.label, "Always show it as a crit (bigger, with the crit movement).")
  W.Tip(bg, e.label, "Bigger, with a flash, so it stands out (how much bigger: Looks and letters > Big messages).")
  W.Tip(sf, e.label, "A sound when it happens. Picking one plays it.")
  table.insert(W.index, { page = p, card = p.cur, label = e.label, desc = "A message type: on, colour, where it comes from, crit, big, sound.", region = row })
end

local OPEN_GROUPS = {}
GROUP_TEXT = {
  ["in"] = "Hits, misses and debuffs that land on you.",
  heal = "Heals, mana, rage and energy you get, and buffs you gain or lose.",
  out = "The damage you deal - from the enemy's nameplate or on screen.",
  outheal = "Heals you cast on others.",
  warn = "Low health, low mana, combat start and end, procs, cooldowns ready.",
  reward = "Honor, experience, reputation, loot and money.",
  obg = "OctoBG's own warnings shown as combat text.",
}

BUILD.ctevents = function(p)
  W.Heading(p, "Messages and sounds", {
    on = MASTER,
    text = "Every kind of combat text: show it, its colour, where it comes from, always a crit, big, and a sound.",
    about = "Tick to show a message. The swatch is its colour. Where it comes from: a screen area, or the nameplate of "
      .. "the other unit. Crit = always shown as a crit. Big = bigger with a flash so it stands out (Looks and letters > Big messages sets how "
      .. "much). Sound: picking one plays it.\n\nThe sound lists hold the game's alerts, gunshots and explosions, boss "
      .. "kill lines (\"Die, insect!\"), crowd cheers and victory horns, BigWigs' voices and four files of your own." })
  -- (14 Dec 2026, user: "get it simple") one switch per kind of message first; the grid folds away under it
  W.Card(p, "What shows", { basic = true, text = "Tick a kind to show every message in it. The buttons above open each kind, message by message." })
  for g = 1, table.getn(GROUPS()) do
    local gk, gl = GROUPS()[g][1], GROUPS()[g][2]
    W.Check(p, gl, GROUP_TEXT[gk] or gl, function()
      for _, e in ipairs(CT.EVENTS) do if e.group == gk and B.db.sct.events[e.key] and B.db.sct.events[e.key].on then return true end end
      return false
    end, function(v)
      for _, e in ipairs(CT.EVENTS) do if e.group == gk and B.db.sct.events[e.key] then B.db.sct.events[e.key].on = v and true or false end end
      O:Refresh()
    end)
  end
  W.Card(p, "Killing blows", { basic = true, text = "How a kill of yours shows." })
  Drop(p, "Your killing blows", "A skull beside the number that killed, or a line of its own in the Messages area.",
    { { key = "number", label = "A skull on the last hit", tip = "The number that killed gets a skull. No extra message." },
      { key = "line", label = "A line in Messages", tip = "\"Killing Blow!\" with the name, as one of the messages." } }, DB, "killStyle", function()
      CT:Show("1840", 1, 1, 1, "out", {})
      if DB().killStyle == "number" and CT.live[CT.nlive] then CT:MarkKill(CT.live[CT.nlive])
      else CT:Show("Killing Blow! Defias Pillager", 1, .25, .25, "note", {}) end
    end)
  -- (28 Dec 2026, Eldriq) looted items: colour, icon, lowest quality
  W.Card(p, "Looted items", { basic = true, text = "How items you loot show. Every change shows three samples." })
  local function Demo() CT.EV:LootDemo() end
  W.Check(p, "Show items you loot", "The same switch as \"Items looted\" in the list of messages below.",
    function() return DB().events.loot and DB().events.loot.on and true or false end,
    function(v) if DB().events.loot then DB().events.loot.on = v and true or false end Demo() O:Refresh() end)
  Chk(p, "Name in the item's quality colour", "Grey, white, green, blue, purple, as in your bags. Off = the colour picked for \"Items looted\".", DB, "lootColor", Demo)
  Chk(p, "Item icon beside the name", "The item's picture, also when spell icons are switched off. Its side is the area's own setting.", DB, "lootIcon", Demo)
  Drop(p, "Hide items below", "Items below this quality are not shown. Most quest items are white. Off = every item shows.",
    { { key = 0, label = "Off" }, { key = 1, label = "Common (white)" }, { key = 2, label = "Uncommon (green)" },
      { key = 3, label = "Rare (blue)" }, { key = 4, label = "Epic (purple)" } }, DB, "lootMin", Demo)
  W.Buttons(p, {
    { "Defaults", function()
      B.db.sct.events = {}
      Fill(B.db.sct.events, B.DEFAULTS.sct.events)
    end, 80, "Every message type back to how it started (formats too)." },
  })
  for g = 1, table.getn(GROUPS()) do
    local grp = GROUPS()[g]
    W.Card(p, grp[2], { folded = not OPEN_GROUPS[grp[1]], text = GROUP_TEXT[grp[1]] })
    local cols = W.Row(p, 12, 0, 0)
    local function Col(text, x)
      local fs = W.Font(cols:CreateFontString(nil, "OVERLAY"), 10, W.C.dim[1], W.C.dim[2], W.C.dim[3])
      fs:SetPoint("LEFT", cols, "LEFT", x, 0)
      fs:SetText(text)
    end
    Col("show", COL.check)
    Col("colour", COL.color - 4)
    Col("where it comes from", COL.where + 4)
    Col("crit", COL.crit + 2)
    Col("big", COL.big + 3)
    Col("sound", COL.sound + 6)
    for i = 1, table.getn(CT.EVENTS) do
      local e = CT.EVENTS[i]
      if e.group == grp[1] then EventRow(p, e.key) end
    end
  end
  SoundCards(p)
  O.TabFilter(p)
end

-- ---------------------------------------------------------------- text and filters

BUILD.ctfilters = function(p)
  W.Heading(p, "Text and filters", {
    on = MASTER,
    text = "What every text says, what is left out, which buffs are procs, and each message's wording.",
    about = "Formats: %a amount, %s spell, buff, item or other thing, %n the other unit's name, %t the kind (Dodge, "
      .. "Fire, Rage, Falling...). Spell names and names are added by themselves when the format leaves them out and "
      .. "their boxes under What the texts say are ticked. Press Enter to save; empty = the original.\n\nLists: names "
      .. "separated by commas, as the game spells them. Press Enter to save." })
  -- (14 Dec 2026, user: "get it simple") the five that matter most first; the rest folds away
  W.Card(p, "The main ones", { basic = true, text = "Less clutter in one click each. The detail is behind the buttons above." })
  Chk(p, "Hide damage procs", "Weapon enchants and item procs (Fire Strike, Lightning Strike...) are not shown. "
    .. "Your melee and your own spells still are.", DB, "hideProcs")
  Chk(p, "Only damage on my target", "Your damage to anyone else is not shown (SCT - Damage).", DB, "targetOnly")
  Chk(p, "Merge hits", "Several hits of one spell within a moment become one text with the total and \"x3\".", DB, "merge")
  Chk(p, "Short numbers", "12.3k, 1.2m.", DB, "abbreviate")
  -- (for every place at once: an area's own choice is dropped)
  local function All(what, label, tip)
    W.Check(p, label, tip, function() return DB()[what] end, function(v)
      DB()[what], PL()[what] = v, nil
      for _, k in ipairs(CT.AREA_ALL) do DB().areas[k][what] = nil end
    end)
  end
  All("spellNames", "Spell names", "\"2468 (Shadow Bolt)\". One area can differ: right-click it in the preview.")
  All("names", "Mob and player names", "\"Elder Mottled Boar: 512\" in the scrolling areas (nameplates already show who). "
    .. "One area can differ: right-click it in the preview.")
  -- (9 Nov 2026, user: a friend's texts spam weapon procs - "ignore spells we
  -- choose or damage procs ? easily")
  W.Card(p, "Spells left out", { folded = true, icon = "Interface\\Icons\\Spell_Fire_FlameShock",
    text = "Spells whose numbers you never want to see. Click one you saw lately, or type names." })
  local EV = CT.EV
  W.Note(p, "Seen lately - click to hide or show again (gold = a proc, red edge = hidden):")
  BUILD.recent = {}
  local per, bw = 4, math.floor((W.CW - 3 * 6 - 40) / 4)
  for r = 1, 4 do
    local row = W.Row(p, 22, 0, 4)
    for c = 1, per do
      local b = W.Button(row, "", bw, 20)
      b:SetPoint("LEFT", row, "LEFT", (c - 1) * (bw + 6), 0)
      b:SetScript("OnClick", function()
        if not this.spell then return end
        EV.ListSet("hideSpells", this.spell, not EV.Listed(DB().hideSpells, this.spell))
        BUILD.PaintRecent()
      end)
      b:SetScript("OnEnter", function()
        if not this.spell then return end
        GameTooltip:SetOwner(this, "ANCHOR_TOP")
        GameTooltip:SetText(this.spell)
        GameTooltip:AddLine(EV.Listed(DB().hideSpells, this.spell) and "Hidden: click to show it again."
          or "Click: never show this spell's numbers.", 1, 1, 1, 1)
        GameTooltip:Show()
      end)
      b:SetScript("OnLeave", function() GameTooltip:Hide() end)
      table.insert(BUILD.recent, b)
    end
    if r == 1 then
      row:SetScript("OnUpdate", function()
        if (this.tick or 0) > GetTime() then return end
        this.tick = GetTime() + 1
        BUILD.PaintRecent()
      end)
    end
  end
  function BUILD.PaintRecent()
    local list = EV.recent or {}
    for i, b in ipairs(BUILD.recent) do
      local e = list[i]
      if e then
        local hidden = EV.Listed(DB().hideSpells, e.name)
        b.spell = e.name
        b:SetText(e.name)
        b:Show()
        local l = hidden and { .9, .25, .25 } or { .25, .26, .3 }
        b:SetBackdropBorderColor(l[1], l[2], l[3], 1)
        if b.label then
          if hidden then b.label:SetTextColor(.55, .55, .6)
          elseif e.proc then b.label:SetTextColor(1, .82, .3)
          else b.label:SetTextColor(1, 1, 1) end
        end
      else
        b.spell = nil
        b:Hide()
      end
    end
  end
  BUILD.PaintRecent()
  W.Edit(p, "Hidden spells", "Never shown as damage, heals or misses - yours or done to you. Names separated by commas, "
    .. "as the game spells them. Also: /sct hide Fire Strike, /sct show Fire Strike.",
    function() return DB().hideSpells end, function(v) DB().hideSpells = v BUILD.PaintRecent() end, 280)
  W.Edit(p, "Procs still shown", "With \"Hide damage procs\" on, these procs still show (e.g. Seal of Command's "
    .. "Judgement, a proc you want to watch).", function() return DB().keepProcs end, function(v) DB().keepProcs = v end, 280)
  W.Buttons(p, { { "Show every spell again", function() DB().hideSpells = "" BUILD.PaintRecent() end, nil,
    "Empties the hidden spells list." } })

  W.Card(p, "What the texts say", { folded = true, text = "What is written next to the numbers." })
  Chk(p, "Damage school", "\"<Fire>\" after spell damage.", DB, "schoolNames")
  Chk(p, "Colour spells by school", "Fire orange, frost blue, shadow purple... instead of the message colour.", DB, "schoolColors")
  Chk(p, "Healer names", "\"+1300 (Healbot)\" on heals you get.", DB, "healerNames")
  Chk(p, "Resisted, blocked, absorbed", "\"-300 (120 resisted)\".", DB, "showResist")
  Chk(p, "Glancing ~ and crushing ^", "A ~ after glancing hits and a ^ after crushing ones.", DB, "showGlance")
  Chk(p, "Overheal (estimated)", "\"+1300 {400}\" - from your health before the heal; may be off by a tick.", DB, "overheal")
  Chk(p, "Your heals on yourself", "Show heals you cast on yourself.", DB, "selfHeals")
  O.Part(p, "Numbers")
  Chk(p, "Thousands separators", "12,345 (when not shortened).", DB, "commas")
  W.Space(p, 2)
  Drop(p, "Long spell names", "Shorten long spell names so texts stay small.", { { key = "off", label = "In full" }, { key = "cut", label = "Cut after N letters" },
    { key = "initials", label = "Initials (SB)" } }, DB, "truncate")
  Sld(p, "Letters kept", "How many letters are kept when names are cut.", 6, 30, 1, DB, "truncateLen")
  W.Card(p, "Less clutter", { folded = true, text = "Hide or shrink the small stuff so the numbers that matter stand out." })
  Chk(p, "Hide small hits", "Hide hits under \"Small hits below\" instead of shrinking them.", DB, "smallHide")
  Chk(p, "Regeneration ticks", "Energy, rage and mana regeneration as power gains (SCT's \"all power\").", DB, "regen")
  Chk(p, "Power gains when full", "Show mana, rage or energy gains even when you are already full.", DB, "fullPower")
  W.Space(p, 2)
  O.Part(p, "Thresholds")
  Sld(p, "Merge window", "Hits this close together are added up into one number.", 0.1, 1.5, 0.1, DB, "mergeTime", nil, Sec1)
  Sld(p, "Power gains every", "Mana, rage and energy gains add up and show once per this many seconds (0 = each).", 0, 10, 0.5, DB, "throttlePower", nil,
    function(v) return (v == 0) and "each" or Sec1(v) end)
  Sld(p, "Smallest damage shown", "Hits below this are not shown at all (0 = all).", 0, 2000, 10, DB, "minDamage")
  Sld(p, "Smallest heal shown", "Heals smaller than this are not shown (0 = all).", 0, 2000, 10, DB, "minHeal")
  Sld(p, "Smallest power gain", "Mana, rage or energy gains smaller than this are not shown.", 0, 200, 1, DB, "minPower")
  Sld(p, "Small hits below", "Smaller text for hits under this amount (0 = off).", 0, 2000, 10, DB, "smallBelow")
  Sld(p, "Small hit size", "How small the small hits are.", 0.4, 1, 0.05, DB, "smallScale", nil, Pct)
  W.Card(p, "Buffs, procs and cooldowns", { folded = true, text = "Lists of names, separated by commas, as the game spells them. Press Enter to save." })
  W.Edit(p, "Proc buffs", "These buffs show as a proc alert (\"Clearcasting!\", Messages area) instead of a plain buff.",
    function() return B.db.sct.procs end, function(v) B.db.sct.procs = v end, 280)
  W.Edit(p, "Hidden auras", "Never shown as gained or fading (long buffs, auras you do not care about).",
    function() return B.db.sct.hideAuras end, function(v) B.db.sct.hideAuras = v end, 280)
  W.Edit(p, "Never say ready", "Cooldowns that never announce they are ready.",
    function() return B.db.sct.cdExclude end, function(v) B.db.sct.cdExclude = v end, 280)
  Sld(p, "Ready: cooldowns from", "Only spells with a cooldown this long say when they are ready.", 2, 120, 1, DB, "cdReadyMin", nil,
    function(v) return v .. " s" end)
  for g = 1, table.getn(GROUPS()) do
    W.Card(p, "Formats: " .. string.lower(GROUPS()[g][2]), { folded = true, text = "The wording of each message. %a = amount, %s = spell, %n = name, %t = kind. Empty = the original." })
    for i = 1, table.getn(CT.EVENTS) do
      local e = CT.EVENTS[i]
      if e.group == GROUPS()[g][1] then
        local key = e.key
        W.Edit(p, e.label, nil, function() return B.db.sct.events[key].fmt end, function(v)
          if v == "" then v = B.DEFAULTS.sct.events[key].fmt end
          B.db.sct.events[key].fmt = v
        end, 260)
      end
    end
  end
  O.TabFilter(p)
end

-- ---------------------------------------------------------------- the window's list

-- most used first (user, 22 Oct 2026: "regroup and tidy the combat text pages like the nameplates")
O:AddPage("Combat Text", "ctplates", "Over nameplates", BUILD.ctplates)
O:AddPage("Combat Text", "ctareas", "Scrolling areas", BUILD.ctareas)
O:AddPage("Combat Text", "ctgeneral", "Looks and letters", BUILD.ctgeneral)
O:AddPage("Combat Text", "ctevents", "Messages and sounds", BUILD.ctevents)
O:AddPage("Combat Text", "ctfilters", "Text and filters", BUILD.ctfilters)

-- /sct opens these pages (SCT's own command when SCT itself is not loaded)
-- (27 Dec 2026) /upsiui sct ... while the part "Combat Text" is off: sct.lua, which has these words, did not run
if not B.live then
  local slash = SlashCmdList.PFUI
  SlashCmdList.PFUI = function(msg, box)
    local _, _, sub = string.find(string.lower(msg or ""), "^sct%s*(%a*)")
    if not sub or B.live then return slash(msg, box) end
    if sub == "on" then CT:SetEnabled(true)
    elseif sub == "test" then CT:TestMode(true)
    else B:Print("the part \"Combat Text\" is switched off. |cffffffff/upsiui sct on|r starts it.") end
  end
end
if not (IsAddOnLoaded("sct") or IsAddOnLoaded("SCT")) then
  _G.SLASH_PFUISCT1 = "/sct"
  _G.SlashCmdList.PFUISCT = function(msg)
    local rest = string.lower(msg or "")
    -- /sct hide <spell>, /sct show <spell>: the hidden spells list
    local _, _, verb, spell = string.find(msg or "", "^%s*(%a+)%s+(.-)%s*$")
    verb = verb and string.lower(verb)
    if (verb == "hide" or verb == "show") and spell and spell ~= "" then
      CT.EV.ListSet("hideSpells", spell, verb == "hide")
      DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r combat text: " .. spell .. (verb == "hide" and " hidden." or " shown again."))
      return
    end
    if rest == "on" or rest == "off" then
      CT:SetEnabled(rest == "on")
    elseif rest == "test" then
      CT:TestMode(not CT:Testing())
    elseif rest == "plates" then
      CT:TestPlates()
    elseif rest == "preview" or rest == "crit" or rest == "plate" then
      CT:Preview(rest)
    else
      O:Open("ctplates")
    end
  end
end
end)
