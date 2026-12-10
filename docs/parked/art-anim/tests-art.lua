-- (6 Dec 2026) Art > Animations: opt-in switches, the page, every effect runs on a frame with art, all off = timer stops
do
  local AN = pfUI.artAnim
  ok(AN and AN.Step and O.BUILD.artanim, "animations loaded and Art > Animations registered")
  if AN then
    local S2 = pfUI_config.art
    ok(S2.anim_gem and S2.anim_window and S2.anim_speed == "1" and S2.anim_lowhpat == ".3", "animation settings have defaults")
    local g, e = pcall(function() O:Page("artanim") end)
    ok(g, "the Animations page builds" .. (g and "" or (": " .. tostring(e))))
    local keep = {}
    for _, k in ipairs(AN.EFFECTS) do keep[k] = S2["anim_" .. k] S2["anim_" .. k] = "1" end
    local fr = pfUI.uf and pfUI.uf.frames and pfUI.uf.frames[1]
    if fr and fr.config then
      local c = fr.config
      c.o_hpframe, c.o_hpfill, c.o_pwframe, c.o_pwfill = "frost", "9", "sundisc", "1"
      pfUI.ufExtras.BarArt(fr)
      ok(AN.frames[fr], "a frame with bar art is tracked")
      fr.octoKind = "worldboss"
      local g2, e2 = pcall(function() AN.t = 10 AN.Step() AN.Test() AN.t = 10.3 AN.Step() end)
      ok(g2, "every effect runs on a frame" .. (g2 and "" or (": " .. tostring(e2))))
      ok(AN.driver:IsShown(), "the timer runs while an effect is on")
      for _, k in ipairs(AN.EFFECTS) do S2["anim_" .. k] = "0" end
      local g3, e3 = pcall(AN.Apply)
      ok(g3 and not AN.driver:IsShown(), "all off: put back and the timer stops" .. (g3 and "" or (": " .. tostring(e3))))
      fr.octoKind = nil
      c.o_hpframe, c.o_hpfill, c.o_pwframe, c.o_pwfill = "none", "none", "none", "none"
      pfUI.ufExtras.BarArt(fr)
    end
    local g4, e4 = pcall(AN.Windows)
    ok(g4, "the window frames list" .. (g4 and "" or (": " .. tostring(e4))))
    for _, k in ipairs(AN.EFFECTS) do S2["anim_" .. k] = keep[k] end
    AN.Wake()
  end
end
