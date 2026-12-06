pfUI:RegisterModule("art-options", "vanilla", function ()
  -- pfUI Octo :: the Art page (5 Nov 2026, modules/art.lua): raid mark sets and elite
  -- crest styles, each with a picture of what you get. Marks take a reload; the crests
  -- show on the next refresh of a frame.
  -- (6 Dec 2026, user with 20 painted mark sets and 80 crests in 5 colours: "give the page a fresh look with the new
  -- artwork options") a gallery page: a big preview of what you use on top of each card, then every choice as a
  -- picture tile - mark sets show all eight marks, crests by group, a colour row per unit kind.
  local OU = pfUI.octoui
  local W = OU and OU.W
  local O = OU and OU.Options
  local A = pfUI.art
  if not W or not O or not O.AddPage or not A then return end
  local function G() return C.art end
  local STOCK = "Interface\\TargetingFrame\\UI-RaidTargetingIcons"
  local BARS = "Interface\\AddOns\\pfUI\\img\\bars\\"
  local WHITE = "Interface\\BUTTONS\\WHITE8X8"

  -- the sheet a mark set shows (the stock choice: pfUI's own sheet as it was before a set replaced it)
  local function SheetOf(key)
    if key == "pfui" then return A.stock or pfUI.media["img:raidicons"] or STOCK end
    return A.MarkSheet(key) or STOCK
  end
  local function Cell(t, i)
    local col, row = math.mod(i - 1, 4), math.floor((i - 1) / 4)
    t:SetTexCoord(col * .25, col * .25 + .25, row * .25, row * .25 + .25)
  end
  local function MarkEntry(key)
    for _, m in ipairs(A.MARKS) do if m.key == key then return m end end
    return A.MARKS[1]
  end
  local function CrestEntry(key)
    for _, e in ipairs(A.ELITE) do if e.key == key then return e end end
    return A.ELITE[1]
  end
  local function TierLabel(key)
    for _, t in ipairs(A.TIERS) do if t.key == key then return t.label end end
    return key
  end
  local function Changed()
    if pfUI.gui then pfUI.gui.settingChanged = true end
  end
  local function ApplyUF()
    local UF = pfUI.ufOcto
    if UF and UF.ApplyAll then UF.ApplyAll() end
  end
  -- a clickable tile on a grid: highlight on hover, accent frame when picked (the frame is a sibling below the tile)
  local function Tile(grid, w, h)
    local b = CreateFrame("Button", nil, grid)
    b:SetWidth(w) b:SetHeight(h)
    b:SetFrameLevel(grid:GetFrameLevel() + 2)
    local hl = b:CreateTexture(nil, "HIGHLIGHT")
    hl:SetTexture(WHITE)
    hl:SetVertexColor(1, 1, 1, .08)
    hl:SetAllPoints(b)
    return b
  end
  local function Picker(grid)
    local sel = CreateFrame("Frame", nil, grid)
    W.Flat(sel, W.C.accent, .18, W.C.accent)
    sel:SetFrameLevel(grid:GetFrameLevel() + 1)
    sel:Hide()
    function sel.On(b)
      sel:ClearAllPoints()
      sel:SetPoint("TOPLEFT", b, "TOPLEFT", -2, 2)
      sel:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 2, -2)
      sel:Show()
    end
    return sel
  end
  local function Head(grid, store, key, text)
    grid.heads = grid.heads or {}
    local h = grid.heads[key]
    if not h then
      h = W.Font(grid:CreateFontString(nil, "OVERLAY"), 10, W.C.dim[1], W.C.dim[2], W.C.dim[3])
      h:SetText(text)
      grid.heads[key] = h
    end
    return h
  end

  local function Build(p)
    W.Heading(p, "Art", { about = "Pictures for the raid marks and the elite, rare and boss crests on unit frames. "
      .. "Click a picture to use it." })

    -- ======================================================================== raid marks
    W.Card(p, "Raid marks", { icon = "Interface\\Icons\\INV_Misc_Gem_Variety_01",
      tip = "The eight marks (star, circle, diamond, triangle, moon, square, cross, skull) on unit frames, nameplates and the game's own frames." })

    -- the big preview: the eight marks of the set in use, its name and look
    local hero = W.Box(p, 92)
    local big = {}
    for i = 1, 8 do
      local t = hero:CreateTexture(nil, "ARTWORK")
      t:SetWidth(52) t:SetHeight(52)
      t:SetPoint("TOPLEFT", hero, "TOPLEFT", 14 + (i - 1) * 60, -10)
      big[i] = t
    end
    local mName = W.Font(hero:CreateFontString(nil, "OVERLAY"), 13, 1, 1, 1)
    mName:SetPoint("BOTTOMLEFT", hero, "BOTTOMLEFT", 14, 9)
    local mLook = W.Font(hero:CreateFontString(nil, "OVERLAY"), 10, W.C.dim[1], W.C.dim[2], W.C.dim[3])
    mLook:SetPoint("LEFT", mName, "RIGHT", 10, -1)
    local function PaintHero()
      local m = MarkEntry(G().marks)
      local sheet = SheetOf(m.key)
      for i, t in ipairs(big) do t:SetTexture(sheet) Cell(t, i) end
      mName:SetText(m.label)
      mLook:SetText(m.look or "")
    end

    -- the gallery, one style tab at a time (6 Dec 2026, user: "not over loaded"): a row of tabs with their counts,
    -- then that tab's sets; each tile shows its 8 marks and its name. Opens on the tab of the set in use.
    local TW, TH = 116, 74
    local tabs = W.Box(p, 30)
    local mgrid = W.Box(p, 200)
    local msel = Picker(mgrid)
    local mtiles = {}
    local showing = MarkEntry(G().marks).group or "painted"
    local tabBtns = {}
    local LayMarks
    local tx = 8
    for _, grp in ipairs(A.MARKGROUPS) do
      local n = 0
      for _, m in ipairs(A.MARKS) do if m.group == grp.key then n = n + 1 end end
      local b = CreateFrame("Button", nil, tabs)
      b:SetFrameLevel(tabs:GetFrameLevel() + 2)
      b:SetHeight(22)
      b.key = grp.key
      b.text = W.Font(b:CreateFontString(nil, "OVERLAY"), 11, 1, 1, 1)
      b.text:SetPoint("CENTER", b, "CENTER", 0, 0)
      b.text:SetText(grp.label .. "  |cff888888" .. n .. "|r")
      b:SetWidth((b.text:GetStringWidth() or 80) + 22)
      b:SetPoint("LEFT", tabs, "LEFT", tx, 0)
      tx = tx + b:GetWidth() + 4
      b.line = b:CreateTexture(nil, "OVERLAY")
      b.line:SetTexture(WHITE)
      b.line:SetHeight(2)
      b.line:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 4, 0)
      b.line:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -4, 0)
      b.line:SetVertexColor(W.C.accent[1], W.C.accent[2], W.C.accent[3])
      local hl = b:CreateTexture(nil, "HIGHLIGHT")
      hl:SetTexture(WHITE)
      hl:SetVertexColor(1, 1, 1, .08)
      hl:SetAllPoints(b)
      b:SetScript("OnClick", function() showing = this.key LayMarks() end)
      table.insert(tabBtns, b)
    end
    LayMarks = function()
      for _, b in ipairs(tabBtns) do
        if b.key == showing then b.line:Show() b.text:SetTextColor(1, 1, 1)
        else b.line:Hide() b.text:SetTextColor(W.C.dim[1], W.C.dim[2], W.C.dim[3]) end
      end
      for _, b in pairs(mtiles) do b:Hide() end
      msel:Hide()
      local per = math.max(2, math.floor(((mgrid:GetWidth() or 600) - 16) / (TW + 6)))
      local y = -10
      do
        local n = 0
        for _, m in ipairs(A.MARKS) do
          if m.group == showing then
            local b = mtiles[m.key]
            if not b then
              b = Tile(mgrid, TW, TH)
              b.key = m.key
              local sheet = SheetOf(m.key)
              for i = 1, 8 do
                local t = b:CreateTexture(nil, "ARTWORK")
                t:SetWidth(24) t:SetHeight(24)
                t:SetPoint("TOPLEFT", b, "TOPLEFT", 6 + math.mod(i - 1, 4) * 26, -4 - math.floor((i - 1) / 4) * 25)
                t:SetTexture(sheet)
                Cell(t, i)
              end
              local fs = W.Font(b:CreateFontString(nil, "OVERLAY"), 10, .9, .9, .9)
              fs:SetPoint("BOTTOM", b, "BOTTOM", 0, 4)
              fs:SetWidth(TW - 4)
              fs:SetText(m.label)
              W.Tip(b, m.label, (m.look and (m.look .. "\n") or "") .. "Click to use this set (shows after a reload).")
              b:SetScript("OnClick", function()
                G().marks = this.key
                Changed()
                PaintHero()
                msel.On(this)
                -- (6 Dec 2026, user: "make sure they know what to do with a popup when they set them") marks on frames
                -- and nameplates change at a reload; the mark the GAME draws over a head (nameplates off) comes from
                -- Data\patch-!.mpq, which tools\Sync-RaidMarks.ps1 swaps before the game starts
                local name = this.key
                for _, mm in ipairs(A.MARKS) do if mm.key == this.key then name = mm.label end end
                local over = (this.key == "blizzard" or this.key == "pfui") and "the game's own marks come back over heads"
                  or "they show over heads too (nameplates off)"
                CreateQuestionDialog("|cffffd24d" .. name .. "|r raid marks picked.\n\n"
                  .. "|cffffffff1.|r Frames and nameplates: they change after a |cff33ffccreload|r.\n\n"
                  .. "|cffffffff2.|r Over heads: |cff33ffccclose the game fully|r (log out first, so the pick is saved), then start it"
                  .. " with the |cff33ffcc\"Play OctoWoW\"|r desktop shortcut, or run |cff33ffcc\"Install pfUI Octo DLLs.bat\"|r"
                  .. " in the pfUI folder once before you start it - " .. over .. ".\n\nReload now?",
                  function() ReloadUI() end)
              end)
              mtiles[m.key] = b
            end
            b:ClearAllPoints()
            b:SetPoint("TOPLEFT", mgrid, "TOPLEFT", 8 + math.mod(n, per) * (TW + 6), y - math.floor(n / per) * (TH + 6))
            b:Show()
            if m.key == G().marks then msel.On(b) end
            n = n + 1
          end
        end
        y = y - math.ceil(n / per) * (TH + 6) - 8
      end
      mgrid:SetHeight(-y + 2)
    end
    LayMarks()
    mgrid:SetScript("OnSizeChanged", function() LayMarks() end)
    PaintHero()

    -- (6 Dec 2026, user on this card: "the size changer should be here ?") the nameplate mark's size, the same setting
    -- as Nameplates > Raid mark > Size, changing live
    if C.nameplates then
      O.PfSld(p, "Size on nameplates", "How big the mark is over a nameplate (also on the Nameplates page).", 8, 160, 1,
        function() return C.nameplates end, "raidiconsize", function()
          if pfUI.plates and pfUI.plates.Refresh then pfUI.plates.Refresh() end
        end, function(v) return v .. " px" end)
    end
    W.Note(p, "A new set shows on frames and nameplates after a reload. Over heads (nameplates off) after a full game restart,"
      .. " started with the \"Play OctoWoW\" shortcut or after running \"Install pfUI Octo DLLs.bat\".")

    -- ======================================================================== elite crests
    W.Card(p, "Elite crests", { icon = "Interface\\Icons\\INV_Misc_Head_Dragon_01",
      tip = "The badge on a unit frame for elite, rare, rare elite and boss targets. Turn the badge on under Unit Frames > Icons and status (Elite mark: Graphic)." })

    -- the big preview: the picked crest as each unit kind shows it, and a colour row under each kind
    local KW = 118
    local chero = W.Box(p, 150)
    local cName = W.Font(chero:CreateFontString(nil, "OVERLAY"), 13, 1, 1, 1)
    cName:SetPoint("TOPLEFT", chero, "TOPLEFT", 14, -10)
    local cGroup = W.Font(chero:CreateFontString(nil, "OVERLAY"), 10, W.C.dim[1], W.C.dim[2], W.C.dim[3])
    cGroup:SetPoint("LEFT", cName, "RIGHT", 10, -1)
    local kinds = {}
    for ki, k in ipairs(A.KINDS) do
      local col = { kind = k.key, label = k.label }
      local x = 14 + (ki - 1) * KW
      col.pic = chero:CreateTexture(nil, "ARTWORK")
      col.pic:SetWidth(64) col.pic:SetHeight(64)
      col.pic:SetPoint("TOPLEFT", chero, "TOPLEFT", x + (KW - 64) / 2 - 8, -30)
      col.word = W.Font(chero:CreateFontString(nil, "OVERLAY"), 11, .9, .9, .9)
      col.word:SetPoint("TOP", col.pic, "BOTTOM", 0, -2)
      col.word:SetText(k.label)
      -- five colour chips: the crest in each tier, small; click = this kind uses that colour
      col.chips = {}
      for ti, t in ipairs(A.TIERS) do
        local b = CreateFrame("Button", nil, chero)
        b:SetWidth(20) b:SetHeight(20)
        b:SetFrameLevel(chero:GetFrameLevel() + 2)
        b:SetPoint("TOPLEFT", chero, "TOPLEFT", x - 6 + (ti - 1) * 21, -116)
        b.pic = b:CreateTexture(nil, "ARTWORK")
        b.pic:SetAllPoints(b)
        b.ring = b:CreateTexture(nil, "OVERLAY")
        b.ring:SetTexture(WHITE)
        b.ring:SetHeight(2)
        b.ring:SetPoint("TOPLEFT", b, "BOTTOMLEFT", 2, -1)
        b.ring:SetPoint("TOPRIGHT", b, "BOTTOMRIGHT", -2, -1)
        b.ring:SetVertexColor(W.C.accent[1], W.C.accent[2], W.C.accent[3])
        local hl = b:CreateTexture(nil, "HIGHLIGHT")
        hl:SetTexture(WHITE)
        hl:SetVertexColor(1, 1, 1, .12)
        hl:SetAllPoints(b)
        b.tier, b.kind = t.key, k.key
        W.Tip(b, k.label .. ": " .. t.label, "Click: " .. string.lower(k.label) .. " targets show the crest in " .. string.lower(t.label) .. ".")
        col.chips[ti] = b
      end
      kinds[ki] = col
    end
    local PaintCrests
    for _, col in ipairs(kinds) do
      for _, b in ipairs(col.chips) do
        b:SetScript("OnClick", function()
          G()["tier_" .. this.kind] = this.tier
          PaintCrests()
          ApplyUF()
        end)
      end
    end
    PaintCrests = function()
      local e = CrestEntry(G().elite)
      cName:SetText(e.label)
      cGroup:SetText(e.key == "classic" and "the drawn badge, no crest picture" or e.group)
      for _, col in ipairs(kinds) do
        local tex = A.Crest(G().elite, col.kind)
        if tex then
          col.pic:SetTexture(tex)
          col.pic:SetVertexColor(1, 1, 1)
          col.pic:SetWidth(64) col.pic:SetHeight(64)
        else
          local rare = col.kind == "rare" or col.kind == "rareelite"
          col.pic:SetTexture(BARS .. (rare and "uf-rare" or "uf-elite"))
          col.pic:SetWidth(80) col.pic:SetHeight(40)
          if col.kind == "boss" then col.pic:SetVertexColor(1, .35, .3)
          elseif rare then col.pic:SetVertexColor(.8, .85, .95)
          else col.pic:SetVertexColor(1, .82, .3) end
        end
        local cur = A.Tier(col.kind)
        -- a painted set names its pieces (Ruby Sunburst, Sapphire Star ...) instead of colours
        local pieces = A.PIECES[e.key]
        col.word:SetText(col.label .. "  |cff888888" .. (pieces and pieces[cur] or TierLabel(cur)) .. "|r")
        for _, b in ipairs(col.chips) do
          b.tipTitle = col.label .. ": " .. (pieces and pieces[b.tier] or TierLabel(b.tier))
          b.pic:SetTexture(A.Crest(e.key ~= "classic" and e.key or A.FALLBACK, col.kind, b.tier))
          if b.tier == cur then b.ring:Show() b.pic:SetAlpha(1) else b.ring:Hide() b.pic:SetAlpha(.55) end
        end
      end
    end

    -- the gallery: a heading per group, then its crests (gold), 46 px a cell
    -- (6 Dec 2026, 120 crests) two tabs: the painted HD crests (own colours) and the 80 coloured ones
    local CELL = 46
    local ctabs = W.Box(p, 30)
    local grid = W.Box(p, 200)
    local sel = Picker(grid)
    local cells = {}
    local cshow = CrestEntry(G().elite).painted and "painted" or "coloured"
    local ctabBtns = {}
    local Lay
    local ctx = 8
    for _, tb in ipairs({ { "painted", "Painted HD" }, { "coloured", "Coloured" } }) do
      local n = 0
      for _, e in ipairs(A.ELITE) do if (e.painted and "painted" or "coloured") == tb[1] then n = n + 1 end end
      local b = CreateFrame("Button", nil, ctabs)
      b:SetFrameLevel(ctabs:GetFrameLevel() + 2)
      b:SetHeight(22)
      b.key = tb[1]
      b.text = W.Font(b:CreateFontString(nil, "OVERLAY"), 11, 1, 1, 1)
      b.text:SetPoint("CENTER", b, "CENTER", 0, 0)
      b.text:SetText(tb[2] .. "  |cff888888" .. n .. "|r")
      b:SetWidth((b.text:GetStringWidth() or 80) + 22)
      b:SetPoint("LEFT", ctabs, "LEFT", ctx, 0)
      ctx = ctx + b:GetWidth() + 4
      b.line = b:CreateTexture(nil, "OVERLAY")
      b.line:SetTexture(WHITE)
      b.line:SetHeight(2)
      b.line:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 4, 0)
      b.line:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -4, 0)
      b.line:SetVertexColor(W.C.accent[1], W.C.accent[2], W.C.accent[3])
      local hl = b:CreateTexture(nil, "HIGHLIGHT")
      hl:SetTexture(WHITE)
      hl:SetVertexColor(1, 1, 1, .08)
      hl:SetAllPoints(b)
      b:SetScript("OnClick", function() cshow = this.key Lay() end)
      table.insert(ctabBtns, b)
    end
    Lay = function()
      for _, b in ipairs(ctabBtns) do
        if b.key == cshow then b.line:Show() b.text:SetTextColor(1, 1, 1)
        else b.line:Hide() b.text:SetTextColor(W.C.dim[1], W.C.dim[2], W.C.dim[3]) end
      end
      for _, b in pairs(cells) do b:Hide() end
      if grid.heads then for _, h in pairs(grid.heads) do h:Hide() end end
      sel:Hide()
      local per = math.max(4, math.floor(((grid:GetWidth() or 600) - 16) / CELL))
      local y = -10
      for _, grp in ipairs(A.GROUPS) do
        local n = 0
        for _, e in ipairs(A.ELITE) do
          if e.group == grp and (e.painted and "painted" or "coloured") == cshow then n = n + 1 end
        end
        if n > 0 then
        local head = Head(grid, nil, grp, string.upper(grp))
        head:ClearAllPoints()
        head:SetPoint("TOPLEFT", grid, "TOPLEFT", 10, y)
        head:Show()
        y = y - 16
        n = 0
        for _, e in ipairs(A.ELITE) do
          if e.group == grp and (e.painted and "painted" or "coloured") == cshow then
            local b = cells[e.key]
            if not b then
              b = Tile(grid, CELL - 4, CELL - 4)
              b.key = e.key
              local t = b:CreateTexture(nil, "ARTWORK")
              t:SetPoint("CENTER", b, "CENTER", 0, 0)
              local tex = A.Crest(e.key, "elite", "elite")
              if tex then
                t:SetTexture(tex)
                t:SetWidth(38) t:SetHeight(38)
              else
                t:SetTexture(BARS .. "uf-elite")
                t:SetVertexColor(1, .82, .3)
                t:SetWidth(38) t:SetHeight(19)
              end
              W.Tip(b, e.label, (e.group or "") .. "\nClick to use it on elite, rare and boss frames.")
              b:SetScript("OnClick", function()
                G().elite = this.key
                -- (6 Dec 2026, user: "all of them should change to the set we have picked") the nameplate marks too
                local P = pfUI.plates
                if this.key ~= "classic" and P and P.UseCrestSet then P.UseCrestSet(this.key) end
                PaintCrests()
                sel.On(this)
                ApplyUF()
              end)
              cells[e.key] = b
            end
            b:ClearAllPoints()
            b:SetPoint("TOPLEFT", grid, "TOPLEFT", 10 + math.mod(n, per) * CELL, y - math.floor(n / per) * CELL)
            b:Show()
            if e.key == G().elite then sel.On(b) end
            n = n + 1
          end
        end
        y = y - math.ceil(n / per) * CELL - 8
        end
      end
      grid:SetHeight(-y + 2)
    end
    Lay()
    grid:SetScript("OnSizeChanged", function() Lay() end)
    PaintCrests()
    O.PfSld(p, "Crest size", "On the unit frames.", .6, 2.5, .05, G, "elitesize", ApplyUF,
      function(v) return math.floor(v * 100 + .5) .. "%" end)
    W.Note(p, "Painted HD: 8 sets, a piece each for elite, rare, rare elite and boss. Coloured: 80 crests in gold, silver, ice blue, red and void purple. Click a chip under a kind to swap its piece or colour. A frame can use its own crest: "
      .. "Unit Frames > Icons and status.")

    -- ======================================================================== custom media
    local CM = pfUI.custommedia
    if CM then
      local L = CM.list
      W.Card(p, "Custom media", { icon = "Interface\\Icons\\INV_Misc_Gem_Variety_02",
        tip = "pfUI-CustomMedia by Mr_Rosh (MIT) is built in. Every texture, font and gryphon menu in pfUI Octo has these: long menus scroll and have a box to type a filter." })
      W.Note(p, table.getn(L.bars) .. " bar textures, " .. table.getn(L.fonts) .. " fonts, " .. table.getn(L.gryphons) .. " gryphon pictures and "
        .. table.getn(L.backgrounds) .. " button backgrounds - pfUI-CustomMedia by Mr_Rosh. They are in every bar texture menu (unit frames, "
        .. "cast bars, nameplates, meters, swing timer, XP bar), every font menu, and the Gryphons page.")
      W.Card(p, "Button backgrounds", { icon = "Interface\\Icons\\INV_Misc_Gem_Pearl_02",
        tip = "A picture behind every action button, or every bag slot." })
      local function Back(label, texKey, colKey)
        local opts = { { key = "none", label = "None" } }
        for _, b in ipairs(CM.BACK) do table.insert(opts, { key = b.key, label = b.label, texture = b.texture }) end
        W.Dropdown(p, label, nil, opts, function() return C.custommedia[texKey] end, function(v) C.custommedia[texKey] = v CM.Apply() end)
        W.Color(p, label .. " colour", "The picture's colour and see-through-ness.", function()
          local r, g, b, a = GetStringColor(C.custommedia[colKey] or "1,1,1,.5")
          return tonumber(r) or 1, tonumber(g) or 1, tonumber(b) or 1, tonumber(a) or 1
        end, function(r, g, b, a)
          C.custommedia[colKey] = string.format("%.2f,%.2f,%.2f,%.2f", r, g, b, a or 1)
          CM.Apply()
        end)
      end
      Back("Action buttons", "actionbar_texture", "actionbar_color")
      Back("Bag slots", "bags_texture", "bags_color")
    end
  end

  O:AddPage("Art", "art", "Art", Build)

  -- (6 Dec 2026, user: "make our a new tab in artwork for frames. All these frames we are putting on should be on as
  -- standard for all installs") the painted picture frames round our windows, each with a picture and a switch.
  -- Every frame is on by default on every install (api\config.lua, not opt-in).
  local PATH = "Interface\\AddOns\\pfUI\\img\\octo\\"
  local function Preview(p, tex, w, h, l, r, t, b)
    local box = W.Box(p, h + 16)
    local pic = box:CreateTexture(nil, "ARTWORK")
    pic:SetTexture(PATH .. tex)
    pic:SetTexCoord(l or 0, r or 1, t or 0, b or 1)
    pic:SetWidth(w)
    pic:SetHeight(h)
    pic:SetPoint("LEFT", box, "LEFT", 14, 0)
    return box
  end
  local function BuildFrames(p)
    W.Heading(p, "Frames", { about = "Painted frames round pfUI Octo's windows. Each one fits its window exactly; "
      .. "the frame is part of the window, so you can drag the window by it." })

    W.Card(p, "Options window", { icon = "Interface\\Icons\\INV_Misc_Gem_Pearl_04",
      tip = "This window, in its frame with the Octo logo on the header bar." })
    Preview(p, "window-frame", 150, 150)
    O.PfChk(p, "Frame round the options window", "Off: the plain window, the X in its corner.",
      G, "optframe", function() if O.PaintFrameArt then O.PaintFrameArt() end end)

    W.Card(p, "Talent window", { icon = "Interface\\Icons\\Ability_Marksmanship",
      tip = "Tentacles and runes round the talent window, the tree and your points on the title plate, the tree tabs "
      .. "underneath, its red X closes it." })
    Preview(p, "talentframe", 118, 150, 0, 1, 0, 1)
    O.PfChk(p, "Picture frame on the talent window", "Off: pfUI's plain talent window.",
      function() return C.charframe end, "talentart",
      function() if pfUI.talentart and pfUI.talentart.Paint then pfUI.talentart.Paint() end end)
    O.PfSld(p, "Talent window size", "The framed talent window, frame and all, bigger or smaller.", .7, 1.6, .05,
      function() return C.charframe end, "talentscale",
      function() if pfUI.talentart and pfUI.talentart.Paint then pfUI.talentart.Paint() end end,
      function(v) return math.floor(v * 100 + .5) .. "%" end)

    W.Card(p, "Character window", { icon = "Interface\\Icons\\INV_Chest_Cloth_17",
      tip = "Runes and tentacles round the character window, your name and level on the title plate, the tabs "
      .. "underneath, its red X closes it." })
    Preview(p, "charframe", 122, 150)
    local function CPaint() if pfUI.charart and pfUI.charart.Paint then pfUI.charart.Paint() end end
    O.PfChk(p, "Picture frame on the character window", "Off: pfUI's plain character window.",
      function() return C.charframe end, "charart", CPaint)
    O.PfSld(p, "Character window size", "The framed character window, frame and all, bigger or smaller.", .7, 1.6, .05,
      function() return C.charframe end, "charscale", CPaint,
      function(v) return math.floor(v * 100 + .5) .. "%" end)

    W.Card(p, "Profession windows", { icon = "Interface\\Icons\\Trade_Engraving",
      tip = "Runes and tentacles round every profession window and Enchanting, the profession's name on the title "
      .. "plate, Create / Create all / Exit on the frame's bottom bar, its red X closes it." })
    Preview(p, "profframe", 158, 150)
    local function PPaint() if pfUI.profart and pfUI.profart.PaintAll then pfUI.profart.PaintAll() end end
    O.PfChk(p, "Picture frame on the profession windows", "Off: the plain profession window.",
      function() return C.charframe end, "profart", PPaint)
    O.PfSld(p, "Profession window size", "The framed profession windows, frame and all, bigger or smaller.", .6, 1.4, .05,
      function() return C.charframe end, "profscale", PPaint,
      function(v) return math.floor(v * 100 + .5) .. "%" end)

    W.Card(p, "Spellbook", { icon = "Interface\\Icons\\INV_Misc_Book_09",
      tip = "Runes and tentacles round the spellbook, the open tab's name on the top bar, the book's tabs in the "
      .. "frame's side slots, its red X closes it." })
    Preview(p, "spellframe", 155, 150)
    local function SPaint() if pfUI.spellart and pfUI.spellart.Paint then pfUI.spellart.Paint() end end
    O.PfChk(p, "Picture frame on the spellbook", "Off: the plain spellbook.",
      function() return C.charframe end, "spellart", SPaint)
    O.PfSld(p, "Spellbook size", "The framed spellbook, frame and all, bigger or smaller.", .7, 1.6, .05,
      function() return C.charframe end, "spellscale", SPaint,
      function(v) return math.floor(v * 100 + .5) .. "%" end)

    W.Card(p, "Friends list", { icon = "Interface\\Icons\\Spell_Holy_PrayerOfSpirit",
      tip = "Runes and tentacles round the friends and ignore lists, the painted buttons and tabs work, its red X "
      .. "closes it. Who, Guild and Raid keep the plain window." })
    Preview(p, "friendframe", 115, 150)
    local function FPaint() if pfUI.friendart and pfUI.friendart.Paint then pfUI.friendart.Paint() end end
    O.PfChk(p, "Picture frame on the friends list", "Off: pfUI's plain friends window.",
      function() return C.charframe end, "friendart", FPaint)
  end
  O:AddPage("Art", "artframes", "Frames", BuildFrames)
end)
