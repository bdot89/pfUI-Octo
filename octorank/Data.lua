if ORANK_SKIP then return end --[[--------------------------------------------------------------------
	OctoRank - mechanics database (enUS spell / unit names)

	Everything here is matched by NAME, so it works no matter which spell
	rank or id the server uses. Add your own avoidable spells in game with
	/orank avoid <spell name>.
----------------------------------------------------------------------]]

local W = OctoRank
local D = {}
W.Data = D

------------------------------------------------------------------ encounters
-- key = encounter name. bosses = units that belong to it (default: key).
-- final   = encounter only ends when this unit dies
-- noAggro = boss switches targets by design (threat wipes, random targets,
--           knockbacks) so target changes aren't blamed unless the
--           player was also over 100% threat
-- noDeath = boss never dies (encounter is won when the raid survives)
-- idleGrace = seconds the raid may be out of combat between phases

D.encounters = {}
D.bosses = {}  -- unit name -> encounter name

local function zone(z, list)
	for enc, def in pairs(list) do
		def.zone = z
		D.encounters[enc] = def
	end
end

zone("Molten Core", {
	["Lucifron"] = {}, ["Magmadar"] = {}, ["Gehennas"] = {}, ["Garr"] = {},
	["Shazzrah"] = { noAggro = true }, ["Baron Geddon"] = {},
	["Golemagg the Incinerator"] = {}, ["Sulfuron Harbinger"] = {},
	-- (Ragnaros: the raid can drop combat for a few seconds around his submerge / emerge)
	["Majordomo Executus"] = { noDeath = true }, ["Ragnaros"] = { idleGrace = 20 },
})

zone("Onyxia's Lair", {
	["Onyxia"] = { noAggro = true },
})

zone("Blackwing Lair", {
	["Razorgore the Untamed"] = { noAggro = true },
	["Vaelastrasz the Corrupt"] = {},
	["Broodlord Lashlayer"] = { noAggro = true },
	["Firemaw"] = {}, ["Ebonroc"] = {}, ["Flamegor"] = {}, ["Chromaggus"] = {},
	["Nefarian"] = { bosses = { "Lord Victor Nefarius", "Nefarian" }, final = "Nefarian", noAggro = true },
})

zone("Zul'Gurub", {
	["High Priestess Jeklik"] = { noAggro = true }, ["High Priest Venoxis"] = {},
	["High Priestess Mar'li"] = {}, ["High Priest Thekal"] = {},
	["High Priestess Arlokk"] = { noAggro = true }, ["Hakkar"] = {},
	["Bloodlord Mandokir"] = { noAggro = true }, ["Jin'do the Hexxer"] = {},
	["Gahz'ranka"] = { noAggro = true }, ["Gri'lek"] = { noAggro = true },
	["Hazza'rah"] = {}, ["Renataki"] = { noAggro = true }, ["Wushoolay"] = {},
})

zone("Ruins of Ahn'Qiraj", {
	["Kurinnaxx"] = {}, ["General Rajaxx"] = {}, ["Moam"] = {},
	["Buru the Gorger"] = { noAggro = true }, ["Ayamiss the Hunter"] = { noAggro = true },
	["Ossirian the Unscarred"] = { noAggro = true },
})

zone("Ahn'Qiraj", {
	["The Prophet Skeram"] = { noAggro = true },
	["Bug Trio"] = { bosses = { "Lord Kri", "Princess Yauj", "Vem" } },
	["Battleguard Sartura"] = { noAggro = true },
	["Fankriss the Unyielding"] = {}, ["Viscidus"] = {}, ["Princess Huhuran"] = {},
	["Twin Emperors"] = { bosses = { "Emperor Vek'lor", "Emperor Vek'nilash" }, noAggro = true },
	["Ouro"] = { noAggro = true },
	["C'Thun"] = { bosses = { "Eye of C'Thun", "C'Thun" }, final = "C'Thun", noAggro = true, idleGrace = 15 },
})

zone("Naxxramas", {
	["Anub'Rekhan"] = {}, ["Grand Widow Faerlina"] = {}, ["Maexxna"] = {},
	["Noth the Plaguebringer"] = { noAggro = true }, ["Heigan the Unclean"] = { noAggro = true },
	["Loatheb"] = {}, ["Instructor Razuvious"] = { noAggro = true },
	["Gothik the Harvester"] = { noAggro = true },
	["The Four Horsemen"] = { bosses = { "Thane Korth'azz", "Lady Blaumeux", "Highlord Mograine", "Sir Zeliek" }, noAggro = true },
	["Patchwerk"] = {}, ["Grobbulus"] = {}, ["Gluth"] = {},
	["Thaddius"] = { bosses = { "Stalagg", "Feugen", "Thaddius" }, final = "Thaddius", idleGrace = 25 },
	["Sapphiron"] = { noAggro = true }, ["Kel'Thuzad"] = {},
})

