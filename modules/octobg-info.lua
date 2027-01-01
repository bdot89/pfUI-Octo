if UpsiUI_Skip then return end pfUI:RegisterModule("octobg-info", "vanilla:tbc", function ()
  -- UpsiUI :: the OctoBG page for players who do not run OctoBG (1 Jan 2027, user: "if people dont have it installed when
  -- they click the tab it shows them full instructions and what they are missing out on with the octobg features").
  -- With OctoBG running its own file (OctoBG\modules\UpsiPage.lua) fills this section with its settings and nothing of
  -- this page is made; whichever of the two comes second, pfUI.octobgInfo.Remove() takes this one out.
  local OU = pfUI.octoui
  local W, O = OU and OU.W, OU and OU.Options
  if not W or not O or not O.AddPage then return end
  local K = W.C
  local R = {}
  pfUI.octobgInfo = R

  R.NAME, R.PAGE = "OctoBG", "octobginfo"
  R.ZIP = "https://github.com/bdot89/OctoBG/releases/latest"
  R.GIT = "https://github.com/bdot89/OctoBG"
  R.INSTALLER = "https://github.com/bdot89/OctoInstaller/releases/latest"

  -- "on", "old" (runs, but from before it had pages in this window), "off" (in the list, not ticked), "none"
  function R.State()
    if type(rawget(_G, "OctoBG")) == "table" then return OctoBG.UpsiPage and "on" or "old" end
    if type(GetAddOnInfo) ~= "function" then return "none" end
    local name, _, _, enabled = GetAddOnInfo(R.NAME)
    if not name then return "none" end
    return enabled and enabled ~= 0 and "on" or "off"
  end

  -- the power sign in the sidebar: the add-on itself, like BigWigs
  O.POWERCUSTOM[R.NAME] = { function()
    local s = R.State()
    if s == "none" then return false end
    if type(GetAddOnInfo) ~= "function" then return true end
    local name, _, _, enabled = GetAddOnInfo(R.NAME)
    return name ~= nil and enabled and enabled ~= 0 and true or false
  end, function(v)
    if R.State() == "none" then return end
    if v then EnableAddOn(R.NAME) else DisableAddOn(R.NAME) end
    pfUI.gui.settingChanged = true
  end }
  O.TAGS[R.NAME] = function()
    local s = R.State()
    return s == "none" and "not installed" or s == "old" and "new version" or nil
  end
  O.TAGTIPS[R.NAME] = {
    ["not installed"] = "OctoBG is not installed: this page shows what it does and how to get it.",
    ["new version"] = "Your OctoBG is old: update it to get its settings here.",
  }

  if R.State() == "on" and OctoBG then return end

  R.FEATURES = {
    { "INV_Misc_Map_01", "Enemy map", "Every enemy your team can see on the battleground map, in class colours." },
    { "Ability_Hunter_SniperShot", "Radar", "Enemies round you with direction and distance, flag carriers too." },
    { "INV_Misc_Eye_01", "Enemy list", "Who is near, their health, distance and cooldowns. Click to target." },
    { "INV_BannerPVP_02", "Score and winner", "Score, bases and time left, and who wins if nothing changes." },
    { "INV_BannerPVP_01", "Flag carriers", "Both carriers with health and place. One click targets them." },
    { "INV_Misc_PocketWatch_01", "Timers", "Bases about to turn, the next graveyard wave, the start of the game." },
    { "Ability_Warrior_BattleShout", "Base calls", "One click tells your team how many are coming, and where." },
    { "Spell_Frost_IceShock", "Enemy cooldowns", "What they have used and when it is back, on bars and nameplates." },
    { "Spell_Shadow_ShadowBolt", "Cast warnings", "Who is casting at you, and an arrow to where it comes from." },
    { "Ability_Stealth", "Stealth alert", "A warning when a rogue or druid near you goes into stealth." },
    { "INV_Misc_Spyglass_03", "3D battlefield and replay", "Watch the whole fight from above, live or afterwards." },
    { "Ability_DualWield", "World PvP", "Enemy players near you while you quest, and a Kill On Sight list." },
  }

  local function Tiles(p)
    local n, cols = table.getn(R.FEATURES), 3
    local box = W.Box(p, math.ceil(n / cols) * 66 + 10)
    local w = math.floor(((box:GetWidth() or 600) - 10) / cols)
    for i = 1, n do
      local d = R.FEATURES[i]
      local f = CreateFrame("Frame", nil, box)
      f:SetWidth(w - 8)
      f:SetHeight(58)
      f:SetPoint("TOPLEFT", box, "TOPLEFT", 5 + math.mod(i - 1, cols) * w, -5 - math.floor((i - 1) / cols) * 66)
      local wash = f:CreateTexture(nil, "BACKGROUND")
      wash:SetTexture(1, 1, 1, .04)
      wash:SetAllPoints(f)
      local ic = f:CreateTexture(nil, "ARTWORK")
      ic:SetTexture("Interface\\Icons\\" .. d[1])
      ic:SetTexCoord(.08, .92, .08, .92)
      ic:SetWidth(38)
      ic:SetHeight(38)
      ic:SetPoint("LEFT", f, "LEFT", 10, 0)
      local t = W.Font(f:CreateFontString(nil, "OVERLAY"), 13, 1, .82, .2)
      t:SetPoint("TOPLEFT", ic, "TOPRIGHT", 10, 1)
      t:SetText(d[2])
      local s = W.Font(f:CreateFontString(nil, "OVERLAY"), 11, .75, .77, .8)
      s:SetPoint("TOPLEFT", t, "BOTTOMLEFT", 0, -3)
      s:SetWidth(w - 8 - 70)
      s:SetJustifyH("LEFT")
      s:SetText(d[3])
    end
  end

  -- a link to copy: the game cannot open a browser
  local function Link(p, label, url)
    local row = W.Row(p, 26, 0, 6)
    local fs = W.Font(row:CreateFontString(nil, "OVERLAY"), 12, 1, .82, .2)
    fs:SetPoint("LEFT", row, "LEFT", 4, 0)
    fs:SetWidth(150)
    fs:SetJustifyH("LEFT")
    fs:SetText(label)
    local eb = W.EditBox(row, 400)
    eb:SetPoint("LEFT", row, "LEFT", 160, 0)
    eb:SetText(url)
    eb:SetScript("OnEditFocusGained", function() this:HighlightText() end)
    eb:SetScript("OnTextChanged", function() if this:GetText() ~= url then this:SetText(url) this:HighlightText() end end)
    eb:SetScript("OnEscapePressed", function() this:ClearFocus() end)
    local said = W.Font(row:CreateFontString(nil, "OVERLAY"), 12, .4, .87, .4)
    local b = W.Button(row, "Copy link", 92, 22)
    b:SetPoint("LEFT", eb, "RIGHT", 8, 0)
    said:SetPoint("LEFT", b, "RIGHT", 10, 0)
    b:SetScript("OnClick", function()
      eb:SetFocus()
      eb:HighlightText()
      local lc = pfUI.api.libclient
      said:SetText(lc and lc.Copy(url, true) and "Copied." or "Press Ctrl+C")
    end)
    table.insert(R.links, { box = eb, copy = b, said = said })
  end

  function R.Build(p)
    local state = R.State()
    R.links = {}
    W.Heading(p, "OctoBG", { about = "OctoBG is a separate add-on by the maker of UpsiUI: everything for battlegrounds and world PvP. It is free. With it "
      .. "installed this section holds its settings." })
    if state == "off" then
      W.Card(p, "OctoBG is switched off", { basic = true })
      W.Note(p, "It is installed, but not ticked in your add-on list.", 0, true)
      W.Buttons(p, { { "Switch it on and reload", function()
        EnableAddOn(R.NAME)
        ReloadUI()
      end, 190, "Ticks OctoBG in the add-on list and reloads the game's windows." } })
    elseif state == "old" then
      W.Card(p, "Your OctoBG needs an update", { basic = true })
      W.Note(p, "It works, but a newer version puts all its settings into this section, with ready setups.", 0, true)
      W.Buttons(p, { { "Open OctoBG's own options", function()
        pfUI.gui:Hide()
        if SlashCmdList.OCTOBG then SlashCmdList.OCTOBG("") end
      end, 190, "OctoBG's own window. Also: /obg" } })
    else
      W.Card(p, "OctoBG is not installed", { basic = true })
      W.Note(p, "|cffffd100Know where every enemy is before they reach you.|r OctoBG is our add-on for battlegrounds and world PvP. "
        .. "It is free, it takes UpsiUI's look, and its settings appear right here once it is installed.", 0, true)
    end
    if state ~= "old" then
      W.Card(p, state == "off" and "What it does" or "What you are missing", { basic = true })
      Tiles(p)
    end
    if state ~= "off" then
      W.Card(p, state == "old" and "How to update it" or "How to install it", { basic = true, tip = "Pick one of the three ways. All of them keep your UpsiUI settings." })
      W.Note(p, "|cff66ccffEasiest: our Octo Installer.|r Close the game, run it, tick OctoBG on its Addons tab and press install. "
        .. "It also puts in the DLLs OctoBG uses.", 0, true)
      Link(p, "Octo Installer", R.INSTALLER)
      W.Note(p, "|cff66ccffWith OctoLauncher:|r Addons > Add custom git addon, paste this link. It keeps OctoBG up to date for you.", 0, true)
      Link(p, "For OctoLauncher", R.GIT)
      W.Note(p, "|cff66ccffBy hand:|r download the OctoBG zip (not the one called Source code) and unzip it into Interface\\AddOns. "
        .. "The folder must be called OctoBG, with OctoBG.toc right inside it.", 0, true)
      Link(p, "Download", R.ZIP)
      W.Card(p, "After that", { basic = true })
      W.Note(p, "1.  Start the game again: a /reload does not find a new add-on.")
      W.Note(p, "2.  On the character screen press AddOns and check that OctoBG is ticked.")
      W.Note(p, "3.  Come back here: this section now holds OctoBG's settings. Start with a ready setup on the Setup tab.")
      W.Note(p, "The enemy map and radar need SuperWoW. Type /obg status to see what OctoBG found.")
    end
  end

  local at = table.getn(O.NAV) + 1
  for i = 1, table.getn(O.NAV) do if O.NAV[i][1] == "BigWigs" then at = i end end
  table.insert(O.NAV, at, { R.NAME, { R.NAME } })
  for _, g in ipairs(O.NAVGROUPS) do if g[1] == "Combat" then table.insert(g[2], R.NAME) end end
  if W.GUIDE then
    W.GUIDE[R.PAGE] = { "Enemy map, timers and warnings for PvP.", "See enemies before they see you.", "Install OctoBG to use it." }
  end
  O.SUBTITLE[R.NAME] = "Battlegrounds and world PvP: score, enemy map, timers, calls and warnings."
  O.ICONS[R.PAGE] = "INV_BannerPVP_02"
  O:AddPage(R.NAME, R.PAGE, "Get OctoBG", R.Build)

  -- OctoBG came after us after all: its own section takes this one's place
  function R.Remove()
    if R.gone then return end
    R.gone = true
    for i = table.getn(O.NAV), 1, -1 do if O.NAV[i][1] == R.NAME then table.remove(O.NAV, i) end end
    for _, g in ipairs(O.NAVGROUPS) do
      for i = table.getn(g[2]), 1, -1 do if g[2][i] == R.NAME then table.remove(g[2], i) end end
    end
    for i = table.getn(O.octo), 1, -1 do if O.octo[i][1] == R.NAME then table.remove(O.octo, i) end end
    O.BUILD[R.PAGE] = nil
    if O.NavDirty and rawget(O, "frame") then O:NavDirty() end
  end
end)
