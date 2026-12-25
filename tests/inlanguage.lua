-- The add-on in another language (25 Dec 2026): PFUI_LANG=ruRU with tests\run.lua, which ends here. What a translated word
-- must never do: be kept as data, be compared with the game's text, or be sent to other players.
local ok = ...
local ME, O, W, TL = pfUI.meters, pfUI.octoui.Options, pfUI.octoui.W, pfUI.lang
ok(TL.lang == os.getenv("PFUI_LANG"), "the run is in " .. tostring(os.getenv("PFUI_LANG")))
ok(ME.RESS["Resurrection"] and ME.COOLDOWNS["Shield Wall"], "spells of the English client are known in every language")
local function Plain(lines)
  for _, l in ipairs(lines or {}) do if string.find(l, "[\128-\255]") then return false, l end end
  return true
end
-- reports go to other players: English
ME.TestMode(true)
local bad
for _, m in ipairs(ME.MODES) do
  for _, seg in ipairs({ "current", "overall" }) do
    local good, l = Plain(ME.ReportLines({ mode = m.key, segment = seg }))
    if not good then bad = bad or (m.key .. ": " .. l) end
  end
end
ok(not bad, "a meter report is in English (" .. tostring(bad) .. ")")
ME.TestMode(false)
local sends
for _, path in ipairs(Mock.Files(".", "pfUI.toc", function() return false end)) do
  local h = io.open(path, "rb")
  if h then
    local n = 0
    for line in string.gfind(h:read("*a"), "([^\n]*)\n") do
      n = n + 1
      if string.find(line, "Send%a*Message%a*%(") and (string.find(line, "[^%w_]T%[") or string.find(line, "pfQuest_Loc%[") or string.find(line, "W%.T%(")) then sends = sends or (path .. ":" .. n) end
    end
    h:close()
  end
end
ok(not sends, "no line sends a translated word to other players (" .. tostring(sends) .. ")")
-- "Find a setting" with the player's own words, capital or not, and with the English ones
local function Hits(text) O:Search(text) return table.getn(O.results or {}) end
for _, en in ipairs({ "Opacity", "Font", "Cast bars" }) do
  local own = TL.Tr(en)
  local a, b, c = Hits(own), Hits(TL.Lower(own)), Hits(string.lower(en))
  ok(a > 0 and a == b, "search: " .. own .. " (" .. a .. "), small letters (" .. b .. ")")
  ok(c > 0, "search: " .. en .. " still finds it (" .. c .. ")")
end
-- what is really on the screen (25 Dec 2026: every check was green and the game showed English): no text that has a
-- translation is drawn in English, on any page or window made so far
O:Open("home")
local seen, left, own = {}, {}, 0
local function Walk(w)
  if seen[w] then return end
  seen[w] = true
  if w.kind == "FontString" or w.kind == "Button" or w.kind == "CheckButton" then
    local s = w.drawn or w.text
    if type(s) == "string" and string.find(s, "[\128-\255]") then own = own + 1
    elseif type(s) == "string" and string.find(s, "%a%a") and TL.Tr(s) ~= s then table.insert(left, s) end
  end
  for _, k in ipairs(w._kids or {}) do Walk(k) end
end
for _, f in ipairs(Mock.frames) do Walk(f) end
table.sort(left)
ok(own > 3000, "the screen is in the language (" .. own .. " texts)")
ok(table.getn(left) == 0, table.getn(left) .. " texts are drawn in English although they have a translation: " .. table.concat(left, " / ", 1, math.min(15, table.getn(left))))
