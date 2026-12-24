-- pfUI Octo: modules\search-index.lua = every setting of the options window, for "Find a setting" (22 Dec 2026).
-- PFUI_SEARCHINDEX=write: writes it (tools\Make-SearchIndex.ps1). PFUI_SEARCHINDEX=check: fails when it is out of date.
-- Loaded by tests\run.lua once pfUI's own pages are built; ends the run.
local O, W = pfUI.octoui.Options, pfUI.octoui.W
local FILE = "modules/search-index.lua"
local function Clean(s)
  s = string.gsub(s or "", "\r", "")
  s = string.gsub(s, "\t", " ")
  s = string.gsub(s, "\n", "\\n")
  -- (the file is one long string)
  s = string.gsub(s, "%]%]", "] ]")
  s = string.gsub(s, "%[%[", "[ [")
  return s
end
pfUI.gui:Show()
O:Open()
O:BuildAll()
local out, done, per = {}, {}, {}
for _, e in ipairs(W.index) do
  local k = e.page.key
  per[k] = per[k] or {}
  table.insert(per[k], e)
end
local function Page(key)
  if done[key] or not per[key] then return end
  done[key] = true
  table.insert(out, "#P\t" .. key .. "\t" .. Clean(O.pages[key].title or key))
  local card, had = nil, {}
  for _, e in ipairs(per[key]) do
    local c = Clean(e.card and e.card.title or "")
    if c ~= card then card = c table.insert(out, "#C\t" .. c) end
    if not had[c .. "\t" .. e.label] then
      had[c .. "\t" .. e.label] = true
      table.insert(out, Clean(e.label) .. ((e.desc and e.desc ~= "") and ("\t" .. Clean(e.desc)) or ""))
    end
  end
end
for _, s in ipairs(O.octo) do for _, pg in ipairs(s[2]) do Page(pg[1]) end end
local more = {}
for k in pairs(per) do table.insert(more, k) end
table.sort(more)
for _, k in ipairs(more) do Page(k) end
-- pfUI's own pages that are still in the window
local old = {}
for _, obj in pairs(pfUI.gui.searchDB) do
  local n = table.getn(obj)
  local c, p = obj[n] and obj[n].text and obj[n].text:GetText(), n > 1 and obj[1].text and obj[1].text:GetText() or ""
  if obj[0] and c and not O.replaced[c] and not O.replaced[O.En(c)] then table.insert(old, Clean(c) .. "\t" .. Clean(p) .. "\n" .. Clean(obj[0])) end
end
table.sort(old)
local head, was
for _, l in ipairs(old) do
  if l ~= was then
    was = l
    local _, _, h, label = string.find(l, "^(.-)\n(.*)$")
    if h ~= head then head = h table.insert(out, "#L\t" .. h) end
    table.insert(out, label)
  end
end
local text = "if UpsiUI_Skip then return end -- Made by tools\\Make-SearchIndex.ps1 - do not edit. Every setting of the options window, for \"Find a setting\":\n"
  .. "-- #P page key, title; #C card; #L UpsiUI's own category, page; else a setting's name and help.\n"
  .. "pfUI.octoSearchIndex = [[\n" .. table.concat(out, "\n") .. "\n]]\n"
if os.getenv("PFUI_SEARCHINDEX") == "write" then
  local fh = io.open(FILE, "wb")
  fh:write(text)
  fh:close()
  print("search index: " .. table.getn(out) .. " lines, " .. math.floor(string.len(text) / 1024) .. " KB")
  os.exit(0)
end
local fh = io.open(FILE, "rb")
local have = fh and string.gsub(fh:read("*a"), "\r", "") or ""
if fh then fh:close() end
local bad = 0
local function ok(good, what) if not good then bad = bad + 1 end print((good and "ok   " or "FAIL ") .. what) end
ok(have == text, "modules\\search-index.lua is up to date (else: tools\\Make-SearchIndex.ps1)")
-- a search builds no page
for _, p in pairs(O.pages) do p.frame:Hide() end
O.pages, O.allBuilt = {}, nil
for i = table.getn(W.index), 1, -1 do table.remove(W.index, i) end
O.current = "o:home"
O:Select("o:home")
O.FreeSearch()
local f0 = table.getn(Mock.frames)
O:SearchReady()
O:SearchPage()
ok(table.getn(Mock.frames) - f0 < 400, "clicking the box makes its results page only (" .. (table.getn(Mock.frames) - f0) .. " frames)")
f0 = table.getn(Mock.frames)
local t = os.clock()
for _, w in ipairs({ "we", "wea", "font", "crit size", "castbar" }) do O:Search(w) end
local ms = (os.clock() - t) * 1000 / 5
local n = 0
for _ in pairs(O.pages) do n = n + 1 end
ok(table.getn(Mock.frames) == f0 and n == 1, "typing builds no page and no frame (" .. string.format("%.1f", ms) .. " ms a letter here)")
ok(table.getn(O.results) > 0 and O.results[1].label, "and finds settings")
-- a longer word looks through the shorter one's hits and gives the same answer
O:Search("cr") O:Search("crit")
local a = table.getn(O.results)
O.FreeSearch()
O:Search("crit")
ok(a == table.getn(O.results) and a > 10, "the same results typed letter by letter (" .. a .. ")")
-- the first result opens its page and is found on it; every page's settings can be found there
O:Search("crit size")
local e = O.results[1]
O:Reveal(e)
ok(O.current == "o:" .. e.key and O.pages[e.key] and not O.searching, "a result builds and opens its page: " .. e.label .. " (" .. e.where .. ")")
O:Search("reload")
local old1
for _, r in ipairs(O.results) do if r.legacy then old1 = old1 or r end end
if not old1 then O:Search("bags") for _, r in ipairs(O.results) do if r.legacy then old1 = old1 or r end end end
ok(old1, "UpsiUI's own settings are found too")
if old1 then O:Reveal(old1) ok(O.current == old1.key, "and open their page: " .. old1.where) end
O:Search("")
print(bad .. " failed")
os.exit(bad > 0 and 1 or 0)
