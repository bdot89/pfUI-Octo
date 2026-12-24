if UpsiUI_Skip then return end pfUI:RegisterModule("art-manager", "vanilla", function ()
  -- pfUI Octo :: the art manager (6 Dec 2026; user: "the art section should now host a full inventory of all our art and
  -- frames and power bars with FULL edit layout to make it easy for them to manage all art in one area make it amazing
  -- please and easy to use"). One more tab in Layouts & Art:
  --   Overview     (first tab) every family of art there is - a picture strip, how many, what is in use, Open - then
  --                every unit frame's art in one table with an Edit button, and one switch for all window frames.
  -- and the gallery of a unit frame's painted art, a card of the Unit Frames page (10 Dec 2026; before: a tab here):
  -- click pictures - frame border, health / power outline and fill, elite crest, elite dragon.
  -- The settings are the frames' own (C.unitframes[unit].o_border, o_hpframe, o_hpfill, o_pwframe, o_pwfill, o_dragon):
  -- the Unit Frames pages show the same choices.
  local OU = pfUI.octoui
  local W = OU and OU.W
  local O = OU and OU.Options
  if not W or not O or not O.AddPage then return end

  local AM = {}
  pfUI.artManager = AM

  local WHITE = "Interface\\BUTTONS\\WHITE8X8"
  local BARS = pfUI_DIR .. "img\\bars\\"
  local function UO() return pfUI.ufExtras end
  local function UF() return pfUI.ufOcto end
  local function Dim(fs) fs:SetTextColor(W.C.dim[1], W.C.dim[2], W.C.dim[3]) return fs end
  -- a translated word (ruRU and the rest: envocto*_<lang>.lua); texts with a number in them are built from these
  local function L(s) local v = T and T[s] return v or s end
  local Tr = L

  -- the art settings a frame has, and the words for each choice
  AM.KEYS = { "o_border", "o_hpframe", "o_hpfill", "o_pwframe", "o_pwfill", "o_dragon", "o_dragoncol" }
  local function Find(list, key)
    for _, e in ipairs(list or {}) do if e.key == key then return e end end
  end
  function AM.Label(kind, c)
    local X = UO()
    if not X or not c then return "-" end
    if kind == "border" then
      local s = X.BorderStyle and X.BorderStyle(c.o_border)
      return s and s.label or "-"
    elseif kind == "hpframe" then
      local e = c.o_hpframe ~= "none" and Find(X.BARSTYLES, c.o_hpframe)
      return e and e.label or "-"
    elseif kind == "pwframe" then
      local e = c.o_pwframe ~= "none" and Find(X.PWSTYLES, c.o_pwframe)
      return e and e.label or "-"
    elseif kind == "hpfill" or kind == "pwfill" then
      local v = c["o_" .. kind]
      local e = v ~= "none" and Find(X.BARFILLS, v)
      return e and e.label or "-"
    elseif kind == "dragon" then
      if c.o_elite ~= "dragon" then return "-" end
      local d = X.DragonStyle and X.DragonStyle(c.o_dragon)
      if not d then return "-" end
      for _, col in ipairs(AM.Colours()) do
        if d.tex and c.o_dragoncol == col[1] then return Tr(col[2]) .. " " .. Tr(d.label) end
      end
      return d.label
    end
    return "-"
  end
  -- a painted dragon's colours (the picture's file ends -<key>), same as Unit frames > Elite card
  local OLDCOLS = { { "elite", "Gold" }, { "rare", "Silver" }, { "rareelite", "Ice" }, { "boss", "Red" } }
  function AM.Colours() return UO() and UO().DRAGONCOLOURS or OLDCOLS end
  local function ApplyAll()
    local U = UF()
    if U and U.ApplyAll then U.ApplyAll() end
  end

  -- a clickable picture tile; picked = an accent frame round it (a sibling below the tile)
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
  -- a row of word tabs with an accent line under the open one (the Art page's look)
  local function TabRow(box, list, onPick)
    local btns, x = {}, 8
    for _, d in ipairs(list) do
      local b = CreateFrame("Button", nil, box)
      b:SetFrameLevel(box:GetFrameLevel() + 2)
      b:SetHeight(22)
      b.key = d.key
      b.text = W.Font(b:CreateFontString(nil, "OVERLAY"), 11, 1, 1, 1)
      b.text:SetPoint("CENTER", b, "CENTER", 0, 0)
      b.text:SetText(L(d.label) .. (d.count and ("  |cff888888" .. d.count .. "|r") or ""))
      b:SetWidth((b.text:GetStringWidth() or 80) + 22)
      b:SetPoint("LEFT", box, "LEFT", x, 0)
      x = x + b:GetWidth() + 4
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
      b:SetScript("OnClick", function() onPick(this.key) end)
      table.insert(btns, b)
    end
    local function Paint(cur)
      for _, b in ipairs(btns) do
        if b.key == cur then b.line:Show() b.text:SetTextColor(1, 1, 1)
        else b.line:Hide() Dim(b.text) end
      end
    end
    return Paint, btns
  end

  -- ======================================================================== the art families
  -- a picture for a mark set (pfUI's own sheet for the stock one)
  local function MarkSheet(key)
    local A = pfUI.art
    if not A then return nil end
    if key == "pfui" then return A.stock or (pfUI.media and pfUI.media["img:raidicons"]) or "Interface\\TargetingFrame\\UI-RaidTargetingIcons" end
    return (A.MarkSheet and A.MarkSheet(key)) or "Interface\\TargetingFrame\\UI-RaidTargetingIcons"
  end
  local function Cell(i)
    local col, row = math.mod(i - 1, 4), math.floor((i - 1) / 4)
    return { col * .25, col * .25 + .25, row * .25, row * .25 + .25 }
  end
  local function CountUnits(test)
    local U, n = UF(), 0
    for _, u in ipairs(U and U.UNITS or {}) do
      local c = C.unitframes[u[1]]
      if c and test(c) then n = n + 1 end
    end
    return n
  end

  -- each family: title, icon, the page that edits it, how many, what is in use, its pictures
  -- pics: { tex, coords, w, h } (w / h in a 44 px strip)
  AM.FAMILIES = {
    { key = "marks", title = "Raid marks", page = "art", icon = "INV_Misc_Gem_Variety_01",
      count = function() return table.getn(pfUI.art and pfUI.art.MARKS or {}), "sets" end,
      using = function()
        local A = pfUI.art
        local e = A and Find(A.MARKS, C.art and C.art.marks)
        return e and e.label
      end,
      pics = function()
        local s, out = MarkSheet(C.art and C.art.marks or "pfui"), {}
        for i = 1, 4 do table.insert(out, { s, Cell(i), 36, 36 }) end
        return out
      end },
    { key = "crests", title = "Elite crests", page = "art", icon = "INV_Misc_Head_Dragon_01",
      count = function() return table.getn(pfUI.art and pfUI.art.ELITE or {}), "crests" end,
      using = function()
        local A = pfUI.art
        local e = A and Find(A.ELITE, C.art and C.art.elite)
        return e and e.label
      end,
      pics = function()
        local A, out = pfUI.art, {}
        if not A or not A.Crest then return out end
        for _, k in ipairs(A.KINDS or {}) do
          local t = A.Crest(C.art.elite, k.key)
          if t then table.insert(out, { t, nil, 38, 38 })
          else table.insert(out, { BARS .. "uf-elite", nil, 44, 22 }) end
        end
        return out
      end },
    { key = "borders", title = "Frame borders", page = "artunits", tab = "border", icon = "INV_Misc_Gem_Emerald_02",
      count = function() return table.getn(UO() and UO().BORDERS or {}), "borders" end,
      using = function()
        local n = CountUnits(function(c) return (c.o_border or "") ~= "" end)
        return n > 0 and string.format(L("on %d frames"), n) or nil
      end,
      pics = function()
        local out = {}
        for i, d in ipairs(UO() and UO().BORDERS or {}) do
          if i > 3 then break end
          table.insert(out, { d.tex, { 0, d.r, 0, d.b }, 40 * d.aspect, 40 })
        end
        return out
      end },
    { key = "outlines", title = "Bar outlines", page = "artunits", tab = "hpframe", icon = "INV_Misc_Gem_Topaz_02",
      count = function()
        local X = UO()
        return X and (table.getn(X.PWSTYLES) - 1) or 0, "outlines"
      end,
      using = function()
        local n = CountUnits(function(c) return c.o_hpframe ~= "none" or c.o_pwframe ~= "none" end)
        return n > 0 and string.format(L("on %d frames"), n) or nil
      end,
      pics = function()
        return { { BARS .. "frame-hp-gold", nil, 150, 15 }, { BARS .. "frame-x-void", nil, 150, 15 } }
      end, stack = true },
    { key = "fills", title = "Bar fills", page = "artunits", tab = "hpfill", icon = "INV_Misc_Gem_Ruby_01",
      count = function() return UO() and (table.getn(UO().BARFILLS) - 1) or 0, "fills" end,
      using = function()
        local n = CountUnits(function(c) return c.o_hpfill ~= "none" or c.o_pwfill ~= "none" end)
        return n > 0 and string.format(L("on %d frames"), n) or nil
      end,
      pics = function()
        return { { BARS .. "fill-1", nil, 150, 9 }, { BARS .. "fill-13", nil, 150, 9 }, { BARS .. "fill-25", nil, 150, 9 } }
      end, stack = true },
    { key = "dragons", title = "Elite dragons", page = "artunits", tab = "dragon", icon = "INV_Misc_Head_Dragon_Green",
      count = function() return table.getn(UO() and UO().DRAGONS or {}), "dragons" end,
      using = function()
        local n = CountUnits(function(c) return c.o_elite == "dragon" end)
        return n > 0 and string.format(L("on %d frames"), n) or nil
      end,
      pics = function()
        local X, out = UO(), {}
        for _, d in ipairs(X and X.DRAGONS or {}) do
          if d.tex and table.getn(out) < 4 then
            table.insert(out, { X.DragonTex(d, "elite"), { 0, d.r, 0, d.b }, 40 * d.r / d.b, 40 })
          end
        end
        return out
      end },
    { key = "gryphons", title = "Bar end art", page = "abgryphons", icon = "Ability_Mount_Gryphon_01",
      count = function() return table.getn(pfUI.gryphons and pfUI.gryphons.art or {}), "pictures" end,
      using = function()
        local k = C.bars and C.bars.gryphons and C.bars.gryphons.texture
        if not k or k == "None" then return nil end
        local a = pfUI.gryphons and pfUI.gryphons.Art and pfUI.gryphons.Art(k)
        return a and a.label or k
      end,
      pics = function()
        local out = {}
        for i, a in ipairs(pfUI.gryphons and pfUI.gryphons.art or {}) do
          if i > 4 then break end
          table.insert(out, { a.tex, a.coords, 40, 40 })
        end
        return out
      end },
    { key = "media", title = "Custom media", page = "art", icon = "INV_Misc_Gem_Variety_02",
      count = function()
        local CM = pfUI.custommedia
        local L = CM and CM.list
        if not L then return 0, "pictures" end
        return table.getn(L.bars or {}) + table.getn(L.gryphons or {}) + table.getn(L.backgrounds or {}), "pictures"
      end,
      using = function()
        local CM = pfUI.custommedia
        local L = CM and CM.list
        if not L then return nil end
        return table.getn(L.bars or {}) .. " " .. Tr("bar textures") .. ", " .. table.getn(L.fonts or {}) .. " " .. Tr("fonts")
      end,
      pics = function() return {} end },
  }

  -- ======================================================================== the Unit frames tab's galleries
  -- each: the setting, its pictures, how a tile draws
  local function Outlines(src, kind)
    local out = { { key = "none", label = "Off" } }
    local X = UO()
    for _, e in ipairs(src or {}) do
      local m = e.key ~= "none" and X.BARFRAMES[kind][e.key]
      if m then
        table.insert(out, { key = e.key, label = e.label, tex = BARS .. (m.tex or ("frame-" .. kind .. "-" .. e.key)), aspect = m.w / m.h })
      end
    end
    return out
  end
  local function Fills()
    local out = { { key = "none", label = "Off" } }
    for _, e in ipairs(UO() and UO().BARFILLS or {}) do
      if e.key ~= "none" then table.insert(out, { key = e.key, label = e.label, tex = BARS .. "fill-" .. e.key, fill = true }) end
    end
    return out
  end
  AM.TABS = {
    { key = "border", label = "Border", w = 140, h = 64,
      tip = "A painted border round the whole frame: the opening fits the frame, the art stretches to its width.",
      list = function()
        local out = { { key = "", label = "Off" } }
        for _, d in ipairs(UO() and UO().BORDERS or {}) do
          table.insert(out, { key = d.key, label = d.label, tex = d.tex, coords = { 0, d.r, 0, d.b }, aspect = d.aspect, look = d.by })
        end
        return out
      end,
      get = function(c) return c.o_border or "" end,
      set = function(c, k) c.o_border = k end },
    { key = "hpframe", label = "Health outline", w = 172, h = 40,
      tip = "A painted outline round the health bar, sized to the bar's height.",
      list = function() return Outlines(UO() and UO().BARSTYLES, "hp") end,
      get = function(c) return c.o_hpframe or "none" end,
      set = function(c, k) c.o_hpframe = k end },
    { key = "hpfill", label = "Health fill", w = 172, h = 34,
      tip = "A painted picture inside the health bar. It keeps its own colours and empties like a gauge.",
      list = Fills,
      get = function(c) return c.o_hpfill or "none" end,
      set = function(c, k) c.o_hpfill = k end },
    { key = "pwframe", label = "Power outline", w = 172, h = 40,
      tip = "A painted outline round the power bar: the four shared styles, then the power set.",
      list = function() return Outlines(UO() and UO().PWSTYLES, "pw") end,
      get = function(c) return c.o_pwframe or "none" end,
      set = function(c, k) c.o_pwframe = k end },
    { key = "pwfill", label = "Power fill", w = 172, h = 34,
      tip = "A painted picture inside the power bar; fills 25-32 show their own drained picture as it empties.",
      list = Fills,
      get = function(c) return c.o_pwfill or "none" end,
      set = function(c, k) c.o_pwfill = k end },
    -- (19 Nov 2026, user: "where are all the dragons i can only select one there should be easier menus") the badge:
    -- nothing, a word, the Art page's crest or one of this frame's own
    { key = "crest", label = "Crest", w = 66, h = 62,
      tip = "The badge on elite, rare and boss units: none, a word, or a crest. Its side and size are under the pictures.",
      list = function()
        local out = { { key = "none", label = "Off", look = "No badge on this frame." },
          { key = "text", label = "Word", word = true, look = "Elite, Rare elite, Rare or Boss written on the frame." },
          { key = "crest:", label = "As on Art", crest = "", look = "The crest picked for every frame on the Art page." } }
        for _, e in ipairs(pfUI.art and pfUI.art.ELITE or {}) do
          table.insert(out, { key = "crest:" .. e.key, label = e.label, crest = e.key, look = (e.group or "UpsiUI") .. " crest." })
        end
        return out
      end,
      get = function(c)
        if c.o_elite == "graphic" then return "crest:" .. (c.o_crest or "") end
        return c.o_elite or "none"
      end,
      set = function(c, k)
        if string.sub(k, 1, 6) == "crest:" then
          c.o_elite, c.o_crest = "graphic", string.sub(k, 7)
        else
          c.o_elite = k
        end
      end },
    { key = "dragon", label = "Dragon", w = 112, h = 74,
      tip = "A dragon on the frame's side for elite, rare and boss units. Picking one takes the place of the crest; Off brings the crest back.",
      -- (6 Dec 2026, user: "these dragons should have all colour options here ... put on the end") first each dragon
      -- coloured by unit kind, then every painted dragon in each colour on its own (key "<dragon>:<colour>")
      list = function()
        local out = { { key = "", label = "Off" } }
        local all = UO() and UO().DRAGONS or {}
        for _, d in ipairs(all) do
          table.insert(out, { key = d.key, label = d.label, dragon = d, look = d.by
            .. (d.tex and "\nColour by kind: gold elite, silver rare, ice rare elite, red boss." or "") })
        end
        for _, col in ipairs(AM.Colours()) do
          for _, d in ipairs(all) do
            if d.tex then
              table.insert(out, { key = d.key .. ":" .. col[1], label = Tr(col[2]) .. " " .. Tr(d.label), dragon = d,
                col = col[1], look = d.by .. "\n" .. Tr(col[2]) .. " on every unit kind." })
            end
          end
        end
        return out
      end,
      get = function(c)
        if c.o_elite ~= "dragon" then return "" end
        local col = c.o_dragoncol or ""
        return (c.o_dragon or "overlay") .. (col ~= "" and (":" .. col) or "")
      end,
      set = function(c, k)
        if k == "" then
          if c.o_elite == "dragon" then c.o_elite = "graphic" end
        else
          local _, _, key, col = string.find(k, "^([^:]+):?(.*)$")
          c.o_elite = "dragon"
          c.o_dragon = key or k
          c.o_dragoncol = col or ""
        end
      end },
  }
  for _, t in ipairs(AM.TABS) do AM.TABS[t.key] = t end
  AM.tab = "border"

  -- one tile's picture
  -- (22 Dec 2026, Lurtzimus: "Not enough memory" on this gallery) the dragons alone are 96 pictures, 24 MB, and a tab once
  -- opened kept them: a tile only knows its picture here, and has it loaded while it is in view (AM.InView)
  local function Later(b, pic, file) b.pic, b.file = pic, file end
  local function DrawTile(b, t, e)
    local X = UO()
    if e.key == "" or e.key == "none" then
      local pic = b:CreateTexture(nil, "ARTWORK")
      Later(b, pic, "Interface\\Buttons\\UI-GroupLoot-Pass-Up")
      pic:SetWidth(20) pic:SetHeight(20)
      pic:SetPoint("CENTER", b, "CENTER", 0, 6)
      pic:SetVertexColor(.8, .35, .35)
    elseif e.word then
      local word = W.Font(b:CreateFontString(nil, "OVERLAY"), 13, 1, .82, .3)
      word:SetPoint("CENTER", b, "CENTER", 0, 6)
      word:SetText("Elite")
    elseif e.crest then
      local tex, tw, th = nil, nil, nil
      if pfUI.art and pfUI.art.Crest then tex, tw, th = pfUI.art.Crest(e.crest ~= "" and e.crest or nil, "elite") end
      local pic = b:CreateTexture(nil, "ARTWORK")
      Later(b, pic, tex or (BARS .. "uf-elite"))
      if not tex then pic:SetVertexColor(1, .82, .3) end
      if tex and tw == th then pic:SetWidth(38) pic:SetHeight(38) else pic:SetWidth(44) pic:SetHeight(22) end
      pic:SetPoint("CENTER", b, "CENTER", 0, 7)
    elseif t.key == "border" then
      local pw, ph = t.w - 12, (t.w - 12) / (e.aspect or 2)
      if ph > t.h - 20 then ph = t.h - 20 pw = ph * (e.aspect or 2) end
      local pic = b:CreateTexture(nil, "ARTWORK")
      Later(b, pic, e.tex)
      pic:SetTexCoord(e.coords[1], e.coords[2], e.coords[3], e.coords[4])
      pic:SetWidth(pw) pic:SetHeight(ph)
      pic:SetPoint("TOP", b, "TOP", 0, -4)
    elseif e.fill then
      local pic = b:CreateTexture(nil, "ARTWORK")
      Later(b, pic, e.tex)
      pic:SetWidth(t.w - 12) pic:SetHeight(12)
      pic:SetPoint("TOP", b, "TOP", 0, -5)
    elseif e.dragon then
      local d = e.dragon
      local pic = b:CreateTexture(nil, "ARTWORK")
      if d.tex then
        Later(b, pic, e.col and (d.tex .. "-" .. e.col) or X.DragonTex(d, "elite"))
        pic:SetTexCoord(0, d.r, 0, d.b)
        local h = t.h - 22
        pic:SetHeight(h) pic:SetWidth(math.min(t.w - 8, h * d.r / d.b))
      else
        Later(b, pic, X.DRAGON .. "TOP_GOLD_RIGHT")
        pic:SetWidth(t.h - 22) pic:SetHeight(t.h - 22)
      end
      pic:SetPoint("TOP", b, "TOP", 0, -3)
    else
      -- an outline: the whole picture, as wide as the tile
      local pw = t.w - 10
      local pic = b:CreateTexture(nil, "ARTWORK")
      Later(b, pic, e.tex)
      pic:SetWidth(pw) pic:SetHeight(math.min(t.h - 18, pw / (e.aspect or 8)))
      pic:SetPoint("TOP", b, "TOP", 0, -3)
    end
    local fs = W.Font(b:CreateFontString(nil, "OVERLAY"), 10, .9, .9, .9)
    fs:SetPoint("BOTTOM", b, "BOTTOM", 0, 3)
    fs:SetWidth(t.w - 4)
    fs:SetText(e.label)
  end

  -- ======================================================================== Overview
  local function BuildOverview(p)
    W.Heading(p, "Art & frames", { about = "Every picture UpsiUI has, in one place: what there is, what you use, "
      .. "and a click to change it. Open takes you to the page that edits it." })

    W.Card(p, "Inventory", { icon = "Interface\\Icons\\INV_Misc_Bag_10_Blue",
      tip = "Each family of art: how many pictures, what is in use now, and Open to change it." })
    local TW, TH = 236, 112
    local grid = W.Box(p, 3 * (TH + 8) + 12)
    TW = math.floor(((grid:GetWidth() or 984) - 16 + 8) / 4) - 8 -- (four to a line, to the edge)
    local tiles = {}
    for _, fam in ipairs(AM.FAMILIES) do
      local t = CreateFrame("Button", nil, grid)
      t:SetWidth(TW) t:SetHeight(TH)
      t:SetFrameLevel(grid:GetFrameLevel() + 2)
      W.Flat(t, W.C.line, .22, W.C.line)
      local hl = t:CreateTexture(nil, "HIGHLIGHT")
      hl:SetTexture(WHITE)
      hl:SetVertexColor(1, 1, 1, .06)
      hl:SetAllPoints(t)
      local ic = t:CreateTexture(nil, "ARTWORK")
      ic:SetTexture("Interface\\Icons\\" .. fam.icon)
      ic:SetTexCoord(.08, .92, .08, .92)
      ic:SetWidth(22) ic:SetHeight(22)
      ic:SetPoint("TOPLEFT", t, "TOPLEFT", 8, -8)
      t.title = W.Font(t:CreateFontString(nil, "OVERLAY"), 13, 1, 1, 1)
      t.title:SetPoint("TOPLEFT", ic, "TOPRIGHT", 8, -1)
      t.title:SetText(fam.title)
      t.count = W.Font(t:CreateFontString(nil, "OVERLAY"), 10, W.C.accent[1], W.C.accent[2], W.C.accent[3])
      t.count:SetPoint("TOPRIGHT", t, "TOPRIGHT", -8, -10)
      t.using = Dim(W.Font(t:CreateFontString(nil, "OVERLAY"), 10))
      t.using:SetPoint("TOPLEFT", ic, "BOTTOMLEFT", 0, -4)
      t.using:SetWidth(TW - 16)
      t.using:SetJustifyH("LEFT")
      t.pics = {}
      local open = W.Button(t, "Open", 54, 18)
      open:SetFrameLevel(t:GetFrameLevel() + 2)
      open:SetPoint("BOTTOMRIGHT", t, "BOTTOMRIGHT", -6, 6)
      open.fam = fam
      t.fam = fam
      local function Go(f)
        if f.tab then AM.Open(f.tab) else O:Open(f.page) end
      end
      open:SetScript("OnClick", function() Go(this.fam) end)
      t:SetScript("OnClick", function() Go(this.fam) end)
      W.Tip(t, fam.title, "Click to open the page that edits it.")
      table.insert(tiles, t)
    end
    local function PaintTiles()
      for _, t in ipairs(tiles) do
        local fam = t.fam
        local n, word = fam.count()
        t.count:SetText(n .. " " .. L(word))
        local u = fam.using()
        t.using:SetText(u and (L("In use:") .. " |cffffffff" .. u .. "|r") or L("Not in use"))
        for _, pic in ipairs(t.pics) do pic:Hide() end
        local x, y = 10, -54
        for i, d in ipairs(fam.pics()) do
          local pic = t.pics[i]
          if not pic then pic = t:CreateTexture(nil, "ARTWORK") t.pics[i] = pic end
          pic:SetTexture(d[1])
          local c = d[2] or { 0, 1, 0, 1 }
          pic:SetTexCoord(c[1], c[2], c[3], c[4])
          local w, h = d[3], d[4]
          if fam.stack then w = math.min(w, TW - 80) end
          pic:SetWidth(w) pic:SetHeight(h)
          pic:ClearAllPoints()
          pic:SetPoint("TOPLEFT", t, "TOPLEFT", x, y)
          pic:Show()
          if fam.stack then y = y - h - 4 else x = x + w + 4 end
          if x > TW - 70 then break end
        end
      end
    end
    local function LayTiles()
      local per = math.max(1, math.floor(((grid:GetWidth() or 740) - 8) / (TW + 8)))
      for i, t in ipairs(tiles) do
        t:ClearAllPoints()
        t:SetPoint("TOPLEFT", grid, "TOPLEFT", 8 + math.mod(i - 1, per) * (TW + 8), -8 - math.floor((i - 1) / per) * (TH + 8))
      end
      grid:SetHeight(math.ceil(table.getn(tiles) / per) * (TH + 8) + 10)
    end
    LayTiles()
    grid:SetScript("OnSizeChanged", function() LayTiles() end)

    -- the unit frames' art in one table
    W.Card(p, "Your unit frames", { icon = "Interface\\Icons\\INV_Misc_Head_Human_01",
      tip = "The painted art every unit frame uses. Edit opens it on the Unit Frames page." })
    local U = UF()
    local units = U and U.UNITS or {}
    local COLS = { { "border", "Border" }, { "hpframe", "Health outline" }, { "hpfill", "Health fill" },
      { "pwframe", "Power outline" }, { "pwfill", "Power fill" }, { "dragon", "Dragon" } }
    local RH = 20
    local tbl = W.Box(p, (table.getn(units) + 1) * RH + 14)
    local NW, CWD = 128, 92
    for ci, col in ipairs(COLS) do
      local h = Dim(W.Font(tbl:CreateFontString(nil, "OVERLAY"), 10))
      h:SetPoint("TOPLEFT", tbl, "TOPLEFT", 10 + NW + (ci - 1) * CWD, -8)
      h:SetText(L(string.upper(col[2])))
    end
    local rows = {}
    for ri, u in ipairs(units) do
      local y = -8 - ri * RH
      local r = { key = u[1], cells = {} }
      if math.mod(ri, 2) == 0 then
        local band = tbl:CreateTexture(nil, "BORDER")
        band:SetTexture(WHITE)
        band:SetVertexColor(1, 1, 1, .03)
        band:SetPoint("TOPLEFT", tbl, "TOPLEFT", 4, y + 3)
        band:SetPoint("TOPRIGHT", tbl, "TOPRIGHT", -4, y + 3)
        band:SetHeight(RH)
      end
      local name = W.Font(tbl:CreateFontString(nil, "OVERLAY"), 11, 1, 1, 1)
      name:SetPoint("TOPLEFT", tbl, "TOPLEFT", 10, y)
      name:SetWidth(NW - 6)
      name:SetJustifyH("LEFT")
      name:SetText(u[2])
      for ci = 1, table.getn(COLS) do
        local fs = W.Font(tbl:CreateFontString(nil, "OVERLAY"), 10, .85, .85, .85)
        fs:SetPoint("TOPLEFT", tbl, "TOPLEFT", 10 + NW + (ci - 1) * CWD, y)
        fs:SetWidth(CWD - 6)
        fs:SetJustifyH("LEFT")
        r.cells[ci] = fs
      end
      local ed = W.Button(tbl, "Edit", 44, 17)
      ed:SetFrameLevel(tbl:GetFrameLevel() + 2)
      ed:SetPoint("TOPRIGHT", tbl, "TOPRIGHT", -8, y + 2)
      ed.unit = u[1]
      ed:SetScript("OnClick", function()
        AM.Open(nil, this.unit)
      end)
      W.Tip(ed, u[2], "Change this frame's art: Unit Frames > Painted art.")
      rows[ri] = r
    end
    local function PaintTable()
      for _, r in ipairs(rows) do
        local c = C.unitframes[r.key]
        for ci, col in ipairs(COLS) do
          local s = AM.Label(col[1], c)
          r.cells[ci]:SetText(s)
          if s == "-" then Dim(r.cells[ci]) else r.cells[ci]:SetTextColor(.9, .9, .9) end
        end
      end
    end
    local function PaintAll() PaintTiles() PaintTable() end
    PaintAll()
    grid:SetScript("OnShow", PaintAll)
    if p.items then table.insert(p.items, { Refresh = PaintAll }) end
  end

  -- ======================================================================== the gallery (Unit Frames > Painted art)
  -- (10 Dec 2026, user: "all the options and art for them should be in ONE PLACE AND EASY TO USE") it was a page of its
  -- own with its own frame picker and preview (Art > Unit frames). Now one card of the Unit Frames page: it changes the
  -- frame picked there (and the ones lit under "Also change"), and that page's preview shows it.
  function AM.Card(p)
    local U = UF()
    local function Cfg() return C.unitframes[U.cur] end
    local card = W.Card(p, "Painted art", { icon = "Interface\\Icons\\INV_Misc_Gem_Ruby_01",
      tip = "Pick a kind of art, then click a picture: the frame wears it at once. Off takes that part away." })
    local tabsBox = W.Box(p, 30)
    -- (6 Dec 2026, user: "it needs a scroller please to show them all") a fixed-height box with its own scroll bar:
    -- the page's cards are placed once, so a gallery that grew ran over the card under it
    local GALLERY_H = 236
    local box = W.Box(p, GALLERY_H)
    AM.gscrollN = (AM.gscrollN or 0) + 1
    local gsf = CreateFrame("ScrollFrame", "pfOctoArtGallery" .. AM.gscrollN, box, "UIPanelScrollFrameTemplate")
    gsf:SetPoint("TOPLEFT", box, "TOPLEFT", 0, -22)
    gsf:SetPoint("BOTTOMRIGHT", box, "BOTTOMRIGHT", -18, 4)
    if W.FlatScroll then W.FlatScroll(gsf) end
    gsf:EnableMouseWheel(true)
    gsf:SetScript("OnMouseWheel", function()
      local max = this:GetVerticalScrollRange() or 0
      local v = math.max(0, math.min(max, (this:GetVerticalScroll() or 0) - (arg1 or 0) * 60))
      this:SetVerticalScroll(v)
    end)
    local grid = CreateFrame("Frame", nil, gsf)
    grid:SetWidth((box:GetWidth() or 740) - 18)
    grid:SetHeight(GALLERY_H)
    gsf:SetScrollChild(grid)
    AM.galleryScroll = gsf
    local sel = Picker(grid)
    local tiles = {}  -- [tab][key] = tile
    AM.tiles = tiles
    local LayGallery, PaintTabs
    local tabList = {}
    for _, t in ipairs(AM.TABS) do
      table.insert(tabList, { key = t.key, label = t.label, count = table.getn(t.list()) - 1 })
    end
    PaintTabs = TabRow(tabsBox, tabList, function(k) AM.tab = k LayGallery() end)
    -- the tab's line stays put above the scrolling tiles
    local tipLine = Dim(W.Font(box:CreateFontString(nil, "OVERLAY"), 10))
    tipLine:SetPoint("TOPLEFT", box, "TOPLEFT", 10, -7)
    tipLine:SetPoint("TOPRIGHT", box, "TOPRIGHT", -10, -7)
    tipLine:SetJustifyH("LEFT")

    -- the pictures in view (and a row above and below) are loaded, the others let go
    function AM.InView(none)
      local top = gsf:GetVerticalScroll() or 0
      for tab, set in pairs(tiles) do
        local h = AM.TABS[tab].h
        for _, b in pairs(set) do
          local want = not none and tab == AM.tab and b.y + h > top - h and b.y < top + GALLERY_H + h
          if not b.pic then want = nil elseif want and not b.loaded then b.pic:SetTexture(b.file) elseif b.loaded and not want then b.pic:SetTexture(nil) end
          if b.pic then b.loaded = want or nil end
        end
      end
    end
    HookScript(gsf, "OnVerticalScroll", function() AM.InView() end)
    gsf:SetScript("OnShow", function() AM.InView() end)
    gsf:SetScript("OnHide", function() AM.InView(true) end)

    LayGallery = function()
      local t = AM.TABS[AM.tab] or AM.TABS[1]
      AM.tab = t.key
      PaintTabs(t.key)
      for _, set in pairs(tiles) do for _, b in pairs(set) do b:Hide() end end
      sel:Hide()
      tipLine:SetText(t.tip)
      tiles[t.key] = tiles[t.key] or {}
      local set = tiles[t.key]
      local c = Cfg()
      local cur = c and t.get(c)
      local per = math.max(2, math.floor(((grid:GetWidth() or 740) - 16) / (t.w + 6)))
      local n = 0
      for _, e in ipairs(t.list()) do
        local b = set[e.key]
        if not b then
          b = Tile(grid, t.w, t.h)
          b.key, b.tab = e.key, t.key
          DrawTile(b, t, e)
          W.Tip(b, e.label, e.look or "Click: this frame uses it.")
          b:SetScript("OnClick", function()
            local cc, tt = Cfg(), AM.TABS[this.tab]
            if not cc or not tt then return end
            tt.set(cc, this.key)
            sel.On(this)
            -- (no key: the frames lit under "Also change" take it too)
            U.Apply()
          end)
          set[e.key] = b
        end
        b:ClearAllPoints()
        b.y = 4 + math.floor(n / per) * (t.h + 6)
        b:SetPoint("TOPLEFT", grid, "TOPLEFT", 8 + math.mod(n, per) * (t.w + 6), -b.y)
        b:Show()
        if e.key == cur then sel.On(b) end
        n = n + 1
      end
      grid:SetHeight(math.max(GALLERY_H - 30, 4 + math.ceil(n / per) * (t.h + 6) + 4))
      -- a new tab starts at the top; the scroll bar's range follows the tiles
      if gsf.UpdateScrollChildRect then gsf:UpdateScrollChildRect() end
      if AM.laidTab ~= t.key then gsf:SetVerticalScroll(0) AM.laidTab = t.key end
      AM.InView()
    end
    box:SetScript("OnSizeChanged", function()
      grid:SetWidth((box:GetWidth() or 740) - 18)
      if U.sec == "art" then LayGallery() end
    end)

    -- ----------------------------------------------------- what goes with the pictures
    W.Buttons(p, {
      { "Use this art on every frame", function()
        local c = Cfg()
        if not c then return end
        for _, u in ipairs(U.UNITS) do
          local d = C.unitframes[u[1]]
          if d and d ~= c then
            for _, k in ipairs(AM.KEYS) do d[k] = c[k] end
            if c.o_elite == "dragon" then d.o_elite = "dragon" elseif d.o_elite == "dragon" then d.o_elite = c.o_elite end
          end
        end
        ApplyAll()
      end, 190, "Every unit frame gets this frame's border, outlines, fills and dragon." },
      { "No painted art", function()
        if pfUI.ufClean then pfUI.ufClean.ClearArt(U.Picked(), U.AfterLook) end
        LayGallery()
      end, 130, "Border, outlines, fills and dragon off this frame. Reset... > Undo brings them back." },
    })
    local function Group() return Cfg() end
    -- (6 Dec 2026, user: "a flip option so the frame can be on the left or right mirroring the other side ... saves to
    -- each frame individually")
    O.PfChk(p, "Mirror the border", "Flip this frame's border left to right, so its ornament sits on the other side. Each frame keeps its own.",
      Group, "o_borderflip", U.ApplySoon)
    W.Dropdown(p, "Crest or dragon side", "Which side or top corner of the frame the crest, word or dragon goes on.",
      { { key = "TOPRIGHT", label = "Right" }, { key = "TOPLEFT", label = "Left" } },
      function() return Cfg().o_elitepos end, function(v) Cfg().o_elitepos = v U.ApplySoon() end)
    O.PfSld(p, "Crest or dragon size", "This frame's own size for its dragon or crest (the word keeps its font size).", .5, 2, .05,
      Group, "o_dragonsize", U.ApplySoon, function(v) return math.floor((tonumber(v) or 1) * 100 + .5) .. "%" end)
    W.Slider(p, "Fill in the preview", "Only the preview: see how the painted fills drain.", 0, 100, 5,
      function() return math.floor((U.previewFill or .85) * 100 + .5) end,
      function(v) U.previewFill = v / 100 if U.mini then U.mini.Refresh() end end, function(v) return v .. "%" end)
    W.Note(p, "Outlines show on horizontal bars only. If two outlines overlap, give the bars a small gap: Bars > Power bar.")

    -- (its pictures are made when the section is first opened)
    function AM.Refresh() if U.sec == "art" then LayGallery() end end
    table.insert(p.items, { Refresh = AM.Refresh })
    return card
  end
  -- the Unit Frames page on a frame's art: from the Overview
  function AM.Open(tab, unit)
    local U = UF()
    if not U then return end
    if tab then AM.tab = tab end
    if unit then U.cur = unit end
    if pfUI.plates and pfUI.plates.OpenSection then
      pfUI.plates.OpenSection("ufframes", "Painted art")
    else
      U.sec = "art"
      O:Open("ufframes")
    end
  end

  -- Overview goes first in the Art tabs
  O.TABFIRST = O.TABFIRST or {}
  O.TABFIRST["Art"] = { "stlook", "artoverview", "artmarks", "art" }
  -- (10 Dec 2026) part of the Unit Frames page now
  O.ALIAS = O.ALIAS or {}
  O.ALIAS.artunits = "ufframes"
  O:AddPage("Art", "artoverview", "All art", BuildOverview)
end)
