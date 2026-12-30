# Hungarian for UpsiUI (World of Warcraft 1.12 interface add-on) and the game's own windows

Input: `number<TAB>kind<TAB>-<TAB>English`. Output: `number<TAB>Hungarian`, EVERY number, same order, UTF-8 without BOM, nothing else in the file.
Kinds: `UpsiUI` / `pfUI` / `quest helper` = the add-on's labels, tooltips and chat lines; `game` = the game's windows, messages and red errors; `emote` = what
"/bow" and the like write in the chat.

- Translate yourself: no translation services, no web, no script that swaps words. Read and write only the files you are told to.
- Write `-` only when it must stay exactly as it is: code words, file names, slash commands alone, search patterns, names of add-ons, DLLs and fonts, abbreviations
  players use in English (DPS, HP, AoE, GCD, HoT, DoT, XP), names of spells, items, creatures, NPCs, zones, dungeons. Normal labels, headings and sentences: ALWAYS translate.
- Names of spells, talents, items, creatures, zones, dungeons and battlegrounds stay English inside Hungarian sentences, with a Hungarian ending where needed (Ashenvale-ben,
  a Fireballt). The game shows them in English, so players must recognise them.
- `%s %d %.1f %c %%` are holes the program fills: keep each one, same kind, same order. When Hungarian needs another order number ALL holes of the line: `%2$s ... %1$d`.
  Never add one, never drop one. A plain `%` stays `%`, `%%` stays `%%`.
- A hole can be any name or number: never glue an ending to it. Build round it ("Célpont: %s", not "%s-t megtámadtad").
- Keep `|cffrrggbb ... |r`, `\n`, `\"`, `\\`, `|n`, `|T..|t`, `/commands`, key names (Shift, Ctrl, Alt) and spaces at the start and end exactly. No raw line break or TAB inside a
  text; write `"` as `\"`.
- Some texts are pieces glued to others ("of ", " and "): translate so the joined line still reads.
- Tone: short, natural, modern Hungarian as in games; say "te" (tegezés), the way the quests do. Labels must fit small buttons: about as long as the English. Sentence case as
  Hungarian writes it (only the first word capital). A text all in CAPITALS stays in capitals. No translator's notes, no long dashes.
- Hungarian after a number takes the singular ("5 tárgy").

Words to keep to: Settings / Options = Beállítások | Unit frame(s) = Egységkeret(ek) | Nameplate(s) = Névtábla / Névtáblák | Cast bar = Varázslósáv | Action bar(s) = Akciósáv(ok) |
Button = Gomb | Cooldown = Töltési idő | Buff / Debuff = Buff / Debuff | Aura = Aura | Meter(s) = Mérő(k) | Threat = Fenyegetés | Aggro = Aggró | Damage = Sebzés | Heal(ing) = Gyógyítás |
Swing timer = Ütésidőzítő | Tooltip = Súgóbuborék | Combat text = Harci szöveg | Combat log = Harci napló | Combat = Harc | Minimap = Minitérkép | World map = Világtérkép | Party = Csapat |
Raid = Raid | Group = Csoport | Guild = Céh | Target = Célpont | Target of target = Célpont célpontja | Focus = Fókusz | Mouseover = Egér alatti | Key binding = Billentyűparancs |
Layout = Elrendezés | Profile = Profil | Window = Ablak | Frame = Keret | Border = Szegély | Glow = Ragyogás | Skin = Felület | Look / Style = Kinézet / Stílus | Preview = Előnézet |
Reset = Visszaállítás | Reload = Újratöltés | Unlock / Lock = Feloldás / Zárolás | Enable / Disable = Bekapcsolás / Kikapcsolás | On / Off = Be / Ki | Show / Hide = Mutat / Elrejt |
Click = Kattintás | Right-click = Jobb kattintás | Drag = Húzás | Loot = Zsákmány | Bag(s) = Táska / Táskák | Bank = Bank | Mailbox / Mail = Postaláda / Levél | Auction house = Aukciósház |
Quest = Küldetés | Spell = Varázslat | Item = Tárgy | Spellbook = Varázskönyv | Totem = Totem | Pet = Kísérő | Mount = Hátas | Tank / Healer = Tank / Gyógyító | Warrior = Harcos |
Paladin = Paladin | Hunter = Vadász | Rogue = Tolvaj | Priest = Pap | Shaman = Sámán | Mage = Mágus | Warlock = Boszorkánymester | Druid = Druida | Human = Ember | Dwarf = Törpe |
Night Elf = Éjelf | Gnome = Gnóm | Orc = Ork | Undead = Élőholt | Tauren = Tauren | Troll = Troll | Goblin = Goblin | High Elf = Nemes elf | Horde = Horda | Alliance = Szövetség | Health = Életerő |
Mana = Mana | Rage = Düh | Energy = Energia | Combo points = Kombópontok | Hit = Találat | Miss = Mellé | Dodge = Kitérés | Parry = Hárítás | Block = Blokkolás | Crit(ical) = Kritikus |
Glancing = Súrolás | Resist = Ellenállás | Absorb = Elnyelés | Interrupt = Megszakítás | Stealth = Lopakodás | Boss = Főellenség | Dungeon = Kazamata | Battleground = Csatatér |
Honor = Becsület | Rank = Rang | Talent = Talentum | Texture = Textúra | Font = Betűtípus | Outline = Körvonal | Shadow = Árnyék | Opacity = Átlátszatlanság | Width / Height = Szélesség / Magasság |
Size = Méret | Scale = Méretarány | Spacing = Térköz | Left / Right / Top / Bottom = Bal / Jobb / Felül / Alul | Whisper = Suttogás | Chat = Chat | Channel = Csatorna | Macro = Makró |
Default = Alapértelmezett | None = Nincs | Always / Never = Mindig / Soha | Save / Delete = Mentés / Törlés | Close = Bezárás | Cancel = Mégse | Accept = Elfogadás | Friend = Barát | Enemy = Ellenség |
Player = Játékos | Level = Szint | Armor = Páncél | Weapon = Fegyver | Trinket = Ékszer
