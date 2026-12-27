-- UpsiUI: the talents page of the game's inspect window (26 Dec 2026, Лев: InspectTalentsFrame.lua:34).
-- modules\turtle-wow.lua's own lines, with a stand-in for the game's file that asks what the real one asks. Run by tests\run.lua.
-- PFUI_INSPECTFILE = the game's real InspectTalentsFrame.lua (out of patch-4.mpq): used instead of the stand-in;
-- PFUI_INSPECTDATA = its real Turtle_TalentsData.lua: all nine classes are tried.
local ok = rawget(_G, "octo_ok") or ok
local h = io.open((rawget(_G, "octo_dir") or ".") .. "/modules/turtle-wow.lua", "r")
local src = string.gsub(h:read("*a"), "\r", "")
h:close()
local _, _, body = string.find(src, "(HookAddonOrVariable%(\"Blizzard_InspectUI\", function%(%)\n    local show.-\n  end%))")
ok(body, "turtle-wow.lua: the talents page's guard is there")
if body then
  local who, sent, hidden, visible, player = nil, 0, 0, true, true
  local queue, said = {}, {}
  local CLASS = { Anna = "MAGE", Odd = "TINKER", Dru = "DRUID", Lock = "WARLOCK" }
  local E = { string = string, table = table, type = type, pairs = pairs, ipairs = ipairs, tonumber = tonumber, tostring = tostring,
    strfind = string.find, format = string.format, IsAddOnLoaded = function() return 1 end,
    UnitName = function() return who end, UnitClass = function() if who then return CLASS[who], CLASS[who] end end,
    UnitExists = function() return who and 1 end, UnitIsPlayer = function() return who and player and 1 end,
    T = setmetatable({}, { __index = function(_, k) return k end }),
    QueueFunction = function(f) table.insert(queue, f) end,
    DEFAULT_CHAT_FRAME = { AddMessage = function(_, m) table.insert(said, m) end },
    InspectTalentsFrame = { IsVisible = function() return visible end },
    SendAddonMessage = function() sent = sent + 1 end, CreateFrame = function() return {} end,
    TWTalentFrame = { Show = function() end, Hide = function() hidden = hidden + 1 end } }
  local three = { { name = "A" }, { name = "B" }, { name = "C" } }
  local list = { MAGE = three, DRUID = three, WARLOCK = three }
  E.Turtle_TalentsData = list
  E._G = E
  local real = os.getenv("PFUI_INSPECTFILE")
  local game = real and assert(loadfile(real)) or assert(loadstring([[
    local loadedFor = ""
    function InspectTalentsFrame_OnShow()
      if loadedFor ~= UnitName("target") then
        local _, class = UnitClass("target")
        local a = Turtle_TalentsData[class][1].name
        SendAddonMessage("x", "INSTalentShow", "GUILD")
      else
        TWTalentFrame:Show()
      end
    end]]))
  setfenv(game, E)()
  -- one turn of the queue: how many were waiting
  local function Turn()
    local q = queue
    queue = {}
    for _, f in ipairs(q) do f() end
    return table.getn(q)
  end
  local function Open() return pcall(E.InspectTalentsFrame_OnShow) end

  ok(not Open(), "the game's own talents page fails with no target")
  E.HookAddonOrVariable = function(_, f) f() end
  setfenv(assert(loadstring(body)), E)()
  ok(Open() and sent == 0 and hidden == 1, "no target: no error, nothing asked, no old talents left on the page")
  ok(table.getn(queue) == 0 and table.getn(said) == 0, "no target: nothing keeps running, nothing in the chat")

  for _, n in ipairs({ "Anna", "Dru", "Lock" }) do
    who = n
    local was = sent
    ok(Open() and sent == was + 1 and table.getn(queue) == 0, CLASS[n] .. " as the target: the talents are asked for as before")
  end

  -- a druid whose class is not known yet: asked again, and the page fills as soon as it is
  who, CLASS.Dru = "Dru", nil
  local was = sent
  ok(Open() and sent == was and table.getn(queue) == 1, "a target without a class yet: no error, asked again")
  Open()
  ok(table.getn(queue) == 1, "opened twice: still one waiting")
  Turn()
  CLASS.Dru = "DRUID"
  Turn()
  ok(sent == was + 1 and table.getn(queue) == 0 and table.getn(said) == 0, "the class came: the talents are asked for, nothing in the chat")

  -- one that never comes: it stops by itself and says so once
  local function Never() Open() local n = 0 while table.getn(queue) > 0 and n < 50 do n = n + 1 Turn() end return n end
  who = "Odd"
  was = sent
  ok(Never() == 5 and sent == was, "a class the game has no talents for: five more tries, then it stops")
  ok(table.getn(said) == 1 and string.find(said[1], "class TINKER, TINKER, list 3.", 1, true), "the chat says what is missing")
  Never()
  ok(table.getn(said) == 1, "said once, not every time")
  Open()
  visible = false
  Turn()
  ok(table.getn(queue) == 0, "the window closed: no more tries")
  visible = true
  player = false
  Open()
  ok(table.getn(queue) == 0, "a creature as the target: no more tries")
  player = true
  E.Turtle_TalentsData = nil
  ok(Open(), "no talent list at all: no error")
  Never()

  local data = os.getenv("PFUI_INSPECTDATA")
  if data then
    setfenv(assert(loadfile(data)), E)()
    for _, c in ipairs({ "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" }) do
      who, CLASS["T" .. c] = "T" .. c, c
      was = sent
      ok(Open() and sent == was + 1, "the game's own list: " .. c)
    end
  end
end
