pfUI:RegisterModule("octolazy-options", "vanilla", function ()
  -- pfUI Octo :: the OctoLazy section (16 Nov 2026, modules/octolazy.lua): five tabs - Loot rolls,
  -- Groups, Battlegrounds, NPCs & quests, Bags, chat & more. Its own module so the section and
  -- its on / off switch stay when OctoLazy is switched off (then nothing of it is loaded).
  local OU = pfUI.octoui
  local W = OU and OU.W
  local O = OU and OU.Options
  if not W or not O or not O.AddPage then return end
  local R = pfUI.rules
  local function LZ() return pfUI.octolazy end
  local function G() return C.octolazy end
  local SEC = "OctoLazy"
  local tryItem = ""

  local function Off(p)
    W.Note(p, "OctoLazy is switched off. Use the switch at the top right of the Loot rolls tab to turn it back on (takes a reload).", nil, true)
  end
  local function Aside(p)
    local lz = LZ()
    if not lz or not lz.aside then return false end
    W.Note(p, "|cffffcc00_LazyPig is also switched on: it keeps the work and OctoLazy stands aside.|r")
    W.Buttons(p, { { "Switch _LazyPig off", function()
      if DisableAddOn then DisableAddOn(lz.Other()) end
      pfUI.gui.settingChanged = true
      DEFAULT_CHAT_FRAME:AddMessage("|cff33ccffOctoLazy|r _LazyPig is switched off from the next reload. Its folder and settings stay.")
    end, 170, "Turns _LazyPig off (from the next reload) so OctoLazy does the work.", role = "off" } })
    return true
  end
  local function Head(p, title, about, switch)
    W.Heading(p, title, { on = switch and O.ModuleSwitch("octolazy", "OctoLazy") or nil, about = about })
    if not LZ() then Off(p) return false end
    Aside(p)
    return true
  end
  local function Chk(p, label, desc, key, after) return O.PfChk(p, label, desc, G, key, after) end
  local function Drop(p, label, desc, list, key, after)
    return W.Dropdown(p, label, desc, list, function() return G()[key] end, function(v) G()[key] = v if after then after(v) end end)
  end
  local function Secs(v) return v .. " s" end

  -- ================================================================ Loot rolls
  -- the "Matches" list: a plain choice that fills in the rule's text
  local KINDS = {
    { key = "", label = "Only the items in its box" },
    { key = 'Quality("uncommon")', label = "Green items" },
    { key = 'Quality("rare")', label = "Blue items" },
    { key = 'Quality("epic")', label = "Purple items" },
    { key = 'MaxQuality("common")', label = "Grey and white items" },
    { key = 'Equip() and Usable() and Upgrade() and MinQuality("uncommon")', label = "Upgrades I can use" },
    { key = 'Equip() and not Usable()', label = "Gear I cannot use" },
    { key = 'Known()', label = "Recipes I already know" },
    { key = 'Type("Recipe") and not Known()', label = "Recipes I do not know" },
    { key = 'BoP()', label = "Bind on pickup" },
    { key = 'BoE()', label = "Bind on equip" },
    { key = 'Type("Trade Goods", "Reagent")', label = "Trade goods" },
    { key = 'Quest()', label = "Quest items" },
    { key = "custom", label = "My own text rule (advanced)" },
  }
  local function KindOf(rule)
    rule = rule or ""
    for i = 1, table.getn(KINDS) do if KINDS[i].key == rule then return rule end end
    return "custom"
  end
  local QMAX = { { key = "2", label = "Green (uncommon)" }, { key = "3", label = "Blue (rare)" }, { key = "4", label = "Purple (epic)" }, { key = "5", label = "Everything" } }

  -- (16 Nov 2026, user with a screenshot of a card per rule: "this menu is abit overwhelming can we think of
  -- a better way to set it out") the rules are one table, a line each: on, the roll (click = the next one),
  -- name and place, move / delete. Clicking a name opens only that rule's details in the card under it.
  -- The settings and the test box are folded cards below.
  local CYCLE = { need = "greed", greed = "pass", pass = "ask", ask = "need" }
  local ROWH = 24
  local function RuleRow(p, idx, lz)
    local K = W.C
    local function r() return lz.Rules()[idx] end
    local row = W.Row(p, ROWH, 0, 2)
    local picked = tonumber(G().lzsel) == idx
    local bg = W.Fill(row, picked and K.accent or K.field, picked and .22 or (math.mod(idx, 2) == 0 and .55 or .3))
    bg:SetAllPoints(row)
    -- on / off
    local on = W.Button(row, "", 18, 18)
    on:SetPoint("LEFT", row, "LEFT", 4, 0)
    local tick = on:CreateTexture(nil, "OVERLAY")
    tick:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
    tick:SetWidth(20) tick:SetHeight(20)
    tick:SetPoint("CENTER", on, "CENTER", 0, 0)
    local function PaintOn()
      if r() and r().on == "1" then tick:Show() else tick:Hide() end
    end
    PaintOn()
    on:SetScript("OnClick", function() if r() then r().on = r().on == "1" and "0" or "1" PaintOn() end end)
    W.Tip(on, "Use this rule", "Ticked: this rule is asked. Not ticked: it is skipped.")
    -- the roll: click = the next one
    local roll = W.Button(row, "", 70, 18)
    roll:SetPoint("LEFT", on, "RIGHT", 8, 0)
    local function PaintRoll()
      local a = r() and r().act or "ask"
      roll:SetText((lz.ACTCOL[a] or "") .. (lz.ACTNAME[a] or a) .. "|r")
    end
    PaintRoll()
    roll:SetScript("OnClick", function()
      if not r() then return end
      r().act = CYCLE[r().act or "ask"] or "need"
      PaintRoll()
    end)
    W.Tip(roll, "Roll", "Click for the next: Need, Greed, Pass, Ask me (no roll).")
    -- name and place: click = edit it
    local name = CreateFrame("Button", nil, row)
    name:SetPoint("LEFT", roll, "RIGHT", 10, 0)
    name:SetPoint("RIGHT", row, "RIGHT", -142, 0)
    name:SetHeight(ROWH)
    local fs = W.Font(name:CreateFontString(nil, "OVERLAY"), 11, K.text[1], K.text[2], K.text[3])
    fs:SetPoint("LEFT", name, "LEFT", 0, 0)
    fs:SetPoint("RIGHT", name, "RIGHT", 0, 0)
    fs:SetJustifyH("LEFT")
    local rr = r()
    local zone = rr.zone and string.find(rr.zone, "%S") and rr.zone
    local where = zone or (rr.where and rr.where ~= "any" and lz.WHERELABEL and lz.WHERELABEL[rr.where]) or nil
    fs:SetText((rr.name or "Rule") .. (where and ("  |cff888888" .. where .. "|r") or ""))
    local hl = name:CreateTexture(nil, "HIGHLIGHT")
    hl:SetTexture("Interface\\Buttons\\WHITE8X8")
    hl:SetVertexColor(1, 1, 1, .06)
    hl:SetAllPoints(name)
    name:SetScript("OnClick", function()
      G().lzsel = (tonumber(G().lzsel) == idx) and "0" or tostring(idx)
      O:Rebuild("lzrolls")
    end)
    W.Tip(name, rr.name or "Rule", "Click to change its name, place, items and what it matches.")
    -- move up / down, delete
    local function Small(text, x, tip, fn)
      local b = W.Button(row, text, 26, 18)
      b:SetPoint("RIGHT", row, "RIGHT", x, 0)
      b:SetScript("OnClick", fn)
      W.Tip(b, tip)
      return b
    end
    Small("x", -4, "Delete this rule", function()
      lz.RemoveRule(idx)
      G().lzsel = "0"
      O:Rebuild("lzrolls")
    end)
    local dn = Small("", -34, "Move down (asked later)", function()
      lz.MoveRule(idx, 1)
      if tonumber(G().lzsel) == idx then G().lzsel = tostring(idx + 1) end
      O:Rebuild("lzrolls")
    end)
    local a1 = W.Arrow(dn, 9, "down") a1:SetPoint("CENTER", dn, "CENTER", 0, 0)
    local up = Small("", -64, "Move up (asked sooner)", function()
      lz.MoveRule(idx, -1)
      if tonumber(G().lzsel) == idx and idx > 1 then G().lzsel = tostring(idx - 1) end
      O:Rebuild("lzrolls")
    end)
    local a2 = W.Arrow(up, 9, "up") a2:SetPoint("CENTER", up, "CENTER", 0, 0)
    -- (29 Nov 2026, user: "a toggle ... next to each item that could hide it from the chat") its roll line in chat or not
    local say = W.Button(row, "", 44, 18)
    say:SetPoint("RIGHT", row, "RIGHT", -96, 0)
    local function PaintSay()
      say:SetText((r() and r().quiet == "1") and "|cff888888Quiet|r" or "|cff55ff55Chat|r")
    end
    PaintSay()
    say:SetScript("OnClick", function()
      if not r() then return end
      r().quiet = r().quiet == "1" and "0" or "1"
      PaintSay()
    end)
    W.Tip(say, "Chat line", "Chat: an \"OctoLazy Pass [item]\" line in chat when this rule rolls. Quiet: it rolls "
      .. "without one. Every roll line at once: Roll settings > \"A chat line for each roll\".")
    return row
  end

  local function EditRule(p, lz, idx)
    local function r() return lz.Rules()[idx] end
    local function Adv() return G().lzadvanced == "1" end
    W.Card(p, "Edit rule " .. idx .. ":  " .. (r().name or "Rule"), { icon = "Interface\\Icons\\INV_Misc_Note_02",
      tip = "What this one rule matches and where. Click its name in the table again to close this." })
    W.Edit(p, "Name", nil, function() return r() and r().name end, function(v) if r() then r().name = v O:Rebuild("lzrolls") end end, 260)
    W.Dropdown(p, "Roll", nil, lz.ACTS, function() return r() and r().act end, function(v) if r() then r().act = v O:Rebuild("lzrolls") end end)
    W.Dropdown(p, "Matches", "A kind of item, as well as the items in its box.", KINDS,
      function() return r() and KindOf(r().rule) end, function(v)
        if not r() then return end
        if v == "custom" then G().lzadvanced = "1" else r().rule = v end
        O:Rebuild("lzrolls")
      end)
    W.ItemBox(p, "Items in this rule", "These items always match this rule.", function()
      local t = r() and r().items
      return type(t) == "table" and t or {}
    end, function(v) if r() then r().items = v end end, function() O:Rebuild("lzrolls") end)
    W.Dropdown(p, "Where", "Only in these places; elsewhere the next rule is asked.", lz.WHERE,
      function() return r() and r().where or "any" end, function(v) if r() then r().where = v O:Rebuild("lzrolls") end end)
    W.Edit(p, "Only in", "Zones or dungeons this rule is for, split by commas (e.g. The Black Morass, Zul'Gurub). Empty: everywhere.",
      function() return r() and r().zone or "" end, function(v) if r() then r().zone = v or "" O:Rebuild("lzrolls") end end, 320)
    local zoneList = { { key = "", label = "Everywhere" } }
    for z = 1, table.getn(lz.ZONES) do table.insert(zoneList, { key = lz.ZONES[z], label = lz.ZONES[z] }) end
    W.Dropdown(p, "Add a dungeon", "Adds a dungeon or raid to \"Only in\" (Everywhere empties it).", zoneList, function() return "" end, function(v)
      if not r() then return end
      local cur = r().zone or ""
      if v == "" then r().zone = "" elseif not string.find(string.lower(cur), string.lower(v), 1, true) then
        r().zone = (string.find(cur, "%S") and (cur .. ", ") or "") .. v
      end
      O:Rebuild("lzrolls")
    end)
    W.Check(p, "Show the text rule (advanced)", "Text rules match whole kinds of items in your own words: Quality, Name, Type, Usable(), Upgrade()...",
      function() return Adv() end, function(v) G().lzadvanced = v and "1" or "0" O:Rebuild("lzrolls") end)
    if Adv() then
      W.Edit(p, "Text rule", "For example: Quality(\"rare\") and Usable() and not Name(\"Libram\"). Empty: only the items above.",
        function() return r() and r().rule end, function(v) if r() then r().rule = v end end, 460)
      W.Live(p, function()
        local text = r() and r().rule
        if not text or text == "" then return "No text rule: only the items above match." end
        local fn, err = R.Compile(text)
        if not fn then return "|cffff5555This rule has a mistake:|r " .. tostring(err) end
        return "|cff55ff55Rule reads fine|r"
      end)
      W.Note(p, "Checks: Name, NameIs, ID, Type, Subtype, Equip, Quality(\"poor\"...\"legendary\"), MinQuality, MaxQuality, "
        .. "Level(min, max), Tooltip, BoE(), BoP(), Soulbound(), Quest(), Usable(), Known(), Upgrade(), Owned(n), Zone(...), "
        .. "Instance(\"raid\", \"dungeon\", \"pvp\", \"world\"), InRaid(), InGroup(), Class(...), Value(min, max). Join them with and / or / not.")
    end
    W.Buttons(p, { { "Done", function() G().lzsel = "0" O:Rebuild("lzrolls") end, 90, "Close this rule's details." } })
  end

  local function Rolls(p)
    if not Head(p, "Loot rolls", "OctoLazy rolls for you by your rules: top to bottom, the first rule that matches an item decides "
      .. "Need, Greed, Pass or Ask me. An item no rule matches is left to you, as always. Switched off = _LazyPig's jobs are "
      .. "the game's again and nothing of OctoLazy is loaded.", true) then return end
    local lz = LZ()
    W.Live(p, function()
      local on = G().rolls == "1"
      local s = on and "|cff55ff55On: rolls by your rules.|r" or "|cffffcc00Rolls are left to you (Roll settings below).|r"
      s = s .. "   Rolled this session: |cffffffff" .. lz.stats.rolls .. "|r"
      local h = lz.history[1]
      if h then s = s .. "   Last: " .. (lz.ACTCOL[h.act] or "") .. (lz.ACTNAME[h.act] or "") .. "|r " .. (h.link or "") end
      return s
    end)

    local list = lz.Rules()
    local sel = tonumber(G().lzsel)
    if sel and not list[sel] then G().lzsel, sel = "0", nil end
    W.Card(p, "Your rules", { icon = "Interface\\Buttons\\UI-GroupLoot-Dice-Up",
      tip = "Asked from the top; the first that matches decides. Click a roll to change it, a name to edit the rule." })
    W.Note(p, "Asked from the top: the first rule that matches decides. |cffffffffClick a roll|r to change it, |cffffffffclick a name|r to edit that rule.")
    for i = 1, table.getn(list) do RuleRow(p, i, lz) end
    W.Buttons(p, {
      { "+ Need rule", function() lz.AddRule("need", "Need these") G().lzsel = "1" O:Rebuild("lzrolls") end, 110, "A new rule at the top: Need on the items you put in its box." },
      { "+ Greed rule", function() lz.AddRule("greed", "Greed these") G().lzsel = "1" O:Rebuild("lzrolls") end, 110, "A new rule at the top: Greed." },
      { "+ Pass rule", function() lz.AddRule("pass", "Pass these") G().lzsel = "1" O:Rebuild("lzrolls") end, 110, "A new rule at the top: Pass." },
      { "Starting rules", function() lz.ResetRules() G().lzsel = "0" O:Rebuild("lzrolls") end, 120,
        "Throws your rules away and puts the starting ones back (rep items of Zul'Gurub, The Black Morass, Naxxramas, Ahn'Qiraj...)." },
    })
    if sel and list[sel] then EditRule(p, lz, sel) end

    W.Card(p, "Roll settings", { folded = true, icon = "Interface\\Icons\\INV_Misc_Gear_01", tip = "When and how OctoLazy rolls for you." })
    Chk(p, "Roll for me by my rules", "Off: every roll is yours, the rules wait.", "rolls")
    Drop(p, "Roll by itself up to", "Items of a higher quality always stay for you to roll.", QMAX, "rollmax")
    O.PfSld(p, "Wait before rolling", "Time to look at the item first; 0 = at once.", 0, 15, 1, G, "rolldelay", nil, Secs)
    Chk(p, "Hold Shift when the roll shows = it is mine", "Holding Shift as the roll window comes up leaves that one roll to you.", "rollshift")
    Chk(p, "Never Need what I cannot use", "A rule's Need becomes Greed for an item your class or skills cannot use.", "needsafe")
    Chk(p, "Answer the bind on pickup question", "Rolls made by OctoLazy say yes to \"this item binds when picked up\".", "rollconfirm")
    Chk(p, "A chat line for each roll", "What was rolled, on what, and which rule did it.", "rollchat")
    Chk(p, "Yes to bind on pickup when I loot alone", "Out of a group, a bind on pickup item is looted without asking.", "lootbind")
    Chk(p, "Ctrl + Alt rolls every open green item", "_LazyPig's key: hold Ctrl and Alt for a moment while green roll windows are up.", "greenkey")
    Drop(p, "Ctrl + Alt rolls", nil, { lz.ACTS[1], lz.ACTS[2], lz.ACTS[3] }, "greenroll")

    W.Card(p, "Try an item, and what it rolled", { folded = true, icon = "Interface\\Icons\\INV_Misc_Spyglass_02", tip = "See what OctoLazy would roll on an item." })
    W.Edit(p, "Item", "An item ID (19708) or a link (Shift-click an item while typing here).", function() return tryItem end, function(v) tryItem = v or "" end, 260)
    W.Live(p, function()
      if tryItem == "" then return "Type an item ID or link above and press Enter." end
      local info = R.Info(tryItem)
      if not info.name then return "|cffffcc00The game does not know this item yet|r (see it once: a link, a bag, the auction house)." end
      local act, why = lz.Decide(info)
      if not act then return info.name .. ":  |cff33ccffleft to you|r  (no rule matched)" end
      return info.name .. ":  " .. (lz.ACTCOL[act] or "") .. (lz.ACTNAME[act] or act) .. "|r  (rule: " .. tostring(why) .. ")"
    end)
    W.Live(p, function()
      local h = lz.history
      if table.getn(h) == 0 then return "Rolled this session: nothing yet." end
      local out = { "Rolled this session:" }
      for i = 1, math.min(8, table.getn(h)) do
        local e = h[i]
        table.insert(out, (lz.ACTCOL[e.act] or "") .. (lz.ACTNAME[e.act] or "") .. "|r " .. (e.link or "?") .. " |cff888888" .. (e.why or "") .. "|r")
      end
      return table.concat(out, "\n")
    end)
  end

  -- ================================================================ Groups
  local function Groups(p)
    if not Head(p, "Groups", "Invites, summons, resurrections and duels answered for you, the way you pick here.") then return end
    W.Card(p, "Group invites", { icon = "Interface\\Icons\\Spell_Holy_PrayerOfHealing02", tip = "Who you join without being asked." })
    Chk(p, "Join guild members", nil, "invguild")
    Chk(p, "Join friends", nil, "invfriend")
    Chk(p, "Join anyone", "Also people who are not friends or in your guild.", "invstranger")
    Chk(p, "Say no to everyone else", "Invites from people who are not friends or guild members are turned down at once.", "invdecline")
    Chk(p, "Not while in a battleground or its queue", "There the invite window stays for you.", "invbg")
    Chk(p, "Say no to guild invites", "Guild invites are turned down (a chat line says who).", "guildinv")

    W.Card(p, "Summons", { icon = "Interface\\Icons\\Spell_Shadow_Twilight", tip = "A warlock's or meeting stone summon." })
    Chk(p, "Take summons", "Say no on the summon window to stop it.", "summon")
    Drop(p, "When", nil, LZ().WHEN, "summonmode")
    O.PfSld(p, "Wait", "With \"After a few seconds\".", 1, 60, 1, G, "summonwait", nil, Secs)
    Chk(p, "Wait while I am in combat", "Taken once the fight ends, if there is time left.", "summoncombat")

    W.Card(p, "Resurrections", { icon = "Interface\\Icons\\Spell_Holy_Resurrection", tip = "A priest's, paladin's or shaman's resurrection." })
    Chk(p, "Take resurrections", nil, "rez")
    Drop(p, "Where", nil, { { key = "instance", label = "In dungeons, raids and battlegrounds" }, { key = "any", label = "Everywhere" } }, "rezwhere")
    Chk(p, "Not from someone in combat", "Then the window stays for you (you might land in the fight).", "rezcombat")

    W.Card(p, "Duels", { icon = "Interface\\Icons\\INV_Sword_48", tip = "Duel requests." })
    Chk(p, "Turn duels down", "Hold Shift when it comes to see it.", "duel")
    Chk(p, "But not from friends and guild members", nil, "duelfriends")
  end

  -- ================================================================ Battlegrounds
  local function BGs(p)
    if not Head(p, "Battlegrounds", "Queues, entering and leaving, and the small chores of a battleground.") then return end
    local lz = LZ()
    W.Card(p, "When the queue pops", { icon = "Interface\\Icons\\INV_BannerPVP_02", tip = "The \"enter battleground\" window." })
    Chk(p, "Enter by myself", "Leave Queue on its window to stop it.", "bgenter")
    Drop(p, "When", nil, lz.WHEN, "bgentermode")
    O.PfSld(p, "Wait", "With \"After a few seconds\".", 1, 60, 1, G, "bgwait", nil, Secs)
    Chk(p, "Not while I am away (AFK)", nil, "bgafk")

    W.Card(p, "In the battleground", { icon = "Interface\\Icons\\INV_Misc_Rune_07", tip = "Dying, the end, shared quests." })
    Chk(p, "Release at once when I die", "Not with a soulstone up.", "bgrelease")
    Chk(p, "Leave when it is over", nil, "bgleave")
    O.PfSld(p, "Leave after", "Time to see the scores.", 0, 60, 1, G, "bgleavewait", nil, Secs)
    Chk(p, "Turn down quests shared by players", "No more \"Empty Stables\" pop-ups.", "bgquest")

    W.Card(p, "At the battle master", { icon = "Interface\\Icons\\INV_Jewelry_Amulet_07", tip = "Talking to a battle master." })
    Chk(p, "Queue at once", "As a group when you lead one; hold Shift to pick yourself.", "bgqueue")
    Chk(p, "Tell the group I queued us", nil, "bgannounce")

    W.Card(p, "Flag carriers", { icon = "Interface\\Icons\\INV_BannerPVP_01", tip = "Read from the battleground's lines." })
    W.Live(p, function()
      return "Enemy flag carrier: |cffff5555" .. (lz.efc or "none") .. "|r     Yours: |cff55ff55" .. (lz.fc or "none") .. "|r"
    end)
    W.Note(p, "Keys for them: Esc > Key Bindings > \"pfUI Octo: OctoLazy\" - target the enemy flag carrier, drop the flag "
      .. "(or Slow Fall), duel the target or cancel the duel.")
  end

  -- ================================================================ NPCs & quests
  local function NPCs(p)
    if not Head(p, "NPCs & quests", "Fewer clicks at people: menus skipped, quests taken and handed in.") then return end
    W.Card(p, "Skip the talking", { icon = "Interface\\GossipFrame\\GossipGossipIcon", tip = "When a menu has just one of these, it opens at once." })
    Chk(p, "Skip the menu", "Hold Ctrl as you talk to see it all the same.", "gossip")
    Chk(p, "Flight masters", nil, "gtaxi")
    Chk(p, "Vendors", nil, "gvendor")
    Chk(p, "Bankers", nil, "gbank")
    Chk(p, "Battle masters", nil, "gbattle")
    Chk(p, "Trainers", "Off by default: some trainers also reset talents.", "gtrainer")
    W.Edit(p, "Always pick these lines", "Menu lines picked at once, split by commas.", function() return G().gtext end, function(v) G().gtext = v or "" end, 420)

    W.Card(p, "Quests", { icon = "Interface\\GossipFrame\\AvailableQuestIcon", tip = "Taking and handing in quests." })
    Drop(p, "Quest help", nil, { { key = "off", label = "Off" }, { key = "shift", label = "While I hold Shift" },
      { key = "alt", label = "While I hold Alt" }, { key = "always", label = "Always" } }, "quests")
    Chk(p, "Take new quests", "Also accepts the quest text.", "questaccept")
    Chk(p, "Repeat the last quest at the same person", "Token and repeat quests (scourge stones, marks, coins) go round fast.", "questrepeat")
    -- (5 Dec 2026, Iso: pick "which zanza u wanted ... to complete the quest fast")
    Drop(p, "With a choice of rewards", "\"Remember\": pick the reward yourself once (a Zanza, a token reward), and from then on that quest is handed in with the same one.",
      { { key = "ask", label = "Let me pick" }, { key = "remember", label = "Let me pick once, then remember it" },
        { key = "value", label = "Take the one that sells best" } }, "questchoice")
    local lzq = LZ()
    W.Live(p, function()
      local n = 0
      for _ in pairs(lzq.Rewards and lzq.Rewards() or {}) do n = n + 1 end
      if n == 0 then return "|cff999999No rewards remembered yet.|r" end
      return n .. " quest reward" .. (n == 1 and "" or "s") .. " remembered (for all your characters)."
    end)
    W.Buttons(p, {
      { "List them", function()
        local list = {}
        for t, item in pairs(lzq.Rewards and lzq.Rewards() or {}) do table.insert(list, t .. ": " .. item) end
        table.sort(list)
        if table.getn(list) == 0 then DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffOctoLazy|r: no rewards remembered yet.") end
        for _, l in ipairs(list) do DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffOctoLazy|r: " .. l) end
      end, 110, "Every remembered quest and its reward, in chat." },
      { "Forget them all", function()
        local r = lzq.Rewards and lzq.Rewards()
        if r then for k in pairs(r) do r[k] = nil end end
        O:Refresh()
      end, 130, "The next hand-in of each quest asks again." },
    })
  end

  -- ================================================================ Bags, chat & more
  local function More(p)
    if not Head(p, "Bags, chat & more", "Bag clicks, quieter chat, Salvation, the camera and key combinations.") then return end
    local lz = LZ()
    W.Card(p, "Bags", { icon = "Interface\\Icons\\INV_Misc_Bag_08", tip = "Clicks on bag items." })
    Chk(p, "Right-click puts an item in the trade or the mail", "With the trade or mail window up. (At the auction house: Auctions > Right-click a bag item to sell it.)", "rightclick")
    Chk(p, "Shift + right-click: make stacks of a number", "A small window asks how many in each stack (not at a vendor).", "split")
    Chk(p, "Fill my quiver", "The ammo in your ammo slot moves from your bags into your quiver or ammo pouch by itself, "
      .. "whenever there is room. More options: Quality of Life > QoL > Quiver.", "quiverfill")
    -- (3 Dec 2026, no option twice) selling greys, repairing and the loot window at the mouse: Quality of Life > Vendor and loot

    W.Card(p, "Chat", { icon = "Interface\\Icons\\INV_Letter_15", tip = "Lines you would rather not see." })
    Chk(p, "Hide other players' rolls on green and blue items", "Who won is still shown.", "chatrolls")
    Chk(p, "Hide other players' grey and white loot", nil, "chatjunk")
    Chk(p, "Hide my own grey and white loot", "Only the chat line - you still loot it. What you buy or craft still shows.", "chatjunkself")
    Chk(p, "Hide \"your share of the loot\" lines", nil, "chatmoney")
    Chk(p, "Quiet the World channel", nil, "worldmute")
    W.Edit(p, "Its name", nil, function() return G().worldname end, function(v) G().worldname = v or "World" end, 160)
    Chk(p, "In raids", nil, "worldraid")
    Chk(p, "In dungeons", nil, "worlddungeon")
    Chk(p, "In battlegrounds", nil, "worldbg")
    Chk(p, "Everywhere", nil, "worldalways")

    W.Card(p, "Salvation", { icon = "Interface\\Icons\\Spell_Holy_SealOfSalvation", tip = "Blessing of Salvation lowers threat - bad for a tank." })
    Drop(p, "Take Salvation off", nil, { { key = "off", label = "Never" }, { key = "tank", label = "When I tank (shield or Defensive Stance, bear form, Righteous Fury)" },
      { key = "always", label = "Always" } }, "salva", function() if lz.Salvation then lz.Salvation() end end)

    W.Card(p, "Camera", { icon = "Interface\\Icons\\INV_Misc_Spyglass_03", tip = "How far the camera can go out." })
    Chk(p, "Farther camera", nil, "camera", function() if G().camera == "1" then lz.Camera() elseif SetCVar then SetCVar("cameraDistanceMax", 15) end end)
    O.PfSld(p, "Up to", nil, 15, 50, 1, G, "cameradist", function() lz.Camera() end, function(v) return v .. " yd" end)

    W.Card(p, "Key combinations", { icon = "Interface\\Icons\\INV_Misc_Key_03", tip = "Held for a moment, with nothing else pressed." })
    Chk(p, "Use key combinations", "Ctrl + Alt: open a trade with your target, or accept the trade. Ctrl + Shift: follow your target. Alt + Shift: inspect them.", "keys")
    Chk(p, "Ctrl + Alt + Shift logs out", nil, "keylogout")
    W.Note(p, "More keys: Esc > Key Bindings > \"pfUI Octo: OctoLazy\" (flag carrier, drop the flag, duel, reload, log out). /lazy opens this section.")
  end

  O:AddPage(SEC, "lzrolls", "Loot rolls", Rolls)
  O:AddPage(SEC, "lzgroup", "Groups", Groups)
  O:AddPage(SEC, "lzbg", "Battlegrounds", BGs)
  O:AddPage(SEC, "lznpc", "NPCs & quests", NPCs)
  O:AddPage(SEC, "lzmore", "Bags, chat & more", More)
end)
