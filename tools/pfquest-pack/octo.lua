-- UpsiUI (24 Dec 2026): quests OctoWoW has changed since pfQuest-turtle's data were made, put over them by state.lua.
-- Only from what the game itself tells every player: the client's own record of the quests it has seen
-- (WDB\questcache.wdb) and the quest texts. Never from GM tools.
--
-- 41956-41958 were a Turtle chain ("Not Alone", "The Root of it All", "Emerald Aid"); OctoWoW uses the numbers for its
-- weekly bounties. (The hand-in is in the quest's text; he also speaks the text, so he gives them.)
return function(db)
  local q, names = db.quests.data, db.quests.enUS
  local RUNTHAK = 14392
  local function Bounty(id, item, title, objective, text)
    q[id] = { lvl = 60, min = 60, obj = { I = { item } }, start = { U = { RUNTHAK } }, ["end"] = { U = { RUNTHAK } } }
    names[id] = { T = title, O = objective, D = text }
  end
  Bounty(41956, 58306, "Bounty: Head of Highlord Bolvar Fordragon",
    "Slay Highlord Bolvar Fordragon in Stormwind Keep and bring his head to Overlord Runthak in Orgrimmar.",
    "Highlord Bolvar Fordragon commands the armies of Stormwind and drives the Alliance war effort against the Horde.")
  Bounty(41957, 58307, "Bounty: Head of King Magni Bronzebeard",
    "Slay King Magni Bronzebeard in Ironforge and bring his head to Overlord Runthak in Orgrimmar.",
    "Every rifle, blade, and cannon the Alliance turns on us is dwarven-made.")
  Bounty(41958, 58309, "Bounty: Head of Arch Druid Fandral Staghelm",
    "Slay Arch Druid Fandral Staghelm in Darnassus and bring his head to Overlord Runthak in Orgrimmar.",
    "Arch Druid Fandral Staghelm bends the Cenarion Circle to the Alliance's will.")
end
