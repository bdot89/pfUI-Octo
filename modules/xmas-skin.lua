pfUI:RegisterModule("xmas-skin", "vanilla:tbc", function ()
  -- pfUI Octo :: the Christmas skin of the options window (10 Dec 2026, user's picture: "just add this as our main skin
  -- ... Make the xmas lights flash like xmas lights do slowly"). The only window skin; the earlier painted frames are in
  -- docs\parked\old-frames. Runs before octo-options.lua, which builds the window with these parts:
  --   X.Frame(f)           the picture round the window, the solid parts you drag it by, the lights
  --   X.Button(b, w, icon) a plain button made into a red and gold one
  --   X.At(frame, x, y)    puts something on the picture, in the picture's own pixels
  --   X.Header(bar)        players online and the server's time
  -- Pictures: img\xmas, made by tools\MakeXmasArt.ps1 from docs\src\xmas-skin.png (1024 x 1024). Its opening is
  -- x 50-974, y 174-940; the window (1080 wide) fills it exactly. Fixed numbers only, nothing measured in game.
  local B = pfUI.octoui
  local W = B and B.W
  if not W then return end
  local K = W.C
  local PATH = "Interface\\AddOns\\pfUI\\img\\xmas\\"

  local X = { PATH = PATH, L = 50, T = 174, R = 974, B = 940, WIDTH = 1080 }
  pfUI.xmas = X
  X.FS = X.WIDTH / (X.R - X.L)
  X.HEIGHT = math.floor((X.B - X.T) * X.FS + .5)
  local FS = X.FS

  -- ---------------------------------------------------------------- the lights
  -- every bulb in the picture { x, y, 1 = a pale blue one }, in order round the window. In frame.tga they are unlit;
  -- each gets a light over it here.
  X.BULBS = {
    { 20, 218 }, { 41, 224 }, { 33, 205 }, { 32, 165 }, { 38, 152 }, { 24, 144 }, { 101, 90 }, { 138, 100 }, { 152, 89 },
    { 165, 91 }, { 182, 100, 1 }, { 210, 107 }, { 223, 97 }, { 233, 115 }, { 256, 117 }, { 282, 115 }, { 304, 108 },
    { 321, 99 }, { 360, 106 }, { 364, 94 }, { 370, 77 }, { 393, 51 }, { 403, 76 }, { 410, 103 }, { 441, 73 }, { 470, 123 },
    { 554, 124 }, { 611, 69 }, { 635, 69, 1 }, { 644, 107 }, { 701, 99 }, { 719, 109 }, { 741, 116 }, { 767, 118 },
    { 790, 115 }, { 800, 97 }, { 813, 107 }, { 841, 100, 1 }, { 857, 91 }, { 870, 91 }, { 886, 99 }, { 899, 85 },
    { 910, 91 }, { 997, 144 }, { 981, 150 }, { 990, 165 }, { 984, 199 }, { 1002, 219 }, { 981, 219 }, { 988, 876 },
    { 982, 896 }, { 1000, 924 }, { 991, 936 }, { 990, 948 }, { 939, 1001 }, { 921, 986 }, { 902, 998 }, { 875, 993 },
    { 836, 1000 }, { 791, 996 }, { 231, 996 }, { 186, 1000 }, { 148, 993 }, { 119, 998 }, { 101, 986 }, { 84, 1001 },
    { 31, 949 }, { 32, 933 }, { 40, 896 },
  }
  local WARM, BLUE = { 1, .78, .36 }, { .45, .75, 1 }
  local PARTY = { { 1, .22, .16 }, { .3, 1, .35 }, { 1, .78, .3 }, { .35, .6, 1 } }
  -- C.art.xmaslights: how they flash; seconds from bright to bright (0 = always lit)
  X.SPEED = { slow = 5, faster = 2.5, steady = 0 }
  -- how bright a bulb of group 0-2 is at time t: the three groups fade one after the other, like a string of lights
  function X.Glow(t, group, period)
    if not period or period <= 0 then return .85 end
    local v = (1 + math.sin(6.2832 * (t / period + group / 3))) / 2
    v = v * v * (3 - 2 * v)
    return .08 + .92 * v
  end
  function X.PaintLights()
    local h = X.lights
    if not h then return end
    local mode = C.art and C.art.xmaslights or "faster"
    if mode == "off" then h:Hide() return end
    h.period = X.SPEED[mode] or X.SPEED.slow
    for i, t in ipairs(h.bulbs) do
      local c = t.blue and BLUE or WARM
      if C.art and C.art.xmascolor == "party" then c = PARTY[math.mod(i, 4) + 1] end
      t:SetVertexColor(c[1], c[2], c[3], 1)
    end
    h.at = nil
    h:Show()
  end
  local function Lights(art)
    local h = CreateFrame("Frame", nil, art)
    h:SetAllPoints(art)
    h:SetFrameLevel(art:GetFrameLevel() + 3)
    h.bulbs = {}
    for i, b in ipairs(X.BULBS) do
      local t = h:CreateTexture(nil, "OVERLAY")
      t:SetTexture(PATH .. "glow")
      t:SetBlendMode("ADD")
      t:SetWidth(40 * FS)
      t:SetHeight(40 * FS)
      t:SetPoint("CENTER", art, "TOPLEFT", (b[1] + .5) * FS, -(b[2] + .5) * FS)
      t.blue, t.group = b[3] == 1, math.mod(i, 3)
      table.insert(h.bulbs, t)
    end
    -- (runs only while the window is open; three brightnesses worked out, 25 times a second)
    local g = {}
    h:SetScript("OnUpdate", function()
      local now = GetTime()
      if (this.at or 0) > now then return end
      this.at = now + (this.period > 0 and .04 or 1)
      for n = 0, 2 do g[n] = X.Glow(now, n, this.period) end
      for _, t in ipairs(this.bulbs) do t:SetAlpha(g[t.group]) end
    end)
    X.lights = h
    X.PaintLights()
  end

  -- ---------------------------------------------------------------- the frame
  -- x, y on the picture -> an anchor on the window's art
  function X.At(frame, x, y, point)
    frame:ClearAllPoints()
    frame:SetPoint(point or "CENTER", X.art, "TOPLEFT", x * FS, -y * FS)
  end

  function X.Frame(f)
    local art = CreateFrame("Frame", nil, f)
    X.art = art
    art:SetFrameLevel(f:GetFrameLevel() + 8)
    art:SetWidth(1024 * FS)
    art:SetHeight(1024 * FS)
    art:SetPoint("TOPLEFT", f, "TOPLEFT", -X.L * FS, X.T * FS)
    -- four pictures of 512 x 512 (10 Dec 2026): the game unpacks every picture into one 512 x 512 buffer without a check,
    -- so the one of 1024 x 1024 crashed it (#132 at 004492E5) unless ClassicAPI or DucielPerf made that buffer bigger.
    -- Each shows 510 of its 512; the 1 px round it is its neighbour's, so no seam shows.
    for i = 0, 3 do
      local col, row = math.mod(i, 2), math.floor(i / 2)
      local tex = art:CreateTexture(nil, "ARTWORK")
      tex:SetTexture(PATH .. "frame" .. (i + 1))
      tex:SetTexCoord(1 / 512, 511 / 512, 1 / 512, 511 / 512)
      tex:SetWidth(510 * FS)
      tex:SetHeight(510 * FS)
      tex:SetPoint("TOPLEFT", art, "TOPLEFT", (2 + col * 510) * FS, -(6 + row * 510) * FS)
    end
    -- the pages' dark green, on the window's lowest frame so everything draws over it; O:ApplyAlpha fades it
    local low = f.backdrop or f
    local bg = low:CreateTexture(nil, "BORDER")
    bg:SetTexture(PATH .. "bg")
    bg:SetAllPoints(f)
    X.bg = bg
    -- the art covers the pages too, so it takes no mouse itself; these solid parts do (you drag the window by them)
    local parts = {}
    local function Part(key, x1, y1, x2, y2)
      local p = CreateFrame("Frame", nil, art)
      p:SetFrameLevel(art:GetFrameLevel() + 1)
      p:SetPoint("TOPLEFT", art, "TOPLEFT", x1 * FS, -y1 * FS)
      p:SetWidth((x2 - x1) * FS)
      p:SetHeight((y2 - y1) * FS)
      p:EnableMouse(true)
      p:RegisterForDrag("LeftButton")
      p:SetScript("OnDragStart", function() f:StartMoving() end)
      p:SetScript("OnDragStop", function() f:StopMovingOrSizing() end)
      p:SetScript("OnHide", function() f:StopMovingOrSizing() end)
      parts[key] = p
    end
    Part("top", 28, 82, 996, 174)
    Part("crest", 345, 12, 690, 82)
    Part("left", 28, 174, 50, 940)
    Part("right", 974, 174, 996, 940)
    Part("bottom", 28, 940, 996, 998)
    X.parts = parts
    Lights(art)
    return art, parts
  end

  -- the picture's own X at the top right, made to work: a light comes on over it
  function X.Close(f, fn)
    local b = CreateFrame("Button", nil, f)
    b:SetFrameLevel(f:GetFrameLevel() + 20)
    b:SetWidth(30 * FS)
    b:SetHeight(30 * FS)
    X.At(b, 981, 96)
    local hl = b:CreateTexture(nil, "HIGHLIGHT")
    hl:SetTexture(PATH .. "glow")
    hl:SetBlendMode("ADD")
    hl:SetVertexColor(1, .6, .3, .8)
    hl:SetWidth(52 * FS)
    hl:SetHeight(52 * FS)
    hl:SetPoint("CENTER", b, "CENTER", 0, 0)
    b:SetScript("OnClick", fn)
    return b
  end

  -- ---------------------------------------------------------------- buttons
  -- button.tga: 180 x 60 used in 256 x 64, the corner ornaments in its 40 px ends. w = width in picture px.
  -- The picture and the words are one group in the middle of the button, clear of the corner ornaments.
  function X.Fit(b, top)
    local pw, gap = b.pic and b.pic:GetWidth() or 0, b.pic and 6 or 0
    local room = (b:GetWidth() or 60) - 24 - pw - gap
    local size = top or 13
    while true do
      W.Font(b.label, size)
      if size <= 8 or (b.label:GetStringWidth() or 0) <= room then break end
      size = size - 1
    end
    if b.pic then
      local tw = b.label:GetStringWidth() or 0
      b.pic:ClearAllPoints()
      b.pic:SetPoint("LEFT", b, "CENTER", -math.floor((pw + gap + tw) / 2 + .5), 0)
      b.label:ClearAllPoints()
      b.label:SetPoint("LEFT", b.pic, "RIGHT", gap, 0)
    end
    return size
  end
  -- buttons side by side wear one letter size: the largest that fits them all
  function X.FitAll(list)
    local low = 13
    for _, b in ipairs(list) do low = math.min(low, X.Fit(b, low)) end
    for _, b in ipairs(list) do X.Fit(b, low) end
  end
  function X.Button(b, w, icon, tall, pic)
    local h = tall or 31 * FS
    b:SetWidth(w * FS)
    b:SetHeight(h)
    b:SetBackdrop(nil)
    for _, r in ipairs({ b:GetRegions() }) do
      if r.GetDrawLayer and r:GetDrawLayer() == "HIGHLIGHT" then r:SetAlpha(0) end
    end
    b:SetScript("OnMouseDown", nil)
    b:SetScript("OnMouseUp", nil)
    local cap = 40 * h / 60
    local function Skin(layer, add, host)
      local function Slice(a, z)
        local t = (host or b):CreateTexture(nil, layer)
        t:SetTexture(PATH .. "button")
        t:SetTexCoord(a / 256, z / 256, 0, 60 / 64)
        if add then t:SetBlendMode("ADD") t:SetVertexColor(.6, .5, .4, 1) end
        return t
      end
      local l, m, r = Slice(0, 40), Slice(40, 140), Slice(140, 180)
      l:SetWidth(cap)
      l:SetPoint("TOPLEFT", b, "TOPLEFT", 0, 0)
      l:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 0, 0)
      r:SetWidth(cap)
      r:SetPoint("TOPRIGHT", b, "TOPRIGHT", 0, 0)
      r:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 0, 0)
      m:SetPoint("TOPLEFT", l, "TOPRIGHT", 0, 0)
      m:SetPoint("BOTTOMRIGHT", r, "BOTTOMLEFT", 0, 0)
    end
    b.Skin = Skin
    Skin("BACKGROUND")
    Skin("HIGHLIGHT", true)
    if icon then
      b.pic = b:CreateTexture(nil, "ARTWORK")
      b.pic:SetTexture(PATH .. "ic-" .. icon)
      b.pic:SetWidth(pic or 17)
      b.pic:SetHeight(pic or 17)
    end
    b.label:SetTextColor(1, .95, .86)
    X.Fit(b)
    return b
  end

  -- a slider whose knob is a snowflake on a gold rail
  function X.Slider(s)
    s:SetThumbTexture(PATH .. "flake")
    local th = s:GetThumbTexture()
    if th then
      th:SetWidth(20)
      th:SetHeight(20)
      th:SetVertexColor(1, 1, 1, 1)
    end
    W.FillToThumb(s)
  end

  -- ---------------------------------------------------------------- online, server time
  -- Players online comes from the server's own ".server info" (a command every player may use; our realm bots ask it
  -- every few minutes): asked when the window opens, at most every 5 minutes, its answer kept out of the chat.
  X.ASK = 300
  local HIDE = { "players online", "online players", "server uptime", "no such command", "core revision" }
  function X.Reply(text)
    if not X.wait or GetTime() > X.wait or type(text) ~= "string" then return nil end
    local low = string.lower(text)
    local _, _, n = string.find(low, "players online:?%s*(%d+)")
    if n then
      X.online = tonumber(n)
      if X.PaintHeader then X.PaintHeader() end
    end
    if string.find(low, "no such command", 1, true) then X.noInfo = true end
    for _, p in ipairs(HIDE) do if string.find(low, p, 1, true) then return true end end
    return nil
  end
  -- every chat window hands its events to ChatFrame_OnEvent by name, so this one wrap covers them all
  if type(_G.ChatFrame_OnEvent) == "function" then
    local orig = _G.ChatFrame_OnEvent
    _G.ChatFrame_OnEvent = function(ev, a2, a3, a4, a5)
      if X.wait and (ev or event) == "CHAT_MSG_SYSTEM" and X.Reply(arg1) then return end
      return orig(ev, a2, a3, a4, a5)
    end
  end
  function X.AskOnline()
    local now = GetTime()
    if X.noInfo or (X.asked and now - X.asked < X.ASK) then return end
    X.asked, X.wait = now, now + 8
    SendChatMessage(".server info", "SAY")
  end
  function X.Thousands(n)
    local s = tostring(n)
    local _, _, a, b = string.find(s, "^(%d+)(%d%d%d)$")
    return a and (a .. "," .. b) or s
  end
  function X.Header(bar)
    local function Pair(x, cap)
      local c = W.Font(bar:CreateFontString(nil, "OVERLAY"), 11, K.accent[1], K.accent[2], K.accent[3])
      X.At(c, x, 141, "LEFT")
      c:SetText(cap)
      local v = W.Font(bar:CreateFontString(nil, "OVERLAY"), 17, 1, 1, 1)
      X.At(v, x, 156, "LEFT")
      return v
    end
    local online, clock = Pair(103, "ONLINE:"), Pair(203, "SERVER TIME:")
    -- the painted watch tells the server's time (10 Dec 2026, user): its painted hands are off frame1.tga, these two turn
    -- (tools\MakeWatchHands.pl). The square is the hand's picture cut to 1 / sqrt 2, so a turned one stays inside it.
    local function Hand(pic)
      local t = bar:CreateTexture(nil, "OVERLAY")
      t:SetTexture(PATH .. pic)
      t:SetWidth(22 * .7071 * FS)
      t:SetHeight(22 * .7071 * FS)
      X.At(t, 183.4, 149.2)
      return t
    end
    X.hands = { Hand("hand-hour"), Hand("hand-minute") }
    function X.Turn(t, deg)
      local c, s = math.cos(math.rad(deg)) * .35355, math.sin(math.rad(deg)) * .35355
      t:SetTexCoord(.5 - c - s, .5 + s - c, .5 - c + s, .5 + s + c, .5 + c - s, .5 - s - c, .5 + c + s, .5 - s + c)
    end
    function X.Watch(h, m)
      if X.watchAt == h * 60 + m then return end
      X.watchAt = h * 60 + m
      X.Turn(X.hands[1], (math.mod(h, 12) + m / 60) * 30)
      X.Turn(X.hands[2], m * 6)
    end
    function X.PaintHeader()
      online:SetText(X.online and X.Thousands(X.online) or "--")
      local h, m = GetGameTime()
      h, m = tonumber(h) or 0, tonumber(m) or 0
      clock:SetText(string.format("%02d:%02d", h, m))
      X.Watch(h, m)
    end
    local tick = CreateFrame("Frame", nil, bar)
    tick:SetScript("OnShow", function() X.AskOnline() X.PaintHeader() end)
    tick:SetScript("OnUpdate", function()
      if (this.at or 0) > GetTime() then return end
      this.at = GetTime() + 1
      X.AskOnline()
      X.PaintHeader()
    end)
    X.PaintHeader()
  end
end)
