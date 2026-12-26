-- UpsiQuest switched off, every language (PFUI_QUESTOFF=1, tests\run.ps1): its own files hook the chat windows, the login takes the hook out again.
-- (26 Dec 2026, Лев: own profile + Russian = no chat line at all, half of UpsiUI missing. The translator sat on top of the hook, so it
-- stayed in while what it calls was gone: every line in chat was an error.)
local Q = {}
local lines = {}
-- before the login: what the toc does with pfquest\ (guard, the file that hooks the chat, restore)
function Q.Before()
  _G.NUM_CHAT_WINDOWS = _G.NUM_CHAT_WINDOWS or 7
  for i = 1, NUM_CHAT_WINDOWS do
    local id = i
    getglobal("ChatFrame" .. i).AddMessage = function(_, s) table.insert(lines, { id, s }) end
  end
  _G.gameRef = function(link, text) Q.ref = { link, text } end
  _G.SetItemRef = gameRef
  local real, config = pfUI, pfUI_config
  _G.pfDB = nil
  dofile("pfquest/guard.lua")
  _G.TEXT = function(s) return s end
  dofile("pfquest/compat/client.lua")
  -- another add-on's own wrapper round window 4, made before the login: nobody can take the hook out from under it
  local cf4 = getglobal("ChatFrame4")
  local add4 = cf4.AddMessage
  cf4.AddMessage = function(self, s, a, b, c, d, e) return add4(self, s, a, b, c, d, e) end
  _G.SetItemRef = function() error("UpsiQuest's link handler ran") end
  dofile("pfquest/restore.lua")
  _G.pfUI = real
  _G.pfUI_config = config or {}
  pfUI_config.questing = pfUI_config.questing or {}
  pfUI_config.questing.pfquest = "0"
end
local function Said(id, what)
  local n = 0
  for _, l in ipairs(lines) do if l[1] == id and string.find(l[2] or "", what, 1, true) then n = n + 1 end end
  return n
end
function Q.After(ok)
  local lang = os.getenv("PFUI_LANG") or "English"
  ok(pfUI.questing.State() == "off", lang .. ": UpsiQuest is off")
  -- (some parts need more of the client than the stand-in has, in every run: only what the hook causes counts here)
  local bad
  for _, f in ipairs(pfUI.failed) do if string.find(f, "AddMessage", 1, true) or string.find(f, "pfquest", 1, true) then bad = bad or f end end
  ok(not bad and pfUI.minimap and pfUI.uf and pfUI.uf.player, "every part started (" .. (bad or "") .. ")")
  local good, err = true
  for i = 1, NUM_CHAT_WINDOWS do
    local cf = getglobal("ChatFrame" .. i)
    local g, e = pcall(cf.AddMessage, cf, "octotest line " .. i .. " |cffffff00|Hquest:7:5|h[Some Quest]|h|r")
    if not g then good, err = false, e end
    if g and Said(i, "octotest line " .. i) ~= 1 then good, err = false, "window " .. i .. ": shown " .. Said(i, "octotest line " .. i) .. " times" end
  end
  ok(good, "a line in every chat window is shown, once (" .. tostring(err) .. ")")
  local before = table.getn(lines)
  local g, e = pcall(SlashCmdList.PFUI, "check")
  ok(g and table.getn(lines) >= before + 6 and Said(1, "ClassicAPI") > 0, "/upsiui check answers in chat (" .. tostring(e) .. ")")
  g, e = pcall(SetItemRef, "quest:1:5", "[x]", "LeftButton")
  ok(g and Q.ref and Q.ref[1] == "quest:1:5", "a clicked link reaches the game (" .. tostring(e) .. ")")
  local TL = pfUI.lang
  if TL.lang then
    ok(getglobal("ChatFrame1").octoLines, "chat lines are translated")
    local back = TL.Back
    local asked
    TL.Back = function(l, t) asked = l return t end
    pcall(SetItemRef, "quest:2:5", "[x]", "LeftButton")
    TL.Back = back
    ok(asked == "quest:2:5", "... and a clicked link carries its English name again")
  end
end
return Q
