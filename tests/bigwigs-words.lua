-- UpsiUI: BigWigs in Russian and Hungarian (1 Jan 2027; user: "Translate them"). Run by tests\run.lua.
-- docs\bigwigs-texts.txt = every text BigWigs' own options show on our pages (perl tools/BigWigsTexts.pl writes it after a BigWigs
-- update). Each must come out in the picked language: our words (env\octo8_<lang>.lua), or the game's own names for bosses, spells, zones.
local ok = octo_ok
local live, liveInfo, had = pfUI.lang, GetAddOnInfo, {}
local function Texts()
  local t = {}
  for l in io.lines(octo_dir .. "/docs/bigwigs-texts.txt") do
    l = string.gsub(l, "\r$", "")
    table.insert(t, (string.gsub(l, "\\(.)", function(c) return c == "n" and "\n" or c end)))
  end
  return t
end
local list = Texts()
ok(table.getn(list) > 1900, "docs/bigwigs-texts.txt is there (" .. table.getn(list) .. " texts)")
-- names that stay as they are
local NAMES = { ["Arial Narrow"] = 1, Skurri = 1, Morpheus = 1, ["Friz Quadrata"] = 1, BigWigs = 1, ["Mik's Scrolling Battle Text"] = 1, ["Scrolling Combat Text"] = 1 }

for _, code in ipairs({ "ruRU", "huHU" }) do
  for _, on in ipairs({ 1, 0 }) do
    _G.GetAddOnInfo = function(n) if n == "BigWigs" then return "BigWigs", "BigWigs", "", on == 1 and 1 or nil, 1 end return liveInfo(n) end
    local words, count = {}, 0
    dofile(octo_dir .. "/api/translate.lua")
    local TL = pfUI.lang
    TL.lang = code
    TL.AddWords = function(l, more) ok(l == code, "the words say their language") for en, v in pairs(more) do if words[en] == nil then words[en] = v count = count + 1 end end end
    dofile(octo_dir .. "/ondemand/UpsiUI_" .. code .. "/words.lua")
    if on == 0 then
      had[code] = had[code] - count
      ok(words["Draw cleave range"] == nil and had[code] > 1500, code .. ": nobody without BigWigs keeps its " .. had[code] .. " texts")
    else
      had[code] = count
      loadfile(octo_dir .. "/ondemand/UpsiUI_" .. code .. "/names.lua")()
      TL.Words(words)
      local miss, holes, eng = {}, {}, {}
      for _, s in ipairs(list) do
        local r = TL.Tr(s)
        -- (Hungarian has no game names of its own: bosses and spells stay English there, and only those)
        if r == s and not NAMES[s] and not words[s] and not (code == "huHU" and not string.find(string.gsub(string.gsub(s, " of ", " "), " the ", " "), "%l %l")) then table.insert(miss, s) end
        for _, h in ipairs({ "%%s", "\n" }) do
          local _, a = string.gsub(s, h, "") local _, b = string.gsub(r, h, "")
          if a ~= b then table.insert(holes, s .. " => " .. r) end
        end
        -- half a sentence left in English: three small English words in a row
        if code == "ruRU" and string.find(string.gsub(r, "/%w+[%w ]*", ""), "%f[%a]%l+ %l+ %l+%f[%A]") then table.insert(eng, r) end
      end
      for i = 1, math.min(15, table.getn(miss)) do print("  no " .. code .. ": " .. miss[i]) end
      for i = 1, math.min(8, table.getn(holes)) do print("  " .. code .. " holes: " .. holes[i]) end
      for i = 1, math.min(8, table.getn(eng)) do print("  half English: " .. eng[i]) end
      ok(table.getn(miss) == 0, table.getn(miss) .. " BigWigs texts have no " .. code .. " (env\\octo8_" .. code .. ".lua)")
      ok(table.getn(holes) == 0, table.getn(holes) .. " " .. code .. " BigWigs texts lost a %s or a new line")
      ok(table.getn(eng) == 0, table.getn(eng) .. " Russian BigWigs texts are half English")
      -- a name inside a text
      local zone = TL.Tr("Options for bosses in Molten Core.")
      ok(zone ~= "Options for bosses in Molten Core." and (code == "huHU" or not string.find(zone, "Molten")), code .. ": " .. zone)
      local ask = TL.Tr("Will notify players that can cast Fear Ward that you want it.  To use in a macro /bw extra spellrequests triggerrequests requestfearward.")
      ok(string.find(ask, "requestfearward", 1, true) and not string.find(ask, "notify"), code .. ": " .. ask)
    end
  end
end
_G.GetAddOnInfo = liveInfo
pfUI.lang = live
