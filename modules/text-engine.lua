if UpsiUI_Skip then return end -- pfUI Octo :: text (10 Dec 2026, user: "I want text options ... change all the text where we want to in all our
-- frames, easy to do ... all at once or just one at a time, 3d fonts normal fonts").
--
-- About 100 files set their own fonts. Instead of a setting in each, this file knows every PLACE of the UI (the
-- player frame, nameplates, action bars, chat...) and puts your font, style and size over whatever the module asked
-- for. How: each text gets its own SetFont (the text's, not the game's) that remembers what the module wanted and
-- then puts yours on; GetFont still answers with what the module wanted, so "read it, make it 2 bigger" code never
-- adds up. Taking a choice back puts the module's own font on again at once.
--
-- C.text[<place>] = font ("" = as Everything / "own" = pfUI's own), style (the same), size (added, -6..10),
-- shade (the 3D colour, "" = as Everything). C.text.all = Everything. Nothing set = nothing runs.
pfUI:RegisterModule("text-engine", "vanilla:tbc", function ()
  local E = {}
  pfUI.text = E

  -- key, label, what it is, name patterns of its frames (nearest named frame up from the text wins)
  E.PLACES = {
    { "player",     "Player",            "unit",  { "^pfPlayer$" } },
    { "target",     "Target",            "unit",  { "^pfTarget$" } },
    { "others",     "Target's target, focus and pet", "unit", { "^pfTargetTarget", "^pfFocus", "^pfPet" } },
    { "party",      "Party",             "unit",  { "^pfParty" } },
    { "raid",       "Raid",              "unit",  { "^pfRaid%d", "^pfRaidCluster" } },
    { "cast",       "Cast bars",         "unit",  { "Castbar$", "^pfCastBar", "^pfSpellQueue" } },
    { "nameplates", "Nameplates",        "unit",  { "^pfNamePlate" } },
    { "bars",       "Action bars",       "fight", { "^pfActionBar", "^pfKeyMap" } },
    { "cdm",        "CoolDownManager",   "fight", { "^pfCDM" } },
    { "cooldowns",  "Cooldown numbers",  "fight", { "^pfCooldownFrame" } },
    { "buffs",      "Buffs and debuffs", "fight", { "^pfBuff", "^pfDebuff", "^pfWepBuff", "^pfGlobalBuff", "^pfConsBuff", "^pfWorldBuffs" } },
    { "trackers",   "Timers and trackers", "fight", { "^pfRinse", "^pfDot", "^pfOctoTotem", "^pfTotem", "^pfCombo", "^pfSwing",
      "^pfRange", "^pfTargetRange", "^pfBulwark", "^pfConsumes", "^pfHunter", "^pfGCD", "^pfGcd", "^pfOctoProcs", "^pfFlight",
      "^pfMirror", "^pfDruidMana", "^pfReagent", "^pfOctoRankTimer", "^pfUICombat" } },
    { "meters",     "Meters and threat", "fight", { "^pfMeter", "^pfThreat" } },
    { "combat",     "Combat text",       "fight", { "^pfCombatText" } },
    { "chat",       "Chat",              "rest",  { "^ChatFrame%d", "^pfChat", "^pfWhisper", "^pfRaidChat", "^pfAdverts" } },
    { "panels",     "Panels and XP bar", "rest",  { "^pfPanel", "^pfExperience", "^pfReputation", "^pfXP" } },
    { "minimap",    "Minimap",           "rest",  { "^pfMinimap", "^pfFarm", "^pfGather", "^Minimap" } },
    { "tooltip",    "Tooltip",           "rest",  { "^GameTooltip", "^ItemRefTooltip", "^ShoppingTooltip", "^pfGameTooltip", "^pfTooltip" } },
    { "bags",       "Bags and loot",     "rest",  { "^pfBag", "^pfBank", "^pfUIBag", "^pfLoot", "^pfAutoLoot" } },
    { "windows",    "UpsiUI's other parts", "rest", { "^pf" } },
    { "game",       "The game's own windows", "rest", {} },
  }
  -- never touched: the options themselves, layout mode, the colour picker, games
  local NEVER = { "^pfConfig", "^pfUnlock", "^pfOctoSide", "^pfOctoColor", "^pfOctoArcade", "^pfOctoArt", "^pfFirstRun",
    "^pfMoversPick", "^pfShare", "^pfDemo", "^pfOctoPerf", "^pfAFKCam", "^pfOctoUpdate", "^pfQuestion", "^pfOctoText", "^pfDrag", "^pfLayout" }
  -- the game's windows take their fonts from these: changed once, they all follow
  E.GAMEFONTS = { "SystemFont", "GameFontNormal", "GameFontBlack", "GameFontNormalSmall", "GameFontNormalLarge", "GameFontNormalHuge",
    "GameFontHighlight", "GameFontHighlightSmall", "GameFontHighlightLarge", "GameFontDisable", "GameFontDisableSmall", "GameFontGreen",
    "GameFontRed", "NumberFontNormal", "NumberFontNormalSmall", "NumberFontNormalLarge", "NumberFontNormalHuge", "QuestTitleFont",
    "QuestFont", "QuestFontHighlight", "ItemTextFontNormal", "MailTextFontNormal", "SubSpellFont", "DialogButtonNormalText",
    "ZoneTextFont", "SubZoneTextFont", "InvoiceTextFontNormal", "InvoiceTextFontSmall", "TextStatusBarTextSmall" }
  -- dark letters on the game's parchment (quests, gossip, books, mail): they take your font and size, never an outline or a
  -- 3D side - black on black made them blots (22 Dec 2026, Anasterian)
  E.PAPER = {}
  for _, n in ipairs({ "GameFontBlack", "QuestTitleFont", "QuestFont", "QuestFontHighlight", "ItemTextFontNormal", "MailTextFontNormal",
    "SubSpellFont", "InvoiceTextFontNormal", "InvoiceTextFontSmall" }) do E.PAPER[n] = true end
  E.TIPFONTS = { "GameTooltipText", "GameTooltipTextSmall", "GameTooltipHeaderText" }

  E.BYKEY, E.KEYS = {}, {}
  for _, p in ipairs(E.PLACES) do
    E.BYKEY[p[1]] = p
    table.insert(E.KEYS, p[1])
  end

  -- depth / rel: how far the shadow falls in screen pixels (the larger of the two; rel = part of the letters' height).
  -- The game draws a text's shadow with its outline, so an outline with a solid shadow a few pixels down and right
  -- reads as letters with a side to them.
  E.STYLES = {
    { key = "plain",   label = "Plain",          flags = "",             depth = 0, tip = "Only the letters." },
    { key = "shadow",  label = "Shadow",         flags = "",             depth = 1, tip = "A one pixel shadow." },
    { key = "outline", label = "Outline",        flags = "OUTLINE",      depth = 0, tip = "A thin black edge. Easy to read on anything." },
    { key = "thick",   label = "Thick outline",  flags = "THICKOUTLINE", depth = 0, tip = "A wide black edge." },
    { key = "raised",  label = "Raised",         flags = "",             depth = 1, rel = .10, solid = true, tip = "Letters that stand a little off the screen, no outline." },
    { key = "3d",      label = "3D",             flags = "OUTLINE",      depth = 1, rel = .10, solid = true, tip = "An outline and a solid side: block letters." },
    { key = "3dbig",   label = "3D deep",        flags = "THICKOUTLINE", depth = 2, rel = .16, solid = true, tip = "Thick block letters with a deep side." },
    { key = "pixel",   label = "Pixel",          flags = "MONOCHROME",   depth = 1, tip = "Hard edges, no smoothing. Best with a pixel font such as Homespun or Hooge." },
  }
  E.STYLE = {}
  for _, s in ipairs(E.STYLES) do E.STYLE[s.key] = s end

  local function T_(place) return C.text and C.text[place] or {} end
  -- what a place ends up with: font path or nil, style table or nil, size added, shade r, g, b
  local made = {}
  function E.Get(place)
    local m = made[place]
    if m then return m end
    local a, p = T_("all"), place ~= "all" and T_(place) or {}
    local function Pick(k)
      local v = p[k]
      if v == nil or v == "" then v = a[k] end
      if v == "" or v == "own" then return nil end
      return v
    end
    m = { style = E.STYLE[Pick("style") or ""], size = (tonumber(a.size) or 0) + (tonumber(p.size) or 0) }
    if place ~= "all" and p.font == "own" then m.size = tonumber(p.size) or 0 end -- (a place on its own)
    local f = Pick("font")
    -- (a font file that is not there would leave the text as it was: asked once)
    local W = pfUI.octoui and pfUI.octoui.W
    if f and W and W.FontOK and not W.FontOK(f) then f = nil end
    m.font = f
    local shade = Pick("shade")
    if shade then m.r, m.g, m.b = GetStringColor(shade) end
    m.on = (m.font or m.style or m.size ~= 0) and true or false
    made[place] = m
    return m
  end
  function E.Forget() made = {} end
  function E.Active()
    for _, p in ipairs(E.PLACES) do if E.Get(p[1]).on then return true end end
    return false
  end

  -- ---------------------------------------------------------------- one text

  local mine = {} -- text -> place
  setmetatable(mine, { __mode = "k" })
  E.mine = mine

  local function Scale(o)
    local f = o
    if not f.GetEffectiveScale then f = o.GetParent and o:GetParent() end
    local s = f and f.GetEffectiveScale and f:GetEffectiveScale()
    return s and s > 0 and s or pfUI.api.UIScale()
  end
  -- puts a look on one text. base: font, size, flags as its module set them
  function E.Draw(o, m, font, size, flags, rawFont, rawOff, rawCol)
    local px = pfUI.api.ScreenPixel(Scale(o)) or 1
    local s = math.max(6, (tonumber(size) or 12) + m.size)
    s = math.max(1, math.floor(s / px + .5)) * px -- (letters are whole pixels: a size between two is blurred)
    rawFont(o, m.font or font, s, m.style and m.style.flags or flags or "")
    if m.style and rawOff then
      local st = m.style
      local d = st.depth
      if st.rel then d = math.max(d, math.floor(s / px * st.rel + .5)) end
      rawCol(o, m.r or 0, m.g or 0, m.b or 0, d == 0 and 0 or st.solid and 1 or .9)
      rawOff(o, d * px, -d * px)
    end
    return s
  end
  local function Look(o)
    local m = E.Get(mine[o] or "all")
    if not o.octoBase.paper or not m.style then return m end
    m.paper = m.paper or { font = m.font, size = m.size, on = (m.font or m.size ~= 0) and true or false }
    return m.paper
  end
  local function Style(o)
    local b = o.octoBase
    local m = Look(o)
    if m.on then
      local s = E.Draw(o, m, b.font, b.size, b.flags, b.SetFont, b.SetShadowOffset, b.SetShadowColor)
      if not m.style and b.styled and b.SetShadowOffset then
        b.SetShadowColor(o, b.sr, b.sg, b.sb, b.sa)
        b.SetShadowOffset(o, b.sx, b.sy)
      end
      b.styled = m.style and true or nil
      -- a box lower than its letters shows "..." instead of them
      if o.GetObjectType and o:GetObjectType() == "FontString" and s > b.size and o.GetHeight then
        local h = o:GetHeight()
        if h and h > 0 and h < s + 1 then
          b.height = b.height or h
          o:SetHeight(s + 2)
        end
      end
      b.on = true
    elseif b.on then
      b.on, b.styled = nil, nil
      b.SetFont(o, b.font, b.size, b.flags or "")
      if b.SetShadowOffset then
        b.SetShadowColor(o, b.sr, b.sg, b.sb, b.sa)
        b.SetShadowOffset(o, b.sx, b.sy)
      end
      if b.height then o:SetHeight(b.height) b.height = nil end
    end
  end
  E.Style = Style

  local function NewFont(self, font, size, flags)
    local b = self.octoBase
    if type(font) ~= "string" or not tonumber(size) then return b.SetFont(self, font, size, flags) end
    b.font, b.size, b.flags = font, tonumber(size), flags
    if Look(self).on then Style(self) return 1 end
    return b.SetFont(self, font, size, flags or "")
  end
  local function NewGet(self)
    local b = self.octoBase
    if b.on then return b.font, b.size, b.flags end
    return b.GetFont(self)
  end
  local function NewOff(self, x, y)
    local b = self.octoBase
    b.sx, b.sy = tonumber(x) or 0, tonumber(y) or 0
    if not b.styled then b.SetShadowOffset(self, b.sx, b.sy) end
  end
  local function NewCol(self, r, g, bl, a)
    local b = self.octoBase
    b.sr, b.sg, b.sb, b.sa = tonumber(r) or 0, tonumber(g) or 0, tonumber(bl) or 0, tonumber(a) or 1
    if not b.styled then b.SetShadowColor(self, b.sr, b.sg, b.sb, b.sa) end
  end

  function E.Tag(o, place, paper)
    if not o or mine[o] or not o.SetFont or not o.GetFont then return end
    local font, size, flags = o:GetFont()
    if type(font) ~= "string" or not size or size <= 0 then return end
    local b = { font = font, size = size, flags = flags, SetFont = o.SetFont, GetFont = o.GetFont, paper = paper }
    if o.SetShadowOffset and o.SetShadowColor and o.GetShadowOffset and o.GetShadowColor then
      local x, y = o:GetShadowOffset()
      local r, g, bl, a = o:GetShadowColor()
      b.sx, b.sy, b.sr, b.sg, b.sb, b.sa = x or 0, y or 0, r or 0, g or 0, bl or 0, a or 1
      b.SetShadowOffset, b.SetShadowColor = o.SetShadowOffset, o.SetShadowColor
      o.SetShadowOffset, o.SetShadowColor = NewOff, NewCol
    end
    o.octoBase = b
    o.SetFont, o.GetFont = NewFont, NewGet
    mine[o] = place
    Style(o)
  end

  -- ---------------------------------------------------------------- finding them

  local where = {} -- frame -> place, false = never
  setmetatable(where, { __mode = "k" })
  local counted = {} -- frame -> how many regions it had when last looked at
  setmetatable(counted, { __mode = "k" })
  function E.PlaceOf(name)
    for _, pat in ipairs(NEVER) do if string.find(name, pat) then return false end end
    for _, p in ipairs(E.PLACES) do
      for _, pat in ipairs(p[4]) do if string.find(name, pat) then return p[1] end end
    end
  end
  function E.Where(f)
    local w = where[f]
    if w ~= nil then return w end
    -- up the parents; "other parts" (any pf name) only when nothing above says better, "never" always wins
    local at, best, n = f, nil, 0
    while at and n < 20 do
      local known = where[at]
      if at ~= f and known ~= nil and (known == false or not best or best == "windows") then best = known break end
      local name = at.GetName and at:GetName()
      local p = type(name) == "string" and E.PlaceOf(name)
      if p == false and type(name) == "string" then best = false break end
      if p and (not best or (best == "windows" and p ~= "windows")) then best = p end
      at = at.GetParent and at:GetParent()
      n = n + 1
    end
    w = best or false
    where[f] = w
    return w
  end
  function E.Look(f)
    local w = E.Where(f)
    if not w then return end
    local kind = f.GetObjectType and f:GetObjectType()
    if kind == "ScrollingMessageFrame" or kind == "EditBox" or kind == "MessageFrame" then E.Tag(f, w) end
    local n = f.GetNumRegions and f:GetNumRegions() or 0
    if counted[f] == n then return end
    counted[f] = n
    -- (25 Dec 2026) a tooltip's lines follow GameTooltipText, which has the look already: once more would add the size twice
    if kind == "GameTooltip" then return end
    for _, r in ipairs({ f:GetRegions() }) do
      if r.GetObjectType and r:GetObjectType() == "FontString" then E.Tag(r, w) end
    end
  end

  local walk = CreateFrame("Frame")
  E.walk = walk
  walk:Hide()
  local PER = 120 -- frames looked at in one screen update
  walk:SetScript("OnUpdate", function()
    local now = GetTime()
    if now < (this.at or 0) then return end
    local f, n = this.f, 0
    if not f then f = EnumerateFrames() end
    while f and n < PER do
      E.Look(f)
      f = EnumerateFrames(f)
      n = n + 1
    end
    this.f = f
    -- done: again in a while, for frames made later (a window opened for the first time, a new raid member)
    if not f then this.at = now + 6 end
  end)
  function E.Pass()
    if type(EnumerateFrames) ~= "function" or not E.Active() then walk:Hide() return end
    for _, n in ipairs(E.GAMEFONTS) do if _G[n] then E.Tag(_G[n], "game", E.PAPER[n]) end end
    for _, n in ipairs(E.TIPFONTS) do if _G[n] then E.Tag(_G[n], "tooltip") end end
    walk.f, walk.at = nil, 0
    walk:Show()
  end

  -- a setting changed: what is tagged follows at once, the rest with the next pass
  function E.Apply()
    made = {}
    for o in pairs(mine) do Style(o) end
    E.Pass()
  end

  -- nameplates: new ones appear in the middle of a fight, so they are done as they are set up
  local P = pfUI.plates
  if P and P.Configure then
    local raw = P.Configure
    function P.Configure(plate, a, b, c)
      local r = raw(plate, a, b, c)
      if plate and E.Get("nameplates").on then
        local h, cb, o = plate.health, plate.castbar, plate.octo
        E.Tag(plate.name, "nameplates") E.Tag(plate.level, "nameplates") E.Tag(plate.guild, "nameplates")
        E.Tag(h and h.text, "nameplates")
        E.Tag(cb and cb.text, "nameplates") E.Tag(cb and cb.spell, "nameplates")
        E.Tag(o and o.cend and o.cend.text, "nameplates")
      end
      return r
    end
  end

  walk:RegisterEvent("PLAYER_ENTERING_WORLD")
  walk:SetScript("OnEvent", function() E.Pass() end)
end)
