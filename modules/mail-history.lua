if UpsiUI_Skip then return end pfUI:RegisterModule("mail-history", "vanilla", function ()
  -- UpsiUI :: mail history and C.O.D. rules for our own mailbox (modules/mail.lua, mail-window.lua), 30 Dec 2026
  --
  -- Mail history and C.O.D. rules: Powered by Postie · Created by Apollyx
  -- https://octowow.st/git/vibraloop/Postie-1.12
  -- Adapted from Postie 0.6.2 (Core\History.lua, UI\COD.lua) with Apollyx's permission: UPSIUI-PERMISSION.txt in Postie's
  -- zip. The credit and the link stay on the History page, the Mail settings, the About page and in the README.
  --
  -- Nothing here runs, and nothing is wrapped, before the first visit to a mailbox with our own window (Postie or another
  -- mail add-on switched on: never).
  local M = pfUI.mail
  if not M then return end
  local H = { KEEP = 7 * 24 * 60 * 60, MAX = 500, waits = {}, url = "https://octowow.st/git/vibraloop/Postie-1.12",
    credit = "Mail history and C.O.D. rules: Powered by Postie · Created by Apollyx" }
  M.history = H
  local function S() return C.mail end
  function H.On() return S().history == "1" end
  local function Say(text)
    DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r mail: " .. text)
  end

  -- ---------------------------------------------------------------- C.O.D. rules

  -- "Bob, anna" -> { bob = "Bob", anna = "Anna" }
  local function ParseNames(text)
    local out = {}
    for n in string.gfind(text or "", "[^%s,;#]+") do
      if string.len(n) <= 24 and not string.find(n, "[%d%c|]") then
        n = string.upper(string.sub(n, 1, 1)) .. string.sub(n, 2)
        out[string.lower(n)] = n
      end
    end
    return out
  end
  local LISTS = { ok = "codok", no = "codno" }
  local function Names(which, make)
    local st = M.Store()
    if make then st[LISTS[which]] = st[LISTS[which]] or {} end
    return st[LISTS[which]] or {}
  end
  function H.ListText(which)
    local t = {}
    for _, n in pairs(Names(which)) do table.insert(t, n) end
    table.sort(t)
    return table.concat(t, ", ")
  end
  function H.SetList(which, text)
    M.Store()[LISTS[which]] = ParseNames(text)
    if M.onChange then M.onChange() end
  end
  function H.Has(which, name) return type(name) == "string" and Names(which)[string.lower(name)] ~= nil end
  function H.Put(which, name, on)
    if type(name) ~= "string" or name == "" or name == "?" then return end
    Names(which, true)[string.lower(name)] = on and name or nil
    -- (a name is on one list only)
    if on then Names(which == "ok" and "no" or "ok", true)[string.lower(name)] = nil end
    if M.onChange then M.onChange() end
  end
  -- friends and guild as a list of names, read again after 5 seconds
  local known, knownAt
  local function Known()
    if known and GetTime() - knownAt < 5 then return known end
    known, knownAt = { friend = {}, guild = {} }, GetTime()
    for i = 1, (GetNumFriends and GetNumFriends() or 0) do
      local n = GetFriendInfo(i)
      if type(n) == "string" then known.friend[string.lower(n)] = true end
    end
    if IsInGuild and IsInGuild() and GetNumGuildMembers then
      for i = 1, (GetNumGuildMembers(true) or 0) do
        local n = GetGuildRosterInfo(i)
        if type(n) == "string" then known.guild[string.lower(n)] = true end
      end
    end
    return known
  end
  function H.Forget() known = nil end
  -- may a cash on delivery from this sender be paid? -> true / false, why
  function H.MayPay(name)
    if H.Has("no", name) then return false, "you blocked this sender" end
    if S().codblock ~= "1" then return true end
    if H.Has("ok", name) then return true, "on your allowed list" end
    if type(name) == "string" then
      local low = string.lower(name)
      if S().codalts ~= "0" then
        for n in pairs(M.Store().alts or {}) do if string.lower(n) == low then return true, "your alt" end end
      end
      local k = Known()
      if S().codfriends ~= "0" and k.friend[low] then return true, "friend" end
      if S().codguild ~= "0" and k.guild[low] then return true, "guild" end
    end
    return false, "you do not know this sender"
  end
  -- M.PayCOD asks here before a payment. false = not now (the reason is on the screen)
  function H.Pay(m)
    local ok, why = H.MayPay(m.sender)
    if not ok then
      local text = "C.O.D. from " .. m.sender .. " not paid: " .. why .. "."
      if M.onNote then M.onNote(text) else Say(text) end
      return false
    end
    if S().codask == "1" then
      local a = H.ask
      if a and GetTime() < a.till and a.i == m.i and M.IsMail(m.i, a.mail) then H.ask = nil return true end
      H.ask = { i = m.i, mail = m, till = GetTime() + 5 }
      if M.onNote then
        M.onNote("Click again within 5 s to pay " .. M.Money(m.cod) .. " to " .. m.sender .. ".")
      end
      return false
    end
    return true
  end

  -- ---------------------------------------------------------------- history: what is kept

  -- pfUI_cache.mailhistory["Realm-Name"] = { { at, dir = "in" | "out" | "back", who, subj, item, n, gold, paid, post, cod }... }
  local function Key() return (GetRealmName and GetRealmName() or "?") .. "-" .. (UnitName("player") or "?") end
  function H.Rows()
    local all = pfUI_cache and pfUI_cache.mailhistory
    return type(all) == "table" and all[Key()] or {}
  end
  -- older than seven days goes, for every character; never more than MAX lines each
  function H.Prune()
    local all = pfUI_cache and pfUI_cache.mailhistory
    if type(all) ~= "table" then return end
    local cut = time() - H.KEEP
    local fresh = {}
    for key, rows in pairs(all) do
      local kept = {}
      if type(rows) == "table" then
        local first = math.max(1, table.getn(rows) - H.MAX + 1)
        for k = first, table.getn(rows) do
          local r = rows[k]
          if type(r) == "table" and type(r.at) == "number" and r.at > cut then table.insert(kept, r) end
        end
      end
      if kept[1] then fresh[key] = kept end
    end
    pfUI_cache.mailhistory = fresh
  end
  function H.Record(row)
    if not H.On() then return end
    pfUI_cache = pfUI_cache or {}
    pfUI_cache.mailhistory = pfUI_cache.mailhistory or {}
    local key = Key()
    local rows = pfUI_cache.mailhistory[key] or {}
    pfUI_cache.mailhistory[key] = rows
    row.at = time()
    table.insert(rows, row)
    if table.getn(rows) > H.MAX then table.remove(rows, 1) end
    if M.ui and M.ui.tab == "history" and M.onChange then M.onChange() end
  end
  -- newest first; what = part of a name, item or subject; dir = "in" | "out" | nil
  function H.Search(what, dir)
    what = string.lower(what or "")
    local cut, out, rows = time() - H.KEEP, {}, H.Rows()
    for k = table.getn(rows), 1, -1 do
      local r = rows[k]
      if r.at > cut and (not dir or (dir == "in") == (r.dir == "in"))
        and (what == "" or string.find(string.lower((r.who or "") .. "\n" .. (r.item or "") .. "\n" .. (r.subj or "")), what, 1, true)) then
        table.insert(out, r)
      end
    end
    return out
  end

  -- ---------------------------------------------------------------- history: what happened

  -- A line is written only once the game shows that it happened: the gold or the item is out of that mail, or the mail is
  -- gone. Every mail has its own record (M.Follow), so several on their way at once are told apart.
  local ev
  local function Wait(i, what, row)
    if not H.On() then return end
    H.Check()
    local rec
    for _, m in ipairs(M.List()) do if m.i == i then rec = m.rec end end
    if not rec then return end
    M.Touch(i)
    -- (the same mail clicked twice before the game answered)
    for _, w in ipairs(H.waits) do if w.rec == rec and w.what == what then return end end
    table.insert(H.waits, { rec = rec, what = what, row = row, till = GetTime() + 10 })
    ev:Show()
  end
  function H.Check()
    if not H.waits[1] then return end
    local by, now, left = {}, GetTime(), {}
    for _, m in ipairs(M.List()) do by[m.rec] = m end
    local done = {}
    for _, w in ipairs(H.waits) do
      local m = by[w.rec]
      local ok
      if m then
        w.gone = nil
        ok = (w.what == "money" and m.money == 0) or (w.what == "item" and not m.item)
      else
        -- (the list can be empty for a moment while it loads: gone counts when it stays gone)
        w.gone = w.gone or now
        ok = now - w.gone >= .3
      end
      if ok then table.insert(done, w.row)
      elseif now < w.till then table.insert(left, w) end
    end
    H.waits = left
    for _, row in ipairs(done) do H.Record(row) end
  end
  -- something else is done to this mail: what was still open on it did not happen
  local function Drop(i)
    H.Check()
    for k = table.getn(H.waits), 1, -1 do
      if H.waits[k].rec.i == i then table.remove(H.waits, k) end
    end
  end

  local function Wrap(name, before)
    local old = rawget(_G, name)
    if type(old) ~= "function" then return end
    _G[name] = function(a, b, c)
      if M.open and M.Active() and before(a, b, c) == false then return end
      return old(a, b, c)
    end
  end
  -- at the first MAIL_SHOW of our own mailbox (mail.lua)
  function H.Install()
    H.Forget()
    if H.installed then return end
    H.installed = true
    H.Prune()
    ev = CreateFrame("Frame")
    H.ev = ev
    ev:Hide()
    for _, e in ipairs({ "MAIL_INBOX_UPDATE", "MAIL_SEND_SUCCESS", "MAIL_FAILED", "MAIL_CLOSED" }) do ev:RegisterEvent(e) end
    ev:SetScript("OnEvent", function()
      if event == "MAIL_INBOX_UPDATE" then H.Check()
      elseif event == "MAIL_SEND_SUCCESS" then
        local row = H.out
        H.out = nil
        if row then H.Record(row) end
      elseif event == "MAIL_FAILED" then H.out = nil
      else
        H.Check()
        H.waits, H.out, H.ask = {}, nil, nil
      end
    end)
    -- (shown only while something is on its way)
    ev:SetScript("OnUpdate", function()
      local now = GetTime()
      if (this.next or 0) > now then return end
      this.next = now + .2
      H.Check()
      if not H.waits[1] then this:Hide() end
    end)

    Wrap("TakeInboxItem", function(i)
      local m = M.Header(i)
      if not m then return end
      -- (the game's own window and its question box pay through here too)
      if m.cod > 0 then
        local ok, why = H.MayPay(m.sender)
        if not ok then
          Say("C.O.D. from " .. m.sender .. " not paid: " .. why .. ".")
          return false
        end
      end
      if m.item then
        Wait(i, "item", { dir = "in", who = m.sender, subj = m.subject, item = m.itemName or "?", n = m.count, paid = m.cod > 0 and m.cod or nil })
      end
    end)
    Wrap("TakeInboxMoney", function(i)
      local m = M.Header(i)
      if m and m.money > 0 then Wait(i, "money", { dir = "in", who = m.sender, subj = m.subject, gold = m.money }) end
    end)
    Wrap("ReturnInboxItem", function(i)
      Drop(i)
      local m = M.Header(i)
      if m then
        Wait(i, "return", { dir = "back", who = m.sender, subj = m.subject, item = m.item and (m.itemName or "?") or nil,
          n = m.count, gold = m.money > 0 and m.money or nil })
      end
    end)
    Wrap("DeleteInboxItem", function(i) Drop(i) end)
    Wrap("SendMail", function(to, subject)
      H.out = nil
      if not H.On() then return end
      local item, _, n = GetSendMailItem()
      local s, gold, cod, post = M.sending, 0, 0, nil
      local q = s and s.queue[s.k]
      if q then
        cod = q.cod or 0
        gold, post = cod > 0 and 0 or (q.money or 0), M.postage
      else
        cod = GetSendMailCOD and GetSendMailCOD() or 0
        gold = GetSendMailMoney and GetSendMailMoney() or 0
        if cod > 0 then gold = 0 end
        -- (the game's price has the money on the mail in it)
        post = GetSendMailPrice and GetSendMailPrice() or 0
        if post > gold then post = post - gold end
      end
      H.out = { dir = "out", who = to, subj = subject, item = item or nil, n = n, gold = gold > 0 and gold or nil,
        cod = cod > 0 and cod or nil, post = post }
    end)
  end

  -- ---------------------------------------------------------------- the History page of the window

  local ROWS, ROWH = 10, 40
  function H.Build(UI, page)
    if H.page then return end
    H.page = page
    local Text, Btn, Box, Flat = UI.kit.Text, UI.kit.Btn, UI.kit.Box, UI.kit.Flat
    local head = Text(page, 12)
    head:SetPoint("TOPLEFT", page, "TOPLEFT", 2, -6)
    head:SetText("Search:")
    head:SetTextColor(.98, .82, .3)
    page.find = Box(page, 220)
    page.find:SetPoint("TOPLEFT", page, "TOPLEFT", 64, -2)
    page.find:SetScript("OnTextChanged", function() H.top = 0 UI.Refresh() end)
    page.count = Text(page, 12)
    page.count:SetPoint("LEFT", page.find, "RIGHT", 12, 0)
    page.count:SetTextColor(.6, .6, .62)
    H.dirBtn = {}
    local prev
    for _, d in ipairs({ { "out", "Sent" }, { "in", "Received" }, { "all", "Everything" } }) do
      local dir = d[1]
      local b = Btn(page, d[2], 84, function() H.dir = dir H.top = 0 UI.Refresh() end)
      if prev then b:SetPoint("RIGHT", prev, "LEFT", -4, 0) else b:SetPoint("TOPRIGHT", page, "TOPRIGHT", 0, -2) end
      prev = b
      H.dirBtn[dir] = b
    end
    local list = CreateFrame("Frame", nil, page)
    page.list = list
    list:SetPoint("TOPLEFT", page, "TOPLEFT", 0, -30)
    list:SetPoint("TOPRIGHT", page, "TOPRIGHT", 0, -30)
    list:SetHeight(ROWS * ROWH + 4)
    Flat(list, 1, .18)
    list:SetBackdropColor(.03, .03, .04, 1)
    list:EnableMouseWheel(true)
    list:SetScript("OnMouseWheel", function() H.top = (H.top or 0) - arg1 * 3 UI.Refresh() end)
    page.empty = Text(list, 13, "CENTER")
    page.empty:SetPoint("CENTER", list, "CENTER", 0, 20)
    page.empty:SetWidth(560)
    page.empty:SetTextColor(.6, .6, .62)
    page.start = Btn(list, "Switch the history on", 170, function() S().history = "1" UI.Refresh() end)
    page.start:SetPoint("TOP", page.empty, "BOTTOM", 0, -12)
    H.lines = {}
    for r = 1, ROWS do
      local row = CreateFrame("Frame", nil, list)
      row:SetHeight(ROWH - 2)
      row:SetPoint("TOPLEFT", list, "TOPLEFT", 2, -2 - (r - 1) * ROWH)
      row:SetPoint("TOPRIGHT", list, "TOPRIGHT", -2, -2 - (r - 1) * ROWH)
      row.bg = row:CreateTexture(nil, "BACKGROUND")
      row.bg:SetAllPoints(row)
      row.bg:SetTexture("Interface\\Buttons\\WHITE8X8")
      row.bg:SetVertexColor(1, 1, 1, math.mod(r, 2) == 0 and .025 or 0)
      row.when = Text(row, 12)
      row.when:SetPoint("TOPLEFT", row, "TOPLEFT", 8, -4)
      row.when:SetTextColor(.75, .75, .78)
      row.dir = Text(row, 12)
      row.dir:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 8, 4)
      row.who = Text(row, 13)
      row.who:SetPoint("TOPLEFT", row, "TOPLEFT", 120, -4)
      row.who:SetWidth(330)
      row.what = Text(row, 12)
      row.what:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 120, 4)
      row.what:SetWidth(330)
      row.what:SetTextColor(.85, .85, .85)
      row.cash = Text(row, 12, "RIGHT")
      row.cash:SetPoint("TOPRIGHT", row, "TOPRIGHT", -8, -4)
      row.more = Text(row, 11, "RIGHT")
      row.more:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -8, 4)
      row.more:SetTextColor(.6, .6, .62)
      H.lines[r] = row
    end
    page.credit = Text(page, 12)
    page.credit:SetPoint("TOPLEFT", list, "BOTTOMLEFT", 2, -12)
    page.credit:SetText(H.credit)
    page.credit:SetTextColor(.98, .82, .3)
    page.link = Btn(page, "Postie's page", 110, H.Link, "Copies the link to Postie, the mail add-on by Apollyx: " .. H.url)
    page.link:SetPoint("TOPRIGHT", list, "BOTTOMRIGHT", 0, -7)
  end
  function H.Link()
    if pfUI.chat and pfUI.chat.urlcopy then pfUI.chat.urlcopy.CopyText(H.url) else Say(H.url) end
  end
  local DIR = { ["in"] = "|cff70d080Received|r", out = "|cff6fb8ffSent|r", back = "|cffffa060Sent back|r" }
  function H.Refresh()
    local page = H.page
    if not page then return end
    local dir = H.dir ~= "all" and H.dir or nil
    for k, b in pairs(H.dirBtn) do b.Lit(k == (dir or "all")) end
    local found = H.Search(page.find:GetText(), dir)
    local n = table.getn(found)
    H.top = math.max(0, math.min(H.top or 0, math.max(0, n - ROWS)))
    page.count:SetText(n .. (n == 1 and " entry" or " entries"))
    if n == 0 then
      page.empty:SetText(not H.On() and "The mail history is off. On: what you send and receive is kept for seven days, on this PC only."
        or (page.find:GetText() or "") ~= "" and "Nothing found in the last seven days."
        or "Nothing yet. What you send and receive from now on is listed here for seven days.")
      page.empty:Show()
    else page.empty:Hide() end
    if n == 0 and not H.On() then page.start:Show() else page.start:Hide() end
    for r, row in ipairs(H.lines) do
      local e = found[H.top + r]
      if e then
        row.when:SetText(date("%d.%m.  %H:%M", e.at))
        row.dir:SetText(DIR[e.dir] or "")
        row.who:SetText(e.who or "")
        row.what:SetText(e.item and (e.item .. ((e.n or 1) > 1 and (" x" .. e.n) or "")) or e.subj or "")
        local cash = ""
        if e.gold then cash = (e.dir == "in" and "|cff70d080+|r " or "|cffff8060-|r ") .. M.Money(e.gold)
        elseif e.paid then cash = "|cffff8060-|r " .. M.Money(e.paid)
        elseif e.cod then cash = "C.O.D. " .. M.Money(e.cod) end
        -- (gold sent back was never yours)
        if e.dir == "back" and e.gold then cash = M.Money(e.gold) end
        row.cash:SetText(cash)
        row.more:SetText(e.paid and "Paid on delivery" or e.post and e.post > 0 and ("Postage: " .. M.Money(e.post)) or "")
        row:Show()
      else row:Hide() end
    end
  end
end)
