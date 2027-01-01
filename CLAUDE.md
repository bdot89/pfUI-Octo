# pfUI Octo

Fork of shagu/pfUI 5.5.4 on the `octo` branch (upstream stays on `master`), for the OctoWoW
1.12.1 build 5875 client. Goal: one all-in-one UI with ElvUI-style looks, layout mode, install
wizard, profile strings and options window, plus built-in meters (damage, healing, threat and more,
Details!/Recount depth) and combat text moved over from OctoBG. Roadmap and decisions:
see "Roadmap" below.

## Rules
- The `pfUI` table and the saved variables keep their names: pfQuest, Clickcast, EFocus, Bagforlife,
  Atlas, HoryUI and OctoBG all hook pfUI by name.
- The FOLDER is `UpsiUI` or `pfUI` (24 Dec 2026, folder.lua): the same files run from both. Never write
  "Interface\\AddOns\\pfUI\\..." or compare arg1 / GetAddOnMetadata with "pfUI": use `pfUI_DIR .. "img\\x"` and
  `UpsiUI_Folder`. Every Lua file starts with `if UpsiUI_Skip then return end`; `perl tools/Folder.pl <files>` puts
  all of it in. Edit pfUI.toc only, then `perl tools/MakeToc.pl` writes UpsiUI.toc. A new saved variable also goes in
  folder.lua's lists. Shared strings always say pfUI (`UpsiUI_FixPaths`). tests/folder.lua, and tests/run.lua once more
  with PFUI_FOLDER=UpsiUI.
- `## Version` in pfUI.toc stays the upstream base (5.5.4). updatenotify broadcasts it to other
  pfUI users, and a higher number would make everyone's pfUI say "new version at shagu.org". The
  Octo version is `## X-Octo-Version`, read into `pfUI.version.octo` (pfUI.lua) and shown in the
  options title and the About page.
- Lua 5.0: no `#`, `%`, `...` as an expression, string.gfind not gmatch, table.getn. Write Lua with
  Edit/Write, never a shell heredoc (apostrophes and backslashes get mangled).
- Lua 5.0 (the game): a function given to string.gsub that returns nil REMOVES the match (5.1 /
  LuaJIT, the test host, keeps it). Every branch must return the text it wants (chat-plus.lua).
- Lua 5.0 (the game) shares a for loop's counter between functions made inside the loop; the test
  host (LuaJIT) gives each its own, so tests pass and the game breaks. Copy it first:
  `for tt = 1, n do local t = tt ... function() use(t) end end` (23 Oct 2026: the meter test fight
  only ever recorded Melee in game).
- NEVER write to a for loop's own variable (`for k = a, b do k = mod(k, 128)`, `for _, v in ipairs(t) do _, x = f()`):
  the game's Lua 5.0 counts on with it, so the loop skips or never ends; the test host cannot show it. 22 Dec 2026 it froze
  the login in libclient's clock. tests\loopvars.lua scans every file for it (part of tests\run.lua).
- Screen size: `pfUI.api.ScreenSize()`, never `UIParent:GetWidth()` / `GetHeight()` (they leave the UI scale out on this
  client; 23 Dec 2026, a layout came out at 73% of the screen).
- Lua 5.0 (the game): `ipairs(F())` fails when F returns two values ("attempt to call ... a number value"): write
  `ipairs((F()))`. The tests' ipairs raises an error for it (22 Dec 2026, Layouts & Art).
- Lua 5.0 (the game): a list filled with table.insert keeps its length after its entries are set to nil,
  so a reused list fills after a run of holes and table.sort hands the order function nil (16 Nov 2026,
  Wolfahrt: "dots.lua:513: attempt to index local `a'"). Empty reused lists with table.setn(t, 0) too
  (dots.lua Wipe), or make a new table. The test host (LuaJIT) cannot show this.
- With ClassicAPI, UnitName (and other calls) return more values than on plain 1.12 (UnitName gives the realm).
  Passed as the LAST argument they all go along: table.insert(t, UnitName("player")) became insert(t, name,
  realm) - "bad argument #2 to 'insert'" (16 Nov 2026, Lobo, libpredict Prayer of Healing). Wrap in brackets:
  (UnitName(u)). tests\clientapi.lua scans for the insert case.
- SetScript with a handler the 1.12 client lacks raises an error and stops the rest of that file / module (16 Nov
  2026: OnArrowPressed - not in WoW.exe - left the mail window unbuilt; the mailbox did nothing). The test mock takes
  any name: check new handler names with `grep -c -a <name> C:\Games\OctoWoW\WoW.exe`; tests\mail.lua scans modules
  for known retail-only ones.
- Never assign a client global like `this`, `event` or `arg1` from pfUI code: modules run in
  pfUI's environment, so `this = f` creates a pfUI-only `this` that hides the real one from every
  pfUI script afterwards. Use `_G.this` (22 Oct 2026: broke every pfUI script and blanked the
  options page).
