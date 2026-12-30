-- pfUI Octo: the mailbox (modules/mail.lua), run by tests\run.lua: sending with items never stalls, the name search
local ok = octo_ok
local M = pfUI.mail
ok(M and M.Send and M.SendStep and M.Names and M.People, "mail engine loaded (pfUI.mail)")
if not (M and M.SendStep and M.People) then return end

-- (16 Nov 2026, user: "when i right click the mailbox it does nothing") opening the mailbox shows our window
do
  local onEv = M.ev and M.ev:GetScript("OnEvent")
  ok(M.Active and M.Active(), "mail window active (no other mail add-on)")
  ok(pfUI.mail.ui and not pfUI.mail.ui.frame, "mail window: nothing made before the first mailbox")
  local okShow, err = pcall(function()
    _G.event = "MAIL_SHOW"
    onEv()
  end)
  ok(okShow, "MAIL_SHOW runs without an error: " .. tostring(err))
  ok(pfUI.mail.ui.frame ~= nil, "mail window built (pfMail)")
  ok(_G.pfMail and _G.pfMail:IsShown(), "MAIL_SHOW shows the window")
  ok(_G.pfMail:GetFrameStrata() == "MEDIUM", "the mail window is under open bags (26 Dec 2026, Lobo)")
  local okSend, err2 = pcall(function() pfUI.mail.ui.Open("send") end)
  ok(okSend, "the Send tab opens without an error: " .. tostring(err2))
  _G.event = "MAIL_CLOSED"
  pcall(onEv)
end

-- script handlers the 1.12 client does not have (checked against WoW.exe): setting one errors in game, the
-- test mock takes anything (16 Nov 2026: OnArrowPressed stopped the mail window from being built)
do
  local NOT_112 = { "OnArrowPressed", "OnCursorChanged", "OnEnable", "OnDisable", "OnAttributeChanged" }
  local bad = {}
  local p = io.popen and io.popen('dir /b "' .. string.gsub(DIR, "/", "\\") .. '\\modules\\*.lua"')
  if p then
    for name in p:lines() do
      local fh = io.open(DIR .. "/modules/" .. name, "r")
      if fh then
        local src = fh:read("*a")
        fh:close()
        for _, s in ipairs(NOT_112) do
          if string.find(src, 'SetScript%(%s*"' .. s .. '"') then table.insert(bad, name .. ": " .. s) end
        end
      end
    end
    p:close()
    ok(table.getn(bad) == 0, "no module sets a script 1.12 lacks" .. (bad[1] and (": " .. table.concat(bad, ", ")) or ""))
  end
end

local keep = {}
for _, k in ipairs({ "GetTime", "GetContainerItemInfo", "GetContainerItemLink", "GetSendMailItem", "PickupContainerItem",
  "ClickSendMailItemButton", "ClearCursor", "SetSendMailCOD", "SetSendMailMoney", "GetSendMailPrice", "GetMoney", "SendMail",
  "ClearSendMail", "UnitName", "GetNumRaidMembers", "GetNumPartyMembers", "GetNumFriends", "GetFriendInfo", "IsInGuild",
  "GetNumGuildMembers", "GetGuildRosterInfo", "pfUI_playerDB", "CursorHasItem", "event", "arg1",
  "ERR_MAIL_TARGET_NOT_FOUND" }) do keep[k] = rawget(_G, k) end
local now = 100
_G.GetTime = function() return now end
_G.CursorHasItem = function() return false end
-- (Lobo, 16 Nov 2026) the item is attached, so the bag shows it locked: the mail must still go
local attached, sent, locked = nil, 0, false
_G.GetContainerItemInfo = function() return "tex", 1, locked end
_G.GetContainerItemLink = function() return "|cffffffff|Hitem:2589:0:0:0|h[Linen Cloth]|h|r" end
_G.GetSendMailItem = function() return attached end
_G.PickupContainerItem = function() end
_G.ClickSendMailItemButton = function() attached = "Linen Cloth" locked = true end
_G.ClearCursor = function() end
_G.SetSendMailCOD = function() end
_G.SetSendMailMoney = function() end
_G.GetSendMailPrice = function() return 30 end
_G.GetMoney = function() return 100000 end
_G.SendMail = function() sent = sent + 1 attached = nil end
_G.ClearSendMail = function() attached = nil end
M.open, M.sending = true, nil
M.Send("Bob", "", "", 0, 0, { { bag = 0, slot = 1, link = GetContainerItemLink(0, 1) } })
for _ = 1, 30 do
  now = now + .15
  M.SendStep()
end
ok(sent == 1, "an attached (locked) item is sent, not waited on for ever (sent " .. sent .. ")")
-- an item that never goes on the mail stops with a message within a few seconds
M.sending = nil
_G.ClickSendMailItemButton = function() end
attached, sent, locked = nil, 0, false
M.Send("Bob", "x", "", 0, 0, { { bag = 0, slot = 1, link = GetContainerItemLink(0, 1) } })
for _ = 1, 60 do
  now = now + .15
  M.SendStep()
end
ok(sent == 0 and M.sending == nil, "an item that will not attach stops the send with a message")

