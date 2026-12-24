if UpsiUI_Skip then return end pfUI:RegisterModule("professions-octo", "vanilla", function ()
  -- pfUI Octo :: the profession windows (24 Nov 2026; user with the Forever client's profession window: "background art
  -- work in all that resemble the page ... the enchanting page"; Wolfahrt: on Enchanting a "Search" box sat on the
  -- recipe list). OctoWoW's client adds a search box and two filter ticks (have materials / skill-ups) to both windows
  -- (TradeSkillSearchBox, CraftFrameSearchBox, *MatsCheckButton, *SkillCheckButton); pfUI's skin only knew TBC's
  -- names, made the list longer and left them where the client put them - over the list.
  -- On the game's own windows (everything the server does keeps working), after pfUI's skin:
  --   top        the skill bar across the window
  --   left       search, the two filter ticks under it, then the recipes: categories as gold bars, the picked one lit
  --   right      the recipe: its picture large, what it makes and needs, and a large faint picture of the profession
  --              behind it; Create all / how many / Create along the bottom
  --   all over   the worn finish of the character window (charframe.lua)
  -- C.charframe.prof = "0" leaves pfUI's own skin.
  local PO = {}
  pfUI.professionsOcto = PO
  local function On() return C.charframe.prof ~= "0" end

  -- (26 Nov 2026, Lobo: "my profession panel is now crashing me ... it just freezes the whole game") every pfUI hook on
  -- the profession windows' update goes through this: it never runs inside itself (two add-ons' hooks bouncing off each
  -- other can't loop), and one that ever takes longer than FUSE ms is switched off for this session and named in chat,
  -- so a freeze happens once at most and says what it was.
  PO.FUSE = 250
  PO.blown = {}
  -- (26 Nov 2026, Lobo: freezes "after a bit of time it went back to normal ... something scanning ... the whole list of
  -- profession crafts?") opening a profession window, the client redraws its list once for every update the server sends -
  -- dozens in a row - and the missing recipes / craft profit work ran in full on each one. PO.Later runs such a part once,
  -- PO.LATER seconds after the last redraw of a burst (the latest call's work), never on every one.
  PO.LATER = .1
  local pending = {}
  local later = CreateFrame("Frame")
  later:Hide()
  later:SetScript("OnUpdate", function()
    local now = GetTime()
    local left = false
    for name, job in pairs(pending) do
      if now >= job.at then
        pending[name] = nil
        job.fn()
      else
        left = true
      end
    end
    if not left then this:Hide() end
  end)
  function PO.Later(name, fn)
    local guarded
    return function()
      guarded = guarded or PO.Guard(name, fn)
      pending[name] = { at = GetTime() + PO.LATER, fn = guarded }
      later:Show()
    end
  end
  function PO.Guard(name, fn)
    local busy
    return function(a1, a2, a3)
      if busy or PO.blown[name] then return end
      busy = true
      local t0 = debugprofilestop and debugprofilestop()
      local ok, err = pcall(fn, a1, a2, a3)
      busy = nil
      local ms = t0 and (debugprofilestop() - t0) or 0
      if ms > PO.FUSE then
        PO.blown[name] = true
        DEFAULT_CHAT_FRAME:AddMessage(string.format("|cff33b3ffUpsi|cffffffffUI|r: the profession window's |cffffd24d%s|r took %d ms - switched "
          .. "off until the next reload so the game does not freeze. Please tell us (it names the part to fix).", name, ms))
      end
      if not ok and DEFAULT_CHAT_FRAME and C.global and C.global.errors == "1" then
        DEFAULT_CHAT_FRAME:AddMessage("|cffff5555UpsiUI " .. name .. ": " .. tostring(err))
      end
    end
  end
  local WHITE = "Interface\\Buttons\\WHITE8X8"
  local GOLD = { 1, .82, .25 }

  -- the profession's own picture (from its name; the server's own professions fall back to a book)
  PO.ICONS = {
    ["Alchemy"] = "Trade_Alchemy", ["Blacksmithing"] = "Trade_BlackSmithing", ["Enchanting"] = "Trade_Engraving",
    ["Engineering"] = "Trade_Engineering", ["Leatherworking"] = "INV_Misc_ArmorKit_17", ["Tailoring"] = "Trade_Tailoring",
    ["Cooking"] = "INV_Misc_Food_15", ["First Aid"] = "Spell_Holy_SealOfSacrifice", ["Mining"] = "Trade_Mining",
    ["Smelting"] = "Trade_Mining", ["Jewelcrafting"] = "INV_Misc_Gem_01", ["Fishing"] = "Trade_Fishing",
    ["Poisons"] = "Trade_BrewPoison", ["Beast Training"] = "Ability_Hunter_BeastCall", ["Survival"] = "Trade_Survival",
  }
  function PO.Icon(name)
    return "Interface\\Icons\\" .. (PO.ICONS[name or ""] or "INV_Misc_Book_09")
  end

  -- the two windows: their names and the client calls that differ
  PO.KINDS = {
    TradeSkill = { frame = "TradeSkillFrame", addon = "Blizzard_TradeSkillUI", row = "TradeSkillSkill", list = "TradeSkillListScrollFrame",
      detail = "TradeSkillDetailScrollFrame", rank = "TradeSkillRankFrame", search = "TradeSkillSearchBox",
      mats = "TradeSkillMatsCheckButton", skill = "TradeSkillSkillCheckButton", displayed = "TRADE_SKILLS_DISPLAYED",
      highlight = "TradeSkillHighlight", update = "TradeSkillFrame_Update", create = "TradeSkillCreateButton",
      createall = "TradeSkillCreateAllButton", cancel = "TradeSkillCancelButton", collapse = "TradeSkillCollapseAllButton",
      subclass = "TradeSkillSubClassDropDown", invslot = "TradeSkillInvSlotDropDown",
      info = function(i) local _, kind = GetTradeSkillInfo(i) return kind end,
      line = function() return GetTradeSkillLine() end },
    Craft = { frame = "CraftFrame", addon = "Blizzard_CraftUI", row = "Craft", list = "CraftListScrollFrame",
      detail = "CraftDetailScrollFrame", rank = "CraftRankFrame", search = "CraftFrameSearchBox",
      mats = "CraftFrameMatsCheckButton", skill = "CraftFrameSkillCheckButton", displayed = "CRAFTS_DISPLAYED",
      highlight = "CraftHighlight", update = "CraftFrame_Update", create = "CraftCreateButton",
      cancel = "CraftCancelButton", collapse = "CraftCollapseAllButton",
      info = function(i) local _, _, kind = GetCraftInfo(i) return kind end,
      line = function() return GetCraftDisplaySkillLine and GetCraftDisplaySkillLine() end },
  }

  local W0, H0 = 720, 490      -- the window
  local LEFTW = 318            -- the recipe list column
  local ROWH = 16

  local function Place(f, point, rel, relPoint, x, y)
    if not f then return end
    f:ClearAllPoints()
    f:SetPoint(point, rel, relPoint, x, y)
  end

  -- (6 Dec 2026) the window's height: 490, or taller inside the picture frame (profframe-art.lua), whose opening is
  -- drawn for a taller window; with the buttons on the frame's bottom bar the recipe runs down to the bottom too
  function PO.Height()
    local PA = pfUI.profart
    local h = PA and PA.Height and PA.Height()
    return h or H0, h ~= nil
  end
  function PO.Size(k)
    local f = _G[k.frame]
    if not f or not f.octoProf then return end
    local H, framed = PO.Height()
    f:SetHeight(H)
    local art = f.octoArt
    if art then
      art.left:SetHeight(H - 100 - 12)
      art.right:SetHeight(H - 84 - (framed and 12 or 46))
    end
    -- the recipe list, filling its well
    local list = _G[k.list]
    local rows = math.floor((H - 100 - 12 - 8) / ROWH)
    local before = f.octoRows or rows
    f.octoRows = rows
    _G[k.displayed] = rows
    if list then
      list:ClearAllPoints()
      list:SetPoint("TOPLEFT", f, "TOPLEFT", 14, -104)
      list:SetWidth(LEFTW - 30)
      list:SetHeight(rows * ROWH)
      if list.backdrop then list.backdrop:SetAlpha(0) end
    end
    local first = _G[k.row .. 1]
    if first and list then Place(first, "TOPLEFT", list, "TOPLEFT", 0, 0) end
    for i = 2, math.max(rows, before) + 4 do
      local b = _G[k.row .. i]
      if not b and i <= rows then b = CreateFrame("Button", k.row .. i, f, k.row .. "ButtonTemplate") end
      if b then
        if i <= rows then Place(b, "TOPLEFT", _G[k.row .. (i - 1)], "BOTTOMLEFT", 0, 0) else b:Hide() end
      end
    end
    local collapse = _G[k.collapse]
    if collapse and list then Place(collapse, "BOTTOMLEFT", list, "TOPLEFT", -4, 2) collapse:Hide() end

    -- the recipe on the right
    local detail = _G[k.detail]
    if detail then
      detail:ClearAllPoints()
      detail:SetPoint("TOPLEFT", f, "TOPLEFT", LEFTW + 28, -90)
      detail:SetWidth(W0 - LEFTW - 70)
      detail:SetHeight(H - 90 - (framed and 16 or 54))
      if detail.backdrop then detail.backdrop:SetAlpha(0) end
    end
    -- the list again at its new length (the client draws only _G[k.displayed] rows)
    if before ~= rows and f:IsShown() and _G[k.update] then pcall(_G[k.update]) end
  end

  -- once per window, the first time it shows (pfUI's skin has run by then)
  function PO.Setup(k)
    local f = _G[k.frame]
    if not f or f.octoProf or not On() then return end
    f.octoProf = true
    f:SetWidth(W0)
    f:SetHeight(H0)
    local art = CreateFrame("Frame", nil, f)
    art:SetAllPoints(f)
    art:SetFrameLevel(math.max(0, f:GetFrameLevel()))
    f.octoArt = art
    -- the profession's picture, large and faint, behind the recipe
    art.mark = art:CreateTexture(nil, "BACKGROUND")
    art.mark:SetWidth(230)
    art.mark:SetHeight(230)
    art.mark:SetPoint("CENTER", f, "TOPLEFT", LEFTW + 24 + (W0 - LEFTW - 36) / 2, -270)
    art.mark:SetTexCoord(.08, .92, .08, .92)
    art.mark:SetVertexColor(.75, .7, .6, .09)
    -- panels: a darker well under the list and under the recipe, each with a bronze top line
    local function Well(x, y, w, h)
      local t = art:CreateTexture(nil, "BACKGROUND")
      t:SetTexture(WHITE)
      t:SetPoint("TOPLEFT", f, "TOPLEFT", x, y)
      t:SetWidth(w)
      t:SetHeight(h)
      t:SetGradientAlpha("VERTICAL", 0, 0, 0, .45, .06, .05, .04, .45)
      local line = art:CreateTexture(nil, "BORDER")
      line:SetTexture(WHITE)
      line:SetPoint("BOTTOMLEFT", t, "TOPLEFT", 0, 0)
      line:SetPoint("BOTTOMRIGHT", t, "TOPRIGHT", 0, 0)
      line:SetHeight(1)
      line:SetGradientAlpha("HORIZONTAL", .86, .68, .38, .6, .86, .68, .38, .1)
      t.line = line
      -- (4 Dec 2026, sharp look) a 1 px grey outline instead of the bronze line, shown by PO.Paint
      t.edges = {}
      for _, s in ipairs({ { "TOPLEFT", "TOPRIGHT", true }, { "BOTTOMLEFT", "BOTTOMRIGHT", true },
                           { "TOPLEFT", "BOTTOMLEFT" }, { "TOPRIGHT", "BOTTOMRIGHT" } }) do
        local e = art:CreateTexture(nil, "BORDER")
        e:SetTexture(WHITE)
        e:SetPoint(s[1], t, s[1], 0, 0)
        e:SetPoint(s[2], t, s[2], 0, 0)
        if s[3] then e:SetHeight(1) else e:SetWidth(1) end
        e:Hide()
        table.insert(t.edges, e)
      end
      return t
    end
    art.left = Well(10, -100, LEFTW, H0 - 100 - 12)
    art.right = Well(LEFTW + 22, -84, W0 - LEFTW - 34, H0 - 84 - 46)
    f.octoH = H0
    -- (4 Dec 2026, sharp look) a footer bar under the recipe for Create all / how many / Create / Exit
    art.foot = art:CreateTexture(nil, "BACKGROUND")
    art.foot:SetTexture(WHITE)
    art.foot:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", LEFTW + 22, 8)
    art.foot:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -12, 8)
    art.foot:SetHeight(32)
    art.foot:Hide()
    -- a thin accent line after "Reagents:" across the recipe
    local detail = _G[k.detail]
    local reagent = _G[k.frame == "CraftFrame" and "CraftReagentLabel" or "TradeSkillReagentLabel"]
    if reagent and detail then
      art.reagentLine = (reagent:GetParent() or art):CreateTexture(nil, "ARTWORK")
      art.reagentLine:SetTexture(WHITE)
      art.reagentLine:SetPoint("LEFT", reagent, "RIGHT", 8, 0)
      art.reagentLine:SetWidth(W0 - LEFTW - 140)
      art.reagentLine:SetHeight(1)
      art.reagentLine:Hide()
    end

    -- the skill bar across the top
    local rank = _G[k.rank]
    if rank then
      rank:ClearAllPoints()
      rank:SetPoint("TOPLEFT", f, "TOPLEFT", 140, -30)
      rank:SetPoint("TOPRIGHT", f, "TOPRIGHT", -140, -30)
      rank:SetHeight(18)
      if rank.SetStatusBarTexture then rank:SetStatusBarTexture(pfUI.media["img:honor\\bar"]) end
    end

    -- search and the two ticks (the client's own; they did sit on the list)
    local search = _G[k.search]
    if search then
      search:ClearAllPoints()
      search:SetPoint("TOPLEFT", f, "TOPLEFT", 14, -56)
      search:SetWidth(LEFTW - 8)
      search:SetHeight(20)
      if search:GetFrameLevel() < f:GetFrameLevel() + 3 then search:SetFrameLevel(f:GetFrameLevel() + 3) end
      -- (6 Dec 2026, Lobo on Discord: "the (x) button on the Search option for professions do not work ... if you type
      -- something in there, and then press it, it doesnt clear it") the client's own clear button is hidden and our own
      -- takes its place: empties the box, drops the focus and runs the box's own text-changed script so the list
      -- shows every recipe again
      if not search.pfoClear then
        for _, c in ipairs({ search:GetChildren() }) do
          if c and c.GetObjectType and c:GetObjectType() == "Button" then c:Hide() c:EnableMouse(false) end
        end
        local x = CreateFrame("Button", nil, search)
        search.pfoClear = x
        x:SetWidth(16) x:SetHeight(16)
        x:SetPoint("RIGHT", search, "RIGHT", -2, 0)
        x:SetFrameLevel(search:GetFrameLevel() + 2)
        x.text = x:CreateFontString(nil, "OVERLAY")
        x.text:SetFont(pfUI.font_default, 12, "OUTLINE")
        x.text:SetPoint("CENTER", x, "CENTER", 0, 0)
        x.text:SetText("x")
        x.text:SetTextColor(.75, .75, .8)
        x:SetScript("OnEnter", function() this.text:SetTextColor(1, .3, .3) end)
        x:SetScript("OnLeave", function() this.text:SetTextColor(.75, .75, .8) end)
        x:SetScript("OnClick", function()
          local box = this:GetParent()
          box:SetText("")
          box:ClearFocus()
          local changed = box:GetScript("OnTextChanged")
          if changed then
            local was = _G.this
            _G.this = box
            pcall(changed)
            _G.this = was
          end
        end)
      end
    end
    -- (24 Nov 2026, in game: on Engineering the ticks ran into "All Subclasses" / "All Slots") the ticks get a row of
    -- their own under the search box, in the list's column; the menus keep the top right to themselves.
    -- (offsets in the ticks' own scale: divided by it)
    local mats, skill = _G[k.mats], _G[k.skill]
    local TS = .8
    if mats then
      mats:SetScale(TS)
      mats:ClearAllPoints()
      mats:SetPoint("TOPLEFT", f, "TOPLEFT", 10 / TS, -78 / TS)
    end
    if skill and mats then
      skill:SetScale(TS)
      skill:ClearAllPoints()
      skill:SetPoint("TOPLEFT", f, "TOPLEFT", 160 / TS, -78 / TS)
    end
    -- the old filter menus (trade skills): at the right end of the top row
    local sub, inv = k.subclass and _G[k.subclass], k.invslot and _G[k.invslot]
    if inv then Place(inv, "TOPRIGHT", f, "TOPRIGHT", 8, -50) end
    if sub and inv then Place(sub, "RIGHT", inv, "LEFT", 26, 0) end

    -- the recipe list and the recipe: sized to the window's height (PO.Size, again on every open)
    PO.Size(k)
    -- the buttons along the bottom right (each pinned to the window itself; PO.Paint keeps them above the art)
    PO.Buttons(k)

    -- the picked recipe's light: a gold bar fading to the right
    local hl = _G[k.highlight]
    if hl and hl.SetTexture then
      hl:SetTexture(WHITE)
      hl:SetGradientAlpha("HORIZONTAL", GOLD[1], GOLD[2], GOLD[3], .35, GOLD[1], GOLD[2], GOLD[3], 0)
    end
    -- categories as gold bars, every time the list is drawn
    if hooksecurefunc and _G[k.update] then
      hooksecurefunc(k.update, PO.Guard("look", function() PO.Paint(k) end))
    end
    PO.Paint(k)
    PO.SolidMenus()
  end

  -- (24 Nov 2026, in game: the open "All Subclasses" list let the recipe text show through) while a profession window
  -- is up, the drop-down lists get a near-solid fill; pfUI's .8 comes back for every other menu
  function PO.SolidMenus()
    if PO.menusDone then return end
    PO.menusDone = true
    for i = 1, (tonumber(UIDROPDOWNMENU_MAXLEVELS) or 2) do
      local list = _G["DropDownList" .. i]
      -- (pfUI's HookScript: 1.12 frames have no :HookScript, so this never ran before 25 Nov 2026)
      if list and HookScript then
        HookScript(list, "OnShow", function() PO.MenuFill(this) end)
      end
    end
  end

  function PO.MenuFill(list)
    local name = list and list.GetName and list:GetName()
    if not name then return end
    local solid
    for _, kk in pairs(PO.KINDS) do
      local f = _G[kk.frame]
      if f and f.IsShown and f:IsShown() then solid = true end
    end
    for _, part in ipairs({ name .. "MenuBackdrop", name .. "Backdrop" }) do
      local b = _G[part]
      if b and b.SetBackdropColor then
        if solid then
          if not b.octoOldFill and b.GetBackdropColor then b.octoOldFill = { b:GetBackdropColor() } end
          b:SetBackdropColor(.06, .05, .04, .97)
        elseif b.octoOldFill then
          local o = b.octoOldFill
          b:SetBackdropColor(o[1] or 0, o[2] or 0, o[3] or 0, o[4] or .8)
        end
      end
    end
  end

  -- (24 Nov 2026, user in game: "where" - the Enchant button was gone, only Exit showed) Exit, Create / Enchant and
  -- Create all each pinned straight to the window's bottom edge and lifted above the art layer and its panels
  function PO.Buttons(k)
    local f = _G[k.frame]
    if not f then return end
    -- (6 Dec 2026) inside the picture frame the buttons sit on its bottom bar (profframe-art.lua)
    local PA = pfUI.profart
    if PA and PA.Buttons and PA.Buttons(k) then return end
    local lvl = (f:GetFrameLevel() or 1) + 6
    local cancel, create, createall = _G[k.cancel], _G[k.create], k.createall and _G[k.createall]
    if cancel then
      Place(cancel, "BOTTOMRIGHT", f, "BOTTOMRIGHT", -14, 14)
      cancel:SetFrameLevel(lvl)
    end
    if create then
      Place(create, "BOTTOMRIGHT", f, "BOTTOMRIGHT", -14 - (cancel and cancel:GetWidth() or 80) - 6, 14)
      if (create:GetWidth() or 0) < 90 then create:SetWidth(96) end
      create:SetFrameLevel(lvl)
      create:Show()
    end
    if createall then
      Place(createall, "BOTTOMLEFT", f, "BOTTOMLEFT", LEFTW + 26, 14)
      createall:SetFrameLevel(lvl)
    end
    -- (the filter ticks and the search box above the art too)
    for _, n in ipairs({ k.mats, k.skill, k.search }) do
      local b = _G[n]
      if b and b.SetFrameLevel then b:SetFrameLevel(lvl) end
    end
  end

  -- each shown row: a category = a gold bar with its name in gold, a recipe = plain
  function PO.Paint(k)
    local f = _G[k.frame]
    if not f or not f.octoProf then return end
    local name = k.line()
    -- (4 Dec 2026, user: "remove the ... artwork and old looks ... make them SHARP") with octo-windows.lua's clean look
    -- on, no faint profession picture and no wooden skill bar: a flat bar in the accent colour
    local sharp = C.appearance and C.appearance.octowin ~= "0"
    if f.octoArt then
      local art = f.octoArt
      art.mark:SetTexture(PO.Icon(name))
      if sharp then art.mark:Hide() else art.mark:Show() end
      -- sharp: flat dark wells with a grey outline (the options window's page well), a footer bar, a heading line
      local ar0, ag0, ab0 = 1, .82, 0
      if GetAccentColor then ar0, ag0, ab0 = GetAccentColor() end
      for _, wl in ipairs({ art.left, art.right }) do
        if sharp then
          wl:SetGradientAlpha("VERTICAL", .05, .053, .058, 1, .06, .064, .07, 1)
          if wl.line then wl.line:Hide() end
          for _, e in ipairs(wl.edges or {}) do e:SetVertexColor(.23, .24, .27, 1) e:Show() end
        else
          wl:SetGradientAlpha("VERTICAL", 0, 0, 0, .45, .06, .05, .04, .45)
          if wl.line then wl.line:Show() end
          for _, e in ipairs(wl.edges or {}) do e:Hide() end
        end
      end
      if art.foot then
        local _, framed = PO.Height()
        if sharp and not framed then art.foot:SetVertexColor(.094, .098, .11, 1) art.foot:Show() else art.foot:Hide() end
      end
      if art.reagentLine then
        local rl = _G[k.frame == "CraftFrame" and "CraftReagentLabel" or "TradeSkillReagentLabel"]
        if sharp and rl and rl:IsShown() then
          art.reagentLine:SetGradientAlpha("HORIZONTAL", ar0, ag0, ab0, .8, ar0, ag0, ab0, 0)
          art.reagentLine:Show()
          if rl.SetTextColor then rl:SetTextColor(1, 1, 1) end
        else
          art.reagentLine:Hide()
        end
      end
      -- the recipe's name a size larger, white words for "Requires"
      local nm = _G[k.frame == "CraftFrame" and "CraftName" or "TradeSkillSkillName"]
      if nm and nm.SetFont and sharp then
        nm:SetFont(pfUI.font_default, (tonumber(C.global.font_size) or 12) + 3, "OUTLINE")
      end
    end
    PO.Buttons(k)
    -- the skill bar: the client paints it dark blue on every update - gold here, after it
    local rank = _G[k.rank]
    if rank and rank.SetStatusBarColor then
      local bg = _G[k.rank .. "Background"]
      if sharp then
        -- (4 Dec 2026, user: "the enchanting skill you can hardly read") a full-strength accent fill (white for a priest)
        -- under the game's gold label was unreadable: the fill is the accent at 40% on near-black, the words white
        local r, g, b = 1, .82, 0
        if GetAccentColor then r, g, b = GetAccentColor() end
        if rank.SetStatusBarTexture then rank:SetStatusBarTexture(pfUI.media["img:bar"]) end
        rank:SetStatusBarColor(r * .4, g * .4, b * .4, 1)
        -- clear of the window's header bar (octo-windows.lua, 30 px + its rule), above the search box at -56
        rank:ClearAllPoints()
        rank:SetPoint("TOPLEFT", f, "TOPLEFT", 140, -36)
        rank:SetPoint("TOPRIGHT", f, "TOPRIGHT", -140, -36)
        rank:SetHeight(16)
        if bg and bg.SetVertexColor then bg:SetVertexColor(.04, .04, .045, 1) end
        for _, part in ipairs({ "SkillName", "SkillRank" }) do
          local t = _G[k.rank .. part]
          if t and t.SetTextColor then
            t:SetTextColor(1, 1, 1)
            if t.SetFont then t:SetFont(pfUI.font_default, (tonumber(C.global.font_size) or 12), "OUTLINE") end
          end
        end
      else
        if rank.SetStatusBarTexture then rank:SetStatusBarTexture(pfUI.media["img:honor\\bar"]) end
        rank:SetStatusBarColor(.85, .6, .15, 1)
        rank:ClearAllPoints()
        rank:SetPoint("TOPLEFT", f, "TOPLEFT", 140, -30)
        rank:SetPoint("TOPRIGHT", f, "TOPRIGHT", -140, -30)
        rank:SetHeight(18)
        if bg and bg.SetVertexColor then bg:SetVertexColor(.08, .06, .03, .9) end
      end
    end
    -- the picked recipe's light: the game tints it in the recipe's difficulty colour on every update (a solid bright
    -- green bar under white words); with the sharp look a soft accent light, fading right, in our colour
    local ar, ag, ab = 1, .82, 0
    if GetAccentColor then ar, ag, ab = GetAccentColor() end
    local hl = _G[k.highlight]
    if hl and hl.SetVertexColor then
      hl:SetVertexColor(1, 1, 1, 1)
      if sharp then hl:SetGradientAlpha("HORIZONTAL", ar, ag, ab, .3, ar, ag, ab, .03)
      else hl:SetGradientAlpha("HORIZONTAL", GOLD[1], GOLD[2], GOLD[3], .35, GOLD[1], GOLD[2], GOLD[3], 0) end
    end
    for i = 1, (_G[k.displayed] or 0) do
      local b = _G[k.row .. i]
      if b then
        if not b.octoBar then
          b.octoBar = b:CreateTexture(nil, "BACKGROUND")
          b.octoBar:SetTexture(WHITE)
          b.octoBar:SetPoint("TOPLEFT", b, "TOPLEFT", -2, -1)
          b.octoBar:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 0, 1)
          b.octoBar:SetGradientAlpha("HORIZONTAL", .55, .36, .08, .55, .25, .16, .04, .15)
          b.octoLine = b:CreateTexture(nil, "BORDER")
          b.octoLine:SetTexture(WHITE)
          b.octoLine:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", -2, 0)
          b.octoLine:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 0, 0)
          b.octoLine:SetHeight(1)
          b.octoLine:SetGradientAlpha("HORIZONTAL", GOLD[1], GOLD[2], GOLD[3], .7, GOLD[1], GOLD[2], GOLD[3], 0)
        end
        local idx = b:GetID()
        local kind = b:IsShown() and idx and idx > 0 and k.info(idx)
        if kind == "header" then
          b.octoBar:Show()
          b.octoLine:Show()
          -- (10 Dec 2026, Keeyn on Discord: scroll down and back up and every recipe is white) through the button, as
          -- the client does: a colour set on its text itself stays for the recipes that use this row later
          if sharp then
            -- the options window's tones: a slate bar, an accent line fading out, white words
            b.octoBar:SetGradientAlpha("HORIZONTAL", .17, .18, .2, 1, .1, .105, .12, .5)
            b.octoLine:SetGradientAlpha("HORIZONTAL", ar, ag, ab, .9, ar, ag, ab, 0)
            b:SetTextColor(1, 1, 1)
          else
            b.octoBar:SetGradientAlpha("HORIZONTAL", .55, .36, .08, .55, .25, .16, .04, .15)
            b.octoLine:SetGradientAlpha("HORIZONTAL", GOLD[1], GOLD[2], GOLD[3], .7, GOLD[1], GOLD[2], GOLD[3], 0)
            b:SetTextColor(GOLD[1], GOLD[2], GOLD[3])
          end
        else
          b.octoBar:Hide()
          b.octoLine:Hide()
        end
      end
    end
  end

  -- (23 Dec 2026, Morlitanan on Discord: "the beast training window is broken ... i also cant see how many training points
  -- pet has") pfUI's own skin (the profession look off) made the list longer and left OctoWoW's search box and ticks on
  -- it: the list ends two rows sooner there, search and ticks under it
  function PO.Plain(k)
    local f, list, search = _G[k.frame], _G[k.list], _G[k.search]
    if not f or f.octoProf or not list or not list.backdrop or not search then return end
    local mats, skill = _G[k.mats], _G[k.skill]
    if not f.octoPlain then
      f.octoPlain = true
      _G[k.displayed] = 21
      list:SetHeight(338)
      for i = 22, 30 do if _G[k.row .. i] then _G[k.row .. i]:Hide() end end
      Place(search, "TOPLEFT", list, "BOTTOMLEFT", -4, -9)
      search:SetHeight(18)
      if mats then mats:SetScale(.8) Place(mats, "TOPLEFT", list, "BOTTOMLEFT", 124 / .8, -8 / .8) end
      if skill then skill:SetScale(.8) Place(skill, "TOPLEFT", list, "BOTTOMLEFT", 232 / .8, -8 / .8) end
      local lvl = f:GetFrameLevel() + 6
      for _, b in ipairs({ search, mats or search, skill or search }) do b:SetFrameLevel(lvl) end
      if f:IsShown() and _G[k.update] then pcall(_G[k.update]) end
    end
    -- (Beast Training has no ticks: the box takes the whole width)
    local w = mats and mats:IsShown() and 118 or 328
    if search.octoWide ~= w then search.octoWide = w search:SetWidth(w) end
  end

  -- the pet's training points, left of Train. The game's own words lie under the window's panels, and only come when the
  -- game finds which spell opened the window; ours ask the pet
  function PO.Points()
    local f, create, list = _G.CraftFrame, _G.CraftCreateButton, _G.CraftListScrollFrame
    if not f or not create or not (f.octoProf or list and list.backdrop) then return end
    local _, class = UnitClass("player")
    local total, spent
    if class == "HUNTER" and GetPetTrainingPoints and not (GetCraftDisplaySkillLine and GetCraftDisplaySkillLine()) then
      total, spent = GetPetTrainingPoints()
    end
    local p = f.octoPoints
    if not total or not UnitExists("pet") then
      if p then p:Hide() end
      return
    end
    if not p then
      p = CreateFrame("Frame", nil, f)
      f.octoPoints = p
      p:SetWidth(170)
      p:SetHeight(20)
      p:SetPoint("RIGHT", create, "LEFT", -10, 0)
      p.text = p:CreateFontString(nil, "OVERLAY")
      p.text:SetFont(pfUI.font_default, tonumber(C.global.font_size) or 12, "OUTLINE")
      p.text:SetPoint("RIGHT", p, "RIGHT", 0, 0)
      p.text:SetJustifyH("RIGHT")
    end
    p:SetFrameLevel(create:GetFrameLevel())
    p.text:SetText("|cffffd100" .. (_G.TRAINING_POINTS or "Training Points:") .. "|r " .. (total - (spent or 0)))
    for _, n in ipairs({ "CraftFramePointsText", "CraftFramePointsLabel" }) do if _G[n] then _G[n]:Hide() end end
    p:Show()
  end

  for _, k in pairs(PO.KINDS) do
    local kind = k
    local function Hook()
      local f = _G[kind.frame]
      if not f or f.octoHook or not HookScript then return end
      f.octoHook = true
      HookScript(f, "OnShow", function()
        PO.Setup(kind)
        PO.Size(kind)
        if pfUI.profart and pfUI.profart.Paint then pfUI.profart.Paint(kind) end
        PO.Paint(kind)
        PO.Plain(kind)
        if kind.frame == "CraftFrame" then PO.Points() end
      end)
      if hooksecurefunc and _G[kind.update] then
        hooksecurefunc(kind.update, PO.Guard("plain", function()
          if f.octoPlain then PO.Plain(kind) end
          if kind.frame == "CraftFrame" then PO.Points() end
        end))
      end
      if hooksecurefunc and kind.frame == "CraftFrame" and _G.Craft_UpdateTrainingPoints then
        hooksecurefunc("Craft_UpdateTrainingPoints", function() PO.Points() end)
      end
    end
    if HookAddonOrVariable then HookAddonOrVariable(kind.addon, Hook) else Hook() end
  end
end)
