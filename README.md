<p align="center">
<a href="https://buymeacoffee.com/bdot89"><img src="https://img.shields.io/badge/Buy%20me%20a%20coffee-support%20our%20projects-FFDD00?style=for-the-badge&amp;logo=buymeacoffee&amp;logoColor=black&amp;labelColor=FFDD00" alt="Buy me a coffee: support our projects" height="42"></a><br>
<b>Free, and staying free.</b> If it makes your game better, a coffee keeps the updates coming ❤️
</p>

<p align="center"><img src="https://raw.githubusercontent.com/bdot89/pfUI-Octo/octo/docs/banner.png" alt="UpsiUI for OctoWoW" width="100%"></p>

<h1 align="center">🐙 UpsiUI for OctoWoW</h1>
<p align="center"><b>Fast. Stable. Tested.</b><br>Your whole interface in one addon, built with the OctoWoW community. 💙<br>Formerly <b>pfUI Octo</b>: same add-on, same author, your settings stay. Based on <a href="https://github.com/shagu/pfUI">pfUI</a> by Shagu.</p>

<p align="center">
<a href="https://github.com/bdot89/UpsiUI/releases/latest/download/UpsiUI.zip"><b>⬇️ Download UpsiUI (ZIP)</b></a> &nbsp;·&nbsp;
<a href="https://bdot89.github.io/UpsiUI/"><b>🏠 Home page with pictures</b></a> &nbsp;·&nbsp;
<a href="#%EF%B8%8F-fresh-install-step-by-step"><b>🛠️ Fresh install</b></a> &nbsp;·&nbsp;
<a href="https://github.com/bdot89/UpsiUI/releases"><b>📜 What's new</b></a> &nbsp;·&nbsp;
💬 Discord: <b>benito9295</b>
</p>

> [!CAUTION]
> ## 📁 The folder must be called `UpsiUI`
> ✅ `Interface\AddOns\UpsiUI` &nbsp;&nbsp; (✅ `pfUI`, if you have it from before) &nbsp;&nbsp; ❌ `Interface\AddOns\UpsiUI-octo` / `UpsiUI-main`
> GitHub's green **Code → Download ZIP** names it `UpsiUI-octo`: rename it to **`UpsiUI`**, or the game won't load it (OctoLauncher says "Missing .toc file"). The ZIP from **Releases** is already right.

## ⚡ Built for the biggest fights

This version is about two things: **speed and stability**. We built the worst fight we could, measured it, and made UpsiUI cheaper round after round, without changing how anything works.

| | | |
|---|---|---|
| **39 → 18 ms** | UpsiUI's own cost per frame | 40 players (39 of them bots) against 100 mobs in the real game, up to 140 nameplates on screen |
| **12 → 19 FPS** | in that same fight | the worst pull we could build, not normal play |
| **−64%** | throwaway memory | in a simulated 40-player fight (776 → 280 KB a second), so fewer stutters |
| **160 → 27** | scripts on every frame | the rest now sleep until there is something to do |
| **~50 MB** | less memory | UpsiQuest reads its data only when needed, unused languages are let go |
| **−95%** | meter garbage | from the damage meters in a raid fight |

- 🔇 What you switch off isn't loaded at all.
- 🎆 The costliest effects go down inside raids and come back when you leave.
- 🚀 **Best FPS for your PC** (Settings → Performance) checks your computer and sets the game up for it.

## 🤖 Tested in raids full of bots

- **🤖 Raids with bots:** On our private test server, one of us and 39 bots fought 100 mobs again and again. After every round we looked at what cost the most, fixed it and went back in.
- **🧪 A fight simulator:** 1,000 mobs, 3 bosses, two full raids and 20 tanks at once, far beyond anything the game will throw at you. It shows what breaks first.
- **✅ 9,000 automatic checks:** They open every options page, press the buttons, run fights and look for errors. All of them must pass before a version goes out.
- **🛟 Built not to crash:** Crash reports from players were traced to their cause and guarded against. The memory clean-up waits until the fight is over.
- **💾 Your setup is safe:** Your screen is saved before a layout replaces it, so you can always go back. New extras stay off until you pick them.
- **📈 Check it yourself:** `/upsiperf` shows live numbers, `/upsiperf check` tells you which add-on slows your game down.

## 💙 Built with the community

| **~300 hours** | **60 days** | **1,100** | **361** | **35** |
|:---:|:---:|:---:|:---:|:---:|
| of work since 19 October | with work on UpsiUI, out of 67 | saved changes | releases | players named in our patch notes |

You find the bugs, bring the ideas and try every new version, sometimes minutes after it is out. Many of the best parts of UpsiUI began as a message on Discord. **We love this community. Thank you!**

Thank you JCriterio, FilotiKilla, Big Ouwl, Javelin, Lobo, Bread, Deathanu, Wolfahrt, Tripd, Andayko, Morlitanan, Antimuggles, Džiovanis, Fqte, Raymon, Lurtzimus, Initial D, Snijah, Reddie, Rcee, Nyctanassa, Lo5t1ncyb3r, Lev, Keeyn, Gimnir, Ervi, Ric, Khijazi, Origummy, Anasterian, exotico, mechanism, tuki, dennis and vibraloop, and everyone else who plays with it.

## 🔗 Which link is which