zone("World", {
	["Azuregos"] = { noAggro = true }, ["Lord Kazzak"] = {},
	["Emeriss"] = {}, ["Lethon"] = {}, ["Taerar"] = {}, ["Ysondre"] = {},
})

-- Turtle WoW raids (worldboss classification catches anything missing)
zone("Emerald Sanctum", {
	["Erennius"] = {}, ["Solnius"] = { noAggro = true },
})

-- Both Karazhan towers say "Tower of Karazhan" in game (D.sharedZones below):
-- their encounters go by Chronicle's names, which the Rankings boards use.
zone("Lower Tower of Karazhan", {
	["Master Blacksmith Rolfen"] = {}, ["Brood Queen Araxxna"] = {}, ["Grizikil"] = {},
	["Clawlord Howlfang"] = {}, ["Lord Blackwald II"] = {}, ["Moroes"] = {},
})

zone("Upper Tower of Karazhan", {
	["Keeper Gnarlmoon"] = {}, ["Ley-Watcher Incantagos"] = {}, ["Anomalus"] = {},
	["Echo of Medivh"] = {}, ["Sanv Tas'dal"] = {}, ["Kruul"] = {},
	["Rupturan the Broken"] = {}, ["Mephistroth"] = { noAggro = true },
})

for enc, def in pairs(D.encounters) do
	local list = def.bosses or { enc }
	for i = 1, table.getn(list) do D.bosses[list[i]] = enc end
end

