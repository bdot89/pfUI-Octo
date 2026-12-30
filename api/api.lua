if UpsiUI_Skip then return end pfUI.api = { }

-- load pfUI environment
setfenv(1, pfUI:GetEnvironment())

-- Client API shortcuts
gfind = string.gmatch or string.gfind
mod = math.mod or mod

-- [ strsplit ]
-- Splits a string using a delimiter.
-- 'delimiter'  [string]        characters that will be interpreted as delimiter
--                              characters (bytes) in the string.
-- 'subject'    [string]        String to split.
-- return:      [list]          a list of strings.
function pfUI.api.strsplit(delimiter, subject)
  if not subject then return nil end
  local delimiter, fields = delimiter or ":", {}
  local pattern = string.format("([^%s]+)", delimiter)
  string.gsub(subject, pattern, function(c) fields[table.getn(fields)+1] = c end)
  return unpack(fields)
end

-- [ isempty ]
-- Returns true if a table is empty or not existing, otherwise false.
-- 'tbl'         [table]        the table that shall be checked
-- return:      [boolean]       result of the check.
function pfUI.api.isempty(tbl)
  if not tbl then return true end
  for k, v in pairs(tbl) do
    return false
  end
  return true
end

-- [ checkversion ]
-- Compares a given version (major,minor,fix) and compares it to the current
-- 'chkmajor'   [number]        the major number to check
-- 'chkminor'   [number]        the minor number to check
-- 'chkfix'     [number]        the fix number to check
--
-- return:      [boolean]       true when the current version is smaller or equal
--                              to the given value, otherwise returns nil.
local major, minor, fix = nil, nil, nil
function pfUI.api.checkversion(chkmajor, chkminor, chkfix)
  if not major and not minor and not fix then
    -- load and convert current version
    major, minor, fix = pfUI.api.strsplit(".", tostring(pfUI_config.version))
    major, minor, fix = tonumber(major) or 0, tonumber(minor) or 0, tonumber(fix) or 0
  end

  local chkversion = chkmajor + chkminor/100 + chkfix/10000
  local curversion = major + minor/100 + fix/10000
  return curversion <= chkversion and true or nil
end

-- [ UnitInRange ]
-- Returns whether a party/raid member is nearby.
-- It takes care of the rangecheck module if existing.
-- unit         [string]        A unit to query (string, unitID)
-- return:      [bool]          "1" if in range otherwise "nil"
local RangeCache = {}
function pfUI.api.UnitInRange(unit)
  if not UnitExists(unit) or not UnitIsVisible(unit) then
    return nil
  elseif CheckInteractDistance(unit, 4) then
    return 1
  else
    return librange:UnitInSpellRange(unit)
  end
end

-- [ RunOOC ]
-- Runs a function once, as soon as the combat lockdown fades.
-- func         [function]      The function that shall run ooc.
-- return:      [bool]          true if the function was added,
--                              nil if the function already exists in queue
local queue, frame = {}
function pfUI.api.RunOOC(func)
  if not frame then
    frame = CreateFrame("Frame")
    frame:SetScript("OnUpdate", function()
      if InCombatLockdown and InCombatLockdown() then return end
      for key, func in pairs(queue) do func(); queue[key] = nil end
      -- octo (16 Nov 2026): asleep while the queue is empty (it ran on every frame for good once used)
      if not next(queue) then this:Hide() end
    end)
  end

  if not queue[tostring(func)] then
    queue[tostring(func)] = func
    frame:Show()
    return true
  end
end

-- [ UnitHasBuff ]
-- Returns whether a unit has the given buff or not.
-- unit         [string]        A unit to query (string, unitID)
-- buff         [string]        The texture of the buff.
-- return:      [bool]          true if unit has buff otherwise "nil"
function pfUI.api.UnitHasBuff(unit, buff)
  local hasbuff = nil
  for i=1,32 do
    if UnitBuff(unit, i) == buff then
      hasbuff = true
      break
    end
  end

  return hasbuff
end

-- [[ GetUnitColor ]]
-- Returns an escape string for the unit aswell as the RGB values
-- unit         [string]        the unitstring
-- return:      [table]         string, r, g, b
function pfUI.api.GetUnitColor(unitstr)
  local _, class = UnitClass(unitstr)

  local r, g, b = .8, .8, .8
  if RAID_CLASS_COLORS[class] then
    r, g, b = RAID_CLASS_COLORS[class].r, RAID_CLASS_COLORS[class].g, RAID_CLASS_COLORS[class].b
  end

  return pfUI.api.rgbhex(r,g,b), r, g, b
end

-- [ strvertical ]
-- Creates vertical text using linebreaks. Multibyte char friendly.
-- 'str'        [string]        String to columnize.
-- return:      [string]        the string tranformed to a column.
function pfUI.api.strvertical(str)
  local _, len = string.gsub(str,"[^\128-\193]", "")
  if (len == string.len(str)) then
    return string.gsub(str, "(.)", "%1\n")
  else
    return string.gsub(str,"([%z\1-\127\194-\244][\128-\191]*)", "%1\n")
  end
end

-- [ round ]
-- Rounds a float number into specified places after comma.
-- 'input'      [float]         the number that should be rounded.
-- 'places'     [int]           amount of places after the comma.
-- returns:     [float]         rounded number.
function pfUI.api.round(input, places)
  if not places then places = 0 end
  if type(input) == "number" and type(places) == "number" then
    local pow = 1
    for i = 1, places do pow = pow * 10 end
    return floor(input * pow + 0.5) / pow
  end
end

-- [ clamp ]
-- Clamps a number between given range.
-- 'x'          [number]        the number that should be clamped.
-- 'min'        [number]        minimum value.
-- 'max'        [number]        maximum value.
-- returns:     [number]        clamped value: 'x', 'min' or 'max' value itself.
function pfUI.api.clamp(x, min, max)
  if type(x) == "number" and type(min) == "number" and type(max) == "number" then
    return x < min and min or x > max and max or x
  else
    return x
  end
end

-- [ modf ]
-- Returns integral and fractional part of a number.
-- 'f'          [float]        the number to breakdown.
-- returns:     [int],[float]  whole and fractional part.
function pfUI.api.modf(f)
  if modf then return modf(f) end
  if f > 0 then
    return math.floor(f), mod(f,1)
  end
  return math.ceil(f), mod(f,1)
end

-- [ GetSlashCommands ]
-- Lists all registeres slash commands
-- 'text'       [string]        optional, a specific command to find
-- return:      [list]          a list of all matching slash commands
function pfUI.api.GetSlashCommands(text)
  local cmds
  for k, v in pairs(_G) do
    if strfind(k, "^SLASH_") and (not text or v == text) then
      cmds = cmds or {}
      cmds[k] = v
    end
  end

  return cmds
end

-- [ RegisterSlashCommand ]
-- Lists all registeres slash commands
-- 'name'       [string]      name of the command
-- 'cmds'       [table]       table containing all slash command strings
-- 'func'       [function]    the function that should be assigned
-- 'force'      [boolean]     force assign the command even if aleady provided
--                            by another function/addon.
function pfUI.api.RegisterSlashCommand(name, cmds, func, force)
  local counter = 1

  for _, cmd in pairs(cmds) do
    if force or not pfUI.api.GetSlashCommands(cmd) then
      _G["SLASH_"..name..counter] = cmd
      counter = counter + 1
    end
  end

  _G.SlashCmdList[name] = func
end

-- [ GetCaptures ]
-- Returns the indexes of a given regex pattern
-- 'pat'        [string]         unformatted pattern
-- returns:     [numbers]        capture indexes
local capture_cache = {}
function pfUI.api.GetCaptures(pat)
  local r = capture_cache

  if not r[pat] then
    for a, b, c, d, e in gfind(gsub(pat, "%((.+)%)", "%1"), gsub(pat, "%d%$", "%%(.-)$")) do
      r[pat] = { a, b, c, d, e}
    end

    r[pat] = r[pat] or {}
  end

  return r[pat][1], r[pat][2], r[pat][3], r[pat][4], r[pat][5]
end

-- [ SanitizePattern ]
-- Sanitizes and convert patterns into gfind compatible ones.
-- 'pattern'    [string]         unformatted pattern
-- returns:     [string]         simplified gfind compatible pattern
local sanitize_cache = {}
function pfUI.api.SanitizePattern(pattern)
  if not sanitize_cache[pattern] then
    local ret = pattern
    -- escape magic characters
    ret = gsub(ret, "([%+%-%*%(%)%?%[%]%^])", "%%%1")
    -- remove capture indexes
    ret = gsub(ret, "%d%$","")
    -- catch all characters
    ret = gsub(ret, "(%%%a)","%(%1+%)")
    -- convert all %s to .+
    ret = gsub(ret, "%%s%+",".+")
    -- set priority to numbers over strings
    ret = gsub(ret, "%(.%+%)%(%%d%+%)","%(.-%)%(%%d%+%)")
    -- cache it
    sanitize_cache[pattern] = ret
  end

  return sanitize_cache[pattern]
end

-- [ PatternNeedle ]
-- octo (4 Dec 2026, "superoptimize"): the longest fixed piece of a game text template ("%s begins to cast %s." ->
-- " begins to cast "), or false when it has none of 3+ characters. Any text the template matches holds that piece
-- word for word, so a plain search for it (far cheaper than the capture pattern) rules most combat log lines out
-- before the pattern runs. Placeholders, '.', '$' and '%' are never part of a piece ('.' is "any character" in the
-- sanitized pattern).
-- 'pat'        [string]         unformatted pattern (a global string)
-- returns:     [string|false]   the piece
local needle_cache = {}
function pfUI.api.PatternNeedle(pat)
  local n = needle_cache[pat]
  if n == nil then
    local best = ""
    local text = gsub(pat, "%%[%d%$%.]*%a", ".")
    for chunk in string.gfind(text, "[^%.%$%%]+") do
      if string.len(chunk) > string.len(best) then best = chunk end
    end
    n = string.len(best) >= 3 and best or false
    needle_cache[pat] = n
  end
  return n
end
local PatternNeedle = pfUI.api.PatternNeedle

-- [ cmatch ]
-- Same as string.match but aware of capture indexes (up to 5)
-- 'str'        [string]         input string that should be matched
-- 'pat'        [string]         unformatted pattern
-- returns:     [strings]        matched string in capture order
local a, b, c, d, e
local _, va, vb, vc, vd, ve
local ra, rb, rc, rd, re
function pfUI.api.cmatch(str, pat)
  -- (octo) no fixed piece of the template in the text: it cannot match
  local needle = PatternNeedle(pat)
  if needle and not string.find(str, needle, 1, true) then return nil end
  -- read capture indexes
  a, b, c, d, e = GetCaptures(pat)
  _, _, va, vb, vc, vd, ve = string.find(str, pfUI.api.SanitizePattern(pat))

  -- put entries into the proper return values
  ra = e == 1 and ve or d == 1 and vd or c == 1 and vc or b == 1 and vb or va
  rb = e == 2 and ve or d == 2 and vd or c == 2 and vc or a == 2 and va or vb
  rc = e == 3 and ve or d == 3 and vd or a == 3 and va or b == 3 and vb or vc
  rd = e == 4 and ve or a == 4 and va or c == 4 and vc or b == 4 and vb or vd
  re = a == 5 and va or d == 5 and vd or c == 5 and vc or b == 5 and vb or ve

  return ra, rb, rc, rd, re
