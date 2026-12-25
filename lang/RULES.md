# Russian for World of Warcraft 1.12 (the OctoWoW server's own creatures, items and quests)

Input file: each line `number<TAB>kind<TAB>English`. Write the output file: `number<TAB>Russian`, EVERY number, same order, UTF-8,
nothing else in it. Work through the file in portions (about 150 names or 40 long texts), appending each portion to the output
file with a quoted heredoc (`cat >> file <<'EOF'`), so nothing is lost. At the end compare the numbers of both files and fill gaps.

- You translate it yourself: no translation services, no web, no script that swaps words. Read or write no other files than named here.
- Style: the official Russian World of Warcraft client; natural, lively Russian that keeps the speaker's tone (trolls, goblins and
  pirates talk their way). Players are addressed as the official client does ("ты" from rough folk, "вы" from polite ones).
- Names already in the game must be the same everywhere: `known.tsv` (English<TAB>Russian, 47,000 official names of zones, creatures,
  items, spells). Look up places, peoples and known characters there (grep -P "^Hyjal\t|^Gilneas" known.tsv) before inventing.
  Unknown people's names: transliterate; speaking surnames are translated as the client does (Kolkar, Brightwater -> Светлая Вода).
- kind `item`: item name, first letter capital, e.g. "Brightwater Cutlass" -> "Сабля Светлой Воды". `of the ...` lines that start small are
  the second half of an item's name: keep them small. `creature`: a person or monster (use the right gender if the name shows it).
  `title of a creature`: what stands under the name ("Leatherworking Trainer" -> "Учитель кожевничества").
- `$N` (player's name), `$C` / `$c` (class), `$R` / `$r` (race), `$B` (new line), `$g he : she;` (word for a man : a woman; e.g. `$gдруг:подруга;`),
  `%s`, `%d`, `$n`: keep each one that is there. `$N` cannot be declined, so build the sentence for that. You may add `$gон:она;` where
  Russian needs the player's gender (`$gготов:готова;`). `\n` stays `\n` (backslash n). Never put a real line break or TAB inside a text.
- No notes, no brackets with explanations. An unreadable or purely technical line (code name, "test") : write `-`.
