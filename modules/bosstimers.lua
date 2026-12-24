if UpsiUI_Skip then return end pfUI:RegisterModule("bosstimers", "vanilla", function ()
  -- pfUI Octo :: world boss timers (23 Dec 2026, Fqte on Discord: "World boss tracker that only shares timer with people
  -- in your guild"). Written fresh.
  -- A world boss dying near you, or alive as your target, is noted and told to your GUILD only: plain addon messages to
  -- "GUILD", never through OctoShare (that one also reaches the realm bots). What is known is kept per realm and guild,
  -- so leaving a guild takes none of its timers along. No respawn times are built in (nobody has published this realm's):
  -- the guild fills in "earliest / latest" per boss, and those go along with the kills.
  --   K^key^seconds ago^who^earliest^latest (hours, 0 = not set)   killed       A^key^seconds ago^who   seen alive
  --   W^key^earliest^latest   times set    X^key   entry taken out     Q   what do you know? (once, after login)
  -- Settings C.bosstimers: enable, window, tell. Kept in pfUI_cache.bosstimers[realm^guild]. /bosses
  local BT = { PREFIX = "pfBT", out = {}, ask = {} }
  pfUI.bosstimers = BT
  local function S() return C.bosstimers end
  local floor, max, min = math.floor, math.max, math.min
  local MAXAGE, SAME = 14 * 86400, 600

  -- key, name, the zones it stands in (Kurinnaxx is in Ahn'Qiraj too: only the outdoor one counts)
  BT.BOSSES = {
    { "azuregos", "Azuregos", "Azshara" }, { "kazzak", "Lord Kazzak", "Blasted Lands" },
    { "emeriss", "Emeriss" }, { "lethon", "Lethon" }, { "taerar", "Taerar" }, { "ysondre", "Ysondre" },
    { "clackora", "Cla'ckora", "Azshara" }, { "concavius", "Concavius", "Desolace" },
    { "reaver", "Dark Reaver of Karazhan", "Deadwind Pass" }, { "mosh", "King Mosh", "Un'Goro Crater" },
    { "kurinnaxx", "Kurinnaxx", "Silithus" }, { "hederine", "Lady Hederine", "Winterspring" }, { "moo", "Moo" },
    { "nerubian", "Nerubian Overseer", "Eastern Plaguelands" }, { "ostarius", "Ostarius", "Tanaris" },
    { "teremus", "Teremus the Devourer", "Blasted Lands" },
  }
  local DREAM = { Ashenvale = true, Duskwood = true, Feralas = true, ["The Hinterlands"] = true }
  local byKey, byName = {}, {}
  for _, b in ipairs(BT.BOSSES) do byKey[b[1]] = b byName[b[2]] = b end
  BT.byKey = byKey
  local function Here(b)
    local zone = GetRealZoneText() or ""
    if b[1] == "emeriss" or b[1] == "lethon" or b[1] == "taerar" or b[1] == "ysondre" then return DREAM[zone] end
    return not b[3] or b[3] == zone
  end

  local function Say(text) DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r " .. text) end
  local function Name(s) return s and string.find(s, "^[%a\128-\255]+$") and string.len(s) <= 24 and s or nil end

  -- what your guild knows: { kills = { [key] = { t, by, up, upby } }, win = { [key] = { from, to } }, gone = { [key] = t } }
  function BT.Store()
    local guild = GetGuildInfo("player")
    if not guild or guild == "" then return end
    local id = (GetRealmName() or "?") .. "^" .. guild
    if BT.id ~= id then
      -- another guild: nothing of the old one may still go out
      BT.id, BT.out, BT.ask = id, {}, {}
    end
    if type(pfUI_cache.bosstimers) ~= "table" then pfUI_cache.bosstimers = {} end
    local all = pfUI_cache.bosstimers
    if not all[id] then all[id] = { kills = {}, win = {}, gone = {} } end
    return all[id]
  end

  -- ---------------------------------------------------------------- to and from the guild
  local function Send(msg)
    if S().enable == "1" and IsInGuild() then table.insert(BT.out, msg) end
  end
  local function KillMsg(key, d, now)
    local w = d.win[key]
    local e = d.kills[key]
    return "K^" .. key .. "^" .. max(0, now - e.t) .. "^" .. e.by .. "^" .. (w and w[1] or 0) .. "^" .. (w and w[2] or 0)
  end
  local function SetWindow(d, key, from, to)
    from, to = tonumber(from) or 0, tonumber(to) or 0
    if from < 0 or to > 336 or from > 336 then return end
    if to < from then to = from end
    d.win[key] = to > 0 and { from, to } or nil
    return true
  end

  -- a kill: from here (sender nil) or from the guild. Returns true when it is news
  function BT.Killed(key, t, by, sender)
    local d = BT.Store()
    if not d or not byKey[key] then return end
    if d.gone[key] and t <= d.gone[key] then return end
    local e = d.kills[key]
    if e and e.t and t <= e.t + SAME then return end
    d.kills[key] = { t = t, by = by }
    if not sender then Send(KillMsg(key, d, time())) end
    if S().tell == "1" and time() - t < SAME then
      Say("|cffffd24d" .. byKey[key][2] .. "|r is dead" .. (sender and " (" .. sender .. ")" or "") .. ". Your guild's timer has started.")
    end
    BT.Paint()
    return true
  end
  -- seen alive
  function BT.Alive(key, t, by, sender)
    local d = BT.Store()
    if not d or not byKey[key] then return end
    local e = d.kills[key]
    if e and ((e.up and t <= e.up + SAME) or (e.t and t <= e.t + 60)) then return end
    if not e then e = {} d.kills[key] = e end
    local first = not e.up or (e.t and e.up < e.t) or t - e.up > 7200
    e.up, e.upby = t, by
    if not sender then Send("A^" .. key .. "^" .. max(0, time() - t) .. "^" .. by) end
    if first and S().tell == "1" and time() - t < SAME then
      Say("|cffffd24d" .. byKey[key][2] .. "|r is up" .. (sender and ", seen by " .. sender or "") .. ".")
    end
    BT.Paint()
    return true
  end
  function BT.Remove(key, sender)
    local d = BT.Store()
    if not d or not d.kills[key] then return end
    d.kills[key], d.gone[key] = nil, time()
    if not sender then Send("X^" .. key) end
    Say(byKey[key][2] .. ": timer taken out" .. (sender and " by " .. sender or "") .. ".")
    BT.Paint()
  end
  -- your guild's respawn times for a boss, in hours; told once you stop changing them
  function BT.Window(key, from, to)
    local d = BT.Store()
    if not d or not byKey[key] or not SetWindow(d, key, from, to) then return end
    BT.told = BT.told or {}
    BT.told[key] = GetTime() + 3
    BT.Paint()
  end

  function BT.Receive(msg, chan, sender)
    if chan ~= "GUILD" or type(msg) ~= "string" or sender == UnitName("player") then return end
    sender = Name(sender)
    local d = sender and BT.Store()
    if not d then return end
    local now = time()
    if msg == "Q" then
      -- everyone waits a different moment, and stays quiet about what another has said by then
      for key in pairs(d.kills) do BT.ask[key] = GetTime() + math.random(20, 150) / 10 end
      return
    end
    local _, _, kind, key, rest = string.find(msg, "^([KAWX])%^(%l+)(.*)$")
    if not kind or not byKey[key] then return end
    if kind == "X" then BT.Remove(key, sender) return end
    if kind == "W" then
      local _, _, from, to = string.find(rest, "^%^(%d+)%^(%d+)$")
      if from and SetWindow(d, key, from, to) then BT.Paint() end
      return
    end
    local _, _, age, by, tail = string.find(rest, "^%^(%d+)%^([^%^]+)(.*)$")
    age, by = tonumber(age), Name(by)
    if not age or not by or age > MAXAGE then return end
    local e = d.kills[key]
    if kind == "A" then
      if not e or not e.up or now - age >= e.up - SAME then BT.ask[key] = nil end
      BT.Alive(key, now - age, by, sender)
      return
    end
    local _, _, from, to = string.find(tail, "^%^(%d+)%^(%d+)$")
    if from and not d.win[key] then SetWindow(d, key, from, to) end
    -- (mine is newer, or it has been seen alive since: say so)
    if not e or not e.t or now - age >= e.t - SAME then
      if not (e and e.up and e.up > now - age) then BT.ask[key] = nil end
    else
      BT.ask[key] = GetTime() + math.random(10, 60) / 10
    end
    BT.Killed(key, now - age, by, sender)
  end

  -- ---------------------------------------------------------------- the window
  local W, H = 230, 18
  local f = CreateFrame("Frame", "pfBossTimers", UIParent)
  BT.frame = f
  f:SetWidth(W)
  f:SetHeight(H + 8)
  f:SetPoint("LEFT", UIParent, "LEFT", 20, 60)
  f:Hide()
  CreateBackdrop(f, nil, nil, .85)
  f.head = f:CreateFontString(nil, "OVERLAY")
  f.head:SetFont(pfUI.font_default, 11, "OUTLINE")
  f.head:SetPoint("TOPLEFT", f, "TOPLEFT", 6, -5)
  f.head:SetText("World bosses")
  if UpdateMovable then UpdateMovable(f) end
  BT.rows = {}

  local function Long(s)
    s = max(0, s)
    if s >= 86400 then return floor(s / 86400) .. "d " .. floor(math.mod(s, 86400) / 3600) .. "h" end
    if s >= 3600 then return floor(s / 3600) .. "h " .. floor(math.mod(s, 3600) / 60) .. "m" end
    return max(1, floor(s / 60)) .. "m"
  end
  BT.Long = Long
  -- what to write for a boss: the words, their colour, and a number to sort by (the soonest on top)
  function BT.State(e, w, now)
    if e.up and (not e.t or e.up > e.t) then return "up, seen " .. Long(now - e.up) .. " ago", .3, 1, .4, -1e9 - e.up end
    if not w then return "dead for " .. Long(now - e.t), .8, .8, .8, 1e9 - e.t / 10 end
    local from, to = e.t + w[1] * 3600, e.t + w[2] * 3600
    if now < from then return "in " .. Long(from - now), 1, 1, 1, from - now end
    if now < to then return "can be up, " .. Long(to - now) .. " left", 1, .82, .2, from - now end
    return "should be up", .3, 1, .4, from - now
  end
  local function Row(i)
    local r = BT.rows[i]
    if r then return r end
    r = CreateFrame("Button", nil, f)
    r:SetHeight(H)
    r:SetPoint("TOPLEFT", f, "TOPLEFT", 6, -20 - (i - 1) * H)
    r:SetPoint("RIGHT", f, "RIGHT", -6, 0)
    r:RegisterForClicks("RightButtonUp")
    r.name = r:CreateFontString(nil, "OVERLAY")
    r.name:SetFont(pfUI.font_default, 11, "OUTLINE")
    r.name:SetPoint("LEFT", r, "LEFT", 0, 0)
    r.name:SetJustifyH("LEFT")
    r.name:SetHeight(H)
    r.time = r:CreateFontString(nil, "OVERLAY")
    r.time:SetFont(pfUI.font_default, 11, "OUTLINE")
    r.time:SetPoint("RIGHT", r, "RIGHT", 0, 0)
    r:SetScript("OnEnter", function()
      local d = BT.Store()
      local e = d and d.kills[this.key]
      if not e then return end
      GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
      GameTooltip:AddLine(byKey[this.key][2])
      if byKey[this.key][3] then GameTooltip:AddLine(byKey[this.key][3], .7, .7, .7) end
      if e.t then GameTooltip:AddDoubleLine("Killed", date("%d %b %H:%M", e.t) .. " (" .. e.by .. ")", 1, 1, 1, 1, 1, 1) end
      if e.up then GameTooltip:AddDoubleLine("Seen alive", date("%d %b %H:%M", e.up) .. " (" .. e.upby .. ")", 1, 1, 1, 1, 1, 1) end
      local w = d.win[this.key]
      GameTooltip:AddDoubleLine("Respawn", w and (w[1] .. " - " .. w[2] .. " hours") or "not set", 1, 1, 1, 1, 1, 1)
      GameTooltip:AddLine("Shift + right-click: take it out for the guild", .5, .8, 1)
      GameTooltip:Show()
    end)
    r:SetScript("OnLeave", function() GameTooltip:Hide() end)
    r:SetScript("OnClick", function() if IsShiftKeyDown() then BT.Remove(this.key) end end)
    BT.rows[i] = r
    return r
  end
  local function Sooner(a, b)
    if a.sort ~= b.sort then return a.sort < b.sort end
    return a.key < b.key
  end
  function BT.List(now)
    local d, list = BT.Store(), {}
    if not d then return list end
    for key, e in pairs(d.kills) do
      if now - max(e.t or 0, e.up or 0) > MAXAGE then
        d.kills[key] = nil
      else
        local text, r, g, b, sort = BT.State(e, d.win[key], now)
        table.insert(list, { key = key, text = text, r = r, g = g, b = b, sort = sort })
      end
    end
    table.sort(list, Sooner)
    return list
  end
  function BT.Paint()
    local unlocked = pfUI.unlock and pfUI.unlock:IsShown()
    if S().enable ~= "1" or S().window ~= "1" then
      f:Hide()
      return
    end
    local list = BT.List(time())
    local n = table.getn(list)
    for i, l in ipairs(list) do
      local r = Row(i)
      r.key = l.key
      r.name:SetText(byKey[l.key][2])
      r.time:SetText(l.text)
      r.time:SetTextColor(l.r, l.g, l.b)
      r.name:SetWidth(max(40, W - 18 - (r.time:GetStringWidth() or 0)))
      r:Show()
    end
    for i = n + 1, table.getn(BT.rows) do BT.rows[i]:Hide() end
    f:SetHeight(24 + max(1, n) * H)
    if n > 0 or unlocked then f:Show() else f:Hide() end
  end

  -- ---------------------------------------------------------------- events
  -- "Azuregos dies.", "You have slain Azuregos!", "Azuregos is slain by Someone!"
  function BT.Dead(msg)
    if type(msg) ~= "string" then return end
    local _, _, who = string.find(msg, "^(.+) dies%.$")
    if not who then _, _, who = string.find(msg, "^You have slain (.+)!$") end
    if not who then _, _, who = string.find(msg, "^(.+) is slain by .+!$") end
    local b = who and byName[who]
    if b and Here(b) then BT.Killed(b[1], time(), (UnitName("player"))) end
  end
  local ev = CreateFrame("Frame")
  BT.events = ev
  ev:SetScript("OnEvent", function()
    if event == "CHAT_MSG_ADDON" then
      if arg1 == BT.PREFIX then BT.Receive(arg2, arg3, arg4) end
    elseif event == "PLAYER_TARGET_CHANGED" then
      local b = byName[UnitName("target") or ""]
      if b and not UnitIsPlayer("target") and not UnitPlayerControlled("target") and not UnitIsDead("target") and Here(b) then
        BT.Alive(b[1], time(), (UnitName("player")))
      end
    else
      BT.Dead(arg1)
    end
  end)
  -- one message a second at most; the window's times twice a minute
  function BT.Tick()
    local now = GetTime()
    if not BT.asked and now > BT.start + 20 and BT.Store() then
      BT.asked = true
      Send("Q")
    end
    local d = (next(BT.ask) or BT.told) and BT.Store()
    if d then
      for key, at in pairs(BT.ask) do
        if now >= at then
          BT.ask[key] = nil
          local e = d.kills[key]
          if e and e.t then Send(KillMsg(key, d, time())) end
          if e and e.up and (not e.t or e.up > e.t) then Send("A^" .. key .. "^" .. max(0, time() - e.up) .. "^" .. e.upby) end
        end
      end
      for key, at in pairs(BT.told or {}) do
        if now >= at then
          BT.told[key] = nil
          local w = d.win[key]
          Send("W^" .. key .. "^" .. (w and w[1] or 0) .. "^" .. (w and w[2] or 0))
        end
      end
    end
    if BT.out[1] and IsInGuild() then SendAddonMessage(BT.PREFIX, table.remove(BT.out, 1), "GUILD") end
    if now >= (BT.paintAt or 0) then
      BT.paintAt = now + 30
      BT.Paint()
    end
  end
  function BT.Apply()
    ev:UnregisterAllEvents()
    BT.start, BT.asked, BT.out, BT.ask, BT.told = GetTime(), nil, {}, {}, nil
    if S().enable == "1" then
      ev:RegisterEvent("CHAT_MSG_ADDON")
      ev:RegisterEvent("CHAT_MSG_COMBAT_HOSTILE_DEATH")
      ev:RegisterEvent("PLAYER_TARGET_CHANGED")
      pfUI.api.libclient.Every(ev, 1, BT.Tick)
    else
      pfUI.api.libclient.Stop(ev)
    end
    BT.Paint()
  end
  if pfUI.unlock then
    local bell = CreateFrame("Frame", nil, pfUI.unlock)
    bell:SetScript("OnShow", function() BT.Paint() end)
    bell:SetScript("OnHide", function() BT.paintAt = 0 end)
  end
  BT.Apply()

  -- /bosses: the list; /bosses killed <boss> [hours ago]: one nobody with pfUI saw
  function BT.Find(text)
    text = string.lower(text or "")
    if text == "" then return end
    for _, b in ipairs(BT.BOSSES) do if string.find(string.lower(b[2]), text, 1, true) then return b[1] end end
  end
  _G.SLASH_PFBOSSES1, _G.SLASH_PFBOSSES2 = "/bosses", "/worldboss"
  _G.SlashCmdList["PFBOSSES"] = function(msg)
    if S().enable ~= "1" then Say("World boss timers are off: Quality of Life > Raid Tools.") return end
    if not BT.Store() then Say("World boss timers are shared in a guild: you are in none.") return end
    local _, _, rest = string.find(msg or "", "^%s*killed%s+(.-)%s*$")
    if rest then
      local _, _, name, hours = string.find(rest, "^(.-)%s+([%d%.]+)$")
      local key = BT.Find(name or rest)
      if not key then Say("Which boss? Example: /bosses killed Azuregos 3") return end
      hours = min(tonumber(hours) or 0, MAXAGE / 3600)
      if not BT.Killed(key, floor(time() - hours * 3600), (UnitName("player"))) then
        Say(byKey[key][2] .. ": your guild has that kill or a newer one already.")
      end
      return
    end
    local list = BT.List(time())
    if not list[1] then Say("No world boss seen yet. /bosses killed Azuregos 3 = killed 3 hours ago.") end
    for _, l in ipairs(list) do Say(byKey[l.key][2] .. ": " .. l.text) end
  end
end)
