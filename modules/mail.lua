if UpsiUI_Skip then return end pfUI:RegisterModule("mail", "vanilla", function ()
  -- pfUI Octo :: mailbox (16 Nov 2026; user, with TurtleMail: "make it our own make it better ... There
  -- should be no times when loot is locking out collecting in our mail for example having pvp marks").
  -- Our own window in place of the game's at a mailbox: the whole inbox in one list, Collect all, a
  -- letter pane, and a Send tab that mails many items at once. Nothing of TurtleMail is copied; its
  -- feature list was the model.
  --
  -- Why TurtleMail stalls: it walks the inbox from the top and moves on only when the game answers with
  -- MAIL_INBOX_UPDATE. A mail the game refuses (marks you hold the most of, full bags, a locked item)
  -- gets no answer, or the one error it knows, and the walk stops. Here every step has a time limit: a
  -- mail that does not change in time, or that the game says no to, is put aside and the next one goes.
  -- The walk goes down the list in order; every step looks again from the top (mails put aside are known by
  -- what they are, not where), so a deleted letter never makes it miss one. (16 Nov 2026, user: "the next
  -- item it should take behind the arathi basin marks is the next pearl not random" - it went bottom-up before)
  --
  --   M.Collect(kind)  kind = "all" | "gold" | "ah" | "system"; M.Stop()
  --   M.Send(to, subject, body, money, cod, items)  items = { { bag, slot, link }... }: one mail each
  --   pfUI_cache.mail["Realm-Faction"].names = { name = last time }: names the To box suggests
  local M = { skip = {}, items = {}, open = false }
  pfUI.mail = M
  local function S() return C.mail end
  local WHITE = "Interface\\Buttons\\WHITE8X8"

  function M.Other() return pfUI.api.MailAddon() end
  function M.Active() return S().enable ~= "0" and not M.Other() end

  -- ---------------------------------------------------------------- helpers

  function M.Money(c)
    c = math.floor((tonumber(c) or 0) + .5)
    if c <= 0 then return "|cff8080800c|r" end
    local g, s, k = math.floor(c / 10000), math.floor(math.mod(c, 10000) / 100), math.mod(c, 100)
    local out = ""
    if g > 0 then out = g .. "|cffffd700g|r" end
    if s > 0 then out = out .. (out ~= "" and " " or "") .. s .. "|cffc7c7cfs|r" end
    if k > 0 then out = out .. (out ~= "" and " " or "") .. k .. "|cffeda55fc|r" end
    return out
  end
  -- "1g 20s 5c" / "1.5g" / "1.5" (gold) -> copper; 0 when empty
  function M.ParseMoney(text)
    if type(text) ~= "string" then return 0 end
    text = string.gsub(string.lower(text), ",", ".")
    local total, any = 0, false
    for n, unit in string.gfind(text, "([%d%.]+)%s*([gsc])") do
      local v = tonumber(n)
      if v then any = true total = total + v * ((unit == "g" and 10000) or (unit == "s" and 100) or 1) end
    end
    if not any then total = (tonumber((string.gsub(text, "%s", ""))) or 0) * 10000 end
    return math.floor(total + .5)
  end
  function M.FreeSlots()
    local free = 0
    for bag = 0, 4 do
      local n = GetContainerNumSlots(bag) or 0
      for slot = 1, n do
        if not GetContainerItemLink(bag, slot) then free = free + 1 end
      end
    end
    return free
  end
  local function Store()
    pfUI_cache = pfUI_cache or {}
    pfUI_cache.mail = pfUI_cache.mail or {}
    local key = (GetRealmName and GetRealmName() or "?") .. "-" .. (UnitFactionGroup("player") or "?")
    pfUI_cache.mail[key] = pfUI_cache.mail[key] or { names = {} }
    return pfUI_cache.mail[key]
  end
  M.Store = Store
  function M.AddName(name)
    if type(name) ~= "string" or name == "" or string.find(name, " ") then return end
    local st = Store()
    st.names[name] = time and time() or 0
    -- how often: people you mail a lot come first
    st.count = st.count or {}
    st.count[name] = (st.count[name] or 0) + 1
  end
  -- this character is one of your alts on this realm and side (noted at every login, not only at a mailbox)
  function M.NoteAlt()
    local me = UnitName("player")
    if not me or me == "" or me == UNKNOWNOBJECT then return end
    local st = Store()
    st.alts = st.alts or {}
    local _, cls = UnitClass("player")
    st.alts[me] = cls or true
  end
  -- (16 Nov 2026, user: "the search in the mail is smart by name ... guildies / friend list / people online ... a
  -- drop down ... fast") Everyone you might mail, gathered once (M.People, refreshed every 20 s and when the
  -- mailbox opens): people you mailed, your group, friends, guild (online ones marked), your other characters,
  -- and everyone pfUI has seen (pfUI_playerDB: nameplates, chat, /who). Typing only filters that list.
  -- (16 Nov 2026, user: "show all our alts prio and ones we have mailed before, be highly smart") alts first, then
  -- people you mailed (most often / most lately), people who mailed you, group, friends, guild, seen
  local TAGS = { alt = 1, recent = 2, wrote = 3, group = 4, friend = 5, guild = 6, seen = 7 }
  M.TAGLABEL = { alt = "your alt", recent = "mailed", wrote = "mailed you", group = "group", friend = "friend",
                 guild = "guild", seen = "seen" }
  local function ClassKey(c)
    if not c or c == "" then return nil end
    c = string.upper(c)
    if RAID_CLASS_COLORS and RAID_CLASS_COLORS[c] then return c end
  end
  function M.People(force)
    local now = GetTime()
    if not force and M.people and now - (M.peopleAt or 0) < 20 then return M.people end
    local me = UnitName("player")
    local list, by = {}, {}
    local function add(n, tag, class, online, t)
      if type(n) ~= "string" or n == "" or n == me or string.find(n, " ") then return end
      local e = by[n]
      if not e then
        e = { name = n, low = string.lower(n), tag = tag }
        by[n] = e
        table.insert(list, e)
      elseif TAGS[tag] < TAGS[e.tag] then
        e.tag = tag
      end
      e.class = e.class or ClassKey(class)
      if online then e.online = true end
      if t then e.t = t end
    end
    local st0 = Store()
    for n, cls in pairs(st0.alts or {}) do add(n, "alt", type(cls) == "string" and cls or nil) end
    for n, t in pairs(st0.names) do
      add(n, "recent", nil, nil, t)
      if by[n] then by[n].mails = (st0.count and st0.count[n]) or 1 end
    end
    -- players whose mail is in the inbox now
    for i = 1, (GetInboxNumItems and GetInboxNumItems() or 0) do
      local h = M.Header(i)
      if h and h.kind == "player" then add(h.sender, "wrote") end
    end
    for i = 1, GetNumRaidMembers() do
      local n, _, _, _, _, cls, _, online = GetRaidRosterInfo(i)
      add(n, "group", cls, online)
    end
    for i = 1, GetNumPartyMembers() do
      local _, cls = UnitClass("party" .. i)
      add(UnitName("party" .. i), "group", cls, UnitIsConnected("party" .. i))
    end
    if GetNumFriends then
      for i = 1, GetNumFriends() do
        local n, _, cls, _, online = GetFriendInfo(i)
        add(n, "friend", cls, online)
      end
    end
    if GetNumGuildMembers and IsInGuild and IsInGuild() then
      for i = 1, GetNumGuildMembers(true) do
        local n, _, _, _, cls, _, _, _, online = GetGuildRosterInfo(i)
        add(n, "guild", cls, online)
      end
    end
    local db = rawget(_G, "pfUI_playerDB")
    if type(db) == "table" then
      for n, d in pairs(db) do add(n, "seen", type(d) == "table" and d.class or nil) end
    end
    M.people, M.peopleAt = list, now
    return list
  end
  -- what was typed: names that START with it first, then names that hold it; online and closer people first
  -- Nothing typed yet: your alts and the people you mail (shown as soon as the To box is clicked).
  -- Typed: names that start with it, then names that hold it. Within those: alts, then people you mailed
  -- (often and lately), people who mailed you, then group, friends, guild - online ones ahead - and the rest.
  local function Score(e)
    local s = (8 - (TAGS[e.tag] or 7)) * 1000
    if e.tag == "recent" then
      local days = math.max(0, ((time and time() or 0) - (e.t or 0)) / 86400)
      s = s + math.min(400, (e.mails or 1) * 40) + math.max(0, 300 - days * 10)
    end
    if e.online then s = s + 500 end
    return s
  end
  function M.Names(typed, max)
    local out = {}
    typed = string.lower(typed or "")
    local hits = {}
    for _, e in ipairs(M.People()) do
      if typed == "" then
        if e.tag == "alt" or e.tag == "recent" then table.insert(hits, { e = e, starts = true, s = Score(e) }) end
      else
        local at = string.find(e.low, typed, 1, true)
        if at then table.insert(hits, { e = e, starts = at == 1, s = Score(e) }) end
      end
    end
    table.sort(hits, function(a, b)
      if a.starts ~= b.starts then return a.starts end
      if a.s ~= b.s then return a.s > b.s end
      return a.e.low < b.e.low
    end)
    for k = 1, math.min(max or 10, table.getn(hits)) do table.insert(out, hits[k].e) end
    return out
  end

  -- one mail as a table; kind: "ah" (auction house), "system" (no reply: battlemasters, GMs...), "player"
  function M.Header(i)
    local pack, stat, sender, subject, money, cod, days, hasItem, read, returned, textMade, canReply, gm = GetInboxHeaderInfo(i)
    if not sender and not subject then return nil end
    local m = { i = i, icon = pack or stat, sender = sender or "?", subject = subject or "", money = money or 0, cod = cod or 0,
      days = days or 0, item = hasItem, read = read, returned = returned, reply = canReply, gm = gm }
    if INBOX_AUCTIONHOUSES and sender and INBOX_AUCTIONHOUSES[sender] then m.kind = "ah"
    elseif canReply and not gm then m.kind = "player"
    else m.kind = "system" end
    if hasItem then
      local name, tex, count = GetInboxItem(i)
      m.itemName, m.itemTex, m.count = name, tex, count
    end
    -- what this mail is, apart from where it is in the list
    m.sig = m.sender .. "^" .. m.subject .. "^" .. math.floor(m.days * 1440) .. "^" .. (m.itemName or "")
    return m
  end
  function M.List()
    local out = {}
    for i = 1, (GetInboxNumItems() or 0) do
      local m = M.Header(i)
      if m then table.insert(out, m) end
    end
    M.Follow(out)
    return out
  end

  -- (29 Dec 2026, user: "mark mails then we can mass return them ... or only take the marked ones") every mail has a
  -- record (m.rec) that stays with it while the list moves, so a mark never slides to the mail that takes its place.
  -- The game gives mails no id: the old list and the new one are walked side by side (sender, subject, item, time left).
  M.known = {}
  function M.Follow(list)
    local old, now = M.known, GetTime() / 86400
    local n = table.getn(list)
    -- (a run is on and the list is empty for a moment: it is still loading)
    if n == 0 and M.job and table.getn(old) > 1 then return end
    -- mails that look the same: the one we last did something to is the one that went
    if n < table.getn(old) and M.touched then
      for k = 1, table.getn(old) do
        if old[k] == M.touched then table.remove(old, k) break end
      end
      M.touched = nil
    end
    local at, known = 1, {}
    for _, m in ipairs(list) do
      local ends, rec = now + m.days, nil
      for k = at, table.getn(old) do
        local r = old[k]
        if r.sender == m.sender and r.subject == m.subject and math.abs(r.ends - ends) < .02
          and (not m.item or r.item) and (not m.itemName or not r.itemName or m.itemName == r.itemName) then
          rec, at = r, k + 1
          break
        end
      end
      rec = rec or {}
      rec.i, rec.sender, rec.subject, rec.ends = m.i, m.sender, m.subject, ends
      rec.item, rec.itemName = m.item, m.itemName
      m.rec = rec
      table.insert(known, rec)
    end
    M.known = known
  end
  -- something is about to be done to the mail at i
  function M.Touch(i)
    for _, r in ipairs(M.known) do if r.i == i then M.touched = r end end
  end
  function M.Marked()
    local n = 0
    for _, r in ipairs(M.known) do if r.mark then n = n + 1 end end
    return n
  end
  function M.MarkAll(on)
    for _, r in ipairs(M.known) do r.mark = on and true or nil end
    if M.onChange then M.onChange() end
  end
  -- how the mail at i looks now: a change means the game answered
  local function State(i)
    local m = M.Header(i)
    return (GetInboxNumItems() or 0) .. "|" .. (m and (m.sig .. m.money .. tostring(m.item) .. (m.count or 0)) or "-")
  end
  local function Wanted(m, kind)
    if m.cod > 0 or m.gm then return false end
    if kind == "gold" then return m.money > 0 end
    if kind == "ah" then return m.kind == "ah" end
    if kind == "system" then return m.kind ~= "player" end
    return true
  end
  -- an emptied letter goes, unless a player wrote something in it (and Keep letters is on)
  local function Deletable(m)
    if S().delete == "0" or m.money > 0 or m.item or m.cod > 0 then return false end
    if InboxItemCanDelete and not InboxItemCanDelete(m.i) then return false end
    if m.kind == "player" and S().keeptext ~= "0" then
      local body = GetInboxText(m.i)
      if body and string.gsub(body, "%s", "") ~= "" then return false end
    end
    return true
  end

  -- ---------------------------------------------------------------- collect

  function M.Collect(kind)
    if not M.open then return end
    M.job = { kind = kind or "all", gold = 0, items = 0, deleted = 0, skipped = 0, full = false, why = {} }
    M.skip = {}
    if M.onChange then M.onChange() end
  end
  local function Report(j)
    local parts = {}
    if j.gold > 0 then table.insert(parts, M.Money(j.gold)) end
    if j.items > 0 then table.insert(parts, j.items .. (j.items == 1 and " item" or " items")) end
    local s = j.what == "return" and ("Mails sent back: " .. j.done)
      or j.what == "delete" and ("Mails deleted: " .. j.done)
      or table.getn(parts) > 0 and ("Collected " .. table.concat(parts, " and ")) or "Nothing to collect"
    if j.skipped > 0 then
      local why = {}
      for w, n in pairs(j.why) do table.insert(why, n .. " " .. w) end
      s = s .. ", left " .. j.skipped .. " (" .. table.concat(why, ", ") .. ")"
    end
    return s .. "."
  end
  function M.Stop(note)
    local j = M.job
    M.job, M.pending = nil, nil
    if j and j.mail then M.lastOne = { sig = j.mail.sig, at = GetTime() } end
    if j and S().report ~= "0" then
      local text = note or Report(j)
      DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r mail: " .. text)
      if M.onNote then M.onNote(text) end
    end
    if M.onChange then M.onChange() end
  end
  local function Skip(m, why)
    if not m or M.skip[m.sig] then return end
    M.skip[m.sig] = why
    if M.job then
      M.job.skipped = M.job.skipped + 1
      M.job.why[why] = (M.job.why[why] or 0) + 1
    end
  end
  M.SkipMail = Skip
  -- the marked mails only, one after the other: what = "take" | "return" | "delete". A mail that will not go keeps its
  -- mark and says why; the rest still go.
  function M.DoMarked(what)
    if not M.open or M.job then return end
    M.List()
    local queue = {}
    for _, r in ipairs(M.known) do
      r.why = nil
      if r.mark then table.insert(queue, r) end
    end
    if table.getn(queue) == 0 then return end
    M.pending = nil
    M.job = { kind = "marked", what = what, queue = queue, k = 1, done = 0, gold = 0, items = 0, deleted = 0, skipped = 0,
      full = false, why = {} }
    if M.onChange then M.onChange() end
  end
  local function Left(j, why)
    local r = j.queue[j.k]
    if r then r.why = why end
    j.skipped = j.skipped + 1
    j.why[why] = (j.why[why] or 0) + 1
    j.k = j.k + 1
    M.pending = nil
  end
  M.LeftMail = Left
  local function StepMarked(j)
    local now, p = GetTime(), M.pending
    if not p and M.waitUntil and now < M.waitUntil then return end
    local list = M.List()
    local r = j.queue[j.k]
    if not r then M.Stop() return end
    local m
    for _, h in ipairs(list) do if h.rec == r then m = h end end
    if p then
      local answered = not m or (p.what == "money" and m.money == 0) or (p.what == "item" and not m.item)
      if not answered then
        if now > p.limit then Left(j, p.what == "item" and "it would not come out" or "no answer") end
        return
      end
      if p.what == "money" then j.gold = j.gold + p.amount
      elseif p.what == "item" then j.items = j.items + (p.count or 1) end
      M.pending = nil
      M.waitUntil = now + (tonumber(S().gap) or .45) + math.random() * .15
      if not m then j.done = j.done + 1 j.k = j.k + 1 end
      return
    end
    -- (it went by itself, or somebody else's click took it)
    if not m then j.k = j.k + 1 return end
    local what, amount
    if j.what == "return" then
      if not m.reply or m.gm then Left(j, "cannot be sent back") return end
      if m.returned then Left(j, "already sent back once") return end
      what = "return"
    elseif m.cod > 0 then Left(j, "cash on delivery") return
    elseif j.what == "delete" then what = "delete"
    elseif m.gm then Left(j, "from a GM") return
    elseif m.money > 0 then what, amount = "money", m.money
    elseif m.item then
      if j.full or M.FreeSlots() <= (tonumber(S().reserve) or 0) then
        j.full = true
        Left(j, "bags full")
        return
      end
      what = "item"
    elseif Deletable(m) then what = "delete"
    else
      -- emptied, the letter stays
      r.mark = nil
      j.done, j.k = j.done + 1, j.k + 1
      return
    end
    M.Touch(m.i)
    -- (before the call: the game may answer inside it)
    M.pending = { i = m.i, mail = m, what = what, amount = amount, count = m.count, limit = now + (tonumber(S().wait) or 2.5) }
    if what == "return" then ReturnInboxItem(m.i)
    elseif what == "delete" then DeleteInboxItem(m.i)
    else
      GetInboxText(m.i)
      if what == "money" then TakeInboxMoney(m.i) else TakeInboxItem(m.i) end
    end
  end
  -- one step: the top-most wanted mail gets its gold, then its item, then (empty) is deleted
  function M.Step()
    local j = M.job
    if not j or not M.open then return end
    if j.queue then StepMarked(j) return end
    local now = GetTime()
    local p = M.pending
    if p then
      if State(p.i) ~= p.state then
        if p.what == "money" then j.gold = j.gold + p.amount
        elseif p.what == "item" then j.items = j.items + (p.count or 1)
        elseif p.what == "delete" then j.deleted = j.deleted + 1 end
        M.pending = nil
        -- (5 Dec 2026, Lobo disconnected taking 9 mails back to back at .1 s) a calmer pace the server never minds:
        -- about two mails a second, with a little spread so it is not a fixed beat
        M.waitUntil = now + (tonumber(S().gap) or .45) + math.random() * .15
        if j.kind == "one" and (p.what == "item" or p.what == "delete") then M.Stop() return end
      elseif now > p.limit then
        -- (the game never answered: put it aside, the rest still goes)
        Skip(p.mail, p.what == "item" and "it would not come out" or "no answer")
        M.pending = nil
        if j.kind == "one" then M.Stop() end
      end
      return
    end
    if M.waitUntil and now < M.waitUntil then return end
    local n = GetInboxNumItems() or 0
    -- (22 Dec 2026, Lobo: "it goes down the list up to the last one that has money, it'll then loot the next item and
    -- stop") the server throws an emptied letter away by itself and the next mail slides into its place: once this one
    -- is gone, or another stands there, one mail is done
    if j.only and (n ~= j.n or not M.IsMail(j.only, j.mail, true)) then M.Stop() return end
    for i = 1, n do
      local m = M.Header(i)
      -- (take one: only its own place in the list)
      if m and not M.skip[m.sig] and (not j.only or i == j.only) then
        if m.cod > 0 then Skip(m, "cash on delivery")
        elseif m.gm then Skip(m, "from a GM")
        elseif Wanted(m, j.kind) then
          local what, amount
          M.Touch(i)
          if m.money > 0 then
            GetInboxText(i)
            TakeInboxMoney(i)
            what, amount = "money", m.money
          elseif m.item and j.kind ~= "gold" and (not j.only or j.mail.item) then
            if j.full or M.FreeSlots() <= (tonumber(S().reserve) or 0) then
              j.full = true
              Skip(m, "bags full")
            else
              GetInboxText(i)
              TakeInboxItem(i)
              what = "item"
            end
          elseif not m.item and Deletable(m) then
            DeleteInboxItem(i)
            what = "delete"
          else
            M.skip[m.sig] = "kept"
          end
          if what then
            M.pending = { i = i, mail = m, what = what, amount = amount, count = m.count,
              state = State(i), limit = now + (tonumber(S().wait) or 2.5) }
            return
          end
        end
      end
    end
    M.Stop()
  end

  -- one mail, all of it (right-click a row, or the letter's Take button)
  -- (17 Nov 2026, user: "the mail box isnt letting me pay cods ... without needing to click twice") one click pays:
  -- the game's own window does the same, TakeInboxItem from its COD_CONFIRMATION box (FrameXML StaticPopup.lua)
  function M.PayCOD(i)
    local m = M.Header(i)
    if not m or m.cod <= 0 then return false end
    -- (30 Dec 2026) who may be paid, and the second click for those who want one (mail-history.lua)
    if M.history and not M.history.Pay(m) then return false end
    if m.cod > GetMoney() then
      if M.onNote then M.onNote("Not enough money to pay " .. M.Money(m.cod) .. ".") end
      return false
    end
    if GetInboxText then GetInboxText(i) end
    M.Touch(i)
    TakeInboxItem(i)
    if M.onNote then M.onNote("Paid " .. M.Money(m.cod) .. " for " .. (m.subject ~= "" and m.subject or "the item") .. ".") end
    return true
  end

  -- is the mail at i still the one m was made from? (taken: its gold may be out already)
  function M.IsMail(i, m, taken)
    local h = M.Header(i)
    if not h or h.sender ~= m.sender or h.subject ~= m.subject or h.cod ~= m.cod or (h.itemName or "") ~= (m.itemName or "") then return false end
    if h.money == m.money then return not (taken and M.job and M.job.gold > 0) end
    return taken and h.money == 0 or false
  end
  -- seen: the mail as the window showed it when it was clicked (the list may have moved since)
  function M.TakeOne(i, seen)
    local m = M.Header(i)
    if not m then return end
    if seen then
      if not M.IsMail(i, seen) then return end
      -- a double click never takes the twin that slid into the place of the first one
      if M.lastOne and M.lastOne.sig == m.sig and GetTime() - M.lastOne.at < .6 then return end
    end
    if m.cod > 0 then return M.PayCOD(i) end
    -- (5 Dec 2026, Lobo: "bought 9 GFPP ... clicked to grab one, the mail automatically grabs them all" then a
    -- disconnect) nine auction mails of one item have the same sig, so picking "the one" by sig took all nine. Now by
    -- its place in the list: only mail i, and the job ends once its item (or the empty letter) is done.
    M.job = { kind = "one", only = i, mail = m, n = GetInboxNumItems() or 0, gold = 0, items = 0, deleted = 0, skipped = 0, why = {} }
    M.skip = {}
  end

  -- ---------------------------------------------------------------- send

  -- items = { { bag = , slot = , link = } }; one mail each, the money (or cash on delivery) on the first
  function M.Send(to, subject, body, money, cod, items, codEach)
    if not M.open or M.sending then return end
    to = string.gsub(to or "", "^%s*(.-)%s*$", "%1")
    if to == "" then if M.onNote then M.onNote("Who to? Type a name.") end return end
    items = items or {}
    local n = table.getn(items)
    if (subject or "") == "" then
      subject = n > 0 and (GetContainerItemLink(items[1].bag, items[1].slot) and
        string.gsub(GetContainerItemLink(items[1].bag, items[1].slot), "^.-%[(.-)%].*$", "%1") or "Items") or "Hi"
    end
    local queue = {}
    if n == 0 then
      table.insert(queue, { subject = subject, body = body, money = money, cod = cod })
    else
      for k, it in ipairs(items) do
        it.sent = nil
        -- (the name GetSendMailItem() must report once this one is on the mail)
        it.name = it.link and string.gsub(it.link, "^.-%[(.-)%].*$", "%1") or nil
        table.insert(queue, { item = it, subject = n > 1 and (subject .. " (" .. k .. "/" .. n .. ")") or subject,
          body = k == 1 and body or "", money = k == 1 and money or 0, cod = (k == 1 or codEach) and cod or 0 })
      end
    end
    -- (anything left on the game's send mail from before goes back first)
    if ClearSendMail then ClearSendMail() end
    M.sending = { to = to, queue = queue, items = items, k = 1, sent = 0, skipped = 0 }
    if M.onChange then M.onChange() end
  end
  function M.StopSend(note)
    local s = M.sending
    M.sending = nil
    if ClearSendMail then ClearSendMail() end
    ClearCursor()
    -- (stopped part-way: the items that went come off the list, the rest stay to send again)
    if s and s.items then
      for k = table.getn(s.items), 1, -1 do
        if s.items[k].sent then table.remove(s.items, k) end
      end
    end
    if s and note then
      DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r mail: " .. note)
      if M.onNote then M.onNote(note) end
    end
    if M.onChange then M.onChange() end
  end
  function M.SendStep()
    local s = M.sending
    if not s or not M.open then return end
    local now = GetTime()
    if s.waiting then
      if now > s.waiting then M.StopSend("No answer from the mailbox; stopped after " .. s.sent .. " mails.") end
      return
    end
    if s.pause and now < s.pause then return end
    local total = table.getn(s.queue)
    -- (17 Nov 2026, user, twice: queued items, Send, only the first went - "they should ALL send INSTANTLY ... one
    -- press all mail goes".) As TurtleMail does it: the moment the server says a mail went (MAIL_SEND_SUCCESS), the
    -- next frame takes whatever is left on the send mail off, puts the next item on, checks GetSendMailItem() names
    -- it and sends - all in one go, no pauses. One mail per server answer is as fast as mail can go.
    local q = s.queue[s.k]
    if not q then
      M.AddName(s.to)
      local note = "Sent " .. s.sent .. (s.sent == 1 and " mail" or " mails") .. " to " .. s.to .. "."
      if s.skipped > 0 then
        note = note .. " " .. s.skipped .. (s.skipped == 1 and " item was" or " items were") .. " no longer in that bag slot."
      end
      M.StopSend(note)
      if M.onSent then M.onSent() end
      return
    end
    if q.item then
      local it = q.item
      if GetContainerItemLink(it.bag, it.slot) ~= it.link then
        -- (moved or gone since it was picked: skip it, not a wrong item; the end message counts it)
        s.k, s.lockAt, s.attachAt, s.skipped = s.k + 1, nil, nil, s.skipped + 1
        return
      end
      -- whatever is still on the send mail goes back first (the sent item's leftover, or a refused try)
      if GetSendMailItem() then
        ClearCursor()
        ClickSendMailItemButton()
        ClearCursor()
      end
      local _, _, locked = GetContainerItemInfo(it.bag, it.slot)
      if locked then
        -- (an item just taken back off the mail is locked a moment: the next frame tries again)
        s.lockAt = s.lockAt or now
        if now - s.lockAt > 4 then
          M.StopSend("That item stays locked in your bag; stopped after " .. s.sent .. " of " .. total .. " sent.")
        end
        return
      end
      s.lockAt = nil
      ClearCursor()
      PickupContainerItem(it.bag, it.slot)
      ClickSendMailItemButton()
      -- (the client refused it: it is back on the cursor; its UI error says why)
      if CursorHasItem and CursorHasItem() then ClearCursor() end
      local onMail = GetSendMailItem()
      if not onMail or (it.name and onMail ~= it.name) then
        s.attachAt = s.attachAt or now
        if now - s.attachAt > 4 then
          ClearCursor()
          M.StopSend("The item would not go on mail " .. s.k .. " of " .. total .. "; stopped after " .. s.sent .. " sent.")
        end
        return
      end
      s.attachAt = nil
    end
    -- (money or cash on delivery only when there is some, as TurtleMail: the client clears both after each mail)
    -- (20 Dec 2026, a player's report: 59g, sending 40g stopped with "not enough money") GetSendMailPrice counts money
    -- already on the mail, so it was counted twice: the postage is read with none on it, and the money goes on after
    local gold = (not (q.cod and q.cod > 0)) and q.money or 0
    SetSendMailMoney(0)
    M.postage = GetSendMailPrice and GetSendMailPrice() or 0
    local need = M.postage + gold
    if need > GetMoney() then
      M.StopSend("Not enough money: " .. M.Money(need) .. " needed with the postage.")
      return
    end
    if q.cod and q.cod > 0 then SetSendMailCOD(q.cod) elseif gold > 0 then SetSendMailMoney(gold) end
    s.waiting = now + 8
    SendMail(s.to, q.subject, q.body or "")
  end

  -- ---------------------------------------------------------------- events

  local ev = CreateFrame("Frame")
  M.ev = ev
  local function Tame()
    local f = rawget(_G, "MailFrame")
    -- (16 Nov 2026) only when our window really got built (M.onShow is set at its end): a window that failed
    -- to build must leave the game's mailbox working, not hide both
    if not f or f.pfOctoTamed or not M.Active() or not M.onShow then return end
    f.pfOctoTamed = true
    -- (its own opening goes; ours opens instead. MAIL_CLOSED still hides it if the player showed it.)
    f:UnregisterEvent("MAIL_SHOW")
  end
  M.Tame = Tame
  for _, e in ipairs({ "PLAYER_ENTERING_WORLD", "MAIL_SHOW", "MAIL_CLOSED", "MAIL_INBOX_UPDATE", "MAIL_SEND_SUCCESS",
    "MAIL_SEND_INFO_UPDATE", "UI_ERROR_MESSAGE", "MAIL_FAILED" }) do ev:RegisterEvent(e) end
  ev:SetScript("OnEvent", function()
    if event == "PLAYER_ENTERING_WORLD" then
      Tame()
      M.NoteAlt()
      return
    end
    if not M.Active() then return end
    if event == "MAIL_SHOW" then
      Tame()
      M.open = true
      M.skip = {}
      if M.history then M.history.Install() end
      if CheckInbox then CheckInbox() end
      -- fresh guild online marks and friends for the name list
      if GuildRoster and IsInGuild and IsInGuild() then GuildRoster() end
      if ShowFriends then ShowFriends() end
      M.people = nil
      if M.onShow then M.onShow() end
    elseif event == "MAIL_CLOSED" then
      M.open = false
      M.people = nil -- (the name list: made again when the mailbox opens)
      local s = M.sending
      if s then
        M.StopSend("Mailbox closed: sent " .. s.sent .. " of " .. table.getn(s.queue) .. (s.waiting and " (the last one may have gone too)." or "."))
      end
      M.job, M.pending, M.sending = nil, nil, nil
      M.known, M.touched = {}, nil -- (the marks go with the visit)
      if M.onHide then M.onHide() end
    elseif event == "MAIL_INBOX_UPDATE" then
      M.dirty = true
    elseif event == "MAIL_SEND_SUCCESS" then
      local s = M.sending
      if s and s.waiting then
        s.waiting = nil
        s.sent = s.sent + 1
        local q = s.queue[s.k]
        if q and q.item then q.item.sent = true end
        -- (the next mail goes on the very next frame: SendStep)
        s.k, s.pause, s.fails = s.k + 1, nil, 0
      end
      M.dirty = true
    elseif event == "MAIL_FAILED" then
      -- (a mail the server would not take: the same one is tried again half a second later, twice at most,
      -- before the run stops - one refusal no longer ends a whole run)
      local s = M.sending
      if s and s.waiting then
        s.waiting = nil
        s.fails = (s.fails or 0) + 1
        if s.fails > 2 then
          M.StopSend("The mail did not go (" .. s.sent .. " sent before it).")
        else
          s.pause = GetTime() + .5
        end
      end
    elseif event == "UI_ERROR_MESSAGE" then
      local p = M.pending
      if p and (arg1 == ERR_INV_FULL or arg1 == ERR_ITEM_MAX_COUNT or arg1 == ERR_ITEM_LOCKED
        or (ERR_MAIL_DATABASE_ERROR and arg1 == ERR_MAIL_DATABASE_ERROR)) then
        -- (the marks case: "You can't carry any more of those" - that mail waits, the rest goes on)
        if arg1 == ERR_INV_FULL and M.job then M.job.full = true end
        local why = arg1 == ERR_ITEM_MAX_COUNT and "you hold the most of" or (arg1 == ERR_INV_FULL and "bags full" or "refused")
        if M.job and M.job.queue then M.LeftMail(M.job, why) else Skip(p.mail, why) end
        M.pending = nil
      elseif M.sending and M.sending.waiting and (arg1 == ERR_MAIL_TO_SELF or arg1 == ERR_PLAYER_WRONG_FACTION
        or arg1 == ERR_MAIL_TARGET_NOT_FOUND or arg1 == ERR_MAIL_REACHED_CAP or arg1 == ERR_NOT_ENOUGH_MONEY) then
        M.StopSend(arg1 .. " (sent " .. M.sending.sent .. " of " .. table.getn(M.sending.queue) .. ")")
      end
    end
  end)
  pfUI.api.libclient.Every(ev, .05, function()
    if not M.open then return end
    if M.job then M.Step() end
    if M.sending then M.SendStep() end
  end)
end)
