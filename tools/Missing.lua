-- part of tools\Missing.pl: MISS_DIR\all.tsv (tools\Texts.pl) -> need.tsv, the texts the translator leaves in English
local dir, lang = os.getenv("MISS_DIR"), os.getenv("MISS_LANG")
pfUI_translation, pfUI, pfUI_DIR = { [lang] = {} }, { LANGS = { [lang] = 1 } }, ""
if not string.gfind then string.gfind = string.gmatch end
function CreateFrame() error("no frames here") end
function getglobal(k) return rawget(_G, k) end
function GetLocale() return "enUS" end
function pfUI_LangFile(l, k, src) if l == lang then assert(loadstring(src))() end end
-- the word files, in the order the game loads them
for l in io.lines("ondemand/UpsiUI_" .. lang .. "/UpsiUI_" .. lang .. ".toc") do
  local _, _, f = string.find(l, "^([%w_]+_" .. lang .. ")%.lua")
  if f then dofile("ondemand/UpsiUI_" .. lang .. "/" .. f .. ".lua") end
end
for _, f in ipairs({ "octo6", "octo7", "octo8", "world", "game" }) do
  local h = io.open("env/" .. f .. "_" .. lang .. ".lua", "r")
  if h then h:close() dofile("env/" .. f .. "_" .. lang .. ".lua") end
end
dofile("api/translate.lua")
local words, TL = pfUI_translation[lang], pfUI.lang
dofile("pfquest/locales.lua")
local quest = TL.quest[lang] and loadstring("return {" .. TL.quest[lang] .. "}")
for k, v in pairs(quest and quest() or {}) do if words[k] == nil then words[k] = v end end
TL.Words(words)
local ESC = { n = "\n", ["\\"] = "\\", ['"'] = '"', t = "\t", r = "\r" }
local seen, o = {}, io.open(dir .. "/need.tsv", "w")
for line in io.lines(dir .. "/all.tsv") do
  local _, _, at, sink, txt = string.find(line, "^([^\t]*)\t([^\t]*)\t(.-)\r?$")
  if txt and not seen[txt] then
    seen[txt] = true
    local s = string.gsub(txt, "\\(.)", function(c) return ESC[c] or ("\\" .. c) end)
    local plain = string.gsub(string.gsub(s, "|c%x%x%x%x%x%x%x%x", ""), "|r", "")
    plain = string.gsub(plain, "%%[%d%.]*[sdf]", " ")
    if string.find(plain, "%a%a") and TL.Tr(s) == s then o:write(at, "\t", sink, "\t", txt, "\n") end
  end
end
o:close()
