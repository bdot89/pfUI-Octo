pfUI:RegisterModule("octoshare-options", "vanilla", function ()
  -- pfUI Octo :: the Data sharing page (Quality of Life, 27 Nov 2026). One honest place that lists everything pfUI Octo
  -- shares with other players, lets you turn each off, and holds the OctoShare collector + new-feed switches. This page
  -- is the "make users aware" the feature was asked to have - nothing is hidden.
  local OU = pfUI.octoui
  local W = OU and OU.W
  local O = OU and OU.Options
  if not W or not O or not O.AddPage then return end
  local function OS() return pfUI.octoshare end

  -- a feed's own on/off config, or nil when it has no single key (OctoBoards)
  local function Get(group, key) return group and key and C[group] and C[group][key] ~= "0" end
  local function Set(group, key, v) if group and key and C[group] then C[group][key] = v and "1" or "0" end end

  local function Build(p)
    W.Heading(p, "Data sharing", {
      about = "pfUI Octo shares small pieces of crowd data with other pfUI Octo players, so everyone's prices, timers and "
        .. "boards are better. It goes over the hidden addon channel to your guild and raid - short text only, a few times "
        .. "a minute at most, no personal data and nothing that affects your game. It is paced so it can never make the "
        .. "server throttle your chat, and it stops entirely while you are in combat.\n\nThis page lists everything that "
        .. "is shared and lets you turn any of it, or the lot, off. Nothing identifies you beyond your character name on "
        .. "public counts you already broadcast." })

    W.Live(p, function()
      local os = OS()
      if not os then return "|cff9a9ca3OctoShare not loaded.|r" end
      local on = {}
      for _, f in ipairs(os.FEEDS) do if f[3] and Get(f[3], f[4]) then table.insert(on, f[2]) end end
      local s = table.getn(on) > 0 and ("Sharing: |cffffffff" .. table.concat(on, ", ") .. "|r") or "|cff9a9ca3Sharing nothing.|r"
      if os.Collecting() then s = s .. "\n|cff55ff55Collector ON|r - this character is logging share traffic for export (" .. table.getn(os.DB().log) .. " kept)." end
      return s
    end)

    -- each existing feed and its own switch
    W.Card(p, "What is shared", { icon = "Interface\\Icons\\INV_Letter_15" })
    local function Feed(label, desc, group, key)
      if not key then
        W.Note(p, "|cffffffff" .. label .. "|r  -  " .. desc .. "  (guild / raid; off by leaving a raid or hiding the boards).", 0, false)
        return
      end
      W.Check(p, label, desc, function() return Get(group, key) end, function(v)
        Set(group, key, v)
        if pfUI.gui then pfUI.gui.settingChanged = true end
      end)
    end
    Feed("Auction prices", "The lowest buyout you see each day, so guildmates get a going rate. Never your own listings.", "auction", "share")
    Feed("Flight times", "How long a flight path took, to fill in the flight timer for others.", "flight", "share")
    Feed("Transport times", "When a boat, zeppelin or tram left, so the timers line up for everyone.", "transports", "share")
    Feed("Gathering nodes", "Herb and ore spots you pass, for the shared map nodes.", "gather", "share")
    Feed("World buffs", "Rend, Onyxia and Nefarian head drops as they happen, for the world-buff board.", "worldbuffs", "share")
    Feed("Leaderboards", "Your OctoBoards counts (kills, flights, gold...) to rank against guild and raid.", nil, nil)
    Feed("Battlegrounds, population, deaths & records", "Your BG queue waits and win/loss, your current zone now and "
      .. "then, where you died and what hit you last, and a new best crit or crit heal (amount and spell) - for "
      .. "queue-time, win-rate, 'where is everyone', death and record boards. With the zone ping, a heartbeat goes to "
      .. "your realm's data bot only (zone, level, class, your latency, your pfUI Octo version, and AFK / DND / BG queue "
      .. "/ in an instance, and which client DLLs you run: SuperWoW, nampower, ClassicAPI, UnitXP - no versions or "
      .. "machine data) - for the 'who runs pfUI Octo' list and version counts. When the realm bot pings your guild, "
      .. "that heartbeat is sent at once (at most once a minute). Your own worn gear (item, enchant and random suffix "
      .. "of the 19 equipment slots, never bags or bank) goes to the same bot after you change it, for the boards' Armory. "
      .. "pfUI only reports: it never takes commands from anyone.",
      "octoshare", "enable")
    -- (29 Nov 2026) your characters (octoshare-alts.lua, emp's design): on unless switched off here
    local function Alts() return pfUI.octoshare and pfUI.octoshare.alts end
    W.Check(p, "My characters", "Tells your realm's data bot which characters you play on this account (name, faction, "
      .. "level, class, guild), so they show as one player. A link counts once both characters have reported each other. "
      .. "Only the board's owners see it - never on Discord or the public boards. Sent only when the list changes.",
      function() return Alts() and Alts().On() end,
      function(v) if Alts() then Alts().SetOn(v) end end)
    W.Check(p, "...and my other accounts on this PC (SuperWoW)", "With SuperWoW, accounts played from this same WoW "
      .. "folder share a small file (imports\\pfui_octoalts.txt), so their characters are linked too - marked as found "
      .. "through SuperWoW, because the same PC is not always the same player.",
      function() return Alts() and Alts().DB().pc ~= false end,
      function(v) if Alts() then Alts().SetPC(v) end end)
    W.Check(p, "Leave this character out", "This character is never listed, and the others stop listing it.",
      function() return Alts() and Alts().Skipped() end,
      function(v) if Alts() then Alts().SetSkip(v) end end)
    -- (29 Nov 2026) other players' gear for the Armory (octoshare-groupgear.lua): on unless switched off here
    local function GG() return pfUI.octoshare and pfUI.octoshare.groupgear end
    W.Check(p, "Other players' gear", "For the boards' Armory: the worn items and enchants of a player whose Inspect window "
      .. "you open yourself, and of your party / raid members (inspected quietly at most once a day each, only out of "
      .. "combat and in range, never while your own Inspect window is open). Only to your realm's data bot, only what "
      .. "changed, and one pfUI user per person a day. It has its own extra-slow lane: at most one message every 15 s, "
      .. "never while you type or for 20 s after you said anything, never in combat or AFK, and it stops for the session "
      .. "at any chat-speed warning - it can never take your chat away.",
      function() return GG() and GG().On() end,
      function(v) if GG() then GG().SetOn(v) end end)

    -- how it is sent: the throttle-safe governor
    W.Card(p, "How it is sent", { icon = "Interface\\Icons\\Spell_Nature_WispSplode" })
    W.Note(p, "Every share message is paced onto one slow stream, so all the feeds together can never make the server "
      .. "throttle your chat. It stops completely while you are in combat and for a few seconds after, so it is never in "
      .. "the way of a pull or a raid fight. If the server ever warns about chat speed it goes silent and drops the "
      .. "backlog. You should never notice it.", 0, false)
    W.Slider(p, "Send spacing", "Seconds between messages. Higher is safer and slower; the default is already far under "
      .. "the server's limit. Lower it only if you know what you are doing.", 1, 6, .5,
      function() return tonumber(C.octoshare and C.octoshare.gap) or 2 end,
      function(v) if C.octoshare then C.octoshare.gap = tostring(v) end end, function(v) return v .. " s" end)
    W.Live(p, function()
      local os = OS()
      local bot = os and os.RealmBot and os.RealmBot()
      return "Realm data bot: " .. (bot and ("|cffffffff" .. bot .. "|r") or "|cff9a9ca3none on this realm yet|r")
    end)
    W.Note(p, "The shared feeds above also go to your realm's OctoWoW data bot, fixed by pfUI Octo (Y'Shaarj Horde = "
      .. "Errorgchat, Y'Shaarj Alliance = Octopfui, N'Zoth = Pfuiocto). It goes as an add-on message that only the bot "
      .. "receives - no chat line anywhere. If your game cannot send that, pfUI falls back to a short normal whisper and "
      .. "hides it (no chat line, nothing in your whisper windows or chat history; your own whispers are never touched), "
      .. "held while you are AFK. One message every few seconds at most, never in combat. It feeds the realm-wide boards and Discord "
      .. "stats. If the bot is offline, the 'No player named' line is hidden and pfUI waits 10 minutes. To share nothing "
      .. "at all, turn the feeds off.", 0, false)

    -- the collector + new feeds (for the person running the master database)
    W.Card(p, "Collector", { icon = "Interface\\Icons\\INV_Misc_Note_01",
      tip = "For the ONE character that gathers the realm's shared data into a database. Leave off unless that is you." })
    W.Check(p, "Collect on this character (master)", "Writes every share message this character hears into pfUI's saved "
      .. "data for export (tools\\Sync-OctoShare.ps1). It only keeps the same public data players already broadcast. "
      .. "Turn this on only on your own master character.",
      function() return OS() and OS().Collecting() end,
      function(v) if C.octoshare then C.octoshare.collect = v and "1" or "0" end end)
    W.Check(p, "Send new feeds", "Lets pfUI Octo broadcast the extra records: battleground queues and results, "
      .. "population pings, deaths (zone, level, last attacker) and new personal crit records.",
      function() return OS() and OS().Enabled() end,
      function(v) if C.octoshare then C.octoshare.enable = v and "1" or "0" end end)
    W.Buttons(p, {
      { "Make this my master", function() if C.octoshare then C.octoshare.collect = "1" end if O.Refresh then pcall(O.Refresh, O) end end, 150,
        "Turns on collecting here. Run tools\\Sync-OctoShare.ps1 to pull it into the database.", role = "go" },
      { "Clear collected", function() if OS() then OS().Clear() end end, 130, "Empties this character's collector log.", role = "danger" },
      { "Status in chat", function() if _G.SlashCmdList and _G.SlashCmdList["OCTOSHARE"] then _G.SlashCmdList["OCTOSHARE"]("") end end, 120, "/octoshare", role = "open" },
    })
    W.Note(p, "Only one of your characters needs to be the master. Nothing personal is ever sent - just prices, timers, "
      .. "nodes, world buffs and public board counts.", 0, true)
  end

  O:AddPage("Quality of Life", "octoshare", "Data sharing", Build)
end)
