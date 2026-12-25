if UpsiUI_Skip then return end pfUI:RegisterModule("screens-share", "vanilla", function ()
  -- pfUI Octo :: shared screens (22 Dec 2026, user: "add a box that says want to add your UI here? upload option that
  -- will share this with users instantly without a update").
  --
  -- A screen = title~CLASS.spec.role~picture~info~settings, sent in pieces to the realm's data bot (octoshare.lua, the same hidden and
  -- paced line; bot side: ScreenDesk.scala) and handed by it to anyone who opens the page. The same text is the code to
  -- send a friend. Only on a click: nothing here runs, asks or listens by itself while the page is closed.
  --
  -- What goes out: SC.PARTS, only settings that differ from the standard ones, never chat, names, gear, macros or lists.
  -- What comes in is never trusted: a setting must exist here, be of the same kind (number, colour, picture inside pfUI)
  -- and in range, else it is left out. Text is unpacked with a limit and never run as code.
  local L, RL, S = pfUI.layouts, pfUI.readylayouts, pfUI.share
  if not (L and RL and RL.Shoot and S and S.defaults) then return end
  local floor, max, min = math.floor, math.max, math.min
  local SC = { list = {}, pages = 1, page = 1 }
  pfUI.screens = SC
  local MARK = "~SC~"
  local SEP = ">"
  SC.PARTS = { "unitframes", "bars", "appearance", "nameplates", "plates", "panel", "art", "castbar", "powerbar", "swing", "buffbar", "buffs",
    "dots", "octototems", "totems", "mapstyle", "tooltip", "gcdbar", "abuttons" }
  -- (settings that may hold names or lists of your own)
  local PRIVATE = { "filter", "list", "watch", "ignore", "custom", "name", "text", "macro", "note" }
  local ANCHOR = { TOPLEFT = 1, TOP = 1, TOPRIGHT = 1, LEFT = 1, CENTER = 1, RIGHT = 1, BOTTOMLEFT = 1, BOTTOM = 1, BOTTOMRIGHT = 1 }
  SC.CLASSES = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" }
  local CLASS = {}
  for _, c in ipairs(SC.CLASSES) do CLASS[c] = string.sub(c, 1, 1) .. string.lower(string.sub(c, 2)) end
  local function Say(t) DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r layouts: " .. t) end
  -- what a screen is for: "WARRIOR.2.m" = class, place in RL.SPECS, role
  local ROLE = { tank = "t", heal = "h", melee = "m", caster = "r", shot = "r" }
  SC.ROLES = { t = "Tank", h = "Healer", m = "Melee", r = "Ranged" }
  function SC.Kind(i, class)
    local list, my = RL.Mine()
    if class then list = RL.SPECS[class] or {} else class = my or "WARRIOR" end
    if not i then
      local now = RL.MySpec()
      for k, spec in ipairs(list) do if spec == now then i = k end end
      i = i or 1
    end
    return class .. "." .. i .. "." .. (list[i] and ROLE[RL.Role(list[i])] or "m")
  end
  local function SpecName(class, i)
    local list = RL.SPECS[class or ""]
    return list and list[i] and list[i].name
  end
  -- what it was made with: "1.7.18;84;SNCU;cms" = version, MB all add-ons used, DLLs, parts that were on. The letters
  -- are in other players' screens: never change one, only add.
  SC.USES = { { "c", "cdm" }, { "m", "meters" }, { "s", "swing" }, { "t", "sct" }, { "d", "dots" }, { "r", "rinse" }, { "o", "octototems" }, { "f", "consumes" }, { "a", "art" } }
  SC.DLLS = { { "S", "SuperWoW" }, { "N", "Nampower" }, { "C", "ClassicAPI" }, { "U", "UnitXP" } }
  local function PartOn(mod) return not (pfUI_config.disabled and pfUI_config.disabled[mod] == "1") end
  function SC.MyDlls()
    local s = rawget(_G, "SUPERWOW_VERSION") and "S" or ""
    if rawget(_G, "GetNampowerVersion") then s = s .. "N" end
    if rawget(_G, "C_UnitAuras") then s = s .. "C" end
    if pfUI.unitxp and pfUI.unitxp.Here and pfUI.unitxp.Here() then s = s .. "U" end
    return s
  end
  function SC.Info()
    local _, _, ver = string.find(tostring(pfUI.version and pfUI.version.octo or ""), "([%d%.]+)")
    local mem = type(gcinfo) == "function" and floor((gcinfo() or 0) / 1024 + .5) or 0
    local parts = ""
    for _, u in ipairs(SC.USES) do if PartOn(u[2]) then parts = parts .. u[1] end end
    return string.sub(ver or "1", 1, 10) .. ";" .. min(9999, mem) .. ";" .. SC.MyDlls() .. ";" .. parts
  end
  -- the lines of it for a tooltip or the share window: { text, text... }
  function SC.InfoLines(info, W, H)
    local out = {}
    local _, _, ver, mem, dlls, parts = string.find(info or "", "^([%d%.]+);(%d+);(%u*);(%l*)$")
    if W then
      local w, h = RL.Screen()
      w, h = floor((w or W) + .5), floor((h or H) + .5)
      table.insert(out, "|cffffd24dScreen|r  " .. W .. " x " .. H .. ((w ~= W or h ~= H) and (", fitted to your " .. w .. " x " .. h) or ", the same as yours"))
    end
    if not ver then return out end
    local names = {}
    for _, u in ipairs(SC.USES) do
      if string.find(parts, u[1], 1, true) then
        local title = u[2]
        for _, p in ipairs(pfUI.PARTS or {}) do if p.mod == u[2] then title = p[1] end end
        table.insert(names, PartOn(u[2]) and title or ("|cffffa040" .. title .. " (goes on with it)|r"))
      end
    end
    table.insert(out, "|cffffd24dParts|r  " .. (names[1] and table.concat(names, ", ") or "none"))
    names = {}
    local mine = SC.MyDlls()
    for _, d in ipairs(SC.DLLS) do
      if string.find(dlls, d[1], 1, true) then
        table.insert(names, string.find(mine, d[1], 1, true) and ("|cff60e080" .. d[2] .. "|r") or ("|cffff6060" .. d[2] .. " (you do not have it)|r"))
      end
    end
    table.insert(out, "|cffffd24dDLLs|r  " .. (names[1] and table.concat(names, ", ") or "none needed"))
    table.insert(out, "|cffffd24dMemory|r  " .. mem .. " MB for all add-ons of its maker")
    table.insert(out, "|cffffd24dUpsiUI|r  " .. ver)
    return out
  end
  local function MyClass() local _, c = UnitClass("player") return c end

  -- ---------------------------------------------------------------- a screen as text

  local function Private(k)
    if type(k) ~= "string" then return end
    k = string.lower(k)
    for _, w in ipairs(PRIVATE) do if string.find(k, w, 1, true) then return true end end
  end
  local function Plain(v)
    if type(v) == "number" then v = tostring(v) end
    if type(v) ~= "string" or string.len(v) > 120 or string.find(v, "[%c|~]") then return end
    return v
  end
  local function Diff(base, t, path, out)
    for k, v in pairs(t) do
      if type(k) == "string" and not Private(k) and not string.find(k, "[%c|~>=]") then
        local b = base[k]
        if type(v) == "table" then
          if type(b) == "table" then Diff(b, v, path .. SEP .. k, out) end
        elseif b ~= nil and v ~= b then
          v = Plain(v)
          if v then table.insert(out, path .. SEP .. k .. "=" .. v) end
        end
      end
    end
  end
  local function Num(v, most)
    v = tonumber(v)
    if v and v == v and v > -(most or 3000) and v < (most or 3000) then return v end
  end
  local function Short(v) return tostring(floor(v * 100 + .5) / 100) end

  function SC.Title(t)
    t = string.gsub(t or "", "[^%w '&+%-]", "")
    t = string.gsub(string.gsub(t, "^[^%w]+", ""), "%s+$", "")
    return string.sub(t, 1, 20)
  end
  -- your screen as it is now; nil and why not
  function SC.Build(title, spec, class)
    title = SC.Title(title)
    if string.len(title) < 2 then return nil, "it needs a name (letters and numbers)" end
    local pic = RL.Shoot()
    if not pic then return nil, "your layout could not be read, try again in a moment" end
    local def, out = S.defaults(), {}
    local sw, sh = pfUI.api.ScreenSize()
    table.insert(out, "@" .. floor(sw + .5) .. SEP .. floor(sh + .5))
    for _, part in ipairs(SC.PARTS) do
      if type(pfUI_config[part]) == "table" and type(def[part]) == "table" then Diff(def[part], pfUI_config[part], part, out) end
    end
    local fixed = {}
    for _, n in ipairs(L.FIXED) do fixed[n] = true end
    for name, a in pairs(pfUI_config.position or {}) do
      if type(name) == "string" and string.find(name, "^pf[%w_]+$") and not fixed[name] and type(a) == "table" then
        local x, y = Num(a.xpos), Num(a.ypos)
        if x and y or a.scale then
          table.insert(out, "!" .. name .. SEP .. (x and y and ANCHOR[a.anchor or ""] and a.anchor or "") .. SEP .. (x and y and Short(x) or "")
            .. SEP .. (x and y and Short(y) or "") .. SEP .. (Num(a.scale, 4) and Short(a.scale) or ""))
        end
      end
    end
    table.sort(out, function(a, b) return a < b end)
    -- the cooldown rows, in their order: their looks and their spells (items and macros are your own)
    for i, bar in ipairs(pfUI_config.cdm and pfUI_config.cdm.bars or {}) do
      if i <= 10 then
        local line = "+" .. i
        for k, v in pairs(bar) do
          v = type(k) == "string" and k ~= "name" and not string.find(k, "[%c|~>=]") and Plain(v)
          if v and not string.find(v, "[>=]") then line = line .. SEP .. k .. "=" .. v end
        end
        table.insert(out, line)
        -- (made for another class: the rows go, your class's spells are no use to it)
        for _, e in ipairs((not class or class == MyClass()) and type(bar.spells) == "table" and bar.spells or {}) do
          local n = type(e) == "table" and (e.kind or "spell") == "spell" and Plain(e.name)
          if n then table.insert(out, "*" .. i .. SEP .. n) end
        end
      end
    end
    -- (the last line says it is whole: half a code would read well up to where it was cut)
    table.insert(out, ".")
    local body = string.gsub(S.enc(S.compress(table.concat(out, "\n"))), "%s", "")
    local text = title .. "~" .. SC.Kind(spec, class) .. "~" .. pic .. "~" .. SC.Info() .. "~" .. body
    if string.len(text) > 13000 then return nil, "it is too big to share" end
    return text
  end

  -- text -> { title, class, pic, lines }; nil and why not
  function SC.Read(text)
    if type(text) ~= "string" or string.len(text) > 14000 then return nil, "that is no layout" end
    local _, _, title, class, pic, info, body = string.find(text, "^([^~]+)~(%u+)%.%d%.[thmr]~([^~]+)~([^~]+)~([%w+/=]+)$")
    if not title or SC.Title(title) ~= title or string.len(title) < 2 or not CLASS[class] or not RL.Shot(pic) then return nil, "it is not whole" end
    local raw = S.dec(body)
    local good, plain = pcall(S.decompress, raw, 60000)
    if not raw or not good or type(plain) ~= "string" then return nil, "it is not whole" end
    local lines = {}
    for line in string.gfind(plain, "[^\n]+") do
      table.insert(lines, line)
      if table.getn(lines) > 3000 then return nil, "that is no layout" end
    end
    if table.remove(lines) ~= "." then return nil, "it is not whole" end
    return { title = title, class = class, pic = pic, info = info, lines = lines }
  end

  -- may this value stand where def stands?
  function SC.Fits(def, v)
    if type(v) ~= "string" or string.len(v) > 120 or string.find(v, "[%c|]") then return end
    if type(def) == "number" then return Num(v) end
    if type(def) ~= "string" then return end
    if tonumber(def) then return Num(v) and v or nil end
    -- a colour stays a colour
    if string.find(def, "^[%d%.]+%s*,[%d%.,%s]+$") then return string.find(v, "^[%d%.]+%s*,[%d%.,%s]+$") and v or nil end
    -- pictures and letters only from pfUI itself or the game
    if string.find(v, "[\\/]") then
      local low = string.gsub(string.lower(v), "/", "\\")
      if string.find(low, "..", 1, true) then return end
      if string.find(low, "^interface\\addons\\pfui\\") or string.find(low, "^interface\\addons\\upsiui\\") or string.find(low, "^fonts\\%w+%.ttf$")
        or (string.find(low, "^interface\\") and not string.find(low, "^interface\\addons\\")) then return v end
      return
    end
    return v
  end
  -- a place on their screen -> the same place on yours: what stands at a side keeps its distance to that side, the
  -- middle keeps its distance to the middle, the lower half to the foot
  function SC.Move(anchor, x, y, w1, h1, w2, h2)
    local fx = string.find(anchor, "LEFT") and 0 or string.find(anchor, "RIGHT") and 1 or .5
    local fy = string.find(anchor, "TOP") and 0 or string.find(anchor, "BOTTOM") and 1 or .5
    local px, py = fx * w1 + x, fy * h1 - y
    local keep = px < w1 * .2 and 0 or px > w1 * .8 and 1 or .5
    px = px - keep * w1 + keep * w2
    keep = py > h1 * .5 and 1 or 0
    py = py - keep * h1 + keep * h2
    px, py = max(0, min(w2, px)), max(0, min(h2, py))
    return px - fx * w2, fy * h2 - py
  end

  -- a read screen into settings (cfg) and places (pos); def = the standard settings
  function SC.Write(s, cfg, pos, def, mine)
    local w1, h1
    local w2, h2 = pfUI.api.ScreenSize()
    local allowed, set, bars, sent = {}, {}, {}, {}
    for _, p in ipairs(SC.PARTS) do allowed[p] = true end
    for _, line in ipairs(s.lines) do
      local c = string.sub(line, 1, 1)
      if c == "@" then
        local _, _, w, h = string.find(line, "^@(%d+)>(%d+)$")
        w1, h1 = Num(w, 9000), Num(h, 9000)
      end
    end
    if not (w1 and h1 and w1 > 300 and h1 > 200) then w1, h1 = w2, h2 end
    -- every shared part starts from the standard settings, then theirs
    for p in pairs(allowed) do
      if type(def[p]) == "table" then
        local was = cfg[p]
        cfg[p] = L.Copy(def[p])
        -- (your click casting stays yours)
        if p == "unitframes" then L.KeepClicks(was, cfg[p]) end
      end
    end
    local places = 0
    for _, line in ipairs(s.lines) do
      local c = string.sub(line, 1, 1)
      if c == "!" then
        local _, _, name, a, x, y, sc = string.find(line, "^!(pf[%w_]+)>(%u*)>([%d%.%-]*)>([%d%.%-]*)>([%d%.]*)$")
        x, y, sc = Num(x), Num(y), Num(sc, 3)
        if name and places < 200 then
          places = places + 1
          local at = {}
          if ANCHOR[a] and x and y then
            x, y = SC.Move(a, x, y, w1, h1, w2, h2)
            at.anchor, at.xpos, at.ypos, at.parent = a, x, y, "UIParent"
          end
          if sc and sc >= .3 then at.scale = sc end
          if next(at) then set[name] = at end
        end
      elseif c == "+" then
        local _, _, i, rest = string.find(line, "^%+(%d+)(.*)$")
        i = Num(i, 11)
        if i and i > 0 then
          local bar = pfUI.cdm and pfUI.cdm.NewBar("Row " .. i) or { name = "Row " .. i, spells = {} }
          local given = {}
          for k, v in string.gfind(rest, ">([%w_]+)=([^>=]*)") do
            -- (fit is only there on rows of an exact width)
            local d = bar[k]
            if k == "fit" then d = "100" end
            if type(d) == "string" and k ~= "name" and SC.Fits(d, v) then bar[k] = v given[k] = v end
          end
          bars[i], sent[bar] = bar, given
        end
      elseif c == "*" then
        local _, _, i, name = string.find(line, "^%*(%d+)>([^>=]+)$")
        local bar = bars[Num(i, 11) or 0]
        if bar and string.len(name) <= 60 and not string.find(name, "[%c|\\]") and table.getn(bar.spells) < 40 then
          table.insert(bar.spells, { name = name, kind = "spell" })
        end
      elseif c ~= "@" then
        local _, _, path, v = string.find(line, "^([^=]+)=(.*)$")
        if path then
          local t, d, last, deep = cfg, def, nil, 0
          for k in string.gfind(path, "[^>]+") do
            deep = deep + 1
            if deep == 1 and not allowed[k] then t = nil break end
            if last then
              t, d = t[last], d[last]
              if type(t) ~= "table" or type(d) ~= "table" then t = nil break end
            end
            last = k
          end
          if t and last and deep > 1 and not Private(last) and not string.find(last, "^clickcast") and d[last] ~= nil then
            local good = SC.Fits(d[last], v)
            if good ~= nil then t[last] = good end
          end
        end
      end
    end
    for k in pairs(pos) do pos[k] = nil end
    for k, v in pairs(set) do pos[k] = v end
    -- rows without spells you could cast: your own spells stay, only the looks of the rows are theirs
    local list = {}
    for i = 1, 10 do if bars[i] then table.insert(list, bars[i]) end end
    if not list[1] then return end
    local spells
    for _, bar in ipairs(list) do if bar.spells and bar.spells[1] then spells = true end end
    if type(cfg.cdm) ~= "table" or not list[1] then return end
    if s.class == mine and spells then cfg.cdm.bars = list
    elseif type(cfg.cdm.bars) == "table" then
      for i, own in ipairs(cfg.cdm.bars) do
        for k, v in pairs(list[i] and sent[list[i]] or {}) do own[k] = v end
      end
    end
  end

  -- (24 Dec 2026, user: "make sure when we try a new layout our macros come over too") an action bar of yours with a macro
  -- on it stays, where it was, when their layout has it switched off; macros on your cooldown rows get a row after theirs
  function SC.OwnMacros(cfg, pos)
    local on, list = RL.Macros(cfg)
    local keep = { bars = {}, list = list }
    for i in pairs(on) do
      local frame = ({ "pfActionBarMain", "pfActionBarPaging", "pfActionBarRight", "pfActionBarVertical", "pfActionBarLeft", "pfActionBarTop",
        "pfActionBarStanceBar1", "pfActionBarStanceBar2", "pfActionBarStanceBar3", "pfActionBarStanceBar4" })[tonumber(i)]
      keep.bars["bar" .. i] = { set = L.Copy(cfg.bars["bar" .. i]), frame = frame, pos = L.Copy(pos[frame]) }
    end
    if list[1] then
      keep.row = L.Copy(list[1].bar)
      keep.row.name, keep.row.spells = "Macros", {}
      for i, m in ipairs(list) do keep.row.spells[i] = m.e end
      keep.rowpos = L.Copy(pos["pfCDM" .. list[1].at])
    end
    return keep
  end
  function SC.PutMacros(cfg, pos, keep)
    for id, b in pairs(keep.bars) do
      if type(cfg.bars) == "table" and (not cfg.bars[id] or cfg.bars[id].enable ~= "1") then
        cfg.bars[id] = b.set
        pos[b.frame] = b.pos
      end
    end
    local rows = type(cfg.cdm) == "table" and cfg.cdm.bars
    if not keep.row or type(rows) ~= "table" then return end
    local have = {}
    for _, bar in ipairs(rows) do for _, e in ipairs(bar.spells or {}) do if e.kind == "macro" then have[string.lower(e.name)] = true end end end
    for i = table.getn(keep.row.spells), 1, -1 do
      if have[string.lower(keep.row.spells[i].name)] then table.remove(keep.row.spells, i) end
    end
    if not keep.row.spells[1] or table.getn(rows) >= 10 then return end
    table.insert(rows, keep.row)
    pos["pfCDM" .. table.getn(rows)] = keep.rowpos
  end

  local function Put(s)
    local lay = L.Store()
    local r = RL.Store()
    local from = lay.current
    local base, name, i = s.title, s.title, 2
    while L.Has(name) do name = string.sub(base, 1, 17) .. " " .. i i = i + 1 end
    local def = S.defaults()
    local new, why = L.New(name)
    if not new then error(why or "no room", 0) end
    -- (what a ready-made layout brought along stays known, so it goes again with this one)
    if r.added and r.added[from] then r.added[new] = L.Copy(r.added[from]) end
    lay.current = new
    if lay.auto == "1" then for z, n in pairs(lay.byzone) do if n == from then lay.byzone[z] = new end end end
    if type(C.position) ~= "table" then C.position = {} end
    pfUI_config.position = C.position
    local fixed = {}
    for _, n in ipairs(L.FIXED) do fixed[n] = C.position[n] end
    local macros = SC.OwnMacros(pfUI_config, C.position)
    SC.Write(s, pfUI_config, C.position, def, MyClass())
    SC.PutMacros(pfUI_config, C.position, macros)
    -- (parts it was made with go on; which parts are on is kept per screen, so yours stays as it was)
    local _, _, parts = string.find(s.info or "", ";(%l*)$")
    for _, u in ipairs(SC.USES) do
      if parts and string.find(parts, u[1], 1, true) and not PartOn(u[2]) then pfUI_config.disabled[u[2]] = "0" end
    end
    -- (told once after the loading screen: what is on, and where yours is)
    pfUI_cache.screenon = { title = new, old = from, who = UnitName("player") }
    for n, a in pairs(fixed) do C.position[n] = a end
    L.SaveCurrent()
    lay.saved[new].pic = s.pic
    RL.DoReload()
    return true
  end
  -- another player's screen on: yours is saved and named first, an error undoes everything
  function SC.Use(s)
    if UnitAffectingCombat("player") then Say("not in combat.") return end
    local lay = L.Store()
    if table.getn(lay.list) >= 12 then Say("you have twelve layouts already: delete one first (Layouts & Art > Your layouts).") return end
    return RL.SaveFirst({ title = "Use " .. s.title, name = lay.current, go = "Save mine and use it",
      text = "Your layout as it is now is saved first, under the name you like.",
      save = function(name)
        local cur = L.Store().current
        if name == "" then return nil, "it needs a name" end
        if name ~= cur then
          local new, why = L.Rename(cur, name)
          if not new then return nil, why or "pick another name" end
        end
        return true
      end,
      run = function() RL.Guard(Put, s) end })
  end

  -- ---------------------------------------------------------------- as a code

  local CODE = "OctoScreen1~"
  function SC.Code(text) return CODE .. text end
  function SC.FromCode(code)
    code = string.gsub(code or "", "[%c`\"]", "")
    local _, last = string.find(code, CODE, 1, true)
    if not last then return nil, "this is no layout code" end
    return SC.Read(string.gsub(string.sub(code, last + 1), "%s+$", ""))
  end

  -- ---------------------------------------------------------------- the line to the bot

  local OS = pfUI.octoshare
  local function Bot()
    if not OS or not OS.RealmBot or not OS.Send then return end
    local bot = OS.RealmBot()
    if not bot or bot == UnitName("player") or GetTime() < (OS.masterDownUntil or 0) then return end
    return bot
  end
  SC.Bot = Bot
  local function Send(text)
    local bot = Bot()
    if not bot then return end
    OS.quickUntil = max(OS.quickUntil or 0, GetTime() + 10)
    -- (the pieces of an upload stay in line, a question goes first)
    local go = string.find(text, "^put^") and OS.Send or OS.SendFirst
    go(OS.PREFIX, "scr^" .. text, "WHISPER", bot)
    return true
  end
  local function Status(text, bad)
    SC.status, SC.bad = text, bad
    if SC.PaintStatus then SC.PaintStatus() end
    if SC.PaintWindow then SC.PaintWindow() end
  end
  SC.Status = Status
  local clock = CreateFrame("Frame")
  SC.clock = clock
  local EVERY = pfUI.api.libclient
  local PIECE = 150

  -- sharing yours: up = { key, parts, n, till }
  -- text: one that was on its way when you logged out or reloaded, it goes on
  function SC.Upload(title, text, quiet)
    if SC.up then return nil, "one is on its way already" end
    if not Bot() then return nil, "sharing is not available on this realm right now" end
    local why
    if not text then text, why = SC.Build(title, SC.spec, SC.forclass) end
    if not text then return nil, why end
    pfUI_cache.screenup = { text = text, title = title, who = UnitName("player"), realm = GetRealmName(), at = time() }
    local up = { key = "", parts = {}, title = SC.Title(title), tries = 0 }
    for i = 1, 8 do
      local n = math.random(1, 26)
      up.key = up.key .. string.sub("abcdefghijklmnopqrstuvwxyz", n, n)
    end
    for i = 1, string.len(text), PIECE do table.insert(up.parts, string.sub(text, i, i + PIECE - 1)) end
    up.n = table.getn(up.parts)
    up.todo, up.at, up.active = {}, 0, 0
    for i = 1, up.n do up.todo[i] = i end
    SC.up, SC.done = up, nil
    SC.Run()
    if not quiet then SC.Window() end
    return true
  end
  -- never the whole screen at once: two pieces in the line, the rest here, so nothing else has to wait behind it
  function SC.Feed()
    local up = SC.up
    if not Bot() then return end
    for _ = 1, 2 - SC.Waiting() do
      if up.at >= table.getn(up.todo) then return end
      up.at = up.at + 1
      local i = up.todo[up.at]
      Send("put^" .. up.key .. "^" .. i .. "^" .. up.n .. "^" .. up.parts[i])
    end
  end
  -- how it stands: messages done, all of them, seconds left (nil: not known yet)
  function SC.Progress()
    local up, down = SC.up, SC.down
    local t = up or down
    if not t or not t.n then return 0, nil end
    local done = up and max(0, up.n - (table.getn(up.todo) - up.at) - SC.Waiting()) or down.got
    local pace = up and max(1, OS.Gap()) or .45
    if done >= 5 and t.active > 0 then pace = max(up and 1 or .2, min(4, t.active / done)) end
    return done, t.n, floor((t.n - done) * pace + (up and 3 or 1))
  end
  -- stopped by you
  function SC.Cancel()
    for i = table.getn(OS.q), 1, -1 do
      if string.find(OS.q[i][2], "^scr^put^") then table.remove(OS.q, i) OS.qn = OS.qn - 1 end
    end
    if SC.up then pfUI_cache.screenup = nil end
    SC.up, SC.down = nil, nil
    Status("Stopped. Nothing was changed.")
    if SC.win then SC.win:Hide() end
  end
  -- who it is for: your class and spec by themselves, any other with a click
  function SC.PickSpec(ask)
    local W = pfUI.octoui.W
    if not ask.picks then
      local function B(x, tip, options, pick)
        local b = W.Button(ask, "", 112, 26)
        b:SetPoint("TOPRIGHT", ask, "TOPRIGHT", x, -92)
        b.menus = {}
        b:SetScript("OnClick", function()
          GameTooltip:Hide()
          local key = b == ask.picks[2] and SC.forclass or 1
          local m = b.menus[key]
          if m and m:IsShown() then m:Hide() return end
          if not m then
            m = W.Menu(b, options(), 130, function(k) pick(k) ask.picks.Show() end)
            m:SetFrameStrata("TOOLTIP")
            b.menus[key] = m
          end
          m:Show()
        end)
        W.Tip(b, tip, "Made for another class? Pick it, so the right players find it.")
        return b
      end
      ask.picks = {}
      ask.picks[1] = B(-140, "Which class", function()
        local o = {}
        for _, c in ipairs(SC.CLASSES) do table.insert(o, { key = c, label = CLASS[c] }) end
        return o
      end, function(c) SC.forclass, SC.spec = c, c ~= MyClass() and 1 or nil end)
      ask.picks[2] = B(-20, "Which spec", function()
        local o = {}
        for i, spec in ipairs(RL.SPECS[SC.forclass] or {}) do o[i] = { key = i, label = spec.name } end
        return o
      end, function(i) SC.spec = i end)
      function ask.picks.Show()
        local _, _, c, i = string.find(SC.Kind(SC.spec, SC.forclass), "^(%u+)%.(%d)")
        ask.picks[1].label:SetText(CLASS[c] or "")
        ask.picks[2].label:SetText(SpecName(c, tonumber(i)) or "")
      end
      ask:SetScript("OnHide", function() for _, b in ipairs(ask.picks) do for _, m in pairs(b.menus) do m:Hide() end end end)
    end
    -- your screen as they will see it, and what it was made with
    if not ask.shot then
      ask.shot = CreateFrame("Frame", nil, ask)
      ask.shot:SetPoint("TOPLEFT", ask, "TOPLEFT", 20, -170)
      ask.shot:SetWidth(430)
      ask.shot:SetHeight(242)
      ask.info = W.Font(ask:CreateFontString(nil, "OVERLAY"), 11, .88, .89, .92)
      ask.info:SetPoint("TOPLEFT", ask.shot, "BOTTOMLEFT", 0, -8)
      ask.info:SetWidth(430)
      ask.info:SetJustifyH("LEFT")
    end
    local pic = RL.Shoot()
    local shot = pic and RL.Shot(pic)
    RL.Paint(ask.shot, shot or { W = 1920, H = 1080, boxes = {} }, 430, 242)
    local lines = SC.InfoLines(SC.Info(), shot and shot.W, shot and shot.H)
    ask.info:SetText(table.concat(lines, "\n"))
    SC.spec, SC.forclass = nil, MyClass()
    ask.picks.Show()
  end
  function SC.ShareMine()
    if SC.up or SC.down then SC.Window() return end
    if not Bot() then Status("Sharing is not available on this realm right now. A code works everywhere.", true) return end
    return RL.SaveFirst({ title = "Share your layout", name = SC.Title(L.Store().current), go = "Share it with everybody",
      text = "Everybody with UpsiUI can use it right away. Its name:",
      find = "Shared: places, sizes, looks, cooldown spells and your character's name.\nNever: chat, gear, macros or lists. You can take it away again any time.",
      pick = SC.PickSpec, save = SC.Upload, run = function() end })
  end
  -- getting one: down = { id, got, n, parts, till, fn }
  function SC.Get(id, fn, title)
    if SC.down or SC.up then SC.Window() return end
    if not Send("get^" .. id) then Status("Sharing is not available right now.", true) return end
    SC.down = { id = id, got = 0, parts = {}, till = GetTime() + 20, fn = fn, tries = 0, title = title or "a layout", active = 0 }
    SC.done = nil
    Status("Asking for it...")
    SC.Run()
    SC.Window()
  end
  -- The list is yours: one line of text per screen in pfUI_cache, so class, spec, role, date and names are picked here
  -- and at once. The bot is only asked what is new since the last time (rev). Read into tables while the page is open.
  function SC.Cache()
    local c = pfUI_cache.screens
    if type(c) ~= "table" or type(c.rows) ~= "string" or type(c.pics) ~= "table" or c.realm ~= GetRealmName() then
      c = { realm = GetRealmName(), rev = 0, at = 0, rows = "", pics = {}, npics = 0 }
      pfUI_cache.screens = c
    end
    return c
  end
  local function Row(t)
    local _, _, id, title, author, class, spec, role, day, uses, home, stars, votes, creator = string.find(t, "^(%x+)%.([^%.|]+)%.([^%.|]+)%.(%u+)%.(%d)%.([thmr])%.(%d+)%.(%d+)%.(%d)%.(%d+)%.(%d+)%.([^%.|]*)$")
    if not id or string.len(id) ~= 8 or not CLASS[class] or SC.Title(title) ~= title then return end
    author = string.sub(author, 1, 12)
    creator = creator ~= "" and SC.Title(creator) == creator and string.sub(creator, 1, 16) or nil
    return { id = id, title = title, author = author, class = class, spec = tonumber(spec), role = role, day = tonumber(day), uses = tonumber(uses),
      stars = min(50, tonumber(stars)), votes = tonumber(votes), creator = creator, by = creator or author,
      home = home, mine = home == "1" and author == UnitName("player"), find = string.lower(title .. " " .. author .. " " .. (creator or "")) }
  end
  function SC.Load()
    if SC.all then return end
    SC.all, SC.byid = {}, {}
    for t in string.gfind(SC.Cache().rows, "[^}]+") do
      local it = Row(t)
      if it then table.insert(SC.all, it) SC.byid[it.id] = it end
    end
  end
  function SC.Save()
    if not SC.all then return end
    local out = {}
    for i, it in ipairs(SC.all) do
      out[i] = it.id .. "." .. it.title .. "." .. it.author .. "." .. it.class .. "." .. it.spec .. "." .. it.role .. "." .. it.day .. "." .. it.uses .. "." .. it.home .. "." .. it.stars .. "." .. it.votes .. "." .. (it.creator or "")
    end
    SC.Cache().rows = table.concat(out, "}")
  end
  -- the page is closed: the tables go
  function SC.Drop() SC.about, SC.all, SC.byid, SC.hits, SC.levels, SC.list = nil, nil, nil, nil, nil, {} end

  -- creator level: all stars of all your screens together
  SC.LEVELS = { 0, 10, 25, 50, 100, 200, 350, 600, 1000, 2000 }
  function SC.Level(by)
    if SC.levels and SC.levels[by] then return SC.levels[by][1], SC.levels[by][2], SC.levels[by][3] end
    local stars = 0
    for _, it in ipairs(SC.all or {}) do if it.by == by then stars = stars + floor(it.stars * it.votes / 10 + .5) end end
    local n = 1
    for i, need in ipairs(SC.LEVELS) do if stars >= need then n = i end end
    if SC.levels then SC.levels[by] = { n, stars, SC.LEVELS[n + 1] } end
    return n, stars, SC.LEVELS[n + 1]
  end
  -- a level more than the last time you looked?
  function SC.LevelUp()
    local c = pfUI_cache.creator
    local me = type(c) == "table" and c.name or UnitName("player")
    local n = SC.Level(me)
    if n > (tonumber(pfUI_cache.creatorlevel) or 1) then
      pfUI_cache.creatorlevel = n
      Status("You are a level " .. n .. " creator now!")
      PlaySound("LEVELUPSOUND")
    end
  end

  SC.want = { class = nil, spec = nil, role = nil, days = nil, sort = "new", find = "" }
  local SORT = {
    new = function(a, b) if a.day ~= b.day then return a.day > b.day end if a.uses ~= b.uses then return a.uses > b.uses end return a.id < b.id end,
    used = function(a, b) if a.uses ~= b.uses then return a.uses > b.uses end if a.day ~= b.day then return a.day > b.day end return a.id < b.id end,
    -- (a few votes say less than many: each screen starts with three votes of 3.5)
    stars = function(a, b)
      local x, y = (a.stars * a.votes + 105) / (a.votes + 3), (b.stars * b.votes + 105) / (b.votes + 3)
      if x ~= y then return x > y end
      if a.uses ~= b.uses then return a.uses > b.uses end
      return a.id < b.id
    end,
    name = function(a, b) if a.find ~= b.find then return a.find < b.find end return a.id < b.id end,
    author = function(a, b) if a.by ~= b.by then return a.by < b.by end return a.id < b.id end,
  }
  function SC.Filter(page)
    SC.Load()
    SC.levels = {}
    local w = SC.want
    local hits, find = {}, string.lower(w.find or "")
    local first = w.days and floor(time() / 86400) - w.days
    for _, it in ipairs(SC.all) do
      if (not w.by or it.by == w.by) and (w.mine and it.mine or not w.mine and (not w.class or it.class == w.class) and (not w.spec or it.spec == w.spec) and (not w.role or it.role == w.role)
        and (not first or it.day >= first)) and (find == "" or string.find(it.find, find, 1, true)) then table.insert(hits, it) end
    end
    table.sort(hits, SORT[w.sort] or SORT.new)
    SC.hits = hits
    SC.Turn(page or 1)
  end
  function SC.Turn(page)
    local n = table.getn(SC.hits or {})
    SC.pages = max(1, math.ceil(n / 8))
    SC.page = max(1, min(SC.pages, page))
    SC.list = {}
    for i = 1, 8 do SC.list[i] = SC.hits and SC.hits[(SC.page - 1) * 8 + i] end
    if SC.Paint then SC.Paint() end
    if SC.Missing() then SC.Run() end
  end
  -- pictures are kept as text, the last 48 of them
  function SC.Picture(id)
    local t = SC.Cache().pics[id]
    if not t then return end
    local _, _, shot, info = string.find(t, "^([^~]*)~?(.*)$")
    return shot, info
  end
  function SC.KeepPicture(id, text)
    local c = SC.Cache()
    if c.npics >= 48 then
      local onpage = {}
      for _, it in ipairs(SC.list) do onpage[it.id] = true end
      for k in pairs(c.pics) do if not onpage[k] then c.pics[k] = nil end end
      c.npics = 0
      for _ in pairs(c.pics) do c.npics = c.npics + 1 end
    end
    if not c.pics[id] then c.npics = c.npics + 1 end
    c.pics[id] = text
  end
  -- the pictures this page still needs, as one question
  function SC.Missing()
    local ids
    for _, it in ipairs(SC.list) do
      if not SC.Picture(it.id) and (it.asked or 0) < 4 then ids = ids and (ids .. "." .. it.id) or it.id end
    end
    return ids
  end
  -- what is new?
  function SC.Ask(quiet)
    local c = SC.Cache()
    -- (the whole list once a day: how many use each)
    local rev = time() - (c.full or 0) < 86400 and c.rev or 0
    SC.asked = GetTime()
    if not Send("idx^" .. rev) then
      Status(c.rows == "" and "Sharing is not available on this realm right now. Codes still work, at the foot of the page." or "Sharing is away for now: this is the list from before.", c.rows == "")
      return
    end
    SC.wait, SC.waits, SC.idx = GetTime() + 12, 0, nil
    if c.rows == "" and not quiet then Status("Getting the list...") end
    SC.Run()
  end

  function SC.Waiting()
    local n = 0
    for _, it in ipairs(OS.q) do if string.find(it[2], "^scr^put^") then n = n + 1 end end
    return n
  end
  -- runs only while something is on its way
  function SC.Run() EVERY.Every(clock, .5, SC.Step) end
  function SC.Step()
    local now = GetTime()
    local held = UnitAffectingCombat("player")
    local up, down = SC.up, SC.down
    if up then
      OS.quickUntil = now + 10
      if not held then SC.Feed() end
      local left = table.getn(up.todo) - up.at + SC.Waiting()
      if left > 0 then
        up.till = nil
        local slow = (OS.silentUntil or 0) - now
        if held then Status("You are fighting: it waits and goes on after the fight.")
        elseif slow > 0 then Status("The server wants a short break: it goes on in " .. math.ceil(slow) .. " s.")
        elseif not Bot() then Status("Sharing is away for a moment. " .. up.title .. " waits and goes on by itself.")
        else
          up.active = up.active + .5
          Status("Sending " .. up.title .. ".")
        end
      elseif not up.till then up.till = now + 15
      elseif now > up.till then
        -- (the bot may be kicked or restarting: your screen waits here, then only what is missing goes again)
        up.tries = up.tries + 1
        up.till = now + 15
        if up.tries > 60 then SC.up = nil Status("No answer yet. It is tried again at your next login.", true)
        else
          if up.tries > 1 then Status("Sharing is away for a moment. " .. up.title .. " waits and goes on by itself.") end
          Send("chk^" .. up.key)
        end
      end
    end
    if down and not held then down.active = down.active + .5 end
    if down and now > down.till and not held then
      down.tries = down.tries + 1
      down.till = now + 20
      if down.tries > 15 then SC.down = nil Status("No answer yet. Try again later.", true)
      else
        if down.tries > 1 then Status("Sharing is away for a moment. It goes on by itself.") end
        Send("get^" .. down.id)
      end
    end
    if SC.wait then
      -- still in our own line: say why, and do not ask a second time
      local mine
      for _, it in ipairs(OS.q) do if string.find(it[2], "^scr^idx^") then mine = true end end
      if mine then
        SC.wait = now + 12
        local why = OS.Why and OS.Why()
        if SC.Cache().rows == "" then Status(why and "Getting the list... " .. why or "Getting the list...") end
      end
    end
    if SC.wait and now > SC.wait and not held then
      SC.waits = (SC.waits or 0) + 1
      SC.wait = now + 15
      if SC.waits > 8 then SC.wait = nil Status("No answer yet. Try again later.", true)
      else
        if SC.waits > 1 then Status("Sharing is away for a moment. It goes on by itself.") end
        SC.idx = nil
        Send("idx^" .. (time() - (SC.Cache().full or 0) < 86400 and SC.Cache().rev or 0))
      end
    end
    -- the pictures of the page you look at, all in one question
    local want = SC.Open and SC.Open() and SC.Missing()
    if want and not up and not down and not held and (SC.picAt or 0) < now then
      SC.picAt = now + 9
      for _, it in ipairs(SC.list) do if not SC.Picture(it.id) then it.asked = (it.asked or 0) + 1 end end
      Send("pic^" .. want)
    end
    if not (SC.up or SC.down or SC.wait or want) then EVERY.Stop(clock) end
  end

  local WHY = { name = "pick another name", three = "you share ten already: remove one first (pick Shared by me)", full = "the list is full", busy = "too busy, try again in a minute",
    broken = "it did not arrive whole" }
  -- pieces of one text: true once it is whole
  local function Piece(t, i, n, text, most)
    i, n = Num(i, most or 200), Num(n, most or 200)
    if not i or not n or i < 1 or i > n or (t.n and t.n ~= n) then return end
    if not t.parts[i] then t.parts[i], t.got = text, t.got + 1 end
    t.n = n
    return t.got == n
  end
  local pic = {}
  function SC.Receive(body)
    local _, _, kind, rest = string.find(body, "^(%a+)%^(.*)$")
    if not kind then return end
    local up, down = SC.up, SC.down
    if kind == "ok" or kind == "no" or kind == "need" then
      local _, _, key, what = string.find(rest, "^(%l+)%^(.*)$")
      if not up or key ~= up.key then return end
      up.tries = 0
      if kind ~= "need" then pfUI_cache.screenup = nil end
      if kind == "ok" then
        SC.up, SC.done = nil, up.title
        SC.SendCreator()
        Status(up.title .. " is shared. Everybody can use it now.")
        if SC.Open and SC.Open() then SC.Ask(true) end
      elseif kind == "no" then
        SC.up = nil
        Status("Not shared: " .. (WHY[what] or "it was refused") .. ".", true)
      elseif table.getn(up.todo) > up.at then return
      else
        -- (what the bot misses goes again, nothing else)
        up.todo, up.at, up.till = {}, 0, nil
        if what == "all" then for i = 1, up.n do up.todo[i] = i end end
        for i in string.gfind(what, "%d+") do
          i = tonumber(i)
          if up.parts[i] then table.insert(up.todo, i) end
        end
      end
    elseif kind == "i" then
      local _, _, rev, i, n, whole, rows = string.find(rest, "^(%d+)%^(%d+)%^(%d+)%^(%d)%^(.*)$")
      if not rev or not SC.wait then return end
      if not SC.idx or SC.idx.rev ~= rev then SC.idx = { rev = rev, parts = {}, got = 0 } end
      SC.wait, SC.waits = GetTime() + 12, 0
      if not Piece(SC.idx, i, n, rows, 900) then return end
      local new, c = SC.idx.parts, SC.Cache()
      SC.idx, SC.wait = nil, nil
      SC.Load()
      if whole == "1" then SC.all, SC.byid = {}, {} c.full = time() end
      local gone
      for k = 1, table.getn(new) do
        for t in string.gfind(new[k], "[^}]+") do
          local _, _, id = string.find(t, "^%-(%x+)$")
          local it = not id and Row(t)
          if id and SC.byid[id] then SC.byid[id].gone, gone = true, true
          elseif it then
            local old = SC.byid[it.id]
            if old then
              -- (shared anew: its picture is another one)
              if old.day ~= it.day or old.title ~= it.title or whole ~= "1" and tonumber(rev) ~= c.rev then
                if c.pics[it.id] then c.pics[it.id], c.npics = nil, c.npics - 1 end
              end
              old.creator = nil
              for key, v in pairs(it) do old[key] = v end
            elseif table.getn(SC.all) < 800 then table.insert(SC.all, it) SC.byid[it.id] = it end
          end
        end
      end
      if gone then
        local keep = {}
        for _, it in ipairs(SC.all) do if it.gone then SC.byid[it.id] = nil else table.insert(keep, it) end end
        SC.all = keep
      end
      c.rev, c.at = tonumber(rev), time()
      SC.Save()
      if string.find(SC.status or "", "^Getting the list") or string.find(SC.status or "", "^Sharing is away for") or SC.bad then Status("") end
      if SC.Open and SC.Open() then SC.Filter(SC.page) SC.LevelUp() else SC.Drop() end
    elseif kind == "p" then
      local _, _, id, i, n, text = string.find(rest, "^(%x+)%^(%d+)%^(%d+)%^(.*)$")
      if not id or string.len(id) ~= 8 or not (SC.byid and SC.byid[id]) then return end
      if pic.id ~= id then pic = { id = id, parts = {}, got = 0 } end
      if Piece(pic, i, n, text) then
        local shot = table.concat(pic.parts)
        local _, _, p, info = string.find(shot, "^([^~]+)~([%d%.]+;%d+;%u*;%l*)$")
        if p and RL.Shot(p) then SC.KeepPicture(id, shot) end
        pic, SC.picAt = {}, GetTime() + 4
        if not SC.Missing() then SC.picAt = 0 end
        if SC.Paint then SC.Paint() end
      end
    elseif kind == "g" then
      local _, _, id, i, n, text = string.find(rest, "^(%x+)%^(%d+)%^(%d+)%^(.*)$")
      if not down or id ~= down.id then return end
      down.till, down.tries = GetTime() + 12, 0
      if Piece(down, i, n, text) then
        SC.down = nil
        local s, why = SC.Read(table.concat(down.parts))
        if s then Status("") if SC.win then SC.win:Hide() end down.fn(s, table.concat(down.parts)) else Status("Not used: " .. why .. ".", true) end
      elseif down.n then Status("Getting " .. down.title .. ".") end
    elseif kind == "star" then
      local _, _, id, stars, votes = string.find(rest, "^(%x+)%^(%w+)%^(%w+)$")
      if stars == "no" then Status(votes == "own" and "That one is yours: others give the stars." or "Use it first, then give it stars.", true) return end
      local it = SC.byid and SC.byid[id or ""]
      if it and tonumber(stars) and tonumber(votes) then it.stars, it.votes = min(50, tonumber(stars)), tonumber(votes) SC.Save() end
      SC.levels = {}
      Status("Thank you, your stars count.")
      if SC.Paint then SC.Paint() end
    elseif kind == "w" then
      local _, _, id, about = string.find(rest, "^(%x+)%^([%w ,!%?'&%+%(%)%-]*)$")
      local it = SC.byid and SC.byid[id or ""]
      if it then SC.about = { by = it.by, text = string.sub(about, 1, 100) } if SC.Paint then SC.Paint() end end
    elseif kind == "pro" then
      local c = pfUI_cache.creator
      if rest == "ok" then
        if c then c.sent = c.sent or {} c.sent[UnitName("player") .. "-" .. GetRealmName()] = c.name .. "~" .. c.about end
        Status("Your creator page is saved.")
        if SC.Open and SC.Open() then SC.Ask(true) end
      else
        Status(rest == "taken" and "Another creator has that name already." or rest == "name" and "The name: letters and numbers, 2 to 16." or "The text: letters, numbers and , ! ? only.", true)
      end
      if SC.pro and SC.pro:IsShown() then SC.pro.bad:SetText(SC.bad and SC.status or "") if rest == "ok" then SC.pro:Hide() end end
    elseif kind == "gone" or kind == "busy" then
      if down then SC.down = nil Status(kind == "gone" and "That one was taken away." or "Too busy, try again in a minute.", true) end
    elseif kind == "del" or kind == "bad" then
      Status(kind == "del" and "Removed." or "Thank you, it is reported.")
      if kind == "del" and SC.Open and SC.Open() then SC.Ask(true) end
    end
  end
  local ev = CreateFrame("Frame")
  ev:RegisterEvent("CHAT_MSG_ADDON")
  -- a share cut short by a logout or a reload goes on by itself, half a minute after login
  function SC.Resume()
    local u = pfUI_cache and pfUI_cache.screenup
    if type(u) ~= "table" or u.who ~= UnitName("player") or u.realm ~= GetRealmName() then return end
    if not SC.Read(u.text) or time() - (u.at or 0) > 86400 * 3 then pfUI_cache.screenup = nil return end
    return SC.Upload(u.title, u.text, true)
  end
  ev:RegisterEvent("PLAYER_ENTERING_WORLD")
  ev:SetScript("OnEvent", function()
    if event == "PLAYER_ENTERING_WORLD" then
      this:UnregisterEvent("PLAYER_ENTERING_WORLD")
      if not pfUI_cache then return end
      local on = pfUI_cache.screenon
      if type(on) == "table" and on.who == UnitName("player") then
        pfUI_cache.screenon = nil
        if L.Store().current == on.title and L.Has(on.old) then SC.on = on SC.Window() end
      end
      if not pfUI_cache.screenup then return end
      local at = GetTime() + 30
      EVERY.Every(this, 1, function()
        if GetTime() < at then return end
        EVERY.Stop(this)
        SC.Resume()
      end)
      return
    end
    -- (only an answer of the bot to something you asked)
    if not SC.asked and not SC.up and not SC.down then return end
    if type(arg1) ~= "string" or not OS or string.sub(arg1, 1, 19) ~= OS.TW or arg4 ~= OS.RealmBot() then return end
    local _, last = string.find(arg2 or "", "^%s*" .. MARK)
    if last then SC.Receive(string.sub(arg2, last + 1)) end
  end)
  SC.ev = ev

  -- ---------------------------------------------------------------- the pages

  local OU = pfUI.octoui
  local W = OU and OU.W
  local O = OU and OU.Options
  if not W or not O or not O.AddPage then return end

  -- your creator page: a name for all your characters and a few words about you
  function SC.SendCreator(force)
    local c = pfUI_cache.creator
    if type(c) ~= "table" or not c.name then return end
    local text = c.name .. "~" .. c.about
    if not force and c.sent and c.sent[UnitName("player") .. "-" .. GetRealmName()] == text then return end
    return Send("pro^" .. c.key .. "^" .. text)
  end
  function SC.SaveCreator(name, about)
    name = string.gsub(string.gsub(name or "", "^%s+", ""), "%s+$", "")
    about = string.gsub(string.gsub(about or "", "[^%w ,!%?'&%+%(%)%-]", " "), "%s+", " ")
    if string.len(name) < 2 or string.len(name) > 16 or SC.Title(name) ~= name then return nil, "The name: letters and numbers, 2 to 16." end
    if not Bot() then return nil, "Sharing is not available on this realm right now." end
    local c = pfUI_cache.creator
    if type(c) ~= "table" or not c.key then
      c = { key = "" }
      for i = 1, 10 do local n = math.random(1, 26) c.key = c.key .. string.sub("abcdefghijklmnopqrstuvwxyz", n, n) end
      pfUI_cache.creator = c
    end
    c.name, c.about, c.sent = name, string.sub(about, 1, 100), nil
    SC.SendCreator(true)
    SC.asked = GetTime()
    return true
  end
  function SC.Creator()
    local f = SC.pro
    if not f then
      f = CreateFrame("Frame", "pfScreenCreator", UIParent)
      SC.pro = f
      f:SetFrameStrata("FULLSCREEN_DIALOG")
      f:SetToplevel(true)
      f:SetWidth(470)
      f:SetHeight(250)
      f:SetPoint("CENTER", UIParent, "CENTER", 0, 80)
      f:EnableMouse(true)
      W.Flat(f, W.C.panel, 1, W.C.titleLine or W.C.accent)
      table.insert(UISpecialFrames, "pfScreenCreator")
      local function Text(size, r, g, b, y, text)
        local t = W.Font(f:CreateFontString(nil, "OVERLAY"), size, r, g, b)
        t:SetPoint("TOPLEFT", f, "TOPLEFT", 20, y)
        t:SetWidth(430)
        t:SetJustifyH("LEFT")
        t:SetText(text)
        return t
      end
      Text(18, 1, .82, .3, -18, "Your creator page")
      Text(12, .92, .93, .95, -48, "Players see this name on every layout you share, from any of your characters.")
      Text(12, 1, .82, .3, -76, "Creator name")
      f.level = W.Font(f:CreateFontString(nil, "OVERLAY"), 12, .92, .93, .95)
      f.level:SetPoint("TOPLEFT", f, "TOPLEFT", 234, -99)
      f.name = W.EditBox(f, 200, "pfScreenCreatorName")
      f.name:SetHeight(26)
      f.name:SetMaxLetters(16)
      f.name:SetPoint("TOPLEFT", f, "TOPLEFT", 20, -92)
      Text(12, 1, .82, .3, -130, "About you")
      f.about = W.EditBox(f, 430, "pfScreenCreatorAbout")
      f.about:SetHeight(26)
      f.about:SetMaxLetters(100)
      f.about:SetPoint("TOPLEFT", f, "TOPLEFT", 20, -146)
      f.bad = Text(12, 1, .4, .4, -180, "")
      f.go = W.Button(f, "Save my page", 190, 28)
      f.go:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -20, 18)
      f.no = W.Button(f, "Cancel", 100, 28)
      f.no:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 20, 18)
      f.no:SetScript("OnClick", function() f:Hide() end)
      local function Go()
        local good, why = SC.SaveCreator(f.name:GetText(), f.about:GetText())
        f.bad:SetText(good and "" or why)
        if good then Status("Saving your creator page...") f.bad:SetText("|cffe6e8ecSaving...|r") end
      end
      f.go:SetScript("OnClick", Go)
      f.name:SetScript("OnEnterPressed", function() f.about:SetFocus() end)
      f.about:SetScript("OnEnterPressed", Go)
      f.name:SetScript("OnTabPressed", function() f.about:SetFocus() end)
      f.about:SetScript("OnTabPressed", function() f.name:SetFocus() end)
      f:Hide()
    end
    local c = type(pfUI_cache.creator) == "table" and pfUI_cache.creator or {}
    f.name:SetText(c.name or SC.Title(UnitName("player")))
    f.about:SetText(c.about or "")
    SC.Load()
    SC.levels = SC.levels or {}
    local n, have, need = SC.Level(c.name or UnitName("player"))
    f.level:SetText("Level " .. n .. " creator, " .. have .. (have == 1 and " star" or " stars") .. (need and (". Level " .. (n + 1) .. " at " .. need .. ".") or "."))
    if not (SC.Open and SC.Open()) then SC.Drop() end
    f.bad:SetText("")
    f:Show()
    return f
  end

  -- the window: what is happening, how many messages and how long, what to do meanwhile, where your own screen is
  function SC.Window()
    local f = SC.win
    if not f then
      f = CreateFrame("Frame", "pfSharedScreen", UIParent)
      SC.win = f
      f:SetFrameStrata("FULLSCREEN_DIALOG")
      f:SetToplevel(true)
      f:SetWidth(450)
      f:SetHeight(270)
      f:SetPoint("CENTER", UIParent, "CENTER", 0, 100)
      f:EnableMouse(true)
      f:SetMovable(true)
      f:SetClampedToScreen(true)
      f:RegisterForDrag("LeftButton")
      f:SetScript("OnDragStart", function() this:StartMoving() end)
      f:SetScript("OnDragStop", function() this:StopMovingOrSizing() end)
      W.Flat(f, W.C.panel, 1, W.C.titleLine or W.C.accent)
      table.insert(UISpecialFrames, "pfSharedScreen")
      local function Text(size, r, g, b, y)
        local t = W.Font(f:CreateFontString(nil, "OVERLAY"), size, r, g, b)
        t:SetPoint("TOPLEFT", f, "TOPLEFT", 20, y)
        t:SetWidth(410)
        t:SetJustifyH("LEFT")
        return t
      end
      f.title = Text(18, 1, .82, .3, -18)
      f.status = Text(12, .92, .93, .95, -46)
      f.bar = CreateFrame("Frame", nil, f)
      f.bar:SetPoint("TOPLEFT", f, "TOPLEFT", 20, -70)
      f.bar:SetWidth(410)
      f.bar:SetHeight(18)
      W.Flat(f.bar, W.C.card, 1, W.C.line)
      f.fill = f.bar:CreateTexture(nil, "ARTWORK")
      f.fill:SetTexture(.25, .75, .4, 1)
      f.fill:SetPoint("TOPLEFT", f.bar, "TOPLEFT", 1, -1)
      f.fill:SetPoint("BOTTOMLEFT", f.bar, "BOTTOMLEFT", 1, 1)
      f.count = Text(12, 1, 1, 1, -96)
      f.time = W.Font(f:CreateFontString(nil, "OVERLAY"), 12, 1, 1, 1)
      f.time:SetPoint("TOPRIGHT", f, "TOPRIGHT", -20, -96)
      f.info = Text(12, .92, .93, .95, -122)
      f.no = W.Button(f, "", 130, 28)
      f.no:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 20, 18)
      f.no:SetScript("OnClick", function() if f.noFn then f.noFn() end end)
      f.go = W.Button(f, "", 190, 28)
      f.go:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -20, 18)
      f.go:SetScript("OnClick", function() f:Hide() if f.goFn then f.goFn() end end)
      f:SetScript("OnHide", function() SC.on, SC.done = nil, nil end)
      f:Hide()
    end
    f:Show()
    SC.PaintWindow()
    return f
  end
  local function Set(t, v) if t.was ~= v then t.was = v t:SetText(v) end end
  function SC.PaintWindow()
    local f = SC.win
    if not f or not f:IsShown() then return end
    local up, down, on, done = SC.up, SC.down, SC.on, SC.done
    local title, info, go, no
    f.goFn, f.noFn = nil, function() f:Hide() end
    if up or down then on, done = nil, nil end
    local mine = L.Store().current
    if up or down then
      title = up and ("Sharing " .. up.title) or ("Getting " .. down.title)
      go, no = "Hide, keep going", "Stop"
      f.noFn = SC.Cancel
      if up then info = "Just keep playing. You can hide this window, it goes on by itself.\nIt waits while you fight, and goes on at your next login if you leave.\n\n"
        .. "Your own layout does not change: it stays on, saved as |cffffd24d" .. mine .. "|r."
      else info = "Just wait a moment. You can hide this window, it tells you when it is here.\n\nNothing changes yet: first you are asked to save your own layout under a name.\n"
        .. "You find it again under |cffffd24dLayouts & Art > Your layouts|r." end
    elseif on then
      title = on.title .. " is on"
      info = "Your own layout is saved as |cffffd24d" .. on.old .. "|r. Nothing is lost.\nSwitch any time: |cffffd24dLayouts & Art > Your layouts|r.\n\n"
        .. "Change anything you like, it is yours now. Made a good one? Share it with everybody: |cffffd24dLayouts & Art > Shared layouts|r."
      go, no = "Keep it", "Back to mine"
      f.noFn = function() f:Hide() L.Go(on.old) end
    elseif done then
      title = done .. " is shared"
      info = "Everybody with UpsiUI can use it now, no update needed.\n\nChanged your layout later? Share it again under the same name, the new one takes its place.\n"
        .. "Take it away again: pick |cffffd24dShared by me|r on the page and right-click it."
      go, no = "See shared layouts", "Close"
      f.goFn = function() SC.want = { sort = "new", find = "", mine = true } if not O:IsShown() then O:Show() end O:Open("sharedscreens") end
    else
      title = "Shared layouts"
      info = "Nothing was changed. Your own layout is saved as |cffffd24d" .. mine .. "|r.\n\nA layout can also go to a friend as a code: foot of the Shared layouts page."
      go, no = "Close", ""
    end
    Set(f.title, title)
    Set(f.info, info)
    Set(f.go.label, go)
    Set(f.no.label, no)
    if no == "" then f.no:Hide() else f.no:Show() end
    local bad = SC.bad and not (up or down)
    Set(f.status, (on or done) and "" or (SC.status or ""))
    if bad then f.status:SetTextColor(1, .5, .45) else f.status:SetTextColor(.92, .93, .95) end
    local got, all, left = SC.Progress()
    if done or on then got, all, left = 1, 1, 0 end
    f.fill:SetWidth(max(1, floor(408 * (all and got / all or 0))))
    if up or down then
      f.bar:Show()
      Set(f.count, all and (got .. " of " .. all .. " messages, " .. (all - got) .. " left") or "Waiting for the first message")
      Set(f.time, not left and "" or (left >= 90 and ("about " .. math.ceil(left / 60) .. " min left") or ("about " .. (left > 10 and math.ceil(left / 5) * 5 or max(1, left)) .. " s left")))
    else
      f.bar:Hide()
      Set(f.count, "")
      Set(f.time, "")
    end
    -- (no bar: the text moves up into its place)
    local y = (up or down) and -122 or (on or done) and -54 or -76
    if f.y ~= y then
      f.y = y
      f.info:ClearAllPoints()
      f.info:SetPoint("TOPLEFT", f, "TOPLEFT", 20, y)
      f:SetHeight((up or down) and 270 or 210)
    end
  end

  -- "Want to add your UI here?"
  function SC.Box(p, link)
    local box = W.Box(p, 62)
    local head = W.Font(box:CreateFontString(nil, "OVERLAY"), 17, 1, .82, .3)
    head:SetPoint("TOPLEFT", box, "TOPLEFT", 14, -12)
    head:SetText("Want to add your UI here?")
    local sub = W.Font(box:CreateFontString(nil, "OVERLAY"), 12, .88, .89, .92)
    sub:SetPoint("TOPLEFT", head, "BOTTOMLEFT", 0, -6)
    sub:SetText("Share your layout: everybody with UpsiUI can use it right away, no update needed.")
    local X = pfUI.xmas
    local go = W.Button(box, "Share my layout", 170, 30)
    if X and X.Button then X.Button(go, 190 / X.FS, "look", 40, 20) end
    go:SetPoint("RIGHT", box, "RIGHT", -12, 0)
    go:SetScript("OnClick", function() GameTooltip:Hide() SC.ShareMine() if link then O:Open("sharedscreens") end end)
    W.Tip(go, "Share my layout", "Places, sizes, looks and cooldown spells, with your character's name. Never your chat, gear, macros or lists.")
    if link then
      local see = W.Button(box, "See shared layouts", 150, 30)
      see:SetPoint("RIGHT", go, "LEFT", -8, 0)
      see:SetScript("OnClick", function() GameTooltip:Hide() O:Open("sharedscreens") end)
      W.Tip(see, "Shared layouts", "Layouts other players made.")
    else
      local my = W.Button(box, "My creator page", 150, 30)
      my:SetPoint("RIGHT", go, "LEFT", -8, 0)
      my:SetScript("OnClick", function() GameTooltip:Hide() SC.Creator() end)
      W.Tip(my, "My creator page", "Your name and a few words about you, on every layout you share.")
    end
    return box
  end

  local function Build(p)
    W.Heading(p, "Shared layouts", { about = "Layouts made by other players. Pick class, spec, role or date, or type a name. Click one to use it: your own is saved first, under a name "
      .. "you pick. It is fitted to your screen. Right-click for more." })
    SC.Box(p)
    local box = W.Box(p, 10)
    local px = pfUI.api.ScreenPixel and pfUI.api.ScreenPixel(box:GetEffectiveScale()) or 1
    if not (px > .01 and px < 10) then px = 1 end
    local function P(v) return floor(v / px + .5) * px end
    local GAP, PER, TOP = P(10), 4, P(82)
    local TW = P((box:GetWidth() - (PER + 1) * GAP) / PER - px / 2)
    local PH = P(TW * 9 / 16)
    local TH = PH + P(54)
    box:SetHeight(TOP + 2 * (TH + GAP))
    SC.box = box
    function SC.Open() return box:IsVisible() end
    -- the filters: one row, equal widths; each menu is made once
    local BW = P((box:GetWidth() - 7 * GAP) / 6 - px / 2)
    local menus = {}
    local function Filter(i, name, about, key, options, now)
      local b = W.Button(box, "", BW, 24)
      b:SetPoint("TOPLEFT", box, "TOPLEFT", GAP + (i - 1) * (BW + GAP), -GAP)
      b:SetScript("OnClick", function()
        GameTooltip:Hide()
        local which = key .. (key == "spec" and (SC.want.class or "") or "")
        local m = menus[which]
        if m and m:IsShown() then m:Hide() return end
        if not m then
          m = W.Menu(b, options(), max(130, BW), function(k)
            local w = SC.want
            if key == "class" then w.mine, w.class, w.spec = k == "MINE" or nil, CLASS[k] and k or nil, nil
            elseif key == "spec" then w.spec = k ~= 0 and k or nil
            elseif key == "role" then w.role = SC.ROLES[k] and k or nil
            elseif key == "days" then w.days = k ~= 0 and k or nil
            else w.sort = k end
            SC.Filter()
          end)
          m:SetFrameStrata("FULLSCREEN_DIALOG")
          menus[which] = m
        end
        m:Show()
      end)
      W.Tip(b, name, about)
      b.now = now
      return b
    end
    local filters = {
      Filter(1, "Class", "Layouts of one class, of every class, or your own.", "class", function()
        local o = { { key = "ALL", label = "Every class" }, { key = "MINE", label = "Shared by me" } }
        for _, c in ipairs(SC.CLASSES) do table.insert(o, { key = c, label = CLASS[c] }) end
        return o
      end, function(w) return w.mine and "Shared by me" or CLASS[w.class or ""] or "Every class" end),
      Filter(2, "Spec", "Pick a class first.", "spec", function()
        local o = { { key = 0, label = "Every spec" } }
        for i, spec in ipairs(RL.SPECS[SC.want.class or ""] or {}) do table.insert(o, { key = i, label = spec.name }) end
        return o
      end, function(w) return SpecName(w.class, w.spec) or "Every spec" end),
      Filter(3, "Role", "What it is made for.", "role", function()
        return { { key = "ALL", label = "Every role" }, { key = "t", label = "Tank" }, { key = "h", label = "Healer" }, { key = "m", label = "Melee" }, { key = "r", label = "Ranged" } }
      end, function(w) return SC.ROLES[w.role or ""] or "Every role" end),
      Filter(4, "When", "When it was shared.", "days", function()
        return { { key = 0, label = "Any time" }, { key = 1, label = "Since yesterday" }, { key = 7, label = "Last 7 days" }, { key = 30, label = "Last 30 days" } }
      end, function(w) return w.days == 1 and "Since yesterday" or w.days and ("Last " .. w.days .. " days") or "Any time" end),
      Filter(5, "Order", "Which come first.", "sort", function()
        return { { key = "new", label = "Newest first" }, { key = "stars", label = "Best stars first" }, { key = "used", label = "Most used first" }, { key = "name", label = "By name" }, { key = "author", label = "By creator" } }
      end, function(w) return w.sort == "stars" and "Best stars first" or w.sort == "used" and "Most used first" or w.sort == "name" and "By name" or w.sort == "author" and "By creator" or "Newest first" end),
    }
    local search = W.EditBox(box, BW)
    search:SetHeight(24)
    search:SetPoint("TOPLEFT", box, "TOPLEFT", GAP + 5 * (BW + GAP), -GAP)
    search:SetPoint("TOPRIGHT", box, "TOPRIGHT", -GAP, -GAP)
    local hint = W.Font(search:CreateFontString(nil, "OVERLAY"), 12, .6, .62, .66)
    hint:SetPoint("LEFT", search, "LEFT", 7, 0)
    hint:SetText("Name or creator")
    search:SetScript("OnTextChanged", function()
      local t = this:GetText() or ""
      if t == "" then hint:Show() else hint:Hide() end
      if t ~= SC.want.find then SC.want.find = t SC.Filter() end
    end)
    SC.search = search
    local status = W.Font(box:CreateFontString(nil, "OVERLAY"), 12, .88, .89, .92)
    status:SetPoint("LEFT", box, "TOPLEFT", GAP + 2, -GAP - 44)
    status:SetWidth(box:GetWidth() - 2 * GAP - 310)
    status:SetJustifyH("LEFT")
    local nextb = W.Button(box, "Next", 60, 24)
    nextb:SetPoint("TOPRIGHT", box, "TOPRIGHT", -GAP, -GAP - 32)
    nextb:SetScript("OnClick", function() if SC.page < SC.pages then SC.Turn(SC.page + 1) end end)
    local num = W.Font(box:CreateFontString(nil, "OVERLAY"), 12, .88, .89, .92)
    num:SetPoint("CENTER", nextb, "LEFT", -30, 0)
    local prev = W.Button(box, "Back", 60, 24)
    prev:SetPoint("TOPRIGHT", nextb, "TOPLEFT", -60, 0)
    prev:SetScript("OnClick", function() if SC.page > 1 then SC.Turn(SC.page - 1) end end)
    local all = W.Button(box, "All creators", 100, 24)
    all:SetPoint("TOPRIGHT", box, "TOPRIGHT", -GAP - 190, -GAP - 32)
    all:SetScript("OnClick", function() GameTooltip:Hide() SC.want.by = nil SC.Filter() end)
    all:Hide()
    function SC.PaintStatus()
      local n = table.getn(SC.hits or {})
      local t = SC.status or ""
      local by = SC.want.by
      if t == "" and by and SC.all then
        -- this creator: how many, how often used, the stars, and what they say about themselves
        local screens, uses, stars, votes = 0, 0, 0, 0
        for _, it in ipairs(SC.all) do
          if it.by == by then screens, uses, stars, votes = screens + 1, uses + it.uses, stars + it.stars * it.votes, votes + it.votes end
        end
        local level, have, need = SC.Level(by)
        t = "|cffffd24d" .. by .. "|r, level " .. level .. " creator" .. (need and (" (" .. (need - have) .. " more stars to level " .. (level + 1) .. ")") or "") .. "   " .. screens .. (screens == 1 and " layout" or " layouts") .. ", used " .. uses .. " times"
          .. (votes > 0 and (", " .. string.format("%.1f", stars / votes / 10) .. " of 5 stars") or "")
          .. (SC.about and SC.about.by == by and SC.about.text ~= "" and ("\n" .. SC.about.text) or "")
      elseif t == "" then
        t = n == 1 and "1 layout" or (n .. " layouts")
        if n == 0 then t = SC.all and SC.all[1] and "None like that. Pick something wider." or "None yet. Yours could be the first." end
      end
      Set(status, t)
      if by then all:Show() else all:Hide() end
      if SC.bad then status:SetTextColor(1, .5, .45) else status:SetTextColor(.88, .89, .92) end
    end
    function SC.More(it)
      SC.want = { sort = SC.want.sort, find = "", by = it.by }
      SC.about = nil
      if it.creator then Send("who^" .. it.id) end
      search:SetText("")
      SC.Status("")
      SC.Filter()
    end
    local tiles = {}
    SC.tiles = tiles
    local function Tile(i)
      if tiles[i] then return tiles[i] end
      local t = CreateFrame("Button", nil, box)
      tiles[i] = t
      t:SetWidth(TW)
      t:SetHeight(TH)
      t:SetPoint("TOPLEFT", box, "TOPLEFT", GAP + math.mod(i - 1, PER) * (TW + GAP), -TOP - floor((i - 1) / PER) * (TH + GAP))
      W.Flat(t, W.C.card, 1, W.C.line)
      W.Hover(t, .08)
      t.shot = CreateFrame("Frame", nil, t)
      t.shot:SetPoint("TOPLEFT", t, "TOPLEFT", px, -px)
      t.shot:SetWidth(TW - 2 * px)
      t.shot:SetHeight(PH - px)
      t.name = W.Font(t:CreateFontString(nil, "OVERLAY"), 13, 1, 1, 1)
      t.name:SetPoint("TOPLEFT", t, "TOPLEFT", 8, -PH - 5)
      t.by = W.Font(t:CreateFontString(nil, "OVERLAY"), 11, .8, .81, .85)
      t.by:SetPoint("TOPLEFT", t.name, "BOTTOMLEFT", 0, -3)
      -- (the creator's name is a button of its own)
      t.who = CreateFrame("Button", nil, t)
      t.who:SetPoint("TOPLEFT", t.by, "TOPLEFT", -2, 2)
      t.who:SetPoint("BOTTOMRIGHT", t.by, "BOTTOMRIGHT", 2, -2)
      t.who:SetScript("OnClick", function() GameTooltip:Hide() SC.More(this:GetParent().it) end)
      W.Tip(t.who, "This creator", "All layouts by this creator, and who they are.")
      t.rate = W.Font(t:CreateFontString(nil, "OVERLAY"), 12, 1, .82, .3)
      t.rate:SetPoint("TOPRIGHT", t, "TOPRIGHT", -8, -PH - 5)
      t.star = t:CreateTexture(nil, "OVERLAY")
      t.star:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcons")
      t.star:SetTexCoord(0, .25, 0, .25)
      t.star:SetWidth(12)
      t.star:SetHeight(12)
      t.star:SetPoint("RIGHT", t.rate, "LEFT", -3, 0)
      t.what = W.Font(t:CreateFontString(nil, "OVERLAY"), 11, .8, .81, .85)
      t.what:SetPoint("TOPLEFT", t.by, "BOTTOMLEFT", 0, -3)
      t.uses = W.Font(t:CreateFontString(nil, "OVERLAY"), 11, .8, .81, .85)
      t.uses:SetPoint("BOTTOMRIGHT", t, "BOTTOMRIGHT", -8, 6)
      t:RegisterForClicks("LeftButtonUp", "RightButtonUp")
      t:SetScript("OnClick", function()
        GameTooltip:Hide()
        local it = this.it
        if arg1 ~= "RightButton" then SC.Get(it.id, SC.Use, it.title) return end
        -- (two menus for all tiles, made once)
        SC.it = it
        local which = it.mine and "mine" or "other"
        local m = menus[which]
        if not m then
          local o = { { key = "use", label = "Use it" }, { key = "code", label = "Copy as a code" }, { key = "more", label = "This creator's page" } }
          if not it.mine then
            table.insert(o, { label = "Your stars", group = true })
            for k = 5, 1, -1 do table.insert(o, { key = k, label = k .. (k == 1 and " star" or " stars") }) end
          end
          if it.mine then table.insert(o, { key = "del", label = "|cffff5555Remove it|r" }) else table.insert(o, { key = "bad", label = "Report it" }) end
          m = W.Menu(this, o, 150, function(k)
            local it = SC.it
            if k == "use" then SC.Get(it.id, SC.Use, it.title)
            elseif k == "code" then SC.Get(it.id, function(_, text) SC.ShowCode(text) end, it.title)
            elseif k == "more" then
              SC.More(it)
            elseif type(k) == "number" then Send("star^" .. it.id .. "^" .. k) Status("Sending your stars...")
            elseif k == "del" then
              CreateQuestionDialog("Remove '" .. it.title .. "' from the shared layouts? Players who use it already keep it.", function() Send("del^" .. it.id) end)
            elseif k == "bad" then
              CreateQuestionDialog("Report '" .. it.title .. "' (a rude name, or it does not work)?", function() Send("bad^" .. it.id) end)
            end
          end)
          m:SetFrameStrata("FULLSCREEN_DIALOG")
          menus[which] = m
        end
        m:ClearAllPoints()
        m:SetPoint("TOPLEFT", this, "BOTTOMLEFT", 0, -2)
        m:Show()
      end)
      local enter, leave = t:GetScript("OnEnter"), t:GetScript("OnLeave")
      t:SetScript("OnEnter", function()
        if enter then enter() end
        local it = this.it
        if not it then return end
        local shot, info = SC.Picture(it.id)
        local _, _, sw, sh = string.find(shot or "", "^(%d+)x(%d+)")
        GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
        local c = RAID_CLASS_COLORS and RAID_CLASS_COLORS[it.class] or { r = 1, g = 1, b = 1 }
        GameTooltip:AddLine(it.title, c.r, c.g, c.b)
        GameTooltip:AddLine("by " .. it.by .. ", level " .. SC.Level(it.by) .. " creator", .9, .9, .92)
        for _, line in ipairs(SC.InfoLines(info, tonumber(sw), tonumber(sh))) do GameTooltip:AddLine(line, .9, .9, .92, 1) end
        GameTooltip:AddLine("Click: use it, your own is saved first.", .6, .9, .6)
        GameTooltip:AddLine("Right-click: stars, creator, code, report.", .6, .9, .6)
        GameTooltip:Show()
      end)
      t:SetScript("OnLeave", function() if leave then leave() end GameTooltip:Hide() end)
      return t
    end
    function SC.Paint()
      SC.PaintStatus()
      for _, b in ipairs(filters) do Set(b.label, b.now(SC.want)) end
      local w = SC.want
      if w.class and not w.mine then filters[2]:Enable() filters[2]:SetAlpha(1) else filters[2]:Disable() filters[2]:SetAlpha(.45) end
      local today = floor(time() / 86400)
      num:SetText(SC.page .. " / " .. SC.pages)
      if SC.pages > 1 then num:Show() prev:Show() nextb:Show() else num:Hide() prev:Hide() nextb:Hide() end
      for i, it in ipairs(SC.list) do
        local t = Tile(i)
        local pc = SC.Picture(it.id) or false
        t.name:SetText(it.title)
        local c = RAID_CLASS_COLORS and RAID_CLASS_COLORS[it.class]
        if c then t.name:SetTextColor(c.r, c.g, c.b) end
        local ago = today - it.day
        if it.votes > 0 then
          t.rate:SetText(string.format("%.1f", it.stars / 10) .. " |cffa8abb3(" .. it.votes .. ")|r")
          t.star:Show()
        else t.rate:SetText("") t.star:Hide() end
        t.by:SetText("by |cffffd24d" .. it.by .. "|r, " .. (ago <= 0 and "today" or ago == 1 and "yesterday" or ago < 60 and (ago .. " days ago") or (floor(ago / 30) .. " months ago")))
        t.what:SetText((SpecName(it.class, it.spec) or CLASS[it.class]) .. ", " .. string.lower(SC.ROLES[it.role]))
        t.uses:SetText(it.uses > 0 and (it.uses .. (it.uses == 1 and " uses it" or " use it")) or "")
        if t.it ~= it or t.pc ~= pc then RL.Paint(t.shot, pc and RL.Shot(pc) or { W = 1920, H = 1080, boxes = {} }, TW - 2 * px, PH - px) end
        t.it, t.pc = it, pc
        t:Show()
      end
      for i = table.getn(SC.list) + 1, table.getn(tiles) do tiles[i]:Hide() end
    end
    local function Look()
      -- (what is here shows at once; what is new is asked for at most once a minute)
      SC.Filter(SC.page)
      if not SC.asked or GetTime() - SC.asked > 60 then SC.Ask() end
    end
    box:SetScript("OnShow", Look)
    box:SetScript("OnHide", function() for _, m in pairs(menus) do m:Hide() end SC.Drop() end)
    if not SC.want.class and not SC.want.mine then SC.want.class = MyClass() end
    if box:IsVisible() then Look() end

    W.Card(p, "With a friend, by code", { tip = "The same layout as text, for Discord or the forum. Works on every realm." })
    local eb = W.Edit(p, "Layout code", "Paste a code here, or copy yours from here.", function() return SC.code or "" end, function(v) SC.code = v end)
    function SC.ShowCode(text)
      SC.code = SC.Code(text)
      eb:SetText(SC.code)
      local LC = pfUI.api.libclient
      if LC and LC.Copy and LC.Copy(SC.code) then Status("The code is copied: paste it anywhere with Ctrl+V.")
      else
        eb:SetFocus()
        eb:HighlightText()
        Status("The code stands in the box below: Ctrl+C copies it.")
      end
    end
    W.Buttons(p, {
      { "Use this code", function()
        local s, why = SC.FromCode(eb:GetText())
        if s then SC.Use(s) else Status(string.upper(string.sub(why, 1, 1)) .. string.sub(why, 2) .. ".", true) end
      end, 140, "Checks it, saves your own layout first and puts it on.", role = "go" },
      { "My layout as a code", function()
        local text, why = SC.Build(L.Store().current)
        if text then SC.ShowCode(text) else Status(why .. ".", true) end
      end, 160, "Your layout as it is now, as text to send." } })
  end
  O:AddPage("UI layouts", "sharedscreens", "Shared layouts", Build)
end)
