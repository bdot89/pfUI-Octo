if UpsiUI_Skip then return end pfUI:RegisterModule("autoloot-options", "vanilla", function ()
  -- pfUI Octo :: the Auto Loot page (4 Nov 2026, modules/autoloot.lua): its own
  -- topic in the list, every setting on one page, a live status line.
  local OU = pfUI.octoui
  local W = OU and OU.W
  local O = OU and OU.Options
  local AL = pfUI.autoloot
  if not W or not O or not O.AddPage or not AL then return end
  local function G() return C.autoloot end
  local function Sec(v) return string.format("%.2f s", v) end
  local function Yd(v) return v .. " yd" end
  local function Px(v) return v .. " px" end
  local function Chk(p, label, desc, key, after) return O.PfChk(p, label, desc, G, key, after) end
  local function Sld(p, label, desc, min, max, step, key, fmt, after) return O.PfSld(p, label, desc, min, max, step, G, key, after, fmt) end
  local function Redraw() if AL.RefreshLog then AL.RefreshLog() end end

  local function Build(p)
    W.Heading(p, "Auto Loot", { on = O.KeySwitch(G, "enable", "Loots every corpse around you by itself, on or off."),
      about = "Loots every corpse near you in one go when a mob dies, when you stop moving and when a fight ends - "
        .. "no clicking. Right-click one corpse yourself and the others around it are looted too (hold Shift: only that one). It waits while you move, cast, hold a loot window open or a scan is still running. "
        .. "Needs the ClassicAPI DLL (Install UpsiUI DLLs.bat)." })

    W.Live(p, function()
      local s = AL.state
      local line
      if not AL.Available() then
        line = "|cffff5555Needs ClassicAPI:|r its loot function was not found. Close the game, run |cffffd100Install UpsiUI DLLs.bat|r, start again."
      elseif s.conflict then
        line = "|cffff5555The AutoAreaLoot addon is on too|r, so this stands aside. Switch one of them off."
      else
        local why = AL.Blocked()
        line = why == "off" and "|cffff5555Off|r" or (why and ("|cffffcc00Waiting:|r " .. why) or "|cff55ff55Ready|r")
        line = line .. "   passes this session: " .. (s.runs or 0) .. "   items: " .. s.count .. "   " .. AL.Money(s.money)
        -- (9 Nov 2026) how it loots now: whole corpses, or item by item for
        -- the loot threshold in a group / the loot filter
        local th = AL.Threshold and AL.Threshold()
        if AL.ItemMode and AL.ItemMode() then
          line = line .. "\nCorpse by corpse" .. (th and ("; leaves " .. (pfUI.rules and pfUI.rules.QUALITY_NAMES[th] or th) .. " and better for the group") or "")
            .. (pfUI.lootfilter and pfUI.lootfilter.Active() and "; loot filter on" or "")
        end
      end
      return line
    end, 2)
    W.Buttons(p, {
      { "Loot filter", function() O:Open("lootfilter") end, 110, "Rules for what is taken and what is left on the corpse." },
    })

    W.Card(p, "When to loot", { icon = "Interface\\Icons\\INV_Misc_Bag_08", tip = "Each reason is its own switch. A request that has to wait (moving, casting) is kept and done as soon as it can." })
    Chk(p, "A mob dies near you", "Loots right after a kill. Only mobs inside loot range count.", "death")
    Chk(p, "You stop moving", "Loots whatever is around you each time you come to a stop.", "stop")
    Chk(p, "During combat", "Off: waits until the fight is over, then does one pass.", "combat")
    Chk(p, "Remind me when loot is left", "Once a session, when one of your rules leaves loot on a corpse, a small window says which rule and can switch it off. Never in a fight.", "remind")

    W.Card(p, "In a group", { icon = "Interface\\Icons\\INV_Misc_Bag_10_Blue",
      tip = "Under the group's loot threshold anyone may take an item. This is what Auto Loot and the loot key take of it." })
    O.Drop(p, "In a group, take", "Only for items under the loot threshold, and only in a party or raid; alone nothing changes. "
      .. "Coins and quest items are always taken. A Take rule of the Loot Filter still takes its items. "
      .. "What is left stays on the corpse: right-click it to take it yourself.", {
      { key = "all", label = "Everything" },
      { key = "green", label = "Greens and better" },
      { key = "coins", label = "Only coins and quest items" },
    }, G, "grouptake")

    -- (10 Dec 2026) the key of DucielPerf / WeirdUtils when one of them is there, else our own
    W.Card(p, "Loot key", { icon = "Interface\\Icons\\INV_Misc_Key_03",
      tip = "One key loots every corpse around you, also with Auto Loot off." })
    W.KeyBind(p, "Loot everything around me", "Loots all corpses in reach without opening a window or changing your target. "
      .. "As master looter it then opens the corpses with loot to hand out; press it again for the next one.",
      AL.origGlobal and "Loot All Corpses" or "PFLOOTALL")
    Chk(p, "Improve the DLL's loot keys", "DucielPerf's, WeirdUtils' and ClassicAPI's loot keys run Auto Loot: your target stays and the loot filter "
      .. "and master loot rules count. Off: the keys work as their DLL made them.", "key")
    Chk(p, "One click opens a corpse", "A corpse you right-click always opens, also while Auto Loot is busy: if the game ignored the click it is asked again.", "click")

    W.Card(p, "Master looter", { icon = "Interface\\Icons\\INV_Misc_Coin_02",
      tip = "Only while you are the master looter. Everything under the loot threshold is looted as usual; these are for the rest." })
    O.Drop(p, "Items that don't bind", "Bind on equip items at or over the loot threshold: which ones stay on the corpse for you to hand out. "
      .. "The rest goes straight to you while you have bag space. Bind on pickup always stays. "
      .. "WhoDidIt's auto master looting, when on, gives them out instead.", {
      { key = "4", label = "Leave epics" },
      { key = "3", label = "Leave blues and epics" },
      { key = "all", label = "Leave everything" },
      { key = "0", label = "Give me everything" },
    }, G, "mlleave")
    Chk(p, "Open what's left to hand out", "After a kill or a stop, corpses with loot to hand out open one after the other and stay open until you close them; "
      .. "never in a fight. Off: only the loot key does this.", "mlopen")

    W.Card(p, "Timing", { icon = "Interface\\Icons\\INV_Misc_PocketWatch_01", tip = "The defaults suit most people." })
    Sld(p, "Kill range", "A death further away than this is ignored.", 3, 20, 1, "deathdist", Yd)
    Sld(p, "After a kill", "How long to wait after a death before looting (the corpse needs a moment).", 0, 1, .05, "deathdelay", Sec)
    Sld(p, "After stopping", "You must stand still this long before it loots; moving again cancels it.", .05, 1, .05, "stopdelay", Sec)

    W.Card(p, "Loot log", { icon = "Interface\\Icons\\INV_Misc_Note_01", tip = "What it picked up: items from your loot messages and the money you gained." })
    Chk(p, "Keep a log", nil, "log")
    Chk(p, "Combine matching items", "One row per item with its total. Off: every loot with its time, newest first.", "combine", Redraw)
    Chk(p, "Chat summary", "One line in chat after each pass: how many items and how much money.", "chat")
    Chk(p, "Open the log at login", nil, "loginopen")
    Chk(p, "Lock the log window", "It stays where it is (Move Frames still moves it).", "loglock")
    Sld(p, "Window width", nil, 240, 600, 10, "logw", Px, Redraw)
    Sld(p, "Window height", "Shows as many rows as fit.", 120, 600, 10, "logh", Px, Redraw)
    W.Buttons(p, {
      { "Open the log", function() AL.ShowLog(true) end, 130, "Show the loot log window." },
      { "Clear the log", function() AL.Clear() end, 130, "Forget everything in the log." },
      { "Add sample rows", function() AL.Sample() AL.ShowLog(true) end, 140, "Fill the log with a few made-up rows to see how it looks." },
    })
    W.Note(p, "Commands: /autoloot (this page), /autoloot on, /autoloot off, /autoloot log, /autoloot status")
  end

  O:AddPage("Auto Loot", "autoloot", "Auto Loot", Build)
end)
