-- (24 Dec 2026, user: pfUI Octo becomes "UpsiUI") finds texts a player could read that still say the old name.
-- Allowed: the folder and paths, sentences about Shagu's original pfUI, add-ons with pfUI in their name, the one login
-- message about the rename. A new text that fails here says UpsiUI, or gets a pattern below with its reason.
-- Run by tests\run.lua.
local M = {}

local ALLOW = {
  "[^%s\"]*\\+pfUI[^%s\"]*", "pfUI\\+[^%s\"]*", "https?://[^%s\"|]*", "github%.com[^%s\"|]*",        -- paths and links
  "pfUI folders?", "pfUI%-Ordner", "pfUI%.zip", "pfUI%.toc", "called pfUI", "is out%. pfUI",                     -- the folder
  "|c%x%x%x%x%x%x%x%xpfUI|r %(the right one", "|c%x%x%x%x%x%x%x%xpfUI|r %(delete",
  "in its pfUI folder", "Based on pfUI by Shagu", "[Oo]riginal pfUI", "Classic pfUI colours", "[Oo]ld pfUI", "Shagu's pfUI", "Shagu for pfUI", "your pfUI setup", -- Shagu's
  "pfUI%-CustomMedia", "pfUI%-eliteoverlay", "pfUI%-DoTTracker",                                                -- names of others
  "pfUI:RegisterSkin", "pfUI[_%.][%a][%w_%.]*",                                                                 -- code named in a text
}

-- every quoted string of a Lua source, each once: list of { text, line }
function M.Strings(s)
  local out, i, l, n = {}, 1, 1, string.len(s)
  while i <= n do
    local a = string.find(s, "[%-\"'\n%[]", i)
    if not a then break end
    local c, two = string.sub(s, a, a), string.sub(s, a, a + 1)
    if c == "\n" then l = l + 1 i = a + 1
    elseif two == "--" then
      if string.sub(s, a, a + 3) == "--[[" then
        local e = string.find(s, "]]", a, true) or n
        local _, k = string.gsub(string.sub(s, a, e), "\n", "")
        l, i = l + k, e + 2
      else i = string.find(s, "\n", a, true) or n + 1 end
    elseif c == '"' or c == "'" then
      local e = a + 1
      while e <= n and string.sub(s, e, e) ~= c and string.sub(s, e, e) ~= "\n" do
        if string.sub(s, e, e) == "\\" then e = e + 1 end
        e = e + 1
      end
      table.insert(out, { string.sub(s, a + 1, e - 1), l })
      i = e + 1
    else i = a + 1 end -- ([[ ]]: the translation files keep their strings inside one)
  end
  return out
end

-- does this text still show the old name?
function M.Old(text, translated)
  if string.find(text, "pfUI Octo is now called UpsiUI", 1, true) or text == "pfUI Octo is now UpsiUI" then return end -- the login message, the 2.0.0 note
  if translated and string.find(text, "pfUI Octo теперь называется UpsiUI", 1, true) then return end -- (the same, in Russian)
  text = string.gsub(text, "UpsiUI %(or pfUI%)", "UpsiUI") -- (the two folder names, folder.lua)
  text = string.gsub(text, "The old folder %(pfUI%)", "")
  if string.find(string.lower(text), "pfui octo", 1, true) then return true end
  if string.find(text, "|c[fF][fF]33ffccpf|c?%w*UI") or string.find(text, "|c[fF][fF]33ffccpf|rUI") then return true end
  -- (a translation names the folder and Shagu's pfUI in its own words: M.Pairs holds it against the English)
  if translated or not string.find(text, "pfUI", 1, true) then return end
  if not string.find(text, "[%s|']") then return end -- one word: a frame name, a key, the folder
  if text == "pfUI " or string.find(text, "pfQuestOctoSkip", 1, true) then return end
  for _, p in ipairs(ALLOW) do text = string.gsub(text, p, "") end
  local from = 1
  while true do
    local a, b = string.find(text, "pfUI", from, true)
    if not a then return end
    local before, after = string.sub(text, a - 1, a - 1), string.sub(text, b + 1, b + 1)
    -- (a colour code ends in a letter or digit right before the name)
    local joined = string.find(before, "[%w_]") and not string.find(string.sub(text, 1, a - 1), "|c%x%x%x%x%x%x%x%x$")
    if not joined and not string.find(after, "[%w_]") then return true end
    from = b + 1
  end
end

-- (24 Dec 2026) the quest part is UpsiQuest and the commands shown are /upsi...: does this text still say pfQuest or /pf...?
-- Allowed: Shagu's add-on of its own (the separate one, the credits, add-ons you can drop) and "/pfui still opens".
local QUEST = { "https?://[^%s\"|]*", "separate pfQuest", "pfQuest|r is the separate", "pfQuest, Questie", "pfQuest and pfQuest%-turtle",
  "pfQuest %(built in; UpsiUI's copy", "/pfui|r still opens", "it is pfQuest by Shagu", "A pfQuest add%-on of your own", "/pfui still works", "The old /pf ones" }
function M.OldQuest(text)
  -- (the same lines in Russian: the separate add-on)
  if string.find(text, "отдельный аддон pfQuest", 1, true) or string.find(text, "^pfQuest %(встроен")
    or string.find(text, "/pfui|r по-прежнему", 1, true) then return end
  if not string.find(text, "[%s|']") or string.find(text, "^%^") or string.find(text, "pfQuestOcto", 1, true) then return end
  if string.find(text, "|c[fF][fF]33ffccpf") then return true end
  for _, p in ipairs(QUEST) do text = string.gsub(text, p, "") end
  if string.find(text, "%f[%w]pfQuest%f[^%w_]") and not string.find(text, "\\pfQuest", 1, true) then return true end
  return string.find(text, "[%s|(%w]/pf%l+") and not string.find(text, "%w/pf%l+[^%s]*/") and true
end

-- a translation file: the English key and its text name the folder / the original equally often
function M.Pairs(s, name, hits)
  local n = 0
  -- (one line each: the key ends at "] = ", the text at the line's end - there can be \" inside both)
  for k, v in string.gfind(s, "\n%s*%[\"([^\n]-)\"%]%s*=%s*\"([^\n]*)") do
    n = n + 1
    local _, a = string.gsub(k, "pfUI", "")
    local _, b = string.gsub(v, "pfUI", "")
    local _, c = string.gsub(k, "pfQuest", "")
    local _, d = string.gsub(v, "pfQuest", "")
    if a ~= b or c ~= d then table.insert(hits, name .. ": " .. k .. " = " .. v) end
  end
  return n
end

return M
