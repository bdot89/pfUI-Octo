-- pfUI Octo: reads one pfQuest database file (pfDB["kind"]["key"]={[id]=record,...}) record by record. LuaJIT (the
-- build's Lua) refuses the whole file at once (more than 65536 constants in one chunk), so the top-level entries are
-- found by scanning the text (braces and strings) and each is loaded on its own.
-- ReadTable(path) -> kind, key, { [id] = record table or string }
local M = {}

local function ReadFile(path)
  local f = assert(io.open(path, "rb"))
  local s = f:read("*a")
  f:close()
  return s
end

-- the entries between the outer { and }: a list of "[id]=value" texts
local function Entries(s, open)
  local out = {}
  local depth, i, n = 0, open, string.len(s)
  local start
  while i <= n do
    local c = string.sub(s, i, i)
    if c == '"' or c == "'" then
      -- skip a quoted string (with \ escapes)
      local j = i + 1
      while j <= n do
        local d = string.sub(s, j, j)
        if d == "\\" then j = j + 2
        elseif d == c then break
        else j = j + 1 end
      end
      i = j + 1
    elseif c == "-" and string.sub(s, i + 1, i + 1) == "-" then
      -- a comment: to the end of the line (it may hold quotes or braces)
      local j = string.find(s, "\n", i + 2, true)
      i = (j or n) + 1
    elseif c == "{" then
      depth = depth + 1
      if depth == 1 then start = i + 1 end
      i = i + 1
    elseif c == "}" then
      if depth == 1 then
        local piece = string.sub(s, start, i - 1)
        if string.find(piece, "%S") then table.insert(out, piece) end
        return out, i
      end
      depth = depth - 1
      i = i + 1
    elseif c == "," and depth == 1 then
      local piece = string.sub(s, start, i - 1)
      if string.find(piece, "%S") then table.insert(out, piece) end
      start = i + 1
      i = i + 1
    else
      i = i + 1
    end
  end
  error("no closing brace")
end

-- every pfDB["kind"]["key"]={...} assignment in the file
function M.ReadFile(path)
  local s = ReadFile(path)
  local found = {}
  local pos = 1
  while true do
    local a, b, kind, key = string.find(s, 'pfDB%["([^"]+)"%]%["([^"]+)"%]%s*=%s*{', pos)
    if not a then break end
    local list, close = Entries(s, b)
    local t = {}
    local CHUNK = 2000
    for i = 1, table.getn(list), CHUNK do
      local part = {}
      for j = i, math.min(i + CHUNK - 1, table.getn(list)) do table.insert(part, list[j]) end
      local fn = assert(loadstring("return {" .. table.concat(part, ",") .. "}"))
      for k, v in pairs(fn()) do t[k] = v end
    end
    table.insert(found, { kind = kind, key = key, data = t, count = table.getn(list) })
    pos = close + 1
  end
  return found
end

return M
