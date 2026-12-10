# The old window frames (parked 10 Dec 2026)

The painted runes-and-tentacles frames round the options, talent, character, profession, spellbook and friends
windows, with their buttons, card plate, tick boxes and logos. The Christmas skin (`modules/xmas-skin.lua`,
`img/xmas`) replaced the options window's; the other windows are back to pfUI Octo's plain look.

- `modules/` the five window modules, `img/` every picture (they lived in `img/octo`), `tools/` the friends art maker.
  `tools/MakeTalentFrameArt.ps1` stays in `tools/`: it also makes the unit frames' bar art.
- Put one back: move its module to `modules/`, its pictures to `img/octo/`, add its line to `init/modules.xml` after
  `charframe.lua`, and its default (`charframe.talentart`, `charart`, `profart`, `spellart`, `friendart` = "1", the
  sizes `talentscale`, `charscale`, `spellscale` = "1", `profscale` = "0.85") to `api/config.lua`. Nothing else needs
  changing: the other files ask for `pfUI.talentart` and friends and do without them when they are missing.
- The options window's old frame and the Art > Frames tab: `git show f1fb9f8c:modules/octo-options.lua` and
  `f1fb9f8c:modules/art-options.lua`.