end

-- [ GetItemLinkByName ]
-- Returns an itemLink for the given itemname
-- 'name'       [string]         name of the item
-- returns:     [string]         entire itemLink for the given item
-- octo (from the ClassicAPI pfUI fork): found links are kept, and a name that
-- is not found stops being looked for after two tries - each try walks every
-- item id, a visible hitch on every tooltip / mail hover. Octo's custom items
-- live past the 25818 vanilla ids, so it looks up to 61000 (the fork's limit).
local itemlinks, itemmisses = {}, {}
function pfUI.api.GetItemLinkByName(name)
  if not name then return end
  if itemlinks[name] then return itemlinks[name] end
  if (itemmisses[name] or 0) >= 2 then return end
  for itemID = 1, 61000 do
    local itemName, hyperLink, itemQuality = GetItemInfo(itemID)
    if (itemName and itemName == name) then
      local _, _, _, hex = GetItemQualityColor(tonumber(itemQuality))
      itemlinks[name] = hex.. "|H"..hyperLink.."|h["..itemName.."]|h|r"
      return itemlinks[name]
    end
  end
  itemmisses[name] = (itemmisses[name] or 0) + 1
end

-- [ GetItemCount ]
-- Returns information about how many of a given item the player has.
-- 'itemName'   [string]         name of the item
-- returns:     [int]            the number of the given item
function pfUI.api.GetItemCount(itemName)
  local count = 0
  for bag = 4, 0, -1 do
    for slot = 1, GetContainerNumSlots(bag) do
      local _, itemCount = GetContainerItemInfo(bag, slot)
      if itemCount then
        local itemLink = GetContainerItemLink(bag,slot)
        local _, _, itemParse = strfind(itemLink, "(%d+):")
        local queryName = GetItemInfo(itemParse)
        if queryName and queryName ~= "" then
          if queryName == itemName then
            count = count + itemCount
          end
        end
      end
    end
  end

  return count
end

-- [ FindItem ]
-- Returns the bag and slot position of an item based on the name.
-- 'item'       [string]         name of the item
-- returns:     [int]            bag
--              [int]            slot
function pfUI.api.FindItem(item)
  for bag = 4, 0, -1 do
    for slot = 1, GetContainerNumSlots(bag) do
      local itemLink = GetContainerItemLink(bag,slot)
      if itemLink then
        local _, _, parse = strfind(itemLink, "(%d+):")
        local query = GetItemInfo(parse)
        if query and query ~= "" and string.lower(query) == string.lower(item) then
          return bag, slot
        end
      end
    end
  end

  return nil
end

-- [ WrongItem ] (25 Dec 2026: a warrior with a wand on the legs)
-- What the game says somebody wears is not always what they wear:
--   "realm": the server gives every transmogrified item a number of its own (1000000 and up), each realm counts for itself, and the game keeps
--            one item list for all realms: a number met on N'Zoth is another item on Y'Shaarj. Only seen when it cannot sit in that slot.
--   "look":  880001-999999 are DMorph's looks, written into what other players visibly wear.
-- 'link'       [string]     an item link or item string
-- 'slot'       [int]        the equipment slot, 1-19
-- returns:     [string]     "realm", "look" or nil (nothing wrong to see)
local HAND = "WEAPON WEAPONMAINHAND WEAPONOFFHAND 2HWEAPON SHIELD HOLDABLE "
local RANGE = "RANGED RANGEDRIGHT THROWN RELIC "
local FITS = { "HEAD ", "NECK ", "SHOULDER ", "BODY ", "CHEST ROBE ", "WAIST ", "LEGS ", "FEET ", "WRIST ", "HAND ", "FINGER ", "FINGER ",
  "TRINKET ", "TRINKET ", "CLOAK ", HAND, HAND, RANGE, "TABARD " }
function pfUI.api.WrongItem(link, slot)
  local _, _, id = string.find(link or "", "item:(%d+)")
  id = tonumber(id)
  if not id or id <= 880000 or not FITS[slot or 0] then return nil end
  if id < 1000000 then return "look" end
  -- (field 8 in the game, 9 with our compat\vanilla.lua's item level: take the one that reads like it)
  local _, _, _, _, _, _, _, a, b = GetItemInfo(id)
  local _, _, kind = string.find(tostring(a) .. " " .. tostring(b), "INVTYPE_(%w+)")
  if not kind or string.find(" " .. FITS[slot], " " .. kind .. " ", 1, true) then return nil end
  return "realm"
end

-- [ MailAddon ]
-- (26 Dec 2026, F...: "when you try to send multiple objects it does not go") The mail add-on that does the sending, if there is one.
-- "Mail" (shirsig) and TurtleMail take over ClickSendMailItemButton, so nothing else can put an item on a mail; both put a stand-in
-- in the place of the game's Send button, which answers every field: known by that too, whatever their folder is called.
-- returns:     [string]     its name, nil = none; [bool] true = the name is an add-on's folder
local MAILERS = { "TurtleMail", "OctoMail", "Mail", "Postal", "CT_MailMod", "GMail", "BulkMail", "MailTo", "OpenAll", "Postie" } -- (Postie by Apollyx, 30 Dec 2026: wanted beside us, so addoncompat.lua never asks to switch it off)
function pfUI.api.MailAddon()
  if IsAddOnLoaded then
    for _, n in ipairs(MAILERS) do if IsAddOnLoaded(n) then return n, true end end
  end
  local b = getglobal("SendMailMailButton")
  if type(b) == "table" and b.octoNobodyHasThis ~= nil then return "Another mail add-on" end
end

-- [ GetBagFamily ]
-- Returns information about the type of a bag such as Soul Bags or Quivers.
-- Available bagtypes are "BAG", "KEYRING", "SOULBAG", "QUIVER" and "SPECIAL"
-- 'bag'        [int]        the bag id
-- returns:     [string]     the type of the bag, e.g "QUIVER"
function pfUI.api.GetBagFamily(bag)
  if bag == -2 then return "KEYRING" end
  if bag == 0 then return "BAG" end -- backpack
  if bag == -1 then return "BAG" end -- bank

  local _, _, id = strfind(GetInventoryItemLink("player", ContainerIDToInventoryID(bag)) or "", "item:(%d+)")
  if id then
    local _, _, _, _, _, itemType, subType = GetItemInfo(id)
    local bagsubtype = L["bagtypes"][subType]

    if bagsubtype == "DEFAULT" then return "BAG" end
    if bagsubtype == "SOULBAG" then return "SOULBAG" end
    if bagsubtype == "QUIVER" then return "QUIVER" end
    if bagsubtype == nil then return "SPECIAL" end
  end

  return nil
end

-- [ Abbreviate ]
-- Abbreviates a number from 1234 to 1.23k
-- 'number'     [number]           the number that should be abbreviated
-- 'returns:    [string]           the abbreviated value
function pfUI.api.Abbreviate(number)
  if pfUI_config.unitframes.abbrevnum == "1" then
    local sign = number < 0 and -1 or 1
    number = math.abs(number)

    if number > 1000000 then
      return pfUI.api.round(number/1000000*sign,2) .. "m"
    elseif number > 1000 then
      return pfUI.api.round(number/1000*sign,2) .. "k"
    end
  end

  return number
end

-- [ SendChatMessageWide ]
-- Sends a message to widest audience the player can broadcast to
-- 'msg'        [string]          the message to send
function pfUI.api.SendChatMessageWide(msg)
  local channel = "SAY"
  if UnitInRaid("player") then
    if ( IsRaidLeader() or IsRaidOfficer() ) then
      channel = "RAID_WARNING"
    else
    channel = "RAID"
    end
  elseif UnitExists("party1") then
    channel = "PARTY"
  end
  SendChatMessage(msg,channel)
end

-- [ GroupInfoByName ]
-- Gets the unit id by name
-- 'name'       [string]          party or raid member
-- 'group'      [string]          "raid" or "party"
-- returns:     [table]           {name='name',unitId='unitId',Id=Id,lclass='lclass',class='class'}
do -- create a scope so we don't have to worry about upvalue collisions
  local party, raid, unitinfo = {}, {}, {}
  party[0] = "player" -- fake unit
  for i=1, MAX_PARTY_MEMBERS do
    party[i] = "party"..i
  end
  for i=1, MAX_RAID_MEMBERS do
    raid[i] = "raid"..i
  end
  function pfUI.api.GroupInfoByName(name,group)
    unitinfo = pfUI.api.wipe(unitinfo)
    if group == "party" then
      for i=0, MAX_PARTY_MEMBERS do
        local unitName = UnitName(party[i])
        if unitName == name then
          local lclass,class = UnitClass(party[i])
          if not (lclass and class) then
            lclass,class = _G.UNKNOWN, "UNKNOWN"
          end
          unitinfo.name,unitinfo.unitId,unitinfo.Id,unitinfo.lclass,unitinfo.class =
            unitName,party[i],i,lclass,class
          return unitinfo
        end
      end
    elseif group == "raid" then
      for i=1, MAX_RAID_MEMBERS do
        local unitName = UnitName(raid[i])
        if unitName == name then
          local lclass,class = UnitClass(raid[i])
          if not (lclass and class) then
            lclass,class = _G.UNKNOWN, "UNKNOWN"
          end
          unitinfo.name,unitinfo.unitId,unitinfo.Id,unitinfo.lclass,unitinfo.class =
            unitName,raid[i],i,lclass,class
          return unitinfo
        end
      end
    end
    -- fallback for GetMasterLootCandidate not updating immediately for leavers
    unitinfo.lclass,unitinfo.class = _G.UNKNOWN, "UNKNOWN"
    return unitinfo
  end
end

-- [ HookScript ]
-- Securely post-hooks a script handler.
-- 'f'          [frame]             the frame which needs a hook
-- 'script'     [string]            the handler to hook
-- 'func'       [function]          the function that should be added
function HookScript(f, script, func)
  -- (11 Dec 2026, Snijah: "GameTooltip doesn't have a "OnTooltipSetItem" script") an outside plug-in asked for a later
  -- WoW's event through this: the client has no such script, so there is nothing to hook and the rest of it runs on
  local ok, prev = pcall(f.GetScript, f, script)
  if not ok then return end
  f:SetScript(script, function(a1,a2,a3,a4,a5,a6,a7,a8,a9)
    if prev then prev(a1,a2,a3,a4,a5,a6,a7,a8,a9) end
    func(a1,a2,a3,a4,a5,a6,a7,a8,a9)
  end)
end

-- [ HookAddonOrVariable ]
-- Sets a function to be called automatically once an addon gets loaded
-- 'addon'      [string]            addon or variable name
-- 'func'       [function]          function that should run
function pfUI.api.HookAddonOrVariable(addon, func)
  local lurker = CreateFrame("Frame", nil)
  lurker.func = func
  lurker:RegisterEvent("ADDON_LOADED")
  lurker:RegisterEvent("VARIABLES_LOADED")
  lurker:RegisterEvent("PLAYER_ENTERING_WORLD")
  lurker:SetScript("OnEvent",function()
    -- only run when config is available
    if event == "ADDON_LOADED" and not this.foundConfig then
      return
    elseif event == "VARIABLES_LOADED" then
      this.foundConfig = true
    end

    if IsAddOnLoaded(addon) or _G[addon] then
      -- (first: an error in it, or a loading screen it starts, does not run it again)
      this:UnregisterAllEvents()
      this:func()
    end
  end)
end

-- [ QueueFunction ]
-- Add functions to a FIFO queue for execution after a short delay.
-- '...'        [vararg]        function, [arguments]
local timer
function pfUI.api.QueueFunction(a1,a2,a3,a4,a5,a6,a7,a8,a9)
  if not timer then
    timer = CreateFrame("Frame")
    timer.queue = {}
    timer.interval = TOOLTIP_UPDATE_TIME
    timer.DeQueue = function()
      local item = table.remove(timer.queue,1)
      if item then
        item[1](item[2],item[3],item[4],item[5],item[6],item[7],item[8],item[9])
      end
      if table.getn(timer.queue) == 0 then
        timer:Hide() -- no need to run the OnUpdate when the queue is empty
      end
    end
    timer:SetScript("OnUpdate",function()
      this.sinceLast = (this.sinceLast or 0) + arg1
      while (this.sinceLast > this.interval) do
        this.DeQueue()
        this.sinceLast = this.sinceLast - this.interval
      end
    end)
  end
  table.insert(timer.queue,{a1,a2,a3,a4,a5,a6,a7,a8,a9})
  timer:Show() -- start the OnUpdate
end

-- [ Create Gold String ]
-- Transforms a amount of copper into a fully fledged gold string
-- 'money'      [int]           the amount of coppy (GetMoney())
-- return:      [string]        a colorized string which is split into
--                              gold,silver and copper values.
function pfUI.api.CreateGoldString(money)
  if type(money) ~= "number" then return "-" end

  local gold = floor(money/ 100 / 100)
  local silver = floor(mod((money/100),100))
  local copper = floor(mod(money,100))

  local string = ""
  if gold > 0 then string = string .. "|cffffffff" .. gold .. "|cffffd700g" end
  if silver > 0 or gold > 0 then string = string .. "|cffffffff " .. silver .. "|cffc7c7cfs" end
  string = string .. "|cffffffff " .. copper .. "|cffeda55fc"

  return string
end

-- [ Enable Movable ]
-- Set all necessary functions to make a already existing frame movable.
-- 'name'       [frame/string]  Name of the Frame that should be movable
-- 'addon'      [string]        Addon that must be loaded before being able to access the frame
-- 'blacklist'  [table]         A list of frames that should be deactivated for mouse usage
local function OnDragStart() this:StartMoving() end
local function OnDragStop() this:StopMovingOrSizing() end
function pfUI.api.EnableMovable(name, addon, blacklist)
  if addon then
    local scan = CreateFrame("Frame")
    scan:RegisterEvent("ADDON_LOADED")
    scan:SetScript("OnEvent", function()
      if arg1 == addon then
        local frame = _G[name]

        if blacklist then
          for _, disable in pairs(blacklist) do
            _G[disable]:EnableMouse(false)
          end
        end

        frame:SetMovable(true)
        frame:EnableMouse(true)
        frame:RegisterForDrag("LeftButton")
        frame:SetScript("OnDragStart", OnDragStart)
        frame:SetScript("OnDragStop", OnDragStop)

        this:UnregisterAllEvents()
      end
    end)
  else
    if blacklist then
      for _, disable in pairs(blacklist) do
        _G[disable]:EnableMouse(false)
      end
    end

    local frame = name
    if type(name) == "string" then frame = _G[name] end
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", OnDragStart)
    frame:SetScript("OnDragStop", OnDragStop)
  end
end

-- [ Copy Table ]
-- By default a table assignment only will be a reference instead of a copy.
-- This is used to create a replicate of the actual table.
-- 'src'        [table]        the table that should be copied.
-- return:      [table]        the replicated table.
function pfUI.api.CopyTable(src)
  local lookup_table = {}
  local function _copy(src)
    if type(src) ~= "table" then
      return src
    elseif lookup_table[src] then
      return lookup_table[src]
    end
    local new_table = {}
    lookup_table[src] = new_table
    for index, value in pairs(src) do
      new_table[_copy(index)] = _copy(value)
    end
    return setmetatable(new_table, getmetatable(src))
  end
  return _copy(src)
end

-- [ Wipe Table ]
-- Empties a table and returns it
-- 'src'      [table]         the table that should be emptied.
-- return:    [table]         the emptied table.
function pfUI.api.wipe(src)
  -- notes: table.insert, table.remove will have undefined behavior
  -- when used on tables emptied this way because Lua removes nil
  -- entries from tables after an indeterminate time.
  -- Instead of table.insert(t,v) use t[table.getn(t)+1]=v as table.getn collapses nil entries.
  -- There are no issues with hash tables, t[k]=v where k is not a number behaves as expected.
  for k in pairs(src) do
    src[k] = nil
  end
  return src
end

-- [ Safe Point ]
-- (8 Dec 2026, Ric: #132 at 0x007A2452; user: "people SHOULD NEVER CRASH with or without dlls") The game's
-- GetPoint reads the frame its anchor points at; when that frame was freed the client crashes and Lua
-- cannot catch it. For frames pfUI did not make, read the place from the frame's own rect instead
-- (GetLeft / GetBottom never touch the anchor): BOTTOMLEFT on 'rel' (its parent if not given), or nil
-- when the frame has no place yet.
function pfUI.api.SafePoint(frame, rel)
  if not frame or not frame.GetLeft then return nil end
  local l, b = frame:GetLeft(), frame:GetBottom()
  if not l or not b then return nil end
  rel = rel or (frame.GetParent and frame:GetParent()) or UIParent
  local rl, rb = 0, 0
  if rel ~= UIParent and rel.GetLeft then
    rl, rb = rel:GetLeft(), rel:GetBottom()
    if not rl or not rb then rel, rl, rb = UIParent, 0, 0 end
  end
  -- (rect values are in each frame's own scale; offsets go in the frame's)
  -- (a texture has no scale of its own: it uses its frame's, the same as rel's when rel is its frame)
  local rs = rel.GetEffectiveScale and rel:GetEffectiveScale() or 1
  local fs = frame.GetEffectiveScale and frame:GetEffectiveScale() or rs
  if not fs or fs == 0 then fs = 1 end
  if not rs or rs == 0 then rs = fs end
  return "BOTTOMLEFT", rel, "BOTTOMLEFT", l - rl * rs / fs, b - rb * rs / fs
end

-- frames pfUI made itself (never freed by the game): GetPoint on them is safe
function pfUI.api.IsOwnFrame(frame)
  local name = frame and frame.GetName and frame:GetName()
  return type(name) == "string" and string.sub(name, 1, 2) == "pf"
end

-- [ Load Movable ]
-- Loads the positions of a Frame.
-- 'frame'      [frame]        the frame that should be positioned.
-- 'init'       [bool]         treats the current position as initial data
function pfUI.api.LoadMovable(frame, init)
  -- update position data
  if not frame.posdata or init then
    frame.posdata = { scale = frame:GetScale(), pos = {} }
    if pfUI.api.IsOwnFrame(frame) then
      for i=1,frame:GetNumPoints() do
        frame.posdata.pos[i] = { frame:GetPoint(i) }
      end
    else
      -- (another addon's or the game's frame: its anchor may point at a freed frame, see SafePoint)
      local a, r, rp, x, y = pfUI.api.SafePoint(frame, UIParent)
      if a then frame.posdata.pos[1] = { a, r, rp, x, y } end
    end
  end

  if pfUI_config["position"][frame:GetName()] then
    -- octo (28 Oct 2026, crashes #132 reported after moving frames / old settings): a saved
    -- parent that is the frame itself or one of its own children makes a parent loop the
    -- client cannot draw and it crashes; such a parent (or a missing one) is not used
    local pname = pfUI_config["position"][frame:GetName()]["parent"]
    local p = pname and _G[pname]
    local loop = false
    local walk = p
    while walk do
      if walk == frame then loop = true break end
      walk = walk.GetParent and walk:GetParent()
    end
    if p and not loop and p.GetObjectType then
      frame:SetParent(p)
    else
      pfUI_config["position"][frame:GetName()]["parent"] = nil
    end

    if pfUI_config["position"][frame:GetName()]["scale"] then
      frame:SetScale(pfUI_config["position"][frame:GetName()].scale)
    end

    if pfUI_config["position"][frame:GetName()]["xpos"] then
      local pos = pfUI_config["position"][frame:GetName()]
      local anchor = pos["anchor"] or "TOPLEFT"
      frame:ClearAllPoints()
      -- octo: locked to another frame (layout mode's "Lock to"): it moves
      -- with that frame. A frame made later than this one: tried again on
      -- the next screen update (a few times).
      local to = pos.attach and _G[pos.attach]
      if to and to ~= frame then
        frame:SetPoint(anchor, to, pos.relpoint or anchor, pos.xpos, pos.ypos)
        frame.attachTries = nil
      else
        frame:SetPoint(anchor, pos.xpos, pos.ypos)
        if pos.attach and (frame.attachTries or 0) < 5 then
          frame.attachTries = (frame.attachTries or 0) + 1
          pfUI.api.QueueFunction(pfUI.api.LoadMovable, frame)
        end
      end
    end
  elseif frame.posdata and frame.posdata.pos[1] then
    frame:ClearAllPoints()
    frame:SetScale(frame.posdata.scale)

    for id, point in pairs(frame.posdata.pos) do
      local a, b, c, d, e = unpack(point)
      -- a point saved against the frame itself errors in SetPoint (fork fix):
      -- keep its offsets against the parent instead
      if a and b and b ~= frame and b ~= frame:GetName() then
        frame:SetPoint(a,b,c,d,e)
      elseif a and b then
        frame:SetPoint(a,d,e)
      end
    end
  end
  -- (22 Dec 2026: this one frame - a buff bar getting a row longer in a fight had every border on the screen measured)
  if pfUI.pixelsnap then pfUI.pixelsnap.Soon(nil, frame) end
end

-- [ Save Movable ]
-- Save the positions of a Frame.
-- 'frame'      [frame]        the frame that should be saved.
-- [ Player Buff Index ]
-- octo (29 Oct 2026): the slot of your n-th buff to show. On 1.12 a tracking
-- ability (Find Herbs, Track Beasts...) is a buff too; with C.buffs.hidetracking
-- it is skipped, so the buff bar and the player frame leave it out.
-- (22 Dec 2026, a hunter on Discord: "Defensive State" each time they are hit) buffs on the hidden list are skipped too.
-- 'n'          [number]       which shown buff (1 = first)
-- 'btype'      [string]       "HELPFUL" or "HARMFUL"
-- return:      [number]       the index for GetPlayerBuff(PLAYER_BUFF_START_ID + index, btype)
do
  -- marked as hidden in the game's own spell data, but this server sends them like any buff. The troll racial
  -- itself is 26635 (its attack and cast speed) and stays.
  local SERVER = { [5301] = 1, [5302] = 1, [13358] = 1, [16092] = 1, [24948] = 1, [24949] = 1,
    [23270] = 1, [23301] = 1, [23303] = 1,
    [51475] = 1 } -- (27 Dec 2026, Morlitanan: "Enlighten Dummy" next to a priest's Enlighten, as long as it)
  local SERVERNAME = { ["defensive state"] = 1, ["defensive state (dnd)"] = 1, ["defensive state 2"] = 1, ["defensive state 2 (dnd)"] = 1,
    ["enlighten dummy"] = 1 }
  local names = {} -- spell id -> name
  local listtext, list

  -- a buff of yours: its name, and whether it is one of the server's inner ones
  function pfUI.api.PlayerBuffName(bid)
    local id = GetPlayerBuffID and tonumber(GetPlayerBuffID(bid))
    if id and id < -1 then id = id + 65536 end -- (SuperWoW gives large ids as negative numbers)
    if id and id > 0 and SpellInfo then
      if not names[id] then
        local name = SpellInfo(id)
        if type(name) == "string" and name ~= "" then names[id] = name end
      end
      if names[id] then return names[id], SERVER[id] and true or false end
    end
    -- without SuperWoW: its tooltip. The racial has a text and a time under its name, the inner Berserking no text
    local tip = pfUI.api.libtipscan and pfUI.api.libtipscan:GetScanner("playerbuff")
    if not tip then return nil, false end
    tip:SetPlayerBuff(bid)
    local name = tip:Line(1)
    if type(name) ~= "string" then return nil, false end
    local low = string.lower(name)
    return name, (SERVERNAME[low] or (low == "berserking" and not tip:Line(3))) and true or false
  end

  local function List()
    local text = C.buffs.hidden or ""
    if text ~= listtext then
      listtext, list = text, nil
      for w in string.gfind(text, "[^#,;]+") do
        w = string.gsub(string.gsub(w, "^%s+", ""), "%s+$", "")
        if w ~= "" then
          list = list or {}
          list[string.lower(w)] = true
        end
      end
    end
    return list
  end

  function pfUI.api.PlayerBuffHidden(bid)
    if not C.buffs then return false end
    local l, server = List(), C.buffs.hideserver == "1"
    if not l and not server then return false end
    local name, inner = pfUI.api.PlayerBuffName(bid)
    if server and inner then return true end
    return l and name and l[string.lower(name)] and true or false
  end

  -- the shown buffs' slots are worked out once for a pass over the bar (1, 2, 3 ...), not again for each icon
  local slots, last, empty = {}, nil, 33
  local function Build(track)
    -- (5 Dec 2026, Javelin: Find Minerals still shown with "hide tracking" on) the tracking texture and the
    -- buff texture can differ in case or path: compare the file names only
    local function Base(t)
      t = string.lower(tostring(t or ""))
      local _, _, b = string.find(t, "([^\\/]+)$")
      return b or t
    end
    track = track and Base(track)
    local seen, skipped = 0, nil
    for i = 1, 32 do slots[i] = nil end
    empty = 33
    for k = 1, 32 do
      local bid = GetPlayerBuff(PLAYER_BUFF_START_ID + k, "HELPFUL")
      if not bid or bid < 0 then empty = k break end
      -- (27 Nov 2026, Javelin: Track Dragonkin shares its icon with the Onyxia /
      -- Nefarian head buff, which was hidden too.) A tracking buff never runs out:
      -- only skip a same-icon buff with no time left, and only one of them.
      local istrack
      if track and not skipped and Base(GetPlayerBuffTexture(bid)) == track then
        local tl = GetPlayerBuffTimeLeft and GetPlayerBuffTimeLeft(bid) or 0
        istrack = not tl or tl <= 0
      end
      if istrack then
        skipped = true
      elseif not pfUI.api.PlayerBuffHidden(bid) then
        seen = seen + 1
        slots[seen] = k
      end
    end
  end

  function pfUI.api.PlayerBuffIndex(n, btype)
    if btype ~= "HELPFUL" or not C.buffs then return n end
    local track = C.buffs.hidetracking == "1" and GetTrackingTexture and GetTrackingTexture() or nil
    if not track and C.buffs.hideserver ~= "1" and not List() then last = nil return n end
    -- (22 Dec 2026, Morlitanan: one new buff filled the whole row) 1 and below always start a new pass: the separate
    -- weapon buffs ask for 0, and the row after them went on with the list from before the new buff
    if n <= 1 or not last or n ~= last + 1 then Build(track) end
    last = n
    -- a place without a buff must really be empty
    if not slots[n] and empty <= 32 and (GetPlayerBuff(PLAYER_BUFF_START_ID + empty, "HELPFUL") or -1) >= 0 then Build(track) end
    return slots[n] or empty
  end
end

-- [ Hand Drag ]
-- octo (28 Oct 2026): moves a frame with the mouse without the client's mover.
-- StartMoving on the meter windows and the world map crashed the client (#132,
-- in its frame placement code, also without ClassicAPI), while layout mode -
-- which moves frames by hand like this - never did.
-- 'frame'      [frame]        the frame to move; pfUI.api.DragStop(frame) ends it.
do
  local moving = {}
  local driver = CreateFrame("Frame")
  driver:Hide()
  driver:SetScript("OnUpdate", function()
    local any
    local cx, cy = GetCursorPosition()
    for frame, d in pairs(moving) do
      any = true
      local x = d.l + (cx - d.cx) / d.s
      local y = d.b + (cy - d.cy) / d.s
      if x ~= d.x or y ~= d.y then
        d.x, d.y = x, y
        frame:ClearAllPoints()
        frame:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", x, y)
      end
    end
    if not any then this:Hide() end
  end)
  function pfUI.api.DragStart(frame)
    if not frame or not frame:GetLeft() then return end
    local cx, cy = GetCursorPosition()
    moving[frame] = { cx = cx, cy = cy, l = frame:GetLeft(), b = frame:GetBottom(), s = frame:GetEffectiveScale() }
    driver:Show()
  end
  function pfUI.api.DragStop(frame)
    moving[frame] = nil
  end
  function pfUI.api.IsDragging(frame) return moving[frame] ~= nil end
end

function pfUI.api.SaveMovable(frame, scale)
  local anchor, rel, relpoint, xpos, ypos = frame:GetPoint()
  -- octo (17 Dec 2026, user: every meter window gone) a frame with no point saved { parent = ... } and nothing else:
  -- round(nil) is nil. Code that reads "a saved spot" then skipped the default spot and the frame was never placed
  -- again (no point = not drawn, no mover). Nothing to save without a point.
  if not anchor or type(xpos) ~= "number" or type(ypos) ~= "number" then return end
  C.position[frame:GetName()] = C.position[frame:GetName()] or {}
  C.position[frame:GetName()]["xpos"] = round(xpos)
  C.position[frame:GetName()]["ypos"] = round(ypos)
  C.position[frame:GetName()]["anchor"] = anchor
  -- octo: placed on another movable frame = locked to it (see LoadMovable)
  local relname = type(rel) == "table" and rel ~= frame:GetParent() and rel.GetName and rel:GetName()
  if type(rel) == "string" then relname = rel end
  if relname and pfUI.movables and pfUI.movables[relname] and relname ~= frame:GetName() then
    C.position[frame:GetName()]["attach"] = relname
    C.position[frame:GetName()]["relpoint"] = relpoint
  else
    C.position[frame:GetName()]["attach"] = nil
    C.position[frame:GetName()]["relpoint"] = nil
  end
  C.position[frame:GetName()]["parent"] = frame:GetParent() and frame:GetParent():GetName() or nil
  if scale then
    C.position[frame:GetName()]["scale"] = frame:GetScale()
  end
end

-- [ Update Movable ]
-- Loads and update the configured position of the specified frame.
-- It also creates an entry in the movables table.
-- 'frame'      [frame]        the frame that should be updated.
-- 'init'       [bool]         treats the current position as initial data
function pfUI.api.UpdateMovable(frame, init)
  local name = frame:GetName()

  if pfUI_config.global.offscreen == "0" then
    frame:SetClampedToScreen(true)
  end

  if not pfUI.movables[name] then
    pfUI.movables[name] = frame
  end

  LoadMovable(frame, init)
end

-- [ Remove Movable ]
-- Removes a Frame from the movable list.
-- 'frame'      [frame]        the frame that should be removed.
function pfUI.api.RemoveMovable(frame)
  local name = frame:GetName()
  pfUI.movables[name] = nil
end

-- [ AlignToPosition ]
-- Sets a frame to the selected anchor
-- 'frame'      [frame]     the frame that should be aligned
-- 'anchor'     [frame]     the frame where it should be aligned to
-- 'position'   [string]    where it should appear, takes the following:
--                          "TOP", "RIGHT", "BOTTOM", "LEFT"
function pfUI.api.AlignToPosition(frame, anchor, position, spacing)
  if frame == anchor then return end
  frame:ClearAllPoints()
  if position == "TOP" and anchor then
    frame:SetPoint("BOTTOMLEFT", anchor, "TOPLEFT", 0, (spacing or 0))
    frame:SetPoint("BOTTOMRIGHT", anchor, "TOPRIGHT", 0, (spacing or 0))
  elseif position == "RIGHT" and anchor then
    frame:SetPoint("TOPLEFT", anchor, "TOPRIGHT", (spacing or 0), 0)
    frame:SetPoint("BOTTOMLEFT", anchor, "BOTTOMRIGHT", (spacing or 0), 0)
  elseif position == "BOTTOM" and anchor then
    frame:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -(spacing or 0))
    frame:SetPoint("TOPRIGHT", anchor, "BOTTOMRIGHT", 0, -(spacing or 0))
  elseif position == "LEFT" and anchor then
    frame:SetPoint("TOPRIGHT", anchor, "TOPLEFT", -(spacing or 0), 0)
    frame:SetPoint("BOTTOMRIGHT", anchor, "BOTTOMLEFT", -(spacing or 0), 0)
  else
    frame:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", 0, 0)
    frame:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", 0, 0)
  end
end

-- [ SetAutoPoint ]
-- Automatically places the frame according to screen position of the parent.
-- 'frame'      [frame]        the frame that should be moved.
-- 'parent'     [frame]        the frame's anchor point
-- 'spacing'    [number]       the padding that should be used between the
--                             frame and its parent frame
function pfUI.api.SetAutoPoint(frame, parent, spacing)
  --[[

          a     b       max
    +-----------------+
    |  1  |  2  |  3  |
    |-----+-----+-----| c
    |  4  |  5  |  6  |
    |-----+-----+-----| d
    |  7  |  8  |  9  |
    +-----------------+
  0

  ]]--

  local a = GetScreenWidth() / 3
  local b = GetScreenWidth() / 3 * 2

  local c = GetScreenHeight() / 3 * 2
  local d = GetScreenHeight() / 3

  local x, y = parent:GetCenter()

  if not x or not y then return end

  local off = spacing or 0

  frame:ClearAllPoints()

  if x < a and y > c then
    -- TOPLEFT
    frame:SetPoint("TOPLEFT", parent, "BOTTOMLEFT", 0, -off)
  elseif x > a and x < b and y > c then
    -- TOP
    frame:SetPoint("TOP", parent, "BOTTOM", 0, -off)
  elseif x > b and y > c then
    -- TOPRIGHT
    frame:SetPoint("TOPRIGHT", parent, "BOTTOMRIGHT", 0, -off)

  elseif x < a and y > d and y < c then
    -- LEFT
    frame:SetPoint("LEFT", parent, "RIGHT", off, 0)

  elseif x > a and x < b and y > d and y < c then
    -- CENTER
    frame:SetPoint("BOTTOM", parent, "TOP", 0, off)

  elseif x > b and y > d and y < c then
    -- RIGHT
    frame:SetPoint("RIGHT", parent, "LEFT", -off, 0)

  elseif x < a and y < d then
    -- BOTTOMLEFT
    frame:SetPoint("BOTTOMLEFT", parent, "TOPLEFT", 0, off)

  elseif x > a and x < b and y < d then
    -- BOTTOM
    frame:SetPoint("BOTTOM", parent, "TOP", 0, off)

  elseif x > b and y < d then
    -- BOTTOMRIGHT
    frame:SetPoint("BOTTOMRIGHT", parent, "TOPRIGHT", 0, off)
  end
end

-- [ GetBestAnchor ]
-- Returns the best anchor of a frame, based on its position
-- 'self'       [frame]        the frame that should be checked
-- returns:     [string]       the name of the best anchor
function pfUI.api.GetBestAnchor(self)
  local scale = self:GetScale()
  local x, y = self:GetCenter()
  local a = GetScreenWidth()  / scale / 3
  local b = GetScreenWidth()  / scale / 3 * 2
  local c = GetScreenHeight() / scale / 3 * 2
  local d = GetScreenHeight() / scale / 3
  if not x or not y then return end

  if x < a and y > c then
    return "TOPLEFT"
  elseif x > a and x < b and y > c then
    return "TOP"
  elseif x > b and y > c then
    return "TOPRIGHT"
  elseif x < a and y > d and y < c then
    return "LEFT"
  elseif x > a and x < b and y > d and y < c then
    return "CENTER"
  elseif x > b and y > d and y < c then
    return "RIGHT"
  elseif x < a and y < d then
    return "BOTTOMLEFT"
  elseif x > a and x < b and y < d then
    return "BOTTOM"
  elseif x > b and y < d then
    return "BOTTOMRIGHT"
  end
end

-- [ ConvertFrameAnchor ]
-- Converts a frame anchor into another one while preserving the frame position
-- 'self'       [frame]        the frame that should get another anchor.
-- 'anchor'     [string]       the new anchor that shall be used
-- returns:     anchor, x, y   can directly be used in SetPoint()
function pfUI.api.ConvertFrameAnchor(self, anchor)
  local scale, x, y, _ = self:GetScale(), nil, nil, nil

  if anchor == "CENTER" then
    x, y = self:GetCenter()
    x, y = x - GetScreenWidth()/2/scale, y - GetScreenHeight()/2/scale
  elseif anchor == "TOPLEFT" then
    x, y = self:GetLeft(), self:GetTop() - GetScreenHeight()/scale
  elseif anchor == "TOP" then
    x, _ = self:GetCenter()
    x, y = x - GetScreenWidth()/2/scale, self:GetTop() - GetScreenHeight()/scale
  elseif anchor == "TOPRIGHT" then
    x, y = self:GetRight() - GetScreenWidth()/scale, self:GetTop() - GetScreenHeight()/scale
  elseif anchor == "RIGHT" then
    _, y = self:GetCenter()
    x, y = self:GetRight() - GetScreenWidth()/scale, y - GetScreenHeight()/2/scale
  elseif anchor == "BOTTOMRIGHT" then
    x, y = self:GetRight() - GetScreenWidth()/scale, self:GetBottom()
  elseif anchor == "BOTTOM" then
    x, _ = self:GetCenter()
    x, y = x - GetScreenWidth()/2/scale, self:GetBottom()
  elseif anchor == "BOTTOMLEFT" then
    x, y = self:GetLeft(), self:GetBottom()
  elseif anchor == "LEFT" then
    _, y = self:GetCenter()
    x, y = self:GetLeft(), y - GetScreenHeight()/2/scale
  end

  return anchor, round(x, 2), round(y, 2)
end

-- [ GetStringColor ]
-- Queries the pfUI setting strings and extract its color codes
-- returns r,g,b,a
local color_cache = {}
function pfUI.api.GetStringColor(colorstr)
  if not color_cache[colorstr] then
    local r, g, b, a = pfUI.api.strsplit(",", colorstr)
    color_cache[colorstr] = { r, g, b, a }
  end
  return unpack(color_cache[colorstr])
end

-- [ rgbhex ]
-- Returns color format from color info
-- 'r'          [table | number]  color table or r color component
-- 'g'          [number]          optional g color component
-- 'b'          [number]          optional b color component
-- 'a'          [number]          optional alpha component
-- returns color string in the form of '|caarrggbb'
local _r, _g, _b, _a
function pfUI.api.rgbhex(r, g, b, a)
  if type(r) == "table" then
    if r.r then
      _r, _g, _b, _a = r.r, r.g, r.b, (r.a or 1)
    elseif table.getn(r) >= 3 then
      _r, _g, _b, _a = r[1], r[2], r[3], (r[4] or 1)
    end
  elseif tonumber(r) then
    _r, _g, _b, _a = r, g, b, (a or 1)
  end

  if _r and _g and _b and _a then
    -- limit values to 0-1
    _r = _r + 0 > 1 and 1 or _r + 0
    _g = _g + 0 > 1 and 1 or _g + 0
    _b = _b + 0 > 1 and 1 or _b + 0
    _a = _a + 0 > 1 and 1 or _a + 0
    return string.format("|c%02x%02x%02x%02x", _a*255, _r*255, _g*255, _b*255)
  end

  return ""
end

-- [ GetBorderSize ]
-- Returns the configure value of a border and its pixel scaled version.
-- 'pref' allows to specifiy a custom border (i.e unitframes, panel)
function pfUI.api.GetBorderSize(pref)
  if not pfUI.borders then pfUI.borders = {} end

  -- set to default border if accessing a wrong border type
  if not pref or not pfUI_config.appearance.border[pref] or pfUI_config.appearance.border[pref] == "-1" then
    pref = "default"
  end

  if pfUI.borders[pref] then
    -- return already cached values
    return pfUI.borders[pref][1], pfUI.borders[pref][2]
  else
    -- add new borders to the pfUI tree
    local raw = tonumber(pfUI_config.appearance.border[pref])
    if raw == -1 then raw = 3 end

    local scaled = raw * GetPerfectPixel()
    pfUI.borders[pref] = { raw, scaled }

    return raw, scaled
  end
end

-- [ UIScale / ScreenPixel / Px ]   (octo, 10 Dec 2026)
-- UIScale: the scale UIParent has once modules/pixelperfect.lua has set it (worked out from the settings: the first
-- borders are made before that).
-- ScreenPixel: the size of one screen pixel in a frame with that scale (effective scale), nil without a resolution.
-- Px: a size in whole screen pixels (at least one). Icons, gaps and bars with sizes like 29.6 pixels get one edge a
-- pixel wider than the other, or gaps that are not all the same. 'name': a movable frame, its own scale counts.
local SCALES = { [4] = 1.4222222222222, [5] = 1.1377777777778, [6] = 0.94814814814815, [7] = 0.81269841269841, [8] = 0.71111111111111 }
pfUI.api.UISCALES = SCALES
local resText, resHeight
local function ScreenHeight()
  local text = GetCVar("gxResolution") or ""
  if text == resText then return resHeight end
  local _, _, h = strfind(text, "%d+x(%d+)")
  h = tonumber(h)
  resText, resHeight = text, h and h > 0 and h or nil
  return resHeight
end
function pfUI.api.OwnUIScale()
  local v = tonumber(pfUI_config.global.uiscale or "")
  if not v or v < .3 or v > 2 then return end
  local h = ScreenHeight()
  if h and math.abs(768 / h - v) < .00051 then return 768 / h end
  for _, s in pairs(SCALES) do
    if math.abs(s - v) < .00051 then return s end
  end
  return v
end
function pfUI.api.UIScale()
  local v = pfUI.api.OwnUIScale() or SCALES[tonumber(pfUI_config.global.pixelperfect) or 0]
  if v then return v end
  v = tonumber(GetCVar("uiScale"))
  if GetCVar("useUiScale") == "1" and v and v > 0 then return v end
  v = UIParent:GetScale()
  return v and v > 0 and v or .9
end
function pfUI.api.ScreenPixel(scale)
  local h = ScreenHeight()
  if not h or not scale or scale <= 0 then return end
  return 768 / h / scale
end
-- ScreenSize: UIParent's width and height in its own units, what places are counted in. Never UIParent:GetWidth(): this
-- client gives that without the UI scale (22 Dec 2026, scale .711 on 2560 x 1600: 1229 x 768 for a screen of 1728 x 1080, so
-- a ready-made layout was arranged for a screen too small). The screen is always 768 high at scale 1; 0, 0 = not known yet.
function pfUI.api.ScreenSize()
  local s, w, h = UIParent:GetEffectiveScale(), UIParent:GetWidth(), UIParent:GetHeight()
  if not (s and s > 0 and w and h and w > 0 and h > 0) then return 0, 0 end
  return w / h * 768 / s, 768 / s
end
function pfUI.api.Px(v, name)
  local n = tonumber(v)
  if not n or n <= 0 then return n or v end
  if not pfUI.pixel then pfUI.api.GetPerfectPixel() end
  local p = pfUI.realpixel
  if not p then return n end
  local pos = name and pfUI_config.position and pfUI_config.position[name]
  local s = pos and tonumber(pos.scale)
  if s and s > 0 then p = p / s end
  return math.max(1, math.floor(n / p + .5)) * p
end

-- [ GetPerfectPixel ]
-- Returns a number that equals a real pixel on regular scaled frames.
-- Respects the current UI-scale and calculates a real pixel based on
-- the screen resolution and the 768px sized drawlayer.
function pfUI.api.GetPerfectPixel()
  -- (26 Dec 2026: only a number; anything another add-on put there is worked out anew)
  if type(pfUI.pixel) == "number" then return pfUI.pixel end

  -- (10 Dec 2026, user: "go over the whole UI and make it pixel perfect") Two things were off. The uiScale CVar only
  -- takes .64 - 1, so with an exact scale under .64 (1440p: .533, 4K: .356) the pixel was worked out for a scale that
  -- is not on the screen. And it was capped at 1: on 1080p at scale .64 a pixel is 1.11, so a "1 pixel" border was
  -- .9 of one and single edges went missing.
  local real = pfUI.api.ScreenPixel(pfUI.api.UIScale())
  if pfUI_config.appearance.border.pixelperfect == "1" and real then
    pfUI.realpixel = real
    pfUI.pixel = real

    -- autodetect and zoom for HiDPI displays
    if pfUI_config.appearance.border.hidpi == "1" then
      pfUI.pixel = pfUI.pixel < .5 and pfUI.pixel * 2 or pfUI.pixel
    end
  else
    pfUI.realpixel = nil
    pfUI.pixel = .7
  end

  pfUI.backdrop = {
    bgFile = "Interface\\BUTTONS\\WHITE8X8", tile = false, tileSize = 0,
    edgeFile = "Interface\\BUTTONS\\WHITE8X8", edgeSize = pfUI.pixel,
    insets = {left = -pfUI.pixel, right = -pfUI.pixel, top = -pfUI.pixel, bottom = -pfUI.pixel},
  }

  pfUI.backdrop_thin = {
    bgFile = "Interface\\BUTTONS\\WHITE8X8", tile = false, tileSize = 0,
    edgeFile = "Interface\\BUTTONS\\WHITE8X8", edgeSize = pfUI.pixel,
    insets = {left = 0, right = 0, top = 0, bottom = 0},
  }

  return pfUI.pixel
end

-- [ Create Backdrop ]
-- Creates a pfUI compatible frame as backdrop element
-- 'f'          [frame]         the frame which should get a backdrop.
-- 'inset'      [int]           backdrop inset, defaults to border size.
-- 'legacy'     [bool]          use legacy backdrop instead of creating frames.
-- 'transp'     [number]        set default transparency
pfUI.edges = {} -- every 1 pixel border made (pixelsnap.lua); "flat" = a window part (W.Flat)
setmetatable(pfUI.edges, { __mode = "k" })
local backdrop, b, level, rawborder, border, br, bg, bb, ba, er, eg, eb, ea
function pfUI.api.CreateBackdrop(f, inset, legacy, transp, backdropSetting)
  -- exit if now frame was given
  if not f then return end

  -- load raw and pixel perfect scaled border
  rawborder, border = GetBorderSize()

  -- load custom border if existing
  if inset then
    rawborder = inset / GetPerfectPixel()
    border = inset
  end

  -- detect if blizzard backdrops shall be used
  local blizz = C.appearance.border.force_blizz == "1" and true or nil
  backdrop = blizz and pfUI.backdrop_blizz_full or rawborder == 1 and pfUI.backdrop_thin or pfUI.backdrop
  border = blizz and math.max(border, 3) or border

  -- get the color settings
  br, bg, bb, ba = pfUI.api.GetStringColor(pfUI_config.appearance.border.background)
  er, eg, eb, ea = pfUI.api.GetStringColor(pfUI_config.appearance.border.color)

  if transp and transp < tonumber(ba) then ba = transp end

  -- use legacy backdrop handling
  if legacy then
    if backdropSetting then f:SetBackdrop(backdropSetting) end
    f:SetBackdrop(backdrop)
    if not blizz and pfUI.edges then pfUI.edges[f] = true end
    f:SetBackdropColor(br, bg, bb, ba)
    f:SetBackdropBorderColor(er, eg, eb , ea)
  else
    -- increase clickable area if available
    if f.SetHitRectInsets and ( not InCombatLockdown or not InCombatLockdown()) then
      f:SetHitRectInsets(-border,-border,-border,-border)
    end

    -- use new backdrop behaviour
    if not f.backdrop then
      if f:GetBackdrop() then f:SetBackdrop(nil) end

      local b = CreateFrame("Frame", nil, f)
      level = f:GetFrameLevel()
      if level < 1 then
        b:SetFrameLevel(level)
      else
        b:SetFrameLevel(level - 1)
      end
      -- octo (30 Oct 2026): addons that tuck a backdrop under its frame with
      -- SetFrameLevel(frame level - 1) printed "Passed negative frame level"
      -- for frames at level 0 (Atlas-CFM's AtlaspfUI.lua); below 0 = 0
      local setLevel = b.SetFrameLevel
      b.SetFrameLevel = function(self, n) setLevel(self, (tonumber(n) or 0) < 0 and 0 or n) end

      f.backdrop = b
    end

    f.backdrop:SetPoint("TOPLEFT", f, "TOPLEFT", -border, border)
    f.backdrop:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", border, -border)
    f.backdrop:SetBackdrop(backdrop)
    if not blizz and pfUI.edges then pfUI.edges[f.backdrop] = true end
    f.backdrop:SetBackdropColor(br, bg, bb, ba)
    f.backdrop:SetBackdropBorderColor(er, eg, eb , ea)

    if blizz then
      if not f.backdrop_border then
        local border = CreateFrame("Frame", nil, f.backdrop)
        border:SetFrameLevel(level + 2)
        f.backdrop_border = border

        local hookSetBackdropBorderColor = f.backdrop.SetBackdropBorderColor
        f.backdrop.SetBackdropBorderColor = function(self, r, g, b, a)
          f.backdrop_border:SetBackdropBorderColor(r, g, b, a)
          hookSetBackdropBorderColor(f.backdrop, r, g, b, a)
        end
      end

      f.backdrop_border:SetAllPoints(f.backdrop)
      f.backdrop_border:SetBackdrop(pfUI.backdrop_blizz_border)
      f.backdrop_border:SetBackdropBorderColor(er, eg, eb , ea)
    end
  end
end

-- [ Create Shadow ]
-- Creates a pfUI compatible frame as shadow element
-- 'f'          [frame]         the frame which should get a backdrop.
function pfUI.api.CreateBackdropShadow(f)
  -- exit if now frame was given
  if not f then return end

  if f.backdrop_shadow or pfUI_config.appearance.border.shadow ~= "1" then
    return
  end

  local anchor = f.backdrop or f
  f.backdrop_shadow = CreateFrame("Frame", nil, anchor)
  f.backdrop_shadow:SetFrameStrata("BACKGROUND")
  f.backdrop_shadow:SetFrameLevel(1)
  f.backdrop_shadow:SetPoint("TOPLEFT", anchor, "TOPLEFT", -5, 5)
  f.backdrop_shadow:SetPoint("BOTTOMRIGHT", anchor, "BOTTOMRIGHT", 5, -5)
  f.backdrop_shadow:SetBackdrop(pfUI.backdrop_shadow)
  f.backdrop_shadow:SetBackdropBorderColor(0, 0, 0, tonumber(pfUI_config.appearance.border.shadow_intensity))
end

-- [ Bar Layout Options ] --
-- 'barsize'  size of bar in number of buttons
-- returns:   array of options as strings for pfUI.gui.bar
function pfUI.api.BarLayoutOptions(barsize)
  assert(barsize > 0 and barsize <= NUM_ACTIONBAR_BUTTONS,"BarLayoutOptions: barsize "..tostring(barsize).." is invalid")
  local options = {}
  for i,layout in ipairs(pfGridmath[barsize]) do
    options[i] = string.format("%d x %d",layout[1],layout[2])
  end
  return options
end

-- [ Bar Layout Nearest ] --
-- (pfUI Octo, 26 Oct 2026) the layout for 'barsize' buttons nearest 'option' (a layout of another size):
-- one row stays a row, one column a column, a grid a grid, then the nearest width / height ratio.
-- "1 x 12" with 9 buttons -> "1 x 9", "6 x 2" -> "3 x 3"; pfUI fell back to one row.
function pfUI.api.BarLayoutNearest(barsize, option)
  local c, r = string.gfind(tostring(option or ""), "(%d+) x (%d+)")()
  c, r = tonumber(c), tonumber(r)
  local function Kind(x, y) return (y == 1 and "row") or (x == 1 and "col") or "grid" end
  local want = (c and r and c > 0 and r > 0) and math.log(c / r) or math.log(12)
  local kind = (c and r) and Kind(c, r) or "row"
  local best, bestd
  for _, s in ipairs(pfGridmath[barsize] or {}) do
    local d = math.abs(math.log(s[1] / s[2]) - want) + ((Kind(s[1], s[2]) == kind) and 0 or 100)
    if not bestd or d < bestd then best, bestd = s, d end
  end
  return best and string.format("%d x %d", best[1], best[2]) or option
end

-- [ Bar Layout Formfactor ] --
-- 'option'  string option as used in pfUI_config.bars[bar].option
-- returns:  integer formfactor
local formfactors = {}
setmetatable(formfactors, {__mode = "v"}) -- weak table so values not referenced are collected on next gc
function pfUI.api.BarLayoutFormfactor(option)
  if formfactors[option] then
    return formfactors[option]
  else
    for barsize,_ in ipairs(pfGridmath) do
      local options = pfUI.api.BarLayoutOptions(barsize)
      for i,opt in ipairs(options) do
        if opt == option then
          formfactors[option] = i
          return formfactors[option]
        end
      end
    end
  end
end

-- [ Bar Layout Size ] --
-- 'bar'        frame reference,
-- 'barsize'    integer number of buttons,
-- 'formfactor' string formfactor in cols x rows,
-- 'padding'    the spacing between buttons
function pfUI.api.BarLayoutSize(bar,barsize,formfactor,iconsize,bordersize,padding)
  assert(barsize > 0 and barsize <= NUM_ACTIONBAR_BUTTONS,"BarLayoutSize: barsize "..tostring(barsize).." is invalid")
  local formfactor = pfUI.api.BarLayoutFormfactor(formfactor)
  local cols, rows = unpack(pfGridmath[barsize][formfactor])
  local width = (iconsize + bordersize*2+padding) * cols + padding
  local height = (iconsize + bordersize*2+padding) * rows + padding
  bar._size = {width,height}
  return bar._size
end

-- [ Bar Button Anchor ] --
-- 'button'       frame reference
-- 'basename'     name of button frame without index
-- 'buttonindex'  index number of button on bar
-- 'formfactor'   string formfactor in cols x rows
-- 'iconsize'     size of the button
-- 'bordersize'   default bordersize
-- 'padding'      the spacing between buttons
function pfUI.api.BarButtonAnchor(button,basename,buttonindex,barsize,formfactor,iconsize,bordersize,padding)
  assert(barsize > 0 and barsize <= NUM_ACTIONBAR_BUTTONS,"BarButtonAnchor: barsize "..tostring(barsize).." is invalid")
  local formfactor = pfUI.api.BarLayoutFormfactor(formfactor)
  local parent = button:GetParent()
  local cols, rows = unpack(pfGridmath[barsize][formfactor])
  if buttonindex == 1 then
    button._anchor = {"TOPLEFT", parent, "TOPLEFT", bordersize+padding, -bordersize-padding}
  else
    local col = buttonindex-((math.ceil(buttonindex/cols)-1)*cols)
    button._anchor = col==1 and {"TOP",_G[basename..(buttonindex-cols)],"BOTTOM",0,-(bordersize*2+padding)} or {"LEFT",_G[basename..(buttonindex-1)],"RIGHT",(bordersize*2+padding),0}
  end
  return button._anchor
end

-- [ Enable Autohide ] --
-- 'frame'  the frame that should be hidden
function pfUI.api.EnableAutohide(frame, timeout, combat)
  if not frame then return end
  local timeout = timeout

  frame.hover = frame.hover or CreateFrame("Frame", frame:GetName() .. "Autohide", frame)
  frame.hover:SetParent(frame)
  frame.hover:SetAllPoints(frame)
  frame.hover.parent = frame
  frame.hover:Show()

  if combat then
    frame.hover:RegisterEvent("PLAYER_REGEN_ENABLED")
    frame.hover:RegisterEvent("PLAYER_REGEN_DISABLED")
    frame.hover:SetScript("OnEvent", function()
      if event == "PLAYER_REGEN_DISABLED" then
        this.parent:SetAlpha(this.parent.octoAlpha or 1)
        this.activeTo = "keep"
      elseif event == "PLAYER_REGEN_ENABLED" then
        this.activeTo = GetTime() + timeout
      end
    end)
  end

  frame.hover:SetScript("OnUpdate", function()
    if this.activeTo == "keep" then return end

    -- octo: a frame may fade to fadeTo instead of 0, and come back to its
    -- own opacity (octoAlpha) instead of full (action bars, actionbar-octo.lua)
    local full, low = this.parent.octoAlpha or 1, this.parent.fadeTo or 0
    local now = GetTime()
    local alpha = this.parent:GetAlpha()
    -- shown or faded out: the mouse is looked for 20 times a second (it was
    -- every frame for every bar); only the fade itself runs on every frame
    local fading = this.activeTo and this.activeTo < now and alpha > low
    if not fading then
      if (this.tick or 0) > now then return end
      this.tick = now + .05
    end
    if MouseIsOver(this, 10, -10, -10, 10) then
      this.activeTo = now + timeout
      if math.abs(alpha - full) > .005 then this.parent:SetAlpha(full) end
    elseif this.activeTo then
      if fading then
        local fps = (60 / math.max(GetFramerate(), 1))
        this.parent:SetAlpha(math.max(low, this.parent:GetAlpha() - 0.05*fps))
      end
    else
      this.activeTo = GetTime() + timeout
    end
  end)
end

-- [ Disable Autohide ] --
-- 'frame'  the frame that should get the autohide removed
function pfUI.api.DisableAutohide(frame)
  if not frame then return end
  if not frame.hover then return end

  frame.hover:SetScript("OnEvent", nil)
  frame.hover:SetScript("OnUpdate", nil)
  frame.hover:Hide()
  frame:SetAlpha(1)
end

-- [ GetColoredTime ] --
-- 'remaining'   the time in seconds that should be converted
-- return        a colored string including a time unit (m/h/d)
local color_day, color_hour, color_minute, color_low, color_normal
-- octo: forget the cached colours after they are changed in the options
function pfUI.api.ResetTimeColors()
  color_day, color_hour, color_minute, color_low, color_normal = nil, nil, nil, nil, nil
end
function pfUI.api.GetColoredTimeString(remaining)
  if not remaining then return "" end

  -- Show days if remaining is > 99 Hours (99 * 60 * 60)
  if remaining > 356400 then
    if not color_day then
      local r,g,b,a = pfUI.api.GetStringColor(C.appearance.cd.daycolor)
      color_day = pfUI.api.rgbhex(r,g,b)
    end

    return color_day .. round(remaining / 86400) .. "|rd"

  -- Show hours if remaining is > 99 Minutes (99 * 60)
  elseif remaining > 5940 then
    if not color_hour then
      local r,g,b,a = pfUI.api.GetStringColor(C.appearance.cd.hourcolor)
      color_hour = pfUI.api.rgbhex(r,g,b)
    end

    return color_hour .. round(remaining / 3600) .. "|rh"

  -- Show minutes if remaining is > 99 Seconds (99)
  elseif remaining > 99 then
    if not color_minute then
      local r,g,b,a = pfUI.api.GetStringColor(C.appearance.cd.minutecolor)
      color_minute = pfUI.api.rgbhex(r,g,b)
    end

    return color_minute .. round(remaining / 60) .. "|rm"

  -- Show milliseconds on low
  elseif remaining <= 5 and pfUI_config.appearance.cd.milliseconds == "1" then
    if not color_low then
      local r,g,b,a = pfUI.api.GetStringColor(C.appearance.cd.lowcolor)
      color_low = pfUI.api.rgbhex(r,g,b)
    end

    return color_low .. string.format("%.1f", round(remaining,1))

  -- Show seconds on low
  elseif remaining <= 5 then
    if not color_low then
      local r,g,b,a = pfUI.api.GetStringColor(C.appearance.cd.lowcolor)
      color_low = pfUI.api.rgbhex(r,g,b)
    end

    return color_low .. round(remaining)

  -- Show seconds on normal
  elseif remaining >= 0 then
    if not color_normal then
      local r, g, b, a = pfUI.api.GetStringColor(C.appearance.cd.normalcolor)
      color_normal = pfUI.api.rgbhex(r,g,b)
    end
    return color_normal .. round(remaining)

  -- Return empty
  else
    return ""
  end
end

-- [ SetTimeText ] -- (octo, 22 Nov 2026)
-- Sets fontstring fs to GetColoredTimeString(remaining) ("" for nil), but only when the shown text can have changed:
-- timers ask 5-10 times a second and the text changes at most every half second (tenths in the last 5 s with
-- milliseconds on). Saves building a new coloured string on every ask. Key = remaining in half seconds (round and
-- ceil both change on those) or in tenths.
function pfUI.api.TimeKey(remaining)
  if not remaining then return -1 end
  if remaining <= 5 and pfUI_config.appearance.cd.milliseconds == "1" then return math.floor(remaining * 10) + 1000000 end
  return math.floor(remaining * 2)
end
function pfUI.api.SetTimeText(fs, remaining)
  local key = pfUI.api.TimeKey(remaining)
  if fs.pfTimeKey == key then return end
  fs.pfTimeKey = key
  fs:SetText(remaining and pfUI.api.GetColoredTimeString(remaining) or "")
end

-- [ AuraTimeText ] -- (octo, 4 Dec 2026; user: "more options to our buff / debuff timers styles in how they show time
-- left") one aura's time left as text in a chosen style. s = a settings table (C.buffs):
--   timefmt     pfui (59m / 45) | clock (59:12) | clock10 (12m, then 9:59) | blizz (59 m / 45 s) | exact (6m 12s)
--   timecolor   pfui (pfUI's cooldown colours) | white | fade (green > yellow > red as it runs out) | custom (timecolorc)
--   timelong    minutes: no text while more is left (0 = always text)
--   timelow     seconds: the last ones in pfUI's "low" colour (0 = off)
-- len = the aura's full length when known (for fade). Returns text (no colour codes), r, g, b.
local function TimeColor(key)
  local r, g, b = pfUI.api.GetStringColor(C.appearance.cd[key] or "1,1,1,1")
  return tonumber(r) or 1, tonumber(g) or 1, tonumber(b) or 1
end
local function Clock(t)
  t = math.ceil(t)
  local h = math.floor(t / 3600)
  local m = math.floor((t - h * 3600) / 60)
  local sec = t - h * 3600 - m * 60
  if h > 0 then return string.format("%d:%02d:%02d", h, m, sec) end
  return string.format("%d:%02d", m, sec)
end
pfUI.api.AURA_TIME_FORMATS = {
  pfui = function(t)
    if t > 356400 then return round(t / 86400) .. "d" end
    if t > 5940 then return round(t / 3600) .. "h" end
    if t > 99 then return round(t / 60) .. "m" end
    if t <= 5 and pfUI_config.appearance.cd.milliseconds == "1" then return string.format("%.1f", t) end
    return tostring(round(t))
  end,
  clock = Clock,
  clock10 = function(t)
    if t > 5940 then return round(t / 3600) .. "h" end
    if t >= 600 then return round(t / 60) .. "m" end
    if t < 60 then return tostring(math.ceil(t)) end
    return Clock(t)
  end,
  blizz = function(t)
    if t >= 86400 then return math.ceil(t / 86400) .. " d" end
    if t >= 3600 then return math.ceil(t / 3600) .. " h" end
    if t >= 60 then return math.ceil(t / 60) .. " m" end
    return math.ceil(t) .. " s"
  end,
  exact = function(t)
    t = math.ceil(t)
    if t >= 3600 then
      local h = math.floor(t / 3600)
      return h .. "h " .. math.floor((t - h * 3600) / 60) .. "m"
    end
    if t >= 60 then
      local m = math.floor(t / 60)
      return m .. "m " .. (t - m * 60) .. "s"
    end
    return t .. "s"
  end,
}
function pfUI.api.AuraTimeText(t, len, s)
  if not t or t <= 0 then return "" end
  s = s or {}
  local long = tonumber(s.timelong) or 0
  if long > 0 and t > long * 60 then return "" end
  local fmt = pfUI.api.AURA_TIME_FORMATS[s.timefmt or "pfui"] or pfUI.api.AURA_TIME_FORMATS.pfui
  local text = fmt(t)
  local low = tonumber(s.timelow) or 0
  local mode = s.timecolor or "pfui"
  local r, g, b
  if (low > 0 and t <= low) or (mode == "pfui" and t <= 5) then
    r, g, b = TimeColor("lowcolor")
  elseif mode == "white" then
    r, g, b = 1, 1, 1
  elseif mode == "fade" then
    local perc = (len and len > 0) and (t / len) or 1
    r, g, b = pfUI.api.GetColorGradient(perc)
  elseif mode == "custom" then
    local cr, cg, cb = pfUI.api.GetStringColor(s.timecolorc or "1,1,1,1")
    r, g, b = tonumber(cr) or 1, tonumber(cg) or 1, tonumber(cb) or 1
  elseif t > 356400 then
    r, g, b = TimeColor("daycolor")
  elseif t > 5940 then
    r, g, b = TimeColor("hourcolor")
  elseif t > 99 then
    r, g, b = TimeColor("minutecolor")
  else
    r, g, b = TimeColor("normalcolor")
  end
  return text, r, g, b
end

-- [ GetColorGradient ] --
-- 'perc'     percentage (0-1)
-- return r,g,b and hexcolor
local gradientcolors = {}
function pfUI.api.GetColorGradient(perc)
  -- 0 / 0 (a unit with no max health yet) is NaN, and NaN as a cache key errors
  if not perc or perc ~= perc then perc = 0 end
  perc = perc > 1 and 1 or perc
  perc = perc < 0 and 0 or perc
  perc = floor(perc*100)/100

  local index = perc
  if not gradientcolors[index] then
    local r1, g1, b1, r2, g2, b2

    if perc <= 0.5 then
      perc = perc * 2
      r1, g1, b1 = 1, 0, 0
      r2, g2, b2 = 1, 1, 0
    else
      perc = perc * 2 - 1
      r1, g1, b1 = 1, 1, 0
      r2, g2, b2 = 0, 1, 0
    end

    local r = round(r1 + (r2 - r1) * perc, 4)
    local g = round(g1 + (g2 - g1) * perc, 4)
    local b = round(b1 + (b2 - b1) * perc, 4)
    local h = pfUI.api.rgbhex(r,g,b)

    gradientcolors[index] = {}
    gradientcolors[index].r = r
    gradientcolors[index].g = g
    gradientcolors[index].b = b
    gradientcolors[index].h = h
  end

  return gradientcolors[index].r,
    gradientcolors[index].g,
    gradientcolors[index].b,
    gradientcolors[index].h
end

-- [ GetNoNameObject ] --
-- 'frame'      [string]       parent frame
-- 'scantype'   [string]       scanning Region or Children
-- 'objtype'    [string]
-- 'layer'      [string]
-- 'arg1'       [string]
-- return object
function pfUI.api.GetNoNameObject(frame, objtype, layer, arg1, arg2)
  local arg1 = arg1 and gsub(arg1, "([%+%-%*%(%)%?%[%]%^])", "%%%1")
  local arg2 = arg2 and gsub(arg2, "([%+%-%*%(%)%?%[%]%^])", "%%%1")

  local objects
  if objtype == "Texture" or objtype == "FontString" then
    objects = {frame:GetRegions()}
  else
    objects = {frame:GetChildren()}
  end

  for _, object in ipairs(objects) do
    local check = true
    if object:GetObjectType() ~= objtype or (layer and object:GetDrawLayer() ~= layer) then check = false end

    if check then
      if objtype == "Texture" and object.SetTexture and object:GetTexture() ~= "Interface\\BUTTONS\\WHITE8X8" then
        if arg1 then
          local texture = object:GetTexture()
          if texture and not string.find(texture, arg1, 1) then check = false end
        end

        if check then return object end
      elseif objtype == "FontString" and object.SetText then
        if arg1 then
          local text = object:GetText()
          if text and not string.find(text, arg1, 1) then check = false end
        end

        if check then return object end
      elseif objtype == "Button" and object.GetNormalTexture and object:GetNormalTexture() then
        if arg1 then
          local texture = object:GetNormalTexture():GetTexture()
          if texture and not string.find(texture, arg1, 1) then check = false end
        end
        if arg2 then
          local text = object:GetText()
          if text and not string.find(text, arg2, 1) then check = false end
        end

        if check then return object end
      end
    end
  end
end

-- [ MenuIcons ]   (octo, 22 Dec 2026)
-- The game's menu windows and pfUI's options as small one-colour icons (img\octo\glyphs.tga, tools\MakeGlyphs.ps1), for
-- the flat micro menu and the map's side bar. cell = its place in the picture, run = opens or closes its window.
pfUI.api.MenuIcons = {
  character = { cell = 0, label = "Character", run = function() ToggleCharacter("PaperDollFrame") end },
  spellbook = { cell = 1, label = "Spellbook", run = function() ToggleSpellBook(BOOKTYPE_SPELL) end },
  talents = { cell = 2, label = "Talents", run = function() if ToggleTalentFrame then ToggleTalentFrame() end end },
  quests = { cell = 3, label = "Quest log", run = function() ToggleQuestLog() end },
  friends = { cell = 4, label = "Friends and guild", run = function() ToggleFriendsFrame() end },
  map = { cell = 5, label = "World map", run = function() ToggleWorldMap() end },
  menu = { cell = 6, label = "Game menu", run = function()
    if GameMenuFrame:IsShown() then HideUIPanel(GameMenuFrame) else ShowUIPanel(GameMenuFrame) end
  end },
  help = { cell = 7, label = "Help", run = function() ToggleHelpFrame() end },
  options = { cell = 8, label = "UpsiUI options", run = function()
    if pfUI.gui then if pfUI.gui:IsShown() then pfUI.gui:Hide() else pfUI.gui:Show() end end
  end },
}
-- one button for a menu icon: 'size' its picture, grey until the mouse is on it
function pfUI.api.MenuIcon(parent, key, name)
  local it = pfUI.api.MenuIcons[key]
  local b = CreateFrame("Button", name, parent)
  b.it = it
  b.glyph = b:CreateTexture(nil, "ARTWORK")
  b.glyph:SetTexture(pfUI_DIR .. "img\\octo\\glyphs")
  local x, y = math.mod(it.cell, 8), math.floor(it.cell / 8)
  b.glyph:SetTexCoord(x / 8, (x + 1) / 8, y / 2, (y + 1) / 2)
  b.glyph:SetPoint("CENTER", b, "CENTER", 0, 0)
  b.glyph:SetVertexColor(.8, .8, .8)
  function b.Size(box, picture)
    b:SetWidth(box)
    b:SetHeight(box)
    b.glyph:SetWidth(picture)
    b.glyph:SetHeight(picture)
  end
  b:SetScript("OnClick", function() this.it.run() end)
  b:SetScript("OnEnter", function()
    this.glyph:SetVertexColor(1, 1, 1)
    GameTooltip:SetOwner(this, "ANCHOR_LEFT")
    GameTooltip:AddLine(this.it.label)
    GameTooltip:Show()
  end)
  b:SetScript("OnLeave", function()
    this.glyph:SetVertexColor(.8, .8, .8)
    GameTooltip:Hide()
  end)
  return b
end

-- Items by part of their name: { [id] = name } with these letters in it (low = in small letters). Read from the quest
-- database: the built-in one is packed (pfquest\db\pack.lua) and walking it with pairs() finds nothing; the standalone
-- pfQuest has plain lists.
function pfUI.api.ItemsNamed(low)
  local pack, db = _G.pfQuestPack, _G.pfDB
  if type(db) ~= "table" or type(db["items"]) ~= "table" then return {} end
  if type(pack) == "table" and pack.db == db then return pack.Search("items", low) end
  local out, had = {}, {}
  local loc = GetLocale and GetLocale() or "enUS"
  for _, key in ipairs({ "loc", loc, loc .. "-turtle", "enUS", "enUS-turtle" }) do
    local list = db["items"][key]
    if type(list) == "table" and not had[list] then
      had[list] = true
      for id, name in pairs(list) do
        if not out[id] and type(name) == "string" and string.find(string.lower(name), low, 1, true) then out[id] = name end
      end
    end
  end
  return out
end

-- ---------------------------------------------------------------- keys per layout
-- (25 Dec 2026, user: "we should also have it per layout ... default for all though unless you change") The keys the game
-- saves are the ones for every layout. A layout notes only the keys it changes, per character: { [KEY] = command, or "NONE"
-- for a key that does nothing there }. They lie on top of the saved ones as ClassicAPI's override bindings, which the game
-- never writes to its file: your own keys cannot be lost, and without ClassicAPI there is simply one set for all.
-- which: nil = the layout you are in, false = the keys for every layout, a name = that layout.
pfUI.keys = { listeners = {} }
do
  local KS = pfUI.keys
  local NOTHING = "CLICK pfKeysNothing:LeftButton"

  function KS.Can() return type(_G.SetOverrideBinding) == "function" and type(_G.ClearOverrideBindings) == "function" and pfUI.layouts ~= nil end
  function KS.Current()
    local l = pfUI_config and pfUI_config.layouts
    return KS.Can() and type(l) == "table" and l.current or nil
  end
  local function Mine(make)
    if type(_G.pfUI_cache) ~= "table" then return nil end
    local all = _G.pfUI_cache.layoutkeys
    if type(all) ~= "table" then
      if not make then return nil end
      all = {}
      _G.pfUI_cache.layoutkeys = all
    end
    local who = (UnitName("player") or "?") .. "-" .. (GetRealmName and GetRealmName() or "")
    if type(all[who]) ~= "table" and make then all[who] = {} end
    return type(all[who]) == "table" and all[who] or nil
  end
  -- the keys a layout has of its own, nil when it has none
  function KS.Own(which)
    if which == nil then which = KS.Current() end
    if not which or not KS.Can() then return nil end
    local m = Mine()
    return m and type(m[which]) == "table" and next(m[which]) and m[which] or nil
  end
  function KS.Count(which)
    local n = 0
    for _ in pairs(KS.Own(which) or {}) do n = n + 1 end
    return n
  end

  -- what a key does; "" = nothing
  function KS.Action(key, which)
    local own = KS.Own(which)
    local mine = own and own[key]
    if mine then return mine ~= "NONE" and mine or "" end
    return _G.GetBindingAction(key) or ""
  end

  -- the keys that work a command (two at most, as the game's own GetBindingKey is used)
  function KS.For(cmd, which)
    local own = KS.Own(which)
    if not own then return _G.GetBindingKey(cmd) end
    local out = {}
    for _, k in ipairs({ _G.GetBindingKey(cmd) }) do if not own[k] then table.insert(out, k) end end
    local more = {}
    for k, c in pairs(own) do if c == cmd then table.insert(more, k) end end
    table.sort(more)
    for _, k in ipairs(more) do table.insert(out, k) end
    return out[1], out[2]
  end

  -- cmd nil = the key does nothing. For one layout: the same as everywhere else is not a key of its own
  function KS.Put(key, cmd, which)
    if not key or key == "" then return nil end
    if cmd == "" then cmd = nil end
    if not which then
      if cmd then return _G.SetBinding(key, cmd) end
      return _G.SetBinding(key)
    end
    if not KS.Can() then return nil end
    local m = Mine(true)
    if not m then return nil end
    if type(m[which]) ~= "table" then m[which] = {} end
    if (cmd or "") == (_G.GetBindingAction(key) or "") then m[which][key] = nil else m[which][key] = cmd or "NONE" end
    if not next(m[which]) then m[which] = nil end
    return 1
  end
  -- back to the key every layout has
  function KS.Drop(which, key)
    local m = Mine()
    if not m or type(m[which]) ~= "table" then return end
    if key then m[which][key] = nil else m[which] = nil end
    if m[which] and not next(m[which]) then m[which] = nil end
  end

  -- for the other places that set keys (hover binding, the key list, the options): a key this layout has of its own changes
  -- here only, any other key changes for every layout
  function KS.Set(key, cmd)
    local own = KS.Own()
    if own and own[key] then
      local done = KS.Put(key, cmd, KS.Current())
      DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r: " .. key .. " is one of the " .. KS.Current()
        .. " layout's own keys, so it changed in that layout only.")
      KS.Apply()
      return done
    end
    local done = KS.Put(key, cmd, false)
    _G.SaveBindings(_G.GetCurrentBindingSet and _G.GetCurrentBindingSet() or 1)
    return done
  end

  -- the keys of the layout you are in onto the client
  function KS.Apply()
    if KS.Can() then
      if not KS.frame then
        KS.frame = CreateFrame("Frame", "pfKeysOwner", UIParent)
        CreateFrame("Button", "pfKeysNothing", UIParent)
      end
      _G.ClearOverrideBindings(KS.frame)
      for key, cmd in pairs(KS.Own() or {}) do
        _G.SetOverrideBinding(KS.frame, nil, key, cmd == "NONE" and NOTHING or cmd)
      end
    end
    KS.Tell()
  end
  -- (the client sends no UPDATE_BINDINGS for these)
  function KS.Tell()
    for _, fn in pairs(KS.listeners) do pcall(fn) end
  end

  -- a layout was renamed (new = its new name), deleted (new = nil) or made as a copy
  function KS.Follow(old, new, copy)
    local m = Mine()
    if not m or type(m[old]) ~= "table" then return end
    if new then
      local t = {}
      for k, v in pairs(m[old]) do t[k] = v end
      m[new] = t
    end
    if not copy then m[old] = nil end
  end

  -- a loading screen or /reload clears them
  local ev = CreateFrame("Frame")
  ev:RegisterEvent("PLAYER_ENTERING_WORLD")
  ev:SetScript("OnEvent", function() if KS.Own() then KS.Apply() end end)
end
