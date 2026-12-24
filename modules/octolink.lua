if UpsiUI_Skip then return end pfUI:RegisterModule("octolink", "vanilla:tbc", function ()
  -- pfUI Octo :: OctoLink (29 Nov 2026, NOT seen in game). The realm data bot answers two things:
  --   /octo status           bot name, its ping, players online, server uptime, KoS size, pfUI Octo players online
  --   /octo kos              the realm-wide kill-on-sight list (cached, refreshed at login and every 30 min)
  --   /octo kos add Name [reason]   report a player (3 different reporters in 30 days = on the list; admins on Discord too)
  --   /octo kos del Name     withdraw your report
  -- Requests go out as pfOS records to the realm bot only (OS.EmitBot: the governor, TW route or hidden whisper).
  -- Replies come back as true addon messages from the bot (TW_CHAT_MSG_WHISPER<you>), body "~LK~...":
  --   kos^v^<ver>^<part>^<parts>^Name.reason}...   kos^same^<ver>   kos^ok^add|del^Name
  --   st^<bot>^<ping>^<online>^<uptime>^<kos count>^<extra>
  -- KoS players (enemy players only) get a red line in chat + a warning sound when you target or mouse over them (once
  -- per name per 5 min), and a "KoS" line on their tooltip. Server side: LinkDesk.scala (bot), worker.py (kos_list).
  -- (3 Dec 2026, user: "octolink should be for me only until tested") starts only on the owner's characters
  -- (4 Dec 2026) the list is shared: the About page's player names are owner-only too
  local OWNER = { "Upsi", "Upsy", "Upsis", "Upsilon", "Upsillon", "Upsilonii", "Upsirogue", "Downsilon", "Pfuiocto",
    "Octopfui", "Cameraman", "Augur", "Augura", "Augurpve", "Augurhc", "Errorbank", "Errorgchat" }
  function pfUI.IsOctoOwner()
    local me = UnitName("player")
    for _, n in ipairs(OWNER) do if n == me then return true end end
    return false
  end
  local OS = pfUI.octoshare
  if not OS or not OS.EmitBot then return end
  if not pfUI.IsOctoOwner() then return end

  local L = { MARK = "~LK~", parts = {}, warned = {}, asked = 0 }
  pfUI.octolink = L

  local function Store()
    pfUI_cache = pfUI_cache or {}
    pfUI_cache.octolink = pfUI_cache.octolink or {}
    local realm = GetRealmName and GetRealmName() or "?"
    pfUI_cache.octolink[realm] = pfUI_cache.octolink[realm] or { ver = "0", list = {} }
    return pfUI_cache.octolink[realm]
  end

  local function Say(text)
    DEFAULT_CHAT_FRAME:AddMessage("|cff33ffccOctoLink|r " .. text)
  end

  local function Ask(what)
    if not OS.Enabled() then
      Say("needs Data sharing on (Quality of Life > Data sharing) - the bot is reached through it.")
      return false
    end
    if not OS.RealmBot() then Say("there is no data bot on this realm yet.") return false end
    OS.EmitBot(what[1], what[2])
    return true
  end

  function L.RequestKos()
    L.asked = GetTime and GetTime() or 0
    Ask({ "kos", "get^" .. (Store().ver or "0") })
  end

  -- ---------------------------------------------------------------- replies from the bot
  function L.Receive(body, sender)
    local bot = OS.RealmBot()
    if not bot or sender ~= bot then return end
    body = string.gsub(body or "", "^%s+", "")
    if string.sub(body, 1, string.len(L.MARK)) ~= L.MARK then return end
    local f, n = {}, 0
    for v in string.gfind(string.sub(body, string.len(L.MARK) + 1) .. "^", "([^%^]*)%^") do
      n = n + 1
      f[n] = v
    end
    if f[1] == "kos" and f[2] == "v" then
      local ver, part, parts = f[3], tonumber(f[4]) or 1, tonumber(f[5]) or 1
      if L.partsVer ~= ver then L.parts, L.partsVer = {}, ver end
      L.parts[part] = f[6] or ""
      for i = 1, parts do if not L.parts[i] then return end end
      local list = {}
      for i = 1, parts do
        for e in string.gfind(L.parts[i] .. "}", "([^}]*)}") do
          local _, _, name, reason = string.find(e, "^([^%.]+)%.?(.*)$")
          if name and name ~= "" then list[name] = reason or "" end
        end
      end
      local s = Store()
      s.ver, s.list, L.parts = ver, list, {}
      if L.showWhenIn then L.showWhenIn = nil L.PrintKos() end
    elseif f[1] == "kos" and f[2] == "same" then
      if L.showWhenIn then L.showWhenIn = nil L.PrintKos() end
    elseif f[1] == "kos" and f[2] == "ok" then
      if f[3] == "add" then
        Say("reported " .. (f[4] or "?") .. ". They go on the list once 3 different players report them.")
      else
        Say("your report on " .. (f[4] or "?") .. " is withdrawn.")
      end
    elseif f[1] == "st" then
      Say("realm bot |cffffffff" .. (f[2] or "?") .. "|r is online")
      if f[3] and f[3] ~= "" and f[3] ~= "0" then Say("  bot ping: " .. f[3] .. " ms") end
      if f[4] and f[4] ~= "" then Say("  players online: " .. f[4]) end
      if f[5] and f[5] ~= "" then Say("  server uptime: " .. f[5]) end
      Say("  KoS list: " .. (f[6] or "0") .. " players")
      if f[7] and f[7] ~= "" then Say("  " .. f[7]) end
      L.statusAt = nil
    end
  end

  function L.PrintKos()
    local s, names = Store(), {}
    for name in pairs(s.list) do table.insert(names, name) end
    table.sort(names)
    if table.getn(names) == 0 then Say("the KoS list for this realm is empty.") return end
    Say("KoS list (" .. table.getn(names) .. "):")
    for _, name in ipairs(names) do
      local r = s.list[name]
      DEFAULT_CHAT_FRAME:AddMessage("  |cffff4040" .. name .. "|r" .. ((r and r ~= "") and (" - " .. r) or ""))
    end
  end

  -- ---------------------------------------------------------------- KoS warnings
  function L.IsKos(unit)
    if not UnitExists(unit) or not UnitIsPlayer(unit) then return nil end
    if UnitIsEnemy and not UnitIsEnemy("player", unit) then return nil end
    local name = (UnitName(unit))
    if not name then return nil end
    local reason = Store().list[name]
    if reason == nil then return nil end
    return name, reason
  end

  function L.Check(unit)
    local name, reason = L.IsKos(unit)
    if not name then return end
    local now = GetTime and GetTime() or 0
    if L.warned[name] and now - L.warned[name] < 300 then return end
    L.warned[name] = now
    Say("|cffff4040KoS: " .. name .. "|r" .. ((reason ~= "") and (" - " .. reason) or ""))
    if PlaySound then PlaySound("RaidWarning") end
  end

  function L.Tooltip()
    local name, reason = L.IsKos("mouseover")
    if not name or not GameTooltip:IsVisible() then return end
    GameTooltip:AddLine("KoS" .. ((reason ~= "") and (": " .. reason) or ""), 1, 0.25, 0.25)
    GameTooltip:Show()
  end

  -- ---------------------------------------------------------------- events
  local ev = CreateFrame("Frame")
  ev:RegisterEvent("CHAT_MSG_ADDON")
  ev:RegisterEvent("PLAYER_ENTERING_WORLD")
  ev:RegisterEvent("PLAYER_TARGET_CHANGED")
  ev:RegisterEvent("UPDATE_MOUSEOVER_UNIT")
  ev:SetScript("OnEvent", function()
    if event == "CHAT_MSG_ADDON" then
      if type(arg1) == "string" and string.sub(arg1, 1, string.len(OS.TW)) == OS.TW then L.Receive(arg2, arg4) end
    elseif event == "PLAYER_TARGET_CHANGED" then
      L.Check("target")
    elseif event == "UPDATE_MOUSEOVER_UNIT" then
      L.Check("mouseover")
      L.Tooltip()
    elseif event == "PLAYER_ENTERING_WORLD" then
      if not L.started then L.started, L.nextAsk = true, (GetTime and GetTime() or 0) + 40 end
    end
  end)
  -- the list: 40 s after login, then every 30 min (the bot answers "same" when nothing changed)
  ev:SetScript("OnUpdate", function()
    if not L.nextAsk or (this.tick or 0) > GetTime() then return end
    this.tick = GetTime() + 5
    if GetTime() >= L.nextAsk then
      L.nextAsk = GetTime() + 1800
      if OS.Enabled() and OS.RealmBot() then L.RequestKos() end
    end
  end)

  -- ---------------------------------------------------------------- /octo
  _G.SLASH_OCTOLINK1 = "/octo"
  _G.SlashCmdList["OCTOLINK"] = function(msg)
    local _, _, cmd, rest = string.find(msg or "", "^%s*(%S*)%s*(.-)%s*$")
    cmd = string.lower(cmd or "")
    if cmd == "status" then
      if Ask({ "st", "get" }) then Say("asking the realm bot...") end
    elseif cmd == "kos" then
      local _, _, sub, name, reason = string.find(rest or "", "^(%S*)%s*(%S*)%s*(.-)$")
      sub = string.lower(sub or "")
      if sub == "add" or sub == "del" then
        if not name or not string.find(name, "^[%a\192-\255]+$") or string.len(name) < 2 then
          Say("usage: /octo kos " .. sub .. " Name" .. (sub == "add" and " [reason]" or ""))
          return
        end
        name = string.upper(string.sub(name, 1, 1)) .. string.lower(string.sub(name, 2))
        reason = string.sub(string.gsub(reason or "", "[%^}%.~|`]", " "), 1, 40)
        Ask({ "kos", sub .. "^" .. name .. (sub == "add" and ("^" .. reason) or "") })
      else
        L.showWhenIn = true
        local now = GetTime and GetTime() or 0
        if now - (L.asked or 0) > 60 then L.RequestKos() else L.showWhenIn = nil L.PrintKos() end
        -- no answer in 8 s: show what we have
        L.fallbackAt = now + 8
      end
    else
      Say("/octo status - realm bot + server status")
      Say("/octo kos - the realm kill-on-sight list")
      Say("/octo kos add Name [reason] - report a player (3 reporters = listed)")
      Say("/octo kos del Name - withdraw your report")
    end
  end
  -- the "no answer" fallback for /octo kos
  local fb = CreateFrame("Frame")
  fb:SetScript("OnUpdate", function()
    if L.fallbackAt and GetTime() >= L.fallbackAt then
      L.fallbackAt = nil
      if L.showWhenIn then L.showWhenIn = nil Say("(no answer from the bot yet - your saved copy)") L.PrintKos() end
    end
  end)
end)
