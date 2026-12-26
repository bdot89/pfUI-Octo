if UpsiUI_Skip then return end pfUI:RegisterModule("layouts-pvp", "vanilla", function ()
  -- UpsiUI :: ready-made layouts for PvP (26 Dec 2026, user: "add some pvp layout presets using our rules all modules for
  -- our classes ... move all frames use killing blow text whatever we need ... look at wago ... 10 freestyle ones and 2 for
  -- each class spec"). 66 of them on a page of their own: 10 for everyone, and for each spec one for arenas and duels (your
  -- party close by) and one for battlegrounds (raid grid, enemy list, score).
  -- They are RL specs with spec.pvp: RL.Plan hands over to RL.PvpPlan, RL.Write and RL.WriteAround call RL.PvpWrite and
  -- RL.PvpAround at their end, RL.Paint calls RL.PvpPaint. Applying, saving first, going back, macros: all RL's own.
  -- What every one has that the others have not: a big bar for the enemy's cast, the focus as a frame of the block, enemy
  -- players in a list, places for both buffs and debuffs of the target, your killing blows as a line of their own, the
  -- distance for every class, the enemy's swing for those who fight up close, your worn trinkets among the life savers.
  -- Nothing here runs or is even made until the page is opened or such a layout is put on (FP.Lists).
  local RL, L, FV = pfUI.readylayouts, pfUI.layouts, pfUI.foreverlayouts
  if not RL or not L or not RL.kit or not RL.SHAPES then return end
  local FP = { pages = {} }
  pfUI.pvplayouts = FP
  local K = RL.kit
  local floor, max, min, getn = math.floor, math.max, math.min, table.getn
  local ICON = "Interface\\Icons\\"

  -- ---------------------------------------------------------------- the arrangements

  -- Where everything stands, for a screen 1125 high. Each part: "x from, x, y from, y, width, height".
  --   x from: C the middle (left edge), M the middle (its own middle), L / R that edge of the screen, l / r left / right of
  --           the spell rows, c the middle of the rows, b / B left / right of the action bars. Width 0 = as wide as the rows
  --   y from: t the top, b the bottom, r the top of the spell rows, f what the rows stand on
  -- pl you, tg target, kk its cast bar, fo focus, gr your party (gx: beside each other), rd raid grid (ends in columns,
  -- lines), mb enemy list, kl killing blows. lift = room kept under the rows, rx / ry = rows elsewhere, col = rows that
  -- stand up beside your character, tall = your bar and the target's stand up, heal = the raid grid is your party too
  FP.FRAMES = {
    -- arenas, duels, small fights
    triangle = { pl = "M,0,f,6,0,46", lift = 58, tg = "C,-404,t,262,300,56", kk = "M,0,t,190,380,32", fo = "C,104,t,262,300,56", gr = "C,-640,t,400,190,220" },
    halo = { pl = "C,-330,t,440,250,48", tg = "C,80,t,440,250,56", kk = "M,0,t,256,400,32", fo = "C,80,t,316,250,54", gr = "C,-545,t,440,190,220" },
    siren = { kk = "M,0,t,150,560,42", tg = "M,0,t,196,560,50", fo = "C,290,t,150,240,56", pl = "M,0,r,-52,0,46", gr = "C,-500,t,150,190,220" },
    gate = { col = { save = -190, util = 190 }, pl = "l,6,r,0,250,50", tg = "r,6,r,0,250,56", fo = "r,6,r,-120,250,54", kk = "M,0,r,-42,0,34", gr = "l,6,r,-240,190,220" },
    ladder = { pl = "C,-500,t,420,290,56", tg = "C,210,t,420,290,60", kk = "C,210,t,482,290,32", fo = "C,210,t,520,290,56", gr = "C,-500,t,490,190,220" },
    crown = { tg = "M,0,t,96,420,60", kk = "M,0,t,158,420,36", fo = "C,220,t,96,240,56", pl = "l,8,r,0,240,50", gr = "C,-420,t,96,190,220" },
    lance = { pl = "l,0,r,0,250,48", tg = "r,0,r,0,250,48", fo = "r,256,r,0,220,48", kk = "M,0,r,-40,0,34", gr = "l,256,r,-60,190,220" },
    cross = { kk = "M,0,t,206,320,32", tg = "M,0,t,242,320,54", pl = "M,0,t,626,320,48", fo = "C,180,t,440,240,54", gr = "C,-380,t,380,190,220" },
    flank = { rx = -350, ry = 820, pl = "c,0,f,6,0,46", tg = "C,190,t,560,310,58", kk = "C,190,t,620,310,32", fo = "C,190,t,658,310,56", gr = "l,10,r,-20,190,220" },
    visor = { tall = true, pl = "C,-206,t,330,48,270", tg = "C,158,t,330,48,270", kk = "M,0,t,286,412,34", fo = "C,216,t,330,240,56", gr = "C,-410,t,340,190,220" },
    pit = { pl = "C,-314,r,-56,310,50", tg = "C,4,r,-56,310,50", kk = "M,0,r,-144,628,34", fo = "C,320,r,-56,230,54", gr = "C,-516,r,-170,190,220" },
    tower = { tg = "M,0,r,-96,0,58", kk = "M,0,r,-36,0,34", pl = "M,0,f,6,0,48", lift = 58, fo = "r,8,r,-96,230,56", gr = "l,8,r,-96,190,220" },
    wedge = { tg = "M,0,t,650,340,54", kk = "M,0,t,706,340,32", pl = "C,-470,t,706,280,50", fo = "C,190,t,706,280,56", gr = "C,-470,t,460,190,220" },
    anvil = { pl = "b,8,b,150,270,62", fo = "B,8,b,150,270,60", tg = "M,0,r,-104,420,62", kk = "M,0,r,-40,420,36", gr = "C,-480,t,420,190,220" },
    -- the same for healers: your party is the biggest thing on the screen
    chalice = { heal = 1, gx = true, gr = "M,0,t,636,680,60", pl = "l,8,r,0,240,50", tg = "r,8,r,0,240,56", kk = "r,8,r,-36,240,34", fo = "r,8,r,-120,240,56" },
    cradle = { heal = 1, gr = "C,-420,t,400,240,270", pl = "C,-420,t,344,240,50", tg = "C,180,t,400,240,56", kk = "C,180,t,458,240,32", fo = "C,180,t,496,240,56" },
    beacon = { heal = 1, gx = true, gr = "M,0,t,90,760,62", pl = "M,0,r,-52,0,46", tg = "C,190,t,440,270,56", kk = "C,190,t,498,270,32", fo = "C,-460,t,440,270,56" },
    roots = { heal = 1, gx = true, gr = "M,0,f,8,680,60", lift = 74, pl = "C,-304,r,-54,300,48", tg = "C,4,r,-54,300,48", kk = "M,0,r,-158,440,36", fo = "C,310,r,-54,220,54", kl = "M,0,t,276,360,46" },
    embrace = { heal = 1, gr = "C,180,t,380,240,270", tg = "C,-430,t,380,250,56", kk = "C,-430,t,438,250,32", fo = "C,-430,t,476,250,56", pl = "M,0,f,6,0,48", lift = 58 },
    -- battlegrounds and world PvP
    warfront = { pl = "l,8,r,0,240,50", tg = "r,8,r,0,240,56", kk = "r,8,r,-36,240,34", fo = "r,8,r,-126,240,56", rd = "L,10,t,420,250,240,5,8", mb = "R,10,t,470,240,230" },
    commander = { rd = "L,14,t,16,400,150,8,5", mb = "L,14,t,180,240,230", pl = "C,-304,r,-52,300,48", tg = "C,4,r,-52,300,48", kk = "M,0,r,-140,440,36", fo = "C,310,r,-52,230,54" },
    frontline = { tg = "M,0,t,116,460,60", kk = "M,0,t,178,460,38", fo = "C,240,t,116,250,56", mb = "C,-490,t,116,240,230", pl = "M,0,f,6,0,48", lift = 58, rd = "L,6,t,790,352,170,8,5" },
    rampart = { rd = "b,10,b,190,368,170,8,5", mb = "B,10,b,190,240,180", tg = "M,0,r,-102,0,58", kk = "M,0,r,-42,0,36", pl = "l,8,r,-20,240,50", fo = "r,8,r,-20,240,56" },
    scouttower = { pl = "L,14,t,18,290,60", tg = "L,312,t,18,290,60", fo = "L,610,t,18,240,56", kk = "M,0,t,236,440,40", mb = "L,14,t,110,240,230", rd = "L,6,t,790,352,170,8,5" },
    horizon = { rd = "L,8,b,180,380,168,10,4", mb = "R,8,b,250,240,230", pl = "l,8,r,0,250,50", tg = "r,8,r,0,250,56", kk = "M,0,r,-42,0,36", fo = "r,8,r,-120,250,56" },
    arrow = { pl = "M,0,f,6,0,48", lift = 58, tg = "M,0,r,-98,0,58", kk = "M,0,r,-38,0,34", fo = "r,8,r,-98,240,56", rd = "R,10,t,400,240,240,5,8", mb = "L,10,t,400,240,230" },
    skirmish = { rx = -330, ry = 820, pl = "c,0,f,6,0,46", tg = "C,190,t,400,290,58", kk = "C,190,t,460,290,34", fo = "C,190,t,500,290,56", mb = "C,190,t,600,240,190", rd = "L,10,t,400,192,260,4,10" },
    banner = { pl = "C,-500,t,300,290,56", tg = "C,210,t,300,290,56", kk = "C,210,t,358,290,34", fo = "C,210,t,398,290,56", mb = "C,210,t,500,240,190", rd = "C,-500,t,370,250,224,5,8" },
    garrison = { pl = "L,8,t,836,300,62", tg = "R,8,t,836,300,62", kk = "M,0,r,-44,0,38", fo = "R,316,t,836,240,56", rd = "L,8,t,650,352,170,8,5", mb = "R,8,t,550,240,230" },
    convoy = { pl = "C,-304,t,660,300,52", tg = "C,4,t,660,300,52", kk = "M,0,t,270,480,40", fo = "C,310,t,660,230,54", rd = "C,-480,t,370,192,260,4,10", mb = "C,240,t,370,240,230" },
    stampede = { rx = 340, ry = 820, pl = "c,0,f,6,0,46", tg = "C,-480,t,420,290,58", kk = "C,-480,t,480,290,34", fo = "C,-480,t,520,290,56", mb = "C,-480,t,630,240,190", rd = "R,10,t,400,192,260,4,10" },
    trident = { kk = "M,0,t,164,380,36", tg = "M,0,t,228,380,58", pl = "C,-470,t,560,270,52", fo = "C,200,t,560,270,56", mb = "C,200,t,650,240,190", rd = "C,-470,t,622,230,208,5,8", kl = "M,0,t,640,360,46" },
    -- the same for healers: the raid grid is in the middle and shows your party too
    siege = { heal = 1, rd = "M,0,f,8,496,140,8,5", lift = 154, pl = "l,8,r,0,240,50", tg = "r,8,r,0,240,56", kk = "r,8,r,-36,240,34", fo = "r,8,r,-126,240,56", mb = "R,10,t,470,240,230" },
    chapel = { heal = 1, rd = "C,-480,t,350,300,272,5,8", pl = "C,-480,t,294,300,50", tg = "C,180,t,350,280,56", kk = "C,180,t,408,280,34", fo = "C,180,t,448,280,56", mb = "C,180,t,550,240,190" },
    lighthouse = { heal = 1, rd = "r,10,r,-140,290,256,5,8", pl = "M,0,f,6,0,48", lift = 58, tg = "l,10,r,-60,260,56", kk = "l,10,r,-2,260,34", fo = "l,10,r,38,260,56", mb = "L,10,t,400,240,230" },
    shrine = { heal = 1, rd = "M,0,t,628,580,112,10,4", pl = "M,0,f,6,0,48", lift = 58, tg = "C,300,t,650,260,56", kk = "C,300,t,708,260,34", fo = "C,300,t,748,260,56", mb = "L,10,t,400,240,230" },
    sanctum = { heal = 1, rd = "M,0,t,64,600,120,10,4", pl = "M,0,r,-52,0,46", tg = "C,190,t,420,280,56", kk = "C,190,t,478,280,34", fo = "C,-470,t,420,280,56", mb = "C,-470,t,500,240,230" },
    -- the freestyle ones: each has an arrangement no spec uses
    arenalord = { col = { main = -176, util = 176 }, pl = "C,-304,t,650,300,54", tg = "C,4,t,650,300,54", kk = "M,0,t,262,440,38", fo = "C,310,t,650,240,56", gr = "C,-470,t,400,190,220" },
    killfeed = { fo = "C,-460,t,330,280,56", tg = "C,-460,t,440,280,56", kk = "C,-460,t,498,280,34", pl = "C,-460,t,566,280,50", gr = "C,-670,t,330,190,220", kl = "C,190,t,330,420,60", big = true },
    skybox = { pl = "C,-536,t,70,350,58", tg = "C,-175,t,70,350,58", fo = "C,186,t,70,350,58", kk = "M,0,t,190,560,42", gr = "C,-740,t,70,190,220" },
    ironring = { pl = "b,6,b,84,290,76", tg = "B,6,b,84,290,76", kk = "M,0,r,-44,0,38", fo = "B,6,b,216,290,56", gr = "b,6,b,330,190,220" },
    flagrun = { pl = "C,-470,t,60,330,58", tg = "C,140,t,60,330,58", kk = "C,140,t,174,330,36", fo = "C,140,t,214,330,56", rd = "C,-470,t,130,250,224,5,8", mb = "C,140,t,310,240,190" },
    faceoff = { pl = "C,-480,t,520,340,72", tg = "C,140,t,520,340,72", kk = "C,140,t,594,340,40", fo = "C,140,t,396,340,56", gr = "C,-480,t,280,190,220" },
    warroom = { rd = "M,0,t,64,480,112,10,4", pl = "M,0,t,626,300,48", tg = "C,200,t,300,300,58", kk = "C,200,t,360,300,36", fo = "C,-500,t,300,300,58", mb = "C,-500,t,400,240,230" },
    ambush = { rx = -380, ry = 860, pl = "c,0,r,-54,0,48", tg = "c,0,r,-154,0,58", kk = "c,0,r,-94,0,36", fo = "c,0,r,-270,0,56", gr = "l,10,r,-160,190,220" },
    stronghold = { pl = "b,8,b,172,280,64", tg = "B,8,b,172,280,64", kk = "M,0,r,-44,0,38", fo = "B,8,b,96,280,56", rd = "L,8,t,780,352,170,8,5", mb = "R,8,t,560,240,230" },
    pure = { pl = "M,0,t,616,260,30", tg = "M,0,t,246,260,32", kk = "M,0,t,214,260,28", fo = "C,170,t,246,190,44", gr = "C,-320,t,400,150,170" },
  }
  -- The corners: { corner, x, y } from that corner. The map with its buttons, chat, meters, quests, your buffs
  FP.CORNERS = {
    A = { map = "TR,26,54", quests = "TR,26,262", buffs = "TR,242,14", chat = "BL,0,0", meter = "BR,0,0", party = "TL,20,190" },
    B = { map = "BR,26,24", quests = "TR,26,170", buffs = "TR,16,14", chat = "BL,0,0", meter = "BR,256,0", party = "TL,20,190" },
    C = { map = "TL,26,54", quests = "TL,26,262", buffs = "TR,16,14", chat = "BL,0,0", meter = "BR,0,0", party = "TR,20,190" },
    D = { map = "BL,26,24", quests = "TR,26,170", buffs = "TR,16,14", chat = "BR,0,0", meter = "TL,0,0", party = "TL,20,340" },
    E = { map = "TC,0,54", quests = "TR,26,170", buffs = "TR,16,14", chat = "BL,0,0", meter = "BR,0,0", party = "TL,20,190" },
    F = { map = "BR,26,24", quests = "TR,26,170", buffs = "TR,16,14", chat = "TL,0,0", meter = "BL,0,0", party = "TL,20,220" },
    G = { map = "TR,26,54", quests = "TR,26,262", buffs = "TL,16,14", chat = "BR,0,0", meter = "BL,0,0", party = "TL,20,190" },
    H = { map = "BL,26,24", quests = "TR,26,170", buffs = "TR,16,14", chat = "TL,0,0", meter = "BR,0,0", party = "TL,20,220" },
    I = { map = "TL,26,54", quests = "TL,26,262", buffs = "TL,242,14", chat = "BL,0,0", meter = "BR,0,0", party = "TR,20,190" },
  }
  -- the order of the rows in the block; own = your class's timers and points
  local ROWS = {
    "own,main,power,util,save,cast,gcd", "main,own,power,util,save,cast,gcd", "cast,gcd,own,main,power,util,save", "save,own,main,power,util,cast,gcd",
    "own,power,main,util,save,cast,gcd", "util,main,own,power,save,cast,gcd", "power,own,main,save,util,cast,gcd",
  }

  -- name | icon | arrangement (< = the other way round) | corners | width | rows | bars | what it is
  local FREE = {
    "Arena Lord|INV_Sword_48|arenalord|A|320|4|stack|Attacks left of you, control right of you, both fighters under your feet. Eyes never leave the middle.",
    "Kill Feed|Ability_Rogue_Eviscerate|killfeed|B|340|1|wide|Everything in one slope at your left; the right half belongs to your killing blows.",
    "Skybox|INV_Misc_Spyglass_03|skybox|F|380|5|low|You, target and focus along the sky, their cast bar across all three.",
    "Iron Ring|INV_Shield_05|ironring|A|400|2|strip|Big frames hold both ends of one long bar, the enemy's cast over the middle.",
    "Flag Runner|INV_BannerPVP_01|flagrun|E|300|7|low|The map in the middle of the top edge, team left of it, enemies right. The road stays clear.",
    "Face Off|Ability_DualWield|faceoff|C|330|6|stack|Two huge frames at your character's shoulders, like the start of a boxing match.",
    "War Room|INV_Misc_Map_01|warroom|H|360|1|wide|The whole raid on top, target and enemies on the wings, you in the centre.",
    "Cornered|Ability_Ambush|ambush|G|300|3|stack|One solid block at your left. Whoever comes out of stealth has nowhere to hide.",
    "Stronghold|INV_Misc_Key_03|stronghold|A|340|5|block|A keypad of buttons with a frame at each side, team and enemies above the corners.",
    "Pure Skill|Spell_Nature_WispSplode|pure|B|260|2|low|Thin lines around your character and nothing else. The other bars wait for the mouse.",
  }
  -- spec | its spells on the rows: main | helpful | life savers | debuffs it follows; then arena and battleground
  local SPECS = {
    WARRIOR = {
      { "arms", "Mortal Strike,Overpower,Whirlwind,Sweeping Strikes,Death Wish", "Charge,Intercept,Pummel,Shield Bash,Disarm,Intimidating Shout,Bloodrage", "Berserker Rage,Retaliation,Shield Wall,Recklessness", nil,
        "Executioner|INV_Axe_09|lance|A|340|1|stack|One line from you to your target to your focus, their cast bar right on top of it.",
        "Warbanner|INV_BannerPVP_02|warfront|A|340|2|wide|Your raid at the left edge, the enemy list at the right, both frames beside your strikes." },
      { "fury", "Bloodthirst,Whirlwind,Overpower,Death Wish", "Charge,Intercept,Pummel,Shield Bash,Disarm,Intimidating Shout,Bloodrage", "Berserker Rage,Recklessness,Retaliation,Shield Wall", nil,
        "Bloodbath|Spell_Shadow_BloodBoil|wedge|B|320|5|low|Your target right at your feet, you and your focus as wings below it.",
        "Breakthrough|Ability_Warrior_Charge|arrow|A|320|1|stack|Target, spells and you in one spear through the middle, team right, enemies left." },
      { "prot", "Shield Slam,Revenge,Shield Block,Concussion Blow,Thunder Clap", "Charge,Intercept,Shield Bash,Disarm,Intimidating Shout,Taunt,Bloodrage", "Shield Wall,Last Stand,Berserker Rage,Retaliation", nil,
        "Last Bastion|INV_Shield_04|cross|C|350|4|stack|Target over your head, you under your feet, party at your left hand, focus at your right.",
        "Banner Guard|INV_Shield_06|rampart|B|350|4|stack|Raid grid and enemy list stand beside the action bars like two towers." },
    },
    PALADIN = {
      { "holy", "Holy Shock,Divine Favor,Blessing of Protection,Blessing of Freedom,Blessing of Sacrifice", "Hammer of Justice,Judgement,Consecration", "Divine Shield,Divine Protection,Lay on Hands", nil,
        "Sanctuary|Spell_Holy_HolyProtection|chalice|A|360|4|stack|Your party side by side right under your character, heals just below.",
        "Field Chaplain|Spell_Holy_PrayerOfHealing02|siege|A|360|3|low|The whole raid under your spells, the enemy's cast bar and focus at the right." },
      { "prot", "Holy Shield,Judgement,Holy Strike,Consecration,Hammer of Justice", "Blessing of Freedom,Blessing of Protection,Blessing of Sacrifice,Hammer of Wrath", "Divine Shield,Divine Protection,Lay on Hands,Bulwark of the Righteous", nil,
        "Golden Wall|Spell_Holy_DevotionAura|gate|E|330|2|wide|Life savers stand left of you, blessings right of you, strikes in the middle.",
        "Oathkeeper|Spell_Holy_SealOfMight|garrison|A|360|4|stack|Frames down in both corners, raid and enemies over them, the middle wide open." },
      { "ret", "Judgement,Crusader Strike,Holy Strike,Hammer of Wrath,Consecration", "Hammer of Justice,Repentance,Blessing of Freedom,Blessing of Protection,Blessing of Sacrifice", "Divine Shield,Divine Protection,Lay on Hands", nil,
        "Verdict|Spell_Holy_SealOfWrath|siren|A|330|5|stack|A cast bar you cannot miss across the top. Your hammer answers it.",
        "Holy Crusade|Spell_Holy_Crusade|frontline|D|330|1|low|The target high above the battle, enemies left of it, focus right of it." },
    },
    HUNTER = {
      { "bm", "Bestial Wrath,Intimidation,Kill Command,Multi-Shot,Arcane Shot,Rapid Fire", "Concussive Shot,Scatter Shot,Freezing Trap,Frost Trap,Flare", "Feign Death,Deterrence,Disengage", nil,
        "Alpha Pack|Ability_Hunter_BeastTaming|ladder|A|330|1|stack|You and your pet left, the prey right with its cast and your focus right under it.",
        "Big Game|Ability_Hunter_BeastCall|banner|E|340|2|wide|Two columns at eye height: your side and theirs, each with its people below." },
      { "mm", "Aimed Shot,Multi-Shot,Arcane Shot,Steady Shot,Rapid Fire", "Scatter Shot,Concussive Shot,Freezing Trap,Frost Trap,Flare", "Feign Death,Deterrence,Disengage", nil,
        "Dead Eye|Ability_Marksmanship|crown|B|340|3|low|Target, focus and party in one line up in your scope, distance beside them.",
        "Long Shot|INV_Weapon_Rifle_06|scouttower|A|340|5|stack|Everything you watch in the top left corner, the cast bar over your head." },
      { "surv", "Raptor Strike,Mongoose Bite,Counterattack,Wyvern Sting,Lacerate,Multi-Shot", "Freezing Trap,Frost Trap,Explosive Trap,Immolation Trap,Scatter Shot,Concussive Shot", "Feign Death,Deterrence,Disengage,Rapid Fire", nil,
        "Snare|Spell_Frost_ChainsOfIce|pit|C|340|6|stack|Traps first. Both fighters and your focus in one line on top of them.",
        "Trapline|Ability_Ensnare|skirmish|B|320|6|low|Your side low at the left, everything hostile in one column at the right." },
    },
    ROGUE = {
      { "assa", "Cold Blood,Kidney Shot,Kick,Gouge", "Vanish,Blind,Distract,Stealth", "Evasion,Sprint,Preparation", nil,
        "Venom|Ability_Poisons|tower|A|290|2|stack|A narrow tower: target, its cast, combo points, energy, you.",
        "Contract|INV_Misc_Note_01|convoy|E|300|5|low|Team and targets left and right of your head, both frames at your feet." },
      { "combat", "Blade Flurry,Adrenaline Rush,Riposte,Kick,Gouge,Kidney Shot", "Vanish,Blind,Distract,Stealth", "Evasion,Sprint", nil,
        "Blade Storm|Ability_Rogue_SliceDice|halo|A|320|1|stack|You, target and focus in a ring around your character, the cast bar over your head.",
        "Cutthroat|INV_Weapon_ShortBlade_05|horizon|H|320|2|stack|All frames rest on the bottom edge; above them only the battlefield." },
      { "sub", "Premeditation,Ghostly Strike,Hemorrhage,Kidney Shot,Kick,Gouge", "Vanish,Blind,Preparation,Stealth,Distract", "Evasion,Sprint,Cold Blood", nil,
        "Shadow Dance|Ability_Stealth|flank|B|300|1|low|You strike from the left: your block low at one side, the victim at the other.",
        "Flag Thief|Ability_Rogue_Sprint|trident|A|300|5|stack|Target on top, you left, focus right. The way to the flag room is free." },
    },
    PRIEST = {
      { "disc", "Power Word: Shield,Penance,Power Infusion,Inner Focus,Pain Suppression", "Psychic Scream,Mana Burn,Fear Ward,Devouring Plague", "Desperate Prayer,Fade,Elune's Grace", nil,
        "Aegis|Spell_Holy_PowerWordShield|cradle|A|330|1|stack|Your party as big bars at your left shoulder, both enemies at your right.",
        "Battle Medic|INV_Misc_Bandage_12|chapel|E|330|3|low|The raid close at your left, the enemies and their casts at your right." },
      { "holy", "Power Word: Shield,Holy Nova,Inner Focus,Lightwell,Holy Fire", "Psychic Scream,Fear Ward,Mana Burn", "Desperate Prayer,Fade,Elune's Grace", nil,
        "Guardian Light|Spell_Holy_GreaterHeal|beacon|C|360|3|low|Your party across the top, target right, focus left, heals low in the middle.",
        "Mass Blessing|Spell_Holy_PrayerofSpirit|shrine|B|360|2|stack|Forty bars between your feet and your heals: the shortest way for the mouse." },
      { "shadow", "Mind Blast,Silence,Vampiric Embrace,Devouring Plague,Inner Focus", "Psychic Scream,Mana Burn,Fear Ward", "Power Word: Shield,Desperate Prayer,Fade", "Shadow Word: Pain,Vampiric Embrace",
        "Mind Break|Spell_Shadow_MindRot|triangle|A|340|1|stack|Target top left, focus top right, their cast bar between: silence on sight.",
        "Dark Tide|Spell_Shadow_ShadowWordPain|commander|A|340|6|wide|Raid and enemies up in one corner, a wide cast bar over both fighters." },
    },
    SHAMAN = {
      { "ele", "Earth Shock,Flame Shock,Frost Shock,Chain Lightning,Elemental Mastery", "Grounding Totem,Earthbind Totem,Stoneclaw Totem,Fire Nova Totem", "Nature's Swiftness,Reincarnation", nil,
        "Thunderhead|Spell_Nature_CallStorm|anvil|A|340|1|stack|The target rests on your spells, its cast bar one inch over your shocks.",
        "Lightning Field|Spell_Nature_ChainLightning|stampede|F|330|2|low|Your block low at the right, all enemies in one column at the left." },
      { "enh", "Stormstrike,Lightning Strike,Earth Shock,Flame Shock,Frost Shock,Bloodlust", "Grounding Totem,Earthbind Totem,Stoneclaw Totem,Fire Nova Totem", "Nature's Swiftness,Reincarnation", nil,
        "Stormfist|Spell_Nature_LightningShield|visor|B|320|5|stack|Two upright life bars frame your character and drain from the top.",
        "Wolf Rider|Spell_Nature_SpiritWolf|<rampart|A|340|1|low|Enemy list left of the bars, raid right of them, the target standing on your totems." },
      { "resto", "Nature's Swiftness,Riptide,Earth Shield,Mana Tide Totem,Earth Shock", "Grounding Totem,Earthbind Totem,Stoneclaw Totem,Frost Shock", "Reincarnation", nil,
        "Spirit Well|Spell_Nature_HealingWaveGreater|roots|A|350|2|stack|Your party side by side right on the action bars, spells and totems over it.",
        "Tidebringer|Spell_Frost_SummonWaterElemental|lighthouse|B|330|1|low|The raid at the right of your totems, enemies at the left of them." },
    },
    MAGE = {
      { "arcane", "Arcane Power,Presence of Mind,Arcane Surge,Arcane Rupture,Fire Blast,Cone of Cold", "Counterspell,Frost Nova,Blink,Cold Snap,Evocation", "Ice Block,Ice Barrier,Mana Shield,Fire Ward,Frost Ward", nil,
        "Spellbreaker|Spell_Frost_IceShock|<siren|C|360|6|low|Counterspell first: their cast bar is the biggest thing on the screen.",
        "Ley Line|Spell_Arcane_StarFire|<warfront|C|360|5|stack|Enemy list at the left edge, raid at the right, target left of your spells." },
      { "fire", "Combustion,Fire Blast,Blast Wave,Presence of Mind,Cone of Cold", "Counterspell,Frost Nova,Blink,Evocation", "Ice Block,Mana Shield,Fire Ward,Frost Ward", nil,
        "Pyromancer|Spell_Fire_Fireball02|<wedge|A|340|2|stack|The one who burns is right in front of you, your focus at your left hand.",
        "Firestorm|Spell_Fire_SelfDestruct|<banner|A|340|1|low|Those who burn in a column at your left, your own people at your right." },
      { "frost", "Frost Nova,Cone of Cold,Fire Blast,Icicles,Cold Snap", "Counterspell,Blink,Presence of Mind,Evocation", "Ice Barrier,Ice Block,Mana Shield,Fire Ward,Frost Ward", nil,
        "Shatter|Spell_Frost_FrostNova|<triangle|C|340|4|low|Focus left, target right, you at the bottom: room to kite in every direction.",
        "White Out|Spell_Frost_IceStorm|<convoy|A|340|6|stack|Enemies left of your head, team right of it, the cast bar right in the middle." },
    },
    WARLOCK = {
      { "affli", "Dark Harvest,Amplify Curse,Shadowburn,Soul Fire", "Death Coil,Howl of Terror,Curse of Doom", "Shadow Ward,Fel Domination,Demonic Sacrifice", "Corruption,Curse of Agony,Siphon Life,Immolate",
        "Soul Rot|Spell_Shadow_AbominationExplosion|<pit|A|340|1|stack|Target left, you right, every curse in the row just below them.",
        "Plaguebearer|Spell_Shadow_CallofBone|<commander|I|340|5|low|Enemies and raid in the top right corner, your DoTs down in the middle." },
      { "demo", "Soul Fire,Shadowburn,Curse of Doom", "Death Coil,Howl of Terror,Fel Domination", "Shadow Ward,Demonic Sacrifice", "Corruption,Immolate",
        "Pact of Blood|Spell_Shadow_DemonicPact|<gate|A|330|5|low|Fears stand left of you, savers right of you, your demon beside your own frame.",
        "Legion Gate|Spell_Shadow_SummonFelGuard|<garrison|C|360|2|stack|The enemy in the left corner, you and your demon in the right one." },
      { "destro", "Conflagrate,Shadowburn,Shadowfury,Soul Fire", "Death Coil,Howl of Terror,Curse of Doom", "Shadow Ward,Fel Domination,Demonic Sacrifice", "Immolate",
        "Cataclysm|Spell_Fire_Volcano|<lance|F|340|6|stack|Focus, target, spells, you: one line that is read from left to right.",
        "Hellfire|Spell_Fire_Incinerate|<frontline|C|340|2|stack|The target high on top, focus at its left, everyone else you may burn at its right." },
    },
    DRUID = {
      { "balance", "Starfall,Force of Nature,Hurricane", "Nature's Grasp,Feral Charge,Bash,Faerie Fire (Feral)", "Barkskin,Innervate,Nature's Swiftness,Tranquility", "Moonfire,Insect Swarm",
        "Eclipse|Spell_Nature_StarFall|<halo|B|330|3|low|The enemies on the dark side, you and your party on the bright one.",
        "Falling Star|Spell_Holy_ElunesGrace|<arrow|C|330|5|low|The target on top of your spells, enemy list right, team left." },
      { "cat", "Tiger's Fury,Faerie Fire (Feral),Feral Charge,Prowl,Dash,Bash", "Nature's Grasp,Innervate", "Barkskin,Frenzied Regeneration,Survival Instincts", "Rake,Rip",
        "Pounce|Ability_Druid_SupriseAttack|<ladder|C|310|2|stack|The prey at your left with its cast and your focus right under it.",
        "Swift Paws|Ability_Druid_Dash|<trident|C|300|1|low|Focus left, you right, the target in front: made for the run with the flag." },
      { "bear", "Bash,Feral Charge,Enrage,Faerie Fire (Feral),Savage Bite,Growl", "Nature's Grasp,Dash,Innervate", "Frenzied Regeneration,Barkskin,Survival Instincts,Berserk", nil,
        "Ironfur|Ability_Racial_BearForm|<cross|A|340|7|low|Target over your head, focus at your left paw, party at your right one.",
        "Den Mother|Ability_Druid_Maul|<scouttower|I|340|4|stack|Everything you watch in the top right corner, the cast bar over your head." },
      { "resto", "Swiftmend,Nature's Swiftness,Innervate,Tranquility", "Nature's Grasp,Feral Charge,Bash,Dash", "Barkskin", nil,
        "Wild Bloom|Spell_Nature_HealingTouch|embrace|C|320|2|stack|Your party as big bars at your right shoulder, both enemies at your left.",
        "Grove Keeper|Spell_Nature_ResistNature|sanctum|B|340|7|low|The raid as a roof over the battlefield, target right, focus left." },
    },
  }
  -- the timers and points a spec has a row for
  local OWN = { WARRIOR = "swing", PALADINprot = "swing", PALADINret = "swing", HUNTER = "shot", HUNTERmm = "aim,shot", HUNTERsurv = "shot,swing", ROGUE = "combo", PRIESTshadow = "dots",
    SHAMAN = "totems", SHAMANenh = "totems,swing", WARLOCK = "dots", DRUIDbalance = "dots", DRUIDcat = "combo,dots", DRUIDbear = "swing" }
  -- your race's own, at the end of the life savers
  local RACE = { Orc = "Blood Fury", Troll = "Berserking", Scourge = "Will of the Forsaken", Tauren = "War Stomp", Dwarf = "Stoneform", Gnome = "Escape Artist",
    NightElf = "Shadowmeld", Human = "Perception" }

  -- Combat text and the killing blow line: no two layouts have the same. Healers and the others have their own places.
  local TINT = { WARRIOR = "1,.5,.15", PALADIN = "1,.6,.8", HUNTER = ".7,1,.35", ROGUE = "1,.95,.3", PRIEST = ".9,.95,1", SHAMAN = ".35,.7,1", MAGE = ".5,.9,1", WARLOCK = ".75,.5,1",
    DRUID = "1,.6,.2" }
  local WAYS = { "vertical", "float", "rocket", "zigzag", "sway", "wave" }
  local SIDES = { "sides", "burst", "wide", "swap", "right", "low" }
  local ENTER = { "stamp", "punch", "zoom", "elastic", "shake", "pow", "flash", "heartbeat", "blizzard", "sticky", "jiggle" }
  local FONTS = { "BigNoodleTitling", "FiraSansCondensed-SemiBold", "SquadaOne", "ShareBold", "Expressway", "Roboto", "Myriad-Pro", "PT-Sans-Narrow-Bold" }
  local FEEL = { "snappy", "smooth", "steady" }
  local KILLS = { "M,0,t,612,360,46", "M,0,t,276,360,46", "C,70,t,520,300,46", "C,-370,t,520,300,46" }
  local KILLCOL = { "1,.2,.15", "1,.75,.15", "1,.45,.1", ".95,.25,.6", "1,.9,.4" }
  local function At(list, i) return list[math.mod(i - 1, getn(list)) + 1] end
  local function Text(i, class, heal)
    return (heal and "healer" or At(SIDES, i)) .. ";vertical," .. (15 + math.mod(i, 3)) .. ",down;" .. At(WAYS, i + floor(i / 6)) .. "," .. (19 + math.mod(i, 6)) .. ",up;vertical,"
      .. (15 + math.mod(i, 2)) .. ",up;" .. At(ENTER, i) .. ";" .. (1.35 + math.mod(i, 7) * .05) .. ";" .. At(FEEL, i) .. ";" .. At(FONTS, i) .. ";" .. (TINT[class] or At(KILLCOL, i + 2))
      .. ";" .. (math.mod(i, 2) == 0 and "plate" or "out") .. ";" .. (.9 + math.mod(i, 5) * .05) .. ";" .. (math.mod(i, 3) == 0 and "1" or "")
  end

  -- ---------------------------------------------------------------- the 66 of them, made when first asked for

  FP.CLASSES = RL.ORDER
  local lists, base
  function FP.Lists()
    if lists then return lists end
    lists, base = {}, {}
    local count = 0
    local function Make(line, set, class, of, war)
      count = count + 1
      local f = {}
      for part in string.gfind(line .. "|", "([^|]*)|") do table.insert(f, part) end
      local flip = string.sub(f[3], 1, 1) == "<"
      local shape = flip and string.sub(f[3], 2) or f[3]
      local frames = FP.FRAMES[shape]
      -- (the key names its set: RL.SpecOf finds it again by that)
      local key = string.lower(string.gsub(f[1], "[^%a]", ""))
      local sp = { pvp = true, key = set .. "." .. key, set = set, class = class or set, cls = class, of = of, war = war or frames.rd and "bg" or "arena", name = f[1], icon = f[2],
        shape = shape, flip = flip or nil, at = f[4], w = tonumber(f[5]), rows = ROWS[tonumber(f[6])], bars = f[7], about = f[8],
        hover = shape == "pure" or nil, scene = frames.rd and "WarsongGulch" or "PVPBattleground" }
      sp.text = Text(count, class, frames.heal)
      sp.kill = (frames.kl or At(KILLS, count)) .. ";" .. At(ENTER, count + 3) .. ";" .. (frames.big and 44 or 28 + math.mod(count, 4) * 2) .. ";" .. At(KILLCOL, count)
      if frames.col then
        for kind in pairs(frames.col) do sp.rows = string.gsub(sp.rows, kind .. ",", "") end
      end
      table.insert(lists[set], sp)
    end
    lists.PVP = {}
    for _, line in ipairs(FREE) do Make(line, "PVP") end
    for _, class in ipairs(RL.ORDER) do
      local set = "PVP" .. class
      lists[set] = {}
      for _, s in ipairs(SPECS[class]) do
        Make(s[6], set, class, s[1], "arena")
        Make(s[7], set, class, s[1], "bg")
        base[class .. s[1]] = s
      end
    end
    return lists
  end
  function FP.ListOf(which)
    if type(which) == "string" and string.sub(which, 1, 3) == "PVP" then return FP.Lists()[which] end
  end
  -- the ready-made spec a PvP spec belongs to (its role, its tree)
  function FP.Base(class, key)
    for _, sp in ipairs(RL.SPECS[class or ""] or {}) do if sp.key == key then return sp end end
  end

  -- trinkets you wear that can be used, by name (the game says "has a cooldown" for those only)
  function FP.Trinkets()
    local out = {}
    for slot = 13, 14 do
      local link = GetInventoryItemLink and GetInventoryItemLink("player", slot)
      local _, _, name = string.find(link or "", "%[(.-)%]")
      local _, _, on = GetInventoryItemCooldown("player", slot)
      if name and (tonumber(on) == 1 or string.find(name, "^Insignia of")) and not string.find(name, ",", 1, true) then
        table.insert(out, { name, GetInventoryItemTexture("player", slot) })
      end
    end
    return out
  end

  -- One of them for you: the spells of your own spec, always. A layout made for another class or spec keeps its places.
  local made = {}
  function RL.PvpForMe(sp)
    if not sp or sp.like then return sp end
    FP.Lists()
    local mine, class = RL.Mine()
    if not mine[1] then return sp end
    local own = sp.cls == class and FP.Base(class, sp.of)
    local like = own or RL.MySpec() or mine[1]
    -- (one made for a healer: your spec that heals, if there is one)
    if not own and FP.FRAMES[sp.shape].heal and RL.Role(like) ~= "heal" then
      for _, one in ipairs(mine) do if RL.Role(one) == "heal" then like = one break end end
    end
    local worn = FP.Trinkets()
    local tag = class .. like.key
    for _, t in ipairs(worn) do tag = tag .. "," .. t[1] end
    local d = made[sp.key]
    if d and d.tag == tag then return d end
    d = {}
    for k, v in pairs(sp) do d[k] = v end
    d.class, d.like, d.tag = class, like, tag
    d.from = sp.cls and sp.cls ~= class and sp.cls or nil
    local s = base[class .. like.key]
    d.main, d.util, d.save, d.track = s[2], s[3], s[4], s[5]
    local _, race = UnitRace("player")
    if RACE[race or ""] then d.save = d.save .. "," .. RACE[race] end
    d.items = {}
    for _, t in ipairs(worn) do d.save = d.save .. "," .. t[1] d.items[t[1]] = t[2] or true end
    local rows = OWN[class .. like.key] or OWN[class] or ""
    d.rows = string.gsub(sp.rows, "own,", rows ~= "" and rows .. "," or "")
    made[sp.key] = d
    return d
  end

  -- ---------------------------------------------------------------- the plan

  RL.HIGH.gcd = 6
  local FLIP = { L = "R", R = "L", l = "r", r = "l", b = "B", B = "b", C = "C", M = "M", c = "c" }
  local FLIPAT = { TL = "TR", TR = "TL", BL = "BR", BR = "BL" }
  local function Cut(str)
    local out = {}
    for v in string.gfind(str or "", "[^,]+") do table.insert(out, tonumber(v) or v) end
    return out
  end
  FP.Cut = Cut
  local STACKS = { stack = true, wide = true, low = true, line = true }

  function RL.PvpPlan(g, out, all, bare)
    local spec, W, H = g.spec, g.W, g.H
    local fr, at = FP.FRAMES[spec.shape], FP.CORNERS[spec.at]
    local role = RL.Role(spec)
    local close = role == "melee" or role == "tank"
    local bg = fr.rd and true or false
    out.pvp = true
    if spec.items then
      local known = g.known
      if known then g.known = function(n) return spec.items[n] and true or known(n) end end
    end
    local function P(v) return floor(v * g.k + .5) end
    local function Open(x1, y1, x2, y2)
      if x1 < 0 or y1 < 0 or x2 > W or y2 > H then return false end
      for i = 1, getn(out) do
        local b = out[i]
        if x1 < b.x2 and b.x1 < x2 and y1 < b.y2 and b.y1 < y2 then return false end
      end
      return true
    end
    -- the pieces { id, x1, y1, x2, y2, more } at their place, or at the nearest where all of them fit; never on your character
    local h1, h2, h3, h4 = g.cx - P(58), g.cx + P(58), P(330), P(600)
    local step = max(4, P(16))
    local function Fit(list, far, over)
      local function Try(dx, dy)
        for _, b in ipairs(list) do
          local x1, y1, x2, y2 = b[2] + dx, b[3] + dy, b[4] + dx, b[5] + dy
          if not over and x1 < h2 and h1 < x2 and y1 < h4 and h3 < y2 then return end
          if not Open(x1, y1, x2, y2) then return end
        end
        for _, b in ipairs(list) do g.add(b[1], b[2] + dx, b[3] + dy, b[4] + dx, b[5] + dy, b[6]) end
        return true
      end
      if Try(0, 0) then return true end
      for r = 1, far or 45 do
        local d = r * step
        for i = 0, r do
          local o = i * step
          if Try(o, d) or Try(o, -d) or Try(-o, d) or Try(-o, -d) or Try(d, o) or Try(-d, o) or Try(d, -o) or Try(-d, -o) then return true end
        end
      end
    end
    -- a place from a corner of the screen, smaller when there is no room
    local function Corner(a, w, h)
      local v, s = string.sub(a[1], 1, 1), string.sub(a[1], 2, 2)
      return s == "L" and g.edge + P(a[2]) or s == "R" and W - g.edge - P(a[2]) - w or g.cx + P(a[2]) - floor(w / 2), v == "T" and P(a[3]) or H - P(a[3]) - h
    end
    local function Stand(id, a, w, h, more, scales)
      local last
      for _, k in ipairs(scales or { 1 }) do
        local ww, hh = floor(P(w) * k + .5), floor(P(h) * (k + 1) / 2 + .5)
        local x, y = Corner(a, ww, hh)
        if Open(x, y, x + ww, y + hh) then g.add(id, x, y, x + ww, y + hh, more) return true end
        last = { id, x, y, x + ww, y + hh, more }
      end
      return Fit({ last })
    end
    local function Near(id, x, y, w, h, more, far) return Fit({ { id, g.cx + P(x), P(y), g.cx + P(x) + P(w), P(y) + P(h), more } }, far) end

    -- the buttons, your macros on top of them
    local top = STACKS[spec.bars] and K.Bars(g, spec.bars) or FV and FV.BARS and FV.BARS[spec.bars] and FV.BARS[spec.bars](g) or K.Bars(g, "stack")
    local foot = K.KeepRows(g, top, out)
    if spec.hover then for _, id in ipairs({ "bar3", "bar4", "bar5", "bar6" }) do if out[id] then out[id].hide = true end end end

    -- the map with the menu over it and its little buttons at its side
    if all then
      local a = Cut(at.map)
      local size = P(187)
      local x, y = Corner(a, size, size)
      local right = string.sub(a[1], 2, 2) == "L"
      local d = P(26)
      g.add("map", x, y, x + size, y + size, { dock = right and "right" or "left" })
      g.add("menu", x, y - P(40), x + size, y - P(20))
      g.add("mapside", right and x + size or x - d, y, right and x + size + d or x, y + size)
    end

    -- the block of spells
    local w = 2 * floor(spec.w * g.k / 2 + .5)
    local rx = P(fr.rx or 0) * (spec.flip and -1 or 1)
    local cx = g.cx + rx
    local rfoot = min(fr.ry and P(fr.ry) or foot - P(6), foot - P(6)) - P(fr.lift or 0)
    local rtop = rfoot - K.Tall(g, w)
    local left = cx - w / 2
    K.Rows(g, left, rtop, left + w)
    -- (rows that stand up at both sides of your character)
    for _, kind in ipairs({ "main", "util", "save" }) do
      local x = fr.col and fr.col[kind]
      local list = x and K.Spells(g, kind)
      local n = list and getn(list) or 0
      if n > 0 then
        if spec.flip then x = -x end
        local s = P(46 * g.f)
        x = x < 0 and g.cx + P(x) - s or g.cx + P(x)
        local y = P(465) - floor(n * s / 2)
        Fit({ { kind, x, y, x + s, y + n * s, { n = n, spells = list, up = true } } })
      end
    end
    -- (a trinket has no place in the spell book: its picture comes along)
    if out.save and spec.items then
      out.save.icons = {}
      for i, name in ipairs(out.save.spells) do local t = spec.items[name] if type(t) == "string" then out.save.icons[i] = t end end
    end

    -- one part of the arrangement, in pixels
    local function Rect(str)
      local a = Cut(str)
      local pw, ph = a[5] == 0 and w or P(a[5]), P(a[6])
      local how = spec.flip and FLIP[a[1]] or a[1]
      local px = how == "C" and (spec.flip and g.cx - P(a[2]) - pw or g.cx + P(a[2])) or how == "M" and g.cx + P(spec.flip and -a[2] or a[2]) - floor(pw / 2)
        or how == "L" and g.edge + P(a[2]) or how == "R" and W - g.edge - P(a[2]) - pw
        or how == "l" and left - P(a[2]) - pw or how == "r" and left + w + P(a[2]) or how == "c" and floor(cx + P(a[2]) - pw / 2)
        or how == "b" and g.cx - g.barhalf - P(a[2]) - pw or g.cx + g.barhalf + P(a[2])
      local py = a[3] == "t" and P(a[4]) or a[3] == "b" and H - P(a[4]) or a[3] == "r" and rtop + P(a[4]) or rfoot + P(a[4])
      if px < 0 then px = 0 elseif px + pw > W then px = W - pw end
      if py + ph > H then py = H - ph end
      return px, py, px + pw, py + ph, a[7], a[8]
    end
    -- you, your pet; the target with its cast bar where they touch; the focus
    local x1, y1, x2, y2 = Rect(fr.pl)
    Fit({ { "player", x1, y1, x2, y2 } })
    local a1, b1, a2, b2 = Rect(fr.tg)
    local c1, d1, c2, d2 = Rect(fr.kk)
    local foe, cast = { "target", a1, b1, a2, b2 }, { "tcast", c1, d1, c2, d2 }
    if d1 - b2 < P(8) and b1 - d2 < P(8) and c1 < a2 and a1 < c2 then Fit({ foe, cast }) else Fit({ foe }) end
    local tg = out.target

    -- what is on them: debuffs and buffs in a row each, under or over the frame
    local one = P(24)
    local function Aura(id, b, side, i, ww)
      local y = side == "under" and b.y2 + (i - 1) * one or b.y1 - i * one
      if not Open(b.x1, y, b.x1 + ww, y + one) then return end
      g.add(id, b.x1, y, b.x1 + ww, y + one, { side = side })
      return true
    end
    local tw = max(tg.x2 - tg.x1, P(200))
    local under, over = Open(tg.x1, tg.y2, tg.x1 + tw, tg.y2 + 2 * one), Open(tg.x1, tg.y1 - 2 * one, tg.x1 + tw, tg.y1)
    if under or over then
      local side = under and "under" or "over"
      -- (the game's way: debuffs hang on the buffs)
      Aura("tbuffs", tg, side, 1, tw)
      Aura("tdebuffs", tg, side, 2, tw)
    else
      local _ = Aura("tdebuffs", tg, "under", 1, tw) or Aura("tdebuffs", tg, "over", 1, tw)
      _ = Aura("tbuffs", tg, "under", 1, tw) or Aura("tbuffs", tg, "over", 1, tw)
    end
    if not out.tcast then Fit({ cast }) end
    local e1, f1, e2, f2 = Rect(fr.fo)
    Fit({ { "focus", e1, f1, e2, f2 } })
    local fo = out.focus
    if fo then local _ = Aura("fdebuffs", fo, "under", 1, fo.x2 - fo.x1) or Aura("fdebuffs", fo, "over", 1, fo.x2 - fo.x1) end
    if out.player and (spec.class == "HUNTER" or spec.class == "WARLOCK") then
      local b = out.player
      Fit({ { "pet", b.x1, b.y2 + P(4), b.x1 + P(130), b.y2 + P(34) } })
    end
    -- (the enemy's swing touches its frame, or lies on the far side of what hangs on it)
    local tip = tg.y1
    if close then
      local lo, hi, h = tg.y2, tg.y1, P(12)
      for _, id in ipairs({ "tbuffs", "tdebuffs" }) do
        local b = out[id]
        if b then lo, hi = max(lo, b.y2), min(hi, b.y1) end
      end
      for _, y in ipairs({ tg.y1 - h, tg.y2, lo, hi - h }) do
        if not out.tswing and Open(tg.x1, y, tg.x2, y + h) then
          g.add("tswing", tg.x1, y, tg.x2, y + h)
          if y == tg.y1 - h then tip = y end
        end
      end
      if not out.tswing then Fit({ { "tswing", tg.x1, tg.y2 + P(2), tg.x2, tg.y2 + P(12) } }) end
    end
    Fit({ { "tot", tg.x2 - P(124), tip - P(30), tg.x2, tip - P(2) } })
    g.needs = RL.Needs(spec, out)
    g.needs.range, g.needs.dots, g.needs.swing = true, true, g.needs.swing or close
    out.needs, out.level = g.needs, g.level

    -- your side and theirs
    if fr.rd then
      local r1, s1, r2, s2, n, lines = Rect(fr.rd)
      Fit({ { fr.heal and "raid" or "raidside", r1, s1, r2, s2, { n = n, lines = lines } } })
    end
    if fr.gr then
      local r1, s1, r2, s2 = Rect(fr.gr)
      Fit({ { "party", r1, s1, r2, s2, { n = fr.gx and 4 or 1, lines = fr.gx and 1 or 4 } } })
    end
    if bg then
      local u = 1 / (max(.2, RL.Pixel()) * g.k)
      if not (u > .5 and u < 1.6) then u = 1.1 end
      Near("score", -100 * u, 8, 200 * u, 48 * u)
    end
    if fr.mb then
      local r1, s1, r2, s2 = Rect(fr.mb)
      Fit({ { "mobs", r1, s1, r2, s2 } })
    end
    if bare then return out end

    -- the killing blow, then the corners
    local ka = Cut(string.gsub(spec.kill, ";.*$", ""))
    local kw = P(ka[5])
    local kx = ka[1] == "M" and g.cx + P(ka[2]) - floor(kw / 2) or g.cx + P(ka[2])
    Fit({ { "textkill", kx, P(ka[4]), kx + kw, P(ka[4]) + P(ka[6]) } })
    if all then
      local b = Cut(at.buffs)
      Stand("buffs", b, 12 * 31, 4 * 31, { n = 12, lines = 4, left = string.sub(b[1], 2, 2) == "L" })
    end
    local c, m = Cut(at.chat), Cut(at.meter)
    Stand("chat", c, 400, 150, nil, { 1, .9, .82, .75, .68 })
    if out.chat then
      local b, h = out.chat, P(26)
      local up = string.sub(c[1], 1, 1) == "B"
      if up and Open(b.x1, b.y1 - h, b.x2, b.y1) then g.add("typing", b.x1, b.y1 - h, b.x2, b.y1)
      else Fit({ { "typing", b.x1, b.y2, b.x2, b.y2 + h } }) end
    end
    Stand("meter1", m, 240, 150, nil, { 1, .9, .82 })
    if out.meter1 then
      local b = out.meter1
      local mw, mh = b.x2 - b.x1, b.y2 - b.y1
      local s = string.sub(m[1], 2, 2) == "L" and 1 or -1
      local v = string.sub(m[1], 1, 1) == "T" and 1 or -1
      local ok
      for _, t in ipairs({ { s * mw, 0 }, { 0, v * mh } }) do
        if not ok and not g.level and Open(b.x1 + t[1], b.y1 + t[2], b.x2 + t[1], b.y2 + t[2]) then
          g.add("meter2", b.x1 + t[1], b.y1 + t[2], b.x2 + t[1], b.y2 + t[2])
          ok = true
        end
      end
      if not ok and not g.level then Fit({ { "meter2", b.x1, b.y1, b.x2, b.y2 } }) end
    end
    if not bg then Near("score", -420, 20, 200, 48) end
    local sx = g.cx - g.barhalf - P(8) - 10 * P(22)
    Fit({ { "stance", sx, H - P(22), sx + 10 * P(22), H, { n = 10 } } }, 60)
    Stand("quests", Cut(at.quests), 230, g.level and 300 or 170, nil, { 1, .9, .8, .7 })
    do
      local b = out.target
      Fit({ { "range", b.x2 - P(80), b.y1 - P(36), b.x2, b.y1 - P(4) } })
    end

    -- combat text, and BigWigs for the odd boss in the open
    local A, S = RL.EDGES.wings, RL.StyleOf(spec)
    for _, id in ipairs({ "textout", "textin", "textheal" }) do
      local t = S.box[id]
      Near(id, t[1], t[2], t[3], t[4])
    end
    Near("textnote", -150, S.note, 300, 104)
    -- (in a small fight the enemies are few)
    if not out.mobs then
      -- on the side the target is on, clear of its frames
      local b = out.target
      local x1, x2, mid = (b.x1 - g.cx) / g.k, (b.x2 - g.cx) / g.k, (b.x1 + b.x2) / 2 - g.cx
      local beside = b.y1 < P(600) and b.y2 > P(380)
      if mid < -P(40) or spec.flip and mid < P(40) then Near("mobs", min(-710, beside and x1 - 256 or 0), 430, 240, 130) else Near("mobs", max(470, beside and x2 + 16 or 0), 430, 240, 130) end
    end

    if not out.party and not out.raid then
      local a = Cut(at.party)
      Stand("party", a, 190, 220, { n = 1, lines = 4 }, { 1, .9, .8 })
    end
    if not out.raid and not out.raidside and not g.level and out.chat then
      local b = out.chat
      local y = string.sub(c[1], 1, 1) == "B" and b.y1 - P(26 + 176) or b.y2 + P(34)
      Fit({ { "raidside", b.x1 + P(6), y, b.x1 + P(6) + 8 * P(44), y + 5 * P(34), { n = 8, lines = 5 } } })
    end
    Near("bwtext", -190, S.high and 60 or 128, 380, 72)
    Near("bwbig", A.big[1], A.big[2], 270, 58)
    Near("procs", A.procs[1], A.procs[2], 64, 64)
    Near("bwbars", A.bars[1], A.bars[2], 220, 170)
    Near("bwsign", A.sign[1], A.sign[2], 90, 90)
    if out.meter1 then
      local b = out.meter1
      local y = string.sub(m[1], 1, 1) == "B" and min(b.y1, out.meter2 and out.meter2.y1 or H) - P(166) or max(b.y2, out.meter2 and out.meter2.y2 or 0) + P(6)
      Fit({ { "tip", b.x1, y, b.x1 + P(264), y + P(160) } })
    end
    if g.needs.rinse and not Near("cures", A.cures[1], A.cures[2], 210, 200) then Near("cures", A.cures[1], A.cures[2], 180, 160) end
    if not Near("rolls", A.rolls[1], A.rolls[2], 350, 144, { n = 1, lines = 4 }, 100) then Near("rolls", A.rolls[1], A.rolls[2], 260, 108, { n = 1, lines = 4 }, 100) end
    Near("buffdrop", -120, 40, 240, 24)
    Near("flight", -250, 80, 500, 48)
    -- the small ones, and the game's frames only Move anything can move (UI units)
    local u = 1 / (max(.2, RL.Pixel()) * g.k)
    if not (u > .5 and u < 1.6) then u = 1.1 end
    local function Small(id, sw, sh, x, y)
      local ww, hh = sw * u, sh * u
      Near(id, x == "L" and 10 - (g.cx - g.edge) / g.k or x == "R" and (W - g.edge - g.cx) / g.k - ww - 10 or x - ww / 2, y, ww, hh)
    end
    for _, t in ipairs(FV and FV.MOVE or {}) do Small(t[1], t[3], t[4], t[5], t[6]) end
    for _, t in ipairs(RL.SMALL) do
      if t[1] ~= "score" and (t[7] ~= g.level or not g.level) then Small(t[1], t[3], t[4], t[5], t[6]) end
    end
    return out
  end

  -- ---------------------------------------------------------------- writing it

  -- only settings that are there, never one that is not looks (layouts-forever.lua)
  local function Set(cfg, path, v) return FV and FV.Set and FV.Set(cfg, path, v) end

  -- after RL.Write: the bars that stand up, the big cast bar with its icon, enemy swing, global cooldown, trinkets
  function RL.PvpWrite(cfg, pos, spec, plan, p, W)
    local function N(v) return tostring(floor(v * p * 10000 + .5) / 10000) end
    local b = max(1, floor((pfUI.pixel or p) / p + .5))
    local function At(name, box) pos[name] = { anchor = "TOPLEFT", xpos = (box.x1 + b) * p, ypos = -(box.y1 + b) * p, parent = "UIParent" } end
    local fr = FP.FRAMES[spec.shape]
    for _, u in ipairs({ "player", "target" }) do
      local box, s = plan[u], cfg.unitframes[u]
      if box and s then
        Set(cfg, "unitframes/" .. u .. "/verticalbar", fr.tall and "1" or "0")
        if fr.tall then
          local h = box.y2 - box.y1
          local ph = max(3, floor(h * .06 + .5))
          s.portrait, s.width = "off", N(box.x2 - box.x1 - 2 * b)
          s.pheight, s.height = N(ph), N(h - 3 * b - ph)
          for k, v in pairs({ txthpleft = "none", txthpright = "none", txthpcenter = "healthperc" }) do Set(cfg, "unitframes/" .. u .. "/" .. k, v) end
        end
      end
    end
    -- what is on the target and on your focus: one row each, as many as fit
    local function Row(u, kind, box)
      local s = cfg.unitframes[u]
      if not s then return end
      if not box then s[kind .. "s"] = "off" return end
      local size = max(10, floor((box.y2 - box.y1) * p) - 3)
      local n = max(4, floor((box.x2 - box.x1) * p / (size + 3)))
      s[kind .. "s"] = box.side == "under" and "BOTTOMLEFT" or "TOPLEFT"
      s[kind .. "size"], s[kind .. "perrow"], s[kind .. "limit"] = tostring(size), tostring(n), tostring(min(32, n))
    end
    Row("target", "buff", plan.tbuffs)
    Row("target", "debuff", plan.tdebuffs)
    Row("focus", "buff")
    Row("focus", "debuff", plan.fdebuffs)
    for _, u in ipairs({ "target", "focus" }) do
      Set(cfg, "unitframes/" .. u .. "/o_purge", "1")
      Set(cfg, "unitframes/" .. u .. "/o_classicon", "TOPRIGHT")
      Set(cfg, "castbar/" .. u .. "/showicon", "1")
      for _, k in ipairs({ "showname", "showtimer" }) do Set(cfg, "castbar/" .. u .. "/" .. k, "1") end
    end
    -- the enemy's swing under its frame
    local sw = plan.tswing
    if cfg.swing and cfg.swing.target and sw then
      cfg.swing.target.enabled = "1"
      cfg.swing.target.width, cfg.swing.target.height = N(sw.x2 - sw.x1 - 2 * b), N(sw.y2 - sw.y1 - 2 * b)
      cfg.swing.target.fontsize = tostring(max(7, floor((sw.y2 - sw.y1) * p * .8)))
      cfg.swing.look.border = "pixel"
      if type(cfg.disabled) == "table" and cfg.disabled.swing == "1" then cfg.disabled.swing = "0" end
      At("pfSwingTarget", sw)
    end
    if plan.gcd and type(cfg.gcdbar) == "table" then
      if type(cfg.disabled) == "table" and cfg.disabled.gcdbar == "1" then cfg.disabled.gcdbar = "0" end
      cfg.gcdbar.enable, cfg.gcdbar.anchor, cfg.gcdbar.border, cfg.gcdbar.text, cfg.gcdbar.icon = "1", "free", "0", "0", "0"
      cfg.gcdbar.width, cfg.gcdbar.height = N(plan.gcd.x2 - plan.gcd.x1 - 2 * b), N(plan.gcd.y2 - plan.gcd.y1 - 2 * b)
      At("pfGCDBar", plan.gcd)
    end
    -- your trinkets are items, not spells
    for _, bar in ipairs(cfg.cdm.bars) do
      for _, e in ipairs(bar.spells) do if spec.items and spec.items[e.name] and e.kind == "spell" then e.kind = "item" end end
    end
    if plan.map then
      local box = plan.map
      cfg.mapstyle.dock = box.dock
      local way = plan.buffs and plan.buffs.left and "right" or "left"
      cfg.buffs.buffgrow, cfg.buffs.debuffgrow, cfg.buffs.wepgrow, cfg.buffs.rowgrow = way, way, way, "down"
    end
  end

  -- after RL.WriteAround: your group, the enemy list, meters, killing blows, nameplates
  function RL.PvpAround(cfg, pos, spec, plan, p, W, H)
    local b = max(1, floor((pfUI.pixel or p) / p + .5))
    local function U(v) return floor(v * p + .5) end
    local function N(v) return tostring(floor(v * p * 10000 + .5) / 10000) end
    local fr, role = FP.FRAMES[spec.shape], RL.Role(spec)
    local dis = cfg.disabled
    -- what only a raid needs is not loaded
    dis.raidtools = "1"
    if type(cfg.consumes) == "table" then cfg.consumes.bar = "0" end
    -- four bars for your party, one over the other or side by side, with what they cast
    if plan.party then
      local box, s = plan.party, cfg.unitframes.group
      local n, lines = box.n, box.lines
      local gap = floor(6 * H / 1125 + .5)
      local cw = floor((box.x2 - box.x1 + gap) / n)
      local ch = floor((box.y2 - box.y1 + gap) / lines)
      local ph = max(3, floor((ch - gap) * .12))
      s.pheight = N(ph)
      -- (room under each for its debuffs)
      local low = floor((ch - gap) * (lines == 1 and .24 or .28))
      s.width, s.height = N(cw - gap - 2 * b), N(ch - gap - low - 3 * b - ph)
      s.debuffs, s.buffs = "BOTTOMLEFT", "off"
      s.debuffsize = tostring(max(8, floor(low * p) - 1))
      s.debuffperrow, s.debufflimit = "8", "8"
      Set(cfg, "unitframes/group/o_cast", "1")
      for i = 1, 4 do
        local x, y = math.mod(i - 1, n), floor((i - 1) / n)
        pos["pfGroup" .. i] = { anchor = "TOPLEFT", xpos = (box.x1 + x * cw + b) * p, ypos = -(box.y1 + y * ch + b) * p, parent = "UIParent" }
      end
    end
    if plan.raidside then
      local box, s = plan.raidside, cfg.unitframes.raid
      local cw, ch = floor((box.x2 - box.x1) / box.n), floor((box.y2 - box.y1) / box.lines)
      s.raidlayout, s.raidfill = box.n .. "x" .. box.lines, (box.n == 8 or box.n == 4) and "VERTICAL" or "HORIZONTAL"
      s.width, s.height = N(cw - 2 * b), N(ch - 3 * b - 3)
    end
    -- every enemy player near you with what is on them; your own debuffs on the target stay a row of the block
    if plan.mobs and type(cfg.dots) == "table" then
      local box, d = plan.mobs, cfg.dots
      local h = box.y2 - box.y1
      local n = max(4, min(10, floor(h / (H / 1125 * 22))))
      local line = floor(h / n)
      dis.dots = "0"
      d.which = "both"
      for k, v in pairs({ showmine = "1", showraid = "1", showother = "1", missing = "0", incombat = "0", onlytarget = "0", mineonly = "0", markedonly = "0", onlyplayers = "1",
        onlynpcs = "0", armor = "0", cols = "1", scale = "1", icons = "5", attackable = "1" }) do d[k] = v end
      d.rows, d.rowh, d.spacing = tostring(n), N(line - 2), N(2)
      d.iconsize, d.marksize, d.width = N(line - 2), N(line - 2), N(floor((box.x2 - box.x1) * .42))
      pos.pfDotTracker = { anchor = "TOPLEFT", xpos = box.x1 * p, ypos = -box.y1 * p, parent = "UIParent" }
    end
    -- damage or healing, and who gets the kills
    if plan.meter1 then cfg.meters.win1.mode = role == "heal" and "heal" or "damage" end
    if plan.meter2 then cfg.meters.win2.mode = "frags" end
    -- crowd control big over the head, enemies bigger than friends, health in percent
    for k, v in pairs({ specialon = "1", specialsize = "38", castheight = "12", size_target = "115", size_enemyplayer = "115", size_friendlyplayer = "75" }) do Set(cfg, "plates/" .. k, v) end
    for k, v in pairs({ heightcast = "12", enemyclassc = "1", showhp = "1", hptextpos = "RIGHT", hptextformat = "percent" }) do Set(cfg, "nameplates/" .. k, v) end
    -- the killing blow: a line of its own, in the area the others leave off
    local t = cfg.sct
    if type(t) == "table" and type(t.areas) == "table" and t.areas.extra and plan.textkill then
      local _, _, how, size, r, g, bl = string.find(spec.kill, "^[^;]*;(%a+);(%d+);([%d%.]+),([%d%.]+),([%d%.]+)$")
      local box, a = plan.textkill, t.areas.extra
      local e = t.events and t.events.killBlow
      a.enabled, a.anim, a.dir, a.align = true, "static", "up", "CENTER"
      a.width, a.height = U(box.x2 - box.x1), U(box.y2 - box.y1)
      a.size, a.time = max(12, floor(tonumber(size) * H / 1125 * p + .5)), 3
      a.crit, a.critPath, a.critOwn, a.critScale, a.critTint, a.alpha, a.feel, a.lean = how, "same", nil, 1.2, "msg", 1, "snappy", nil
      a.x, a.y = U((box.x1 + box.x2) / 2 - W / 2), U(H / 2 - (box.y1 + box.y2) / 2)
      t.killStyle = "line"
      if e then e.on, e.area, e.crit, e.r, e.g, e.b = true, "extra", true, tonumber(r), tonumber(g), tonumber(bl) end
      -- (what decides a fight is told: kicks, dispels, control on you, spells that are ready)
      for _, k in ipairs({ "outInterrupt", "interrupted", "dispel", "debuffGain", "lowHp", "reactive" }) do if t.events[k] then t.events[k].on, t.events[k].area = true, "note" end end
    end
    for _, m in ipairs(FV and FV.MOVE or {}) do
      local box = plan[m[1]]
      if box then pos[m[2]] = { anchor = "TOP", xpos = ((box.x1 + box.x2) / 2 - W / 2) * p, ypos = -box.y1 * p, parent = "UIParent" } end
    end
    if pos.ZoneTextFrame then pos.SubZoneTextFrame = L.Copy(pos.ZoneTextFrame) end
  end

  -- ---------------------------------------------------------------- the picture

  -- (what these draw that the other layouts leave out; the party in small fights, the raid in the big ones)
  RL.QUIET.mapside, RL.QUIET.tbuffs, RL.QUIET.tdebuffs, RL.QUIET.fdebuffs, RL.QUIET.textkill, RL.QUIET.gcd, RL.QUIET.tswing = true, true, true, true, true, true, true
  local SHOW = { focus = true, mobs = true, textkill = true, gcd = true, tswing = true, range = true, tdebuffs = true, tbuffs = true, fdebuffs = true }
  function RL.PvpShows(spec, id)
    if SHOW[id] then return true end
    local bg = FP.FRAMES[spec.shape].rd
    return id == "party" and not bg or (id == "raidside" or id == "score") and bg and true or false
  end
  local FOES = { { "Garona", "ROGUE" }, { "Jaina", "MAGE" }, { "Anduin", "PRIEST" }, { "Varian", "WARRIOR" }, { "Khadgar", "WARLOCK" }, { "Tyrande", "HUNTER" }, { "Malfurion", "DRUID" },
    { "Uther", "PALADIN" } }
  local PALS = { { "Rexxar", "HUNTER" }, { "Thrall", "SHAMAN" }, { "Aggra", "PRIEST" }, { "Varok", "WARRIOR" } }
  local BAD = { "Spell_Frost_FrostNova", "Ability_CriticalStrike", "Spell_Nature_Polymorph", "Spell_Shadow_ShadowWordPain", "Ability_Rogue_KidneyShot", "Spell_Shadow_Possession", "Ability_ShockWave" }
  local GOOD = { "Spell_Holy_PowerWordShield", "Spell_Nature_Regeneration", "Spell_Holy_WordFortitude", "Spell_Holy_MagicalSentry", "Spell_Ice_Lament" }
  local BARTEX = pfUI_DIR .. "img\\bar_gradient"
  local function Hue(c)
    local k = RAID_CLASS_COLORS and RAID_CLASS_COLORS[c]
    if k then return k.r, k.g, k.b end
    return .6, .6, .65
  end
  -- one part of the picture (T, Word: RL.Paint's brushes); true when it is drawn
  function RL.PvpPaint(T, Word, b, x1, y1, x2, y2, px, k, spec, col, pw)
    local id = b.id
    local bw, bh = x2 - x1, y2 - y1
    local cx, cy = (x1 + x2) / 2, (y1 + y2) / 2
    local function Bar(l, t, r, u, part, r1, g1, b1)
      T(l, t, r, u, nil, .02, .02, .03, .95)
      T(l + px, t + px, l + px + (r - l - 2 * px) * part, u - px, BARTEX, r1, g1, b1, 1)
    end
    local function Icons(list, n)
      n = min(n, floor(bw / bh))
      for i = 1, n do
        local x = x1 + (i - 1) * bh
        T(x, y1, x + bh - px, y2 - px, nil, .02, .02, .03, 1, nil, "BORDER")
        T(x + px, y1 + px, x + bh - 2 * px, y2 - 2 * px, ICON .. At(list, i), 1, 1, 1, 1, { .08, .92, .08, .92 })
      end
    end
    local function Unit(name, r, g, bl, life, right, mana)
      local bar = y1 + bh * .8
      T(x1, y1, x2, y2, nil, .02, .02, .03, .95)
      T(x1 + px, y1 + px, x1 + px + (bw - 2 * px) * life, bar, BARTEX, r, g, bl, 1)
      T(x1 + px, bar + px, x2 - px, y2 - px, BARTEX, mana[1], mana[2], mana[3], 1)
      local size, mid = min(13, bh * .42), (y1 + bar) / 2
      if bw > 60 then
        Word(name, size, "LEFT", x1 + 4, mid)
        if right then Word(right, size, "RIGHT", x2 - 4, mid) end
      end
    end
    local BLUE, YELLOW = { .2, .42, .9 }, { .95, .85, .25 }
    if FP.FRAMES[spec.shape].tall and (id == "player" or id == "target") then
      local life = id == "target" and .46 or .82
      local r, g, bl = col[1], col[2], col[3]
      if id == "target" then r, g, bl = Hue("ROGUE") end
      local low = y2 - bh * .06
      T(x1, y1, x2, y2, nil, .02, .02, .03, .95)
      T(x1 + px, y1 + (low - y1) * (1 - life), x2 - px, low, BARTEX, r, g, bl, 1)
      local m = id == "target" and YELLOW or pw
      T(x1 + px, low + px, x2 - px, y2 - px, BARTEX, m[1], m[2], m[3], 1)
      Word(id == "target" and "46%" or "82%", 11, "CENTER", cx, cy)
    elseif id == "target" then
      local r, g, bl = Hue("ROGUE")
      Unit("Garona", r, g, bl, .46, "46%", YELLOW)
    elseif id == "focus" then
      local cast = y1 + bh * .68
      local full = y2
      y2, bh = cast, cast - y1
      Unit("Anduin", .95, .95, .98, .88, "88%", BLUE)
      Bar(x1, cast, x2, full, .7, .92, .68, .2)
    elseif id == "tot" then
      Unit("Thrall", .1, .45, .85, .7, nil, BLUE)
    elseif id == "tcast" then
      -- (red: the one to kick)
      T(x1, y1, x2, y2, nil, .02, .02, .03, .95)
      T(x1 + px, y1 + px, x1 + bh - px, y2 - px, ICON .. "Spell_Nature_Polymorph", 1, 1, 1, 1, { .08, .92, .08, .92 })
      T(x1 + bh, y1 + px, x1 + bh + (bw - bh) * .64, y2 - px, BARTEX, .9, .3, .2, 1)
      Word("Polymorph", min(13, bh * .5), "LEFT", x1 + bh + 5, cy)
      Word("0.6", min(13, bh * .5), "RIGHT", x2 - 4, cy)
    elseif id == "party" then
      local n, lines = b.n, b.lines
      local gap = 6 * k
      local cw, ch = (bw + gap) / n, (bh + gap) / lines
      for i, who in ipairs(PALS) do
        local l, t = x1 + math.mod(i - 1, n) * cw, y1 + floor((i - 1) / n) * ch
        local r, g, bl = Hue(who[2])
        local u = t + (ch - gap) * .72
        Bar(l, t, l + cw - gap, u, 1 - (i - 1) * .17, r, g, bl)
        Word(who[1], min(12, (u - t) * .5), "LEFT", l + 4, (t + u) / 2)
        for j = 1, i == 2 and 2 or i == 4 and 1 or 0 do
          local s = y1 and (ch - gap) * .26
          T(l + (j - 1) * s, u + px, l + j * s - px, u + s, ICON .. At(BAD, i + j), 1, 1, 1, 1, { .08, .92, .08, .92 })
        end
      end
    elseif id == "raidside" then
      for l = 1, b.lines do
        for i = 1, b.n do
          local n = (l - 1) * b.n + i
          local r, g, bl = Hue(At(FOES, floor(n * 2.7) + l * 5)[2])
          Bar(x1 + (i - 1) * bw / b.n, y1 + (l - 1) * bh / b.lines, x1 + i * bw / b.n - px, y1 + l * bh / b.lines - px, math.mod(n * 7, 5) == 0 and .5 or 1, r * .9, g * .9, bl * .9)
        end
      end
    elseif id == "mobs" then
      local n = max(4, min(8, floor(bh / k / 22)))
      local line = bh / n
      for i = 1, n do
        local who = FOES[i]
        local r, g, bl = Hue(who[2])
        local y = y1 + (i - 1) * line
        local e = x1 + bw * .52
        Bar(x1, y, e, y + line - 2 * px, 1 - math.mod(i * 3, 7) * .11, r, g, bl)
        Word(who[1], min(11, line * .62), "LEFT", x1 + 4, y + line / 2 - px)
        for j = 1, math.mod(i, 3) + 1 do
          local x = e + 2 * px + (j - 1) * line
          T(x, y, x + line - 2 * px, y + line - 2 * px, ICON .. At(BAD, i * 2 + j), 1, 1, 1, 1, { .08, .92, .08, .92 })
        end
      end
    elseif id == "score" then
      local s = bh * .42
      for i, ic in ipairs({ "INV_BannerPVP_02", "INV_BannerPVP_01" }) do
        local y = y1 + (i - 1) * bh / 2
        T(cx - bw * .2 - s, y + px, cx - bw * .2, y + px + s, ICON .. ic, 1, 1, 1, 1, { .08, .92, .08, .92 })
        T(cx - bw * .16, y + s * .4, cx + bw * .24, y + s * .8, nil, i == 1 and .25 or .85, i == 1 and .5 or .2, i == 1 and .95 or .18, .9)
        Word(i == 1 and "2 / 3" or "1 / 3", min(11, s), "LEFT", cx + bw * .28, y + bh / 4, 1, .85, .35)
      end
    elseif id == "textkill" then
      local _, _, size, r, g, bl = string.find(spec.kill, ";%a+;(%d+);([%d%.]+),([%d%.]+),([%d%.]+)$")
      r, g, bl = tonumber(r), tonumber(g), tonumber(bl)
      Word("Killing Blow! Garona", tonumber(size) * k * 1.1, "CENTER", cx, cy, r, g, bl)
      -- (too small for letters: where it is)
      if bh < 14 then T(cx - bw * .3, cy - px, cx + bw * .3, cy + px, nil, r, g, bl, .9) end
    elseif id == "range" then
      Word("24.5", min(13, bh * .6), "RIGHT", x2, cy, .3, 1, .3)
    elseif id == "tdebuffs" or id == "fdebuffs" then Icons(BAD, id == "tdebuffs" and 7 or 3)
    elseif id == "tbuffs" then Icons(GOOD, 5)
    elseif id == "gcd" then Bar(x1, y1, x2, y2, .4, col[1], col[2], col[3])
    elseif id == "tswing" then Bar(x1, y1, x2, y2, .7, .85, .35, .3)
    elseif id == "bwtext" or id == "bwbars" then -- (no boss here)
    elseif b.hide then T(x1, y1, x2, y2, nil, .5, .52, .58, .22, nil, "BORDER")
    else return end
    return true
  end

  -- ---------------------------------------------------------------- the page

  local O = pfUI.octoui and pfUI.octoui.Options
  if not O or not O.AddPage or not FV or not FV.AddPage then return end
  local part = { focus = { "Your focus", "ufframes" }, party = { "Your party", "ufframes" }, raidside = { "Raid frames", "ufframes" }, mobs = { "Enemy players", "dotgeneral" },
    score = { "Battleground score", "stmovers" }, textkill = { "Your killing blows", "ctareas" }, range = { "Distance", "ufrange" }, gcd = { "Global cooldown", "gcdbar" },
    tswing = { "The enemy's swing", "stbars" }, tdebuffs = { "Debuffs on your target", "ufframes" }, tbuffs = { "Buffs of your target", "ufframes" }, fdebuffs = { "Debuffs on your focus", "ufframes" } }
  for k, v in pairs(part) do RL.PART[k] = v end
  FP.set = nil
  function FP.Pick(which) FP.set = which end
  function FP.Set()
    if not FP.set then
      local _, class = UnitClass("player")
      FP.set = RL.SPECS[class or ""] and "PVP" .. class or "PVP"
    end
    return FP.set
  end
  FV.AddPage("pvplayouts", "PvP", {
    title = "PvP layouts",
    about = "Ten for everyone, and two for every spec: one for arenas and duels, one for battlegrounds. The enemy's cast bar is big, your focus stands beside your target, "
      .. "enemy players have a list, your killing blows a line of their own. Any class can use any of them, with its own spells. "
      .. "Buttons, macros, click casting, gear sets and totem sets stay yours. Your own layout is saved first.",
    lines = 2, list = function() return FP.Lists()[FP.Set()] end,
    sets = function()
      local out = { { key = "PVP", name = "Freestyle", tip = "Ten layouts for every class and spec.", icon = "Spell_Holy_ChampionsBond" } }
      for _, c in ipairs(RL.ORDER) do
        local k = RAID_CLASS_COLORS and RAID_CLASS_COLORS[c]
        table.insert(out, { key = "PVP" .. c, name = RL.CLASSNAME[c], r = k and k.r, g = k and k.g, b = k and k.b })
      end
      return out
    end,
    now = FP.Set, pick = FP.Pick,
    state = function(sp)
      if not sp.cls then return sp.war == "bg" and "For everyone, battlegrounds" or "For everyone, arenas and duels" end
      local one = FP.Base(sp.cls, sp.of)
      return (one and one.name or "") .. (sp.war == "bg" and ", battlegrounds" or ", arenas and duels")
    end,
    facts = function(sp)
      return sp.war == "bg" and "Raid grid, up to ten enemy players in the list with everything on them, the score in view, kills in the second damage meter."
        or "Your party close by, enemy players and what is on them in a short list, kills in the second damage meter."
    end,
  })
end)
