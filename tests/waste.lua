-- What login must not do again (24 Dec 2026, user: "find ANYTHING we can save or anything that is reading something it
-- shouldn't for no reason"). Run by tests/run.lua right after every module has started, before anything is opened.
local ok = octo_ok
local uf, mail, auction = pfUI.uf, pfUI.mail, pfUI.auction

-- 16,265 frames, textures and texts before that round, 6,300 after
ok(Mock.made < 7200, "waste: pieces made at login (" .. tostring(Mock.made) .. ", at most 7200)")

-- windows nobody has opened yet are not there
ok(not (mail and mail.ui and mail.ui.frame), "waste: no mail window before the first mailbox")
ok(not (auction and auction.ui and auction.ui.frame), "waste: no auction window before the first auctioneer")
ok(not (pfUI.octoui and pfUI.octoui.Options and rawget(pfUI.octoui.Options, "frame")), "waste: the options window is made when it opens")
do
  local pages = 0
  for name, cat in pairs(pfUI.gui.frames) do
    if type(cat) == "table" and type(name) == "string" and name ~= "area" then
      if type(cat.area) == "table" and cat.area.scroll then pages = pages + 1 end
      for title, page in pairs(cat) do
        if type(page) == "table" and type(title) == "string" and title ~= "parent" and type(page.area) == "table" and page.area.scroll then
          pages = pages + 1
        end
      end
    end
  end
  ok(pages == 0, "waste: no settings page has its scrolling part yet (" .. pages .. ")")
end

-- buttons for buffs nobody has
do
  local n, most = 0, 0
  for _, f in ipairs({ uf.player, uf.target, uf.pet, uf.targettarget }) do
    for _, list in ipairs({ f.buffs or {}, f.debuffs or {} }) do
      n = n + table.getn(list)
      for _, b in ipairs(list) do if b:IsShown() then most = most + 1 end end
    end
  end
  ok(n <= most, "waste: unit frames have no buff button that shows nothing (" .. n .. ", " .. most .. " shown)")
  ok(table.getn(pfUI.buff.cons.buttons) == 0, "waste: the long buffs' box has no buttons yet")
end

-- action buttons: the press animation and the two inner borders wait for the first press / hover; colours are shared
do
  local extra, colors, seen, buttons = 0, 0, {}, 0
  for i = 1, 12 do
    for j = 1, 12 do
      local b = pfUI.bars[i] and pfUI.bars[i][j]
      if b then
        buttons = buttons + 1
        if b.animation or b.highlight then extra = extra + 1 end
        if b.rangeColor and not seen[b.rangeColor] then seen[b.rangeColor] = true colors = colors + 1 end
      end
    end
  end
  ok(buttons > 100 and extra == 0, "waste: action buttons without their first-use parts (" .. buttons .. ", " .. extra .. ")")
  ok(colors <= 1, "waste: one range colour for all action buttons (" .. colors .. ")")
end
ok(pfUI.swing and pfUI.swing.bars and not pfUI.swing.bars.target.off and not pfUI.swing.bars.cast.off,
  "waste: swing bars that never show a second part have none")

-- the saved lists sleep as text, the rankings are not unpacked
do
  local OR = _G.OctoRank
  ok(OR and OR.Board and OR.Board.chron == nil, "waste: the rankings are not unpacked at login")
end

-- a buff button is made when a buff comes, and shows it
do
  local f = uf.target
  local count = table.getn(f.debuffs or {})
  local b = f.debuffs and uf.AuraButton(f, "debuffs", count + 1)
  ok(b and f.debuffs[count + 1] == b and b.texture and b.cd and b.stacks and not b:IsShown(), "waste: a debuff button comes on demand")
  ok(not uf.AuraButton(f, "debuffs", 33), "waste: never past the limit")
end

-- our copies of the rankings and macro engines still have our changes (a sync without the patch would drop them)
do
  local gone, looked = {}, 0
  for _, patch in ipairs({ "octorank", "scrm" }) do
    local h = io.open(octo_dir .. "/tools/" .. patch .. ".patch", "rb")
    if h then
      local file, text
      for line in string.gfind(h:read("*a"), "([^\n]*)\n") do
        line = string.gsub(line, "\r$", "")
        local _, _, path = string.find(line, "^%+%+%+ b/(.+)$")
        if path then
          local s = io.open(octo_dir .. "/" .. path, "rb")
          file, text = path, s and string.gsub(s:read("*a"), "\r", "") or ""
          if s then s:close() end
        elseif file and string.find(line, "^%+") and string.len(line) > 12 then
          looked = looked + 1
          if not string.find(text, string.sub(line, 2), 1, true) then table.insert(gone, file .. ": " .. string.sub(line, 2, 60)) end
        end
      end
      h:close()
    end
  end
  ok(looked > 100 and table.getn(gone) == 0, "waste: our changes are in the synced engines (" .. looked .. " lines, missing " .. table.getn(gone) .. ": "
    .. tostring(gone[1]) .. ")")
end

-- (25 Dec 2026, user: "anyone who isn't translating anything runs nothing extra") an English player: the translator's code is
-- let go at login, the game's widgets are the game's own again, and the chat translator's add-on was never read
if not os.getenv("PFUI_LANG") then
  local n = 0
  for _ in pairs(pfUI.lang) do n = n + 1 end
  ok(n <= 7 and not pfUI.lang.lang and pfUI.lang.Tr("Close") == "Close", "waste: English keeps nothing of the translator (" .. n .. " entries)")
  ok(not pfUI.chatTranslate, "waste: the chat translator is not read for who has it off")
end
-- (25 Dec 2026) 4.6 MB of other languages were read at every login: they are add-ons of their own now (ondemand\)
do
  local n, h = 0, io.open("init/env.xml", "r")
  for l in h:lines() do if string.find(l, "_%l%l%u%u%.lua") and not string.find(l, "enUS") then n = n + 1 end end
  h:close()
  ok(n == 0, "waste: only the English words are read with UpsiUI (" .. n .. " others)")
end
