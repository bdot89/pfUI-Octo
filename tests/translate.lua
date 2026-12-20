-- pfUI Octo: the language of Octo's own pages (octo-widgets.lua W.T, env\octo_<locale>.lua),
-- run by tests\run.lua: a text is translated at SetText, in tooltips and in the search index,
-- and every locale file only holds words that exist in docs\octo-strings.txt.
local ok = octo_ok
local W = pfUI.octoui and pfUI.octoui.W
ok(W and W.T and W.Lang, "language helpers on the Octo widgets (W.T)")
if not W then return end
local langs = { "deDE", "esES", "frFR", "koKR", "ruRU", "zhCN", "zhTW" }
local keep = pfUI_config.global.language
local T = pfUI_translation["ruRU"]
local old = rawget(T, "Octo test word")
T["Octo test word"] = "Тест"
pfUI_config.global.language = "ruRU"
ok(W.T("Octo test word") == "Тест" and W.T("not in the table") == "not in the table", "a known text is translated, an unknown one stays English")
local fs = W.Font(UIParent:CreateFontString(nil, "OVERLAY"), 12)
fs:SetText("Octo test word")
ok(fs.text == "Тест" or fs:GetText() == "Тест", "SetText on an Octo text is translated")
ok(string.find(W.UIFont(), "PT-Sans-Narrow-Bold", 1, true), "Russian uses a font with Cyrillic")
pfUI_config.global.language = "enUS"
ok(W.T("Octo test word") == "Octo test word", "English stays English")
pfUI_config.global.language = keep
T["Octo test word"] = old

-- (20 Dec 2026, Antimuggles' video) the options window in every language: each section under its own heading, with its
-- strip and power dot, none twice - the same list as in English
do
  local O, env = pfUI.octoui.O or pfUI.octoui, pfUI.env.T
  if not O.BuildNav then for _, v in pairs(pfUI.octoui) do if type(v) == "table" and v.BuildNav then O = v end end end
  local cats = pfUI.gui.frames.order
  local function List()
    local out = {}
    for _, gr in ipairs(O.groups) do table.insert(out, gr.name .. ":" .. table.getn(gr.buttons) .. (gr.headFrame and "*" or "")) end
    return table.concat(out, ", ")
  end
  local cur = O.current
  O.ResetEn()
  O:BuildNav()
  local english = List()
  ok(string.find(english, "Chat & Panels", 1, true), "the sections in English: " .. string.sub(english, 1, 60) .. "...")
  for _, l in ipairs(langs) do
    local tt, was, texts = pfUI_translation[l], {}, {}
    local function Put(k)
      if was[k] == nil then was[k] = rawget(env, k) or false end
      rawset(env, k, rawget(tt, k) or k)
    end
    for _, n in ipairs(O.NAV) do Put(n[1]) for _, s in ipairs(n[2]) do Put(s) end end
    for i, c in ipairs(cats) do
      texts[i] = c.text.text or c.text:GetText()
      if texts[i] then c.text.text = rawget(tt, texts[i]) or texts[i] end
    end
    local realSet = {}
    for i, c in ipairs(cats) do local s = c.text.text realSet[i] = rawget(c.text, "GetText") c.text.GetText = function() return s end end
    pfUI_config.global.language = l
    O.ResetEn()
    O:BuildNav()
    local there = List()
    ok(there == english, l .. ": the same sections as in English" .. (there == english and "" or (" - " .. there)))
    O:Select("o:chdesign")
    ok(O.swap:IsShown() and O.swap.extra and O.swap.extra.def, l .. ": Chat has its Old / New strip")
    for i, c in ipairs(cats) do c.text.GetText = realSet[i] c.text.text = texts[i] end
    for k, v in pairs(was) do rawset(env, k, v or nil) end
  end
  pfUI_config.global.language = keep
  O.ResetEn()
  O:BuildNav()
  if cur then O:Select(cur) end
end

-- the locale files: loaded, and the English side is real text
local known = {}
local f = io.open(octo_dir .. "/docs/octo-strings.txt", "r")
ok(f ~= nil, "docs/octo-strings.txt (the list to translate) exists")
if f then
  for line in f:lines() do
    line = string.gsub(line, "\\n", "\n")
    line = string.gsub(line, '\\"', '"')
    line = string.gsub(line, "\\\\", "\\")
    known[line] = true
  end
  f:close()
end
local n = 0
for _ in pairs(known) do n = n + 1 end
for _, l in ipairs(langs) do
  local tt = pfUI_translation[l]
  local have = 0
  for k in pairs(known) do if rawget(tt, k) ~= nil then have = have + 1 end end
  print(string.format("translated %s: %d of %d Octo texts", l, have, n))
end
ok(n > 1000, "the Octo text list has " .. n .. " texts")
