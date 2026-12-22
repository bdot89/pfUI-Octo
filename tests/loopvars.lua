-- (22 Dec 2026) Two things the game's Lua 5.0 does and the test host (LuaJIT) does not, found by reading the source:
--  1. a for loop counts on with its own first variable: writing to it moves the loop. "for k = from, tick do
--     k = mod(k, 128)" never ended and froze the login. The same goes for pairs / ipairs / next (gfind is safe: it
--     never looks at what it gave last).
--  2. (kind "closure", to read through by hand) functions made inside a loop share its variables.
-- Run by tests\run.lua; alone: LuaHost.exe tests\loopvars.lua
local M = {}

local function Lex(s)
  local t, i, l, n = {}, 1, 1, string.len(s)
  local function Lines(x) local _, c = string.gsub(x, "\n", "") l = l + c end
  while i <= n do
    local c = string.sub(s, i, i)
    local two = string.sub(s, i, i + 1)
    if string.find(c, "%s") then
      local _, e = string.find(s, "^%s+", i)
      Lines(string.sub(s, i, e))
      i = e + 1
    elseif string.sub(s, i, i + 3) == "--[[" or two == "[[" then
      local _, e = string.find(s, "]]", i, true)
      e = e or n
      if two == "[[" then table.insert(t, { "''", l }) end
      Lines(string.sub(s, i, e))
      i = e + 1
    elseif two == "--" then
      i = string.find(s, "\n", i, true) or n + 1
    elseif c == '"' or c == "'" then
      i = i + 1
      while i <= n and string.sub(s, i, i) ~= c do
        if string.sub(s, i, i) == "\\" then i = i + 1 end
        if string.sub(s, i, i) == "\n" then l = l + 1 end
        i = i + 1
      end
      i = i + 1
      table.insert(t, { "''", l })
    else
      local _, e = string.find(s, "^[%a_][%w_]*", i)
      if not e then _, e = string.find(s, "^%d[%w%.]*", i) end
      if not e then _, e = string.find(s, "^[=~<>]=", i) end
      if not e then _, e = string.find(s, "^%.%.+", i) end
      e = e or i
      table.insert(t, { string.sub(s, i, e), l })
      i = e + 1
    end
  end
  return t
end

local STOP = { ["do"] = 1, ["then"] = 1, ["else"] = 1, ["end"] = 1, ["function"] = 1, ["return"] = 1, ["local"] = 1 }
-- is token i inside { } or ( )? (then "x = 1" is a key, not a write)
local function Inside(t, i)
  local d = 0
  for q = i - 1, 1, -1 do
    local x = t[q][1]
    if x == "}" or x == ")" then d = d + 1
    elseif x == "{" or x == "(" then
      if d == 0 then return true end
      d = d - 1
    elseif d == 0 and STOP[x] then return false end
  end
end

-- fn(line, variable, kind) for every find; kind = "write" or "closure"
function M.Scan(src, fn)
  local t, st, loops = Lex(src), {}, 0
  local i, n = 1, table.getn(t)
  local function W(k) return t[k] and t[k][1] or "" end
  local function Name(k) return string.find(W(k), "^[%a_]") end
  while i <= n do
    local w, prev, top = W(i), W(i - 1), st[table.getn(st)]
    if prev == "." or prev == ":" then
      -- (a field)
    elseif w == "for" then
      loops = loops + 1
      local b = { wait = true, loc = {}, vars = {}, first = W(i + 1) }
      local j = i + 1
      b.vars[W(j)] = true
      while W(j + 1) == "," do j = j + 2 b.vars[W(j)] = true end
      b.counts = W(j + 1) == "=" or W(j + 2) == "pairs" or W(j + 2) == "ipairs" or W(j + 2) == "next"
      table.insert(st, b)
      i = j + 1
    elseif w == "while" then table.insert(st, { wait = true, loc = {} })
    elseif w == "do" then
      if top and top.wait then top.wait = nil else table.insert(st, { loc = {} }) end
    elseif w == "function" then
      local b, j = { fn = true, loc = {} }, i + 1
      while W(j) ~= "(" do j = j + 1 end
      j = j + 1
      while W(j) ~= ")" do b.loc[W(j)] = true j = j + 1 end
      table.insert(st, b)
      i = j
    elseif w == "if" or w == "repeat" then table.insert(st, { loc = {} })
    elseif w == "else" or w == "elseif" then if top then top.loc = {} end
    elseif w == "end" or w == "until" then table.remove(st)
    elseif w == "local" then
      local j = i + 1
      if W(j) == "function" then
        if top then top.loc[W(j + 1)] = true end
      else
        if top then top.loc[W(j)] = true end
        while W(j + 1) == "," do j = j + 2 if top then top.loc[W(j)] = true end end
        i = j
      end
    elseif Name(i) then
      local j = i
      while W(j + 1) == "," and Name(j + 2) do j = j + 2 end
      local write = W(j + 1) == "=" and not Inside(t, i)
      local crossed
      for q = table.getn(st), 1, -1 do
        local b = st[q]
        if b.loc[w] then break end
        if b.fn then crossed = true end
        if b.vars and b.vars[w] and not b.wait then
          if write and b.counts and b.first == w then fn(t[i][2], w, "write") end
          if crossed and W(i + 1) ~= "=" then fn(t[i][2], w, "closure") end
          break
        end
      end
    end
    i = i + 1
  end
  return loops
end

function M.File(path, fn)
  local h = io.open(path, "rb")
  if not h then return 0 end
  local s = h:read("*a")
  h:close()
  return M.Scan(s, fn)
end
return M
