pfUI:RegisterModule("plates-options", "vanilla:tbc", function ()
  -- pfUI Octo :: the Nameplates section in OctoBG's look. Every setting of
  -- pfUI's own Nameplates page (that page is hidden from the topic list and
  -- Find) plus the Plater-style ones of plates.lua: General, Look and size,
  -- Threat and colours, Target, Cast bar, Debuffs, Range and execute.
  local P = pfUI.plates
  local OU = pfUI.octoui
  local W = OU and OU.W
  local O = OU and OU.Options
  if not P or not W or not O or not O.AddPage then return end
  local BUILD = {}
  local PfChk, PfSld = O.PfChk, O.PfSld

  -- (24 Nov 2026, user with EllesmereUI's nameplate page: "people are finding our UI overwhelming and time consuming
  -- to setup ... keep all our options but make stuff just more simple") Nine tabs became five: a page may be made of
  -- several of the old builds (Merged). The first part keeps its heading and preview; a later part's heading turns
  -- into a card carrying its switch, its preview is skipped, and the merge's own card tabs sort the cards.
  local function Head(p, text, o)
    local m = p.merge
    if not m or m.n == 1 then return W.Heading(p, (m and m.title) or text, o) end
    if o and o.on then return W.Card(p, text, { on = o.on, tip = o.about }) end
  end
  local function Card(p, title, o)
    local m = p.merge
    if m and not m.tabsMade then
      m.tabsMade = true
      O.CardTabs(p, type(m.sections) == "function" and m.sections() or m.sections)
    end
    return W.Card(p, title, o)
  end
  local function Tabs(p, sections)
    if p.merge then return end
    return O.CardTabs(p, sections)
  end
  local function Merged(title, builds, sections)
    return function(p)
      p.merge = { n = 0, title = title, sections = sections }
      for i = 1, table.getn(builds) do
        p.merge.n = i
        builds[i](p)
      end
      p.merge = nil
    end
  end

  local function S() return C.plates end
  local function N() return C.nameplates end
  local function ND() return C.nameplates.debuffs end
  local function NN() return C.nameplates.name end
  local function NH() return C.nameplates.health end
  local function U() P.Refresh() end
  local function Pct(v) return math.floor(v + 0.5) .. "%" end
  local function Px(v) return v .. " px" end
  local function Yd(v) return v .. " yd" end
  local function Alpha(v) return math.floor(v * 100 + 0.5) .. "%" end

  -- a pfUI-style string setting as a dropdown / colour / text field
  local function Drop(p, label, desc, options, group, key)
    return W.Dropdown(p, label, desc, options, function() return group()[key] end, function(v)
      group()[key] = v
      U()
    end)
  end
  local function Color(p, label, desc, group, key)
    return W.Color(p, label, desc, function()
      local r, g, b, a = GetStringColor(group()[key] or "1,1,1,1")
      return tonumber(r) or 1, tonumber(g) or 1, tonumber(b) or 1, tonumber(a) or 1
    end, function(r, g, b, a)
      group()[key] = string.format("%.2f,%.2f,%.2f,%.2f", r, g, b, a or 1)
      U()
    end, function() return pfUI.ConfigDefault(group(), key) end)
  end
  -- (24 Nov 2026) the same colour as a swatch on the row just made ("My own colour [swatch] [switch]")
  local function InColor(p, label, desc, group, key)
    if not W.AddColor then return Color(p, label, desc, group, key) end
    return W.AddColor(p, label, desc, function()
      local r, g, b, a = GetStringColor(group()[key] or "1,1,1,1")
      return tonumber(r) or 1, tonumber(g) or 1, tonumber(b) or 1, tonumber(a) or 1
    end, function(r, g, b, a)
      group()[key] = string.format("%.2f,%.2f,%.2f,%.2f", r, g, b, a or 1)
      U()
    end, function() return pfUI.ConfigDefault(group(), key) end)
  end
  -- (24 Nov 2026) lesser settings behind a "..." on the row just made; without W.More they stay rows
  local function More(p, title, build, tip)
    if W.More then return W.More(p, title, build, tip) end
    build(p)
  end
  local function Edit(p, label, desc, group, key)
    return W.Edit(p, label, desc, function() return group()[key] end, function(v)
      group()[key] = v or ""
      U()
    end, 300)
  end
  local function Chk(p, label, desc, group, key) return PfChk(p, label, desc, group, key, U) end
  local function Sld(p, label, desc, min, max, step, group, key, fmt) return PfSld(p, label, desc, min, max, step, group, key, U, fmt) end

  -- pfUI's "key:label" dropdown lists as Octo options
  local function PfList(list)
    local out = {}
    for _, e in ipairs(list or {}) do
      local _, _, k, l = string.find(e, "^(.-):(.*)$")
      if k then table.insert(out, { key = k, label = l }) end
    end
    return out
  end
  local function DD(name) return PfList(pfUI.gui and pfUI.gui.dropdowns and pfUI.gui.dropdowns[name]) end

  local BARS = {
    { key = "Interface\\AddOns\\pfUI\\img\\plates\\bar-soft", label = "Octo soft" },
    { key = "Interface\\AddOns\\pfUI\\img\\plates\\bar-flat", label = "Octo flat" },
    { key = "Interface\\AddOns\\pfUI\\img\\plates\\bar-gloss", label = "Octo gloss" },
    { key = "Interface\\AddOns\\pfUI\\img\\plates\\bar-glass", label = "Octo glass" },
    { key = "Interface\\AddOns\\pfUI\\img\\plates\\bar-split", label = "Octo split" },
  }
  local function Bars()
    local out = {}
    for _, b in ipairs(BARS) do table.insert(out, b) end
    for _, b in ipairs(DD("uf_bartexture")) do table.insert(out, b) end
    -- each shows as a strip of itself in the menu
    for _, b in ipairs(out) do b.texture = pfUI.media[b.key] end
    return out
  end
  local function Fonts()
    local out = { { key = "", label = "pfUI's font", font = pfUI.font_default } }
    for _, f in ipairs(W.Fonts()) do table.insert(out, { key = f.key, label = f.label, font = f.key }) end
    return out
  end

  local function Count()
    local n = 0
    local kids = { WorldFrame:GetChildren() }
    for _, f in ipairs(kids) do
      if f.nameplate and f:IsVisible() then n = n + 1 end
    end
    return n
  end

  local ROLE = { auto = "Automatic", tank = "Tank", dps = "Damage / healer" }

  local function Auto(v) return v == 0 and "auto" or (v .. " px") end

  -- (6 Dec 2026, user: "When changing crest set nothing changes all of them should change to the set we have picked")
  -- the set goes on the Art page (unit frames) and on all four plate marks, plates and preview redrawn
  function P.UseCrestSet(v)
    C.art.elite = v
    for _, k in ipairs({ "markelite", "markrare", "markrareelite", "markboss" }) do C.plates[k] = "crest" end
    U()
    local UF = pfUI.ufOcto
    if UF and UF.ApplyAll then UF.ApplyAll() end
  end

  -- a mark's art, each choice shown as its icon in its colour
  local function MarkDrop(p, label, key, colorKey)
    local list = {}
    local r, g, b = GetStringColor(C.plates[colorKey] or "1,1,1,1")
    local kind = (key == "markrare" and "rare") or (key == "markrareelite" and "rareelite") or (key == "markboss" and "boss") or "elite"
    for _, m in ipairs(P.MARKART) do
      local crest = m.key == "crest"
      table.insert(list, { key = m.key, label = m.label, icon = P.MarkArt(m.key, kind),
        iconColor = crest and { 1, 1, 1 } or { tonumber(r) or 1, tonumber(g) or 1, tonumber(b) or 1 } })
    end
    return W.Dropdown(p, label, "The art of this mark; None = no mark.", list,
      function() return C.plates[key] end, function(v) C.plates[key] = v; U() end)
  end

  -- Sample nameplates drawn with every setting as it is now (OctoBG's
  -- "Icons on nameplates" box), and the test on the real ones.
  -- A row under the preview naming each mark (user, 22 Oct 2026: "showing
  -- which is a marked target, which is an elite, which is a rare, what the
  -- marks mean"), drawn in the art and colours picked for them.
  local LEGEND = {
    { "Target", function() return P.ART(C.plates.indicator == "chevrons" and "chevron" or "arrow") end, "targetcolor" },
    { "Elite", function() return P.MarkArt(C.plates.markelite) end, "elitecolor" },
    { "Rare", function() return P.MarkArt(C.plates.markrare, "rare") end, "rarecolor" },
    { "Rare elite", function() return P.MarkArt(C.plates.markrareelite, "rareelite") end, "rarecolor" },
    { "Boss", function() return P.MarkArt(C.plates.markboss, "boss") end, "bosscolor" },
    { "Quest mob", function() return P.MarkArt(C.plates.questobjstyle) end, "questcolor" },
    { "Quest", function() return P.MarkArt(C.plates.queststartstyle) end, "questgivercolor" },
    { "Hand in", function() return P.MarkArt(C.plates.questendstyle) end, "questgivercolor" },
    { "Raid mark", function() return "Interface\\TargetingFrame\\UI-RaidTargetingIcons" end, nil, { .75, 1, .25, .5 } },
  }
  local function Legend(p)
    local row = W.Row(p, 16, 0, 3)
    local items = {}
    local x = 0
    for i, l in ipairs(LEGEND) do
      -- a new line when this one is full
      if x > W.CW - 110 then
        row = W.Row(p, 16, 0, 1)
        x = 0
      end
      local ic = row:CreateTexture(nil, "ARTWORK")
      ic:SetWidth(12)
      ic:SetHeight(12)
      ic:SetPoint("LEFT", row, "LEFT", x, 0)
      local fs = W.Font(row:CreateFontString(nil, "OVERLAY"), 10, .75, .75, .75)
      fs:SetPoint("LEFT", ic, "RIGHT", 3, 0)
      fs:SetText(l[1])
      x = x + 12 + 3 + (fs:GetStringWidth() or 40) + 14
      items[i] = ic
    end
    -- (8 Nov 2026) the line centred under the preview, not hanging left
    -- (on one line; a wrapped legend keeps the left edge)
    if row == items[1]:GetParent() and x < W.CW then
      local shift = math.floor((W.CW - x + 14) / 2)
      for _, ic in ipairs(items) do
        local pt, rel, rp, ox, oy = ic:GetPoint(1)
        if pt then
          ic:ClearAllPoints()
          ic:SetPoint(pt, rel, rp, (ox or 0) + shift, oy or 0)
        end
      end
    end
    local function Paint()
      for i, l in ipairs(LEGEND) do
        local ic = items[i]
        local tex = l[2]()
        if tex then ic:SetTexture(tex) ic:Show() else ic:Hide() end
        if l[4] then ic:SetTexCoord(l[4][1], l[4][2], l[4][3], l[4][4]) end
        local r, g, b = 1, 1, 1
        if l[3] == "targetcolor" and C.plates.targetaccent == "1" and GetAccentColor then
          r, g, b = GetAccentColor()
        elseif l[3] then
          r, g, b = GetStringColor(C.plates[l[3]] or "1,1,1,1")
        end
        ic:SetVertexColor(tonumber(r) or 1, tonumber(g) or 1, tonumber(b) or 1)
      end
    end
    Paint()
    table.insert(p.items, { Refresh = Paint })
  end

  -- ---------------------------------------------------------------- the preview's side columns
  -- (3 Dec 2026, user with a marked-up screenshot: "the orange is the preview, red are options ... colour changes etc
  -- tabs to change make it AMAZING") the picked sample in a square in the middle; beside it, two columns with that
  -- plate's own options: its bar and texts on the left, its cast bar, colours, marks and threat stages on the right.
  -- A column builds its options the first time its plate is picked (nothing built for plates never looked at).
  local SIDE_W, MID_W, SIDE_GAP, SIDE_H = 250, 256, 6, 292
  local function KG() return P.KindSet(P.PreviewKind()) or {} end
  local function Sec(p, text) return W.SideHead(p, text) end
  local function BarList(first)
    local out = { { key = "", label = first } }
    for _, b in ipairs(Bars()) do table.insert(out, b) end
    return out
  end
  local DPS_STAGES = { { "c_aggro", "On you" }, { "c_pulling", "You pull it" }, { "c_safe", "On others" } }
  local TANK_STAGES = { { "c_tankaggro", "On you" }, { "c_losing", "Losing it" }, { "c_offtank", "Other tank" },
    { "c_lost", "Lost" }, { "c_taking", "Taking it" } }
  local function Stages(p, list)
    for _, st in ipairs(list) do
      Color(p, st[2], "The bar's colour at this stage.", S, st[1])
      Drop(p, "  texture", "The bar's texture at this stage (Plate's own = as the plate).", BarList("Plate's own"), S, "tx_" .. st[1])
    end
  end

  -- (3 Dec 2026, user: "there should be sub menus for threat or whatever make it simple and CLEAR") each side column
  -- is a few small sections with a tab each, one section showing at a time. A section: { tab label, build(p, d) }.
  local function KindName(d) return P.KINDNAME[d.kind] or d.kind end
  local function LeftBar(p, d)
    local kind = d.kind
    Sec(p, KindName(d) .. " - bar")
    W.Slider(p, "Size", "% of the health bar's width and height for " .. KindName(d) .. ".", 40, 160, 5,
      function() return tonumber(C.plates["size_" .. kind]) or 100 end,
      function(v) C.plates["size_" .. kind] = tostring(v) U() end, Pct)
    Drop(p, "Texture", "A bar texture for this kind only.", BarList("As every plate"), KG, "bar")
    Drop(p, "Colour", "As every plate: threat / pfUI colours. When none: yours when no threat, NPC or quest colour "
      .. "applies. Always: yours over everything.", {
      { key = "auto", label = "As every plate" }, { key = "custom", label = "Mine when none" },
      { key = "always", label = "Mine always" } }, KG, "colormode")
    Color(p, "My colour", "Used when Colour above is Mine when none / Mine always.", KG, "color")
    Sld(p, "Solid", "How solid these plates are when not your target.", 10, 100, 5, KG, "alpha", Pct)
    W.Buttons(p, {
      { "Reset this kind", function()
        local t = KG()
        t.bar, t.colormode, t.name, t.level, t.hptext, t.cast, t.namesize, t.alpha = "", "auto", "1", "1", "1", "1", "0", "100"
        U()
        O:Refresh()
      end, 150, "Everything for this kind back to as every plate." },
    })
  end
  local function LeftText(p, d)
    Sec(p, KindName(d) .. " - text")
    Chk(p, "Name", "The name on these plates.", KG, "name")
    Sld(p, "Name size", "0 = as every plate.", 0, 24, 1, KG, "namesize", function(v) return v == 0 and "all" or (v .. "px") end)
    Chk(p, "Level", "The level on these plates.", KG, "level")
    Chk(p, "Health text", "The health text on these plates.", KG, "hptext")
    Color(p, "Health text", "The health text's colour (every plate).", S, "hptextcolor")
    if d.kind == "enemyplayer" then
      Chk(p, "Class colours", "Enemy players in their class colour.", N, "enemyclassc")
    elseif d.kind == "friendlyplayer" then
      Chk(p, "Class colours", "Friendly players in their class colour.", N, "friendclassc")
      Chk(p, "Guild names", "The guild under a player's name.", N, "showguildname")
    end
  end
  local function RightCast(p, d)
    Sec(p, "Cast bar")
    Chk(p, "Show", "Cast bars on this kind.", KG, "cast")
    if d.kind == "enemynpc" or d.kind == "enemyplayer" then
      W.Dropdown(p, "Layout", "Plater: icon left, spell name in the bar, time at the right. pfUI: icon right of both "
        .. "bars, spell name in the middle, time left of the bar.",
        { { key = "plater", label = "Plater" }, { key = "pfui", label = "pfUI" } },
        function() return C.plates.castlayout end, function(v) C.plates.castlayout = v; U() end)
      Sld(p, "Height", nil, 4, 24, 1, S, "castheight", Px)
      Color(p, "Casting", nil, S, "c_cast")
      Color(p, "Channelling", nil, S, "c_channel")
      Color(p, "Done", nil, S, "c_done")
      Color(p, "Stopped", nil, S, "c_stopped")
    end
  end
  local function RightTarget(p)
    Sec(p, "Your target")
    W.Dropdown(p, "Marker", "Beside or around your target's bar.",
      { { key = "arrows", label = "Arrows" }, { key = "chevrons", label = "Double arrows" }, { key = "corners", label = "Corners" },
        { key = "underglow", label = "Light under" }, { key = "none", label = "None" } },
      function() return C.plates.indicator end, function(v) C.plates.indicator = v; U() end)
    Color(p, "Marker colour", "When the accent colour is off.", S, "targetcolor")
    Chk(p, "Accent colour", "The marker in pfUI Octo's accent colour.", S, "targetaccent")
    Sld(p, "Target size", nil, 80, 160, 5, S, "size_target", Pct)
    Sec(p, "Elite")
    MarkDrop(p, "Mark", "markelite", "elitecolor")
    Color(p, "Mark colour", nil, S, "elitecolor")
  end
  local function RightThreat(p)
    Sec(p, "Threat")
    Chk(p, "Threat colours", "Aggro colours on the bars of mobs fighting you.", S, "threat")
    Chk(p, "Aggro glow", nil, S, "aggroglow")
    W.Live(p, function() return "You count as: " .. (P.Role() == "tank" and "|cff55aaffTank|r" or "|cffff7755Damage / healer|r") end)
    Sec(p, "Damage / healer stages")
    Stages(p, DPS_STAGES)
  end
  local function RightTank(p)
    Sec(p, "Tank stages")
    Stages(p, TANK_STAGES)
  end
  local function RightRare(p)
    Sec(p, "Rare")
    MarkDrop(p, "Mark", "markrare", "rarecolor")
    Color(p, "Mark colour", nil, S, "rarecolor")
    Sec(p, "Quest mob")
    MarkDrop(p, "Mark", "questobjstyle", "questcolor")
    Color(p, "Mark colour", nil, S, "questcolor")
    Sec(p, "Execute range")
    Color(p, "Bar colour", "Once the mob is low enough to execute.", S, "executecolor")
  end
  local function LeftSections() return { { "Bar", LeftBar }, { "Text", LeftText } } end
  local function RightSections(d)
    local list = { { "Cast bar", RightCast } }
    if d.role == "target" then table.insert(list, 1, { "Target", RightTarget })
    elseif d.role == "threat" then
      table.insert(list, 1, { "Tank", RightTank })
      table.insert(list, 1, { "Threat", RightThreat })
    elseif d.role == "rare" then table.insert(list, 1, { "Marks", RightRare }) end
    return list
  end

  -- a side column with its section tabs on top: Show(i) shows plate i's first section, Section(s) another one
  local TAB_H = 24
  local function SideColumn(p, row, x, sectionsFor)
    local holder = CreateFrame("Frame", nil, row)
    holder:SetPoint("TOPLEFT", row, "TOPLEFT", x, 0)
    holder:SetWidth(SIDE_W)
    holder:SetHeight(SIDE_H)
    local tc = { tabs = {} }
    local col = W.SideColumn(p, holder, 0, SIDE_W, SIDE_H - TAB_H - 4, function(q, key)
      local _, _, i, s = string.find(key, "^(%d+):(%d+)$")
      i, s = tonumber(i), tonumber(s)
      local d = P.SAMPLES[i]
      sectionsFor(d)[s][2](q, d)
    end)
    col.sf:ClearAllPoints()
    col.sf:SetPoint("TOPLEFT", holder, "TOPLEFT", 0, -(TAB_H + 4))
    tc.col = col
    local function Paint()
      for j, b in ipairs(tc.tabs) do if b:IsShown() then W.Lit(b, j == tc.s) end end
    end
    function tc.Section(s)
      tc.s = s
      col.Show(tc.i .. ":" .. s)
      Paint()
    end
    function tc.Show(i)
      tc.i = i
      local list = sectionsFor(P.SAMPLES[i])
      local n = table.getn(list)
      local w = math.floor((SIDE_W - 12 - (n - 1) * 4) / n)
      for j = 1, math.max(n, table.getn(tc.tabs)) do
        local b = tc.tabs[j]
        if j <= n then
          if not b then
            b = W.Button(holder, "", w, TAB_H - 2)
            local jj = j
            b:SetScript("OnClick", function() tc.Section(jj) end)
            tc.tabs[j] = b
          end
          b.label:SetText(list[j][1])
          b:SetWidth(w)
          b:ClearAllPoints()
          b:SetPoint("TOPLEFT", holder, "TOPLEFT", (j - 1) * (w + 4), 0)
          b:Show()
        elseif b then
          b:Hide()
        end
      end
      tc.Section(1)
    end
    return tc
  end


  -- (pinned at the top of the page: the options scroll under it)
  local function Preview(p, h)
    if p.pin then return end -- (a merged page: one preview, the first part's)
    W.Pin(p, "Preview", "Click any part to open its settings, drag it to move it, hold Shift and scroll the mouse wheel over it "
      .. "to make it bigger or smaller, right-click it to put it back. "
      .. "A sample plate drawn by the real nameplate code with your settings; the buttons above it pick which: your "
      .. "target casting, a mob going through the threat colours, a rare quest mob, an enemy player, a friendly NPC or "
      .. "a friendly player. The columns beside it hold that plate's own options. Changes show here at once. Click this bar to fold it away.", function(p)
    -- (29 Oct 2026, user: the preview "takes up too much room"): the full one
    -- on General and Look and size; a short box without the legend elsewhere
    local full = not p.key or p.key == "npgeneral" or p.key == "nplook"
    -- (3 Dec 2026, user: "show one at a time ... you choose which you want to see") the sample to show; its kind is
    -- the one the side columns edit
    local cols = {}
    local picks = {}
    for i, d in ipairs(P.SAMPLES or {}) do
      local n = i
      table.insert(picks, { d.label or d.name, function()
        C.plates.previewpick = tostring(n)
        U()
        for _, col in ipairs(cols) do col.Show(n) end
        O:Refresh()
      end, 118, "Show this plate and its own options beside it (" .. (P.KINDNAME[d.kind] or d.kind) .. ").",
        on = function() return P.PreviewPick() == n end })
    end
    W.Buttons(p, picks)
    -- left column | the square preview | right column
    local row = W.Row(p, SIDE_H, 0, 6)
    cols[1] = SideColumn(p, row, 0, LeftSections)
    local mid = CreateFrame("Frame", nil, row)
    mid:SetPoint("TOPLEFT", row, "TOPLEFT", SIDE_W + SIDE_GAP, 0)
    mid:SetWidth(MID_W)
    mid:SetHeight(SIDE_H)
    local was = p.cur
    -- (W.Box puts itself 9 px down: y0 takes it back so the square starts at the row's top)
    p.cur = { parent = mid, x0 = 0, y0 = -9, lastX = 0, width = MID_W, inPin = true }
    local box = (W.ZoomBox or W.Box)(p, SIDE_H)
    p.cur = was
    cols[2] = SideColumn(p, row, SIDE_W + MID_W + 2 * SIDE_GAP, RightSections)
    for _, col in ipairs(cols) do col.Show(P.PreviewPick()) end
    P.sideCols = cols -- (the last built; tests\run.lua builds every plate's columns through it)
    local samples = P.AttachPreview(box)
    -- Shift + wheel anywhere on the box sizes the part under the mouse; the
    -- plain wheel scrolls the page
    box:EnableMouseWheel(true)
    box:SetScript("OnMouseWheel", function()
      local hot = IsShiftKeyDown() and P.HotUnderMouse(samples)
      if hot and P.SIZE[hot.what] then P.Resize(hot.what, arg1 or 0, hot.region) else P.PassWheel(this) end
    end)
    if full then
    -- what the marks mean, in your own art and colours
    Legend(p)
    -- what the mouse does, in an accent band so it stands out
    local band = W.Row(p, 20, 0, 3)
    local bg = band:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(band)
    bg:SetTexture("Interface\\Buttons\\WHITE8X8")
    local ar, ag, ab = 0.2, 0.55, 0.9
    if GetAccentColor then ar, ag, ab = GetAccentColor() end
    bg:SetVertexColor(ar, ag, ab, .22)
    local edge = band:CreateTexture(nil, "BORDER")
    edge:SetTexture("Interface\\Buttons\\WHITE8X8")
    edge:SetVertexColor(ar, ag, ab, 1)
    edge:SetWidth(3)
    edge:SetPoint("TOPLEFT", band, "TOPLEFT", 0, 0)
    edge:SetPoint("BOTTOMLEFT", band, "BOTTOMLEFT", 0, 0)
    local how = band:CreateFontString(nil, "OVERLAY")
    how:SetFont(W.UIFont(), 11, "OUTLINE")
    how:SetPoint("LEFT", band, "LEFT", 12, 0)
    how:SetPoint("RIGHT", band, "RIGHT", -8, 0)
    how:SetJustifyH("LEFT")
    local key = string.format("|cff%02x%02x%02x", math.floor(ar * 255), math.floor(ag * 255), math.floor(ab * 255))
    how:SetText(key .. "Click|r  options     " .. key .. "Drag|r  move     " .. key .. "Shift + wheel|r  bigger / smaller     "
      .. key .. "Right-click|r  put it back")
    W.HowTo(p, band, how:GetText(), nil, 150)
    -- the test's time left, at the band's right end
    local status = band:CreateFontString(nil, "OVERLAY")
    status:SetFont(W.UIFont(), 12, "OUTLINE")
    status:SetPoint("RIGHT", band, "RIGHT", -8, 0)
    band:SetScript("OnUpdate", function()
      if (this.at or 0) > GetTime() then return end
      this.at = GetTime() + .25
      if P.Testing() then status:SetText("|cff55ff55Test " .. math.ceil(P.testUntil - GetTime()) .. " s|r") else status:SetText("") end
    end)
    end
    -- (8 Nov 2026, user: "Small text links") quiet links, not a row of buttons
    local Links = W.Links or W.Buttons
    Links(p, {
      { "Reset everything", function()
        -- a second click within 4 s does it
        if (P.resetAsk or 0) < GetTime() then
          P.resetAsk = GetTime() + 4
          DEFAULT_CHAT_FRAME:AddMessage("|cff33ccffpfUI Octo|r: click |cffffffffReset everything|r again to put every nameplate setting back as it came.")
          return
        end
        P.resetAsk = nil
        P.ResetAll()
        -- the controls read the settings again (no rebuild: pages stay as built)
        O:Refresh()
      end, 130, "Every nameplate setting - looks, sizes, colours, places, auras, lists - back to how it came (the Plater look). Click twice." },
      { "Put parts back", function()
        for _, k in ipairs({ "castoffx", "castoffy", "cpoffx", "cpoffy", "auraoffx", "specialoffx", "specialoffy",
          "nameoffx", "nameoffy", "leveloffx", "leveloffy", "hpoffx", "hpoffy", "markoffx", "markoffy",
          "questoffx", "questoffy", "ciconoffx", "ciconoffy", "targetgap" }) do C.plates[k] = "0" end
        C.plates.auraoffset = "2"
        C.nameplates.raidiconoffx, C.nameplates.raidiconoffy = "0", "0"
        U()
        W.Refresh(p)
      end, 120, "Everything you dragged goes back to its first place." },
      -- (lit while it runs; a second click stops it)
      { "Test on real nameplates", function() if P.Testing() then P.Test(0) else P.Test(60) end end, 180,
        "For a minute every nameplate you can see gets pretend threat colours and casts (every other one interrupted by Bob). V shows enemy plates, Shift-V friendly ones, e.g. in a city. Click again to stop.",
        on = function() return P.Testing() end },
      { "Grid", function()
        C.plates.previewgrid = (C.plates.previewgrid == "0") and "1" or "0"
        U()
      end, 60, "Grid lines in the preview on or off, with a yellow middle line across and down each sample to line parts up.",
        on = function() return C.plates.previewgrid ~= "0" end },
    })
    end)
  end

  -- the looks, four to a row; the picked one is lit (none = your own mix)
  local function Looks(p)
    local btns = {}
    local rows = {}
    local n = table.getn(P.PRESETS)
    for r = 1, math.ceil(n / 4) do rows[r] = W.Row(p, 24, 0, 6) end
    local mix = W.Live(p, function()
      local _, label = P.CurrentLook()
      return label and ("Look: |cffffffff" .. label .. "|r") or "Look: |cffffffffyour own mix|r (a setting was changed after picking a look)"
    end)
    local function Paint()
      local cur = P.CurrentLook()
      for _, b in ipairs(btns) do W.Pick(b, b.key == cur) end
    end
    for i, pr in ipairs(P.PRESETS) do
      local b = W.Button(rows[math.floor((i - 1) / 4) + 1], pr[2], 160, 22)
      b:SetPoint("LEFT", b:GetParent(), "LEFT", math.mod(i - 1, 4) * 166, 0)
      b.key = pr[1]
      b:SetScript("OnClick", function()
        P.ApplyPreset(this.key)
        Paint()
        W.Refresh(p)
      end)
      W.Tip(b, pr[2], "Sets the bar texture, border, size, text and target marker. Colours, lists and on / off switches stay as they are.")
      btns[i] = b
    end
    -- other pages change settings too: keep the lit button right
    rows[1]:SetScript("OnUpdate", function()
      if (this.tick or 0) > GetTime() then return end
      this.tick = GetTime() + .5
      Paint()
    end)
    Paint()
    return mix
  end

  -- ---------------------------------------------------------------- general

  BUILD.npgeneral = function(p)
    Head(p, "Nameplates", {
      on = { function() return C.plates.enable == "1" end, function(v) C.plates.enable = v and "1" or "0"; U() end,
             "Plater-style nameplates on or off. Off: pfUI's own nameplates as they were." },
      about = "Plater's ideas on pfUI's nameplates: aggro colours that flip for tanks, sizes per kind of unit, "
        .. "target arrows, a Plater cast bar that says who interrupted, execute range, plates that fade out of "
        .. "range. The art is pfUI Octo's own." })
    -- (8 Nov 2026, the tidy-up after EllesmereUI's page) only what needs you:
    -- something missing, or no plates on screen; nothing when all is well
    W.Live(p, function()
      local s = {}
      if Count() == 0 then table.insert(s, "|cff999999No nameplates on screen - V shows enemy plates, Shift-V friendly|r") end
      if not P.SuperWoW() then table.insert(s, "SuperWoW |cffff5555missing|r (no threat colours on other plates)") end
      if not (pfUI.api.libclient and pfUI.api.libclient.HasSP3()) then table.insert(s, "UnitXP |cffff5555missing|r (no range fade)") end
      return table.concat(s, "    ")
    end)
    Preview(p)
    -- (12 Dec 2026, overhaul) Simple: the preview and its side columns, every card behind More settings
    p.compactSimple = true
    p.moreTip = "Looks, what shows, the health bar, name and level, and raid marks. The basics are beside the preview."
    -- (12 Dec 2026, JCriterio: "basic tuning like width etc needs to be massively simplified ... 'rise plates by'
    -- can't be buried where it currently is") the three things everyone changes, first on the first page
    Card(p, "Basics", { tip = "How big plates are and how high they sit. Everything else is on the other pages." })
    Sld(p, "Width", nil, 60, 250, 1, N, "width", Px)
    Sld(p, "Height", nil, 2, 30, 1, N, "heighthealth", Px)
    Sld(p, "Raise plates by", "Moves every plate up (or down) from where the game puts it.", -50, 50, 1, N, "vertical_offset", Px)
    -- (10 Dec 2026, user: "our markers over our heads ... are out of scale and hiding behind stuff")
    Card(p, "Names and marks over friends", { advanced = true, tip = "The game draws names and raid marks inside the 3D world: huge up "
      .. "close, cut off by walls and weapons. These are drawn by pfUI instead, for everyone in nameplate range." })
    W.Check(p, "Clean names and marks", "Friends show only a class-coloured name with the raid mark above it: always one "
      .. "size, always in front. No bar, and clicks go to the character as before.",
      function() return S().cleanfriends == "1" end, P.SetClean)
    Sld(p, "Mark size", nil, 12, 80, 1, S, "cleanmark", Px)
    Sld(p, "Name size", nil, 60, 160, 5, S, "cleansize", Pct)
    -- everyone without a plate (you, and people out of range) keeps the game's own mark; DucielPerf hides that one
    -- behind walls unless told otherwise
    local PF = pfUI.perf
    local walls = PF and PF.DucielGet and PF.DucielGet("raid_icons_walls")
    if walls ~= nil and tonumber(walls) ~= -1 then
      W.Check(p, "The game's own marks through walls", "You and people out of nameplate range keep the mark the game draws. "
        .. "On: it shows through walls. Off: hidden while they are out of sight (DucielPerf).",
        function()
          local v = PF.DucielGet("raid_icons_walls")
          return v == true or (tonumber(v) or 0) > 0
        end, function(v) PF.DucielSet("raid_icons_walls", v and 1 or 0) end)
    end
    Card(p, "Show")
    PfChk(p, "Enemies", "Nameplates on hostile units at login (V turns them on and off in game).", N, "showhostile", P.ApplyShow)
    PfChk(p, "Friends", "Nameplates on friendly units at login (Shift-V in game).", N, "showfriendly", P.ApplyShow)
    if pfUI.client <= 11200 then
      Chk(p, "Overlap - no jumping (stacking off)", "Plates cross over each other smoothly instead of jumping apart to make room. Best with many targets.", N, "overlap")
    end
    Chk(p, "Totems as icons", "A totem shows its icon instead of a bar.", N, "totemicons")
    Chk(p, "Guild names", "The guild under a player's name.", N, "showguildname")
    -- (Elite, rare and boss marks: its own card on Extras, 12 Dec 2026 - one place only)
    Card(p, "Name only (no bar) on", { advanced = true, tip = "These show just their name and level." })
    Chk(p, "Enemy NPCs", nil, N, "enemynpc")
    Chk(p, "Enemy players", nil, N, "enemyplayer")
    Chk(p, "Neutral NPCs", nil, N, "neutralnpc")
    Chk(p, "Friendly NPCs", nil, N, "friendlynpc")
    Chk(p, "Friendly players", nil, N, "friendlyplayer")
    Chk(p, "Critters", nil, N, "critters")
    Chk(p, "Totems", nil, N, "totems")
    Chk(p, "Still a bar when hurt", "A unit that has lost health keeps its bar.", N, "fullhealth")
    Chk(p, "Still a bar on the target", nil, N, "target")
    Card(p, "Smoothness", { folded = true, tip = "Your target, casting plates and plates that are moving always redraw on every frame." })
    Sld(p, "Other plates redraw", "How often a calm plate redraws, per second. Lower = more frames per second in big pulls; 60 = every frame.",
      10, 60, 5, S, "calmfps", function(v) return (tonumber(v) or 30) >= 60 and "every frame" or (v .. " a second") end)
    if pfUI.client <= 11200 then
      Card(p, "Clicks", { folded = true })
      Chk(p, "Click through", "Plates ignore the mouse.", N, "clickthrough")
      Chk(p, "Right-click turns the camera", "Hold right-click on a plate to turn; a quick click targets and attacks.", N, "rightclick")
      Sld(p, "Quick click under", "How short a right-click must be to count as a click.", 0.1, 1, 0.05, N, "clickthreshold", function(v) return v .. " s" end)
      -- (Raise plates by moved to Basics, 12 Dec 2026)
    end
  end

  -- ---------------------------------------------------------------- look and size

  -- the four kinds of plate, sized as % of the width and height; the one you
  -- moved last is the one "Match" copies (user, 23 Oct 2026: "a button ...
  -- that matches all the frame sizes if you change one")
  local KINDS = { { "size_enemynpc", "Enemy NPCs" }, { "size_enemyplayer", "Enemy players" },
    { "size_friendlynpc", "Friendly NPCs" }, { "size_friendlyplayer", "Friendly players" } }
  function P.MatchSizes(from)
    from = from or P.lastSize or "size_enemynpc"
    local v = C.plates[from] or "100"
    for _, k in ipairs(KINDS) do C.plates[k[1]] = v end
    U()
  end
  local function KindLabel(key)
    for _, k in ipairs(KINDS) do if k[1] == key then return k[2] end end
    return KINDS[1][2]
  end

  BUILD.nplook = function(p)
    Head(p, "Look and size", { about = "Ready-made looks first, then one card for each part of a plate - everything "
      .. "about it in one place: shown or not, letters, size, colour and where it sits. Click a part in the preview to jump to its card." })
    Preview(p)
    Tabs(p, {
      { "look", "Look", "INV_Misc_Gem_Variety_01", { "Names and marks over friends", "Looks", "Size by kind", "Border" } },
      { "bar", "Health bar", "Spell_Holy_Heal02", { "Health bar", "Health text" } },
      { "text", "Name and level", "INV_Scroll_03", { "Letters", "Name", "Level" } },
      { "marks", "Marks", "INV_Banner_01", { "Raid mark" } },
    })
    Card(p, "Looks", { tip = "Ready-made styles: bar texture, border skin, sizes, text and target marker in one click." })
    Looks(p)
    Card(p, "Size by kind", { tip = "% of the health bar's width and height; plates grow and shrink smoothly." })
    for _, k in ipairs(KINDS) do
      local key = k[1]
      PfSld(p, k[2], nil, 40, 160, 5, S, key, function()
        P.lastSize = key
        if C.plates.sizematch == "1" then P.MatchSizes(key) O:Refresh() else U() end
      end, Pct)
    end
    Sld(p, "Out of combat", "Plates shrink to this while you are not fighting.", 40, 120, 5, S, "size_ooc", Pct)
    Chk(p, "Keep every kind the same size", "Moving one of the four sizes above moves the others with it.", S, "sizematch")
    W.Buttons(p, {
      { "Match all sizes", function()
        P.MatchSizes()
        O:Refresh()
      end, 150, "Every kind of plate takes the size of the one you changed last (enemy NPCs if you have not changed one)." },
    })
    W.Live(p, function()
      return "Match copies: |cffffffff" .. KindLabel(P.lastSize) .. " (" .. (C.plates[P.lastSize or "size_enemynpc"] or "100") .. "%)|r"
    end)
    -- letters for all text on plates
    Card(p, "Letters", { tip = "The font and outline of every text on plates." })
    Drop(p, "Font", "The letters of names and numbers on plates.", Fonts(), S, "font")
    Drop(p, "Outline", nil, DD("fontstyle"), NN, "fontstyle")
    Chk(p, "Unit frame font", "Use pfUI's unit frame font when no font is picked above.", N, "use_unitfonts")
    Card(p, "Name", { on = { function() return C.plates.nameshow ~= "0" end, function(v) C.plates.nameshow = v and "1" or "0"; U() end,
      "Show the name." }, tip = "Click a swatch for the colour wheel." })
    -- (24 Nov 2026) EllesmereUI-like: the colour on its switch's line, the nudges behind the "..." of the size
    Sld(p, "Size", "0 = pfUI's font size.", 0, 24, 1, S, "namesize", function(v) return v == 0 and "pfUI's" or (v .. " px") end)
    More(p, "Name: where it sits", function(q)
      Sld(q, "Left / right", "Or drag the name in the preview.", -80, 80, 1, S, "nameoffx", Px)
      Sld(q, "Up / down", nil, -40, 40, 1, S, "nameoffy", Px)
    end, "Move the name left, right, up or down (or drag it in the preview).")
    -- (25 Nov 2026, Wolfahrt) long names take less room
    Sld(p, "Longest name", "Letters at most; a longer name is shortened. 0 = any length.", 0, 40, 1, S, "namemax",
      function(v) return v == 0 and "Any" or (v .. " letters") end)
    Drop(p, "Too long", "How a longer name is shortened.", {
      { key = "dots", label = "Cut, with ..." },
      { key = "words", label = "First words as letters" } }, S, "nameshort")
    Chk(p, "My own colour", "Off: white, orange in a fight, class colours as set on Colours. The swatch is the colour.", S, "namecustom")
    InColor(p, "Name colour", nil, S, "namecolor")
    Card(p, "Level", { on = { function() return C.plates.levelshow ~= "0" end, function(v) C.plates.levelshow = v and "1" or "0"; U() end,
      "Show the level." } })
    Chk(p, "My own colour", "Off: the game's difficulty colour. The swatch is the colour.", S, "levelcustom")
    InColor(p, "Level colour", nil, S, "levelcolor")
    More(p, "Level: where it sits", function(q)
      Sld(q, "Left / right", "Or drag the level in the preview.", -80, 80, 1, S, "leveloffx", Px)
      Sld(q, "Up / down", nil, -40, 40, 1, S, "leveloffy", Px)
    end, "Move the level left, right, up or down (or drag it in the preview).")
    Card(p, "Health bar")
    Drop(p, "Texture", "The fill of the health and cast bars. The Octo ones are pfUI Octo's own art. The swatch: the "
      .. "colour behind the bars (the empty part).", Bars(), S, "bartexture")
    InColor(p, "Background", "Behind the bars (the empty part).", S, "bgcolor")
    -- (Width and Height moved to Nameplates > Basics, 12 Dec 2026: every setting in one place only)
    More(p, "Health bar: more", function(q)
      Sld(q, "Gap under the name", "Space between the name and the bar.", -10, 10, 1, NH, "offset", Px)
      Chk(q, "Upright bar", "The health bar fills from the bottom up.", N, "verticalhealth")
    end, "The gap under the name, and an upright bar.")
    Card(p, "Border", { advanced = true, tip = "The thin border round the bars, and the skin around that." })
    Drop(p, "Border skin", "The edge around the health and cast bars.", {
      { key = "pfui", label = "Thin black (pfUI)" }, { key = "shadow", label = "Soft shadow" }, { key = "thick", label = "Thick black" },
      { key = "accent", label = "Accent line" }, { key = "neon", label = "Neon glow (accent)" }, { key = "gold", label = "Gold line" },
    }, S, "skin")
    Chk(p, "My own skin colour", "Off: each border skin's own colour (black, accent, gold...). The swatch is the colour.", S, "skincustom")
    InColor(p, "Skin colour", nil, S, "skincolor")
    Chk(p, "My own border colour", "Off: pfUI's black, or its target / combat state colours. The swatch is the colour.", S, "bordercustom")
    InColor(p, "Border colour", "The thin border round the health and cast bars.", S, "bordercolor")
    Card(p, "Health text", { on = { function() return C.nameplates.showhp == "1" end, function(v) C.nameplates.showhp = v and "1" or "0"; U() end,
      "Numbers on the health bar." } })
    -- (26 Nov 2026, Wolfahrt: "It could be great to not show anything for life") "Nothing" at the top of the list: it
    -- is the card's own switch (C.nameplates.showhp), so the two always agree
    local hpOpts = { { key = "none", label = "Nothing" } }
    for _, o in ipairs(DD("hpformat")) do table.insert(hpOpts, o) end
    W.Dropdown(p, "Shows", "What the health text says, or Nothing to hide it.", hpOpts, function()
      if C.nameplates.showhp ~= "1" then return "none" end
      return C.nameplates.hptextformat
    end, function(v)
      if v == "none" then
        C.nameplates.showhp = "0"
      else
        C.nameplates.showhp = "1"
        C.nameplates.hptextformat = v
      end
      U()
      if O.Rebuild and O.current then pcall(O.Rebuild, O, (string.gsub(O.current or "", "^o:", ""))) end
    end)
    Drop(p, "Place", nil, DD("textalign"), N, "hptextpos")
    Sld(p, "Size", "0 = a bit smaller than the name. The swatch is the text's colour.", 0, 24, 1, S, "hpsize", function(v) return v == 0 and "auto" or (v .. " px") end)
    InColor(p, "Health text colour", nil, S, "hptextcolor")
    More(p, "Health text: where it sits", function(q)
      Sld(q, "Left / right", "Or drag it in the preview.", -80, 80, 1, S, "hpoffx", Px)
      Sld(q, "Up / down", nil, -30, 30, 1, S, "hpoffy", Px)
    end, "Move the health text (or drag it in the preview).")
    -- (3 Dec 2026, no option twice) combo points have their own page (Nameplates > Combo points)
    Card(p, "Raid mark", { folded = true })
    -- (6 Dec 2026) "Above the name" first: where the game draws its own mark when plates are off
    local markPlaces = { { key = "ABOVE", label = "Above the name (like the game's)" } }
    for _, e in ipairs(DD("positions")) do table.insert(markPlaces, e) end
    Drop(p, "Place", nil, markPlaces, N, "raidiconpos")
    -- (6 Dec 2026, user with the new Relics marks: "give us the option to make them as big as we want") up to 160
    Sld(p, "Size", "Or Shift + mouse wheel on the mark in the preview.", 8, 160, 1, N, "raidiconsize", Px)
    More(p, "Raid mark: nudge", function(q)
      Sld(q, "Left / right", nil, -60, 60, 1, N, "raidiconoffx", Px)
      Sld(q, "Up / down", nil, -60, 60, 1, N, "raidiconoffy", Px)
    end, "Move the raid mark from its place.")
    O.TabFilter(p)
  end

  -- ---------------------------------------------------------------- threat

  BUILD.npthreat = function(p)
    Head(p, "Threat and colours", {
      on = { function() return C.plates.threat == "1" end, function(v) C.plates.threat = v and "1" or "0"; U() end,
             "Aggro colours on the bars of mobs fighting you." },
      about = "Damage and healers: red = the mob is on you, orange = you are about to pull it off the tank (your "
        .. "target, from the server's threat numbers), purple = it is on someone else. Tanks: blue = it is on you, orange = someone is about to "
        .. "pull it, purple = another tank has it, red = it is loose on someone else. Needs SuperWoW for plates "
        .. "other than your target." })
    W.Live(p, function() return "You count as: " .. (P.Role() == "tank" and "|cff55aaffTank|r" or "|cffff7755Damage / healer|r") end)
    -- (3 Dec 2026, Simpson on Discord: "my nameplate colors ... are just completely different from the original pfui")
    -- one click: no threat colours or aggro glow, pfUI's own reaction / class colours (and its combat state colours
    -- with SuperWoW) on the bars. The old values are kept so the second button puts them back.
    W.Buttons(p, {
      { "Classic pfUI colours", function()
        -- kept as one string (config values are strings: profile strings and the installer copy them)
        local c = C.plates
        if not c.classic_old or c.classic_old == "" then
          c.classic_old = (c.threat or "1") .. "^" .. (c.barby or "threat") .. "^" .. (c.aggroglow or "1")
        end
        c.threat, c.barby, c.aggroglow = "0", "combat", "0"
        U()
        O:Refresh()
      end, 170, "Bars coloured like the old pfUI: red / yellow / green by reaction, class colours on players. "
        .. "Turns off the threat colours and the aggro glow. NPC and quest colours stay." },
      { "Octo threat colours", function()
        local c = C.plates
        local _, _, t, b, g = string.find(c.classic_old or "", "^([^%^]*)%^([^%^]*)%^([^%^]*)$")
        c.threat, c.barby, c.aggroglow = t or "1", (b and b ~= "combat") and b or "threat", g or "1"
        c.classic_old = ""
        U()
        O:Refresh()
      end, 170, "Back to pfUI Octo's threat colours (as they were before Classic pfUI colours)." },
    })
    Preview(p)
    -- (24 Nov 2026, Simpson: his "Attacking others" orange, casting and stunned colours never showed - the threat
    -- colours always won) one clear choice of where the bar's colour comes from
    Card(p, "Bar colours come from", { tip = "Threat: the colours below, from the server's threat numbers. pfUI combat state: "
      .. "pfUI's own colours for who the mob attacks, casting and stunned (Border colours card at the bottom). "
      .. "Execute, NPC and quest colours work with both." })
    W.Dropdown(p, "Colour the bars by", "Pick pfUI combat state to use the Attacking you / others / no one / Casting colours "
      .. "at the bottom of this page (SuperWoW).", {
        { key = "threat", label = "Threat (pfUI Octo)" }, { key = "combat", label = "pfUI combat state" },
      }, function() return C.plates.barby or "threat" end, function(v)
        C.plates.barby = v
        if v == "combat" then C.nameplates.barcombatstate = "1" end
        U()
      end)
    Card(p, "Role")
    W.Dropdown(p, "Role", "Automatic: tank in Defensive Stance, bear form, with Righteous Fury or marked a tank in pfUI's raid frames.",
      { { key = "auto", label = ROLE.auto }, { key = "tank", label = ROLE.tank }, { key = "dps", label = ROLE.dps } },
      function() return C.plates.role end, function(v) C.plates.role = v; U() end)
    Sld(p, "Pulling at", "% of the tank's threat that counts as about to pull.", 50, 130, 5, S, "pullat", Pct)
    Chk(p, "Aggro glow", "A glow around the plate when a mob is on you (or, for tanks, loose on someone else).", S, "aggroglow")
    Card(p, "Damage and healer colours")
    Color(p, "On you", nil, S, "c_aggro")
    Color(p, "Pulling", nil, S, "c_pulling")
    Color(p, "On someone else", nil, S, "c_safe")
    Chk(p, "Keep the normal colour", "On someone else: no colour of its own.", S, "safenormal")
    Card(p, "Tank colours")
    Color(p, "On you", nil, S, "c_tankaggro")
    Color(p, "Losing it", nil, S, "c_losing")
    Color(p, "On another tank", nil, S, "c_offtank")
    Color(p, "Lost", nil, S, "c_lost")
    Color(p, "Taking it from a tank", "On another tank, and you are near its threat (your target).", S, "c_taking")
    Edit(p, "Other tanks", "Names separated by #. pfUI's raid frame tank marks count too.", N, "combatofftanks")
    Card(p, "Class and name colours", { advanced = true })
    Chk(p, "Class colours on enemies", nil, N, "enemyclassc")
    Chk(p, "Class colours on friends", "On: friendly players in their class colour (the Friendly players colour below is then not used).", N, "friendclassc")
    -- (3 Dec 2026, DaddyT) each kind its own bar colour; class colours above win for players when on
    Color(p, "Friendly players", "Their bar colour when class colours on friends is off.", N, "c_friendplayer")
    Color(p, "Friendly NPCs", nil, N, "c_friendnpc")
    Color(p, "Neutral", nil, N, "c_neutral")
    Color(p, "Enemy NPCs", "Threat and quest colours still win while they apply.", N, "c_enemynpc")
    Color(p, "Enemy players", "Their bar colour when class colours on enemies is off.", N, "c_enemyplayer")
    Chk(p, "Class coloured friend names", nil, N, "friendclassnamec")
    Chk(p, "Orange name in a fight", "The name turns orange while the unit fights.", N, "namefightcolor")
    Card(p, "Border colours", { folded = true, tip = "pfUI's own colours on the bar's border." })
    Chk(p, "Friendly players blue", nil, N, "outfriendly")
    Chk(p, "Friendly NPCs green", nil, N, "outfriendlynpc")
    Chk(p, "Neutral yellow", nil, N, "outneutral")
    Chk(p, "Enemies red", nil, N, "outenemy")
    O.Part(p, "Combat state colours", { advanced = true })
    Chk(p, "Combat state on the border", "SuperWoW: the border shows who the mob attacks (colours below).", N, "outcombatstate")
    Chk(p, "Combat state on the bar", "SuperWoW: the bar takes the colour below for who the mob attacks, casting or "
      .. "stunned - when \"Colour the bars by\" at the top is pfUI combat state.", N, "barcombatstate")
    -- (24 Nov 2026) each state's switch and colour on one line (were ten rows)
    Chk(p, "Attacking you", "The swatch is its colour.", N, "ccombatthreat")
    InColor(p, "Attacking you", nil, N, "combatthreat")
    Chk(p, "Attacking an off-tank", "The swatch is its colour.", N, "ccombatofftank")
    InColor(p, "Attacking an off-tank", nil, N, "combatofftank")
    Chk(p, "Attacking others", "The swatch is its colour.", N, "ccombatnothreat")
    InColor(p, "Attacking others", nil, N, "combatnothreat")
    Chk(p, "Attacking no one", "The swatch is its colour.", N, "ccombatstun")
    InColor(p, "Attacking no one", nil, N, "combatstun")
    Chk(p, "Casting", "The swatch is its colour.", N, "ccombatcasting")
    InColor(p, "Casting", nil, N, "combatcasting")
  end

  -- ---------------------------------------------------------------- target

  BUILD.nptarget = function(p)
    Head(p, "Target, range and execute", { about = "How your target's plate stands out, plates that fade when far "
      .. "away or out of sight (needs UnitXP), and the colour of a mob low enough to execute." })
    Preview(p)
    Card(p, "Target")
    W.Dropdown(p, "Marker", "Beside or around your target's bar.",
      { { key = "arrows", label = "Arrows" }, { key = "chevrons", label = "Double arrows" }, { key = "corners", label = "Corners" },
        { key = "underglow", label = "Light under the bar" }, { key = "none", label = "None" } },
      function() return C.plates.indicator end, function(v) C.plates.indicator = v; U() end)
    Chk(p, "Accent colour", "The marker in pfUI Octo's accent colour.", S, "targetaccent")
    Color(p, "Marker colour", "When the accent colour is off.", S, "targetcolor")
    Sld(p, "Target size", "Your target's plate is this big (it changes size at once).", 80, 160, 5, S, "size_target", Pct)
    -- (11 Nov 2026, user: "not easy to find in the UI at all" - also here, beside the target's size)
    W.Dropdown(p, "When it becomes your target", "A white flash on the plate as you target it.",
      { { key = "none", label = "None" }, { key = "flash", label = "Flash white" } },
      function() return C.plates.animtarget end, function(v) C.plates.animtarget = v; U() end)
    Sld(p, "Marker size", "0 = twice the bar's height.", 0, 60, 1, S, "targetsize", Auto)
    Sld(p, "Marker distance", "How far the arrows sit from the bar. Or drag them in the preview.", -20, 60, 1, S, "targetgap", Px)
    Sld(p, "Other plates", "How see-through the plates that are not your target are.", 0.1, 1, 0.05, N, "notargalpha", Alpha)
    Chk(p, "Mouse-over highlight", "The bar lights up under the mouse.", S, "mouseover")
    Card(p, "More target effects", { folded = true })
    Chk(p, "Glow", "pfUI's soft glow behind the target.", N, "targetglow")
    Color(p, "Glow colour", nil, N, "glowcolor")
    Sld(p, "Glow size", "How far the glow reaches round the plate.", 50, 300, 10, S, "tglowsize", Pct)
    Chk(p, "Glow pulses", "The glow breathes in and out, so your target is easy to spot.", S, "tglowpulse")
    Chk(p, "Bright glow", "The glow adds light instead of tinting, so it stands out in smoke and dark places.", S, "tglowbright")
    Chk(p, "Border", "A coloured border on the target's bar.", N, "targethighlight")
    Color(p, "Border colour", nil, N, "highlightcolor")
    Chk(p, "Zoom", "pfUI's zoom: the target's bar gets wider and taller.", N, "targetzoom")
    Sld(p, "Zoom by", nil, 0.05, 1, 0.05, N, "targetzoomval", Alpha)
  end

  -- ---------------------------------------------------------------- cast bar

  BUILD.npcast = function(p)
    Head(p, "Cast bar", {
      on = { function() return C.nameplates.showcastbar == "1" end, function(v) C.nameplates.showcastbar = v and "1" or "0"; U() end,
             "Cast bars under nameplates." },
      about = "What a unit is casting, under its plate. When a cast ends it flashes green (done) or red (stopped), "
        .. "with who interrupted it when the combat log says." })
    Preview(p)
    Card(p, "Bar")
    W.Dropdown(p, "Layout", "Plater: the icon left of the bar, the spell's name in the bar, the time on the right. pfUI: as pfUI had it.",
      { { key = "plater", label = "Plater" }, { key = "pfui", label = "pfUI" } },
      function() return C.plates.castlayout end, function(v) C.plates.castlayout = v; U() end)
    W.Slider(p, "Height", nil, 4, 24, 1, function() return tonumber(C.plates.castheight) end, function(v)
      C.plates.castheight = tostring(v)
      C.nameplates.heightcast = tostring(v)
      U()
    end, Px)
    Chk(p, "Only your target", "Other units' casts are not shown.", N, "targetcastbar")
    O.Part(p, "Cast bar text")
    Chk(p, "Spell icon", nil, S, "casticon")
    Sld(p, "Icon size", "0 = as tall as the bar.", 0, 40, 1, S, "casticonsize", function(v) return v == 0 and "auto" or (v .. " px") end)
    Chk(p, "Time left", nil, S, "casttimer")
    Chk(p, "Spell name", nil, S, "castname")
    Sld(p, "Text size", "0 = fits the bar. The swatch: the spell name and time's colour.", 0, 24, 1, S, "casttextsize", function(v) return v == 0 and "auto" or (v .. " px") end)
    InColor(p, "Text colour", "The spell name and time.", S, "casttextcolor")
    More(p, "Cast bar: where it sits", function(q)
      Sld(q, "Left / right", "Or drag the cast bar in the preview.", -100, 100, 1, S, "castoffx", Px)
      Sld(q, "Up / down", "Minus = lower. Or drag the cast bar in the preview.", -80, 80, 1, S, "castoffy", Px)
    end, "Move the cast bar (or drag it in the preview).")
    Chk(p, "Spell name (pfUI layout)", "The Plater layout always shows it.", N, "spellname")
    O.Part(p, "Cast bar effects", { advanced = true })
    Chk(p, "Spark", "A bright edge where the bar fills.", S, "spark")
    Chk(p, "Flash when it ends", "Green when the cast went off, red when it was stopped.", S, "castend")
    Chk(p, "Who interrupted", "\"Interrupted by NAME\" on the red flash.", S, "kicker")
    Card(p, "Colours")
    Color(p, "Casting", nil, S, "c_cast")
    Color(p, "Channelling", nil, S, "c_channel")
    Color(p, "Done", nil, S, "c_done")
    Color(p, "Stopped", nil, S, "c_stopped")
    Color(p, "Background", "The empty part of the cast bar (lighter than the health bar's, so a new cast shows).", S, "castbg")
  end

  -- ---------------------------------------------------------------- debuffs

  local function ListEdit(p, label, desc, key)
    return W.Edit(p, label, desc, function() return C.plates[key] end, function(v)
      C.plates[key] = v or ""
      U()
    end, 420)
  end

  BUILD.npauras = function(p)
    Head(p, "Auras", {
      on = { function() return C.plates.auras == "1" end, function(v) C.plates.auras = v and "1" or "0"; U() end,
             "Plater-style buff and debuff icons. Off: pfUI's own debuff row (Old debuff row below)." },
      about = "Icons above the name: your debuffs and crowd control on the mob, then its important buffs (gold edge), "
        .. "with timers and stacks. Edges show the debuff type: blue Magic, purple Curse, brown Disease, green Poison. "
        .. "Special auras are big icons on top; ghost auras are your own debuffs missing from a mob you fight, faded. "
        .. "With SuperWoW every plate knows its auras; without it only your target does. Timers are known for your own "
        .. "debuffs (and others' when ClassicAPI tells)." })
    Preview(p)
    Tabs(p, {
      { "show", "What shows", "Spell_Holy_MagicalSentry", { "Enemy buffs", "What shows", "Icons" } },
      { "special", "Special and ghost", "Spell_Shadow_DeathCoil", { "Special auras", "Ghost auras" } },
      { "old", "Old debuff row", "INV_Misc_Book_08", { "Old debuff row" } },
    })
    -- (user, 29 Oct 2026: "SHOW ENEMY BUFFS clear somewhere ... all ENEMY NPC AND PLAYERS buffs")
    Card(p, "Enemy buffs", { tip = "Buffs on enemies - NPCs and players. Every enemy buff on your target's frame: Unit frames > Frames." })
    W.Dropdown(p, "Enemy buffs on nameplates", "All: every buff an enemy has. Important: big cooldowns only (Ice Block, Shield Wall...).",
      { { key = "all", label = "All of them" }, { key = "important", label = "Important ones" }, { key = "none", label = "None" } },
      function() return C.plates.buffshow end, function(v) C.plates.buffshow = v; U() end)
    -- (18 Nov 2026, Petersen: "important enemy buffs (such as Berserker Rage)")
    ListEdit(p, "Your own important buffs", "More buffs that count as important, separated by #. Already in: the big "
      .. "cooldowns of every class (Berserker Rage, Recklessness, Ice Block, Divine Shield, Evasion, Bestial Wrath...).", "importantauras")
    Card(p, "What shows")
    W.Dropdown(p, "Debuffs", nil, { { key = "mine_cc", label = "Yours and crowd control" }, { key = "mine", label = "Only yours" },
      { key = "all", label = "All" } }, function() return C.plates.debuffshow end, function(v) C.plates.debuffshow = v; U() end)
    W.Dropdown(p, "Filter", "Applies to debuffs.",
      { { key = "none", label = "No list" }, { key = "blacklist", label = "Hide the black list" }, { key = "whitelist", label = "Only the white list" } },
      function() return C.nameplates.debuffs.filter end, function(v) C.nameplates.debuffs.filter = v; U() end)
    Edit(p, "Black list", "Debuff names separated by #.", ND, "blacklist")
    Edit(p, "White list", "Debuff names separated by #.", ND, "whitelist")
    Card(p, "Icons")
    Sld(p, "Width", nil, 10, 40, 1, S, "aurawidth", Px)
    Sld(p, "Height", nil, 10, 40, 1, S, "auraheight", Px)
    Sld(p, "Per row", nil, 1, 12, 1, S, "auraperrow")
    Sld(p, "Rows", nil, 1, 3, 1, S, "aurarows")
    W.Dropdown(p, "Grow", nil, { { key = "center", label = "From the middle" }, { key = "right", label = "To the right" },
      { key = "left", label = "To the left" } }, function() return C.plates.auragrow end, function(v) C.plates.auragrow = v; U() end)
    O.Part(p, "Icon place")
    Sld(p, "Above the name by", nil, -10, 30, 1, S, "auraoffset", Px)
    More(p, "Icons: spacing and place", function(q)
      Sld(q, "Left / right", "Or drag the icons in the preview.", -100, 100, 1, S, "auraoffx", Px)
      Sld(q, "Gap between icons", nil, 0, 12, 1, S, "auragap", Px)
      Sld(q, "Gap between rows", nil, 0, 12, 1, S, "auragaprow", Px)
    end, "Gaps between icons and rows, and moving them left or right.")
    O.Part(p, "Timers and stacks")
    Chk(p, "Timers", "Time left on the icon (red under 3 s).", S, "auratimer")
    More(p, "Timers: size", function(q)
      Sld(q, "Timer size", "0 = fits the icon.", 0, 24, 1, S, "auratimersize", function(v) return v == 0 and "auto" or (v .. " px") end)
    end, "How big the time left is.")
    Chk(p, "Stacks", nil, S, "aurastacks")
    More(p, "Stacks: size", function(q)
      Sld(q, "Stack size", "0 = fits the icon.", 0, 24, 1, S, "aurastacksize", function(v) return v == 0 and "auto" or (v .. " px") end)
    end, "How big the stack count is.")
    Chk(p, "Edges by debuff type", nil, S, "auraborder")
    Card(p, "Special auras", { advanced = true, on = { function() return C.plates.specialon == "1" end, function(v) C.plates.specialon = v and "1" or "0"; U() end,
      "Big icons for the spells listed." } })
    Sld(p, "Size", nil, 16, 48, 1, S, "specialsize", Px)
    More(p, "Special auras: spacing and place", function(q)
      Sld(q, "Gap", "Between the big icons, and above the normal rows.", 0, 12, 1, S, "specialgap", Px)
      Sld(q, "Left / right", "Or drag them in the preview.", -100, 100, 1, S, "specialoffx", Px)
      Sld(q, "Up / down", nil, -60, 60, 1, S, "specialoffy", Px)
    end, "The gap and where the big icons sit (or drag them in the preview).")
    ListEdit(p, "Spells", "Names separated by #. Shown big, on top, edged in the accent colour.", "specialauras")
    Card(p, "Ghost auras", { advanced = true, on = { function() return C.plates.ghoston == "1" end, function(v) C.plates.ghoston = v and "1" or "0"; U() end,
      "Your own debuffs that are missing from a mob you are fighting, shown faded." } })
    ListEdit(p, "Spells", "Your debuffs to keep up, separated by #. Their icons come from your spellbook.", "ghostauras")
    Sld(p, "Faded to", nil, 0.1, 1, 0.05, S, "ghostalpha", Alpha)
    W.Buttons(p, { { "Fill with my class's usual", function()
      local _, class = UnitClass("player")
      C.plates.ghostauras = P.Auras and P.Auras.GHOSTS[class or ""] or ""
      U()
      W.Refresh(p)
    end, 200, "Warlock: Corruption, Curse of Agony, Immolate; priest: Shadow Word: Pain; and so on." } })
    Card(p, "Old debuff row", { folded = true, tip = "pfUI's own debuff icons, used while Auras is off." })
    Chk(p, "Show it", nil, N, "showdebuffs")
    W.Dropdown(p, "Place", nil, { { key = "TOP", label = "Above" }, { key = "BOTTOM", label = "Below" } },
      function() return C.nameplates.debuffs.position end, function(v) C.nameplates.debuffs.position = v; U() end)
    Sld(p, "Size", nil, 8, 40, 1, N, "debuffsize", Px)
    Sld(p, "Gap", "Space between the bar and the icons.", 0, 20, 1, N, "debuffoffset", Px)
    Chk(p, "Stacks", "The stack count on the icon.", ND, "showstacks")
    Chk(p, "Only yours", "Only the debuffs you put on.", N, "selfdebuff")
    Chk(p, "Estimate", "Remember debuffs seen on a unit for plates that cannot read them.", N, "guessdebuffs")
    O.TabFilter(p)
  end

  -- ---------------------------------------------------------------- colours and names

  local function Hex(c)
    if not c then return "" end
    return string.format("|cff%02x%02x%02x", math.floor(c[1] * 255), math.floor(c[2] * 255), math.floor(c[3] * 255))
  end

  -- An editor for one list (NPCs or spells): name, colour, new name, then
  -- Save / Remove, and the list below. Typing a name already listed loads it.
  local function ListEditor(p, key, what, fromTarget, targetTip)
    local ed = { name = "", color = nil, rename = "" }
    local L = P.Lists
    local function Load(name)
      ed.name = name or ""
      local e = L.Parse(C.plates[key])[string.lower(ed.name)]
      ed.color = e and e.color
      ed.rename = e and e.rename or ""
    end
    W.Edit(p, what, "Type the name and press Enter (an entry already listed is loaded).", function() return ed.name end,
      function(v) Load(v) W.Refresh(p) end, 300)
    W.Color(p, "Colour", "The bar colour for this name. No colour = only the new name.", function()
      local c = ed.color or { 1, 1, 1 }
      return c[1], c[2], c[3], 1
    end, function(r, g, b) ed.color = { r, g, b } end)
    W.Edit(p, "Show as", "A new name to show instead (empty = keep).", function() return ed.rename end, function(v) ed.rename = v or "" end, 300)
    W.Buttons(p, {
      { "Use my target", function() Load(fromTarget() or "") end, 130, targetTip },
      { "No colour", function() ed.color = nil end, 100, "Keeps the normal colour; only the new name is used." },
      { "Save", function()
        L.Put(key, ed.name, ed.color, ed.rename)
        P.Refresh()
      end, 90, "Adds or changes this entry." },
      { "Remove", function()
        L.Remove(key, ed.name)
        Load("")
        P.Refresh()
      end, 90, "Takes this name off the list." },
    })
    W.Live(p, function()
      local list = L.Parse(C.plates[key])
      local keys = {}
      for k in pairs(list) do table.insert(keys, k) end
      table.sort(keys)
      if table.getn(keys) == 0 then return "|cff999999Nothing listed yet.|r" end
      local lines = {}
      for _, k in ipairs(keys) do
        local e = list[k]
        table.insert(lines, (e.color and (Hex(e.color) .. "####|r ") or "") .. e.name .. (e.rename and ("  ->  " .. e.rename) or ""))
      end
      return table.concat(lines, "\n")
    end)
  end

  -- Plater's NPC Colors (on Threat and colours) and Cast Colors (on Cast bar)
  local function NpcCards(p)
    Card(p, "NPC colours and names", { advanced = true, tip = "An NPC's own bar colour or a shorter name. Threat colours win while you fight, unless ticked below." })
    ListEditor(p, "npclist", "NPC name", function() return UnitName("target") end, "Takes your target's name.")
    Chk(p, "NPC colour wins over threat", nil, S, "npcoverthreat")
  end
  local function SpellCards(p)
    Card(p, "Spell colours and names", { advanced = true, tip = "A spell's own cast bar colour or a new name for it." })
    ListEditor(p, "castlist", "Spell name", function()
      return UnitCastingInfo and UnitCastingInfo("target") or (UnitChannelInfo and UnitChannelInfo("target"))
    end, "Takes the spell your target is casting right now.")
  end

  BUILD.npquest = function(p)
    Head(p, "Quests, icons and auto", { about = "Marks for quest units (from pfQuest when it is on, else your quest "
      .. "log), class icons on players and paws on pets, and nameplates that switch on and off by themselves." })
    Preview(p)
    Card(p, "Quests")
    W.Live(p, function()
      return (pfUI.questing and pfUI.questing.MapOn and pfUI.questing.MapOn() and pfMap.tooltips) and "pfQuest |cff55ff55found|r: kill and loot objectives, quests to take (!) and hand in (?)"
        or "pfQuest |cffff5555not on|r: only mobs to kill from your quest log"
    end)
    Chk(p, "Quest marks", "A mark right of the name for quest mobs, quest givers and hand-ins.", S, "questmark")
    Chk(p, "Colour quest mobs", "Quest mobs' bars in the objective colour (threat and NPC colours win).", S, "questbar")
    -- (24 Nov 2026) each mark with its colour on one line, the nudges behind the size's "..."
    MarkDrop(p, "Quest mob mark", "questobjstyle", "questcolor")
    InColor(p, "Quest mob colour", nil, S, "questcolor")
    MarkDrop(p, "Quest to take", "queststartstyle", "questgivercolor")
    InColor(p, "Quest giver colour", "Quests to take and to hand in.", S, "questgivercolor")
    MarkDrop(p, "Quest to hand in", "questendstyle", "questgivercolor")
    Sld(p, "Size", "0 = a bit bigger than the name.", 0, 40, 1, S, "questsize", Auto)
    More(p, "Quest marks: where they sit", function(q)
      Sld(q, "Left / right", "Or drag the mark in the preview.", -80, 80, 1, S, "questoffx", Px)
      Sld(q, "Up / down", nil, -40, 40, 1, S, "questoffy", Px)
    end, "Move the quest marks (or drag one in the preview).")
    Card(p, "Elite, rare and boss marks", { on = { function() return C.plates.eliteicon == "1" end,
      function(v) C.plates.eliteicon = v and "1" or "0"; U() end, "A mark left of the name for elite, rare and boss units." } })
    MarkDrop(p, "Elite", "markelite", "elitecolor")
    InColor(p, "Elite colour", nil, S, "elitecolor")
    MarkDrop(p, "Rare", "markrare", "rarecolor")
    InColor(p, "Rare colour", "Rare and rare elite.", S, "rarecolor")
    MarkDrop(p, "Rare elite", "markrareelite", "rarecolor")
    MarkDrop(p, "Boss", "markboss", "bosscolor")
    InColor(p, "Boss colour", nil, S, "bosscolor")
    -- (6 Dec 2026) our crests here too: pick the set, or put it on all four marks at once
    local A = pfUI.art
    if A and A.ELITE then
      local sets = {}
      for _, e in ipairs(A.ELITE) do
        if e.key ~= "classic" then
          table.insert(sets, { key = e.key, label = e.label .. "  |cff888888" .. (e.group or "") .. "|r", icon = A.Crest(e.key, "elite") })
        end
      end
      W.Dropdown(p, "Crest set", "The crest set from the Art page (also on unit frames). Marks set to \"Our crest\" show it, each kind its own piece.",
        sets, function() return C.art.elite end, function(v)
          P.UseCrestSet(v)
          -- (6 Dec 2026, user: "when i change crest set the other options dont change") the four menus above and the
          -- crest row below show the new picks: build the page again, a frame later (the menu is still closing)
          local Opt = pfUI.octoui and pfUI.octoui.Options
          if Opt and Opt.Rebuild then
            local t = CreateFrame("Frame")
            t:SetScript("OnUpdate", function() this:SetScript("OnUpdate", nil) Opt:Rebuild("npquest") end)
          end
        end)
      -- (6 Dec 2026, user: "its hard to see the crest sets ... make sure they can see to go to art page") the set in use,
      -- big, as each kind shows it, and the way to the Art page's gallery
      local row = W.Box(p, 70)
      for i, k in ipairs({ { "elite", "Elite" }, { "rare", "Rare" }, { "rareelite", "Rare elite" }, { "boss", "Boss" } }) do
        local t = row:CreateTexture(nil, "ARTWORK")
        t:SetWidth(40) t:SetHeight(40)
        t:SetPoint("TOPLEFT", row, "TOPLEFT", 20 + (i - 1) * 90, -6)
        t:SetTexture(A.Crest(nil, k[1]) or A.Crest(A.FALLBACK, k[1]))
        local fs = W.Font(row:CreateFontString(nil, "OVERLAY"), 10, .85, .85, .85)
        fs:SetPoint("TOP", t, "BOTTOM", 0, -3)
        local pieces = A.PIECES and A.PIECES[C.art.elite]
        fs:SetText(k[2] .. (pieces and ("|cff888888  " .. (pieces[A.Tier(k[1])] or "") .. "|r") or ""))
      end
      W.Buttons(p, { { "All crest sets on the Art page  >", function()
        local Opt = pfUI.octoui and pfUI.octoui.Options
        if Opt and Opt.Select then Opt:Select("o:art") end
      end, 240, "Every crest set in a big picture gallery, the colour per kind, and the crest size on unit frames." } })
    end
    Sld(p, "Size", "0 = as big as the name.", 0, 40, 1, S, "marksize", Auto)
    More(p, "Elite marks: where they sit", function(q)
      Sld(q, "Left / right", "Or drag the mark in the preview.", -80, 80, 1, S, "markoffx", Px)
      Sld(q, "Up / down", nil, -40, 40, 1, S, "markoffy", Px)
    end, "Move the marks (or drag one in the preview).")
    Card(p, "Class and pet icons")
    Chk(p, "Class icon on enemy players", nil, S, "classicon_enemy")
    Chk(p, "Class icon on friendly players", nil, S, "classicon_friend")
    Chk(p, "Paw on pets", nil, S, "peticon")
    Sld(p, "Size", "0 = as big as the name.", 0, 40, 1, S, "ciconsize", Auto)
    More(p, "Class icons: where they sit", function(q)
      Sld(q, "Left / right", "Or drag the icon in the preview.", -80, 80, 1, S, "ciconoffx", Px)
      Sld(q, "Up / down", nil, -40, 40, 1, S, "ciconoffy", Px)
    end, "Move the icons (or drag one in the preview).")
    Card(p, "Auto", { tip = "Nameplates switch themselves on or off. Leave = as you set them with V / Shift-V." })
    local ACT = { { key = "keep", label = "Leave" }, { key = "show", label = "On" }, { key = "hide", label = "Off" } }
    local function A(label, k, list)
      W.Dropdown(p, label, nil, list or ACT, function() return C.plates[k] end, function(v)
        C.plates[k] = v
        if P.Lists then P.Lists.Auto(UnitAffectingCombat("player")) end
      end)
    end
    A("Enemies in combat", "autoenemy_combat", { { key = "keep", label = "Leave" }, { key = "show", label = "On" } })
    A("Enemies out of combat", "autoenemy_ooc")
    A("Friends in cities", "autofriend_city")
    A("Friends in dungeons and raids", "autofriend_instance")
    A("Friends in the open world", "autofriend_world")
  end

  -- ---------------------------------------------------------------- range and execute

  local function RangeCards(p)
    -- (11 Nov 2026, Wolfahrt: how far plates show was nowhere, and "Range" only faded them)
    local have = P.PlateRangeCVars and P.PlateRangeCVars() or {}
    Card(p, "How far away plates show", { tip = "How far from you nameplates appear at all. The game decides "
      .. "this; SuperWoW (NameplateRange) and nampower (NP_NameplateDistance) let it be changed." })
    if table.getn(have) > 0 then
      W.Slider(p, "Show plates up to", "Units further away than this get no nameplate.", 10, 80, 1,
        function() return tonumber(C.plates.drawrange) or (P.PlateRange()) or 41 end,
        function(v) C.plates.drawrange = tostring(v) P.SetPlateRange(v) end, Yd)
      -- (25 Nov 2026, Javelin: set to 41 the plate went at 38.9, set to 80 at 78 - a steady margin; his shots still reached
      -- 41) yards added to the number above, so the plate goes where your spells stop reaching
      W.Slider(p, "Margin", "The game measures plates from middle to middle; spells reach from edge to edge. If your plates "
        .. "go a little before your spells stop reaching, add that much here (Javelin's hunter: about 2 yd).", 0, 6, .5,
        function() return tonumber(C.plates.drawmargin) or 0 end,
        function(v) C.plates.drawmargin = tostring(v) if tonumber(C.plates.drawrange) then P.SetPlateRange(C.plates.drawrange) end end, Yd)
      local names = {}
      for _, c in ipairs(have) do table.insert(names, c[1]) end
      W.Note(p, "Set through " .. table.concat(names, " and ") .. ". Plates already on screen update as units come and go.")
      W.Buttons(p, { { "Game's own", function()
        C.plates.drawrange = ""
        DEFAULT_CHAT_FRAME:AddMessage("|cff33ffccpfUI|r: nameplate distance left to the game from now on (restart the game to get its own back).")
        O:Refresh()
      end, 110, "Stop setting it: the game's own distance after a restart." } })
    else
      W.Note(p, "|cffffcc00This client cannot change it|r: install SuperWoW or nampower (Install DLLs) for a longer distance.")
    end

    Card(p, "Fade far plates", { on = { function() return C.plates.range == "1" end, function(v) C.plates.range = v and "1" or "0"; U() end,
      "Plates of units further away than this are see-through (they still show)." },
      tip = "Plates that are shown but far away fade. Needs UnitXP SP3, ClassicAPI or SuperWoW to measure the distance." })
    if P.FadeDistanceKnown and not P.FadeDistanceKnown() then
      W.Note(p, "|cffffcc00No distance on this client|r: install UnitXP SP3, ClassicAPI or SuperWoW (Install DLLs).")
    end
    Sld(p, "Fade plates further than", "Units further away than this fade.", 5, 100, 1, S, "rangeyards", Yd)
    Sld(p, "Fade to", "How see-through a far plate is.", 0.05, 1, 0.05, S, "rangealpha", Alpha)
    Chk(p, "Out of sight too", "Also fade units behind walls (UnitXP SP3).", S, "los")
    Card(p, "Execute")
    W.Dropdown(p, "Execute range", "Automatic: on for warriors (Execute) and paladins (Hammer of Wrath).",
      { { key = "auto", label = "Automatic" }, { key = "on", label = "Always" }, { key = "off", label = "Off" } },
      function() return C.plates.execute end, function(v) C.plates.execute = v; U() end)
    Sld(p, "Under", nil, 5, 50, 1, S, "executepct", Pct)
    Color(p, "Colour", "The bar's colour once the mob is in execute range.", S, "executecolor")
    Chk(p, "Marker", "A line on the bar where execute range starts.", S, "executemark")
  end

  -- seven pages, most used first (user, 22 Oct 2026: "group up some things
  -- into the same menus and reorder them in order of importance")
  local threat, target, cast = BUILD.npthreat, BUILD.nptarget, BUILD.npcast
  BUILD.npthreat = function(p) threat(p) NpcCards(p) end
  BUILD.nptarget = function(p) target(p) RangeCards(p) end
  BUILD.npcast = function(p) cast(p) SpellCards(p) end

  -- A click on a part of a preview opens its page at its card (opened and
  -- scrolled to, with a short glow).
  local GO = {
    name = { "nplook", "Name" }, guild = { "nplook", "Name" }, hptext = { "nplook", "Health text" },
    level = { "nplook", "Level" }, health = { "nplook", "Health bar" }, raid = { "nplook", "Raid mark" },
    combo = { "npcombo", "Look" }, threat = { "npthreat", "Damage and healer colours" },
    target = { "nptarget", "Target" }, cast = { "npcast", "Bar" }, auras = { "npauras", "Icons" },
    special = { "npauras", "Special auras" }, elite = { "npquest", "Elite, rare and boss marks" }, quest = { "npquest", "Quests" },
    icons = { "npquest", "Class and pet icons" },
  }
  P.GO = GO
  function P.OpenSection(key, title)
    key = (O.ALIAS and O.ALIAS[key]) or key -- (24 Nov 2026: an old tab merged into another)
    -- (the window opens first: callers outside it - the gear menu's Options,
    -- a right-click on a set - found nothing happened, 24 Oct 2026)
    if not (O.frame and O.frame:IsShown()) then O:Open(key) else O:Select("o:" .. key) end
    local p = O.pages[key]
    if not p then return end
    -- (a page with card tabs: the card's tab first)
    local tab = p.tabs and p.tabs.of[title]
    if tab and p.compactSimple and not p.more then p.more = true O.TabFilter(p) end
    if tab and tab ~= p.tabs.cur and O.TabSet then O.TabSet(p, tab, true) end
    for _, c in ipairs(p.cards) do
      if c.title == title then
        -- (12 Dec 2026) a card Simple hides: show every option first
        if W.SimpleHidden and W.SimpleHidden(c) then W.SetSimple(false) end
        if not W.IsOpen(c) then W.SetOpen(c, true) end
        p.after = function()
          local top, at = p.body:GetTop(), c.card:GetTop()
          if top and at then
            local off = math.max(0, top - at - 10)
            local sb = getglobal(p.frame:GetName() .. "ScrollBar")
            if sb then sb:SetValue(off) else p.frame:SetVerticalScroll(off) end
          end
          W.Flash(c.card)
        end
        W.Measure(p)
        return c
      end
    end
  end
  P.OnPreviewClick = function(what)
    local t = GO[what]
    if t then P.OpenSection(t[1], t[2]) end
  end

  O.replaced[T["Nameplates"]] = true
  -- phase 4: animations and rules (plates-fx.lua)
  BUILD.npfx = function(p)
    local Fx = P.Fx
    Head(p, "Animations and rules", { about = "Plates that move when something happens, and your own rules: when a "
      .. "plate matches, its bar changes colour, glows, grows, shrinks or hides (Plater's scripts, without code)." })
    -- (the sample plates follow your rules too)
    Preview(p)
    local function L(src)
      local out = {}
      for _, e in ipairs(src or {}) do table.insert(out, { key = e[1], label = e[2] }) end
      return out
    end
    Card(p, "Animations", { advanced = true, tip = "A white flash when you crit a unit (when it becomes your target: Target & casts > Target). "
      .. "(Plates no longer grow or wobble: the game draws a plate's health wrong while its size changes.)" })
    Drop(p, "When you crit it", nil, L(Fx and Fx.ANIMS), S, "animcrit")
    W.Buttons(p, { { "Play on the preview", function()
      P.playAt = GetTime()
      for _, game in ipairs(P.previews or {}) do
        local o = game.nameplate and game.nameplate.octo
        if o and Fx then Fx.Play(o, S().animcrit ~= "none" and S().animcrit or "flash") end
      end
    end, nil, nil, on = function() return P.playAt and GetTime() - P.playAt < 1.5 end } })
    for i = 1, (Fx and Fx.RULES or 6) do
      local n = i
      local function R() return C.plates["rule" .. n] end
      Card(p, "Rule " .. n, { tip = "When a plate matches, this happens to it. Rules further down win over earlier ones.",
        on = { function() return R().on == "1" end, function(v) R().on = v and "1" or "0" U() end, "This rule on or off." } })
      Drop(p, "When", nil, L(Fx and Fx.WHEN), R, "when")
      Edit(p, "Name, spell, debuff or %", "A word of the name, a spell's or debuff's name, or a health %.", R, "value")
      Drop(p, "Then", nil, L(Fx and Fx.THEN), R, "effect")
      Color(p, "Colour", "For the bar colour and the glow.", R, "color")
      Sld(p, "Size", "For bigger / smaller.", 105, 200, 5, R, "size", Pct)
    end
  end

  -- (16 Nov 2026, user: battleground nameplate options "easy to find ... give us everything possible")
  BUILD.npbg = function(p)
    Head(p, "Battlegrounds", { about = "Fewer nameplates where it matters: in battlegrounds (and arenas) "
      .. "only the enemy players you fight. Enemy players always keep their plates." })
    Card(p, "Where", { icon = "INV_BannerPVP_02" })
    Chk(p, "Filter nameplates", "The switch for everything on this page.", S, "bg_on")
    Chk(p, "In battlegrounds", "Warsong Gulch, Arathi Basin, Alterac Valley and the server's own.", S, "bg_bg")
    Chk(p, "In arenas", nil, S, "bg_arena")
    Chk(p, "Everywhere else too", "World PvP, dungeons, raids and the open world.", S, "bg_world")
    W.Live(p, function()
      local z = pfUI.context and pfUI.context.Zone and pfUI.context.Zone() or "world"
      local PL = pfUI.plates
      local on = PL and PL.FilterOn and PL.FilterOn()
      return "You are in: |cffffffff" .. z .. "|r - filters " .. (on and "|cff55ff55on here|r" or "|cff999999off here|r")
    end)
    Card(p, "Hide these", { icon = "Ability_Hunter_BeastCall" })
    Chk(p, "Enemy NPCs", "Guards, bosses, elementals, the battleground's own NPCs. Only enemy players stay.", S, "bg_enemynpc")
    Chk(p, "Enemy pets", "Hunter and warlock pets, summons and guardians (needs SuperWoW to tell them from NPCs).", S, "bg_enemypet")
    Chk(p, "Enemy totems", "Shaman totems (pfUI's totem icons go too).", S, "bg_enemytotem")
    Chk(p, "Friendly players", "Your own team's plates.", S, "bg_friendplayer")
    Chk(p, "Friendly NPCs", "Your side's guards and NPCs.", S, "bg_friendnpc")
    Chk(p, "Friendly pets", "Your team's pets and summons.", S, "bg_friendpet")
    Chk(p, "Neutral and critters", "Yellow mobs and critters.", S, "bg_neutral")
    Card(p, "Always keep", { icon = "Ability_Hunter_SniperShot" })
    Chk(p, "Your target", "A hidden kind still shows when you target it.", S, "bg_keeptarget")
    Chk(p, "Raid marked", "Anything with a raid mark on it.", S, "bg_keepmark")
    Chk(p, "Casting", "Anything casting a spell.", S, "bg_keepcasting")
    Card(p, "How they go", { icon = "Spell_Shadow_DetectLesserInvisibility" })
    Chk(p, "Name only, no bar", "Hidden plates keep their name (and stay clickable) instead of vanishing.", S, "bg_nameonly")
  end
  -- (24 Nov 2026) five tabs, EllesmereUI-like; each merged page sorts its cards with small tabs of its own
  local style = Merged(nil, { BUILD.npgeneral, BUILD.nplook }, {
    { "look", "Look", "INV_Misc_Gem_Variety_01", { "Basics", "Names and marks over friends", "Looks", "Size by kind", "Border" } },
    { "show", "What shows", "Spell_Holy_MagicalSentry", { "Show", "Name only (no bar) on", "Smoothness", "Clicks" } },
    { "bar", "Health bar", "Spell_Holy_Heal02", { "Health bar", "Health text" } },
    { "text", "Name and level", "INV_Scroll_03", { "Letters", "Name", "Level" } },
    { "marks", "Marks", "INV_Banner_01", { "Raid mark" } },
  })
  local targetcast = Merged("Target and cast bars", { BUILD.nptarget, BUILD.npcast }, {
    { "target", "Target", "Ability_Hunter_SniperShot", { "Target", "More target effects" } },
    { "range", "Range and execute", "INV_Sword_48", { "How far away plates show", "Fade far plates", "Execute" } },
    { "cast", "Cast bar", "Spell_Holy_Silence", { "Cast bar", "Bar", "Colours", "Spell colours and names" } },
  })
  local extras = Merged("Extras", { BUILD.npquest, BUILD.npfx, BUILD.npbg }, function()
    local rules = { "Animations" }
    for i = 1, (P.Fx and P.Fx.RULES or 6) do table.insert(rules, "Rule " .. i) end
    return {
      { "quest", "Quests and icons", "INV_Misc_Note_02", { "Quests", "Elite, rare and boss marks", "Class and pet icons" } },
      { "auto", "Auto on / off", "Spell_Nature_TimeStop", { "Auto" } },
      { "fx", "Animations and rules", "Spell_Holy_PowerInfusion", rules },
      { "bg", "Battlegrounds", "INV_BannerPVP_02", { "Where", "Hide these", "Always keep", "How they go" } },
    }
  end)
  O:AddPage("Nameplates", "npgeneral", "Look", style)
  O:AddPage("Nameplates", "npthreat", "Colours", BUILD.npthreat)
  O:AddPage("Nameplates", "nptarget", "Target & casts", targetcast)
  O:AddPage("Nameplates", "npauras", "Auras", BUILD.npauras)
  O:AddPage("Nameplates", "npquest", "Extras", extras)
  -- the old pages' keys open the tab they went into (preview clicks, Find, other pages' links)
  O.ALIAS = O.ALIAS or {}
  O.ALIAS.nplook, O.ALIAS.npcast, O.ALIAS.npfx, O.ALIAS.npbg = "npgeneral", "nptarget", "npquest", "npquest"
end)
