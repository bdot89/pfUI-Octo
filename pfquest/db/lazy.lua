if pfQuestOctoSkip then return end -- pfUI Octo: the standalone pfQuest is loaded
-- pfUI Octo (29 Nov 2026, user: the game sat at 204 MB of Lua out of the 1.12 client's ~256 MB, and anything more -
-- an Inspect window, a switch - crashed it with "not enough memory"; pfQuest's database was most of it):
-- pfQuest's items, units, objects and refloot tables (about 76 MB as tables) are kept as one short text per record
-- (lazy-items.lua ... lazy-refloot.lua, about 9 MB, made by tools\pfquest-lazy\build.lua with the Turtle data already
-- merged). pfDB[kind]["data"] is a stand-in: reading pfDB.units.data[id] makes that one record into a table then.
-- pfQuest only ever reads these by id, never walks through them, so its code is unchanged.
-- Made records are kept in a weak list: reused while something holds them, let go by the next clean-up otherwise,
-- so a long session does not slowly build the whole database back up.
pfQuestOctoRaw = { items = {}, units = {}, objects = {}, refloot = {} }
pfDB.octoLazy = true
pfQuestOctoLazy = { made = 0, failed = 0 }

local loadstring, setmetatable = loadstring, setmetatable
for kind, raw in pairs(pfQuestOctoRaw) do
  local r = raw
  local cache = setmetatable({}, { __mode = "v" })
  pfDB[kind] = pfDB[kind] or {}
  pfDB[kind]["data"] = setmetatable({}, {
    __index = function(_, id)
      local v = cache[id]
      if v then return v end
      local text = r[id]
      if not text then return nil end
      local fn = loadstring("return " .. text)
      v = fn and fn()
      if type(v) ~= "table" then pfQuestOctoLazy.failed = pfQuestOctoLazy.failed + 1 return nil end
      pfQuestOctoLazy.made = pfQuestOctoLazy.made + 1
      cache[id] = v
      return v
    end,
    -- nothing writes records at play time; a write still works (kept as it is, for good)
    __newindex = function(t, id, v) rawset(t, id, v) end,
  })
end
