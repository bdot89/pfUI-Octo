if UpsiUI_Skip then return end pfUI:RegisterModule("talentplan", "vanilla", function ()
  -- pfUI Octo :: talent planner, part of the talent spec changer (gear-specs.lua).
  -- (4 Dec 2026, Lo5t1ncyb3r on Discord: "a talent system. you can preplan it out and have it auto select the
  -- talents in your build and also ... copy and paste from the octowow talent build site", idea from
  -- KrekoG/SpecialTalentUI - no licence stated there, so nothing of its code is used; user: "seamlessly merge
  -- with what we have in pfUI ... merge in with our talent changer".)
  -- Each talent spec (C.gear.specs[slot]) can hold a planned build (.plan); there is one more for when no spec is
  -- on (C.gear.plan). The plan of the spec on now (C.gear.specnow) is the one learned: as you level, or after a
  -- spec switch / reset at the Goblin Brainwashing Device, the free points go into it (C.gear.planauto).
  --
  -- A plan is kept as octowow.st's own talent calculator code, so a link pasted from the site is the plan as is:
  --   https://octowow.st/talents/<class>/?points=<tree1>-<tree2>-<tree3>
  -- (read from the site's code, 4 Dec 2026: each tree = 28 talent places, 4 columns x 7 rows, place =
  -- (row - 1) * 4 + column - 1; each place's points as 3 bits, all 84 bits cut into bytes (the last 4 bits as a
  -- byte of their own), base64, the "=" and then every trailing "A" cut off. An older single code ending in "="
  -- holds all 84 places of the three trees in one.) Places map to the client's talents by their tier / column,
  -- so the server's own talents fit too.
  --
  -- Learning never sends a talent twice: LearnTalent is asynchronous and not idempotent, so each point waits until
  -- its rank is seen to go up (or gives up after a few seconds) before the next is sent.
  local GR = pfUI.gear
  local GS = GR and GR.specs
  local TP = {}
  pfUI.talentplan = TP
  if GS then GS.plan = TP end

  local CLASSES = { WARRIOR = "warrior", PALADIN = "paladin", HUNTER = "hunter", ROGUE = "rogue", PRIEST = "priest",
    SHAMAN = "shaman", MAGE = "mage", WARLOCK = "warlock", DRUID = "druid" }
  TP.CLASSES = CLASSES
  TP.SITE = "https://octowow.st/talents/"
  TP.MAXPOINTS = 51
  local PLACES = 28
  local WAIT = 4         -- seconds a learned point may take to show
  local ASKOVER = 5      -- more free points than this: ask first (C.gear.planask)

  local function Say(msg) DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r talents: " .. msg) end
  TP.Say = Say
  local function Cfg() return C.gear or {} end

  -- ---------------------------------------------------------------- the octowow.st code

  local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
  local VAL = {}
  for i = 1, 64 do VAL[string.sub(B64, i, i)] = i - 1 end

  local function PushBits(out, v, width)
    for b = width - 1, 0, -1 do
      local p = math.pow(2, b)
      if v >= p then table.insert(out, 1) v = v - p else table.insert(out, 0) end
    end
  end
  local function BitsValue(bits, from, n)
    local v = 0
    for k = from, from + n - 1 do v = v * 2 + (bits[k] or 0) end
    return v
  end
  -- every base64 character as 6 bits; nil for a character that is not base64
  local function Sixes(s)
    local bits = {}
    for k = 1, string.len(s) do
      local v = VAL[string.sub(s, k, k)]
      if not v then return nil end
      PushBits(bits, v, 6)
    end
    return bits
  end

  local function Empty()
    local t = {}
    for p = 0, PLACES - 1 do t[p] = 0 end
    return t
  end
  TP.Empty = Empty

  -- one tree's code -> { [0..27] = points }
  function TP.DecodeTree(s)
    s = s or ""
    if string.len(s) < 14 then s = s .. string.rep("A", 14 - string.len(s)) end
    local six = Sixes(s)
    if not six then return nil end
    local bytes = math.floor(table.getn(six) / 8)
    local bits = {}
    for k = 1, math.min(bytes, 10) * 8 do bits[k] = six[k] end
    -- (the 11th byte holds the last 4 bits in its low half: the site's encoder cut 84 bits into 8s)
    if bytes >= 11 then for k = 1, 4 do bits[80 + k] = six[84 + k] end end
    local t = {}
    for p = 0, PLACES - 1 do t[p] = BitsValue(bits, p * 3 + 1, 3) end
    return t
  end

  -- one tree -> its code, exactly as the site writes it
  function TP.EncodeTree(t)
    local bits = {}
    for p = 0, PLACES - 1 do PushBits(bits, math.min(7, math.max(0, math.floor(tonumber(t and t[p]) or 0))), 3) end
    local bytes = {}
    for k = 1, 10 do bytes[k] = BitsValue(bits, (k - 1) * 8 + 1, 8) end
    bytes[11] = BitsValue(bits, 81, 4)
    local out = {}
    local k = 1
    while k <= 11 do
      local a, b, c = bytes[k], bytes[k + 1], bytes[k + 2]
      local n = a * 65536 + (b or 0) * 256 + (c or 0)
      local d1 = math.floor(n / 262144)
      local d2 = math.mod(math.floor(n / 4096), 64)
      local d3 = math.mod(math.floor(n / 64), 64)
      local d4 = math.mod(n, 64)
      table.insert(out, string.sub(B64, d1 + 1, d1 + 1))
      table.insert(out, string.sub(B64, d2 + 1, d2 + 1))
      if b then table.insert(out, string.sub(B64, d3 + 1, d3 + 1)) end
      if c then table.insert(out, string.sub(B64, d4 + 1, d4 + 1)) end
      k = k + 3
    end
    local s = table.concat(out)
    s = string.gsub(s, "A+$", "")
    return s
  end

  -- a whole code -> { t1, t2, t3 } or nil, why
  function TP.Decode(code)
    if type(code) ~= "string" or code == "" then return nil, "no code" end
    if string.sub(code, -1) == "=" then
      -- the older form: one code, the three trees one after another
      local six = Sixes((string.gsub(code, "=+$", "")))
      if not six then return nil, "not a talent code" end
      local n = math.floor(table.getn(six) / 8) * 8
      local trees = { Empty(), Empty(), Empty() }
      for q = 0, 3 * PLACES - 1 do
        local tr = math.floor(q / PLACES) + 1
        if q * 3 + 3 <= n then trees[tr][math.mod(q, PLACES)] = BitsValue(six, q * 3 + 1, 3) end
      end
      return trees
    end
    local parts = {}
    local start = 1
    while true do
      local a = string.find(code, "-", start, true)
      if not a then table.insert(parts, string.sub(code, start)) break end
      table.insert(parts, string.sub(code, start, a - 1))
      start = a + 1
    end
    if table.getn(parts) ~= 3 then return nil, "a talent code has three parts split by -" end
    local trees = {}
    for i = 1, 3 do
      trees[i] = TP.DecodeTree(parts[i])
      if not trees[i] then return nil, "not a talent code" end
    end
    return trees
  end

  function TP.Encode(trees)
    return TP.EncodeTree(trees[1]) .. "-" .. TP.EncodeTree(trees[2]) .. "-" .. TP.EncodeTree(trees[3])
  end

  local function Unescape(s)
    return (string.gsub(s, "%%(%x%x)", function(h) return string.char(tonumber(h, 16)) end))
  end

  -- whatever was pasted (a link from the site or the bare code) -> code, class ("warrior"...) or nil, why
  function TP.Parse(text)
    if type(text) ~= "string" then return nil, nil, "nothing pasted" end
    text = string.gsub(text, "^%s+", "")
    text = string.gsub(text, "%s+$", "")
    if text == "" then return nil, nil, "nothing pasted" end
    local class
    local lower = string.lower(text)
    local _, e = string.find(lower, "/talents/", 1, true)
    if e then
      for seg in string.gfind(string.sub(lower, e + 1), "([%a]+)") do
        for _, slug in pairs(CLASSES) do if seg == slug then class = class or slug end end
      end
    end
    local code
    local _, _, q = string.find(text, "[?&]points=([^&#%s]+)")
    if q then
      code = Unescape(q)
    elseif e then
      return nil, class, "that link has no talents in it yet (the site adds ?points= once a point is spent)"
    elseif string.find(text, "^[%w%+/=%-]+$") then
      code = text
    else
      return nil, nil, "not an octowow.st talent link or code"
    end
    local trees, why = TP.Decode(code)
    if not trees then return nil, class, why end
    return TP.Encode(trees), class, nil, trees
  end

  function TP.MyClass()
    local _, c = UnitClass("player")
    return c and CLASSES[c]
  end
  function TP.Link(code, class)
    return TP.SITE .. (class or TP.MyClass() or "warrior") .. "/?points=" .. (code or "--")
  end

  -- ---------------------------------------------------------------- the client's talents

  -- { [place] = { i, name, icon, tier, col, max, req = place or nil } } for one tree
  function TP.Grid(tab)
    local g = {}
    local n = GetNumTalents and GetNumTalents(tab) or 0
    for i = 1, (tonumber(n) or 0) do
      local name, icon, tier, col, _, max = GetTalentInfo(tab, i)
      tier, col = tonumber(tier), tonumber(col)
      if name and tier and col and tier >= 1 and tier <= 7 and col >= 1 and col <= 4 then
        local p = (tier - 1) * 4 + col - 1
        local cell = { i = i, name = name, icon = icon, tier = tier, col = col, max = tonumber(max) or 1 }
        if GetTalentPrereqs then
          local rt, rc = GetTalentPrereqs(tab, i)
          rt, rc = tonumber(rt), tonumber(rc)
          if rt and rc then cell.req = (rt - 1) * 4 + rc - 1 end
        end
        g[p] = cell
      end
    end
    return g
  end
  function TP.Grids()
    return { TP.Grid(1), TP.Grid(2), TP.Grid(3) }
  end

  -- the ranks you have now, as a plan
  function TP.Live(grids)
    grids = grids or TP.Grids()
    local trees = { Empty(), Empty(), Empty() }
    for tab = 1, 3 do
      for p, cell in pairs(grids[tab]) do
        local _, _, _, _, rank = GetTalentInfo(tab, cell.i)
        trees[tab][p] = tonumber(rank) or 0
      end
    end
    return trees
  end

  function TP.Sum(tree)
    local n = 0
    for p = 0, PLACES - 1 do n = n + (tree[p] or 0) end
    return n
  end
  function TP.Split(trees)
    return TP.Sum(trees[1]), TP.Sum(trees[2]), TP.Sum(trees[3])
  end

  -- a planned tree the game would allow: every point's tier open, its prerequisite full, ranks within the talent's
  function TP.ValidTree(tree, grid)
    for p = 0, PLACES - 1 do
      local v = tree[p] or 0
      if v > 0 then
        local cell = grid[p]
        if not cell or v > cell.max then return false end
        local tier = math.floor(p / 4) + 1
        local below = 0
        for q = 0, (tier - 1) * 4 - 1 do below = below + (tree[q] or 0) end
        if below < (tier - 1) * 5 then return false end
        if cell.req then
          local r = grid[cell.req]
          if not r or (tree[cell.req] or 0) < r.max then return false end
        end
      end
    end
    return true
  end

  -- a plan from the site made to fit this client: ranks over a talent's max cut, places with no talent dropped;
  -- returns trees, how many points did not fit
  function TP.Fit(trees, grids)
    local lost = 0
    local out = {}
    for tab = 1, 3 do
      out[tab] = Empty()
      for p = 0, PLACES - 1 do
        local v = trees[tab][p] or 0
        local cell = grids[tab][p]
        local keep = cell and math.min(v, cell.max) or 0
        out[tab][p] = keep
        lost = lost + v - keep
      end
    end
    return out, lost
  end

  -- ---------------------------------------------------------------- plans

  -- "main" (no spec on) or "spec<n>"
  function TP.Code(key)
    if key and string.sub(key, 1, 4) == "spec" then
      local s = GS and GS.Spec(string.sub(key, 5))
      return s and s.plan or ""
    end
    return Cfg().plan or ""
  end
  function TP.SetCode(key, code)
    code = code or ""
    if key and string.sub(key, 1, 4) == "spec" then
      if not GS then return end
      GS.Ensure(string.sub(key, 5)).plan = code
    else
      C.gear.plan = code
    end
    TP.declined = nil
    if TP.Paint then TP.Paint() end
    if GS and GS.Paint then GS.Paint() end
  end
  function TP.Name(key)
    if key and string.sub(key, 1, 4) == "spec" then return GS and GS.Name(string.sub(key, 5)) or key end
    return "Main plan"
  end
  -- the plan learned now: the spec on now when it has one, else the main plan
  function TP.ActiveKey()
    local now = Cfg().specnow
    if now and TP.Code("spec" .. now) ~= "" then return "spec" .. now end
    return "main"
  end
  function TP.Trees(key)
    local code = TP.Code(key)
    if code == "" then return nil end
    return TP.Decode(code)
  end
  function TP.Keys()
    local out = { "main" }
    local slots = {}
    if GS then for k in pairs(C.gear.specs or {}) do if tonumber(k) then table.insert(slots, tonumber(k)) end end end
    table.sort(slots)
    for _, n in ipairs(slots) do table.insert(out, "spec" .. n) end
    return out
  end

  -- import pasted text into a plan; returns true or nil, why
  function TP.Import(key, text)
    local code, class, why, trees = TP.Parse(text)
    if not code then return nil, why end
    local mine = TP.MyClass()
    if class and mine and class ~= mine then return nil, "that build is for a " .. class .. ", you are a " .. mine end
    local fitted, lost = TP.Fit(trees, TP.Grids())
    local a, b, c = TP.Split(fitted)
    if a + b + c > TP.MAXPOINTS then return nil, "that build spends " .. (a + b + c) .. " points, more than " .. TP.MAXPOINTS end
    TP.SetCode(key, TP.Encode(fitted))
    local msg = TP.Name(key) .. " is now " .. a .. "/" .. b .. "/" .. c
    if lost > 0 then msg = msg .. " (" .. lost .. " points had no talent on this server and were left out)" end
    Say(msg .. ".")
    return true
  end

  -- ---------------------------------------------------------------- learning

  local queue = nil      -- { tab, i, rank, name, deadline }
  TP.run = nil           -- learning: { key, learned = n, manual }

  local function Points()
    local n = UnitCharacterPoints and UnitCharacterPoints("player")
    return tonumber(n) or 0
  end
  TP.Points = Points

  -- the next talent to learn for a plan: the tree with most planned points first, low tiers first
  function TP.Next(trees, grids)
    grids = grids or TP.Grids()
    local order = { 1, 2, 3 }
    local sums = { TP.Sum(trees[1]), TP.Sum(trees[2]), TP.Sum(trees[3]) }
    table.sort(order, function(x, y) if sums[x] ~= sums[y] then return sums[x] > sums[y] end return x < y end)
    for _, tab in ipairs(order) do
      local _, _, spent = GetTalentTabInfo(tab)
      spent = tonumber(spent) or 0
      for p = 0, PLACES - 1 do
        local cell = grids[tab][p]
        local want = trees[tab][p] or 0
        if cell and want > 0 then
          local _, _, _, _, rank, max, _, meets = GetTalentInfo(tab, cell.i)
          rank = tonumber(rank) or 0
          if rank < want and rank < (tonumber(max) or cell.max) and spent >= (cell.tier - 1) * 5 then
            local ok = meets
            if ok == nil then
              ok = true
              local r = cell.req and grids[tab][cell.req]
              if r then
                local _, _, _, _, rr = GetTalentInfo(tab, r.i)
                ok = (tonumber(rr) or 0) >= r.max
              end
            end
            if ok then return tab, cell.i, rank, cell.name end
          end
        end
      end
    end
  end

  -- points the plan still wants that the game has
  function TP.Missing(trees, grids)
    grids = grids or TP.Grids()
    local live = TP.Live(grids)
    local n = 0
    for tab = 1, 3 do
      for p = 0, PLACES - 1 do
        local d = (trees[tab][p] or 0) - (live[tab][p] or 0)
        if d > 0 then n = n + d end
      end
    end
    return n
  end
  -- points spent on talents the plan does not have
  function TP.OffPlan(trees, grids)
    grids = grids or TP.Grids()
    local live = TP.Live(grids)
    local n = 0
    for tab = 1, 3 do
      for p = 0, PLACES - 1 do
        local d = (live[tab][p] or 0) - (trees[tab][p] or 0)
        if d > 0 then n = n + d end
      end
    end
    return n
  end

  function TP.Stop(why)
    if TP.run and why then Say(why) end
    TP.run, queue = nil, nil
    if TP.Paint then TP.Paint() end
  end

  function TP.Start(key, manual)
    key = key or TP.ActiveKey()
    if not TP.Trees(key) then
      if manual then Say(TP.Name(key) .. " has no talents planned yet.") end
      return
    end
    TP.run = { key = key, learned = 0, manual = manual, names = {} }
    TP.Pump()
  end

  -- one step: wait for the point sent, or send the next
  function TP.Pump()
    local run = TP.run
    if not run then return end
    if queue then
      local _, _, _, _, rank = GetTalentInfo(queue.tab, queue.i)
      if (tonumber(rank) or 0) > queue.rank then
        run.learned = run.learned + 1
        table.insert(run.names, queue.name)
        queue = nil
      elseif GetTime() > queue.deadline then
        local n = queue.name
        queue = nil
        TP.Stop("the game did not take " .. tostring(n) .. ", so learning stopped (nothing was sent twice).")
        return
      else
        return
      end
    end
    if UnitAffectingCombat and UnitAffectingCombat("player") then return end
    local trees = TP.Trees(run.key)
    local tab, i, rank, name
    if trees and Points() > 0 then tab, i, rank, name = TP.Next(trees) end
    if not tab then
      if run.learned > 0 and Cfg().plantell ~= "0" then
        Say("learned " .. run.learned .. " point" .. (run.learned == 1 and "" or "s") .. " of " .. TP.Name(run.key)
          .. ": " .. table.concat(run.names, ", ") .. ".")
      elseif run.manual then
        Say(Points() > 0 and ("nothing of " .. TP.Name(run.key) .. " can be learned now.") or "no free talent points.")
      end
      TP.run = nil
      if TP.Paint then TP.Paint() end
      return
    end
    queue = { tab = tab, i = i, rank = rank, name = name, deadline = GetTime() + WAIT }
    LearnTalent(tab, i)
  end

  -- free points and a plan: learn them (asks first for many)
  function TP.Check()
    if TP.run or Cfg().planauto ~= "1" then return end
    if GS and GS.Busy and GS.Busy() then return end
    if UnitAffectingCombat and UnitAffectingCombat("player") then return end
    local pts = Points()
    if pts <= 0 then TP.declined = nil return end
    local key = TP.ActiveKey()
    local trees = TP.Trees(key)
    if not trees then return end
    local want = math.min(pts, TP.Missing(trees))
    if want <= 0 or not TP.Next(trees) then return end
    if want > ASKOVER and Cfg().planask ~= "0" then
      if TP.declined == pts then return end
      TP.declined = pts
      CreateQuestionDialog("Spend " .. want .. " talent points on " .. TP.Name(key) .. "?", function() TP.Start(key, true) end)
      return
    end
    TP.Start(key)
  end

  local ev = CreateFrame("Frame")
  TP.events = ev
  for _, e in ipairs({ "CHARACTER_POINTS_CHANGED", "PLAYER_LEVEL_UP", "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_ENABLED", "SPELLS_CHANGED", "GOSSIP_CLOSED" }) do
    ev:RegisterEvent(e)
  end
  local checkAt = nil
  ev:SetScript("OnEvent", function()
    if TP.run then TP.Pump() end
    -- (a moment's wait: the points of a level-up and a spec switch arrive in pieces)
    checkAt = GetTime() + 1.5
    if TP.Paint then TP.Paint() end
  end)
  libclient.Every(ev, .25, function()
    if TP.run then TP.Pump() return end
    if checkAt and GetTime() >= checkAt then
      checkAt = nil
      TP.Check()
    end
  end)

  -- ---------------------------------------------------------------- the planner window

  local OU = pfUI.octoui
  local W = OU and OU.W
  local P = W and W.C or { bg = { .067, .071, .078 }, panel = { .094, .098, .11 }, card = { .125, .13, .145 },
    line = { .23, .24, .27 }, text = { .92, .92, .93 }, dim = { .6, .61, .65 } }
  local WHITE = "Interface\\Buttons\\WHITE8X8"
  local GREEN, GOLD, RED, GREY, CYAN = { .25, .85, .4 }, { 1, .78, .2 }, { .95, .3, .3 }, { .55, .57, .62 }, { .3, .85, 1 }
  local TREE = GS and GS.TREE or { { 1, .55, .2 }, { .35, .7, 1 }, { .55, .9, .35 } }
  local CELL, BTN = 44, 34
  local TW = 4 * CELL + 14
  local f, cells, edit, drop, dropPaint
  TP.cells = {}
  TP.editing = nil       -- the plan shown

  local function Font(fs, size, col)
    if W then W.Font(fs, size, col[1], col[2], col[3]) else fs:SetFont(STANDARD_TEXT_FONT, size, "OUTLINE") fs:SetTextColor(col[1], col[2], col[3]) end
    return fs
  end
  local function Flat(fr, col, a)
    fr:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1 })
    fr:SetBackdropColor(col[1], col[2], col[3], a or 1)
    fr:SetBackdropBorderColor(P.line[1], P.line[2], P.line[3], 1)
  end
  local function Button(parent, text, w, col, tip)
    local b
    if W then b = W.Button(parent, text, w, 22) else
      b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
      b:SetWidth(w) b:SetHeight(22) b:SetText(text)
    end
    if col and b.SetBackdropColor then
      b:SetBackdropColor(col[1] * .3, col[2] * .3, col[3] * .3, 1)
      b:SetBackdropBorderColor(col[1] * .85, col[2] * .85, col[3] * .85, 1)
    end
    if tip and W then W.Tip(b, text, tip) end
    return b
  end

  -- change one planned talent by d points, keeping the plan one the game would allow
  function TP.Change(key, tab, p, d)
    local grids = TP.Grids()
    local trees = TP.Trees(key) or { Empty(), Empty(), Empty() }
    local cell = grids[tab][p]
    if not cell then return false end
    local old = trees[tab][p] or 0
    local new = math.max(0, math.min(cell.max, old + d))
    if new == old then return false end
    trees[tab][p] = new
    local a, b, c = TP.Split(trees)
    if a + b + c > TP.MAXPOINTS or not TP.ValidTree(trees[tab], grids[tab]) then
      -- (one point at a time: +5 may still fit as +1)
      trees[tab][p] = old
      if math.abs(d) > 1 then return TP.Change(key, tab, p, d > 0 and 1 or -1) end
      return false
    end
    TP.SetCode(key, TP.Encode(trees))
    return true
  end

  function TP.Clear(tab)
    local key = TP.editing or TP.ActiveKey()
    local trees = TP.Trees(key)
    if not trees then return end
    if tab then trees[tab] = Empty() else trees = { Empty(), Empty(), Empty() } end
    local a, b, c = TP.Split(trees)
    TP.SetCode(key, a + b + c > 0 and TP.Encode(trees) or "")
  end

  -- what a talent still needs IN THE PLAN (not your real talents): nil when it can be planned now
  -- (user, 4 Dec 2026: the tooltip said "Requires 5 points in Holy" with 20 planned there - read the plan as if spent)
  function TP.Needs(trees, grid, tab, p)
    local cell = grid[p]
    if not cell then return {} end
    local out = {}
    local tree = trees[tab]
    local below = 0
    for q = 0, (cell.tier - 1) * 4 - 1 do below = below + (tree[q] or 0) end
    if below < (cell.tier - 1) * 5 then
      local tname = GetTalentTabInfo(tab)
      table.insert(out, "Requires " .. ((cell.tier - 1) * 5) .. " points in " .. (tname or "this tree") .. " (planned " .. below .. ")")
    end
    local r = cell.req and grid[cell.req]
    if r and (tree[cell.req] or 0) < r.max then
      table.insert(out, "Requires " .. r.max .. " points in " .. r.name)
    end
    if table.getn(out) == 0 then return nil end
    return out
  end

  local function CellTip(btn)
    local key = TP.editing or TP.ActiveKey()
    local trees = TP.Trees(key) or { Empty(), Empty(), Empty() }
    local want = trees[btn.tab][btn.p] or 0
    GameTooltip:SetOwner(btn, "ANCHOR_RIGHT")
    -- the game's own text without its rank / "Requires" lines (those read your real talents)
    local body = {}
    if GameTooltip.SetTalent then
      GameTooltip:SetTalent(btn.tab, btn.cell.i)
      for n = 2, GameTooltip:NumLines() do
        local fs = _G["GameTooltipTextLeft" .. n]
        local text = fs and fs:GetText()
        if text and not string.find(text, "^Rank %d") and not string.find(text, "^Requires") and not string.find(text, "^Next [Rr]ank") then
          local r, g, b = fs:GetTextColor()
          table.insert(body, { text, r, g, b })
        end
      end
      GameTooltip:ClearLines()
    end
    GameTooltip:AddLine(btn.cell.name, 1, 1, 1)
    GameTooltip:AddLine("Planned rank " .. want .. " / " .. btn.cell.max .. "  (" .. TP.Name(key) .. ")", CYAN[1], CYAN[2], CYAN[3])
    local needs = want < btn.cell.max and TP.Needs(trees, TP.Grid(btn.tab), btn.tab, btn.p)
    if needs then
      for _, line in ipairs(needs) do GameTooltip:AddLine(line, 1, .3, .3) end
    elseif want < btn.cell.max then
      GameTooltip:AddLine("Open in this plan", .3, 1, .4)
    end
    for _, l in ipairs(body) do GameTooltip:AddLine(l[1], l[2], l[3], l[4], 1) end
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine("Left-click: plan a point   Right-click: take one off", .7, .7, .7)
    GameTooltip:AddLine("Shift-click: all ranks / none", .7, .7, .7)
    GameTooltip:Show()
  end

  local function Build()
    f = CreateFrame("Frame", "pfTalentPlan", UIParent)
    TP.frame = f
    f:SetWidth(3 * (TW + 8) + 12)
    f:SetHeight(7 * CELL + 34 + 166)
    f:SetPoint("CENTER", UIParent, "CENTER", 0, 40)
    f:SetFrameStrata("DIALOG")
    f:SetToplevel(true)
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    f:EnableMouse(true)
    Flat(f, P.bg, .97)
    f:Hide()
    table.insert(UISpecialFrames, "pfTalentPlan")

    local top = CreateFrame("Frame", nil, f)
    top:SetPoint("TOPLEFT", f, "TOPLEFT", 1, -1)
    top:SetPoint("TOPRIGHT", f, "TOPRIGHT", -1, -1)
    top:SetHeight(46)
    top:EnableMouse(true)
    top:RegisterForDrag("LeftButton")
    top:SetScript("OnDragStart", function() f:StartMoving() end)
    top:SetScript("OnDragStop", function() f:StopMovingOrSizing() end)
    local shade = top:CreateTexture(nil, "BACKGROUND")
    shade:SetAllPoints(top)
    shade:SetTexture(WHITE)
    local _, class = UnitClass("player")
    local cc = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
    local cr, cg, cb = cc and cc.r or .2, cc and cc.g or .7, cc and cc.b or 1
    if shade.SetGradientAlpha then
      shade:SetGradientAlpha("HORIZONTAL", cr, cg, cb, .55, cr, cg, cb, .08)
    else
      shade:SetVertexColor(cr, cg, cb, .3)
    end
    local logo = top:CreateTexture(nil, "ARTWORK")
    logo:SetTexture("Interface\\Icons\\INV_Misc_Book_11")
    logo:SetTexCoord(.07, .93, .07, .93)
    logo:SetWidth(34) logo:SetHeight(34)
    logo:SetPoint("LEFT", top, "LEFT", 8, 0)
    local title = Font(top:CreateFontString(nil, "OVERLAY"), 16, { 1, 1, 1 })
    title:SetPoint("TOPLEFT", logo, "TOPRIGHT", 10, -1)
    title:SetText("Talent planner")
    f.sub = Font(top:CreateFontString(nil, "OVERLAY"), 11, { .85, .86, .9 })
    f.sub:SetPoint("BOTTOMLEFT", logo, "BOTTOMRIGHT", 10, 1)
    local close = Button(top, "x", 24, RED)
    close:SetPoint("RIGHT", top, "RIGHT", -8, 0)
    close:SetScript("OnClick", function() f:Hide() end)

    -- which plan: the main one or a spec's
    if W and W.MiniDrop then
      local function List()
        local out = {}
        for _, k in ipairs(TP.Keys()) do
          local tr = TP.Trees(k)
          local split = tr and (" |cff888888" .. table.concat({ TP.Split(tr) }, "/") .. "|r") or " |cff666666(empty)|r"
          table.insert(out, { key = k, label = TP.Name(k) .. (k == TP.ActiveKey() and " |cff55ff77*|r" or "") .. split })
        end
        return out
      end
      drop, dropPaint = W.MiniDrop(top, 190, List, function() return TP.editing or TP.ActiveKey() end,
        function(v) TP.editing = v TP.Paint() end, 230)
      drop:SetPoint("RIGHT", close, "LEFT", -10, 0)
      W.Tip(drop, "Which plan", "Every talent spec of the specs window has its own plan; the main plan is used while "
        .. "no spec with a plan is on. A green * marks the one learned now.")
    end

    f.info = Font(f:CreateFontString(nil, "OVERLAY"), 12, P.text)
    f.info:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -56)
    f.info:SetPoint("TOPRIGHT", f, "TOPRIGHT", -12, -56)
    f.info:SetJustifyH("LEFT")

    -- the three trees
    for tab = 1, 3 do
      local t = tab
      local pane = CreateFrame("Frame", nil, f)
      pane:SetWidth(TW)
      pane:SetHeight(7 * CELL + 34)
      pane:SetPoint("TOPLEFT", f, "TOPLEFT", 10 + (tab - 1) * (TW + 8), -78)
      Flat(pane, P.panel, 1)
      pane.bg = pane:CreateTexture(nil, "BACKGROUND")
      pane.bg:SetPoint("TOPLEFT", pane, "TOPLEFT", 1, -1)
      pane.bg:SetPoint("BOTTOMRIGHT", pane, "BOTTOMRIGHT", -1, 1)
      pane.bg:SetAlpha(.3)
      pane.head = Font(pane:CreateFontString(nil, "OVERLAY"), 12, TREE[tab])
      pane.head:SetPoint("TOPLEFT", pane, "TOPLEFT", 8, -7)
      pane.clear = Button(pane, "Clear", 44, GREY, "Take every planned point off this tree.")
      pane.clear:SetHeight(18)
      pane.clear:SetPoint("TOPRIGHT", pane, "TOPRIGHT", -4, -3)
      pane.clear:SetScript("OnClick", function() TP.Clear(t) end)
      pane.cells = {}
      f["tree" .. tab] = pane
    end

    -- paste a build / copy a link
    local row = -78 - (7 * CELL + 34) - 10
    local lab = Font(f:CreateFontString(nil, "OVERLAY"), 11, P.dim)
    lab:SetPoint("TOPLEFT", f, "TOPLEFT", 12, row)
    lab:SetText("Paste an octowow.st talent link or code, then Enter:")
    if W and W.EditBox then edit = W.EditBox(f, f:GetWidth() - 24) else
      edit = CreateFrame("EditBox", nil, f)
      edit:SetWidth(f:GetWidth() - 24) edit:SetHeight(20) edit:SetAutoFocus(false)
      edit:SetFontObject(GameFontHighlightSmall)
    end
    edit:SetMaxLetters(300)
    edit:SetPoint("TOPLEFT", f, "TOPLEFT", 12, row - 16)
    edit:SetScript("OnEnterPressed", function()
      local ok, why = TP.Import(TP.editing or TP.ActiveKey(), this:GetText())
      if not ok then Say("could not use that: " .. tostring(why) .. ".") else this:SetText("") end
      this:ClearFocus()
    end)
    f.edit = edit

    local link = Button(f, "Copy link", 84, CYAN, "Puts this plan's octowow.st link in the box, selected: Ctrl+C copies it.")
    link:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 10, 10)
    link:SetScript("OnClick", function()
      local code = TP.Code(TP.editing or TP.ActiveKey())
      edit:SetText(TP.Link(code ~= "" and code or "--"))
      edit:SetFocus()
      edit:HighlightText()
    end)
    local mine = Button(f, "Use my talents", 106, GOLD, "Makes this plan the talents you have now.")
    mine:SetPoint("LEFT", link, "RIGHT", 4, 0)
    mine:SetScript("OnClick", function()
      local live = TP.Live()
      local a, b, c = TP.Split(live)
      TP.SetCode(TP.editing or TP.ActiveKey(), a + b + c > 0 and TP.Encode(live) or "")
    end)
    local clear = Button(f, "Clear all", 70, RED, "Takes every planned point off this plan.")
    clear:SetPoint("LEFT", mine, "RIGHT", 4, 0)
    clear:SetScript("OnClick", function() TP.Clear() end)
    local learn = Button(f, "Learn now", 84, GREEN, "Spends your free talent points on this plan, one by one.")
    learn:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -10, 10)
    learn:SetScript("OnClick", function() TP.Start(TP.editing or TP.ActiveKey(), true) end)
    f.learn = learn
    local specs = Button(f, "Talent specs", 96, { .7, .45, 1 }, "The specs window: gear set, UI layout and spells for each spec.")
    specs:SetPoint("RIGHT", learn, "LEFT", -4, 0)
    specs:SetScript("OnClick", function() if GS and GS.Open then GS.Open() end end)
    if W and W.CheckBox then
      local auto = W.CheckBox(f, 18)
      auto:SetPoint("LEFT", clear, "RIGHT", 14, 0)
      local al = Font(f:CreateFontString(nil, "OVERLAY"), 11, P.text)
      al:SetPoint("LEFT", auto, "RIGHT", 4, 0)
      al:SetText("Learn by itself")
      auto:SetScript("OnClick", function() C.gear.planauto = this:GetChecked() and "1" or "0" TP.Check() end)
      W.Tip(auto, "Learn by itself", "Free talent points (a level up, a spec switch) go into the plan learned now.")
      f.auto = auto
    end

    f:SetScript("OnShow", function() TP.Paint() end)
  end

  local function Cell(pane, tab, p, cell)
    local b = pane.cells[p]
    if not b then
      b = CreateFrame("Button", nil, pane)
      b:SetWidth(BTN) b:SetHeight(BTN)
      b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
      Flat(b, P.card, 1)
      b.icon = b:CreateTexture(nil, "ARTWORK")
      b.icon:SetPoint("TOPLEFT", b, "TOPLEFT", 2, -2)
      b.icon:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -2, 2)
      b.icon:SetTexCoord(.07, .93, .07, .93)
      local hl = b:CreateTexture(nil, "HIGHLIGHT")
      hl:SetAllPoints(b.icon)
      hl:SetTexture("Interface\\Buttons\\ButtonHilight-Square")
      hl:SetBlendMode("ADD")
      b.plan = Font(b:CreateFontString(nil, "OVERLAY"), 10, CYAN)
      b.plan:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", -3, -4)
      b.rank = Font(b:CreateFontString(nil, "OVERLAY"), 10, { 1, 1, 1 })
      b.rank:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 3, -4)
      b:SetScript("OnClick", function()
        local key = TP.editing or TP.ActiveKey()
        local all = IsShiftKeyDown and IsShiftKeyDown()
        if arg1 == "RightButton" then TP.Change(key, this.tab, this.p, all and -9 or -1)
        else TP.Change(key, this.tab, this.p, all and 9 or 1) end
        CellTip(this)
      end)
      b:SetScript("OnEnter", function() CellTip(this) end)
      b:SetScript("OnLeave", function() GameTooltip:Hide() end)
      b:EnableMouseWheel(true)
      b:SetScript("OnMouseWheel", function()
        TP.Change(TP.editing or TP.ActiveKey(), this.tab, this.p, arg1 > 0 and 1 or -1)
        CellTip(this)
      end)
      pane.cells[p] = b
    end
    b.tab, b.p, b.cell = tab, p, cell
    b:ClearAllPoints()
    b:SetPoint("TOPLEFT", pane, "TOPLEFT", 9 + (cell.col - 1) * CELL, -28 - (cell.tier - 1) * CELL)
    b.icon:SetTexture(cell.icon)
    return b
  end

  function TP.Paint()
    if not (f and f:IsShown()) then return end
    local key = TP.editing or TP.ActiveKey()
    local grids = TP.Grids()
    local live = TP.Live(grids)
    local trees = TP.Trees(key) or { Empty(), Empty(), Empty() }
    local a, b, c = TP.Split(trees)
    local la, lb, lc = TP.Split(live)
    f.sub:SetText(TP.Name(key) .. (key == TP.ActiveKey() and "  |cff55ff77(learned now)|r" or "  |cff999999(not on now)|r"))
    local off = TP.Code(key) ~= "" and TP.OffPlan(trees, grids) or 0
    f.info:SetText("|cff4dd9ffPlanned " .. a .. "/" .. b .. "/" .. c .. "|r (" .. (TP.MAXPOINTS - a - b - c) .. " to spend)"
      .. "     You have " .. la .. "/" .. lb .. "/" .. lc .. ", " .. Points() .. " free"
      .. (off > 0 and ("     |cffff5555" .. off .. " point" .. (off == 1 and "" or "s") .. " off the plan|r") or ""))
    if dropPaint then dropPaint() end
    if f.auto then f.auto:SetChecked(Cfg().planauto == "1") end
    for tab = 1, 3 do
      local pane = f["tree" .. tab]
      local name, _, _, bg = GetTalentTabInfo(tab)
      pane.head:SetText((name or ("Tree " .. tab)) .. "  |cffffffff" .. TP.Sum(trees[tab]) .. "|r")
      if bg and bg ~= "" then pane.bg:SetTexture("Interface\\TalentFrame\\" .. bg .. "-TopLeft") end
      for _, btn in pairs(pane.cells) do btn:Hide() end
      for p, cell in pairs(grids[tab]) do
        local btn = Cell(pane, tab, p, cell)
        local want, have = trees[tab][p] or 0, live[tab][p] or 0
        btn.plan:SetText(want > 0 and want or "")
        btn.rank:SetText(have > 0 and have or "")
        local edge
        if have > want then edge = RED
        elseif want > 0 and have >= want then edge = GREEN
        elseif want > 0 then edge = GOLD end
        if edge then btn:SetBackdropBorderColor(edge[1], edge[2], edge[3], 1)
        else btn:SetBackdropBorderColor(P.line[1], P.line[2], P.line[3], 1) end
        -- grey = locked in this plan; in colour = planned, learned or open to plan now
        local locked = want == 0 and have == 0 and (TP.Needs(trees, grids[tab], tab, p) or (a + b + c) >= TP.MAXPOINTS)
        if btn.icon.SetDesaturated then btn.icon:SetDesaturated(locked and 1 or nil) end
        btn.icon:SetAlpha(locked and .4 or ((want == 0 and have == 0) and .85 or 1))
        btn:Show()
      end
    end
  end

  function TP.Open(key)
    if not f then Build() end
    if key then TP.editing = key end
    if f:IsShown() then TP.Paint() else f:Show() end
  end
  function TP.Toggle()
    if f and f:IsShown() then f:Hide() else TP.Open() end
  end

  _G.SLASH_PFTALENTPLAN1 = "/plan"
  _G.SLASH_PFTALENTPLAN2 = "/talentplan"
  _G.SlashCmdList.PFTALENTPLAN = function(msg)
    msg = msg or ""
    if string.lower(msg) == "learn" then TP.Start(nil, true) return end
    if msg ~= "" then
      local ok, why = TP.Import(TP.ActiveKey(), msg)
      if not ok then Say("could not use that: " .. tostring(why) .. ".") end
      return
    end
    TP.Toggle()
  end
end)