------------------------------------------------------------------ full clears (Rankings)
-- An instance counts as cleared when every encounter in its list has died
-- in one run (first combat in the instance -> last required kill).
-- Optional bosses (ZG's Edge of Madness, AQ40's Bug Trio / Viscidus / Ouro,
-- Lower Karazhan Halls' Master Blacksmith Rolfen) aren't required.
-- Lower Karazhan Halls: the five bosses every full run on Chronicle kills
-- (611 of 630 logs, 8 Oct 2026; Rolfen is in none), in the usual order.

D.clearOrder = {
	"Molten Core", "Onyxia's Lair", "Blackwing Lair", "Zul'Gurub",
	"Ruins of Ahn'Qiraj", "Ahn'Qiraj", "Naxxramas", "Emerald Sanctum",
	"Lower Tower of Karazhan",
}

D.clears = {
	["Molten Core"] = {
		"Lucifron", "Magmadar", "Gehennas", "Garr", "Shazzrah", "Baron Geddon",
		"Golemagg the Incinerator", "Sulfuron Harbinger", "Majordomo Executus", "Ragnaros",
	},
	["Onyxia's Lair"] = { "Onyxia" },
	["Blackwing Lair"] = {
		"Razorgore the Untamed", "Vaelastrasz the Corrupt", "Broodlord Lashlayer", "Firemaw",
		"Ebonroc", "Flamegor", "Chromaggus", "Nefarian",
	},
	["Zul'Gurub"] = {
		"High Priestess Jeklik", "High Priest Venoxis", "High Priestess Mar'li", "Bloodlord Mandokir",
		"High Priest Thekal", "High Priestess Arlokk", "Jin'do the Hexxer", "Hakkar",
	},
	["Ruins of Ahn'Qiraj"] = {
		"Kurinnaxx", "General Rajaxx", "Moam", "Buru the Gorger", "Ayamiss the Hunter", "Ossirian the Unscarred",
	},
	["Ahn'Qiraj"] = {
		"The Prophet Skeram", "Battleguard Sartura", "Fankriss the Unyielding", "Princess Huhuran",
		"Twin Emperors", "C'Thun",
	},
	["Naxxramas"] = {
		"Anub'Rekhan", "Grand Widow Faerlina", "Maexxna", "Noth the Plaguebringer", "Heigan the Unclean",
		"Loatheb", "Instructor Razuvious", "Gothik the Harvester", "The Four Horsemen", "Patchwerk",
		"Grobbulus", "Gluth", "Thaddius", "Sapphiron", "Kel'Thuzad",
	},
	["Emerald Sanctum"] = { "Erennius", "Solnius" },
	["Lower Tower of Karazhan"] = {
		"Lord Blackwald II", "Clawlord Howlfang", "Brood Queen Araxxna", "Grizikil", "Moroes",
	},
}

-- A zone text two raids share. Both Karazhan towers say "Tower of Karazhan"
-- (OctoRank's fights, RollFor, BigWigs and AutoMarker's data all show it); the
-- timed one, Lower Karazhan Halls, lets 10 players in and Upper Karazhan 40, so
-- more than "max" of the raid in that zone is the other tower, and so is a boss
-- of the other tower dying (Board.lua B.RunZone / B:OnFight).
D.sharedZones = {
	["Tower of Karazhan"] = { timed = "Lower Tower of Karazhan", max = 10 },
}

-- OctoWoW's raid scaling change (patch notes 6 Oct 2026, 04:54 UTC): raids under 30
-- players got harder per player (no more sharp drops below 30), bigger ones a bit
-- easier, and some trash lost its extra small-raid reductions (ZG bats and
-- prowlers, MC Flamewakers / Protectors / Core Ragers). Times from before it
-- aren't comparable, so Rankings marks them and can show only the times since.
-- Keep "at" in step with $ScalingCutoff in tools/OctoRank-Sync.ps1.
D.SCALING = {
	at = 1791262440,
	short = "6 Oct",
	name = "the 6 Oct raid scaling change",
	what = "Raids under 30 players got harder per player; bigger raids a little easier.",
}

------------------------------------------------------------------ 5-man dungeons

-- The level-60 dungeons with 5-man rankings (Dungeons.lua records the runs).
-- A run is timed from the group's first combat inside to the death of the
-- dungeon's final boss (any of "final"); "bosses" are the splits, in the
-- order Atlas-CFM lists them (Turtle's dungeons too). Dungeons sharing a zone
-- (Blackrock Spire, Dire Maul, Stratholme) are told apart by their final boss.
-- "art": the dungeon's loading screen in the client (its file list, 8 Oct 2026).
-- Turtle's dungeons' last bosses are from Atlas-CFM's maps; The Black Morass's
-- is unclear, so either of its last two ends a run. Chat says which boss ended
-- each run, so a wrong one shows up straight away.
D.DUNGEONS = {
	{ key = "brd", title = "Blackrock Depths", art = "LoadScreenBlackrockDepths", final = { "Emperor Dagran Thaurissan" },
	  bosses = { "Lord Roccor", "High Interrogator Gerstahn", "Anub'shiah", "Eviscerator", "Gorosh the Dervish", "Grizzle",
		"Hedrum the Creeper", "Ok'thor the Breaker", "Houndmaster Grebmar", "Pyromancer Loregrain", "Warder Stilgiss", "Verek",
		"Watchman Doomgrip", "Fineous Darkvire", "Lord Incendius", "Bael'Gar", "General Angerforge", "Golem Lord Argelmach",
		"Hurley Blackbreath", "Phalanx", "Plugger Spazzring", "Ribbly Screwspigot", "Ambassador Flamelash", "Panzor the Invincible",
		"Magmus", "Emperor Dagran Thaurissan" } },
	{ key = "lbrs", title = "Lower Blackrock Spire", art = "LoadScreenBlackrockSpire", final = { "Overlord Wyrmthalak" },
	  bosses = { "Highlord Omokk", "Shadow Hunter Vosh'gajin", "War Master Voone", "Mor Grayhoof", "Bannok Grimaxe", "Mother Smolderweb",
		"Crystal Fang", "Urok Doomhowl", "Quartermaster Zigris", "Halycon", "Gizrul the Slavener", "Ghok Bashguud", "Overlord Wyrmthalak" } },
	{ key = "ubrs", title = "Upper Blackrock Spire", art = "LoadScreenBlackrockSpire", final = { "General Drakkisath" }, max = 10,
	  bosses = { "Pyroguard Emberseer", "Solakar Flamewreath", "Jed Runewatcher", "Goraluk Anvilcrack", "Warchief Rend Blackhand",
		"Gyth", "The Beast", "Lord Valthalak", "General Drakkisath" } },
	{ key = "stratlive", title = "Stratholme (Live)", art = "LoadScreenStrathome", final = { "Balnazzar" },
	  bosses = { "Skul", "Stratholme Courier", "Hearthsinger Forresten", "The Unforgiven", "Timmy the Cruel", "Malor the Zealous",
		"Cannon Master Willey", "Archivist Galford", "Balnazzar" } },
	{ key = "stratud", title = "Stratholme (Undead)", art = "LoadScreenStrathome", final = { "Baron Rivendare" },
	  bosses = { "Magistrate Barthilas", "Stonespine", "Baroness Anastari", "Nerub'enkan", "Maleki the Pallid", "Ramstein the Gorger",
		"Baron Rivendare" } },
	{ key = "scholo", title = "Scholomance", art = "LoadScreenScholomance", final = { "Darkmaster Gandling" },
	  bosses = { "Kirtonos the Herald", "Jandice Barov", "Lord Blackwood", "Rattlegore", "Death Knight Darkreaver", "Marduk Blackpool",
		"Vectus", "Ras Frostwhisper", "Kormok", "Instructor Malicia", "Doctor Theolen Krastinov", "Lorekeeper Polkelt", "The Ravenian",
		"Lord Alexei Barov", "Lady Illucia Barov", "Darkmaster Gandling" } },
	{ key = "dme", title = "Dire Maul (East)", art = "LoadScreenDireMaul", final = { "Alzzin the Wildshaper" },
	  bosses = { "Pusillin", "Zevrim Thornhoof", "Hydrospawn", "Lethtendris", "Alzzin the Wildshaper" } },
	{ key = "dmw", title = "Dire Maul (West)", art = "LoadScreenDireMaul", final = { "Prince Tortheldrin" },
	  bosses = { "Tendris Warpwood", "Illyanna Ravenoak", "Magister Kalendris", "Tsu'zee", "Immol'thar", "Lord Hel'nurath", "Prince Tortheldrin" } },
	{ key = "dmn", title = "Dire Maul (North)", art = "LoadScreenDireMaul", final = { "King Gordok" },
	  bosses = { "Guard Mol'dar", "Stomper Kreeg", "Guard Fengus", "Guard Slip'kik", "Captain Kromcrush", "Cho'Rush the Observer", "King Gordok" } },
	{ key = "hq", title = "Hateforge Quarry", art = "LoadScreenHateforge", final = { "Har'gesh Doomcaller" },
	  bosses = { "High Foreman Bargul Blackhammer", "Engineer Figgles", "Corrosis", "Hatereaver Annihilator", "Har'gesh Doomcaller" } },
	{ key = "kc", title = "Karazhan Crypt", art = "LoadscreenKarazhanCrypt", final = { "Alarus" },
	  bosses = { "Marrowspike", "Hivaxxis", "Corpsemuncher", "Guard Captain Gort", "Archlich Enkhraz", "Commander Andreon", "Alarus" } },
	{ key = "bm", title = "The Black Morass", art = "LoadScreenCavernsTime", final = { "Antnormi", "Rotmaw" },
	  bosses = { "Chronar", "Epidamu", "Drifting Avatar of Sand", "Time-Lord Epochronos", "Mossheart", "Antnormi", "Rotmaw" } },
	{ key = "swv", title = "Stormwind Vault", art = "LoadScreenStormwindStockade", final = { "Volkan Cruelblade" },
	  bosses = { "Aszosh Grimflame", "Tham'Grarr", "Black Bride", "Damian", "Volkan Cruelblade" } },
}
D.DUNGEON = {}        -- key -> dungeon
D.DUNGEON_FINAL = {}  -- final boss name -> key
D.DUNGEON_BOSS = {}   -- any boss name -> true
for i = 1, table.getn(D.DUNGEONS) do
	local d = D.DUNGEONS[i]
	D.DUNGEON[d.key] = d
	for j = 1, table.getn(d.final) do D.DUNGEON_FINAL[d.final[j]] = d.key end
	for j = 1, table.getn(d.bosses) do D.DUNGEON_BOSS[d.bosses[j]] = true end
end
D.RUN_MIN, D.RUN_MAX = 120, 4 * 3600   -- a "run" outside this is broken (seconds)
D.GROUP_MAX = 5                        -- players in a ranked group ("max" above: UBRS allows a 10-man raid)

-- Rankings list name for instances whose zone text is short (or, for Lower
-- Karazhan Halls, whose Chronicle name isn't what players call it)
D.instanceTitle = { ["Ahn'Qiraj"] = "Temple of Ahn'Qiraj", ["Lower Tower of Karazhan"] = "Lower Karazhan Halls" }

-- what kind of realm each one is, so banter can say "N'Zoth (PvE)". Chronicle's
-- data doesn't include it; realms not listed are just called by their name.
D.realmTypes = {
	["Y'Shaarj"] = "PvP",        -- OctoWoW
	["N'Zoth"]   = "PvE",
	["C'Thun"]   = "Hardcore",
}
