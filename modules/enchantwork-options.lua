if UpsiUI_Skip then return end pfUI:RegisterModule("enchantwork-options", "vanilla", function ()
  -- pfUI Octo :: the Enchant requests tab in Quality of Life (18 Dec 2026, Bread).
  local OU = pfUI.octoui
  local W = OU and OU.W
  local O = OU and OU.Options
  local E = pfUI.enchantwork
  if not W or not O or not O.AddPage or not E then return end
  local function G() return C.enchwork end
  local function Chk(p, label, desc, key, after) O.PfChk(p, label, desc, G, key, after) end

  local function Build(p)
    W.Heading(p, "Enchant requests", { on = { function() return G().enable == "1" end, function(v)
        G().enable = v and "1" or "0"
        E.Apply()
      end },
      about = "For enchanters: watches chat for people who want an enchant and shows the ones you can do, with a button "
        .. "that types the whisper. Nothing is sent until you press Enter." })
    W.Live(p, function()
      local n = E.CountKnown()
      if n == 0 then return "|cffffcc00Open your Enchanting window once|r so it knows your recipes." end
      return "Recipes known on this character: |cffffffff" .. n .. "|r"
    end)

    W.Card(p, "What it listens to", { icon = "Interface\\Icons\\Trade_Engraving" })
    Chk(p, "Show requests that name no enchant", "Someone only says \"LF enchanter\". Off: only requests for an enchant you know.", "general")
    Chk(p, "Also say, yell and guild chat", "Off: only the channels you are in (World, Trade...).", "near", E.Apply)

    W.Card(p, "The alert", { icon = "Interface\\Icons\\INV_Misc_Bell_01", tip = "Move it with Move Frames." })
    W.Dropdown(p, "Sound", nil, { { key = "whisper", label = "Whisper" }, { key = "ping", label = "Map ping" },
      { key = "raidwarning", label = "Raid warning" }, { key = "none", label = "None" } },
      function() return G().sound end, function(v) G().sound = v E.Sound() end)
    Chk(p, "Hide it in a fight", "It comes back when the fight ends.", "nocombat", E.Draw)
    Chk(p, "With a chat line", nil, "chat")
    O.PfSld(p, "Keep a request for", nil, 1, 15, 1, G, "keep", E.Draw, function(v) return v .. " min" end)
    O.PfSld(p, "Width", nil, 240, 460, 10, G, "width", E.Draw, O.Px)
    W.Buttons(p, { { "Show a sample", function() E.Sample() end, 130, "A made-up request, to place the box and hear the sound." } })

    W.Card(p, "Your whisper", { icon = "Interface\\Icons\\INV_Letter_15", tip = "What the Whisper button types. You can still change it before you press Enter." })
    W.Edit(p, "When you know it", "[enchant] becomes what they asked for.", function() return G().text end, function(v) G().text = v end, 300)
    W.Edit(p, "When they did not say", nil, function() return G().textgeneral end, function(v) G().textgeneral = v end, 300)
  end

  O:AddPage("Quality of Life", "enchwork", "Enchant requests", Build)
end)
