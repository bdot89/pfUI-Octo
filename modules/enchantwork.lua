if UpsiUI_Skip then return end pfUI:RegisterModule("enchantwork", "vanilla", function ()
  -- pfUI Octo :: enchant requests (18 Dec 2026; Bread on Discord: "are there any known addons that search world chat for
  -- LF Enchanter and compare the request to your known recipes?"; user: "Build it").
  -- Reads the chat you get anyway. A line that asks for an enchant is held against the recipes this character knows
  -- (pfUI_cache.profknown, learnt whenever the Enchanting window is open) and a small box shows who wants what, with a
  -- Whisper button that TYPES the whisper for you. Nothing is ever sent by itself.
  -- Off as it comes (C.enchwork.enable); the page is in enchantwork-options.lua.
  local E = { list = {}, quiet = {}, heard = {} }
  pfUI.enchantwork = E

  local function S() return C.enchwork end
  local function On(k) return C.enchwork[k] == "1" end
  local function Num(k, d) return tonumber(C.enchwork[k]) or d end
  E.On = function() return On("enable") end

  -- ---------------------------------------------------------------- what this character knows

  local function Who() return (UnitName("player") or "?") .. "-" .. (GetRealmName and GetRealmName() or "?") end
  -- (the same table the Missing recipes button fills)
  function E.Known()
    local all = pfUI_cache.profknown
    local me = all and all[Who()]
    return me and me["Enchanting"]
  end
  function E.CountKnown()
    local n = 0
    for _ in pairs(E.Known() or {}) do n = n + 1 end
    return n
  end
  function E.Learn()
    if not GetCraftDisplaySkillLine or GetCraftDisplaySkillLine() ~= "Enchanting" then return end
    pfUI_cache.profknown = pfUI_cache.profknown or {}
    local me = pfUI_cache.profknown[Who()] or {}
    pfUI_cache.profknown[Who()] = me
    me["Enchanting"] = me["Enchanting"] or {}
    for i = 1, (GetNumCrafts and GetNumCrafts() or 0) do
      local n, _, kind = GetCraftInfo(i)
      if n and kind ~= "header" then me["Enchanting"][n] = 1 end
    end
  end

  -- ---------------------------------------------------------------- words

  -- what people type -> the word the recipes use
  local WORD = {
    agi = "agility", agil = "agility", str = "strength", stren = "strength", stam = "stamina", sta = "stamina",
    int = "intellect", intel = "intellect", intelligence = "intellect", spi = "spirit", spir = "spirit", hp = "health",
    stat = "stats", res = "resistance", resist = "resistance", resistances = "resistance", dmg = "damage", def = "defense",
    defence = "defense", heal = "healing", crus = "crusader", lifesteal = "lifestealing", deflect = "deflection",
    demonslayer = "demonslaying", beastslaying = "beastslayer", vamp = "vampirism", vampiric = "vampirism",
    sp = "spellpower", spellpower = "spellpower", spelldmg = "spellpower", spelldamage = "spellpower", mp5 = "manaregen",
    pen = "penetration", herb = "herbalism", herbs = "herbalism", regen = "regeneration",
  }
  -- two words that make one (after WORD)
  local PAIR = {
    ["spell power"] = "spellpower", ["spell damage"] = "spellpower", ["healing power"] = "healing",
    ["life stealing"] = "lifestealing", ["life lifestealing"] = "lifestealing", ["mana regeneration"] = "manaregen",
    ["life steal"] = "lifestealing", ["demon slaying"] = "demonslaying", ["fiery weapon"] = "fiery weapon",
    ["two hand"] = "twohand", ["two handed"] = "twohand", ["two hander"] = "twohand",
    ["2 hand"] = "twohand", ["2 handed"] = "twohand", ["2 hander"] = "twohand", ["2 h"] = "twohand",
    ["looking for"] = "lf",
  }
  for _, s in ipairs({ "fire", "frost", "shadow", "nature", "holy", "arcane" }) do
    PAIR[s .. " power"], PAIR[s .. " damage"] = s .. "power", s .. "power"
  end
  local SLOT = {
    weapon = "Weapon", weapons = "Weapon", weap = "Weapon", wep = "Weapon", sword = "Weapon", dagger = "Weapon", daggers = "Weapon",
    mace = "Weapon", axe = "Weapon", onehand = "Weapon",
    twohand = "2H Weapon", staff = "2H Weapon", polearm = "2H Weapon",
    chest = "Chest", robe = "Chest", bracer = "Bracer", bracers = "Bracer", wrist = "Bracer", wrists = "Bracer",
    boots = "Boots", boot = "Boots", feet = "Boots", gloves = "Gloves", glove = "Gloves", hands = "Gloves",
    cloak = "Cloak", cape = "Cloak", shield = "Shield",
  }
  local GRADE = { minor = 1, lesser = 1, greater = 1, superior = 1, major = 1, mighty = 1, advanced = 1 }

  local function Set(list)
    local t = {}
    for _, w in ipairs(list) do t[w] = true end
    return t
  end
  local WANT = Set({ "lf", "wtb", "need", "needing", "any", "anyone", "someone", "anybody", "iso", "wanted", "want", "seeking", "buying" })
  local CRAFT = Set({ "enchanter", "enchanters", "enchant", "enchants", "ench", "enchantment", "enchantments", "chanter", "chanters" })
  -- offers, recipe sales, groups and guilds
  local NOT = Set({ "wts", "lfw", "selling", "offering", "lfm", "lfg", "formula", "formulas", "recipe", "recipes", "recruiting",
    "recruitment", "recruit", "recruits", "scarlet", "argent", "customers", "clients" })
  local NOTPAIR = { "i can ", "lf work ", "lf job ", "your mats ", "free enchants ", "my enchants ", "doing enchants " }

  -- a text as a list of plain words
  function E.Words(s)
    s = string.lower(s)
    s = string.gsub(s, "'", "")
    s = string.gsub(s, "[^%w]+", " ")
    s = " " .. s .. " "
    s = string.gsub(s, " 2h ", " twohand ")
    s = string.gsub(s, " 2hander ", " twohand ")
    s = string.gsub(s, " 2handed ", " twohand ")
    s = string.gsub(s, " 1h ", " onehand ")
    -- ("30sp", "15agi")
    s = string.gsub(s, " (%d+)(%a%a+)", " %1 %2")
    local raw, out = {}, {}
    for w in string.gfind(s, "%S+") do table.insert(raw, WORD[w] or w) end
    local i = 1
    while raw[i] do
      local two = raw[i + 1] and PAIR[raw[i] .. " " .. raw[i + 1]]
      if two then
        for w in string.gfind(two, "%S+") do table.insert(out, w) end
        i = i + 2
      else
        table.insert(out, raw[i])
        i = i + 1
      end
    end
    return out
  end

  -- every enchant: { name, slot, grade, words = { effect words }, rank = where it turns yellow }
  function E.Recipes()
    if E.recipes then return E.recipes end
    local raw = pfUI.recipeData and pfUI.recipeData["Enchanting"]
    if not raw then return {} end
    local list, by = {}, {}
    for line in string.gfind(raw, "[^\n]+") do
      local _, _, name, slot, eff, yellow = string.find(line, "^(Enchant (.-) %- (.-))%^%d+%^(%d+)%^")
      if name then
        local r = { name = name, slot = slot, rank = tonumber(yellow) or 0, words = {} }
        for _, w in ipairs(E.Words(eff)) do
          if GRADE[w] and not r.grade then r.grade = w
          elseif w ~= "weapon" and w ~= "skill" then table.insert(r.words, w) end
        end
        r.key = table.concat(r.words, " ")
        if table.getn(r.words) > 0 then
          table.insert(list, r)
          by[name] = r
        end
      end
    end
    E.recipes, E.byName = list, by
    return list
  end

  local function Has(words, list)
    for _, w in ipairs(list) do if not words[w] then return end end
    return true
  end
  local function Bag(list)
    local t = {}
    for _, w in ipairs(list) do t[w] = true end
    return t
  end
  local function SlotIn(words)
    local found
    for w in pairs(words) do
      local s = SLOT[w]
      if s and s ~= found then
        -- ("2h weapon", "two hand sword" = a two-hander)
        if found and not ((s == "Weapon" and found == "2H Weapon") or (s == "2H Weapon" and found == "Weapon")) then return nil, true end
        if found ~= "2H Weapon" then found = s end
      end
    end
    return found
  end

  -- the recipes one piece of the line means: groups of { slot, key, list }
  local function Match(words, slot, into)
    local hits = {}
    for _, r in ipairs(E.Recipes()) do
      if Has(words, r.words) then table.insert(hits, r) end
    end
    -- ("fire resistance" is not also "resistance")
    local keep = {}
    for _, r in ipairs(hits) do
      local inside
      for _, o in ipairs(hits) do
        if table.getn(o.words) > table.getn(r.words) and Has(Bag(o.words), r.words) then inside = true end
      end
      if not inside then table.insert(keep, r) end
    end
    if slot then
      local function In(sl)
        local t = {}
        for _, r in ipairs(keep) do if r.slot == sl then table.insert(t, r) end end
        return t
      end
      -- (a two-hander also takes the plain weapon enchants; and "impact on my sword" can only be a 2H one)
      local at = {}
      for _, r in ipairs(In(slot)) do table.insert(at, r) end
      local other = slot == "2H Weapon" and "Weapon" or slot == "Weapon" and "2H Weapon"
      if other then
        local have = {}
        for _, r in ipairs(at) do have[r.key] = true end
        for _, r in ipairs(In(other)) do if not have[r.key] then table.insert(at, r) end end
      end
      keep = at
    end
    local graded
    for _, r in ipairs(keep) do if r.grade and words[r.grade] then graded = true end end
    for _, r in ipairs(keep) do
      if not graded or (r.grade and words[r.grade]) then
        local id = r.slot .. ":" .. r.key
        if not into[id] then
          into[id] = { slot = r.slot, key = r.key, list = {}, unsure = not slot }
          table.insert(into, into[id])
        end
        table.insert(into[id].list, r)
      end
    end
  end

  -- a chat line -> nil (no request), or { can = { names }, cannot = { names }, general = true when it names no enchant }
  function E.Parse(msg)
    if not msg or msg == "" then return end
    -- (cheap first look: most lines end here)
    local low = string.lower(msg)
    if not (string.find(low, "ench", 1, true) or string.find(low, "chanter", 1, true) or string.find(low, "crus", 1, true)
        or string.find(low, "life", 1, true) or string.find(low, "mats", 1, true)) then return end

    -- links: an enchant's name counts as asked for, an item's name is only where it goes
    local exact, formula = {}, nil
    local text = string.gsub(msg, "|H(%a+):[^|]*|h%[?(.-)%]?|h", function(kind, name)
      if string.find(name, "^Formula") then formula = true end
      if kind == "enchant" or string.find(name, "^Enchant ") then
        table.insert(exact, name)
        return " enchant "
      end
      return " "
    end)
    if formula then return end
    text = string.gsub(text, "|c%x%x%x%x%x%x%x%x", " ")
    text = string.gsub(text, "|r", " ")

    local list = E.Words(text)
    local all = Bag(list)
    for w in pairs(all) do
      if NOT[w] or string.find(w, "^lf%d+m$") then return end
    end
    local line = " " .. table.concat(list, " ") .. " "
    for _, p in ipairs(NOTPAIR) do if string.find(line, " " .. p, 1, true) then return end end

    local want, craft, wantAt
    for i, w in ipairs(list) do
      if WANT[w] then want = true wantAt = wantAt or i end
      if CRAFT[w] then craft = true end
    end
    -- ("enchanter in IF?")
    if not want and string.find(msg, "?", 1, true) and (all.enchanter or all.enchanters or all.chanter) then want = true end
    if not want then return end
    local mats = all.mats or all.materials
    if not craft then
      -- (no word for enchanting: only "WTB Crusader" right after the asking, or a slot and an effect with "have mats")
      local near
      for i = wantAt or 1, (wantAt or 1) + 4 do if list[i] == "crusader" or list[i] == "lifestealing" then near = true end end
      if not near and not (mats and SlotIn(all)) then return end
    end

    E.Recipes()
    local groups = {}
    for _, n in ipairs(exact) do
      local r = E.byName and E.byName[n]
      if r then table.insert(groups, { slot = r.slot, key = r.key, list = { r } }) end
    end
    -- piece by piece: "greater stats to chest, agi gloves and crusader"
    local lineSlot, mixed = SlotIn(all)
    local cut = string.gsub(text, "[,;/&%+]", "\n")
    cut = string.gsub(cut, "%s[Aa][Nn][Dd]%s", "\n")
    cut = string.gsub(cut, "%s[Oo][Rr]%s", "\n")
    for part in string.gfind(cut, "[^\n]+") do
      local words = Bag(E.Words(part))
      local slot = SlotIn(words)
      if not slot and not mixed then slot = lineSlot end
      Match(words, slot, groups)
    end

    if table.getn(groups) == 0 then
      if not craft then return end
      -- ("WTB enchanting mats")
      if mats and not (all.enchanter or all.enchanters or all.chanter or all.chanters)
          and (string.find(line, " enchant mats ", 1, true) or string.find(line, " ench mats ", 1, true)) then return end
      return { can = {}, cannot = {}, general = true }
    end

    -- the best one known of each
    local known = E.Known() or {}
    local out = { can = {}, cannot = {} }
    for _, g in ipairs(groups) do
      local best, top
      for _, r in ipairs(g.list) do
        if not top or r.rank > top.rank then top = r end
        if known[r.name] and (not best or r.rank > best.rank) then best = r end
      end
      if best then
        table.insert(out.can, best.name)
        if g.unsure then out.unsure = true end
      elseif top then table.insert(out.cannot, top.name) end
    end
    return out
  end

  -- "Enchant Boots - Agility" -> "Boots - Agility"
  function E.Short(n) return (string.gsub(n or "", "^Enchant ", "")) end
  function E.Names(list, max)
    local t = {}
    for i, n in ipairs(list) do
      if i > (max or 3) then table.insert(t, "+" .. (table.getn(list) - i + 1)) break end
      table.insert(t, E.Short(n))
    end
    return table.concat(t, ", ")
  end

  -- ---------------------------------------------------------------- the requests

  local AGAIN = 300 -- the same player makes no second sound for this long
  function E.Hear(msg, who, sample)
    if not who or who == "" or (who == UnitName("player") and not sample) then return end
    local t = GetTime()
    if E.quiet[who] and E.quiet[who] > t then return end
    local r = E.Parse(msg)
    if not r then return end
    if r.general then
      if not On("general") then return end
    elseif table.getn(r.can) == 0 then return end
    if E.CountKnown() == 0 and not sample then return end

    for i, e in ipairs(E.list) do if e.who == who then table.remove(E.list, i) break end end
    r.who, r.msg, r.at, r.sample = who, msg, t, sample
    table.insert(E.list, 1, r)
    while table.getn(E.list) > 4 do table.remove(E.list) end

    local loud = sample or not E.heard[who] or t - E.heard[who] > AGAIN
    if loud then
      E.heard[who] = t
      if not (On("nocombat") and UnitAffectingCombat("player")) then E.Sound() end
      if On("chat") and not sample then
        DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r enchant request: |Hplayer:" .. who .. "|h[" .. who .. "]|h "
          .. (r.general and "wants an enchanter" or E.Names(r.can)))
      end
    end
    E.Draw()
    return r
  end
  function E.Sound()
    local s = S().sound
    if s == "whisper" then PlaySound("TellMessage")
    elseif s == "raidwarning" then PlaySound("RaidWarning")
    elseif s == "ping" then PlaySoundFile("Sound\\Interface\\MapPing.wav") end
  end

  function E.Text(r)
    if r.general or table.getn(r.can) == 0 then return S().textgeneral or "" end
    local names = E.Names(r.can, 3)
    return (string.gsub(S().text or "", "%[enchant%]", function() return names end))
  end
  -- types the whisper into the chat box; you read it and press Enter
  function E.Whisper(r)
    if not r then return end
    if ChatFrame_OpenChat then ChatFrame_OpenChat("/w " .. r.who .. " " .. E.Text(r)) end
    r.done = true
    E.Draw()
  end
  function E.Dismiss(r)
    for i, e in ipairs(E.list) do
      if e == r then
        table.remove(E.list, i)
        if not r.sample then E.quiet[r.who] = GetTime() + 600 end
        break
      end
    end
    E.Draw()
  end

  -- ---------------------------------------------------------------- the box

  local ROWH = 36
  local function Text(parent, size)
    local fs = parent:CreateFontString(nil, "OVERLAY")
    fs:SetFont(pfUI.font_default, size or C.global.font_size, "OUTLINE")
    fs:SetJustifyH("LEFT")
    return fs
  end
  local function Make()
    if E.frame then return E.frame end
    local W = pfUI.octoui and pfUI.octoui.W
    local f = CreateFrame("Frame", "pfEnchantRequests", UIParent)
    f:SetFrameStrata("MEDIUM")
    f:SetWidth(Num("width", 300))
    f:SetHeight(ROWH + 24)
    f:SetPoint("TOP", UIParent, "TOP", 0, -190)
    CreateBackdrop(f, nil, true)
    f.head = Text(f)
    f.head:SetPoint("TOPLEFT", f, "TOPLEFT", 6, -5)
    f.head:SetTextColor(1, .82, .3)
    f.head:SetText("Enchant requests")
    f.rows = {}
    for i = 1, 4 do
      local r = CreateFrame("Frame", nil, f)
      r:SetHeight(ROWH)
      r:SetPoint("TOPLEFT", f, "TOPLEFT", 6, -20 - (i - 1) * ROWH)
      r:SetPoint("RIGHT", f, "RIGHT", -6, 0)
      r:EnableMouse(true)
      r.x = W.Button(r, "x", 18, 18)
      r.x:SetPoint("RIGHT", r, "RIGHT", 0, 0)
      r.x:SetScript("OnClick", function() E.Dismiss(r.e) end)
      W.Tip(r.x, "Not this one", "Takes the request off the list. This player stays quiet for 10 minutes.")
      r.go = W.Button(r, "Whisper", 64, 18)
      r.go:SetPoint("RIGHT", r.x, "LEFT", -4, 0)
      r.go:SetScript("OnClick", function() E.Whisper(r.e) end)
      W.Tip(r.go, "Whisper", "Types the whisper for you. Read it, change it if you like, and press Enter to send it.")
      r.who = Text(r)
      r.who:SetPoint("TOPLEFT", r, "TOPLEFT", 0, -4)
      r.who:SetPoint("RIGHT", r.go, "LEFT", -6, 0)
      r.what = Text(r)
      r.what:SetPoint("TOPLEFT", r, "TOPLEFT", 0, -19)
      r.what:SetPoint("RIGHT", r.go, "LEFT", -6, 0)
      r.who:SetHeight(14)
      r.what:SetHeight(14)
      r:SetScript("OnEnter", function()
        local e = r.e
        if not e then return end
        GameTooltip:SetOwner(this, "ANCHOR_TOPLEFT")
        GameTooltip:SetText(e.who, 1, .82, .3)
        GameTooltip:AddLine(e.msg, 1, 1, 1, 1)
        for _, n in ipairs(e.can) do GameTooltip:AddLine("You know: " .. E.Short(n), .4, 1, .4) end
        for _, n in ipairs(e.cannot) do GameTooltip:AddLine("Not known: " .. E.Short(n), 1, .4, .4) end
        if e.unsure then GameTooltip:AddLine("The slot was not named: check it before you whisper.", .7, .7, .7, 1) end
        GameTooltip:Show()
      end)
      r:SetScript("OnLeave", function() GameTooltip:Hide() end)
      r:Hide()
      f.rows[i] = r
    end
    f:Hide()
    UpdateMovable(f)
    f:SetScript("OnUpdate", function()
      if GetTime() < (this.tick or 0) then return end
      this.tick = GetTime() + 1
      E.Draw()
    end)
    E.frame = f
    return f
  end
  local function Age(s)
    if s < 60 then return math.floor(s) .. " s" end
    return math.floor(s / 60) .. " min"
  end
  function E.Draw()
    local t, keep = GetTime(), Num("keep", 3) * 60
    for i = table.getn(E.list), 1, -1 do
      if t - E.list[i].at > keep then table.remove(E.list, i) end
    end
    local n = table.getn(E.list)
    if n == 0 or not (On("enable") or E.list[1].sample) or (On("nocombat") and UnitAffectingCombat("player")) then
      if E.frame then E.frame:Hide() end
      return
    end
    local f = Make()
    f:SetWidth(Num("width", 300))
    f:SetHeight(24 + n * ROWH)
    for i = 1, 4 do
      local r, e = f.rows[i], E.list[i]
      r.e = e
      if e then
        r.who:SetText(e.who .. "  |cff999999" .. Age(t - e.at) .. "|r")
        if e.general then
          r.what:SetText("Did not say which enchant")
          r.what:SetTextColor(1, .82, .3)
        else
          r.what:SetText(E.Names(e.can) .. (e.unsure and " ?" or ""))
          r.what:SetTextColor(.4, 1, .4)
        end
        r:SetAlpha(e.done and .55 or 1)
        r:Show()
      else
        r:Hide()
      end
    end
    f:Show()
  end
  function E.Sample()
    E.Hear("LF enchanter, crusader on my sword, have mats", "Bread", true)
    -- (shown even when you do not know that one)
    if not (E.list[1] and E.list[1].sample) then
      table.insert(E.list, 1, { who = "Bread", msg = "LF enchanter, crusader on my sword, have mats", at = GetTime(), sample = true,
        can = { "Enchant Weapon - Crusader" }, cannot = {} })
      while table.getn(E.list) > 4 do table.remove(E.list) end
      E.Sound()
      E.Draw()
    end
  end

  -- ---------------------------------------------------------------- events

  local ev = CreateFrame("Frame")
  E.events = ev
  ev:RegisterEvent("CRAFT_SHOW")
  ev:RegisterEvent("CRAFT_UPDATE")
  local HEAR = { "CHAT_MSG_CHANNEL", "CHAT_MSG_SAY", "CHAT_MSG_YELL", "CHAT_MSG_GUILD", "PLAYER_REGEN_ENABLED", "PLAYER_REGEN_DISABLED" }
  -- off = no chat event is even listened to
  function E.Apply()
    for _, e in ipairs(HEAR) do
      if On("enable") and (On("near") or (e ~= "CHAT_MSG_SAY" and e ~= "CHAT_MSG_YELL" and e ~= "CHAT_MSG_GUILD")) then
        ev:RegisterEvent(e)
      else ev:UnregisterEvent(e) end
    end
    -- (made now so Move Frames knows it)
    if On("enable") then Make() else E.list = {} end
    E.Draw()
  end
  ev:SetScript("OnEvent", function()
    if event == "CRAFT_SHOW" or event == "CRAFT_UPDATE" then E.Learn()
    elseif event == "PLAYER_REGEN_ENABLED" or event == "PLAYER_REGEN_DISABLED" then E.Draw()
    else E.Hear(arg1, arg2) end
  end)
  E.Apply()
end)