- Never walk every UIParent child calling GetPoint (or other methods) on them: 23 Oct 2026 the
  addon button scan did that at login and the client crashed with #132 ACCESS_VIOLATION in the Lua
  core on every login (Errors\*Crash.txt; Logs\nampower_debug.log times show which reload broke).
  Check name / type first, and only on a small known parent.
- Never call ClassicAPI's `UnregisterGUIDEvent`: it breaks the Lua state inside the DLL (crash #132, ClassicAPI.dll on
  the stack; pcall cannot catch it). 3 Dec 2026, OctoDoTs' "Has raid mark" filter emptied the bars and crashed every
  time. Leave old GUIDs registered and ignore their events. tests\dots.lua guards it.
- Never put `|` in a SendAddonMessage text: the server refuses it ("Invalid escape code in chat message
  (prefix ...)", one red line per message). Separate fields with `^` (15 Nov 2026 nodes / flights, and
  again 16 Nov in the auction price sharing - the tests' fake SendAddonMessage accepts anything).
- NEW features are opt-in on existing installs, and new options are marked NEW (3 Dec 2026, Discord: "most new
  features should be an opt in ... at least on existing installs"; user: a "New" glow and text "until they have
  clicked them"). Every new feature's default goes through `pfUI:UpdateConfigOptIn(group, sub, key, on, off)` (on
  for a new character, off where pfUI was set up already), and every new option gets a line in `N.LIST` in
  modules\octo-new.lua (`{ id, page = <page key>, label = <its label>, ver, text }`): a gold glow + NEW on the
  setting, its card, tab and sidebar section until clicked (21 days at most). /pfnew; tests\octonew.lua.
- Modules are `pfUI:RegisterModule(name, "vanilla:tbc", fn)` listed in init/modules.xml; they run
  in pfUI's environment (`C` = config, `T` = translations, pfUI.api functions as globals).
  Defaults go in api/config.lua (`pfUI:UpdateConfig(group, sub, key, default)`), options in
  modules/gui.lua (`CreateConfig`, `CreateGUIEntry`).
- Widgets (25 Dec 2026): all share ONE metatable whose __index is a C FUNCTION, not a table of methods: never write methods into it (api\translate.lua Hook wraps it).
- Texts (25 Dec 2026): write plain English; api\translate.lua translates when drawn. A translated word is never a table key, never compared with
  the game text and never sent to other players. A new text needs Russian and Hungarian (env\octo7_*.lua; `perl tools/Missing.pl ruRU`; tests\russian.lua fails without it), then `perl tools/MakeLangPack.pl ruRU words`.
- Previews must be bright and sharp (user, 8 Nov 2026, angry after the third dark one). They draw in
  FULLSCREEN, often on frame levels 1-4 (pfUI's plates / cast bars): NEVER put a fill, panel or texture
  on a frame that lies above them (W.ZoomBox's clip / canvas, a pin's child frame). A box's dark fill is
  its own backdrop in the window's layer (DIALOG). tests\run.lua checks every zoom box after building
  every page. And never pin a preview to a fixed low level (SetFrameLevel(1)): inside a zoom box that
  lay under the box's frames and the cast bar / nameplate previews stayed dark even after the fill went.
  Let the holder inherit (box level + 1, as swing does); pfUI's own fixed levels on sample plates are
  moved up by P.Raise.

## Testing
- `powershell -ExecutionPolicy Bypass -File tests\run.ps1`: loads every file in the toc (following
  the init\*.xml includes) on DmorphOcto's LuaHost (LuaJIT, Lua 5.0 shims), fires ADDON_LOADED and
  starts every module and skin one by one. Unknown CamelCase globals become stand-in widgets, ALL_CAPS
  constants become strings or small counts (tests\run.lua). 61 of 71 modules start offline; the
  rest need client parts the mock lacks (Blizzard child regions). Then it builds every options
  page (all 52 must build). Octo modules go in
  `MUST_LOAD` and fail the run if they error. `PFUI_TEST_VERBOSE=1` lists module and page errors.
- Unknown widget fields return a no-op function only when named like a method (Set*, Get*, Is*...,
  `IsMethodName` in mock.lua): pfUI stores data under CamelCase keys (gui.frames["General"]).
- `..\OctoBG\tools\LuaCheck.ps1 -Files @(<full paths>) -Globals` on every changed Lua file.
- Menus: test a REAL click - Mock.Fire("GLOBAL_MOUSE_DOWN") with MouseIsOver on the line first, then OnClick only if the line is
  still visible (tests\run.lua, "a real click"). Running OnClick alone hid a dead menu for three releases. In tests\run.lua a plain
  Fire(...) outside its own block is a stand-in that does nothing: use Mock.Fire.
- After adding or renaming any setting, and before every release: `tools\Make-SearchIndex.ps1` (the list "Find a setting"
  reads; the tests fail when it is out of date).
- Releases: after writing the README "New in x.y.z" section, run `tools\Make-UpdateNotes.ps1` (writes
  modules\updatenotes.lua, the update window's "what's new"; tests\updatepopup.lua fails when its newest version is not
  the toc's). Older clients get the titles over the addon channel ("N:<ver>" asks, "W^<ver>^title^..." answers).
- tests\mock.lua is a copy of OctoBG's, changed so pfUI can run: absent 1.12 methods look up as nil
  (pfUI tests `if not frame.HookScript`), GetNumPoints / GetPoint / SetGradientAlpha exist (pfUI
  uses them on 1.12, so OctoBG's mock is wrong to refuse them), font sizes may be numeric strings.

## Client DLLs (SuperWoW, ClassicAPI, nampower)
User rule (22 Oct 2026): use SuperWoW and ClassicAPI wherever they give better data, in every
module, always with the plain-API path as a guarded fallback - nobody without them may lose a
feature. ClassicAPI's call list = "Usage:" strings in `C:\Games\OctoWoW\ClassicAPI.dll`; its docs
are brues-code/ClassicAPI docs/API.md (download it, ~800 KB). `libs\libclient.lua`
(`pfUI.api.libclient`, loaded before libcast) wraps them: GUID, Aura (C_UnitAuras.UnitAura,
texture-checked because Turtle-style servers park extra debuffs in buff slots), Cast
(C_Spell.UnitCastingInfo / UnitChannelInfo), Distance (UnitDistanceSquared, SuperWoW
UnitPosition, UnitXP "distanceBetween"), InRange, Stealthed, PlayerAura. ClassicAPI globals are
read as `_G.X` and only when `C_UnitAuras` exists: pfUI.api.UnitInRange shadows ClassicAPI's
UnitInRange inside pfUI's environment, and the test mock turns unknown CamelCase globals into
stand-ins. C_* names are only called with real unit tokens or GUIDs (they raise on names).
What uses it (22 Oct, NOT seen in game):
- superwow.lua: `superwow_active` is set at load when SUPERWOW_VERSION >= 1.5 (pfUI set it only at
  the first UNIT_CASTEVENT, so GUID plates / click casting without a target swap / position range
  started late).
- libcast: UnitCastingInfo / UnitChannelInfo ask ClassicAPI first (any token or GUID, player
  pushback, cleared at once on kicks), then SuperWoW / combat log data; two extra returns
  notInterruptible, delayMs. Cast bars (castbar.lua) colour can't-interrupt casts
  (`appearance.castbar.nointcolor`, Cast bars page "Can't be interrupted") and show ClassicAPI's
  pushback. Nameplates, plates.lua, afkcam get the better data through libcast.
- libdebuff:UnitDebuff: name, real timer (talents, combo points) and caster from ClassicAPI when
  it saw the cast (no tooltip scan then); pfUI's duration table stays the fallback.
- librange:UnitInSpellRange: ClassicAPI UnitInRange (reach-aware 40 yd), else distance < 45 from
  libclient, for every class (it used to need a healer's 40 yd spell on the bars); the
  target-swap scan stays the fallback.
- libtotem: GetTotemInfo reads ClassicAPI's totem tracker (early death / recall, custom totems).
- unitframes-octo.lua UO.Auras: timers on other units' buffs (1.12 has none) and a blue frame on
  enemy Magic buffs (`o_purge`, on for target / focus; Frames > Buffs card).
- tooltip.lua: "Cast by <name>" on unit buff / debuff tooltips (`tooltip.auracaster`), spell id
  with Show Item IDs.
- actionbar-octo.lua: stealth visibility from IsStealthed, Shadow Trance by spell id 17941
  (AB.PROC_IDS) next to the icon list.
- Already before: plates (GUIDs, C_UnitAuras end times, C_NamePlate), sct (nampower events),
  keymap (GetCursorInfo, SetBindingSpell / Item / Macro), superwow.lua (focus by GUID,
  /pfcast mouseover, druid mana).
Tests: tests\clientapi.lua (run by run.lua): fallbacks without ClassicAPI, then doc-shaped stubs.
Not done (ideas): ClassicAPI-only click casting via C_Spell.CastAtUnit (it skips the
CastSpellByName hooks libpredict needs for heal prediction); focus frame on ClassicAPI's own
`focus` token when SuperWoW is missing; notInterruptible colour on nameplate cast bars;
C_LossOfControl / school lockout on action buttons; C_NewItems glow in bags.

## Verified vs unverified
- Unverified: `GetAddOnMetadata(name, "X-Octo-Version")` on this client (falls back to "0").
- Unverified (22 Oct 2026): every ClassicAPI call in libclient (shapes from its API.md), the
  SUPERWOW_VERSION string format, Shadow Trance's buff id 17941, UnitXP "distanceBetween".


## On-demand history (docs/claude/history.md)
Dated notes, version notes and the roadmap live there. Before working on a feature, find it
below and Read history.md at that line (offset) instead of guessing. Line numbers are exact.

- L3: Roadmap (approved 19 Oct 2026)
- L4: 0. Foundation: branch, toc, this file, tests. DONE.
- L5: 1. Look and feel. DONE 19 Oct (not seen in game): env/octo.lua - `pfUI.octo.look` (1px ...
- L14: 2. Layout mode. DONE 19 Oct (not seen in game), modules/unlock.lua. pfUI already had dr...
- L27: 3. Installer + profile strings. DONE 19 Oct (not seen in game).
- L42: 4. Options window, ElvUI layout. modules/gui.lua. Window 940x600; title bar: accent "pf...
- L59: 5. Meters, Details!/Recount depth (the user asked "they should tell you everything, all
- L86: 6. Combat text. DONE 19 Oct (not seen in game). OctoBG's SCT.lua / SCTEvents.lua copied as
- L108: 7. Map styles (SexyMap). DONE 19 Oct (not seen in game), modules/minimap-style.lua on p...
- L123: 8. The user will add more addons "like this" into pfUI Octo.
- L166: 9. OctoBG's look for the whole options window (20 Oct, not seen in game). User (ElvUI s...
- L308: 10. Plater-style nameplates (user 20 Oct: "our own version of this name plate addon ......
- L346: 11. Unit frames section (22 Oct 2026, not seen in game). User: "this menu needs updatin...
- L422: 12. Meters, Details!-style (22 Oct 2026; user's Details zip is All Rights Reserved - op...
- L553: 13. pfUI Octo or Blizzard, per section, live (23 Oct 2026, NOT seen in game; user: "EVE...
- L584: 14. Swing Timer (24 Oct 2026, NOT seen in game; user: WeaponSwingTimer 2.8.6 "in its ow...
- L604: 15. 24 Oct 2026 (NOT seen in game). Colours: tests\run.lua wraps W.Color right after lo...
- L619: 16. Gear sets (24 Oct 2026, phase 1 of 3, NOT seen in game; user: ItemRack-universal-4....
- L715: 17. Switches, map hiding, UI layouts (24 Oct 2026, NOT seen in game). User: "things lik...
- L746: 18. Talent specs at the Goblin Brainwashing Device (25 Oct 2026, NOT seen in game). Use...
- L777: 19. One colour language (25 Oct 2026, NOT seen in game; user after the specs window: "k...
- L787: 20. ClassicAPI update (25 Oct 2026, NOT seen in game; user: "I HAVE UPDATED CLASSIC API...
- L806: 21. The ClassicAPI author's pfUI fork compared (25 Oct 2026, NOT seen in game). User's ...
- L860: 22. Bagnon-style bags (25 Oct 2026, NOT seen in game; user: "we need a addon building i...
- L903: 21. UI layouts keep EVERY setting (25 Oct 2026, NOT seen in game; user: "every setting ...
- L912: 23. brues-code's pfUI fork, second look (28 Oct 2026; user's "pfUI-master (3).zip" vs t...
- L927: 24. Calmer options pages, ideas from EllesmereUI (8 Nov 2026, NOT seen in game; user se...
- L1011: 25. Quality of Life section + Raid Tools (8 Nov 2026, NOT seen in game; NEW FILES = ful...
- L1025: 26. Sidebar like EllesmereUI's (8 Nov 2026, NOT seen in game; NEW TEXTURES = full clien...
- L1040: 27. Consumables tracker (11 Nov 2026, NOT seen in game; NEW FILES = full client restart...
- L1077: 28. Cooldown bars (15 Nov 2026, seen working in game the same day: bars, right-click me...
- L1095: 29. Flight timer (15 Nov 2026, NOT seen in game; NEW FILES = full client restart; user'...
- L1108: 30. Boats, zeppelins and the tram on the world map (15 Nov 2026, NOT seen in game; NEW ...
- L1126: 30. Auction house, phase 1 (15 Nov 2026, NOT seen in game; NEW FILES = full client rest...
- L1178: DoT Tracker (16 Nov 2026, NOT seen in game; user: merge Cursive-Raid into pfUI "better ...
- L1195: OctoLazy (16 Nov 2026, NOT seen in game; NEW FILES = full client restart; user with _La...
- L1220: game-icons crests (16 Nov 2026, NOT seen in game; NEW FILES = full client restart; user...
- L1231: Performance (16 Nov 2026, NOT seen in game; NEW FILES = full client restart; user: "opt...
- L1244: Combat text overhaul, part 1 (16 Nov 2026, NOT seen in game; user: "more options more s...
- L1260: OctoRinse (17 Nov 2026, NOT seen in game; NEW FILES = full client restart; user: UpsiRi...
- L1284: Memory ceiling (18 Nov 2026, NOT seen in game; NEW FILE pfquest\gcmid.lua = full client...
- L1293: Move anything (18 Nov 2026, NOT seen in game; NEW FILES modules\movers.lua + movers-opt...
- L1308: OctoDoTs Target bar (18 Nov 2026, NOT seen in game; NEW FILE modules\dots-target.lua = ...
- L1316: ClassicAPI damage meter as a source (18 Nov 2026, NOT seen in game; NEW FILE = full cli...
- L1326: OctoTotems (19 Nov 2026, NOT seen in game; NEW FILES = full client restart; user with C...
- L1356: Demo mode, phase 1 (19 Nov 2026, NOT seen in game; NEW FILES modules\demo.lua + demo-op...
- L1415: Monitor Hz, Linux mode, PerfBoost (20 Nov 2026, NOT seen in game; user: "optimizes the ...
- L1432: OctoArcade minigames (22 Nov 2026, NOT seen in game; NEW FILES = full client restart; u...
- L1451: Frame fade (24 Nov 2026, NOT seen in game; NEW FILES modules\framefade.lua + framefade-...
- L1463: Calmer pages, EllesmereUI's nameplate page as the model (24 Nov 2026, NOT seen in game;...
- L1484: Puppeteer + click casting (24 Nov 2026, NOT seen in game; Khijazi: pfUI "interfering wi...
- L1495: OctoRanks (24 Nov 2026, NOT seen in game; NEW FILES + NEW SAVED VARIABLES = full client...
- L1510: Missing recipes (25 Nov 2026, NOT seen in game; NEW FILES = full client restart; Javeli...
- L1520: OctoLoot (26 Nov 2026, NOT seen in game; NEW FILES = full client restart; user with Atl...
- L1556: Discord fixes 27 Nov 2026 (tracking filter, buff grow direction, consolidated buffs, map ping, zoom dots, fullscreen map)
- L1574: OctoShare phase 1 (27 Nov 2026, disclosed collector + Emit, Sync-OctoShare.ps1, realm-wide channel unverified)
- L1590: OctoShare governor + realm-wide (27 Nov 2026, throttle-safe pacing, combat pause, all feeds routed, default channel "OctoShare", master setup)
- L1607: OctoShare phase 2 (27 Nov 2026, BG queue/result + population producers, pfOS feeds, ingest to bgq/bgr/pop.csv)
- L1620: OctoShare CHANNEL fix (27 Nov, SEEN IN GAME: client rejects addon over custom CHANNEL; removed, realm-wide = opt-in whisper to master)
- L1825: Christmas skin (10 Dec 2026, NOT seen in game; one window skin, old frames parked in docs\parked\old-frames, window preview tool)
- L1834: Floating whispers option, map menus out of the zoom (10 Dec 2026, NOT seen in game)
- L1842: Old-DLL warning (10 Dec 2026, NOT seen in game)
- L1849: UnitXP_SP3 v93 + missing letters (10 Dec 2026, NOT seen in game)
- L1855: Loot key, one click, master looting (10 Dec 2026, NOT seen in game; DucielPerf's LootAllCorpses taken over)
- L1893: Solid frames, no fading (10 Dec 2026, NOT seen in game)
- L1899: Text & fonts page, text engine, whole pixels: pfUI.api.Px / UIScale / ScreenPixel (10 Dec 2026, NOT seen in game; NEW FILES = full client restart)
- L1864: Clean unit frame looks + reset (10 Dec 2026, NOT seen in game; NEW FILES = full client restart; Unit Frames > Looks)
- L1871: Unit frames on ONE page (10 Dec 2026, NOT seen in game; looks + painted art + settings on Unit Frames > Frames, nothing twice)
- L1878: Names cut to "..." at UI scale .711 (10 Dec 2026, NOT seen in game; WoW.exe text fitting, exact pixel perfect scale)
- L1882: Corpse you walk up to: window swallowed by an auto pass (10 Dec 2026, NOT seen in game; AL.OnClick far)
- L1885: Clean names and marks over friends (10 Dec 2026, NOT seen in game; Nameplates > Look)
- L1888: Filtered loot without a scan, stuck loot requests, loot trace (10 Dec 2026, NOT seen in game; /autoloot trace)
- L1924: Speed, macro icons, proc glow, calmer options window, Clean screen while idle (21 Dec 2026, NOT seen in game; NEW FILE = full client restart)
- L1942: Themes for everything (21-22 Dec 2026, NOT seen in game; NEW FILE = full client restart; Settings > Themes, /pftheme)
- L1950: Wide options window, combat pass, memory (22 Dec 2026, NOT seen in game; measure a raid fight, /pfperf raid recorder)
- L1969: Glows fitted, ten different ones, light (22 Dec 2026, NOT seen in game; never GetWidth on an anchored frame)
- L1978: Buff time gone, small coins, cast bar jumping back (22 Dec 2026, NOT seen in game; timer start == now, ClassicAPI cast vs libcast copy)
- L1986: Loot: black empty box, corpse asked twice (22 Dec 2026, NOT seen in game; loottrace now names items and server errors)
- L1996: Loot: the whole pile in one (22 Dec 2026, NOT seen in game; loot filter defaults kept area looting off)
- L2009: Pages squared up, combat text overhaul (22 Dec 2026, NOT seen in game; own areas, right-click menus W.TreeMenu, skull on kills, Clean look, whole-pixel letters)
- L2028: Section buttons and right-click menus on every preview (22 Dec 2026, NOT seen in game; O.SECTIONS, W.PartMenu, W.PartClick)
- L2049: Fast search, combat text off is off, names per area (22 Dec 2026, NOT seen in game; NEW FILE = full client restart; Make-SearchIndex.ps1, CT.SameSwitch, EV.Says)
- L2068: Stats tab in the character window, pet mood sign, ProcDoc Lacerate (22 Dec 2026, NOT seen in game; NEW FILE = full client restart)
- L2084: Hidden buffs (Ctrl + right-click), one price line, timer bar lists (22 Dec 2026, NOT seen in game)
- L2095: Swing timer redrawn, saved lists that sleep as text (22 Dec 2026, NOT seen in game; pfUI.SleepPack, pfUI.Profile, DXVK notes)
- L2113: OctoWoW's own Stats tab skinned, ours steps aside (22 Dec 2026, seen in game)
- L2118: Graphics version: standard or new DXVK, picked in game (22 Dec 2026, user: better in game; OctoGfx.dll, ~/tools/OctoGfx, Octo Installer 3.5.0)
- L2128: Sell price: coins everywhere, editable (22 Dec 2026, NOT seen in game; SV.Write, SetTooltipMoney taken over)
- L2134: ProcDoc "Lacerate is ready" at every action (22 Dec 2026, NOT seen in game; pfUI.procdocfix in addoncompat.lua)
- L2140: One buff in every place, price gone on gear (22 Dec 2026, NOT seen in game; PlayerBuffIndex, SV.Look)
- L2147: Coins flashing / missing with Tmog (22 Dec 2026, NOT seen in game; bag tooltips are written again every 0.2 s; SV.Hook)
- L2156: Pet bar blue when YOU have no mana (22 Dec 2026, NOT seen in game; shared oom in ButtonUsableUpdate)
- L2159: Bagshui next to pfUI (22 Dec 2026, NOT seen in game; pfUI.bagshui in addoncompat.lua, crash cause unknown)
- L2168: Graphics version went back after good starts (22 Dec 2026, NOT seen in game; OctoGfx.dll v2, two failed starts in a row)
- L2174: Prices twice, Tab7 error, parchment text, art gallery memory, zip tools (22 Dec 2026, NOT seen in game; GetTime is a live clock)
- L2184: Threat while a friend is targeted (22 Dec 2026, NOT seen in game; TH.U(), C.meters.threatassist)
- L2190: Adverts window + shared chat button (22 Dec 2026, NOT seen in game; NEW FILES = full client restart; adverts.lua, adverts-words.lua = OctoScanner MIT)
- L2199: Ready-made layouts per class and spec (22 Dec 2026, NOT seen in game; NEW FILES = full client restart; layouts-ready.lua, powerbar.lua, cdm bar.fit)
- L2212: Layouts & Art area, save-first pop-up, pictures of saved screens (22 Dec 2026, NOT seen in game; new texture = full client restart; RL.Paint, RL.Shoot, RL.SaveFirst, L.Go)
- L2225: Shared screens (upload, filters, creators, stars) + mailbox takes one mail only (22 Dec 2026, NOT seen in game; new file = full client restart; needs the ScreenDesk bot jar)
- L2239: Login froze: a loop that wrote to its own counter (22 Dec 2026, user: it loads; tests\loopvars.lua, libclient clock)
- L2248: Layouts & Art stopped, shared list never came (22 Dec 2026, NOT seen in game; ipairs((F())), OS.UserBusy, OS.SendFirst, OS.Why)
- L2257: Layout too small for the screen, layouts of every class (23 Dec 2026, NOT seen in game; pfUI.api.ScreenSize, RL.ForMe, RL.View)
- L2280: Combat text and BigWigs per layout, 36 layouts for everyone, frame leaks (23 Dec 2026, NOT seen in game; RL.TEXT, RL.GROUPS, Near, BW.Place, RL.VERSION)
- L2302: World boss timers, guild only (23 Dec 2026, NOT seen in game; new file = full client restart; BT.Killed, BT.Receive, BT.Window)
- L2310: Memory map, meter memory check, doubled raider (24 Dec 2026, NOT seen in game; PW.MapList, M.TooFull, update_full on a new unit)
- L2317: add-on check-up (/pfperf check, perf-checkup.lua), DucielPerf bundling switch, what its DLL tests showed
- L2333: 100-add simulator, crowded nameplates share redraws, macros come along with a new layout
- L2348: 1000-add open-world simulator (real time too), sleeping nameplates, faster combat line reading
- L2382: Same behaviour, less work: reused aura tables, frame counter, fewer setters and lookups (24 Dec 2026, NOT seen in game)
- L2400: First steps tutorial (modules/tutorial.lua), extras off after a reset too (24 Dec 2026, NOT seen in game)
- L2408: Folder UpsiUI or pfUI (folder.lua, settings move, two launcher repos), UpsiQuest, UpsiUI skin (24 Dec 2026, NOT seen in game)
- L2420: Forever, Forever Classic and Classic layouts, 32 of them on three pages; Classic = the GAME'S OWN frames, never copies (24-25 Dec 2026, NOT seen in game; new file = full client restart; layouts-forever.lua, spec.fv, FV.Dress)
- L2475: Classic layouts rearranged: one spell block, bags back on the gryphon bar, add-on buttons round the game's map, RL.Tidy (25 Dec 2026, NOT seen in game)
- L2490: Add-on buttons at the game's map: one round button and a neat block; the save-first window (25 Dec 2026, NOT seen in game)
- L2441: Delay my hits, combat text (24 Dec 2026, NOT seen in game; db.hitDelay, EV.HOLD, EV:Release)
- L2447: Big clean-up: what is made on first use, memory and login numbers, tests\waste.lua (24-25 Dec 2026, NOT seen in game)
- L2464: Threat window: number 1 never moves, info panel at the top (24 Dec 2026, NOT seen in game)
- L2468: Coffee button in the options window's header (25 Dec 2026, NOT seen in game; NEW FILE = full client restart; coffee.lua, same icon / words / link as OctoBG and DMorph)
- L2500: Click casting: pick spells and ranks (25 Dec 2026, user: "works", 2.0.1; pfUI.clickPicker, CC.Open, CC.Read, pfUI.uf.SpellText)
- L2510: Key Map: lights, extra bars, ranks; keys per layout (25 Dec 2026, NOT seen in game, released 2.0.5; pfUI.keys in api\api.lua: use pfUI.keys.For / .Action / .Set, never GetBindingKey / SetBinding directly; KM.scope, KM.Lights, KM.Live)
- L2555: Every text in Russian: api\translate.lua (pfUI.lang) translates when drawn; the packed language add-ons UpsiUI_ruRU + UpsiUI_ruRU_Texts (tools\MakeLangPack.pl), how to add texts and the next languages, docs\translate.md (25 Dec 2026; options seen in game, names and quest texts NOT)
- L2599: Chat translator: ondemand\UpsiUI_Translate, an add-on of its own (25 Dec 2026, NOT seen in game; tools\Link-OnDemand.ps1, tests\chattranslate.lua; NEVER write our server's address in this repo)
- L2606: Every other language is an add-on of its own inside ondemand\, linked by tools\Link-OnDemand.ps1 / "Add languages.bat" (25 Dec 2026, NOT seen in game)
- L2642: PvP layouts: 10 freestyle + 2 per spec (26 Dec 2026, NOT seen in game, released 2.1.0; NEW FILE = full client restart; layouts-pvp.lua, spec.pvp, FP.FRAMES, FV.AddPage)
- L2668: Inspect talents page: asks again, then one chat line with what is missing (27 Dec 2026, NOT seen in game, released 2.1.2)
- L2675: Combat text said ON and did nothing, combat log lines lost, Blizzard's text when picked (27 Dec 2026, NOT seen in game, released 2.1.3; CT.IsOn, CT:Wake, CT:GiveGameText, FlushCombatLog)
- L2690: Party gap slider (group:Gap), Enlighten Dummy hidden, why mobs have no nameplates in AV (27 Dec 2026, NOT seen in game, released 2.1.4)
- L2705: Two "Create Firestone" (L.twins), seals past the 32 buffs forgotten at Judgement (28 Dec 2026, NOT seen in game, released 2.1.4)
- L2717: Money line for area loot (AL.Gained, AL.Heard, AL.MoneyLine; 28 Dec 2026, NOT seen in game, released 2.1.5)
- L2725: Looted items in combat text: colour, icon, lowest quality (EV:Loot, db.lootColor / lootIcon / lootMin; 28 Dec 2026, NOT seen in game, released 2.1.6)
- L2732: Firestone again (who put it there: TW.Hand, L.Mine; the event comes BEFORE PlaceAction is over), quest mark beside the health bar (plates.questat, standard since 2.1.8), hidden frame brought back under its box (unlock.lua LayersBack) (28 Dec 2026, NOT seen in game, released 2.1.7 and 2.1.8); micro menu + bag bar in columns, main bag only (mb.Place, bar.Fill; released 2.1.9)
- L2752: ShaguScan's endless unit list (pfUI.shaguscanfix), fight recorder: shared scripts once, every add-on's CPU + memory, PF.NoteFrames (28 Dec 2026, NOT seen in game, released 2.1.10); then swing timer exact attack speed, character window line, empty icons = "Not usable colour" opacity (29 Dec 2026, released 2.1.10)
- L2774: Marked mails: take / return / delete only the ticked ones (M.Follow, M.Touch, M.DoMarked; 29 Dec 2026, NOT seen in game, released 2.1.11)
- L2781: Separate pfQuest beside UpsiUI: asked about although others need it, /pfmem says whose it is (NeededBy in addoncompat.lua; 29 Dec 2026, NOT seen in game, released 2.1.11)
- L2787: View distance above 777 = crash #132 near 0069C7xx, warning + one-click fix (PC.TooFar / FixFar / WarnFar in perf-pc.lua; 29 Dec 2026, NOT seen in game, released 2.1.12)
- L2793: Profession window error skillOffset nil (TradeSkillListScrollFrame.offset in turtle-wow.lua; 29 Dec 2026, NOT seen in game, released 2.1.13)
- L2797: Chat starting halfway up: empty messages dropped (pfUI.chat.Readable, /pfchat; 29 Dec 2026, cause not confirmed, released 2.1.13)
- L2802: Hungarian: vibraloop's quests, UpsiUI's own texts, chat translator, lists still open (lang\huHU, env\octo7_huHU.lua, TL.NAMESEN, tools\QuestTsv.pl, MakeLangPack.pl huHU own, tests\hungarian.lua; 30 Dec 2026, NOT seen in game, released 2.2.0)
- L2818: Postie beside UpsiUI: our mailbox steps aside, Octo Installer row by SHA-256, what of its code we may use (MAILERS in api\api.lua; 30 Dec 2026, stepping aside NOT seen in game, released 2.2.0)
- L2825: Mail history + C.O.D. rules from Postie by Apollyx: the agreed credit word for word, H.Install, H.Check, H.MayPay (modules\mail-history.lua; 30 Dec 2026, NOT seen in game, released 2.3.0; NEW FILE = full client restart)
- L2838: Chat squashed into the top of its box, the real cause: the game's UIParent_ManageFramePositions moved ChatFrame1 (chat.lua wraps, pfUI.chat.FixSize; 30 Dec 2026, NOT seen in game, released 2.3.1)
- L2846: Boats / NPC rides on the flight bar (FL.Ride, pfUI_cache.flightrides), your own name in item counts (tooltip.lua AddAlts own) (30 Dec 2026, NOT seen in game, released 2.3.1)
- L2853: Home > "No flashing or moving": N.Calm() stops NEW marks, glows, lights, flames; everything new that moves in the options must ask it (30 Dec 2026, NOT seen in game, released 2.3.1)
- L2857: Friend groups in the friends list (pfUI.friendgroups in modules\socialmod.lua, C.friendgroups.enable; 30 Dec 2026, NOT seen in game, released 2.3.1)
- L2863: Header: online number every minute, real server time from .server info (X.Reply, X.ServerTime; 30 Dec 2026, NOT seen in game, released 2.3.2)
- L2867: Nameplates "Overlap - no jumping": also drives SuperWoW's NameplateMotion + ClassicAPI's stacking bits (nameplates.Motion; 30 Dec 2026, NOT seen in game, released 2.3.2)
- L2872: Chat translator: our own DLL (~/tools/UpsiTranslate, Octo Installer 3.8.0), whispers + slang, quest goals in tooltips (pfUI.lang.shown; 30 Dec 2026, translator works in game, released 2.3.3)
- L2884: Totemic Recall: no destroyed lines or sounds, one alert sound at a time (libtotem.recalled); W.EndTyping before picking a key (31 Dec 2026, NOT seen in game, released 2.3.4)
- L2890: Combo points raised above the crest/dragon target-frame art (combopoints.lua MEDIUM -> HIGH strata; Wolfahrt; 31 Dec 2026, NOT seen in game, released 2.3.5)
- L2895: Proc check: a weapon proc's internal cooldown (procwatch.lua, pfUI.procwatch, /upsiproc; QoL card + NEW; lightweight, no per-fire list; Ire; 1 Jan 2027, NOT seen in game, released 2.4.0)
- L2905: OctoBG page for players without OctoBG (octobg-info.lua, pfUI.octobgInfo; red word O.TAGS / O.TAGTIPS; 1 Jan 2027, NOT seen in game, released 2.5.0)
- L2913: DLL pages in Quality of Life (dll-options.lua, dll-extras.lua: rings, minimap dots; O.TABROOM / O.TABDOOR; BigWigs colours + typed settings; 1 Jan 2027, NOT seen in game, released 2.5.0)
- L2931: Rare mob tracker (rares.lua + rares-options.lua, pfUI.rares; pfQuest DB as data, nameplate scan, map pins/arrow, /rares; Phase 2 realm-wide live timers over the bots = pfOS "rs" + LinkDesk, SERVER HALF DEPLOYED to Hetzner 1 Jan (rare_timers table + worker.py rs ingest/link-rares.txt + rebuilt wowchat.jar; round-trip tested); 1 Jan 2027, NOT seen in game, released 2.5.0)
- L2939: Damage meter: Power Overwhelming (51714) no longer inflates DPS (meters.lua M.Record friendly-fire guard; own-pet/self damage = ff + taken; Tom) + quest accept/decline keybind wired (octolazy.lua, Bindings.xml, JCriterio); 1 Jan 2027, NOT seen in game, released 2.5.0
- L2956: BigWigs own settings in Russian + Hungarian (env\octo8_*.lua, docs\bigwigs-texts.txt, tools\BigWigsTexts.pl after every BigWigs update, tests\bigwigs-words.lua; 1 Jan 2027, NOT seen in game, released 2.6.0)
- L2967: Proc check v2: damage procs caught (GetSpellInfo + PW.KNOWN/KNOWNNAME), self-cast buffs dropped, cooldown headline (PW.Verdict), redesigned window, Save + Compare setups (pfUI_cache.procwatch[char]); 1 Jan 2027, NOT seen in game, released 2.6.0 then 2.7.0
