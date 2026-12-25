-- UpsiUI: full Russian (25 Dec 2026, Лев; user: "translations must be 100% on everything"). Run last by tests\run.lua:
-- every text the options window and its tooltips asked for (W.T, over the whole run) goes through the translator with the
-- Russian words. One that comes back in English and is not in docs\english-only.txt (names, code words) fails.
--   to fix: tools\Missing.ps1 lists them (also every other text written in the code); add the Russian to env\octo6_ruRU.lua
--   PFUI_RUSSIAN=<file>: writes the missing ones there
local ok = octo_ok
local W, TL = pfUI.octoui and pfUI.octoui.W, pfUI.lang
local ru = pfUI_translation and pfUI_translation.ruRU
ok(W and TL and ru, "the translator and the Russian words are there")
if not (W and TL and ru) then return end
-- the rest of the words lies in the language's own add-on (ondemand\UpsiUI_ruRU\words.lua: perl tools/MakeLangPack.pl ruRU words)
local live = TL
if not TL.lang then
  -- (an English player's own copy has let everything go: a fresh one for this test)
  dofile(octo_dir .. "/api/translate.lua")
  TL = pfUI.lang
  local add, game = TL.AddWords, TL.game
  TL.AddWords = function(_, more) for en, v in pairs(more) do if ru[en] == nil or ru[en] == en then ru[en] = v end end end
  local fn = loadfile(octo_dir .. "/ondemand/UpsiUI_ruRU/words.lua")
  ok(fn, "UpsiUI_ruRU\\words.lua is there")
  if fn then fn() end
  TL.AddWords, TL.game = add, game
end

local keep, n = {}, 0
local f = io.open(octo_dir .. "/docs/english-only.txt", "r")
ok(f, "docs/english-only.txt is there")
local function U(s)
  return (string.gsub(s, "\\(.)", function(c) return c == "n" and "\n" or (c == "\\" or c == '"') and c or "\\" .. c end))
end
if f then for l in f:lines() do keep[U((string.gsub(l, "\r$", "")))] = true end f:close() end

-- (the test host drops the backslashes of long [[ ]] texts, the game does not: "Interface\Icons" in modules\search-index.lua)
for s in pairs(ru) do if string.find(s, "\\", 1, true) then keep[(string.gsub(s, "\\", ""))] = true end end

local had = TL.lang
TL.Words(ru)
local miss = {}
for s in pairs(W.seen) do
  if type(s) == "string" and string.find(s, "%a%a") and not keep[s] then
    n = n + 1
    local plain = string.gsub(string.gsub(s, "|c%x%x%x%x%x%x%x%x", ""), "|r", "")
    if string.find(plain, "%a%a") and not keep[plain] and not string.find(plain, "^#%x+$") and not string.find(plain, "word word") and TL.Tr(s) == s and not string.find(s, "[\208\209]") then table.insert(miss, s) end
  end
end
TL.Words(had and ru or nil)
if TL ~= live then TL.Start("enUS") pfUI.lang = live end
table.sort(miss)
print(string.format("Russian: %d of %d drawn texts", n - table.getn(miss), n))
for i = 1, math.min(12, table.getn(miss)) do print("  no Russian: " .. string.gsub(miss[i], "\n", "\\n")) end
local out = os.getenv("PFUI_RUSSIAN") and io.open(os.getenv("PFUI_RUSSIAN"), "w")
if out then
  for _, s in ipairs(miss) do
    s = string.gsub(string.gsub(string.gsub(s, "\\", "\\\\"), '"', '\\"'), "\n", "\\n")
    out:write(s, "\n")
  end
  out:close()
end
ok(table.getn(miss) == 0, table.getn(miss) .. " drawn texts have no Russian (env\\octo6_ruRU.lua)")
