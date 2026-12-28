if UpsiUI_Skip then return end pfUI:RegisterModule("layouts-ready", "vanilla", function ()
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
      { key = "holy", tab = 2, name = "Holy", icon = "Spell_Holy_HolyBolt", shape = "heal", w = 480, cols = 8, party = true, rows = "main,cast,power",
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

  -- (23 Dec 2026, user: "some for healers some for tanks some for dps in general then some for all which are just set
  -- differently. unique. some for ranged some for melee some for wide screen some for bad computers some for good") Six
  -- sets for every class. Arrangements like the popular ones on Wago (corner frames, centred healing, cockpit, ultrawide),
  -- drawn up from our own parts: nothing of theirs is copied. They take the spells of your spec that does that job.
  -- job = whose spells; edge = whose places for the parts round it; pull = keep everything inside a middle this wide
  -- (screen heights); light = fewer parts and plain effects; rich = all of it; hover = the other bars come with the mouse
  RL.SETS = { "TANKS", "HEALERS", "MELEE", "RANGED", "ANYONE", "SCREENS" }
  RL.GROUPS = {
    TANKS = {
      { key = "wall", name = "Shield wall", icon = "INV_Shield_05", shape = "guard", edge = "strip", w = 470, bars = "wide", rows = "save,main,own,power,util,cast",
        about = "The widest target of all, life savers right under it, everything in one wall.", text = "tank;vertical,24,down;vertical,14,up;float,20,up;stamp;1.3;steady;Expressway;1,.7,.3;plate;.9;" },
      { key = "watch", name = "Watchtower", icon = "Ability_Warrior_DefensiveStance", shape = "cross", w = 300, rows = "save,own,power,cast",
        about = "The boss over your head, taunts left, strikes right, you under it all.", text = "wide;vertical,22,down;vertical,15,up;vertical,19,up;shake;1.35;steady;Roboto;1,.85,.4;plate;.95;" },
      { key = "front", name = "Front line", icon = "Ability_Warrior_BattleShout", shape = "eyes", w = 400, bars = "low", rows = "save,main,own,power,util,cast",
        about = "You and the boss at eye height, one glance shows both.", text = "low;vertical,23,down;vertical,15,up;sway,18,up;punch;1.35;snappy;BigNoodleTitling;1,.6,.2;plate;1;" },
      { key = "crown", name = "Head up", icon = "Ability_Warrior_ShieldMastery", shape = "crown", w = 380, rows = "main,save,own,power,util,cast",
        about = "Boss, you and your main strikes over the fight, so your eyes stay up.", text = "tank;vertical,22,down;vertical,16,up;vertical,18,up;blizzard;1.3;smooth;ShareBold;1,.9,.6;plate;.95;" },
      { key = "anchor", name = "Anchor", icon = "Ability_Warrior_ShieldWall", shape = "split", w = 330, rows = "main,save,own,power,util,cast",
        about = "Everything about you left, everything about the boss right.", text = "sides;vertical,23,down;vertical,14,up;vertical,20,up;pow;1.3;steady;Myriad-Pro;.6,.85,1;plate;.9;" },
      { key = "guard", name = "Side guard", icon = "INV_Shield_04", shape = "dock", edge = "side", w = 270, bars = "wide", rows = "save,own,main,power,util,cast",
        about = "One tall block left of you; nothing stands in front of the boss.", text = "right;vertical,23,down;float,15,up;vertical,18,up;heartbeat;1.3;smooth;PT-Sans-Narrow-Bold;1,.75,.5;plate;.95;" },
    },
    HEALERS = {
      { key = "low", name = "Raid on the bars", icon = "Spell_Holy_PrayerOfHealing", shape = "gridlow", w = 640, cols = 8, party = true, rows = "own,main,cast,power",
        about = "All eight groups as one wide table right over your buttons.", text = "healer;vertical,16,down;float,22,up;vertical,16,up;zoom;1.3;smooth;Expressway;.6,1,.6;out;.9;" },
      { key = "band", name = "Wide band", icon = "Spell_Holy_Heal", shape = "gridlow", edge = "strip", w = 740, cols = 10, party = true, bars = "low", rows = "own,main,cast,power",
        about = "Four long lines of ten: the raid stays low and flat.", text = "sides;vertical,15,down;vertical,23,up;float,16,up;sticky;1.25;smooth;Roboto;.7,1,.8;out;.95;" },
      { key = "column", name = "Tall column", icon = "Spell_Holy_LayOnHands", shape = "side", cols = 4, w = 330, party = true, rows = "own,cast,main,power,util",
        about = "Four slim columns beside you, open floor in front of you.", text = "swap;vertical,16,down;sway,21,up;vertical,15,up;heartbeat;1.3;smooth;Myriad-Pro;.5,1,.7;out;.9;" },
      { key = "calm", name = "Calm centre", icon = "Spell_Nature_Tranquility", shape = "heal", edge = "guard", w = 440, cols = 8, below = true, party = true, bars = "low", rows = "own,cast,power,main",
        about = "The raid in the middle, your heals under it. For clicking on frames.", text = "healer;vertical,15,down;wave,21,up;vertical,15,up;throb;1.25;smooth;FiraSansCondensed-SemiBold;.8,1,.6;out;.9;" },
      { key = "right", name = "Right hand raid", icon = "Spell_Holy_Renew", shape = "side", edge = "wings", flip = true, cols = 4, w = 300, party = true, bars = "wide", rows = "cast,own,main,power,save",
        about = "The raid close to your mouse, target up, you under the rows.", text = "wide;vertical,16,down;float,23,up;sway,16,up;elastic;1.3;smooth;ShareBold;.6,1,.9;out;.95;" },
      { key = "watchful", name = "Watchful eye", icon = "Spell_Holy_InnerFire", shape = "crown", edge = "heal", w = 400, rows = "main,own,cast,power,util,save",
        about = "You and your target up high, the raid over the chat. For few groups.", text = "right;vertical,16,down;vertical,22,up;vertical,16,up;pow;1.3;smooth;PT-Sans-Narrow-Bold;1,1,.6;out;.95;" },
    },
    MELEE = {
      { key = "close", name = "Close combat", icon = "Ability_DualWield", shape = "eyes", edge = "guard", w = 330, rows = "own,power,main,util,cast",
        about = "Both frames beside you at eye height, strikes under your feet.", text = "burst;vertical,15,down;rocket,21,up;vertical,14,up;punch;1.5;snappy;BigNoodleTitling;1,.5,.2;plate;1.15;" },
      { key = "cross", name = "Crosshair", icon = "Ability_Rogue_Ambush", shape = "cross", edge = "scope", w = 270, bars = "low", rows = "own,power,cast",
        about = "The enemy on top, your strikes standing left and right of you.", text = "wide;vertical,15,down;vertical,23,up;vertical,14,up;stamp;1.6;snappy;SquadaOne;1,.3,.3;plate;1.05;1" },
      { key = "duel", name = "Duel", icon = "Ability_Dualwield", shape = "twin", edge = "strip", w = 470, face = true, bars = "low", rows = "main,power,own,util,cast",
        about = "You against them, face to face, over one wide row of strikes.", text = "sides;vertical,16,down;zigzag,20,up;vertical,14,up;shake;1.5;snappy;ShareBold;1,.8,.2;plate;1.1;" },
      { key = "dance", name = "Blade dance", icon = "Ability_Whirlwind", shape = "split", edge = "scope", w = 300, rows = "main,own,power,util,save,cast",
        about = "Your side, their side, and only your strikes between them.", text = "burst;vertical,15,down;float,22,up;vertical,14,up;flash;1.45;snappy;Roboto;1,.7,.1;out;1.2;" },
      { key = "storm", name = "Storm", icon = "Spell_Nature_Cyclone", shape = "crown", edge = "twin", w = 330, bars = "wide", rows = "main,own,power,util,save,cast",
        about = "Your strikes over the fight, the timers under you.", text = "swap;vertical,15,down;rocket,23,up;vertical,14,up;pow;1.55;snappy;Expressway;.5,.8,1;plate;1.1;1" },
      { key = "righthand", name = "Right hand", icon = "INV_Gauntlets_04", shape = "dock", edge = "heal", flip = true, w = 280, rows = "own,main,power,util,save,cast",
        about = "One tall block right of you, the whole fight stays free.", text = "right;vertical,15,down;sway,21,up;vertical,14,up;elastic;1.45;snappy;Myriad-Pro;1,.6,.5;plate;1.1;" },
    },
    RANGED = {
      { key = "far", name = "Far sight", icon = "Ability_Hunter_EagleEye", shape = "cross", edge = "pillars", w = 340, rows = "own,cast,power,save",
        about = "Your target up where you aim, spells left and right, a long cast bar.", text = "burst;vertical,16,down;float,24,up;vertical,15,up;zoom;1.5;smooth;Expressway;.6,.8,1;out;.95;" },
      { key = "turret", name = "Turret", icon = "Spell_Nature_WispSplode", shape = "tower", edge = "wings", w = 400, bars = "low", rows = "own,main,cast,power,util",
        about = "Stand still and shoot: target, spells and cast bar in one wide tower.", text = "swap;vertical,16,down;vertical,24,up;vertical,15,up;stamp;1.55;smooth;Roboto;1,.6,.2;out;.95;1" },
      { key = "kite", name = "Kite", icon = "Ability_Rogue_Sprint", shape = "split", edge = "pillars", w = 280, bars = "low", rows = "main,own,cast,power,util,save",
        about = "The middle stays open so you see where you run.", text = "wide;vertical,16,down;zigzag,21,up;vertical,15,up;flash;1.4;snappy;ShareBold;.6,1,.9;plate;1;" },
      { key = "horizon", name = "Horizon", icon = "Spell_Arcane_StarFire", shape = "crown", edge = "strip", w = 460, bars = "low", rows = "main,own,cast,power,util,save",
        about = "Wide and flat: spells over the fight, a cast bar as wide as they are.", text = "low;vertical,16,down;wave,22,up;vertical,15,up;elastic;1.45;smooth;Myriad-Pro;.9,.6,1;out;.95;" },
      { key = "left", name = "Left hand", icon = "Spell_Frost_IceStorm", shape = "dock", edge = "tower", w = 300, rows = "own,main,cast,power,util,save",
        about = "One tall block left of you, your enemies on the free side.", text = "right;vertical,16,down;float,23,up;vertical,15,up;pow;1.5;smooth;FiraSansCondensed-SemiBold;.5,.9,1;plate;.95;" },
      { key = "focus", name = "Focus", icon = "Spell_Holy_MindVision", shape = "eyes", edge = "base", w = 440, bars = "wide", rows = "own,cast,main,power,util",
        about = "Frames at eye height, the widest cast bar in the middle.", text = "burst;vertical,17,down;sway,24,up;vertical,16,up;throb;1.45;smooth;PT-Sans-Narrow-Bold;.8,.7,1;out;.9;" },
    },
    ANYONE = {
      { key = "classic", name = "Classic", icon = "INV_Misc_Head_Human_01", shape = "classic", edge = "twin", w = 360, face = true, rows = "own,main,power,util,cast",
        about = "You and your target top left, like the game had it, only clean.", text = "sides;vertical,17,down;vertical,19,up;vertical,16,up;normal;1.4;steady;PT-Sans-Narrow-Regular;1,1,.4;plate;1;" },
      { key = "mirror", name = "Mirror", icon = "Spell_Shadow_AntiShadow", shape = "wings", edge = "base", w = 460, bars = "wide", rows = "own,main,power,cast",
        about = "Left and right exactly alike, one wide block in the middle.", text = "sides;vertical,18,down;vertical,18,up;vertical,18,up;sticky;1.3;steady;Myriad-Pro;1,.85,.4;out;1;" },
      { key = "small", name = "Less is more", icon = "INV_Misc_Dust_02", shape = "tiny", edge = "scope", w = 300, hover = true, bars = "low", rows = "own,main,power,cast",
        about = "Tiny frames, one row of spells. The other bars come with the mouse.", text = "sides;vertical,14,down;vertical,16,up;vertical,14,up;normal;1.2;smooth;Expressway;1,1,1;plate;1;" },
      { key = "story", name = "Story", icon = "INV_Misc_Book_09", shape = "story", edge = "guard", w = 300, hover = true, rows = "own,main,power,cast",
        about = "You over the chat, your target over the meters: the world in between.", text = "low;vertical,15,down;float,18,up;vertical,15,up;sticky;1.25;smooth;LondrinaSolid;1,.9,.7;plate;.95;" },
      { key = "arena", name = "Arena", icon = "INV_Sword_48", shape = "eyes", edge = "wings", w = 480, face = true, rows = "save,main,own,power,util,cast",
        about = "For fighting players: savers on top, both frames close, a wide block.", text = "swap;vertical,19,down;vertical,21,up;vertical,18,up;punch;1.5;snappy;SquadaOne;1,.4,.2;plate;1.15;" },
      { key = "cockpit", name = "Cockpit", icon = "INV_Gizmo_02", shape = "split", edge = "guard", w = 420, bars = "wide", rows = "main,own,cast,power,util,save",
        about = "Two panels round one big row, the bars as a desk under it.", text = "wide;vertical,17,down;vertical,20,up;vertical,17,up;blizzard;1.4;steady;Share;.5,1,.9;out;1;" },
    },
    SCREENS = {
      { key = "wide", name = "Ultrawide centre", icon = "INV_Misc_Spyglass_03", shape = "wings", edge = "side", w = 420, pull = 1.78, bars = "line", rows = "own,main,power,util,cast",
        about = "For 21:9 and 32:9. Chat, map and meters come in to the middle: no turning your head.", text = "sides;vertical,17,down;vertical,22,up;vertical,16,up;stamp;1.45;steady;Roboto;1,.8,.3;out;1;" },
      { key = "open", name = "Ultrawide open", icon = "INV_Misc_Spyglass_02", shape = "split", edge = "side", w = 380, pull = 2.1, bars = "line", rows = "main,own,cast,power,util,save",
        about = "For 21:9 and 32:9. Two panels far apart, one line of buttons, the view free.", text = "burst;vertical,17,down;float,23,up;vertical,16,up;zoom;1.45;smooth;ShareBold;.5,.9,1;out;.95;" },
      { key = "feather", name = "Feather light", icon = "INV_Feather_04", shape = "tiny", edge = "base", w = 260, light = 2, bars = "low", rows = "own,main,power,cast",
        about = "For slow PCs: only what a fight needs. One meter, plain numbers, no effects.", text = "sides;vertical,15,down;vertical,16,up;vertical,15,up;normal;1.15;steady;PT-Sans-Narrow-Regular;1,1,1;plate;1.1;" },
      { key = "quick", name = "Light, all in", icon = "Spell_Nature_Invisibilty", shape = "twin", edge = "side", w = 420, light = 1, rows = "own,main,power,util,cast",
        about = "For older PCs: every raid part is there, with plain numbers and effects off.", text = "swap;vertical,16,down;vertical,17,up;vertical,15,up;normal;1.2;steady;FiraSansCondensed-Regular;1,1,.8;plate;1.1;" },
      { key = "show", name = "Showcase", icon = "INV_Misc_Gem_Diamond_02", shape = "wings", edge = "tower", w = 400, face = true, rich = true, bars = "wide", rows = "save,own,main,power,util,cast",
        about = "For fast PCs: faces, glowing crits, big numbers, every part in view.", text = "burst;vertical,18,down;rocket,26,up;vertical,18,up;stamp;1.7;snappy;BigNoodleTitling;1,.75,.15;out;1;1" },
      { key = "notebook", name = "Small screen", icon = "INV_Misc_Note_01", shape = "twin", edge = "guard", w = 330, bars = "low", light = 1, rows = "main,own,power,cast",
        about = "For laptops: a slim block and low bars leave most of the screen.", text = "low;vertical,17,down;vertical,19,up;vertical,17,up;normal;1.3;steady;PT-Sans-Narrow-Bold;1,.9,.5;plate;1;" },
    },
  }
  RL.SETNAME = { TANKS = "Tanks", HEALERS = "Healers", MELEE = "Melee", RANGED = "Ranged", ANYONE = "Anyone", SCREENS = "Screens & PCs" }
  RL.SETTIP = { TANKS = "Any class that tanks: the spells of your tank spec go in.", HEALERS = "Any healer: the raid in six different places.",
    MELEE = "Any class that hits things.", RANGED = "Any class that shoots or casts.", ANYONE = "For every class and spec, each set up in another way.",
    SCREENS = "Ultrawide screens, laptops, slow PCs and fast ones." }
  -- parts that are only for looks: not loaded in the light ones
  RL.LIGHT = { "art" }
  local JOB = { TANKS = { tank = 1 }, HEALERS = { heal = 1 }, MELEE = { melee = 1 }, RANGED = { shot = 1, caster = 1 } }
  for set, list in pairs(RL.GROUPS) do
    for _, spec in ipairs(list) do spec.class = set end
  end
  function RL.ListOf(which) return RL.SPECS[which or ""] or RL.GROUPS[which or ""] or pfUI.pvplayouts and pfUI.pvplayouts.ListOf(which) or {} end
  RL.ORDER = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" }
  RL.CLASSNAME = {}
  for _, c in ipairs(RL.ORDER) do RL.CLASSNAME[c] = string.sub(c, 1, 1) .. string.lower(string.sub(c, 2)) end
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
    -- (in brackets: the game's ipairs takes a second value, here the class, as "go on from there" and fails)
    for _, spec in ipairs((RL.Mine())) do if spec.tab == best then return spec end end
  end

  -- Another class's layout for you (22 Dec 2026, user: "view ALL layouts on here not just for my class"): their
  -- arrangement with the spells of your own spec. Rows only their class has (combo points, totems, shots) go, yours come.
  -- like = your spec whose spells it has, from = the class it was made for
  local OWN = { combo = "ROGUE,DRUID", totems = "SHAMAN", shot = "HUNTER", aim = "HUNTER", swing = "", dots = "", own = "" }
  local made = {}
  function RL.ForMe(spec)
    if spec and spec.pvp then return RL.PvpForMe(spec) end
    local mine, class = RL.Mine()
    if not spec or spec.class == class or not mine[1] then return spec end
    local like = RL.MySpec() or mine[1]
    -- (one for a job: your spec that does it, if your class has one)
    local job = JOB[spec.class]
    if job and not job[RL.Role(like)] then
      for _, one in ipairs(mine) do if job[RL.Role(one)] then like = one break end end
    end
    local key = spec.class .. "." .. spec.key
    local d = made[key]
    if d and d.like == like then return d end
    d = {}
    for k, v in pairs(spec) do d[k] = v end
    d.key, d.class, d.from, d.like, d.pet = key, class, spec.class, like, nil
    d.short, d.name = spec.name, RL.GROUPS[spec.class] and spec.name or RL.CLASSNAME[spec.class] .. " " .. spec.name
    d.main, d.util, d.save, d.track = like.main, like.util, like.save, like.track
    -- your own timers and points take the places of theirs, the rest of them stand before the power bar
    local own = {}
    for _, row in ipairs(RL.List(like.rows)) do if OWN[row] then table.insert(own, row) end end
    local rows, i = {}, 1
    for _, row in ipairs(RL.List(spec.rows)) do
      if OWN[row] then
        if own[i] then table.insert(rows, own[i]) i = i + 1 end
      else table.insert(rows, row) end
    end
    local at = 1
    for n, row in ipairs(rows) do if row == "power" then at = n end end
    while own[i] do table.insert(rows, at, own[i]) at, i = at + 1, i + 1 end
    d.rows = table.concat(rows, ",")
    if d.big and OWN[d.big] and not string.find("," .. d.rows .. ",", "," .. d.big .. ",", 1, true) then d.big = nil end
    made[key] = d
    return d
  end
  -- the spec of a saved key: "fury", or "DRUID.resto" for another class's
  function RL.SpecOf(key)
    if not key then return end
    local _, _, class, own = string.find(key, "^(%u+)%.(.+)$")
    for _, sp in ipairs(class and RL.ListOf(class) or not class and (RL.Mine()) or {}) do
      if sp.key == (own or key) or sp.key == key then return RL.ForMe(sp) end
    end
  end

  -- ---------------------------------------------------------------- the plan

  -- row heights (spell rows: as high as their icons are wide, up to this)
  RL.HIGH = { swing = 10, shot = 12, aim = 14, power = 14, main = 48, util = 32, save = 34, dots = 34, cast = 20, combo = 28, totems = 36, gap = 8 }
  -- (in the middle block a spell row fills the whole width, so its icons may be bigger)
  RL.WIDE = { main = 52, util = 42, save = 42 }
  -- (23 Dec 2026, user: "look how big buttons are when i pick the layouts") how big spell and action buttons are:
  -- C.layouts.readysize = small | large, nil = normal
  RL.SIZES = { small = .6, large = 1 }
  RL.NORMAL = .7
  local ICONS = { main = true, util = true, save = true, dots = true, totems = true }
  function RL.Button() return RL.SIZES[L.Store().readysize or ""] or RL.NORMAL end
  -- (23 Dec 2026, user: "give the menus options for if you are leveling or not") C.layouts.readylevel = yes | no, nil = by
  -- your level. Leveling: a tall experience bar with its numbers, room for more quests, one damage meter; no threat
  -- meter, raid grid, raid tools or food and flask bar. Else the experience bar only shows when reputation comes in.
  function RL.Leveling()
    local v = L.Store().readylevel
    if v == "yes" then return true elseif v == "no" then return false end
    local n = UnitLevel("player") or 60
    return n > 0 and n < (_G.MAX_PLAYER_LEVEL or 60)
  end
  function RL.Choice() return RL.Button() .. (RL.Leveling() and "l" or "") end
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
    local f = ICONS[kind] and g.f or 1
    local h = Px(g, ((g.spec.big == kind and RL.BIG[kind]) or RL.HIGH[kind]) * f)
    if kind == "gap" then return y + h end
    if kind == "main" or kind == "util" or kind == "save" then
      local list = Spells(g, kind)
      local n = table.getn(list)
      if n == 0 then return y end
      h = min(g.mid and Px(g, RL.WIDE[kind] * f) or h, floor(w / n))
      -- (even: every spell row has icons of one size, so the rows are one block)
      if g.spec.even then
        for _, other in ipairs({ "main", "util", "save" }) do if string.find(g.spec.rows, other, 1, true) then n = max(n, table.getn(Spells(g, other))) end end
        h = min(Px(g, RL.WIDE.main * f), floor(w / n))
        n = table.getn(list)
      end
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
      -- (small action bars: the frames keep clear of the rows, and stay on the screen)
      g.barhalf = max(g.barhalf, floor(w / 2 + .5))
      local half = g.barhalf + Px(g, 6)
      local top = min(foot, g.H - h - Px(g, 14))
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
      local size, h = Px(g, 48 * g.f), Px(g, 46)
      local x1 = g.cx - floor(w / 2)
      local x2 = x1 + w
      local y = foot - Tall(g, w, skip) - Px(g, 40)
      -- (another class's rows may be few: your frame, the savers and a pet under it still end over the bars)
      if g.spec.like then
        local under = Px(g, 46) + Px(g, 40)
        if g.spec.class == "HUNTER" or g.spec.class == "WARLOCK" then under = under + Px(g, 34) end
        y = min(y, foot - under - Px(g, 6))
      end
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
      local cols = g.spec.cols == 4 and 4 or 5
      local cw, ch = Px(g, cols == 4 and 74 or 66), Px(g, cols == 4 and 28 or 34)
      local y = foot - Tall(g, w) - 2 * h - Px(g, 14) - Px(g, 24)
      g.add("tcast", x1, y, x2, y + Px(g, 14))
      y = y + Px(g, 14)
      g.add("target", x1, y, x2, y + h)
      local by = Rows(g, x1, y + h, x2) + h
      g.add("player", x1, by - h, x2, by)
      local grid, tall = cols * cw, 40 / cols * ch
      local rx = g.spec.flip and (x2 + Px(g, 8)) or (x1 - Px(g, 8) - grid)
      g.add("raid", rx, by - tall, rx + grid, by, { n = cols, lines = 40 / cols })
      local ox = g.spec.flip and (x1 - Px(g, 186)) or (x2 + Px(g, 6))
      g.add("tot", ox + (g.spec.flip and Px(g, 60) or 0), y, ox + (g.spec.flip and Px(g, 180) or Px(g, 120)), y + Px(g, 26))
      Extra(g, "save", ox, by - Px(g, 34), ox + Px(g, 180))
      Extra(g, "util", ox, by - Px(g, 74), ox + Px(g, 180))
    end,
    -- you and your target beside your character at eye height, the rows under your feet
    eyes = function(g, w, foot)
      local side, h = Px(g, 220), Px(g, 48)
      local x1 = g.cx - floor(w / 2)
      Rows(g, x1, foot - Tall(g, w) - Px(g, 24), x1 + w)
      local l, r, y = g.cx - Px(g, 150), g.cx + Px(g, 150), Px(g, 480)
      g.add("player", l - side, y, l, y + h)
      g.pety, g.petx = Extra(g, "save", l - side, y + h, l), l - side
      Target(g, r, y, r + side, y + h)
      Extra(g, "util", r, y + h + Px(g, 14), r + side)
      g.add("tot", r + side - Px(g, 120), y - Px(g, 28), r + side, y - Px(g, 4))
    end,
    -- the enemy over your head, spells standing left and right of you, you under it
    cross = function(g, w, foot)
      local skip = { main = true, util = true }
      local h = Px(g, 48)
      local x1 = g.cx - floor(w / 2)
      local x2 = x1 + w
      local y = foot - Tall(g, w, skip) - h - Px(g, 24)
      g.add("player", x1, y, x2, y + h)
      Rows(g, x1, y + h, x2, skip)
      Extra(g, "save", x1 - Px(g, 186), y + h - Px(g, 34), x1 - Px(g, 6))
      g.pety, g.petx = y + h, x1 - Px(g, 130)
      local ty = Px(g, 290)
      Target(g, x1, ty, x2, ty + Px(g, 44))
      g.add("tot", x2 + Px(g, 4), ty, x2 + Px(g, 124), ty + Px(g, 26))
      local size = Px(g, 48 * g.f)
      for i, kind in ipairs({ "util", "main" }) do
        local list = Spells(g, kind)
        local n = table.getn(list)
        if n > 0 then
          local at = i == 1 and (g.cx - Px(g, 150) - size) or (g.cx + Px(g, 150))
          local top = floor(Px(g, 520) - n * size / 2)
          g.add(kind, at, top, at + size, top + n * size, { n = n, spells = list, up = true })
        end
      end
    end,
    -- frames and your main spells over the fight, the rest under you
    crown = function(g, w, foot)
      local side, h = Px(g, 210), Px(g, 46)
      local x1 = g.cx - floor(w / 2)
      local x2 = x1 + w
      local y = Px(g, 300)
      Row(g, "main", x1, y, x2)
      g.add("player", x1 - side, y, x1, y + h)
      Target(g, x2, y, x2 + side, y + h)
      g.add("tot", x2 + side - Px(g, 120), y - Px(g, 28), x2 + side, y - Px(g, 4))
      g.pety, g.petx = y + h, x1 - side
      local skip = { main = true }
      Rows(g, x1, foot - Tall(g, w, skip) - Px(g, 24), x2, skip)
    end,
    -- all about you left, all about your target right, your main spells low in the middle
    split = function(g, w, foot)
      local mine, theirs = { power = 1, swing = 1, shot = 1, aim = 1, save = 1 }, { dots = 1, util = 1 }
      local x1 = g.cx - floor(w / 2)
      local skip = {}
      for k in pairs(mine) do skip[k] = true end
      for k in pairs(theirs) do skip[k] = true end
      Rows(g, x1, foot - Tall(g, w, skip) - Px(g, 24), x1 + w, skip)
      local side, h = Px(g, 240), Px(g, 50)
      local far = max(Px(g, 215), floor(w / 2) + Px(g, 8))
      local y = Px(g, 640)
      local l, r = g.cx - far, g.cx + far
      g.add("player", l - side, y, l, y + h)
      Target(g, r, y, r + side, y + h)
      g.add("tot", r, y - Px(g, 28), r + Px(g, 120), y - Px(g, 4))
      local a, b = y + h, y + h + Px(g, 14)
      for _, kind in ipairs(RL.List(g.spec.rows)) do
        if mine[kind] then a = Row(g, kind, l - side, a, l) elseif theirs[kind] then b = Row(g, kind, r, b, r + side) end
      end
      g.pety, g.petx = a, l - side
    end,
    -- one tall block left (or right) of you; nothing in front of the enemy
    dock = function(g, w, foot)
      local h = Px(g, 48)
      local mid = g.cx + (g.spec.flip and 1 or -1) * Px(g, 340)
      local x1 = mid - floor(w / 2)
      local x2 = x1 + w
      local y = min(Px(g, 520), foot - Tall(g, w) - 2 * h - Px(g, 14) - Px(g, 54))
      g.add("tcast", x1, y, x2, y + Px(g, 14))
      y = y + Px(g, 14)
      g.add("target", x1, y, x2, y + h)
      if g.spec.flip then g.add("tot", x2 + Px(g, 6), y, x2 + Px(g, 126), y + Px(g, 26))
      else g.add("tot", x1 - Px(g, 126), y, x1 - Px(g, 6), y + Px(g, 26)) end
      y = Rows(g, x1, y + h, x2)
      g.add("player", x1, y, x2, y + h)
      g.pety, g.petx = y + h, x1
    end,
    -- you and your target in the top left corner
    classic = function(g, w, foot)
      local side, h = Px(g, 232), Px(g, 54)
      local x, y = g.edge + Px(g, 20), Px(g, 36)
      local x1 = g.cx - floor(w / 2)
      Rows(g, x1, foot - Tall(g, w) - Px(g, 24), x1 + w)
      g.add("player", x, y, x + side, y + h)
      g.pety, g.petx = Extra(g, "save", x, y + h, x + side), x
      x = x + side + Px(g, 20)
      Target(g, x, y, x + side, y + h)
      g.add("tot", x, y + h + Px(g, 18), x + Px(g, 120), y + h + Px(g, 42))
    end,
    -- small and close: two slim frames, the rows, nothing else
    tiny = function(g, w, foot)
      local h = Px(g, 28)
      local half = floor(w / 2)
      local x1 = g.cx - half
      local x2 = x1 + 2 * half
      local y = min(Px(g, 690), foot - Tall(g, 2 * half) - h - Px(g, 40))
      g.add("player", x1, y, g.cx - Px(g, 2), y + h)
      g.add("target", g.cx + Px(g, 2), y, x2, y + h)
      g.add("tcast", g.cx + Px(g, 2), y - Px(g, 12), x2, y)
      g.add("tot", x2 + Px(g, 4), y, x2 + Px(g, 84), y + Px(g, 20))
      g.pety, g.petx = y, x1 - Px(g, 126)
      Rows(g, x1, y + h + Px(g, 2), x2)
    end,
    -- you over the chat, your target over the meters
    story = function(g, w, foot)
      local side, h = Px(g, 260), Px(g, 50)
      local x1 = g.cx - floor(w / 2)
      Rows(g, x1, foot - Tall(g, w) - Px(g, 16), x1 + w)
      local y = Px(g, 975 - 34) - h
      local l, r = g.edge + Px(g, 4), g.W - g.edge - Px(g, 4)
      g.add("player", l, y, l + side, y + h)
      g.add("target", r - side, y, r, y + h)
      g.add("tcast", r - side, y - Px(g, 14), r, y)
      g.add("tot", r - side, y - Px(g, 42), r - side + Px(g, 120), y - Px(g, 18))
      g.pety, g.petx = y - Px(g, 38), l
    end,
    -- healer: the raid as one flat table on the action bars, the rows on top of it
    gridlow = function(g, w, foot)
      local cols = g.spec.cols
      local lines = 40 / cols
      local cw, ch = floor(w / cols), Px(g, 28)
      w = cols * cw
      local x1 = g.cx - floor(w / 2)
      local gy = foot - lines * ch - Px(g, 8)
      g.add("raid", x1, gy, x1 + w, gy + lines * ch, { n = cols, lines = lines })
      local rw = Px(g, 340)
      local rx = g.cx - floor(rw / 2)
      Rows(g, rx, gy - Tall(g, rw) - Px(g, 8), rx + rw)
      local side, h = Px(g, 210), Px(g, 46)
      local y = gy - h - Px(g, 56)
      local l, r = rx - Px(g, 6), rx + rw + Px(g, 6)
      g.add("player", l - side, y, l, y + h)
      g.pety, g.petx = y - Px(g, 40), l - side
      Extra(g, "save", l - side, y + h, l)
      Target(g, r, y, r + side, y + h)
      Extra(g, "util", r, y + h + Px(g, 14), r + side)
      g.add("tot", r, y - Px(g, 30), r + Px(g, 120), y - Px(g, 4))
    end,
  }

  -- the action bars at the bottom: rows of twelve, two bars of half size on top
  local function Bars(g, how)
    -- (23 Dec 2026, user: "the gap across the whole bottom row") the buttons stand on the screen's edge. The experience bar
    -- lies over them: at level 60 there is none, and under them it left a gap
    local bottom = g.H
    local xp = Px(g, g.level and 18 or 10)
    local cell = Px(g, 44 * g.f)
    local w = 12 * cell
    local x1 = g.cx - w / 2
    if how == "wide" then
      -- two blocks of two rows side by side
      cell = Px(g, 36 * g.f)
      w = 24 * cell
      x1 = g.cx - w / 2
      local y = bottom - 2 * cell
      g.add("bar1", x1, y + cell, x1 + w / 2, y + 2 * cell)
      g.add("bar6", x1, y, x1 + w / 2, y + cell)
      g.add("bar5", x1 + w / 2, y + cell, x1 + w, y + 2 * cell)
      g.add("bar3", x1 + w / 2, y, x1 + w, y + cell)
      g.add("xp", x1, y - xp, x1 + w, y)
      g.barhalf = w / 2
      return y - xp
    end
    if how == "line" then
      -- one line of three bars, the fourth small over it; too narrow a screen gets the low ones
      if g.W - 2 * g.edge >= 36 * cell + Px(g, 940) then
        local y = bottom - cell
        x1 = g.cx - 18 * cell
        for i, id in ipairs({ "bar6", "bar1", "bar5" }) do g.add(id, x1 + (i - 1) * w, y, x1 + i * w, y + cell) end
        local small = floor(cell / 2)
        g.add("bar3", g.cx - 6 * small, y - small, g.cx + 6 * small, y)
        g.add("xp", x1, y - small - xp, x1 + 3 * w, y - small)
        g.barhalf = 18 * cell
        return y - small - xp
      end
      how = "low"
    end
    local rows = how == "low" and { "bar6", "bar1" } or { "bar6", "bar1", "bar5" }
    local y = bottom - table.getn(rows) * cell
    local top = y
    for _, id in ipairs(rows) do
      g.add(id, x1, y, x1 + w, y + cell)
      y = y + cell
    end
    local small = cell / 2
    if small ~= floor(small) then small = floor(small) end
    g.add("xp", x1, top - small - xp, x1 + w, top - small)
    local sx = g.cx - 12 * small
    g.add("bar3", sx, top - small, g.cx, top)
    if how == "low" then g.add("bar5", g.cx, top - small, g.cx + 12 * small, top)
    else g.add("bar4", g.cx, top - small, g.cx + 12 * small, top) end
    g.barhalf = w / 2
    return top - small - xp
  end

  -- (24 Dec 2026, user: "make sure when we try a new layout our macros come over too") What is on your buttons is never
  -- touched, but a layout may hide the bar a macro is on, and it has cooldown rows of its own. So:
  -- which of the action bars that are on hold a macro ({ ["4"] = true }), and the macros on the cooldown rows, in order
  function RL.Macros(cfg)
    local on, list, seen = {}, {}, {}
    for i = 1, 10 do
      local s = type(cfg.bars) == "table" and cfg.bars["bar" .. i]
      if s and s.enable == "1" and HasAction and GetActionText then
        for slot = (i - 1) * 12 + 1, i * 12 do
          local text = HasAction(slot) and GetActionText(slot)
          if text and text ~= "" then on[tostring(i)] = true break end
        end
      end
    end
    for at, bar in ipairs(type(cfg.cdm) == "table" and type(cfg.cdm.bars) == "table" and cfg.cdm.bars or {}) do
      for _, e in ipairs(bar.spells or {}) do
        local m = e.kind == "macro" and pfUI.cdm and pfUI.cdm.Macro and pfUI.cdm.Macro(e.name)
        if m and not seen[string.lower(e.name)] and table.getn(list) < 12 then
          seen[string.lower(e.name)] = true
          table.insert(list, { e = L.Copy(e), tex = m.tex, bar = bar, at = at })
        end
      end
    end
    return on, list
  end
  -- (the building blocks, for modules/layouts-forever.lua)
  RL.kit = { Px = Px, Spells = Spells, Row = Row, Rows = Rows, Tall = Tall, Target = Target, Bars = Bars }
  -- those of your own layout, also while a ready-made one is on (asked again at most once a second: the page draws many)
  local kept = {}
  local function Kept()
    local r, s = RL.Store()
    local from = r.made[s.current] and r.from and s.saved[r.from] and r.from
    local key = s.current .. ">" .. (from or "") .. ">" .. floor(GetTime())
    if kept.key ~= key then
      local cfg = from and L.Cfg(s, s.saved[from])
      kept.on, kept.list = RL.Macros(type(cfg) == "table" and cfg or C)
      kept.key = key
    end
    return kept.on, kept.list
  end
  -- their rows, on top of the action bars; returns the new top
  local function KeepRows(g, y, out)
    local on, list = Kept()
    if on["4"] and not out.bar4 then
      local h = Px(g, 22 * g.f)
      g.add("bar4", g.cx - 6 * h, y - h, g.cx + 6 * h, y)
      y = y - h
    end
    local n = table.getn(list)
    if n > 0 then
      local h = Px(g, 30 * g.f)
      local x1 = g.cx - floor(n * h / 2)
      local names, icons, entries = {}, {}, {}
      for i, m in ipairs(list) do names[i], icons[i], entries[i] = m.e.name, m.tex, m.e end
      g.add("macros", x1, y - h, x1 + n * h, y, { n = n, spells = names, icons = icons, entries = entries, bar = list[1].bar })
      y = y - h
    end
    return y
  end

  RL.kit.KeepRows, RL.kit.Kept = KeepRows, Kept

  -- a spec's boxes: { { id, x1, y1, x2, y2, n, spells, lines, up } } in screen pixels from the top left.
  -- known(name) picks the spells; all = the map and the buffs too
  -- (bare: only the block itself, for the small pictures)
  function RL.Plan(spec, W, H, known, all, bare)
    local out = {}
    local g = { W = W, H = H, k = H / 1125, cx = floor(W / 2), spec = spec, known = known, f = RL.Button(), level = RL.Leveling(), edge = 0 }
    -- (a very wide screen: the edges come in to the middle)
    if spec.pull then g.edge = max(0, floor((W - H * spec.pull) / 2)) end
    g.add = function(id, x1, y1, x2, y2, more)
      local b = more or {}
      b.id, b.x1, b.y1, b.x2, b.y2 = id, floor(x1 + .5), floor(y1 + .5), floor(x2 + .5), floor(y2 + .5)
      table.insert(out, b)
      out[id] = b
    end
    -- (the Forever and Classic ones put everything somewhere of its own: modules/layouts-forever.lua)
    if spec.fv and RL.ForeverPlan then return RL.ForeverPlan(g, out, all, bare) end
    if spec.pvp and RL.PvpPlan then return RL.PvpPlan(g, out, all, bare) end
    -- (an even width: both halves are the same)
    local w = 2 * floor(spec.w * g.k / 2 + .5)
    local foot = KeepRows(g, Bars(g, spec.bars or "stack"), out)
    RL.SHAPES[spec.shape](g, w, foot)
    -- the pet of a hunter or warlock, small, under your frame
    if not g.haspet and g.petx and (spec.class == "HUNTER" or spec.class == "WARLOCK") then
      g.add("pet", g.petx, g.pety + Px(g, 4) - (g.petup or 0), g.petx + Px(g, 120), g.pety + Px(g, 30) - (g.petup or 0))
    end
    -- stances and pet spells: left of the action bars, over the frame when that stands there
    local cell = Px(g, 22)
    local sx = g.cx - g.barhalf - Px(g, 8) - 10 * cell
    local sy = H - cell
    if g.stancey then sy = g.stancey - cell - Px(g, 6) end
    g.add("stance", sx, sy, sx + 10 * cell, sy + cell, { n = 10 })
    if all then
      local size = Px(g, 187)
      local right = W - g.edge - Px(g, 26)
      g.add("map", right - size, Px(g, 54), right, Px(g, 54) + size)
      g.add("menu", right - size, Px(g, 14), right, Px(g, 34))
      local one, n = Px(g, 31), 12
      local bx = right - size - Px(g, 40)
      g.add("buffs", bx - n * one, Px(g, 54), bx, Px(g, 54) + 4 * one, { n = n, lines = 4 })
    end
    g.needs = RL.Needs(spec, out)
    out.needs, out.level = g.needs, g.level
    if not bare then RL.Around(g, out) end
    return out
  end

  -- ---------------------------------------------------------------- everything else that can be on the screen

  -- what a spec does: tank | heal | melee | caster | shot
  local HEAL = { PALADINholy = true, PRIESTdisc = true, PRIESTholy = true, SHAMANresto = true, DRUIDresto = true }
  local CASTS = { MAGE = true, WARLOCK = true, PRIEST = true, SHAMANele = true, DRUIDbalance = true }
  function RL.Role(spec)
    -- (another class's layout: what you do counts, not what they do)
    if spec.like then return RL.Role(spec.like) end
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
        local x = from == "L" and g.edge + P(t[1]) or from == "R" and W - g.edge - P(t[1]) - w or g.cx + P(t[1])
        local y = P(t[2])
        -- (a pixel lost in rounding: on the edge, not over it)
        if y + h > H and y + h <= H + 2 then y = H - h end
        if Free(out, x, y, x + w, y + h, W, H) then g.add(id, x, y, x + w, y + h, more) return true end
      end
    end
    local function Steps(list, x, ys, ws, h)
      for _, y in ipairs(ys) do for _, w in ipairs(ws) do table.insert(list, { x, y, w, h }) end end
      return list
    end
    local spec = g.spec
    local role = RL.Role(spec)
    local S = RL.StyleOf(spec)
    local A = RL.EDGES[spec.edge or spec.shape] or RL.EDGES.wings
    -- the free place nearest to the one wanted (x from the middle, y from the top), never over your character
    local yx1, yx2, yy1, yy2 = g.cx - P(58), g.cx + P(58), P(330), P(600)
    local function Near(id, x, y, w, h, more)
      w, h = P(w), P(h)
      local x0, y0, step = g.cx + P(x), P(y), P(26)
      local function Try(at, up)
        if at < yx2 and yx1 < at + w and up < yy2 and yy1 < up + h then return end
        if Free(out, at, up, at + w, up + h, W, H) then g.add(id, at, up, at + w, up + h, more) return true end
      end
      if Try(x0, y0) then return true end
      for r = 1, 26 do
        local d = r * step
        for i = -r, r do
          local o = i * step
          if Try(x0 + o, y0 - d) or Try(x0 + o, y0 + d) or Try(x0 - d, y0 + o) or Try(x0 + d, y0 + o) then return true end
        end
      end
    end
    -- combat text first, where this spec wants it; then what BigWigs says and shows
    Near("bwtext", -190, S.high and 60 or 128, 380, 72)
    Near("textnote", -150, S.note, 300, 104)
    for _, id in ipairs({ "textin", "textout", "textheal" }) do
      local t = S.box[id]
      Near(id, t[1], t[2], t[3], t[4])
    end
    Near("bwbig", A.big[1], A.big[2], 270, 58)
    Near("procs", A.procs[1], A.procs[2], 64, 64)
    -- the bottom corners: chat left, two meters right, the tooltip on top of them
    local low = { 975, 900, 830, 760, 690, 620 }
    Put("chat", "L", Steps({}, 0, low, { 400, 360, 330, 300, 270 }, 150))
    Put("meter1", "R", Steps({}, 0, low, { 250, 225, 205 }, 150))
    if out.meter1 then
      local mw, my = (out.meter1.x2 - out.meter1.x1) / k, out.meter1.y1 / k
      if not g.level and not (spec.light and spec.light > 1) then Put("meter2", "R", { { mw, my, mw, 150 }, { 0, my - 154, mw, 150 }, { 0, my - 230, mw, 150 } }) end
      local top = min(out.meter1.y1, out.meter2 and out.meter2.y1 or H) / k
      Put("tip", "R", { { 6, top - 166, 264, 160 }, { 6, top - 236, 264, 160 }, { 6, top - 300, 264, 160 } })
    end
    -- your group on the left: five in a column, or the raid over the chat
    if not out.raid then
      local over = out.chat and out.chat.y1 / k or 960
      if not g.level then Put("raidside", "L", Steps({}, 6, { over - 176, over - 240, over - 300 }, { 400, 352, 304 }, 170), { n = 8, lines = 5 }) end
      Put("party", "L", { { 20, 190, 190, 260 }, { 20, 150, 190, 260 }, { 20, 60, 190, 260 } }, { n = 1, lines = 5 })
    end
    -- focus beside the block, distance by your target
    Put("focus", "C", { { 520, 640, 170, 34 }, { 520, 580, 170, 34 }, { 420, 560, 170, 34 }, { 420, 500, 170, 34 } })
    if g.needs.range then
      local t = out.target
      local x, y = (t.x2 - g.cx) / k, t.y1 / k
      Put("range", "C", { { x - 80, y - 36, 80, 32 }, { x + 6, y, 80, 32 }, { x + 6, y + 30, 80, 32 }, { x - 80, y - 66, 80, 32 }, { x + 6, y - 40, 80, 32 },
        { x + 130, y, 80, 32 }, { x + 6, y - 72, 80, 32 }, { x + 6, y - 110, 80, 32 }, { x + 130, y - 72, 80, 32 } })
    end
    local right = out.map and 26 or 220
    if g.level then Put("quests", "R", { { right, 300, 230, 400 }, { right, 270, 230, 330 } }) end
    if not out.quests then Put("quests", "R", { { right, 300, 230, 260 }, { right, 270, 230, 220 }, { right, 262, 230, 160 } }) end
    if not g.level then Put("food", "R", { { 253, 190, 330, 34 }, { 253, 190, 250, 34 }, { 280, 230, 250, 34 } }, { n = 8 }) end
    -- every enemy with your DoTs on it, a cure list, BigWigs' timers and pictures
    if g.needs.dots then Near("mobs", A.mobs[1], A.mobs[2], 250, 180) end
    if g.needs.rinse then Near("cures", A.cures[1], A.cures[2], 210, 200) end
    Near("bwbars", A.bars[1], A.bars[2], 220, 170)
    Near("bwsign", A.sign[1], A.sign[2], 90, 90)
    -- now and then: loot rolls, buff timers, the flight bar, raid tools
    Near("rolls", A.rolls[1], A.rolls[2], 350, 144, { n = 1, lines = 4 })
    Near("buffdrop", -120, 40, 240, 24)
    Near("flight", -250, 80, 500, 48)
    if not g.level then Put("tools", "L", { { 230, 30, 252, 130 }, { 20, 30, 252, 130 }, { 510, 30, 252, 130 }, { 230, 190, 252, 130 }, { 20, 470, 252, 130 } }) end
    -- where you type, over the chat
    if out.chat then
      local c = out.chat
      local h = P(26)
      if Free(out, c.x1, c.y1 - h, c.x2, c.y1, W, H) then g.add("typing", c.x1, c.y1 - h, c.x2, c.y1) end
    end
    -- the small ones the game and pfUI show now and then: their size is in UI units, so it goes by the UI scale
    local u = 1 / (max(.2, RL.Pixel()) * k)
    if not (u > .5 and u < 1.6) then u = 1.1 end
    for _, t in ipairs(RL.SMALL) do
      if t[7] ~= g.level or not g.level then
        local w, h = t[3] * u, t[4] * u
        local x = t[5] == "L" and (10 - (g.cx - g.edge) / k) or t[5] == "R" and ((W - g.edge - g.cx) / k - w - 10) or (t[5] - w / 2)
        Near(t[1], x, t[6], w, h)
      end
    end
  end
  RL.Around = Around

  -- (23 Dec 2026, user: "none of the layouts changed my combat text or bigwigs and octo dots will colide ... These should
  -- all be CUSTOM TO THEIR LAYOUTS") where the parts round the block want to stand, per shape: x from the middle, y
  RL.EDGES = {
    wings   = { rolls = { 250, 180 },  bars = { -640, 230 }, mobs = { -660, 430 }, cures = { 480, 420 },  big = { -135, 330 }, sign = { -290, 300 }, procs = { -32, 612 } },
    strip   = { rolls = { -600, 190 }, bars = { 380, 230 },  mobs = { 420, 440 },  cures = { -700, 430 }, big = { -135, 345 }, sign = { 200, 290 },  procs = { -110, 640 } },
    tower   = { rolls = { 300, 200 },  bars = { -600, 290 }, mobs = { -500, 500 }, cures = { 340, 460 },  big = { -330, 320 }, sign = { 210, 300 },  procs = { 190, 610 } },
    base    = { rolls = { -620, 180 }, bars = { 360, 260 },  mobs = { 420, 460 },  cures = { -680, 420 }, big = { -135, 330 }, sign = { -300, 290 }, procs = { 46, 620 } },
    twin    = { rolls = { 260, 170 },  bars = { -640, 210 }, mobs = { -620, 420 }, cures = { 520, 400 },  big = { 70, 320 },   sign = { -260, 290 }, procs = { -32, 612 } },
    pillars = { rolls = { -640, 170 }, bars = { 430, 210 },  mobs = { 460, 410 },  cures = { -720, 420 }, big = { -135, 600 }, sign = { -46, 330 },  procs = { -32, 690 } },
    scope   = { rolls = { 340, 180 },  bars = { -620, 200 }, mobs = { -560, 420 }, cures = { 420, 430 },  big = { -135, 620 }, sign = { -330, 250 }, procs = { 70, 610 } },
    guard   = { rolls = { -640, 200 }, bars = { 330, 220 },  mobs = { 470, 420 },  cures = { -700, 430 }, big = { -135, 320 }, sign = { 220, 320 },  procs = { -300, 600 } },
    heal    = { rolls = { 320, 170 },  bars = { -640, 190 }, mobs = { -640, 380 }, cures = { 480, 380 },  big = { -135, 330 }, sign = { -330, 280 }, procs = { 200, 560 } },
    side    = { rolls = { -640, 180 }, bars = { 360, 200 },  mobs = { -680, 420 }, cures = { 470, 400 },  big = { -135, 335 }, sign = { 240, 300 },  procs = { 60, 610 } },
  }
  -- the small ones: id, frame, width, height, x (L | R | from the middle), y, left out while leveling
  RL.SMALL = {
    { "threat", "pfThreatBox", 180, 22, 0, 640, true }, { "errors", "UIErrorsFrame", 300, 25, 0, 330 }, { "warning", "RaidWarningFrame", 380, 40, 0, 200 },
    { "score", "WorldStateAlwaysUpFrame", 200, 48, -420, 20 }, { "breath", "MirrorTimer1", 200, 86, -420, 150 }, { "ticket", "TicketStatusFrame", 210, 42, 420, 20 },
    { "bags", "pfPanelBagBar", 136, 28, "L", 4 }, { "durab", "pfDurability", 80, 70, "R", 560 }, { "rank", "pfOctoRankTimer", 250, 86, "R", 640, true },
    { "marker", "pfWorldMarkerBar", 170, 34, 420, 120, true }, { "gather", "pfGatherFinder", 190, 60, -620, 90 }, { "follow", "AutoFollowStatus", 200, 24, 0, 610 },
    { "qtimer", "QuestTimerFrame", 150, 56, "R", 560 },
  }
  -- Combat text per spec, as what it does asks for: where the areas stand, how the numbers move and how big, how a crit
  -- comes in and its colour, the letters, and whether your damage rises from the enemy (plate) or beside you (out).
  -- { places, damage taken, your damage, healing, crit, crit size, feel, letters, crit colour, where, speed, glow }
  -- (an area's: movement, size, direction)
  RL.PLACES = {
    sides  = { note = 205, textin = { -185, 400, 120, 170 }, textout = { 65, 400, 120, 170 }, textheal = { 200, 400, 110, 170 } },
    wide   = { note = 235, textin = { -340, 390, 130, 170 }, textout = { 205, 390, 135, 180 }, textheal = { 75, 420, 110, 140 } },
    swap   = { note = 205, textin = { 75, 400, 120, 160 }, textout = { -205, 390, 135, 180 }, textheal = { 210, 400, 110, 160 } },
    tank   = { note = 210, textin = { -245, 380, 170, 195 }, textout = { 220, 420, 105, 130 }, textheal = { 72, 380, 135, 195 } },
    healer = { note = 215, textin = { -190, 400, 115, 150 }, textout = { 70, 370, 150, 200 }, textheal = { -320, 400, 115, 150 } },
    right  = { note = 205, textin = { 75, 470, 120, 110 }, textout = { 75, 330, 140, 135 }, textheal = { 225, 420, 110, 140 } },
    low    = { note = 225, high = true, textin = { -200, 440, 120, 140 }, textout = { 80, 440, 130, 140 }, textheal = { -330, 440, 110, 140 } },
    burst  = { note = 205, textin = { -190, 430, 110, 140 }, textout = { 70, 340, 180, 200 }, textheal = { -310, 430, 110, 140 } },
  }
  RL.TEXT = {
    WARRIOR = { arms = "sides;vertical,16,down;vertical,23,up;vertical,15,up;stamp;1.6;snappy;BigNoodleTitling;1,.55,.1;plate;1;1",
      fury = "burst;vertical,15,down;rocket,22,up;vertical,15,up;punch;1.45;snappy;BigNoodleTitling;1,.2,.15;out;1.2;",
      prot = "tank;vertical,23,down;vertical,14,up;float,19,up;shake;1.35;steady;BigNoodleTitling;1,.8,.25;plate;.9;" },
    PALADIN = { holy = "healer;vertical,16,down;float,23,up;vertical,16,up;zoom;1.35;smooth;FiraSansCondensed-SemiBold;1,.92,.45;out;.9;",
      prot = "tank;vertical,22,down;sway,15,up;vertical,20,up;blizzard;1.3;steady;FiraSansCondensed-SemiBold;1,.9,.5;plate;.95;",
      ret = "wide;vertical,16,down;vertical,24,up;vertical,16,up;stamp;1.65;snappy;FiraSansCondensed-SemiBold;1,.85,.2;plate;.95;1" },
    HUNTER = { bm = "sides;vertical,15,down;float,20,up;vertical,16,up;pow;1.35;steady;ShareBold;.75,1,.35;out;1.05;",
      mm = "burst;vertical,15,down;vertical,25,up;vertical,15,up;stamp;1.6;snappy;ShareBold;1,.75,.2;out;.9;1",
      surv = "low;vertical,16,down;zigzag,19,up;vertical,15,up;punch;1.4;steady;ShareBold;.55,.95,.5;plate;1.1;" },
    ROGUE = { assa = "swap;vertical,15,down;sway,20,up;vertical,14,up;pow;1.45;steady;SquadaOne;.45,1,.35;plate;1.1;",
      combat = "sides;vertical,15,down;rocket,19,up;vertical,14,up;flash;1.35;snappy;SquadaOne;1,.9,.3;plate;1.3;",
      sub = "wide;vertical,15,down;float,23,up;vertical,14,up;shake;1.6;snappy;SquadaOne;.8,.45,1;plate;1;" },
    PRIEST = { disc = "healer;vertical,17,down;vertical,21,up;float,16,up;sticky;1.25;smooth;Expressway;.8,.9,1;out;.95;",
      holy = "healer;vertical,15,down;sway,24,up;vertical,16,up;heartbeat;1.35;smooth;Expressway;1,1,.7;out;.9;",
      shadow = "swap;vertical,16,down;float,20,up;vertical,16,up;zoom;1.4;smooth;Expressway;.75,.4,1;plate;.9;" },
    SHAMAN = { ele = "burst;vertical,16,down;zigzag,24,up;vertical,16,up;shake;1.55;snappy;Roboto;.4,.75,1;out;1;1",
      enh = "sides;vertical,16,down;rocket,22,up;vertical,15,up;stamp;1.5;snappy;Roboto;.35,.6,1;plate;1.1;",
      resto = "healer;vertical,16,down;wave,22,up;vertical,16,up;zoom;1.3;smooth;Roboto;.35,1,.8;out;.95;" },
    MAGE = { arcane = "right;vertical,16,down;float,23,up;vertical,15,up;elastic;1.45;smooth;Myriad-Pro;1,.5,1;out;.95;",
      fire = "burst;vertical,16,down;rocket,25,up;vertical,15,up;stamp;1.65;snappy;Myriad-Pro;1,.45,.1;out;1;1",
      frost = "wide;vertical,17,down;vertical,21,up;vertical,15,up;flash;1.45;smooth;Myriad-Pro;.5,.85,1;plate;.95;" },
    WARLOCK = { affli = "swap;vertical,16,down;vertical,18,up;float,17,up;normal;1.25;smooth;FiraSansCondensed-Regular;.65,.9,.35;plate;.85;",
      demo = "right;vertical,16,down;sway,20,up;vertical,16,up;throb;1.35;steady;FiraSansCondensed-Regular;.65,.45,1;plate;.95;",
      destro = "burst;vertical,16,down;float,25,up;vertical,16,up;pow;1.65;snappy;FiraSansCondensed-Regular;1,.5,.15;out;.95;1" },
    DRUID = { balance = "swap;vertical,16,down;wave,22,up;vertical,16,up;elastic;1.45;smooth;PT-Sans-Narrow-Bold;.7,.75,1;plate;.95;",
      cat = "low;vertical,15,down;zigzag,20,up;vertical,15,up;punch;1.4;snappy;PT-Sans-Narrow-Bold;1,.7,.2;plate;1.2;",
      bear = "tank;vertical,24,down;vertical,16,up;vertical,18,up;blizzard;1.4;steady;PT-Sans-Narrow-Bold;1,.6,.3;plate;.95;",
      resto = "healer;vertical,16,down;float,22,up;sway,17,up;sticky;1.3;smooth;PT-Sans-Narrow-Bold;.5,1,.4;out;.9;" },
  }
  local styles = {}
  function RL.StyleOf(spec)
    local class = spec.from or spec.class
    local key = spec.key
    if spec.from then local _, _, own = string.find(key, "%.(.+)$") key = own or key end
    local text = spec.text or RL.TEXT[class] and RL.TEXT[class][key] or RL.TEXT.WARRIOR.arms
    if styles[text] then return styles[text] end
    local f = {}
    for part in string.gfind(text .. ";", "([^;]*);") do table.insert(f, part) end
    local function Way(v)
      local _, _, anim, size, dir = string.find(v, "(%a+),(%d+),(%a+)")
      return { anim = anim, size = tonumber(size), dir = dir }
    end
    local _, _, r, gr, b = string.find(f[9], "([%d%.]+),([%d%.]+),([%d%.]+)")
    local box = RL.PLACES[f[1]]
    local d = { place = f[1], box = box, note = box.note, high = box.high, inc = Way(f[2]), out = Way(f[3]), heal = Way(f[4]), crit = f[5], critScale = tonumber(f[6]),
      feel = f[7], font = f[8], r = tonumber(r), g = tonumber(gr), b = tonumber(b), to = f[10], speed = tonumber(f[11]), glow = f[12] == "1" }
    styles[text] = d
    return d
  end

  -- ---------------------------------------------------------------- putting it on the screen

  -- one screen pixel in UI units, and the screen in pixels
  function RL.Pixel()
    if not pfUI.pixel then GetPerfectPixel() end
    return pfUI.realpixel or (pfUI.api.ScreenPixel and pfUI.api.ScreenPixel(UIParent:GetEffectiveScale())) or 1
  end
  function RL.Screen()
    local p = RL.Pixel()
    local w, h = pfUI.api.ScreenSize()
    return floor(w / p + .5), floor(h / p + .5), p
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
    if spec.fv and RL.ForeverInner then plan = RL.ForeverInner(plan) end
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
        s.portrait = box.face or (spec.face and id == "player") and "left" or "off"
        s.portraitwidth, s.portraitheight = "-1", "-1"
        s.width = N(w - 2 * b - (s.portrait ~= "off" and h - b or 0))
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
    -- (your macros have a row of their own, clicked as they were before)
    local mb = plan.macros
    if mb then
      local was = mb.bar
      local bar = { name = "Macros", auto = "none", sort = "0", size = N(mb.y2 - mb.y1), spacing = "0", per = "12", vertical = "0", center = "1",
        alpha = "1", show = "always", click = was.click or "0", bg = "0", keys = was.keys or "0", lclick = was.lclick or "use",
        rclick = was.rclick or "options", fit = N(mb.x2 - mb.x1), spells = L.Copy(mb.entries) }
      table.insert(bars, bar)
      At("pfCDM" .. table.getn(bars), mb.x1, mb.y1)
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
      s.raidfill = (box.n == 8 or box.n == 4) and "VERTICAL" or "HORIZONTAL"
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
        s.icon_size, s.spacing, s.formfactor, s.buttons = N(floor((box.y2 - box.y1) / (box.lines or 1)) - 2 * b), "0", (box.n or 12) .. " x " .. (box.lines or 1), "12"
        s.scale = "1"
        s.background = "0"
        s.autohide = (spec.hover or cfg.layouts.readybars == "hover") and i ~= "1" and "1" or "0"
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
    xs.xp_mode, xs.xp_always, xs.xp_text = "HORIZONTAL", plan.level and "1" or "0", plan.level and "1" or "0"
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
      cfg.panel.micro.enable, cfg.panel.micro.style, cfg.panel.micro.perrow = "1", "flat", "8"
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
    if spec.fv and RL.ForeverWrite then RL.ForeverWrite(cfg, pos, spec, plan, p, W) end
    if spec.pvp then RL.PvpWrite(cfg, pos, spec, plan, p, W) end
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
      -- (Forever: purely looks, so what you have on stays on)
      if not plan.needs[m] then if not spec.fv or m == "swing" then dis[m] = "1" end elseif m ~= "rinse" then dis[m] = "0" end
    end
    if plan.combo then dis["combopoints"] = "1" end
    if plan.level then
      dis["raidtools"] = "1"
      cfg.consumes.bar = "0"
    end
    -- a slow PC: only what a fight needs, nothing that moves for looks (all of it kept with this layout only)
    if spec.light then
      cfg.unitframes.animation_speed, cfg.meters.smooth, cfg.meters.refresh, cfg.meters.threatrate = "1", "0", "0.5", "0.5"
      cfg.bars.animation = "none"
      for _, m in ipairs(RL.LIGHT) do dis[m] = "1" end
      if spec.light > 1 then
        dis["raidtools"] = "1"
        cfg.consumes.bar = "0"
      end
    end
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
        s.mode = plan.level and "damage" or (modes[role] or { "damage", "threat" })[i]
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
      cfg.dots.which = plan.mobs and plan.needs.moblist and "both" or "target"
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

    -- where you type; the small ones
    if plan.typing then
      cfg.chat.text.input_width = N(plan.typing.x2 - plan.typing.x1)
      pos["pfChatInputBox"] = { anchor = "TOPLEFT", xpos = plan.typing.x1 * p, ypos = -plan.typing.y1 * p, parent = "UIParent" }
    end
    for _, t in ipairs(RL.SMALL) do
      local box = plan[t[1]]
      if box then
        pos[t[2]] = { anchor = "TOP", xpos = ((box.x1 + box.x2) / 2 - W / 2) * p, ypos = -box.y1 * p, parent = "UIParent" }
        if t[1] == "breath" then
          for i = 2, 3 do pos["MirrorTimer" .. i] = { anchor = "TOP", xpos = pos[t[2]].xpos, ypos = -box.y1 * p - (i - 1) * floor((box.y2 - box.y1) * p / 3), parent = "UIParent" } end
        end
      else pos[t[2]] = nil end
    end

    -- BigWigs (its own settings: BigWigs measures from the bottom left in real pixels of the game's 768). Its timers hang
    -- 75 under the top of a box 170 wide, its messages 110, its picture stands on top of one (modules/bigwigs.lua)
    if type(cfg.bigwigs) == "table" then
      local sc = p > 0 and UIParent:GetEffectiveScale() or 1
      local function Hang(box, drop, x, y, out)
        out[x], out[y] = ((box.x1 + box.x2) / 2 * p - 85) * sc, (H * p - box.y1 * p + drop) * sc
        return out
      end
      local place = {}
      if plan.bwbars then
        local high = max(12, floor(20 * H / 1125 * p + .5))
        local big = role == "tank" and 1.25 or role == "heal" and 1.05 or 1.15
        place.Bars = Hang(plan.bwbars, 75, "posx", "posy", { scale = 1, height = high, width = floor((plan.bwbars.x2 - plan.bwbars.x1) * p - high), emphasizeScale = big })
        if plan.bwbig then Hang(plan.bwbig, 75, "emphasizePosX", "emphasizePosY", place.Bars) end
      end
      if plan.bwtext then place.Messages = Hang(plan.bwtext, 110, "posx", "posy", { scale = role == "tank" and 1.05 or role == "heal" and .9 or 1 }) end
      if plan.bwsign then
        local size = (plan.bwsign.x2 - plan.bwsign.x1) * p
        place.WarningSign = Hang(plan.bwsign, -size, "posx", "posy", { scale = floor(size) / 100 })
      end
      cfg.bigwigs.place = place
    end

    -- combat text: every area sized to its box, how it looks and moves is this spec's own (RL.TEXT)
    local t = cfg.sct
    if type(t) == "table" and type(t.areas) == "table" then
      local S = RL.StyleOf(spec)
      local grow = H / 1125 * p
      if L.Store().readytext ~= "0" then t.enabled = true end
      -- (letters outside western Europe keep the font that has them)
      if string.find(t.font or "", "fonts\\", 1, true) then t.font = pfUI_DIR .. "fonts\\" .. S.font .. ".ttf" end
      t.speed = S.speed
      if type(t.critLook) == "table" then
        t.critLook.tint, t.critLook.r, t.critLook.g, t.critLook.b = true, S.r, S.g, S.b
        t.critLook.glow, t.critLook.glowSize = S.glow, .8
      end
      for key, id in pairs({ inc = "textin", out = "textout", heal = "textheal", note = "textnote" }) do
        local box, a = plan[id], t.areas[key]
        if a then
          a.enabled = box and true or false
          if box then
            local flat = key == "note"
            local st = S[key]
            a.anim, a.dir, a.align = flat and "static" or st.anim, flat and "up" or st.dir, "CENTER"
            a.width, a.height = U(box.x2 - box.x1), U(box.y2 - box.y1)
            a.size = max(10, floor((flat and 17 or st.size) * grow + .5))
            a.time = flat and 2.5 or role == "caster" and 2.4 or 2
            a.crit, a.critPath, a.critOwn = flat and "normal" or S.crit, (not flat) and "same" or nil, nil
            a.critScale = flat and 1.1 or key == "out" and S.critScale or 1.25
            -- (only your own crits wear the spec's colour: a hit on you stays red, a heal green)
            a.critTint = key ~= "out" and "msg" or role == "heal" and "msg" or nil
            a.alpha, a.feel, a.lean = 1, flat and "steady" or S.feel, nil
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
      -- what goes where: your damage over the enemy or beside you, and only what this role reads in a fight
      local ev = t.events or {}
      local function Ev(key, on, area) if ev[key] then if on ~= nil then ev[key].on = on end if area then ev[key].area = area end end end
      for _, key in ipairs({ "outMelee", "outSpell", "outDot", "outPet", "outTotem", "outShield", "outMiss" }) do
        Ev(key, nil, (role == "heal" or S.to == "plate") and "plate" or "out")
      end
      local close = role == "tank" or role == "melee"
      for _, key in ipairs({ "inDodge", "inParry", "inBlock", "inMiss" }) do Ev(key, close) end
      Ev("inHot", role == "tank")
      Ev("outHeal", true, "out")
      Ev("outHot", role == "heal")
      Ev("lowMana", spec.class ~= "WARRIOR" and spec.class ~= "ROGUE")
      t.overheal = role == "heal"
      -- fewer texts at once, small ones added up: quieter, and lighter in a raid
      t.maxLive, t.merge, t.mergeTime = 40, true, role == "heal" and .3 or .5
      if spec.light then t.maxLive, t.mergeTime, t.shadow = spec.light > 1 and 14 or 22, .7, false end
      t.icons, t.spellNames = (spec.rich or not spec.light) and role ~= "melee" and role ~= "tank", false
      if spec.rich then t.maxLive, t.icons = 60, true end
      t.throttlePower, t.regen = 3, false
      if type(t.plates) == "table" then
        t.plates.max, t.plates.merge, t.plates.stack, t.plates.clamp, t.plates.fallback = 5, true, true, true, "out"
        t.plates.size = max(10, floor((S.to == "plate" and S.out.size or 16) * grow + .5))
        t.plates.hit, t.plates.crit, t.plates.critPath, t.plates.critOwn = S.out.anim, S.crit, "same", nil
        t.plates.critScale, t.plates.feel = S.critScale, S.feel
      end
      for _, name in ipairs({ "Incoming", "Outgoing", "Healing", "Notes", "Extra" }) do pos["pfCombatText" .. name] = nil end
    end
    if spec.fv and RL.ForeverAround then RL.ForeverAround(cfg, pos, spec, plan, p, W, H) end
    if spec.pvp then RL.PvpAround(cfg, pos, spec, plan, p, W, H) end
  end

  local function Say(msg) DEFAULT_CHAT_FRAME:AddMessage("|cff33b3ffUpsi|cffffffffUI|r layouts: " .. msg) end
  -- C.layouts.ready = { from = the layout you had, made = { [layout name] = spec key }, zones = { [zone] = its layout before } }
  function RL.Store()
    local s = L.Store()
    if type(s.ready) ~= "table" then s.ready = {} end
    if type(s.ready.made) ~= "table" then s.ready.made = {} end
    for name in pairs(s.ready.made) do if not L.Has(name) then s.ready.made[name] = nil end end
    for name in pairs(s.ready.screen or {}) do if not s.ready.made[name] then s.ready.screen[name] = nil end end
    for name in pairs(s.ready.btn or {}) do if not s.ready.made[name] then s.ready.btn[name] = nil end end
    for name in pairs(s.ready.lvl or {}) do if not s.ready.made[name] then s.ready.lvl[name] = nil end end
    for name in pairs(s.ready.ver or {}) do if not s.ready.made[name] then s.ready.ver[name] = nil end end
    for name in pairs(s.ready.added or {}) do if not s.ready.made[name] then s.ready.added[name] = nil end end
    for name in pairs(s.ready.bz or {}) do if not s.ready.made[name] then s.ready.bz[name] = nil end end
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
  local function Remove(list)
    for _, at in ipairs(list) do
      local t, n = pfUI_config, table.getn(at)
      for i = 1, n - 1 do t = type(t) == "table" and t[at[i]] or nil end
      if type(t) == "table" then t[at[n]] = nil end
    end
  end
  function RL.TakeOut(name)
    local r = RL.Store()
    Remove(r.added and r.added[name] or {})
  end
  -- The game's own frames in a layout (25 Dec 2026, user: "use the original blizzard style we have built in but move them
  -- about"). C.blizz is one choice for all layouts (octo-layouts.lua L.SHARED), so what such a layout needs is kept with it
  -- and your own choice beside it: ready.bz[layout] = { part = "1" / "0", four = the fourth extra bar },
  -- ready.bzown = { part = "1" / "0", bars = the extra bars you had, tot = target of target } while one is on.
  RL.GAMEPARTS = { "unitframes", "castbar", "actionbars", "minimap", "buffs" }
  function RL.Frames(left, live)
    local BZ = pfUI.blizz
    if not BZ or type(C.blizz) ~= "table" then return end
    local r, s = RL.Store()
    local was, want = left and r.bz and r.bz[left], r.bz and r.bz[s.current]
    -- (what you switched yourself while it was on stays with it)
    if was and r.bzown then for _, id in ipairs(RL.GAMEPARTS) do if was[id] then was[id] = C.blizz[id] == "1" and "1" or "0" end end end
    if not want and not r.bzown then return end
    if want and not r.bzown then
      local own = { tot = _G.SHOW_TARGET_OF_TARGET }
      for _, id in ipairs(RL.GAMEPARTS) do own[id] = C.blizz[id] == "1" and "1" or "0" end
      if own.actionbars == "1" and GetActionBarToggles then
        own.bars = {}
        local a, b, c, d = GetActionBarToggles()
        own.bars[1], own.bars[2], own.bars[3], own.bars[4] = a and 1 or 0, b and 1 or 0, c and 1 or 0, d and 1 or 0
      end
      r.bzown = own
    end
    local own = r.bzown
    for _, id in ipairs(RL.GAMEPARTS) do C.blizz[id] = want and want[id] or own[id] or "0" end
    _G.SHOW_TARGET_OF_TARGET = want and want.unitframes == "1" and "1" or own.tot
    if want or own.bars then
      local m = BZ.WantBars() or {}
      for i = 1, 4 do if not want and own.bars[i] == 1 then m[i] = 1 end end
      if C.blizz.actionbars == "1" and BZ.Extra then BZ.Extra(m) end
    end
    if not want then r.bzown = nil end
    if live and L.LIVE.blizz then L.LIVE.blizz() end
  end
  if pfUI.blizz then
    local function On()
      local s = C.layouts
      local r = type(s) == "table" and s.ready
      return type(r) == "table" and type(r.bz) == "table" and r.bz[s.current or ""] or nil
    end
    -- the extra bars such a layout has places for
    function pfUI.blizz.WantBars()
      local bz = On()
      if bz and bz.actionbars == "1" then return { 1, 1, 1, bz.four and 1 or nil } end
    end
    -- (what the game has nothing for stays ours: raid and focus frames, the target's cast bar)
    local KEEP = { raid = true, focus = true, focustarget = true, casttarget = true, castfocus = true }
    function pfUI.blizz.Keep(kind) return On() and KEEP[kind or ""] or false end
  end
  local function Reload() (RL.Reload or ReloadUI)() end

  -- the screen a layout was made for: "1920 x 1080"
  function RL.Size()
    local W, H = RL.Screen()
    return W .. " x " .. H
  end
  -- a ready-made layout took another name (octo-layouts.lua L.Rename): it stays a ready-made one
  function RL.Renamed(old, new)
    local r = L.Store().ready
    if type(r) ~= "table" then return end
    for _, k in ipairs({ "made", "added", "screen", "btn", "lvl", "ver", "bz" }) do
      local t = r[k]
      if type(t) == "table" and t[old] ~= nil then t[new], t[old] = t[old], nil end
    end
    if r.from == old then r.from = new end
    for z, n in pairs(r.zones or {}) do if n == old then r.zones[z] = new end end
  end

  -- a spec's layout on. fresh: arranged anew, else a layout made before comes back with what you changed in it.
  -- Should anything go wrong on the way, the screen you had is put back.
  local Arrange
  function RL.Apply(spec, fresh) return RL.Guard(Arrange, spec, fresh) end
  -- fn puts another screen on; an error on the way undoes all of it
  function RL.Guard(fn, a1, a2)
    if UnitAffectingCombat("player") then Say("not in combat.") return end
    -- everything as it is now, in hand: saved, and put back whole if anything fails
    local s = L.Store()
    local was = s.current
    L.SaveCurrent()
    local cfg, pos, zones, had = L.CfgCopy(), L.Copy(C.position or {}), L.Copy(s.byzone), {}
    local bz, tot = L.Copy(C.blizz or {}), _G.SHOW_TARGET_OF_TARGET
    for _, n in ipairs(s.list) do had[n] = true end
    RL.Store()
    local ready = L.Copy(s.ready)
    local good, res = pcall(fn, a1, a2)
    if good then return res end
    s = L.Store()
    s.current = was
    s.byzone = zones
    C.position = pos
    pfUI_config.position = pos
    pcall(L.ApplyCfg, cfg)
    -- (settings that were not there before go again)
    local new = {}
    for part, v in pairs(L.CfgCopy()) do
      if part ~= "cdm" and type(v) == "table" and type(cfg[part]) == "table" then Added(cfg[part], v, { part }, new) end
    end
    Remove(new)
    _G.SHOW_TARGET_OF_TARGET = tot
    for _, id in ipairs(RL.GAMEPARTS) do C.blizz[id] = bz[id] end
    if L.LIVE.blizz then pcall(L.LIVE.blizz) end
    pcall(L.Place)
    for i = table.getn(s.list), 1, -1 do
      local n = s.list[i]
      if not had[n] then
        pcall(L.Delete, n)
      end
    end
    s.ready = ready
    L.SaveCurrent()
    Say("that did not work, your layout is as it was. (" .. tostring(res) .. ")")
  end
  Arrange = function(spec, fresh)
    if UnitAffectingCombat("player") then Say("not in combat.") return end
    local W, H, p = RL.Screen()
    if W < 600 or H < 400 then Say("your screen's size is not known yet, try again in a moment.") return end
    local r, s = RL.Store()
    local name = RL.NameOf(spec)
    -- (made before it stood on the game's own frames: arranged anew)
    if name and spec.game and not (r.bz and r.bz[name]) then fresh = true end
    if name and not fresh then
      if name == s.current then return end
      if not r.made[s.current] then r.from = s.current end
      L.Switch(name)
      Reload()
      return true
    end
    if not name and table.getn(s.list) >= 12 then
      Say("you have twelve layouts already: delete one first (Layouts & Art > Your layouts).")
      return
    end
    -- (the one you came from may be deleted since)
    if r.from and not L.Has(r.from) then r.from = nil end
    -- always from your own layout, so nothing of another ready-made one is left in it
    if r.made[s.current] then
      if r.from then L.Switch(r.from) end
    else
      r.from = s.current
    end
    -- (combat text was off: how the game's own numbers stood is kept with that layout, and comes back with it)
    -- (27 Dec 2026: the part "Combat Text" switched off is off too - every layout came without its text for a new character)
    local CT = pfUI.sctB and pfUI.sctB.db and pfUI.sctB.SCT
    local on = CT and CT.SetEnabled and C.sct and not CT.IsOn() and s.readytext ~= "0"
    if on then C.sct.enabled = false end
    if on and CT.GameNumbersOn then
      C.sct.gameHad = {}
      for _, w in ipairs({ "dmg", "pet", "heal", "fct" }) do C.sct.gameHad[w] = CT:GameNumbersOn(w) and true or false end
    end
    L.SaveCurrent()
    local from = s.current
    local before = L.CfgCopy()
    if not name then
      name = spec.name
      if L.Has(name) then name = string.sub(spec.name, 1, 12) .. " (ready)" end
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
    if on then CT:SetEnabled(true) end
    if CT and CT.ApplyLook then CT.ApplyLook("clean") end
    local plan = RL.Plan(spec, W, H, RL.Known(), s.readymap ~= "0")
    if type(C.disabled) ~= "table" then C.disabled = {} end
    RL.Write(pfUI_config, C.position, spec, plan, p, W)
    RL.WriteAround(pfUI_config, C.position, spec, plan, p, W, H)
    if spec.game then
      r.bz = r.bz or {}
      r.bz[name] = { four = plan.bar4 and true or nil }
      for _, part in ipairs(RL.GAMEPARTS) do r.bz[name][part] = string.find("," .. spec.game .. ",", "," .. part .. ",", 1, true) and "1" or "0" end
    end
    RL.Frames(nil)
    r.screen = r.screen or {}
    r.screen[name] = RL.Size()
    r.btn = r.btn or {}
    r.btn[name] = RL.Button()
    r.lvl = r.lvl or {}
    r.lvl[name] = RL.Leveling() or nil
    r.ver = r.ver or {}
    r.ver[name] = RL.VersionOf(spec)
    s.bwat = nil
    r.added = r.added or {}
    r.added[name] = {}
    -- (the cooldown rows are swapped whole, the switched-off parts have their own rule: octo-layouts.lua ApplyCfg)
    for part, v in pairs(L.CfgCopy()) do
      if part ~= "disabled" and part ~= "cdm" and type(v) == "table" and type(before[part]) == "table" then
        Added(before[part], v, { part }, r.added[name])
      end
    end
    L.SaveCurrent()
    -- (nothing has moved yet: that picture is of the screen before)
    s.saved[name].pic = nil
    Reload()
    return true
  end
  RL.DoReload = Reload
  -- your own layout again; the ready-made ones stay in the list
  function RL.Back()
    if UnitAffectingCombat("player") then Say("not in combat.") return end
    local r, s = RL.Store()
    if not r.made[s.current] or not r.from or not L.Has(r.from) then return end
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
  RL.SAMPLE = { textin = true, textout = true, textheal = true, bwbars = true, bwtext = true }
  RL.QUIET = { textin = true, textout = true, textheal = true, textnote = true, procs = true, tip = true, party = true, raidside = true, focus = true,
    range = true, mobs = true, cures = true, quests = true, food = true, rolls = true, buffdrop = true, flight = true, tools = true, stance = true,
    bwbig = true, bwsign = true, bwbars = true, bwtext = true, typing = true }
  for _, t in ipairs(RL.SMALL) do RL.QUIET[t[1]] = true end
  -- The picture is a small real screen (22 Dec 2026, user: "the layout area should be FUCKING AMAZING"): a view of the
  -- world behind it, health bars in class colours, your own spells and action buttons, meters with rows, chat with
  -- lines. Everything stands on whole screen pixels. Its pieces are made once and used again for the next spec.
  local WHITE = "Interface\\Buttons\\WHITE8X8"
  local BARTEX = pfUI_DIR .. "img\\bar_gradient"
  -- (23 Dec 2026, user: "this back ground makes stuff hard to see") the view is only a hint: at .62 its lines fought with the bars
  RL.DIM = { .2, .21, .25 }
  RL.VIEW = { WARRIOR = "DireMaul", PALADIN = "Scholomance", HUNTER = "Enviroment", ROGUE = "Deadmines", PRIEST = "Uldaman", SHAMAN = "WailingCaverns",
    MAGE = "DireMaul", WARLOCK = "MoltenCore", DRUID = "ZulGurub" }
  local CLASSES = { "MAGE", "ROGUE", "WARRIOR", "WARLOCK", "HUNTER", "PRIEST", "DRUID", "PALADIN" }
  local NAMES = { "Jaina", "Garona", "Varok", "Gul'dan", "Rexxar", "Tyrande", "Malfurion", "Uther" }
  local BUFFS = { "Spell_Holy_WordFortitude", "Spell_Nature_Regeneration", "Spell_Holy_MagicalSentry", "Ability_Warrior_BattleShout",
    "Spell_Holy_GreaterBlessingofKings", "Spell_Holy_PrayerofSpirit", "Spell_Holy_FistOfJustice", "INV_Potion_32", "INV_Misc_Food_63" }
  local DEBUFFS = { "Ability_Gouge", "Spell_Shadow_AbominationExplosion", "Spell_Shadow_CurseOfSargeras", "Spell_Fire_FlameBolt", "Ability_Warrior_Sunder",
    "Spell_Nature_FaerieFire" }
  local TOTEMS = { "Spell_Nature_EarthBindTotem", "Spell_Fire_SearingTotem", "INV_Spear_04", "Spell_Nature_InvisibilityTotem" }
  local SAY = { { .25, 1, .25, "[Guild] Molten Core at eight, invites soon" }, { 1, .5, 1, "[Uther] whispers: need a tank?" },
    { .67, .67, 1, "[Party] Pulling in five" }, { 1, .75, .75, "[General] Boat is in" }, { 1, 1, 1, "Rexxar says: Good hunt" },
    { .25, 1, .25, "[Guild] Grats on sixty!" } }
  local POWER = { WARRIOR = { .8, .2, .2 }, ROGUE = { .95, .85, .25 } }
  local function Class(c)
    local k = RAID_CLASS_COLORS and RAID_CLASS_COLORS[c]
    if k then return k.r, k.g, k.b end
    return .6, .6, .65
  end
  -- A saved screen's picture (22 Dec 2026): where everything stood when it was last on, a few hundred letters:
  -- "1920x1080;player,x1,y1,x2,y2;..." in thousandths of the screen. Taken with every save, painted by the same painter.
  local SHOT = { { "player", "pfPlayer" }, { "pet", "pfPet" }, { "target", "pfTarget" }, { "tot", "pfTargetTarget" }, { "chat", "pfChatLeft" },
    { "map", "pfMinimap" }, { "buffs", "pfBuffFrame" }, { "bar1", "pfActionBarMain" }, { "bar3", "pfActionBarRight" }, { "bar4", "pfActionBarVertical" },
    { "bar5", "pfActionBarLeft" }, { "bar6", "pfActionBarTop" }, { "cast", "pfPlayerCastbar" }, { "tcast", "pfTargetCastbar" }, { "power", "pfPowerBar" },
    { "swing", "pfSwingPlayer" }, { "combo", "pfComboBar" }, { "dots", "pfDotTargetBar" }, { "totems", "pfOctoTotems" } }
  function RL.Shoot()
    local W, H = RL.Screen()
    if not (W and H and W > 600 and H > 400) then return end
    local us = UIParent:GetEffectiveScale()
    local uw, uh = pfUI.api.ScreenSize()
    if not (us and us > 0 and uw and uw > 0 and uh and uh > 0) then return end
    local out = { W .. "x" .. H }
    local function Rect(f)
      if not f or not f.GetLeft then return end
      local l, r, t, b = f:GetLeft(), f:GetRight(), f:GetTop(), f:GetBottom()
      if not (l and r and t and b) or r - l < 2 or t - b < 2 then return end
      local k = f:GetEffectiveScale() / us
      return l * k / uw * 1000, (uh - t * k) / uh * 1000, r * k / uw * 1000, (uh - b * k) / uh * 1000, r - l, t - b
    end
    local function Add(id, x1, y1, x2, y2, n, lines)
      if not x1 or x2 < 5 or x1 > 995 or y2 < 5 or y1 > 995 then return end
      table.insert(out, string.format("%s,%d,%d,%d,%d,%d,%d", id, x1 + .5, y1 + .5, x2 + .5, y2 + .5, n or 0, lines or 0))
    end
    for _, s in ipairs(SHOT) do
      local f = _G[s[2]]
      -- (bars you switched off are not in it; a target or a cast that is not there now is)
      if f and (not string.find(s[1], "^bar") or f:IsShown()) then
        local x1, y1, x2, y2, w, h = Rect(f)
        local n, lines
        if x1 and (s[1] == "dots" or s[1] == "totems") then n, lines = max(1, floor(w / h + .5)), 1
        elseif s[1] == "combo" then n, lines = 5, 1
        elseif s[1] == "buffs" then n, lines = 12, 2 end
        Add(s[1], x1, y1, x2, y2, n, lines)
      end
    end
    for i, f in pairs(pfUI.cdm and pfUI.cdm.frames or {}) do
      if f:IsShown() then
        local x1, y1, x2, y2, w, h = Rect(f)
        if x1 then
          if w >= h then Add("cdm", x1, y1, x2, y2, min(16, max(1, floor(w / h + .5))), 1)
          else Add("cdm", x1, y1, x2, y2, 1, min(16, floor(h / w + .5))) end
        end
      end
    end
    for i, f in ipairs(pfUI.meters and pfUI.meters.windows or {}) do
      if i <= 2 and f:IsShown() then local x1, y1, x2, y2 = Rect(f) Add("meter" .. i, x1, y1, x2, y2) end
    end
    -- the raid grid as one block
    local l, t, r, b, w1, h1
    for i = 1, 40 do
      local x1, y1, x2, y2 = Rect(_G["pfRaid" .. i])
      if x1 then
        w1, h1 = w1 or x2 - x1, h1 or y2 - y1
        l, t, r, b = min(l or x1, x1), min(t or y1, y1), max(r or x2, x2), max(b or y2, y2)
      end
    end
    if l and w1 > 0 and h1 > 0 then
      local n, lines = floor((r - l) / w1 + .5), floor((b - t) / h1 + .5)
      if n >= 1 and lines >= 1 and n * lines <= 80 then Add("raid", l, t, r, b, n, lines) end
    end
    if table.getn(out) < 4 then return end
    return table.concat(out, ";")
  end
  -- that text as something RL.Paint can draw
  function RL.Shot(text)
    if type(text) ~= "string" then return end
    local _, _, W, H = string.find(text, "^(%d+)x(%d+);")
    if not W then return end
    local s = { W = tonumber(W), H = tonumber(H), boxes = {} }
    if s.W < 600 or s.H < 400 then return end
    for id, x1, y1, x2, y2, n, lines in string.gfind(text, ";(%a+%d*),(%-?%d+),(%-?%d+),(%-?%d+),(%-?%d+),(%d+),(%d+)") do
      n, lines = tonumber(n), tonumber(lines)
      table.insert(s.boxes, { id = id, x1 = x1 / 1000 * s.W, y1 = y1 / 1000 * s.H, x2 = x2 / 1000 * s.W, y2 = y2 / 1000 * s.H,
        n = n > 0 and n or nil, lines = lines > 0 and lines or nil })
    end
    return s
  end

  -- what every spec has at the edge of its screen: left out of the small pictures, which come close to the rest
  local EDGE = { map = true, menu = true, buffs = true, meter1 = true, meter2 = true, chat = true, xp = true }
  -- (each(b, x1, y1, x2, y2): called for every box drawn, with its place in the picture; big: the whole screen, with
  -- words; else close up on what is this spec's own)
  function RL.Paint(f, spec, w, h, each, big)
    f.tex, f.str = f.tex or {}, f.str or {}
    local used, words, seq = 0, 0, 0
    -- (every edge on a whole screen pixel, so all gaps are the same)
    local px = pfUI.api.ScreenPixel and pfUI.api.ScreenPixel(f:GetEffectiveScale()) or 1
    if not (px > .01 and px < 10) then px = 1 end
    local function S(v) return floor(v / px + .5) * px end
    -- (23 Dec 2026, user: "look at preview": backs, empty slots and some icons were missing) the game draws the pieces of
    -- one layer in an order of its own, so what lies under something else has a lower layer: the view BACKGROUND, dark
    -- backs BORDER, the rest ARTWORK, dots on top OVERLAY
    local fv = spec.fv and RL.ForeverPaint and spec.look
    -- (their places are the point of these: always the whole screen)
    local whole = fv or spec.pvp
    local BK = fv and fv.edge or { .02, .02, .03 }
    local TEX = fv and fv.tex or BARTEX
    local function T(x1, y1, x2, y2, tex, r, g, bl, a, cut, layer)
      layer = layer or (not tex and r and r < .05 and "BORDER") or "ARTWORK"
      x1, y1, x2, y2 = S(x1), S(y1), S(x2), S(y2)
      if x2 <= x1 or y2 <= y1 or x1 >= w or x2 <= 0 then return end
      used = used + 1
      local t = f.tex[used]
      if not t then
        t = f:CreateTexture(nil, "ARTWORK")
        f.tex[used] = t
      end
      if t.layer ~= layer then t:SetDrawLayer(layer) t.layer = layer end
      t:SetTexture(tex or WHITE)
      if cut then t:SetTexCoord(cut[1], cut[2], cut[3], cut[4]) else t:SetTexCoord(0, 1, 0, 1) end
      t:SetVertexColor(r or 1, g or 1, bl or 1, a or 1)
      t:ClearAllPoints()
      t:SetPoint("TOPLEFT", f, "TOPLEFT", x1, -y1)
      t:SetWidth(x2 - x1)
      t:SetHeight(y2 - y1)
      t:Show()
      return t
    end
    local CUT = { .08, .92, .08, .92 }
    local function Pic(x1, y1, x2, y2, icon, dim)
      T(x1, y1, x2, y2, nil, BK[1], BK[2], BK[3], 1, nil, "BORDER")
      if icon then T(x1 + px, y1 + px, x2 - px, y2 - px, icon, dim or 1, dim or 1, dim or 1, 1, CUT)
      else T(x1 + px, y1 + px, x2 - px, y2 - px, nil, .13, .14, .17, .9) end
    end
    local function Bar(x1, y1, x2, y2, part, r, g, bl)
      T(x1, y1, x2, y2, nil, fv and BK[1] * .5 or .02, fv and BK[2] * .5 or .02, fv and BK[3] * .5 or .03, .92, nil, "BORDER")
      T(x1 + px, y1 + px, x1 + px + (x2 - x1 - 2 * px) * part, y2 - px, TEX, r, g, bl, 1)
    end
    local function Word(text, size, side, x, y, r, g, bl)
      if not big then return end
      words = words + 1
      local t = f.str[words]
      if not t then
        t = (f.over or f):CreateFontString(nil, "OVERLAY")
        f.str[words] = t
      end
      t:SetFont(fv and fv.font or pfUI.font_default, max(7, floor(size)), "OUTLINE")
      t:SetText(text)
      t:SetTextColor(r or 1, g or 1, bl or 1)
      t:ClearAllPoints()
      t:SetPoint(side, f, "TOPLEFT", S(x), -S(y))
      t:Show()
    end
    -- the world
    local _, mine = UnitClass("player")
    local W, H = spec.W, spec.H
    if not W then W, H = RL.Screen() end
    -- (right after login the screen's size may not be known yet)
    if not (W and H and W > 600 and H > 400) then W, H = 1920, 1080 end
    T(0, 0, w, h, "Interface\\Glues\\LoadingScreens\\LoadScreen" .. (fv and fv.scene or spec.scene or RL.VIEW[spec.from or mine] or "Enviroment"), fv and .34 or spec.pvp and .55 or RL.DIM[1], fv and .34 or spec.pvp and .55 or RL.DIM[2], fv and .37 or RL.DIM[3], 1, (big or spec.boxes) and { .14, .86, .27, .78 } or { .05, .95, .4, .77 }, "BACKGROUND")
    local k = h / H
    -- (a wide screen: its middle is what counts)
    local off = (W * k - w) / 2
    local book = pfUI.cdm and pfUI.cdm.book or {}
    local pr, pg, pb = Class(mine)
    local pw = POWER[mine] or { .2, .42, .9 }
    local function Unit(b, x1, y1, x2, y2, name, r, g, bl, life, right)
      local hh = y2 - y1
      local bar = y1 + hh * .76
      T(x1, y1, x2, y2, nil, .02, .02, .03, .95)
      T(x1 + px, y1 + px, x1 + px + (x2 - x1 - 2 * px) * life, bar, BARTEX, r, g, bl, 1)
      if b.id ~= "tot" then T(x1 + px, S(bar) + px, x2 - px, y2 - px, BARTEX, pw[1], pw[2], pw[3], 1) end
      local mid, size = (y1 + bar) / 2, min(13, hh * .42)
      if x2 - x1 > 60 then
        Word(name, size, "LEFT", x1 + 4, mid)
        if right then Word(right, size, "RIGHT", x2 - 4, mid) end
      else
        Word(name, size, "CENTER", (x1 + x2) / 2, mid)
      end
    end
    local plan = spec.boxes or RL.Plan(spec, W, H, RL.Known(), whole or L.Store().readymap ~= "0", not big and not whole)
    local down = 0
    if whole and not big then
      -- (their places are the point: the whole screen, also when small)
      k = min(w / W, h / H)
      off, down = (W * k - w) / 2, (H * k - h) / 2
    elseif not big and not spec.boxes then
      local l, t, r, u = W, H, 0, 0
      for _, b in ipairs(plan) do
        if not (EDGE[b.id] or RL.QUIET[b.id] or string.find(b.id, "^bar")) then
          l, t, r, u = min(l, b.x1), min(t, b.y1), max(r, b.x2), max(u, b.y2)
        end
      end
      if r > l and u > t then
        k = min((w - 12) / (r - l), (h - 10) / (u - t), w / 700)
        off = (l + r) / 2 * k - w / 2
        down = (t + u) / 2 * k - h / 2
      end
    end
    for _, b in ipairs(plan) do
     -- (what is only there now and then is left out of the picture)
     if (not RL.QUIET[b.id] or b.id == "quests" and plan.level and big or big and RL.SAMPLE[b.id] or spec.pvp and RL.PvpShows(spec, b.id)) and not (b.id == "xp" and not plan.level and not spec.boxes) and (big or whole or spec.boxes or not (EDGE[b.id] or string.find(b.id, "^bar"))) then
      local x1, y1, x2, y2 = b.x1 * k - off, b.y1 * k - down, b.x2 * k - off, b.y2 * k - down
      -- (its corners are pushed in to the picture's own)
      if spec.boxes then
        if x1 + x2 - w > w * .5 then x1, x2 = x1 - off, x2 - off elseif x1 + x2 - w < -w * .5 then x1, x2 = x1 + off, x2 + off end
      elseif whole then
        -- (a wide screen: what stands left or right of its middle is pushed in as one)
        if big then
          if x1 + x2 - w > w * .35 then x1, x2 = x1 - off, x2 - off elseif x1 + x2 - w < -w * .35 then x1, x2 = x1 + off, x2 + off end
        end
      elseif b.id == "map" or b.id == "menu" or b.id == "buffs" or b.id == "meter1" or b.id == "meter2" or b.id == "quests" then x1, x2 = x1 - off, x2 - off
      elseif b.id == "chat" then x1, x2 = x1 + off, x2 + off end
      if each then each(b, x1, y1, x2, y2) end
      local id, bw, bh = b.id, x2 - x1, y2 - y1
      local cy, cx = (y1 + y2) / 2, (x1 + x2) / 2
      local small = min(11, bh * .8)
      if fv and RL.ForeverPaint(T, Word, b, x1, y1, x2, y2, px, k, spec, { pr, pg, pb }, pw) then
      elseif spec.pvp and RL.PvpPaint(T, Word, b, x1, y1, x2, y2, px, k, spec, { pr, pg, pb }, pw) then
      elseif id == "player" then Unit(b, x1, y1, x2, y2, UnitName("player") or "You", pr, pg, pb, 1, "100%")
      elseif id == "pet" then Unit(b, x1, y1, x2, y2, "Pet", .25, .62, .3, 1, "100%")
      elseif id == "target" then Unit(b, x1, y1, x2, y2, "Ragnaros", .78, .2, .16, .72, "72%")
      elseif id == "tot" then
        local r, g, bl = Class("WARRIOR")
        Unit(b, x1, y1, x2, y2, "Varok", r, g, bl, .9)
      elseif id == "power" then Bar(x1, y1, x2, y2, .8, pw[1], pw[2], pw[3]) Word("80", small, "CENTER", cx, cy)
      elseif id == "xp" then Bar(x1, y1, x2, y2, .45, .48, .26, .72)
        if plan.level then Word("45%", small, "CENTER", cx, cy) end
      elseif RL.SAMPLE[id] then
        -- combat text and BigWigs as they will stand there
        local st = RL.StyleOf(spec)
        if id == "bwbars" then
          for i, n in ipairs({ "Wrath of Ragnaros", "Magma Blast" }) do
            local y = y1 + (i - 1) * 11
            Bar(x1, y, x2, y + 10, i == 1 and .4 or .75, .85, .35, .1)
            Word(n, 7, "LEFT", x1 + 3, y + 5)
          end
        elseif id == "bwtext" then Word("Ragnaros submerges!", 9, "CENTER", cx, cy, 1, .3, .2)
        elseif id == "textin" then
          Word("-812", st.inc.size * .55, "CENTER", cx, y1 + bh * .3, 1, .25, .2) Word("-340", st.inc.size * .55, "CENTER", cx, y1 + bh * .65, 1, .25, .2)
        elseif id == "textheal" then Word("+640", st.heal.size * .55, "CENTER", cx, cy, .3, 1, .3)
        else
          local heal = RL.Role(spec) == "heal"
          Word(heal and "+1480" or "734", st.out.size * .55, "CENTER", cx, y1 + bh * .7, heal and .3 or 1, 1, heal and .4 or 1)
          Word(heal and "+2210" or "2468", st.out.size * .55 * st.critScale, "CENTER", cx, y1 + bh * .3, heal and .3 or st.r, heal and 1 or st.g, heal and .4 or st.b)
        end
      elseif id == "quests" then
        for i, q in ipairs({ "Lost in Battle", "- Mankrik's wife: 0/1", "Plainstrider Menace", "- Plainstrider Beak: 5/7", "The Zhevra", "- Zhevra Hooves: 2/4" }) do
          local head = math.mod(i, 2) == 1
          Word(q, 8, "RIGHT", x2 - 4, y1 + 6 + (i - 1) * 11, head and 1 or .8, head and .82 or .8, head and .1 or .8)
        end
      elseif id == "swing" or id == "shot" then Bar(x1, y1, x2, y2, .62, .85, .85, .9)
      elseif id == "aim" then Bar(x1, y1, x2, y2, .5, .5, .78, .35)
      elseif id == "cast" or id == "tcast" then
        Bar(x1, y1, x2, y2, id == "cast" and .6 or .35, .92, .68, .2)
        Word(id == "cast" and "1.2" or "2.4", small, "RIGHT", x2 - 4, cy)
      elseif id == "chat" then
        if not fv then T(x1, y1, x2, y2, nil, .02, .03, .04, .62) end
        local n = big and 6 or 4
        local lh = min(15, (bh - 8) / n)
        for i = 1, n do
          local s = SAY[i]
          local y = y2 - 5 - (n - i + .5) * lh
          if big then Word(s[4], min(10, lh * .8), "LEFT", x1 + 6, y, s[1], s[2], s[3])
          else T(x1 + 3, y - px, x1 + 3 + (bw - 8) * (.5 + .13 * math.mod(i * 2, 4)), y + px, nil, s[1], s[2], s[3], .8) end
        end
      elseif id == "meter1" or id == "meter2" then
        if not fv then T(x1, y1, x2, y2, nil, .02, .03, .04, .7) end
        local head = min(15, bh * .16)
        T(x1, y1, x2, y1 + head, nil, .1, .11, .14, 1)
        Word(id == "meter1" and "Damage" or spec.pvp and "Frags" or "Threat", head * .72, "LEFT", x1 + 4, y1 + head / 2, 1, .82, .3)
        local n = min(7, floor((bh - head) / (big and 13 or 5)))
        local lh = (bh - head) / max(1, n)
        for i = 1, n do
          local r, g, bl = Class(CLASSES[id == "meter1" and i or math.mod(i + 1, 8) + 1])
          local y = y1 + head + (i - 1) * lh
          T(x1 + px, y, x1 + px + (bw - 2 * px) * (1 - (i - 1) * .11), S(y + lh) - px, BARTEX, r * .85, g * .85, bl * .85, 1)
          Word(NAMES[id == "meter1" and i or math.mod(i + 1, 8) + 1], min(10, lh * .72), "LEFT", x1 + 4, y + lh / 2)
        end
      elseif id == "map" then
        T(x1, y1, x2, y2, nil, .02, .02, .03, 1)
        T(x1 + px, y1 + px, x2 - px, y2 - px, "Interface\\WorldMap\\Azeroth\\Azeroth6", 1, 1, 1, 1, { .1, .75, .1, .75 })
        local m = max(3, bw * .05)
        T(cx - m / 2, cy - m / 2, cx + m / 2, cy + m / 2, nil, 1, .85, .2, 1, nil, "OVERLAY")
      elseif id == "menu" then
        T(x1, y1, x2, y2, nil, .03, .035, .045, .85)
        local n = 8
        for i = 1, n do
          local x, d = x1 + (i - .5) * bw / n, min(bw / n, bh) * .24
          T(x - d, cy - d, x + d, cy + d, nil, .78, .8, .85, .9)
        end
      elseif id == "raid" then
        local cols, lines = b.n, b.lines
        for l = 1, lines do
          for i = 1, cols do
            local n = (l - 1) * cols + i
            local r, g, bl = Class(CLASSES[math.mod(floor(n * 2.7) + l * 5, 8) + 1])
            local cw, ch = bw / cols, bh / lines
            Bar(x1 + (i - 1) * cw, y1 + (l - 1) * ch, S(x1 + i * cw) - px, S(y1 + l * ch) - px, math.mod(n * 7, 5) == 0 and .55 or 1, r * .9, g * .9, bl * .9)
          end
        end
      else
        -- rows of icons: spells, action buttons, debuffs, buffs, totems, combo points
        local cols, lines = b.n or 1, b.lines or 1
        local _, _, slot = string.find(id, "^bar(%d+)$")
        if slot then cols, lines = b.lines and b.n or 12, b.lines or 1 end
        if b.up then cols, lines = 1, b.n end
        local cw, ch = bw / cols, bh / lines
        -- (icons of a row with few spells stay square, in its middle)
        if b.spells and not b.up and cw > ch then x1, cw = x1 + (bw - cols * ch) / 2, ch end
        if id == "buffs" then lines = min(lines, 2) end
        for l = 1, lines do
          for i = 1, cols do
            local n = (l - 1) * cols + i
            local ax, ay, bx, by = x1 + (i - 1) * cw, y1 + (l - 1) * ch, S(x1 + i * cw) - px, S(y1 + l * ch) - px
            if b.spells then
              local e = book[string.lower(b.spells[b.up and l or i] or "")]
              Pic(ax, ay, bx, by, b.icons and b.icons[i] or e and e.tex)
            elseif slot then
              Pic(ax, ay, bx, by, GetActionTexture and GetActionTexture((tonumber(slot) - 1) * 12 + i) or nil)
            elseif id == "combo" then
              Bar(ax, ay, bx - (bx - ax) * .08, by, 1, i <= 3 and 1 or .2, i <= 3 and .78 or .19, i <= 3 and .15 or .16)
            elseif id == "buffs" then
              if l == 1 or b.left and i <= cols / 2 or not b.left and i > cols / 2 then Pic(ax, ay, bx, by, ICON .. BUFFS[math.mod(n - 1, 9) + 1]) end
            elseif id == "totems" then Pic(ax, ay, bx, by, ICON .. TOTEMS[math.mod(i - 1, 4) + 1])
            elseif id == "dots" then
              if i <= 5 or cols > 9 and i <= 6 then
                Pic(ax, ay, bx, by, ICON .. DEBUFFS[math.mod(i - 1, 6) + 1])
                if ch >= 15 then Word(({ "12", "9", "21", "4", "28", "15" })[i], min(13, ch * .45), "CENTER", (ax + bx) / 2, (ay + by) / 2, 1, .9, .4) end
              end
            elseif id == "cdm" then
              seq = seq + 1
              Pic(ax, ay, bx, by, GetActionTexture and GetActionTexture(seq) or nil)
            else Pic(ax, ay, bx, by) end
          end
        end
      end
     end
    end
    for i = used + 1, table.getn(f.tex) do f.tex[i]:Hide() end
    for i = words + 1, table.getn(f.str) do f.str[i]:Hide() end
    return used
  end

  -- ---------------------------------------------------------------- your screen is saved first

  local OU = pfUI.octoui
  local W = OU and OU.W
  local O = OU and OU.Options
  if not W or not O or not O.AddPage then return end

  -- The window before any big change (22 Dec 2026, user: "when they click it pops up and tells them to save it and lets
  -- them name it and tells them where to go to find it again"). d = { title, text, name, go = button's words,
  -- save = function(name) -> true, or nil and why not; run = function() }
  local ask
  function RL.SaveFirst(d)
    if not ask then
      ask = CreateFrame("Frame", "pfLayoutSaveFirst", UIParent)
      RL.ask = ask
      ask:SetFrameStrata("FULLSCREEN_DIALOG")
      ask:SetToplevel(true)
      ask:SetWidth(470)
      ask:SetHeight(236)
      ask:SetPoint("CENTER", UIParent, "CENTER", 0, 80)
      ask:EnableMouse(true)
      W.Flat(ask, W.C.panel, 1, W.C.titleLine or W.C.accent)
      table.insert(UISpecialFrames, "pfLayoutSaveFirst")
      local function Text(size, r, g, b2, y)
        local t = W.Font(ask:CreateFontString(nil, "OVERLAY"), size, r, g, b2)
        t:SetPoint("TOPLEFT", ask, "TOPLEFT", 20, y)
        -- (a width of its own: between two points alone this client cuts a long text off instead of breaking the line)
        t:SetWidth(430)
        t:SetJustifyH("LEFT")
        t:SetJustifyV("TOP")
        return t
      end
      ask.title = Text(18, 1, .82, .3, -18)
      ask.text = Text(12, .92, .93, .95, -50)
      ask.label = Text(12, 1, .82, .3, -92)
      ask.label:SetText("Save it as")
      ask.edit = W.EditBox(ask, 430, "pfLayoutSaveFirstName")
      ask.edit:SetHeight(26)
      ask.edit:SetMaxLetters(20)
      ask.find = Text(12, .92, .93, .95, -130)
      ask.findtext = ("Find it again any time: |cffffd24dLayouts & Art > Your layouts|r.\nThe game loads once. Nothing is lost.")
      ask.bad = Text(12, 1, .4, .4, -170)
      ask.go = W.Button(ask, "", 250, 28)
      ask.go:SetPoint("BOTTOMRIGHT", ask, "BOTTOMRIGHT", -20, 18)
      ask.no = W.Button(ask, "Cancel", 100, 28)
      ask.no:SetPoint("BOTTOMLEFT", ask, "BOTTOMLEFT", 20, 18)
      ask.no:SetScript("OnClick", function() ask:Hide() end)
      local function Go()
        local q = ask.d
        local good, why = q.save(string.gsub(ask.edit:GetText() or "", "^%s*(.-)%s*$", "%1"))
        if not good then ask.bad:SetText((why or "it needs a name") .. ".") return end
        ask:Hide()
        q.run()
      end
      ask.go:SetScript("OnClick", Go)
      ask.edit:SetScript("OnEnterPressed", Go)
      ask.edit:SetScript("OnEscapePressed", function() ask:Hide() end)
    end
    ask.d = d
    ask.title:SetText(d.title)
    ask.text:SetText(d.text)
    ask.bad:SetText("")
    ask.find:SetText(d.find or ask.findtext)
    ask.go.label:SetText(d.go)
    ask.edit:SetText(d.name)
    -- (d.pick puts its own buttons right of the name: ask.picks)
    if d.pick then d.pick(ask) end
    for _, b in ipairs(ask.picks or {}) do if d.pick then b:Show() else b:Hide() end end
    ask.edit:SetWidth(d.pick and 190 or 430)
    -- one under the other: what it is about (as many lines as it needs), the name of the copy, where to find it, the
    -- buttons. (Sharing has its own rows and picture under the name, at fixed places.)
    local y = 92
    if d.pick then ask.label:Hide() else
      local lines = max(1, math.ceil(((ask.text.GetStringWidth and ask.text:GetStringWidth()) or 430) / 400))
      y = 50 + max(ask.text:GetHeight() or 0, lines * 14) + 16
      ask.label:Show()
      ask.label:SetPoint("TOPLEFT", ask, "TOPLEFT", 20, -y)
      y = y + 20
    end
    ask.edit:SetPoint("TOPLEFT", ask, "TOPLEFT", 20, -y)
    ask.find:SetPoint("TOPLEFT", ask, "TOPLEFT", 20, -(y + 38))
    ask:SetHeight(d.pick and 566 or y + 144)
    ask.bad:ClearAllPoints()
    ask.bad:SetPoint("BOTTOMLEFT", ask, "BOTTOMLEFT", 20, 50)
    if ask.shot then if d.pick then ask.shot:Show() ask.info:Show() else ask.shot:Hide() ask.info:Hide() end end
    ask:Show()
    -- (a name put in before the box was ever drawn is not seen: once more now, and in the next frame - user's picture, an
    -- empty box)
    local function Name()
      ask.edit:SetText(d.name)
      ask.edit:SetFocus()
      ask.edit:HighlightText()
    end
    Name()
    ask:SetScript("OnUpdate", function()
      ask:SetScript("OnUpdate", nil)
      if ask.edit:GetText() == d.name then ask.edit:SetText("") Name() end
    end)
    return ask
  end
  -- the name a copy gets by itself: "Fury before", "Fury before 2"
  local function Free(base)
    base = string.sub(base, 1, 16)
    local name, i = base, 2
    while L.Has(name) do name = base .. " " .. i i = i + 1 end
    return name
  end
  local function Fight()
    if UnitAffectingCombat("player") then Say("not in combat.") return true end
  end
  -- a picture was clicked: save and name the screen you have, then that spec's layout goes on
  function RL.Use(spec)
    if Fight() then return end
    local s = L.Store()
    if not RL.NameOf(spec) and table.getn(s.list) >= 12 then
      Say("you have twelve layouts already: delete one first, here.")
      O:Open("layouts")
      return
    end
    return RL.SaveFirst({ title = "Use the " .. spec.name .. " layout", name = s.current, go = "Save mine and use " .. (spec.short or spec.name),
      text = "Your layout as it is now is saved first, under the name you like.",
      save = function(name)
        local cur = L.Store().current
        if name == "" then return nil, "it needs a name" end
        if name ~= cur then
          local new, why = L.Rename(cur, name)
          if not new then return nil, why or "pick another name" end
        end
        return true
      end,
      run = function() RL.Apply(spec) end })
  end
  -- the one that is on, arranged anew (moved too far, or another screen): a copy of it is kept
  function RL.Redo(spec, title, text)
    if Fight() then return end
    local s = L.Store()
    return RL.SaveFirst({ title = title or ("Arrange " .. spec.name .. " anew"), name = Free(s.current .. " old"), go = "Save a copy and arrange",
      text = text or "It goes back to how it came. A copy of it as you have it now is saved first.",
      save = function(name)
        local new, why = L.New(name)
        if not new then return nil, why end
        return true
      end,
      run = function() RL.Apply(spec, true) end })
  end
  local SpecOf = RL.SpecOf
  local function ClassCol(sp)
    if not sp.from or RL.GROUPS[sp.from] then return 1, 1, 1 end
    -- (shaman blue and warlock purple are too dark to read here)
    local r, g, b = Class(sp.from)
    local up = max(0, .62 - (r * .3 + g * .55 + b * .15))
    return min(1, r + up), min(1, g + up), min(1, b + up)
  end
  -- made for another screen than the one you have now? its size, or nil
  function RL.Misfit()
    local r, s = RL.Store()
    if not r.made[s.current] then return end
    r.screen = r.screen or {}
    local size = RL.Size()
    if not r.screen[s.current] then r.screen[s.current] = size end
    if r.screen[s.current] ~= size then return r.screen[s.current], size end
  end
  function RL.Fit()
    local spec = SpecOf(RL.Now())
    local old, new = RL.Misfit()
    if not spec or not old then return end
    return RL.Redo(spec, "Fit " .. L.Store().current .. " to your screen", "It was made for " .. old .. ", your screen is " .. new
      .. " now. A copy of it is saved first.")
  end
  -- (23 Dec 2026, user picked Small, reloaded, and nothing was smaller: "didnt work") the layout that is on was made with
  -- another button size than the one picked: asked at once when it is picked, and once after a login
  -- (raise it when what a layout arranges changes: a layout made before is offered the new one once)
  RL.VERSION = 3 -- (3: your macros come along, 24 Dec 2026)
  RL.GAMEVERSION = 4 -- (of those on the game's own frames; 4: one block of spells, bags on the bar, tidy map, 25 Dec 2026)
  function RL.VersionOf(spec) return spec and spec.game and RL.GAMEVERSION or RL.VERSION end
  function RL.Old()
    local r, s = RL.Store()
    return r.made[s.current] and (r.ver or {})[s.current] ~= RL.VersionOf(SpecOf(RL.Now())) and true or false
  end
  function RL.OtherSize()
    local r, s = RL.Store()
    if not r.made[s.current] then return false end
    if (r.btn or {})[s.current] ~= RL.Button() then return true end
    return ((r.lvl or {})[s.current] or false) ~= RL.Leveling()
  end
  function RL.Resize()
    local spec = SpecOf(RL.Now())
    if not spec or not (RL.OtherSize() or RL.Old()) then return end
    local r, s = RL.Store()
    if RL.Old() then
      local ask3 = RL.Redo(spec, "Update " .. s.current .. "?", (spec.game and "New for it: your spells in one neat block and your bags back on the bar."
        or "New for it: its own combat text, and places for BigWigs, DoTs, loot rolls and the small frames.") .. " A copy of it as it is now is saved first.")
      if ask3 then ask3.go.label:SetText("Update it") end
      return ask3
    end
    if (r.btn or {})[s.current] == RL.Button() then
      local up = RL.Leveling()
      local ask2 = RL.Redo(spec, up and "Arrange it for leveling?" or "Arrange it for level 60?", s.current .. " is arranged again" .. (up and " with a big experience bar and more room for quests."
        or " with both meters, the raid grid and your food and flasks.") .. " A copy of it as it is now is saved first.")
      if ask2 then ask2.go.label:SetText(up and "Arrange for leveling" or "Arrange for level 60") end
      return ask2
    end
    local size = s.readysize or "normal"
    local ask = RL.Redo(spec, "Make the buttons " .. size .. "?", L.Store().current .. " is arranged again with " .. size
      .. " buttons. A copy of it as it is now is saved first.")
    if ask then ask.go.label:SetText("Make them " .. size) end
    return ask
  end
  -- asked once per screen size, a few seconds after login
  local login = CreateFrame("Frame")
  RL.login = login
  login:RegisterEvent("PLAYER_ENTERING_WORLD")
  login:SetScript("OnEvent", function()
    this:UnregisterEvent("PLAYER_ENTERING_WORLD")
    if not RL.Now() then return end
    local at = GetTime() + 5
    pfUI.api.libclient.Every(this, 1, function()
      if GetTime() < at or UnitAffectingCombat("player") then return end
      pfUI.api.libclient.Stop(this)
      local old, new = RL.Misfit()
      local r, st = RL.Store()
      local mark = st.current .. RL.Choice() .. RL.VersionOf(SpecOf(RL.Now()))
      if old and r.asked ~= new then
        r.asked, r.askedsize = new, mark
        RL.Fit()
      elseif not old and (RL.OtherSize() or RL.Old()) and r.askedsize ~= mark then
        r.askedsize = mark
        RL.Resize()
      end
    end)
  end)

  -- ---------------------------------------------------------------- the page

  -- what a part of the picture is, and the page that changes it
  RL.PART = { player = { "You", "ufframes" }, pet = { "Pet", "ufframes" }, target = { "Your target", "ufframes" }, tot = { "Target of target", "ufframes" },
    power = { "Power bar", "ufpower" }, cast = { "Your cast bar", "ufcastbar" }, tcast = { "Target's cast bar", "ufcastbar" },
    swing = { "Swing timer", "stbars" }, shot = { "Auto shot", "stbars" }, aim = { "Aimed shot", "stbars" }, dots = { "Your debuffs on the target", "dottarget" },
    combo = { "Combo points", "npcombo" }, totems = { "Totems", "totembars" }, xp = { "Experience and reputation", "chpanels" }, raid = { "Raid frames", "ufframes" },
    chat = { "Chat", "chdesign" }, meter1 = { "Damage meter", "mtwindows" }, meter2 = { "Threat meter", "thwindow" }, map = { "Minimap", "mmmap" },
    menu = { "Menu", "abbars" }, buffs = { "Buffs", "bfbuffs" }, main = { "Your main spells", "cdmbars" }, util = { "Helpful spells", "cdmbars" },
    save = { "Life savers", "cdmbars" }, macros = { "Your macros", "cdmbars" } }
  function RL.PartOf(b)
    if RL.PART[b.id] then return RL.PART[b.id] end
    if string.find(b.id, "^bar") then return { "Action bar", "abbars" } end
    return { b.spells and "Spells" or b.id, b.spells and "cdmbars" or "abbars" }
  end
  -- the big picture: every part can be pointed at and clicked
  local function Spot(shot, i)
    local h = shot.spots[i]
    if h then return h end
    h = CreateFrame("Button", nil, shot)
    shot.spots[i] = h
    W.Hover(h, .22)
    h:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    h:SetScript("OnEnter", function()
      GameTooltip:SetOwner(this, "ANCHOR_TOP")
      GameTooltip:AddLine(this.part[1], 1, .82, .3)
      if shot.live then
        GameTooltip:AddLine("Click: its settings", 1, 1, 1)
        GameTooltip:AddLine("Right-click: move it", 1, 1, 1)
      else
        GameTooltip:AddLine("Use this layout first, then click here to change it.", 1, 1, 1)
      end
      GameTooltip:Show()
    end)
    h:SetScript("OnLeave", function() GameTooltip:Hide() end)
    h:SetScript("OnClick", function()
      GameTooltip:Hide()
      if not shot.live then return end
      if arg1 == "RightButton" then O.MoveFrames() else O:Open(this.part[2]) end
    end)
    return h
  end
  function RL.PaintBig(shot, spec, w, h, live)
    shot.spots = shot.spots or {}
    shot.live = live
    local n = 0
    if not shot.over then
      shot.over = CreateFrame("Frame", nil, shot)
      shot.over:SetAllPoints(shot)
    end
    RL.Paint(shot, spec, w, h, function(b, x1, y1, x2, y2)
      n = n + 1
      local s = Spot(shot, n)
      s.part = RL.PartOf(b)
      s:ClearAllPoints()
      s:SetPoint("TOPLEFT", shot, "TOPLEFT", x1, -y1)
      s:SetWidth(max(4, x2 - x1))
      s:SetHeight(max(4, y2 - y1))
      s:Show()
    end, true)
    for i = n + 1, table.getn(shot.spots) do shot.spots[i]:Hide() end
    return n
  end
  local function Build(p)
    local mine = RL.Mine()
    local n = table.getn(mine)
    local _, me = UnitClass("player")
    W.Heading(p, "Ready-made layouts", { about = "Finished layouts, a different one for each spec of every class, and under them six sets for everyone. Another class's takes your own spells. Your own layout is saved under a "
      .. "name you pick before anything changes. Every part can be moved and changed afterwards. Parts your spec has no use for are "
      .. "switched off in it, for more FPS. The game loads once." })
    if n == 0 then W.Note(p, "No layouts for this class yet.") return end
    local old, new = RL.Misfit()
    if old then
      W.Card(p, "Your screen changed")
      W.Note(p, "This layout was made for " .. old .. ", your screen is " .. new .. " now.")
      W.Buttons(p, { { "Fit it to my screen", function() RL.Fit() end, 180, "Arranged for the screen you have now. A copy of it as it is now is kept.", role = "go" } })
    end

    -- Everything on one view: the big picture, the specs beside it, what it is and its buttons under it
    local wide = W.Box(p, 10)
    local px = pfUI.api.ScreenPixel and pfUI.api.ScreenPixel(wide:GetEffectiveScale()) or 1
    if not (px > .01 and px < 10) then px = 1 end
    local function P(v) return floor(v / px + .5) * px end
    local GAP, FOOT = P(8), P(52)
    local full = P(wide:GetWidth())
    -- (23 Dec 2026, user: "why is it off the bottom of the page") small enough that the settings under it are seen too
    -- (the row of classes over it, under that the sets for everyone; the picture is that much lower)
    local BH = P((full - 3 * GAP) * .47 * 9 / 16) - P(28) - GAP
    local BW = P(BH * 16 / 9)
    local TOP = 2 * (P(28) + GAP)
    local SX = GAP + BW + GAP
    local SW = full - SX - GAP
    wide:SetHeight(TOP + GAP + BH + GAP + FOOT + GAP)
    local shot = CreateFrame("Frame", nil, wide)
    RL.big = shot
    shot:SetPoint("TOPLEFT", wide, "TOPLEFT", GAP, -(TOP + GAP))
    shot:SetWidth(BW)
    shot:SetHeight(BH)
    local info = CreateFrame("Frame", nil, wide)
    info:SetPoint("TOPLEFT", wide, "TOPLEFT", GAP, -(TOP + GAP + BH + GAP))
    info:SetWidth(full - 2 * GAP)
    info:SetHeight(FOOT)
    local icon = info:CreateTexture(nil, "ARTWORK")
    icon:SetTexCoord(.07, .93, .07, .93)
    icon:SetWidth(P(50))
    icon:SetHeight(P(50))
    icon:SetPoint("LEFT", info, "LEFT", 0, 0)
    local name = W.Font(info:CreateFontString(nil, "OVERLAY"), 20, 1, 1, 1)
    name:SetPoint("TOPLEFT", icon, "TOPRIGHT", 12, 1)
    local state = W.Font(info:CreateFontString(nil, "OVERLAY"), 12, .33, 1, .47)
    state:SetPoint("LEFT", name, "RIGHT", 10, -1)
    local about = W.Font(info:CreateFontString(nil, "OVERLAY"), 12, .88, .89, .92)
    about:SetPoint("TOPLEFT", name, "BOTTOMLEFT", 0, -5)
    about:SetJustifyH("LEFT")
    local buttons = {}
    local X = pfUI.xmas
    local function Button(i, text, width, tip, fn)
      local b = buttons[i]
      if not b then
        b = W.Button(info, "", 100, 30)
        buttons[i] = b
        if i == 1 and X and X.Button then X.Button(b, 190 / X.FS, "look", 40, 20) end
        b:SetScript("OnClick", function() GameTooltip:Hide() this.fn() end)
      end
      if i > 1 then b:SetWidth(width) end
      b.fn = fn
      b.label:SetText(text)
      if b.xart then X.Fit(b) end
      W.Tip(b, text, tip)
      b:Show()
    end
    local tiles = {}
    RL.tiles = tiles
    -- Painted when the page is looked at, never before: right after login the spell book and the action bars are not
    -- known yet, and the search opens every page unseen.
    local function Seen() return wide:IsVisible() end
    -- sp in the big picture
    local function Show(sp)
      RL.picked = sp.key
      local r, s = RL.Store()
      local on = RL.Now()
      local live = on == sp.key
      if Seen() then RL.PaintBig(shot, sp, BW, BH, live) end
      icon:SetTexture(ICON .. sp.icon)
      name:SetText(sp.name)
      name:SetTextColor(ClassCol(sp))
      state:SetText(live and "On now" or (RL.MySpec() == sp and "|cffffd24dYour spec|r" or ""))
      about:SetText(live and "Click a part of the picture for its settings, right-click to move it."
        or sp.like and not RL.GROUPS[sp.from] and "Their arrangement, with your own " .. sp.like.name .. " spells in it." or sp.about)
      for _, b in ipairs(buttons) do b:Hide() end
      local k = 0
      local function Add(text, width, tip, fn) k = k + 1 Button(k, text, width, tip, fn) end
      -- (made with other button sizes than picked now)
      local other = live and RL.OtherSize()
      if other then Add("Use these choices", 0, "Your layout is arranged anew as in the picture. A copy of it as it is now is saved first.", function() RL.Resize() end) end
      if live then
        Add("Move things", 120, "Every part becomes a box you can drag. It is kept in this layout.", function() O.MoveFrames() end)
        if not other then Add("Arrange anew", 120, "Back to how it came. A copy of it as you have it now is saved first.", function() RL.Redo(sp) end) end
      else
        Add("Use this layout", 0, "Your own layout is saved first, under a name you pick.", function() RL.Use(sp) end)
      end
      if on and r.from and L.Has(r.from) then Add("Back to " .. r.from, 150, "Your layout from before, exactly as it was.", function() RL.Back() end) end
      Add("Your layouts", 110, "Every layout you saved: switch, rename, delete.", function() O:Open("layouts") end)
      -- (the main one at the right end, the others left of it)
      local x = 0
      for i = 1, k do
        buttons[i]:ClearAllPoints()
        buttons[i]:SetPoint("RIGHT", info, "RIGHT", -x, 0)
        x = P(x + buttons[i]:GetWidth() + 8)
      end
      about:SetWidth(max(120, full - 2 * GAP - P(50) - 12 - x - 8))
      for _, t in ipairs(tiles) do
        local c = t.spec == sp and W.C.accent or W.C.line
        t:SetBackdropBorderColor(c[1], c[2], c[3], 1)
        t.shade:SetAlpha(t.spec == sp and 0 or .35)
      end
    end
    RL.Show = Show
    -- one small picture with its name under it; painted only when its layout, spells or screen are new
    local function Tile()
      local t = CreateFrame("Button", nil, wide)
      W.Flat(t, W.C.card, 1, W.C.line)
      -- (the picture fills the tile: as wide as it, its middle cut out)
      local small = CreateFrame("Frame", nil, t)
      small:SetPoint("TOPLEFT", t, "TOPLEFT", px, -px)
      t.small = small
      local top = CreateFrame("Frame", nil, t)
      top:SetAllPoints(t)
      top:SetFrameLevel(small:GetFrameLevel() + 2)
      t.shade = top:CreateTexture(nil, "BACKGROUND")
      t.shade:SetTexture(WHITE)
      t.shade:SetVertexColor(0, 0, 0, 1)
      t.shade:SetPoint("TOPLEFT", small, "TOPLEFT", 0, 0)
      t.shade:SetPoint("BOTTOMRIGHT", small, "BOTTOMRIGHT", 0, 0)
      local ic = top:CreateTexture(nil, "ARTWORK")
      ic:SetTexCoord(.07, .93, .07, .93)
      ic:SetWidth(18)
      ic:SetHeight(18)
      ic:SetPoint("BOTTOMLEFT", t, "BOTTOMLEFT", 5, 4)
      t.icon = ic
      t.name = W.Font(top:CreateFontString(nil, "OVERLAY"), 13, 1, 1, 1)
      t.name:SetPoint("LEFT", ic, "RIGHT", 7, 0)
      t.tag = W.Font(top:CreateFontString(nil, "OVERLAY"), 11, .33, 1, .47)
      t.tag:SetPoint("BOTTOMRIGHT", t, "BOTTOMRIGHT", -8, 8)
      W.Hover(t, .06)
      t:SetScript("OnEnter", function() this.shade:SetAlpha(0) end)
      t:SetScript("OnLeave", function() this.shade:SetAlpha((this.all or RL.picked == this.spec.key) and 0 or .35) end)
      return t
    end
    local function Set(t, sp, x, y, tw, th, all)
      t.spec, t.all, t.pw, t.ph = sp, all, tw - 2 * px, th - 2 * px - 26
      t:SetWidth(tw)
      t:SetHeight(th)
      t:ClearAllPoints()
      t:SetPoint("TOPLEFT", wide, "TOPLEFT", x, -y)
      t.small:SetWidth(t.pw)
      t.small:SetHeight(t.ph)
      t.icon:SetTexture(ICON .. sp.icon)
      t.name:SetText(sp.short or sp.name)
      t.name:SetTextColor(ClassCol(sp))
      local on = RL.Now() == sp.key
      t.tag:SetText(on and (all and "On" or "On now") or not all and RL.MySpec() == sp and "|cffffd24dYour spec|r" or "")
      t.shade:SetAlpha(all and 0 or .35)
      t:Show()
    end
    local function Stamp()
      local like = RL.MySpec()
      return RL.Size() .. (RL.Now() or "") .. (L.Store().readymap or "") .. RL.Choice() .. (like and like.key or "")
    end
    local function Draw(t)
      local book, key = pfUI.cdm and pfUI.cdm.book, Stamp() .. t.spec.class .. t.spec.key .. t.ph .. "x" .. t.pw
      if t.drawn == key and t.book == book then return end
      t.drawn, t.book = key, book
      RL.Paint(t.small, t.spec, t.pw, t.ph)
      return true
    end
    -- the row of classes: one class with its layouts beside the big picture, or all of them at once
    local tabs, grid, View = {}, {}, nil
    RL.grid, RL.tabs = grid, tabs
    local painter = CreateFrame("Frame", nil, wide)
    painter:Hide()
    -- (all 28 at once would be a hitch: one picture a frame, each only the first time)
    painter:SetScript("OnUpdate", function()
      for _, t in ipairs(grid) do if Draw(t) then return end end
      this:Hide()
    end)
    View = function(which, pick)
      RL.view = which
      local all = which == "ALL"
      for _, b in ipairs(tabs) do
        local c = b.key == which and W.C.accent or W.C.line
        b:SetBackdropBorderColor(c[1], c[2], c[3], 1)
        b.label:SetAlpha(b.key == which and 1 or .85)
      end
      if all then
        shot:Hide() info:Hide()
        for _, t in ipairs(tiles) do t:Hide() end
        local COLS, LINES = 7, 4
        local gw = P((full - (COLS + 1) * GAP) / COLS)
        local gh = floor((BH + GAP + FOOT - (LINES - 1) * GAP) / LINES / px) * px
        local i = 0
        for _, class in ipairs(RL.ORDER) do
          for _, raw in ipairs(RL.ListOf(class)) do
            i = i + 1
            local t = grid[i]
            if not t then
              t = Tile()
              grid[i] = t
              t:SetScript("OnClick", function() View(this.home, this.spec) end)
            end
            t.home = class
            Set(t, RL.ForMe(raw), GAP + math.mod(i - 1, COLS) * (gw + GAP), TOP + GAP + floor((i - 1) / COLS) * (gh + GAP), gw, gh, true)
          end
        end
        painter:Show()
        return
      end
      painter:Hide()
      for _, t in ipairs(grid) do t:Hide() end
      shot:Show() info:Show()
      local list = RL.ListOf(which)
      -- two and two; the last of three is as wide as both
      -- (six of a set: three and three)
      local across = table.getn(list) > 4 and 3 or 2
      local TW, TH = floor((SW - (across - 1) * GAP) / across / px) * px, floor((BH - GAP) / 2 / px) * px
      local first
      for i, raw in ipairs(list) do
        local sp = RL.ForMe(raw)
        local t = tiles[i]
        if not t then
          t = Tile()
          tiles[i] = t
          t:SetScript("OnClick", function() Show(this.spec) end)
        end
        local wideone = across == 2 and i == table.getn(list) and math.mod(i, 2) == 1
        Set(t, sp, SX + math.mod(i - 1, across) * (TW + GAP), TOP + GAP + floor((i - 1) / across) * (TH + GAP), wideone and SW or TW, TH)
        if Seen() then Draw(t) end
        if sp == pick or not pick and (sp.key == RL.picked or not first and (sp.key == RL.Now() or sp == RL.MySpec())) then first = sp end
      end
      for i = table.getn(list) + 1, table.getn(tiles) do tiles[i]:Hide() end
      Show(first or RL.ForMe(list[1]))
    end
    RL.View = View
    local keys = { "ALL" }
    for _, class in ipairs(RL.ORDER) do table.insert(keys, class) end
    for _, set in ipairs(RL.SETS) do table.insert(keys, set) end
    local tw, sw = P((full - 11 * GAP) / 10), P((full - 7 * GAP) / 6)
    for i, key in ipairs(keys) do
      local set = RL.SETNAME[key]
      local b = CreateFrame("Button", nil, wide)
      tabs[i] = b
      b.key = key
      b:SetWidth(set and sw or tw)
      b:SetHeight(P(28))
      if set then b:SetPoint("TOPLEFT", wide, "TOPLEFT", GAP + (i - 11) * (sw + GAP), -(P(28) + 2 * GAP))
      else b:SetPoint("TOPLEFT", wide, "TOPLEFT", GAP + (i - 1) * (tw + GAP), -GAP) end
      W.Flat(b, W.C.card, 1, W.C.line)
      b.label = W.Font(b:CreateFontString(nil, "OVERLAY"), 12, 1, 1, 1)
      b.label:SetPoint("CENTER", b, "CENTER", 0, 0)
      b.label:SetText(key == "ALL" and "All" or set or RL.CLASSNAME[key])
      if key ~= "ALL" and not set then b.label:SetTextColor(ClassCol({ from = key })) end
      W.Hover(b, .08)
      W.Tip(b, key == "ALL" and "All layouts" or set and ("For everyone: " .. set) or RL.CLASSNAME[key], set and RL.SETTIP[key] or key == "ALL" and "Every class on one page. Click one to see it big."
        or key == me and "Made for your class." or "Any class can use them: your own spells go into the arrangement.")
      b:SetScript("OnClick", function() View(this.key) end)
    end
    -- (opened again with nothing new: it is still there, no work at all)
    local seen, seenbook
    local function Look()
      local book, key = pfUI.cdm and pfUI.cdm.book, Stamp()
      if seen == key and seenbook == book then return end
      seen, seenbook = key, book
      View(RL.view)
    end
    RL.Look = Look
    wide:SetScript("OnShow", Look)
    -- the one that is on first, also when it came from another class
    if not RL.view then
      local on = SpecOf(RL.Now())
      RL.view = on and on.from and not on.fv and on.from or me
    end
    if Seen() then Look() else View(RL.view) end

    local _, s = RL.Store()
    W.Card(p, "What it changes", { tip = "Used the next time a layout is arranged." })
    W.Dropdown(p, "Button size", "How big the spell and action buttons are. The pictures above show it.",
      { { key = "small", label = "Small" }, { key = "normal", label = "Normal" }, { key = "large", label = "Large" } }, function() return s.readysize or "normal" end,
      function(v) s.readysize = v ~= "normal" and v or nil if RL.Look then RL.Look() end RL.Resize() end)
    W.Dropdown(p, "Leveling", "Leveling: a big experience bar with numbers, more room for quests, one damage meter, no raid parts. Level 60: both meters, raid grid, raid tools, food and flasks. Automatic goes by your level.",
      { { key = "auto", label = "Automatic" }, { key = "yes", label = "Leveling" }, { key = "no", label = "Level 60" } }, function() return s.readylevel or "auto" end,
      function(v) s.readylevel = v ~= "auto" and v or nil if RL.Look then RL.Look() end RL.Resize() end)
    W.Check(p, "Combat text too", "Every layout has its own: places, sizes, letters, movement and crits made for that spec. Off: combat text stays switched as it is.",
      function() return s.readytext ~= "0" end, function(v) s.readytext = v and "1" or "0" end)
    W.Check(p, "Map, menu and buffs too", "The map in the corner with its icons down the side, the small menu over it, your buffs beside it.",
      function() return s.readymap ~= "0" end, function(v) s.readymap = v and "1" or "0" O:Rebuild("readylayouts") end)
    W.Check(p, "Hide action bars until the mouse is over them", "The main bar stays; the cooldown rows show what is ready.",
      function() return s.readybars == "hover" end, function(v) s.readybars = v and "hover" or "" end)
    if pfUI.screens and pfUI.screens.Box then pfUI.screens.Box(p, true) end
  end
  O.TABFIRST["UI layouts"] = { "readylayouts", "sharedscreens", "layouts" }
  O:AddPage("UI layouts", "readylayouts", "Ready-made layouts", Build)
end)
