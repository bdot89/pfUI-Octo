-- pfUI Octo: the PatternNeedle prefilter in cmatch / the meters' cfind (4 Dec 2026, "superoptimize") must never change
-- a result. Every game text template in tests\globalstrings.lua against lines made from every template (and a few
-- odd ones): the matcher with the prefilter and a copy without it must give exactly the same answers.
local ok = octo_ok

local Needle = pfUI.api.PatternNeedle
ok(Needle("%s begins to cast %s.") == " begins to cast ", "needle: the longest fixed piece")
ok(Needle("Your %s hits %s for %d.") == " hits ", "needle: placeholders, '.' and spaces")
ok(Needle("%s %s") == false, "needle: none when no piece of 3+ characters")
ok(Needle("%2$s's %1$s fades.") == " fades", "needle: numbered placeholders left out")

-- the old cmatch, word for word, without the prefilter
local GetCaptures, Sanitize = pfUI.api.GetCaptures, pfUI.api.SanitizePattern
local function OldMatch(str, pat)
  local a, b, c, d, e = GetCaptures(pat)
  local _, _, va, vb, vc, vd, ve = string.find(str, Sanitize(pat))
  local ra = e == 1 and ve or d == 1 and vd or c == 1 and vc or b == 1 and vb or va
  local rb = e == 2 and ve or d == 2 and vd or c == 2 and vc or a == 2 and va or vb
  local rc = e == 3 and ve or d == 3 and vd or a == 3 and va or b == 3 and vb or vc
  local rd = e == 4 and ve or a == 4 and va or c == 4 and vc or b == 4 and vb or vd
  local re = a == 5 and va or d == 5 and vd or c == 5 and vc or b == 5 and vb or ve
  return ra, rb, rc, rd, re
end

-- every global string with a placeholder is a template; lines are made from each with sample words
local templates = {}
local f = io.open(octo_dir .. "/tests/globalstrings.lua", "rb")
local src = f:read("*a")
f:close()
for name in string.gfind(src, "\n([A-Z_][A-Z0-9_]*) = \"") do
  local v = rawget(_G, name)
  if type(v) == "string" and string.find(v, "%%") then table.insert(templates, v) end
end
ok(table.getn(templates) > 100, "needle: templates read (" .. table.getn(templates) .. ")")

local WORDS = { "Defias Thug", "Fireball", "Lobo", "Shadow Bolt", "Ragnaros" }
local lines = { "", "You hit Defias Thug for 45.", "Lobo's Sinister Strike hits Defias Thug for 140.",
  "Defias Thug suffers 30 Fire damage from your Immolate.", "100% done", "Your Fireball hits Ragnaros for 312! (crit)" }
for _, t in ipairs(templates) do
  local w = 0
  local line = string.gsub(t, "%%(%d?)%$?([sd])", function(_, kind)
    w = w + 1
    if kind == "d" then return tostring(10 * w + 3) end
    return WORDS[math.mod(w - 1, table.getn(WORDS)) + 1]
  end)
  table.insert(lines, line)
end

local same, tried, hits = true, 0, 0
local cmatch = pfUI.api.cmatch
for _, pat in ipairs(templates) do
  for _, line in ipairs(lines) do
    tried = tried + 1
    local n1, n2, n3, n4, n5 = cmatch(line, pat)
    local o1, o2, o3, o4, o5 = OldMatch(line, pat)
    if o1 then hits = hits + 1 end
    if n1 ~= o1 or n2 ~= o2 or n3 ~= o3 or n4 ~= o4 or n5 ~= o5 then
      same = false
      print("needle mismatch: [" .. pat .. "] on [" .. line .. "]: " .. tostring(n1) .. " vs " .. tostring(o1))
      break
    end
  end
  if not same then break end
end
ok(same and hits >= table.getn(templates), "needle: cmatch answers exactly as before (" .. tried .. " pairs, " .. hits .. " matches)")

-- the meters' cfind, against its own pattern without the prefilter
local M = pfUI.meters
if M and M.cfind then
  local msame = true
  for _, pat in ipairs(templates) do
    for _, line in ipairs(lines) do
      local a1 = M.cfind(line, pat)
      local needle = Needle(pat)
      if needle and not string.find(line, needle, 1, true) and a1 then msame = false end
      if not a1 and needle and string.find(line, needle, 1, true) == nil then
        -- ruled out by the prefilter: the full pattern must not match either
        local s = string.gsub(pat, "([%+%-%*%(%)%?%[%]%^])", "%%%1")
        s = string.gsub(s, "%d%$", "")
        s = string.gsub(s, "(%%%a)", "%(%1+%)")
        s = string.gsub(s, "%%s%+", ".+")
        if string.find(line, "^" .. s .. "$") then msame = false print("cfind ruled out a match: [" .. pat .. "] [" .. line .. "]") end
      end
    end
  end
  ok(msame, "needle: the meters' cfind rules out only lines that cannot match")
end
