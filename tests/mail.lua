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
  for _, n in ipairs({ "Mail", "OctoMail", "TurtleMail", "Postal" }) do
    mine = n
    local name, folder = M.Other()
    ok(name == n and folder and not M.Active(), n .. ": ours stands aside")
  end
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
