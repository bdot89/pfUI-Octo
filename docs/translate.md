# Translating UpsiUI: what a translator gets

Written for Russian (25 Dec 2026). For another language change the examples and the word list at the end; the rules stay.

Each line of an `in` file: `number<TAB>file:line<TAB>where it goes<TAB>English text`.
Write an `out` file: `number<TAB>Russian text`, one line per number, EVERY number, same order, UTF-8, nothing else in the file.

- Write `-` instead of Russian when a player never reads the text in a window, tooltip or chat, or when it must stay as it is:
  code words, file / texture / event / setting names, search patterns (`^%+(%d+)`), field lists (`src spl amt`), pure debug
  or trace output, names of players, add-ons, DLLs, fonts and slash commands (names of spells,
  items, creatures and quests DO get translated: lang\RULES.md has the rules for those), text that is an English pattern the code compares with.
  When you are not sure whether a player reads it, open the source at that file:line (repo: C:\Games\OctoWoW\Interface\AddOns\UpsiUI)
  or simply translate it: an unneeded translation does no harm, a missing one does. Ordinary English words, labels, headings,
  tooltips, sentences, chat lines, error lines, quiz questions, short button texts: ALWAYS translate.
- `%s %d %.1f %%` are holes filled by the program: keep every one, as the same kind, in the same order. If Russian needs another
  order number ALL holes of the line: `%2$s ... %1$d`. Never add a hole. A plain percent sign that was `%` stays `%`, `%%` stays `%%`.
- Keep `|cffrrggbb ... |r` colour codes, `\n`, `\"`, `\\`, `|n`, `|T..|t`, slash commands (`/pfui`), key names (Shift, Ctrl, Alt) and
  spaces at the very start and end of a text exactly (a text can be a piece that is joined to others). Never use a raw line
  break or TAB inside a text; write `"` as `\"`.
- A hole %s may be a name, number or another word: phrase the Russian so grammar works for any value ("Осталось минут: %d",
  not "%d минут"). Fragments must read well when joined.
- Natural, short, modern Russian as in Russian WoW interfaces; address the player as "вы" (lower case). Labels must fit in small
  buttons: about as long as the English. Use «ё» where normal. No translator's notes. Plain full stops, no long dashes.
- WoW terms as in the official Russian client. UpsiUI, UpsiQuest, OctoWoW, DXVK, BigWigs, SuperWoW, nampower etc. stay in Latin letters.
- Do not use machine translation services or the web. You translate it yourself. Do not edit any file but your own out file.
- Terms (keep to these; "Dodge" = Уклонение, "Lock" as a button = Закрепить, "Off" = Выкл., "Skin" = Оформление, "Cooldown" = Перезарядка, "Crit" = Крит,
  "Layout" = Раскладка, "Nameplates" = Индикаторы здоровья, "Cast bar" = Полоса заклинаний, "Swing timer" = Таймер ударов, "Trinket" = Аксессуар):
Nameplates = Индикаторы здоровья | Nameplate = Индикатор имени | Unit Frames = Окна юнита | Cast bar = Полоса применения | Castbar = Панель применения | Cast bars = Полосы применения | Action bars = Панели команд | Cooldown bars = Полосы перезарядок | Cooldown = Восстановление | Cooldowns = Восстановления | Meters = Измерители | Threat = Угроза | Damage = Урон | Aggro = Агро | Buffs = Баффы | Debuffs = Дебаффы | Swing Timer = Таймер ударов | Tooltip = Подсказка | Combat text = Текст боя | Minimap = Миникарта | World map = Карта мира | Raid = Рейд | Party = Группа | Group = Группа | Focus = Фокус | Target of target = Цель цели | Mouseover = При наведении | Key Bindings = Назначение клавиш | Layout = Макет | Layouts = Раскладки | Profile = Профиль | Profiles = Профили | Settings = Настройки | Options = Опции | Window = Окно | Frame = Рамка | Frames = Рамки | Border = Рамка | Glow = Свечение | Skin = оболочка | Style = Стиль | Look = Вид | Preview = Предпросмотр | Reset = Сброс | Reload = Перезагрузить | Unlock = Разблокировать | Lock = Замок | Enable = Включить | Disabled = Отключено | On = Вкл | Off = Отключено | Show = Показать | Hide = Скрыть | Click = Щелчок | Right-click = Правый щелчок | Shift-click = Shift + щелчок | Drag = Перетаскивание | Guild = Гильдия | Loot = Добыча | Bags = Сумки | Bank = Банк | Mailbox = Почтовый ящик | Auction house = Аукцион | Quest = Задание | Quests = Задания | Totems = Тотемы | Procs = Срабатывания | Pet = Питомец | Tank = Танк | Healer = Лекарь | Rogue = Разбойник | Druid = Друид | Hunter = Охотник | Mage = Маг | Warlock = Чернокнижник | Priest = Жрец | Paladin = Паладин | Shaman = Шаман | Warrior = Воин | Energy = Энергия | Rage = Ярость | Mana = Мана | Health = Здоровье | Combo points = Приёмы в серии | Hit = Попадание | Miss = Промах | Dodge = Уклонение | Parry = Парирование | Block = Блок | Glancing = Скользящий | Interrupt = Прерв. | Stealth = Скрытность | Boss = Босс | Dungeon = Подземелье | Dungeons = Подземелья | Battleground = Поле боя | Honor = Честь | Rank = Ранг | Talents = Таланты | Spells = Заклинания | Item = Предмет | Items = Предметы | Texture = Текстура | Font = Шрифт | Outline = Контурный | Shadow = Тень | Opacity = Прозрачность | Width = Ширина | Height = Высота | Size = Размер | Scale = Масштаб | Spacing = Расстояние | Left = Слева | Right = Справа | Top = Сверху | Bottom = Снизу | Horizontal = Горизонтально | Vertical = Вертикально | Whisper = Шёпот | Chat = Чат | Leaderboards = Таблицы лидеров | Recommended = Рекомендуется | Macro = Макрос | Macros = Макросы | White list = Белый список | Black list = Чёрный список
