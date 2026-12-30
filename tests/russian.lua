-- UpsiUI: full Russian (25 Dec 2026, Лев; user: "translations must be 100% on everything"). Run last by tests\run.lua:
-- every text the options window and its tooltips asked for (W.T, over the whole run) goes through the translator with the
-- Russian words. One that comes back in English and is not in docs\english-only.txt (names, code words) fails.
--   to fix: tools\Missing.ps1 lists them (also every other text written in the code); add the Russian to env\octo6_ruRU.lua
--   PFUI_RUSSIAN=<file>: writes the missing ones there
--   (30 Dec 2026) and full Hungarian the same way: env\octo6_huHU.lua, docs\english-only-huHU.txt
local LANGS = { { "ruRU", "Russian", "[\208\209]", {} }, { "huHU", "Hungarian", nil, { "docs/english-only-huHU.txt" } } }
local ok = octo_ok
for _, L in ipairs(LANGS) do local code, called, letters, lists = L[1], L[2], L[3], L[4]
local function Check()
if code ~= "ruRU" and os.getenv("PFUI_LANG") then return end
local W, TL = pfUI.octoui and pfUI.octoui.W, pfUI.lang
if code ~= "ruRU" and pfUI_translation then pfUI_translation[code] = {} end
local ru = pfUI_translation and pfUI_translation[code]
ok(W and TL and ru, "the translator and the " .. called .. " words are there")
if not (W and TL and ru) then return end
-- the rest of the words lies in the language's own add-on (ondemand\UpsiUI_ruRU\words.lua: perl tools/MakeLangPack.pl ruRU words)
local live = TL
if not TL.lang then
  -- (an English player's own copy has let everything go: a fresh one for this test)
  dofile(octo_dir .. "/api/translate.lua")
  TL = pfUI.lang
  local add, game = TL.AddWords, TL.game
  TL.AddWords = function(_, more) for en, v in pairs(more) do if ru[en] == nil or ru[en] == en then ru[en] = v end end end
  local fn = loadfile(octo_dir .. "/ondemand/UpsiUI_" .. code .. "/words.lua")
  ok(fn, "UpsiUI_" .. code .. "\\words.lua is there")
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
for _, more in ipairs(lists) do for l in io.lines(octo_dir .. "/" .. more) do keep[U((string.gsub(l, "\r$", "")))] = true end end

-- (the test host drops the backslashes of long [[ ]] texts, the game does not: "Interface\Icons" in modules\search-index.lua)
for s in pairs(ru) do if string.find(s, "\\", 1, true) then keep[(string.gsub(s, "\\", ""))] = true end end

local had = TL.lang
TL.Words(ru)
local miss = {}
for s in pairs(W.seen) do
  if type(s) == "string" and string.find(s, "%a%a") and not keep[s] then
    n = n + 1
    local plain = string.gsub(string.gsub(s, "|c%x%x%x%x%x%x%x%x", ""), "|r", "")
    if string.find(plain, "%a%a") and not keep[plain] and not string.find(plain, "^#%x+$") and not string.find(plain, "word word") and not (code == "huHU" and string.find(plain, "^[%-%+%d%.]+ [pH][xz]$")) and TL.Tr(s) == s and not (letters and string.find(s, letters)) then table.insert(miss, s) end
  end
end
TL.Words(had and ru or nil)
if TL ~= live then TL.Start("enUS") pfUI.lang = live end
table.sort(miss)
print(string.format(called .. ": %d of %d drawn texts", n - table.getn(miss), n))
for i = 1, math.min(12, table.getn(miss)) do print("  no " .. called .. ": " .. string.gsub(miss[i], "\n", "\\n")) end
local out = code == (os.getenv("PFUI_MISSLANG") or "ruRU") and os.getenv("PFUI_RUSSIAN") and io.open(os.getenv("PFUI_RUSSIAN"), "w")
if out then
  for _, s in ipairs(miss) do
    s = string.gsub(string.gsub(string.gsub(s, "\\", "\\\\"), '"', '\\"'), "\n", "\\n")
    out:write(s, "\n")
  end
  out:close()
end
ok(table.getn(miss) == 0, table.getn(miss) .. " drawn texts have no " .. called .. " (env\\octo6_" .. code .. ".lua)")
end Check() end
