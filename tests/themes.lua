-- tests for modules/themes.lua (themes for everything)
local ok = octo_ok
local TH = pfUI.themes
ok(TH ~= nil, "themes: module loaded")
if TH then
  local C = pfUI_config
  -- which settings count as look
  ok(TH.IsLook("appearance.border.color", "color"), "themes: border colour is look")
  ok(TH.IsLook("global.font_default", "font_default"), "themes: font is look")
  ok(not TH.IsLook("global.font_size", "font_size"), "themes: font size is not look")
  ok(not TH.IsLook("unitframes.player.width", "width"), "themes: width is not look")
  ok(TH.IsLook("appearance.accent.mode", "mode"), "themes: accent mode is look")

  local cap = TH.Capture()
  local n = 0
  for _ in pairs(cap) do n = n + 1 end
  ok(n > 100, "themes: captures look settings of many modules (" .. n .. ")")
  ok(cap["appearance.border.color"] ~= nil, "themes: capture has the border colour")
  ok(cap["themes.saved"] == nil, "themes: its own saved list is never part of a theme")

  -- string round trip, packed and plain
  local str = TH.Encode("Test", cap)
  local back, name = TH.Decode("```" .. str .. "```")
  ok(back and name == "Test", "themes: string decodes (" .. tostring(name) .. ")")
  local same, bad = back ~= nil, ""
  if back then for p, v in pairs(cap) do if back[p] ~= v then same = false bad = p .. "=" .. v .. " got " .. tostring(back[p]) end end end
  ok(same, "themes: string keeps every setting " .. bad)
  local plain = "OctoTheme0^P^appearance.border.color=1,0,0,1~global.font_size=99"
  local t = TH.Decode(plain)
  ok(t and t["appearance.border.color"] == "1,0,0,1", "themes: plain string decodes")
  ok(TH.Decode("hello") == nil, "themes: junk refused")

  -- apply: only existing settings, never makes new ones
  local old = C.appearance.border.color
  local cnt = TH.Apply({ ["appearance.border.color"] = "1,0,0,1", ["nothere.at.all"] = "x" })
  ok(cnt == 1 and C.appearance.border.color == "1,0,0,1" and C.nothere == nil, "themes: apply sets existing only")

  -- every ready-made theme applies, and Use saves the old look first
  for _, b in ipairs(TH.BUILTIN) do
    local th = b.theme or TH.Defaults()
    local k = TH.Use(th, b.label, true)
    ok(k > 0, "themes: " .. b.key .. " sets " .. k .. " settings")
  end
  ok(TH.Saved()["Before UpsiUI's own"] ~= nil, "themes: the old look is saved before a theme")
  -- the way back is a real one: every ready-made theme on and off again, the same one twice
  pfUI_config.themes = nil
  C.appearance.border.default = "3"
  C.appearance.border.color = "0.3,0.2,0.1,1"
  local mine = TH.Capture()
  for _ = 1, 2 do
    for _, b in ipairs(TH.BUILTIN) do TH.Use(b.theme or TH.Defaults(), b.label, true) end
  end
  TH.Use(TH.BUILTIN[1].theme, TH.BUILTIN[1].label, true)
  TH.Apply((TH.Get("Before Octo Dark")))
  local now, home, where = TH.Capture(), true, ""
  for p, v in pairs(mine) do if now[p] ~= v then home = false where = p end end
  ok(home, "themes: 'Before' still holds your own look after many themes " .. where)
  ok(table.getn(TH.Names()) <= 2 * table.getn(TH.BUILTIN), "themes: the kept looks do not pile up (" .. table.getn(TH.Names()) .. ")")

  -- a pasted theme only touches looks
  local size, pos = C.global.font_size, C.bars.glow_names
  local put = TH.Apply({ ["global.font_size"] = "99", ["bars.glow_names"] = "x", ["disabled.chat"] = "1",
    ["octoshare.enabled"] = "1", ["thirdparty.omen.enable"] = "1" })
  ok(put == 0 and C.global.font_size == size and C.bars.glow_names == pos, "themes: a pasted theme cannot switch things")
  ok(not TH.IsLook("bars.glow_names", "glow_names") and not TH.IsLook("auction.autolookup", "autolookup"),
    "themes: your own lists and switches are no look")
  local lost = nil
  for _, b in ipairs(TH.BUILTIN) do
    for p in pairs(b.theme or {}) do if not now[p] then lost = b.key .. " " .. p end end
  end
  ok(not lost, "themes: everything a ready-made theme sets is kept first " .. (lost or ""))

  local d = TH.Defaults()
  ok(d["appearance.border.color"] == "0.2,0.2,0.2,1", "themes: UpsiUI's own = defaults")
  TH.Apply({ ["appearance.border.color"] = old })
  pfUI_config.themes = nil
end
