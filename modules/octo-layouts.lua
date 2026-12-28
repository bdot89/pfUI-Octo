if UpsiUI_Skip then return end pfUI:RegisterModule("octo-layouts", "vanilla", function ()
  -- pfUI Octo :: UI layouts (user, 24 Oct 2026: "setup different UIs for
  -- different things. RAID UI, NORMAL UI, PVPUI ... a toggle button on screen
  -- that you can quickly change between UIs, also could have it
  -- automatically change as you enter a BG ... make this optional").
  --
  -- A layout keeps where every frame is (pfUI's C.position: everything layout
  -- mode moves), whether the meters show, and a gear set to put on. What you
  -- arrange while in a layout is kept for it: switching away saves it first.
  -- A layout never used yet starts as a copy of the one you are in.
  -- The button on screen: click = next layout, right-click = pick one.
  -- Automatic: on entering a battleground, arena, raid or dungeon (and back
  -- in the open world) the layout picked for that place goes on.
  local L = {}
  pfUI.layouts = L
  L.NAMES = { "Normal", "Raid", "PvP" }
  -- frames that keep one place in all layouts: the gear set, meters and layout buttons
  L.FIXED = { "pfGearButton", "pfMeterToggle", "pfLayoutButton" }
  L.ICON = { Normal = "Interface\\Icons\\INV_Misc_Map_01", Raid = "Interface\\Icons\\INV_Misc_Head_Dragon_01",
             PvP = "Interface\\Icons\\INV_BannerPVP_02" }

  local function Say(msg) DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r layouts: " .. msg) end
  local function Copy(t)
    if type(t) ~= "table" then return t end
    local o = {}
    for k, v in pairs(t) do o[k] = Copy(v) end
    return o
  end

  local function Store()
    if type(C.layouts) ~= "table" then C.layouts = {} end
    local s = C.layouts
    if type(s.saved) ~= "table" then s.saved = {} end
    if type(s.byzone) ~= "table" then
      s.byzone = { world = "Normal", dungeon = "Normal", raid = "Raid", bg = "PvP", arena = "PvP" }
    end
    s.current = s.current or "Normal"
    if s.auto == nil then s.auto = "0" end
    if s.button == nil then s.button = "1" end
    -- (25 Oct 2026, user: "add option to add more profiles") the layouts in
    -- order, each with a picture and a colour; L.NAMES follows the list
    if type(s.list) ~= "table" or table.getn(s.list) == 0 then s.list = { "Normal", "Raid", "PvP" } end
    if type(s.icons) ~= "table" then s.icons = {} end
    if type(s.colors) ~= "table" then s.colors = {} end
    if L.NAMES ~= nil and L.synced ~= s.list then
      for i = table.getn(L.NAMES), 1, -1 do table.remove(L.NAMES, i) end
      for _, n in ipairs(s.list) do table.insert(L.NAMES, n) end
      L.synced = s.list
    end
    return s
  end
  L.Store = Store

  -- colours a layout can have (picked in turn for new ones)
  L.COLORS = { { .2, .7, 1 }, { 1, .55, .15 }, { .9, .25, .25 }, { .3, .85, .45 }, { .7, .45, 1 },
               { 1, .85, .2 }, { .2, .85, .85 }, { 1, .45, .75 } }
  L.DEFCOLOR = { Normal = 1, Raid = 2, PvP = 3 }
  function L.Color(name)
    local s = Store()
    local i = tonumber(s.colors[name] or "") or L.DEFCOLOR[name] or 1
    local c = L.COLORS[i] or L.COLORS[1]
    return c[1], c[2], c[3], i
  end
  function L.Hex(name)
    local r, g, b = L.Color(name)
    return string.format("|cff%02x%02x%02x", r * 255, g * 255, b * 255)
  end
  function L.Icon(name)
    return Store().icons[name] or L.ICON[name] or "Interface\\Icons\\INV_Misc_Note_01"
  end
  local function Has(name)
    for _, n in ipairs(Store().list) do if n == name then return true end end
  end
  L.Has = Has

  -- talent specs that name this layout follow a rename / delete
  local function SpecsFollow(old, new)
    pfUI.keys.Follow(old, new)
    local specs = C.gear and C.gear.specs
    if type(specs) ~= "table" then return end
    for _, sp in pairs(specs) do
      if type(sp) == "table" then
        if sp.layout == old then sp.layout = new or "" end
        if type(sp.bars) == "table" and sp.bars[old] then
          if new then sp.bars[new] = sp.bars[old] end
          sp.bars[old] = nil
        end
      end
    end
  end

  -- a new layout, starting as a copy of the one you are in
  function L.New(name)
    local s = Store()
    name = string.gsub(name or "", "^%s*(.-)%s*$", "%1")
    if name == "" then return nil, "it needs a name" end
    if string.len(name) > 20 then name = string.sub(name, 1, 20) end
    if Has(name) then return nil, "there is already a layout called " .. name end
    if table.getn(s.list) >= 12 then return nil, "twelve layouts is the most" end
    L.SaveCurrent()
    s.saved[name] = Copy(s.saved[s.current])
    s.saved[name].gear = ""
    pfUI.keys.Follow(s.current, name, true)
    s.colors[name] = tostring(math.mod(table.getn(s.list), table.getn(L.COLORS)) + 1)
    table.insert(s.list, name)
    L.synced = nil
    Store()
    return name
  end

  function L.Rename(old, new)
    local s = Store()
    new = string.gsub(new or "", "^%s*(.-)%s*$", "%1")
    if new == "" or new == old or not Has(old) then return nil end
    if string.len(new) > 20 then new = string.sub(new, 1, 20) end
    if Has(new) then return nil, "there is already a layout called " .. new end
    for i, n in ipairs(s.list) do if n == old then s.list[i] = new end end
    s.saved[new], s.saved[old] = s.saved[old], nil
    s.icons[new], s.icons[old] = s.icons[old] or L.ICON[old], nil
    s.colors[new], s.colors[old] = s.colors[old] or (L.DEFCOLOR[old] and tostring(L.DEFCOLOR[old])), nil
    for z, n in pairs(s.byzone) do if n == old then s.byzone[z] = new end end
    if s.current == old then s.current = new end
    if pfUI.readylayouts and pfUI.readylayouts.Renamed then pfUI.readylayouts.Renamed(old, new) end
    SpecsFollow(old, new)
    L.synced = nil
    Store()
    L.Paint()
    return new
  end

  function L.Delete(name)
    local s = Store()
    if not Has(name) then return nil end
    if table.getn(s.list) <= 1 then return nil, "the last layout stays" end
    if s.current == name then return nil, "switch to another layout first" end
    for i = table.getn(s.list), 1, -1 do if s.list[i] == name then table.remove(s.list, i) end end
    s.saved[name], s.icons[name], s.colors[name] = nil, nil, nil
    for z, n in pairs(s.byzone) do if n == name then s.byzone[z] = "" end end
    SpecsFollow(name, nil)
    L.synced = nil
    Store()
    return true
  end
  Store()

  -- ---------------------------------------------------------------- spells on the bars

  -- Each layout keeps what is on the 120 action slots (user, 24 Oct 2026:
  -- "it moves the frames but my spells dont move" - different spells per
  -- layout). A slot is { t = "spell" | "item" | "macro", name, rank }.
  -- ClassicAPI's GetActionInfo says which kind (its returns are taken as
  -- retail's - not verified on this client); without it: a macro has
  -- GetActionText, a name in the spellbook is a spell, the rest are items.
  -- The name and rank come from the button's tooltip.
  local scan
  local function TipName(slot)
    if pfUI.keymap and pfUI.keymap.ActionSpell then return pfUI.keymap.ActionSpell(slot) end
    if not scan then scan = CreateFrame("GameTooltip", "pfLayoutScan", nil, "GameTooltipTemplate") end
    scan:SetOwner(WorldFrame, "ANCHOR_NONE")
    scan:ClearLines()
    scan:SetAction(slot)
    local l, r = getglobal("pfLayoutScanTextLeft1"), getglobal("pfLayoutScanTextRight1")
    local name, rank = l and l:GetText(), r and r:IsShown() and r:GetText()
    scan:Hide()
    if rank == "" then rank = nil end
    return name, rank
  end

  -- the spellbook index of a spell (that rank, else the highest)
  local function SpellIndex(name, rank)
    local i, best = 1, nil
    while i <= 1024 do -- (bounded, 1 Nov 2026)
      local n, r = GetSpellName(i, BOOKTYPE_SPELL or "spell")
      if not n then break end
      if n == name then
        best = i
        if rank and r == rank then return i end
      end
      i = i + 1
    end
    return best
  end

  -- (28 Dec 2026, Morlitanan: "every time i login again the one on action bar is the off hand version") OctoWoW has two
  -- "Create Firestone" and two "Create Spellstone" without a rank (off hand and buff), and their items share a name too.
  -- By name they cannot be told apart: a warlock's bars remember which one was put there by its number, and get that one
  -- back when it turns into the other without you moving it. (Which part of the game swaps them is not known.)
  local TW = { spell = { [17951] = 51692, [51692] = 17951, [2362] = 51695, [51695] = 2362 },
    item = { [13699] = 51932, [51932] = 13699, [5522] = 51933, [51933] = 5522 }, hand = -99, tries = {}, mine = {} }
  L.twins = TW
  -- "spell" | "item", number: only for one of those eight
  function TW.At(slot)
    if type(_G.GetActionInfo) ~= "function" or not HasAction(slot) then return end
    local ok, k, id = pcall(_G.GetActionInfo, slot)
    id = ok and tonumber(id)
    if id and (k == "spell" or k == "item") and TW[k][id] then return k, id end
  end
  local function Put(slot, kind, id)
    if CursorHasItem() or CursorHasSpell() then return false end
    local function Is() local k, now = TW.At(slot) return k == kind and now == id end
    if kind == "item" then
      for bag = 0, 4 do
        for s = 1, (GetContainerNumSlots(bag) or 0) do
          local link = GetContainerItemLink(bag, s)
          if link and string.find(link, "item:" .. id .. ":", 1, true) then
            PickupContainerItem(bag, s)
            PlaceAction(slot)
            ClearCursor()
            return Is()
          end
        end
      end
      return false
    end
    local function Try(i)
      PickupSpell(i, BOOKTYPE_SPELL or "spell")
      PlaceAction(slot)
      ClearCursor()
      return Is()
    end
    if _G.FindSpellBookSlotByID then
      local ok, at, book = pcall(_G.FindSpellBookSlotByID, id)
      if ok and tonumber(at) and (book == nil or book == "spell") and Try(tonumber(at)) then return true end
    end
    -- (SuperWoW names the number of every spell in the book)
    for i = 1, 1024 do
      local n, _, sid = GetSpellName(i, BOOKTYPE_SPELL or "spell")
      if not n then break end
      if tonumber(sid) == id then
        if Try(i) then return true end
        break
      end
    end
    -- (each one of that name, until the number is right)
    local name = TipName(slot)
    for i = 1, 1024 do
      local n = GetSpellName(i, BOOKTYPE_SPELL or "spell")
      if not n then break end
      if n == name and Try(i) then return true end
    end
    return false
  end
  -- (what we move ourselves is nobody's hand)
  function TW.Put(slot, kind, id)
    TW.own = true
    local ok, done = pcall(Put, slot, kind, id)
    TW.own = nil
    return ok and done
  end
  function TW.Kept()
    pfUI_cache.twins = pfUI_cache.twins or {}
    local who = (UnitName("player") or "") .. "@" .. (GetRealmName() or "")
    pfUI_cache.twins[who] = pfUI_cache.twins[who] or {}
    return pfUI_cache.twins[who]
  end
  -- one slot; mine: you changed it yourself. True while the right one is still owed (its item is not in your bags yet)
  function TW.Slot(slot, mine)
    local kept, k, id = TW.Kept(), TW.At(slot)
    local was = kept[slot]
    if was and not mine and k == was[1] and TW[k][id] == was[2] then
      if (TW.tries[slot] or 0) >= 5 then return end
      -- (you hold something on the mouse: a moment later)
      if CursorHasItem() or CursorHasSpell() then TW.busy = true return end
      if TW.Put(slot, was[1], was[2]) or was[1] == "spell" then
        TW.tries[slot] = (TW.tries[slot] or 0) + 1
        return
      end
      return true
    end
    if mine then TW.tries[slot] = nil end
    -- (a slot that is empty for a moment, on a loading screen: only you take a button off)
    if k or mine then kept[slot] = k and { k, id } or nil end
  end
  function TW.All()
    local owed
    TW.busy = nil
    for slot = 1, 120 do if TW.Slot(slot, TW.mine[slot]) then owed = true end end
    TW.mine = {}
    if owed then TW.f:RegisterEvent("BAG_UPDATE") else TW.f:UnregisterEvent("BAG_UPDATE") end
    if TW.busy then TW.Wait(1) end
  end
  -- one look at the bars after that many seconds; nothing runs in between or afterwards
  function TW.Wait(sec)
    TW.at = math.max(TW.waiting and TW.at or 0, GetTime() + sec)
    if TW.waiting then return end
    TW.waiting = true
    TW.f:SetScript("OnUpdate", function()
      if GetTime() < TW.at then return end
      TW.waiting = nil
      TW.f:SetScript("OnUpdate", nil)
      TW.f:RegisterEvent("ACTIONBAR_SLOT_CHANGED")
      TW.All()
    end)
  end
  -- (28 Dec 2026, Morlitanan again, also with saved bars of another add-on) who put it there? You take a spell with the mouse
  -- and drop it later; an add-on that loads saved bars takes and drops it in the same moment, by its name, and gets the
  -- wrong one of the two. The game tells of the new button before PlaceAction is over: 2.1.4 asked PlaceAction, took your
  -- own Firestone for a swap and put the old one back.
  function TW.Hand()
    if not TW.own then TW.hand = GetTime() end
  end
  -- a button filled by UpsiUI itself, on your word (key map, a layout with its own spells)
  function L.Mine(slot)
    if TW.on and slot then TW.mine[slot] = true TW.Wait(.5) end
  end
  function TW.Event()
    if event == "PLAYER_ENTERING_WORLD" then
      this:UnregisterEvent("PLAYER_ENTERING_WORLD")
      local _, class = UnitClass("player")
      if class ~= "WARLOCK" or type(_G.GetActionInfo) ~= "function" then return end
      TW.on = true
      for _, n in ipairs({ "PickupSpell", "PickupAction", "PickupContainerItem" }) do hooksecurefunc(n, TW.Hand) end
      -- the bars come from the server a moment after login
      TW.Wait(4)
    elseif event == "BAG_UPDATE" then
      TW.All()
    elseif not TW.own then
      local slot = tonumber(arg1)
      if not slot or slot < 1 or slot > 120 then TW.Wait(.5) return end
      if not TW.Kept()[slot] and not TW.At(slot) then return end
      local held = GetTime() - TW.hand
      -- (a button only emptied says nothing: saved bars are often loaded that way)
      if held > .05 and held < 30 and HasAction(slot) then TW.mine[slot] = true end
      TW.Wait(.5)
    end
  end
  TW.f = CreateFrame("Frame")
  TW.f:RegisterEvent("PLAYER_ENTERING_WORLD")
  TW.f:SetScript("OnEvent", TW.Event)
  -- one saved button and another: the two of one name?
  function TW.Pair(a, b)
    if not a or not b or a.t ~= b.t or a.t == "macro" then return end
    local x, y = a.sid or a.iid, b.sid or b.iid
    return x and y and TW[a.t][x] == y
  end

  function L.ReadSlot(slot)
    if not HasAction(slot) then return nil end
    local kind, sid, iid
    if GetActionInfo then
      local ok, k, id = pcall(GetActionInfo, slot)
      if ok and type(k) == "string" then kind = k end
      -- (ClassicAPI: a spell's own id - the exact rank comes back with it)
      if ok and k == "spell" then sid = tonumber(id) end
      if ok and k == "item" and TW.item[tonumber(id) or 0] then iid = tonumber(id) end
    end
    local macro = GetActionText and GetActionText(slot)
    if kind == "macro" or (not kind and macro) then return { t = "macro", name = macro } end
    local name, rank = TipName(slot)
    if not name then return nil end
    if kind == "item" then return { t = "item", name = name, iid = iid } end
    if kind == "spell" or SpellIndex(name) then return { t = "spell", name = name, rank = rank, sid = sid } end
    return { t = "item", name = name }
  end

  function L.ReadBars()
    local out = {}
    for slot = 1, 120 do
      local e = L.ReadSlot(slot)
      if e then out[tostring(slot)] = e end
    end
    return out
  end

  local function Same(a, b)
    if not a or not b then return a == b end
    return a.t == b.t and a.name == b.name and (a.t ~= "spell" or a.rank == b.rank)
  end

  -- what is carried or worn with that name: bag, slot | inv
  local function FindItem(name)
    for bag = 0, 4 do
      for s = 1, (GetContainerNumSlots(bag) or 0) do
        local link = GetContainerItemLink(bag, s)
        if link and string.find(link, "[" .. name .. "]", 1, true) then return bag, s end
      end
    end
    for inv = 1, 19 do
      local link = GetInventoryItemLink("player", inv)
      if link and string.find(link, "[" .. name .. "]", 1, true) then return nil, nil, inv end
    end
  end

  -- puts e on the slot; false when it could not. Never takes anything away
  -- (9 Nov 2026, players' buttons "dropping"): nothing saved for a slot, a slot
  -- whose action cannot be read now, or the same spell at another rank (one
  -- learned since) are all left exactly as they are.
  function L.PutSlot(slot, e)
    if not e then return true end
    local now = L.ReadSlot(slot)
    if TW.Pair(now, e) then TW.Put(slot, e.t, e.sid or e.iid) return true end
    if Same(now, e) then return true end
    if not now and HasAction(slot) then return true end
    if now and now.t == "spell" and e.t == "spell" and now.name == e.name then return true end
    ClearCursor()
    if e.t == "spell" then
      local i
      if e.sid and _G.FindSpellBookSlotByID then
        local ok, at, book = pcall(_G.FindSpellBookSlotByID, e.sid)
        if ok and tonumber(at) and (book == nil or book == "spell") then i = tonumber(at) end
      end
      i = i or SpellIndex(e.name, e.rank)
      if not i then return false end
      PickupSpell(i, BOOKTYPE_SPELL or "spell")
    elseif e.t == "macro" then
      local i = GetMacroIndexByName and GetMacroIndexByName(e.name)
      if not i or i == 0 then return false end
      PickupMacro(i)
    else
      if e.iid and TW.Put(slot, "item", e.iid) then return true end
      local bag, s, inv = FindItem(e.name)
      if bag then PickupContainerItem(bag, s) elseif inv then PickupInventoryItem(inv) else return false end
    end
    PlaceAction(slot)
    -- (what was on the slot comes onto the cursor: let it go)
    ClearCursor()
    return true
  end

  function L.WriteBars(bars)
    if type(bars) ~= "table" then return end
    local missing = 0
    for slot = 1, 120 do
      local e = bars[tostring(slot)]
      if not L.PutSlot(slot, e) then missing = missing + 1 end
      -- (from now on this layout's own one is the right one, also when its item is not made yet)
      if TW.on and e then
        local k, id = e.t, e.sid or e.iid
        if not (TW[k] and k ~= "own" and type(TW[k]) == "table" and id and TW[k][id]) then k, id = TW.At(slot) end
        TW.Kept()[slot], TW.mine[slot], TW.tries[slot] = k and { k, id } or nil, nil, nil
        if k then TW.Wait(.5) end
      end
    end
    if missing > 0 then Say(missing .. " action button" .. (missing == 1 and "" or "s") .. " kept what they had - not found in your spellbook, macros or bags.") end
  end

  -- the talent spec on now when it keeps its own spells (gear-specs.lua)
  function L.BarSpec()
    local GS = pfUI.gear and pfUI.gear.specs
    return GS and GS.BarSpec and GS.BarSpec()
  end

  -- ---------------------------------------------------------------- every setting

  -- A layout keeps every setting (user, 25 Oct 2026: "every setting you have
  -- chosen should be saved inside that UI layout ... ANY MENU SELECTION
  -- ANYTHING"): a copy of pfUI_config, but not what belongs to the character
  -- in every layout - the layouts themselves, gear (sets, specs, queues),
  -- places (kept as .pos) and the version.
  -- (3 Dec 2026, Discord, Bread: "blizzard castbar coming back randomly") the "pfUI Octo or Blizzard" switches (C.blizz)
  -- were kept per layout: a layout saved while the cast bar was Blizzard's put it back on every switch into it (by zone:
  -- a raid, a battleground, at login). One choice for every layout now; older saved layouts still hold it: skipped.
  -- (17 Dec 2026, user in a raid: auto loot "not working" - a layout saved with Auto Loot off had switched it off) Auto
  -- Loot is a choice for the player, not a look: never saved with a layout, never put back from one.
  L.SHARED = { layouts = true, position = true, gear = true, version = true, blizz = true, autoloot = true }
  -- (17 Nov 2026, Barbeque_Squirrel: map resource icons "dissapear after relog and have to turn them back on") single
  -- settings every layout shares: the world map's marks. A layout switch (by zone, at login) put back the marks the layout
  -- was saved with. Never saved with a layout, never put back from one (older saved layouts still hold them: skipped).
  L.SHAREDKEYS = { gather = { mappins = true, pinherbs = true, pinore = true, pinfish = true } }
  -- (23 Dec 2026, user: "click casting rules change on profiles switch they should be the same") the spells on your clicks
  -- belong to the character: the rules (unitframes.clickcast...) and which frames use them (unitframes.<unit>.clickcast)
  local function Clicks(u, fn)
    if type(u) ~= "table" then return end
    for k, v in pairs(u) do
      if type(k) == "string" and string.find(k, "^clickcast") then fn(nil, k, v)
      elseif type(v) == "table" and v.clickcast ~= nil then fn(k, "clickcast", v.clickcast) end
    end
  end
  -- any rule of your own? (left = target and right = menu are the standard)
  function L.HasClicks(u)
    local own
    Clicks(u, function(unit, k, v)
      if not unit and k ~= "clickcasttarget" and v ~= "" and not (k == "clickcast" and v == "target") and not (k == "clickcast2" and v == "menu") then own = true end
    end)
    return own
  end
  -- the click casting of one set of unit frame settings into another
  function L.KeepClicks(from, to)
    if type(from) ~= "table" or type(to) ~= "table" or from == to then return end
    Clicks(from, function(unit, k, v)
      if not unit then to[k] = v elseif type(to[unit]) == "table" then to[unit][k] = v end
    end)
  end
  local function StripShared(out)
    if type(out.unitframes) == "table" then
      local t = {}
      for k, v in pairs(out.unitframes) do
        if type(v) == "table" and v.clickcast ~= nil then
          local u = {}
          for k2, v2 in pairs(v) do if k2 ~= "clickcast" then u[k2] = v2 end end
          t[k] = u
        elseif not (type(k) == "string" and string.find(k, "^clickcast")) then t[k] = v end
      end
      out.unitframes = t
    end
    for part, keys in pairs(L.SHAREDKEYS) do
      if type(out[part]) == "table" then
        local t = {}
        for k, v in pairs(out[part]) do if not keys[k] then t[k] = v end end
        out[part] = t
      end
    end
    return out
  end
  function L.CfgCopy()
    local out = {}
    for k, v in pairs(pfUI_config) do
      if not L.SHARED[k] then out[k] = Copy(v) end
    end
    return StripShared(out)
  end
  local function Same(a, b)
    if type(a) ~= "table" or type(b) ~= "table" then return a == b end
    for k, v in pairs(a) do if not Same(v, b[k]) then return false end end
    for k in pairs(b) do if a[k] == nil then return false end end
    return true
  end
  L.Same = Same
  -- (20 Dec 2026, "superoptimize": a save file of 10 MB, read at every login) each layout used to keep a full copy of
  -- every setting (~230 KB each), and every named profile carries all of them. Now the layouts share one full copy
  -- (s.base) and each keeps only what differs from it: sv.d = { set = changed or new values, del = settings the base
  -- has and this layout does not }. L.Cfg(s, sv) gives the full copy back, exactly as it was.
  local function Diff(base, t)
    local set, del
    for k, v in pairs(t) do
      local b = base[k]
      if type(v) == "table" and type(b) == "table" then
        local s2, d2 = Diff(b, v)
        if s2 then set = set or {} set[k] = s2 end
        if d2 then del = del or {} del[k] = d2 end
      elseif v ~= b then
        set = set or {}
        set[k] = Copy(v)
      end
    end
    for k in pairs(base) do
      if t[k] == nil then del = del or {} del[k] = true end
    end
    return set, del
  end
  local function Join(base, set, del)
    local out = {}
    for k, v in pairs(base) do
      local s2, d2 = set and set[k], del and del[k]
      if type(v) == "table" and (s2 == nil or type(s2) == "table") and d2 ~= true then
        out[k] = Join(v, s2, d2)
      elseif s2 ~= nil then
        out[k] = Copy(s2)
      elseif d2 ~= true then
        out[k] = v
      end
    end
    if set then
      for k, v in pairs(set) do if base[k] == nil then out[k] = Copy(v) end end
    end
    return out
  end
  local function Leaves(t)
    local n = 0
    for _, v in pairs(t or {}) do if type(v) == "table" then n = n + Leaves(v) else n = n + 1 end end
    return n
  end
  -- all the settings of one saved layout (nil: it was saved without any)
  function L.Cfg(s, sv)
    if type(sv) ~= "table" then return nil end
    if type(sv.cfg) == "table" then return sv.cfg end
    if type(sv.d) == "table" and type(s.base) == "table" then return Join(s.base, sv.d.set, sv.d.del) end
  end
  -- one layout's settings in, as differences. Read back and compared first: should they not match to the last value,
  -- the full copy is kept instead
  local function Put(s, sv, cfg)
    if type(s.base) ~= "table" then s.base = Copy(cfg) end
    local set, del = Diff(s.base, cfg)
    if Same(Join(s.base, set, del), cfg) then
      sv.d, sv.cfg = { set = set, del = del }, nil
    else
      sv.d, sv.cfg = nil, cfg
    end
  end
  -- every layout of one store (a character's C.layouts, or those inside a named profile) that still holds a full copy.
  -- fresh: the shared copy has drifted far from what is used now - take cfg as the new one
  function L.Pack(s, fresh)
    if type(s) ~= "table" or type(s.saved) ~= "table" then return end
    local full = {}
    for name, sv in pairs(s.saved) do
      if type(sv) == "table" and (fresh or type(sv.cfg) == "table") then full[name] = L.Cfg(s, sv) end
    end
    if fresh then
      s.base = Copy(fresh)
    elseif type(s.base) ~= "table" then
      local _, any = next(full)
      s.base = full[s.current] and Copy(full[s.current]) or any and Copy(any) or nil
    end
    for name, cfg in pairs(full) do Put(s, s.saved[name], cfg) end
  end
  L.DRIFT = 600
  function L.PutCfg(s, sv, cfg)
    Put(s, sv, cfg)
    if sv.d and Leaves(sv.d.set) > L.DRIFT then L.Pack(s, cfg) end
  end
  L.Pack(Store())
  for _, p in pairs(_G.pfUI_profiles or {}) do
    if type(p) == "table" and type(p.layouts) == "table" then L.Pack(p.layouts) end
  end
  -- (23 Dec 2026) once: rules that only an older saved layout still has come over to the character
  function L.FindClicks()
    local s = Store()
    if s.clicks == "1" then return end
    s.clicks = "1"
    if type(pfUI_config.unitframes) ~= "table" or L.HasClicks(pfUI_config.unitframes) then return end
    for _, name in ipairs(s.list or {}) do
      local cfg = L.Cfg(s, s.saved and s.saved[name])
      if cfg and L.HasClicks(cfg.unitframes) then
        L.KeepClicks(cfg.unitframes, pfUI_config.unitframes)
        return name
      end
    end
  end
  if L.FindClicks() then
    local f = CreateFrame("Frame")
    f:RegisterEvent("PLAYER_ENTERING_WORLD")
    f:SetScript("OnEvent", function()
      this:UnregisterAllEvents()
      if L.LIVE and L.LIVE.unitframes then pcall(L.LIVE.unitframes) end
    end)
  end
  -- into the live settings in place: modules keep their own handles on parts
  -- of pfUI_config, so tables are filled, never swapped; a setting the saved
  -- copy does not have (newer than it) keeps its value
  local function Assign(dst, src)
    for k, v in pairs(src) do
      if type(v) == "table" then
        if type(dst[k]) ~= "table" then dst[k] = {} end
        Assign(dst[k], v)
      else
        dst[k] = v
      end
    end
  end
  -- what each part does to show new settings at once; a changed part without
  -- one takes a reload
  L.LIVE = {
    cdm = function() if pfUI.cdm and pfUI.cdm.Changed then pfUI.cdm.Changed() end end,
    powerbar = function() if pfUI.powerbar and pfUI.powerbar.Apply then pfUI.powerbar.Apply() end end,
    unitframes = function() if pfUI.ufOcto and pfUI.ufOcto.ApplyAll then pfUI.ufOcto.ApplyAll() end end,
    bars = function() if pfUI.bars and pfUI.bars.UpdateConfig then pfUI.bars:UpdateConfig() end end,
    meters = function()
      local M = pfUI.meters
      if M and M.RestyleAll then M.RestyleAll() end
    end,
    plates = function() if pfUI.plates and pfUI.plates.Refresh then pfUI.plates.Refresh() end end,
    castbar = function()
      local CB = pfUI.castbarOcto
      if CB and CB.Apply then for _, u in ipairs({ "player", "target", "focus" }) do pcall(CB.Apply, u) end end
    end,
    swing = function() if pfUI.swing and pfUI.swing.ApplyLayout then pfUI.swing.ApplyLayout() end end,
    mapstyle = function() if pfUI.minimap and pfUI.minimap.ApplyStyle then pfUI.minimap.ApplyStyle() end end,
    mapauto = function() end,
    bagsocto = function() if pfUI.bagsOcto and pfUI.bagsOcto.Refresh then pfUI.bagsOcto.Refresh() end end,
    abuttons = function() if pfUI.addonbuttons and pfUI.addonbuttons.UpdateConfig then pfUI.addonbuttons:UpdateConfig() end end,
    blizz = function()
      local BZ = pfUI.blizz
      if not (BZ and BZ.S) then return end
      for id in pairs(BZ.S) do
        local want = C.blizz[id] == "1"
        if (BZ.state[id] == "blizz") ~= want then BZ.Set(id, want and "blizz" or "octo") end
      end
    end,
    unlock = function() end, gui = function() end,
    -- (the arrow's window and Loot & Spam: put back after the frames are placed)
    chat = function() if pfUI.chat and pfUI.chat.RefreshChat then pfUI.chat.RefreshChat() end end,
    panel = function() end,
    -- (the user wants no reload questions, 26 Oct 2026: parts read at login take
    -- the new settings now and draw them fully at the next reload by themselves)
    buffs = function() if pfUI.buff and pfUI.buff.UpdateConfig then pfUI.buff:UpdateConfig() end end,
    buffbar = function() end, sct = function()
      -- (23 Dec 2026) the areas go where this layout has them at once; switched off here and on there: the game's own
      -- numbers follow
      local CT = pfUI.sct and pfUI.sct.CT
      local db, bl = pfUI_config.sct, pfUI_config.blizz
      if not CT or not CT.panels or type(db) ~= "table" then return end
      if type(bl) == "table" and CT.SetEnabled and (db.enabled and true or false) ~= (bl.combattext == "0") then CT:SetEnabled(db.enabled) end
      if CT.Order then CT:Order() end
      for key in pairs(CT.panels) do if db.areas and db.areas[key] then CT:PlaceArea(key) end end
    end, global = function() end, tooltip = function() end,
    appearance = function()
      if pfUI.ufOcto and pfUI.ufOcto.ApplyAll then pcall(pfUI.ufOcto.ApplyAll) end
      if pfUI.bars and pfUI.bars.UpdateConfig then pcall(pfUI.bars.UpdateConfig, pfUI.bars) end
    end,
  }
  -- the saved settings in, each changed part shown; the parts that cannot
  -- change without a reload, by name
  function L.ApplyCfg(cfg)
    if type(cfg) ~= "table" then return {} end
    -- (a copy without the shared keys, so a layout saved before them cannot put them back)
    local copy = {}
    for k, v in pairs(cfg) do copy[k] = v end
    cfg = StripShared(copy)
    local changed, needs = {}, {}
    -- (BigWigs' places belong to one layout: never left over in one without)
    if type(cfg.bigwigs) == "table" and type(pfUI_config.bigwigs) == "table" then pfUI_config.bigwigs.place = Copy(cfg.bigwigs.place) end
    local live = {}
    for part in pairs(L.SHAREDKEYS) do live[part] = pfUI_config[part] end
    live.unitframes = pfUI_config.unitframes
    live = StripShared(live)
    for k, v in pairs(cfg) do
      local now = pfUI_config[k]
      if live[k] ~= nil then now = live[k] end
      if not L.SHARED[k] and not Same(now, v) then changed[k] = true end
    end
    -- (the bottom bars' own texts take a reload; the arrow's settings do not)
    if changed.panel and type(cfg.panel) == "table" and type(pfUI_config.panel) == "table" then
      for k, v in pairs(cfg.panel) do
        if not string.find(k, "^arrow") and not Same(pfUI_config.panel[k], v) then table.insert(needs, "bottom bars") break end
      end
    end
    for k, v in pairs(cfg) do
      if not L.SHARED[k] and changed[k] then
        if type(v) == "table" then
          if type(pfUI_config[k]) ~= "table" then pfUI_config[k] = {} end
          -- (22 Dec 2026) the cooldown rows and their spells are lists: a layout with fewer of them kept the rest of the
          -- one before it
          local rows = k == "cdm" and type(v.bars) == "table" and pfUI_config.cdm.bars
          if type(rows) == "table" then for i = table.getn(rows), 1, -1 do table.remove(rows, i) end end
          -- (a switched-off part is only a note in this list: one the layout does not have is on)
          if k == "disabled" then for m in pairs(pfUI_config[k]) do if v[m] == nil then pfUI_config[k][m] = nil end end end
          Assign(pfUI_config[k], v)
          if type(rows) == "table" and table.setn then pcall(table.setn, rows, table.getn(v.bars)) end
        else
          pfUI_config[k] = v
        end
      end
    end
    -- more or fewer meter windows: made or taken away now
    local M, want = pfUI.meters, cfg.meters and tonumber(cfg.meters.windows)
    if M and M.windows and want then
      for _ = 1, 6 do if table.getn(M.windows) < want and M.AddWindow then M.AddWindow() else break end end
      for _ = 1, 6 do if table.getn(M.windows) > want and M.RemoveWindow then M.RemoveWindow(table.getn(M.windows)) else break end end
    end
    for k in pairs(changed) do
      local fn = L.LIVE[k]
      if fn then pcall(fn) else table.insert(needs, k) end
    end
    return needs
  end

  -- what the layout you are in looks like now
  local function Snapshot()
    local M = pfUI.meters
    return { pos = Copy(C.position or {}), meters = (C.meters and C.meters.hidden == "1") and "0" or "1", bars = L.ReadBars(),
             cfg = L.CfgCopy(),
             gear = Store().saved[Store().current] and Store().saved[Store().current].gear or "" }
  end
  function L.SaveCurrent()
    local s = Store()
    if pfUI.bigwigs and pfUI.bigwigs.Keep then pcall(pfUI.bigwigs.Keep) end
    local keep = s.saved[s.current] or {}
    local snap = Snapshot()
    keep.pos, keep.meters = snap.pos, snap.meters
    L.PutCfg(s, keep, snap.cfg)
    -- its picture for the options (modules/layouts-ready.lua); a frame that cannot be read never stops a save
    local RL = pfUI.readylayouts
    if RL and RL.Shoot then
      local good, pic = pcall(RL.Shoot)
      if good and pic then keep.pic = pic end
    end
    -- (a talent spec with its own spells keeps the bars, per layout; L.holdBars
    -- while a spec swap switches layout: the bars on now belong to the spec left)
    if not L.holdBars then
      local spec = L.BarSpec()
      if spec then spec.bars[s.current] = snap.bars else keep.bars = snap.bars end
    end
    keep.gear = keep.gear or ""
    s.saved[s.current] = keep
  end

  L.Copy = Copy
  -- every frame layout mode knows goes where this layout has it
  local function Place()
    for name, frame in pairs(pfUI.movables or {}) do
      local f = frame or _G[name]
      if f then pcall(UpdateMovable, f) end
    end
    -- (meter windows and other frames that place themselves)
    if pfUI.meters and pfUI.meters.windows then
      for _, w in ipairs(pfUI.meters.windows) do
        if w.free and not (C.position and C.position[w:GetName()]) and pfUI.meters.ResetPosition then
          pfUI.meters.ResetPosition(w)
        end
      end
    end
  end

  L.Place = Place
  function L.Switch(name, why)
    local s = Store()
    if not name or name == s.current then return end
    if UnitAffectingCombat("player") then
      -- (frames move fine in combat on 1.12, but a jump mid-fight helps nobody)
      L.pending = name
      Say(name .. " goes on when combat ends.")
      return
    end
    L.SaveCurrent()
    local target = s.saved[name]
    if not target then
      target = Snapshot()
      target.gear = ""
      s.saved[name] = target
    end
    -- the small on-screen buttons stay where they are in every layout, those
    -- made later too (user, 25 Oct 2026: "hard locked in place in whichever
    -- UI layout you use")
    local fixed = {}
    for _, n in ipairs(L.FIXED) do fixed[n] = C.position and C.position[n] end
    C.position = Copy(target.pos or {})
    for _, n in ipairs(L.FIXED) do C.position[n] = fixed[n] and Copy(fixed[n]) or nil end
    pfUI_config.position = C.position
    -- (22 Dec 2026) settings a ready-made layout brought along that no other layout has go with it
    if pfUI.readylayouts and pfUI.readylayouts.TakeOut then pfUI.readylayouts.TakeOut(s.current) end
    local left = s.current
    s.current = name
    -- the keys it has of its own (25 Dec 2026)
    pfUI.keys.Apply()
    -- (25 Dec 2026) a layout made of the game's own frames brings them, and what you had picked yourself comes back after it
    if pfUI.readylayouts and pfUI.readylayouts.Frames then pfUI.readylayouts.Frames(left, true) end
    -- every other setting of the layout (a layout saved before this has none:
    -- it takes the ones on now, and keeps them from here on)
    local needs = L.ApplyCfg(L.Cfg(s, target))
    Place()
    if pfUI.blizz and pfUI.blizz.Settle then pfUI.blizz.Settle() end
    if pfUI.readylayouts and pfUI.readylayouts.Tidy then pcall(pfUI.readylayouts.Tidy) end
    -- (the arrow's window as this layout had it: meters docked in it or not)
    if pfUI.panel and pfUI.panel.ArrowRefresh then pcall(pfUI.panel.ArrowRefresh) end
    if pfUI.meters and pfUI.meters.ShowAll then pfUI.meters.ShowAll(target.meters ~= "0") end
    -- its own spells on the action bars - ONLY when ticked for this layout (9 Nov 2026,
    -- players: "keybinds just dropping or resetting". It was on unless unticked, and one click
    -- on the layout button put another layout's old copy of all 120 slots back on the bars)
    if target.ownbars == "1" then
      local spec = L.BarSpec()
      if spec then
        if spec.bars[name] and not L.holdBars then L.WriteBars(spec.bars[name]) end
      elseif target.bars then
        L.WriteBars(target.bars)
      end
    end
    if target.gear and target.gear ~= "" and pfUI.gear and C.gear.sets[target.gear] then pfUI.gear.Equip(target.gear) end
    if pfUI.bigwigs and pfUI.bigwigs.Place then pcall(pfUI.bigwigs.Place) end
    L.Paint()
    Say(name .. (why and (" (" .. why .. ")") or "") .. ".")
    -- (parts that only draw their new settings fully after a reload: noted,
    -- never asked - the user wants no reload questions, 26 Oct 2026)
    L.needsReload = (needs and table.getn(needs) > 0) and table.concat(needs, ", ") or nil
  end

  -- from the options: some parts only draw their new settings after a reload, then it comes by itself, once
  function L.Go(name)
    if name == Store().current then return end
    L.needsReload = nil
    L.Switch(name)
    if L.needsReload and not UnitAffectingCombat("player") then ReloadUI() end
  end

  function L.Next()
    local s = Store()
    local i = 1
    for n, nm in ipairs(L.NAMES) do if nm == s.current then i = n end end
    L.Switch(L.NAMES[math.mod(i, table.getn(L.NAMES)) + 1])
  end

  -- ---------------------------------------------------------------- the button

  local b = CreateFrame("Button", "pfLayoutButton", UIParent)
  b:SetWidth(30)
  b:SetHeight(30)
  b:SetFrameStrata("MEDIUM")
  b:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", -300, 40)
  b:SetMovable(true)
  b:SetClampedToScreen(true)
  CreateBackdrop(b, nil, nil, .9)
  b.icon = b:CreateTexture(nil, "ARTWORK")
  b.icon:SetTexCoord(.08, .92, .08, .92)
  b.icon:SetPoint("TOPLEFT", b, "TOPLEFT", 2, -2)
  b.icon:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -2, 2)
  b.label = b:CreateFontString(nil, "OVERLAY")
  b.label:SetFont(pfUI.font_default, 10, "OUTLINE")
  b.label:SetPoint("TOP", b, "BOTTOM", 0, -2)
  b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  b:RegisterForDrag("LeftButton")
  L.button = b

  local menu
  local function Menu(owner)
    local W = pfUI.octoui and pfUI.octoui.W
    if not W then return end
    if menu then menu:Hide() end
    local opts = { { label = "UI layout", group = true } }
    for _, n in ipairs(L.NAMES) do
      table.insert(opts, { key = n, label = L.Hex(n) .. n .. "|r" .. (n == Store().current and "  |cff55ff77(on)|r" or ""), icon = L.Icon(n) })
    end
    table.insert(opts, { key = "_opt", label = "Layout options..." })
    menu = W.Menu(owner, opts, 170, function(k)
      if k == "_opt" then
        local O = pfUI.octoui.Options
        if O and O.Open then O:Open("layouts") end
      else
        L.Switch(k)
      end
    end)
    menu:SetFrameStrata("TOOLTIP")
    menu:Show()
  end

  b:SetScript("OnClick", function()
    if arg1 == "RightButton" then Menu(this) else L.Next() end
  end)
  b:SetScript("OnDragStart", function() if IsShiftKeyDown() then this:StartMoving() this.moving = true end end)
  b:SetScript("OnDragStop", function()
    if this.moving then this:StopMovingOrSizing() this.moving = nil SaveMovable(this) end
  end)
  b:SetScript("OnEnter", function()
    GameTooltip:SetOwner(this, "ANCHOR_TOP")
    GameTooltip:AddLine("UI layout: " .. Store().current)
    GameTooltip:AddLine("Click: next layout (" .. table.concat(L.NAMES, ", ") .. ")", 1, 1, 1)
    GameTooltip:AddLine("Right-click: pick one, or the options", 1, 1, 1)
    GameTooltip:AddLine("Shift + drag: move this button", .7, .7, .7)
    GameTooltip:Show()
  end)
  b:SetScript("OnLeave", function() GameTooltip:Hide() end)

  function L.Paint()
    local s = Store()
    b.icon:SetTexture(L.Icon(s.current))
    local r, g, bl = L.Color(s.current)
    b.label:SetText(s.current)
    b.label:SetTextColor(r, g, bl)
    if b.backdrop and b.backdrop.SetBackdropBorderColor then b.backdrop:SetBackdropBorderColor(r, g, bl, 1) end
    if s.button == "0" then b:Hide() else b:Show() end
  end
  if UpdateMovable then UpdateMovable(b) end
  L.Paint()

  -- ---------------------------------------------------------------- automatic

  if pfUI.context then
    pfUI.context.listeners.layouts = function(z, old)
      local s = Store()
      if s.auto ~= "1" then return end
      local want = s.byzone[z]
      if want and want ~= "" and want ~= s.current then L.Switch(want, pfUI.context.NAMES[z]) end
    end
  end
  local ev = CreateFrame("Frame")
  ev:RegisterEvent("PLAYER_REGEN_ENABLED")
  ev:SetScript("OnEvent", function()
    if L.pending then
      local n = L.pending
      L.pending = nil
      L.Switch(n)
    end
  end)

  -- /layout [name]
  _G.SLASH_PFLAYOUT1 = "/layout"
  _G.SlashCmdList.PFLAYOUT = function(msg)
    msg = string.gsub(msg or "", "^%s*(.-)%s*$", "%1")
    for _, n in ipairs(L.NAMES) do
      if string.lower(n) == string.lower(msg) then L.Switch(n) return end
    end
    if msg == "" then L.Next() else Say("/layout " .. table.concat(L.NAMES, " | ")) end
  end

  -- ---------------------------------------------------------------- options page

  local OU = pfUI.octoui
  local W = OU and OU.W
  local O = OU and OU.Options
  if not W or not O or not O.AddPage then return end

  local ZONES = { { "world", "Open world" }, { "dungeon", "Dungeons" }, { "raid", "Raids" }, { "bg", "Battlegrounds" }, { "arena", "Arenas" } }
  local function LayoutList()
    local out = { { key = "", label = "- stay as it is -" } }
    for _, n in ipairs(L.NAMES) do table.insert(out, { key = n, label = L.Hex(n) .. n .. "|r", icon = L.Icon(n) }) end
    return out
  end
  local function SetList()
    local out = { { key = "", label = "- none -" } }
    if pfUI.gear then for _, n in ipairs(pfUI.gear.Sets()) do table.insert(out, { key = n, label = n }) end end
    return out
  end

  local function Rebuild() if O.Rebuild then O:Rebuild("layouts") end end
  local function Ask(text, fn, box, start, yes)
    local open = _G["pfQuestionDialog"]
    if open and open:IsShown() then open:Hide() _G["pfQuestionDialog"] = nil end
    local function Yes()
      local input = this:GetParent().input
      fn(input and input:GetText())
    end
    CreateQuestionDialog(text, yes and { yes, Yes } or Yes, yes and { "Cancel" } or false, box)
    local d = _G["pfQuestionDialog"]
    if box and d and d.input then d.input:SetText(start or "") d.input:SetScript("OnEditFocusGained", function() this:HighlightText() end) d.input:SetFocus() d.input:HighlightText() end
  end
  function L.AskNew()
    Ask("A new UI layout, starting as a copy of " .. Store().current .. ". Its name:", function(v)
      local name, err = L.New(v)
      if not name then Say(err or "no layout made.") return end
      Say(name .. " made: switch to it and arrange it.")
      Rebuild()
    end, true, "")
  end
  function L.AskRename(name)
    Ask("Rename the " .. name .. " layout to:", function(v)
      local new, err = L.Rename(name, v)
      if not new then if err then Say(err .. ".") end return end
      Rebuild()
    end, true, name)
  end
  function L.AskDelete(name)
    local ok, why = true, nil
    if Store().current == name then ok, why = false, "switch to another layout first" end
    if table.getn(Store().list) <= 1 then ok, why = false, "the last layout stays" end
    if not ok then Say(name .. ": " .. why .. ".") return end
    Ask("Delete the " .. name .. " layout?\n\nIts frame places, spells and settings are lost. "
      .. "Places and specs that used it keep the layout they are in.", function()
      L.Delete(name)
      Rebuild()
    end, nil, nil, "Delete")
  end
  -- (23 Dec 2026, user: "you should have to click and then confirm not a single click loads it")
  function L.AskSwitch(name)
    local now = Store().current
    if name == now then return end
    Ask("Switch to " .. name .. "?\n\n" .. now .. ", the layout you are in, is saved first.", function()
      L.Go(name)
      if L.PaintTiles then L.PaintTiles() end
    end, nil, nil, "Switch")
  end
  -- a tile's right-click menu, at the mouse. Kept on the tile: made anew only when its words change
  function L.TileMenu(t)
    local nm, s = t.layout, Store()
    local on = nm == s.current
    local sig = nm .. (on and "\1" or "\2") .. L.Icon(nm)
    if t.menusig ~= sig then
      if t.menu then t.menu:Hide() end
      local o = { { label = nm, group = true } }
      if not on then table.insert(o, { key = "switch", label = "Switch to it...", icon = L.Icon(nm) }) end
      table.insert(o, { key = "rename", label = "Rename..." })
      table.insert(o, { key = "icon", label = "Picture..." })
      table.insert(o, { key = "color", label = "Next colour" })
      if on then table.insert(o, { label = "|cff888888Delete: switch to another first|r" })
      else table.insert(o, { key = "delete", label = "|cffff5555Delete...|r" }) end
      t.menu = W.Menu(t, o, 210, function(k)
        if k == "switch" then L.AskSwitch(nm)
        elseif k == "rename" then L.AskRename(nm)
        elseif k == "icon" then L.PickIcon(nm, t)
        elseif k == "color" then L.NextColor(nm)
        elseif k == "delete" then L.AskDelete(nm) end
      end)
      t.menusig = sig
    end
    GameTooltip:Hide()
    local m = t.menu
    m:SetFrameStrata("FULLSCREEN_DIALOG")
    m.away = 0
    m:Show()
    local x, y = GetCursorPosition()
    local e = m:GetEffectiveScale()
    if x and y and e and e > 0 then
      m:ClearAllPoints()
      m:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x / e, y / e)
    end
  end
  function L.PickIcon(name, owner)
    local GO = pfUI.gearOcto
    if not (GO and GO.IconPicker) then return end
    local extra = {}
    for _, n in ipairs(L.NAMES) do table.insert(extra, L.Icon(n)) end
    for _, t in pairs(L.ICON) do table.insert(extra, t) end
    local p = GO.IconPicker(owner, L.Icon(name), extra, function(path)
      Store().icons[name] = path
      L.Paint()
      if L.PaintTiles then L.PaintTiles() end
    end)
    if p then p:SetFrameStrata("FULLSCREEN_DIALOG") end
  end
  function L.NextColor(name)
    local _, _, _, i = L.Color(name)
    Store().colors[name] = tostring(math.mod(i, table.getn(L.COLORS)) + 1)
    L.Paint()
    if L.PaintTiles then L.PaintTiles() end
  end

  -- a soft wash of a colour, strongest at the bottom; the words stay white on
  -- the dark card (user, 25 Oct 2026: coloured text on its own colour was hard
  -- to read - SetVertexColor after SetGradientAlpha had filled the tile solid)
  function L.Wash(t, r, g, b)
    if t.SetGradientAlpha then
      t:SetVertexColor(1, 1, 1, 1)
      t:SetGradientAlpha("VERTICAL", r, g, b, .28, r, g, b, 0)
    else
      t:SetVertexColor(r, g, b, .14)
    end
  end
  -- the layouts as coloured tiles: click = switch, right-click = its menu
  -- (22 Dec 2026) each with a picture of itself, four across the whole page, every edge on a whole pixel
  local PER, HEAD = 4, 44
  local function Tiles(p)
    local n = min(12, table.getn(L.NAMES) + 1)
    local rows = math.ceil(n / PER)
    local box = W.Box(p, 10)
    local px = pfUI.api.ScreenPixel and pfUI.api.ScreenPixel(box:GetEffectiveScale()) or 1
    if not (px > .01 and px < 10) then px = 1 end
    local function P(v) return math.floor(v / px + .5) * px end
    local GAP = P(10)
    local TW = P((box:GetWidth() - (PER + 1) * GAP) / PER - px / 2)
    local PH = P(TW * 9 / 16)
    local TH = PH + P(HEAD)
    box:SetHeight(rows * (TH + GAP) + GAP)
    local tiles = {}
    L.tiles = tiles
    local function Tile(i)
      if tiles[i] then return tiles[i] end
      local t = CreateFrame("Button", nil, box)
      t:SetWidth(TW)
      t:SetHeight(TH)
      t:SetPoint("TOPLEFT", box, "TOPLEFT", GAP + math.mod(i - 1, PER) * (TW + GAP), -GAP - math.floor((i - 1) / PER) * (TH + GAP))
      W.Flat(t, W.C.card, 1, W.C.line)
      W.Hover(t, .08)
      t.band = t:CreateTexture(nil, "ARTWORK")
      t.band:SetTexture("Interface\\Buttons\\WHITE8X8")
      t.band:SetPoint("TOPLEFT", t, "TOPLEFT", 1, -1)
      t.band:SetPoint("BOTTOMRIGHT", t, "TOPRIGHT", -1, -4)
      t.shot = CreateFrame("Frame", nil, t)
      t.shot:SetPoint("TOPLEFT", t, "TOPLEFT", px, -4)
      t.shot:SetWidth(TW - 2 * px)
      t.shot:SetHeight(PH - 4)
      t.glow = t:CreateTexture(nil, "BORDER")
      t.glow:SetTexture("Interface\\Buttons\\WHITE8X8")
      t.glow:SetPoint("TOPLEFT", t, "TOPLEFT", 1, -5)
      t.glow:SetPoint("BOTTOMRIGHT", t, "BOTTOMRIGHT", -1, 1)
      t.icon = t:CreateTexture(nil, "OVERLAY")
      t.icon:SetWidth(30)
      t.icon:SetHeight(30)
      t.icon:SetTexCoord(.07, .93, .07, .93)
      t.icon:SetPoint("BOTTOMLEFT", t, "BOTTOMLEFT", 7, 7)
      t.name = W.Font(t:CreateFontString(nil, "OVERLAY"), 14, 1, 1, 1)
      t.name:SetShadowColor(0, 0, 0, 1)
      t.name:SetShadowOffset(1, -1)
      t.name:SetPoint("TOPLEFT", t.icon, "TOPRIGHT", 8, -1)
      t.name:SetWidth(TW - 110)
      t.name:SetJustifyH("LEFT")
      t.sub = W.Font(t:CreateFontString(nil, "OVERLAY"), 10, .82, .83, .87)
      t.sub:SetShadowColor(0, 0, 0, 1)
      t.sub:SetShadowOffset(1, -1)
      t.sub:SetPoint("TOPLEFT", t.name, "BOTTOMLEFT", 0, -2)
      t.sub:SetWidth(TW - 56)
      t.sub:SetJustifyH("LEFT")
      t.on = W.Font(t:CreateFontString(nil, "OVERLAY"), 10, 1, 1, 1)
      t.on:SetPoint("BOTTOMRIGHT", t, "BOTTOMRIGHT", -8, 24)
      t:RegisterForClicks("LeftButtonUp", "RightButtonUp")
      t:SetScript("OnClick", function()
        local nm = this.layout
        if not nm then L.AskNew() return end
        if arg1 == "RightButton" then L.TileMenu(this) else L.AskSwitch(nm) end
      end)
      t:SetScript("OnEnter", function()
        GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
        if this.layout then
          GameTooltip:AddLine(this.layout)
          GameTooltip:AddLine(this.layout == Store().current and "You are in it now." or "Click: switch to it. It asks first.", 1, 1, 1)
          GameTooltip:AddLine("Right-click: all its options, delete too", 1, 1, 1)
        else
          GameTooltip:AddLine("New layout")
          GameTooltip:AddLine("Starts as a copy of the layout you are in: frames, spells, meters.", 1, 1, 1, 1)
        end
        GameTooltip:Show()
      end)
      t:SetScript("OnLeave", function() GameTooltip:Hide() end)
      tiles[i] = t
      return t
    end
    function L.PaintTiles()
      local s = Store()
      -- (the pictures only while somebody looks: the search builds this page unseen)
      local RL = box:IsVisible() and pfUI.readylayouts
      for i, nm in ipairs(L.NAMES) do
        local t = Tile(i)
        if RL and RL.Shoot then
          local text = s.saved[nm] and s.saved[nm].pic
          if nm == s.current then
            local good, now = pcall(RL.Shoot)
            text = good and now or text
          end
          local pic = RL.Shot(text)
          if not pic then
            -- never on since pictures came: a ready-made one from its plan, else just the view
            pic = RL.SpecOf(RL.Store().made[nm])
            if not pic and not t.none then
              t.none = W.Font(t.shot:CreateFontString(nil, "OVERLAY"), 11, .9, .91, .94)
              t.none:SetPoint("CENTER", t.shot, "CENTER", 0, 0)
              t.none:SetText("Its picture comes when you use it")
            end
          end
          if t.none then if pic then t.none:Hide() else t.none:Show() end end
          RL.Paint(t.shot, pic or { W = 1920, H = 1080, boxes = {} }, TW - 2 * px, PH - 4)
          t.shot:Show()
        end
        local r, g, b = L.Color(nm)
        t.layout = nm
        t.band:SetVertexColor(r, g, b, 1)
        L.Wash(t.glow, r, g, b)
        t.icon:SetTexture(L.Icon(nm))
        t.icon:SetVertexColor(1, 1, 1)
        t.name:SetText(nm)
        t.name:SetTextColor(1, 1, 1)
        local sv = s.saved[nm]
        local bits = {}
        if sv and sv.gear and sv.gear ~= "" then table.insert(bits, sv.gear) end
        if sv and sv.ownbars == "1" then table.insert(bits, "own spells") end
        if sv and sv.meters == "0" then table.insert(bits, "no meters") end
        t.sub:SetText(table.concat(bits, " - "))
        if nm == s.current then
          t:SetBackdropBorderColor(r, g, b, 1)
          t.on:SetText("|cff55ff77ON NOW|r")
        else
          t:SetBackdropBorderColor(W.C.line[1], W.C.line[2], W.C.line[3], 1)
          t.on:SetText("")
        end
        t:Show()
      end
      local add = Tile(table.getn(L.NAMES) + 1)
      add.layout = nil
      if add.shot then add.shot:Hide() end
      if add.none then add.none:Hide() end
      add.band:SetVertexColor(.4, .42, .46, 1)
      L.Wash(add.glow, .4, .42, .46)
      add.icon:SetTexture("Interface\\Icons\\Spell_ChargePositive")
      add.name:SetText("+ New layout")
      add.name:SetTextColor(.85, .86, .9)
      add.sub:SetText("copy of the one you are in")
      add.on:SetText("")
      add:SetBackdropBorderColor(W.C.line[1], W.C.line[2], W.C.line[3], 1)
      if table.getn(L.NAMES) >= 12 then add:Hide() else add:Show() end
      for i = table.getn(L.NAMES) + 2, table.getn(tiles) do tiles[i]:Hide() end
    end
    box:SetScript("OnShow", function() L.PaintTiles() end)
    L.PaintTiles()
  end

  local function Build(p)
    W.Heading(p, "Your layouts", {
      on = { function() return Store().button ~= "0" end, function(v) Store().button = v and "1" or "0" L.Paint() end,
        "The layout button on your screen." },
      about = "Layouts - Normal, Raid, PvP and any you make - each remember where every frame is (everything you move "
        .. "in Move frames), whether the meters show, a gear set and, only if you tick Its own spells, the spells "
        .. "on your action bars. Switch with the "
        .. "button on your screen (click = next, right-click = pick), /layout, or a tile here. Whatever you arrange "
        .. "while in a layout is kept for it. A talent spec can pick a layout too (Gear > Talent specs): changing spec "
        .. "at the Brainwashing Device switches to it, with that spec's own spells in it." })
    W.Card(p, "Saved layouts", { tip = "Click one to switch: it asks first, and the layout you are in is saved. Right-click to rename it, change its picture or colour, or delete it." })
    Tiles(p)
    W.Buttons(p, {
      { "Move frames", function() if pfUI.unlock then pfUI.unlock:Show() end end, 120,
        "Arrange this layout: what you move is kept for the layout you are in." },
      { "Keys for this layout", function()
        local KM = pfUI.keymap
        if not KM then return end
        if not (KM.frame and KM.frame:IsShown()) then KM:Toggle() end
        KM.Scope(pfUI.keys.Current())
      end, 150, "Your keys are the same in every layout. Here you give the layout you are in some of its own (Key Map)." },
      { "Copy this layout to the others", function() Ask("Make every other saved layout the same as " .. L.Store().current
        .. "?\nTheir places and settings are replaced, that cannot be undone.", function()
        L.SaveCurrent()
        local s = Store()
        for _, n in ipairs(L.NAMES) do
          if n ~= s.current then
            local gear = s.saved[n] and s.saved[n].gear or ""
            s.saved[n] = Copy(s.saved[s.current])
            s.saved[n].gear = gear
          end
        end
        Say("every layout now has the " .. s.current .. " layout's places.")
        L.PaintTiles()
      end) end, 210, "Start the other layouts from this one." },
    })
    W.Card(p, "Automatic", { on = { function() return Store().auto == "1" end, function(v) Store().auto = v and "1" or "0" end,
      "Change the layout by itself when you enter these places." } })
    for _, z in ipairs(ZONES) do
      local zone = z[1]
      W.Dropdown(p, z[2], "The layout that goes on here.", LayoutList,
        function() return Store().byzone[zone] or "" end, function(v) Store().byzone[zone] = v end)
    end
    for _, n in ipairs(L.NAMES) do
      local nm = n
      W.Card(p, L.Hex(nm) .. nm .. "|r", { tip = "What else the " .. nm .. " layout changes." })
      W.Check(p, "Meters shown", nil, function()
        local t = Store().saved[nm]
        return not t or t.meters ~= "0"
      end, function(v)
        local t = Store().saved[nm] or Snapshot()
        t.meters = v and "1" or "0"
        Store().saved[nm] = t
        if L.PaintTiles then L.PaintTiles() end
      end)
      W.Check(p, "Its own spells", "This layout keeps its own spells, items and macros on the action bars: "
        .. "what you put there while in it comes back when you switch to it. (A talent spec with its own "
        .. "spells keeps them per layout instead.) Off unless you tick it: switching layouts never touches "
        .. "your action bars otherwise.", function()
        local t = Store().saved[nm]
        return t and t.ownbars == "1"
      end, function(v)
        local t = Store().saved[nm] or Snapshot()
        t.ownbars = v and "1" or "0"
        Store().saved[nm] = t
        if L.PaintTiles then L.PaintTiles() end
      end)
      W.Dropdown(p, "Gear set", "Put on when this layout goes on.", SetList,
        function() local t = Store().saved[nm] return t and t.gear or "" end,
        function(v) local t = Store().saved[nm] or Snapshot() t.gear = v Store().saved[nm] = t if L.PaintTiles then L.PaintTiles() end end)
    end
  end

  O:AddPage("UI layouts", "layouts", "Your layouts", Build)
end)
