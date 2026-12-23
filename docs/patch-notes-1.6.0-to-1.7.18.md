# pfUI Octo: everything since the speed work started (21 to 23 December 2026)

1.6.0 to 1.7.17 are released. **1.7.18 is not released yet.** Numbers marked * were measured in our test setup, not in the game.

## 1.7.18 (coming)

New files: close the game completely and start it again.

**Ready-made screens (Layouts & Art)**
- 64 finished screens in one click: 28 made for every class and spec, and 36 for everyone.
- The 36: six each for tanks, healers, melee, ranged, anyone, and screens & PCs (ultrawide, laptop, slow PC, fast PC).
- Any class can use any of them. Your own spells go in.
- Each has its own combat text: places, sizes, letters, movement and crits. It is switched on for you; "Combat text too" turns that off.
- BigWigs, OctoDoTs, loot rolls, raid warnings, breath bars and the other small frames each get their own place, and nothing overlaps.
- Your own BigWigs places come back when you go back to your own screen.
- Button size (small, normal, large), and a leveling or a level 60 version.
- Your own screen is saved under a name you pick before anything changes.

**Shared screens**
- Upload your screen for everybody, or use one another player made. No update needed.
- Filters for class, spec, role and date, stars, and a page for each creator.

**Your screens**
- Saved screens show as pictures. A click asks before it switches; right-click has rename, icon, colour and delete.

**Also new**
- Power bar: your mana, rage or energy as a bar of its own.
- Key names on small action buttons are shortened so they fit.

**Faster and lighter**
- One shared clock runs 134 parts that each had their own: 160 scripts on every frame are now 27*.
- A 40-player fight leaves about 280 KB of throwaway memory a second instead of 776*.
- The threat meter does much less work, and the target DoT bar sleeps while nothing changes.
- Switching layouts no longer leaves old buff buttons behind: 15 switches left 2,562 frames, now 2*.
- Whisper windows are used again instead of a new one for every person.
- Fight history, chat and advert lists have limits, so they cannot grow all evening.

**Fixed**
- Login freeze from an earlier test build of 1.7.18.
- Taking one mail no longer takes the item of the next mail too (Lobo).
- Beast Training: the search box lay over the list and the training points were hidden (Morlitanan).
- Places on the screen were worked out wrong at some UI scales.

## 1.7.17
- Adverts window: group, PvP, trade and guild adverts from chat in one window, with filters, search and alerts (from OctoScanner by Kropackova; idea: Bread).
- One chat button for Raid chat and Adverts.

## 1.7.16
- Threat meter works while you target the tank (Bread).
- Prices show once (Lo5t1ncyb3r, Deathanu). Character window error fixed (Deathanu).
- Quest text is readable with any style (Anasterian).
- The art gallery loads only the pictures you see (Lurtzimus).
- The DLL bat from the GitHub zip works fully again.

## 1.7.15
- The graphics version stays on New.
- Bagshui support: pick which bags you want.

## 1.7.14
- Pet and stance bars no longer turn blue when your own mana is low.

## 1.7.13 and 1.7.12
- Sell price coins stand still and work next to Tmog.
- A new buff shows once, not in every empty place.

## 1.7.11
- Sell price coins are back and you can change them: right-click the price in the Tooltip preview.
- ProcDoc no longer says Lacerate is ready at every action.

## 1.7.10
- Pick your graphics version: Standard, or New with DXVK 3.2 (Windows, needs Octo Installer 3.5.0 or newer).
- "Power" instead of "Mana" in the unit frame texts.

## 1.7.9
- Swing timer redrawn: sharp edges, four new styles, own settings per bar, less work in big fights.
- OctoWoW's own Stats tab gets pfUI's look.
- Saved lists you are not using take less memory.

## 1.7.8
- Hide any buff with Ctrl and right-click. A switch hides Defensive State and similar.
- Timer bar changes work at once.

## 1.7.7
- Stats tab in the character window. The pet happiness sign is back.

## 1.7.6
- Right-click menus work again with ClassicAPI, and tooltips no longer cover them.

## 1.7.5
- Fast search in the options, OctoLoot, /db, bags and key bindings.
- Combat text off stays off. Mob and spell names can be set per area.
- Nameplate distance is set again after every login.

## 1.7.4
- Big section buttons instead of folded lines.
- Right-click any preview for that part's settings.

## 1.7.3
- Combat text: Clean look, your own areas, sharp letters, a small skull on kills.
- One right-click loots the whole pile. No more empty black loot box.

## 1.7.2
- Buff time stays, the cast bar runs smoothly to its end, prices are readable.

## 1.7.1
- Glows fit what they surround, ten different styles, about a tenth of the work.

## 1.7.0
- About 40% less work in a 40-player fight and half the throwaway memory*.
- Jolts when someone joins the raid, or you change stance or gear, are spread out.
- Wide options window, and every setting in one place.
- About 2.5 MB less memory*.
- Fight recorder: /pfperf raid.

## 1.6.0
- Themes: the look of all of pfUI in one click.
- Clean screen while idle, off until you switch it on.
- About 28% fewer game calls while idle*.
- Blank macro icons fixed (Big Ouwl), /startattack fixed, better proc glow.
- Find a setting no longer gives an error (Nyctanassa).
