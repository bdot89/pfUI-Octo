-- One failing part, or one text that cannot be translated, never keeps the others from starting (run by tests\run.lua, in every language).
return function(ok)
-- (26 Dec 2026, Лев: action bars there, no map, no player frame, half the options, no red line) one failing part or one
-- text that cannot be translated never keeps the parts after it from starting, and /upsiui check says what it was
do
  local was, wasFailed = rawget(_G, "geterrorhandler"), pfUI.failed
  pfUI.failed = {}
  _G.geterrorhandler = function() return function() error("the report fails too") end end
  local after
  local g = pcall(function()
    pfUI:RegisterModule("octotest-bad", function() error("broken on purpose") end)
    pfUI:RegisterModule("octotest-after", function() after = true end)
  end)
  _G.geterrorhandler = was
  local said = table.concat(pfUIOctoCheck(), "\n")
  ok(g and after, "a part that fails, and whose report fails, does not stop the next one")
  ok(string.find(said, "Did not start: module octotest-bad - ", 1, true) and string.find(said, "broken on purpose", 1, true), "/upsiui check names the part that failed")
  pfUI.failed = wasFailed
  for i = table.getn(pfUI.modules), 1, -1 do if string.find(pfUI.modules[i], "^octotest%-") then table.remove(pfUI.modules, i) end end
  pfUI.module["octotest-bad"], pfUI.module["octotest-after"] = nil, nil
  local TL = pfUI.lang
  if TL.lang then
    local text, wasBroke = TL.PackText, TL.broke
    local got
    local cf = _G.ChatFrame1
    local out = cf.octoLines
    ok(type(out) == "function", "the chat window's lines are translated")
    cf.octoLines = function(_, s) got = s end
    TL.broke = nil
    TL.PackText = function() error("cannot read it") end
    local fs = CreateFrame("Frame"):CreateFontString(nil, "OVERLAY", "GameFontNormal")
    local g2 = pcall(fs.SetText, fs, "a brand new text nobody has seen 1")
    ok(g2 and fs:GetText() == "a brand new text nobody has seen 1", "a text that cannot be read is drawn in English, no error")
    ok(string.find(tostring(TL.broke), "cannot read it", 1, true) and string.find(table.concat(pfUIOctoCheck(), "\n"), "Translation error: ", 1, true), "... and /upsiui check says so")
    TL.PackText = text
    if TL.lang == "huHU" then ok(pfUI.lang.Tr("Discovered: Feralas") == "Felfedezve: Feralas", "a zone found, its name stays English") else
    ok(pfUI.lang.Tr("Discovered: Feralas") == "Открыта новая территория: Фералас", "a zone found: the whole line in Russian (" .. pfUI.lang.Tr("Discovered: Feralas") .. ")")
    ok(string.find(pfUI.lang.Tr("Use: Restores 70 health."), "^Использ"), "what a potion does keeps its beginning (" .. pfUI.lang.Tr("Use: Restores 70 health.") .. ")")
    end
    cf.octoLines, TL.broke = out, wasBroke
    -- his second question: the Translator tab is there in Russian too
    local OO, there = pfUI.octoui.Options, false
    for _, sec in ipairs(OO.octo) do for _, t in ipairs(sec[2]) do if t[1] == "chtranslate" then there = true end end end
    ok(there and OO.BUILD.chtranslate, "the Translator tab is there in this language too")
  end
end
end
