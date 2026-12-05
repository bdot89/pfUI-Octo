pfUI:RegisterModule("bigwigs", "vanilla:tbc", function ()
  -- pfUI Octo :: BigWigs support (5 Dec 2026, user: "Lets get full support and intergration for it in our menu").
  -- BigWigs (the Turtle fork, octowow.st/git/Hapto/Bigwigs) stays its own add-on, updated by its authors; nothing of it
  -- is copied. This file gives its timer bars pfUI Octo's look (optional, C.bigwigs.skin) and puts pfUI's bar texture
  -- in BigWigs' texture list. The options page (modules\bigwigs-options.lua) draws BigWigs' OWN settings tree
  -- (BigWigs.cmdtable, the one /bw uses), so new BigWigs settings show up in our menu without a pfUI update.
  local BW = {}
  pfUI.bigwigs = BW
  local function S() return C.bigwigs end

  -- the newest BigWigs (Hapto's, its .toc "## Version") pfUI knows of: raise it with a pfUI release when BigWigs moves on
  BW.NEWEST = "2.0.7"
  -- "2.0.5" older than "2.0.7"?
  function BW.Older(a, b)
    local pa, pb = {}, {}
    for n in string.gfind(tostring(a), "%d+") do table.insert(pa, tonumber(n)) end
    for n in string.gfind(tostring(b), "%d+") do table.insert(pb, tonumber(n)) end
    for i = 1, math.max(table.getn(pa), table.getn(pb)) do
      local x, y = pa[i] or 0, pb[i] or 0
      if x ~= y then return x < y end
    end
    return false
  end

  function BW.Here() return _G.BigWigs and _G.BigWigs.cmdtable and _G.AceLibrary and true or false end

  local skinned = {}
  local function Skin(f)
    if not f or skinned[f] then return end
    skinned[f] = true
    local tex = pfUI.media and pfUI.media["img:bar"]
    if f.statusbar then
      if tex then f.statusbar:SetStatusBarTexture(tex) end
      if CreateBackdrop then pcall(CreateBackdrop, f.statusbar, nil, true) end
    end
    if f.statusbarbg and tex then f.statusbarbg:SetStatusBarTexture(tex) end
    if f.icon then
      local nt = f.icon.GetNormalTexture and f.icon:GetNormalTexture()
      if nt then nt:SetTexCoord(.08, .92, .08, .92) end
      if CreateBackdrop then pcall(CreateBackdrop, f.icon, nil, true) end
    end
    local font = pfUI.font_default
    if font then
      if f.text then local _, size = f.text:GetFont() f.text:SetFont(font, size or 11, "OUTLINE") f.text:SetShadowOffset(0, 0) end
      if f.timertext then local _, size = f.timertext:GetFont() f.timertext:SetFont(font, size or 11, "OUTLINE") f.timertext:SetShadowOffset(0, 0) end
    end
  end

  -- every bar CandyBar holds that is not dressed yet (a handful at most)
  function BW.SkinBars()
    if S().skin ~= "1" then return end
    local ok, cb = pcall(AceLibrary, "CandyBar-2.2")
    if not ok or not cb or not cb.var or not cb.var.handlers then return end
    for _, h in pairs(cb.var.handlers) do
      if type(h) == "table" and h.frame then Skin(h.frame) end
    end
  end

  local hooked
  function BW.Hook()
    if hooked or not BW.Here() then return end
    hooked = true
    -- pfUI's bar texture in BigWigs' list (Bars > Texture)
    local ok, surface = pcall(AceLibrary, "Surface-1.0")
    if ok and surface and surface.Register and pfUI.media and pfUI.media["img:bar"] then
      pcall(surface.Register, surface, "pfUI Octo", pfUI.media["img:bar"])
    end
    -- (a bar's texture is set again on every start: dress it right after)
    local bars = _G.BigWigsBars
    if bars then
      for _, fn in ipairs({ "BigWigs_StartBar", "BigWigs_StartCounterBar" }) do
        local name = fn
        local orig = bars[name]
        if type(orig) == "function" then
          bars[name] = function(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17, a18, a19, a20)
            local r = orig(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17, a18, a19, a20)
            if S().skin == "1" then
              -- (a reused frame got BigWigs' texture back: dress it again)
              skinned = {}
              BW.SkinBars()
            end
            return r
          end
        end
      end
    end
  end

  -- ---------------------------------------------------------------- profiles
  -- (5 Dec 2026, user: "add more profiles and hover over explains what they do") one click sets BigWigs up for a role.
  -- They change BigWigs' own settings (the same ones its pages show) and never move your bars or messages, except
  -- Default, which puts everything back the way BigWigs ships.
  local function P(global) local m = _G[global] return m and m.db and m.db.profile end
  local function Mods(on, off)
    local bw = _G.BigWigs
    for _, n in ipairs(off or {}) do
      if bw:HasModule(n) and bw:IsModuleActive(n) then pcall(bw.ToggleModuleActive, bw, n, false) end
    end
    for _, n in ipairs(on or {}) do
      if bw:HasModule(n) and not bw:IsModuleActive(n) then pcall(bw.ToggleModuleActive, bw, n, true) end
    end
  end
  local function Set(global, t)
    local p = P(global)
    if not p then return end
    for k, v in pairs(t) do p[k] = v end
  end
  local NOISE = { "MageTools", "Tranq", "Zombie Food", "Target Monitor", "Threat", "Resist Check", "RaidOfficer", "Combat Announcement" }
  local CORE = { "Bars", "Messages", "Colors", "Sounds", "BossBlock", "Common Auras", "WarningSign", "Range", "Proximity" }
  local function Rescale()
    local m = _G.BigWigsMessages
    local p = P("BigWigsMessages")
    if m and m.msgframe and p and p.scale then m.msgframe:SetScale(p.scale) end
  end

  BW.PROFILES = {
    { key = "default", label = "Default",
      tip = "BigWigs as it ships: its own bar size, flashes, messages and warning sign, every plugin on, and the bars and messages back in their starting spots.",
      apply = function()
        for _, g in ipairs({ "BigWigsBars", "BigWigsMessages", "BigWigsWarningSign", "BigWigsBossBlock" }) do
          local m = _G[g]
          if m and m.db and m.db.profile and m.defaultDB then
            for k in pairs(m.db.profile) do m.db.profile[k] = nil end
            for k, v in pairs(m.defaultDB) do m.db.profile[k] = v end
          end
        end
        Mods(CORE, nil)
        local bw = _G.BigWigs
        if _G.BigWigsBars and _G.BigWigsBars.ResetAnchor then pcall(_G.BigWigsBars.ResetAnchor, _G.BigWigsBars) end
        if _G.BigWigsMessages and _G.BigWigsMessages.ResetAnchor then pcall(_G.BigWigsMessages.ResetAnchor, _G.BigWigsMessages) end
        Rescale()
        if bw then bw:Print("pfUI Octo: Default profile.") end
      end },
    { key = "healer", label = "Healer",
      tip = "BigWigs' own healer set-up: slim bars, no screen flashes or jumping bars, tank and healing cooldowns kept, raid chat spam and the request buttons hidden, damage-dealer tools (threat, tranq, mage tools) off. It moves the bars to BigWigs' healer spot.",
      apply = function() local bw = _G.BigWigs if bw and bw.OptimizeHealerProfile then bw:OptimizeHealerProfile() end end },
    { key = "tank", label = "Tank",
      tip = "Big, easy-to-catch timers: urgent bars grow, jump to their own spot and flash; a big, solid warning sign; threat and target monitor on so you see who is pulling; tank cooldowns (Shield Wall, Last Stand, Challenging Shout) announced.",
      apply = function()
        Set("BigWigsBars", { scale = 1.0, emphasize = true, emphasizeMove = true, emphasizeFlash = true, emphasizeScale = 1.3 })
        Set("BigWigsWarningSign", { scale = 1.0, alpha = 1.0 })
        Set("BigWigsMessages", { scale = 1.1, usecolors = true })
        Set("BigWigsCommonAuras", { shieldwall = true, laststand = true, challengingshout = true, challengingroar = true, lifegivinggem = true })
        Mods({ "Threat", "Target Monitor" }, { "MageTools", "Tranq", "Zombie Food" })
        Mods(CORE, nil)
        Rescale()
      end },
    { key = "dps", label = "Damage dealer",
      tip = "Compact bars with the urgent ones growing but not flashing, threat on so you can stop before you pull, range and proximity checks on for spread-out fights, the warning sign a little smaller.",
      apply = function()
        Set("BigWigsBars", { scale = .9, emphasize = true, emphasizeMove = true, emphasizeFlash = false, emphasizeScale = 1.15 })
        Set("BigWigsWarningSign", { scale = .8, alpha = .85 })
        Set("BigWigsMessages", { scale = 1.0, usecolors = true })
        Mods({ "Threat", "Range", "Proximity" }, { "RaidOfficer", "Combat Announcement" })
        Mods(CORE, nil)
        Rescale()
      end },
    { key = "leader", label = "Raid leader",
      tip = "Everything on: big bars and messages, flashes, raid officer tools, combat announcements, resist checks, target monitor and threat, so you see what the whole raid needs to hear.",
      apply = function()
        Set("BigWigsBars", { scale = 1.0, emphasize = true, emphasizeMove = true, emphasizeFlash = true, emphasizeScale = 1.2 })
        Set("BigWigsWarningSign", { scale = 1.0, alpha = 1.0 })
        Set("BigWigsMessages", { scale = 1.1, usecolors = true })
        Mods(NOISE, { "Zombie Food" })
        Mods(CORE, nil)
        Rescale()
      end },
    { key = "quiet", label = "Quiet",
      tip = "The least on your screen: small bars that never flash or jump, smaller messages, a faint warning sign, raid chat spam hidden and the extra plugins off. Boss timers and warnings still show.",
      apply = function()
        Set("BigWigsBars", { scale = .8, emphasize = true, emphasizeMove = false, emphasizeFlash = false, emphasizeScale = 1.05 })
        Set("BigWigsWarningSign", { scale = .6, alpha = .6 })
        Set("BigWigsMessages", { scale = .8, usecolors = true })
        Set("BigWigsBossBlock", { hideraidchat = true, hideraidwarnchat = true, hideraidwarn = true, hideraidsay = true, hidetells = true })
        Mods(nil, NOISE)
        Rescale()
      end },
  }
  function BW.Apply(key)
    if not BW.Here() then return end
    local bw = _G.BigWigs
    if bw.IsActive and not bw:IsActive() and bw.ToggleActive then bw:ToggleActive(true) end
    for _, pr in ipairs(BW.PROFILES) do
      if pr.key == key then
        local fine, err = pcall(pr.apply)
        if not fine then DEFAULT_CHAT_FRAME:AddMessage("|cff33ccffpfUI Octo|r: BigWigs profile failed: " .. tostring(err)) return end
        S().profile = key
        if key ~= "healer" and key ~= "default" then
          DEFAULT_CHAT_FRAME:AddMessage("|cff33ccffpfUI Octo|r: BigWigs set up for |cffffd100" .. pr.label .. "|r. Test bars shows the result.")
        end
      end
    end
  end

  -- BigWigs' module named like its plugin (Bars, Messages ...)
  function BW.Event(evt)
    if BW.Here() and _G.BigWigs.TriggerEvent then pcall(_G.BigWigs.TriggerEvent, _G.BigWigs, evt) end
  end

  local f = CreateFrame("Frame")
  f:RegisterEvent("PLAYER_ENTERING_WORLD")
  f:RegisterEvent("ADDON_LOADED")
  f:SetScript("OnEvent", function()
    if event == "ADDON_LOADED" and arg1 ~= "BigWigs" then return end
    BW.Hook()
  end)
  BW.Hook()
end)
