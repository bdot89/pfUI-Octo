if UpsiUI_Skip then return end -- pfUI Octo :: new options are marked NEW, and new features start OFF on an existing install.
-- (3 Dec 2026, dennis on Discord: "most new features should be an opt in instead of being turned on by default - at
-- least on existing installs - since every time i update there is something new i potentially have to turn off";
-- user: "add a 'New' glow and text over them until they have clicked them even if its in a menu somewhere the new
-- and glow text will guide you to the new option".)
--
-- WHEN YOU ADD A FEATURE OR AN OPTION:
--   1. Its default: pfUI:UpdateConfigOptIn(group, subgroup, entry, onValue, offValue) instead of pfUI:UpdateConfig.
--      A new character (or a fresh install) gets onValue; a character that already had pfUI gets offValue, so an
--      update never switches something new on by itself. "Reset to default" still gives onValue.
--   2. Its NEW mark: one line in N.LIST below (or pfUI.octonew.Add{...} from the module's file):
--        { id = "unique", page = "<options page key>", label = "<the setting's label>", card = "<card title>",
--          ver = "1.3.16", text = "one line on what it is" }
--      label: the setting's label as written in the options code (a card's title marks the card itself); leave it
--      out to mark the whole page. card: only when the same label is on that page twice.
--   The mark shows on the setting (a gold glow and NEW), on its card, its tab and its sidebar section, until the
--   setting is clicked; it goes by itself 21 days after it was first shown. A fresh install starts with every
--   mark seen. /pfnew lists them and goes to the first.

pfUI.octonew = pfUI.octonew or {}
local N = pfUI.octonew

N.LIST = N.LIST or {}
local SEED = {
  { id = "raretracker", page = "rares", ver = "2.5.0",
    text = "Rare tracker: finds rare mobs near you from UpsiQuest's rare list, warns you, can mark them and show them on the map with the arrow, and counts down the respawn (Quality of Life > Rare Tracker, or /rares)." },
  { id = "dllpages", page = "dlls", ver = "2.5.0",
    text = "Every DLL has its own page: SuperWoW, ClassicAPI, targeting, gamepads, nampower and UnitXP with all their settings (Quality of Life > DLLs)." },
  { id = "ringsdots", page = "dllrings", ver = "2.5.0",
    text = "Coloured rings on the ground under your target and round you, and coloured dots on the minimap (Quality of Life > DLLs > Rings & dots)." },
  { id = "bwcolours", page = "bigwigs", ver = "2.5.0",
    text = "BigWigs: the colours of its bars and messages can be picked here now, and its typed settings too (BigWigs)." },
  { id = "proccheck", page = "qolgeneral", card = "Proc check", ver = "2.6.0",
    text = "Proc check: find a weapon proc's internal cooldown - press Watch and attack a dummy, and it works out the fires, the rate and the shortest gap for you. Catches buff procs (Crusader) and damage procs (like Decapitate). Quality of Life, or /upsiproc." },
  { id = "friendgroups", page = "qolgeneral", label = "Friend groups", ver = "2.3.1",
    text = "Sort your friends list into your own groups, folded with a click." },
  { id = "mailhistory", page = "mail", card = "Mail history", label = "Keep a mail history", ver = "2.3.0",
    text = "The mailbox can keep what you sent and received for seven days, with a search." },
  { id = "codblock", page = "mail", card = "Cash on delivery", label = "Block C.O.D. from strangers", ver = "2.3.0",
    text = "Pay cash on delivery only to people you know; block or allow single senders." },
  { id = "swingspeed", page = "stbars", card = "Text", label = "Time as", ver = "2.1.10",
    text = "Swing Timer: your exact attack speed beside the time left (1.42 / 2.63)." },
  { id = "microrows", page = "abbars", card = "Micro menu & bag bar", label = "Micro menu buttons per row", ver = "2.1.9",
    text = "The micro menu in one column, or in as many rows as you like (Action Bars > Bars)." },
  { id = "bagrows", page = "abbars", card = "Micro menu & bag bar", label = "Bag bar buttons per row", ver = "2.1.9",
    text = "The bag bar in one column, or in as many rows as you like (Action Bars > Bars)." },
  { id = "bagsonly", page = "abbars", card = "Micro menu & bag bar", label = "Bags on the bag bar", ver = "2.1.9",
    text = "The bag bar with your main bag only (Action Bars > Bars)." },
  { id = "questbeside", page = "npquest", card = "Quests", label = "Quest mark beside", ver = "2.1.8",
    text = "Nameplates: the quest mark sits beside the health bar, at the same place on every nameplate. Or beside the name, as before (Nameplates > Extras > Quests)." },
  { id = "ctloot", page = "ctevents", card = "Looted items", label = "Looted items", ver = "2.1.6",
    text = "Combat text: looted items in their quality's colour, with their icon, and only from the quality you pick (Combat Text > Messages and sounds)." },
  { id = "avmobs", page = "npquest", card = "Where", label = "Show mobs in Alterac Valley", ver = "2.1.4",
    text = "Nameplates: mobs can keep theirs in Alterac Valley, while the other battlegrounds show players only (Nameplates > Extras > Battlegrounds)." },
  { id = "partygap", page = "ufframes", card = "All frames: party and raid", label = "Gap between party frames", ver = "2.1.4",
    text = "Party frames: one slider moves them closer together or further apart (Unit Frames > All frames)." },
  { id = "pvplayouts", page = "pvplayouts", ver = "2.1.0",
    text = "PvP layouts: ten for everyone and two for every spec, with a big enemy cast bar, your focus, enemy players in a list and your killing blows (Layouts & Art > PvP)." },
  { id = "langwhat", page = "stgeneral", card = "What to translate", label = "What to translate", ver = "2.0.12",
    text = "Playing in another language: choose what is translated besides UpsiUI itself - the game's windows, names, quests, other add-ons (Settings > General)." },
  { id = "chattranslate", page = "chtranslate", ver = "2.0.5",
    text = "Chat translator: lines in another language get their translation right under them, and a button turns what you write into theirs (Chat > Translator). Off until you turn it on." },
  { id = "langenglish", page = "stgeneral", card = "Options window", label = "Item's English name in tooltips", ver = "2.0.5",
    text = "Playing in another language: names of items, creatures, quests and spells are translated too; this shows an item's English name under its tooltip (Settings > General)." },
  { id = "layoutkeys", page = "layouts", card = "Your layouts", label = "Keys for this layout", ver = "2.0.5",
    text = "Key Map: your keys are the same in every layout, and now a layout can have some of its own. Held keys light up on the board (/keymap)." },
  { id = "clickpicker", page = "ufclick", card = "Your clicks", label = "Your clicks", ver = "2.0.1",
    text = "Click casting: click a box and pick any spell and rank from your spell book, no more typing (Unit Frames > Click casting)." },
  { id = "charfree", page = "stgeneral", card = "Character window", label = "Move freely", ver = "2.0.0",
    text = "The character window sits beside other game windows again; Move freely keeps the old free window (Settings > General)." },
  { id = "foreverlayouts", page = "foreverlayouts", ver = "2.0.0",
    text = "Forever layouts: one for each class and nine for everyone, each with its own places and its own look." },
  { id = "foreverclassic", page = "foreverclassic", ver = "2.0.0", text = "Forever Classic layouts: Blizzard's own portraits, map and buffs in Forever's calm order." },
  { id = "classiclayouts", page = "classiclayouts", ver = "2.0.0", text = "Classic layouts: Blizzard's own frames and gryphon bar in eight new arrangements." },
  { id = "cthitdelay", page = "ctgeneral", label = "Delay my hits", card = "Letters, size and speed", ver = "2.0.0",
    text = "Delay my hits: your damage numbers wait a moment, so they land with the swing (Combat Text)." },
  { id = "threatcalm", page = "thwindow", card = "Info lines", label = "Calm bars", ver = "2.0.0",
    text = "Threat window: number 1 has a fixed place with number 2 right under it, the pull and DoTs lines share a slim panel at the top. Calm bars off = the full colours again." },
  { id = "firststeps", page = "home", card = "First steps", label = "First steps", ver = "1.7.25",
    text = "First steps: five short steps that show how UpsiUI works (Home, or /upsiui tutorial)." },
  { id = "memorymap", page = "stperf", label = "Memory map", ver = "1.7.22",
    text = "Memory map: every add-on as a block, as big as the memory it uses." },
  { id = "duciebundle", page = "stdperf", label = "Bundle raid updates (try it)", ver = "1.7.23",
    text = "DucielPerf: Bundle raid updates sends repeated group, buff and health changes to your add-ons only twice a frame." },
  { id = "checkup2", page = "stperf", label = "Check my add-ons", ver = "1.7.25",
    text = "Add-on check-up: says what is good and what is bad, and can wait for a stutter to tell you what caused it." },
  { id = "bosstimers", page = "qolraid", label = "World boss timers", card = "World bosses", ver = "1.7.22",
    text = "World boss timers: who killed which boss and when it can be back, shared with your guild only." },
  { id = "castdecimals", page = "ufcastbar", label = "Two decimals", ver = "1.7.20", text = "Cast bars: the timer with two decimals, 1.25 / 2.50." },
  { id = "readylayouts", page = "readylayouts", ver = "1.7.18",
    text = "Ready-made layouts: a finished layout for every class and spec in one click. Your own layout is saved first, under a name you pick." },
  { id = "readytext", page = "readylayouts", label = "Combat text too", ver = "1.7.18",
    text = "Every ready-made layout has its own combat text now: places, sizes, letters, movement and crits made for it." },
  { id = "sharedscreens", page = "sharedscreens", ver = "1.7.18",
    text = "Shared layouts: share your own layout with everybody, or use one another player made. No update needed." },
  { id = "layoutpics", page = "layouts", ver = "1.7.18", text = "Your saved layouts as pictures: see which is which, click one to switch." },
  { id = "powerfade", page = "ufpower", label = "Fade out", ver = "2.0.9", text = "Power bar: it can fade away while you do not need it." },
  { id = "powerbar", page = "ufpower", ver = "1.7.18", text = "Power bar: your mana, rage or energy as a bar of its own, anywhere on the screen." },
  { id = "cdmfit", page = "cdmbars", label = "Row width", ver = "1.7.18", text = "A cooldown row exactly as wide as you want; its icons share the room." },
  { id = "microflat", page = "abbars", label = "Micro menu look", ver = "1.7.18", text = "The micro menu as small flat icons, with your durability beside them." },
  { id = "adverts", page = "chadverts", ver = "1.7.17",
    text = "Adverts: groups, PvP, trade and guild adverts from chat, sorted into one window. Shares a chat button with Raid chat." },
  { id = "advertsbutton", page = "chdesign", card = "6   Buttons", label = "Adverts", ver = "1.7.17",
    text = "The Adverts button on the chat bar; with Raid chat on too, one button with a menu." },
  { id = "threatassist", page = "thwindow", label = "Also while I target a friend", ver = "1.7.16",
    text = "Threat meter for healers: target the tank and see the threat on the tank's enemy." },
  { id = "swinglook", page = "stbars", card = "Look", label = "Shadow", ver = "1.7.9",
    text = "Swing Timer: sharp borders and shadows, four new styles, and full control over texture, border, spark and text." },
  { id = "swingflash", page = "stbars", card = "Spark and hit", label = "Flash on a hit", ver = "1.7.9",
    text = "Swing Timer: the bar can flash as your swing lands, and change colour just before it." },
  { id = "swingicon", page = "stbars", card = "Your swing", label = "Icon", ver = "1.7.9",
    text = "Swing Timer: your weapon's icon, your target's face or the shot beside each bar." },
  { id = "buffhide", page = "bfbuffs", card = "Hidden buffs", label = "Buffs to hide", ver = "1.7.8",
    text = "Hide any buff: Ctrl + right-click it on your screen. The list is on Buffs > Hidden buffs." },
  { id = "buffserver", page = "bfbuffs", card = "Hidden buffs", label = "Hide Defensive State and similar", ver = "1.7.8",
    text = "Hides Defensive State and the short Berserking that come up each time you are hit." },
  { id = "charstats", page = "honor", card = "Character window", label = "Stats tab", ver = "1.7.7",
    text = "A Stats tab in your character window: gold, kills, deaths, quests, bosses, travel, PvP and more, counted per character." },
  { id = "ctplaceglow", page = "ctareas", label = "Glow", card = "Glow and crit colour", ver = "1.7.5",
    text = "Combat text: every area and the nameplates can have their own glow and crit colour. Right-click an area in the preview: Crits, Glow, Colours." },
  { id = "ctnames", page = "ctareas", label = "Mob or player name", card = "This area", ver = "1.7.5",
    text = "Combat text: write or hide the mob's name and the spell's name in each area. Right-click an area in the preview." },
  { id = "ctownareas", page = "ctareas", label = "Name", card = "This area", ver = "1.7.3",
    text = "Combat Text > Scrolling areas: make areas of your own, and right-click any area in the preview to pick which messages show there." },
  { id = "ctkills", page = "ctevents", label = "Your killing blows", card = "Killing blows", ver = "1.7.3",
    text = "A kill is a small skull on the hit that did it - no more big message in the middle of the screen." },
  { id = "themes", page = "themes", label = "Octo Dark", ver = "1.6.0",
    text = "Layouts & Art > Themes: one click changes the look of everything - ready-made themes, your own, and theme strings to share. Also /upsitheme." },
  { id = "cleanscreen", page = "home", label = "Clean screen while idle", ver = "1.6.0",
    text = "Home: one switch and your frames, bars, buffs, meters and panels fade away while nothing is going on. Off brings everything back." },
  { id = "addonskin", page = "addonskin", label = "Pick a window", ver = "1.5.0",
    text = "Add-ons > Skin any add-on: point at another add-on's window and it takes UpsiUI's look - kept for every login. Also /upsiskin." },
  { id = "mcrunes", page = "qolraid", label = "Molten Core runes", card = "Molten Core runes", ver = "1.4.95",
    text = "Molten Core: who doused which rune in raid chat, and a reminder after each boss (Quality of Life > Raid Tools)." },
  { id = "enchwork", page = "enchwork", label = "Enchant requests", ver = "1.4.83",
    text = "Enchanters: chat requests for an enchant you know pop up, with a button that types the whisper (Quality of Life)." },
  { id = "olquestinfer", page = "octoloot", label = "Tick quests done before a later step", ver = "1.4.74",
    text = "OctoLoot ticks a quest done when a later step of its chain is done; Check completed, right-click to tick by hand." },
  { id = "ctoffscreen", page = "ctplates", label = "Plate off screen? Show it in a scrolling area", ver = "1.4.71",
    text = "Combat text of a nameplate that is off the screen shows in the scrolling area instead (Combat Text > Over nameplates)." },
  { id = "quicksetup", page = "home", card = "Quick setup", label = "Quick setup", ver = "1.4.70",
    text = "Minimal, Recommended or Everything in one click, or pick the parts one by one (Home)." },
  { id = "wintextsize", page = "stlook", card = "This window's text", label = "Text size", ver = "1.4.66",
    text = "Bigger words in UpsiUI's windows without making the windows bigger (UI look > Text)." },
  { id = "ctsimpleplates", page = "ctplates", card = "Over nameplates", label = "Over nameplates", ver = "1.4.65",
    text = "Combat text made simple: the settings most people change in one card, the detail folded under it." },
  { id = "ctsimpleevents", page = "ctevents", card = "What shows", label = "What shows", ver = "1.4.65",
    text = "One switch per kind of message; open a kind to set its messages one by one." },
  { id = "ctsimplefilters", page = "ctfilters", card = "The main ones", label = "The main ones", ver = "1.4.65",
    text = "The five filters that matter most, first; the rest folded below." },
  { id = "ctsimpleareas", page = "ctareas", card = "This area", label = "This area", ver = "1.4.65",
    text = "Each scrolling area's main settings in one card: on, movement, size, time, crits." },
  { id = "platenamealign", page = "npgeneral", label = "Line up", ver = "1.4.64",
    text = "Nameplates > Look > Name: where it sits - line names up left, centre or right." },
  { id = "chatlitstyle", page = "chdesign", card = "4   Colours", label = "Highlight style", ver = "1.4.64",
    text = "Chat & Panels > Design: the open button's highlight - any colour, a style (glow, line, fill, pill, dot) and its strength." },
  { id = "chatlitalpha", page = "chdesign", card = "4   Colours", label = "Highlight strength", ver = "1.4.64",
    text = "Chat & Panels > Design: how bright the chat bar's highlight glows." },
  { id = "rplayout", page = "ufframes", card = "Raid pets", label = "Layout", ver = "1.4.82",
    text = "Unit Frames > Raid layout > Raid pets: the pets' own grid - rows or columns, how many per line, which way it grows." },
  { id = "raidpets", page = "ufframes", card = "All frames: party and raid", label = "Raid pets frame", ver = "1.4.64",
    text = "Unit Frames: a Raid pets frame - every pet in your party or raid in one box, looking like your raid frames." },
  { id = "uitext", page = "sttext", card = "Ready-made", label = "Ready-made", ver = "1.4.54",
    text = "Settings > Text & fonts: ready-made text looks for all of UpsiUI, fonts and sizes in one place." },
  { id = "uisizes", page = "stlook", card = "All windows", label = "Every window", ver = "1.4.54",
    text = "Layouts & Art > Window skins > Sizes: make UpsiUI's windows (bags, mail, auction house, loot ...) bigger or smaller, all or each." },
  { id = "uiglow", page = "stlook", card = "Glow on new things", label = "Glow on new things", ver = "1.4.54",
    text = "Layouts & Art > Window skins > Glow: OctoOps' ten glows (Chase, Breathe, Comet ...) for the NEW marks, any colour, speed and size." },
  { id = "uilook", page = "stlook", card = "Skin", label = "Skin", ver = "1.4.54",
    text = "Layouts & Art > Window skins (the cog at the top right): the new Octo skin, ready-made colours and every shade and text colour." },
  { id = "panelfade", page = "chwindows", card = "Fade when idle", label = "Fade the chat panel", ver = "1.4.54",
    text = "Chat > Windows: the chat panel (and the right panel) can fade as one when idle; back on a message, the mouse or Enter." },
  { id = "npbasics", page = "npgeneral", card = "Basics", label = "Raise plates by", ver = "1.4.54",
    text = "Nameplates > Look: width, height and how high plates sit, together at the top." },
  { id = "questdark", page = "stgeneral", label = "Dark quest and gossip window", ver = "1.4.44",
    text = "Settings > Scale, profiles and look: a dark page with light text in the quest and gossip windows, instead of the parchment." },
  { id = "lootremind", page = "autoloot", card = "When to loot", label = "Remind me when loot is left", ver = "1.7.3",
    text = "Auto Loot: once a session a small window tells you which of your rules leaves loot behind, with a button to switch it off." },
  { id = "grouptake", page = "autoloot", card = "In a group", label = "In a group, take", ver = "1.4.42",
    text = "Auto Loot > In a group, take: leave greys and whites on the corpse while you are in a party or raid." },
  { id = "textpage", page = "sttext", ver = "1.4.42",
    text = "Settings > Text & fonts: font, style (also 3D) and size for all text at once or for one place at a time. Also /fonts." },
  { id = "cleanfriends", page = "npgeneral", card = "Names and marks over friends", label = "Clean names and marks", ver = "1.4.41",
    text = "Nameplates: names and raid marks over friends at one size, never huge up close or cut off behind walls and weapons." },
  { id = "ufoneplace", page = "ufframes", label = "Pick a look", ver = "1.4.39",
    text = "Unit Frames: everything on one page now - eight clean looks, portraits, all painted art, and Reset... back to a standard frame." },
  { id = "lootkey", page = "autoloot", card = "Loot key", label = "Loot key", ver = "1.4.39",
    text = "Auto Loot > Loot key: DucielPerf's Loot All Corpses key loots everything at once, keeps your target and follows your loot filter." },
  { id = "lootleave", page = "autoloot", label = "Items that don't bind", card = "Master looter", ver = "1.4.39",
    text = "Auto Loot > Master looter: epics that don't bind stay on the corpse to hand out - blues too if you like." },
  { id = "lootmaster", page = "autoloot", label = "Open what's left to hand out", card = "Master looter", ver = "1.4.39",
    text = "Auto Loot > Master looter: corpses with loot to hand out open one after the other, and stay open until you are done." },
  { id = "unitxp93", page = "stunitxp", ver = "1.4.38",
    text = "Quality of Life > DLLs > UnitXP: camera, which nameplates show, no rain, targeting keys and a frame rate cap - with the new UnitXP_SP3 v93." },
  { id = "loginpanel", page = "stgeneral", label = "Login Screen Account Panel (next game start)", ver = "1.4.44",
    text = "Settings > General: a new account list on the login screen - every account, one-click Play, characters with Horde / Alliance crest, gold, new mail and guild. Started with the Play OctoWoW shortcut." },
  { id = "fixtext", page = "stgeneral", card = "UI scale", label = "UI scale", ver = "1.4.38",
    text = "Settings > General > UI scale: Fix missing letters draws all text again when letters went missing. Also /fixtext." },
  { id = "quiverfill", page = "qolgeneral", label = "Fill my quiver", ver = "1.4.28",
    text = "Quality of Life > QoL > Quiver: your ammo moves from your bags into your quiver or ammo pouch by itself." },
  { id = "packgap", page = "mtdata", label = "New fight after a pause of", ver = "1.4.28",
    text = "Meters > Data: pack to pack, the fight ends after a few seconds without damage and the next pack starts fresh." },
  { id = "xmaslights", page = "home", label = "Twinkle", ver = "1.4.34",
    text = "Home > Christmas lights: how the lights round this window flash - slow, faster, always lit or off - and their colours." },
  { id = "dllcheck", page = "stdlls", label = "Warn me about old DLLs", ver = "1.4.34",
    text = "Settings > DLLs: which of your DLLs are up to date, and a warning when one is old." },
  { id = "whisperfloat", page = "chwhispers", label = "The window sits", ver = "1.4.34",
    text = "Chat & Panels > Whispers: the whisper window inside the chat, or floating on its own - it opens above the chat, move and size it as you like." },
  { id = "artoverview", page = "artoverview", ver = "1.4.21",
    text = "Layouts & Art > All art: every family of art in one place - how many, what you use, Open to change it - and every unit frame's art in one table." },
  { id = "borderflip", page = "ufframes", label = "Mirror the border", ver = "1.4.23",
    text = "Flip a frame's painted border left to right, so its ornament sits on the other side - each frame keeps its own." },
  { id = "relicmarks", page = "art", card = "Raid marks", ver = "1.4.21",
    text = "21 painted HD raid mark sets - Relics, UpsiClear, Wax Seals, Cyber HUD, Stained Glass and more - in a new picture gallery." },
  { id = "platecrests", page = "npquest", label = "Crest set", card = "Elite, rare and boss marks", ver = "1.4.21",
    text = "Our elite crests on nameplates: pick a crest set here and every elite, rare and boss mark shows it in its own colours." },
  { id = "bararts", page = "ufframes", label = "Painted art", ver = "1.4.39",
    text = "Unit Frames > Painted art: every border, bar outline, fill, crest and dragon as pictures, with your frame's preview above them." },
  { id = "paintedcrests", page = "art", card = "Elite crests", ver = "1.4.21",
    text = "80 new painted elite crests, each in gold, silver, ice blue, red and void purple - pick a colour for elite, rare, rare elite and boss." },
  { id = "gcdbar", page = "gcdbar", ver = "1.4.20",
    text = "A bar for the global cooldown, under your cast bar or anywhere, read straight from nampower or ClassicAPI when you have them." },
  { id = "cursorring", page = "qolcursor", label = "Cursor ring", card = "Cursor ring", ver = "1.4.18",
    text = "A ring round your mouse pointer with your casts and the global cooldown running round it. Shake the mouse to find it." },
  { id = "crosshair", page = "qolcursor", label = "Crosshair", card = "Crosshair", ver = "1.4.18",
    text = "A crosshair over your character that turns green, yellow or red with your target's range." },
  { id = "raidsettings", page = "straid", label = "When I go into a raid", card = "UpsiQuest in raids", ver = "1.4.17",
    text = "Raid Settings!: lighter graphics, UpsiQuest put away (its memory freed) and the fight settings, set by themselves when you go into a raid." },
  { id = "pfqfreeoff", page = "qstpfquest", label = "Off also frees its memory", ver = "1.4.17",
    text = "UpsiQuest switched off now empties its quest and mob data too (about 15-25 MB)." },
  { id = "weirdmerge", page = "weirdutils", label = "DucielPerf + WeirdUtils together", card = "DucielPerf + WeirdUtils together", ver = "1.4.15",
    text = "WeirdUtils is optional again, beside DucielPerf: pick which DLL runs world markers, smart clicking and the transmog fix." },
  { id = "threatpct", page = "ufframes", label = "Threat % on the health bar (target)", ver = "1.4.19",
    text = "Your threat on your target as a percent on the target frame's health bar." },
  { id = "markbarlook", page = "weirdutils", label = "Show", card = "Marker bar", ver = "1.4.19",
    text = "The marker bar's size, spacing, column or row, backdrop, and when it shows (mouse-over, in a group, leading)." },
  { id = "bwmarkbar", page = "bigwigs", label = "World marker bar", card = "World marker bar", ver = "1.4.15",
    text = "The world marker bar on the BigWigs page, working with DucielPerf's markers too." },
  { id = "logswitch", page = "qolgeneral", label = "Combat logging", card = "Combat logging", ver = "1.4.15",
    text = "Combat logging always off, raids only or left alone, and a red LOG button while it is on." },
  { id = "pcsetup", page = "stperf", label = "What slows your game", ver = "1.4.4",
    text = "Your graphics card, Windows and game settings checked, with what to change for the most FPS." },
  { id = "rightchatbar", page = "chdesign", label = "Same bar on the right chat", ver = "1.4.2",
    text = "The left chat's top bar on the right chat too, same look and buttons." },
  { id = "bigwigs", page = "bigwigs", ver = "1.3.34",
    text = "BigWigs in UpsiUI's menu: its plugins, boss modules and extras, plus UpsiUI-look timer bars." },
  { id = "newmarks", page = "stgeneral", label = "Mark new options", ver = "1.3.16",
    text = "New options glow and say NEW until you click them; new features start off on characters that already had UpsiUI." },
  { id = "npclassic", page = "npthreat", label = "Classic pfUI colours", ver = "1.3.16",
    text = "One click: nameplate bars coloured like the old pfUI (Octo threat colours puts them back)." },
  { id = "npperplate", page = "npgeneral", label = "My colour", ver = "1.3.16",
    text = "Pick a plate above the preview: its own bar, colour, texts and size sit either side of it." },
  { id = "npstages", page = "npgeneral", label = "Threat colours", ver = "1.3.16",
    text = "Threat colours tab of the preview: every threat stage its own colour and bar texture." },
  { id = "scrmtab", page = "scrmmain", ver = "1.3.23",
    text = "SCRM tab: the built-in SuperCleveRoidMacros' settings, learned data and checks, no chat commands needed." },
  { id = "talentplan", page = "talentplan", ver = "1.3.24",
    text = "Talent planner: plan each spec's talents (or paste an octowow.st link) and they are learned as you level." },
  { id = "talentplanauto", page = "talentplan", label = "Learn planned talents by itself", ver = "1.3.24",
    text = "Free talent points go into your plan by themselves." },
  { id = "ufsides", page = "ufframes", ver = "1.3.16",
    text = "Unit frames: pick a frame with the tabs; its main settings sit either side of a clipped preview." },
  { id = "lzrewardremember", page = "lznpc", label = "With a choice of rewards", ver = "1.4.14",
    text = "OctoLazy: \"Let me pick once, then remember it\" - pick a Zanza (or any reward) by hand once, then that quest is handed in with it every time." },
  { id = "lzquestalt", page = "lznpc", label = "Quest help", ver = "1.4.14",
    text = "OctoLazy: quest help can work while you hold Alt (as the old pfUI did) as well as Shift." },
  { id = "bftimestyle", page = "bfbuffs", label = "Time style", ver = "1.3.24",
    text = "Buff timers: UpsiUI, clock (59:12), clock under 10 minutes, Blizzard (59 m) or exact (6m 12s)." },
  { id = "bftimecolor", page = "bfbuffs", label = "Time colour", ver = "1.3.24",
    text = "Buff timers in UpsiUI's colours, white, your own colour, or fading green to red as they run out." },
  { id = "bftimepos", page = "bfbuffs", label = "Time position", ver = "1.3.24",
    text = "Buff timers under the icon or inside it: middle, top or bottom." },
  { id = "bftimelong", page = "bfbuffs", label = "No time above", ver = "1.3.24",
    text = "Hide the time on long buffs until they get close to the end." },
  { id = "bftimelow", page = "bfbuffs", label = "Running out at", ver = "1.3.24",
    text = "The last seconds of a buff in the warning colour, and the icon can blink." },
  { id = "ufplayerooc", page = "ufframes", label = "Fade out of combat (player)", ver = "1.4.62",
    text = "Your own unit frame fades out of combat on its own switch, apart from Frame Fade." },
  { id = "totemshield", page = "totembars", card = "Layout", label = "Shield button", ver = "1.4.85",
    text = "Your shield next to the totems, with its charges and time left." },
  { id = "totemimbue", page = "totembars", card = "Layout", label = "Weapon imbue button", ver = "1.4.85",
    text = "Your weapon imbue next to the totems, with its time left." },
  { id = "lzjunkself", page = "lzmore", card = "Chat", label = "Hide my own grey and white loot", ver = "1.4.90",
    text = "Your own grey and white loot lines stay out of chat (OctoLazy)." },
  { id = "keeplog", page = "mtdata", card = "Tracking", label = "Keep fights after a relog", ver = "1.4.88",
    text = "The meters' fights are still there after you log out or /reload. On from the start." },
  { id = "microvis", page = "abbars", card = "Micro menu & bag bar", label = "Micro menu shows", ver = "1.4.80",
    text = "Always, on mouse-over, only in or out of combat, or hidden." },
  { id = "bagbarvis", page = "abbars", card = "Micro menu & bag bar", label = "Bag bar shows", ver = "1.4.80",
    text = "Always, on mouse-over, only in or out of combat, or hidden." },
  { id = "findmeters", page = "mtwindows", card = "Where they are", label = "Find my meters", ver = "1.4.80",
    text = "One click puts every meter window back on the screen, at a size you can see, and shows it." },
  { id = "threatlogkeep", page = "mtthreat", card = "Threat meter", label = "Players kept per fight", ver = "1.4.68",
    text = "How many people's threat each fight keeps, up to the whole raid." },
  { id = "threatloglines", page = "mtthreat", card = "Threat meter", label = "Lines on the Threat chart", ver = "1.4.68",
    text = "How many lines the Threat tab draws; the table lists everyone kept." },
  { id = "threatlog", page = "mtthreat", card = "Threat meter", label = "Keep threat in fight reports", ver = "1.4.68",
    text = "Each fight keeps everyone's threat: open a player in the meter, Threat tab, for the top 5 through the fight." },
  { id = "plateonscreen", page = "npgeneral", card = "Basics", label = "Keep target's plate on screen", ver = "1.4.67",
    text = "Your target's plate stays at the screen edge on huge bosses instead of going off the top." },
  { id = "unlockreload", page = "stmovers", label = "Reload after layout mode", ver = "1.4.62",
    text = "Leaving layout mode after moving a frame reloads the UI." },
}
for _, it in ipairs(SEED) do table.insert(N.LIST, it) end

function N.Add(item)
  if type(item) == "table" and item.id and item.page then table.insert(N.LIST, item) end
end

N.DAYS = 21
N.GOLD = { 1, .82, .25 }

-- per account (pfUI_cache): { seen = { id = true }, shown = { id = first time shown }, off = hide marks, autoon }
function N.Store()
  if type(pfUI_cache) ~= "table" then return { seen = {}, shown = {} } end
  local s = pfUI_cache.octonew
  if type(s) ~= "table" then
    s = { seen = {}, shown = {} }
    pfUI_cache.octonew = s
    -- a brand-new install: nothing is "new" to someone who never had pfUI
    if pfUI.freshInstall then
      for _, it in ipairs(N.LIST) do s.seen[it.id] = true end
    end
  end
  if type(s.seen) ~= "table" then s.seen = {} end
  if type(s.shown) ~= "table" then s.shown = {} end
  if type(s.tab) ~= "table" then s.tab = {} end   -- its tab was opened
  if type(s.hdr) ~= "table" then s.hdr = {} end   -- its sidebar section was opened
  return s
end

function N.AutoOn() return type(pfUI_cache) == "table" and type(pfUI_cache.octonew) == "table" and pfUI_cache.octonew.autoon == true end

-- the default of a NEW feature: on for a new character, off where pfUI was already set up (see the top of this file)
function pfUI:UpdateConfigOptIn(group, subgroup, entry, on, off)
  local cfg = pfUI_config
  local t = type(cfg) == "table" and cfg[group]
  if subgroup and type(t) == "table" then t = t[subgroup] end
  local have = type(t) == "table" and t[entry] ~= nil
  if not have and not pfUI.freshInstall and not N.AutoOn() and off ~= nil then
    -- written first, so UpdateConfig below keeps it but still notes onValue as the default
    if type(cfg) ~= "table" then cfg = {} _G.pfUI_config = cfg end
    if type(cfg[group]) ~= "table" then cfg[group] = {} end
    local dest = cfg[group]
    if subgroup then
      if type(dest[subgroup]) ~= "table" then dest[subgroup] = {} end
      dest = dest[subgroup]
    end
    dest[entry] = off
  end
  pfUI:UpdateConfig(group, subgroup, entry, on)
end

-- (30 Dec 2026, reksiu: "everything is flashing moving and my eyes hurt"; user: "a button that turns off all new flashes on
-- the main page") one switch, Home > "No flashing or moving", per account: NEW marks hidden, glows and lights stand still,
-- no fire. Nothing is marked seen by it: switched off again, everything is back.
function N.Calm()
  local B = pfUI.octoui
  return B and B.Store and B.Store().calm == true or false
end
function N.SetCalm(on)
  local B = pfUI.octoui
  if not (B and B.Store) then return end
  B.Store().calm = on and true or nil
  local X = pfUI.xmas
  if X and X.PaintLights then X.PaintLights() end
  if X and X.Anim then X.Anim() end
  if N.Paint then N.Paint() end
end
-- is a mark still to show?
function N.Unseen(it)
  local s = N.Store()
  if s.off or s.seen[it.id] then return false end
  local first = s.shown[it.id]
  if first and time and time() - first > N.DAYS * 86400 then
    s.seen[it.id] = true
    return false
  end
  return true
end
function N.Seen(id)
  local s = N.Store()
  if s.seen[id] then return end
  s.seen[id] = true
  if N.Paint then N.Paint() end
end
function N.SeenAll()
  for _, it in ipairs(N.LIST) do N.Store().seen[it.id] = true end
  if N.Paint then N.Paint() end
end
-- the marks still to show (on page key, when given)
function N.Pending(page)
  local out = {}
  for _, it in ipairs(N.LIST) do
    if (not page or it.page == page) and N.Unseen(it) then table.insert(out, it) end
  end
  return out
end

pfUI:RegisterModule("octo-new", "vanilla:tbc", function ()
  local B = pfUI.octoui
  local W = B and B.W
  local O = B and B.Options
  if not W or not O or not O.Page or not O.BuildNav then return end
  local GOLD = N.GOLD

  -- every visible badge and glow pulses from one timer
  local live = {}
  local pulse = CreateFrame("Frame")
  pfUI.api.libclient.Every(pulse, .05, function()
    if (this.at or 0) > GetTime() then return end
    this.at = GetTime() + .05
    local a = .45 + .55 * math.abs(math.sin(GetTime() * 3))
    for f in pairs(live) do
      if f:IsVisible() then
        if f.glow then f:SetBackdropBorderColor(GOLD[1], GOLD[2], GOLD[3], a) else f:SetAlpha(.55 + .45 * a) end
      end
    end
  end)

  -- a small gold NEW pill
  local function Badge(parent)
    local b = CreateFrame("Frame", nil, parent)
    b:SetFrameLevel(parent:GetFrameLevel() + 3)
    b:SetWidth(30)
    b:SetHeight(13)
    W.Flat(b, W.C.field, 1, GOLD)
    b.text = W.Font(b:CreateFontString(nil, "OVERLAY"), 9, GOLD[1], GOLD[2], GOLD[3])
    b.text:SetPoint("CENTER", b, "CENTER", 0, 0)
    b.text:SetText("NEW")
    b:EnableMouse(false)
    b:Hide()
    live[b] = true
    return b
  end
  local function Glow(region)
    -- (12 Dec 2026, user: the OctoOps glows "should be over stuff that is new") the glow picked on Layouts & Art > Window skins >
    -- Glow (pfUI.glow, octo-glow.lua). The holder is what Paint shows and hides; the glow draws only while it is seen.
    if pfUI.glow and pfUI.glow.New then
      local f = CreateFrame("Frame", nil, region)
      f:SetFrameLevel(region:GetFrameLevel() + 8)
      f:SetPoint("TOPLEFT", region, "TOPLEFT", 0, 0)
      f:SetPoint("BOTTOMRIGHT", region, "BOTTOMRIGHT", 0, 0)
      f:EnableMouse(false)
      local g = pfUI.glow.New(f)
      pfUI.glow.Light(g, true)
      f.octoGlow = g
      return f
    end
    local f = CreateFrame("Frame", nil, region)
    f:SetFrameLevel(region:GetFrameLevel() + 2)
    f:SetPoint("TOPLEFT", region, "TOPLEFT", -2, 2)
    f:SetPoint("BOTTOMRIGHT", region, "BOTTOMRIGHT", 2, -2)
    -- (only a border: never a fill over the page - see "Previews must be bright" in CLAUDE.md)
    f:SetBackdrop({ edgeFile = "Interface\\BUTTONS\\WHITE8X8", edgeSize = 2, insets = { left = 0, right = 0, top = 0, bottom = 0 } })
    f:SetBackdropBorderColor(GOLD[1], GOLD[2], GOLD[3], 1)
    f:EnableMouse(false)
    f.glow = true
    live[f] = true
    return f
  end

  -- ---------------------------------------------------------------- the setting itself
  N.marked = {}   -- { item, region, glow, badge, card }

  -- a click anywhere on the setting (its switch, its label, its dropdown) marks it seen
  local function HookClicks(frame, id, depth)
    if not frame or not frame.GetScript or depth > 3 then return end
    local old = frame:GetScript("OnMouseDown")
    frame:SetScript("OnMouseDown", function()
      N.Seen(id)
      if old then old() end
    end)
    if frame.GetChildren then
      local kids = { frame:GetChildren() }
      for _, k in ipairs(kids) do HookClicks(k, id, depth + 1) end
    end
  end

  local function FrameOf(region)
    if region and region.CreateTexture and region.SetBackdrop then return region end
    return region and region.GetParent and region:GetParent() or nil
  end

  -- the card's own head (W.Card puts it in the index with the card's title)
  local function CardHead(p, c)
    if not c then return nil end
    local want = W.T(c.title)
    for _, e in ipairs(W.index) do
      if e.page == p and e.label == want and e.region ~= nil and e.region.GetParent and e.region:GetParent() == c.card then return e.region end
    end
    return nil
  end

  function N.Decorate(p)
    if not p or p.octoNew then return end
    p.octoNew = true
    local items = {}
    for _, it in ipairs(N.LIST) do if it.page == p.key and it.label then table.insert(items, it) end end
    if table.getn(items) == 0 then return end
    for _, e in ipairs(W.index) do
      if e.page == p then
        for _, it in ipairs(items) do
          if e.label == W.T(it.label) and (not it.card or (e.card and e.card.title == it.card)) then
            local f = e.button or FrameOf(e.region)
            if f then
              local m = { item = it, region = f, entry = e, card = e.card, page = p }
              m.glow = Glow(f)
              m.badge = Badge(f)
              local lab = f.label or f.text
              if e.button then
                m.badge:SetPoint("BOTTOMRIGHT", f, "TOPRIGHT", 4, -7)
              elseif lab and lab.GetStringWidth then
                m.badge:SetPoint("LEFT", lab, "LEFT", math.floor(lab:GetStringWidth() or 60) + 8, 0)
              else
                m.badge:SetPoint("BOTTOMLEFT", f, "TOPLEFT", 4, -6)
              end
              local head = CardHead(p, e.card)
              if head and head ~= f then
                m.cardBadge = head.octoNewBadge or Badge(head)
                head.octoNewBadge = m.cardBadge
                m.cardBadge:ClearAllPoints()
                m.cardBadge:SetPoint("RIGHT", head, "RIGHT", -84, 0)
              end
              HookClicks(f, it.id, 0)
              table.insert(N.marked, m)
            end
          end
        end
      end
    end
    N.Paint()
  end

  -- ---------------------------------------------------------------- tabs and the sidebar
  -- (12 Dec 2026, user on the sidebar: "the glows can go over the bars here if there is something new the new text is
  -- there with the glow simple clean and scaled to fit the longer and shorter") a section row with something new: the
  -- picked glow round its name and NEW just after it, as wide as that name (+ the badge), short or long
  local function NavGlowFit(h)
    local m = h.octoNavGlow
    local tw = math.floor((h.text and h.text:GetStringWidth()) or 80)
    m.badge:ClearAllPoints()
    m.badge:SetPoint("LEFT", h.text, "LEFT", tw + 6, 0)
    m.box:ClearAllPoints()
    m.box:SetPoint("LEFT", h.text, "LEFT", -6, 0)
    m.box:SetWidth(tw + 6 + 30 + 6)
    m.box:SetHeight(math.max(16, (h:GetHeight() or 22) - 4))
    if m.box.octoGlow then m.box.octoGlow:Place(m.box:GetWidth(), m.box:GetHeight()) end
  end
  local function NavGlow(h)
    if not h.octoNavGlow then
      local box = CreateFrame("Frame", nil, h)
      box:SetFrameLevel(h:GetFrameLevel() + 2)
      box:EnableMouse(false)
      local m = { box = box, badge = Badge(h) }
      if pfUI.glow and pfUI.glow.New then
        local g = pfUI.glow.New(box)
        pfUI.glow.Light(g, true)
        box.octoGlow = g
      else
        box:SetBackdrop({ edgeFile = "Interface\\BUTTONS\\WHITE8X8", edgeSize = 1 })
        box:SetBackdropBorderColor(GOLD[1], GOLD[2], GOLD[3], 1)
      end
      h.octoNavGlow = m
    end
    NavGlowFit(h)
    return h.octoNavGlow
  end
  local function NavBadge(b, header)
    if header and b.text then
      local m = NavGlow(b)
      return { Show = function() m.box:Show() m.badge:Show() NavGlowFit(b) end,
               Hide = function() m.box:Hide() m.badge:Hide() end }
    end
    if not b.octoNewBadge then
      b.octoNewBadge = Badge(b)
      if header then
        b.octoNewBadge:SetPoint("RIGHT", b, "RIGHT", b.newMark and -40 or -6, 0)
      else
        b.octoNewBadge:SetPoint("BOTTOMRIGHT", b, "TOPRIGHT", 4, -7)
      end
    end
    return b.octoNewBadge
  end

  -- (12 Dec 2026, user: "make sure it has a new marker over it for them to notice") the header's Simple / All button:
  -- not a setting on a page, so its mark is made here; it goes once the button is clicked (or after N.DAYS)
  N.SIMPLE = { id = "simplemode", ver = "1.4.54" }
  local function MarkSimple()
    local b = O.simpleButton
    if not b or N.simpleMark then return end
    local m = { item = N.SIMPLE, region = b }
    m.glow = Glow(b)
    m.badge = Badge(b)
    m.badge:SetPoint("BOTTOM", b, "TOP", 0, -4)
    local old = b:GetScript("OnClick")
    b:SetScript("OnClick", function()
      N.Seen(N.SIMPLE.id)
      if old then old() end
    end)
    N.simpleMark = m
  end

  -- shows or hides every mark from the seen list
  function N.Paint()
    local calm = N.Calm()
    MarkSimple()
    local sm = N.simpleMark
    if sm then
      if not calm and N.Unseen(sm.item) then
        sm.glow:Show() sm.badge:Show()
        local st = N.Store()
        if not st.shown[sm.item.id] and sm.region:IsVisible() and time then st.shown[sm.item.id] = time() end
      else
        sm.glow:Hide() sm.badge:Hide()
      end
    end
    -- the settings (and their cards)
    local cardOn = {}
    for _, m in ipairs(N.marked) do
      local on = not calm and N.Unseen(m.item)
      if on then
        m.glow:Show() m.badge:Show()
        local s = N.Store()
        if not s.shown[m.item.id] and m.region:IsVisible() and time then s.shown[m.item.id] = time() end
      else
        m.glow:Hide() m.badge:Hide()
      end
      if m.cardBadge then cardOn[m.cardBadge] = cardOn[m.cardBadge] or on end
    end
    for badge, on in pairs(cardOn) do if on then badge:Show() else badge:Hide() end end
    -- the tabs (Octo pages) and their sections
    -- (4 Dec 2026, user: "once you have clicked on this part where the new is it removes the new from this part
    -- only") a tab's NEW goes once its page was opened, a section's once the section was; the settings keep theirs
    local s = N.Store()
    -- (not made yet: nothing to mark - BuildNav calls this again)
    for _, grp in ipairs(rawget(O, "groups") or {}) do
      local any = false
      for _, b in ipairs(grp.buttons or {}) do
        local key = b.key and string.sub(b.key, 1, 2) == "o:" and string.sub(b.key, 3)
        local tab, hdr = false, false
        if key and not calm then
          for _, it in ipairs(N.Pending(key)) do
            if not s.tab[it.id] then tab = true end
            if not s.hdr[it.id] then hdr = true end
          end
        end
        if tab then NavBadge(b):Show() elseif b.octoNewBadge then b.octoNewBadge:Hide() end
        if hdr then any = true end
      end
      local h = grp.header
      if h then
        if any then NavBadge(h, true):Show()
        else
          if h.octoNewBadge then h.octoNewBadge:Hide() end
          if h.octoNavGlow then h.octoNavGlow.box:Hide() h.octoNavGlow.badge:Hide() end
        end
      end
    end
  end

  -- ---------------------------------------------------------------- hooks into the options window
  local oldNav = O.BuildNav
  O.BuildNav = function(self)
    oldNav(self)
    N.Paint()
  end
  local oldPage = O.Page
  O.Page = function(self, key)
    local p = oldPage(self, key)
    if p and not p.octoNew then N.Decorate(p) end
    return p
  end
  -- a whole new page (a mark without a label) is seen once it is opened
  local oldShow = O.Show
  O.Show = function(self, p)
    oldShow(self, p)
    if p and p.key then
      local s = N.Store()
      for _, it in ipairs(N.LIST) do
        if it.page == p.key and not it.label and N.Unseen(it) then s.seen[it.id] = true end
        if it.page == p.key then s.tab[it.id] = true end
      end
      -- the section it is in counts as opened: every NEW of its tabs leaves the sidebar row
      local grp = O.groupOf and O.groupOf["o:" .. p.key]
      for _, b in ipairs(grp and grp.buttons or {}) do
        local key = b.key and string.sub(b.key, 1, 2) == "o:" and string.sub(b.key, 3)
        if key then
          for _, it in ipairs(N.LIST) do if it.page == key then s.hdr[it.id] = true end end
        end
      end
    end
    N.Paint()
  end
  -- a setting changed with the mouse on a marked one (a menu pick, a slider drag) counts as a click too
  local oldRefresh = O.Refresh
  O.Refresh = function(self)
    oldRefresh(self)
    local focus = GetMouseFocus and GetMouseFocus()
    if not focus then return end
    for _, m in ipairs(N.marked) do
      local f, n = focus, 0
      while f and n < 6 do
        if f == m.region then N.Seen(m.item.id) break end
        f = f.GetParent and f:GetParent() or nil
        n = n + 1
      end
    end
  end

  -- goes to the first setting still marked NEW; false when there is none
  function N.ShowNext()
    local list = N.Pending()
    local it = list[1]
    if not it then return false end
    if O.Open then O:Open(it.page) end
    local p = O.pages and O.pages[it.page]
    if p and it.label and O.Reveal then
      for _, e in ipairs(W.index) do
        if e.page == p and e.label == W.T(it.label) and (not it.card or (e.card and e.card.title == it.card)) then
          O:Reveal(e)
          break
        end
      end
    end
    return true
  end

  _G.SLASH_PFNEW1 = "/pfnew"
  _G.SlashCmdList.PFNEW = function(msg)
    msg = string.lower(msg or "")
    if msg == "clear" then
      N.SeenAll()
      B:Print("every NEW mark cleared.")
      return
    end
    local list = N.Pending()
    if table.getn(list) == 0 then
      B:Print("nothing new to look at - every new option has been seen.")
      return
    end
    B:Print(table.getn(list) .. " new option(s), glowing in the options window until you click them (/upsinew clear hides them all):")
    for _, it in ipairs(list) do
      DEFAULT_CHAT_FRAME:AddMessage("  |cffffd140NEW|r " .. (it.label or it.page) .. (it.text and ("|cff999999 - " .. it.text .. "|r") or ""))
    end
    N.ShowNext()
  end
end)
