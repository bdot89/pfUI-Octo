if UpsiUI_Skip or not (pfUI and pfUI.chatTranslate) then return end
-- UpsiUI :: the page of the chat translator (Chat > Translator); built by modules\chat-options.lua when it is opened
setfenv(1, pfUI:GetEnvironment())
local T = pfUI.chatTranslate
local S = T.S

function T.Page(p, O, W)
  local function Up() T.Apply() if O.Refresh then O:Refresh() end end
  local function Chk(label, desc, key) return O.PfChk(p, label, desc, S, key, Up) end
  local function Drop(label, desc, list, key)
    return W.Dropdown(p, label, desc, list, function() return S()[key] end, function(v) S()[key] = v Up() end)
  end
  W.Heading(p, "Translator", { on = { function() return S().enable == "1" end, function(v)
      S().enable = v and "1" or "0"
      Up()
    end, "The translator on or off, at once. Off: it hears nothing and uses nothing." },
    about = "Lines in another language get their translation right under them, and a button at the typing box turns what you "
      .. "write into their language. The kinds of chat you tick below leave your PC: they go through Cloudflare to our own translation server, which writes nothing of them down." })
  -- three steps, each ticked off by itself (user: "very easy for them to understand how to install and how to run it")
  W.Card(p, "Set it up", { tip = "Three steps, only once. Each one turns green by itself when it is done." })
  W.Live(p, function()
    local s = T.State()
    if s == "dll" then return "|cffffcc441. Install:|r close the game, open the Octo Installer, tick Chat translator on the DLLs page and press Install. Then start the game again." end
    if s == "rival" and S().enable == "1" then
      return "|cffffcc441. Almost there:|r an older translation add-on (WoWTranslate) was switched off for you. Close this window and say yes to the reload."
    end
    return "|cff55ff551. Installed.|r"
  end, 2)
  W.Live(p, function()
    if S().enable ~= "1" then return "|cffffcc442. Turn it on|r with the button below." end
    return "|cff55ff552. Turned on.|r"
  end)
  W.Live(p, function()
    local s = T.State()
    if s == "engine" then return "|cffff5555Your translator DLL is too old for our server.|r Close the game, open the Octo Installer, tick Chat translator on the DLLs page and press Install. Then start the game again." end
    if s == "resting" then return "|cffffcc44The translation service does not answer.|r It tries again by itself in a while." end
    if T.on and T.answered > 0 then return "|cff55ff553. It works.|r Have fun!" end
    return "|cffffcc443. Try it:|r click Show test lines and look at your chat window."
  end)
  local row = {
    { "Turn it on", function()
      S().enable = S().enable == "1" and "0" or "1"
      Up()
    end, 110, "Click again to turn it off. Off: it hears nothing and uses nothing.", function() return S().enable == "1" end },
    { "Show test lines", function()
      T.Test(function() if O.Refresh then O:Refresh() end end)
    end, 130, "Made-up players write in your chat window and get their translation. Only you see them; nothing is sent to the chat." },
  }
  W.Buttons(p, row)
  W.Card(p, "How to use it", { tip = "Reading works by itself; writing is one click." })
  W.Note(p, "Reading: nothing to do. A line in another language gets its translation right under it.")
  W.Note(p, "Writing: type your message, click the small button at the typing box (RU, ZH, HU or EN), read it, press Enter. Click the button again to get your own words back.")
  -- (30 Dec 2026, user: "be explained in the addon also")
  W.Card(p, "How it works", { tip = "What does the translating, and what leaves your PC." })
  W.Note(p, "On your PC: UpsiUI tells the language of a line by its letters and words. Lines in your own language are not sent.")
  W.Note(p, "On the way: add-ons have no internet, so a small DLL of ours (WoWTranslate.dll, from the Octo Installer) sends the line to our own translation server and brings the answer back. The game does not wait for it.")
  W.Note(p, "On our server: the open translation models of the Firefox browser, with our own list of WoW words, places and shorthand. Not ChatGPT, not Google.")
  W.Note(p, "Your privacy: only the words of a line are sent, not who wrote it. The server writes nothing down; it only remembers recent lines for a while, so the same line is not translated twice.")
  W.Note(p, "Languages: English, Russian, Chinese and Hungarian, each into the others. Machines make mistakes; tell us about odd ones.")
  local mine, out = { { key = "", label = "Same as UpsiUI" } }, { { key = "", label = "The one they use" } }
  for _, l in ipairs(T.Offers()) do
    table.insert(mine, { key = l[1], label = l[2] })
    table.insert(out, { key = l[1], label = l[2] })
  end
  W.Card(p, "Languages", { tip = "Which language you read, and which you write to others." })
  Drop("I read", nil, mine, "lang")
  Drop("I write to others in", "The one they use: the last other language heard from that player or in that channel.", out, "out")
  Chk("Other languages with my alphabet", "Hungarian for an English reader, for example. Off: only other alphabets, like Russian or Chinese.", "latin")
  W.Card(p, "What is translated", { tip = "Only the ticked kinds are listened to and sent to the translation service." })
  Chk("Say and yell", nil, "say")
  Chk("Channels", "General, Trade, World and the others.", "channel")
  Chk("Party", nil, "party")
  Chk("Raid", nil, "raid")
  Chk("Battleground", nil, "bg")
  Chk("Guild and officers", "Your guild's own chat would leave your PC: off unless you want it.", "guild")
  Chk("Whispers", "Private lines would leave your PC: off unless you want it.", "whisper")
  W.Card(p, "While you play", { tip = "How it shows and when it waits." })
  Chk("Rest in fights", "Public chat waits while you fight. Party, raid and whispers go on.", "rest")
  Chk("Chinese letters in chat", "The chat windows and typing boxes use the game's own font, which has Chinese, Japanese and Korean letters. Off: those lines show without them, the translation still comes.", "asian")
  Chk("Button at the typing box", "Turns what you typed into their language. You read it first; Enter sends it.", "button")
  W.Color(p, "Colour of translated lines", nil, function()
    local r, g, b, a = GetStringColor(S().color)
    return tonumber(r) or 1, tonumber(g) or 1, tonumber(b) or 1, tonumber(a) or 1
  end, function(r, g, b, a) S().color = string.format("%.2f,%.2f,%.2f,%.2f", r, g, b, a or 1) end, function() return T.DEFAULT.color end)
  W.Live(p, function() return "|cffffd100/translate|r words: the typing box opens with them in the other language" end)
end