-- (20 Dec 2026, a player's report: 59g, 40g would not go) the game's price includes money already on the mail
do
  local on, cod, went = 0, 0, nil
  local setM, setC, price, purse, send = SetSendMailMoney, SetSendMailCOD, GetSendMailPrice, GetMoney, SendMail
  _G.SetSendMailMoney = function(c) on = c end
  _G.SetSendMailCOD = function(c) cod = c end
  _G.GetSendMailPrice = function() return 30 + on end
  _G.GetMoney = function() return 590000 end
  _G.SendMail = function() went = on end
  local function Try(money, left)
    M.sending, went, on = nil, nil, left or 0
    M.Send("Bob", "gold", "", money, 0, {})
    for _ = 1, 3 do now = now + .15 M.SendStep() end
    M.sending = nil
    return went
  end
  ok(Try(400000) == 400000, "40g of 59g goes")
  ok(Try(589970) == 589970, "all of it but the postage goes")
  ok(Try(589971) == nil and on == 0, "one copper too much is stopped, with no gold left on the mail")
  ok(Try(400000, 400000) == 400000, "gold left on the mail by an earlier try is not counted")
  _G.SetSendMailMoney, _G.SetSendMailCOD, _G.GetSendMailPrice, _G.GetMoney, _G.SendMail = setM, setC, price, purse, send
end

-- (17 Nov 2026, user: 16 items queued, only the first went) many items: every one goes, one mail each, even
-- when the client still shows the sent item on the mail for a moment after MAIL_SEND_SUCCESS
do
  local onEv = M.ev:GetScript("OnEvent")
  local LINEN = "|cffffffff|Hitem:2589:0:0:0|h[Linen Cloth]|h|r"
  local bag = { LINEN, LINEN, "|cffffffff|Hitem:2592:0:0:0|h[Wool Cloth]|h|r", LINEN }
  local cursor, onMail, staleUntil, mailed = nil, nil, 0, {}
  _G.GetContainerItemLink = function(b, s) return bag[s] end
  _G.GetContainerItemInfo = function(b, s) if bag[s] then return "tex", 20, onMail == s end end
  _G.PickupContainerItem = function(b, s) cursor = s end
  _G.CursorHasItem = function() return cursor ~= nil end
  _G.ClearCursor = function() cursor = nil end
  _G.GetSendMailItem = function()
    if onMail then return (string.gsub(bag[onMail], "^.-%[(.-)%].*$", "%1")) end
    if now < staleUntil then return "Linen Cloth" end
  end
  _G.ClickSendMailItemButton = function()
    if cursor then onMail, cursor = cursor, nil
    elseif onMail then cursor, onMail = onMail, nil
    elseif now < staleUntil then staleUntil = 0 end
  end
  _G.ClearSendMail = function() onMail = nil end
  local function success()
    local s = onMail
    onMail = nil
    if s then bag[s] = nil end
    _G.event = "MAIL_SEND_SUCCESS"
    onEv()
  end
  _G.SendMail = function()
    table.insert(mailed, onMail or 0)
    sent = sent + 1
    success()
    -- (the client still shows the sent item on the mail for a second)
    staleUntil = now + 1
  end
  local function run()
    for _ = 1, 300 do
      now = now + .15
      M.SendStep()
      if not M.sending then return end
    end
  end
  sent, M.sending = 0, nil
  local items = {}
  for s = 1, 4 do table.insert(items, { bag = 0, slot = s, link = bag[s] }) end
  M.Send("Bob", "", "", 0, 0, items)
  run()
  ok(sent == 4 and table.concat(mailed, ",") == "1,2,3,4" and M.sending == nil,
    "4 items: 4 mails, each with its own item (" .. table.concat(mailed, ",") .. ")")

  -- (17 Nov 2026) no pauses: right after a mail went, the next is attached and sent on the very next step
  bag = { LINEN, LINEN, LINEN }
  items = {}
  for s = 1, 3 do table.insert(items, { bag = 0, slot = s, link = bag[s] }) end
  staleUntil, mailed, sent = 0, {}, 0
  M.Send("Bob", "", "", 0, 0, items)
  for _ = 1, 3 do M.SendStep() end
  ok(sent == 3, "3 mails in 3 steps - one per server answer, no waiting (" .. sent .. ")")
  for _ = 1, 3 do M.SendStep() end
  M.sending = nil
  -- a mail the server refuses once (MAIL_FAILED) is tried again; the run goes on
  bag = { LINEN, LINEN, LINEN }
  items = {}
  for s = 1, 3 do table.insert(items, { bag = 0, slot = s, link = bag[s] }) end
  staleUntil, mailed, sent = 0, {}, 0
  local failedOnce
  _G.SendMail = function()
    if onMail == 2 and not failedOnce then
      failedOnce = true
      _G.event = "MAIL_FAILED"
      onEv()
      return
    end
    table.insert(mailed, onMail or 0)
    sent = sent + 1
    success()
  end
  M.Send("Bob", "", "", 0, 0, items)
  run()
  ok(failedOnce and sent == 3 and table.concat(mailed, ",") == "1,2,3" and M.sending == nil,
    "a mail refused once is tried again and the rest still go (" .. table.concat(mailed, ",") .. ")")

  -- a refused mail stops the run with a message; the sent item leaves the list, the rest stay
  bag = { LINEN, LINEN, LINEN }
  items = {}
  for s = 1, 3 do table.insert(items, { bag = 0, slot = s, link = bag[s] }) end
  staleUntil, mailed = 0, {}
  local n = 0
  _G.ERR_MAIL_TARGET_NOT_FOUND = "Cannot find player"
  _G.SendMail = function()
    n = n + 1
    table.insert(mailed, onMail or 0)
    if n == 1 then success() return end
    _G.event, _G.arg1 = "UI_ERROR_MESSAGE", ERR_MAIL_TARGET_NOT_FOUND
    onEv()
  end
  M.Send("Bob", "", "", 0, 0, items)
  run()
  ok(M.sending == nil and n == 2 and table.getn(items) == 2 and items[1].slot == 2,
    "a refused mail stops the run; the sent item leaves the list, the rest stay (" .. table.getn(items) .. " left)")

  -- the mailbox closing mid-run stops it
  _G.SendMail = function() end
  M.Send("Bob", "", "", 0, 0, { { bag = 0, slot = 2, link = bag[2] } })
  for _ = 1, 5 do now = now + .15 M.SendStep() end
  _G.event = "MAIL_CLOSED"
  onEv()
  ok(M.sending == nil and not M.open, "closing the mailbox stops a run")
  M.open = true
  -- (the finished run noted "Bob" as someone you mail: off again for the name tests below)
  local st = M.Store()
  st.names.Bob = nil
  if st.count then st.count.Bob = nil end
  M.people = nil
end

-- names: guild, friends, seen people; starts-with first, online first
_G.UnitName = function(u) if u == "player" then return "Me" end end
_G.GetNumRaidMembers = function() return 0 end
_G.GetNumPartyMembers = function() return 0 end
_G.GetNumFriends = function() return 1 end
_G.GetFriendInfo = function() return "Bobby", 60, "Mage", "Orgrimmar", false end
_G.IsInGuild = function() return true end
_G.GetNumGuildMembers = function() return 2 end
local g = { { "Bobo", "Warrior", true }, { "Abob", "Priest", true } }
_G.GetGuildRosterInfo = function(i) return g[i][1], "", 0, 60, g[i][2], "", "", "", g[i][3] end
_G.pfUI_playerDB = { Bobsled = { class = "ROGUE" } }
local list = M.Names("bob")
local names = {}
for _, e in ipairs(list) do table.insert(names, e.name) end
local s = table.concat(names, ",")
ok(names[1] == "Bobby" and names[2] == "Bobo" and string.find(s, "Bobby") and string.find(s, "Bobsled") and names[table.getn(names)] == "Abob",
  "names: friend, then guildie, friends and seen people, 'holds it' after 'starts with' (" .. s .. ")")
ok(list[2].class == "WARRIOR" and list[2].online and list[2].tag == "guild" and list[1].tag == "friend", "a name carries class, online and where it is from")
-- alts first, then people you mail (most often first); an empty box lists just those
local st = M.Store()
local oldNames, oldCount, oldAlts = st.names, st.count, st.alts
st.alts = { Bobalt = "PALADIN" }
st.names, st.count = { Bobmail = 1000, Bobrare = 900 }, { Bobmail = 9, Bobrare = 1 }
M.people = nil
list = M.Names("bob")
ok(list[1].name == "Bobalt" and list[1].tag == "alt" and list[2].name == "Bobmail" and list[3].name == "Bobrare",
  "typed: your alt first, then the people you mail most (" .. list[1].name .. ", " .. list[2].name .. ")")
list = M.Names("")
ok(table.getn(list) == 3 and list[1].name == "Bobalt", "an empty To box lists your alts and the people you mail")
st.names, st.count, st.alts = oldNames, oldCount, oldAlts

for k, v in pairs(keep) do _G[k] = v end
M.open, M.sending, M.people = nil, nil, nil

-- (17 Nov 2026) cash on delivery: one click pays, as the game's own COD box does (TakeInboxItem)
do
  local k2 = {}
  for _, k in ipairs({ "GetInboxHeaderInfo", "GetInboxItem", "GetInboxNumItems", "GetInboxText", "TakeInboxItem", "GetMoney" }) do k2[k] = rawget(_G, k) end
  local took, money = {}, 1000
  _G.GetInboxNumItems = function() return 1 end
  _G.GetInboxHeaderInfo = function(i) return "pack", "stat", "Shemp", "4x Dense Stone", 0, 6000, 2, 1, 1, nil, 1, 1 end
  _G.GetInboxItem = function() return "Dense Stone", "tex", 4, 1 end
  _G.GetInboxText = function() return "C.O.D. delivery" end
  _G.TakeInboxItem = function(i) table.insert(took, i) end
  _G.GetMoney = function() return money end
  local notes = {}
  local oldNote = M.onNote
  M.onNote = function(t) table.insert(notes, t) end
  ok(M.PayCOD and M.PayCOD(1) == false and table.getn(took) == 0 and string.find(notes[1] or "", "Not enough", 1, true), "COD: not enough money - nothing taken")
  money = 100000
  ok(M.PayCOD(1) == true and took[1] == 1, "COD: one click pays and takes the item")
  took = {}
  M.TakeOne(1)
  ok(took[1] == 1, "COD: right-click on the row pays too")
  M.onNote = oldNote
  M.job = nil
  for k, v in pairs(k2) do _G[k] = v end
end

-- (5 Dec 2026, Lobo) 9 auction mails of the same item: taking one takes ONE, and Collect all paces itself
do
  local k2 = {}
  for _, k in ipairs({ "GetInboxHeaderInfo", "GetInboxItem", "GetInboxNumItems", "GetInboxText", "TakeInboxItem", "GetTime" }) do k2[k] = rawget(_G, k) end
  local box, took, now = {}, 0, 100
  for n = 1, 9 do box[n] = true end
  _G.GetTime = function() return now end
  _G.GetInboxNumItems = function() return table.getn(box) end
  _G.GetInboxHeaderInfo = function(i)
    if not box[i] then return end
    return "pack", "stat", "Stormwind Auction House", "Auction won: Greater Fire Protection Potion", 0, 0, 29.5, 1, 1, nil, 1, nil, nil
  end
  _G.GetInboxItem = function() return "Greater Fire Protection Potion", "tex", 1, 1 end
  _G.GetInboxText = function() return "" end
  -- (the server answers a moment later, as in the game; an auction mail goes once emptied)
  local due
  _G.TakeInboxItem = function(i) took = took + 1 due = i end
  local function Server() if due then table.remove(box, due) due = nil end end
  local oldOpen, oldFree, oldStop = M.open, M.FreeSlots, M.Stop
  M.open = true
  M.FreeSlots = function() return 50 end
  M.TakeOne(4)
  for s = 1, 40 do now = now + .1 Server() M.Step() end
  ok(took == 1 and table.getn(box) == 8 and M.job == nil, "9 same auction mails: taking one takes one (took " .. took .. ")")
  took = 0
  M.Collect("all")
  local t0 = now
  for s = 1, 200 do now = now + .05 Server() M.Step() if not M.job then break end end
  ok(took == 8, "Collect all still takes them all (" .. took .. ")")
  ok(now - t0 >= 8 * .4, "Collect all goes at a calm pace (" .. string.format("%.1f", now - t0) .. " s for 8)")
  M.open, M.FreeSlots, M.Stop = oldOpen, oldFree, oldStop
  M.job, M.pending, M.waitUntil = nil, nil, nil
  for k, v in pairs(k2) do _G[k] = v end
end

-- (20 Nov 2026, Wolfahrt: right-click in the bags on the Send tab did nothing) the bag button's own click
-- attaches the item even when another add-on has replaced UseContainerItem without calling ours
do
  local UI = pfUI.mail.ui
  local names = { "ContainerFrameItemButton_OnClick", "UseContainerItem", "GetContainerItemLink", "GetContainerItemInfo",
    "CursorHasItem", "IsShiftKeyDown", "IsControlKeyDown", "IsAltKeyDown", "this" }
  local k3 = {}
  for _, k in ipairs(names) do k3[k] = rawget(_G, k) end
  local used, gameClick = 0, 0
  _G.ContainerFrameItemButton_OnClick = function() gameClick = gameClick + 1 _G.UseContainerItem(2, 5) end
  -- (an add-on that put its own UseContainerItem in after ours and calls the game's straight away)
  _G.UseContainerItem = function() used = used + 1 end
  _G.GetContainerItemLink = function(b, s) if b == 2 and s == 5 then return "|cffffffff|Hitem:2589:0:0:0|h[Linen Cloth]|h|r" end end
  _G.GetContainerItemInfo = function() return "tex", 5 end
  _G.CursorHasItem = function() return false end
  local shift = false
  _G.IsShiftKeyDown = function() return shift end
  _G.IsControlKeyDown = function() return false end
  _G.IsAltKeyDown = function() return false end
  local oldBound = M.Bound
  M.Bound = function() return false end
  UI.HookBagClick()
  M.open, M.items = true, {}
  _G.pfMail:Show()
  _G.this = { GetID = function() return 5 end, GetParent = function() return { GetID = function() return 2 end } end }
  _G.ContainerFrameItemButton_OnClick("RightButton")
  ok(table.getn(M.items) == 1 and M.items[1].bag == 2 and M.items[1].slot == 5 and used == 0 and gameClick == 0,
    "right-click a bag item at the mailbox: it goes on the Send list, not used (" .. table.getn(M.items) .. " items, used " .. used .. ")")
  ok(UI.tab == "send", "right-click a bag item: the Send tab opens")
  _G.ContainerFrameItemButton_OnClick("RightButton")
  ok(table.getn(M.items) == 1, "the same item twice is listed once")
  shift = true
  _G.ContainerFrameItemButton_OnClick("RightButton")
  ok(gameClick == 1, "Shift + right-click is left to the game (splitting a stack)")
  shift = false
  _G.ContainerFrameItemButton_OnClick("LeftButton")
  ok(gameClick == 2 and table.getn(M.items) == 1, "a left click is left to the game")
  M.open = false
  _G.ContainerFrameItemButton_OnClick("RightButton")
  ok(gameClick == 3, "with the mailbox shut a right-click uses the item as ever")
  M.Bound = oldBound
  M.open, M.items = nil, {}
  _G.pfMail:Hide()
  for _, k in ipairs(names) do _G[k] = k3[k] end
  UI.clickWrapped = nil
end

-- (21 Nov 2026, user screenshot: "On the first mail" ran under Clear) the money controls are in their own panel,
-- Clear / Send in a column of their own, and a line says what the amount will do
do
  local UI = pfUI.mail.ui
  if UI and UI.payBox and UI.payHint then
    local keepItems, keepMode, keepEach = M.items, UI.mode, pfUI_config.mail.codeach
    ok(UI.each:GetParent() == UI.payBox and UI.cod:GetParent() == UI.payBox and UI.sendMoney:GetParent() == UI.payBox
      and UI.go:GetParent() ~= UI.payBox and UI.clear:GetParent() ~= UI.payBox,
      "C.O.D. and its options sit in the money panel, Clear and Send beside it")
    local _, _, _, px = UI.payBox:GetPoint(2)
    ok(px and -px >= UI.go:GetWidth() and UI.go:GetWidth() == UI.clear:GetWidth(), "the panel leaves room for the Clear / Send column")
    _G.pfMail:Show()
    UI.Open("send")
    local function Hint() return UI.payHint:GetText() or "" end
    UI.mode, M.items = "send", {}
    UI.ClearCash()
    UI.Refresh()
    ok(string.find(Hint(), "Type an amount"), "no money typed: it says to type an amount (" .. Hint() .. ")")
    UI.coins.g:SetText("5")
    UI.Refresh()
    ok(string.find(Hint(), "goes with the mail"), "money typed: it says it goes with the mail (" .. Hint() .. ")")
    UI.mode = "cod"
    UI.Refresh()
    ok(string.find(Hint(), "needs an item") and not UI.each:IsShown(), "C.O.D. with no item says it needs one (" .. Hint() .. ")")
    M.items = { { tex = "a", count = 1 }, { tex = "b", count = 1 } }
    pfUI_config.mail.codeach = "0"
    UI.Refresh()
    ok(UI.each:IsShown() and string.find(Hint(), "first mail"), "C.O.D. on two mails: first one only, the switch shows (" .. Hint() .. ")")
    pfUI_config.mail.codeach = "1"
    UI.Refresh()
    ok(string.find(Hint(), "each of the 2 mails"), "Charge every mail on: each one (" .. Hint() .. ")")
    UI.ClearCash()
    M.items, UI.mode, pfUI_config.mail.codeach = keepItems or {}, keepMode, keepEach
    _G.pfMail:Hide()
  end
end

-- (22 Dec 2026, Lobo) taking one payment never goes on down the list, and never takes the next mail's item
do
  local k2 = {}
  for _, k in ipairs({ "GetInboxHeaderInfo", "GetInboxItem", "GetInboxNumItems", "GetInboxText", "TakeInboxItem", "TakeInboxMoney", "DeleteInboxItem", "GetTime" }) do k2[k] = rawget(_G, k) end
  local oldOpen, oldFree = M.open, M.FreeSlots
  M.open, M.FreeSlots = true, function() return 50 end
  local now, box, log, due = 500, {}, "", nil
  _G.GetTime = function() return now end
  _G.GetInboxNumItems = function() return table.getn(box) end
  _G.GetInboxHeaderInfo = function(i)
    local b = box[i]
    if b then return "pack", "stat", b.from, b.subj, b.money, 0, 29.5, b.item and 1 or nil, 1, nil, 1, b.from == "Me" and 1 or nil, nil end
  end
  _G.GetInboxItem = function(i) return box[i].item, "tex", 20, 1 end
  _G.GetInboxText = function() return "" end
  _G.TakeInboxMoney = function(i) log = log .. "g" .. box[i].id due = function() box[i].money = 0 end end
  _G.TakeInboxItem = function(i) log = log .. "i" .. box[i].id due = function() box[i].item = nil end end
  _G.DeleteInboxItem = function(i) log = log .. "d" .. box[i].id table.remove(box, i) end
  -- late: how many beats after it is empty the server throws a letter away by itself (nil: never)
  local function Play(late, click)
    log, due, M.job, M.pending, M.waitUntil, M.lastOne = "", nil, nil, nil, nil, nil
    click()
    local emptyAt
    for beat = 1, 60 do
      now = now + .1
      if due then due() due = nil emptyAt = beat end
      if late and emptyAt and beat >= emptyAt + late then
        for i = table.getn(box), 1, -1 do if box[i].money == 0 and not box[i].item then table.remove(box, i) end end
      end
      M.Step()
    end
    return log
  end
  local function Pay(id) return { id = id, from = "Stormwind Auction House", subj = "Auction successful: Runecloth", money = 5000 } end
  local function Item(id, money) return { id = id, from = "Me", subj = "Runecloth", money = money or 0, item = "Runecloth" } end
  for _, late in ipairs({ 0, 1, 3, 9 }) do
    box = { Pay(1), Pay(2), Pay(3), Item(4), Item(5) }
    local got = Play(late, function() M.TakeOne(1) end)
    ok(string.find(got, "^g1d?1?$") and table.getn(box) == 4, "one payment is one payment (letter gone after " .. late .. ": " .. got .. ")")
    box = { Pay(3), Item(4), Item(5) }
    got = Play(late, function() M.TakeOne(1) end)
    ok(string.find(got, "^g3d?3?$") and box[1].item and box[2].item, "the last payment leaves the item under it alone (" .. got .. ")")
    box = { Item(4), Item(5), Item(6) }
    got = Play(late, function() M.TakeOne(1, M.Header(1)) end)
    ok(got == "i4" and box[table.getn(box)].item, "one runecloth mail is one (" .. got .. ")")
  end
  box = { Item(7, 300), Item(8) }
  ok(string.find(Play(nil, function() M.TakeOne(1) end), "^g7i7"), "gold and item of the same letter both come")
  box = { Item(4), Item(5) }
  local seen = M.Header(1)
  Play(0, function() M.TakeOne(1, seen) end)
  M.lastOne.at = now
  M.TakeOne(1, seen)
  ok(not M.job and table.getn(box) == 1, "a double click does not take its twin")
  now = now + 1
  M.TakeOne(1, M.Header(1))
  ok(M.job and true or false, "a click a moment later does")
  M.job = nil
  box = { Pay(9) }
  M.TakeOne(1, seen)
  ok(not M.job, "a click on a row that has moved takes nothing")
  M.job, M.pending, M.waitUntil, M.lastOne = nil, nil, nil, nil
  for k, v in pairs(k2) do _G[k] = v end
  M.open, M.FreeSlots = oldOpen, oldFree
end

-- (26 Dec 2026, F...: sending several items did nothing) shirsig's "Mail" was not known: both windows ran, and it takes the attaching over
do
  local loaded, btn, frame = rawget(_G, "IsAddOnLoaded"), rawget(_G, "SendMailMailButton"), rawget(_G, "MailFrame")
  local mine
  local env = pfUI.env or _G
  _G.IsAddOnLoaded = function(n) return n == mine end
  _G.SendMailMailButton = { [0] = 1 }
  ok(not M.Other() and M.Active(), "no other mail add-on: ours is on")
  for _, n in ipairs({ "Mail", "OctoMail", "TurtleMail", "Postal", "Postie" }) do
    mine = n
    local name, folder = M.Other()
    ok(name == n and folder and not M.Active(), n .. ": ours stands aside")
  end
  ok(not (pfUI.addoncompat and pfUI.addoncompat.octo.postie), "Postie is supported: no question to switch it off")
  mine = nil
  _G.SendMailMailButton = setmetatable({}, { __index = function() return function() end end })
  local name, folder = M.Other()
  ok(name and not folder and not M.Active(), "one of them under another folder name is known too (" .. tostring(name) .. ")")
  -- OctoLazy's right-click leaves the item to it
  local LZ = pfUI.octolazy
  local picked, pick = 0, rawget(_G, "PickupContainerItem")
  local wasShown = pfUI.mail.ui.frame and pfUI.mail.ui.frame:IsShown()
  _G.MailFrame = { IsVisible = function() return true end }
  _G.PickupContainerItem = function() picked = picked + 1 end
  local trade = rawget(_G, "TradeFrame")
  _G.TradeFrame = { IsVisible = function() return nil end }
  local cfg = pfUI_config.octolazy
  local was = cfg and cfg.rightclick
  if cfg then cfg.rightclick = "1" end
  if pfUI.mail.ui.frame then pfUI.mail.ui.frame:Hide() end
  ok(LZ and LZ.BagClick and LZ.BagClick(0, 1) == false and picked == 0, "its own right-click attaches the item, ours stays out")
  if cfg then cfg.rightclick = was end
  if wasShown then pfUI.mail.ui.frame:Show() end
  _G.IsAddOnLoaded, _G.SendMailMailButton, _G.MailFrame, _G.PickupContainerItem = loaded, btn, frame, pick
  _G.TradeFrame = trade
end

-- (29 Dec 2026, user) marked mails: take, return or delete only those, twins and moving lists included
do
  local k2 = {}
  for _, k in ipairs({ "GetInboxHeaderInfo", "GetInboxItem", "GetInboxNumItems", "GetInboxText", "TakeInboxItem", "TakeInboxMoney",
    "DeleteInboxItem", "ReturnInboxItem", "GetTime", "event", "arg1", "ERR_ITEM_MAX_COUNT" }) do k2[k] = rawget(_G, k) end
  local oldOpen, oldFree = M.open, M.FreeSlots
  M.open, M.FreeSlots = true, function() return 50 end
  local now, box, log, due, deaf = 9000, {}, "", nil, {}
  _G.ERR_ITEM_MAX_COUNT = "too many"
  _G.GetTime = function() return now end
  _G.GetInboxNumItems = function() return table.getn(box) end
  _G.GetInboxHeaderInfo = function(i)
    local b = box[i]
    if b then return "pack", "stat", "Upsilon", "Icecap", b.money or 0, b.cod or 0, 4, b.item and 1 or nil, 1, b.back, 1, not b.system and 1 or nil, nil end
  end
  _G.GetInboxItem = function(i) return box[i].item, "tex", 10, 1 end
  _G.GetInboxText = function() return "" end
  local function Do(letter, i, fn)
    local b = box[i]
    log = log .. letter .. b.id
    if not deaf[b.id] then due = function() fn(b, i) end end
  end
  local function Gone(b, i) table.remove(box, i) end
  _G.TakeInboxMoney = function(i) Do("g", i, function(b) b.money = 0 end) end
  _G.TakeInboxItem = function(i)
    if deaf[box[i].id] == "max" then
      log = log .. "x" .. box[i].id
      _G.event, _G.arg1 = "UI_ERROR_MESSAGE", "too many"
      M.ev:GetScript("OnEvent")()
      return
    end
    -- (an emptied letter goes with its item)
    Do("i", i, Gone)
  end
  _G.DeleteInboxItem = function(i) Do("d", i, Gone) end
  _G.ReturnInboxItem = function(i) Do("r", i, Gone) end
  local function Fill(n)
    box, deaf = {}, {}
    for id = 1, n do box[id] = { id = id, item = "Icecap" } end
    M.known, M.touched, M.job, M.pending, M.waitUntil = {}, nil, nil, nil, nil
    M.List()
  end
  local function Run(what)
    log, due = "", nil
    M.DoMarked(what)
    for _ = 1, 400 do
      now = now + .1
      if due then due() due = nil M.List() end
      M.Step()
      if not M.job then break end
    end
    return log
  end
  local function Mark(a, b, c, d)
    for _, i in pairs({ a, b, c, d }) do M.known[i].mark = true end
  end
  local function Left()
    local s = ""
    for _, b in ipairs(box) do s = s .. b.id end
    return s
  end
  Fill(6)
  Mark(1, 3, 6)
  ok(Run("return") == "r1r3r6" and Left() == "245" and M.Marked() == 0 and not M.job, "marked: three of six equal mails go back, no other (" .. log .. ", left " .. Left() .. ")")
  Fill(5)
  Mark(2, 4)
  ok(Run("take") == "i2i4" and Left() == "135", "marked: only those are taken (" .. log .. ")")
  Fill(4)
  box[2].money = 50
  Mark(2)
  ok(Run("take") == "g2i2" and Left() == "134", "marked: gold and item of the marked one (" .. log .. ")")
  Fill(4)
  Mark(1, 4)
  ok(Run("delete") == "d1d4" and Left() == "23", "marked: deleted (" .. log .. ")")
  -- mails that will not go keep their mark and do not stop the rest
  Fill(5)
  deaf[1], box[2].cod, deaf[3] = "max", 500, true
  Mark(1, 2, 3, 5)
  ok(Run("take") == "x1i3i5" and Left() == "1234" and M.Marked() == 3 and not M.job, "marked: refused, C.O.D. and no answer stay marked, the rest come (" .. log .. ", " .. M.Marked() .. " marked)")
  ok(M.known[1].why == "you hold the most of" and M.known[2].why == "cash on delivery" and M.known[3].why, "marked: each says why it stayed")
  Fill(3)
  box[1].back, box[2].system = 1, true
  Mark(1, 2, 3)
  ok(Run("return") == "r3" and Left() == "12", "marked: sent back once already, or from no player, is not sent back (" .. log .. ")")
  -- the mark stays with its mail when one above it goes by a click in the letter
  Fill(4)
  Mark(3)
  M.Touch(1)
  table.remove(box, 1)
  M.List()
  ok(M.known[2].mark and M.Marked() == 1, "a mark moves up with its mail")
  -- the window: tick, Shift + tick, the buttons
  local UI = M.ui
  local shift = rawget(_G, "IsShiftKeyDown")
  Fill(12)
  _G.pfMail:Show()
  UI.Open("inbox")
  local IN = UI.pages.inbox
  ok(IN.markRet.off and UI.rows[1].mail and not UI.rows[1].box.tick:IsShown(), "nothing marked: the buttons are grey")
  UI.Mark(UI.rows[2].mail)
  UI.Mark(UI.rows[5].mail, true)
  ok(M.Marked() == 4 and UI.rows[3].box.tick:IsShown() and not IN.markRet.off, "Shift + click marks everything in between (" .. M.Marked() .. ")")
  UI.Mark(UI.rows[3].mail)
  ok(M.Marked() == 3 and not UI.rows[3].box.tick:IsShown(), "a second click takes the mark off")
  IN.markDel.fn()
  ok(not M.job, "Delete marked asks first")
  IN.markDel.fn()
  ok(M.job and M.job.what == "delete", "a second click deletes")
  M.job, M.pending = nil, nil
  IN.markAll.fn()
  ok(M.Marked() == 0, "Unmark takes every mark off")
  IN.markAll.fn()
  ok(M.Marked() == 12, "Mark all marks the whole inbox, not only the rows in sight")
  _G.pfMail:Hide()
  _G.IsShiftKeyDown = shift
  M.known, M.touched, M.job, M.pending, M.waitUntil = {}, nil, nil, nil, nil
  for k, v in pairs(k2) do _G[k] = v end
  M.open, M.FreeSlots = oldOpen, oldFree
end

-- (30 Dec 2026) mail history + C.O.D. rules, from Postie by Apollyx (modules/mail-history.lua)
do
  local H, UI = M.history, M.ui
  ok(H and H.credit == "Mail history and C.O.D. rules: Powered by Postie · Created by Apollyx"
    and H.url == "https://octowow.st/git/vibraloop/Postie-1.12", "history: the agreed credit and link, word for word")
  local k2 = {}
  for _, k in ipairs({ "GetTime", "time", "GetInboxNumItems", "GetInboxHeaderInfo", "GetInboxItem", "GetInboxText", "TakeInboxItem",
    "TakeInboxMoney", "ReturnInboxItem", "DeleteInboxItem", "SendMail", "GetSendMailItem", "GetSendMailMoney", "GetSendMailCOD",
    "GetSendMailPrice", "GetMoney", "UnitName", "GetNumFriends", "GetFriendInfo", "IsInGuild", "GetNumGuildMembers",
    "GetGuildRosterInfo", "event", "arg1" }) do k2[k] = rawget(_G, k) end
  local oldOpen, oldActive, oldCache, oldNote = M.open, M.Active, pfUI_cache.mailhistory, M.onNote
  local set = {}
  for _, k in ipairs({ "history", "codblock", "codalts", "codfriends", "codguild", "codask" }) do set[k] = pfUI_config.mail[k] end
  local now, clock, box, took, notes, active = 5000, 2000000000, {}, {}, {}, true
  _G.GetTime = function() return now end
  _G.time = function() return clock end
  _G.GetInboxNumItems = function() return table.getn(box) end
  _G.GetInboxHeaderInfo = function(i)
    local b = box[i]
    if b then return "p", "s", b.who, b.subj or "", b.money or 0, b.cod or 0, b.days or 10, b.item and 1 or nil, 1, nil, 1, 1 end
  end
  _G.GetInboxItem = function(i) if box[i] and box[i].item then return box[i].item, "t", box[i].n or 1, 1 end end
  _G.GetInboxText = function() return "" end
  _G.TakeInboxItem = function(i) table.insert(took, "i" .. i) end
  _G.TakeInboxMoney = function(i) table.insert(took, "g" .. i) end
  _G.ReturnInboxItem = function(i) table.insert(took, "r" .. i) end
  _G.DeleteInboxItem = function(i) table.insert(took, "d" .. i) end
  _G.SendMail = function() table.insert(took, "s") end
  _G.GetMoney = function() return 1000000 end
  _G.UnitName = function(u) if u == "player" then return "Me" end end
  _G.GetNumFriends = function() return 1 end
  _G.GetFriendInfo = function() return "Bobby" end
  _G.IsInGuild = function() return true end
  _G.GetNumGuildMembers = function() return 1 end
  _G.GetGuildRosterInfo = function() return "Gilda" end
  M.Active = function() return active end
  M.onNote = function(t) table.insert(notes, t) end
  M.open, M.known, M.job, M.pending = true, {}, nil, nil
  pfUI_cache.mailhistory = nil
  local cfg = pfUI_config.mail
  cfg.history, cfg.codblock, cfg.codask = "1", "0", "0"
  cfg.codalts, cfg.codfriends, cfg.codguild = "1", "1", "1"
  -- (its wraps go round these fakes)
  if H.ev then H.ev:UnregisterAllEvents() end
  H.installed, H.waits = nil, {}
  H.Install()
  local function Fire(e) _G.event = e H.ev:GetScript("OnEvent")() end
  local function N() return table.getn(H.Rows()) end

  -- received: only once the game shows it
  box = { { who = "Bob", subj = "gold", money = 500 }, { who = "Bob", subj = "ore", item = "Iron Ore", n = 20 } }
  M.List()
  _G.TakeInboxMoney(1)
  _G.TakeInboxMoney(1)
  ok(N() == 0 and table.getn(took) == 2, "history: nothing is written before the game answers")
  box[1].money = 0
  Fire("MAIL_INBOX_UPDATE")
  ok(N() == 1 and H.Rows()[1].gold == 500 and H.Rows()[1].who == "Bob" and H.Rows()[1].dir == "in", "history: gold received, once (" .. N() .. ")")
  _G.TakeInboxItem(2)
  now = now + 11
  Fire("MAIL_INBOX_UPDATE")
  ok(N() == 1 and not H.waits[1], "history: an item that never came out is not written down")
  _G.TakeInboxItem(2)
  table.remove(box, 2)
  Fire("MAIL_INBOX_UPDATE")
  ok(N() == 1, "history: a mail missing for a moment is not yet gone")
  now = now + .4
  Fire("MAIL_INBOX_UPDATE")
  ok(N() == 2 and H.Rows()[2].item == "Iron Ore" and H.Rows()[2].n == 20, "history: item received, the emptied letter gone with it")
  box = { { who = "Bob", subj = "x", item = "Icecap" } }
  M.known = {}
  M.List()
  _G.ReturnInboxItem(1)
  box = {}
  Fire("MAIL_INBOX_UPDATE")
  now = now + .4
  Fire("MAIL_INBOX_UPDATE")
  ok(H.Rows()[3] and H.Rows()[3].dir == "back" and H.Rows()[3].item == "Icecap", "history: sent back")
  -- thrown away: not "received"
  box = { { who = "Bob", subj = "y", item = "Icecap" } }
  M.known = {}
  M.List()
  _G.TakeInboxItem(1)
  _G.DeleteInboxItem(1)
  box = {}
  Fire("MAIL_INBOX_UPDATE")
  now = now + .4
  Fire("MAIL_INBOX_UPDATE")
  ok(N() == 3, "history: a letter thrown away with its item was not received")

  -- sent
  _G.GetSendMailItem = function() return "Wool Cloth", "t", 5 end
  _G.GetSendMailMoney = function() return 0 end
  _G.GetSendMailCOD = function() return 700 end
  _G.GetSendMailPrice = function() return 30 end
  M.sending = nil
  _G.SendMail("Anna", "cloth", "")
  ok(N() == 3, "history: a mail is not sent before the server says so")
  Fire("MAIL_FAILED")
  Fire("MAIL_SEND_SUCCESS")
  ok(N() == 3, "history: a refused mail is not written down")
  _G.SendMail("Anna", "cloth", "")
  Fire("MAIL_SEND_SUCCESS")
  local r = H.Rows()[4]
  ok(r and r.dir == "out" and r.who == "Anna" and r.item == "Wool Cloth" and r.n == 5 and r.cod == 700 and r.post == 30 and not r.gold,
    "history: sent with cash on delivery")
  M.sending = { k = 1, queue = { { money = 900, cod = 0 } } }
  M.postage = 30
  _G.GetSendMailItem = function() end
  _G.SendMail("Anna", "gold", "")
  M.sending = nil
  Fire("MAIL_SEND_SUCCESS")
  ok(H.Rows()[5] and H.Rows()[5].gold == 900 and not H.Rows()[5].item, "history: gold sent from our own window")

  -- search, seven days
  ok(table.getn(H.Search("anna")) == 2 and table.getn(H.Search("IRON")) == 1 and table.getn(H.Search("", "in")) == 2
    and table.getn(H.Search("", "out")) == 3 and H.Search("")[1].gold == 900, "history: search by name and item, sent / received, newest first")
  ok(table.getn(H.Search("[%")) == 0, "history: any typed letters are safe")
  pfUI_cache.mailhistory["Other-Alt"] = { { at = clock - H.KEEP - 5, who = "x" }, { at = clock - 5, who = "y" }, "junk" }
  pfUI_cache.mailhistory["Other-Old"] = { { at = clock - H.KEEP - 5, who = "x" } }
  clock = clock + 10
  H.Prune()
  ok(table.getn(pfUI_cache.mailhistory["Other-Alt"]) == 1 and not pfUI_cache.mailhistory["Other-Old"] and N() == 5, "history: older than seven days goes, for every character")
  for i = 1, H.MAX + 20 do H.Record({ dir = "in", who = "Many" }) end
  ok(N() == H.MAX, "history: never more than " .. H.MAX .. " lines")

  -- the page
  local shown = _G.pfMail:IsShown()
  _G.pfMail:Show()
  UI.Open("history")
  ok(H.page and H.page.credit:GetText() == H.credit and H.lines[1].who:GetText() == "Many", "history page: credit and lines")
  H.page.find:SetText("nobody")
  UI.Refresh()
  ok(not H.lines[1]:IsShown() and H.page.empty:IsShown() and not H.page.start:IsShown(), "history page: nothing found says so")
  H.page.find:SetText("")
  cfg.history = "0"
  pfUI_cache.mailhistory = {}
  UI.Refresh()
  ok(H.page.start:IsShown(), "history off: the page offers to switch it on")
  _G.SendMail("Anna", "gold", "")
  Fire("MAIL_SEND_SUCCESS")
  ok(N() == 0 and not H.waits[1], "history off: nothing is kept")
  H.page.start.fn()
  ok(H.On(), "history: the page's button switches it on")
  UI.Open("inbox")

  -- C.O.D. rules
  local function Cod(who) box = { { who = who, subj = "c", item = "Thorium Bar", cod = 100 } } M.known = {} M.List() took = {} end
  M.Store().alts = M.Store().alts or {}
  M.Store().alts.Myalt = "MAGE"
  H.SetList("ok", "")
  H.SetList("no", "")
  Cod("Stranger")
  ok(M.PayCOD(1) == true and took[1] == "i1", "C.O.D.: rules off, one click pays as before")
  box = {}
  Fire("MAIL_INBOX_UPDATE")
  now = now + .4
  Fire("MAIL_INBOX_UPDATE")
  ok(H.Rows()[1] and H.Rows()[1].paid == 100, "history: what a C.O.D. cost")
  cfg.codblock = "1"
  Cod("Stranger")
  ok(M.PayCOD(1) == false and not took[1], "C.O.D.: a stranger is not paid")
  _G.TakeInboxItem(1)
  ok(not took[1], "C.O.D.: not through the game's own window either")
  for _, w in ipairs({ "Bobby", "Gilda", "Myalt" }) do
    Cod(w)
    ok(M.PayCOD(1) == true and took[1] == "i1", "C.O.D.: " .. w .. " is paid (friend, guild, own character)")
  end
  cfg.codguild = "0"
  ok(not H.MayPay("Gilda") and H.MayPay("Bobby"), "C.O.D.: each exception has its own switch")
  cfg.codguild = "1"
  H.SetList("ok", "stranger,  Anna;x1y")
  ok(H.ListText("ok") == "Anna, Stranger" and H.MayPay("Stranger"), "C.O.D.: the allowed list, any capitals (" .. H.ListText("ok") .. ")")
  H.Put("no", "Stranger", true)
  ok(not H.MayPay("Stranger") and not H.Has("ok", "Stranger") and H.Has("ok", "Anna"), "C.O.D.: blocking takes the name off the allowed list")
  H.Put("no", "Bobby", true)
  cfg.codblock = "0"
  ok(not H.MayPay("Bobby"), "C.O.D.: a blocked friend stays blocked, whatever else is set")
  H.Put("no", "Bobby", nil)
  ok(H.MayPay("Bobby"), "C.O.D.: unblocked")
  cfg.codask = "1"
  Cod("Anna")
  ok(M.PayCOD(1) == false and not took[1] and M.PayCOD(1) == true and took[1] == "i1", "C.O.D.: asked first, the second click pays")
  Cod("Anna")
  M.PayCOD(1)
  now = now + 6
  ok(M.PayCOD(1) == false and not took[1], "C.O.D.: a click much later asks again")
  box[1].cod = 90000
  ok(M.PayCOD(1) == false and not took[1], "C.O.D.: another price asks again")
  cfg.codask = "0"
  -- the letter: what the rule says, the button grey
  cfg.codblock = "1"
  Cod("Nobodyknown")
  M.onNote = oldNote
  UI.sel = M.Header(1).sig
  UI.Refresh()
  local L = UI.pages.inbox.letter
  ok(L.take.off and L.rule:IsShown() and L.codOk:IsShown(), "C.O.D. letter: Pay is grey and says why")
  L.codOk.fn()
  ok(not L.take.off and H.Has("ok", "Nobodyknown"), "C.O.D. letter: Allow sender lights it")
  box = { { who = "Bob", subj = "z", item = "Icecap" } }
  UI.sel = nil
  UI.Refresh()
  ok(not L.codOk:IsShown() and not L.rule:IsShown(), "no C.O.D.: no rule buttons")
  -- Postie (or another mail add-on) on: out of the way
  active = false
  H.waits = {}
  Cod("Stranger")
  _G.TakeInboxItem(1)
  ok(took[1] == "i1" and not H.waits[1], "another mail add-on: its clicks go through untouched")

  if not shown then _G.pfMail:Hide() end
  H.SetList("ok", "")
  H.SetList("no", "")
  M.Store().alts.Myalt = nil
  for k in pairs({ history = 1, codblock = 1, codalts = 1, codfriends = 1, codguild = 1, codask = 1 }) do cfg[k] = set[k] end
  H.waits, H.out, H.ask = {}, nil, nil
  H.Forget()
  for k, v in pairs(k2) do _G[k] = v end
  M.open, M.Active, pfUI_cache.mailhistory, M.onNote = oldOpen, oldActive, oldCache, oldNote
  M.known, M.job, M.pending = {}, nil, nil
end
