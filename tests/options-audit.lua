-- PFUI_AUDIT_OPTIONS=<file>: every Octo options page built again, each check /
-- slider / dropdown written down with its page, card and the setting it
-- changes (found by flipping it and seeing which pfUI_config key moved).
-- Lines with the same setting on more than one row are the doubles.
local out = os.getenv("PFUI_AUDIT_OPTIONS")
local OO = pfUI.octoui and pfUI.octoui.Options
local W = pfUI.octoui and pfUI.octoui.W
if not out or not OO or not W then return end

local function Flat(t, pre, acc, seen)
  seen = seen or {}
  if seen[t] then return acc end
  seen[t] = true
  for k, v in pairs(t) do
    local path = pre .. "." .. tostring(k)
    if type(v) == "table" then Flat(v, path, acc, seen) else acc[path] = tostring(v) end
  end
  return acc
end
local function Diff()
  return Flat(pfUI_config or {}, "C", {})
end

local rows, curPage, curCard = {}, "?", "-"
local function Record(kind, label, keyName)
  table.insert(rows, { curPage, curCard, kind, label or "?", keyName or "" })
end
local function Moved(fn)
  local before = Diff()
  local good = pcall(fn)
  local after = Diff()
  local keys = {}
  for k, v in pairs(after) do if before[k] ~= v then table.insert(keys, k) end end
  for k in pairs(before) do if after[k] == nil then table.insert(keys, k) end end
  table.sort(keys)
  return good and table.concat(keys, ",") or "ERR"
end

local oColor = W.Color
local oCard, oCheck, oSlider, oDrop = W.Card, W.Check, W.Slider, W.Dropdown
W.Color = function(p, label, desc, get, set, a, b, c)
  local key = ""
  if get and set then
    local r, g, bb, al
    pcall(function() r, g, bb, al = get() end)
    key = Moved(function() set(.123, .456, .789, .5) end)
    pcall(function() set(r or 0, g or 0, bb or 0, al) end)
  end
  Record("colour", label, key)
  return oColor(p, label, desc, get, set, a, b, c)
end
W.Card = function(p, title, o)
  curCard = tostring(title)
  return oCard(p, title, o)
end
W.Sub = W.Card
W.Check = function(p, label, desc, get, set, full)
  local key = ""
  if get and set then
    local was
    pcall(function() was = get() end)
    key = Moved(function() set(not was) end)
    pcall(function() set(was) end)
  end
  Record("check", label, key)
  return oCheck(p, label, desc, get, set, full)
end
W.Slider = function(p, label, desc, min, max, step, get, set, fmt)
  local key = ""
  if get and set then
    local was
    pcall(function() was = get() end)
    key = Moved(function() set(was == min and max or min) end)
    pcall(function() set(was) end)
  end
  Record("slider", label, key)
  return oSlider(p, label, desc, min, max, step, get, set, fmt)
end
W.Dropdown = function(p, label, desc, options, get, set, a, b, c)
  local key = ""
  if get and set and type(options) == "table" then
    local was
    pcall(function() was = get() end)
    local pick
    for _, o in pairs(options) do
      local v = type(o) == "table" and o[1] or o
      if v ~= was and pick == nil then pick = v end
    end
    if pick ~= nil then
      key = Moved(function() set(pick) end)
      pcall(function() set(was) end)
    end
  end
  Record("drop", label, key)
  return oDrop(p, label, desc, options, get, set, a, b, c)
end

-- quiet: setters print chat lines
local add = DEFAULT_CHAT_FRAME.AddMessage
DEFAULT_CHAT_FRAME.AddMessage = function() end
OO.pages = {}
local keys = {}
for k in pairs(OO.BUILD) do table.insert(keys, k) end
table.sort(keys)
local fails = 0
for _, k in ipairs(keys) do
  curPage, curCard = k, "-"
  local good, e = pcall(function() OO:Page(k) end)
  if not good then fails = fails + 1; table.insert(rows, { k, "-", "FAIL", tostring(e), "" }) end
end
DEFAULT_CHAT_FRAME.AddMessage = add
W.Card, W.Sub, W.Check, W.Slider, W.Dropdown, W.Color = oCard, oCard, oCheck, oSlider, oDrop, oColor

-- (22 Dec 2026, user: "make sure all settings are never duplicated") pfUI's own old pages too, those with a tab: what
-- each CreateConfig line changes is the table it is given + its key
do
  local paths = {}
  local function Walk(t, pre)
    if paths[t] then return end
    paths[t] = pre
    for k, v in pairs(t) do if type(v) == "table" then Walk(v, pre .. "." .. tostring(k)) end end
  end
  Walk(pfUI_config, "C")
  -- (CreateConfig is a local of gui.lua: reached through the functions that use it)
  local function Up(fn, name)
    for i = 1, 60 do
      local n, v = debug.getupvalue(fn, i)
      if not n then return end
      if n == name then return v, i end
    end
  end
  local real = pfUI.gui.CreateConfig
  local where, head = "?", "-"
  local Spy = function(fn, caption, category, key, widget, a, b, c, d, e)
    if widget == "header" then head = tostring(caption)
    elseif caption and category and key and widget ~= "button" then
      table.insert(rows, { where, head, "old " .. (widget or "text"), caption, (paths[category] or "?") .. "." .. tostring(key) })
    end
    return real(fn, caption, category, key, widget, a, b, c, d, e)
  end
  for _, grp in ipairs(OO.groups or {}) do
    for _, b in ipairs(grp.buttons or {}) do
      if b.key and string.sub(b.key, 1, 2) ~= "o:" then
        where, head = grp.name .. " > " .. tostring(b.text and b.text:GetText()) .. " (old)", "-"
        local n = table.getn(rows)
        -- (the page fills in the first time it shows: asked to fill in once more)
        local L = OO.legacy[b.key] or {}
        local btn = L.page or L.cat
        if type(btn) == "string" then btn = pfUI.gui.frames[btn] end
        local page = btn and btn.area and btn.area.scroll and btn.area.scroll.content
        local good, e = pcall(function()
          page.setup = nil
          local keep = _G.this
          _G.this = page
          local fill = Up(page:GetScript("OnShow"), "func")
          local _, i = Up(fill, "CreateConfig")
          debug.setupvalue(fill, i, Spy)
          local done, why = pcall(fill)
          debug.setupvalue(fill, i, real)
          if not done then error(why) end
          _G.this = keep
        end)
        print("old page " .. where .. " " .. b.key .. ": " .. (table.getn(rows) - n) .. " settings " .. (good and "" or tostring(e)))
      end
    end
  end
end

-- page -> section
local sect = {}
for _, sec in ipairs(OO.octo or {}) do
  for _, pg in ipairs(sec[2] or {}) do sect[pg[1]] = sec[1] .. " > " .. pg[2] end
end
local h = io.open(out, "w")
for _, r in ipairs(rows) do
  h:write(table.concat({ sect[r[1]] or r[1], r[2], r[3], r[4], r[5] }, "\t"), "\n")
end
h:close()
print("options audit: " .. table.getn(rows) .. " rows, " .. fails .. " pages failed -> " .. out)
