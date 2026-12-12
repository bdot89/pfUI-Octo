# pfUI Octo options overhaul: plan (12 Dec 2026)

User: "far far too much ... we really need a better way at doing our menus to make them easier to navigate.
Look at Ellesmere maybe we need to overhaul and redo it." Simple mode (1.4.54) is the first step; this is the rest.

## Where we are
- 30+ sidebar sections, **107 pages, ~560 cards**, some pages with 20+ cards and their own tab rows inside.
- Three ways to sort cards on a page (card tabs, Unit Frames' own sections, plain lists), which is where the
  Simple-mode layout bugs came from.
- Settings in two places (three found and removed 12 Dec; more likely).

## The goal
Open a section, see the thing you are changing, change the basics in seconds, find the rest in one obvious place.

## The new shape

### 1. Sidebar: about 10 groups
| Group | Holds today's |
|---|---|
| Home | Home, install, profiles, UI layouts |
| Look | Scale, Text & fonts, Art, Christmas skin, Blizzard UI |
| Unit frames | Frames, cast bars, target range, click casting |
| Nameplates | Nameplates, combo points, combat text on plates |
| Action bars | Action bars, cooldown manager, GCD bar, swing timer |
| Chat & minimap | Chat, minimap, tooltip, buffs |
| Combat | Combat text, meters, threat, OctoDoTs, OctoRinse, OctoTotems, procs, consumes |
| Bags & loot | Bags, auctions, mail, auto loot, loot filter, OctoLoot, OctoLazy |
| Helpers | Quality of life, gathering, flight timer, cursor, pfQuest, ItemRack, OctoRanks, arcade |
| System | Performance, DLLs, DucielPerf, nampower, UnitXP, WeirdUtils, move frames |

Each group opens to a short list of modules (Ellesmere style: icon + name + on/off switch).

### 2. One module page, the same everywhere
1. **Header:** name, on/off switch, Reset, one line of what it does.
2. **Live preview:** the bar, frame or plate itself; click a part to jump to its settings.
3. **Basics:** 4-8 settings in a two-column grid (size, position, look, colour, on/off). No cards to open.
4. **More:** one row of tabs under the basics (like Look / Text / Colours). Only shown when asked.

No folding cards, no tabs inside tabs, no card with one setting in it.

### 3. One way to build it
- A single page builder: `Page{ title, preview, basics = {...}, more = { tab = {...} } }`.
- Today's widgets (W.Check, W.Slider, W.Dropdown, colour picker) are kept; only the page frame changes.
- Find a setting, NEW marks, profiles and saved settings stay exactly as they are (same keys, nothing lost).

### 4. One place per setting
- A test lists every saved key each page writes and fails when a key shows on two pages.

## Order of work (one release each, old pages removed as each new one lands)
1. Page builder + sidebar groups, with **Unit frames** as the first page (worst one today).
2. Nameplates.
3. Action bars, Chat & minimap.
4. Combat (biggest: combat text, meters, DoTs, Rinse, Totems).
5. Bags & loot, Helpers.
6. Look, System, Home; then the old page code and Simple mode's list go.

## Not changing
Saved variables, setting names, slash commands, the Christmas skin, previews being bright (no fills above them).

## Open questions for the user
- Are the 10 groups above right, or should some modules move?
- Keep the Simple / All switch after the overhaul, or drop it once every page is basics + More?
