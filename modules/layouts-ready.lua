pfUI:RegisterModule("layouts-ready", "vanilla", function ()
  -- pfUI Octo :: ready-made layouts (22 Dec 2026; user, with a friend's clean screen: "we need to make sure we can have this
  -- look", then "every class and every spec they should all be different, and use what we have, some classes need to track
  -- dots some dont"). One click arranges the whole screen for a talent spec from pfUI's own parts: unit frames, cooldown
  -- rows, power bar, cast bar, swing timer, the target bar of OctoDoTs, combo points, OctoTotems, raid frames, action bars,
  -- map and buffs. It is an ordinary UI layout (octo-layouts.lua): a new one is made, the one you had stays as it is.
  --   RL.SHAPES  how a screen is built up (where you, your target and the rows of the middle block go)
  --   RL.SPECS   per spec: the shape, the rows from top to bottom, and the spells on them
  --   RL.Plan    a spec's boxes in whole screen pixels - the picture on the page and the real screen both come from it
  -- All sizes are written for a screen 1125 high and scale with it.
  local L = pfUI.layouts
  if not L or not L.New then return end
  local RL = {}
  pfUI.readylayouts = RL
  local floor, max, min = math.floor, math.max, math.min
  local ICON = "Interface\\Icons\\"

  -- ---------------------------------------------------------------- the specs

  -- rows: swing (melee), shot + aim (hunter), power, main / util / save (spell rows), dots (your debuffs on the target),
  -- cast, combo, totems, gap. Spells you do not know are left out; those you learn later show up by themselves.
  -- Extra: w = width of the middle block, face = portraits, bars = stack | wide | low, party = raid frames for the party
  RL.SPECS = {
    WARRIOR = {
      { key = "arms", tab = 1, name = "Arms", icon = "Ability_Rogue_Eviscerate", shape = "wings", w = 330, face = true, rows = "swing,power,main,util,cast",
        about = "You left, target right, swing timer and strikes between them.",
        main = "Mortal Strike,Overpower,Whirlwind,Sweeping Strikes,Death Wish,Thunder Clap", util = "Charge,Intercept,Pummel,Disarm,Mocking Blow,Challenging Shout,Bloodrage",
        save = "Retaliation,Shield Wall,Recklessness,Berserker Rage,Intimidating Shout" },
      { key = "fury", tab = 2, name = "Fury", icon = "Ability_Warrior_InnerRage", shape = "strip", w = 384, bars = "wide", rows = "main,power,swing,cast",
        about = "One long line: you, your strikes, your target. Rage and swings under it.",
        main = "Bloodthirst,Whirlwind,Overpower,Pummel,Intercept,Death Wish,Bloodrage,Berserker Rage", util = "Charge,Sweeping Strikes,Thunder Clap,Disarm,Intimidating Shout",
        save = "Recklessness,Retaliation,Shield Wall,Last Stand" },
      { key = "prot", tab = 3, name = "Protection", icon = "INV_Shield_06", shape = "guard", w = 380, rows = "save,main,power,swing,util,cast",
        about = "Big target frame on top with its target beside it, life savers first.",
        main = "Shield Slam,Revenge,Shield Block,Shield Bash,Thunder Clap,Concussion Blow", util = "Taunt,Mocking Blow,Challenging Shout,Disarm,Charge,Intercept,Bloodrage,Berserker Rage",
        save = "Shield Wall,Last Stand,Retaliation,Recklessness,Intimidating Shout" },
    },
    PALADIN = {
      { key = "holy", tab = 1, name = "Holy", icon = "Spell_Holy_HolyBolt", shape = "heal", w = 400, cols = 5, party = true, rows = "cast,power,main,util",
        about = "Group frames under your character, cast bar and heals right above them.",
        main = "Holy Shock,Divine Favor,Lay on Hands,Blessing of Protection,Blessing of Freedom,Blessing of Sacrifice", util = "Judgement,Hammer of Justice,Holy Wrath,Exorcism,Consecration,Turn Undead",
        save = "Divine Shield,Divine Protection,Divine Intervention" },
      { key = "prot", tab = 2, name = "Protection", icon = "Spell_Holy_DevotionAura", shape = "guard", w = 340, face = true, rows = "main,save,util,power,swing,cast",
        about = "Target on top, Holy Shield and Consecration in front, savers in the middle.",
        main = "Holy Shield,Consecration,Judgement,Holy Strike,Hammer of Justice,Exorcism", util = "Blessing of Freedom,Blessing of Sacrifice,Hammer of Wrath,Holy Wrath,Turn Undead",
        save = "Divine Shield,Divine Protection,Lay on Hands,Blessing of Protection,Bulwark of the Righteous,Divine Intervention" },
      { key = "ret", tab = 3, name = "Retribution", icon = "Spell_Holy_AuraOfLight", shape = "base", w = 300, rows = "swing,main,util,power,cast",
        about = "Frames down beside the action bars; a big swing timer in the middle.", big = "swing",
        main = "Judgement,Crusader Strike,Holy Strike,Hammer of Wrath,Exorcism,Consecration", util = "Repentance,Hammer of Justice,Blessing of Freedom,Holy Wrath,Blessing of Sacrifice,Turn Undead",
        save = "Divine Shield,Divine Protection,Blessing of Protection,Lay on Hands" },
    },
    HUNTER = {
      { key = "bm", tab = 1, name = "Beast Mastery", icon = "Ability_Hunter_BeastTaming", shape = "scope", w = 320, pet = true, rows = "shot,main,power,util,cast",
        about = "Target up high, you and a full-size pet side by side below your shots.",
        main = "Bestial Wrath,Intimidation,Kill Command,Multi-Shot,Arcane Shot,Rapid Fire", util = "Concussive Shot,Tranquilizing Shot,Raptor Strike,Mongoose Bite,Scatter Shot,Flare",
        save = "Feign Death,Deterrence,Disengage,Freezing Trap,Frost Trap,Explosive Trap" },
      { key = "mm", tab = 2, name = "Marksmanship", icon = "Ability_Marksmanship", shape = "base", w = 360, bars = "wide", rows = "aim,shot,main,power,util,cast",
        about = "Aimed Shot and Auto Shot bars on top of each other: never clip a shot.", big = "aim",
        main = "Aimed Shot,Multi-Shot,Arcane Shot,Steady Shot,Rapid Fire,Trueshot", util = "Scatter Shot,Concussive Shot,Tranquilizing Shot,Raptor Strike,Mongoose Bite,Flare",
        save = "Feign Death,Deterrence,Disengage,Freezing Trap,Frost Trap,Immolation Trap" },
      { key = "surv", tab = 3, name = "Survival", icon = "Ability_Hunter_SwiftStrike", shape = "pillars", w = 260, rows = "shot,swing,power,dots,cast",
        about = "Traps and strikes left and right of your character, stings under it.",
        main = "Raptor Strike,Mongoose Bite,Counterattack,Wyvern Sting,Lacerate,Carve", util = "Freezing Trap,Frost Trap,Explosive Trap,Immolation Trap,Scatter Shot,Concussive Shot",
        save = "Feign Death,Deterrence,Disengage,Rapid Fire" },
    },
    ROGUE = {
      { key = "assa", tab = 1, name = "Assassination", icon = "Ability_Rogue_Eviscerate", shape = "tower", w = 280, rows = "combo,power,dots,main,util,cast",
        about = "A narrow tower: target, combo points, energy, bleeds and poison, you.",
        main = "Cold Blood,Kidney Shot,Riposte,Surprise Attack,Kick,Gouge", util = "Blind,Vanish,Distract,Stealth,Shadow of Death",
        save = "Evasion,Sprint,Preparation" },
      { key = "combat", tab = 2, name = "Combat", icon = "Ability_BackStab", shape = "strip", w = 336, bars = "stack", rows = "main,combo,power,swing,cast",
        about = "One line for fast fights: combo points and energy right under your cooldowns.",
        main = "Blade Flurry,Adrenaline Rush,Kick,Riposte,Gouge,Kidney Shot", util = "Blind,Distract,Stealth,Surprise Attack",
        save = "Evasion,Sprint,Vanish" },
      { key = "sub", tab = 3, name = "Subtlety", icon = "Ability_Stealth", shape = "pillars", w = 220, rows = "combo,power,dots,cast",
        about = "Open middle to see where you sneak; cooldowns stand at both sides.",
        main = "Ghostly Strike,Premeditation,Hemorrhage,Preparation,Kidney Shot,Kick", util = "Vanish,Stealth,Blind,Gouge,Distract,Mark for Death",
        save = "Evasion,Sprint,Cold Blood" },
    },
    PRIEST = {
      { key = "disc", tab = 1, name = "Discipline", icon = "Spell_Holy_WordFortitude", shape = "side", w = 300, party = true, rows = "main,power,cast,util",
        about = "Group frames at the left of your spells, shields first.",
        main = "Power Word: Shield,Power Infusion,Inner Focus,Pain Suppression,Penance,Fear Ward", util = "Psychic Scream,Mana Burn,Desperate Prayer,Elune's Grace,Feedback,Devouring Plague",
        save = "Fade,Desperate Prayer,Psychic Scream" },
      { key = "holy", tab = 2, name = "Holy", icon = "Spell_Holy_GuardianSpirit", shape = "heal", w = 480, cols = 8, party = true, rows = "main,cast,power",
        about = "All eight groups in the middle, one wide cast bar on top.",
        main = "Lightwell,Holy Nova,Inner Focus,Power Word: Shield,Fear Ward,Desperate Prayer,Holy Fire,Proclaim Champion", util = "Psychic Scream,Elune's Grace,Fade",
        save = "Fade,Psychic Scream,Desperate Prayer" },
      { key = "shadow", tab = 3, name = "Shadow", icon = "Spell_Shadow_ShadowWordPain", shape = "twin", w = 408, rows = "dots,main,cast,power,util",
        about = "Your DoTs biggest of all, on top; frames side by side; wide cast bar.", big = "dots",
        main = "Mind Blast,Vampiric Embrace,Devouring Plague,Inner Focus,Power Word: Shield,Silence", util = "Psychic Scream,Mana Burn,Fade,Fear Ward,Desperate Prayer,Elune's Grace",
        save = "Fade,Psychic Scream,Power Word: Shield,Desperate Prayer", track = "Shadow Word: Pain,Vampiric Embrace" },
    },
    SHAMAN = {
      { key = "ele", tab = 1, name = "Elemental", icon = "Spell_Nature_Lightning", shape = "twin", w = 380, rows = "main,cast,totems,power",
        about = "Shocks, a wide cast bar, then your four totems.",
        main = "Earth Shock,Flame Shock,Frost Shock,Chain Lightning,Elemental Mastery,Fire Nova Totem", util = "Grounding Totem,Earthbind Totem,Stoneclaw Totem,Reincarnation",
        save = "Grounding Totem,Earthbind Totem,Stoneclaw Totem,Reincarnation" },
      { key = "enh", tab = 2, name = "Enhancement", icon = "Spell_Nature_LightningShield", shape = "wings", w = 300, rows = "totems,swing,main,power,cast",
        about = "Totems on top, swing timer and Stormstrike right under them.",
        main = "Stormstrike,Lightning Strike,Earth Shock,Flame Shock,Frost Shock,Bloodlust", util = "Fire Nova Totem,Grounding Totem,Stoneclaw Totem",
        save = "Grounding Totem,Earthbind Totem,Stoneclaw Totem,Reincarnation,Nature's Swiftness" },
      { key = "resto", tab = 3, name = "Restoration", icon = "Spell_Nature_MagicImmunity", shape = "side", flip = true, w = 320, party = true, rows = "cast,totems,main,power",
        about = "Group frames at the right, totems in the middle of your heals.",
        main = "Nature's Swiftness,Mana Tide Totem,Riptide,Earth Shield,Earth Shock,Bloodlust", util = "Grounding Totem,Earthbind Totem,Stoneclaw Totem",
        save = "Grounding Totem,Earthbind Totem,Stoneclaw Totem,Reincarnation" },
    },
    MAGE = {
      { key = "arcane", tab = 1, name = "Arcane", icon = "Spell_Holy_MagicalSentry", shape = "twin", w = 396, face = true, rows = "power,main,cast,util",
        about = "Mana first and widest, then your burst, then the cast bar.", big = "power",
        main = "Arcane Power,Presence of Mind,Arcane Rupture,Arcane Surge,Evocation,Fire Blast", util = "Counterspell,Blink,Frost Nova,Cone of Cold,Cold Snap",
        save = "Ice Block,Ice Barrier,Mana Shield,Fire Ward,Frost Ward,Blink" },
      { key = "fire", tab = 2, name = "Fire", icon = "Spell_Fire_FlameBolt", shape = "tower", w = 320, rows = "dots,cast,main,power,util",
        about = "A tower with Ignite and your fire marks right under the target.",
        main = "Combustion,Fire Blast,Blast Wave,Presence of Mind,Evocation", util = "Counterspell,Blink,Frost Nova,Cone of Cold,Fire Ward,Frost Ward",
        save = "Ice Block,Blink,Fire Ward,Frost Ward" },
      { key = "frost", tab = 3, name = "Frost", icon = "Spell_Frost_FrostBolt02", shape = "pillars", w = 300, rows = "cast,power,save",
        about = "Open middle for kiting: control left, burst right, shields under you.",
        main = "Frost Nova,Cone of Cold,Counterspell,Blink,Fire Blast,Icicles", util = "Cold Snap,Evocation,Presence of Mind,Fire Ward,Frost Ward,Blast Wave",
        save = "Ice Barrier,Ice Block,Mana Shield" },
    },
    WARLOCK = {
      { key = "affli", tab = 1, name = "Affliction", icon = "Spell_Shadow_DeathCoil", shape = "tower", w = 360, face = true, bars = "low", rows = "dots,main,power,cast,util",
        about = "A tall block under the target: every curse and DoT with its time.", big = "dots",
        main = "Dark Harvest,Amplify Curse,Curse of Doom,Death Coil,Howl of Terror,Shadow Ward", util = "Soul Fire,Shadowburn,Fel Domination,Inferno,Ritual of Doom",
        save = "Death Coil,Howl of Terror,Shadow Ward,Fel Domination", track = "Corruption,Curse of Agony,Siphon Life,Immolate" },
      { key = "demo", tab = 2, name = "Demonology", icon = "Spell_Shadow_Metamorphosis", shape = "scope", w = 360, pet = true, rows = "dots,power,main,cast",
        about = "Your demon as big as you, both under the rows; target up high.",
        main = "Fel Domination,Soul Fire,Shadowburn,Curse of Doom,Death Coil,Demonic Sacrifice", util = "Shadow Ward,Howl of Terror,Inferno",
        save = "Shadow Ward,Howl of Terror,Death Coil,Inferno" },
      { key = "destro", tab = 3, name = "Destruction", icon = "Spell_Shadow_RainOfFire", shape = "base", w = 340, rows = "main,dots,cast,power",
        about = "Frames low beside the bars; Conflagrate, Immolate and a cast bar in front.",
        main = "Conflagrate,Shadowburn,Soul Fire,Shadowfury,Death Coil,Curse of Doom", util = "Howl of Terror,Shadow Ward,Fel Domination,Inferno",
        save = "Shadow Ward,Howl of Terror,Death Coil,Fel Domination", track = "Immolate" },
    },
    DRUID = {
      { key = "balance", tab = 1, name = "Balance", icon = "Spell_Nature_StarFall", shape = "twin", w = 360, rows = "cast,dots,power,main,util",
        about = "Cast bar on top, Moonfire and Insect Swarm right under it.",
        main = "Starfall,Force of Nature,Innervate,Barkskin,Nature's Grasp,Hurricane", util = "Nature's Swiftness,Tranquility,Rebirth,Faerie Fire (Feral)",
        save = "Barkskin,Innervate,Nature's Grasp,Tranquility", track = "Moonfire,Insect Swarm" },
      { key = "cat", tab = 2, name = "Feral cat", icon = "Ability_Druid_CatForm", shape = "strip", w = 300, bars = "low", rows = "combo,dots,power,main,swing,cast",
        about = "Combo points and bleeds first, energy under them.",
        main = "Tiger's Fury,Faerie Fire (Feral),Dash,Cower,Feral Charge,Prowl", util = "Barkskin,Innervate,Rebirth,Nature's Grasp",
        save = "Barkskin,Dash,Nature's Grasp,Innervate", track = "Rake,Rip" },
      { key = "bear", tab = 2, name = "Feral bear", icon = "Ability_Racial_BearForm", shape = "guard", w = 420, bars = "low", rows = "swing,power,main,save,cast",
        about = "Big target frame on top, rage and swings first, savers under them.",
        main = "Growl,Feral Charge,Bash,Enrage,Faerie Fire (Feral),Challenging Roar,Savage Bite", util = "Innervate,Rebirth",
        save = "Frenzied Regeneration,Barkskin,Survival Instincts,Berserk,Innervate" },
      { key = "resto", tab = 3, name = "Restoration", icon = "Spell_Nature_HealingTouch", shape = "heal", w = 408, cols = 5, party = true, below = true, rows = "power,cast,main",
        about = "Group frames first; Swiftmend, mana and cast bar under them.",
        main = "Swiftmend,Nature's Swiftness,Innervate,Rebirth,Tranquility,Barkskin", util = "Nature's Grasp,Dash,Faerie Fire (Feral)",
        save = "Barkskin,Nature's Grasp,Dash" },
    },
  }

  for class, list in pairs(RL.SPECS) do
    for _, spec in ipairs(list) do spec.class = class end
  end
  local lists = {}
  function RL.List(str)
    if not str then return {} end
    if lists[str] then return lists[str] end
    local out = {}
    for name in string.gfind(str, "([^,]+)") do table.insert(out, name) end
    lists[str] = out
    return out
  end
  function RL.Mine()
    local _, class = UnitClass("player")
    return RL.SPECS[class or ""] or {}, class
  end
  -- the spec your talents say (the first of its tree; nil without talents)
  function RL.MySpec()
    local best, most = nil, 0
    for i = 1, 3 do
      local _, _, n = GetTalentTabInfo(i)
      n = tonumber(n) or 0
      if n > most then best, most = i, n end
    end
    for _, spec in ipairs(RL.Mine()) do if spec.tab == best then return spec end end
  end

  -- ---------------------------------------------------------------- the plan

  -- row heights (spell rows: as high as their icons are wide, up to this)
  RL.HIGH = { swing = 10, shot = 12, aim = 14, power = 14, main = 48, util = 32, save = 34, dots = 34, cast = 20, combo = 28, totems = 36, gap = 8 }
  -- (in the middle block a spell row fills the whole width, so its icons may be bigger)
  RL.WIDE = { main = 68, util = 56, save = 56 }
  RL.BIG = { swing = 20, aim = 22, dots = 46, power = 24 }

  -- g: { k, cx, W, H, add(id, x1, y1, x2, y2, more), spec, known(name) }
  local function Px(g, v) return floor(v * g.k + .5) end
  -- the spells of a row you know (all of them for a picture without a spell book)
  local function Spells(g, kind)
    local out = {}
    for _, name in ipairs(RL.List(g.spec[kind])) do
      if not g.known or g.known(name) then table.insert(out, name) end
    end
    return out
  end
  -- one row of the middle block; returns its bottom
  local function Row(g, kind, x1, y, x2)
    local w = x2 - x1
    local h = Px(g, (g.spec.big == kind and RL.BIG[kind]) or RL.HIGH[kind])
    if kind == "gap" then return y + h end
    if kind == "main" or kind == "util" or kind == "save" then
      local list = Spells(g, kind)
      local n = table.getn(list)
      if n == 0 then return y end
      h = min(g.mid and Px(g, RL.WIDE[kind]) or h, floor(w / n))
      g.add(kind, x1, y, x2, y + h, { n = n, spells = list })
    elseif kind == "dots" then
      g.add(kind, x1, y, x2, y + h, { n = max(1, min(12, floor(w / h))) })
    elseif kind == "combo" or kind == "totems" then
      local n = kind == "combo" and 5 or 4
      local wide = min(w, n * h + (n - 1) * Px(g, 4) + (n == 5 and 8 or 0))
      local at = x1 + floor((w - wide) / 2)
      g.add(kind, at, y, at + wide, y + h, { n = n })
    else
      g.add(kind, x1, y, x2, y + h)
    end
    return y + h
  end
  local function Rows(g, x1, y, x2, skip)
    g.mid = true
    for _, kind in ipairs(RL.List(g.spec.rows)) do
      if not (skip and skip[kind]) then y = Row(g, kind, x1, y, x2) end
    end
    g.mid = nil
    return y
  end
  local function Tall(g, w, skip)
    local add = g.add
    g.add = function() end
    local h = Rows(g, 0, 0, w, skip)
    g.add = add
    return h
  end
  -- a spell row that is not in the middle block, under a frame
  local function Extra(g, kind, x1, y, x2)
    if string.find("," .. g.spec.rows .. ",", "," .. kind .. ",", 1, true) then return y end
    return Row(g, kind, x1, y, x2)
  end
  local function Target(g, x1, y1, x2, y2)
    g.add("target", x1, y1, x2, y2)
    g.add("tcast", x1, y2, x2, y2 + Px(g, 14))
  end

  RL.SHAPES = {
    -- you | the rows | your target, all starting at one height (the friend's screen)
    wings = function(g, w, foot)
      local side, h = Px(g, 236), Px(g, 50)
      local x1 = g.cx - floor(w / 2)
      local x2 = x1 + w
      local y = min(Px(g, 716), foot - Tall(g, w) - Px(g, 40))
      Rows(g, x1, y, x2)
      g.add("player", x1 - side, y, x1, y + h)
      local under = Extra(g, "save", x1 - side, y + h, x1)
      g.pety = under
      g.petx = x1 - side
      Target(g, x2, y, x2 + side, y + h)
      Extra(g, "util", x2, y + h + Px(g, 14), x2 + side)
      g.add("tot", x2, y - Px(g, 28), x2 + Px(g, 120), y - Px(g, 4))
    end,
    -- one long line, the thin rows hang under its middle
    strip = function(g, w, foot)
      local side, h = Px(g, 250), Px(g, 44)
      local x1 = g.cx - floor(w / 2)
      local x2 = x1 + w
      local y = min(Px(g, 760), foot - Tall(g, w) - Px(g, 30))
      Rows(g, x1, y, x2)
      g.add("player", x1 - side, y, x1, y + h)
      Target(g, x2, y, x2 + side, y + h)
      Extra(g, "save", x1 - side, y - Px(g, 38), x1 - Px(g, 60))
      Extra(g, "util", x2 + Px(g, 60), y - Px(g, 38), x2 + side)
      g.pety, g.petx = y + h, x1 - side
      g.add("tot", x2 + side, y, x2 + side + Px(g, 110), y + Px(g, 26))
    end,
    -- target, rows, you: one narrow column
    tower = function(g, w, foot)
      local h = Px(g, 42)
      local x1 = g.cx - floor(w / 2)
      local x2 = x1 + w
      local tall = Tall(g, w) + 2 * h + Px(g, 14)
      local y = foot - tall - Px(g, 24)
      g.add("tcast", x1, y, x2, y + Px(g, 14))
      y = y + Px(g, 14)
      g.add("target", x1, y, x2, y + h)
      g.add("tot", x2 + Px(g, 6), y, x2 + Px(g, 126), y + Px(g, 26))
      y = Rows(g, x1, y + h, x2)
      g.add("player", x1, y, x2, y + h)
      Extra(g, "save", x1 - Px(g, 176), y + h - Px(g, 34), x1 - Px(g, 6))
      Extra(g, "util", x2 + Px(g, 6), y + h - Px(g, 34), x2 + Px(g, 176))
      g.pety, g.petx = y, x1 - Px(g, 176)
      g.petup = Px(g, 60)
    end,
    -- the frames stand on the floor at both ends of the action bars, the rows float over them
    base = function(g, w, foot)
      local side, h = Px(g, 240), Px(g, 58)
      local y = foot - Tall(g, w) - Px(g, 60)
      local x1 = g.cx - floor(w / 2)
      Rows(g, x1, y, x1 + w)
      local half = g.barhalf + Px(g, 6)
      local top = foot
      g.add("player", g.cx - half - side, top, g.cx - half, top + h)
      Target(g, g.cx + half, top, g.cx + half + side, top + h)
      g.petx = g.cx - half - side
      -- (low action bars leave no room under the frames: their spell rows stand on top of them)
      local up = 0
      if g.H - top < Px(g, 140) then
        up = Px(g, 36)
        Extra(g, "save", g.cx - half - side, top - up, g.cx - half)
        Extra(g, "util", g.cx + half, top - up, g.cx + half + side)
        g.pety = top - up - Px(g, 62)
      else
        g.pety = Extra(g, "save", g.cx - half - side, top + h, g.cx - half)
        Extra(g, "util", g.cx + half, top + h + Px(g, 14), g.cx + half + side)
      end
      g.stancey = top - up
      g.add("tot", g.cx + half, top - up - Px(g, 30), g.cx + half + Px(g, 120), top - up - Px(g, 4))
    end,
    -- you and your target side by side, wide rows under both
    twin = function(g, w, foot)
      local h = Px(g, 46)
      local half = floor(w / 2)
      local x1 = g.cx - half
      local x2 = x1 + 2 * half
      local y = foot - Tall(g, 2 * half) - h - Px(g, 30)
      g.add("player", x1, y, g.cx, y + h)
      g.add("target", g.cx, y, x2, y + h)
      g.add("tcast", g.cx, y - Px(g, 14), x2, y)
      g.add("tot", x2 + Px(g, 6), y, x2 + Px(g, 126), y + Px(g, 26))
      Rows(g, x1, y + h, x2)
      Extra(g, "save", x1 - Px(g, 186), y, x1 - Px(g, 6))
      g.pety, g.petx = y + Px(g, 40), x1 - Px(g, 186)
    end,
    -- spell rows stand up left and right of your character, the rest lies under it
    pillars = function(g, w, foot)
      local skip = { main = true, util = true }
      local size, h = Px(g, 42), Px(g, 46)
      local x1 = g.cx - floor(w / 2)
      local x2 = x1 + w
      local y = foot - Tall(g, w, skip) - Px(g, 40)
      Rows(g, x1, y, x2, skip)
      local side = Px(g, 230)
      g.add("player", x1 - side, y, x1, y + h)
      Target(g, x2, y, x2 + side, y + h)
      g.pety = Extra(g, "save", x1 - side, y + h, x1)
      g.petx = x1 - side
      for i, kind in ipairs({ "main", "util" }) do
        local list = Spells(g, kind)
        local n = table.getn(list)
        if n > 0 then
          local at = i == 1 and (g.cx - Px(g, 190) - size) or (g.cx + Px(g, 190))
          g.add(kind, at, y - Px(g, 24) - n * size, at + size, y - Px(g, 24), { n = n, spells = list, up = true })
        end
      end
      g.add("tot", x2 + side, y, x2 + side + Px(g, 110), y + Px(g, 26))
    end,
    -- target up high where you look, you (and your pet, as big as you) under the rows
    scope = function(g, w, foot)
      local h = Px(g, 48)
      local x1 = g.cx - floor(w / 2)
      local x2 = x1 + w
      local y = foot - Tall(g, w) - h - Px(g, 30)
      local by = Rows(g, x1, y, x2)
      g.add("player", x1, by, g.cx, by + h)
      g.add("pet", g.cx, by, x2, by + h)
      g.haspet = true
      local ty, tw = Px(g, 330), Px(g, 150)
      Target(g, g.cx - tw, ty, g.cx + tw, ty + Px(g, 44))
      g.add("tot", g.cx + tw, ty, g.cx + tw + Px(g, 110), ty + Px(g, 26))
      Extra(g, "save", x1 - Px(g, 186), by + h - Px(g, 34), x1 - Px(g, 6))
      Extra(g, "util", x2 + Px(g, 6), by + h - Px(g, 34), x2 + Px(g, 186))
    end,
    -- tank: the target as wide as the block on top of it, its target beside it, you under everything
    guard = function(g, w, foot)
      local h = Px(g, 52)
      local x1 = g.cx - floor(w / 2)
      local x2 = x1 + w
      local y = foot - Tall(g, w) - 2 * h - Px(g, 14) - Px(g, 24)
      g.add("tcast", x1, y, x2, y + Px(g, 14))
      y = y + Px(g, 14)
      g.add("target", x1, y, x2, y + h)
      g.add("tot", x2, y, x2 + Px(g, 170), y + Px(g, 38))
      y = Rows(g, x1, y + h, x2)
      g.add("player", x1, y, x2, y + h)
      Extra(g, "util", x2 + Px(g, 6), y + h - Px(g, 34), x2 + Px(g, 186))
      Extra(g, "save", x1 - Px(g, 186), y + h - Px(g, 34), x1 - Px(g, 6))
    end,
    -- healer: the group in the middle, the rows on top of it (or under it)
    heal = function(g, w, foot)
      local cols = g.spec.cols or 5
      local lines = 40 / cols
      local cw, ch = floor(w / cols), Px(g, cols == 8 and 32 or 24)
      w = cw * cols
      local x1 = g.cx - floor(w / 2)
      local x2 = x1 + w
      local grid = lines * ch
      local y = foot - Tall(g, w) - grid - Px(g, 14)
      local gy = y
      if g.spec.below then Rows(g, x1, y + grid + Px(g, 4), x2) else gy = Rows(g, x1, y, x2) + Px(g, 4) end
      g.add("raid", x1, gy, x2, gy + grid, { n = cols, lines = lines })
      local side, h = Px(g, 210), Px(g, 46)
      g.add("player", x1 - Px(g, 6) - side, y, x1 - Px(g, 6), y + h)
      g.pety = Extra(g, "save", x1 - Px(g, 6) - side, y + h, x1 - Px(g, 6))
      g.petx = x1 - Px(g, 6) - side
      Target(g, x2 + Px(g, 6), y, x2 + Px(g, 6) + side, y + h)
      Extra(g, "util", x2 + Px(g, 6), y + h + Px(g, 14), x2 + Px(g, 6) + side)
      g.add("tot", x2 + Px(g, 6), y - Px(g, 30), x2 + Px(g, 126), y - Px(g, 4))
    end,
    -- healer: the group at one side of the block, target and you above and under the rows
    side = function(g, w, foot)
      local h = Px(g, 44)
      local x1 = g.cx - floor(w / 2)
      local x2 = x1 + w
      local cw, ch = Px(g, 66), Px(g, 34)
      local y = foot - Tall(g, w) - 2 * h - Px(g, 14) - Px(g, 24)
      g.add("tcast", x1, y, x2, y + Px(g, 14))
      y = y + Px(g, 14)
      g.add("target", x1, y, x2, y + h)
      local by = Rows(g, x1, y + h, x2) + h
      g.add("player", x1, by - h, x2, by)
      local grid, tall = 5 * cw, 8 * ch
      local rx = g.spec.flip and (x2 + Px(g, 8)) or (x1 - Px(g, 8) - grid)
      g.add("raid", rx, by - tall, rx + grid, by, { n = 5, lines = 8 })
      local ox = g.spec.flip and (x1 - Px(g, 186)) or (x2 + Px(g, 6))
      g.add("tot", ox + (g.spec.flip and Px(g, 60) or 0), y, ox + (g.spec.flip and Px(g, 180) or Px(g, 120)), y + Px(g, 26))
      Extra(g, "save", ox, by - Px(g, 34), ox + Px(g, 180))
      Extra(g, "util", ox, by - Px(g, 74), ox + Px(g, 180))
    end,
  }

  -- the action bars at the bottom: rows of twelve, two bars of half size on top
  local function Bars(g, how)
    local bottom = g.H - Px(g, 5)
    local xp = Px(g, 14)
    local cell = Px(g, 44)
    local w = 12 * cell
    local x1 = g.cx - w / 2
    if how == "wide" then
      -- two blocks of two rows side by side
      cell = Px(g, 36)
      w = 24 * cell
      x1 = g.cx - w / 2
      local y = bottom - xp - 2 * cell
      g.add("bar1", x1, y + cell, x1 + w / 2, y + 2 * cell)
      g.add("bar6", x1, y, x1 + w / 2, y + cell)
      g.add("bar5", x1 + w / 2, y + cell, x1 + w, y + 2 * cell)
      g.add("bar3", x1 + w / 2, y, x1 + w, y + cell)
      g.add("xp", x1, bottom - xp, x1 + w, bottom)
      g.barhalf = w / 2
      return y
    end
    local rows = how == "low" and { "bar6", "bar1" } or { "bar6", "bar1", "bar5" }
    local y = bottom - xp - table.getn(rows) * cell
    local top = y
    for _, id in ipairs(rows) do
      g.add(id, x1, y, x1 + w, y + cell)
      y = y + cell
    end
    g.add("xp", x1, bottom - xp, x1 + w, bottom)
    local small = cell / 2
    if small ~= floor(small) then small = floor(small) end
    local sx = g.cx - 12 * small
    g.add("bar3", sx, top - small, g.cx, top)
    if how == "low" then g.add("bar5", g.cx, top - small, g.cx + 12 * small, top)
    else g.add("bar4", g.cx, top - small, g.cx + 12 * small, top) end
    g.barhalf = w / 2
    return top - small
  end

  -- a spec's boxes: { { id, x1, y1, x2, y2, n, spells, lines, up } } in screen pixels from the top left.
  -- known(name) picks the spells; all = the map and the buffs too
  function RL.Plan(spec, W, H, known, all)
    local out = {}
    local g = { W = W, H = H, k = H / 1125, cx = floor(W / 2), spec = spec, known = known }
    g.add = function(id, x1, y1, x2, y2, more)
      local b = more or {}
      b.id, b.x1, b.y1, b.x2, b.y2 = id, floor(x1 + .5), floor(y1 + .5), floor(x2 + .5), floor(y2 + .5)
      table.insert(out, b)
      out[id] = b
    end
    -- (an even width: both halves are the same)
    local w = 2 * floor(spec.w * g.k / 2 + .5)
    local foot = Bars(g, spec.bars or "stack")
    RL.SHAPES[spec.shape](g, w, foot)
    -- the pet of a hunter or warlock, small, under your frame
    if not g.haspet and g.petx and (spec.class == "HUNTER" or spec.class == "WARLOCK") then
      g.add("pet", g.petx, g.pety + Px(g, 4) - (g.petup or 0), g.petx + Px(g, 120), g.pety + Px(g, 30) - (g.petup or 0))
    end
    -- stances and pet spells: left of the action bars, over the frame when that stands there
    local cell = Px(g, 22)
    local sx = g.cx - g.barhalf - Px(g, 8) - 10 * cell
    local sy = H - Px(g, 5) - cell
    if g.stancey then sy = g.stancey - cell - Px(g, 6) end
    g.add("stance", sx, sy, sx + 10 * cell, sy + cell, { n = 10 })
    if all then
      local size = Px(g, 187)
      local right = W - Px(g, 26)
      g.add("map", right - size, Px(g, 54), right, Px(g, 54) + size)
      g.add("menu", right - size, Px(g, 14), right, Px(g, 34))
      local one, n = Px(g, 31), 12
      local bx = right - size - Px(g, 40)
      g.add("buffs", bx - n * one, Px(g, 54), bx, Px(g, 54) + 4 * one, { n = n, lines = 4 })
    end
    g.needs = RL.Needs(spec, out)
    out.needs = g.needs
    RL.Around(g, out)
    return out
  end

  -- ---------------------------------------------------------------- everything else that can be on the screen

  -- what a spec does: tank | heal | melee | caster | shot
  local HEAL = { PALADINholy = true, PRIESTdisc = true, PRIESTholy = true, SHAMANresto = true, DRUIDresto = true }
  local CASTS = { MAGE = true, WARLOCK = true, PRIEST = true, SHAMANele = true, DRUIDbalance = true }
  function RL.Role(spec)
    if spec.shape == "guard" then return "tank" end
    if HEAL[spec.class .. spec.key] then return "heal" end
    if spec.class == "HUNTER" then return "shot" end
    if CASTS[spec.class] or CASTS[spec.class .. spec.key] then return "caster" end
    return "melee"
  end
  -- which parts a spec has use for; the others are not even loaded (user, 22 Dec 2026: "all modules used, or turned off
  -- if not needed, all optimized to be best FPS")
  local CURES = { PALADIN = true, PRIEST = true, SHAMAN = true, DRUID = true, MAGE = true }
  function RL.Needs(spec, plan)
    local role = RL.Role(spec)
    return { swing = (plan.swing or plan.shot or plan.aim) and true or false, dots = plan.dots and true or false,
      octototems = plan.totems and true or false, rinse = CURES[spec.class] and (role == "heal" or role == "caster") or false,
      bulwark = spec.class == "SHAMAN", range = role ~= "tank" and role ~= "melee", moblist = spec.big == "dots" }
  end

  -- the parts round the edges. Each has places it may stand, best first; it takes the first that is free, so nothing
  -- ever lies over anything else, on any screen
  local function Free(out, x1, y1, x2, y2, W, H)
    if x1 < 0 or y1 < 0 or x2 > W or y2 > H then return false end
    for _, b in ipairs(out) do
      if x1 < b.x2 and b.x1 < x2 and y1 < b.y2 and b.y1 < y2 then return false end
    end
    return true
  end
  local function Around(g, out)
    local W, H, k = g.W, g.H, g.k
    local function P(v) return floor(v * k + .5) end
    -- from: L = x from the left, R = from the right, C = from the middle; tries: { x, y, w, h }
    local function Put(id, from, tries, more)
      for _, t in ipairs(tries) do
        local w, h = P(t[3]), P(t[4])
        local x = from == "L" and P(t[1]) or from == "R" and W - P(t[1]) - w or g.cx + P(t[1])
        local y = P(t[2])
        if Free(out, x, y, x + w, y + h, W, H) then g.add(id, x, y, x + w, y + h, more) return true end
      end
    end
    local function Steps(list, x, ys, ws, h)
      for _, y in ipairs(ys) do for _, w in ipairs(ws) do table.insert(list, { x, y, w, h }) end end
      return list
    end
    local spec = g.spec
    local role = RL.Role(spec)
    -- combat text first: beside your character, damage to you left, yours right, messages over both
    local tall, wide = 170, 120
    Put("textin", "C", { { -185, 400, wide, tall }, { -185, 360, wide, tall }, { -330, 400, wide, tall }, { -185, 400, wide, 120 } })
    Put("textout", "C", { { 65, 400, wide, tall }, { 65, 360, wide, tall }, { 210, 400, wide, tall }, { 65, 400, wide, 120 } })
    Put("textheal", "C", role == "heal" and { { -330, 400, 130, tall }, { -330, 340, 130, tall }, { -400, 300, 130, tall } }
      or { { 250, 400, 110, 140 }, { 250, 340, 110, 140 }, { 330, 300, 110, 140 } })
    Put("textnote", "C", { { -150, 205, 300, 110 }, { -150, 180, 300, 110 } })
    Put("procs", "C", { { -32, 470, 64, 64 }, { -32, 440, 64, 64 }, { -32, 400, 64, 64 } })
    -- the bottom corners: chat left, two meters right, the tooltip on top of them
    local low = { 968, 900, 830, 760, 690, 620 }
    Put("chat", "L", Steps({}, 6, low, { 400, 360, 330, 300, 270 }, 150))
    Put("meter1", "R", Steps({}, 6, low, { 250, 225, 205 }, 150))
    if out.meter1 then
      local mw, my = (out.meter1.x2 - out.meter1.x1) / k, out.meter1.y1 / k
      Put("meter2", "R", { { 6 + mw, my, mw, 150 }, { 6, my - 154, mw, 150 }, { 6, my - 230, mw, 150 } })
      local top = min(out.meter1.y1, out.meter2 and out.meter2.y1 or H) / k
      Put("tip", "R", { { 6, top - 166, 264, 160 }, { 6, top - 236, 264, 160 }, { 6, top - 300, 264, 160 } })
    end
    -- your group on the left: five in a column, or the raid over the chat
    if not out.raid then
      local over = out.chat and out.chat.y1 / k or 960
      Put("raidside", "L", Steps({}, 6, { over - 176, over - 240, over - 300 }, { 400, 352, 304 }, 170), { n = 8, lines = 5 })
      Put("party", "L", { { 20, 190, 190, 260 }, { 20, 150, 190, 260 }, { 20, 60, 190, 260 } }, { n = 1, lines = 5 })
    end
    -- focus beside the block, distance by your target
    Put("focus", "C", { { 520, 640, 170, 34 }, { 520, 580, 170, 34 }, { 420, 560, 170, 34 }, { 420, 500, 170, 34 } })
    if g.needs.range then
      local t = out.target
      local x, y = (t.x2 - g.cx) / k, t.y1 / k
      Put("range", "C", { { x - 80, y - 36, 80, 32 }, { x + 6, y, 80, 32 }, { x + 6, y + 30, 80, 32 }, { x - 80, y - 66, 80, 32 }, { x + 6, y - 40, 80, 32 },
        { x + 130, y, 80, 32 } })
    end
    -- every enemy with your DoTs on it, a cure list, and what you should eat and drink
    if g.needs.moblist then Put("mobs", "C", { { -640, 420, 250, 180 }, { -600, 380, 250, 180 }, { -640, 300, 230, 180 }, { 390, 420, 250, 180 } }) end
    if g.needs.rinse then
      Put("cures", "C", { { 460, 420, 210, 200 }, { 460, 380, 210, 200 }, { 400, 340, 210, 200 }, { -700, 420, 210, 200 }, { -640, 380, 210, 200 } })
    end
    local right = out.map and 26 or 220
    Put("quests", "R", { { right, 300, 230, 260 }, { right, 270, 230, 220 }, { right, 262, 230, 160 } })
    Put("food", "R", { { 253, 190, 330, 34 }, { 253, 190, 250, 34 }, { 280, 230, 250, 34 } }, { n = 8 })
    -- now and then: loot rolls, buff timers, the flight bar, raid tools
    Put("rolls", "C", { { 190, 180, 350, 144 }, { -540, 180, 350, 144 }, { 190, 240, 300, 144 } }, { n = 1, lines = 4 })
    Put("buffdrop", "C", { { -120, 40, 240, 24 } })
    Put("flight", "C", { { -250, 80, 500, 48 } })
    Put("tools", "L", { { 230, 30, 252, 130 }, { 20, 30, 252, 130 } })
  end
  RL.Around = Around

  -- ---------------------------------------------------------------- putting it on the screen

  -- one screen pixel in UI units, and the screen in pixels
  function RL.Pixel()
    if not pfUI.pixel then GetPerfectPixel() end
    return pfUI.realpixel or (pfUI.api.ScreenPixel and pfUI.api.ScreenPixel(UIParent:GetEffectiveScale())) or 1
  end
  function RL.Screen()
    local p = RL.Pixel()
    return floor(UIParent:GetWidth() / p + .5), floor(UIParent:GetHeight() / p + .5), p
  end
  function RL.Known()
    local book = pfUI.cdm and pfUI.cdm.book
    if not book or not next(book) then return nil end
    return function(name) return book[string.lower(name)] ~= nil end
  end
  local BARFRAME = { bar1 = "pfActionBarMain", bar3 = "pfActionBarRight", bar4 = "pfActionBarVertical", bar5 = "pfActionBarLeft", bar6 = "pfActionBarTop" }
  local UNIT = { player = { "player", "pfPlayer" }, target = { "target", "pfTarget" }, tot = { "ttarget", "pfTargetTarget" }, pet = { "pet", "pfPet" } }

  -- writes a spec into the settings (cfg = pfUI_config, pos = its places); nothing on the screen moves yet
  function RL.Write(cfg, pos, spec, plan, p, W)
    local function N(v) return tostring(floor(v * p * 10000 + .5) / 10000) end
    local function At(name, x, y) pos[name] = { anchor = "TOPLEFT", xpos = x * p, ypos = -y * p, parent = "UIParent" } end
    local function Mid(name, b) pos[name] = { anchor = "TOP", xpos = ((b.x1 + b.x2) / 2 - W / 2) * p, ypos = -b.y1 * p, parent = "UIParent" } end
    local function Off(module) if type(cfg.disabled) == "table" then cfg.disabled[module] = "1" end end
    local function On(module) if type(cfg.disabled) == "table" and cfg.disabled[module] == "1" then cfg.disabled[module] = "0" end end
    -- one line of a pixel round everything
    for _, k in ipairs({ "default", "unitframes", "actionbars", "panels" }) do cfg.appearance.border[k] = k == "default" and "1" or "-1" end
    local b = max(1, floor((pfUI.pixel or p) / p + .5))

    -- unit frames
    for id, u in pairs(UNIT) do
      local box, s = plan[id], cfg.unitframes[u[1]]
      if box and s then
        local w, h = box.x2 - box.x1, box.y2 - box.y1
        local ph = max(3, floor(h * .1 + .5))
        s.visible = "1"
        s.pspace, s.pheight = "-1", N(ph)
        s.height = N(h - 3 * b - ph)
        s.portrait = (spec.face and id == "player") and "left" or "off"
        s.portraitwidth, s.portraitheight = "-1", "-1"
        s.width = N(w - 2 * b - (s.portrait == "left" and h - b or 0))
        At(u[2], box.x1 + b, box.y1 + b)
      end
    end
    -- your buffs are beside the map; the target's stand on its frame, yours bigger where the row of DoTs is missing
    cfg.unitframes.player.buffs, cfg.unitframes.player.debuffs = "off", "off"

    -- cast bars
    for id, u in pairs({ cast = "player", tcast = "target" }) do
      local box = plan[id]
      if box then
        local s = cfg.castbar[u]
        s.width, s.height = N(box.x2 - box.x1 - 2 * b), N(box.y2 - box.y1 - 2 * b)
        s.showicon = "0"
        At(u == "player" and "pfPlayerCastbar" or "pfTargetCastbar", box.x1 + b, box.y1 + b)
      end
    end

    -- power bar
    On("powerbar")
    cfg.powerbar.enable = plan.power and "1" or "0"
    if plan.power then
      local box = plan.power
      cfg.powerbar.width, cfg.powerbar.height = N(box.x2 - box.x1 - 2 * b), N(box.y2 - box.y1 - 2 * b)
      cfg.powerbar.show = "always"
      cfg.powerbar.textsize = tostring(max(8, floor((box.y2 - box.y1) * p * .8)))
      At("pfPowerBar", box.x1 + b, box.y1 + b)
    end

    -- swing timers: yours for melee, shots for hunters, none for casters
    local wants = { player = plan.swing, ranged = plan.shot, cast = plan.aim, target = false }
    for bar, box in pairs(wants) do
      cfg.swing[bar].enabled = box and "1" or "0"
      if box then
        cfg.swing[bar].width, cfg.swing[bar].height = N(box.x2 - box.x1 - 2 * b), N(box.y2 - box.y1 - 2 * b)
        if bar == "player" then cfg.swing.player.combined = "1" end
        if bar == "ranged" then cfg.swing.ranged.onebar = "1" end
        cfg.swing[bar].fontsize = tostring(max(7, floor((box.y2 - box.y1) * p * .8)))
        On("swing")
        cfg.swing.look.border = "pixel"
        At(({ player = "pfSwingPlayer", ranged = "pfSwingRanged", cast = "pfSwingCast" })[bar], box.x1 + b, box.y1 + b)
      end
    end

    -- the spell rows: exactly as wide as their box
    On("cdm")
    local bars = {}
    for _, d in ipairs({ { "main", "Cooldowns" }, { "util", "Utility" }, { "save", "Life savers" } }) do
      local box = plan[d[1]]
      if box then
        local long = box.up and box.y2 - box.y1 or box.x2 - box.x1
        local bar = { name = d[2], auto = "none", sort = "0", size = N(box.up and box.x2 - box.x1 or box.y2 - box.y1), spacing = "0", per = "12",
          vertical = box.up and "1" or "0", center = "1", alpha = "1", show = "always", click = "0", bg = "0", keys = "0",
          lclick = "use", rclick = "options", fit = N(long), spells = {} }
        -- (every spell of the row, also those not learned yet)
        for _, name in ipairs(RL.List(spec[d[1]])) do table.insert(bar.spells, { name = name, kind = "spell" }) end
        table.insert(bars, bar)
        At("pfCDM" .. table.getn(bars), box.x1, box.y1)
      end
    end
    -- (one spell stands on one bar only: the first that has it)
    local have = {}
    for _, bar in ipairs(bars) do
      for i = table.getn(bar.spells), 1, -1 do
        local k = string.lower(bar.spells[i].name)
        if have[k] then table.remove(bar.spells, i) else have[k] = true end
      end
    end
    for i = table.getn(cfg.cdm.bars), 1, -1 do table.remove(cfg.cdm.bars, i) end
    for _, bar in ipairs(bars) do table.insert(cfg.cdm.bars, bar) end

    -- your debuffs on the target
    cfg.dots.tb_on = plan.dots and "1" or "0"
    if plan.dots then
      local box = plan.dots
      local n, h = box.n, box.y2 - box.y1
      On("dots") On("dots-target")
      cfg.dots.tb_size, cfg.dots.tb_gap, cfg.dots.tb_slots = N(h), "0", tostring(n)
      cfg.dots.tb_grow, cfg.dots.tb_missing = "CENTER", "1"
      if type(cfg.dots.tb_list) ~= "table" then cfg.dots.tb_list = {} end
      for _, name in ipairs(RL.List(spec.track)) do
        local k = string.lower(name)
        if cfg.dots.tb_list[k] == nil then cfg.dots.tb_list[k] = "track" end
      end
      At("pfDotTargetBar", box.x1 + floor((box.x2 - box.x1 - n * h) / 2), box.y1)
    end

    -- combo points and totems
    cfg.plates.cpbar = plan.combo and "1" or "0"
    if plan.combo then
      local box = plan.combo
      cfg.plates.cpbarsize, cfg.plates.cpbargap = N(box.y2 - box.y1 - 8 / p), N(4)
      cfg.plates.cpbarshow = "target"
      Mid("pfComboBar", box)
    end
    if plan.totems then
      On("octototems")
      cfg.octototems.enable, cfg.octototems.layout, cfg.octototems.scale = "1", "together", "1"
      local gap = max(1, floor(4 * (plan.totems.y2 - plan.totems.y1) / 36 + .5))
      cfg.octototems.size, cfg.octototems.spacing = N(plan.totems.y2 - plan.totems.y1), N(gap)
      Mid("pfOctoTotems", plan.totems)
    end

    -- healers: the group in raid frames, also a party of five (one line)
    if plan.raid then
      local box, s = plan.raid, cfg.unitframes.raid
      local cw, ch = (box.x2 - box.x1) / box.n, (box.y2 - box.y1) / box.lines
      cfg.unitframes.raidforgroup = "1"
      cfg.unitframes.maxraid = "40"
      s.visible = "1"
      s.raidlayout, s.raidpadding = box.n .. "x" .. box.lines, "0"
      s.raidfill = box.n == 8 and "VERTICAL" or "HORIZONTAL"
      s.o_growy, s.o_growx = "DOWN", "RIGHT"
      s.pspace, s.pheight = "-1", N(3)
      s.portrait = "off"
      s.width, s.height = N(cw - 2 * b), N(ch - 3 * b - 3)
      At("pfRaidCluster", box.x1 + b, box.y1 + b)
    end

    -- action bars
    for id, name in pairs(BARFRAME) do
      local i = string.sub(id, 4)
      local box, s = plan[id], cfg.bars[id]
      s.enable = box and "1" or "0"
      if box then
        s.icon_size, s.spacing, s.formfactor, s.buttons = N((box.y2 - box.y1) - 2 * b), "0", "12 x 1", "12"
        s.scale = "1"
        s.background = "0"
        s.autohide = cfg.layouts.readybars == "hover" and i ~= "1" and "1" or "0"
        At(name, box.x1, box.y1)
      end
    end
    local st = plan.stance
    for i, name in pairs({ bar11 = "pfActionBarStances", bar12 = "pfActionBarPet" }) do
      local s = cfg.bars[i]
      s.icon_size, s.spacing, s.formfactor, s.background = N(st.y2 - st.y1 - 2 * b), "0", "10 x 1", "0"
      At(name, st.x1, st.y1)
    end
    local xp, xs = plan.xp, cfg.panel.xp
    xs.xp_mode, xs.xp_always = "HORIZONTAL", "1"
    xs.xp_width, xs.xp_height = N(xp.x2 - xp.x1 - 2 * b), N(xp.y2 - xp.y1 - 2 * b)
    At("pfExperienceBar", xp.x1 + b, xp.y1 + b)
    pos["pfReputationBar"] = nil

    -- the map with its icons down the side, buffs beside it
    if plan.map then
      local box, m = plan.map, cfg.mapstyle
      cfg.appearance.minimap.size = N(box.x2 - box.x1)
      cfg.appearance.minimap.zonetext = "on"
      At("pfMinimap", box.x1, box.y1)
      for k, v in pairs({ shape = "square", border = "solid", bordercolor = "black", bordersize = "1", outlineaccent = "0", glow = "none",
        art1 = "none", art2 = "none", art3 = "none", dock = "left", dockbtns = "tracking,mail,battlefield,friends,quests,options", docksplit = "1",
        docksize = N(floor(20 * (box.x2 - box.x1) / 187 + .5)), dockgap = "0", dockdist = "0", dockalign = "start", dockstrip = "0", dockshow = "show",
        zonebox = "1", barbox = "0", clock = "show", clockpos = "top" }) do m[k] = v end
      m.zonept, m.zonex, m.zoney = "BOTTOM", "0", "0"
      cfg.panel.micro.enable, cfg.panel.micro.style = "1", "flat"
      cfg.panel.other.minimap = "fps"
      At("pfPanelMicroButton", plan.menu.x1, plan.menu.y1 - floor(4 * (box.x2 - box.x1) / 187))
      pos["pfPanelMinimap"] = { anchor = "TOPLEFT", xpos = box.x1 * p, ypos = -(plan.menu.y2 + 1) * p, parent = "UIParent" }
      local bf, n = plan.buffs, plan.buffs.n
      local one = (bf.x2 - bf.x1) / n
      cfg.buffs.size, cfg.buffs.spacing = N(one - 2 * b), N(b)
      cfg.buffs.buffrowsize, cfg.buffs.debuffrowsize, cfg.buffs.textinside = tostring(n), tostring(n), "1"
      pos["pfBuffFrame"] = { anchor = "TOPRIGHT", xpos = (bf.x2 - W) * p, ypos = -bf.y1 * p, parent = "UIParent" }
      pos["pfDebuffFrame"], pos["pfWepBuffFrame"] = nil, nil
    end
  end

  -- the parts round the edges, and all combat text
  function RL.WriteAround(cfg, pos, spec, plan, p, W, H)
    local role = RL.Role(spec)
    local b = max(1, floor((pfUI.pixel or p) / p + .5))
    local function U(v) return floor(v * p + .5) end
    local function N(v) return tostring(floor(v * p * 10000 + .5) / 10000) end
    local function At(name, box, inset)
      local i = inset or 0
      pos[name] = { anchor = "TOPLEFT", xpos = (box.x1 + i) * p, ypos = -(box.y1 + i) * p, parent = "UIParent" }
    end
    local dis = cfg.disabled
    -- parts this spec has no use for are not loaded at all
    for _, m in ipairs({ "swing", "dots", "octototems", "rinse", "bulwark" }) do
      if not plan.needs[m] then dis[m] = "1" elseif m ~= "rinse" then dis[m] = "0" end
    end
    if plan.combo then dis["combopoints"] = "1" end
    cfg.range.enable = plan.range and "1" or "0"
    if plan.range then At("pfTargetRange", plan.range) end
    for _, u in ipairs({ "tttarget", "ptarget", "focustarget", "grouptarget", "grouppet" }) do cfg.unitframes[u].visible = "0" end

    -- chat and meters
    if plan.chat then
      local c = plan.chat
      cfg.chat.left.width, cfg.chat.left.height = N(c.x2 - c.x1 - 2 * b), N(c.y2 - c.y1 - 2 * b)
      cfg.chat.right.enable = "0"
      for _, side in ipairs({ "left", "center", "right" }) do cfg.panel.right[side] = "none" end
      pos["pfChatLeft"] = { anchor = "BOTTOMLEFT", xpos = (c.x1 + b) * p, ypos = (H - c.y2 + b) * p, parent = "UIParent" }
      pos["pfPanelLeft"], pos["pfPanelRight"], pos["pfChatRight"] = nil, nil, nil
    end
    local n = 0
    local modes = { tank = { "threat", "damage" }, heal = { "heal", "threat" } }
    for i, id in ipairs({ "meter1", "meter2" }) do
      local box, s = plan[id], cfg.meters["win" .. i]
      if box and s then
        n = n + 1
        s.width, s.height = N(box.x2 - box.x1 - 2 * b), N(box.y2 - box.y1 - 2 * b)
        s.mode = (modes[role] or { "damage", "threat" })[i]
        At("pfMeter" .. i, box, b)
      end
    end
    if n > 0 then cfg.meters.windows = tostring(n) end
    if plan.tip then
      cfg.tooltip.position = "free"
      pos["pfTooltipAnchor"] = { anchor = "TOPLEFT", xpos = plan.tip.x2 * p - 128, ypos = -(plan.tip.y2 * p - 72), parent = "UIParent" }
    end

    -- your group
    if plan.party then
      local box, s = plan.party, cfg.unitframes.group
      local each = (box.y2 - box.y1) / 5
      local h = floor(each * .7)
      cfg.unitframes.raidforgroup = "0"
      s.visible, s.hide_in_raid, s.portrait = "1", "1", "off"
      s.pspace, s.pheight = "-1", N(4)
      s.width, s.height = N(box.x2 - box.x1 - 2 * b), N(h - 3 * b - 4)
      for i = 1, 4 do
        pos["pfGroup" .. i] = { anchor = "TOPLEFT", xpos = (box.x1 + b) * p, ypos = -(box.y1 + floor((i - 1) * each) + b) * p, parent = "UIParent" }
      end
    end
    if plan.raidside then
      local box, s = plan.raidside, cfg.unitframes.raid
      local cw, ch = floor((box.x2 - box.x1) / 8), floor((box.y2 - box.y1) / 5)
      s.visible, s.portrait = "1", "off"
      s.raidlayout, s.raidpadding, s.raidfill = "8x5", "0", "VERTICAL"
      s.o_growy, s.o_growx = "DOWN", "RIGHT"
      s.pspace, s.pheight = "-1", N(3)
      s.width, s.height = N(cw - 2 * b), N(ch - 3 * b - 3)
      At("pfRaidCluster", box, b)
    end
    if plan.focus then
      local box, s = plan.focus, cfg.unitframes.focus
      local cast = floor((box.y2 - box.y1) * .32)
      local h = box.y2 - box.y1 - cast
      s.portrait, s.pspace, s.pheight = "off", "-1", N(3)
      s.width, s.height = N(box.x2 - box.x1 - 2 * b), N(h - 3 * b - 3)
      At("pfFocus", box, b)
      cfg.castbar.focus.width, cfg.castbar.focus.height = N(box.x2 - box.x1 - 2 * b), N(cast - 2 * b)
      pos["pfFocusCastbar"] = { anchor = "TOPLEFT", xpos = (box.x1 + b) * p, ypos = -(box.y1 + h + b) * p, parent = "UIParent" }
    end

    -- DoTs on every enemy: only where a spec lives from them, one bar for the target otherwise
    if plan.dots then
      cfg.dots.which = plan.mobs and "both" or "target"
      if plan.mobs then
        cfg.dots.rows, cfg.dots.cols, cfg.dots.showmine, cfg.dots.showraid, cfg.dots.showother, cfg.dots.incombat = "8", "1", "1", "0", "0", "1"
        cfg.dots.scale = "1"
        local line = floor((plan.mobs.y2 - plan.mobs.y1) / 8)
        cfg.dots.rowh, cfg.dots.spacing = N(line - 3), N(3)
        cfg.dots.iconsize, cfg.dots.marksize = N(line - 3), N(line - 3)
        cfg.dots.width = N(floor((plan.mobs.x2 - plan.mobs.x1) * .42))
        cfg.dots.icons = "5"
        At("pfDotTracker", plan.mobs)
      end
    end
    if plan.cures then
      cfg.rinse.scale, cfg.rinse.buttons = "1", "5"
      cfg.rinse.width, cfg.rinse.rowh = N(plan.cures.x2 - plan.cures.x1), N(floor((plan.cures.y2 - plan.cures.y1) / 6) - 2)
      At("pfRinse", plan.cures)
    end
    if plan.food then
      cfg.consumes.size, cfg.consumes.spacing, cfg.consumes.per = N(plan.food.y2 - plan.food.y1), N(2),
        tostring(max(1, floor((plan.food.x2 - plan.food.x1) / (plan.food.y2 - plan.food.y1 + 2))))
      cfg.consumes.vertical, cfg.consumes.hidecombat = "0", "1"
      At("pfConsumes", plan.food)
    end
    if plan.quests then
      pos["QuestWatchFrame"] = { anchor = "TOPRIGHT", xpos = (plan.quests.x2 - W) * p, ypos = -plan.quests.y1 * p, parent = "UIParent" }
    end
    if plan.procs then At("pfOctoProcs", plan.procs) end
    if plan.rolls then
      local each = (plan.rolls.y2 - plan.rolls.y1) / 4
      for i = 1, 4 do
        pos["pfLootRollFrame" .. i] = { anchor = "TOPLEFT", xpos = plan.rolls.x1 * p, ypos = -(plan.rolls.y1 + floor((i - 1) * each)) * p, parent = "UIParent" }
      end
    end
    if plan.buffdrop then At("pfWorldBuffs", plan.buffdrop) end
    if plan.flight then At("pfFlightBar", plan.flight) end
    if plan.tools then At("pfRaidTools", plan.tools) end

    -- combat text: every area sized to its box, the letters by what the spec does
    local t = cfg.sct
    if type(t) == "table" and type(t.areas) == "table" then
      local big = role == "tank" and { inc = 22, out = 17, heal = 17 } or role == "heal" and { inc = 17, out = 16, heal = 23 }
        or role == "caster" and { inc = 17, out = 25, heal = 16 } or { inc = 17, out = 21, heal = 16 }
      local grow = H / 1125 * p
      for key, id in pairs({ inc = "textin", out = "textout", heal = "textheal", note = "textnote" }) do
        local box, a = plan[id], t.areas[key]
        if a then
          a.enabled = box and true or false
          if box then
            local flat = key == "note"
            a.anim, a.dir, a.align = flat and "static" or "vertical", (key == "inc") and "down" or "up", "CENTER"
            a.width, a.height = U(box.x2 - box.x1), U(box.y2 - box.y1)
            a.size = max(10, floor((flat and 17 or big[key]) * grow + .5))
            a.time = flat and 2.5 or role == "caster" and 2.4 or 2
            a.crit, a.critPath, a.critOwn = flat and "normal" or "sticky", (not flat) and "same" or nil, nil
            a.critScale = flat and 1.1 or 1.3
            a.alpha, a.feel = 1, "steady"
            -- (messages pile up from the bottom of their box; the others move through the middle of theirs)
            a.x = U((box.x1 + box.x2) / 2 - W / 2)
            a.y = U(H / 2 - (flat and (box.y2 - (a.size + 8) / p / 2) or (box.y1 + box.y2) / 2))
          end
        end
      end
      if t.areas.extra then t.areas.extra.enabled = false end
      if type(t.gone) == "table" then t.gone.heal = nil end
      -- your own areas: beside the block, one over the other
      for i, key in ipairs(t.own or {}) do
        local a = t.areas[key]
        if a then a.x, a.y = U((math.mod(i, 2) == 1 and -1 or 1) * W * .22), U(H * (.24 - .08 * floor((i - 1) / 2))) end
      end
      -- fewer texts at once, small ones added up: quieter, and lighter in a raid
      t.maxLive, t.merge, t.mergeTime = 40, true, .5
      t.icons, t.spellNames = role ~= "melee", false
      t.throttlePower, t.regen = 3, false
      if type(t.plates) == "table" then
        t.plates.max, t.plates.merge, t.plates.stack, t.plates.clamp, t.plates.fallback = 5, true, true, true, "out"
        t.plates.size = max(10, floor((role == "caster" and 20 or 18) * grow + .5))
      end
      for _, name in ipairs({ "Incoming", "Outgoing", "Healing", "Notes", "Extra" }) do pos["pfCombatText" .. name] = nil end
    end
  end

  local function Say(msg) DEFAULT_CHAT_FRAME:AddMessage("|cff33ccffpfUI|r layouts: " .. msg) end
  -- C.layouts.ready = { from = the layout you had, made = { [layout name] = spec key }, zones = { [zone] = its layout before } }
  function RL.Store()
    local s = L.Store()
    if type(s.ready) ~= "table" then s.ready = {} end
    if type(s.ready.made) ~= "table" then s.ready.made = {} end
    for name in pairs(s.ready.made) do if not L.Has(name) then s.ready.made[name] = nil end end
    for name in pairs(s.ready.added or {}) do if not s.ready.made[name] then s.ready.added[name] = nil end end
    if s.ready.from and not L.Has(s.ready.from) then s.ready.from = nil end
    return s.ready, s
  end
  function RL.NameOf(spec)
    local r = RL.Store()
    for name, key in pairs(r.made) do if key == spec.key then return name end end
  end
  -- the spec whose layout is on now
  function RL.Now()
    local r, s = RL.Store()
    return r.made[s.current]
  end
  -- The settings a ready-made layout added (ones your own layout had never set): a layout switch fills settings in and
  -- never takes any away, so they are noted (r.added[layout] = list of paths) and taken out when it is left.
  local function Added(base, live, path, out)
    for k, v in pairs(live) do
      local b = base[k]
      if b == nil then
        local at = {}
        for i = 1, table.getn(path) do at[i] = path[i] end
        table.insert(at, k)
        table.insert(out, at)
      elseif type(v) == "table" and type(b) == "table" then
        table.insert(path, k)
        Added(b, v, path, out)
        table.remove(path)
      end
    end
    return out
  end
  function RL.TakeOut(name)
    local r = RL.Store()
    for _, at in ipairs(r.added and r.added[name] or {}) do
      local t, n = pfUI_config, table.getn(at)
      for i = 1, n - 1 do t = type(t) == "table" and t[at[i]] or nil end
      if type(t) == "table" then t[at[n]] = nil end
    end
  end
  local function Reload() (RL.Reload or ReloadUI)() end

  -- a spec's layout on. fresh: arranged anew, else a layout made before comes back with what you changed in it
  function RL.Apply(spec, fresh)
    if UnitAffectingCombat("player") then Say("not in combat.") return end
    local W, H, p = RL.Screen()
    if W < 600 or H < 400 then Say("your screen's size is not known yet, try again in a moment.") return end
    local r, s = RL.Store()
    local name = RL.NameOf(spec)
    if name and not fresh then
      if name == s.current then return end
      if not r.made[s.current] then r.from = s.current end
      L.Switch(name)
      Reload()
      return true
    end
    if not name and table.getn(s.list) >= 12 then
      Say("you have twelve layouts already: delete one first (UI layouts > Layouts).")
      return
    end
    -- always from your own layout, so nothing of another ready-made one is left in it
    if r.made[s.current] then
      if r.from then L.Switch(r.from) end
    else
      r.from = s.current
    end
    L.SaveCurrent()
    local from = s.current
    local before = L.CfgCopy()
    if not name then
      name = spec.name
      if L.Has(name) then name = spec.name .. " (ready)" end
      local err
      name, err = L.New(name)
      if not name then Say(err or "no layout made.") return end
      s.icons[name] = ICON .. spec.icon
      r.made[name] = spec.key
    end
    s.saved[name] = s.saved[name] or {}
    s.current = name
    -- places that named your layout (Automatic) get this one, or it would be gone at the next zone
    r.zones = r.zones or {}
    for z, n in pairs(s.byzone) do
      if n == from then r.zones[z] = from s.byzone[z] = name end
    end
    if type(C.position) ~= "table" then C.position = {} end
    -- (the clean letters first, then the places and sizes of this spec)
    local CT = pfUI.sct and pfUI.sct.CT
    if CT and CT.ApplyLook then CT.ApplyLook("clean") end
    local plan = RL.Plan(spec, W, H, RL.Known(), s.readymap ~= "0")
    if type(C.disabled) ~= "table" then C.disabled = {} end
    RL.Write(pfUI_config, C.position, spec, plan, p, W)
    RL.WriteAround(pfUI_config, C.position, spec, plan, p, W, H)
    r.added = r.added or {}
    r.added[name] = {}
    -- (the cooldown rows are swapped whole, the switched-off parts have their own rule: octo-layouts.lua ApplyCfg)
    for part, v in pairs(L.CfgCopy()) do
      if part ~= "disabled" and part ~= "cdm" and type(v) == "table" and type(before[part]) == "table" then
        Added(before[part], v, { part }, r.added[name])
      end
    end
    L.SaveCurrent()
    Reload()
    return true
  end
  -- your own layout again; the ready-made ones stay in the list
  function RL.Back()
    if UnitAffectingCombat("player") then Say("not in combat.") return end
    local r, s = RL.Store()
    if not r.made[s.current] or not r.from then return end
    for z, n in pairs(r.zones or {}) do if L.Has(n) then s.byzone[z] = n end end
    r.zones = nil
    L.Switch(r.from)
    Reload()
    return true
  end

  -- ---------------------------------------------------------------- the picture

  local COL = { player = { .16, .45, .22 }, pet = { .16, .38, .2 }, target = { .5, .15, .15 }, tot = { .4, .16, .16 }, power = { .2, .35, .8 },
    cast = { .75, .6, .2 }, tcast = { .6, .46, .16 }, swing = { .82, .82, .86 }, shot = { .82, .82, .86 }, aim = { .55, .75, .35 },
    dots = { .5, .3, .7 }, combo = { .9, .7, .15 }, totems = { .2, .5, .65 }, xp = { .4, .25, .6 }, raid = { .16, .4, .26 },
    chat = { .13, .14, .17 }, meter1 = { .3, .26, .16 }, meter2 = { .3, .2, .16 }, map = { .22, .3, .24 }, menu = { .3, .32, .36 }, buffs = { .3, .36, .5 } }
  RL.COL = COL
  RL.QUIET = { textin = true, textout = true, textheal = true, textnote = true, procs = true, tip = true, party = true, raidside = true, focus = true,
    range = true, mobs = true, cures = true, quests = true, food = true, rolls = true, buffdrop = true, flight = true, tools = true, stance = true }
  -- fills a frame with a spec's boxes, scaled down; spells with their own icons
  function RL.Paint(f, spec, w, h)
    f.tex = f.tex or {}
    local used = 0
    local function T(x1, y1, x2, y2, r, g, b, icon)
      used = used + 1
      local t = f.tex[used]
      if not t then
        t = f:CreateTexture(nil, "ARTWORK")
        f.tex[used] = t
      end
      if icon then
        t:SetTexture(icon)
        t:SetTexCoord(.1, .9, .1, .9)
        t:SetVertexColor(1, 1, 1, 1)
      else
        t:SetTexture("Interface\\Buttons\\WHITE8X8")
        t:SetTexCoord(0, 1, 0, 1)
        t:SetVertexColor(r, g, b, 1)
      end
      t:ClearAllPoints()
      t:SetPoint("TOPLEFT", f, "TOPLEFT", x1, -y1)
      t:SetWidth(max(1, x2 - x1))
      t:SetHeight(max(1, y2 - y1))
      t:Show()
    end
    local W, H = RL.Screen()
    local k = h / H
    -- (a wide screen: its middle is what counts)
    local off = (W * k - w) / 2
    local book = pfUI.cdm and pfUI.cdm.book or {}
    for _, b in ipairs(RL.Plan(spec, W, H, RL.Known(), L.Store().readymap ~= "0")) do
     -- (what is only there now and then is left out of the picture)
     if not RL.QUIET[b.id] then
      local x1, y1, x2, y2 = b.x1 * k - off, b.y1 * k, b.x2 * k - off, b.y2 * k
      -- (its corners are pushed in to the picture's own)
      if b.id == "map" or b.id == "menu" or b.id == "buffs" or b.id == "meter1" or b.id == "meter2" then x1, x2 = x1 - off, x2 - off end
      if b.id == "chat" then x1, x2 = x1 + off, x2 + off end
      local c = COL[b.id]
      local cols, lines = b.n or 1, b.lines or 1
      if string.find(b.id, "^bar") then cols = 12 end
      if b.id == "dots" or b.spells or b.id == "combo" or b.id == "totems" or b.id == "raid" or b.id == "buffs" or not c then
        c = c or { .24, .25, .29 }
        if b.up then cols, lines = 1, b.n end
        local cw, ch = (x2 - x1) / cols, (y2 - y1) / lines
        -- (icons of a row with few spells stay square, in its middle)
        if b.spells and not b.up and cw > ch then x1, cw = x1 + (x2 - x1 - cols * ch) / 2, ch end
        if b.id == "raid" or b.id == "buffs" then lines = min(lines, b.id == "buffs" and 2 or 8) end
        for l = 1, lines do
          for i = 1, cols do
            local e = b.spells and book[string.lower(b.spells[b.up and l or i] or "")]
            T(x1 + (i - 1) * cw, y1 + (l - 1) * ch, x1 + i * cw - .7, y1 + l * ch - .7, c[1], c[2], c[3], e and e.tex)
          end
        end
      else
        T(x1, y1, x2 - .5, y2 - .5, c[1], c[2], c[3])
      end
     end
    end
    for i = used + 1, table.getn(f.tex) do f.tex[i]:Hide() end
    return used
  end

  -- ---------------------------------------------------------------- the page

  local OU = pfUI.octoui
  local W = OU and OU.W
  local O = OU and OU.Options
  if not W or not O or not O.AddPage then return end

  local function Ask(text, fn)
    local open = _G["pfQuestionDialog"]
    if open and open:IsShown() then open:Hide() _G["pfQuestionDialog"] = nil end
    CreateQuestionDialog(text, fn, false)
  end
  local TW, PH, GAP = 368, 207, 10
  local function Build(p)
    local mine = RL.Mine()
    local spec = RL.MySpec()
    local on = RL.Now()
    local r, s = RL.Store()
    W.Heading(p, "Ready-made", { about = "Finished screens for your class, a different one for each spec. A click makes a new layout "
      .. "and puts it on; the layout you have now is kept as it is, and Go back returns to it. Everything in it can be moved and changed "
      .. "afterwards. Parts your spec has no use for (totem bars on a mage) are switched off in it, for more FPS. The game reloads once." })
    W.Card(p, "Pick your spec", { tip = "Click a picture. Your spells, sizes and screen are worked out for you." })
    local n = table.getn(mine)
    local box = W.Box(p, math.ceil(n / 2) * (PH + 58 + GAP) + GAP)
    RL.tiles = {}
    for i, one in ipairs(mine) do
      local sp = one
      local t = CreateFrame("Button", nil, box)
      RL.tiles[i] = t
      t:SetWidth(TW)
      t:SetHeight(PH + 58)
      t:SetPoint("TOPLEFT", box, "TOPLEFT", GAP + math.mod(i - 1, 2) * (TW + GAP), -GAP - floor((i - 1) / 2) * (PH + 58 + GAP))
      W.Flat(t, W.C.card, 1, W.C.line)
      local now = on == sp.key
      if now then t:SetBackdropBorderColor(.33, 1, .47, 1) end
      local shot = CreateFrame("Frame", nil, t)
      shot:SetPoint("TOPLEFT", t, "TOPLEFT", 1, -1)
      shot:SetWidth(TW - 2)
      shot:SetHeight(PH - 2)
      local back = shot:CreateTexture(nil, "BACKGROUND")
      back:SetTexture("Interface\\Buttons\\WHITE8X8")
      back:SetVertexColor(.075, .08, .095, 1)
      back:SetAllPoints(shot)
      RL.Paint(shot, sp, TW - 2, PH - 2)
      t.icon = t:CreateTexture(nil, "ARTWORK")
      t.icon:SetTexture(ICON .. sp.icon)
      t.icon:SetTexCoord(.07, .93, .07, .93)
      t.icon:SetWidth(38)
      t.icon:SetHeight(38)
      t.icon:SetPoint("BOTTOMLEFT", t, "BOTTOMLEFT", 10, 10)
      t.name = W.Font(t:CreateFontString(nil, "OVERLAY"), 14, 1, 1, 1)
      t.name:SetPoint("TOPLEFT", t.icon, "TOPRIGHT", 10, 1)
      t.name:SetText(sp.name .. ((now and "   |cff55ff77ON NOW|r") or (sp == spec and "   |cffffd24dyour spec|r") or ""))
      t.sub = W.Font(t:CreateFontString(nil, "OVERLAY"), 11, .82, .83, .87)
      t.sub:SetPoint("TOPLEFT", t.name, "BOTTOMLEFT", 0, -4)
      t.sub:SetWidth(TW - 70)
      t.sub:SetJustifyH("LEFT")
      t.sub:SetText(sp.about)
      W.Hover(t, .06)
      t:SetScript("OnClick", function()
        if RL.Now() == sp.key then
          Ask("Arrange the " .. sp.name .. " layout anew?\n\nWhat you moved in it goes back to the start.", function() RL.Apply(sp, true) end)
        else
          RL.Apply(sp)
        end
      end)
    end
    if n == 0 then W.Note(p, "No layouts for this class yet.") end
    W.Buttons(p, { { "Go back to " .. (r.from or "my layout"), function() RL.Back() end, 220,
      "Your own layout, exactly as it was. The ready-made one stays in your list." },
      { "Move frames", function() if pfUI.unlock then pfUI.unlock:Show() end end, 120, "Change what you like: it is kept in the layout you are in." } })
    W.Card(p, "What it changes", { tip = "Used the next time you pick a picture (click the one that is on to arrange it anew)." })
    W.Check(p, "Map, menu and buffs too", "The map in the corner with its icons down the side, the small menu over it, your buffs beside it.",
      function() return s.readymap ~= "0" end, function(v) s.readymap = v and "1" or "0" O:Rebuild("readylayouts") end)
    W.Check(p, "Hide action bars until the mouse is over them", "The main bar stays; the cooldown rows show what is ready.",
      function() return s.readybars == "hover" end, function(v) s.readybars = v and "hover" or "" end)
  end
  O:AddPage("UI layouts", "readylayouts", "Ready-made", Build)
end)
