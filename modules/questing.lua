if UpsiUI_Skip then return end pfUI:RegisterModule("questing", "vanilla:tbc", function ()
  -- pfUI Octo :: the off switch for the pfQuest built into pfUI (9 Nov 2026; user:
  -- "a tab at the side for questing and pfquest should be in there with an option to
  -- turn it off"). pfQuest's files run while pfUI's files load, before the saved
  -- settings exist, so they cannot be skipped. pfquest\guard.lua and restore.lua
  -- note what they change instead (pfQuestOcto: the game's functions they replaced,
  -- every frame they made, their slash commands). This module is the FIRST in
  -- init\modules.xml: with C.questing.pfquest = "0" it puts all of that back before
  -- any other module starts and before pfQuest's own ADDON_LOADED handlers run (pfUI's
  -- frame hears ADDON_LOADED first, and the frames lose their scripts here).
  local Q = {}
  pfUI.questing = Q

  -- "builtin": pfUI's copy is running; "off": pfUI's copy switched off here;
  -- "standalone": the separate pfQuest add-on is loaded, pfUI's copy stood aside;
  -- "none": no pfQuest at all
  function Q.State()
    if Q.off then return "off" end
    if _G.pfQuestOctoNoData then return "none" end -- (its new files need a full restart, pfquest\gcmid.lua)
    if _G.pfQuestOctoSkip then return "standalone" end
    if _G.pfQuestOcto then return "builtin" end
    return "none"
  end

  -- pfQuest's map data may be used (it is on, built in or standalone)
  function Q.MapOn() return not Q.off and _G.pfMap ~= nil end

  function Q.TurnOff()
    local o = _G.pfQuestOcto
    if not o or o.done then return end
    o.done = true
    -- the game's own functions back (quest watch, quest log, abandon...)
    for k, v in pairs(o.changed or {}) do _G[k] = v end
    -- (the translator's part of a clicked link was on top of pfQuest's)
    if o.changed and o.changed.SetItemRef and pfUI.lang.WrapRef then pfUI.lang.WrapRef() end
    -- pfQuest's frames silent and away (map, tracker, minimap button, browser...)
    for _, f in ipairs(o.frames or {}) do
      if f.UnregisterAllEvents then f:UnregisterAllEvents() end
      if f.SetScript then
        f:SetScript("OnEvent", nil)
        f:SetScript("OnUpdate", nil)
      end
      if f.Hide then f:Hide() end
    end
    -- /db and the other commands would call into a pfQuest that never started
    for k in pairs(o.slash or {}) do _G.SlashCmdList[k] = nil end
    -- quest link colours in chat (compat\client.lua sets each window's AddMessage).
    -- (11 Nov 2026) Take only pfQuest's link out of the chain: pfUI's chat may sit on top
    -- of it (HookAddMessage), and putting the game's AddMessage back went past pfUI's chat
    -- - no times, short channels or class colours.
    for i = 1, (tonumber(_G.NUM_CHAT_WINDOWS) or 7) do
      local cf = _G["ChatFrame" .. i]
      local orig, pq = cf and cf.pfQuestOctoHookAddMessage, cf and cf.pfQuestOctoParse
      if orig and pq then
        -- (26 Dec 2026, Лев: in Russian not one chat line and half of UpsiUI missing) octoLines: the translator
        -- (api\translate.lua) sits on top. Found nowhere, another add-on holds it: then what it calls must stay, or every
        -- line in chat is an error; it only passes lines on once UpsiQuest is off (compat\client.lua).
        local at = cf.AddMessage == pq and "AddMessage" or cf.HookAddMessage == pq and "HookAddMessage" or cf.octoLines == pq and "octoLines"
        if at then
          cf[at] = orig
          cf.pfQuestOctoHookAddMessage, cf.pfQuestOctoParse = nil, nil
        end
      end
    end
    -- (11 Nov 2026, Keeyn: with pfQuest switched off, "pfquest\map.lua:34: attempt to index global
    -- 'pfMap' (a nil value)" over and over - a pfQuest script still ticking reads pfMap.) pfMap stays and
    -- is only hidden; the nameplates' quest marks and the farm map check Q.off (pfUI.questing.IsOff).
    -- (pfDB stays: Gathering reads its node lists)
    local map = _G.pfMap
    if map then
      if map.Hide then map:Hide() end
      if map.drawlayer and map.drawlayer.Hide then map.drawlayer:Hide() end
    end
    Q.off = true
  end

  -- ---------------------------------------------------------------- freeing pfQuest's data (5 Dec 2026)
  -- (Iso on Discord: "I usually disabled [pfQuest] for 40man"; user: "Raid Settings!") TurnOff only silences pfQuest:
  -- its data was read with the files and stays. FreeData empties the parts nothing else in pfUI needs - quests, mobs,
  -- drop lists, quest item needs, area triggers (about 15 MB measured in the test host, more in the game's Lua 5.0) -
  -- IN PLACE: pfQuest's own files keep references to these tables (database.lua, browser.lua), so swapping in new
  -- tables would free nothing. Kept: items (names, vendors: Auctions, tooltips, professions, librules), objects + meta
  -- (Gathering's node lists), zones and professions. Measured with a clean-up before and after; the result is kept in
  -- pfUI_cache.raidset (freed KB) for the Raid Settings! page. pfQuest comes back at the next reload with it on.
  local function Cache()
    _G.pfUI_cache = _G.pfUI_cache or {}
    _G.pfUI_cache.raidset = _G.pfUI_cache.raidset or {}
    return _G.pfUI_cache.raidset
  end
  Q.Cache = Cache
  local function Wipe(t) if type(t) == "table" then for k in pairs(t) do t[k] = nil end end end
  Q.FREE = { "quests", "units", "refloot", "quests-itemreq", "areatrigger" }
  function Q.FreeData(why)
    local db = _G.pfDB
    if Q.freed or type(db) ~= "table" then return end
    Q.freed = why or true
    local gc = type(collectgarbage) == "function" and type(gcinfo) == "function"
    if gc then collectgarbage() end
    local before = gc and gcinfo()
    for _, kind in ipairs(Q.FREE) do
      local t = db[kind]
      if type(t) == "table" then
        for _, sub in pairs(t) do Wipe(sub) end
      end
      -- the packed records (pfquest\db\pack.lua)
      if type(_G.pfQuestPack) == "table" and _G.pfQuestPack.db == db then _G.pfQuestPack.Free(kind) end
    end
    if gc then
      collectgarbage()
      local kb = math.max(0, (before or 0) - gcinfo())
      Q.freedKB = kb
      Cache().freed = kb
    end
  end

  -- ---------------------------------------------------------------- pfQuest in raids (5 Dec 2026)
  -- C.questing.raid: "keep" = pfQuest everywhere | "ask" = a question when you go into a raid | "auto" = it reloads by
  -- itself 5 s after you go in (a "Not this time" button; waits for the end of a fight). pfQuest's files load before any
  -- setting exists, so being without it takes a reload: at the reload inside a raid this module puts it away before it
  -- starts and frees its data. IsInInstance can't be read yet at a fresh login: pfUI_cache.raidset.inraid (noted at
  -- every loading screen) says where you logged out.
  function Q.InRaidZone()
    if type(_G.IsInInstance) ~= "function" then return false end
    local ok, inside, kind = pcall(_G.IsInInstance)
    return ok and inside and kind == "raid" and true or false
  end
  function Q.RaidMode()
    local m = C.questing.raid
    if m == "ask" or m == "auto" then return m end
    return "keep"
  end
  function Q.WantRaidOff() return Q.RaidMode() ~= "keep" and C.questing.pfquest ~= "0" end

  if C.questing.pfquest == "0" then
    Q.TurnOff()
    if C.questing.freeoff == "1" and Q.off then Q.FreeData("off") end
  elseif Q.WantRaidOff() and Q.State() == "builtin" and (Q.InRaidZone() or Cache().inraid) then
    Q.TurnOff()
    if Q.off then
      Q.raidOff = true
      Q.FreeData("raid")
    end
  end

  local function Say(msg) DEFAULT_CHAT_FRAME:AddMessage("|cffffd24dRaid Settings!|r " .. msg) end
  local function Reload() if type(_G.ReloadUI) == "function" then _G.ReloadUI() end end
  local function InFight() return UnitAffectingCombat and UnitAffectingCombat("player") end

  -- the auto mode's box: counts down, waits while you fight, "Reload now" / "Not this time"
  function Q.Countdown(secs)
    local f = Q.cd
    if not f then
      f = CreateFrame("Frame", "pfRaidSettingsCountdown", UIParent)
      f:SetToplevel(true)
      f:SetFrameStrata("DIALOG")
      f:SetWidth(380)
      f:SetHeight(96)
      f:SetPoint("TOP", UIParent, "TOP", 0, -150)
      f:EnableMouse(true)
      CreateBackdrop(f, nil, true, .92)
      f.text = f:CreateFontString(nil, "OVERLAY", "GameFontWhite")
      f.text:SetPoint("TOP", f, "TOP", 0, -12)
      f.text:SetWidth(350)
      local function Btn(label, x, fn)
        local b = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
        b:SetWidth(150)
        b:SetHeight(22)
        b:SetPoint("BOTTOM", f, "BOTTOM", x, 10)
        b:SetText(label)
        if SkinButton then pcall(SkinButton, b) end
        b:SetScript("OnClick", fn)
        return b
      end
      Btn("Reload now", -80, function() f:Hide() Reload() end)
      Btn("Not this time", 80, function()
        f:Hide()
        Say("UpsiQuest stays on for this visit. It is put away the next time you go into a raid.")
      end)
      f:SetScript("OnUpdate", function()
        if InFight() then
          this.text:SetText("|cffffd24dRaid Settings!|r\nAfter the fight the game reloads to put UpsiQuest away for the raid.")
          return
        end
        this.left = this.left - arg1
        if this.left <= 0 then this:Hide() Reload() return end
        this.text:SetText("|cffffd24dRaid Settings!|r\nReloading in " .. math.ceil(this.left)
          .. " s to put UpsiQuest away for the raid" .. (Q.LastFreedText() or "") .. ".")
      end)
      Q.cd = f
    end
    f.left = secs or 5
    f:Show()
  end
  -- " (frees about 18 MB)" from the last time it ran, nil before it ever did
  function Q.LastFreedText()
    local kb = Q.freedKB or Cache().freed
    if not kb or kb <= 0 then return nil end
    return " (frees about " .. math.floor(kb / 1024 + .5) .. " MB)"
  end
  function Q.EnterRaid()
    if Q.RaidMode() == "auto" then
      Q.Countdown(5)
    else
      CreateQuestionDialog("|cffffd24dRaid Settings!|r\n\nReload now to put UpsiQuest away for this raid"
        .. (Q.LastFreedText() or " and free its memory") .. "?\nIt comes back when you leave and reload.",
        { "Reload now", Reload },
        { "Not now", function() end })
    end
  end
  function Q.LeaveRaid()
    Say("you left the raid: UpsiQuest comes back at your next reload or login.")
    if UnitIsDeadOrGhost and UnitIsDeadOrGhost("player") then return end
    CreateQuestionDialog("|cffffd24dRaid Settings!|r\n\nYou left the raid. Reload now to have UpsiQuest back?",
      { "Reload now", Reload },
      { "Later", function() end })
  end
  local watch = CreateFrame("Frame")
  watch:RegisterEvent("PLAYER_ENTERING_WORLD")
  watch:SetScript("OnEvent", function()
    local now = Q.InRaidZone()
    Cache().inraid = now
    -- both act only when where you are and pfQuest's state disagree (after a reload in a raid they agree)
    if now and not Q.off and Q.WantRaidOff() and Q.State() == "builtin" then
      Q.EnterRaid()
    elseif not now and Q.raidOff and Q.RaidMode() ~= "keep" then
      Q.LeaveRaid()
    end
  end)

  -- (11 Nov 2026, user) lightblade's pfQuest-turtle puts its own quest icons on nameplates
  -- ("nameplatesEnabled"); pfUI Octo's nameplates already mark quest mobs (C.plates.questmark),
  -- so the same mob would get two. Once per character, while ours are in use, theirs go off -
  -- before pfQuest's ADDON_LOADED fills its defaults (this module runs first), so it sticks.
  -- The first character it happens on says so once, with a button to have them back.
  function Q.OursMarkPlates()
    local dis, blizz, plates = C.disabled or {}, C.blizz or {}, C.plates or {}
    return dis.nameplates ~= "1" and blizz.nameplates ~= "1" and plates.questmark == "1"
  end
  function Q.PlateIconsOnce()
    if Q.State() ~= "builtin" or C.questing.turtleplates == "1" then return end
    C.questing.turtleplates = "1"
    if not Q.OursMarkPlates() then return end
    _G.pfQuest_config = _G.pfQuest_config or {}
    if _G.pfQuest_config.nameplatesEnabled == "0" then return end
    _G.pfQuest_config.nameplatesEnabled = "0"
    _G.pfUI_cache = _G.pfUI_cache or {}
    if not _G.pfUI_cache.questplatesnotice then Q.noticeDue = true end
  end
  function Q.Notice()
    _G.pfUI_cache.questplatesnotice = true
    CreateQuestionDialog(T["UpsiQuest has been updated to the version the OctoWoW launcher installs."] .. "\n\n"
      .. T["It can put its own quest icons on nameplates, but UpsiUI's nameplates already mark quest mobs, so "
      .. "UpsiQuest's icons have been switched off to stop two marks showing on the same mob."] .. "\n\n"
      .. "|cffaaaaaa" .. T["You can change this at any time: UpsiQuest > Quests & map > Show Quest Icons on Nameplates."] .. "|r",
      { T["OK"], function() end },
      { T["Use UpsiQuest's icons"], function()
        if _G.pfQuest_config then _G.pfQuest_config.nameplatesEnabled = "1" end
        DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r: " .. T["UpsiQuest's nameplate icons are on again."])
      end })
  end
  Q.PlateIconsOnce()
  if Q.noticeDue then
    -- after login, once no other question box is up (the add-on questions use the same box)
    local wait = CreateFrame("Frame")
    wait:RegisterEvent("PLAYER_ENTERING_WORLD")
    wait:SetScript("OnEvent", function() this.at = GetTime() + 6 end)
    wait:SetScript("OnUpdate", function()
      if not this.at or GetTime() < this.at then return end
      local box = _G.pfQuestionDialog
      if box and box:IsShown() then this.at = GetTime() + 2 return end
      this:SetScript("OnUpdate", nil)
      this:UnregisterAllEvents()
      Q.noticeDue = nil
      Q.Notice()
    end)
  end

  -- (24 Nov 2026, Simpson: "the mailbox, bank, auction house icons. they are just colored dots for me in octo pfui ...
  -- work correctly with the standalone pfquest") pfQuest saves each tracked service with its search - the icon's path
  -- too - in pfQuest_track. Tracked while the standalone pfQuest was installed, the paths point at
  -- Interface\AddOns\pfQuest\img\...: with that folder gone there is no picture, only the coloured dot under it. The
  -- same pictures are in pfUI's copy: any path into another pfQuest folder is pointed at ours, before pfQuest restores
  -- the tracking at login.
  function Q.FixTrackIcons()
    local track = _G.pfQuest_track
    local here = _G.pfQuestConfig and _G.pfQuestConfig.path
    if type(track) ~= "table" or not here or Q.State() ~= "builtin" then return 0 end
    local fixed = 0
    for _, data in pairs(track) do
      local meta = type(data) == "table" and data[2]
      if type(meta) == "table" and type(meta.icon) == "string" then
        local _, _, rest = string.find(meta.icon, "^[Ii]nterface\\[Aa]dd[Oo]ns\\[Pp]f[Qq]uest[^\\]*\\(.+)$")
        if rest and string.find(string.lower(meta.icon), string.lower(here), 1, true) ~= 1 then
          meta.icon = here .. "\\" .. rest
          fixed = fixed + 1
        end
      end
    end
    return fixed
  end
  Q.FixTrackIcons()
end)