> **Have it in OctoLauncher as `pfUI` already?** Nothing to do: **Check for updates** brings UpsiUI, in the folder you have. The old address keeps getting every update. The [Octo Installer](https://github.com/bdot89/OctoInstaller) can give the folder its new name, settings included.

| | Link | What it's for |
|---|---|---|
| ⬇️ **Download (ZIP)** | [UpsiUI.zip](https://github.com/bdot89/UpsiUI/releases/latest/download/UpsiUI.zip) | The newest version. Unzip, put the **UpsiUI** folder in `Interface\AddOns`. |
| 🚀 **OctoLauncher link** | `https://github.com/bdot89/UpsiUI` | Paste it in OctoLauncher: **Addons → Add custom git addon**. It installs **and updates** UpsiUI. |
| 🪄 **Octo Installer** | [github.com/bdot89/OctoInstaller](https://github.com/bdot89/OctoInstaller) | DLLs and add-ons, installed and updated. |
| 🏠 **Home page** | [bdot89.github.io/UpsiUI](https://bdot89.github.io/UpsiUI/) | Every feature with pictures. |
| 📜 **What's new** | [Releases](https://github.com/bdot89/UpsiUI/releases) | Every version and what changed. |
| 🧩 **Original pfUI** | [github.com/shagu/pfUI](https://github.com/shagu/pfUI) | Shagu's pfUI, which UpsiUI is built on. Your pfUI settings keep working. |

## 🛠️ Fresh install, step by step

Coming from pfUI Octo (the old name) or an older version? **Your settings are kept.**

1. **Close the game.** Add-ons and DLLs are only read when the game starts.
2. **Leave an old `pfUI` folder where it is for now:** it hands your settings over. Log in once with both folders, press **Reload now**, and everything runs from UpsiUI. Delete `pfUI` when all your characters have been in.
3. **Get UpsiUI**, one of two ways:
   - 🚀 **OctoLauncher (easiest, updates itself):** **Addons → Add custom git addon** → paste `https://github.com/bdot89/UpsiUI` → **Check for updates** keeps it current.
   - ⬇️ **ZIP:** [download UpsiUI.zip](https://github.com/bdot89/UpsiUI/releases/latest/download/UpsiUI.zip), right-click → **Extract All**, put the **UpsiUI** folder in `OctoWoW\Interface\AddOns`.
     > ❗ OctoLauncher's own list has a *different* pfUI under the same name: don't press **Update** on a ZIP install.
4. **Install or update your DLLs:** run [Octo Installer](https://github.com/bdot89/OctoInstaller) (or **`Install UpsiUI DLLs.bat`** in the UpsiUI folder). It fetches **ClassicAPI, SuperWoW, nampower 5 and UnitXP_SP3** from their authors, checks each one, backs up the old ones and updates `dlls.txt`. "Windows protected your PC": **More info → Run anyway**. Everything works without DLLs; you just get more with them.
5. **Want boss timers? Add BigWigs** *(optional)*: install BigWigs for OctoWoW the usual way. UpsiUI finds it: `/upsiui` → **BigWigs**, pick a profile for your role, done.
6. **Play!** 🎮 Start the game from **OctoLauncher**. A short wizard picks your look; `/upsiui` opens the options, `/moveui` moves frames. Gold **NEW** marks show what's new.

## 🗑️ Drop these add-ons: UpsiUI does it all

Everything below is **built in**, in one options window (`/upsiui`), and each part has an **on/off switch** - switched off, it isn't even loaded. The **About** page in game lists the ones you still have on.

| UpsiUI part | Replaces | |
|---|---|---|
| 🎲 **OctoLazy** | _LazyPig | Need / Greed / Pass **by your own rules**, invites, summons, battlegrounds |
| 💰 **Auto Loot + Loot filter** | AutoAreaLoot | Loots every corpse around you, takes what you want |
| ⛏️ **Gathering** | gathering finders | The nearest herbs, ore, fish and chests with **arrows and distances** |
| 🦅 **Flights, boats & zeppelins** | flight and transport timers | Every flight timed, every boat and zeppelin on the map |
| 🏦 **Auctions & Mail** | aux, Auctionator, Postal, TurtleMail | Every page at once, **Collect all** that never stalls |
| 🩸 **OctoDoTs** | Cursive | Every enemy with its DoTs and real timers |
| 💧 **OctoRinse** | UpsiRinse / Rinse / Decursive | One-key decursing, per-boss lists |
| 🗿 **OctoTotems** | Call of Elements | Totem bars, sets, timers |
| 🧩 **SCRM** | SuperCleveRoidMacros | Conditional macros |
| ⏳ **CoolDownManager** | cooldown bars | Bars that fill themselves, glows when ready |
| 🧪 **OctoConsumes** | consume trackers | What's missing, one key to put it on |
| 🧭 **UpsiQuest** / 📖 **OctoLoot** | pfQuest, Questie, Atlas | Quests on the map, every boss's loot |
| 📊 **Meters + Threat** | Details!, DPSMate, ShaguDPS, KTM, TWThreat | Up to 6 windows, every spell, target and death |
| 💥 **Combat Text** | SCT, MSBT | Five areas you place yourself |
| 🎯 **Nameplates** | ShaguPlates | Plater-style plates: auras, casts, threat colours |
| 🛡️ **ItemRack** | ItemRack, Outfitter | Instant gear swaps, trinket queue, talent specs |
| ⏱️ **Swing Timer** | SP_SwingTimer | Main hand, off hand, ranged, parry haste |
| 🎒 **Bags** | Bagnon, OneBag, Bagshui | One window, categories, one-click sorting |
| 📈 **Character stats** | BetterCharacterStats | Every stat on the character window |
| 🎨 **Custom media** | pfUI-CustomMedia | 400+ bar textures, 70+ fonts, gryphons |

## 🧰 Everything it does

<img src="https://raw.githubusercontent.com/bdot89/pfUI-Octo/octo/docs/features.png" alt="Everything inside UpsiUI" width="100%">

The whole list. Nearly every part has its own on/off switch.

<details><summary>⚔️ <b>Raid and combat</b></summary>

- **Damage meters and threat:** Up to 6 windows, every spell and death
- **Raid, party and unit frames:** With click casting and heal prediction
- **Nameplates:** Auras, casts and threat colours
- **Combat text:** In areas you place yourself
- **Swing timer and GCD bar:** Main hand, off hand and ranged
- **OctoDoTs:** Every enemy with your DoTs, real timers
- **BigWigs in the menu:** Profiles per role and raid tools
- **World boss timers:** Shared with your guild only

</details>
<details><summary>🧙 <b>Your class</b></summary>

- **Cooldown bars:** Fill themselves and glow when ready
- **OctoProcs:** Big alerts the moment a proc is up
- **SuperCleveRoidMacros:** Conditional macros, built in
- **OctoRinse:** One key to decurse, lists per boss
- **OctoTotems:** Totem bars, sets, timers, smart heals
- **ItemRack:** Gear sets, trinket queue, automatic swaps
- **Talent specs and planner:** Plan a build, switch between specs
- **OctoConsumes:** Shows what's missing before the pull

</details>
<details><summary>💰 <b>Loot, gold and mail</b></summary>

- **Auto Loot:** Every corpse around you, with a filter
- **OctoLazy:** Need, Greed or Pass by your own rules
- **Mail:** Collect all that never stalls, mass send
- **Auction house:** Searches every page, remembers prices
- **Bags and bank:** One window, categories, one-click sorting
- **Sell prices, auto sell, auto repair:** Greys sold and gear fixed at the vendor
- **Professions:** Missing recipes and the profit of a craft
- **Enchant requests:** Finds people in chat who need your enchants

</details>
<details><summary>🧭 <b>World and quests</b></summary>

- **UpsiQuest:** Quests, mobs and items on the map
- **OctoLoot:** Every boss, its drops and a wishlist
- **Dungeon and raid quests:** 2,400+ instance quests with their chains
- **Gathering:** Arrows to herbs, ore, fish and chests
- **Flights, boats and zeppelins:** Timed, and shown on the map
- **World buff countdowns:** See when the next buff lands
- **Minimap and world map:** Your own shape, borders and pins
- **Adverts window:** Groups, trade and guilds from chat, sorted

</details>
<details><summary>✨ <b>Quality of life</b></summary>

- **Auto attack:** Starts in reach, never breaks a sheep
- **Invites, summons, battlegrounds:** Accepted by your rules
- **Chat designs:** Raid chat, whispers, history and copy
- **Tooltips:** As much or as little as you like
- **Honor and character stats:** Every number on the character window
- **Cursor, crosshair, target range:** Find your mouse, know your distance
- **Leaderboards and OctoRanks:** Your realm's best players, your best runs
- **OctoArcade:** A quiz and aim trainer for long flights

</details>
<details><summary>🎨 <b>Make it yours</b></summary>

- **66 PvP layouts:** ten freestyle ones and two for every spec, for arenas and for battlegrounds
- **64 ready-made layouts:** For every class and spec, one click
- **Share your layout:** Live, in game, to everyone on your realm
- **Move any frame:** Drag, snap, resize, right-click for options
- **Themes and window skins:** A whole new look in one click
- **Art, textures and fonts:** 400+ bar textures and 70+ fonts
- **Demo mode:** A fake raid to set up your frames alone
- **Skins for other add-ons:** Point at a window and it matches
- **8 languages:** All of UpsiUI in Russian and Hungarian

</details>

## 🌟 Take a look

<img src="https://raw.githubusercontent.com/bdot89/pfUI-Octo/octo/docs/u-layoutmode.jpg" alt="Layout mode" width="100%">

**🧭 Layout mode (`/moveui`):** every frame gets a box on a grid. Drag it, resize it with the wheel, **right-click it for its options**.

| | |
|---|---|
| <img src="https://raw.githubusercontent.com/bdot89/pfUI-Octo/octo/docs/u-home.jpg" alt="Home"><br>🏠 **Home**: quick setup and first steps | <img src="https://raw.githubusercontent.com/bdot89/pfUI-Octo/octo/docs/u-performance.jpg" alt="Performance"><br>⚡ **Performance**: checks your PC, one-click setup |
| <img src="https://raw.githubusercontent.com/bdot89/pfUI-Octo/octo/docs/u-raidsettings.jpg" alt="Raid settings"><br>🐉 **Raid settings**: lighter when you walk into a raid | <img src="https://raw.githubusercontent.com/bdot89/pfUI-Octo/octo/docs/u-qol.jpg" alt="Quality of Life"><br>✨ **Quality of Life**: auto attack, quiver, world buffs |
| <img src="https://raw.githubusercontent.com/bdot89/pfUI-Octo/octo/docs/u-layouts.jpg" alt="Ready-made layouts"><br>🎨 **Ready-made layouts**: 64 of them, one click, your own screen saved first | <img src="https://raw.githubusercontent.com/bdot89/pfUI-Octo/octo/docs/u-unitframes.jpg" alt="Unit frames"><br>🧍 **Unit frames**: pick a look, then change any part |
| <img src="https://raw.githubusercontent.com/bdot89/pfUI-Octo/octo/docs/u-rightclick.jpg" alt="Right-click anything"><br>🖱️ **Right-click anything**: all its options in one menu | <img src="https://raw.githubusercontent.com/bdot89/pfUI-Octo/octo/docs/u-nameplates.jpg" alt="Nameplates"><br>🎯 **Nameplates**: auras, casts, threat colours |
| <img src="https://raw.githubusercontent.com/bdot89/pfUI-Octo/octo/docs/u-cdm.jpg" alt="CoolDownManager"><br>⏳ **CoolDownManager**: cooldown bars that fill themselves | <img src="https://raw.githubusercontent.com/bdot89/pfUI-Octo/octo/docs/u-actionbars.jpg" alt="Action bars"><br>⚔️ **Action bars**: looks, glows, paging, gryphons |
| <img src="https://raw.githubusercontent.com/bdot89/pfUI-Octo/octo/docs/u-bigwigs.jpg" alt="BigWigs in the menu"><br>🐲 **BigWigs in the menu**: profiles per role, raid tools | <img src="https://raw.githubusercontent.com/bdot89/pfUI-Octo/octo/docs/n-bigwigs-ground.jpg" alt="Danger areas"><br>⭕ **Danger areas**: drawn on the ground |
| <img src="https://raw.githubusercontent.com/bdot89/pfUI-Octo/octo/docs/u-meters.jpg" alt="Meters and threat"><br>📊 **Meters and threat**: up to 6 windows | <img src="https://raw.githubusercontent.com/bdot89/pfUI-Octo/octo/docs/u-combattext.jpg" alt="Combat text"><br>💥 **Combat text**: areas you place yourself |
| <img src="https://raw.githubusercontent.com/bdot89/pfUI-Octo/octo/docs/u-octodots.jpg" alt="OctoDoTs"><br>🩸 **OctoDoTs**: every enemy, real timers | <img src="https://raw.githubusercontent.com/bdot89/pfUI-Octo/octo/docs/u-octorinse.jpg" alt="OctoRinse"><br>💧 **OctoRinse**: one key to decurse |
| <img src="https://raw.githubusercontent.com/bdot89/pfUI-Octo/octo/docs/u-octototems.jpg" alt="OctoTotems"><br>🗿 **OctoTotems**: bars, sets, timers | <img src="https://raw.githubusercontent.com/bdot89/pfUI-Octo/octo/docs/u-swing.jpg" alt="Swing timer"><br>⏱️ **Swing timer**: main hand, off hand, ranged |
| <img src="https://raw.githubusercontent.com/bdot89/pfUI-Octo/octo/docs/u-consumes.jpg" alt="OctoConsumes"><br>🧪 **OctoConsumes**: never pull without your flask | <img src="https://raw.githubusercontent.com/bdot89/pfUI-Octo/octo/docs/u-itemrack.jpg" alt="ItemRack"><br>🛡️ **ItemRack**: sets, trinkets, specs |
| <img src="https://raw.githubusercontent.com/bdot89/pfUI-Octo/octo/docs/u-octolazy.jpg" alt="OctoLazy"><br>🎲 **OctoLazy**: rolls your way | <img src="https://raw.githubusercontent.com/bdot89/pfUI-Octo/octo/docs/u-bags.jpg" alt="Bags, Auto Loot, loot filter"><br>🎒 **Bags and loot filter**: one window, sorted |
| <img src="https://raw.githubusercontent.com/bdot89/pfUI-Octo/octo/docs/u-autoloot.jpg" alt="Auto Loot"><br>💰 **Auto Loot**: every corpse, one key or none | <img src="https://raw.githubusercontent.com/bdot89/pfUI-Octo/octo/docs/u-mail.jpg" alt="Mail"><br>📬 **Mail**: Collect all that never stalls |
| <img src="https://raw.githubusercontent.com/bdot89/pfUI-Octo/octo/docs/u-auctions.jpg" alt="Auctions"><br>🏦 **Auctions**: every page at once, prices remembered | <img src="https://raw.githubusercontent.com/bdot89/pfUI-Octo/octo/docs/u-octoloot.jpg" alt="OctoLoot"><br>📖 **OctoLoot**: every boss and its drops |
| <img src="https://raw.githubusercontent.com/bdot89/pfUI-Octo/octo/docs/u-upsiquest.jpg" alt="UpsiQuest"><br>🧭 **UpsiQuest**: quests on the map | <img src="https://raw.githubusercontent.com/bdot89/pfUI-Octo/octo/docs/n-worldmap.jpg" alt="World map"><br>🌍 **World map**: revealed, with every pin |
| <img src="https://raw.githubusercontent.com/bdot89/pfUI-Octo/octo/docs/u-minimap.jpg" alt="Minimap and buffs"><br>🗺️ **Minimap and buffs**: your shape, your borders | <img src="https://raw.githubusercontent.com/bdot89/pfUI-Octo/octo/docs/u-chat.jpg" alt="Chat and panels"><br>💬 **Chat and panels**: designs, whispers, raid chat |
| <img src="https://raw.githubusercontent.com/bdot89/pfUI-Octo/octo/docs/u-tooltip.jpg" alt="Tooltip"><br>🪟 **Tooltip**: as much or as little as you like | <img src="https://raw.githubusercontent.com/bdot89/pfUI-Octo/octo/docs/u-boards.jpg" alt="OctoBoards"><br>🏆 **OctoBoards**: the best of every realm this week |
| <img src="https://raw.githubusercontent.com/bdot89/pfUI-Octo/octo/docs/n-playercard.jpg" alt="Player cards"><br>🪪 **Player cards**: your own numbers | <img src="https://raw.githubusercontent.com/bdot89/pfUI-Octo/octo/docs/u-arcade.jpg" alt="OctoArcade"><br>🎮 **OctoArcade**: quiz and aim trainer |
| <img src="https://raw.githubusercontent.com/bdot89/pfUI-Octo/octo/docs/u-scrm.jpg" alt="SuperCleveRoidMacros"><br>🧩 **SuperCleveRoidMacros**: conditional macros built in | <img src="https://raw.githubusercontent.com/bdot89/pfUI-Octo/octo/docs/u-blizzard.jpg" alt="Blizzard UI"><br>🧱 **Blizzard UI**: keep any part of the original |
| <img src="https://raw.githubusercontent.com/bdot89/pfUI-Octo/octo/docs/u-demo.jpg" alt="Demo mode"><br>🎬 **Demo mode**: a fake raid to set up your frames | <img src="https://raw.githubusercontent.com/bdot89/pfUI-Octo/octo/docs/u-about.jpg" alt="About"><br>🐙 **About**: versions, links, what you can drop |

## 🔌 The DLLs: what they add

All optional: UpsiUI works without them.

| DLL | What it adds |
|---|---|
| 🧬 **ClassicAPI** | Instant gear swaps and sorting, real focus, "can't interrupt" cast bars, DoT timers, Auto Loot, the profiler, item counts |
| 🦸 **SuperWoW** | Focus by GUID, `/upsicast` mouseover casting, enemy cast bars, real casts for meters and the swing timer |
| 🚀 **nampower** | Your queued spell on the cast bar, casts for combat text and meters |
| 📏 **UnitXP_SP3** | Exact distances and line of sight, plus the Settings > UnitXP page: camera, nameplates, weather, targeting keys and a frame rate cap |
| 🏦 **AuctionQueryThrottle** *(optional extra)* | Auction searches without the game's 5-second wait |

## ⌨️ Commands

| | |
|---|---|
| `/upsiui` or `/pfui` | the options window |
| `/moveui` | layout mode: move, size, snap, hide |
| `/lazy` | OctoLazy (roll rules, invites, battlegrounds) |
| `/dot` | OctoDoTs (`/dot cast <spell>` for multi-DoT macros) |
| `/autoattack` | auto attack: `on`, `off`, or a key of your own |
| `/octoloot`, `/boards`, `/bosses`, `/adverts` | loot browser, leaderboards, world boss timers, adverts from chat |
| `/autoloot`, `/gather`, `/flight`, `/transports` | Auto Loot, gathering, flight timer, boats & zeppelins |
| `/cdm`, `/consumes`, `/gear` | cooldown bars, consumables, gear sets |
| `/layout [name]` | next UI layout, or the one you name |
| `/keymap`, `/sct` | the Key Map, combat text |
| `/upsiperf` | performance numbers (`on`, `off`, `reset`, `clean`) |
| `/export`, `/import`, `/upsishare` | share your whole setup |
| `/upsiskin` | give the add-on window under the mouse UpsiUI's look (`list`, `pick`, or a window name) |
| `/upsitheme` | open Themes, or put a theme on: `octo`, `soft`, `sharp`, `parchment`, `neon`, `pfui` or one of yours |

## 📜 New in 2.7.0

- 🪓 **Proc check: clearer, better looking, and it catches every weapon proc now.** It was missing damage procs because of how it looked spell names up — fixed, so axe procs like **Decapitate** show up reliably (there's a built-in list of known procs too). Click a proc and the panel now **leads with the answer** — a big, plain **"Internal cooldown → 2.0s"** (or "need a few more procs" when it's too early to tell). Buffs you *cast yourself* (Battle Shout, auras, seals…) no longer clutter the list. Tidier window: gold title, lined-up columns, clearer rows.
- 📊 **Save a run and compare gear setups.** Watch a proc, press **Save** and name it ("With Ring"), swap gear, and Save again. Hit **Compare** to see one proc lined up across *Now* and every saved setup — **green means it procs more per minute**. Great for answering "does this actually proc more with that item?". Saved per character, survives a reload. Thank you, Ire!

## 📜 New in 2.6.0

- 🪓 **Proc check now catches damage procs too, and shows everything about a proc.** Before, it only found procs that put a *buff* on you (Crusader and the like). Now it also reads the combat log for weapon procs that just deal damage and leave no buff — like a **Decapitate** axe proc — by spotting your own hits from spells that aren't in your spellbook. Click any proc in the list to see **all** its numbers: fires, procs per minute, internal cooldown (shortest gap), longest and average gap, and — for a damage proc — total damage, average hit, biggest and smallest hit, crit rate and last hit. It still sleeps until you press Watch and keeps no list of every hit, so it costs nothing the rest of the time. Open it from **Quality of Life**, or type **/upsiproc**. Thank you, Ire!

## 📜 New in 2.5.0

**New files: close the game completely, then start it again.**

- 🐉 **Rare mob tracker.** Finds rare mobs near you and helps you farm them. It reads the rare list that's already inside UpsiQuest — every rare on the server, the custom ones too — so there's nothing to set up. When one is near it warns you on screen, plays a sound, puts a raid marker on it for your group, pins its spots on the map and points an arrow at the nearest one; it also counts down respawns after a kill. And with **Data sharing** on it pools sightings and kills with the whole realm (and our roaming bots), so the list shows when a rare was **last killed and when it's due — live**, not just your own. Full control in **Quality of Life > Rare Tracker**, or type **/rares**. Already using UpsiUI? Switch it on there. Thank you, Fqte!
- ⚙️ **One place for every DLL setting.** A new **DLLs** area in Quality of Life gathers everything SuperWoW, ClassicAPI, UnitXP, nampower and the gamepad can do — in our own sliders and tabs, with a row only for what your DLLs actually support. Includes coloured **target rings on the ground** and coloured **minimap dots**.
- 🎨 **BigWigs colours and settings in our style.** Set BigWigs' bar and warning colours and its options from inside UpsiUI, themed to match.
- ⚔️ **Don't have OctoBG? A page now shows what you're missing** and three ways to install it, right where the OctoBG tab would be.
- 🗡️ **Damage meter: Power Overwhelming no longer inflates your DPS.** For Demonology warlocks, the damage Power Overwhelming does to your *own pet* was being counted as your damage, so your meter read higher than logs and other players'. Damage to your own pet (or yourself) now counts as friendly fire, not your damage — your numbers line up again. Thank you, Tom!
- ⌨️ **Accept and decline quests with a key.** Set keys for **Accept quest** and **Decline / close quest** in the game's Key Bindings, under UpsiUI — handy if clicking the dialogue is hard on your hands. Thank you, JCriterio!

## 📜 New in 2.4.0

- 🪓 **Proc check: find a weapon's internal cooldown.** A new tool for working out how often a weapon proc can really fire. Press **Watch**, hit a level 60 dummy for a few minutes, and it shows each proc's fires, how many a minute, and the shortest gap between two procs — which is about the internal cooldown. Open it from **Quality of Life**, or type **/upsiproc**. It stays asleep until you press Watch and keeps no list of every proc, so it costs nothing the rest of the time. Thank you, Ire!

## 📜 New in 2.3.5

- 🎯 **Combo points no longer hide behind the dragon.** On the crest and dragon target-frame designs, your combo points were drawn behind the artwork on the right of the frame, so they were hard to see. They now sit on top and stay readable. Thank you, Wolfahrt!

## 📜 New in 2.3.4

- 🔇 **Totemic Recall no longer blows your ears out.** UpsiUI thought all your totems had been destroyed and played the raid warning for each one at the same time. A recall is now quiet, and totems that really are destroyed together make one sound instead of up to four. The sound switch is in OctoTotems > Timers & alerts. Thank you, Pellesnosk!
- ⌨️ **Setting a key right after typing a name works.** While the cursor was still in a text box, such as the name of a totem set, the key you pressed went in there. Clicking a key button now leaves the text box first, in the key bindings window too.

## 📜 New in 2.3.3

- 🌍 **The chat translator really works now.** The DLL that Octo Installer gave you until now could not use our translation server, so nothing was ever translated. Open Octo Installer (3.8.0 or newer), tick **Chat translator**, press Install and start the game again. Then turn it on in Chat > Translator. That page now explains how it works, and tells you if you still have the old DLL. Thank you, Apollyx!
- 💬 **Hungarian the way players write it:** slang, short forms, typos and missing accents are understood much better, in whispers too. Whispers are private, so they are only translated after you tick **Whispers** on that page.
- 📖 **Quest goals in tooltips are translated right away.** In Hungarian and Russian they stayed English until you opened a quest or your quest log. What gets translated is your choice: Settings > General > **What to translate**, or the language button at the bottom of the options window.

## 📜 New in 2.3.2

- 🌍 **Online number and server time in the options window:** the number is now refreshed every minute instead of every five, and the time is the server's real time, no longer 12 hours off on Kalimdor.
- 🏷️ **Nameplates: "Overlap - no jumping" works again.** SuperWoW and ClassicAPI can move the plates apart by themselves, which got in its way. The switch now controls those too, switching it off makes the plates move apart again, and it shows what your plates really do. Thank you, Khijazi!

## 📜 New in 2.3.1

- 💬 **Chat squashed or starting halfway up the window: real cause found.** The game itself kept moving the bottom of the chat window up, as if its own action bars were still there. It no longer touches UpsiUI's chat, and if anything else moves it, UpsiUI puts it back. Thank you, Not!
- ⛵ **Boats and other rides learn their time:** rides you get from an NPC, such as the Darkshore boat to Icepoint Rock, are timed the first time. From then on the bar shows where you are going and how long is left. Thank you, LockStar!
- 🏦 **Clearer item counts:** when several of your characters have an item, your own line now has your name on it too, with everybody's total underneath.
- 😌 **Easy on the eyes:** one switch on the Home page, **No flashing or moving**, hides the NEW marks and stops every moving glow, light and flame in the options window. Thank you, reksiu!
- 👥 **Friend groups:** sort your friends list into your own groups, such as Raiders or PvP. Right-click a friend > **Move to group**. Click a heading to fold it, right-click it to rename, move or remove it. Already using UpsiUI? Switch it on in Quality of Life > **Friend groups**. Thank you, Bread!

## 📜 New in 2.3.0

**New files: close the game completely, then start it again.**

- 📜 **Mail history:** a new **History** tab in the mailbox lists what you sent, received and sent back in the last seven days, with items, gold, postage and C.O.D. costs. Search by name, item or subject. It stays on your PC. Already using UpsiUI? Switch it on from the History tab.
- 💰 **C.O.D. rules:** block or allow a sender right on the letter, and a blocked sender is never paid. Optional: block C.O.D. from strangers (your own characters, friends and guild can still be let through), and ask before paying. All on the Mail page.
- 🤝 **Thank you, Apollyx!** Mail history and C.O.D. rules: Powered by Postie · Created by Apollyx (https://octowow.st/git/vibraloop/Postie-1.12). Want the whole Postie mailbox instead? Tick it in Octo Installer; UpsiUI's own steps aside.

## 📜 New in 2.2.0

**New files: close the game completely, then start it again.** Playing in Hungarian and updating with OctoLauncher only? Close the game and double-click **`Add languages.bat`** in the folder `Interface\AddOns\UpsiUI` once. Octo Installer does it for you.

- 🇭🇺 **UpsiUI in Hungarian:** options, windows, tooltips, the game's own windows, and quest titles, goals and descriptions. The quests are translated by **vibraloop**, thank you! Pick it in Settings > General. Names of items, spells, creatures and places stay in English. Hand-in texts, NPC talk, books and spell descriptions are still English for now. Seen something odd? Tell us.
- 💬 **Chat translator in Hungarian too:** to and from English, Russian and Chinese (Chat > Translator, off until you turn it on).
- 📬 **Postie works beside UpsiUI:** when the mail add-on Postie by Apollyx is switched on, UpsiUI's own mailbox steps aside by itself. Octo Installer 3.7.0 has Postie as an optional tick.

## 📜 New in 2.1.13

No new files since 2.1.0: `/reload` is enough. Coming from an older version, close the game completely first.

- 💬 **Chat starting halfway up the window:** the likely cause is empty messages, which take up lines you cannot see, so they are left out now. If it still happens to you, type `/upsichat` and send a picture of what it says (thanks Not and Barbeque_Squirrel).
- 🩹 **Error when opening First Aid or another profession:** the window could stop with an error in `Blizzard_TradeSkillUI.lua`; it should open normally now (thanks Лев).

## 📜 New in 2.1.12

No new files since 2.1.0: `/reload` is enough. Coming from an older version, close the game completely first.

- 🛑 **Crash warning for a very long view distance:** launchers and tweaks can set the view distance above 777, the most the game was made for, and then it can crash with error #132. UpsiUI now tells you soon after login and sets it back to 777 with one click; it is also listed under Settings > Performance (thanks Lobo and brues).

## 📜 New in 2.1.11

No new files since 2.1.0: `/reload` is enough. Coming from an older version, close the game completely first.

- ✉️ **Mark mails:** tick mails in the inbox (or Ctrl + click them, Shift + click a box for a whole range), then take, return or delete only the marked ones with the buttons under the list. A mail that cannot go keeps its mark and says why, and the rest carry on.
- 📚 **A separate pfQuest beside UpsiUI:** UpsiUI now tells you once when a separate pfQuest is switched on as well, also when other add-ons (pfExtend for example) need it, and offers to switch them off together so the built-in UpsiQuest takes over. That can free a lot of memory. `/upsimem` says whose it is (thanks vibraloop).

## 📜 New in 2.1.10

No new files since 2.1.0: `/reload` is enough. Coming from an older version, close the game completely first.

- 🔎 **Smoother raids next to ShaguScan:** ShaguScan remembers every unit it ever meets and goes through all of them twice a second, more and more the longer you play. UpsiUI now takes units that have been gone for two minutes off that list. Without ShaguScan nothing runs (thanks Keenhoof).
- 📋 **Better raid recorder:** `/upsiperf raid` now writes down what every add-on cost in a fight and how much memory it holds, explains the slow moments of the first fight too, and no longer fills up with many frames of the same kind.
- ⚔️ **Swing timer with your exact attack speed:** Swing Timer > Text > "Time as" can show 1.42 / 2.63, the time left and your attack speed right now (thanks Clank).
- 👤 **Character and inspect window:** the coloured line no longer runs through the guild's name (thanks Clank).

## 📜 New in 2.1.9

No new files since 2.1.0: `/reload` is enough. Coming from an older version, close the game completely first.

- 🎒 **Micro menu and bag bar, any shape:** each can be one column, one row or as many rows as you like, and the bag bar can show your main bag only, or the main bag and the key ring (Action Bars > Bars > Micro menu & bag bar). Nothing changes until you pick something (thanks LockStar).

## 📜 New in 2.1.8

No new files since 2.1.0: `/reload` is enough. Coming from an older version, close the game completely first.

- ❗ **Quest marks on nameplates:** they now sit beside the health bar for everybody, at the same place on every nameplate. The arrow on your target moves outside the mark. Want them by the name again? Nameplates > Extras > Quests, "Quest mark beside" (thanks Morlitanan).
- 🧲 **Move Frames:** a frame you had hidden and brought back can be moved again at once, without a `/reload`. It was the experience and reputation bars that showed it (thanks LockStar).

## 📜 New in 2.1.7

No new files since 2.1.0: `/reload` is enough. Coming from an older version, close the game completely first.

- 🔥 **Warlock Firestone and Spellstone, again:** the fix in 2.1.4 could put the wrong one back by itself. Put the one you want on your bar once more by hand; it now comes back after a login and after another add-on loads saved bars (thanks Morlitanan).
- ❗ **Quest marks on nameplates:** new choice "Quest mark beside" the name or the health bar. Beside the health bar the mark is at the same place on every nameplate, however long the name is (Nameplates > Extras > Quests, thanks Morlitanan).

## 📜 New in 2.1.6

No new files since 2.1.0: `/reload` is enough. Coming from an older version, close the game completely first.

- 🎁 **Looted items in combat text:** show the name in the item's quality colour, show the item's icon, and hide items below a quality you pick (thanks Eldriq). Each has its own on / off under Combat Text > Messages and sounds > Looted items. Off on existing characters until you tick them.

## 📜 New in 2.1.5

No new files since 2.1.0: `/reload` is enough. Coming from an older version, close the game completely first.

- 💰 **Money from Auto Loot:** coins that Auto Loot takes by itself now show in chat ("You loot ...") and in combat text, like the ones you take by hand. A pile of corpses gives one line with the total (thanks Eldriq).

## 📜 New in 2.1.4

No new files since 2.1.0: `/reload` is enough. Coming from an older version, close the game completely first.

- 🖱️ **Click casting that did nothing:** you could pick spells while every frame was switched off. Picking a spell now switches your frames on, and the new button "Switch on for my frames" does it for spells you already set (Unit Frames > Click casting).
- 🔨 **Seal macros past 32 buffs:** after Judgement the macro still thought your seal was up, so it did not cast it again. Fixed in the built-in SuperCleveRoidMacros (thanks Clank).
- 🔥 **Warlock Firestone and Spellstone:** the game has two spells with the same name for each. The one you put on your bar is remembered and put back when it turns into the other one after a login (thanks Morlitanan).
- 👥 **Gap between party frames:** a new slider on the Unit Frames page (thanks Morlitanan).
- 🏔️ **Alterac Valley:** new box "Show mobs in Alterac Valley" under Nameplates > Extras > Battlegrounds. Off unless you tick it.
- 🙈 **"Enlighten Dummy"** no longer shows among your buffs while "Hide Defensive State and similar" is on.

## 📜 New in 2.1.3

No new files since 2.1.0: `/reload` is enough. Coming from an older version, close the game completely first.

- 💬 **Combat log complete again:** since 24 December most attack and spell messages went missing from the combat log window. Every line comes through now (thanks Morlitanan).
- 💥 **Combat text that said ON but showed nothing:** with the "Combat Text" part switched off, as it is for every new character, the page still said ON and the test did nothing. Ticking ON or pressing the test now starts it at once, without a reload. Ready-made layouts bring their combat text for new characters too.
- 🔁 **Blizzard's combat text:** press the "Blizzard" button for combat text and the game's own scrolling text and damage numbers are switched on for you. Damage numbers you switched on in the game's options stay on.
- 🗺️ **Quest icons on the map:** the options for the sword, bag and cog pictures now say what they are: UpsiQuest > "Quest Objective Icons".

## 📜 New in 2.1.2

No new files since 2.1.0: `/reload` is enough. Coming from an older version, close the game completely first.

- 🔍 **Inspecting someone's talents:** when the game does not know the class of the player you targeted, the talent page asks again for a second. If it still gets nothing, one line in your chat says what is missing, so please send that line in; before, the page stayed empty without a word (thanks Lev).

## 📜 New in 2.1.1

No new files since 2.1.0: `/reload` is enough. Coming from an older version, close the game completely first.

- 🪟 **Windows no longer show through each other:** the quest log's Translate button lay over the bags and the bank, and the whisper window mixed with the bags. Over 30 windows now come to the front as a whole when you open or click them (thanks Lobo).
- 💬 **Strips under the chat:** they stay below the quest log, mail and auction house. The spell queue icon and the combo points stay below open bags too.
- 🗺️ **Quests on the map with "Only this zone":** other zones were empty on the world map. Now the tracker keeps to the zone you are in, and the map shows the quests of whichever zone you open (thanks Morlitanan).

## 📜 New in 2.1.0

A new file: close the game completely and start it again, `/reload` is not enough.

- ⚔️ **66 PvP layouts:** Layouts & Art > PvP. Ten freestyle ones for everybody, and two for every spec: one for arenas and duels, one for battlegrounds. Click a picture, press Use this layout; your own layout is saved first.
- 🎯 **Made for fighting players:** a big enemy cast bar with its icon, your focus as part of the layout, a list of the enemy players near you with what is on them, distance for every class, and the enemy's swing for melee and tanks.
- 💀 **Killing Blow!** gets a line of its own, different in every layout, and the second damage meter counts kills.
- 🧙 **Any class can use any of them:** the spells shown are those of your own spec, with your racial and your usable trinkets next to your life savers.
- 🇷🇺 **In Russian too:** every name, description and page of the new layouts is translated.

## 📜 New in 2.0.15

No new files since 2.0.5: `/reload` is enough. Coming from an older version, close the game completely first.

- 🔍 **Inspecting someone's talents:** the game's own talent window gave an error (`InspectTalentsFrame.lua:34`) when you had nobody targeted. That no longer happens; target a player to see their talents (thanks Lev).
- 📬 **OctoMail:** UpsiUI now knows this mail add-on by name, so it can offer to switch it off for you. UpsiUI's own mailbox sends many items at once by itself.

## 📜 New in 2.0.14

No new files since 2.0.5: `/reload` is enough. Coming from an older version, close the game completely first.

- 📬 **Sending several items next to another mail add-on:** with the "Mail" add-on switched on, two mailboxes ran at once and items did not go on the mail. UpsiUI's mailbox now steps aside for it, as it already did for TurtleMail and Postal (thanks F...).
- 🖱️ **Right-click to attach:** with TurtleMail or "Mail", UpsiUI's own right-click no longer gets in the way.
- 💡 UpsiUI's mailbox sends many items at once by itself. To use it, switch the other mail add-on off: the Mail page in the options has a button for it.

## 📜 New in 2.0.13

No new files since 2.0.5: `/reload` is enough. Coming from an older version, close the game completely first.

- 🔨 **Auction house, posting got stuck:** selling single items out of a bigger stack could hang at "0 up, 2 to go" when the first free slot was in a quiver, soul bag or profession bag. Stacks are now split in your normal bags only (thanks Deathanu).
- 💬 **It tells you why:** when a stack cannot be split or stays locked, posting stops and says so instead of trying for ever.

## 📜 New in 2.0.12

No new files since 2.0.5: `/reload` is enough. Coming from an older version, close the game completely first.

- 🌍 **Choose what gets translated:** Settings > General > What to translate, or the language button at the bottom. Switch the game's windows, names and spell texts, quests and other add-ons on or off; with all four off only UpsiUI is in your language (thanks Лев).
- 📢 **"You can only be in 10 channels at a time":** UpsiUI no longer fills the chat with this when all your channels are taken.
- 🏷️ **Add-on names stay as they are:** the add-on list showed "ДействуетsiUI" in Russian.
- 🗑️ **Deleted language folders stay deleted:** the ones you remove from `Interface\AddOns` are no longer put back at every start. `Add languages.bat` brings them back. After this update they may appear one last time.
- 🔧 **Error at login:** "pixelsnap.lua:33: attempt to perform arithmetic on a function value" is gone, and all borders are sharp again next to the add-on that caused it.

## 📜 New in 2.0.11

No new files since 2.0.5: `/reload` is enough. Coming from an older version, close the game completely first.

- 🎒 **Bags on top:** open bags and the bank lie over the chat and the bar with its open / close arrow. Close them and the chat is as before (thanks Lobo).
- 🏛️ **Over the auction house and mailbox too:** clicking either window no longer puts it in front of your bags. Loot, rolls, "delete this item?" and the window that splits a stack stay above the bags.

## 📜 New in 2.0.10

No new files since 2.0.5: `/reload` is enough. Coming from an older version, close the game completely first.

- 💬 **Empty chat in Russian:** with UpsiQuest switched off (for example because you use Questie), no line at all showed in chat, not even the answer of `/upsiui check`. It was also behind the half missing UpsiUI of 2.0.8 (thanks Лев).
- 🧩 **Chat next to other add-ons:** the same could happen in English when another add-on also changes the chat windows and UpsiQuest is off.
- 🔗 **Links in chat:** clicked item and quest links work properly in Russian with UpsiQuest off, too.

## 📜 New in 2.0.9

No new files since 2.0.5: `/reload` is enough. Coming from an older version, close the game completely first.

- 🇷🇺 **Half of UpsiUI missing in Russian:** one text that could not be translated could keep everything after it from starting: no map, no player frame, half the options, no Translator tab. Such a text stays in English now and the rest starts (thanks Лев).
- 🩺 **`/upsiui check` says what failed:** a part that did not start, or a text that could not be translated, is named there. Send us a screenshot of it when something is missing.
- 🎒 **Bags come back after Bagshui:** picking Bagshui switched our bags off and hid their page, so nothing could bring them back. The Bags page always stays now, and its switch really turns our bags on.
- 💬 **Tooltips in combat:** hide those of players and NPCs, or every tooltip, while you fight. Tooltip > Where it shows. Off until you pick it.
- ⚡ **Tooltips that vanish at once:** no slow fade when the mouse leaves. Same place, off until you turn it on.
- 🔋 **Power bar:** it can fade out, and show only in combat or while it is not at rest. Unit Frames > Power bar.

## 📜 New in 2.0.8

No new files since 2.0.5: `/reload` is enough. Coming from an older version, close the game completely first.

- 🗺️ **The full screen world map fits your screen:** with a UI scale below 100% it came out too big, with its edges and buttons cut off. It fits at any UI scale now (thanks Deathanu).
- 🔍 **Ctrl + mouse wheel on the map:** the window grows and shrinks around its middle instead of sliding to the top right, and never gets bigger than your screen. A size saved too big is put right the next time you open the map.

## 📜 New in 2.0.7

No new files since 2.0.5: `/reload` is enough. Coming from an older version, close the game completely first.

- 📏 **Every tooltip is the same size:** the Tooltip Anchor box in layout mode sizes the game's tooltips, and now those of other add-ons (AtlasLoot, VoiceOver and other minimap buttons) and the world map's too. A box sized in the old pfUI made ours small and left the others huge (thanks Morlitanan).
- 🔤 **Text & fonts:** a bigger or smaller tooltip text is no longer added twice in the game's own tooltips.
- 💍 **Trinkets where you look for them:** switching the trinket queue on (ItemRack > Trinket queue) now shows the trinket bar on your screen too, and all its settings stand on that page. The list says so when nothing stands above the red line yet, because then nothing swaps.

## 📜 New in 2.0.6

No new files since 2.0.5: `/reload` is enough. Coming from an older version, close the game completely first.

- ✅ **No boxes to tick for a language or the chat translator:** pick your language in UpsiUI, or turn the translator on, and UpsiUI ticks that one in the game's AddOns list itself. Until now an unticked box kept the texts in English.
- 💬 **The chat translator is one tick now:** tick **Chat translator** on the Octo Installer's DLLs page (3.6.2), then turn it on in Chat > Translator. An older WoWTranslate add-on is switched off for you. Nobody who does not tick it gets the DLL, and English players run nothing of it.

## 📜 New in 2.0.5

**New files: close the game completely, then start it again.** Playing in another language and updating with OctoLauncher only? Close the game and double-click **`Add languages.bat`** in the folder `Interface\AddOns\UpsiUI` once. Octo Installer does it for you.

- 🇷🇺 **UpsiUI in Russian, all of it:** options, windows and tooltips, and the names of items, creatures, spells and quests with their texts too (asked for by Лев). Pick it in Settings > General. An option shows an item's English name under its tooltip.
- 💬 **Chat translator (new, off until you turn it on):** Russian, Chinese and English lines get their translation right under them, and a button at the typing box turns what you write into the other language. Chat > Translator shows the three steps. Lines you tick go through Cloudflare to our translation server, which keeps nothing of them. Guild chat and whispers stay off unless you tick them.
- ⚡ **Lighter login:** the other languages are small add-ons of their own now. The game reads one only when somebody picks it; everybody else reads almost 5 MB less at every login.
- ⌨️ **Key Map shows what you press:** held keys light up, the extra bars and stance pages show their spells, and a rank you pick is the rank you get.
- 🎛️ **Keys for one layout:** your keys stay the same in every layout, and a layout can now have some of its own.
- 🕵️ **No more wand on somebody's legs:** each realm numbers its transmogrified items itself, and the game mixes them up. Where that shows as an impossible item, UpsiUI says so and leaves it out of stats and lists.
- 🏃 **Movement speed in tooltips:** yours, other players' and creatures' (off until you turn it on).
- 📏 **Bars snap together evenly:** no wider gap between two action bars in layout mode.
- 🗨️ **Old chat lines no longer come back at every login** in a window that also shows combat info (thanks Morlitanan).
- 🎒 **Dropping a new bag on a full one** swaps them again.

## 📜 New in 2.0.4

No new files: `/reload` is enough.

- 🔧 **UpsiUI starts next to the separate pfQuest add-on:** with it switched on, a new install only showed "UpsiUI has a folder of its own now", asked for a reload every time and never started (thanks LockStar and vibraloop).
- 🗺️ **Your minimap is right after it:** new players caught in that loop could end up with our minimap switched off. That puts itself right at the next login.
- 💬 **No endless window:** if an old pfUI folder really cannot be switched off, you are asked once, and after that a line in chat says what to do.

## 📜 New in 2.0.3

No new files: `/reload` is enough.

- 🔧 **No more error spam from the quest database:** with a quest in your log whose name several quests share, like The Defias Brotherhood, some players got a "database.lua:1915" error over and over and their FPS dropped (thanks Antimuggles).

## 📜 New in 2.0.2

No new files: `/reload` is enough.

- 🔧 **Action bars work again:** in a new install (a folder called UpsiUI) no action button did anything, by key or by mouse. Every button works again, whichever folder name you have (thanks Deathanu and Keen).

## 📜 New in 2.0.1

No new files: `/reload` is enough.

- 🖱️ **Click casting without typing:** click a box and pick from every spell and rank your character knows. Highest always casts your best rank, also after you train a new one; a number always casts that rank. Search by name, or type a spell or a `/macro` line as before (Unit Frames > Click casting).
- 👀 **All your clicks at a glance:** five mouse buttons and the Shift, Alt and Ctrl keys in one table, each with its spell's icon and rank. Right-click a box to empty it; a spell this character doesn't know shows in red.
- ⚡ **Changes work at once:** a click you changed or emptied, or a frame you switched off, no longer needs a reload.
- 🔧 **Fixed:** click casting a spell with brackets in its name, like Faerie Fire (Feral), when no rank was given.

## 📜 New in 2.0.0

**New files: close the game completely and start it again.** /reload is not enough.

- ✨ **pfUI Octo is now UpsiUI**: a new name and a new logo, everything else as it was. Your settings and layouts stay, a new install is a folder called `UpsiUI`, and an older one goes on in its `pfUI` folder and gets every update, `/upsiui` opens the options and `/pfui` still works. Based on pfUI by Shagu.
- ⚡ **Fast, stable, tested:** this version is about performance and stability. In a real fight with 39 bots and 100 mobs UpsiUI's cost per frame went from 39 to 18 ms, and 9,000 automatic checks ran before it went out.
- 💙 **Thank you:** 35 players are named in these notes for the bugs they found and the ideas they gave us. We love this community!
- 📸 **New home page, banner and pictures**, with every feature in one list.
- 🧭 **The built-in quest helper is called UpsiQuest now** (it is pfQuest by Shagu, with our changes). A pfQuest add-on of your own still wins over it. Every command has an Upsi name too: `/upsiperf`, `/upsicast`, `/upsitheme`... The old `/pf` ones keep working, so your macros stay as they are.
- 🖼️ **New window skin: UpsiUI**, with the new emblem on top. New players start with it; if you already have a skin, yours stays (switch in Settings > UI look > Skin). The other eight skins carry the new name.
- 🎄 **Christmas and New Year greetings come from Upsilon and UpsiUI**.
- 🗺️ **32 new layouts on three pages**, Forever, Forever Classic and Classic: one Forever layout for each class and more for everyone, and eight Classic ones that move Blizzard's own frames, gryphon bar and map to new places. One click each; your old screen is saved first (Layouts & Art).
- 🗺️ **Add-on buttons in one place on the game's own map:** with a Classic layout, one round button on the map opens all of them in a neat block. Four or fewer simply stay on the map's edge.
- ⏱️ **Delay my hits:** your damage numbers can wait a moment, so they land with the swing instead of before it (Combat Text, off until you want it).
- 🎯 **Tidier threat meter:** number 1 has a fixed place and never moves, with number 2 right under it. The pull and DoTs lines share a slim panel at the top that always takes the same room, so nothing jumps when they change. Calmer bar colours; Calm bars off (Meters > Threat window > Info lines) brings the full colours back.
- 🧠 **Half the memory:** the quest database, rankings and long lists are packed now. In our tests a new character's UpsiUI needs about 9 MB instead of 18, and the quest data about 4 MB instead of 35.
- 🪶 **Lighter at login:** windows, buttons and pages you don't use are made when you first open them, not every time you log in. That is 6,300 pieces instead of 16,300.
- 🔧 **Fixed on the way:** loot roll results that sometimes went missing, combat text that kept working while switched off, and buffs that stayed on a unit frame after you lowered the buff limit.
- 🧭 **No quest left out:** quests the database doesn't know get their map pins from your quest log.
- ☕ **A coffee button at the top of the window:** UpsiUI is free and stays free. If you would like to support it, the yellow cup left of the cog has the link. It never opens or says anything by itself.
- 🪟 **The character window sits beside other windows again**: with a trade, enchanting or other game window open, the character window opens next to it instead of on top. To keep the old free window, switch on Settings > General > Character window > Move freely.

## 📜 New in 1.7.25

**New files: close the game completely and start it again.** /reload is not enough.

- 🎓 **First steps for new players:** five short steps that show how UpsiUI works: open the options, move a frame, right-click a preview, add an extra, and what to do when it is too much. It comes up once on a new character after the setup. Everyone else finds it at Home > First steps or with `/upsiui tutorial` (Bread).
- 🧹 **A calmer start:** resetting your settings used to switch every extra on. Now the extras stay off until you pick them, and Adverts and the world boss timers start off on a new character too. Your own settings stay as they are. Too much on your screen? Home > Quick setup > Minimal (Bread).
- 🩺 **Add-on check-up in plain words:** `/upsiperf check` now says what is good and what is bad, with a short guide under the list. Red is only for things you can feel.
- 🔎 **Catch a stutter:** type `/upsiperf stutter` and play on. It waits up to 10 minutes for three stutters and tells you what was busy each time: an add-on, a memory clean-up, or the game itself.

## 📜 New in 1.7.24

Coming from 1.7.23, a /reload is enough. From an older version, close the game completely first.

- ⚡ **Big fights cost less than half of what they did:** in our test fight (100 adds, 40 players, 140 nameplates) UpsiUI's cost went from 39 to 18 ms a frame during this work. Everything still works the way it did, it just stops doing the same work twice.
- 🧠 **Less memory garbage:** nameplates and DoT timers reuse their buff and debuff lists instead of making new ones all the time. The last change halved the garbage in that fight, which should mean fewer small hitches.
- 🖱️ **Nameplates and your mouse:** with SuperWoW, moving the mouse over a crowd wakes up only the plate you point at, not every plate on the screen.
- 🎯 **Lighter macros:** in raids, macros no longer check themselves again on every single frame.
- 📊 **Lighter damage meter, threat and combat log:** each hit is looked up once instead of several times, and the combat log window only writes the lines you can see.
- 🔬 **See what costs you FPS:** type `/upsiperf parts` in a fight. It switches parts of UpsiUI off and on for a few seconds each and shows what every part costs. Your settings stay as they are.

## 📜 New in 1.7.23

**New files: close the game completely and start it again.** /reload is not enough.

- ⚡ **Smoother in big AoE pulls:** with more than 30 nameplates up, the plates take turns instead of all redrawing at once. In a simulated raid fight with 100 adds, UpsiUI does almost half the work it did in 1.7.22. Your target, your mouseover and mobs that are casting still update on every frame, and health bars still move on every hit. With hundreds of plates up, colours and debuffs on other mobs can be up to about a second late.
- 📊 **Lighter damage meter, threat, combat text and DoT list:** combat lines are read with far fewer searches, and big jobs are spread over several frames instead of one long one.
- 🎯 **Your macros come along with a new layout:** ready-made and shared layouts could hide the action bar or cooldown row your macros are on. Now they stay on screen. If you use a ready-made layout, UpsiUI offers you the new version once.
- 🩺 **Add-on check-up:** type `/upsiperf check` and play for a minute. It shows which add-ons cost the most time, which ones make the game stutter, and what to do about it.
- 🔀 **DucielPerf event bundling:** if you have DucielPerf, its page has a new switch to try this out. It is off until you turn it on.
- 🔢 **Nameplate health percent:** it could show 1% too much (55% read as 56%).

## 📜 New in 1.7.22

**New files: close the game completely and start it again.** /reload is not enough.

- 🧱 **Memory map:** type `/upsiperf map` to see every add-on as a block, as big as the memory it uses. Point at one for the numbers, click for the list, and "Clean up now" clears leftovers. Needs ClassicAPI (idea by Lobo).
- 🐉 **World boss timers for your guild:** notes when a world boss dies near you or is your target, and tells your guild only. Your guild fills in the respawn times itself. Off until you switch it on: Quality of Life > Raid Tools > World bosses, or `/bosses` for the list (idea by Fqte).
- 👥 **No more doubled raiders:** when someone changed group, their old place in the raid frames could keep showing their name. Now it always shows who is there (W...).
- 📊 **Meter fights come back more often:** after a login, leftover memory counted as "short of memory" and your saved fights were left out. UpsiUI now cleans up first, and the message says how many MB your add-ons use (Lobo).

## 📜 New in 1.7.21

Coming from 1.7.18 or newer, a /reload is enough. From an older version, close the game completely first.

- 🏷️ **Mob names in combat text stay off:** since 1.7.3 the names came back on at every login, whatever you had picked. Now your choice stays. Names start off for everyone after this update: want them? Tick "Mob and player names" on the Combat Text page once. Names you gave your own areas are kept (J...).

## 📜 New in 1.7.20

Coming from 1.7.18 or 1.7.19, a /reload is enough. From an older version, close the game completely first.

- ⏱️ **Cast bar with two decimals:** switch on "Two decimals" under Unit Frames > Cast bars and the timer shows 1.25 / 2.50 instead of 1.2 / 2.5. Your own, your target's and your focus' cast bar each have their own switch. Off until you switch it on (Bread and a friend).

## 📜 New in 1.7.19

Coming from 1.7.18, a /reload is enough. From an older version, close the game completely first.

- 🖱️ **Click casting stays the same in every layout:** your click casting now belongs to your character. Switching layouts, using a shared layout or loading a profile no longer changes it. If your rules are only left in one of your older layouts, UpsiUI brings them back once by itself.
- 🌍 **Layouts work across realms:** Y'Shaarj and N'Zoth share one list, so a layout shared on one can be used on the other. Share yours once and use it on your other characters too. (On C'Thun, share with a code for now.)
- 🏆 **Become a creator:** open Layouts & Art > Shared layouts > My creator page, pick a name and write a few words about yourself, then press Share my layout. Players who use your layouts can give 1 to 5 stars, and all your stars together raise your creator level.
- 🏷️ **Clearer names:** Ready-made layouts, Shared layouts, Your layouts and Share my layout. "Screen" was confusing (Big Ouwl).

## 📜 New in 1.7.18

**New files: close the game completely and start it again.** /reload is not enough.

- 🖼️ **64 finished screens, one click:** open Layouts & Art > Ready-made screens and pick one. 28 are made for every class and spec, and 36 are for everyone: tanks, healers, melee, ranged, anyone, ultrawide, small screens, slow PCs and fast PCs.
- 🎯 **The whole screen, not just the frames:** every layout places your frames, cooldowns, action bars, meters, loot rolls, OctoDoTs and BigWigs to fit your own screen size. Each has its own combat text too: its own places, sizes, letters, movement and crits.
- 🎮 **Made to fit you:** use any class's layout and your own spells go in. Choose small, normal or large buttons, and a leveling or a level 60 version.
- 🌍 **Share your UI live, no codes:** press Share my screen and our realm bot carries your whole layout to other UpsiUI players on your realm. Nothing to copy, no website and no addon update. They find it under Shared screens, see a picture first, and use it with a click. It fits itself to their screen.
- ⭐ **Find the best ones:** filter shared screens by class, spec, role and date. Give stars to the ones you use, and open a creator's page to see everything they made. Creators level up with their stars.
- 🔒 **Your own UI is safe:** it is saved under a name you pick before anything changes, and you can go back to it at any time. Your BigWigs places come back with it.
- 🗂️ **Your saved screens as pictures:** see which is which. A click asks before it switches; right-click has the other options, like rename and delete.
- ⚡ **Far less work every frame:** 134 parts of UpsiUI now share one clock. 160 scripts used to run on every single frame; now it is 27.
- 🧠 **Far less memory churn in raids:** a 40-player fight leaves about 280 KB of throwaway memory a second instead of 776, about 64% less. That means less cleaning up in the middle of a fight, which is what causes small stutters.
- 🧹 **Long evenings stay light:** switching layouts and new whispers no longer leave old windows behind. 15 layout switches used to leave 2,562 of them; now it is 2. Long lists have a limit.
- 📉 **Lighter threat meter and DoT bar:** the threat meter does much less work, and the target DoT bar rests while nothing changes.
- 🔋 **Power bar:** your mana, rage or energy as a bar of its own, anywhere on the screen.
- ⌨️ **Key names fit small buttons:** long ones are shortened, so they stay readable.
- 📬 **Mailbox fixed:** taking one mail no longer takes the item of the next one too (Lobo).
- 🐾 **Beast Training fixed:** the search box is off the list and your pet's training points show again (Morlitanan).
- 📐 **Right places at any UI scale:** parts that work out the screen size no longer get it wrong at some UI scales.

Sharing goes through our realm bot. C'Thun has no bot yet, so share with a code there.

The speed numbers were measured in our test setup with a simulated 40-player fight, compared with 1.7.17.

## 📜 New in 1.7.17

**New files: close the game completely and start it again.** /reload is not enough.

- 📣 **Adverts window:** groups, PvP, trade and guild adverts from your chat channels, sorted into one window, with role filters and a search (type mc to find Molten Core). Your normal chat stays as it is (idea: Bread).
- 🔘 **One chat button for Raid chat and Adverts:** with both on it opens a small menu to pick from; with one on it opens that one. Right-click always shows both.
- 💬 **Click to whisper:** clicking an advert puts your own line in the typing box, ready to send. Change the lines under Chat > Adverts.
- 🔔 **Tell me:** a popup and sound when a group needs your role, or when an advert has your words. Off until you switch it on.
- ⚡ **Light on your game:** nothing is read during a fight, repeated adverts are not read twice, and switched off it does not run at all.

If you already have UpsiUI, Adverts starts off: right-click the raid button on the chat bar and pick Adverts, or type /adverts. /adverts test shows made-up ones.

The advert reading is from **OctoScanner by Kropackova** (MIT licence). Thank you!

## 📜 New in 1.7.16

No new game files: /reload is enough.

- 💚 **Threat meter for healers:** target the tank and see your threat on the tank's enemy, from the numbers the server sends your group. Until some come in you get an estimate. Switch on "Also while I target a friend" under Meters > Threat window > Threat meter; it is on by itself for new characters (Bread).
- 💰 **Prices show once:** Sell and Buy no longer appear twice in a tooltip, and the lines stop jumping (Lo5t1ncyb3r, Deathanu).
- 🪟 **Character window error fixed:** no more "CharacterFrameTab7 is dependent on this" when you open it (Deathanu).
- 📖 **Quest text is readable with any style:** quests, gossip, books and mail take your font and size, but no longer an outline or 3D edge that turned black letters into blots (Anasterian).
- 🎨 **Painted art uses less memory:** the gallery only loads the pictures you can see. Before, the dragons tab loaded all 96 at once, which could help push the game into "Not enough memory" (Lurtzimus).
- 🔧 **DLL bat from the GitHub zip:** "Install UpsiUI DLLs.bat" puts the raid marks over heads and the login screen in again. The zip was missing the two scripts for it.

## 📜 New in 1.7.15

No new UpsiUI files: /reload is enough. The graphics fix comes with **Octo Installer 3.5.1**.

- 🖥️ **Graphics version stays on New:** the game no longer goes back to Standard because you closed it early or opened a second client. Only two failed starts in a row do that now. If it had put you back, it tries New once more by itself.
- 🎒 **Bagshui support:** UpsiUI asks which bags you want to use and switches only the other ones off. Bag keys keep opening Bagshui, and tooltips can sit on top of its window. If you remove Bagshui, UpsiUI offers its own bags back.

## 📜 New in 1.7.14

No new files: /reload is enough.

- 🐾 **Pet bar keeps its colour:** it no longer turns blue as if your pet had no focus when it is your own mana that is low. The stance bar had the same bug and is fixed too.

## 📜 New in 1.7.13

No new files: /reload is enough.

- 💰 **Sell price coins stand still:** they no longer flash while you hover an item in your bags.
- 👕 **Works with Tmog:** the price is now added after other addons are done with the tooltip, so it should no longer go missing on armor and weapons.

## 📜 New in 1.7.12

No new files: /reload is enough.

- 🧿 **One buff, one icon:** a new buff no longer fills every empty place in the buff row. It could happen with hidden buffs and weapon buffs in a row of their own.
- 💰 **Sell price on armor and weapons:** the coins stay when another addon, like a transmog addon, writes the tooltip again.

## 📜 New in 1.7.11

No new files: /reload is enough.

- 💰 **Sell price coins are back:** coins everywhere (bags, item links and vendors), in the same font as the rest of the tooltip and without the big gap.
- 🎨 **Make the price yours:** right-click it in the preview on the Tooltip page, or open Sell price there. Coins or letters, coin size, number colour, "Sell:" in front, the buy price too, and everywhere or only at a vendor.
- 🖱️ **More to right-click:** the item and the mob in the Tooltip page's preview open their own settings too.
- 🩸 **ProcDoc addon:** it no longer says Lacerate is ready every time you target, mine or smelt. Its alerts for Overpower, Riposte, Baited Shot, Arcane Surge and its other button spells now follow the spell itself too. Nothing to change in ProcDoc.

## 📜 New in 1.7.10

No new files: /reload is enough. The graphics choice also needs Octo Installer 3.5.0.

- 🎮 **Pick your graphics version:** Settings > Performance > Graphics version. Standard is what you have now and stays on until you change it. New is DXVK 3.2, made for less stutter and fewer memory crashes. It changes at the next game start, and a start that fails goes back to Standard. Windows only; with an AMD RX 5000 or 6000, stay on Standard.
- 🔋 **"Power" instead of "Mana":** the unit frame texts now say "Power - Current" and so on, because they show rage and energy too. Your settings stay as they are.

## 📜 New in 1.7.9

No new files: /reload is enough.

- 📊 **OctoWoW's own Stats tab:** the game now has a Stats tab in the character window, and it gets UpsiUI's look. /upsistats opens it. UpsiUI's own Stats tab stays away when the game has one, so there is only ever one.
- ⚔️ **Swing timer redrawn:** sharp borders and shadows, four new styles, and your own texture, border and direction for each bar. The old dark blue that hid every texture is now a lighter blue.
- ✨ **More on the swing bars:** an icon beside each bar, a flash when your swing lands and a colour change just before it.
- 🚀 **Less work and memory:** the swing timer does much less work in a big fight, and saved lists you are not using take less memory.

## 📜 New in 1.7.8

No new files: /reload is enough.

- 🙈 **Hide any buff:** hold Ctrl and right-click it. It goes from the buff row, your player frame and your timer bar. The list is on Minimap & Buffs > Buffs > Hidden buffs: take a name out to show that buff again.
- 🛡️ **Defensive State gone:** "Hide Defensive State and similar" on the same tab hides Defensive State, Defensive State 2 and the Berserking trolls get from being hit. The real troll Berserking still shows. Off on existing setups.
- 💰 **Prices easy to read:** the sell price in a tooltip is one normal line of text instead of tiny coins, and no longer there twice.
- ⏱️ **Timer bars:** changes to "Always show" and "Never show" work at once, without a reload.

## 📜 New in 1.7.7

There is a new file: close the game fully before you start it with this version.

- 📊 **Stats tab in your character window:** gold, kills, deaths, quests, bosses, skills, travel, PvP and more, counted per character. Off on existing setups: Quality of Life > Honor > Character window > "Stats tab". /upsistats opens it.
- 🐾 **Pet happiness sign is back:** a happy pet lost its sign after an earlier update. "Pet happiness only when unhappy" is now off as standard; switch it on again in Unit Frames if you liked it.

## 📜 New in 1.7.6

Coming from 1.7.5, a /reload is enough. From an older version, close the game fully first.

- 🖱️ **Right-click menus work again:** clicking anything in the list beside the menu only closed it, for everyone with ClassicAPI. Now the click counts and the menu stays open.
- 💬 **Tooltip off the menu:** the help text sits below or above the menu and no longer covers it.
- ↔️ **At the edge of the screen:** the list opens on the other side when there is no room, not on top of the menu.

## 📜 New in 1.7.5

**Close the game fully before you start it again** (there is a new file, a /reload is not enough).

- ⚡ **Fast search:** Find a setting answers while you type. OctoLoot, /db, bag search, key bindings and the gear icon picker no longer stall either.
- 🔕 **Combat text off stays off:** a test no longer leaves it on, the sidebar's switch and the page's switch are one, and Off no longer turns on Blizzard's own scrolling text.
- ☑️ **Ticks in the right-click menu switch off:** unticking a combat text message really hides it. Before, it only moved to another place.
- 🏷️ **Mob and spell names per area:** right-click a combat text area to show or hide the mob's name and the spell's name. Also in the options, for all areas at once.
- ✨ **Crits, glow and colours in that menu too:** each area and the nameplates can have their own. Crits no longer sit on top of the other hits in the Clean and Pop looks.
- 📏 **Nameplate distance:** set again after every login, so you should not have to touch the slider. Tell us if it still does not hold.

## 📜 New in 1.7.4

Coming from 1.6.0 or newer, a /reload is enough. From an older version, close the game fully first.

- 🗂️ **No more folded lines:** long options pages have a row of big buttons. Pick one and its settings show, already open.
- 🖱️ **Right-click any preview:** a small menu opens with that part's own settings: On or Off, and - value + (the mouse wheel works too). An empty spot gives more of that page's settings.
- ↩️ **Put it back is in that menu:** a right-click on a preview part no longer resets it straight away.
- 🟨 **"EDIT IN THE PREVIEW" bar:** under every preview, a clear line that says what the mouse does there.
- 💥 **Combat text, two big buttons on top:** Over nameplates or Scrolling areas. Over nameplates has a switch to show the numbers in a scrolling area when the enemy's plate is off screen.
- 🖼️ **Unit Frames preview fits its box:** the whole frame, its buffs and its cast bar, in the middle.

## 📜 New in 1.7.3

Coming from 1.6.0 or newer, a /reload is enough. From an older version, close the game fully first.

- 💀 **No more big killing blow message:** the number that killed gets a small skull instead. Want words? Combat Text > Messages and sounds > "A line in Messages".
- 🧭 **Your own combat text areas:** on Combat Text > Scrolling areas, right-click an area in the preview to pick which messages show there, or an empty spot to make a new area (up to six).
- ✨ **Clean combat text look:** tidy columns, small messages, a short pop on crits. It is the new standard if you never changed your combat text; anything you set up stays. The old one is called "Fountain Octo".
- 🔎 **Sharp combat text:** letters are drawn at whole screen pixels and never stretched. Rewards close together add up in one line.
- 💰 **One right-click loots the whole pile:** Auto Loot takes every corpse around you, then follows your rules. The rule that left grey items behind is now off as standard.
- 🔔 **Loot reminder:** once a session you are told when a rule of yours leaves loot behind, with a button to switch it off.
- 📦 **Looting fixed:** no empty black loot box any more, and an emptied corpse is not opened again.
- 🖼️ **Tidier options pages:** clearer menu on the left, squared-up pages, and previews made for their own page.

## 📜 New in 1.7.2

Coming from 1.6.0 or newer, a /reload is enough. From an older version, close the game fully first.

- ⏳ **Buff time stays:** the time left on your player frame's buffs no longer vanishes when a buff is new or renewed.
- 🪄 **Cast bar runs smoothly to the end:** it no longer drops back just before a cast finishes.
- 🪙 **Readable prices:** the coin numbers in item tooltips use the tooltip's own font and size.

## 📜 New in 1.7.1

Coming from 1.6.0 or 1.7.0, a /reload is enough. From an older version, close the game fully first.

- ✨ **Glows fit again:** the glow on new things was half as big as what it surrounds and sat too high. Now it fits, whatever your UI scale.
- 🎇 **Ten really different glows:** each style on Settings > UI look > Glow has its own shape; in 1.7.0 they could all look the same.
- ⚡ **Lighter glows:** about a tenth of the work while they show.

## 📜 New in 1.7.0

Coming from 1.6.0, a /reload is enough. From an older version, close the game fully first.

- ⚔️ **Much lighter in raids:** about 40% less work in a 40-player fight, and half the throwaway memory. The jolts when someone joins or leaves the raid, or when you change stance or gear, are now spread over several frames (measured in a simulated raid).
- 🖥️ **Wide options window:** landscape, with settings side by side in columns, so there is less scrolling.
- 🧹 **Every setting in one place:** settings that stood on two pages now stand on one.
- 💾 **Less memory:** about 2.5 MB less, and less to build at login.
- 📈 **Fight recorder:** `/upsiperf raid` writes down each fight: frame rate, slowest moments and what caused them. Type it again to save and stop, `/upsiperf fights` lists them. Off until you switch it on; needs ClassicAPI for the causes.
- 🔧 **Fixed:** the NEW glow on Home > "Clean screen while idle", and the see-through DucielPerf window.

## 📜 New in 1.6.0

Close the game fully before you start this version: it has new files.

- 🎨 **Themes:** Settings > Themes changes the look of all of UpsiUI in one click: colours, borders, fonts, bar textures and glows. Six are ready-made. Save your own, or share one as a text string. Sizes, places and switches stay as they are, and your look is saved first, so you can always go back. Or type `/upsitheme`.
- 🧹 **Calmer options window:** fewer signs, colours and repeated texts. The What / Why / How box is now a tip on "How it works" (switch the box back on in Settings), and Settings has one line of tabs in Simple mode.
- 🌙 **Clean screen while idle:** a new switch on Home. Your frame, bars, buffs, meters and panels fade away while nothing is going on; chat and minimap stay. Off until you switch it on.
- ⚡ **Lighter:** about 28% fewer game calls while idle, and fewer on every hit in a fight (measured in our test setup).
- 🖼️ **Blank macro icons fixed** (Big Ouwl): the game saved some macro icons as a number, so the button showed nothing. UpsiUI now shows the right picture, also with the built-in SuperCleveRoidMacros off.
- ⚔️ **/startattack** now goes by whether you are really swinging.
- ✨ **Proc glow:** the running lines go round the corners, macros glow for the spell they cast (needs ClassicAPI), and there is a "No glow" choice.
- 🖱️ **Window Scale:** the mouse stays on the slider while the window changes size.
- 🔍 **Find a setting** no longer gives an error when Combat Text did not start (Nyctanassa).

## 📜 New in 1.5.0

From now on updates come in packs: bigger updates like this one now and then, and quick fixes only when something is really broken (thanks Big Ouwl).

- 🎨 **Skin any add-on:** Add-ons > Skin any add-on > "Pick a window", then point at another add-on's window. It takes UpsiUI's look - background, border, buttons, ticks, drop-downs, scroll bars, tabs and text - and keeps it every login. Or point at it and type `/upsiskin`. Untick it and /reload to give it back its own look (vibraloop).
- 🔌 **DLLs tab in Simple mode:** Settings > DLLs now shows in Simple mode too, so you can always see which DLLs are loaded (Tripd).
- ❓ **"No DLLs loaded" explained:** when none is running, the DLLs page says why: the game started without VanillaFixes, dlls.txt, antivirus, or the changed-DLL-list question (Tripd).
- 📤 **/upsishare:** opens the profile share window even when another add-on also uses /share (Tripd).

## 📜 New in 1.4.97
- 🛟 **No crash at login from saved meter fights**: the fights kept over a relog come back a few seconds after login, only when the game has the memory for them, and half as many are kept. On a game already short of memory they could crash it about 5 seconds in.

## 📜 New in 1.4.96
- 🔥 **Molten Core runes**: the rest of MCRunes' commands: `/douse first <rune>` (which rune the Molten Giant asks for), `/douse mode`, `/douse ask` and `/douse debug`, and a douse is also known by its spell's name.

## 📜 New in 1.4.95
- 🔥 **Molten Core runes** (Divinefail's MCRunes, built in and fixed): says in raid chat who doused which rune, with the count and when Majordomo is up, and can ask for each rune after its boss. Off until you switch it on in Quality of Life > Raid Tools. Needs SuperWoW. `/douse` lists the runes.

## 📜 New in 1.4.94
- 💥 **Nameplate texts stay put when the target dies**: on some screens the last numbers and the killing blow jumped to the left and down.

## 📜 New in 1.4.93
- ✉️ **Mail sends any amount of gold you have**: more than about half of your gold stopped with "Not enough money for the postage", because the gold was counted twice.

## 📜 New in 1.4.92
- 💬 **Picking a chat design works for everyone** (Antimuggles): with the Whisper Window part switched off, as it is on new characters, the new chat never showed. Now it does, with your whispers in it.
- 🌍 **The options window in other languages**: every section is back under its own heading with its on/off dot, "Settings" is no longer there twice, and the chat's Old / New switch is back.

## 📜 New in 1.4.91
- 💥 **The killing blow shows over nameplates** (Antimuggles): when a mob died, its nameplate took every damage number with it, and the last hit never showed. The numbers now stay where the plate was and finish, the killing blow with them, also when a mob dies in one hit.
- 👀 **Always Show for the XP and reputation bar is back** (FilotiKilla): the tick was hidden behind its own panel. The same fault could hide the first setting on other pages (bags, loot, buffs, castbar, minimap and more); fixed for all of them.

## 📜 New in 1.4.90
- 🎲 **Hide your own grey and white loot in chat:** a new OctoLazy option (Bags, chat & more > Chat). You still loot everything; only the chat line is hidden. Off until you tick it.
- 📏 **XP and reputation bars, easier to set up** (FilotiKilla): right-click either bar in layout mode (`/moveui`) to open its settings, with **Always Show** at the top.

## 📜 New in 1.4.89
- 💾 **Smaller save file:** UI layouts share one copy of your settings and keep only what differs, in named profiles too. Profiles with several layouts take about half the space, so less is read at every login. Your old layouts are converted by themselves, with every setting the same.
- ⚡ **Faster login:** the translations you do not use are no longer built at every login, only your own language.

## 📜 New in 1.4.88
- 💾 **Meters keep your fights after a relog** (Lobo): Overall and your last fights are still there after you log out or `/reload`. Very long raids keep the newest fights. Switch it off under Meters > Data > **Keep fights after a relog**. Needs a full game restart once.
- 🏠 **Coming from the original pfUI? Your setup stays** (Morlitanan): your layout and settings are kept, and every extra starts switched off, so your own Outfitter, aux and threat meter carry on. Your old settings are also saved as a profile, **My old pfUI**. Already switched? `/upsiui` > Home > **Like the original pfUI** does the same.
- 🔧 **No more error flood when nampower isn't loaded** (Lurtzimus, Initial D): every mouseover gave a "GetUnitGUID" error. The built-in macro add-on now steps aside and one chat line at login says what to check.
- 🔍 **"C stack overflow" says where it came from:** the first one in a session now lists the files that were running, so it can be fixed.

## 📜 New in 1.4.87
- 🔓 **Layout mode: unlock as easily as you lock:** the small box beside a frame has a button that says **Lock to...** (green) or **Unlock** (red). The Match / Lock menu also lists what is locked to a frame, and unlocks one box or the whole group. Unlocked frames stay where they are.

## 📜 New in 1.4.86
- 🎽 **Gear sets: no more endless re-equipping** (found and fixed by Big Ouwl): an item you re-enchanted after saving the set was picked up and put back in its own slot for 5-10 seconds on every swap. It now counts as worn.

## 📜 New in 1.4.85
- 🛡️ **OctoTotems: shield and weapon imbue buttons** (asked for by Lobo): your shield (charges and time left) and your weapon imbue (time left) can sit next to the totems and glow red while they are off. Click to cast, right-click to pick another. Turn them on under OctoTotems > Bars. The Sets page now has a Shield and an Imbue row to pick which one you keep up, or none.

## 📜 New in 1.4.84
- 🗿 **OctoTotems: straight to your sets** (asked for by Lobo): `/coe sets` or `/totems sets` opens the Sets page, and right-clicking a totem bar now has "Edit sets...". No need to drop a totem to change your set.

## 📜 New in 1.4.83
- ✨ **Enchant requests** (asked for by Bread): for enchanters. It watches chat for people who want an enchant, compares it with the recipes you know ("LF enchanter agi boots", "WTB Crusader", linked enchants) and shows who wants what in a small box. The Whisper button types the message for you; nothing is sent until you press Enter. Off until you turn it on: Quality of Life > Enchant requests, and open your Enchanting window once so it knows your recipes.
- 📈 **Fight report Threat view rebuilt:** the chart now runs across the whole window, with time along the bottom (it used to squash into a thin strip). It has a thick tank line, 110% and 130% pull lines, and a hover with everyone's threat and % of the tank at that moment. Under it, a table lists peak threat, peak % of the tank and when it happened, average %, time over 90%, aggro taken and threat per second. Click a name to show or hide its line.
- 🔎 **Hover for everything in fight reports:**
  - **Threat chart:** hovering at any moment shows everyone's threat at that time, sorted, and who held aggro. Point at a line to see that person's full card.
  - **Threat table rows:** each one shows the same card: class, peak threat and when it happened, peak and average % of the tank, time over 90%, threat per second, aggro taken and their top spells.
  - **Damage, Healing, Taken, Active and Deaths boxes:** each explains its number and shows what is behind it (top spells, targets and sources, with shares).
- 🎒 **Auto Loot takes quest items it used to leave** (reported by Лев): an item your game had never seen before, like the first drop of a quest item, was skipped and its corpse ignored for a minute. It now comes a moment later. In a group, quest items that bind are taken too, except green or better ones (boss heads), which stay for the group to hand out. A slow connection no longer leaves the loot window standing open.
- 🧠 **Less memory in long fights** (reported by JCriterio): the meters' fight charts kept every second of everyone. A one-hour fight with 40 people now keeps about 0.9 MB instead of 11.8 MB. The micro menu and bag bar no longer make garbage while you play.
- 🇷🇺 **More Russian** (asked for by Лев): over 660 more texts, so the options pages are in Russian, with the Chat pages, Auto Loot, combat text, the look of the window, and the What / Why / How tips on every page.
- 🤝 **OctoLazy's "Yes to bind on pickup when I loot alone" works:** it called something this client does not have.
- 🩸 **OctoDoTs shows every enemy in the fight** (reported by exotico): a mob whose nameplate was up before the fight only got a row once you hit it or pointed at it. Enemies with a nameplate on screen now show within a second of entering combat, and with the "In combat" filter off the idle ones show too. Needs SuperWoW and enemy nameplates on.

## 📜 New in 1.4.82
- 🐾 **Raid pets get their own layout:** Unit Frames > Raid layout > Raid pets: rows or columns, how many pets per line and which way it grows (or keep it like the raid frames). Right-clicking the Raid Pets box in Layout Mode opens that card.
- 💰 **UI layouts leave Auto Loot alone:** switching or loading a layout no longer turns Auto Loot on or off; it stays as you set it.

## 📜 New in 1.4.81
- 🎛️ **Micro menu and bag bar live with the action bars:** their settings (on / off, when they show, how faded) are now on Action Bars > Bars, with "Micro menu" and "Bag bar" buttons under the bar tabs. Right-clicking either one in Layout Mode opens that card straight away.

## 📜 New in 1.4.80
- 🎛️ **Micro menu and bag bar visibility:** each one can be always shown, shown on mouse-over (faded to your choice away from the mouse), only in combat, only out of combat, or hidden (Chat & Panels > Panels, "Micro menu & bag bar"). In Layout Mode, right-clicking the micro menu, bag bar, info panels, chat windows, chat input or meters button now opens its own settings.
- 📊 **Lost meter windows come back:** a meter window could save a place with no numbers in it, and from then on it was never put on the screen (no window, no mover in Layout Mode). Such saves are now dropped and never written again, lost windows go back to their starting place at login, and the new **Find my meters** button (Meters > Windows, Where they are, and the Threat window page) puts every window back on the screen at a size you can see.

## 📜 New in 1.4.79
- ⛏️ **Auto Loot without the flash (thanks Džiovanis):** mining, herbs, skinning, chests and corpses you open yourself no longer flash the loot window when Auto Loot takes everything. It only shows if something is left (a full bag, Bind on Pickup) or you hold Shift.

## 📜 New in 1.4.78
- 💥 **Combat text areas in Layout Mode:** the mouse wheel and Size % now make the numbers themselves bigger or smaller (text size and area together), instead of only growing the box. The box always matches where the text shows, and a drag after a resize keeps the new place. A typed width or height changes only that side.

## 📜 New in 1.4.77

- 🎒 **Micro menu and bag bar are back:** the micro menu is on by default and a new movable bag bar (backpack, four bags, key ring) sits under it; switch them off under Chat & Panels > Panels.
- 💬 **Chat sizes in Layout Mode:** a typed width or height on Chat Left / Chat Right changes only that side.

## 📜 New in 1.4.76

- 🧪 **Auction items with charges told apart:** the Stack column shows charges ("1/5 ch" in red when short), and Buyout each, Of usual and the usual price count per charge, so a 1-charge Brilliant Mana Oil at a full oil's price shows 500% (Lobo).
- 💬 **Chat & Panels page opens without an error** when UpsiUI's chat is switched off (Лев).
- 🐾 **Pet happiness only when unhappy works:** a happy pet's icon stays hidden (on for new characters; Unit Frames > Icons) (Лев).

## 📜 New in 1.4.75

- 🎯 **Combat text on plates at 4K and small UI scales:** numbers stay above the plate instead of dropping onto the target's head (FilotiKilla).
- 🖱️ **Action buttons that did nothing:** a drag grid left on by the game no longer turns every press into a pick-up (Reddie).

## 📜 New in 1.4.74

- ✅ **OctoLoot ticks the quests you finished:** each list opens with how many are done; "Check completed" ticks every quest your chains show as done; right-click a quest to tick it by hand (Лев, exotico).
- 🎯 **Combat text on plates with two or more targets:** every plate shows its numbers again (FilotiKilla).

## 📜 New in 1.4.73

- 📜 **OctoLoot has every instance quest:** 2,400+ dungeon, raid and battleground quests (was about 500), from UpsiQuest's database.
- 🎁 **Related items in every dungeon and raid:** quest rewards, what tokens and idols turn into, every set and the faction's rewards (ZG enchants, AQ and Naxx tokens) on one page (exotico).
- 🔎 **Search finds anything:** every quest and item in the game, with where it drops or who sells it.
- 🔗 **Enchant links and wishlist fixed:** Shift-click links an enchant, Alt-click puts it on your wishlist (exotico).

## 📜 New in 1.4.72

- 🎯 **Combat text stands above the plate:** a number's bottom sits on the plate's top, so it never covers the name; "Height above the plate" is the gap under it (FilotiKilla).
- 🆕 **Plate off screen** no longer hides every number: the game itself now says where a plate is, at any UI scale.

## 📜 New in 1.4.71

- 🎯 **Combat text over nameplates moves again:** Vertical rises and Rainbow arcs up and to the side. "Keep text on screen" was pinning their height; now it only shifts where a number starts (FilotiKilla).
- 🆕 **Plate off screen: use the scrolling area** (Combat Text > Over plates): numbers of an enemy whose nameplate is off the screen show in the scrolling area instead.
- 🛠️ Combat text options checked one by one: "No plate showing: Nowhere" now really hides, Style Blizzard goes straight up on screen areas too, Static on a plate follows Direction Down, crit looks other than Blizzard turn "Only the number" off, and Float, Rocket and Helix start at the edge of their area.
- 💰 **Auto Loot:** a loot window you open yourself is looted by the same rules and closes when empty. Hold Shift to keep it open (Deathanu).

## 📜 New in 1.4.70

- ⚡ **Quick setup on Home:** Minimal (core UI only), Recommended, Everything, or Pick parts one by one - the first thing the options window shows.
- 🎯 **Combat text stays on the plate you see:** numbers over nameplates follow UpsiUI's own plate, so a vertical offset, overlapping plates or raised friendly names no longer drop them onto the body (FilotiKilla).
- 📊 **Meter previews stay centred:** zooming keeps the preview in the middle and it can no longer be dragged off to the side.

## 📜 New in 1.4.69

- 🧹 **A calmer first install:** a new character starts with only the core UI. Every extra (meters, combat text, OctoDoTs, auction house and the rest) is off until you pick it in the installer's Parts step: **Minimal**, **Recommended** or **Everything**, or one tile at a time. Fewer options pages too, since parts that are off hide theirs. Existing characters keep their settings.
- 💬 The installer's three chat steps are now one page: 7 steps instead of 9.

## 📜 New in 1.4.68

- 📈 **Threat in fight reports:** each fight keeps everyone's threat on your target, once a second. Open a player in the meter and pick the new **Threat** tab: lines through the fight for them, the tank and the highest, plus a table of everyone with their peak threat and how close they got to the tank (% of the tank's threat). Settings > Meters > Label & warnings: "Keep threat in fight reports", "Players kept per fight" (up to the whole raid) and "Lines on the Threat chart" (Lobo).
- 🗓️ Raid times refreshed (15 Dec).

## 📜 New in 1.4.67

- 🐉 **Keep target's plate on screen:** Nameplates > Basics. Your target's plate stays at the edge of the screen instead of going off the top on huge bosses like Onyxia or Ragnaros. Off until you tick it (Lobo).
- 🎯 **WhoDidIt marks in your art:** WhoDidIt's mark icons now use the mark art you picked in UpsiUI.

## 📜 New in 1.4.66

- 🔠 **Bigger text, same window:** Settings > UI look > Text > "Text size" makes the words in UpsiUI's windows up to 40% bigger without making the windows bigger, so a small Window Scale stays readable. `/upsiui text 120` sets it too (Ervi).

## 📜 New in 1.4.65

- 💥 **Combat text made simple:** Over plates and Scrolling areas come first, each with a "What's on" board - one row per kind of message, a tick to show it and where it goes - and one short card of the main settings; the detail folds away under it. Hover anything for what it does.
- 📌 **Static hits sit on the plate:** combat text set to Static now stacks upward on each nameplate, instead of sliding down onto the enemy's body (FilotiKilla).
- 🧩 **Combat text with ClassicAPI alone:** without nampower, your hits, misses, heals and power gains come from ClassicAPI's combat log (as in MSBT's ClassicAPI Edition).
- 📊 **Character stats boxes:** the two stat boxes on the character window show their page's name again instead of staying blank (Lev).

## 📜 New in 1.4.64

- 🛠️ **Tooltip page works again:** changing any dropdown there (drop info only with Shift, tooltip at the cursor and more) gave "tooltip-options.lua:51: attempt to call local 'v'" and saved nothing (Gimnir).
- 🏷️ **Nameplate names line up:** Nameplates > Look > Name: where it sits > "Line up" - Left keeps every name starting at the same spot, whatever its length (Deathanu).
- 🐾 **Raid pets frame:** Unit Frames: every pet in your party or raid in one box, looking like your raid frames.
- 💬 **Chat bar highlight:** Chat & Panels > Design: pick the open button's highlight colour, style (glow, line, fill, pill, dot) and strength.

## 📜 New in 1.4.63

- 🌙 **Smooth player frame fade:** the out-of-combat fade now glides out over a second and comes back in a blink, instead of stepping down in visible jumps (JCriterio).
- 💬 **No more red errors on the Chat & Panels page:** the chat preview there sent an error every moment it was open (JCriterio).
- 🛠️ **Chat error at login fixed:** "FloatingChatFrame.lua:1019: attempt to perform arithmetic on a nil value" no longer fills the chat when a chat window has no place on screen yet.

## 📜 New in 1.4.62

- 🌙 **Player frame fades out of combat, on its own switch:** Unit Frames > Player > Frame card: "Fade out of combat (player)", its opacity, and whether it stays while you have a target or are not at full health or mana. Comes back at once in combat or when you point at it. Separate from Frame Fade (JCriterio).
- 🎯 **Cast bars after layout mode:** leaving layout mode now starts every cast bar clean, as a reload would (a bar could stay stuck after moving frames). New on the Move anything page: "Reload after layout mode" reloads the UI when you moved something (off unless you tick it) (JCriterio).
- 💬 **Combat text: "why doesn't Outgoing change my damage?"** With the default setup (Mix) your damage rises from the enemy's nameplate, so the Outgoing area's settings never touched it. The Outgoing tab now says so and has a "My damage here" button that moves your damage to that side area (Džiovanis).

## 📜 New in 1.4.61

- 🌐 **DLL bat no longer stops at "403 Forbidden":** GitHub answers only 60 download questions an hour per internet address. Past that, every GitHub DLL said "couldn't reach its download site (403)". The bat now reads GitHub's normal release pages instead, which have no such limit.

## 📜 New in 1.4.60

- 🔄 **DLL bat finds new versions by itself:** "Install UpsiUI DLLs.bat" now takes each DLL's newest release from its author's page, so a new ClassicAPI or nampower comes in without waiting for an UpsiUI update. On GitHub each file must match the SHA-256 its release page gives, or it is refused. A release newer than the one we tested says so (Big Ouwl).

## 📜 New in 1.4.59

- 🔧 **ClassicAPI 1.25.2:** "Install UpsiUI DLLs.bat", the Octo Installer and the old-DLL warning now bring and expect ClassicAPI 1.25.2. 1.24.5 could crash at login together with DucielPerf 1.0.1; the newer one fixes it (Big Ouwl).

## 📜 New in 1.4.58

- 🌫️ **All the fades are back:** Frame Fade (Quality of Life > Frame Fade), the chat's Fade when idle, Fade old lines and Tabs on mouse-over only, the panels' Hide when not used, and smooth fading on mouse-over action bars, the cast bar, GCD bar, combo points, swing timer, minimap buttons and the world marker bar. Everything that was off before stays off until you turn it on (Deathanu).
- 📜 **Gossip and quest windows fixed:** the page fills the window again, the text is no longer cut off at its edge, the scrollbar sits inside the window and no black blocks show round it (FilotiKilla).

## 📜 New in 1.4.57

- 🔑 **Login screen and raid marks go in every time:** "Install UpsiUI DLLs.bat" now puts the login screen accounts and the raid marks over heads in before it asks about the DLLs, so answering N no longer skips them (Khijazi).
## 📜 New in 1.4.56

- 🖼️ **Skin backgrounds are back:** Alliance, Cartoon, Gothic, Horde and Steampunk each have their own painted page again (texture and emblem), saved with the skin, so a colour profile can't take it away. Needs a full game restart.
- ✨ **Glows fit what they light:** a small icon gets a small glow, a big card a big one.
## 📜 New in 1.4.55

- 🎨 **New window skins:** Cartoon, Gothic, Horde, Alliance, Steampunk and KeenhoofArtERROR next to Christmas and Octo (Settings > UI look). They switch live, and a colour profile recolours each painted part cleanly. KeenhoofArtERROR asks for one reload.
- 🕰️ **Painted clocks tell the time:** on the new skins the server time sits in the painted clock and its hands turn.
- ✨ **Ten glows:** Chase, Breathe, Comet, Marquee, Flash, Ripple, Twinkle, Shine, Corners and Clash, with colour, speed and size (Settings > UI look > Glow). Everything NEW wears the glow you pick, and a sidebar section with something new glows round its name.
- 📐 **Window sizes:** every UpsiUI window, or each one on its own (Settings > UI look > Sizes).
- 🔑 **Login screen accounts:** your characters, gold and mail on the login screen. Start the game with the Play OctoWoW shortcut, then log into each account once.
- ❓ **What / Why / How:** every options page starts with three short lines saying what it changes, why and how. "Hide tips" turns them off.
- 🎯 **Raid marks in one place:** Art & Extras > Raid marks has the looks, their place and size on nameplates, and how to get them over heads (full restart through the Play OctoWoW shortcut).
- 💬 **Cleaner chat Design page:** previews stay inside their boxes, the steps run in order, the menu choices are in one Menus card, and new messages can use the ten glows.
- 🧹 **Fixes:** picture grids no longer run under the next cards and pages scroll again; the header buttons all use one text size; clicking through skins fast no longer leaves the Christmas lights on; the loot window no longer stays as a black box after Auto Loot (Deathanu).
## 📜 New in 1.4.54

- ✨ **Simple mode:** the options show only the settings most people change. Every page puts its basics first, extra cards and extra pages wait in All options. One click on the new **Simple** button (next to Find a setting) shows everything again; Find a setting still finds every option.
- 🧭 **Tidier sidebar:** the sections sit under seven headings - Look, Frames & bars, Chat & map, Combat, Bags & loot, Helpers, More.
- 🖼️ **Unit Frames and Nameplates:** in Simple, the preview and its side settings, everything else behind one "More settings" button.
- 🎯 **Nameplate basics first:** Width, Height and "Raise plates by" in one Basics card at the top of Nameplates > Look (JCriterio).
- 🧹 **Every setting in one place:** the elite marks switch, the nameplate raid mark size and the fight memory switches were each on two pages; now on one.
- 🔍 **Window Scale goes to 100%:** the options window can be full size on every screen.
- 💬 **Chat can fade when idle:** Chat > Windows > Fade when idle (off unless you pick it). The whole panel fades together and comes back on a message, the mouse or Enter (JCriterio).

## 📜 New in 1.4.53

- 🔎 **Options search no longer throws errors:** searching could spam `sct-preview.lua:30 'db' (a nil value)` before combat text had started (JCriterio).
- 🌑 **Quest log goes dark too:** "Dark quest and gossip window" now also darkens the quest log page (JCriterio).

## 📜 New in 1.4.52

- 🌑 **Dark quest window is easy to find:** "Dark quest and gossip window" is now on Settings > Scale, profiles and look, next to "Sharp window look" (it was only on the old Components > Skins page) (JCriterio).

## 📜 New in 1.4.51

- 🎯 **/dot target HIGHEST_HP picks the right mob:** it takes the mob with the most health left (it took the biggest mob), and the bars' "Lock the order in combat" and "Target on top" no longer change what a macro picks (Big Ouwl).
- 🔌 **DLL bat is safer:** the DLLs DucielPerf replaces only leave dlls.txt once DucielPerf is really in your game folder, so a failed download can't leave you with neither. The raid marks step no longer shows a red "file does not exist": its script now comes with UpsiUI (Big Ouwl).

## 📜 New in 1.4.50

- 🔔 **Update window reminds you of your DLLs:** the "A new UpsiUI is out" window now has a 4th step: after updating UpsiUI, run the Octo Installer (or Install UpsiUI DLLs.bat) for the newest DLLs. The box after login still warns when one of your DLLs is older than the one UpsiUI was made with.

## 📜 New in 1.4.49

- 🔌 **DLL updater brings the newest DLLs again:** "Install UpsiUI DLLs.bat" and the old-DLL warning now know DucielPerf 1.0.1, ClassicAPI 1.24.5, nampower 5.0.1 and UnitXP_SP3 v94. Before, they still treated the older ones as the newest and said "already this version" (Big Ouwl).

## 📜 New in 1.4.48

- 🎒 **Loot window at the mouse works again:** with the option on, the window could open in the top-left corner of the screen instead of under your mouse, both when clicking a corpse and with the interact key (Andayko).

## 📜 New in 1.4.47

- 🪟 **Window Scale slider works again:** it went past what fits your screen, so the window jumped back. Now it ends at the biggest size that fits, and the size changes as soon as you let go of the mouse (Andayko).

## 📜 New in 1.4.46

- 🩹 **Quest and gossip windows work again:** 1.4.44 left them showing "Filler Text" with an error (QuestFrame.lua: 'fontString' a nil value). The cause was in how UpsiUI hooks the game's functions, and it is fixed for every window, not just these (Big Ouwl, Origummy).

## 📜 New in 1.4.45

- 🏆 **Fresh raid times in OctoRanks:** they were stuck at 29 November. Every UpsiUI update now brings the newest ones, and the "last updated" reminder no longer points to a download that doesn't exist (Javelin).

## 📜 New in 1.4.44

- 🌑 **Dark quest window:** Components > Skins > Dark quest and gossip window gives quest and gossip text a dark page with light letters instead of the bright parchment (JCriterio).

## 📜 New in 1.4.43

- 🪟 **Options window too big?** It can no longer grow bigger than your screen, and `/upsiui size` puts it back to normal size in the middle (Javelin).

## 📜 New in 1.4.42

- 🎒 **Less junk in groups:** Auto Loot has a new choice, In a group, take: everything (as now), greens and better, or only coins and quest items. Coins and quest items always come along, and alone nothing changes (Big Ouwl).
- 🩹 **Tooltip error from add-ons made for newer WoW:** "GameTooltip doesn't have a OnTooltipSetItem script" no longer shows up; UpsiUI skips what this game doesn't have (Snijah).
- 🔤 **Text & fonts:** a new page in Settings (or type /fonts). Pick Everything or one of 21 places, like nameplates, chat or action bars, then pick a font, a style and a size. It changes at once, and Reset takes it back.
- 🧊 **3D text:** besides plain, shadow and outline there are Raised, 3D and 3D deep, with the side in any colour you like.
- 📐 **Sharper edges:** borders, icons and gaps now use whole screen pixels on action bars, unit frames, buffs, nameplates and raid marks. Single edges no longer go missing at UI scales like 0.64 on a 1080p screen, or at 1440p and 4K with an exact scale. Frames may end up half a pixel bigger or smaller than before.
- 🧱 **Solid frames, no fading:** chat, tabs, panels and bars stay put. Nothing dims by itself or goes away because you stopped using it. If your left chat panel or tabs kept disappearing, this fixes it (dennis).
- 🕙 **The watch in the window's header works:** its hands show the server time.
- 🌙 **Frame Fade is gone**, and so are the chat's Fade when idle, Fade old lines, Tabs on mouse-over only, and the panels' Hide when not used.
- 🖱️ **Action bars you show on mouse-over** still do that, but come and go at once. The cast bar, global cooldown bar, combo points, world marker bar and minimap buttons do the same.
- ⚡ **Less work every frame:** the fade timers behind all this are gone too.

## 📜 New in 1.4.41

- 💰 **Auto Loot with the loot filter, rebuilt:** each corpse is opened once, emptied by your filter and shut. A corpse you click always comes first, so its window no longer closes on you with nothing taken.
- 🚶 **Clicking a corpse a few steps away:** you walk up and its loot window opens and stays, instead of kneeling for a blink.
- 🔓 **Looting that got stuck:** when the server never answered, the game could refuse all loot after that. UpsiUI now frees it and tries the corpse again.
- 🪄 **Your casts:** with the loot filter on, Auto Loot waits for your cast to finish instead of breaking it.
- 🦴 **Missed corpses:** while you stand still, UpsiUI finds corpses that became lootable late. The loot key also tells you why something was left.
- 🏷️ **Clean names and marks over friends:** Nameplates > Look. Friends show only a class-coloured name with the raid mark above it, always one size and never cut off behind walls or weapons. Off until you switch it on.
- 🎯 **Raid marks on name-only plates:** the mark no longer disappears with the health bar, and class-coloured names cost far less work.

## 📜 New in 1.4.40

- 🔤 **Names that showed only "...":** with the UI scale on 0.711, the game could think a name didn't fit and cut all of it, in the reputation window for example. UpsiUI now uses the exact pixel perfect scale, so you can keep your setting (dennis).
- 📖 **Reputation window:** names and headings have more room, so a rounding difference can't blank them at other scales either.

## 📜 New in 1.4.39

- 🖼️ **Unit frames on one page:** the Frames page now holds every setting and all the art. Pick a frame, see it live, and use the tabs under it: Looks, Painted art, Bars, Text and so on.
- ✨ **Clean looks:** eight plain frames to pick from (split, slim power, inset power, name strip, bold line, card, rounded, floating). Click one and it is on your frame.
- 🙂 **Portrait if you want one:** beside the bars or on the health bar, as a 3D model, a photo or your class icon.
- ↩️ **Back to standard frames:** Reset... under the preview takes the painted art off, or puts a frame (or all of them) back to standard. It can be undone.
- 💰 **One click opens a corpse:** Auto Loot could close a loot window you had just opened, or swallow your right-click while it was busy, so a master looter had to click a few times. Now one click opens it and it stays open. Works with Auto Loot off too.
- 🔑 **Loot key:** DucielPerf's Loot All Corpses key loots everything around you at once, without opening windows or changing your target, and follows your loot filter. No key yet? Set one under Auto Loot > Loot key. It works with Auto Loot off.
- 👑 **Master looter:** press the loot key and the normal loot is taken; then corpses with loot to hand out open one after the other and stay open. Press it again for the next one. Auto Loot > Master looter can open them by itself after a fight.
- 💎 **Master looter, what to leave:** epics that don't bind now stay on the corpse for you to hand out. Auto Loot > Master looter > Items that don't bind: leave epics, blues and epics, everything, or nothing.
- 🧺 **Loot filter:** coins and quest items that bind are no longer left on the corpse.

## 📜 New in 1.4.38

- 🔤 **Missing letters:** letters gone from texts, or names cut to "..."? Type `/fixtext`, or press Fix missing letters under Settings > General > UI scale. It draws all text again (dennis).
- 💥 **Crash with the Christmas window:** its picture was too big for the game and could crash it (ERROR #132 at 004492E5) without ClassicAPI or DucielPerf. Now it's safe without any DLL.
- 📷 **UnitXP_SP3 v93:** the new version, with its own page: Settings > UnitXP. Camera, which nameplates show, no rain, targeting keys and a frame rate cap. Run the Octo Installer to get it; you can delete an old `UnitXP_SP3_Addon` folder.
- 🖥️ **Cap frames now:** one button on the Performance page, no file to edit (needs UnitXP_SP3 v93).
- 🧱 **Old DLL warning knows UnitXP:** it tells you when yours is out of date.
- 📏 **Without UnitXP:** nameplate fading, OctoDoTs and Auto Attack could take your experience points for a distance. Fixed.

## 📜 New in 1.4.37

- 🍎 **DLL updates on a Mac:** the old DLL warning and Settings > DLLs now say how to update on a Mac; the Octo Installer's script runs there too (Deathanu).
- 🧱 **Failed DLL downloads are named:** "Install UpsiUI DLLs.bat" now says which DLL it couldn't download, instead of "nothing to do".

## 📜 New in 1.4.36

- 🎨 **Recipes keep their colours:** scrolling a profession window down and back up no longer turns the recipes white; they stay orange, yellow, green or grey (Keeyn).

## 📜 New in 1.4.35

- 💬 **Whisper buttons no longer overlap the chat bar:** in the Top bar and Header chat designs, Add player, Days, Invite, Target and Who now have their own row under the bar (dennis).

## 📜 New in 1.4.34

- 🎄 **Christmas window:** the options window has one new look, a Christmas picture with twinkling lights. Home > Christmas lights changes their speed and colours, or turns them off. It replaces the old painted window frames.
- ⚠️ **Old DLL warning:** a box after login and a red card on Home when one of your DLLs is out of date, and a new page, Settings > DLLs, that shows them all.
- 🧱 **DucielPerf 1.0:** "Install UpsiUI DLLs.bat" works again (the old download was gone) and now puts in DucielPerf 1.0. Close the game and run it once.
- 💬 **Floating whisper window:** Chat & Panels > Whispers > "The window sits" lets the whisper window float again, above the chat or wherever you drag it (dennis).
- 🗺️ **Map menus keep their size:** the UpsiQuest and ModernMapMarkers menus no longer grow and shrink with the map zoom (dennis).
- 💰 **OctoLoot stands out:** a bigger, shining button, and cleaner icons on the window's buttons.
- 🐉 **Dragons in every colour:** Art > Unit frames has each painted dragon in up to 12 colours, in a list that scrolls.
- 🔴 **Raid visuals off means off:** switching them off also removes the areas already on the ground.

## 📜 New in 1.4.33

- 🛡️ **Fewer crashes (#132 at 0x007A2452):** UpsiUI no longer asks the game where other addons' frames and minimap buttons are anchored (that can crash when the anchor is gone); it reads their place on screen instead (Ric).

## 📜 New in 1.4.32

- 🌿 **584 herb spots the quest database lacks:** Moonwhisper Coast (222) and gaps in 30+ other zones, now pins on the world map (English clients; full client restart).

## 📜 New in 1.4.31

- 📊 **Meters that hide in or out of combat really hide:** they were only see-through and still caught the mouse, so the chat under them would not scroll (Lo5t1ncyb3r).
- 💬 **Right chat bottom bar:** it now takes the same chat design as the left one (Rcee).

## 📜 New in 1.4.30

- 🏹 **Fill my quiver, really fixed:** it said "no ammo in your ammo slot" with arrows equipped - this client gives no link for the ammo slot, so the ammo is now known by its picture (or the ammo you carry most). An empty quiver slot gets a whole stack, part stacks are topped up with just what fits, and a chat line says what moved.
- ⚙️ **Quality of Life > QoL > Quiver:** on/off, which ammo (equipped / carried most / any), also in combat, the chat line, and a Fill now button.

## 📜 New in 1.4.29

- 🏹 **Fill my quiver, fixed:** it now finds quivers and ammo pouches with ClassicAPI too, checks again every 5 seconds, and **/lazy quiver** fills one stack at once and says what it found (no ammo equipped, no quiver, quiver full, nothing left in your bags...).

## 📜 New in 1.4.28

- 📊 **Meters, pack to pack:** when nobody in your group deals or takes damage for 5 seconds the fight ends, even if you never left combat, so the next pack starts at 0 (Meters > Data > Fights, "New fight after a pause of"; boss fights never split). "Current" shows the last pack alone, even with Merge trash on.
- 🏹 **Fill my quiver (OctoLazy > Bags, chat & more):** the ammo in your ammo slot moves from your bags into your quiver or ammo pouch by itself whenever there is room. Off on existing installs: tick it.

## 📜 New in 1.4.27

- 🔍 **Profession search:** the x in the search box clears it again (and shows every recipe).
- ⏱️ **OctoRanks 5-man timer:** one boss kill seen twice (the "dies" and "You have slain" lines) no longer resets the run as "died twice - a new instance?".

## 📜 New in 1.4.26

(New file: needs a **full restart of the game**, not just a /reload.)

- 💬 **General and World chat back in raids:** "Quiet chat in raids" hid every channel while you were in a raid and was on by default. It now starts off for everyone; switch it on in the raid chat options or with /upsiraid quiet.
- 🖱️ **/upsiclick:** if clicks on the world stop working (only nameplates take them), point at the ground and type /upsiclick to see what is in the way, then /upsiclick fix to clear it - no relog.
- 👥 **Friends List window:** every tab and button now sits on its painted spot.

## 📜 New in 1.4.25

- 🎯 **Raid marks over heads follow your pick:** the set you pick on Art > Raid marks now also shows over heads with nameplates off. All 38 sets ship as small game patches; the "Play OctoWoW" shortcut (Octo Installer 2.7.0) and "Install UpsiUI DLLs.bat" put in the one your last-played character picked before the game starts. Picking a set opens a pop-up that says what to do: reload for frames and nameplates, full restart through the shortcut for over heads.

## 📜 New in 1.4.24

- 🎯 **Raid marks over heads:** "Install UpsiUI DLLs.bat" now also puts UpsiUI's raid marks in (Data\patch-!.mpq), so the marks the game draws over heads with nameplates off are ours too, as the Octo Installer 2.6.0 does. Restart the game fully afterwards; delete that file to get the game's own marks back.

## 📜 New in 1.4.23

(New pictures: needs a **full restart of the game**, not just a /reload.)

- 👥 **Painted Friends List window:** runes and tentacles round the friends and ignore lists. The painted buttons (Add Friend, Send Message, Remove Friend, Group Invite), the Friends / Ignore tabs, the Friends / Who / Guild / Raid tabs and the red X all work; drag it by the stone. Who, Guild and Raid keep the plain window. Switch on Art > Frames.
- ❤️ **33 painted outlines on both bars:** 13 new ones (Fel spikes, Orrery, Blood heart, Sun disc, Stained copper, Rune forge, Wild root, Void eye, Gearworks and more), and every power outline now fits the health bar too.
- 🪞 **Mirror the border:** flip a frame's painted border left to right, each frame on its own.
- 🖱️ Clicking a bar wearing painted art in the Unit frames preview opens its Bar art card.
- 🎯 **Focus fixed:** /focus shows the frame at once (no more /reload), it no longer drops after the first focus, and /focus on your focus (or with no target) clears it.
- 💰 **Auction house:** the Exact button works the moment you click it; hide items from the selling page (Show hidden brings them back); prices show every unit, "14g 10s 00c", so they line up.

## 📜 New in 1.4.22

- 🇷🇺 **The Art Pack in Russian:** Art > Overview, Art > Unit frames, every gallery tab, button and tip, all 28 painted border names, and the picture counts ("28 обводок", "на 3 рамках") now read in Russian on a Russian client.

## 📜 New in 1.4.21 - 🎨 The Art Pack

The art pack we promised is here: hundreds of hand-painted HD pictures for your marks, crests, unit frames, bars and windows, and one place to manage them all. Open **Art & Extras > Art** and start clicking. (New pictures need a **full restart of the game** the first time, not just a /reload.)

- 🗂️ **Art > Overview, your whole art collection on one page:** a card for every kind of art (raid marks, elite crests, window frames, frame borders, bar outlines, bar fills, elite dragons, bar end art, custom media) showing how many there are, what you use right now, and Open to change it. Under it, a table of every unit frame's art with an Edit button, and one switch for all window frames at once.
- 🖌️ **Art > Unit frames, a full art editor:** pick a frame (Player, Target, Party, Raid...), watch it live, and click pictures for its border, health outline, health fill, power outline, power fill and elite dragon. Two sliders fill and drain the preview so you see exactly how it empties. "Use on every frame" copies the look everywhere in one click.
- 🎯 **33 new painted HD raid mark sets:** Tidecaller, Cathedral, Lichbound, Gearwright, Wildwood, Relics, Abyssal Kraken, Celestial Glass, Dragon Relic, Elven Nature, Molten Core, Scourge Runes, Clockwork, Geode, Deepglow, Starlit Rings, Stained Glass, Icecrown Frost, Fel Legion, Tarot Foil, Wax Seals, Cyber HUD, Cutie Pals, Origami, 16-Bit, UpsiClear and more. A new picture gallery shows all eight marks of every set in tabs (Painted HD, Gems and glass, Crafted, Clean and fun, Classic), and the nameplate mark now goes up to 160 px.
- 👑 **88 new elite crests:** 8 painted HD crest sets (a piece each for elite, rare, rare elite and boss) and 80 crests in gold, silver, ice blue, red and void purple. Pick a colour per unit kind with one click. Your crest set shows on nameplates too, and changing the set changes every mark at once. They replace the old drawn crests.
- 🖼️ **28 painted frame borders:** brackets, clockwork, frost, dragons, wreaths and rails round the whole unit frame. The opening fits your frame exactly at any size; corners and ornaments keep their shape.
- 🐉 **8 painted elite dragons and corners:** Wyrm Coil, Kraken Arm, Griffon Drake, Bone Wyrm, Gilded Filigree, Skull King, Lion Guard and Spine Tail, flush on the frame's side in gold, silver, ice or red.
- ❤️ **Painted health and power bars:** 20 outlines (gold, steel, frost and lava for both bars, plus vines, void crystals, copper gears, holy wings, arcane silver, wildwood, fel thorns, shadow crystals, sun temple, clockwork, crimson and circuit for power) and 32 painted fills. Fills keep their own colours and empty like a gauge instead of squashing; the newest ones show their own drained picture as you run dry.
- 🪟 **Painted window frames, on for everyone:** runes and tentacles round the options window, talent window, character window, every profession window and the spellbook. Each one fits its window exactly, has its own title plate, tabs and red X, drags by any part of the frame, and has a size slider. Switch each on or off on Art > Frames.
- 📖 **Spellbook and professions fitted snug:** the spellbook's tabs sit in the frame's side slots and its spells fill the whole page; profession windows put Create, Create all and Exit on the frame's own bar.
- 🔘 **Stone tick boxes and picture buttons** from the frame's art across the options window, and the gold titles are now the light bdot blue.
- 🧥 **Gear sets and enchants panels** sit beside the framed character window instead of under it.
- 📛 **Raid mark above the name on nameplates,** 64 px, like the game's own.
- 🇷🇺 **More Russian:** every remaining options, window and tooltip text translated.

## 📜 New in 1.4.20

- ⏱️ **GCD bar:** a new tab beside the swing bars, Swing Timer > GCD bar (or `/upsigcd`). A bar for the global cooldown, so you can press your next spell the moment it is ready. It reads the global cooldown straight from nampower or ClassicAPI when you have them, else from your spellbook. Put it under or above your cast bar (as wide as it, if you like) or anywhere with Move Frames. Fill or empty, four directions, any bar texture, class or your own colour, spark, border, time left, the icon of the spell that started it, a flash when it is ready, and when it shows (only while it runs, in combat, or always). Live preview on the page. Off until you tick it. Thanks Lo5t1ncyb3r.
- 🎯 **The cursor ring's global cooldown** now comes from nampower or ClassicAPI too, when you have them.

## 📜 New in 1.4.19

- 📍 **World marker bar options:** right-click the bar in Move Frames (or Settings > WeirdUtils > Marker bar). Show it always, on mouse-over (faded until the mouse is on it), only in a group, or only when you lead or assist. Mark size, spacing, scale, a column instead of a row, the backdrop and the remove-all button are all yours to set.
- 🔥 **Threat % on the target frame:** a new option in Unit Frames > Frames, "Threat % on the health bar (target)". Your threat on your target shows at the left of its health bar: red at 100%, orange from 80%. Off until you tick it. Thanks Simpson.

## 📜 New in 1.4.18

- 🎒 **Swapping bags is easy now:** right-click a bag on the bag window's bag bar to empty it into your other bags (and the bank when it is open). Or just drop a new bag on a full one: it is emptied and the new bag goes in by itself. Special bags that refuse an item are skipped, and it tells you when there is no room left.
- 🐙 **Our own logos:** the pfUI-Octo wordmark now tops the options sidebar, and the octopus crest sits in a glowing frame at the top middle of the options window.
- 🎯 **Cursor ring and crosshair:** a new Quality of Life tab, Cursor & crosshair. A ring round your mouse pointer shows your casts and the global cooldown (shake the mouse to find it), and a crosshair over your character turns green, yellow or red with your target's range. Live preview on the page.

## 📜 New in 1.4.17

- 🏰 **Raid Settings!** A new gold tab, first in Settings. Everything that helps a 40-man run is in one place, and it is all set by itself when you go into a raid:
  - **Lighter graphics:** glow, weather, spell particles, footstep dust and view distance are lowered while you are inside, for more frames when 40 players cast at once. Your own settings come back when you leave. This used to be the Raid graphics card on the Performance page.
  - **UpsiQuest put away:** 5 seconds after you go in, the game reloads without UpsiQuest and frees its quest and mob data, about 15-25 MB of add-on memory. You can press "Not this time", it never reloads during a fight, and you can pick "Ask me first" instead. When you leave, a box offers a reload to bring UpsiQuest back; it doesn't ask on a corpse run. Gathering, auctions and item names keep working in the raid.
  - **Smooth fights:** no memory clean-up in the middle of a pull, and the memory ceiling.
  - One button sets the recommended raid settings, and the page says what each part saves. After the first raid it shows how much memory was really freed on your PC.
  - New characters start with it on. On an existing setup, turn it on from the tab.
- 🧭 **Tabs in a new order:** Raid Settings!, DucielPerf and WeirdUtils first, then Performance. In the sidebar, Settings now sits above UI layouts.
- 📕 **UpsiQuest off frees its memory too:** a new switch on the UpsiQuest page. With UpsiQuest switched off, its quest and mob data is emptied as well. Thanks to Iso.
- 📍 **World marker bar shows again:** switching the bar on now brings it back after Move Frames' Hide, and a bar saved off the screen is moved back to the top middle. `/upsimarkbar` shows it and says why it was not shown (`/upsimarkbar reset` puts it back in the middle).
- 🔧 **WeirdUtils: the DucielPerf / WeirdUtils choice sticks.** Picking WeirdUtils in the drop-downs no longer snaps back. The page says when DucielPerf's own window still needs the part turned off.

## 📜 New in 1.4.16

- 🐧 **Clearer Linux box in Best FPS for your PC:** the box is a list of what to have on, not something UpsiUI checked. The game can't see Wine's settings, so "Esync / Fsync: On" looked as if UpsiUI had found them on. It now says so plainly and gives the plain-Wine way: start with `WINEESYNC=1 WINEFSYNC=1`. The GameMode line shows whether the Octo Installer found the gamemode package. Thanks to Iso for spotting it.

## 📜 New in 1.4.15

- 📬 **Taking one mail takes one:** clicking one of several identical auction mails (say 9 potions bought together) took all of them. Now it takes only the one you clicked. Collect all also goes at a calmer pace (about two mails a second), so the server no longer drops you for going too fast. Thanks to Lobo.
- 🧩 **WeirdUtils is optional again, beside DucielPerf:** **Install UpsiUI DLLs.bat** asks whether you want it. Its settings are a gold **WeirdUtils** tab right after DucielPerf in Settings, which lists everything it brings (minimap tracking, big cursor, PNG screenshots, per-day logs, the heal text fix). With both installed you pick which one runs world markers, smart clicking and the transmog fix, so they never clash.
- 🎯 **World marker bar on the BigWigs page:** the movable bar with the five markers now works with DucielPerf's markers too, and has its own card on the BigWigs page.
- 📝 **Combat log switch:** choose Leave it, Always off or Raids only, with a small red LOG button while logging is on. The log folder grows by hundreds of MB without it. Thanks to Rag.
- 📖 **Spellbook header shows the open tab:** it showed the tab opened before (Companions over your spells). The accent line no longer cuts through the character, inspect and friends window text. Thanks to Anasterian.
- 🛠️ **Raid tool cards:** a "needs" line no longer overlaps the description. The reagents box in profession windows no longer jumps up and down. Thanks to Lobo.

## 📜 New in 1.4.14

- ⚡ **OctoLazy quests with Alt, like the old pfUI:** NPCs & quests > Quest help has a new choice, **While I hold Alt**. Hold Alt as you talk to the quest giver and the quest is accepted and handed in for you. Shift still works as before.
- 🎁 **Pick a reward once and it is remembered:** NPCs & quests > With a choice of rewards has a new choice, **Let me pick once, then remember it**. The first time, pick the reward yourself, for example the Zanza you want. After that, the quest is handed in with that reward every time. **List them** shows the rewards it remembers and **Forget them all** clears them. New characters start with this on. Thanks to Iso for the idea.

## 📜 New in 1.4.13

- 🔁 **DucielPerf no longer loads twice:** if your dlls.txt had both `ducielperf.dll` (a copy put in by hand) and `dll\ducielperf.dll`, the game loaded DucielPerf twice. **Install UpsiUI DLLs.bat** now takes the extra line out and says so. `dll\ducielperf.dll` is the right one: it is the line DucielPerf's own install guide gives. The extra file stays in your folder. The Octo Installer 2.4.2 does the same. Thanks to Rag for spotting it.

## 📜 New in 1.4.12

- 💬 **Whispers button keeps your conversation:** while you are talking to someone, clicking Whispers opens the list over the conversation instead of closing it.
- 🔝 **Conversation buttons on the chat's top bar:** Days, Invite, Target and Who now sit in the chat's own top bar, in the look of your chat layout. Hover any of them for a short tip.
- ➕ **+ Add player:** next to the name at the top, it opens the Whispers list with the name box ready: type a name, press Enter.
- ⬆️ **Newest on top:** someone who whispers you moves to the top of the name list.

## 📜 New in 1.4.11

- 💬 **Whisper list fits 6 names:** the names down the side of the whisper window now show at least 6 (rows shrink a little when needed), and the "more (scroll)" line only takes room when some are hidden.
- ❌ **Red x to close:** every name has a small red x at its end that closes it (the conversation is kept in History). Right-click to close works again.

## 📜 New in 1.4.10

- 🔎 **Find a setting no longer covers the window:** typing in the "Find a setting" box drew the preview of every page on top of the window (unit frames, nameplates, the tooltip sample, Move Frames boxes and their buttons). The search reads every page to find your setting, and those pages' previews were never put away. Now they are, and you only see the list of matches. Thanks to Andayko for the picture.

## 📜 New in 1.4.9

- 🧪 **Every BigWigs raid tool has a Test:** on BigWigs > Raid tools each tile has a **Test** button that shows the tool right away, just for you: the orange danger circle around you (Raid visuals), the Resist check window, a 10 s pull bar, your raid icon over your head, the Proximity window, a respawn bar, your boss records in chat and a world marker under you. The chat says what you see and what it still needs.
- 🔘 **Switches that stick:** outside a raid BigWigs rests and showed every tool as off, so the switches looked red and did nothing that lasted. Each switch is now the tool's own BigWigs setting (kept between sessions). Pull timer, Resist check and Combat log range have no on/off in BigWigs, so their tile only has the Test.
- 🎯 **World markers explained:** they come from DucielPerf and only work in a group, for the leader or an assist. The tile now says so in orange, and its Test tells you why nothing showed. It also has a proper icon now.
- 📡 **Combat log range** (was "Range check"): the tile now says what it really is, how far away BigWigs hears fights, and its Test sets it to 200 yards.
- 🎬 **The demo runs BigWigs too:** raid and dungeon demos now show a pull bar before each pull, BigWigs' test fight on each boss (bars, messages, warning sign, proximity), the danger circle and your raid icon, respawn bars after trash, a boss time after a kill and the resist window once. Stopping the demo puts BigWigs back the way it was.

## 📜 New in 1.4.8

- ⚙️ **Settings first, in gold:** Settings is now at the top of the General list in the options sidebar, in gold.
- 🔌 **On / off for SCRM, UpsiQuest and BigWigs:** each has the power button beside it in the sidebar, like the other sections. Each change takes a reload, offered when you close the options.
- 🛑 **BigWigs warnings in the sidebar:** a short red word beside BigWigs when it is **not installed**, needs a **new version**, or needs DucielPerf for the **new raid vis** (danger areas on the ground). Hover the power button for what to do.

## 📜 New in 1.4.7

- ⚡ **DucielPerf tab:** a gold **DucielPerf** tab right after Performance in Settings. Clicking it opens DucielPerf's own window; the tab's page has the same DucielPerf card as Performance (what it does, its speed groups, All on, Open its window) and a button back to Performance.

## 📜 New in 1.4.6

- ⚡ **DucielPerf is the priority DLL:** "Install UpsiUI DLLs.bat" puts it in first and now says what it does for speed (loading, freezes, add-ons, fights, crash fixes) as well as for BigWigs. It also takes PerfBoost out of dlls.txt if you still had it.

## 📜 New in 1.4.5

- 🧹 **Neater "Best FPS" cards:** Your PC, What slows your game, One-click setup, your graphics card's settings and Windows, each its own card with clear label / value lines.
- ↩️ **Before and after:** One-click setup lists what it would change (now -> after) before you press it. Afterwards it shows what it changed (before -> now) with a **Go back to before** button that works any time later.
- ⚡ **DucielPerf in place of PerfBoost:** the PerfBoost card is gone (an old archived DLL nobody tried on OctoWoW). The new **DucielPerf (faster game)** card says what DucielPerf does, switches its seven speed groups (loading, add-ons, interface, raids, view distance, Windows scheduling, bug fixes), opens its own window and says how to get it when it's missing. With DucielPerf holding the memory clean-up during fights (for your whole group), UpsiUI's own fight hold steps aside so the two don't stack.
- 🌑 **One-click setup also turns off blob shadows** (`shadowLOD 0`, DucielPerf's tip: 1-2 ms a frame back in cities). Go back to before brings them back.
- 🖱️ **No more hardware cursor tip** (it often makes the pointer lag).

## 📜 New in 1.4.4

- 🚀 **Best FPS for your PC:** Settings > Performance has a new card. It shows your graphics card, driver, processor and screen, checks what slows the game down (started without the DLLs, laptop on battery, game on the slow graphics chip, power saving, background recording, old driver, screen Hz not used, heavy settings for your card and more) and says how to fix each one. **Set up everything for my PC** sets the game's side in one click (15 s to keep it or it goes back by itself). Then step-by-step lists for the NVIDIA, AMD or Intel app and for Windows or Linux. Your PC is read by the Octo Installer 2.3.0 (open it once, then restart the game).
- 🔔 **A message at login** when something red or yellow turns up (only again when something new does). Off with the switch at the bottom of the card. `/upsiperf pc` opens it.

## 📜 New in 1.4.3

- 📋 **About page:** a small change to the player count line (for the author's characters only; everyone else sees it as before).

## 📜 New in 1.4.2

- 💬 **Same bar on the right chat:** Chat > Design > "Same bar on the right chat" gives the right chat the left chat's top bar, same look and buttons. Its Chat button is the right chat's window (right-click: its settings). Off unless you tick it.
- 🧭 **Move Frames fixed:** a box hidden in the middle of a drag (the gryphons) no longer floods "unlock.lua:543" errors or stops other boxes from moving.

## 📜 New in 1.4.1

- 🧭 **Tracking button back to how it was:** UpsiUI's own square tracking button is on the minimap again for everyone, also with WeirdUtils (its button never sat right on UpsiUI's map and is now always hidden). Right-click it for the tracking menu, left-click to stop tracking.
- 🪨 **Hide tracking buff works:** with it on, Find Minerals / Find Herbs no longer show in the buff row (and no longer twice).

## 📜 New in 1.4.0

- 🎉 **The December re-release:** a new banner, home page and guide with fresh pictures, after over 550 updates since November. See the top of this page for everything new.
- 🐲 **BigWigs in the menu:** /upsiui > BigWigs shows if BigWigs is installed and up to date, one-click profiles per role, raid tools, boss modules and every BigWigs setting; its bars can take UpsiUI's look.
- 🔥 **Raid visuals:** with Hapto's BigWigs and the DucielPerf DLL, boss danger areas (fire, cones, bomb circles) are drawn on the ground. **Install UpsiUI DLLs.bat** now puts DucielPerf in (it replaces WeirdUtils, world markers, the transmog fix and Interact); the BigWigs page tells you what is missing and how to get it.
- 💬 **BigWigs menu, the new look:** BigWigs has its own section at the top of Interface: lights for BigWigs, its raid packs and the raid visuals, Raid tools as tiles with on/off switches (Resist check, Pull timer, Raid icons, Proximity...), their settings open below, and button rows that fit.
- 🧭 **UpsiQuest lighter still:** the Turtle and OctoWoW quest data is merged into one copy, read only when needed.
- 🪄 **DLL installer:** nampower 5 and every DLL checked before it goes in.

## 📜 New in 1.3.33

- 💬 **Whispers page:** the chat's Whispers button opens a neat page with everyone you talk to. New whispers go to the top with a green flag and a NEW count; the rest follow newest first. Type a name in the box to find someone, or press Enter to whisper someone new. Scroll with the mouse wheel, click a row to open the conversation, right-click anywhere (or Esc) to close.
- 🛠️ **Side rail fix:** on a short chat the # channels button no longer lies on top of History.

## 📜 New in 1.3.32

- ⚡ **Ready for nampower 5.0.0:** UpsiUI, its built-in SuperCleveRoidMacros and OctoRinse work with the new nampower (and still with the old one). Nampower 5 fixes several game crashes, stops wasting work on events no add-on listens to, and closes the game at once.
- 🔔 **Update your DLLs:** with an older nampower you get a pop-up at login telling you to close the game and run **Octo Installer.bat** (Install / update), with the installer's link to copy. UpsiUI's own DLL installer now puts in nampower 5.0.0.

## 📜 New in 1.3.31

- 🖼️ **Unit frame preview no longer dark:** with the portrait on the health bar ("Healthbar Embedded"), the preview showed a black bar; it now shows the flat portrait picture so the bar keeps its colour. Hovering or clicking a part (the buffs too) only brightens it now and never leaves it tinted.
- 🟦 **Neater Change together bar:** Copy from..., the frame chips and the help button sit in one framed strip, every chip the same size, edge to edge.

## 📜 New in 1.3.30

- 💡 **Bright previews on every page:** big previews at the top of a page (Nameplates, Tooltip and others) were drawn dimmed since they started scrolling away with the options. Now they always draw at full brightness: the preview shows while the page is at the top and gets out of the way as soon as you scroll down to the options, then comes back when you scroll up again.

## 📜 New in 1.3.29

- 💡 **Tooltip preview at full brightness:** the sample mob and item on the Tooltip page were still drawn dimmed, because the preview sits inside the page's scrolling area and the game darkens what is drawn there. They are now drawn above the page instead, sharp and bright, and they hide while you scroll the preview out of view.

## 📜 New in 1.3.28

- 💬 **Tooltip preview, bright and tidy:** the sample mob and item on the Tooltip page are now drawn at full brightness in your tooltip font (they looked dim before), side by side and level, and they always fit inside the preview instead of running down behind the Plain / Neat / Everything buttons.

## 📜 New in 1.3.27

- 🎥 **Raid recording works again:** the built-in Chronicle logger (OctoRanks) now starts when you log in. Before, it never started, and turning recording on gave "core.lua:224: attempt to index field 'frame'", so MC / BM runs could not be recorded.

## 📜 New in 1.3.26

- 💬 **Tooltip page:** the tooltip has its own page now (Combat & Items > Tooltip), with a live preview of a mob and an item that changes as you click. One click picks a look: **Plain** (only the game's lines and your quest progress), **Neat** (everything, short values) or **Everything** (everything, in full). Or set each part yourself: the health bar and its numbers, class-coloured names, the coloured border, PvP title, guild and rank, their target, mob hits / armor / resists, item level, where it drops, disenchanting, herbs, ore and skinning: always, only while Shift is held, or never.
- ✏️ **Each value your way:** mob hits in full, short, hit only or dps only; armor in full, short, armor only or the share it stops; resists as the number, the % or both; skills with or without "you 123". Pick your own colours for the labels, values, names and notes, the font, the text size and how solid the background is (those show at once, no reload).
- 📦 **Everything stays in the box:** mob lines (Hits, Armor) no longer run past the tooltip's edge. The tooltip now grows to hold every line, other add-ons' lines too, and more than three resist schools go on two lines.
- 🔁 **Restart once:** a new file, so restart the game fully once. New characters start with the short values; characters that already had UpsiUI keep the full ones until you pick Neat.

## 📜 New in 1.3.25

- 🛠️ **No more SCRM error flood:** if one of the built-in SuperCleveRoidMacros files stops part way while loading, it now switches itself off and says once in chat what went wrong, instead of an error ("ClearResistState") every time you click a target. Please send that chat line to the UpsiUI Discord.

## 📜 New in 1.3.24

- 🌳 **Talent planner:** paste a talent link from the octowow.st calculator (`/plan <link>`, or the Talent planner button in the specs window) and UpsiUI learns the points for you, one at a time, out of combat. Each saved spec can have its own plan. Auto-learn on level-up is opt-in, and it asks before spending more than 5 points. `/plan` opens it, `/plan learn` learns now. New files: restart the game fully once.
- ⏱️ **Buff timer styles:** the Buffs page has a new **Time left** tab. Pick how the time reads (UpsiUI, clock 59:12, clock under 10 minutes, Blizzard "59 m", exact "6m 12s"), its colour (UpsiUI, white, your own colour, or fade green to red), where it sits (under the icon, or inside it at the middle, top or bottom), the outline, hide the time on long buffs until they get close, and a red, blinking warning in the last seconds. Everything starts at the old look.
- 🪟 **Sharp window look:** every game window UpsiUI skins (spellbook, talents, character, professions, quests, mail, vendors, options and more) now matches the options window: a solid dark panel, a header bar with an emblem for the window and a thin accent line under it, and a clean outline. In the profession windows the skill bar reads clearly (white words on a dark bar), categories are slate bars with an accent line, and the picked recipe gets a soft accent light instead of a solid green bar. The old grime, scratches and burnt edges are gone, and so are the wooden skill bar and the faded picture in the profession windows. The spellbook gets a row behind each spell and marks the open tab. Switch it off under Settings > Scale, profiles and look.
- 💰 **Craft cost line fixed:** in the profession windows the "Cost / Sells / Profit" line no longer sits on top of the "Requires" line (Enchanting rods, or a long list of tools that runs onto two lines). It now goes under the last line of the recipe, and the reagents move down to make room.
- 📜 **Options easier to see:** on pages with a tall preview at the top, the preview now scrolls away with the options, so the options get the whole height.
- 🧠 **Goblin Brainwashing Device:** it opens UpsiUI's specs window again instead of the old gossip window (switched back on once for everyone). Each spec row has a Plan button, the window explains the planner and what to have ready to import, and the device's own menu has a "UpsiUI specs window" button to bring ours back.
- ✨ **NEW marks clear where you click:** opening a sidebar section or a tab removes its NEW badge; each new setting keeps its own glow until you click it.

## 📜 New in 1.3.23

- 🧩 **SCRM tab:** SuperCleveRoidMacros is built into UpsiUI, and now it has its own page in the options (General > SCRM): whether it is on, update speed, the macro syntax checker, learning messages, the overflow buff frame, and buttons to list or clear what it has learned. No more /cleveroid commands needed. New file: restart the game fully once.

## 📜 New in 1.3.22

- 💬 **The right chat window stays:** on a new setup, the first reload (for example after switching an addon on or off) no longer switches off the right chat window the setup made.
- 🧭 **No more black square on the tracking button:** with WeirdUtils, the square tracking button (Find Herbs, Track Beasts and the rest) draws its icon above its frame again instead of a black box.

## 📜 New in 1.3.21

- 🧠 **About 3 MB less memory for everyone:** the OctoRanks rankings keep only the lines they use once the live data has arrived, and no longer hold a second copy of it; item sell prices are loaded once instead of twice (the auction house and profession profits now use the same prices).
- 🏅 **Smaller honor log:** each honor record takes about a quarter of the memory it did. Your saved history is converted the first time you log in and shows exactly as before.

## 📜 New in 1.3.20

- 🧠 **About 11 MB less memory:** UpsiUI loaded the text of all 8 languages; now it keeps only the ones in use (your chosen language, your game's and English). More room before the game's memory limit.
- ⚡ **Lighter in fights:** the damage meter no longer makes throwaway data on every combat line (about 95% less clean-up work, so fewer freezes in big raids), and combat lines are sorted out far faster (about 80% less time spent on them). The numbers are exactly the same as before.

## 📜 New in 1.3.19

- 🟦 **Square minimap button:** the UpsiUI minimap button is an UpsiUI square again - UpsiUI's border, the gear icon filling it - wherever it sits.

## 📜 New in 1.3.18

- 🙈 **No more "Unknown unit" at the top of the screen:** UpsiUI's quick target checks (range, focus, mouseover, totems) could make the game show it; that line is now kept off the screen.
- 🔘 **Minimap button:** a new look for the UpsiUI minimap button (made square again in 1.3.19).
- 🔒 **Player names private:** the About page still counts everyone running UpsiUI and their versions, but no longer lists anyone by name.

## 📜 New in 1.3.17

- 🔔 **Update reminder once a day:** while your UpsiUI is out of date, the update window opens at every login and at least once a day - "Quiet for a day" (was "Don't show for this version") and switching the window off only quiet it for a day. A newer version now shows as soon as the author is on it, not only once three players are.
- 🔗 **OctoLauncher link checked:** every launcher link UpsiUI shows is now the one exact form OctoLauncher installs into a folder called pfUI (the About page's backup link would have made a "pfUI-Octo" folder that never loads).

## 📜 New in 1.3.16

- ✨ **NEW marks + opt-in features:** new options glow gold and say NEW (on the setting, its card, tab and sidebar section) until you click them. New features now start OFF on characters that already had UpsiUI - turn them on when you want them. Settings > Scale, profiles and look > Options window; `/upsinew` lists what's new.
- 🎨 **Better colour picker:** it says exactly what you are editing (page > card > setting), shows Was > Now (click Was to undo), and has one-click class colours, common colours and your last 10 colours, next to the hex box and Default. Colour rows show a wider chip with its hex code.
- 🟩 **Nameplate bar colour per kind:** friendly players, friendly NPCs, neutral, enemy NPCs and enemy players each get their own colour (Nameplates > Class and name colours). Untick "Class colours on friends" to make friendly bars green or any colour.
- 🪧 **Nameplate preview, one plate at a time:** pick the plate above the preview (Target, Enemy NPC, Enemy player, Friendly NPC, Friendly player, then Rare / quest). That plate's own bar, colour, texts, size and cast bar sit either side of it, in small tabbed sections (Bar | Text, Threat | Tank | Cast bar...).
- 🔥 **Threat colours per stage:** each threat stage its own colour and bar texture.
- 🎚️ **Classic UpsiUI colours:** one click colours nameplate bars like the old pfUI (and one click puts the Octo threat colours back).
- 🔁 **Cast bar layout preview:** switching between Plater and UpsiUI layouts now changes the preview at once.
- 🖱️ **Unit frame mouseover highlight:** a line, thick line, wash or both in your colour, per frame (Border and background card).
- 🧾 **Buff filter per unit frame:** show only listed buffs, or all but listed ones (Buffs card).
- 🖼️ **Unit Frames page:** pick a frame with the tabs; its main settings sit either side of the preview, and changes redraw smoothly.
- 🌿 **Minimap tracking icon:** back to UpsiUI's square look (it had gone back to the Blizzard gold ring).
- ⏱️ **Profiler:** `/upsiprof save` keeps the report (also saved at every logout while on).

## 📜 New in 1.3.15

- 🗂️ **Logs folder notice:** shown once after updating - old combat logs pile up in the game's Logs folder (one player had 2.5 GB). It says which files are safe to delete, shows whether combat logging is on, and can switch it off. `/upsilogs` opens it again.
- 🔒 **OctoLink paused:** the KoS list and `/octo` status are switched off for now while they are tested.

## 📜 New in 1.3.14

- 🧩 **Your macro add-on carries over:** a separate SuperCleveRoidMacros has its settings copied into UpsiUI's built-in copy, then is switched off once (tick it again to keep yours). CleverMacro and Roid-Macros are left running and UpsiUI's copy steps aside for them.
- 🎯 **@cursor works in macros:** CleverMacro-style `/cast [mod:shift,@cursor] Rain of Fire; Shadowburn` now casts at the cursor with the built-in SuperCleveRoidMacros (it always fell through to the last spell).
- 🖼️ **Unit Frames page:** a smaller preview with the frame picker, Copy from and Change together beside it, and a cleaner tab bar - more settings fit on the page.
- ⚡ **Lighter options window:** its moving previews draw at most 30 times a second and its small timers run less often; the performance window now names the options page a script belongs to.
- 🧪 **Stress test and Kui_Nameplates:** the raid stress test no longer makes Kui_Nameplates error (its fake casts now carry a cast time).

## 📜 New in 1.3.13

- 💥 **OctoDoTs crash fixed:** turning on the "Has raid mark" filter (or anything that empties the bars) no longer crashes the game with ClassicAPI.

## 📜 New in 1.3.12

- 🧹 **Every option in one place:** about 60 settings that showed on two or three pages now live on one page only (OctoDoTs Raid / Class, Action Bars, Chat, Nameplates, Unit Frames, Minimap, QoL, Data sharing, ItemRack, Meters). Where one moved, the old spot points to it.
- 📋 **Shorter cards:** 23 long option cards are split into smaller ones, each about one thing (cast bars, incoming heals, buff timers, title bar buttons...). The Swing Timer's text size and fading sit behind the "..." next to Height.
- ❓ **Quest helpers page:** now three buttons to where each quest helper lives (nameplate marks, bag marks, item tooltips).

## 📜 New in 1.3.11

- 🎒 **Your alts' items on tooltips:** an item's tooltip lists your other characters on the realm who have it, with how many in their bags and bank. Log on each alt once (and open its bank) to fill it in.
- 💾 **Profiles take everything:** loading a saved profile on another character now brings your frame positions, meters, UI layouts, the second chat panel and which chats and channels each chat window shows. Press Save on your profile once to add the chat setup to it.
- 🧭 **One tracking button:** with WeirdUtils' tracking button on the map, UpsiUI no longer adds its own second one.
- 💬 **Links work in whispers:** click an item in a whisper to see it, shift-click to paste it; shift-click an item while typing a whisper pastes it there.
- 🎲 **OctoLazy rolls on new items:** ZG coins and bijous (and the other rules) roll as set even the first time an item drops.
- 🔥 **Blizzard's cast bar stays away:** switching UI layout (entering a raid or battleground) no longer brings it back.

## 📜 New in 1.3.10

- ⚔️ **Auto Attack no longer switches itself off:** a stun, fear, Gouge, Sap, Blind, Vanish or an evading mob stopped your swing and Auto Attack then left that mob alone. Now only a stop you make yourself (your attack button, a macro, the Attack spell) does that; anything else and the swing starts again.
- 🎨 **Hex colours stick:** a colour typed in the colour picker's hex box shows at once, and Okay keeps it (it needed Enter before).

## 📜 New in 1.3.9

- 🖱️ **Game windows move with a plain drag:** no Shift needed any more - grab the character window, spellbook, Friends, trainers and more anywhere and drag. They still open where you left them.
- 👥 **Raid tab stays in the Friends window:** dragging it pulled the raid groups out on their own; they snap back inside, and dragging the tab moves the whole window.

## 📜 New in 1.3.8

- 📍 **Chronicle logs with positions:** the built-in Chronicle logger is now version 1.1 (was 0.38), the same as Chronicle's own addon. Your logs now include where everyone stands and moves (with ClassicAPI or SuperWoW), plus health and power over the fight. Needs a full game restart.

## 📜 New in 1.3.7

- 🎨 **Bar backgrounds:** a new card at the top of Chat > Design and Chat > Panels gives the top bar, the bottom-left strip and the bottom-right strip a colour and an opacity each, plus a See-through button for all three.
- 🪟 **0% means see-through:** the top bar's tab boxes no longer stay dark when its opacity is at 0%.

## 📜 New in 1.3.6

- 🎯 **Realm kill-on-sight list:** `/octo kos` shows the realm's KoS list, kept by the realm data bot for every UpsiUI player. Report someone with `/octo kos add Name reason` (withdraw with `/octo kos del Name`); a name goes on the list once 3 different players report it. Enemy players on the list give a red warning and a sound when you target or mouse over them, and a "KoS" line on their tooltip. Needs Data sharing on. Needs a full game restart.
- 📡 **`/octo status`:** asks the realm bot for its ping, players online, server uptime and how many UpsiUI players are on.

## 📜 New in 1.3.5

- 🧠 **UpsiQuest uses far less memory:** its item, mob, object and drop lists are kept as compact text and only turned into tables when UpsiQuest needs them. About 40 MB less in total; fewer "not enough memory" crashes and freezes. Needs a full game restart.
- 🗺️ **OctoLoot maps built in:** the dungeon and raid maps now ship with UpsiUI (Atlas-CFM's pictures, with their licence). Atlas-CFM is no longer needed - switch it off to save more memory.

## 📜 New in 1.3.4

- 📏 **XP and reputation bars keep their size when moved:** dragging either bar in layout mode cut it loose from the chat panel it takes its length from, and it shrank to a tiny 5×5 square that couldn't be made bigger. Moved bars now keep their length (ones already moved get it back by themselves), and layout mode's size box sets their real width and height. (Thanks Raymon)

## 📜 New in 1.3.3

- 🧯 **Inspect freezes and crashes fixed:** "Other players' gear" is now off for everyone and never inspects anyone in the background. Games close to the client's memory limit froze or closed ("not enough memory") with it on. If you want it back on, find it on the Data sharing page; gear then only comes from Inspect windows you open yourself.
- 🪟 **Moved windows no longer overlap:** a game window you moved keeps its own spot only while it is the only one open. Open two (Character + Friends) and they sit side by side again.
- 🧮 **/upsimem:** shows how much Lua memory UpsiUI's loading steps and your other add-ons use (after a full relog).

## 📜 New in 1.3.2

- 🛡️ **More gear on the realm Armory:** when you open someone's Inspect window, and for your party / raid members (inspected quietly at most once a day each - only out of combat and in range, never while your own Inspect window is open), UpsiUI tells your realm's data bot what they wear. Packed small, only what changed, and only one UpsiUI user sends each person a day.
- 🛑 **It can never take your chat away:** these gear messages have their own extra-slow lane - at most one every 15 s and 4 a minute, never while you type or for 20 s after you said anything, never in combat, AFK or the first minute after a loading screen, and they stop for the session at any chat-speed warning. Its own switch: "Other players' gear" on the Data sharing page.
- ⚠️ New file: restart the game fully (not just /reload) after updating.

## 📜 New in 1.3.1

- 🛡️ **Your gear on the realm Armory:** a few seconds after you change gear, UpsiUI tells your realm's data bot what you wear (item, enchant and random suffix of your 19 equipment slots - never bags or bank), so the boards' Armory shows your real items with enchants. Only when it changed, never in combat; listed on the Data sharing page, and turning the feeds off stops it.

## 📜 New in 1.3.0

- 👥 **My characters (Data sharing page):** UpsiUI tells your realm's data bot which characters you play on this account (name, faction, level, class, guild), so the boards' owners can see them as one player. A link only counts once both characters have reported each other. With SuperWoW, other accounts played from the same WoW folder are linked too, marked as found through SuperWoW. Never shown on Discord or the public boards. On by default; switch it off, or leave one character out, on the Data sharing page. Designed by emp.

## 📜 New in 1.2.99

- 🛠️ **OctoLoot recipes show what they make:** each recipe's item now comes from Atlas-CFM's recipe data instead of a name match. 228 recipes fixed; most showed no item or tooltip before (armor kits, cloaks, cooking and more).

## 📜 New in 1.2.98

- 🩺 **`/upsiui check`:** a short report of what your game has: UpsiUI's version, your DLLs (ClassicAPI, SuperWoW, nampower, UnitXP), any other quest or loot add-ons in your folder, whether the built-in UpsiQuest and its database loaded, and what Auto Loot is waiting on. With ClassicAPI it's copied for you, so just paste it on Discord when something isn't working. (Thanks Wolfahrt)
- 🤫 **OctoLazy: quiet rules:** each loot roll rule has a **Chat / Quiet** button. Quiet rolls without the "OctoLazy Pass [item]" line in chat, but the roll still goes into the history. (Thanks Lurtzimus)
- 🔨 **OctoLoot: Hunting Spear:** the Survival recipe now shows the right spear, not the rare one that shares its name. (Thanks Andayko)

## 📜 New in 1.2.97

- 🤫 **Invisible for everyone:** the add-on route to the realm data bot no longer needs a guild. Every UpsiUI player tries it; if a game can't send it, UpsiUI quietly falls back to the hidden whisper for that session (the "not in a guild" line is hidden).
- 🪶 **No more player scanning:** the nameplate, target, mouseover and party scan for the boards is **gone**. The realm bots' own /who finds everyone online, so UpsiUI sends nothing about other players and your game does less work.

## 📜 New in 1.2.96

- 🤫 **Data to the realm bot, now invisible:** in a guild, UpsiUI sends the realm data bot (Errorgchat / Octopfui / Pfuiocto) **true add-on messages** that only the bot receives (OctoWoW's own TW whisper route). There is no chat line at all, nothing to hide, no AFK wait and no level-5 whisper rule. Without a guild it keeps the hidden whisper as before.
- 🪶 **Less work for your game:** the realm bots now find who is online and **ask for talents themselves**, so UpsiUI no longer scans nameplates for the boards. **Nearby players** is now its own switch on the Data sharing page, **off** by default. Turn it on if you want to help fill gaps.

## 📜 New in 1.2.95

- 🎨 **New chat designer:** the new chat has a **Design** tab (Chat & Panels > Design): pick a **layout**, pick a **frame** for it, then make it yours. Every choice is a small live picture you click; hover one for what it is.
- 🧩 **Nine layouts:** **Top bar**, **Folder tabs** (tabs standing on the window), **Under tabs** (tabs hanging under it), **Chips** (floating capsules), **Header** (a big title with icon buttons and a # channel menu), **Side rail**, **Slim rail** (a thin rail fixed to the chat's edge), **Sidebar** (a labelled list of every channel with its count) and **Dock** (a floating dock above the chat). Each has its own text style: Normal, CAPITALS or S P A C E D.
- 🖼️ **Ten frames for each layout:** **HD**, **Glass** (frosted, round pills), **Minimal**, **Boxed**, **Royal** (gold gems and a soft glow), **Classic**, **Neon** (glowing lines and words), **Aurora** (a wash of your accent colour), **Elevated** (a raised card with a shadow) and **Stone** (the game's own marble and gold). Each layout remembers its own frame.
- ✏️ **Make it yours:** accent colour, bar colour, opacity, font (UpsiUI's clean fonts or the game's), text size, text edge and icons for every frame, with a live preview. **Reset this frame** puts one back.
- ⚔️ **Raid chat on the bar:** a button (crossed swords) opens and shuts our raid chat window, lit while it shows.
- ☑️ **What the chat shows:** tick each button on or off (Whispers, History, Raid chat, Guild, Officer, Party, Raid, Battleground, Say), channel names as letters or full words, or tidy all channels into one # menu.
- 🧭 **Click the title:** the chat's title opens a menu of everything to read: your chat windows, Whispers, every channel and the raid chat.
- 📏 **Rails as tall as the chat:** more channels than room? Turn through them with the mouse wheel or a right-click, or open # for the full list. Growing past the chat is an option.
- ✨ **Alerts and glow:** a new whisper or channel line can **pulse**, **glow**, **shine** or **flash** in your colour and speed, and words can glow (the open button, new messages, or both).
- 🧹 **Tidy at any width:** when the chat is narrow the buttons squeeze (icons, count badges, a shorter name) instead of running into each other.
- 🪟 **Chat background that works:** one colour and one opacity slider (Design tab) change the chat windows at once, and an open conversation follows them.
- 🫥 **See-through bars:** the buttons' bar and the Guild / Armor / Ammo strip each go from solid down to 0%. (Thanks Javelin)
- 💤 **Fade when idle:** the buttons and the strip fade while you are not using the chat and come back when you point at it, type or get a whisper.
- 📊 **Panels tab:** the strips' font, size, edge, colour, CAPITALS, label and value colours, a glow on the words and dividers between slots, with a live preview; plus what each slot shows, sizes, the clock, hiding and the panel arrow.
- 🧭 **Simpler switch:** the top of Chat & Panels has just **Chat: Old | New**; Blizzard's own chat or panels moved to a card on the Windows tab.
- 🌿 **OctoLoot: Survival recipes:** the server's own Survival profession (Apprentice to Artisan), campfires and the Frostfire Vestments set pieces are in the loot browser. (Thanks Andayko)
- ⚠️ **New art files:** restart the game fully (not just /reload) after updating.

## 📜 New in 1.2.94

- 🔔 **Update popup reaches everyone:** an outdated UpsiUI asking the realm for the newest version now gets enough answers for its update window to open (it needed three players and only one answered).

## 📜 New in 1.2.93

- ⚔️ **Battleground queue times reach the boards:** not one queue time was arriving although BGs popped all day - this client reports 0 waited the moment a queue pops, so UpsiUI now remembers the wait while you are queued (or times it itself). Battleground results are also caught while you are still inside, not only when someone opens the scoreboard.

## 📜 New in 1.2.92

- 🏹 **Auto Attack works with Auto Shot:** starting Auto Shot switches melee off, and Auto Attack took that as you stopping on purpose and left the mob alone. Now a mob that runs into melee range gets your swing while Auto Shot is on. Stopping melee yourself still leaves that mob alone. `/autoattack why` also says when Auto Shot is on.

## 📜 New in 1.2.91

- 🔇 **No more "You cannot whisper yet (too low level)":** UpsiUI sends nothing to the realm data bot below level 5, and if the server still refuses, it hides the line and waits until your next level.
- 🚫 **Everything off means nothing sent:** with every switch on the Data sharing page off, nothing goes to the data bot (the leaderboards included).
- ⌨️ **Your chat comes first:** sharing pauses while a chat box is open and for 10 seconds after you say anything, so it never uses the server's chat speed you need.
- 👁️ **Threat window Hide works:** the Hide choice on Meters > Threat window now saves for any window showing threat (it was stuck on Always shown).
- 👥 **Nearby players found faster:** players around you are picked up as their nameplates appear or as they cast, sent in capped batches.

## 📜 New in 1.2.90

- 👀 **The realm boards miss nobody:** UpsiUI now tells your realm's data bot about the other players your game sees around you (target, mouseover, party, and nameplates with SuperWoW) - only what /who shows anyway: name, level, class, race, guild and your zone, never positions or gear, each name at most once per 10 minutes. Listed on the Data sharing page; turn the feeds off there to stop it.
- 📡 **emp's ping, merged with the heartbeat:** when your realm's bot pings the guild, UpsiUI answers with its heartbeat right away (only that bot, at most once a minute, report only - UpsiUI never takes commands). The heartbeat now also says which client DLLs you run (SuperWoW, nampower, ClassicAPI, UnitXP).
- 📦 **Fewer whispers:** the hidden lines to the data bot are packed together, several in one whisper, so the same data costs far fewer chat lines.

## 📜 New in 1.2.89

- 🛠️ **Action bar errors fixed:** when something cleared the action bar page, every button errored non-stop (ActionButton.lua:460 / :68). UpsiUI now puts the page back to 1 on its own.
- 👁️ **Hide the threat window out of combat:** Meters > Threat window has a Hide choice (always shown, hide out of combat, hide in combat).
- 🔎 **Find a box in layout mode:** General > Move Anything lists every movable frame (cooldown manager bars too). Pick one and layout mode opens with that box on top and its nudge box ready.

## 📜 New in 1.2.88

- 📡 **Realm data bots on for everyone:** your shared feeds now also reach your realm's OctoWoW data bot (Y'Shaarj Horde = Errorgchat, Y'Shaarj Alliance = Octopfui, N'Zoth = Pfuiocto) as a short whisper that UpsiUI hides - no chat line, nothing in your whisper windows or chat history, and your own whispers are never touched. Tried out in 1.2.87; the trial command is gone. Never in combat, held while you are AFK; turn the feeds off on the Data sharing page to share nothing.

## 📜 New in 1.2.87

- 🧪 **Realm data bot trial:** `/octoshare bottest on` sends this character's shared data to the realm's data bot as a normal whisper that UpsiUI hides (no chat line, nothing in UpsiUI's whisper windows or chat history). Off by default while it is tried out; `/octoshare bottest off` stops it. It waits while you are AFK and never sends in combat.

## 📜 New in 1.2.86

- 🛠️ **No more red "Unknown addon chat type" lines:** since 1.2.80 UpsiUI sent its shared data to the realm's data bot as an add-on whisper, and this server refuses those - one red line every few seconds. Sending to the bot is paused (guild and raid sharing carry on as before), and if the server ever refuses one of UpsiUI's messages again, the line is hidden and UpsiUI stops trying for that session.

## 📜 New in 1.2.85

- 📜 **OctoLoot scroll bars:** the instance, boss and loot lists show a thin bar on the right when there is more to scroll. Drag it or click it to jump.
- ✨ **Enchant tooltips in OctoLoot:** hovering an enchant recipe shows what the enchant does, as an enchant link does, above the skill levels and reagents.

## 📜 New in 1.2.84

- 💓 **Heartbeat to the realm data bot:** with the zone ping every few minutes, UpsiUI tells your realm's data bot your zone, level, class, latency, UpsiUI version and whether you are AFK, DND, queued for a battleground or in an instance. It goes to the bot only, never to guild or raid, is held in combat like all sharing, and switches off with "Battlegrounds, population, deaths & records" on the Data sharing page. UpsiUI only reports; it never takes commands.

## 📜 New in 1.2.83

- 🔒 **Realm data bots are fixed:** UpsiUI now picks the data bot by realm and faction (Y'Shaarj Horde = Errorgchat, Y'Shaarj Alliance = Octopfui, N'Zoth = Pfuiocto), and nothing can change it. The "Master character" box and the bot on/off switch are gone; the Data sharing page shows your realm's bot. To share nothing, turn the feeds off.

## 📜 New in 1.2.82

- 📡 **N'Zoth data bot:** players on N'Zoth, Horde and Alliance alike, now share with the realm's data bot, Pfuiocto. It is invisible and has the same off switch on the Data sharing page.

## 📜 New in 1.2.81

- 📡 **Y'Shaarj Alliance data bot:** Alliance players on Y'Shaarj now share with their own faction's data bot, Octopfui, the same way Horde players share with Errorgchat. It is invisible and has the same off switch on the Data sharing page.

## 📜 New in 1.2.80

- 🤖 **Realm-wide boards through the realm's data bot:** the feeds you already share with your guild (prices, flights, nodes, world buffs, boards, BG queues...) now also go to your realm's OctoWoW data bot as an invisible addon whisper - no chat line, no reply - so the realm-wide boards and Discord stats get everyone, not just one guild. Only your own faction's bot. If the bot is offline, the "No player named" line is hidden and UpsiUI waits 10 minutes before trying again. Off with one switch: Quality of Life > Data sharing > "Share with the realm's data bot".

## 📜 New in 1.2.79

- 🗡️ **OctoLoot trash drops (thanks Lobo):** every dungeon and raid with trash loot now has a "Trash mobs" entry - Dragonmaw Retreat shows the Dragonmaw Bulwark and the Dragonmaw set pieces.
- 💥 **Nameplate combat text (thanks tuki):** the combat text pages now say plainly when nampower is missing - your hits come from it, so without it only Test shows.
- 🗺️ **UpsiQuest missing its database:** instead of an error to report, UpsiUI says the files are missing and to reinstall UpsiUI.
- 💀 **Data sharing: deaths and crit records:** with "Send new feeds" on, UpsiUI also shares where you died, your level and what hit you last, and a new personal best crit or crit heal (amount and spell) - for death and record boards. Paced and silent in combat like every feed; listed on the Data sharing page, and off with that one switch.

## 📜 New in 1.2.78

- ✂️ **Shorter tooltips, your way:** every extra tooltip part now has its own switch on one card (Quality of Life > Tooltips > Tooltip extras). Mob hits, armor and resists each on their own (resists off, armor kept), how many creatures "Drops from" lists, and OctoLoot's Swaps, pages and the long "Used in" line - each Always, only while Shift is held, or Never. The auction price is there too.

## 📜 New in 1.2.77

- 💬 **System messages can be turned back on:** logins, logouts, rolls and /played vanished from chat for some, and the game's own menu has no switch for them. Right-click a chat tab > Filters > System Messages now starts with a **Show system messages** tick box, and the Chat page has a **System** switch for the main chat.
- ⚙️ **Chat settings are back in the new chat bar:** right-click **General** for the game's own window menu (font size, filters, channels, colours, lock, rename). Left-click it to pick a chat window (General, Combat Log); Whispers has its own button.

## 📜 New in 1.2.76

- 🧹 **Fixes the "Unknown addon chat type" errors** from 1.2.74/75: this client doesn't carry addon messages over a custom channel, so that's gone. Sharing is back to guild and raid, which work cleanly, with no error spam.
- 📨 **Realm-wide, the right way:** set your collector's name as the "Master character" on the Data sharing page and every client quietly whispers it (invisible) - off by default until you set it.

## 📜 New in 1.2.75

- ⚔️ **Battleground queue times:** UpsiUI now shares how long your BG queues take and who won, so the boards can show which brackets pop fast and how each realm is doing. Opt out on the Data sharing page.
- 🗺️ **Where is everyone:** a tiny, occasional note of your zone (never in combat) feeds an activity heatmap. No names, just a head count.
- 🛡️ All of it rides the same throttle-safe, combat-silent sharing from 1.2.74 - you won't notice it.

## 📜 New in 1.2.74

- 🔗 **Data sharing, one honest place:** a new Data sharing page (Quality of Life) lists everything UpsiUI shares with other players - prices, flight and transport times, gathering nodes, world buffs, board counts - each with its own switch, and you can turn the lot off. Nothing hidden, nothing personal.
- 🛡️ **Never spams the server:** every share message is now paced onto one slow stream, so all the feeds together can never trip the chat throttle. It goes completely silent while you are in combat and backs off if the server ever complains. You will not notice it.
- 🌍 **Realm-wide, not just your guild:** the feeds now reach the whole realm over a hidden channel that joins quietly and stays out of your chat windows, so the shared prices and timers are fuller for everyone.

## 📜 New in 1.2.73

- 🏁 **Fastest clears for every realm:** each realm's tab now shows its own fastest clear of each raid. Before, a realm only showed a raid when it held the record for all realms, so C'Thun and Y'Shaarj were empty.
- ⏱️ **Clear times to the second:** times are exact now, and every clear under an hour reads m:ss (a 9 minute Onyxia showed as "9m").

## 📜 New in 1.2.72

- 🐉 **Onyxia / Nefarian buff no longer hidden:** "Hide the tracking buff" hid the dragon head buff along with Track Dragonkin (same icon). Only the tracking buff goes now.
- ↔️ **Buff and debuff direction:** buffs, debuffs and weapon buffs can grow to the left or to the right, and new rows can go down or up (Buffs > Buffs and debuffs).
- 📦 **Consolidated buffs, like WotLK:** long buffs (raid buffs, world buffs, food) go into one icon with a count. Hover it to see them, click to keep the box open, right-click a buff to cancel it. They come back out when they run low. Off as it comes: Buffs > Consolidated.
- 📍 **Map ping on you, in the right place:** the pulse when you open the map now sits right on your arrow at any map size and zoom.
- 🔎 **Quest dots stay the right size:** taking a quest while the map was zoomed in made the dots tiny.
- 🖥️ **Fullscreen map:** a Fullscreen button next to the map's close button fills the screen (and back). It stays that way between openings.

## 📜 New in 1.2.71

- 🏆 **OctoBoards' realm boards count raids only:** Guild of the week, Unfinished business, Biggest turnout, Longest raid, Night owls and Realm wars no longer count dungeon runs (BRS, BRD, Black Morass...).
- ⏱️ **Real raid lengths:** a raid now lasts from its first boss pull to its last boss kill. A log left running for days showed Blackrock Spire at 72 hours.
- 🔁 **A raid uploaded twice counts once,** even when the two uploads start a few seconds apart. Boards rebuilt with the latest uploads.

## 📜 New in 1.2.70

- 🌍 **Translations, second round:** about 19,500 new texts in German, Spanish, French, Korean, Russian and both Chinese - OctoBoards, the auction and mail windows, OctoLoot, meter breakdowns, the minigames, OctoRinse and CooldownManager options, layout mode and the first-run setup.
- 🗣️ **Translated everywhere:** UpsiUI's own windows, buttons and tooltips now use the translations too, not only the options pages.

## 📜 New in 1.2.69

- 🏆 **OctoBoards tabs make sense now:** This Week, Realm Boards, Tonight, Guild Boards and Player Cards (were Realm, Community, Awards, Boards, Player). Chronicle's every-realm pages come first, then your own group's. Each tab has a picture, the open one is gold, and the line under the title says what it shows.
- 🏰 **This Week page:** opens first with every realm's top DPS, healer and parser, the realm war bar, guild of the week and fastest clear. New Top DPS, Top healer and Fastest clears boards. "Realm Leaderboards" sits above OctoRanks in the options sidebar.
- 📊 **Realm wars bar fixed:** small realms' names and kills no longer print over each other, and the bar reaches the end of its card.

## 📜 New in 1.2.68

- 🎯 **Enemy nameplates are back in battlegrounds:** without SuperWoW, the battleground filter took enemy players nobody had targeted yet for NPCs and hid them, so only your target had a plate. Now only plates known to be NPCs are hidden; an enemy it can't place yet stays, since it may be a player.

## 📜 New in 1.2.67

- 🏆 **OctoBoards, the leaderboards (`/boards`):** one window, four tabs.
  - **Awards:** tonight's raid or dungeon on its own loading-screen art, with a damage podium and cards for Top healing, Kick champion, Cleanse champion, Biggest crit, Iron wall and Floor inspector. Copy for Discord.
  - **Boards:** 27 boards (kills, deaths, gold looted, flights, jumps, duels and more) for your guild, raid or friends, this week or all time, shared between UpsiUI users.
  - **Community:** fun boards for each realm and all realms together from Chronicle's uploaded logs (Realm wars, Guild of the week, Top parse, Never dies, Glass cannon, Night owls and more), refreshed every day.
  - **Player:** anyone's card, with crowns for every board they lead.
- ⚡ **No more 1 FPS in raids from OctoDoTs:** debuff changes no longer force a full scan every frame.
- 🧪 **Raid stress test (`/upsistress`, Settings > Performance):** a pretend 40-player raid with a boss, adds, Fire Novas, AoE and a raid's combat log fed to every add-on, then a report of FPS, memory and which add-ons are busiest or erroring.
- 🎬 **Demo mode:** OctoRinse, proc alerts and the threat label now take part.
- 🧠 **Less memory:** UpsiQuest's leftover Turtle tables are freed after loading, the memory ceiling is 450 MB (was 600), and a chat line warns when add-ons hold over 350 MB.
- 📦 **Launcher installs:** the launcher's copy now has game files only (28 MB to download instead of 37).

## 📜 New in 1.2.66

- 📜 **Quest auto-complete:** no more `turtle-pfquest-questlog.lua:219` errors at quest givers, and picking the finished quest works when a quest giver has several.
- 📊 **Meters:** after a `/reload`, meter windows shown in combat stay above the chat instead of having its text over them.

## 📜 New in 1.2.65

- 🔍 **Find a setting:** no more `sct-options.lua:88` errors while typing when combat text is switched off.
- 💸 **Auctions, Sell tab:** the deposit is always shown, 0c included.
- 🧾 **Auctions, Browse:** a "Bought today" line shows how many of the listed items you already bought or won today, and what you paid.

## 📜 New in 1.2.64

- 💰 **Auto Loot works again:** the latest ClassicAPI changed how corpses are opened, which stopped Auto Loot in groups. It now sweeps everything in range in one go again, groups and raids included.
- 👑 **Master looters:** after the sweep it goes back to the corpses that still hold epics and gives you every one that isn't bind on pickup. BoP is always left on the corpse for you to hand out.

## 📜 New in 1.2.63

- 👀 **OctoRinse is much easier to read:** the player's name is now the big top line (larger, thick outline, shadow, brighter class colours), the debuff is a small grey line under it, rows are darker and the school colour is a soft tint instead of a strong block.

## 📜 New in 1.2.62

- 🛠️ **Profession windows no longer freeze:** the craft profit and missing-recipe parts redid all their work on every redraw (dozens when a window opens). They now run once when it settles, and switch themselves off with a chat line if one is ever slow.
- ⏳ **ID Timer built in:** counts the 5 instances an hour, with a countdown to each free slot and your saved raid IDs. Off until you first reset an instance (it asks), or Quality of Life > ID Timer, or `/idt`.
- ⏱️ **Run timer:** Alt + drag to move it.

## 📜 New in 1.2.61

- 🏎️ **Smoother in fights:** health and mana bars only redraw when they actually move, the swing timer draws at most 60 times a second (a landing swing still shows at once), and the action bars group their usable / cooldown checks to 20 a second. About 15-20 ms less work every second in a raid.

## 📜 New in 1.2.60

- ⚡ **Faster logins:** the options pages now start when you first open the options window, and the 40 raid frames and the party frames are made when you first need them (in a raid or party, layout mode, a demo), not at every login. The interface scale is no longer set twice. Check `/upsiload` to see your own times.
- 📜 **OctoLoot quests, easier to follow:** each quest chain is its own block ("Chain: ... 1 / 2 done") with every step in order, the steps outside the dungeon marked, and one quest per row. Done quests show a proper tick.
- ⏱️ **Run timer fixes:** resetting the instance or a break of more than 15 minutes now starts a new run instead of counting on. Click the timer to shrink it to a slim bar with just the time.

## 📜 New in 1.2.59

- ⏱️ **The dungeon run timer asks first:** the first time it would show, a Yes / No box asks whether you want it. No keeps your screen clear (runs are still timed and ranked). Switch it on any time on the OctoRanks page.
- 🐢 **`/upsiload` shows where your loading time goes:** the total from UpsiUI's first file to the world, each step (UpsiQuest's data, its clean-ups, files, modules, skins) and the slowest modules. Send us what it prints if your loading screens feel long.

## 📜 New in 1.2.58

- ⚔️ **Swing timer macros work without SP_SwingTimer:** the macro conditions that read the swing timer ([swingtimer], [mhswing], Slam and queue checks, [rangedtimer], [norangedclip]) now see UpsiUI's own Swing Timer, Flurry and haste included. If SP_SwingTimer is loaded, it still wins.
- 📖 **OctoLoot's minimap button goes into the minimap button menu** like every other add-on's. "Keep the button on the map's edge" on the OctoLoot page keeps it where it was.

## 📜 New in 1.2.57

- 📜 **Dungeon quests in OctoLoot:** every dungeon and raid has a Quests button ("Quests 5" = five still to do). It lists that place's quests for your side: in your log (with your progress), ready to take, needs a quest first, not your level yet, done.
- 🧭 **A guide for every quest:** click one to see what it asks, who gives it and takes it and where they stand, the whole chain step by step (each step done or not), what to bring and the rewards. Click "Given by", "Hand in to" or "Everything on the map" and UpsiQuest's arrow points the way, inside or outside the dungeon. Alt-click a quest for a waypoint to its giver; `/ol clear` takes it off.
- 👥 **Share quests** sends every quest of that dungeon in your log to your group, and walking into a dungeon tells you in chat how many of its quests you still have to do (`/ol quests` opens the guide).

## 📜 New in 1.2.56

- 📖 **OctoLoot, our own loot browser:** every boss on OctoWoW and what it drops, with drop chances, from the OctoWoW database (green and better plus quest drops, never greys). Nine sections like Atlas: Dungeons, Raids, World, Events, Collections, Factions, PvP, Crafting (1720 recipes) and your Wishlist. Click any item for its own page: its set, what it swaps for, every boss or vendor it comes from, the recipe that makes it. Dungeon and raid entrances and world bosses are marked on the world map. `/octoloot`, `/ol`. It is only loaded while the window is open, so it costs nothing in raids.
- 🖼️ **Stops the white textures + error #132 crash:** with DXVK (a d3d9.dll in your game folder), "Install UpsiUI DLLs.bat" now adds `d3d9.textureMemory = 0` to dxvk.conf, the fix Wolfahrt confirmed. Your other lines are kept and the old file is saved as dxvk.conf.pfui-backup. The Octo Installer 1.6.0 does the same.
- 🗺️ **The map icons button stays put:** in 1.2.55 it kept moving up and down; now only other add-ons' buttons push it, never map pins.
- 🏷️ **Nameplates:** "Nothing" in the Health text list, to show no health text at all.

## 📜 New in 1.2.55

- 🩹 **Fixed the UpsiQuest map error:** "pfquest map.lua:2398: attempt to perform arithmetic on field `queue_update`" after zooming the world map (a bug from 1.2.54) is gone, and UpsiQuest can no longer hit it another way.
- 🗺️ **The "Show / hide map icons" button makes room:** it moves down past other add-ons' map buttons (Softspoken's lore button, Atlas...) instead of covering them. Gathering > "Where the button goes" can put it in a corner of its own instead.

## 📜 New in 1.2.54

- 🎯 **Procs in the meters:** a new Procs display (Misc > Procs) counts every proc and says what set it off, like "Engulfing Shadows <- Shadow Bolt". For your own procs it also names the weapon or enchant when its tooltip names the proc ("Holy Strength <- Melee (Arcanite Reaper)").
- 🏷️ **Shorter names on nameplates:** Nameplates > Name has "Longest name" (in letters, 0 = any length) and "Too long": cut with "..." or turn the first words into initials ("I. Riftweaver").
- 😡 **Rage in combat text is right:** Bloodrage showed a "10" for every point of rage; it shows "+1 Rage" now. With the Blizzard numbers look, power gains use the colour you picked for them instead of always blue.
- 🗺️ **Map dots stay the same size when you zoom the world map:** UpsiQuest's dots and your party and raid dots no longer grow and shrink with the zoom.
- ⚡ **Smoother raids:** sorting the raid frames only redraws the frames whose player changed (it redrew all 40 twice), and bars you can't see skip their slide.

## 📜 New in 1.2.53

- 🛡️ **Safer sharing (from Emp's code review):** auction prices shared by others count only when two players agree and never fill your sell price; the "new version" popup needs three players saying a sensible next version; fake threat lines from guild or whispers are ignored; broken boat messages throw no error.
- 🔧 **Fixes:** overall DPS stays right past 10 fights and merged trash counts only fighting time; OctoLazy stack split never swaps items or skips into quivers; bag shortcuts only on real bag clicks; cooldown bars never use a bag item at a vendor; loading a profile makes it current; the Bulwark keeps your width; no false "+800 Mana" after a form change; a rule can no longer freeze the game.
- ⚡ **Lighter:** meters, OctoDoTs, the Bulwark and combat text do less work, and saved data that grew for ever is pruned.
- 🔌 **DLL installer:** each DLL pinned to a tested version and checked by its SHA-256, a list and a question before anything changes, AuctionQueryThrottle optional.
- 🗺️ **World map:** coordinates back with the map zoom, your own position bottom left.

## 📜 New in 1.2.52

- 🎯 **Nameplate distance margin (thanks Javelin):** plates set to 41 yd went at 38.9 while his shots still reached 41. A "Margin" slider (0 - 6 yd) now goes on top of the distance, so plates stay up as far as your spells reach (Nameplates > Target & casts > How far away plates show).

## 📜 New in 1.2.51

- 🪙 **Always sell / Never sell (thanks Лев):** items on Always sell go with the greys at every vendor; Never sell keeps an item even when grey. Ctrl + Alt + right-click a bag item (Shift too = Never sell), `/sell add | never | remove | list | purge`, or Quality of Life > Vendor and loot.

## 📜 New in 1.2.50

- 📜 **Chronicle logger, checked on UpsiUI alone:** UpsiUI's built-in logger needs no other add-on; "Auto-enable in Raids" ticked in its options stays on after a relog (fixed in 1.2.49, now proven by a test that runs UpsiUI's logger by itself).

## 📜 New in 1.2.49

- 💰 **Craft profit (thanks Wolfahrt):** the profession windows show what the reagents cost against what the craft sells for - "Cost / Sells / Profit" under the picked recipe, and the profit (green / red) at the end of every recipe row. Auction house prices first, vendor prices for vendor reagents. Switch: "Craft cost and profit".
- ✈️ **Flight timer names (thanks Javelin):** the bar showed "Flight point 2 ... Flight point 82" - now every flight point's real name.
- 📬 **Mail: Open bags button (thanks Javelin):** pressing B in the mail window typed a "b" into the letter.
- 📜 **Chronicle logger (thanks Javelin):** "Auto-enable in Raids" ticked in its own options no longer switches itself off at the next login (OctoRanks on WhoDidIt 1.31.1).
- 🎯 **Nameplate distance back to the number you set:** the "cross mark at 38" came from a ClassicAPI build (its distance measured centre to centre; brues has put it back). The 1.2.48 "Count it like spell range" option is now off by default.

## 📜 New in 1.2.48

- 📜 **Missing recipes (thanks Javelin):** a "Missing" button in the profession windows lists every recipe you don't know yet - easiest first, with where it comes from (trainer, vendor with zone, drop with chance) from the built-in UpsiQuest database. Hover for details, Shift-click to link. All 1,833 recipes come from the game's own files. Needs a full game restart.
- 🎯 **Nameplate distance like spell range (thanks Javelin):** a plate set to 41 yd now stays up as far as a 41 yd shot reaches (the game measured middle to middle, about 3 yd more). "Count it like spell range" in Nameplates.
- 👜 **Which bag is which (thanks mechanism):** hovering a bag lights its slots in gold and fades the rest - on the bag window's bag bar and the game's bag buttons.
- 🧩 The profession windows' open filter menus are now really solid.

## 📜 New in 1.2.47

- 🌍 **OctoRanks on WhoDidIt 1.31.0: every 5-man board, live, on both realms and both factions.** The hidden channel is split by realm (and on Y'Shaarj by faction); now the maintainer's characters pass on the runs your channel can't hear - the other realm's and the other faction's - as they come in, not only with updates. Withdrawn wrong times go along too. Only taken from the maintainer's characters, so nobody can fake them.

## 📜 New in 1.2.46

- ⏱️ **OctoRanks run timer:** a tidy timer for your 5-man runs - the time live, bosses down, ahead / behind your best (green / red bar), the realm's fastest, every boss's split, and your place on the board when the last boss dies. Switch it on or off and size it in OctoRanks; move it in layout mode.
- 🚪 **You'll know the clock is on:** entering a 5-man at 60 says "the run timer starts at your first pull", and the pull says it started.

## 📜 New in 1.2.45

- 💰 **Auction house, one line per seller's batch (thanks Wolfahrt):** the same item from the same seller at the same stack and price is one line with how many ("9x"); click it to open the rest under it. Buyout still buys one at a time; Shift-pick the line to buy them all. On Browse, Sell and Deals; switch it off in Auctions settings ("One line for the same auctions").

## 📜 New in 1.2.44

- 🏆 **OctoRanks on WhoDidIt 1.30.2:** a character below the server's chat level no longer gets "You are unable to speak yet." - it only listens on the hidden channel (times still come in, your group shares your runs) and sends again once you level up. Fresh raid times, and the raid times file is only re-read when it changed (less memory churn).

## 📜 New in 1.2.43

- 🏆 **OctoRanks built in:** your level-60 5-man runs are timed and ranked by themselves - from the first pull to the last boss - and shared with everyone on the realm, plus every guild's raid times. Gold **OctoRanks** entry at the top of the options (`/ranks`). Works as one with WhoDidIt and the OctoRank add-on: one channel, times copied both ways, nothing lost. Needs a full game restart.
- ⚒️ **Profession windows fixed:** the Enchant / Create button is back, the "have materials" / "skill-up" ticks no longer run into the Engineering filter menus, and the open filter list is solid.

## 📜 New in 1.2.42

- 💬 **NEW STYLE chat, working and looking right:** the lines in Guild, Raid, Whispers and the rest were drawn under the view's own dark background (faint, "nothing shows") - now full brightness; your chat no longer shows through an open conversation, and a conversation opens at its newest line.
- ✨ **The chat bar rebuilt:** no more overlapping text, every channel shows from the first load (no folding needed), icons on Chat / Whispers / History, a coloured orb per channel - each its own colour now (Battleground red, Officer teal) - dividers and a glowing underline. Invite / target / who sit in the conversation, so the bar never jumps.
- 📅 **Look back in time:** a **Days** picker on every page jumps to any day; **Shift + mouse wheel** down = the newest line, up = the oldest. Channel pages use the full width (the people list is only for whispers).
- ⚒️ **New profession windows (trade skills and Enchanting):** the search box and the "have materials" / "skill-up" ticks sit above the list instead of on it (thanks Wolfahrt), categories as gold bars, the picked recipe lit, the profession's picture behind the recipe, the skill bar across the top.
- 🛡️ **The worn look on every character window:** spellbook, talents, quest log and the profession windows too (Quality of Life > Honor > Character window).
- 🖱️ **Click casting:** UpsiUI's built-in SCRM no longer wipes Puppeteer's mouse-over, and a new "Left-click spells also target" option.

## 📜 New in 1.2.41

- 💬 **NEW STYLE chat fix:** clicking G O P R B S now shows only that channel's history (last 30 days) over your chat - it opened underneath the chat's own text. Click the letter again, or General, for your chat back.
- 🧭 **Chat options, calmer:** "Style: Old chat / New style" sits in the strip at the top beside Chat and Panels; the big preview is gone from the chat pages ("Show test lines in my chat" fills your real chat instead), and its switches are a plain Windows card.

## 📜 New in 1.2.40

- 💬 **NEW STYLE chat (optional):** Chat > Windows starts with a clear choice, **OLD CHAT** or **NEW STYLE**. New style puts a bar across the top of your chat: your chat (right-click to pick a window), **Whispers** with a green count, **G O P R B S** for guild / officer / party / raid / battleground / say history (talk there from the box), **History** for old whispers and a small arrow to fold the bar. Whispers open inside the chat instead of a window on top; click Chat to flip back and forth. Old chat stays the default. History's menu now shuts on a second click.
- ✨ **Combo points, rebuilt:** their own tab, Nameplates > Combo points, with a live preview. 16 styles (12 new chrome shapes: diamond, hexagon, star, blood drop, flame, blade, rune, crescent, skull, chevron, heart, shard), a row or an arc, colours by count / class / one colour / each point, all one colour at five, animations when a point comes (pop, flash, bounce, drop), at five (glow, burst, shake) and when spent (fade, shatter), the count as a number, a sound at five, and a **bar on the screen** you can move.
- 🌙 **Frame Fade:** Quality of Life > Frame Fade (off by default). Player and pet frames, action bars, buffs, minimap, chat, panels and meters fade away while nothing is going on and come back for combat, a target, low health or mana, casting, groups and more - hover or hold a key to peek.
- 🧭 **Calmer options:** previews float on the page with no box, Nameplates sits in fewer tabs with plain underlined section tabs, and on the nameplate and unit frame pages the small settings (nudges, gaps, fine sizes) sit behind a "⋮" on their row, with colours on the same line as their switch. Every setting is kept.
- 🎨 **Nameplate colours:** Nameplates > Colours > "Colour the bars by": pick **UpsiUI combat state** and your own colours for attacking you / others / no one, casting and stunned show on the bars, as in the old pfUI (the threat colours used to paint over them).
- 🗺️ **Map fixes:** the ping on you when the map opens sits on your arrow at any zoom (and can be switched off: Quality of Life > Map); UpsiQuest's "Current Zone Only" button works again; mailbox, bank and auction house icons tracked with the old standalone pfQuest show their pictures again instead of plain dots.
- 💰 **Auctions:** the Sell tab's list shows "Of usual" (% of the usual price), and after posting full stacks the leftover goes straight into the stack size.
- **New files and pictures: restart the game, not just /reload.**

## 📜 New in 1.2.39

- 💬 **Chat history, 30 days:** whispers (both ways, per person), guild, officer, party, raid (raid warnings marked) and battleground chat are kept per character for 30 days (say and yell too if you switch them on). Kept small: one short string a line, at most 4 000 lines a channel.
- 📂 **In the whisper window:** **History ▾** at the top of the list opens a menu of everyone you whispered with, newest first, with a filter - pick one for the whole conversation. The **G O P R B S** row at the bottom opens Guild, Officer, Party, Raid, Battleground or Say history, new lines come in live, and the box below talks in that channel. Days are split by "-- Monday 23 November --" lines. A small **arrow** on the dividing line hides the list and brings it back.
- `/chathistory` (or `/chist`) opens guild history; `/chathistory raid`, `party`... the others. Options: Chat > Whispers > Chat history.
- **New file: restart the game, not just /reload.**

## 📜 New in 1.2.38

- ⚔️ **Honor tab rebuilt, battle-worn:** your PvP tab now has the battleground scene behind it, worn and burnt, with a big faction crest and your rank badge. A big **rank progress bar** (0 / 25 / 50 / 75 / 100 with glowing marks, today's gain lit) shows your exact rank %, and under it **about how much honor the next rank still takes**, learnt from your own kills at your rank. **This week** shows your honor against the 20 000 cap with the reset countdown and your session's honor per hour. Kills and honor for today / yesterday / this week / last week, and your **last days** in one tidy table: honor, kills, battlegrounds won-lost and rank % gained (hover a day for where the honor came from).
- 📜 **Honor history built in (HonorSpy merged):** every honor gain, battleground win / loss and step of rank % is kept per character. If you use TurtleHonorSpyEnhanced, its history is copied in once so your past days show straight away. `/honor` opens the tab. Options: Quality of Life > Honor.
- 🛡️ **Character window in the same look:** worn and burnt edges on every tab, your faction's crest glowing behind your character, your name in gold with your rank badge, a soft glow round rare and better gear, and worn panels under the stats. All of it can be switched off (Quality of Life > Honor > Character window).
- **New pictures and files: restart the game, not just /reload.**

## 📜 New in 1.2.37

- ✨ **Minimap glow, even all the way round:** a new **Glow** card on Minimap > Map. Our own glows are drawn from the map's exact shape, so they sit evenly round every shape (the game's glow pictures used to sit further out on one side). 7 styles (Soft, Tight, Wide, Neon line, Halo ring, Double ring, Inner glow), colour from your own pick, class, accent, shifting between two colours or rainbow, animations (Pulse, Breathe, Heartbeat, Flicker, a Running light round the round map) with speed and how far it dims, a combat colour, show only in / out of combat, a flash when the map is pinged, and a Normal blend for a dark drop shadow. Six new looks: Soft glow, Neon accent, Halo breathing, Running light, Rainbow neon, Square soft shadow. **New pictures: restart the game, not just /reload.**
- 🧭 **UpsiQuest load errors are caught:** if part of UpsiQuest fails while the game loads, chat says so at login with the first error in red (also saved for bug reports), and a half-loaded quest tracker is switched off instead of spamming `tracker.lua` errors.

## 📜 New in 1.2.36

- 🛠️ **Installer once per character:** the installer now only shows the first time you log in on a new character. Finish it, skip it or close it and it never comes back by itself - not after updates either. Characters that already went through it are not asked again. Run it any time with /upsiui install.
- 🧭 **Minimap button in the addon bar:** with the addon button bar switched on, the UpsiUI minimap button goes into it like every other add-on's button.

## 📜 New in 1.2.35

- 🧭 **UpsiUI minimap button:** click it to open the options, right-click to move frames, drag it round the map. Switch it off under Quality of Life > Map and tooltips.
- ⚙️ **UpsiUI button stays in the Esc menu:** with the Game Menu skin switched off, the "UpsiUI Config" button used to vanish too. It is now always there.
- 🛠️ **Installer only at login:** closing the installer with its X made it come back after every loading screen. It now only asks again at your next login or reload. Thanks Barbeque_Squirrel for both reports!

## 📜 New in 1.2.34

- 🗺️ **No more quest tracker error spam:** the built-in quest tracker can no longer fill your screen with "tracker.lua:282" errors if UpsiQuest's helper table is missing - it now just uses the game's own quest watch window. If you saw this error, also make sure you are on the latest version. Thanks Mr_Rosh for the report!

## 📜 New in 1.2.33

- 🏹 **Auto Shot in the right colour:** combat text showed Auto Shot (and wand / throw shots) in the yellow of "Your spells", whatever colour you set. They now use "Your melee and Auto Shot", as the setting says. Thanks Javelin!
- 🎨 **Hex codes and a Default button on every colour:** the colour picker now has a box where you can type a colour like #ff8800 (it also shows the code of the colour picked), and a Default button that puts that setting back to its original colour. Right-click any colour square to reset it straight away. Thanks Javelin for the idea!

## 📜 New in 1.2.32

- 🖱️ **Spells drag off your bars again:** if the built-in SuperCleveRoidMacros does not load fully on your PC, it now hands everything back to the game when it switches off - moving spells, /cast and /use work as normal, and UpsiUI's own macro handling takes over. Its chat line now shows the real error, so it can be fixed for good. Thanks DaddyWeeds for the report!
- 🧹 **"Already built in" check knows more add-ons:** at login UpsiUI now also offers to switch off aux, Auctionator, TurtleMail, Postal, CT_MailMod, LazyPig, DPSMate, Details, KLHThreatMeter, MikScrollingBattleText, OneBag, SwingTimer and consume trackers - all built in already. Thanks Wolfahrt!

## 📜 New in 1.2.31

- 📍 **Map ping in the right place:** after using the world map zoom, the ping that marks you when the map opens could show up somewhere else. It now always lands on your arrow, zoomed in or not. Thanks mechanism for the report!

## 📜 New in 1.2.30

- 🌍 **See everyone on the realm running UpsiUI:** every UpsiUI now joins the hidden realm channel at login and says its version there. The About page's "online now" counts everyone in that channel - the whole realm, older versions (1.2.16 on) included - and hovering it shows who and which version (older ones in red).
- 🔔 **Update popup from anywhere on the realm:** a newer version heard on the channel opens the update window, not only one heard in your guild or group. When someone older logs in, one player with a newer version answers them, so they find out at once - the channel stays quiet otherwise and never shows in chat. Switch it off with Minigames > "Share on the realm channel".

## 📜 New in 1.2.29

- 💬 **Left chat no longer goes blank** when you shut the right window with the arrow at the bottom right: Loot & Spam moves into the left chat as a tab and General stays on screen (both windows got hidden before). If the left chat's picked window is ever hidden by something else, it comes back within a second.

## 📜 New in 1.2.28

- 💧 **OctoRinse, five new looks:** **Timer bars** (each row drains as its debuff runs out, seconds on the icon), **Health bars** (rows filled with the player's health in their class colour - save the one who is dying), **Spotlight** (the next cure large on top, the rest slim), **Calm** (soft colours, no pulse or sound, rows stay put) and **Tiles** (big icons in rows, set the Columns).
- 🧘 **OctoRinse, less stress:** new card **Order and calm** - sort by lowest health or shortest time left, **Rows stay put** (nothing jumps under your mouse), **Out of range at the bottom**, and seconds left on the icons in any look.
- ⚡ **OctoRinse and the DoT tracker read less:** a player's (or mob's) debuffs are only read again when the game says they changed (ClassicAPI GUID events for the DoT tracker), with a safety read every 1-2 s. OctoRinse no longer reads all 40 raiders four times a second, and its loop runs 30 times a second instead of every frame. In encounters it reads the bosses from the new `boss1`-`boss5` units.
- ⚡ **Action bars:** with ClassicAPI only the buttons whose usable state changed are redone (it was every button on every mana tick), cooldowns are only redrawn for buttons whose cooldown changed (it was every button on every global cooldown), and Shift / Ctrl / Alt page switching waits for a key change instead of looking every frame.
- ⚡ **Raid frames:** the aggro glow / square is one shared pass a second (it walked ~190 unit names for each frame, ~7,600 checks a second in a raid), heal prediction 10 times a second like the bars, and the raid sorter sleeps outside a raid.
- ⚡ **Timers everywhere:** buff timers and cooldown numbers only rebuild their text when the shown time changes; the player frame's aura swipes only restart when the aura changes.
- ⚡ **The game's own world frame script** no longer looks over its popups every frame while the interface is showing (Settings → Performance → Lighter world frame script). Minimap art only spins its loop while something spins.

## 📜 New in 1.2.27

- ⚡ **No more 1 FPS in raids with lots of add-ons:** when your add-ons together hold more memory than the ceiling (Settings → Performance), the out-of-memory guard ran a full clean-up every second - the game froze again and again. Now the ceiling follows what is really in use, a forced clean-up runs at most once every 30 seconds, and you get one chat line saying how much memory your add-ons hold.

## 📜 New in 1.2.26

- 🎯 **Threat % on your target frame:** Meters → Threat → Label → Where → **On my target frame** puts just your threat % on top of your target frame (UpsiUI's, or the game's own), moving and sizing with it - no meter window needed. X / Y nudge it.

## 📜 New in 1.2.25

- ⚡ **Smoother raids, round three - threat:** the "DoTs on the way" countdown read every debuff on the boss about 25 times a second; now 4 times, with your DoTs' time left still exact. Your threat judgement (cap, colours, aggro countdown) is worked out once a tenth of a second and shared by the label, the popups and the window, and everyone's countdowns only when new numbers arrive.
- ⚡ **Raid and party frames:** bars and texts redraw at most 10 times a second (up to 40 frames all changing in a raid fight); your own and your target's stay at 20.

## 📜 New in 1.2.24

- ⚡ **Smoother raids, round two - unit frames:** on a raid boss the target frame redrew on every aura and health change, many times a second. Every unit frame (target, raid, party...) now redraws its auras at most 10 times a second and its bars and texts at most 20 - still quicker than the eye, with no change ever lost.
- ⚡ **Debuff timers read only what changed:** the target's debuffs are only read in full for the slots whose icon changed (usually none on a boss), with a full look on a new target and every 2 seconds.
- ⚡ **Threat window:** redraws at most every 0.15 s - the server's numbers come about 5 times a second anyway.

## 📜 New in 1.2.23

- ⚡ **Smoother raids - threat:** in a raid the server's threat answers reach everyone, dozens a second, and each one was read and drawn. Now the first is shown at once, a burst is read as one, and the threat window redraws at most 10 times a second. Far less work and far less memory churn, with the same quick numbers.
- ⚡ **Lighter debuff tracking:** DoT tick lines get a quick check before the full match, your target's debuffs are read at most 5 times a second (at once on a new target), and your own spell lines are only checked while a cast is pending.
- ⚡ **OctoRinse in raids:** debuff changes rescan at most 10 times a second in a raid (20 in a group) - cures still show almost instantly.

## 📜 New in 1.2.22

- 📏 **Meters stay the size you drag them to:** the threat window and every meter window keep whatever size you give them with the grip - through fights and reloads. They no longer shrink back to the lines they show (a single line when there is no fight).
- 🔁 **Tiny windows come back:** a window that was saved shrunk to a line or two comes back once at the normal size, ready to drag. "Fit the lines" is still in Meters > Data for anyone who likes it, now off by default.

## 📜 New in 1.2.21

- 📐 **Meters resize where they are:** resizing the threat window or any meter window no longer throws it to the top-left corner of the screen. It stays put and grows or shrinks from its top-left corner, and is saved right there.

## 📜 New in 1.2.20

- ⚖️ **Fair leaderboards - the same for everyone:** the settings that changed scores are gone. Normal, Heroic and Mythic always use every category, every aim round is 30 seconds and every target is the same size, so a score on the board means the same thing for every player.
- 📝 **Practice is just practice:** no clock and every category. Your best streak still shows there, but it is no longer a board, since with no clock it is not a contest. Scores now has 9 boards: Normal, Heroic, Mythic and the six aim modes.
- 🎪 **Flight launcher:** the quiz card shows your best score on your hardest difficulty (for example "MYTHIC BEST 52000").

## 📜 New in 1.2.19

- 📡 **Top scores reach everyone on their own:** a new best goes out to every player on the realm with UpsiUI a few seconds after you set it - quiz runs, aim modes and the practice streak, with your realm tag.
- 🔑 **Log in to full boards:** when you log in, one player who is online sends you the top 3 of every board, so your Scores are filled straight away. Everyone else hears it too, so all boards stay in step, and only one player answers so the channel stays quiet.
- 🔄 **Live boards:** an open Scores tab or quiz lobby updates the moment a score comes in. It all runs over the hidden OctoArcade channel; switch it off in Minigames > Scores.

## 📜 New in 1.2.18

- 🧠 **Quiz: Normal, Heroic and Mythic:** timed runs of 10, 25 and 40 questions (20, 15 and 10 seconds each). Faster answers score more - up to 1000 points in the first second, down to 250 at the buzzer, x1.5 on Heroic, x2 on Mythic, and up to +50% for a streak. Quiz-show look: countdown, live clock, A-D answers, a dot for every question, and a results card with a grade and the leaderboard. The old endless quiz is still there as Practice.
- 🏆 **New leaderboards:** every board in one clean list - the three quiz runs, the six aim modes and the practice streak - with gold, silver and bronze for the top three and your own place always shown.
- 🌍 **Realm tags:** every score shows the player's realm - **NZ** N'zoth, **YS** Y'Shaarj, **CT** C'thun. Players on older versions can't read the new scores until they update.
- ✨ **Flight launcher:** the sweep of light stays inside the sign, with a softer glow that lights up the title as it passes.

## 📜 New in 1.2.17

- 🎪 **New flight launcher:** an arcade marquee - a lit OCTO ARCADE sign with Darkmoon tickets, chasing bulbs and a sweep of light, a blinking INSERT COIN line, and three game cards (Quiz, Aim Trainer, High Scores) with glowing icons and live info: question count or your best streak, your top aim score, how many scores are on the board. It slides in, can be dragged anywhere, and remembers where you put it.
- 🪶 **Flight bar:** the feather at the end of the bar no longer sits in a black square - it glows on the bar by itself.

## 📜 New in 1.2.16

- 🕹️ **Aim trainer, arcade style:** modes on their own row (pick any mode at any time - a running round just stops), big stat panels, a timer bar that runs down, a scanline screen with glowing corners, **3-2-1-GO!**, hit bursts, combo callouts (ON FIRE! x20, GODLIKE x50, BULLSEYE!, INTERRUPTED!), and a results card with a grade from S to D and a flashing NEW HIGH SCORE!
- 🌐 **Scores across the realm:** UpsiUI joins a hidden OctoArcade channel and says one short line with your bests once per login; everyone on the realm with UpsiUI reads it into their Scores. You never see the channel in chat. Switch it off in Minigames → Scores.

## 📜 New in 1.2.15

- 🎮 **OctoArcade - minigames for flights:** a small launcher pops up when a flight starts (or the game you pick opens by itself), and closes when you land. Also `/arcade`, `/quiz`, `/aim`, key bindings, and **Quality of Life → Minigames**. Switch it off there or in the QoL Helpers list. New files: restart the game fully once.
- 📚 **Classic quiz:** 660 questions of our own on lore, characters, places, dungeons, raids, classes, professions, items, PvP and the world - 10 categories you can switch on or off, a short "did you know" after many answers, streaks, and an optional timer.
- 🎯 **Aim trainer, six modes:** Gridshot, Hexakill, Reflex, Precision (centre hits score more), Tracking (keep the mouse on a moving target) and **Kick!** (click the casters before their cast bar fills). Targets wear the other faction's faces, creatures, class pictures, raid marks or spell icons; results show accuracy, reaction time and best combo.
- 🏆 **Scores shared between players:** bests go to your guild, group and battleground, and boards fill from the players they have met too.

## 📜 New in 1.2.14

- 🔎 **The Group Finder in UpsiUI's look:** OctoWoW's own group finder (Group Browser and Dungeon Finder), its role check, the "your group is ready" pop-up and the ready check window with the role circles now use UpsiUI's dark panels, buttons, tabs and bars instead of the game's wooden frames. The dungeon and role pictures stay. A new file, so restart the game fully (not just /reload).

## 📜 New in 1.2.13

- 🧩 **Pick your parts when you install:** the installer has a new "Which parts do you want?" step. Click tiles to turn Meters, Combat Text, OctoDoTs, OctoRinse, the Auction House and 17 more on or off, or use All on / All off. Already installed? Run `/upsiui install` to see it.
- ✉️ **A tidier Send tab:** the money controls have their own panel, so nothing overlaps. A line under the amount says what will happen ("They pay 5g for each of the 3 mails"), and Clear and a bigger Send button sit in their own column.

## 📜 New in 1.2.12

- 📣 **Breakdown reports work from every tab:** reporting the Summary or Deaths tab (a death log, for example) no longer gives a Lua error.
- 📋 **The Report menu is on top:** it opens over the breakdown window instead of behind it.

## 📜 New in 1.2.11

- 📌 **Meter windows stay where you put them:** windows placed side by side (Damage Done and Threat, for example) no longer drift apart after a reload or when a window grows or shrinks to fit its lines. Each window is now saved by its top-left corner however you moved it: dragging, snapping, layout mode or resizing. Windows snapped before this come back where you dropped them.

## 📜 New in 1.2.10

- ⏸️ **OctoProcs is taken out for now:** it no longer loads and its section is gone from the options, until it is ready. Your settings for it are kept, so it comes back as you left it.

## 📜 New in 1.2.9

- ⏳ **Auction lengths are this server's:** the Sell tab and the Auctions options show 6 h / 24 h / 72 h, as OctoWoW's own auction window does (they said 2 / 8 / 24, but your auctions always lasted the right time). The longest "time left" now reads "over 8 h".
- 💰 **Exact deposit:** the deposit shown when you post is now the same sum the game's own auction window uses, per stack.
- 📖 **`/db` opens the database window again:** search items, mobs, objects and quests. `/db help` lists the commands.

## 📜 New in 1.2.8

- 🔍 **World map zoom fixed:** the spot under your cursor now stays put as you zoom in and out with the mouse wheel. Before, the map slid away from where you pointed.

## 📜 New in 1.2.7

- 🔍 **Zoom into the world map (Magnify built in):** the mouse wheel zooms in where your cursor is (up to 4x), drag moves the view, and a new zone starts whole again. Quest pins, your arrow and your party zoom along. Steps aside if you run Magnify, Cartographer or MetaMap. Shift + wheel (opacity) and Ctrl + wheel (size) still work.
- 🐉 **World buff timers:** when a head is handed in (Onyxia, Nefarian, Rend, Hakkar), a bar counts down to the buff landing, with its name, where it lands and the seconds left, plus a popup and a sound. Shared with your guild and group so you see it anywhere. `/wb` lists the last drops. A new file: restart the game fully once.

## 📜 New in 1.2.6

- 🧩 **Built-in SuperCleveRoidMacros and UpsiQuest step aside properly:** with your own separate SuperCleveRoidMacros or pfQuest switched on, UpsiUI's built-in copy now reliably stays out of the way, so the two never run together (that broke loading for some). If both ever load anyway, the separate one is switched off and chat asks for a /reload.
- 💬 **A folded whisper window stays folded:** it no longer pops open by itself when a fight ends. Only a window that folded itself for the fight opens again.

## 📜 New in 1.2.5

- 🧩 **No more "IndexActionSlot" error flood:** if the built-in SuperCleveRoidMacros does not load fully on your PC, it now switches itself off instead of erroring on every action bar change, and says once in chat what went wrong. Please send that line to the UpsiUI Discord so it can be fixed for good.

## 📜 New in 1.2.4

- ⏱️ **st_timer for your macros:** the swing timer fills `st_timer` and `st_timerOff` (seconds left on each hand's swing) like SP_SwingTimer / ST_Swingtimer, so Slam macros work without them.
- 🛡️ **Resistances as numbers:** enemy tooltips show "Fire 75 (20%)" - the resistance and the share of your spells it takes. QoL > Tooltips > "Resists shown as" picks numbers only or % only.
- 💰 **Line up with the market, like Aux:** on the Sell tab, click an auction under "On the auction house now" and your price goes just under it (the same as your own). A picked item now starts under the cheapest price on the auction house; Auctions > "A picked item's price" keeps your last price instead.

## 📜 New in 1.2.3

- ⚔️ **Kill Command and other procs in combat text:** the moment a reactive spell can be cast it pops over you like a crit, with the flash - Kill Command, Arcane Surge, Surprise Attack, Baited Shot, Lacerate and Hammer of Wrath now, as well as Overpower, Revenge, Riposte, Counterattack and Mongoose Bite. No bar needed with ClassicAPI or nampower. Gold for new setups; set your own in Combat Text > Messages and sounds > "Reactive skills and procs".

## 📜 New in 1.2.2

- 🎯 **No more target frame error:** "TargetFrame.lua:291: attempt to index global 'Turtle_ChallengesCache'" over and over on every target change is gone. The game's challenge lookup now always finds its table, even when the game's own saved data for it is missing.

## 📜 New in 1.2.1

- ✨ **OctoProcs looks:** our own art - wings, a crown, a light beam, a ring and a glow - tinted in each proc's colour, with a burst as a proc starts. Pick a look for all or for each proc, plus its place and colour. ProcDoc's options are all there (least / most opacity and size, pulse speed, top and side offsets, mute, timers) and more: art size, countdown size, only in a fight, edge glow width. The hard light columns and solid screen bands are gone.
- 🛡️ **Tanks are never told to hold off:** Meters > Threat > Label & warnings starts with "I am a tank" (Auto / Always / Never). Auto counts holding aggro, Defensive Stance, Bear Form, Righteous Fury, Rockbiter or a tank mark, and stance dancing in a fight no longer wakes the warnings.
- 🎯 **Threat label clears the auras:** on a nameplate it sits above the aura row instead of on it.
- ⚔️ **Overpower / Revenge alerts back:** combat text switches on the nampower events they need itself.
- 🗺️ **Minimap pins stay inside a round map,** with the built-in or a separate pfQuest.
- 🗺️ **World map menus:** no more overlap with ModernMapMarkers, and the menus stay on screen when Magnify zooms in.
- 🎬 **Demo mode:** Wipe, Enrage, Healers out of mana and the other lasting events light up while on and turn off with a second click; no more "interval is empty" error.

## 📜 New in 1.2.0

- 💧 **OctoRinse sees your talents:** with ClassicAPI the range check is the same one your action bar uses, so talents that lengthen your cures' range count. Without it, each cure's range comes from its spell, or you set it yourself.
- 🎨 **OctoRinse looks:** UpsiUI, Bars (rows filled with the debuff school's colour), Bright (strong colour, a border and bigger words), Compact and Icons. Plus a school-colour border, an out-of-range fade setting and a pulsing top row.
- ✨ **OctoProcs:** big pulsing alerts round your character the moment a proc is up, with the spell icon, a glow, a countdown and stacks, an optional screen-edge glow and a sound. Under CoolDownManager, `/procs`.
- ⚙️ **Every nampower setting:** Settings > nampower has all of nampower's own options (spell queue, channels, safety, chat bubbles and more), each with its default and a reset.

## 📜 New in 1.1.99

- 🧩 **SuperCleveRoidMacros built in:** the newest SuperCleveRoidMacros now comes inside UpsiUI, nothing else to install. It needs ClassicAPI 1.15.8 or newer (the Octo Installer puts it in). Your SCRM settings carry over.
- 🔁 **Takes over your separate copy:** if you had SuperCleveRoidMacros installed, UpsiUI switches it off for your next login and says so in chat. Tick it again in the add-on list to keep yours - UpsiUI leaves it alone after that.
- 🎯 **Conditional macros show right on the bars:** UpsiUI's action bars now leave macros to SuperCleveRoidMacros, so a button shows the spell, icon and cooldown it will really cast instead of the macro's first spell.

## 📜 New in 1.1.98

- 🖥️ **Your monitor's Hz:** pick your refresh rate (only the ones your screen offers), vsync and triple buffering in Settings > Performance. Many games stay at 60 Hz on a faster screen until this is set. Apply restarts the graphics for a second and puts everything back by itself in 15 s unless you keep it.
- 🎯 **Frame cap:** 1.12 has no frame cap of its own, so the page copies the DXVK line for you: a Steam / Lutris launch option, or one line for `dxvk.conf`. G-Sync / FreeSync screens get a cap 3 under the Hz.
- 🐧 **Playing on Linux:** one switch for Wine / Proton / Lutris players: no forced wait for the graphics card (more frames), a smooth hardware mouse pointer, lighter effects in dungeons too and the memory ceiling on. Your own settings come back when you switch it off. It also shows which DLLs really loaded.
- 👥 **Fewer far-away players (PerfBoost):** with the PerfBoost DLL, set how far players, pets and trash are drawn, in and out of combat. Three ready looks, and PvP-flagged or raid-marked players can always stay drawn. The biggest FPS gain in raids and cities.

## 📜 New in 1.1.97

- 🛡️ **Raid chat window:** opens by itself when you join a raid and shows only what matters in a fight: raid chat and raid warnings, with the leader's and assists' calls standing out and the "+" answers gathered under each call as one line of names.
- 🎯 **Taunts and overaggro:** who taunted what (SuperWoW), resisted / missed / dodged / parried taunts in red, and a red OVERAGGRO line when a boss turns to someone who isn't tanking it.
- 💧 **Healer mana after a fight:** every healer's mana, lowest first, with the raid average.
- 💰 **Loot:** the master looter's links tagged [ML] and epic loot the raid receives. Links and names click as in any chat, and a box at the bottom talks to the raid.
- 🔇 **Quiet chat in raids:** no General / Trade / LFG / World in your other chat windows while you raid, back the moment you leave or click Q. Chat & Panels > Raid chat, `/raidchat test` to try it.

## 📜 New in 1.1.96

- 🎬 **The demo uses your whole action bar:** every spell, item and macro on your bars gets used in turn with its own cooldown sweep, every slot shows the global cooldown, and your trinkets go on cooldown too.
- ✨ **Resses like a real raid:** after a wipe nobody stands up at once. Ressers get up first, each res has its cast bar and the res icon shows on the one being ressed, and the next pull waits until everyone is up.
- 🎯 **The boss turns for real:** after an overthreat (yours or a raider's), target of target shows whoever has aggro, and the boss hits them until the tank taunts it back.
- 📈 **A live threat meter all demo long:** a threat cycle runs on its own (a DoT player's countdown, your overthreat, a melee pull), and the meter keeps the last fight between pulls.
- 📏 **Meter windows never stay stuck small:** a window saved while fitted to its lines grows back to show everyone.

## 📜 New in 1.1.95

- 🌊 **Smooth bars in every meter:** with ClassicAPI the bars glide to their new size in the game client itself. It's smoother and costs the add-on nothing. A bar that changes player jumps at once.
- 📊 **Neat columns everywhere:** per second, total and % in columns of their own that line up down every window, with small headings. A narrow window drops columns before it squashes names.
- 📏 **Windows fit their lines:** no empty space under the last bar.
- 🎯 **Clearer threat window:** the DoTs line names whose DoTs pull next ("DoTs Gul'dan in 7 s"), the title shows your own %, "You hold aggro" while you tank, calm top lines with their own colour options, and a preview that always matches your meter.

## 📜 New in 1.1.94

- 🎯 **Threat is back inside Meters:** a big "Damage, healing & more | Threat" switch at the top of every Meters page, and a working preview of your threat window.
- 📏 **% of the pull point:** each player's % is of where THEY pull aggro (110% of the tank in melee, 130% at range). The one the boss is on is first, on "Aggro". Nobody else ever reaches 100% until the boss turns to them.
- 🔮 **Everyone's DoT countdown:** every player's line shows their own seconds before they pull, and a "Next" line names who pulls next, so a raid leader sees it too. Your own "DoTs +22.5k" line shows what your DoTs still add.
- 🎨 **Clear and readable:** info lines in their own colours (DoTs purple, next amber), words that shrink to fit, and the target's full name, never cut.
- 💬 **Whispers:** a green +N on the bar for new messages, and unfolding goes to the oldest new one first.
- 🔌 **Power dots everywhere:** every section with an on/off dot keeps it while its module is off, so you can always switch it back on.

## 📜 New in 1.1.93

- 🎯 **OctoThreat, its own section:** your threat window with a live preview, locked to threat so its menu can't switch it away, plus every threat setting on two pages (Threat window / Label & warnings).
- ⏱️ **"DoTs pull in 4 s" in the threat window:** the pull line turns red with the countdown, and your line shows the threat still on its way as a lighter part.
- 📉 **Steadier raid threat:** between the server's answers nobody jumps above the tank on a guess. Only the server's own numbers can put someone past the tank.
- 🎬 **Demo events:** an Events menu on the demo bar and buttons on the Demo mode page: Overthreat, DoTs pull aggro, Tank dies, Raid-wide damage, Big cast, Debuffs to cure, Enrage, Healers out of mana, Someone dies, Battle res, Res everyone, Wipe, Kill the boss.
- 💬 **Whispers in one window:** a tab per person instead of a window each.

## 📜 New in 1.1.92

- 🎬 **Demo mode never gets stuck:** if a demo can't start, everything is put back at once and chat says why. Stop always finishes, so you can start again without a reload. Before, a demo that failed to start could leave Stop doing nothing until you reloaded.

## 📜 New in 1.1.91

- 🔮 **Threat on the way, for warlocks and every DoT class:** the threat label shows where your DoTs and the spell you are casting will take you ("72% > 88%"), like incoming heals on a health bar.
- ⏱️ **"DoTs pull in 4 s":** a countdown before you pull aggro. "DoTs pull" means the DoTs already ticking will do it even if you stop now, so move to the tank. "Aggro in" means your current pace gets you there.
- 📢 **A popup before you pull:** "DOTS PULL AGGRO IN 3 s" with the threat sound, and the threat window's pull line shows the countdown too. Settings on Meters > Threat > What is on the way.

## 📜 New in 1.1.90

- ✉️ **Right-click to attach works with other add-ons:** with the mailbox open, right-clicking an item in your bags adds it to the Send list and opens the Send tab, even when another add-on (like _LazyPig) changes what a bag click does.
- 🏦 **Read every auction is lighter:** a full read only notes prices, no longer redraws the list after every page and takes a short pause between pages, so the game stays smooth on a busy auction house.
- 🔢 **Nameplate spell icons can be turned off:** text on nameplates has its own Spell icon setting (Combat Text > Nameplates > Look). The scroll areas' setting never reached it.
- 🗺️ **Quest pins stay inside a round minimap:** UpsiQuest's pins follow the map's shape (round, diamond, octagon...) instead of spilling over the edge.

## 📜 New in 1.1.89

- 🎬 **Demos play your own class:** every demo but AFK casts your class's real spells, DoTs, cooldowns and procs, so your action bars, OctoDoTs, cooldown bars, combat text and meters show what you would really see. The Demo Mode page lists the spells it uses.
- 👥 **Party frames always join in:** if your settings hide the party frames (hidden in raids, raid frames for groups, placed off screen), the demo shows them anyway and says once in chat why they were hidden.
- 🔁 **Every module plays its own test:** cooldown bars, OctoTotems, consumables and the rest cycle through their samples while a demo runs, and the AFK demo has its own AFK screen.
- 🛠️ **Crash fix:** a disconnect while a demo was running could crash the game (#132). The demo now cleans up when you leave the world, before the game frees its unit data.

## 📜 New in 1.1.88

- 🎬 **Every demo is in:** Demo Mode now has its own highlighted row in the sidebar (under More, above Add-ons) and tiles on the Quality of Life page. Six demos, each looping until you press Stop:
  - **Raid (40)** - now with the threat meter running and the boss's real health number on your target frame.
  - **Dungeon (5)** - a party of five, marked packs (one sheeped, casters kicked), then an end boss.
  - **Target dummy** - one dummy stepping through Normal, Elite, Rare, Rare elite and World boss, so you see every crest and dragon.
  - **PvP** - enemy players of the other faction on your target with their class spells, killing blows, honour and flag carrier lines.
  - **AFK** - your AFK screen with chat coming in. It never marks you AFK; click or press a key to end it.
  - **Showcase** - the raid demo with a caption walking you through what UpsiUI does, each part playing its own test.
- 🛡️ Nothing a demo does reaches anyone: no raid messages or threat requests are sent while you are not really in a group.

## 📜 New in 1.1.87

- 🎬 **Demo mode (raid):** Quality of Life > Demo mode, or `/demo`. A pretend 40-player raid on your own frames with all your settings: raid and party frames, a boss on your target frame with its crest, cast bar and abilities, debuffs to cure, raid warnings, meters and combat text. It loops trash, boss, kill or wipe and rest until you stop it. The bar at the top has Pause, speed (0.5x-4x), Next, Edit and Stop. Nothing real happens and Stop puts everything back; a real fight stops it. Needs a full client restart (new files). Dungeon, target dummy, PvP, AFK and showcase demos come next.

## 📜 New in 1.1.86

- 🗂️ **Unit Frames options sorted like ElvUI / EllesmereUI:** the tabs are now the parts of the frame, in order - Frame, Health, Power, Text, Portrait, Buffs & debuffs, Icons & art, Raid layout - and everything every frame shares sits on one gold **All frames** tab at the end. Names are written in full.
- 🔗 **Change together:** tick Player, Target, Focus (or any frame) under the tabs and every change you make goes to them too. Not their position; it stops when you log out.
- 🐉 **Every dragon and crest as pictures:** Icons & art > Elite, rare and boss art shows every badge as a tile - off, the word, four dragons (Elite Overlay plus three of the game's own) and every crest. Each frame can have its own.

## 📜 New in 1.1.85

- 👻 **Faded parts in the unit frame preview:** the elite badge, raid mark, leader, loot and PvP icons now show faded on the Unit Frames preview while they are switched off. Click one to go straight to the setting that turns it on - the faded crest takes you to the Elite Overlay dragons.

## 📜 New in 1.1.84

- 🐉 **Elite Overlay dragons:** Shagu's pfUI-eliteoverlay is built in. Pick "Dragons (Elite Overlay)" under Unit Frames > Frames > Class and status: gold dragons wrap elites and rare elites, red ones world bosses, grey ones rares, on the side "Badge at" picks. Needs a full client restart for the new pictures.

## 📜 New in 1.1.83

- 💚 **No more game heal numbers over heads:** SuperWoW's own heal numbers could come back on after a client start and float over every player you healed. While UpsiUI's combat text is on they are now kept off at every login (unless you switched them on yourself on the Combat Text page).
- 📊 **Meter windows move on their own:** windows snapped side by side no longer drag each other along. "Snapped windows move together" is off by default (Meters > Data) - snapping into line on drop stays.

## 📜 New in 1.1.82

- 🗺️ **Right names on the map:** hovering a party or raid member's dot on the world map could show a player from a group you were in before - the name was read once and kept. It is now read fresh on every hover.

## 📜 New in 1.1.81

- 📌 **Moved frames stay put:** a game window you picked with Move anything (the quest log, for example) went back to the game's own place whenever the game laid its windows out. Its saved place now goes back on after that, as it opens, and once more a moment later.

## 📜 New in 1.1.80

- 💬 **Whisper windows really open now:** a new window was never given a place on the screen (the game counts a new window as already shown), so nothing appeared - `/whispers test` included. Each window now starts hidden, gets its place, then shows.

## 📜 New in 1.1.79

- 💬 **Whisper windows fixed:** the window per person broke for anyone you had whispered before - its saved conversation went in before the window had a font, which the game refuses. Each window now gets its font the moment it is made.

## 📜 New in 1.1.78

- 🛡️ **ItemRack button shows what you wear:** the set button and the minimap button show a set's picture only while that set is worn exactly. Swap a piece by hand (or wear no set) and they show your worn gear instead, updated every time your gear changes.

## 📜 New in 1.1.77

- 🧬 **Old ClassicAPI? You'll be told.** OctoLauncher installs an older ClassicAPI (v1.15) with no damage meter. If that's yours, you get one chat line per character on how to get the newest: close the game, run **Install UpsiUI DLLs.bat** in your pfUI folder (or the Octo Installer), then start from OctoLauncher - it keeps your new ClassicAPI and doesn't swap it back.

## 📜 New in 1.1.76

- 📊 **Pick your meter:** the top of `/upsiui` → Meters now has **UpsiUI / ClassicAPI / Blizzard**. "ClassicAPI" (with ClassicAPI 1.22 or newer) puts our windows away and shows ClassicAPI's own damage meter - and the Windows page becomes its page: style, numbers, when it shows, bar height, gap, text size, class colours, pictures, opacity, with a live preview, plus unlock, new window and reset.
- 🖱️ **New hover panel on meter bars:** each spell with its picture and a bar in the player's class colour, then total, per second and share - no other add-ons' tooltip lines mixed in.
- 🛟 **ClassicAPI's numbers in our windows are now opt-in** (Meters → Data), after a crash on one PC when ClassicAPI's meter window loaded. You get one chat line about the new choice the first time you log in with ClassicAPI 1.22. New file: restart the game fully once.

## 📜 New in 1.1.75

- 🪨 **Totem order:** OctoTotems > Bars > Layout has an **Element order** choice, so the bars can go Air, Water, Fire, Earth (or any order you like).
- 🛡️ **Earthen Bulwark bar fixed:** it said 0% with a full bulwark. It now reads the integrity from the aura's stack count and from your debuffs too. `/bulwark debug` prints what the game reports, if it still looks wrong.

## 📜 New in 1.1.74

- 🪨 **OctoTotems error fixed:** the shield / weapon imbue reminder button had no font for its timer, so "octototems.lua:952: Font not set" repeated over and over. Every totem button now gets its font when it is made.
- ⬇️ **Website download fixed:** the Download ZIP button works again (the newest releases had the zip under another name).

## 📜 New in 1.1.73

- 📦 **Leftovers go up fast:** after you post full stacks, the Sell tab reads your bags again and puts what's left into the stack size (36 Bronze Bars, one stack of 20 posted, and it's ready to post the 16 left), like aux does. If smaller stacks still fit, it just lowers the number of stacks. The "in your bags" count now stays right after a post too.

## 📜 New in 1.1.72

- 💰 **Sell tab, quicker:** a **1 by 1** button lists every item on its own (stack size 1, as many as you have). **Full stacks** uses the biggest stack the item makes. **Sliders** under Stack size and Number of stacks let you drag or wheel the numbers, and the stacks slider only goes as far as your bags allow.
- ⚡ **Spam Buyout:** keep clicking Buyout and it buys the picked auction and moves to the next one down. A click while the last buy is still going through now waits its turn instead of being refused, and the pick never jumps back to the one being bought.

## 📜 New in 1.1.71

- 📥 **Profile import no longer goes dead.** The Import button stays clickable, and a line above it says why a string can't go in yet. If the string is cut short (Discord splits long messages), it tells you to copy all of it or send it as a file. A string pasted with Discord's ``` code block around it now imports too.
- 🧩 **Profile strings read and write better.** A setting with a line break in it used to break the whole string, and now it comes through. One odd line is left out instead of refusing everything. Lists (totem sets, consumables lists, roll rules) keep their order when you share them.

## 📜 New in 1.1.70

- 🔥 **OctoTotems set editor:** the preview on the Bars and Sets pages is now a fixed grid, one row per element with every totem as an icon. Click one to put it in the set, click it again to take it out, and right-click to hide it on your bars. Nothing grows or shrinks when you hover. The chips on top pick which set you edit (green = the one your key throws). **Reset set** empties it so you can pick a new one, and New set, Make active and Throw it sit right under it.
- ✂️ **The line under each page's big title no longer runs under the Find box.** It stops before it, a too-long line is cut with "..." (hover it for the whole text), and the longest lines (OctoTotems, OctoDoTs, Auctions) were made shorter so they show whole.

## 📜 New in 1.1.69

- 🔥 **OctoTotems, our own Call of Elements:** a new section for shamans. Four totem bars (fire, earth, water, air) side by side or each on its own, opening on hover, always or never, in any direction, with your own order and hidden totems. Each button shows its timer, a timer line, the cooldown in red once the totem is gone, a glow for the one that is down, red when you've walked out of its range, and a gold dot for the set's totems. Durations come from this server's own spell data (the 90 s Windfury Totem too).
- 🎯 **Totem sets:** one key throws the next totem that isn't down (or is out of range, or about to run out). With **nampower** the whole set is queued on one press. Enemy players switch to their class's set, and a set named after a boss is picked when you target it. Ctrl-click a totem to put it in the set; right-click a bar for sets, throw, recall and options.
- 🔔 **Alerts and reminders:** 10 / 5 seconds left, run out, destroyed, out of range, and "all out of range - recall?" with a glowing Totemic Recall button. Shield and weapon imbue reminders come with a button that puts them back on. The totem advisor lights Poison Cleansing, Disease Cleansing or Tremor when your group needs it.
- 💧 **Smart heals:** battle heal and best heal keys heal the most hurt member of your group with the smallest rank that covers it. With SuperWoW it does this without changing your target.
- 🪨 **Earthen Bulwark is now part of OctoTotems** and sticks under the totem bars at the same width (switch that off to place it anywhere).
- Uses **ClassicAPI** (real totem slots, early deaths, time left, usable/mana), **nampower** (whole set in one press) and **SuperWoW / UnitXP** (range from where each totem was dropped), each with a plain fallback. `/totems` (and `/coe` while Call of Elements isn't loaded). New files: restart the game fully once.

## 📜 New in 1.1.68

- 🪨 **Earthen Bulwark bar for tank shamans:** with Elemental Weapons and Rockbiter, a small movable bar shows how full your earthen bulwark is (the server's own integrity %) and about how much it holds (up to 20% of your max health). It turns bright with an 8 s timer line while it is absorbing, and says x3 while you wear a shield. Unit Frames > Earthen Bulwark or `/bulwark`. New file: restart the game fully once.

## 📜 New in 1.1.67

- 🩸 **OctoDoTs: pick what shows:** at the top of the Target bar page, Show = Both, Bars only (no target bar) or Target bar only (the Cursive-style bars stay away and cost nothing; they still show in layout mode so you can move them).

## 📜 New in 1.1.66

- 📊 **Meters use ClassicAPI's new damage meter:** with ClassicAPI 1.22 or newer, the current fight and Overall take damage, DPS, healing, HPS, interrupts, dispels, damage taken, deaths and enemy damage taken straight from the DLL - less work for the game in big raids. Earlier fights, the breakdown, uptime, threat and every other display stay ours. ClassicAPI's own meter window stays hidden unless you want it (Meters > Data). New file: restart the game fully once.
- 🔎 **`/upsimetercheck`** (or the button on Meters > Data) prints our totals next to ClassicAPI's for the current fight (`/upsimetercheck overall` for all fights).
- 🩸 **Target bar, per spell:** right-click a spell's icon (in the preview or the spell grid) for its own glow, when it glows (running out, always, missing), glow colour, time text, number size and place, and animations when it runs out or is put on.
- 📐 **Target bar box:** it now has its box in layout mode even while switched off, a tidy fixed width (Look > Room for icons), and its tab sits right after General in OctoDoTs.

## 📜 New in 1.1.65

- 🩸 **OctoDoTs Target bar:** a movable row of your own DoTs and bleeds on your target (Rake, Rip, Moonfire, Insect Swarm, Faerie Fire...), each as its spell icon with the time left and a shade that drains as it runs out. First tab in OctoDoTs, off until you switch it on.
- 🎯 **Pick by icon:** click a spell's icon to always track it (green, greyed while missing) or ignore it (red). Show all of yours or only the tracked ones; size, gap, direction, warning time and opacity. New file: restart the game fully once.

## 📜 New in 1.1.64

- 🧭 **Layout mode bar you can read and move:** a solid panel (nothing shows through it any more) with the clicks in a strip that is part of it. Drag an empty spot to put it anywhere; right-click it to send it back to the top.
- 👁️ **Show: All · UpsiUI · Game:** with Move anything on, choose whether layout mode shows every box, only UpsiUI's frames, or only the game's and your picked frames.
- 🐞 **Fixed:** red `FadingFrame.lua:22 ... startTime` errors in chat after layout mode with Move anything on (the zone name frames' own fade is paused while layout mode is open).

## 📜 New in 1.1.63

- 🧲 **Move anything:** a switch in layout mode's top bar gives the game's own frames boxes too - quest tracker, quest timers, battleground score, raid warnings, error text, zone name, item link tooltip, follow text, zone map - with snapping, sizing and hiding. Off by default, so layout mode stays tidy; your places, sizes and opacity stay either way.
- 🎯 **Pick a frame:** point at any frame of any add-on and press Enter (or `/moveany <FrameName>`) - it gets a box like ours.
- 🪟 **Game windows:** drag the character window, spellbook, quest log, talents, trainers, vendors and more; they open there from then on.
- 🧭 **Clearer layout mode bar:** grouped controls with headings, tooltips on everything, and the clicks always shown under it. Settings > Move anything has opacity per frame, your picked frames and moved windows. New files: restart the game fully once.

## 📜 New in 1.1.62

- 🟡 **Important enemy buffs on nameplates without SuperWoW:** buff names now also come from ClassicAPI or the buff's tooltip, so "Important ones" (Berserker Rage, Recklessness, Ice Block, Evasion...) works for everyone.
- ➕ **Your own important buffs:** Nameplates > Auras > Enemy buffs - add any buff you want treated as important (names separated by #).

## 📜 New in 1.1.61

- ⏪ **`/gear back`:** puts the set you wore before this one back on - handy in a macro.
- 🔤 **Set names in any capitals:** `/gear equip caster` finds "Caster"; `/gear unequip` says what it takes off.
- 📖 **`/gear help`:** every gear command, also in the ItemRack page's help box with ItemRack's macro calls (`EquipSet`, `UnequipSet`, `ToggleSet`).
- 🛡️ **Shield comes back:** taking off a set with a two-hander puts your off hand back on too.

## 📜 New in 1.1.60

- 🧠 **Fixes the "critical error #132" crashes** at login and after a /reload (for example after importing a profile): the game was running out of memory. UpsiUI and UpsiQuest hold about 290 MB of Lua memory, and Lua let its garbage pile up to twice that before cleaning - more during fights. Now a **memory ceiling** keeps it in check: out of a fight garbage may grow 64 MB, in a fight by your fight room, and never past 600 MB (Settings > Performance, both adjustable, on by default).
- 🧹 **Loading clean-up:** UpsiQuest's 32 MB of quest data no longer leaves its garbage behind while the game loads. New file: restart the game fully once.

## 📜 New in 1.1.59

- ⚡ **Smoother gear swaps:** a set swap reads your bags once a frame instead of once for every item it moves.
- 🎒 **Closed bags stay quiet:** a closed bag window no longer redraws every slot (and reads every item's tooltip) each time your bags change - it catches up the moment you open it.
- 🛡️ **Lighter buff bars:** buff names are remembered until your buffs change, instead of read again every 0.4 seconds.
- 🐾 **Druid stealth paging:** checked only when your buffs or form change (with ClassicAPI / SuperWoW's stealth check), not every frame.

## 📜 New in 1.1.58

- 🗺️ **World map pieces in the right place, every zone:** the map reveal now follows the game's own map table for all 53 zones, checked against a render of the real map pictures. No more wrong or doubled pieces in Thalassian Highlands and OctoWoW's other zones (the 1.1.55 change is undone).

## 📜 New in 1.1.57

- ⚡ **No freeze on instant gear swaps:** swapping a whole set changes every slot at once, and each change used to refresh the set buttons, heal prediction and durability right away - many times in one moment. Each now refreshes once, a fraction of a second after the swap.

## 📜 New in 1.1.56

- 🧹 **Quest tracker error fixed for real:** no more "tracker.lua:282: attempt to index a nil value". The real cause was the game's quest watch frame going missing (another add-on), and the tracker now copes without it.

## 📜 New in 1.1.55

- 🗺️ **World map drawn right again:** OctoWoW's own zones (Thalassian Highlands and others) no longer show in wrong patches with ClassicAPI installed. The map reveal uses pieces that match the real map pictures.

## 📜 New in 1.1.54

- 🧹 **Quest tracker error fixed:** no more "tracker.lua:281: attempt to index global 'pfQuestCompat'" spam. pfQuest's files now keep their own copy of what they need, so another add-on clearing it can't break them.

## 📜 New in 1.1.53

- ⚡ **Gear sets swap at once:** every piece of a set goes on in the same click, as ItemRack does, so you can put on one set, do something and put on another straight away. Armour still waits for combat to end.

## 📜 New in 1.1.52

- 🧭 **Minimap preview fixed:** the zone name, clock, mail, tracking and the other buttons are back in the Map page's preview, so you can move them there again. The box stays smaller.

## 📜 New in 1.1.51

- 🪟 **Previews fold away:** every preview box has a clear "Hide preview" / "Show preview" button at the top right, so you can see the settings under it. The Minimap page's preview is now just the map, in a smaller box.
- 🗺️ **Clean minimap looks:** Clean square, Square in your class colour or accent colour, Clean round and Round in class colour come first - a crisp solid border of 1-6 px in black, class, accent or your own colour. The spell-art looks follow.
- 🧭 **Side bar, tidied:** every button is the same neat box, zoom is a plain + / -, mail sits in a box of its own, and the strip behind them is off by default. The bar is its own setting now, so it goes with any look.
- 🧹 **Tidier Minimap page:** plain two-column rows in sections (Display, Border, Buttons, Spell art) with dropdowns instead of tile grids.

## 📜 New in 1.1.50

- 🧭 **Minimap side bar:** tracking, mail, the battleground queue, zoom in / out and the addon buttons arrow in one tidy strip along any side of the map, all one size, no gaps. Try the look "Clean, buttons at the side", or set it up under Minimap > Buttons and text > Side bar.

## 📜 New in 1.1.49

- 🛡️ **Cleaner mob info:** short Hits / Armor lines with what they mean in grey; a hit turns gold or red when it takes a big bite of your health; no more "Resists: None". MobStats' own yellow lines are hidden while ours are on.
- 🌿 **Profession lines only for you:** skinning, herb and ore lines show only if you have that profession (Shift shows them anyway).

## 📜 New in 1.1.48

- 🗺️ **Where it drops:** item tooltips list who drops it (with zone and chance), where it is found and who sells it; Shift shows more. Left out when Atlas already names the boss.
- ✨ **Disenchants into:** what an item turns into, the Enchanting it needs and what that is worth at the auction house - always for enchanters, with Shift for everyone else.
- 🌿 **Herbs, ore and skinning:** nodes and skinnable creatures show the skill they need against yours (trainer colours) and what they give.
- 🛡️ **Mob stats:** enemies show their armor (and how much of your damage it takes off), melee hits and speed, and their resists - MobStats built in.
- 🏷️ **Item level** beside the item's name. Every part can be set to always / Shift / never under Quality of Life > Tooltip extras.

## 📜 New in 1.1.47

- 💰 **Cash on delivery in one click:** a COD letter's button says Pay, and clicking the item or right-clicking the row pays and takes it at once.

## 📜 New in 1.1.46

- 🎯 **Cleaner pull line in the threat window:** "Pull at 43.0k" in plain white, and its bar fills with your threat towards the pull point - green with room, gold when close, red past it. Tanks see "Lead on <name>".

## 📜 New in 1.1.45

- 🔒 **DoT Tracker rows stay put in a fight:** every enemy keeps its row and new ones join at the bottom, so clicking through them never makes the list jump; it sorts again when the fight ends. Switch: DoT Tracker > General > "Lock the order in combat".

## 📜 New in 1.1.44

- 🔥 **Totem damage in combat text:** your totems' hits (Searing, Magma, Fire Nova...) now show, with their own switch, colour and area under Combat Text > Messages ("Your totems' damage"). Only your own totems, never another shaman's.

## 📜 New in 1.1.43

- 🎯 **Buyouts stay on track:** after a buyout the cheapest auction left of the same item is picked next, and auctions of the same price no longer swap places, so spamming Buyout walks down the cheap ones in order.
- 🖱️ **Pick several at once:** Shift + drag (or Shift + click) over rows. Browse buys them all, cheapest first; My bids bids on them all; My auctions cancels them all - one question, then one by one. Click the button again to stop.
- 🌈 **Price colours like aux:** "Of usual" is blue (a steal), green (cheap), yellow (about usual), orange (dear) or red (far too dear), on Browse, Shopping and Deals.
- 💬 **Column heads explain themselves:** hover any head for what it holds; "Of usual" is wide enough to read.

## 📜 New in 1.1.42

- 🗣️ **NPCs no longer click for you:** OctoLazy's "Skip the menu" (flight masters, vendors, bankers, battle masters) is now off unless you switch it on - `/lazy` → NPCs & quests. It is switched off once for everyone, with a chat line saying where it is.
- 🗺️ **Map icons stay after a relog:** herb / ore / fish marks are no longer put back to old values by a UI layout switch, and the quest database's tracking lists (herbs, mines, rares...) come back by themselves a few seconds after you log in.

## 📜 New in 1.1.41

- 💧 **OctoRinse (UpsiRinse built in):** one key cures the most important debuff on your group with the right spell, in range. Its own section at the top of Combat & Items. Every UpsiRinse setting is there, and your UpsiRinse settings, lists and learned debuffs are copied over the first time both are loaded. New files: restart the game fully once.
- 📖 **Boss lists, per boss only:** every raid and dungeon from UpsiRinse with each boss's curable debuffs, under the zone's loading-screen art. Skip school / Hide / Cure first on a boss count only while you fight that boss - never in PvP or anywhere else. "Everywhere" holds the lists that count in every fight.
- 👥 **Quick menu in combat:** click the Players picture on the bar - class pictures, raid groups and every player. Left-click = cure first, right-click = never cure, plus My group first and Pets.
- ⚡ **Faster with DLLs:** cures react the moment a debuff lands; ClassicAPI reads every debuff's school and caster, UnitXP / ClassicAPI check range and sight, SuperWoW cures without swapping your target.
- 🗿 **Cleansing totems** for shamans on by default, with the totem's own icon. Choose where it runs (raids, dungeons, battlegrounds, arenas, world); title bar can hide until you mouse over it; right-click its box in layout mode for its options.

## 📜 New in 1.1.40

- 📬 **Mail sends everything in one press:** every queued item goes back to back, the next mail the moment the server accepts the last one (no pauses). A mail the server refuses once is tried again instead of stopping the whole run.
- 🔔 **Update window:** when someone in your guild or group runs a newer UpsiUI, a small window at login shows the OctoLauncher link (Copy button), what to do, and what's new since your version. "Remind me later" or "Don't show for this version"; switch it off in Settings > Scale, profiles and look; `/octoupdate` opens it. New file: restart the game fully once.
- 🔎 **`/upsiperf events`** also counts how often the action bar events fire.

## 📜 New in 1.1.39

- ⚙️ **Uses ClassicAPI to do less work:** 25 every-few-seconds checks run on ClassicAPI's timers instead of being asked every frame; cast bars wake on the game's cast events and rest when nobody casts; action bars learn range changes from the game instead of checking every button 5 times a second; the range scan stops (ClassicAPI already answers); gathering arrows and UpsiQuest's route rest while you stand still. Each one keeps the old way until its event has really been seen, so nothing changes without ClassicAPI.
- 🔎 **`/upsiperf events`** (and the end of Copy all) shows which ClassicAPI events and timers are in use.

## 📜 New in 1.1.38

- 📬 **Mail: sending many items works.** With several items queued, Send stopped after the first mail. Now every item goes, one mail each. If a mail can't go (wrong name, mailbox closed, an item that won't attach or stays locked), sending stops and says why and how many went. The items that went come off the list, so Send again only sends the rest.

## 📜 New in 1.1.37

- 📟 **Performance HUD:** a small click-through text in a corner with FPS, latency, memory and the 5 busiest scripts right now, once a second (/upsiperf window "HUD", Settings > Performance, or `/upsiperf hud`; move it in layout mode).
- ⚡ **Smoother:** the game's own UI ticker runs 30 times a second (option, Settings > Performance); swing timer and idle cast bars rest when nothing happens; unit frame extras, octolazy, transports and UpsiQuest's map pins tick less often at the same speed; the gathering finder no longer makes garbage.
- 🔎 **/upsiperf** names UpsiQuest's and UpsiUI's own frames by the file that made them.

## 📜 New in 1.1.36

- ⚡ **Smoother:** the swing timer no longer makes memory garbage every frame (about 480 KB a minute before); the unit frame extras only work every frame while something fades or flashes; the action bars' range check only looks at buttons you can see.
- 📈 **Performance window** (`/upsiperf`): a scroll bar with "21-40 of 2679", columns that fit inside the window (long names cut, full name on hover), wrapping tooltips, UpsiUI's unnamed frames named by the file that made them, and its own measuring cost taken off the numbers.
- 📋 **Copy all:** every script and add-on as text, frozen when pressed and cut into parts of 400 lines - Previous / Next, copied parts marked green, "Copy this part" or "Copy all at once" with ClassicAPI.

## 📜 New in 1.1.35

- 📈 **Live performance window** (`/upsiperf`, or Settings > Performance > "Open the live window"): FPS, latency and Lua memory every second; a Scripts tab that measures every frame's scripts like pfDebug (calls, ms per second, total, memory made) without walking the game's tables, so it cannot crash the way pfDebug's Scan now does; an Add-ons tab with memory per add-on and, with the CPU profiler, CPU per add-on. `/upsiperf chat` prints the old summary. New file: restart the game fully once.

## 📜 New in 1.1.34

- 🐾 **Nameplates in battlegrounds:** "Friendly pets" now hides your own and your team's pets (their bars are blue like players', so they counted as players). "Enemy pets" also works without SuperWoW for any pet you have targeted or moused over. A hidden plate now hides other add-ons' parts on it too.

## 📜 New in 1.1.33

- ⎋ **Escape:** fixed Escape sometimes not opening the game menu after you had been at the auction house. A safety net also stops any other window from causing the same problem.

## 📜 New in 1.1.32

- 🏦 **Auctions:** a search that finds nothing up now shows the last prices seen in the empty list - when it was last up, its lowest price each that day, the usual price, and what you last sold it for.

## 📜 New in 1.1.31

- ⏱️ **Cooldown Manager:** macros can go on the bars ("A macro..." or by name): the macro's picture with the cooldown of what it casts, a click runs it.
- ⌨️ **Cooldown Manager:** "Show keybinds" per bar - the key of the action button the spell, item or macro sits on.
- 🖱️ **Cooldown Manager:** pick what a left-click and a right-click on an icon do, per bar (use it, open the options, or nothing).
- 🩶 **Cooldown Manager:** "Not Usable State" per icon - grey, dim, red or blue while it cannot be used (no rage or mana, Overpower not up). All new options are off or as before by default.

## 📜 New in 1.1.30

- 🏦 **Auctions:** Ctrl + click a row now tries the item on in the dressing room, like everywhere else in the game - it no longer bids. Alt + click instant buyout can be switched off (Auctions > "Alt + click a row buys it out").
- 🗺️ **Quests:** "Only this zone (map + tracker)" in Quests & map: the quest tracker and map pins keep to the zone you are in.

## 📜 New in 1.1.29

- 🐛 **Heal prediction:** fixed the "libpredict.lua:860: bad argument #2 to 'insert'" error with ClassicAPI when a priest casts Prayer of Healing in a 5-player group.

## 📜 New in 1.1.28

- 🏦 **Auctions:** a **Total** column on Browse and Deals - what the whole stack costs to buy out, sortable.

## 📜 New in 1.1.27

- 📬 **Mail:** sending items no longer gets stuck. The Send tab looks like the game's (parchment letter, gold / silver / copper, Send money or C.O.D.), and the To box suggests your alts and the people you mail first, then group, friends, guild and people you've seen.
- 💥 **Combat Text:** one clear choice at the top - On nameplates, Mix or Scrolling on screen - with a list of what shows where; Nameplates and every scroll area say if they're in use.

## 📜 New in 1.1.26

- 💥 **Combat Text:** 8 new movements (Float, Rocket, Drop and bounce, Boomerang, Orbit, Pendulum, Scatter, Helix), 6 new crit effects (Elastic, Punch, Heartbeat, Jiggle, Throb, Stamp), a Feel setting (Steady, Smooth, Snappy, Lazy) and 5 new looks. Crits are now set on each area's tab and on Nameplates; the crit look for every crit is on General. Smoother on screen.
- 👥 **About:** how many players running UpsiUI are online and heard this week (guild, group and battleground); hover for who and which version.

## 📜 New in 1.1.25

- 🐛 **OctoLazy:** NPCs who train and sell (Survival, Cooking...) no longer jump straight to the shop; their menu stays so you can train.

## 📜 New in 1.1.24

- 🐛 **OctoDoTs:** the "dots.lua:513: attempt to index local `a'" error with several mobs around is fixed.
- 🏦 **Auctions:** own sub-categories under Consumable and Trade Goods (food, potions, flasks, herbs, ore...).
- ⚡ **Performance:** raid graphics can be set to Nowhere (off).

## 📜 New in 1.1.23

- 🎲 **OctoLazy**: _LazyPig rebuilt with roll rules per item and dungeon, invites, summons, battlegrounds, NPC chat and bags.
- 📬 **Mail**: our own mailbox window with a Collect all that never stalls.
- 🩸 **OctoDoTs** (was DoT Tracker): a macro maker with drop-downs; right-click it in layout mode for its options.
- 🎨 **106 new elite crests** and two raid mark sets (icons from game-icons.net).
- ⚡ **Performance** page: no memory hitch in fights, raid graphics, `/upsiperf`.
- 🧭 Tidier sidebar, **About** page with clear links and the add-ons you can drop; Blizzard chat's General tab fixed.

[All releases with download links](https://github.com/bdot89/UpsiUI/releases)

---

Made with 💙 for the OctoWoW community by **Bdot89** (aka Upsi) · Discord: **benito9295**
**Mail history and C.O.D. rules: Powered by [Postie](https://octowow.st/git/vibraloop/Postie-1.12) · Created by Apollyx** (used with permission).

Built on [pfUI](https://github.com/shagu/pfUI) by Shagu (MIT). Built in: pfQuest by Shagu, [pfUI-CustomMedia](https://github.com/mr-rosh/pfUI-CustomMedia) by Mr_Rosh (MIT), Cursive-Raid's spell lists (MIT, Kirchlive / Teto), [pfUI-eliteoverlay](https://github.com/shagu/pfUI-eliteoverlay) by Shagu (dragon art by [GaMu-ChAn](https://www.deviantart.com/gamu-chan/art/WOW-Elite-frame-143568653)). Crest and mark icons from [game-icons.net](https://game-icons.net) (CC BY 3.0) by Lorc, Delapouite, Skoll, sbed, Faithtoken, DarkZaitzev, Caro Asercion and Carl Olsen. Made for the OctoWoW 1.12.1 client. Not affiliated with Blizzard Entertainment.
