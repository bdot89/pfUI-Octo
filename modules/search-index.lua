if UpsiUI_Skip then return end -- Made by tools\Make-SearchIndex.ps1 - do not edit. Every setting of the options window, for "Find a setting":
-- #P page key, title; #C card; #L UpsiUI's own category, page; else a setting's name and help.
pfUI.octoSearchIndex = [[
#P	straid	Raid Settings!
#C	
Raid Settings!	Everything that makes a 40-man run better, in one place. Pick what you want once: it is all set by itself when you go into a raid, and your own settings come back when you leave.
When you go into a raid	What Raid Settings! does for you inside a raid, and what each part saves.
#C	When you go into a raid
Use the recommended raid settings	Every part above on: lighter graphics in raids, UpsiQuest put away by itself, no clean-up mid-fight, the memory ceiling.
Nothing in raids	Raids look and load like everywhere else: no lighter graphics, UpsiQuest stays (the fight memory settings stay as they are).
Raid stress test (60 s)	See what it does for you: a pretend 40-man fight for a minute, then your FPS and memory in chat. Run it with the raid settings on and off.
#C	
Lighter graphics	Forty players casting at once: these effects cost the most frames. Set the moment you go in, no reload; your own settings come back when you leave.
#C	Lighter graphics
Lower effects in raids	Only while you are inside; leaving puts your own settings back.
Where	Nowhere: never lowered, your own settings everywhere.
Full screen glow	The bloom over the whole picture: one of the costliest effects.
Weather	Rain, snow and sand storms.
Fewer spell particles	Spell effects with fewer particles (40%).
Footstep dust	The little puffs under 40 pairs of feet.
Shorter view distance	Only lowered, never raised: inside a raid you rarely need to see far.
View distance in raids	With "Shorter view distance".
#C	
UpsiQuest in raids	UpsiQuest's quest database is the biggest part of UpsiUI's memory, and a raid never needs it.
#P	stdperf	DucielPerf
#C	
DucielPerf	Hapto's speed DLL for OctoWoW, part of Performance: its speed groups, and a button to its own window with every setting (its minimap button or /dperf open that too).
DucielPerf (faster game)	Hapto's DLL for OctoWoW: makes the game itself faster - loading, add-ons, the interface, raids, view distance - and fixes crashes. BigWigs needs it for its danger areas on the ground.
#C	DucielPerf (faster game)
Back to Performance	The rest of the Performance settings.
#P	weirdutils	WeirdUtils
#C	
WeirdUtils	Optional DLL (codeberg.org/MarcelineVQ/WeirdUtils), beside DucielPerf: minimap tracking, a big cursor, PNG screenshots, per-day logs, the heal text fix and world markers. Everything it does is set here.
Back to Performance	The rest of the Performance settings.
DucielPerf	DucielPerf's page.
What WeirdUtils brings	Each part and whether this game runs it.
World markers	Leader or assistant: place a marker at your target, or bind keys to place one where the mouse points. Everyone in the group with WeirdUtils sees them.
#C	World markers
Blue square: on my target	Puts the marker under your target.
On me	Puts the marker where you stand.
Remove	Takes this marker away.
Green triangle: on my target	Puts the marker under your target.
Purple diamond: on my target	Puts the marker under your target.
Red cross: on my target	Puts the marker under your target.
Yellow star: on my target	Puts the marker under your target.
Remove all markers	Takes every marker away.
Marker bar on screen	A small bar with the five marks: left-click = on you, right-click then click the ground = there, Shift-click = remove. Drag it to move it.
Lock the bar	It stays where it is (Move Frames still moves it).
#C	
Marker bar	How the marker bar looks and when it shows. Right-click it in Move Frames to come here.
#C	Marker bar
Show	Hover: faded out until the mouse is on it. In a group / Leading: hidden otherwise (Move Frames still shows it).
Faded to	On mouse-over: how much shows while the mouse is away. 0 = gone.
Mark size	Each mark's size in pixels.
Spacing	The gap between marks.
Scale	The whole bar.
Up and down	The marks in a column instead of a row.
Backdrop	The dark box behind the marks.
Remove-all button	The red button at the end that takes every marker away.
Bring the bar back	Switches it on and puts it at the top middle of the screen (or type /upsimarkbar reset).
Blue square at the mouse	Press the key with the mouse over the ground. Right-click the box to clear the key.
Green triangle at the mouse	Press the key with the mouse over the ground. Right-click the box to clear the key.
Purple diamond at the mouse	Press the key with the mouse over the ground. Right-click the box to clear the key.
Red cross at the mouse	Press the key with the mouse over the ground. Right-click the box to clear the key.
Yellow star at the mouse	Press the key with the mouse over the ground. Right-click the box to clear the key.
Remove all markers
#C	
Logs	With Log sessions the files go to Logs\<realm>\<character>\, one per day.
#C	Logs
Write the combat log	Turns the combat log file on (for log uploads).
Write the chat log
#P	stperf	Performance
#C	
Performance	Smoother fights and more frames: the game's memory clean-up kept out of fights, costly screen effects lowered in raids, and a way to measure what takes the time.
Raid stress test (60 s)	A pretend 40-man raid fight for a minute: the Demo's raid (40 players, a boss, casts, heals, damage), 40 mobs on OctoDoTs with 14 debuffs each (800 aura changes a second, adds dying and coming back), a raid's combat log (400 lines a second) to every add-on that listens (needs ClassicAPI; add-ons that save fights record it too), plus 40 characters, 50 adds and AoE on screen (target a mob first to make it the boss). Then says your FPS, worst frames, memory and OctoDoTs' share in chat. Click again to stop. Also /upsistress [seconds] [lite] (lite = no characters on screen).
Check my add-ons	Play for a minute, then see in plain words what each add-on costs you and which ones to look at. It can also wait for a stutter and tell you what caused it (/upsiperf stutter). Also /upsiperf check.
Open the live window	A window of its own (/upsiperf): FPS, memory, every script's time and memory like pfDebug, and each add-on's CPU and memory - safe to scan.
Memory map	Every add-on as a block, as big as the memory it uses: see at a glance what fills it up. Needs ClassicAPI. Also /upsiperf map.
Performance HUD	A small click-through text in a corner: FPS, latency, memory and the 5 busiest scripts right now, updated once a second. Move it in layout mode. Also /upsiperf hud.
Your PC	Read by the Octo Installer each time it opens (the game itself can't see your graphics card or Windows).
What slows your game	Checked each time this page opens: the game's settings, the DLLs, memory, and your PC (when the Installer has read it).
#C	What slows your game
Check again	Looks at everything again.
Tell me at login when something slows the game	One message after you log in when something here is red or yellow - again only when something new turns up.
#C	
One-click setup	Sets the game's side for your PC: graphics for your card, the fixes above, your screen's fastest rate, no blob shadows. Windows and your graphics card's app stay yours (the cards below).
#C	One-click setup
Set up everything for my PC	Changes the settings listed and restarts the graphics (a second of black). Keep it within 15 s or it all goes back by itself; "Go back to before" puts them back any time later.
#C	
Windows	The Octo Installer's Set up Windows button does Game Mode, recording, graphics chip and power for you - it asks first and can put them back.
Your monitor	Tell the game your screen's refresh rate (Hz). Many games stay at 60 Hz on a faster screen until it is set.
#C	Your monitor
Refresh rate	Your monitor's Hz. Only the rates the game offers for your screen are listed.
Vsync	On: no tearing, the game waits for the screen (frames = your Hz). Off: every frame it can make, a little less mouse delay - add the frame cap below so it doesn't run hotter than it needs.
Triple buffering	With vsync on: smoother when the frame rate dips under your Hz, a frame more delay.
G-Sync / FreeSync screen	The frame cap goes 3 under your Hz, so it stays inside the screen's own sync.
Apply	Sets them and restarts the graphics (a second of black). Not kept within 15 s = put back by itself.
Copy frame cap (Linux)	DXVK_FRAME_RATE=<n> %command% - paste into Steam's Launch Options (Lutris: System options > Environment variables, without %command%).
Copy frame cap (dxvk.conf)	d3d9.maxFrameRate = <n> - one line in dxvk.conf in the game folder (Windows and Linux; OctoLauncher's DXVK reads it).
#C	
Playing on Linux	For the game run through Wine, Proton or Lutris. The game can't tell, so switch it on yourself.
#C	Playing on Linux
I play on Linux (Wine / Proton)	Sets the parts ticked below and keeps your own values to put back when switched off.
No forced wait for the graphics card	gxFixLag 0. With it on, the game waits for the card to finish every frame (a little less mouse delay). Off = more frames, which matters most through DXVK / Wine.
Hardware mouse pointer	gxCursor 1. The pointer is drawn by your desktop, so it stays smooth even when the game's frame rate drops.
Lower effects in dungeons too, memory ceiling on	Raid graphics (Raid Settings! tab) also in 5-mans, and the memory ceiling: Wine and DXVK share the 32-bit game's room, so running out comes sooner.
Copy launch option	Steam's Launch Options: the frame cap + Feral GameMode (only if you have gamemode installed; else take gamemoderun out).
#C	
DucielPerf (faster game)	Hapto's DLL that makes the game itself faster.
#C	DucielPerf (faster game)
DucielPerf settings	Its switches, its window and how to get it: the DucielPerf tab.
#C	
Smooth fights	The game cleans its Lua memory all at once and the picture stops while it does: kept out of fights here.
#C	Smooth fights
No memory clean-up during fights	The clean-up waits until the fight is over instead of hitching in the middle of a pull. With DucielPerf's "Raids and big pulls" on, DucielPerf does this instead (it also waits for your group).
Room for it	How much more memory a fight may use before the clean-up runs anyway.
Memory ceiling (stops out-of-memory crashes)	Lua lets its garbage pile up until memory doubles before cleaning. With UpsiQuest's database that can run the game out of memory (crash #132 in d3d9.dll). On: garbage may only grow by the room below, and never past the ceiling - in a fight too.
Room outside fights	How much garbage may pile up before a clean-up when you are not fighting. Smaller = less memory, a short hitch a little more often.
Ceiling	Lua memory never goes past this: at it, a clean-up runs at once, even in a fight.
Warn in chat above	When add-ons hold more than this (after a clean-up), one chat line says so and what helps - the game has 4 GB for everything, and running out crashes it ("Not enough memory"). 0 = never.
Clean up two seconds after a fight
Clean up after a loading screen
Clean up now	Runs the clean-up at once (a short hitch).
Game's own UI ticker 30 times a second	The game runs its fades, flashes, chat-frame mouse check, button pulses and battleground map dots every frame - the costliest script in /upsiperf. This runs them 30 times a second at their real speed. Off = every frame, as the game does.
Lighter world frame script	The game's world frame looks over its popups and breath bars every frame, work that only matters while the interface is hidden (Alt+Z, the map). On: only then. Off = as the game does.
#C	
Raid graphics	Lighter graphics in raids are on the Raid Settings! tab now, with UpsiQuest put away in raids.
#C	Raid graphics
Open Raid Settings!	Everything that is set by itself when you go into a raid.
#C	
Measure	ClassicAPI's profiler: CPU time of each add-on and of the busiest frames. Measuring itself costs a little, so switch it off after.
#P	stdlls	DLLs
#C	
DLLs	The small game files UpsiUI works with. All are optional; what is here should be up to date.
Your DLLs are out of date
#C	Your DLLs are out of date
Link to the Octo Installer	Shows its address: press Ctrl+C to copy it.
#C	
What is in your game
#C	What is in your game
Warn me about old DLLs	A box after you log in when one of your DLLs is older than the one this UpsiUI was made with. At most once a day.
#P	sttext	Text & fonts
#C	
Text & fonts	Every text of the UI: all at once, or one place at a time.
Ready-made	A whole look for every text in one click. As drawn = each part's own fonts.
#C	Ready-made
Clear
Crisp
Large
Strong
Storybook
As drawn
#C	
1  Where	Everything changes the whole UI. A place you change on its own keeps its own font, style and colour; its size is added to Everything's.
2  Font
#C	2  Font
More fonts	Every font UpsiUI knows, also those of other add-ons you have.
#C	
3  Style
4  Size and 3D colour
#C	4  Size and 3D colour
Bigger or smaller	Added to the size each text has, so big stays big and small stays small.
Shadow and 3D side	The colour of the shadow and of the 3D side. Black reads best; dark gold, red or blue look great on big text.
Reset this place	Back to how UpsiUI sets it.
Reset all text	Everything and every place back to how UpsiUI sets them.
#C	
Game fonts	The font every text starts from, and the texts the game draws itself. Changes after a reload; names and damage numbers after you log in again.
#C	Game fonts
Main font	Every text without a font of its own.
Main size
Names over heads	Drawn by the game.
Damage numbers	The game's own numbers over units. Invisible hides them.
Keep the game's own fonts	UpsiUI leaves every font as the game has it.
Font for my language	Picks a font that has your client language's letters.
#P	stgeneral	Scale, profiles and look
#C	
Scale, profiles and look	UI scale, named profiles for every character, and the character window's look.
What to translate	For playing in another language than English. UpsiUI itself always follows the language you pick; here you choose what else does.
#C	What to translate
The game's windows and messages	The game's own windows, buttons, tooltips, chat messages and red errors.
Names and spell texts	Names of items, spells, creatures, quests and zones, and what spells and items do.
Quest texts and talk	What quests, creatures and books say.
Other add-ons	The windows and messages of your other add-ons, as far as UpsiUI knows the words.
#C	
Options window	How this window itself looks (kept for your whole account).
#C	Options window
Octo mark behind the pages	The faint octopus emblem behind every page.
Sharp window look	The game's windows (spellbook, talents, character, quests, mail, vendors...) get a solid panel instead of a see-through one, a header with an emblem for each window, and sharp accent corners. Talents show the tree's painting and its name in the header. Off: UpsiUI's plain see-through panel.
Dark quest and gossip window	Quest and NPC talk windows get a dark page with light letters instead of the bright parchment. Shows the next time such a window opens.
Item's English name in tooltips	A small grey line under an item's tooltip with its English name, the one the auction house and other players use. Only with another language than English.
What / Why / How tips	Three short lines at the top of every page: what it changes, why you would, and how. Off: they show when the mouse is on How it works.
Tell me when a new version is out	A small window at every login while a newer UpsiUI is out (heard in your guild, group or on the realm): the OctoLauncher link, what to do, and what is new. Off: once a day while you are out of date. /octoupdate shows it any time.
Mark new options	After an update, options that are new glow gold and say NEW - on the setting, its card, its tab and its section - until you click them (or for 21 days). /upsinew lists them.
New features start on	Off (the usual): a feature added by an update starts switched off on characters that already had UpsiUI, so nothing changes until you turn it on. On: new features start on, as on a new install.
Show me what's new	Goes to the first option still marked NEW.
Mark all as seen	Takes every NEW mark away.
#C	
UI scale	How big everything on the screen is. Kept per character, and applied at every login.
#C	UI scale
Scale	Drag, or click the number and type one. .5 to 1.15. After a change a box asks to keep it; it goes back by itself after 15 s.
Pixel perfect
Small
Medium
Large
Fix missing letters	Letters gone from texts, or texts cut to '...'? This draws all text again. The screen goes black for a moment. Also /fixtext.
#C	
Profiles	Named profiles are kept for your whole account: save one here, load it on any other character.
#C	Profiles
Profile	Pick one, then Load, Save over it or Delete.
Load	This character takes the picked profile's settings (reloads).
Load parts...	Pick which parts of the profile you want: bars, unit frames, chat and so on.
Save	Your settings now go into the picked profile.
New profile	Saves your settings now under a new name.
Delete	Removes the picked profile for every character.
Share as text...	A string to give to someone else (Export builds it - large settings take a few seconds).
#C	
Character window	The character and inspect windows' look: a dark title shade with a thin line, your race's scenery behind the model and a square Enchants button. Off: UpsiUI's plain look. Takes a reload.
#C	Character window
New character window look
Move freely	Off: other windows open beside it, as in the game. On: it stays where you put it and others can open on top. Takes a reload.
#P	stmovers	Move anything
#C	
Move anything	Layout mode moves UpsiUI's frames. With Move anything the game's own frames - quest tracker, battleground score, raid warnings, error text, zone name, item link tooltip - and any frame of any add-on you pick get boxes too, with the same snapping, sizes and hiding. Game windows move when you drag them.
Layout mode	The same switch as in layout mode's top bar.
#C	Layout mode
Game frames get boxes in layout mode	Off keeps layout mode tidy. Their places, sizes and opacity stay either way.
Reload after layout mode	When you leave layout mode after moving a frame, the UI reloads, so every frame starts fresh in its new place. Nothing reloads when nothing moved.
Open layout mode	Move, size and hide frames.
Pick a frame	Point at any frame of any add-on and press Enter.
Find a box	Layout mode opens with this frame's box on top of the others and its nudge box on it - for a box hidden under other boxes.
#C	
Opacity	How see-through each frame is. Size and hiding are in layout mode (wheel, size box, Hide in the nudge box).
#C	Opacity
Quest Tracker
Quest Timers
Battleground Score
Raid Warnings
Error Text
Zone Name
Subzone Name
Item Link Tooltip
Follow Text
GM Ticket
Zone Map
Capture Bar
#C	
Picked frames	Frames of other add-ons you made movable.
#C	Picked frames
Frame name	The exact frame name (case sensitive), then Enter. /moveany <name> does the same.
#C	
Game windows	Character, spellbook, quest log, talents, trainers, vendors, mail and more.
#C	Game windows
Drag to move game windows	They open where you left them from then on.
#P	stlook	UI look
#C	
UI look	The skin round this window and its colours, as in OctoOps' settings. The cog at the top right opens this page. Every change shows at once.
Skin	The frame round the options window.
Profiles	Ready-made colours. Click one to use it.
Pick any colour	Drag the colour, its strength and brightness; every shade follows.
Every shade it uses	Point at one to see where it is used.
My profiles	Click to use one. Right-click removes it.
Glow on new things	How NEW options light up until you click them. Click a style to use it.
Glow colour	The NEW marks' colour. Match my colours = the window's accent.
Movement	How fast, how big and how bright the glows are.
#C	Movement
Speed	How fast the glows move.
Size	How far the glows reach.
Intensity	How bright the glows are.
Show demo	Lights the buttons at the top of this window for six seconds.
#C	
This window's text	Bigger letters in this window and UpsiUI's other windows, without making the windows bigger. Good when Window Scale is low to fit your screen.
#C	This window's text
Text size	How big the words in UpsiUI's windows are. The windows stay the same size.
Text of the whole UI	Fonts, style, size and colour of everything else: Text & fonts.
#C	
All windows	Every window below at once.
#C	All windows
Every window	Bigger or smaller, all of UpsiUI's windows.
#C	
Each window	One window at a time, on top of Every window. It shows the next time the window opens (or at once if it is open).
#C	Each window
Bags	Your bags.
Bank	The bank window.
Auction house	UpsiUI's auction house.
Mailbox	UpsiUI's mailbox.
Loot	The loot window.
Loot history	What dropped and who got it.
OctoLoot	The loot browser.
Meter details	A meter's full breakdown.
Leaderboards	The realm leaderboards.
Talent planner	The talent planner.
Key map	The keyboard picture to bind keys on.
Key bindings	Every key binding in a list.
Add-ons	The add-on list.
Whispers	The whisper window.
OctoArcade	The minigames.
All back to 100%
#C	
Text colours	The colours of the words in this window. Right-click a colour: back to the profile's.
#C	Text colours
Titles
Text
Card names
Quiet text
Text back to the profile's colours
#P	artoverview	Art & frames
#C	
Art & frames	Every picture UpsiUI has, in one place: what there is, what you use, and a click to change it. Open takes you to the page that edits it.
Inventory	Each family of art: how many pictures, what is in use now, and Open to change it.
Your unit frames	The painted art every unit frame uses. Edit opens it on the Unit Frames page.
#P	artmarks	Raid marks
#C	
Raid marks	The eight marks (star, circle, diamond, triangle, moon, square, cross, skull) a leader puts on targets. Everything about how they look is on this page.
How it works	Why two steps: frames and nameplates are drawn by UpsiUI, so they change at a reload. The game draws the marks over heads and in its right-click menu from its own picture file, which can only be swapped before the game starts.
On nameplates	Where the mark sits on a nameplate and how big it is. Changes at once.
#C	On nameplates
Place
Size
Left / right
Up / down
Unit frames: mark on / off	Each unit frame's own raid mark is switched on beside its preview on Unit Frames.
#P	art	Art
#C	
Art	Pictures for the elite, rare and boss crests on unit frames, built-in media and button backgrounds. Raid marks have their own page.
Elite crests	The badge on a unit frame for elite, rare, rare elite and boss targets. Turn the badge on, or pick another one for a single frame, under Unit Frames > Painted art > Crest.
#C	Elite crests
Crest size	On the unit frames.
#C	
Custom media	pfUI-CustomMedia by Mr_Rosh (MIT) is built in. Every texture, font and gryphon menu in UpsiUI has these: long menus scroll and have a box to type a filter.
Button backgrounds	A picture behind every action button, or every bag slot.
#C	Button backgrounds
Action buttons
Action buttons colour	The picture's colour and see-through-ness.
Bag slots
Bag slots colour	The picture's colour and see-through-ness.
#P	blizzui	Blizzard UI
#C	
Blizzard UI	The game's own frames - player and target, action bars, minimap, buffs, chat and the rest - instead of UpsiUI's, with everything UpsiUI adds (meters, combat text, gear sets, specs, nameplate extras...) still on. Blizzard's frames move in Move frames like UpsiUI's, and each UI layout keeps its own places. Changes at once, no reload; Esc menu > "UpsiUI: undo Blizzard" always goes back.
The whole UI	Every part at once. Switching to Blizzard's asks to be kept: not kept within 15 s, it goes back by itself.
#C	The whole UI
Everything Blizzard's	Every part to the game's own frames (kept only when you say so).
Everything UpsiUI's	Every part back to UpsiUI's frames.
Move frames	Boxes on every frame, Blizzard's too: drag them where you want them.
#C	
Each part	Ticked: the game's own frames for that part. The same switches sit at the top of each part's page.
#C	Each part
Blizzard's unit frames
Blizzard's cast bar
Blizzard's raid frames
Blizzard's action bars
Blizzard's minimap
Blizzard's buffs
Blizzard's world map
Blizzard's nameplates
Blizzard's bags
Blizzard's loot
Blizzard's chat
Blizzard's tooltip
Blizzard's panels
#P	abgeneral	Action bars
#C	
Action bars	Your action bars: their look, its colours, and how buttons behave. Each bar's layout and when it shows are on Bars; every button effect (hover, press, cooldown, glow, letters) on Buttons.
Look	A ready-made look for every bar (ideas from Masque's skins, ElvUI, Bartender and the game), then every part of it in your own colours. Parts the look in use does not have are dimmed. Picking another look starts from its own colours again.
#C	Look
Look: UpsiUI	UpsiUI's own: thin black borders on a bar backdrop.
Look: Clean	A soft shadow under each button, no bar backdrop (ElvUI's idea).
Look: Bold	Thick black frames, empty slots kept.
Look: Neon	A bright line with a coloured halo. Pick its colours under Look colours.
Look: Classic	Gold lines round whole icons.
Look: Minimal	One thin line in the UI's accent colour (Masque's Apathy idea).
Look: Pixel	A coloured line in a black outline (ElvUI's pixel borders).
Look: Zoomed	Big icons packed close together (Masque's Zoomed idea).
Look: Glossy	A shine on top and darker edges (Masque's gloss skins).
Look: Bevel	Raised frames: light on top, dark below.
Look: Metal	Metal frames; colour them copper, gold or cobalt (Masque's Entropy idea).
Look: Glass	See-through edges with a strong shine.
Look: Dark	Heavy dark frames with a light rim (retail's buttons).
Look: Game	The game's own button frame (Bartender's and Dominos' default).
Look	Click to pick a look for every bar: border, icon zoom, spacing, bar backdrops and empty slots change with it. Its colours are below.
Outline	The thin line round the border (Pixel, Metal, Dark).
Gloss	The shine over the top of the icon. Its opacity is how strong it is.
Inner shade	The dark inner edges over the icon.
Game frame	The game's own button frame (Game look).
Bar backdrop	Behind a whole bar, on bars with Background on (Bars page).
Border: class colour	The border in your class colour.
Glow: class colour	The halo / shadow in your class colour.
Glow / shadow size	0 = none.
Spacing, every bar	The space between buttons on all bars (one bar: Bars page).
Reset to the look's own colours	Every colour and size of the look back to what the look in use came with.
#C	
Behaviour
#C	Behaviour
Cast on key down	Actions go off when the key goes down, not when it comes back up.
Lock the bars	Buttons cannot be dragged off.
Shift-drag always	Shift lets you drag a button even when the bars are locked.
Reagent count	How many reagents you carry, on spells that use them.
Self-cast: Alt	Hold Alt to cast on yourself.
Self-cast: right-click	Right-click casts on yourself.
Spells in macros	Macros show the cooldown, range and icon of the spell they cast.
Pet autocast mark	The mark on pet abilities that cast by themselves.
#P	abbars	Bars
#C	
Bars	Pick a bar, then its layout, when it shows, and its text. Move frames (top) moves the bars.
Layout
#C	Layout
Buttons	How many buttons this bar has. Rows and columns changes to fit.
Rows and columns	How the buttons are laid out: columns x rows. Only the shapes that fit this bar's number of buttons are listed.
Button size
Spacing	Space between the buttons.
Scale	The whole bar bigger or smaller.
Opacity
Background	A backdrop behind the bar (its colour: General > Look colours).
Empty slots	Show buttons with nothing on them.
Pageable	This bar changes with the action bar page.
Match all bars to this one	Every other bar that is on gets this bar's button size, spacing and scale, so bars with the same buttons are the same size. Each stays where it is. One bar at a time: Move frames, click a bar, Match size...
#C	
Visibility	When the bar shows. All the rules have to agree.
#C	Visibility
Combat
Pet
Target
Stealth
Fade out on mouse-off	The bar fades after a moment without the mouse over it.
Show in combat	While fading out: full again as soon as you fight.
Fade after
Fade to	0 = gone. Higher keeps a faint bar.
#C	
Text
#C	Text
Key	The key bound to each button.
Macro name
Count	Items and charges left.
#C	
Micro menu & bag bar	The game's menu buttons and your bags as two small bars. Hidden ones come back here (or Layout Mode's hidden frames list).
#C	Micro menu & bag bar
Micro menu shows	Mouse-over: faded until the mouse is on it.
Bag bar shows	Mouse-over: faded until the mouse is on it.
Micro menu faded to	How see-through it is away from the mouse (mouse-over only).
Bag bar faded to	How see-through it is away from the mouse (mouse-over only).
Micro menu buttons per row	All the way to the left: one column, top to bottom. 4 makes two rows.
Bag bar buttons per row	All the way to the left: one column, top to bottom. 3 makes two rows.
Bags on the bag bar	The bags left out are still open with the others, they only have no button here.
Micro menu look	Flat: small one-colour icons in a row. Takes a reload.
Flat icon size	Takes a reload.
Durability beside flat icons	How worn your worst piece of gear is. Takes a reload.
Micro menu on	Takes a reload.
Bag bar on	Takes a reload.
#P	abbuttons	Buttons
#C	
Buttons	Everything about a button. Pick a group with the tabs under the sample: its look, hover and press, cooldowns, proc glow or letters. Click a part of the sample button to jump to it; the Test buttons play an effect on the sample or on your own bars.
Button	The look round every button, the icon, and what fills an empty slot. Ready-made looks: General.
#C	Button
Border
Empty slot fill	Behind the icon: shows in empty slots.
Icon zoom	Cuts the icon's edges: 0 = the whole picture.
Border thickness	0 = no border line.
Border colour	The line round each button.
Glow / shadow	The soft halo or shadow outside.
Slot colour
Slot: class colour
#C	
Hover and press	Hover: the mouse is over a button. Press: it is held down, by mouse or key.
#C	Hover and press
Hover look
Press look
Hover border	Thickness for Border only.
Press border	Thickness for Border only.
Hover colour
Hover: class colour
Press colour
Press: class colour
#C	
Press animation
#C	Press animation
Press animation	Plays over the icon as the action goes off.
Animate on
Animate hidden bars	The press animation shows even on bars that are faded out.
#C	
Cooldown swipe	The dark part over a button cooling down.
#C	Cooldown swipe
Swipe
Hide cooldowns shorter than	No swipe or number on short ones, like the global cooldown.
Swipe colour
Edge colour	The bright line where the swipe ends.
Edge line	A bright line where the swipe ends.
Swipe the other way	The dark part grows as the cooldown runs out (with ClassicAPI).
Edge: class colour
#C	
Countdown number	The seconds counting down on every cooldown.
#C	Countdown number
Format	How the time left is written.
Where on the button	New cooldowns use it; ones running keep their spot.
Number size
Seconds	Seconds left.
Last 5 seconds	When it is nearly ready.
Minutes
Hours
Days
Tenths at the end	Shows 4.2 instead of 4 in the last 5 seconds.
Grow at the end	The number gets bigger in the last 5 seconds.
Size from the button	The number follows the button's size (never smaller than Number size).
#C	
Everywhere else	The same countdown on other icons: buffs, bags, the game's own windows and other add-ons. Takes a reload.
#C	Everywhere else
Number font
Number size	On UpsiUI's other icons.
Size in the game's windows
Size on other add-ons
In the game's windows	A countdown on the game's own icons.
On other add-ons	A countdown on icons of other add-ons.
On debuffs	Shows how long debuffs last.
No swipe on other add-ons	Hides the turning shade there; the number stays.
#C	
When it is ready	An effect on the button the moment its cooldown ends.
#C	When it is ready
Effect
Sound
Only after cooldowns of	Shorter cooldowns end quietly.
Effect colour
Try it on my bars
#C	
Proc glow	Lights a button when it is worth pressing now.
#C	Proc glow
Glow	How a button lights up. Test: Proc glow plays it on the sample.
Reactive abilities	Overpower, Revenge, Execute, Riposte, Counterattack, Mongoose Bite, Hammer of Wrath and Arcane Surge while usable. In a macro too.
Procs	Shadow Bolt during Shadow Trance (Nightfall).
Burst as it starts	A ring grows out of the button when the glow begins.
In your class colour	Instead of the colour below.
Glow colour
Speed	How fast it moves.
Lines	For Marching lines.
Thickness	For Marching lines and Circling sparks.
Your own spells	Spell names that glow while usable, separated by commas (for example: Arcane Surge, Victory Rush). A macro that casts one glows too.
#C	
Highlights	The icon changes colour when the action cannot be used right now.
#C	Highlights
Out of range
Out of mana
Not usable
Range colour
Mana colour
Not usable colour
#C	
Letters	The key, macro name and count on each button. The cooldown number is under Cooldowns.
#C	Letters
Font
Text inset	Moves the texts in from the button's edges.
Key size
Macro size
Count size
Key colour
Macro colour
Count colour
#C	
Equipped items	Items you wear, put on a bar (trinkets, weapons).
#C	Equipped items
Mark
Border	In the item's quality colour.
Mark equipped items
Tint colour
#P	abpaging	Paging
#C	
Paging	Switch the main bar's page with a key held down, in druid stealth, or by range (hunters).
Switch pages
#C	Switch pages
While Alt is held
While Shift is held
While Ctrl is held
In druid stealth	Prowling gives its own page.
Hunters: by range	Melee and ranged pages swap by distance.
#C	
Bars that page	These bars change with the main bar's page.
#C	Bars that page
Top bar
Left bar
Right bar
Vertical bar
Paging bar
Stance bar 1
Stance bar 2
Stance bar 3
Stance bar 4
#P	abgryphons	Gryphons
#C	
Gryphons	The art at the ends of the main bar: the game's gryphon, lion and dragons.
#C	Gryphons
Art	Each choice shows its picture.
Ends
Mirror	Turn the art round: it faces away from the bar.
Colour
Size	Or Shift + wheel over the art in the preview.
Left end at
Right end at
Left / right
Up / down
Move them	Move frames: drag each end anywhere on the screen.
Put back on the bar	Both ends back at the bar's ends (the places above).
#P	ctplates	Over nameplates
#C	
Over nameplates	Text set to "Nameplate" rises from the other unit's plate and follows it - and your team's damage can too.\n\nThe damage you deal rises from the enemy you hit (every enemy, not just your target), the damage you take from whoever hit you. Your damage starts that way; any message can (Messages page).\n\nA plate has to be on screen: enemy nameplates on (V), within nameplate range. With no plate the text goes to the fallback area. Works with UpsiUI's nameplates.\n\nTeammates: the damage your party deals rises from the plate of whoever they hit - smaller, in their class colour, in a column beside your own numbers. Your own damage is never shown twice, and teammates' text never goes to the screen areas.
Test on nameplates	A hit, a crit, a miss and a heal on every nameplate on screen.
Test combat text	For a minute, sample texts keep coming in every area and on every nameplate on screen (V shows enemy nameplates, Shift-V friendly ones). Click again to stop.
Plate off screen? Show it in a scrolling area	When the enemy's nameplate is not on your screen, the number scrolls in an area beside your character, so you never miss it (Basics > No plate showing picks the area).\nOff: the number stays at the plate, where you may not see it.
#C	Over nameplates
Heals too	Your heals on others: over their plate, or scrolling on screen.
Movement	How your numbers move away from the plate (hits, misses and heals together). Point at a name in the list to see what it does.
Text size	How big the numbers are.
Height above the plate	Where the numbers start.
Crits	How every crit looks, here and on screen.
Numbers on every enemy	Off: only your target's plate shows numbers.
Teammates' damage	Your party's damage too: smaller, in their class colour, beside yours.
#C	
Basics	Plates at login, and where text goes when there is no plate.
#C	Basics
Show plates when I log in	Switches the enemy plates on (V) - turn them off yourself (SCT - Damage did the same).
No plate showing	Where nameplate messages go when the unit has no plate.
#C	
Movement in detail	Hits, misses and heals each their own way, time, travel and feel.
#C	Movement in detail
Hits	How your hits move. The choices under the lists change to the ways it can go.
Misses	How Dodge, Parry, Resist and the like move.
Heals	How heals move.
Direction	Up, down, or up and down taking turns - for movements that rise or fall.
Side	Left, right, alternate, random, or damage one way and heals the other.
Straight or diagonal	Movements that rise or fall can slant left, right or to the side.
Height as it goes	Sideways movements can go level, at random heights, rising or falling.
Angle	How steep a diagonal is: 15 to 60 degrees.
Time on screen	How long each text stays.
Travel height	How far up the text travels.
Travel width	How far sideways the text can travel.
Random spread	Each text starts a little left or right at random, so they don't sit on top of each other.
Feel	How the movement feels: an even pace (classic), smooth, snappy (fast then gliding - easiest to read) or lazy.
#C	
Crits in detail	The crit look for every crit (letters, colour, flash, mark) is on the General tab.
#C	Crits in detail
Entrance	How a crit appears: slam in, pop, spring in, punch, heartbeat, jiggle... Point at a name to see what it does.
Crit size	How much bigger crits are than normal hits here.
Crit movement	The same as the hits here, staying in place, or any other movement.
Direction	Up, down, or up and down taking turns - for movements that rise or fall.
Side	Left, right, alternate, random, or damage one way and heals the other.
Straight or diagonal	Movements that rise or fall can slant left, right or to the side.
Height as it goes	Sideways movements can go level, at random heights, rising or falling.
Angle	How steep a diagonal is: 15 to 60 degrees.
#C	
Crits: own time and travel	Off: crits stay as long and travel as far as the hits here. On: the settings below are just for crits.
#C	Crits: own time and travel
Time on screen	How long a crit stays here ('Crits stay longer' on General still adds to it).
Travel height	How far up (or down) crits travel.
Travel width	How far sideways crits can travel.
#C	
Glow and crit colour	Just for this place. 'Same as all' follows Looks and letters. Each message's own colour is on Messages and sounds.
#C	Glow and crit colour
Glow	What gets a flash behind it here: nothing, crits, or every message.
Glow size	How big the flash is here.
Crit colour here	Crits here: as all crits, in their message's colour, or one colour of their own.
Own crit colour	The colour of crits here. Picking one switches it on.
#C	
Look in detail	Icons, your target bigger, and how other enemies' text looks.
#C	Look in detail
Spell icon	Show the spell icon on nameplate text, and on which side. (The scroll areas each have their own.)
Your target bigger by	Text on your target is this much bigger.
Other enemies' size	Text on enemies you are not targeting is this size.
Other enemies' opacity	Text on enemies you are not targeting is this see-through.
Most texts per plate	Yours and teammates' are counted apart.
#C	
Keep it tidy	Stops lots of numbers piling on top of each other.
#C	Keep it tidy
Stack lines	Fast hits in a straight movement (Vertical, Parabola, Sway, Wave, Zigzag) push the ones above them up a line, never on top of each other.
Add up the same attack	The same attack on the same enemy within the merge window (Text and filters) adds to the number already there: "1840 x3" instead of three lines.
Keep text on screen	Text of a nameplate at the screen edge stays inside the screen.
#C	
Teammates in detail	Whose damage, pets, misses, DoTs and extra names.
#C	Teammates in detail
Whose damage	A raid in a battleground is a lot of numbers - your party is the tidy choice.
Their pets too	Pets' damage as well.
Only on my target	Teammates' numbers only on the enemy you are targeting.
Their misses	Dodge, Parry, Resist... as words.
Their damage over time	Ticks of DoTs too - busy with several warlocks or priests.
Also these players	Names, comma separated - anyone, in your group or not, on any side.
#C	
Teammates' look	Colour, size and position of your team's numbers.
#C	Teammates' look
Class colours	Off: every teammate in the colour beside it.
Colour	The colour used when class colours are off.
Name of who hit	"512 Bob" - the teammate's name after the number.
Size	Of your own nameplate text size.
Opacity	How solid your team's numbers are.
Beside yours by	How far right of the middle of the plate their column is (negative: left).
#C	
Every movement explained	What each movement in the lists does (the same for hits, crits, areas and nameplates).
Every way to turn them	The choices under a movement: which of them show depends on the movement picked.
#P	ctareas	Scrolling areas
#C	
Scrolling areas	Places on the screen text scrolls in: Incoming, Outgoing, Messages - and areas of your own. Right-click one in the preview to pick what shows there.\n\nMove frames at the top shows the areas as blue boxes to drag and size. Each message type picks an area (Messages page) or the nameplate of the other unit.
Test combat text	For a minute, sample texts keep coming in every area and on every nameplate on screen (V shows enemy nameplates, Shift-V friendly ones). Click again to stop.
Test this area	A hit and a crit in the area picked above.
Remove this area	Healing, Extra and your own areas can go; their messages return to their usual places. Incoming, Outgoing and Messages always stay.
This area	Pick an area with the tabs above (or click it in the preview). Drag it in the preview to move it.
#C	This area
Name	What this area is called here and in Move Frames. Empty: its usual name.
Movement	The way the text travels: straight up, in an arc, sideways, bouncing... Point at a name in the list to see what it does.
Direction	Up, down, or up and down taking turns - for movements that rise or fall.
Side	Left, right, alternate, random, or damage one way and heals the other.
Straight or diagonal	Movements that rise or fall can slant left, right or to the side.
Height as it goes	Sideways movements can go level, at random heights, rising or falling.
Angle	How steep a diagonal is: 15 to 60 degrees.
Text size	How big the text is in this area.
Time on screen	How long each text stays.
Mob or player name	"Elder Mottled Boar: 133" here.
Spell name	"133 (Shoot)" here.
Crits	How every crit looks, here and over plates.
#C	
Movement in detail	How far the text travels and how the movement feels.
#C	Movement in detail
Travel height	How far up (or down) the text travels.
Travel width	How far sideways the text can travel.
Feel	How the movement feels: an even pace (classic), smooth, snappy (fast then gliding - easiest to read) or lazy.
#C	
Crits in detail	The crit look for every crit (letters, colour, flash, mark) is on the General tab.
#C	Crits in detail
Entrance	How a crit appears: slam in, pop, spring in, punch, heartbeat, jiggle... Point at a name to see what it does.
Crit size	How much bigger crits are than normal hits here.
Crit movement	The same as the hits here, staying in place, or any other movement.
Direction	Up, down, or up and down taking turns - for movements that rise or fall.
Side	Left, right, alternate, random, or damage one way and heals the other.
Straight or diagonal	Movements that rise or fall can slant left, right or to the side.
Height as it goes	Sideways movements can go level, at random heights, rising or falling.
Angle	How steep a diagonal is: 15 to 60 degrees.
#C	
Crits: own time and travel	Off: crits stay as long and travel as far as the hits here. On: the settings below are just for crits.
#C	Crits: own time and travel
Time on screen	How long a crit stays here ('Crits stay longer' on General still adds to it).
Travel height	How far up (or down) crits travel.
Travel width	How far sideways crits can travel.
#C	
Glow and crit colour	Just for this place. 'Same as all' follows Looks and letters. Each message's own colour is on Messages and sounds.
#C	Glow and crit colour
Glow	What gets a flash behind it here: nothing, crits, or every message.
Glow size	How big the flash is here.
Crit colour here	Crits here: as all crits, in their message's colour, or one colour of their own.
Own crit colour	The colour of crits here. Picking one switches it on.
#C	
Look in detail	Opacity, alignment, icon and letters of the text in this area.
#C	Look in detail
Opacity	How solid the text is. Lower = more see-through.
Text alignment	Line the texts up on the left, middle or right.
Spell icon	Show the spell icon, and on which side. Text on nameplates has its own: Nameplates > Look.
Font	Letters just for this area. 'Same as all' uses the one on General.
Outline	A dark edge just for this area.
#C	
Place	Where the area sits on screen. Easier: tick Move frames at the top and drag it.
#C	Place
X	From the middle of the screen.
Y	From the middle of the screen.
#C	
Every movement explained	What each movement in the lists does (the same for hits, crits, areas and nameplates).
Every way to turn them	The choices under a movement: which of them show depends on the movement picked.
#P	ctgeneral	Combat text
#C	
Combat text	Scrolling combat text in five screen areas you place - or rising from nameplates: your damage from the enemy you hit.\n\nEverything SCT and SCT - Damage showed (and Mik's Scrolling Battle Text, NameplateSCT, the game's own options over the years). Test combat text sends sample texts everywhere for a minute; Move frames shows the areas as blue boxes to drag and size.\n\nThe other combat text pages: Scroll areas (where and how text moves, how crits appear there), Nameplates (crits and teammates' damage too), Messages and sounds (what shows, its colour, where it comes from), Text and filters, Threat.
Test combat text	For a minute, sample texts keep coming in every area and on every nameplate on screen (V shows enemy nameplates, Shift-V friendly ones). Click again to stop.
Ready-made looks	Ready-made styles for all combat text: letters, how each area moves, how crits appear. Colours, messages and places stay as they are.
Letters, size and speed	The letters, size, outline and speed of every combat text. Areas can pick their own on Scroll areas.
#C	Letters, size and speed
Style	Blizzard numbers: the game's own damage-number look - its font, plain numbers, white melee and yellow spells, straight up, crits that pop - still placed and filtered by these pages.
Font	Shown in its own letters. Areas can pick their own on Scroll areas.
Outline	A dark edge around the letters makes them easier to read.
Text size	Every combat text this much bigger or smaller.
Speed	How fast all texts move: below 1 they stay longer, above 1 they pass quicker.
Delay my hits	Your damage, misses and heals show this much later, so the number lands with the swing instead of before it. 0 = at once. Damage over time is never held back.
Fade out over	The last part of a text's time it fades away in.
Most on screen	When more texts than this are showing, the oldest goes first.
Shadow	A soft shadow behind the letters.
Spell icons	The spell's icon next to its number.
Icon size	Next to the text, relative to its height.
#C	
Crit look	How crits appear and move in each place is on that place's tab: Scroll areas (each area) and Nameplates.
#C	Crit look
Show a crit	A crit in the Outgoing area and on your target's nameplate.
Pop	A little bigger with a short pop, no flash.
Loud	Thick gold numbers that slam in with a flash and a !
Clean	Just bigger, no flash.
Blizzard	The game's crit: the number pops and moves on.
Springy	Gold crits that spring in elastic, with a flash.
Crit font	A bold one stands out: Die Die Die, Londrina Solid, Squada One, Big Noodle Titling...
Crit outline	A dark edge around crit numbers.
Crits in their own colour	Instead of the message's colour.
Crit colour	The colour crits use when 'Crits in their own colour' is ticked.
Flash behind crits	A starburst in the crit's colour that flares and fades.
Only the number	No spell name, school or names on crits - shorter and punchier.
Flash size	How big the flash behind crits is.
Crits stay longer	Time on screen of a crit compared with a hit.
Mark crits	A sign beside crit numbers, like ! or *
#C	
Big messages	On the Messages page any message can be ticked big: it shows bigger, with the same flash.
#C	Big messages
Big size	How much bigger big messages are.
Flash behind big ones	The same flash crits get.
#C	
The game's own numbers	The ON / OFF switch swaps these for you; here they can be set one by one.
#C	The game's own numbers
Game damage numbers	The client's floating damage over targets (CombatDamage).
Game pet damage numbers	PetMeleeDamage.
Game healing numbers	SuperWoW's healing text (HealingText).
Game scrolling text over you	Blizzard's own combat text that floats over your character: heals you get ("+954"), damage you take. The same box as the game's Interface Options - Show Scrolling Combat Text.
#C	
Every movement explained	What each movement in the lists does (the same for hits, crits, areas and nameplates).
Every way to turn them	The choices under a movement: which of them show depends on the movement picked.
Every crit entrance explained	How each crit entrance looks.
#P	ctevents	Messages and sounds
#C	
Messages and sounds	Every kind of combat text: show it, its colour, where it comes from, always a crit, big, and a sound.\n\nTick to show a message. The swatch is its colour. Where it comes from: a screen area, or the nameplate of the other unit. Crit = always shown as a crit. Big = bigger with a flash so it stands out (Looks and letters > Big messages sets how much). Sound: picking one plays it.\n\nThe sound lists hold the game's alerts, gunshots and explosions, boss kill lines ("Die, insect!"), crowd cheers and victory horns, BigWigs' voices and four files of your own.
What shows	Tick a kind to show every message in it. The buttons above open each kind, message by message.
#C	What shows
Damage you take	Hits, misses and debuffs that land on you.
Healing, power and buffs you get	Heals, mana, rage and energy you get, and buffs you gain or lose.
Your damage	The damage you deal - from the enemy's nameplate or on screen.
Your healing	Heals you cast on others.
Alerts and warnings	Low health, low mana, combat start and end, procs, cooldowns ready.
Rewards	Honor, experience, reputation, loot and money.
#C	
Killing blows	How a kill of yours shows.
#C	Killing blows
Your killing blows	A skull beside the number that killed, or a line of its own in the Messages area.
#C	
Looted items	How items you loot show. Every change shows three samples.
#C	Looted items
Show items you loot	The same switch as "Items looted" in the list of messages below.
Name in the item's quality colour	Grey, white, green, blue, purple, as in your bags. Off = the colour picked for "Items looted".
Item icon beside the name	The item's picture, also when spell icons are switched off. Its side is the area's own setting.
Hide items below	Items below this quality are not shown. Most quest items are white. Off = every item shows.
Defaults	Every message type back to how it started (formats too).
#C	
Damage you take	Hits, misses and debuffs that land on you.
#C	Damage you take
Melee hits on you	A message type: on, colour, where it comes from, crit, big, sound.
Spell hits on you	A message type: on, colour, where it comes from, crit, big, sound.
Damage over time on you	A message type: on, colour, where it comes from, crit, big, sound.
Falling, lava, drowning...	A message type: on, colour, where it comes from, crit, big, sound.
Misses on you	A message type: on, colour, where it comes from, crit, big, sound.
You dodge	A message type: on, colour, where it comes from, crit, big, sound.
You parry	A message type: on, colour, where it comes from, crit, big, sound.
You block	A message type: on, colour, where it comes from, crit, big, sound.
You resist	A message type: on, colour, where it comes from, crit, big, sound.
You absorb	A message type: on, colour, where it comes from, crit, big, sound.
Immune, evade, deflect, reflect	A message type: on, colour, where it comes from, crit, big, sound.
Debuffs on you	A message type: on, colour, where it comes from, crit, big, sound.
Debuffs fading	A message type: on, colour, where it comes from, crit, big, sound.
Your cast interrupted	A message type: on, colour, where it comes from, crit, big, sound.
#C	
Healing, power and buffs you get	Heals, mana, rage and energy you get, and buffs you gain or lose.
#C	Healing, power and buffs you get
Heals on you	A message type: on, colour, where it comes from, crit, big, sound.
Heals over time on you	A message type: on, colour, where it comes from, crit, big, sound.
Your heals on yourself	A message type: on, colour, where it comes from, crit, big, sound.
Mana, rage, energy gains	A message type: on, colour, where it comes from, crit, big, sound.
Buffs gained	A message type: on, colour, where it comes from, crit, big, sound.
Buffs fading	A message type: on, colour, where it comes from, crit, big, sound.
Entering combat	A message type: on, colour, where it comes from, crit, big, sound.
Leaving combat	A message type: on, colour, where it comes from, crit, big, sound.
#C	
Your damage	The damage you deal - from the enemy's nameplate or on screen.
#C	Your damage
Your melee and Auto Shot	A message type: on, colour, where it comes from, crit, big, sound.
Your spells	A message type: on, colour, where it comes from, crit, big, sound.
Your damage over time	A message type: on, colour, where it comes from, crit, big, sound.
Your pet's damage	A message type: on, colour, where it comes from, crit, big, sound.
Your totems' damage (Searing, Magma...)	A message type: on, colour, where it comes from, crit, big, sound.
Your damage shields (Thorns...)	A message type: on, colour, where it comes from, crit, big, sound.
Your misses (dodge, parry, resist...)	A message type: on, colour, where it comes from, crit, big, sound.
You interrupt someone	A message type: on, colour, where it comes from, crit, big, sound.
Killing blows	A message type: on, colour, where it comes from, crit, big, sound.
#C	
Your healing	Heals you cast on others.
#C	Your healing
Your heals on others	A message type: on, colour, where it comes from, crit, big, sound.
Your heals over time on others	A message type: on, colour, where it comes from, crit, big, sound.
Your dispels	A message type: on, colour, where it comes from, crit, big, sound.
#C	
Alerts and warnings	Low health, low mana, combat start and end, procs, cooldowns ready.
#C	Alerts and warnings
Low health	A message type: on, colour, where it comes from, crit, big, sound.
Low mana	A message type: on, colour, where it comes from, crit, big, sound.
Combo points	A message type: on, colour, where it comes from, crit, big, sound.
Reactive skills and procs (Overpower, Revenge, Kill Command...)	A message type: on, colour, where it comes from, crit, big, sound.
Extra attacks (Windfury...)	A message type: on, colour, where it comes from, crit, big, sound.
Procs (your list)	A message type: on, colour, where it comes from, crit, big, sound.
Your cooldowns ready again	A message type: on, colour, where it comes from, crit, big, sound.
#C	
Rewards	Honor, experience, reputation, loot and money.
#C	Rewards
Honor	A message type: on, colour, where it comes from, crit, big, sound.
Reputation	A message type: on, colour, where it comes from, crit, big, sound.
Skill gains	A message type: on, colour, where it comes from, crit, big, sound.
Experience	A message type: on, colour, where it comes from, crit, big, sound.
Money looted	A message type: on, colour, where it comes from, crit, big, sound.
Items looted	A message type: on, colour, where it comes from, crit, big, sound.
#C	
Warnings	Big text when your health or mana gets low.
#C	Warnings
Low health under	A warning when your health drops below this.
Low mana under	A warning when your mana drops below this.
#C	
Sounds	Sounds for killing blows and big crits. Picking a sound plays it.
#C	Sounds
Killing blow	Plays when you get a killing blow.
Crit sound	Plays on crits at least as big as the number beside it.
...for crits from	Your crits at least this big (0 = off).
Huge crit sound	Plays on crits at least as big as the number beside it (instead of the crit sound).
...for huge crits from	0 = off. Wins over the crit sound.
#C	
Your own sounds	Put .wav or .mp3 files in Interface\AddOns\UpsiUI (or pfUI)\img\sct\sounds\custom\ and type their names here (finishhim.mp3). New files are read when the game starts, not on /reload.
#C	Your own sounds
Your sound 1
Your sound 2
Your sound 3
Your sound 4
Play 1
Play 2
Play 3
Play 4
#P	ctfilters	Text and filters
#C	
Text and filters	What every text says, what is left out, which buffs are procs, and each message's wording.\n\nFormats: %a amount, %s spell, buff, item or other thing, %n the other unit's name, %t the kind (Dodge, Fire, Rage, Falling...). Spell names and names are added by themselves when the format leaves them out and their boxes under What the texts say are ticked. Press Enter to save; empty = the original.\n\nLists: names separated by commas, as the game spells them. Press Enter to save.
The main ones	Less clutter in one click each. The detail is behind the buttons above.
#C	The main ones
Hide damage procs	Weapon enchants and item procs (Fire Strike, Lightning Strike...) are not shown. Your melee and your own spells still are.
Only damage on my target	Your damage to anyone else is not shown (SCT - Damage).
Merge hits	Several hits of one spell within a moment become one text with the total and "x3".
Short numbers	12.3k, 1.2m.
Spell names	"2468 (Shadow Bolt)". One area can differ: right-click it in the preview.
Mob and player names	"Elder Mottled Boar: 512" in the scrolling areas (nameplates already show who). One area can differ: right-click it in the preview.
#C	
Spells left out	Spells whose numbers you never want to see. Click one you saw lately, or type names.
#C	Spells left out
Hidden spells	Never shown as damage, heals or misses - yours or done to you. Names separated by commas, as the game spells them. Also: /sct hide Fire Strike, /sct show Fire Strike.
Procs still shown	With "Hide damage procs" on, these procs still show (e.g. Seal of Command's Judgement, a proc you want to watch).
Show every spell again	Empties the hidden spells list.
#C	
What the texts say	What is written next to the numbers.
#C	What the texts say
Damage school	"<Fire>" after spell damage.
Colour spells by school	Fire orange, frost blue, shadow purple... instead of the message colour.
Healer names	"+1300 (Healbot)" on heals you get.
Resisted, blocked, absorbed	"-300 (120 resisted)".
Glancing ~ and crushing ^	A ~ after glancing hits and a ^ after crushing ones.
Overheal (estimated)	"+1300 {400}" - from your health before the heal; may be off by a tick.
Your heals on yourself	Show heals you cast on yourself.
#C	
Numbers
#C	Numbers
Thousands separators	12,345 (when not shortened).
Long spell names	Shorten long spell names so texts stay small.
Letters kept	How many letters are kept when names are cut.
#C	
Less clutter	Hide or shrink the small stuff so the numbers that matter stand out.
#C	Less clutter
Hide small hits	Hide hits under "Small hits below" instead of shrinking them.
Regeneration ticks	Energy, rage and mana regeneration as power gains (SCT's "all power").
Power gains when full	Show mana, rage or energy gains even when you are already full.
#C	
Thresholds
#C	Thresholds
Merge window	Hits this close together are added up into one number.
Power gains every	Mana, rage and energy gains add up and show once per this many seconds (0 = each).
Smallest damage shown	Hits below this are not shown at all (0 = all).
Smallest heal shown	Heals smaller than this are not shown (0 = all).
Smallest power gain	Mana, rage or energy gains smaller than this are not shown.
Small hits below	Smaller text for hits under this amount (0 = off).
Small hit size	How small the small hits are.
#C	
Buffs, procs and cooldowns	Lists of names, separated by commas, as the game spells them. Press Enter to save.
#C	Buffs, procs and cooldowns
Proc buffs	These buffs show as a proc alert ("Clearcasting!", Messages area) instead of a plain buff.
Hidden auras	Never shown as gained or fading (long buffs, auras you do not care about).
Never say ready	Cooldowns that never announce they are ready.
Ready: cooldowns from	Only spells with a cooldown this long say when they are ready.
#C	
Formats: damage you take	The wording of each message. %a = amount, %s = spell, %n = name, %t = kind. Empty = the original.
#C	Formats: damage you take
Melee hits on you
Spell hits on you
Damage over time on you
Falling, lava, drowning...
Misses on you
You dodge
You parry
You block
You resist
You absorb
Immune, evade, deflect, reflect
Debuffs on you
Debuffs fading
Your cast interrupted
#C	
Formats: healing, power and buffs you get	The wording of each message. %a = amount, %s = spell, %n = name, %t = kind. Empty = the original.
#C	Formats: healing, power and buffs you get
Heals on you
Heals over time on you
Your heals on yourself
Mana, rage, energy gains
Buffs gained
Buffs fading
Entering combat
Leaving combat
#C	
Formats: your damage	The wording of each message. %a = amount, %s = spell, %n = name, %t = kind. Empty = the original.
#C	Formats: your damage
Your melee and Auto Shot
Your spells
Your damage over time
Your pet's damage
Your totems' damage (Searing, Magma...)
Your damage shields (Thorns...)
Your misses (dodge, parry, resist...)
You interrupt someone
Killing blows
#C	
Formats: your healing	The wording of each message. %a = amount, %s = spell, %n = name, %t = kind. Empty = the original.
#C	Formats: your healing
Your heals on others
Your heals over time on others
Your dispels
#C	
Formats: alerts and warnings	The wording of each message. %a = amount, %s = spell, %n = name, %t = kind. Empty = the original.
#C	Formats: alerts and warnings
Low health
Low mana
Combo points
Reactive skills and procs (Overpower, Revenge, Kill Command...)
Extra attacks (Windfury...)
Procs (your list)
Your cooldowns ready again
#C	
Formats: rewards	The wording of each message. %a = amount, %s = spell, %n = name, %t = kind. Empty = the original.
#C	Formats: rewards
Honor
Reputation
Skill gains
Experience
Money looted
Items looted
#P	npgeneral	Nameplates
#C	
Nameplates	Plater's ideas on UpsiUI's nameplates: aggro colours that flip for tanks, sizes per kind of unit, target arrows, a Plater cast bar that says who interrupted, execute range, plates that fade out of range. The art is UpsiUI's own.
Target	Show this plate and its own options beside it (Enemy NPCs).
Enemy NPC	Show this plate and its own options beside it (Enemy NPCs).
Enemy player	Show this plate and its own options beside it (Enemy players).
Friendly NPC	Show this plate and its own options beside it (Friendly NPCs).
Friendly player	Show this plate and its own options beside it (Friendly players).
Rare / quest	Show this plate and its own options beside it (Enemy NPCs).
Texture	A bar texture for this kind only.
Colour	As every plate: threat / UpsiUI colours. When none: yours when no threat, NPC or quest colour applies. Always: yours over everything.
My colour	Used when Colour above is Mine when none / Mine always.
Solid	How solid these plates are when not your target.
Reset this kind	Everything for this kind back to as every plate.
Show	Cast bars on this kind.
Your target	Opens its settings.
Health bar and text	Opens its settings.
Size of every kind	Opens its settings.
Cast bar	Opens its settings.
Class and name colours	Opens its settings.
Basics	How big plates are and how high they sit. Everything else is on the other pages.
#C	Basics
Width
Height
Raise plates by	Moves every plate up (or down) from where the game puts it.
Keep target's plate on screen	Your target's plate stays at the edge of the screen instead of going off it. For huge bosses like Onyxia or Ragnaros whose plate sits above the top.
#C	
Names and marks over friends	The game draws names and raid marks inside the 3D world: huge up close, cut off by walls and weapons. These are drawn by UpsiUI instead, for everyone in nameplate range.
#C	Names and marks over friends
Clean names and marks	Friends show only a class-coloured name with the raid mark above it: always one size, always in front. No bar, and clicks go to the character as before.
Mark size
Name size
#C	
#C	Show
Enemies	Nameplates on hostile units at login (V turns them on and off in game).
Friends	Nameplates on friendly units at login (Shift-V in game).
Overlap - no jumping (stacking off)	Plates cross over each other smoothly instead of jumping apart to make room. Best with many targets.
Totems as icons	A totem shows its icon instead of a bar.
Guild names	The guild under a player's name.
#C	
Name only (no bar) on	These show just their name and level.
#C	Name only (no bar) on
Enemy NPCs
Enemy players
Neutral NPCs
Friendly NPCs
Friendly players
Critters
Totems
Still a bar when hurt	A unit that has lost health keeps its bar.
Still a bar on the target
#C	
Smoothness	Your target, casting plates and plates that are moving always redraw on every frame.
#C	Smoothness
Other plates redraw	How often a calm plate redraws, per second. Lower = more frames per second in big pulls; 60 = every frame. With more than 30 plates up they take turns.
#C	
Clicks
#C	Clicks
Click through	Plates ignore the mouse.
Right-click turns the camera	Hold right-click on a plate to turn; a quick click targets and attacks.
Quick click under	How short a right-click must be to count as a click.
#C	
Looks	Ready-made styles: bar texture, border skin, sizes, text and target marker in one click.
Size by kind	% of the health bar's width and height; plates grow and shrink smoothly.
#C	Size by kind
Enemy NPCs
Enemy players
Friendly NPCs
Friendly players
Out of combat	Plates shrink to this while you are not fighting.
Keep every kind the same size	Moving one of the four sizes above moves the others with it.
Match all sizes	Every kind of plate takes the size of the one you changed last (enemy NPCs if you have not changed one).
#C	
Letters	The font and outline of every text on plates.
#C	Letters
Font	The letters of names and numbers on plates.
Outline
Unit frame font	Use UpsiUI's unit frame font when no font is picked above.
#C	
Name	Click a swatch for the colour wheel.
#C	Name
Size	0 = UpsiUI's font size.
Line up	Left keeps every name starting at the same spot.\n(behind the "..." on Size)
Left / right	Or drag the name in the preview.\n(behind the "..." on Size)
Up / down	(behind the "..." on Size)
Longest name	Letters at most; a longer name is shortened. 0 = any length.
Too long	How a longer name is shortened.
My own colour	Off: white, orange in a fight, class colours as set on Colours. The swatch is the colour.
Name colour
#C	
Level
#C	Level
My own colour	Off: the game's difficulty colour. The swatch is the colour.
Level colour
Left / right	Or drag the level in the preview.\n(behind the "..." on My own colour)
Up / down	(behind the "..." on My own colour)
#C	
Health bar
#C	Health bar
Texture	The fill of the health and cast bars. The Octo ones are UpsiUI's own art. The swatch: the colour behind the bars (the empty part).
Background	Behind the bars (the empty part).
Gap under the name	Space between the name and the bar.\n(behind the "..." on Texture)
Upright bar	The health bar fills from the bottom up.\n(behind the "..." on Texture)
#C	
Border	The thin border round the bars, and the skin around that.
#C	Border
Border skin	The edge around the health and cast bars.
My own skin colour	Off: each border skin's own colour (black, accent, gold...). The swatch is the colour.
Skin colour
My own border colour	Off: UpsiUI's black, or its target / combat state colours. The swatch is the colour.
Border colour	The thin border round the health and cast bars.
#C	
Health text
#C	Health text
Shows	What the health text says, or Nothing to hide it.
Place
Size	0 = a bit smaller than the name. The swatch is the text's colour.
Health text colour
Left / right	Or drag it in the preview.\n(behind the "..." on Size)
Up / down	(behind the "..." on Size)
#P	npthreat	Threat and colours
#C	
Threat and colours	Damage and healers: red = the mob is on you, orange = you are about to pull it off the tank (your target, from the server's threat numbers), purple = it is on someone else. Tanks: blue = it is on you, orange = someone is about to pull it, purple = another tank has it, red = it is loose on someone else. Needs SuperWoW for plates other than your target.
Classic pfUI colours	Bars coloured like the old pfUI: red / yellow / green by reaction, class colours on players. Turns off the threat colours and the aggro glow. NPC and quest colours stay.
Octo threat colours	Back to UpsiUI's threat colours (as they were before Classic pfUI colours).
Target	Show this plate (Enemy NPCs).
Enemy NPC	Show this plate (Enemy NPCs).
Enemy player	Show this plate (Enemy players).
Friendly NPC	Show this plate (Friendly NPCs).
Friendly player	Show this plate (Friendly players).
Rare / quest	Show this plate (Enemy NPCs).
Bar colours come from	Threat: the colours below, from the server's threat numbers. UpsiUI combat state: UpsiUI's own colours for who the mob attacks, casting and stunned (Border colours card at the bottom). Execute, NPC and quest colours work with both.
#C	Bar colours come from
Colour the bars by	Pick UpsiUI combat state to use the Attacking you / others / no one / Casting colours at the bottom of this page (SuperWoW).
#C	
Role
#C	Role
Role	Automatic: tank in Defensive Stance, bear form, with Righteous Fury or marked a tank in UpsiUI's raid frames.
Pulling at	% of the tank's threat that counts as about to pull.
Aggro glow	A glow around the plate when a mob is on you (or, for tanks, loose on someone else).
#C	
Damage and healer colours
#C	Damage and healer colours
On you
Pulling
On someone else
Keep the normal colour	On someone else: no colour of its own.
#C	
Tank colours
#C	Tank colours
On you
Losing it
On another tank
Lost
Taking it from a tank	On another tank, and you are near its threat (your target).
Other tanks	Names separated by #. UpsiUI's raid frame tank marks count too.
#C	
Bar texture by threat	Another bar texture for a stage. Plate's own = as the plate.
#C	Bar texture by threat
On you
Pulling
On someone else
Tank: on you
Tank: losing it
Tank: on another tank
Tank: lost
Tank: taking it
#C	
Class and name colours
#C	Class and name colours
Class colours on enemies
Class colours on friends	On: friendly players in their class colour (the Friendly players colour below is then not used).
Friendly players	Their bar colour when class colours on friends is off.
Friendly NPCs
Neutral
Enemy NPCs	Threat and quest colours still win while they apply.
Enemy players	Their bar colour when class colours on enemies is off.
Class coloured friend names
Orange name in a fight	The name turns orange while the unit fights.
#C	
Border colours	UpsiUI's own colours on the bar's border.
#C	Border colours
Friendly players blue
Friendly NPCs green
Neutral yellow
Enemies red
#C	
Combat state colours
#C	Combat state colours
Combat state on the border	SuperWoW: the border shows who the mob attacks (colours below).
Combat state on the bar	SuperWoW: the bar takes the colour below for who the mob attacks, casting or stunned - when "Colour the bars by" at the top is UpsiUI combat state.
Attacking you	The swatch is its colour.
Attacking an off-tank	The swatch is its colour.
Attacking others	The swatch is its colour.
Attacking no one	The swatch is its colour.
Casting	The swatch is its colour.
#C	
NPC colours and names	An NPC's own bar colour or a shorter name. Threat colours win while you fight, unless ticked below.
#C	NPC colours and names
NPC name	Type the name and press Enter (an entry already listed is loaded).
Colour	The bar colour for this name. No colour = only the new name.
Show as	A new name to show instead (empty = keep).
Use my target	Takes your target's name.
No colour	Keeps the normal colour; only the new name is used.
Save	Adds or changes this entry.
Remove	Takes this name off the list.
NPC colour wins over threat
#P	nptarget	Target and cast bars
#C	
Target and cast bars	How your target's plate stands out, plates that fade when far away or out of sight (needs UnitXP), and the colour of a mob low enough to execute.
Target	Show this plate (Enemy NPCs).
Enemy NPC	Show this plate (Enemy NPCs).
Enemy player	Show this plate (Enemy players).
Friendly NPC	Show this plate (Friendly NPCs).
Friendly player	Show this plate (Friendly players).
Rare / quest	Show this plate (Enemy NPCs).
#C	Target
Marker	Beside or around your target's bar.
Accent colour	The marker in UpsiUI's accent colour.
Marker colour	When the accent colour is off.
Target size	Your target's plate is this big (it changes size at once).
When it becomes your target	A white flash on the plate as you target it.
Marker size	0 = twice the bar's height.
Marker distance	How far the arrows sit from the bar. Or drag them in the preview.
Other plates	How see-through the plates that are not your target are.
Mouse-over highlight	The bar lights up under the mouse.
#C	
More target effects
#C	More target effects
Glow	UpsiUI's soft glow behind the target.
Glow colour
Glow size	How far the glow reaches round the plate.
Glow pulses	The glow breathes in and out, so your target is easy to spot.
Bright glow	The glow adds light instead of tinting, so it stands out in smoke and dark places.
Border	A coloured border on the target's bar.
Border colour
Zoom	UpsiUI's zoom: the target's bar gets wider and taller.
Zoom by
#C	
How far away plates show	How far from you nameplates appear at all. The game decides this; SuperWoW (NameplateRange) and nampower (NP_NameplateDistance) let it be changed.
#C	How far away plates show
Show plates up to	Units further away than this get no nameplate.
Margin	The game measures plates from middle to middle; spells reach from edge to edge. If your plates go a little before your spells stop reaching, add that much here (Javelin's hunter: about 2 yd).
Game's own	Stop setting it: the game's own distance after a restart.
#C	
Fade far plates	Plates that are shown but far away fade. Needs UnitXP SP3, ClassicAPI or SuperWoW to measure the distance.
#C	Fade far plates
Fade plates further than	Units further away than this fade.
Fade to	How see-through a far plate is.
Out of sight too	Also fade units behind walls (UnitXP SP3).
#C	
Execute
#C	Execute
Execute range	Automatic: on for warriors (Execute) and paladins (Hammer of Wrath).
Under
Colour	The bar's colour once the mob is in execute range.
Marker	A line on the bar where execute range starts.
#C	
Cast bar	What a unit is casting, under its plate. When a cast ends it flashes green (done) or red (stopped), with who interrupted it when the combat log says.
Bar
#C	Bar
Layout	Plater: the icon left of the bar, the spell's name in the bar, the time on the right. UpsiUI: as UpsiUI had it.
Height
Only your target	Other units' casts are not shown.
#C	
Cast bar text
#C	Cast bar text
Spell icon
Icon size	0 = as tall as the bar.
Time left
Spell name
Text size	0 = fits the bar. The swatch: the spell name and time's colour.
Text colour	The spell name and time.
Left / right	Or drag the cast bar in the preview.\n(behind the "..." on Text size)
Up / down	Minus = lower. Or drag the cast bar in the preview.\n(behind the "..." on Text size)
Spell name (UpsiUI layout)	The Plater layout always shows it.
#C	
Cast bar effects
#C	Cast bar effects
Spark	A bright edge where the bar fills.
Flash when it ends	Green when the cast went off, red when it was stopped.
Who interrupted	"Interrupted by NAME" on the red flash.
#C	
Colours
#C	Colours
Casting
Channelling
Done
Stopped
Background	The empty part of the cast bar (lighter than the health bar's, so a new cast shows).
#C	
Spell colours and names	A spell's own cast bar colour or a new name for it.
#C	Spell colours and names
Spell name	Type the name and press Enter (an entry already listed is loaded).
Colour	The bar colour for this name. No colour = only the new name.
Show as	A new name to show instead (empty = keep).
Use my target	Takes the spell your target is casting right now.
No colour	Keeps the normal colour; only the new name is used.
Save	Adds or changes this entry.
Remove	Takes this name off the list.
#P	npauras	Auras
#C	
Auras	Icons above the name: your debuffs and crowd control on the mob, then its important buffs (gold edge), with timers and stacks. Edges show the debuff type: blue Magic, purple Curse, brown Disease, green Poison. Special auras are big icons on top; ghost auras are your own debuffs missing from a mob you fight, faded. With SuperWoW every plate knows its auras; without it only your target does. Timers are known for your own debuffs (and others' when ClassicAPI tells).
Target	Show this plate (Enemy NPCs).
Enemy NPC	Show this plate (Enemy NPCs).
Enemy player	Show this plate (Enemy players).
Friendly NPC	Show this plate (Friendly NPCs).
Friendly player	Show this plate (Friendly players).
Rare / quest	Show this plate (Enemy NPCs).
Enemy buffs	Buffs on enemies - NPCs and players. Every enemy buff on your target's frame: Unit frames > Frames.
#C	Enemy buffs
Enemy buffs on nameplates	All: every buff an enemy has. Important: big cooldowns only (Ice Block, Shield Wall...).
Your own important buffs	More buffs that count as important, separated by #. Already in: the big cooldowns of every class (Berserker Rage, Recklessness, Ice Block, Divine Shield, Evasion, Bestial Wrath...).
#C	
What shows
#C	What shows
Debuffs
Filter	Applies to debuffs.
Black list	Debuff names separated by #.
White list	Debuff names separated by #.
#C	
Icons
#C	Icons
Width
Height
Per row
Rows
Grow
#C	
Icon place
#C	Icon place
Above the name by
Left / right	Or drag the icons in the preview.\n(behind the "..." on Above the name by)
Gap between icons	(behind the "..." on Above the name by)
Gap between rows	(behind the "..." on Above the name by)
#C	
Timers and stacks
#C	Timers and stacks
Timers	Time left on the icon (red under 3 s).
Timer size	0 = fits the icon.\n(behind the "..." on Timers)
Stacks
Stack size	0 = fits the icon.\n(behind the "..." on Stacks)
Edges by debuff type
#C	
Special auras
#C	Special auras
Size
Gap	Between the big icons, and above the normal rows.\n(behind the "..." on Size)
Left / right	Or drag them in the preview.\n(behind the "..." on Size)
Up / down	(behind the "..." on Size)
Spells	Names separated by #. Shown big, on top, edged in the accent colour.
#C	
Ghost auras
#C	Ghost auras
Spells	Your debuffs to keep up, separated by #. Their icons come from your spellbook.
Faded to
Fill with my class's usual	Warlock: Corruption, Curse of Agony, Immolate; priest: Shadow Word: Pain; and so on.
#C	
Old debuff row	UpsiUI's own debuff icons, used while Auras is off.
#C	Old debuff row
Show it
Place
Size
Gap	Space between the bar and the icons.
Stacks	The stack count on the icon.
Only yours	Only the debuffs you put on.
Estimate	Remember debuffs seen on a unit for plates that cannot read them.
#P	npquest	Extras
#C	
Extras	Marks for quest units (from UpsiQuest when it is on, else your quest log), class icons on players and paws on pets, and nameplates that switch on and off by themselves.
Target	Show this plate (Enemy NPCs).
Enemy NPC	Show this plate (Enemy NPCs).
Enemy player	Show this plate (Enemy players).
Friendly NPC	Show this plate (Friendly NPCs).
Friendly player	Show this plate (Friendly players).
Rare / quest	Show this plate (Enemy NPCs).
Quests
#C	Quests
Quest marks	A mark right of the name for quest mobs, quest givers and hand-ins.
Colour quest mobs	Quest mobs' bars in the objective colour (threat and NPC colours win).
Quest mob mark	The art of this mark; None = no mark.
Quest mob colour
Quest to take	The art of this mark; None = no mark.
Quest giver colour	Quests to take and to hand in.
Quest to hand in	The art of this mark; None = no mark.
Size	0 = a bit bigger than the name.
Quest mark beside	The health bar: at the same place on every nameplate. The name: right after its last letter, so it moves with the length of the name.
Left / right	Or drag the mark in the preview.\n(behind the "..." on Quest mark beside)
Up / down	(behind the "..." on Quest mark beside)
#C	
Elite, rare and boss marks
#C	Elite, rare and boss marks
Elite	The art of this mark; None = no mark.
Elite colour
Rare	The art of this mark; None = no mark.
Rare colour	Rare and rare elite.
Rare elite	The art of this mark; None = no mark.
Boss	The art of this mark; None = no mark.
Boss colour
Crest set	The crest set from the Art page (also on unit frames). Marks set to "Our crest" show it, each kind its own piece.
All crest sets on the Art page  >	Every crest set in a big picture gallery, the colour per kind, and the crest size on unit frames.
Size	0 = as big as the name.
Left / right	Or drag the mark in the preview.\n(behind the "..." on Size)
Up / down	(behind the "..." on Size)
#C	
Class and pet icons
#C	Class and pet icons
Class icon on enemy players
Class icon on friendly players
Paw on pets
Size	0 = as big as the name.
Left / right	Or drag the icon in the preview.\n(behind the "..." on Size)
Up / down	(behind the "..." on Size)
#C	
Auto	Nameplates switch themselves on or off. Leave = as you set them with V / Shift-V.
#C	Auto
Enemies in combat
Enemies out of combat
Friends in cities
Friends in dungeons and raids
Friends in the open world
#C	
Animations	A white flash when you crit a unit (when it becomes your target: Target & casts > Target). (Plates no longer grow or wobble: the game draws a plate's health wrong while its size changes.)
#C	Animations
When you crit it
Play on the preview
#C	
Rule 1	When a plate matches, this happens to it. Rules further down win over earlier ones.
#C	Rule 1
When
Name, spell, debuff or %	A word of the name, a spell's or debuff's name, or a health %.
Then
Colour	For the bar colour and the glow.
Size	For bigger / smaller.
#C	
Rule 2	When a plate matches, this happens to it. Rules further down win over earlier ones.
#C	Rule 2
When
Name, spell, debuff or %	A word of the name, a spell's or debuff's name, or a health %.
Then
Colour	For the bar colour and the glow.
Size	For bigger / smaller.
#C	
Rule 3	When a plate matches, this happens to it. Rules further down win over earlier ones.
#C	Rule 3
When
Name, spell, debuff or %	A word of the name, a spell's or debuff's name, or a health %.
Then
Colour	For the bar colour and the glow.
Size	For bigger / smaller.
#C	
Rule 4	When a plate matches, this happens to it. Rules further down win over earlier ones.
#C	Rule 4
When
Name, spell, debuff or %	A word of the name, a spell's or debuff's name, or a health %.
Then
Colour	For the bar colour and the glow.
Size	For bigger / smaller.
#C	
Rule 5	When a plate matches, this happens to it. Rules further down win over earlier ones.
#C	Rule 5
When
Name, spell, debuff or %	A word of the name, a spell's or debuff's name, or a health %.
Then
Colour	For the bar colour and the glow.
Size	For bigger / smaller.
#C	
Rule 6	When a plate matches, this happens to it. Rules further down win over earlier ones.
#C	Rule 6
When
Name, spell, debuff or %	A word of the name, a spell's or debuff's name, or a health %.
Then
Colour	For the bar colour and the glow.
Size	For bigger / smaller.
#C	
Where
#C	Where
Filter nameplates	The switch for everything on this page.
In battlegrounds	Warsong Gulch, Arathi Basin, Alterac Valley and the server's own.
Show mobs in Alterac Valley	Guards, captains, bosses, wolves and the rest keep their nameplates there. The other battlegrounds stay as set below.
In arenas
Everywhere else too	World PvP, dungeons, raids and the open world.
#C	
Hide these
#C	Hide these
Enemy NPCs	Guards, bosses, elementals, the battleground's own NPCs. Only enemy players stay.
Enemy pets	Hunter and warlock pets, summons and guardians (needs SuperWoW to tell them from NPCs).
Enemy totems	Shaman totems (UpsiUI's totem icons go too).
Friendly players	Your own team's plates.
Friendly NPCs	Your side's guards and NPCs.
Friendly pets	Your team's pets and summons.
Neutral and critters	Yellow mobs and critters.
#C	
Always keep
#C	Always keep
Your target	A hidden kind still shows when you target it.
Raid marked	Anything with a raid mark on it.
Casting	Anything casting a spell.
#C	
How they go
#C	How they go
Name only, no bar	Hidden plates keep their name (and stay clickable) instead of vanishing.
#P	npcombo	Combo points
#C	
Combo points	Your combo points, every way you like them: 16 styles, colours by count or your own, animations when you gain a point, reach five and spend them, on your target's plate and / or a bar in the middle of the screen.
New point	Plays the new-point animation.
Five	Plays what happens at five.
Spend	Plays the spent animation.
Look	The shape of a point - click a picture. In a row or an arc, and how empty slots look.
#C	Look
Layout	An arc lifts the middle points.
Size
Gap
Show empty slots	The points you do not have yet, dimmed.
Empty slot strength
#C	
Where	On your target's plate, and / or the bar on the screen (Screen bar card).
#C	Where
On the target's plate
Place on the plate
Left / right
Up / down
#C	
Colours	By count (yellow to red), your class colour, one colour, or a colour for each point. "Full colour" turns them all one colour at five.
#C	Colours
Colour
One colour	With "One colour".
Point 1	With "A colour for each point".
Point 2	With "A colour for each point".
Point 3	With "A colour for each point".
Point 4	With "A colour for each point".
Point 5	With "A colour for each point".
All one colour at five	At five points every point takes the full colour.
Full colour
#C	
Animations	When a point comes, when you have all five, and when you spend them. The buttons under the preview play each one.
#C	Animations
A new point
At five
When spent
#C	
Screen bar	A bar of your points on the screen, in the same look. It fades away with no points. Move it in Move frames.
#C	Screen bar
Shows
Point size
Gap
Fade away with no points
#C	
Extras	The count as a number, and a sound when you reach five.
#C	Extras
The count as a number	A number after the points (the Big number style is only the number).
Number size
Sound at five	Picking one plays it.
#P	ufframes	Unit frames
#C	
Unit frames	Everything about your unit frames, on this page.\n\n1. Pick a frame with the buttons at the top.\n2. Size, icons and buffs sit beside the preview.\n3. Everything else is in the tabs under it: Looks and Painted art for how it looks, then bars, text, buffs, icons.\n\nClick a part of the preview to jump to its settings. Frames lit under "Also change" take your changes too. Reset... puts a frame back to standard.
Player	Edit the Player frame: size, icons and buffs beside the preview, everything else in the tabs under it.
Target	Edit the Target frame: size, icons and buffs beside the preview, everything else in the tabs under it.
Target of target	Edit the Target of target frame: size, icons and buffs beside the preview, everything else in the tabs under it.
ToT's target	Edit the Target's target's target frame: size, icons and buffs beside the preview, everything else in the tabs under it.
Pet	Edit the Pet frame: size, icons and buffs beside the preview, everything else in the tabs under it.
Pet target	Edit the Pet target frame: size, icons and buffs beside the preview, everything else in the tabs under it.
Focus	Edit the Focus frame: size, icons and buffs beside the preview, everything else in the tabs under it.
Focus target	Edit the Focus target frame: size, icons and buffs beside the preview, everything else in the tabs under it.
Party	Edit the Party frame: size, icons and buffs beside the preview, everything else in the tabs under it.
Party targets	Edit the Party targets frame: size, icons and buffs beside the preview, everything else in the tabs under it.
Party pets	Edit the Party pets frame: size, icons and buffs beside the preview, everything else in the tabs under it.
Raid	Edit the Raid frame: size, icons and buffs beside the preview, everything else in the tabs under it.
Show this frame
Width	The width of the whole frame.
Health height	The health bar's height.
Power height	The power bar's height; 0 or less hides it.
Where	None, beside the bars, or faint inside the health bar.
Shows	The moving 3D model, a flat photo of the face, or the class icon.
Raid mark
PvP flag
Leader
Loot master
How many
Per row
Size
Cast bar settings	The Cast bars page, on this frame's cast bar.
All frames: text	The font of every unit frame; try it on the preview above. A frame can use its own on Text colours and font.
#C	All frames: text
Font
Size
Outline
Short numbers	12.3k instead of 12345.
Short names	Long names are cut.
Health bar speed	How fast bars slide to a new value.
#C	
Enemy buffs	Buffs on enemies - NPCs and players - on your target's frame. Where they sit: the target's Buffs card. On nameplates: Nameplates > Auras.
#C	Enemy buffs
Show every enemy buff (NPCs and players)	On: buffs the game hides on enemy players are found too (UpsiUI's enemy buff detection), so your target's frame shows all of them. Changes after a reload.
#C	
Pick a look	Click a picture: the frame wears it at once. Your size, place, texts and buffs stay; painted art comes off.
#C	Pick a look
Same look on every frame	Every unit frame gets this frame's look. Their sizes, texts and portraits stay.
Undo	Takes back the last look, portrait, colour or reset; click again for the one before (the last 8).
#C	
Portrait	None, beside the bars or on the health bar; a 3D model, a photo or the class icon.
#C	Portrait
No portrait	Only the bars.
Beside the bars	On the outer side: left of you, your pet and your party, right of your target and focus.
On the health bar	Faint, inside the health bar.
Swap side	Moves the portrait to the other side of the bars.
3D model	The moving model.
Photo	A flat picture of the face.
Class icon	Players show their class icon; creatures keep their face.
Portrait width	Auto = as tall as the frame.
Portrait height	Auto = as tall as the frame.
#C	
Health bar colour	Three ready-made ones. Any other colour: Bars > Colours.
#C	Health bar colour
Class colour	Players in their class colour, creatures green, yellow or red by how they feel about you.
Green	The same calm green for everyone.
Dark	A dark bar; the health that is missing shows in a quiet red.
More colours...	Bars > Colours: any colour for health, power and the empty part.
#C	
Frame	Its tooltip and how see-through it is.
#C	Frame
Tooltip on mouse-over
Opacity
Fade out of range
Out of range opacity
Offline opacity
Fade out of combat (player)	Your own frame fades out of combat and comes back the moment a fight starts or you point at it. Its own switch: Frame Fade (Quality of Life) is the one for the whole screen.
Out of combat opacity (player)
Show with a target or when hurt (player)	Out of combat it stays while you have a target or your health or mana is not full.
#C	
Health bar	Width and height: beside the preview.
#C	Health bar
Texture
Fill the other way	The bar shows health missing.
Upright bar	Fills from the bottom up.
#C	
Heals and fading bar	Heals on their way, and the health just lost fading away.
#C	Heals and fading bar
Incoming heals
Incoming heals past full
Incoming heals as a number	Shows the heals on their way as "+1.2k" at the end of the health bar.
Heal number size
Fading bar	The health just lost stays a moment and fades away.
Fade time
Fading part
#C	
Texts	Three texts on the health bar and three on the power bar. Pick one with the tabs, or click it in the preview.
#C	Texts
Shows	What this text says.
Colour	Its own colours: as the tick boxes below say (health, power, class...).
Pick a colour	Picking one switches Colour to One colour.
Size	This text's own font size. 0 = the same as the rest of its bar (Text colours and font).
Across	Or drag it in the preview.\n(behind the "..." on Size)
Up / down	(behind the "..." on Size)
Put it back	Its place, size and own colours again.
#C	
Text colours and font	What "its own colours" means for this frame, its font, and the text size on each bar.
#C	Text colours and font
Health in its colour
Power in its colour
Level in its colour
Name in class colour
Own font for this frame	Its font, size and outline are behind the "...".
Font	(behind the "..." on Own font for this frame)
Font size	(behind the "..." on Own font for this frame)
Outline	(behind the "..." on Own font for this frame)
Health text size	The three texts on the health bar. 0 = the frame's font size.
Power text size	The three texts on the power bar. 0 = the frame's font size.
#C	
Power bar	Its height: beside the preview. A clean look places the power bar itself: its width and place here count on the Standard look.
#C	Power bar
Width	-1 = as wide as the health bar.
Under the health bar at
Across	(behind the "..." on Under the health bar at)
Up / down	(behind the "..." on Under the health bar at)
Gap to the health bar	Below 0 the bars overlap.\n(behind the "..." on Under the health bar at)
Texture
#C	
Painted art	Pick a kind of art, then click a picture: the frame wears it at once. Off takes that part away.
#C	Painted art
Use this art on every frame	Every unit frame gets this frame's border, outlines, fills and dragon.
No painted art	Border, outlines, fills and dragon off this frame. Reset... > Undo brings them back.
Mirror the border	Flip this frame's border left to right, so its ornament sits on the other side. Each frame keeps its own.
Crest or dragon side	Which side or top corner of the frame the crest, word or dragon goes on.
Crest or dragon size	This frame's own size for its dragon or crest (the word keeps its font size).
Fill in the preview	Only the preview: see how the painted fills drain.
#C	
Buffs	Where they sit, how many and how big: beside the preview.
#C	Buffs
Move across	From their corner; or drag them in the preview.
Move up / down	From their corner; or drag them in the preview.
Time left as text	Also on debuffs.
Time left as a sweep	Also on debuffs.
Sweep the other way	The dark part grows as the time runs out (with ClassicAPI).
Flash in the last 30 seconds (player)	Your own buffs pulse before they run out.
Threat % on the health bar (target)	Your threat on your target, at the left of the target frame's health bar: red at 100% (you have it), orange from 80%. Uses the threat meter's numbers, so only in a fight. Target frame only.
Frame enemy buffs you can purge	Magic buffs on enemies get a blue frame. Needs ClassicAPI (the plain game does not say a buff's type); with it others' buffs also show their time left.
Buff filter	Show only the buffs you care about, or hide the ones you don't. Any part of a name matches: "Fortitude" catches Power Word: Fortitude and Prayer of Fortitude.
White list	Buff names, split by commas or #. Example: Fortitude, Spirit, Shadow Protection
Black list	Buff names, split by commas or #.
#C	
Debuffs	Where they sit, how many and how big: beside the preview.
#C	Debuffs
Move across	From their corner; or drag them in the preview.
Move up / down	From their corner; or drag them in the preview.
Only your own	Not on your own frame. Experimental.
#C	
Icons	Place and size of the raid mark, PvP flag and (pet) happiness. Switch them on or off beside the preview.
#C	Icons
Raid mark at
Raid mark size
Raid mark: across
Raid mark: up / down
PvP flag at
PvP flag size
PvP flag: across
PvP flag: up / down
Pet happiness (pet frame)
Pet happiness size
Pet happiness only when unhappy
Unhappy pet flashes
#C	
Border and background	A border round the whole frame, a shade behind the bars, and flashes and highlights on it.
#C	Border and background
Border
Shade behind the bars
Shade from
Shade to
Combat flash	Red round the frame on a hit, green on a heal.
Highlight your target	A line round this frame while its unit is your target (party, raid, pet).
Mouseover highlight	Shows while the mouse is over this frame.
Mouseover highlight colour
Debuff highlight	The frame in the colour of its debuff (magic blue, curse purple, poison green, disease brown).
Only what you can cure
#C	
Class and status	A small class icon, and AFK, offline and dead marks.
#C	Class and status
Class icon	Players only.
Class icon size
AFK, offline and dead marks
#C	
Blizzard look	UpsiUI's frames with the game's round portrait in the game's own ring - the gold dragon on elites and bosses, silver on rares - and the level in the small ring. Everything else on this page still works.
#C	Blizzard look
Blizzard portrait and ring
Level in the small ring
Portrait size
Make this frame look like Blizzard's	Turns the Blizzard portrait on, puts the portrait on the game's side and uses the game's bar picture and a silver line. Change any of it afterwards.
#C	
Stance and form	The unit's stance, form or aura at the end of its health bar: warrior stances, druid forms, stealth, shadowform, ghost wolf, a paladin's aura. Yours come from your stance bar or buffs; other players' from their buffs, and a warrior's stance from SuperWoW when they change it near you. Shows on UpsiUI's frames and on Blizzard's own.
#C	Stance and form
Show the stance icon
Icon at
Icon size	0 = as tall as the health bar.
#C	
Glow and indicators	A glow round the frame and a small square for aggro and combat; combat text on the frame.
#C	Glow and indicators
Glow with aggro
Glow in combat
Square with aggro
Square in combat
Square at
Square size
Combat text on the frame	Hits and heals on the portrait or bar.
Combat text font
Combat text size
#C	
Buff and dispel markers	Small markers for your buffs, HoTs and procs, and for debuffs you can dispel. Best on party and raid frames.
#C	Buff and dispel markers
Buff markers
Your buffs
HoTs
HoTs of every class
Procs
Procs of every class
Totems
Time left
Stacks
Marker size
Marker spacing
Markers at
#C	
Dispel markers
#C	Dispel markers
Dispel markers
Only what you can dispel
Dispel marker at
Dispel marker size
#C	
Colours	This frame's own colours (or the All frames tab's).
#C	Colours
Use the All frames colours	On: this frame takes the colours set on the All frames tab.
Health bar colour
Own health colour
Fade to the own colour
Own colour at full health
Own health background
Health background
Own power background
Power background
Mana
Rage
Energy
Focus
#C	
Raid layout	How the raid frames are laid out: columns and rows, which way they grow and the gap. The size of each frame: beside the preview. Layout mode (Move frames) moves the whole raid as one box; its mouse wheel sizes the frames a pixel at a time and keeps the grid.
#C	Raid layout
Columns x rows	Columns across, rows up or down. 5 x 8 = the eight groups as rows of five.
Fill	Which way the grid fills: a row at a time, or a column at a time.
Rows grow	Where the first row is: at the bottom, the next ones above it (UpsiUI's way), or at the top.
Columns grow	Where the first column is.
Gap between frames
#C	
Group labels
#C	Group labels
Group labels
Labels: across
Labels: up / down
#C	
Raid pets	The Raid pets box (switch it on under All frames: party and raid). Its frames look like the raid frames; here is how they are laid out.
#C	Raid pets
Layout	Like the raid frames (their columns and growth), or the pets' own choices below.
Grow	Pets side by side in rows (horizontal), or one under another in columns (vertical).
Pets per row / column
Rows grow
Columns grow
Move the raid frames	Layout mode: drag the raid box; the mouse wheel over it sizes the frames (Shift: 5 px a notch).
#C	
All frames: basics
#C	All frames: basics
Use UpsiUI's unit frames	Off = the game's own frames (after a reload).
Layout	Needs a reload.
Target sounds	A sound as you pick an enemy, a friend or nothing.
Portrait on the bar: opacity	For portraits drawn on the health bar.
Always flat pictures	2D pictures instead of 3D models.
Flat picture when no model
#C	
All frames: colours	For every frame, unless a frame has its own (its Colours card).
#C	All frames: colours
Soft (pastel) colours
Health bar colour
Own health colour
Fade to the own colour	Low health moves towards it.
Own colour at full health
Own health background
Health background
Own power background
Power background
Mana
Rage
Energy
Focus
#C	
All frames: class extras
#C	All frames: class extras
Combo point width
Combo point height
Energy ticks	A spark on your power bar for the next energy tick.
Mana ticks	The same for mana after the five-second rule.
Show resting
Druid mana bar	Your mana while in a form (SuperWoW).
Druid mana bar height
Druid mana text
#C	
All frames: party and raid
#C	All frames: party and raid
Cast bars on party and raid frames	Gold while a member casts, green while they channel - see who is casting what at a glance (exact with ClassicAPI or SuperWoW).
Range check	Fades members more than 40 yards away.
Range check every
Out of sight fades too	Members behind a wall or a hill fade like ones out of range: you cannot heal them.
Raid frames for the party
Raid pets frame	Every pet in your party or raid in one box, looking exactly like your raid frames (their size and look). Move it in Move Frames ("Raid Pets").
Yourself in the raid frames
Yourself in the party frames
Gap between party frames	Moves the party frames closer together or further apart; the first one stays where it is. (With raid frames for the party, use the gap on Raid layout.)
Hide party frames in a raid
Raid frames at most
#C	
Try it on the preview	What only happens in a fight, played on the preview for a few seconds.
#P	ufclick	Click casting
#C	
Click casting	Cast by clicking a unit frame: pick a spell and its rank for each mouse button and key. The picker lists every spell your character knows; a macro line works too.
Your clicks	A row for each key you hold, a column for each mouse button. Click a box to pick a spell and rank from your spell book, right-click it to empty it. A change works at once.
#C	Your clicks
Left click	The spell and rank this click casts.
Right click	The spell and rank this click casts.
Middle click	The spell and rank this click casts.
Button 4	The spell and rank this click casts.
Button 5	The spell and rank this click casts.
Shift + Left click	The spell and rank this click casts.
Shift + Right click	The spell and rank this click casts.
Shift + Middle click	The spell and rank this click casts.
Shift + Button 4	The spell and rank this click casts.
Shift + Button 5	The spell and rank this click casts.
Alt + Left click	The spell and rank this click casts.
Alt + Right click	The spell and rank this click casts.
Alt + Middle click	The spell and rank this click casts.
Alt + Button 4	The spell and rank this click casts.
Alt + Button 5	The spell and rank this click casts.
Ctrl + Left click	The spell and rank this click casts.
Ctrl + Right click	The spell and rank this click casts.
Ctrl + Middle click	The spell and rank this click casts.
Ctrl + Button 4	The spell and rank this click casts.
Ctrl + Button 5	The spell and rank this click casts.
Switch on for my frames	Click casting works on your own frame, your target and its target, focus, pet, party, party pets and raid. Single frames: the boxes below.
#C	
Frames with click casting
#C	Frames with click casting
Player
Target
Target of target
Target's target's target
Pet
Pet target
Focus
Focus target
Party
Party targets
Party pets
Raid
#C	
Targeting
#C	Targeting
Left-click spells also target	A spell (or macro) on any left click - plain, Shift, Alt or Ctrl - also makes that player your target, so you can click-heal and still have them targeted. Off: the spell goes on them and your target stays as it was. Plain left click with nothing set ("target") always targets.
#P	ufcastbar	Cast bars
#C	
Cast bars	The cast bars under the player, target and focus frames. Pick one with the tabs; the colours and texture at the bottom are for all of them.
Bar	Whether this cast bar shows, and its size.
#C	Bar
Show this cast bar	After a reload.
Width	-1 = as wide as its unit frame.
Height	-1 = from the font size.
#C	
Text	The spell's name (and rank) on the left, the timer on the right.
#C	Text
Spell name
Spell rank
Timer
Two decimals	The timer as 1.25 / 2.50 instead of 1.2 / 2.5.
Name: across
Name: up / down
Timer: across
Timer: up / down
#C	
Icon and lag
#C	Icon and lag
Spell icon	At the left of the bar, as tall as it.
Lag	Your latency in red at the end of the bar: you can start the next spell there.
Pushback	Time a cast lost to hits: "+0.5" in the timer and a red stretch at the end of the bar. Your own casts, and with ClassicAPI anyone's (your target's too).
Queued spell	Your cast bar: the spell you queued shows at its right end until it goes off (needs nampower; after a reload).
#C	
All cast bars	For the player, target and focus cast bars.
#C	All cast bars
Casting
Channeling
Can't be interrupted	Casts none of your kicks or silences can stop (ClassicAPI tells; without it bars keep the colours above).
Texture
Unit frame font	The cast bars use the unit frames' font (after a reload).
Hide the game's cast bar	After a reload.
#P	ufpower	Power bar
#C	
Power bar	Your mana, rage or energy as a bar of its own, anywhere on the screen. Your player frame keeps its own.
Move it	Drag the bar where you want it.
Look	Size, texture and colours.
#C	Look
Width
Height
Bar texture
Bar colour
Own colour	Used with "My own colour".
Background
#C	
Text	What is written on the bar.
#C	Text
Text on the bar
Text size
#C	
When it shows	When the bar is on the screen.
#C	When it shows
Show it	Not at rest: mana and energy below full, rage above nothing.
Fade out	How long it takes to fade away when it is not needed. 0 = gone at once.
#P	ufrange	Target range
#C	
Target range	The distance to your target in yards and a bar that shows whether you are closing in or backing off. Choose what shows: the whole box, or only the number, which you can put anywhere with Move Frames (right-click it there to come back here). Exact with ClassicAPI, SuperWoW or UnitXP SP3; without them a band (under 10, 10 - 28, over 28).
Try it	Without a target: a made-up one moving in and out.
#C	Try it
Show a sample	Ten seconds of a pretend target, so you can see the colours and the bar.
Dock under the target frame	Puts it back under the target frame after you moved it.
Full box	Sets the parts below in one click.
Number and bar	Sets the parts below in one click.
Number only	Sets the parts below in one click.
#C	
What shows	Each part is its own switch.
#C	What shows
On	Which targets get the range.
On yourself too	Targeting yourself shows nothing otherwise.
Box	The dark box behind it. Off: only what you switch on below, nothing behind it.
Closing / backing off bar	Green to the right = you are closing in, red to the left = it is moving away.
"yd" after the number
#C	
Text	The number's font, size, outline and colour.
#C	Text
Font
Text size
Outline
Shadow
Colour	By distance: the four colours below. One colour: the one you pick.
Text colour	Used when the colour is "One colour".
Decimals	Yards as 12, 12.3 or 12.34.
Size	The whole display, text and all.
Bar full at	How fast you must close in for the bar to fill: yards a second.
#C	
Distance	How it is measured, and the ranges the colours change at.
#C	Distance
Distance measured	Edge to edge: the bodies' size is taken off, as the game's own range checks do (UnitXP SP3, the default). Melee reach: how far to your melee swing. Centre to centre: the plain distance between the two (ClassicAPI / SuperWoW).
Close (melee)
Close
Spell range	Most spells reach 30 yards.
In spell range
Far	Longest reach you care about (bows, 40 yard spells).
Out of range
#P	gearsets	Gear sets
#C	
Gear sets	Gear sets as ItemRack and Outfitter make them: pick a set on the left, tick the slots it should change, click a slot to pick its item (or Save to take what you wear), then Wear. In combat your weapons change at once and the rest when combat ends. Also: the Gear sets list beside your character window, the set button, keys and macros:\n/gear equip <set> - put a set on\n/gear unequip - take the last set off (the gear you wore before goes back on)\n/gear back - put the set you wore before this one back on\n/gear toggle <set> - on and off; /gear toggle <set>, <other> - swap between two\n/gear naked, /gear save <set>, /gear list, /gear help\nItemRack's macro calls work too: EquipSet("set"), UnequipSet(), ToggleSet("set").
This set	The set picked on the left.
#C	This set
Pick an icon	Every icon the macro window has, the set's items first. Or click the icon beside the set's name.
Icon from its items	Its chest, main hand or head picture.
Key	Then give "Gear set N" a key in Key Bindings (UpsiUI: gear sets).
#C	
Buttons	The set button (click: your sets) and the minimap button.
#C	Buttons
Set button	Shows the set you wear; click for your sets, Shift-click to take it off.
Set button size
Set name under it
Minimap button
#C	
Swapping
#C	Swapping
Instant swap (ClassicAPI)	With ClassicAPI the whole set goes on at once, without the cursor; off = one item at a time, as without it.
A set's key takes it off again	Off: the key only puts the set on.
"Take it off" in item menus
Item menu: items per row
Item menu size
Item tooltips	The item's tooltip on the gear buttons, trinket bar and item menus. They never cover an item menu.
#C	
Character window	Where you change gear: the slots and a list of your sets.
#C	Character window
Item menu on the slots	Hover a slot of your character for what can go in it.
Only with Shift held
Sets beside the window
Tooltips under the sets	While the character window is open, item tooltips from its slots and menus sit in one place under the gear sets.
Gear tooltip size	Item tooltips on the gear buttons, menus and under the sets.
Which side
#P	gearslots	Slot buttons
#C	
Slot buttons	Buttons for the equipment slots you pick (as ItemRack's): each shows what you wear there with its cooldown. Click to use it; its menu swaps it for another item from your bags.
Move frames	Drag the slot buttons where you want them.
#C	Slot buttons
Show the slot buttons
Size	Or Shift + wheel over the bar in the preview.
Spacing
Buttons per row
Up and down	Off: side by side.
Opacity
Only in combat
Alt-click in the character window	Alt-click a slot there puts it on the bar or takes it off.
#C	
Clicks and menus	Left-click a slot button uses its item. Its menu lists what else can go in.
#C	Clicks and menus
Menu opens
Only with Shift held
Right-click uses the item	When the menu does not open on right-click.
Menu side
Alt-click hides an item	Alt-click an item in a menu to hide it there; hold Alt while it opens to see hidden ones.
Only soulbound items	Leave out gear you could still trade.
Show every hidden item again	Clears the items hidden with Alt-click.
#C	
Cooldowns	On the slot buttons and the trinket bar.
#C	Cooldowns
Cooldown numbers
Seconds from 90 s	Off: from 60 s.
Say when an item is ready	On the screen, when an item used from a button is ready again.
Also at 30 s
Also in chat
#P	gearevents	Automatic swaps
#C	
Automatic swaps	Wear a set while something is happening - riding, swimming, targeting a boss or not, in a stance or form, in a city, a battleground or a raid - and put back what you wore when it ends. The first one in the list that is happening wins. Each one can wear a different set in each talent spec. Armour waits for combat to end (weapons swap at once); everything waits while you are dead or casting.
Waiting	When gear cannot change yet, the swap waits and goes on by itself.
#C	Waiting
Wait while dead	Swaps asked for while dead go on when you are alive again (off: they are refused).
Wait while casting	Swaps wait for your cast or channel to end, so they never cut it short.
Weapons swap in combat	1.12 lets weapons change in combat; armour always waits.
Automatic swaps change weapons in combat	Off: weapons from these automatic swaps wait for combat to end like armour (a weapon swap costs a global cooldown). Swaps you make yourself still follow the switch above.
Say when a swap waits
Say each automatic swap
#C	
Mounted
#C	Mounted
Wear	The set worn while this lasts.
Put back after	When it ends, wear again what you wore before.
#C	
On a flight path
#C	On a flight path
Wear	The set worn while this lasts.
Put back after	When it ends, wear again what you wore before.
#C	
Swimming
#C	Swimming
Wear	The set worn while this lasts.
Put back after	When it ends, wear again what you wore before.
#C	
Stealthed
#C	Stealthed
Wear	The set worn while this lasts.
Put back after	When it ends, wear again what you wore before.
#C	
Target is a boss
#C	Target is a boss
Wear	The set worn while this lasts.
Boss from level	A target this level or higher counts as a boss (a skull level or a world boss always does). Below it: "Target is not a boss".
Put back after	When it ends, wear again what you wore before.
#C	
Target is not a boss
#C	Target is not a boss
Wear	The set worn while this lasts.
Put back after	When it ends, wear again what you wore before.
#C	
In a battleground
#C	In a battleground
Wear	The set worn while this lasts.
Put back after	When it ends, wear again what you wore before.
#C	
In a raid
#C	In a raid
Wear	The set worn while this lasts.
Put back after	When it ends, wear again what you wore before.
#C	
In a dungeon
#C	In a dungeon
Wear	The set worn while this lasts.
Put back after	When it ends, wear again what you wore before.
#C	
Resting (city or inn)
#C	Resting (city or inn)
Wear	The set worn while this lasts.
Put back after	When it ends, wear again what you wore before.
#C	
In combat (weapons swap at once, armour after)
#C	In combat (weapons swap at once, armour after)
Wear	The set worn while this lasts.
Put back after	When it ends, wear again what you wore before.
#P	gearqueue	Trinket queue
#C	
Trinket queue	Each trinket slot can swap trinkets by itself (as TrinketMenu's auto queue): put your trinkets in order; when the one you wear goes on cooldown, the first one above the red mark that is ready goes on. A trinket with 30 seconds or less of cooldown counts as ready - putting one on starts a 30 second cooldown anyway. Swaps wait for combat to end. Alt-click a trinket on the trinket bar to switch its slot's queue on or off; a small gear on it shows the queue: gold on, grey holding (Delay), red paused.
Trinket bar	Your two trinkets with their cooldowns, as TrinketMenu: click one to use it.
#C	Trinket bar
Show the trinket bar	Your two trinkets on the screen. Hover one for the others you carry.
Size
Up and down	Off: side by side.
Trinket menu	Your other trinkets: left-click puts one in the top slot, right-click in the bottom one.
Menu on right-click	Off: it opens when the mouse is over a trinket, and right-click opens the trinket queue. The cog in a trinket's corner: left-click = queue on / off, right-click = its queue.
Menu only with Shift held
Move frames	Shows the trinket bar and opens layout mode: drag it where you want it.
#C	
Swapping
#C	Swapping
Say each swap in chat
#C	
Top trinket (slot 1)	Top of the list = first choice. Use ^ and v to move trinkets and the red mark; the wheel scrolls.
Bottom trinket (slot 2)	Top of the list = first choice. Use ^ and v to move trinkets and the red mark; the wheel scrolls.
#P	gearspecs	Talent specs
#C	
Talent specs	Talk to a Goblin Brainwashing Device and this window takes the place of its menu: each talent slot with its name, picture and talents. Pick a gear set and a UI layout for each; when you switch, the set goes on (armour after combat), the layout changes and the spec's own spells go back on your bars. /gear specs or /specs opens it anywhere to change what goes with each spec.
Open the specs window	Change the names, pictures, gear sets and layouts of your specs.
Gear sets	Make the gear sets to pick from.
Switching	What happens when a spec goes on.
#C	Switching
Say what changed	A line in chat: the spec, the set and layout that went on.
Notice other spec changes	Talents changed some other way (the device's own menu, another addon): when they match one of your specs, this window marks it as on. Gear and spells are left alone.
Ask before every device choice	Activate, Save, Reset and Buy each ask first, with what they do - in this window and in the device's own menu.
#P	talentplan	Talent planner
#C	
Talent planner	Plan your talents ahead and UpsiUI learns them for you: as you level, and after a spec switch or a reset at the Goblin Brainwashing Device. Each of your talent specs keeps its own plan; the main plan is used while no spec with a plan is on. Paste a link (or code) from the OctoWoW talent calculator at octowow.st/talents and it becomes the plan; Copy link gives your plan back as a link. /plan opens it, /plan <link> pastes into the plan learned now, /plan learn spends your free points.
Open the planner	The three trees: click to plan, paste or copy a build.
Learn now	Spend your free points on the plan learned now.
Talent specs	Your specs: gear set, UI layout and spells for each.
Learning	When your planned talents are learned.
#C	Learning
Learn planned talents by itself	Free talent points go into the plan learned now, one by one, once you are out of combat. Default: on for new characters.
Ask before spending many points	More than 5 free points at once (after a talent reset): asks first.
Say what was learned	A line in chat with the talents learned.
#C	
Paste a build	From octowow.st/talents.
#C	Paste a build
Link or code	Paste the link of a build from the OctoWoW talent calculator (its Share button), or just the code after points=. It goes into the plan learned now.
#P	dlls	DLLs
#C	
DLLs	Small files beside the game that give it new abilities. Each one has its own page here with everything it can do. All of them are optional, and every setting starts as the game comes.
Pick one	A grey line under a name means it is not in your game.
Versions	Old ones are a common cause of crashes.
#C	Versions
Check my versions	Which ones you have, and whether they are up to date.
#P	dllsuper	SuperWoW
#C	
SuperWoW	Everything SuperWoW lets you set. What UpsiUI uses it for (focus, casts of everyone around you) works by itself.
Back to normal	Every setting on this page as the DLL comes.
Camera and target	What you see, and what your clicks hit.
#C	Camera and target
Field of view	How wide the camera sees. 90 is the game's own. Takes a reload.
Target circle	The circle on the ground under your target. The full circles need SuperWoW's own picture pack: if the circle is gone, pick one of the other two.
Sparkles on loot	Things you can loot sparkle.
#C	
Nameplates make room	How nameplates move when they would cover each other.
#C	Nameplates make room
Movement	Overlap is the same as "Overlap - no jumping" on the Nameplates page.
#C	
Speech bubbles	Bubbles over heads, for more kinds of chat.
#C	Speech bubbles
Bubbles for creatures	What creatures and bosses say.
More bubbles	Whispers, raid, battlegrounds and the distance: nampower sets those, on its page.
#C	
Sound
#C	Sound
Sound in the background	The game keeps its sound while another window is in front.
More sounds at once	64 sounds at the same time instead of 12. In very busy fights it can crash the game on some computers.
Window and button sounds	How loud the sounds of windows and buttons are.
Nameplate distance	How far away nameplates show: the Nameplates page.
Healing numbers	SuperWoW's healing numbers: Combat Text, "The game's own numbers".
Auto loot	The Auto Loot page.
#P	dllcapi	ClassicAPI
#C	
ClassicAPI	Camera, nameplates and small helpers from ClassicAPI. Targeting and gamepads have pages of their own.
Back to normal	Every setting on this page as the DLL comes.
Calm camera	For anyone who gets dizzy.
#C	Calm camera
Keep my character in the middle	On switches off most of the action camera below.
No camera moves of its own	The camera moves only when you move it. Also stops "Over the shoulder".
Soft up and down	Jumps and stairs shake the camera less. Needs "No camera moves of its own".
Look round things in the way	The camera looks for a clear view past a pillar or a tree instead of jumping close.
How far to look round
Shaking windows	How strongly windows may shake. 0 = never.
#C	
Action camera	A camera that plays along. Each one works by itself.
#C	Action camera
Over the shoulder	Your character stands to the side. Left of 0 = the other shoulder.
Lower your character	More of the way ahead on the screen, less of the ground behind you.
Move with the head	The camera follows your character's head a little. 0 = off.
Turn to my enemy	The camera turns towards the enemy you have targeted.
To my enemy: sideways	How far it turns.
To my enemy: up and down	How far it tilts.
Turn to who I talk to	The camera turns towards the person whose window is open.
To who I talk to: sideways	How far it turns.
To who I talk to: up and down	How far it tilts.
#C	
Camera that follows	Where the camera turns by itself while you run.
#C	Camera that follows
Follow my target	The camera turns to your target instead of where you run. UnitXP has its own ("Turn to my target"): this one switches that off.
Only in combat	Following your target only while you fight.
Also in PvP	Following your target in PvP too.
Pulled along	The camera trails behind you as if on a stick.
Turning speed	0 = it does not turn sideways by itself.
Tilting speed	0 = it does not tilt by itself.
Tilt on slopes	How much hills tilt the camera.
Look down by	The angle it settles at.
Leave small tilts alone	Tilts smaller than this stay as they are.
Turn me to the camera	Past this angle your character turns to where the camera looks when you move. 0 = never.
#C	
Which nameplates there are	A nameplate switched off here is never made, so it costs nothing.
#C	Which nameplates there are
Enemy pets
Enemy guardians	Creatures a player called that act by themselves.
Enemy totems
Friendly pets
Friendly guardians
Friendly totems
Friends' names in class colours	For the game's own nameplates. UpsiUI's have this on the Nameplates page.
#C	
Room between nameplates	Nameplates that move apart. "Overlap - no jumping" on the Nameplates page switches this off.
#C	Room between nameplates
Room sideways	Smaller = closer together.
Room up and down	Smaller = closer together.
#C	
Less clicking	The game does it for you when a spell or action needs it.
#C	Less clicking
Get off the mount	When you cast or attack. Never on a flight path.
Stand up	When you cast while you sit.
Leave the form	When a spell cannot be cast in your form.
Ground spells never too far	A ground spell cast at your cursor lands at the farthest spot in reach instead of failing.
#C	
Cursor, tooltips and numbers
#C	Cursor, tooltips and numbers
Cursor shows what it is	An anvil for repairs, ! and ? for quests, a hook for your bobber.
No set names on items	Leaves out the tooltip line with the equipment sets an item is in.
Commas in big numbers	1,234,567 instead of 1234567.
#C	
Frame rate
#C	Frame rate
On the loading screen	Lower = the computer draws less and loads faster.
Cap the frames	A cap a little under your screen's Hz keeps the computer cool.
Most frames a second
Cap in the background	While another window is in front.
Most in the background
#C	
ClassicAPI's combat log	What ClassicAPI writes and keeps while combat logging is on.
#C	ClassicAPI's combat log
Write the details	Health, power and place with each line. Bigger files.
Write movement too	Everyone's steps in a second file. Much bigger files.
Keep in memory	How long old lines stay. Longer = more memory.
Look of nameplates	Size, colours and how see-through they are: the Nameplates page.
ClassicAPI's meter	Its damage meter: the Meters page.
Behind my character	Turns the camera back behind your character.
#P	dlltarget	Targeting
#C	
Targeting	Who the Tab key picks, and action targeting: look at somebody and your spells go there. From ClassicAPI.
Back to normal	Every setting on this page as the DLL comes.
The Tab key	Who Tab picks, and in which order.
#C	The Tab key
Smarter Tab	Picks by who matters most, not only by who is nearest. The rules below need it.
While you fight
In PvP	In duels, free-for-all areas and battlegrounds.
Nothing but PvP targets	With "All PvP targets first": Tab skips everything else in PvP.
When nobody fits
Go on from who I clicked	Off: Tab starts again from the best one.
Look at who is in front	Enemies out of combat are left out only while one in combat is in front of you.
Reach in front
Reach behind	How near somebody behind you must be.
Forget the game's pick for	So long a target the game picked does not count as your last one.
#C	
Targets the game picks
#C	Targets the game picks
Target who attacks me	When you have no target.
Target who my spell hits	With action targeting: the enemy your spell landed on becomes your target.
Target who I heal	The same for friends.
Keep targets the game picked	Off: they change as easily as action targets.
Stop attacking on a new target	Off: your attack moves on to the new target.
#C	
Action targeting	Look at somebody and your spells go there, no click needed.
#C	Action targeting
Enemies
Friends
People and things to use	For the Interact key.
Make it my target	With no target of your own, the one you look at becomes it.
While I have a target
My own target counts first
Enemies: where
Friends: where
Things to use: where
Enemies: how far	0 = off.
Friends: how far	0 = off.
Things to use: how far
Strict distance	Things past it do not count, even if you could use them already.
#C	
What you see of it	How action targeting shows who it picked.
#C	What you see of it
Mark on enemies
Mark on friends
Mark on things to use
Always a mark	Also where the game shows something else already.
Mark size on nameplates	0 = no mark.
Mark size without a nameplate
Nameplate for the enemy	Shows it even while enemy nameplates are off.
Nameplate for the friend	Shows it even while friendly nameplates are off.
Nameplate for people to use
Tooltip for the enemy
Tooltip for the friend
Tooltip for things to use
Tooltip for my target
Tooltip stays for	0 = until you look away.
#P	dllpad	Gamepad
#C	
Gamepad	Play with a controller. From ClassicAPI; your buttons are in the game's Key Bindings menu like any key.
Back to normal	Every setting on this page as the DLL comes.
#C	Gamepad
Use a gamepad
Run where the stick points	Off: eight directions, as with the keyboard.
Walk until	Push the stick further than this to run.
Turn with the camera
Turn on the spot	The stick turns you instead of moving you sideways. 0 = off.
Rumble
Light in my faction's colour
#C	
Buttons	Buttons that act as a key or a mouse button.
#C	Buttons
Shift
Ctrl
Alt
Left click	While the stick moves the cursor.
Right click	While the stick moves the cursor.
A short press counts up to	Shift, Ctrl and Alt buttons let go sooner than this act as a button of their own.
#C	
Camera stick
#C	Camera stick
Sideways speed
Up and down speed
#C	
Cursor	The cursor, moved with the stick.
#C	Cursor
By itself in windows	The cursor comes when a window needs it.
On the login screen
For ground spells
Jumping ends it
Speed at the start
Gets faster by
Top speed
Height of the aim point	While the cursor is hidden: 0% is the bottom of the screen, 100% the top.
#C	
Touchpad	For controllers with one.
#C	Touchpad
Moves the cursor
Speed
Only a tap clicks	Off: pressing it down clicks too.
A tap is a right click
A tap is shorter than
#P	stnampower	nampower
#C	
nampower	The settings of nampower.dll: spell queueing (your next spell goes off with no gap from your ping), channels, ground spells, safety and chat bubbles. Saved by the game for all your characters.
Back to nampower's defaults	Every setting on this page back to what nampower ships with.
Spell queue	Press your next spell a little early and it goes off the moment the last one ends - no gap from your ping.
#C	Spell queue
Queue spells with a cast time	Frostbolt, Heal ... pressed during the last part of a cast go off right after it. nampower's default: on. (NP_QueueCastTimeSpells)
Queue instant spells	Instants on the global cooldown, pressed just before it ends. nampower's default: on. (NP_QueueInstantSpells)
Queue during channels	Spells pressed near the end of a channel wait for it (and channels can be queued). nampower's default: on. (NP_QueueChannelingSpells)
Queue ground spells	Blizzard, Flamestrike, Rain of Fire ... queued too (cast at your cursor). nampower's default: on. (NP_QueueTargetingSpells)
Queue on-swing spells	Heroic Strike, Cleave, Maul, Raptor Strike. Off by default since nampower 1.17.2. nampower's default: off. (NP_QueueOnSwingSpells)
Queue spells coming off cooldown	A spell with only a moment of cooldown left waits for it instead of 'Spell is not ready yet'. nampower's default: on. (NP_QueueSpellsOnCooldown)
Queue window	How long before a cast ends the next one can be queued. Bigger = easier, but a misclick is harder to take back. nampower's default: 500 ms. (NP_SpellQueueWindowMs)
Cooldown window	How much cooldown may be left for a spell to be queued. nampower's default: 250 ms. (NP_CooldownQueueWindowMs)
Ground spell window	The queue window for ground spells. nampower's default: 500 ms. (NP_TargetingQueueWindowMs)
On-swing wait	After an on-swing spell, how long before the next on-swing spell can be queued. nampower's default: 500 ms. (NP_OnSwingBufferCooldownMs)
#C	
Channels	Drain Life, Arcane Missiles, Blizzard, Mind Flay, Tranquility ...
#C	Channels
Channel queue window	How long before a channel ends the next spell can be queued. nampower's default: 1500 ms. (NP_ChannelQueueWindowMs)
End channels early by	This much of your ping is taken off the end of a channel, so the next spell starts sooner without losing the last tick. nampower's default: 75 %. (NP_ChannelLatencyReductionPercentage)
A new spell stops the channel	Outside the queue window, casting stops your channel at once (the game's own way). Off = it waits. nampower's default: off. (NP_InterruptChannelsOutsideQueueWindow)
Press twice to end it on the next tick	Press the same spell twice within 350 ms during a channel: it ends after its next tick. nampower's default: off. (NP_DoubleCastToEndChannelEarly)
#C	
Ground spells	Spells you aim on the ground with the green circle.
#C	Ground spells
Quick cast every ground spell	They land on your cursor at once, no circle to click. nampower's default: off. (NP_QuickcastTargetingSpells)
Quick cast by pressing twice	Press a ground spell twice to cast it at the cursor (the game would cancel the circle instead). nampower's default: off. (NP_QuickcastOnDoubleCast)
#C	
Safety	Stops a few costly accidents.
#C	Safety
Right-click doesn't change target in combat	Turning the camera with the right mouse button no longer picks someone else in a fight. nampower's default: off. (NP_PreventRightClickTargetChange)
Right-click doesn't attack PvP-flagged players	No accidental PvP flag from a right-click. nampower's default: off. (NP_PreventRightClickPvPAttack)
No mounting with 32 buffs	With a full buff bar the mount aura can't land and you could not get off again: this blocks the mount instead. nampower's default: on. (NP_PreventMountingWhenBuffCapped)
Spam protection	While the server answers your cast, more presses of it are ignored (spamming confuses the queue). nampower's default: on. (NP_SpamProtectionEnabled)
Retry spells the server turned down	'Not ready yet' / 'another action in progress' from the server: tried again by itself. nampower's default: on. (NP_RetryServerRejectedSpells)
#C	
Chat bubbles	Speech bubbles over heads.
#C	Chat bubbles
Bubble distance	How far away chat bubbles are still drawn. nampower's default: 60 yd. (NP_ChatBubbleDistance)
Bubbles for whispers	nampower's default: off. (NP_ChatBubblesWhisper)
Bubbles for raid leader and warnings	nampower's default: off. (NP_ChatBubblesRaid)
Bubbles for battleground chat	nampower's default: off. (NP_ChatBubblesBattleground)
#C	
Extras
#C	Extras
More on tooltips	Proc chance, internal cooldowns and item cooldowns on spell and item tooltips. nampower's default: on. (NP_EnableEnhancedTooltips)
Raid marks when alone	Marks work for you even out of a group (only you see them). nampower's default: on. (NP_EnableLocalSetRaidTarget)
Warlocks: keep Felguard / Doomguard autocast	Their autocast choices come back when you resummon or swap them. nampower's default: on. (NP_PreserveGreaterDemonAutocast)
#C	
Fine tuning (advanced)	Leave these alone unless you know why: nampower's defaults suit most connections.
#C	Fine tuning (advanced)
Smallest buffer	Added to each cast so the server never gets it too early. nampower adjusts it, never below this. nampower's default: 55 ms. (NP_MinBufferTimeMs)
Buffer after off-GCD spells	Wait after each spell that isn't on the global cooldown. nampower's default: 100 ms. (NP_NonGcdBufferTimeMs)
Biggest buffer step	How much the buffer may grow each time the server turns a cast down. nampower's default: 30 ms. (NP_MaxBufferIncreaseMs)
Tune the buffer from your ping	Uses your latency and the server's timings to set the buffer. nampower's default: off. (NP_OptimizeBufferUsingPacketTimings)
Newer off-GCD spell replaces the queued one	Two off-GCD spells of the same kind: the last one pressed goes. nampower's default: off. (NP_ReplaceMatchingNonGcdCategory)
#C	
Unit events (advanced)	nampower can send health / mana / aura events for every unit around you by GUID. In crowds that is a lot of events.
#C	Unit events (advanced)
Unit events by GUID	Health, mana and aura events for every unit near you, named by GUID (like SuperWoW). Add-ons that track any unit by GUID (DoT trackers, auto markers) want this. nampower's default: on. (NP_EnableUnitEventsGuid)
Filter the busiest GUID events	Keeps the GUID events but drops the ones that fire hundreds of times a second in raids (they have their own _GUID events). Keep it on. nampower's default: on. (NP_EnableUnitEventsGuidFiltering)
#P	stunitxp	UnitXP
#C	
UnitXP	Camera, nameplates, weather, targeting keys and a frame rate cap, from UnitXP_SP3.
UnitXP_SP3 v93 is needed for this page
#P	dllrings	Rings & dots
#C	
Rings & dots	Coloured rings on the ground under your target and round you (DucielPerf), and coloured dots on the minimap (VanillaHelpers). All of it is off until you pick it.
The rings need DucielPerf
Ring under your target	Lies on the ground and follows your target.
#C	Ring under your target
For
Size	From the middle to the line.
Colour
My own colour	Counts when "My own colour" is picked.
Style
Line strength
Fill	How strongly the inside is coloured. 0 = only the line.
Only in combat
#C	
Ring round you	Shows a distance: 5 for melee, 8 or 10 to stand apart, 30 for most spells.
#C	Ring round you
Distance	From you to the line.
Colour
My own colour	Counts when "My own colour" is picked.
Style
Line strength
Fill	How strongly the inside is coloured. 0 = only the line.
Only in combat
Show both for 10 seconds	Also while they are off. The one under your target needs a target.
#C	
The dots need VanillaHelpers
Your group on the minimap	Coloured dots for the people in your party or raid. They change once somebody has been near you.
#C	Your group on the minimap
Dots
Dot size
#C	
People and things on the minimap	A dot in a colour you pick for everything of that kind near you.
#C	People and things on the minimap
Mailboxes
Bankers
Auctioneers
Flight masters
Innkeepers
Repairs
Trainers
Vendors
Brainwashing device
Size of these dots
#P	addonskin	Skin any add-on
#C	
Skin any add-on	Give another add-on's window UpsiUI's look: its background, border, buttons, ticks, drop-downs, scroll bars, sliders, tabs and text.
Pick a window
#C	Pick a window
Pick a window	This window closes; point at the add-on's window within 5 seconds.
Skin the windows below	Off: nothing is skinned at login (a /reload puts the old look back on windows skinned already).
UpsiUI's font on their text	Their text in UpsiUI's font, at its own size. Off: their own font.
#C	
Skinned windows
#P	themes	Themes
#C	
Themes	One click changes the look of ALL of UpsiUI: colours, borders, backgrounds, fonts, bar textures, skins and glows of every module. Sizes, places and what is on stay as they are.
Ready-made
Your themes
#C	Your themes
Name	A name for the look you have now.
Save my look	Saves every look setting of every module as a theme.
#C	
Share
#C	Share
Theme string	Paste a theme string someone sent you, or copy one of yours from here.
Use pasted theme	Checks the string, saves it under Your themes and puts it on.
#P	readylayouts	Ready-made layouts
#C	
Ready-made layouts	Finished layouts, a different one for each spec of every class, and under them six sets for everyone. Another class's takes your own spells. Your own layout is saved under a name you pick before anything changes. Every part can be moved and changed afterwards. Parts your spec has no use for are switched off in it, for more FPS. The game loads once.
What it changes	Used the next time a layout is arranged.
#C	What it changes
Button size	How big the spell and action buttons are. The pictures above show it.
Leveling	Leveling: a big experience bar with numbers, more room for quests, one damage meter, no raid parts. Level 60: both meters, raid grid, raid tools, food and flasks. Automatic goes by your level.
Combat text too	Every layout has its own: places, sizes, letters, movement and crits made for that spec. Off: combat text stays switched as it is.
Map, menu and buffs too	The map in the corner with its icons down the side, the small menu over it, your buffs beside it.
Hide action bars until the mouse is over them	The main bar stays; the cooldown rows show what is ready.
#P	pvplayouts	PvP layouts
#C	
PvP layouts	Ten for everyone, and two for every spec: one for arenas and duels, one for battlegrounds. The enemy's cast bar is big, your focus stands beside your target, enemy players have a list, your killing blows a line of their own. Any class can use any of them, with its own spells. Buttons, macros, click casting, gear sets and totem sets stay yours. Your own layout is saved first.
#P	foreverlayouts	Forever layouts
#C	
Forever layouts	One for each class and nine for everyone. Each puts everything somewhere else: map, chat, meters, buffs, quests, bars. Any class can use any of them, with its own spells. Only looks and places change: buttons, macros, click casting, gear sets and totem sets stay yours. Your own layout is saved first.
#P	foreverclassic	Forever Classic layouts
#C	
Forever Classic layouts	The game's own portraits, map, buffs and cast bar in Forever's calm, with clean buttons. Any class can use them, with its own spells. Only looks and places change: buttons, macros, click casting, gear sets and totem sets stay yours. Your own layout is saved first.
#P	classiclayouts	Classic layouts
#C	
Classic layouts	Blizzard's own frames, nothing copied: the gryphon bar, portraits, map, buffs and cast bar, in eight arrangements the game never had. Any class can use them, with its own spells. Only looks and places change: buttons, macros, click casting, gear sets and totem sets stay yours. Your own layout is saved first. What you had picked on Blizzard UI comes back when you leave.
#P	sharedscreens	Shared layouts
#C	
Shared layouts	Layouts made by other players. Pick class, spec, role or date, or type a name. Click one to use it: your own is saved first, under a name you pick. It is fitted to your screen. Right-click for more.
With a friend, by code	The same layout as text, for Discord or the forum. Works on every realm.
#C	With a friend, by code
Layout code	Paste a code here, or copy yours from here.
Use this code	Checks it, saves your own layout first and puts it on.
My layout as a code	Your layout as it is now, as text to send.
#P	layouts	Your layouts
#C	
Your layouts	Layouts - Normal, Raid, PvP and any you make - each remember where every frame is (everything you move in Move frames), whether the meters show, a gear set and, only if you tick Its own spells, the spells on your action bars. Switch with the button on your screen (click = next, right-click = pick), /layout, or a tile here. Whatever you arrange while in a layout is kept for it. A talent spec can pick a layout too (Gear > Talent specs): changing spec at the Brainwashing Device switches to it, with that spec's own spells in it.
Saved layouts	Click one to switch: it asks first, and the layout you are in is saved. Right-click to rename it, change its picture or colour, or delete it.
#C	Saved layouts
Move frames	Arrange this layout: what you move is kept for the layout you are in.
Keys for this layout	Your keys are the same in every layout. Here you give the layout you are in some of its own (Key Map).
Copy this layout to the others	Start the other layouts from this one.
#C	
Automatic
#C	Automatic
Open world	The layout that goes on here.
Dungeons	The layout that goes on here.
Raids	The layout that goes on here.
Battlegrounds	The layout that goes on here.
Arenas	The layout that goes on here.
#C	
|cff33b2ffNormal|r	What else the Normal layout changes.
#C	|cff33b2ffNormal|r
Meters shown
Its own spells	This layout keeps its own spells, items and macros on the action bars: what you put there while in it comes back when you switch to it. (A talent spec with its own spells keeps them per layout instead.) Off unless you tick it: switching layouts never touches your action bars otherwise.
Gear set	Put on when this layout goes on.
#C	
|cffff8c26Raid|r	What else the Raid layout changes.
#C	|cffff8c26Raid|r
Meters shown
Its own spells	This layout keeps its own spells, items and macros on the action bars: what you put there while in it comes back when you switch to it. (A talent spec with its own spells keeps them per layout instead.) Off unless you tick it: switching layouts never touches your action bars otherwise.
Gear set	Put on when this layout goes on.
#C	
|cffe53f3fPvP|r	What else the PvP layout changes.
#C	|cffe53f3fPvP|r
Meters shown
Its own spells	This layout keeps its own spells, items and macros on the action bars: what you put there while in it comes back when you switch to it. (A talent spec with its own spells keeps them per layout instead.) Off unless you tick it: switching layouts never touches your action bars otherwise.
Gear set	Put on when this layout goes on.
#P	dotgeneral	OctoDoTs
#C	
OctoDoTs	One row for each enemy: its health, raid mark and every debuff on it - yours and the raid's - with real timers. Cursive Raid, built in and faster. With ClassicAPI the timers are the server's (talents and haste included); with SuperWoW alone they are counted from the casts it sees; without either it shows your target only. /dot cast <spell> spreads a DoT to the best enemy without it.
Test on my tracker (20 s)	The real tracker shows the made-up enemies for 20 seconds, so you can place it. Click again to stop.
Move frames	Drag the tracker where you want it.
Reset position	Puts the tracker back on its first place (Cursive's Reset UI Frames).
Display	What each row shows and how.
#C	Display
Show health bar	Off: no bar, only the name and the icons.
Show unit name
Show health %
Show raid icons
Invert bar layout	The icons on the left of the bar, the raid mark on its right.
Reverse bars upwards	New rows grow up from the bottom.
#C	
Your target
#C	Your target
Always show current target	Your target gets a row even when the filters would hide it.
Lock the order in combat	In a fight every enemy keeps its row and new ones are added at the bottom, so clicking through them never makes the list jump. Sorted again when the fight ends.
Target on top	Your target's row is always the first (out of combat while the order is locked).
Highlight target	Your target's row has an edge in your accent colour.
#C	
Window and clicks
#C	Window and clicks
CC / reflect transparency	Crowd-controlled enemies (Polymorph, Banish, Sap...) and ones with a spell reflect fade, so you leave them alone.
Out-of-range / line-of-sight stripes	Stripes over enemies too far away or out of sight to cast at.
Stripes from	How far away an enemy gets its stripes.
Title	"OctoDoTs" over the rows.
Backdrop	A dark panel behind the rows.
Click to target	Click a row to target it (SuperWoW, no target swap needed to see it), right-click for the next raid mark.
When it shows
#C	
Debuff border	A coloured edge on each icon by whose it is.
#C	Debuff border
Own class debuffs	Your own DoTs and debuffs.
Own raid debuffs	Raid debuffs you put up yourself (your Sunder, your Curse of the Elements...).
Other class debuffs	Other players' debuffs.
Other raid debuffs	Raid debuffs from other players.
Border width
Border opacity
#C	
Debuff order	Which group of icons comes first beside the bar. A group on the other side sits past the raid mark, away from the rest.
#C	Debuff order
Front
Middle
Rear
Last
Swap side (other side)	One group on the far side of the bar.
Your own icons
#C	
Debuff timer	The time left on each icon, and its stacks.
#C	Debuff timer
Show timers
Duration timer colour
Tenths under	Shows 2.4 instead of 3 in the last seconds (0 = never).
Warning time	Under this, the timer takes the colour below and the expiring sound plays.
Decimal duration colour	The timer's colour in the warning time.
Stack counter colour
#C	
Target armor	Each enemy's armour, read live (SuperWoW), and how much the raid has taken off it.
#C	Target armor
Show armour
Colour indicator	Green, then yellow, then red as the armour drops.
Shows
Position
Shield icon
Armour text size
Position offset
#C	
Sounds and alerts
#C	Sounds and alerts
Resist / immune word	RESIST, IMMUNE, MISS... over the row when your debuff fails.
Resist sound
Expiring sound	Once when one of your debuffs goes under the warning time.
#C	
Multi-DoT	Macros that put your DoT on the best enemy that lacks it - no target swap with SuperWoW. Your old Cursive macros (/cursive multicurse ...) work too while Cursive is off.
#P	dottarget	Target bar
#C	
Target bar	A row of icons: your own debuffs on your target - DoTs and bleeds - with the time left and a shade that drains as they run out. Pick below which to always track and which to ignore. Move it in layout mode.
What shows	OctoDoTs' two displays: the bars (every enemy with its debuffs, Cursive style) and this target bar (your debuffs on your target as icons).
#C	What shows
Show	Both: the bars and the target bar. Bars only: the target bar is off. Target bar only: the bars stay away (they still show in layout mode so they can be moved).
#C	
Test on my bar (20 s)	Shows the bar with the made-up debuffs for 20 seconds, to place it.
Move frames	Drag the bar where you want it.
Reset position	Under your character again.
Your spells	Your class's debuffs, and any you have put on a target since. Click an icon: green = always track, red = ignore, none = shown when up.
#C	Your spells
Add a spell	A debuff by name (its icon shows once you have used it), then Enter. It is tracked.
#C	
What it shows
#C	What it shows
Shows	All of mine: every debuff you put on the target, except ignored ones. Only tracked: just the green ones.
Order
Tracked ones while missing	Grey icons for tracked debuffs that are not on the target - what to put on next.
Only in combat
#C	
Look
#C	Look
Icon size
Gap
Room for icons	How many icons wide the bar's box is (layout mode shows this box).
Grows
Time left on the icon
Shade drains as it runs out
Red under	The time text and edge turn red when this little is left.
Opacity
#P	dotraid	Raid debuffs
#C	
Raid debuffs	The debuffs the whole raid wants on a boss: armour, spell damage and weapon procs.
#C	Raid debuffs
Show the raid's debuffs
Show your own debuffs
Show other players' class debuffs	Every other debuff on the enemy (Thunder Clap, Hamstring...).
Show missing debuff icons	Grey icons for the armour / spell debuffs ticked here that nobody has put up yet.
Include own raid debuffs in order	Your own raid debuffs sort into the raid order below instead of their own group.
#C	
Change order	The order of the raid's debuffs on each row, first to last.
#C	Change order
Reset order	The order of the list below.
#C	
Armor reduction
#C	Armor reduction
Faerie Fire |cffff7d0a(Druid)|r
Expose Armor |cfffff569(Rogue)|r
Curse of Recklessness |cff9482c9(Warlock)|r
Sunder Armor |cffc79c6e(Warrior)|r
Puncture Armor |cffa0a0a0(Procs)|r
#C	
Spell vulnerability
#C	Spell vulnerability
Fire Vulnerability |cff69ccf0(Mage)|r
Winter's Chill |cff69ccf0(Mage)|r
Shadow Weaving |cffffffff(Priest)|r
Burning Zeal |cffffffff(Priest)|r
Curse of the Elements |cff9482c9(Warlock)|r
Curse of Shadow |cff9482c9(Warlock)|r
Shadow Vulnerability |cff9482c9(Warlock)|r
#C	
Weapon procs
#C	Weapon procs
Armor Shatter |cffa0a0a0(Procs)|r
Spell Vulnerability |cffa0a0a0(Procs)|r
Thunderfury |cffa0a0a0(Procs)|r
Elune's Radiance |cffa0a0a0(Procs)|r
Elune's Twilight |cffa0a0a0(Procs)|r
Elune's Rage |cffa0a0a0(Procs)|r
Elune's Wrath |cffa0a0a0(Procs)|r
Elune's Grace |cffa0a0a0(Procs)|r
Elune's Ire |cffa0a0a0(Procs)|r
Enable all
Disable all
#P	dotclass	Class debuffs
#C	
Class debuffs	Every class's debuffs the tracker knows, by class: tick the ones you want to see on enemies (they show in the raid's group). Armour, spell vulnerability and weapon procs are on the Raid page. Your own debuffs always show - by their caster, any class.
Warrior
#C	Warrior
Demoralizing Shout	tank
Thunder Clap	tank
Mortal Strike	healing
Intimidating Shout	cc
Enable all
Disable all
#C	
Rogue
#C	Rogue
Wound Poison	healing
Sap	cc
Enable all
Disable all
#C	
Hunter
#C	Hunter
Hunter's Mark	utility
Freezing Trap	cc
Scatter Shot	cc
Wyvern Sting	cc
Enable all
Disable all
#C	
Mage
#C	Mage
Polymorph	cc
Ignite	personal
Enable all
Disable all
#C	
Warlock
#C	Warlock
Curse of Tongues	utility
Curse of Weakness	utility
Banish	cc
Enslave Demon	cc
Fear	cc
Howl of Terror	cc
Seduction	cc
Enable all
Disable all
#C	
Priest
#C	Priest
Shackle Undead	cc
Mind Control	cc
Psychic Scream	cc
Enable all
Disable all
#C	
Druid
#C	Druid
Demoralizing Roar	tank
Hibernate	cc
Enable all
Disable all
#C	
Paladin
#C	Paladin
Judgement of Light	utility
Judgement of Wisdom	utility
Judgement of the Crusader	utility
Hammer of Justice	cc
Enable all
Disable all
#C	
Procs
#C	Procs
Gift of Arthas	utility
Potent Venom	utility
Enable all
Disable all
#C	
Never show	Debuffs never drawn, yours or anyone's.
#C	Never show
Names	Debuff names, with commas between them: Mind Flay, Hamstring
#P	dotdisplay	Display
#C	
Display	Sizes, spacing and text of the tracker.
Test on my tracker (20 s)	The real tracker shows the made-up enemies for 20 seconds, so you can place it. Click again to stop.
Move frames	Drag the tracker where you want it.
Reset position	Puts the tracker back on its first place (Cursive's Reset UI Frames).
UI frame
#C	UI frame
Scale
Opacity
Font scale	All the tracker's text at once.
Bar texture
Bar colour
Own bar colour
#C	
Layout
#C	Layout
Max debuffs	Icons beside the bar per row.
Max targets	Rows per column.
Columns
Health bar spacing	Between rows.
Debuff icon spacing
Enemy order
Update speed	How often the debuffs are read. Lower = fresher, higher = lighter.
#C	
Sizes
#C	Sizes
Health bar width
Health bar height
Raid icon size
Debuff icon size
#C	
Text
#C	Text
HP text size
Name text size
Name length	Widest the name may be (0 = up to the health text).
#C	
Timer position
#C	Timer position
Timer size
Timer horizontal
Timer vertical
#C	
Stack counter
#C	Stack counter
Stack size
Stack horizontal
Stack vertical
#P	dotfilter	Filter
#C	
Filter	Which enemies get a row.
Show only
#C	Show only
In combat	Enemies in combat (your target always counts with "Always show current target").
Hostile	Hostile ones only (no neutral mobs).
Target	Only your target.
Attackable
Player	Only players.
Not player	Only NPCs.
Within range
Range	How far "Within range" reaches.
Has raid mark
Has my debuff	Only enemies with one of your debuffs (Cursive's "Has curse").
Not ignored	Leave out the names in the ignore list.
Use patterns	Ignore list entries are Lua patterns (Cursive's "Use regex"): ^Flamewaker matches every Flamewaker.
#C	
Ignore list
#C	Ignore list
Add name	Type a name (or pattern), press Enter.
Add target	Your target's name.
Remove last
Clear
#P	dotprofiles	Profiles
#C	
Profiles	Whole tracker setups saved by name for every character on this account, ready-made looks, and strings to share.
Ready-made	One click sets the tracker up for a job. Your sizes and places stay.
Profile management
#C	Profile management
Select profile
New name	A name for Save as new (press Enter, then the button).
Load
Save	Over the selected profile.
Delete
Save as new
Include frame position in profiles
#C	
Export / import	Export writes every setting as text; copy it (Ctrl+C) and give it to a friend. Paste one in and Import. Nothing in the text is run: only setting lines are read.
#C	Export / import
Export
Import
#P	octobginfo	OctoBG
#C	
OctoBG	OctoBG is a separate add-on by the maker of UpsiUI: everything for battlegrounds and world PvP. It is free. With it installed this section holds its settings.
OctoBG is not installed
What you are missing
How to install it	Pick one of the three ways. All of them keep your UpsiUI settings.
After that
#P	mmmap	Minimap
#C	
Minimap	The map's look: a ready-made look, its shape, border, size and opacity, the side bar for its buttons and the spell art around it. Buttons and texts round it are on "Buttons and text".
Display	The map itself.
#C	Display
Look	A ready-made look: shape, border and art in one pick. Buttons, sizes and places stay as they are. Plain looks first, spell-art looks after.
Shape
Size	Or Shift + wheel over the map in the preview.
Your arrow	The size of your own arrow on the map.
Opacity
Opacity in combat
Zoom back out after	The map zooms all the way out after this long (0 = never).
#C	
Border	A crisp line round the map, or UpsiUI's frame.
#C	Border
Border style	Solid line: a line of its own size on the square map, the shape's outline on the others. UpsiUI frame: the square map only.
Border colour
Line size	On the square map.
Your own colour	Used when the colour is "Your own colour".
#C	
Glow	A glow round the map, made for its exact shape so it sits evenly all the way round. Colours can follow your class or accent, shift between two colours or run through the rainbow, and it can pulse, breathe, beat, flicker or send a light running round a round map.
#C	Glow
Glow	Soft hugs the edge; Tight stays close; Wide reaches far; Neon is a bright line on the edge; Halo is a ring with a gap; Double is two thin lines; Inner glows inside the map's edge.
Colour	Your colour: the swatch below. Shifting: fades between your colour and the second one. Rainbow: runs through every colour (one round every four cycles).
Glow colour	Its colour, and with the slider in the picker how strong it is (the strength counts in every colour mode).
Second colour	The colour it shifts to with "Shifting between two".
Over the map	Off: under the map, so only the part outside the edge shows. On: over it too (Neon looks sharper on). Inner glow is always over the map.
Blend	Glow brightens what is under it. Normal paints over it - with a dark colour that makes a shadow.
Animation	Pulse: smooth up and down. Breathe: slow and calm. Heartbeat: two quick beats. Flicker: a living flame. Running light: a bright arc runs round the map (round map only).
Speed	Seconds for one pulse, beat, colour shift or one run round the map.
Dimmest	How far a pulse, breath, beat or flicker dims: 0% = out, 100% = no change.
Show
#C	
Glow in combat
#C	Glow in combat
Own colour in combat	The glow takes the combat colour while you fight.
Combat colour
Flash when pinged	The glow flashes bright when someone pings the map.
Try combat	The preview shows the glow as in combat for 5 seconds.
Try a ping	The preview's glow flashes as when the map is pinged.
#C	
Buttons	Where the map's buttons go: the side bar, its size and every button are on Buttons and text.
#C	Buttons
Button settings	Which buttons, gaps, the strip, mouse-over - and every button and text round the map.
#C	
Spell art	Up to three layers of the game's spell art round the map (the spell-art looks set these). The game's glow pictures are not quite centred - for an even glow use the Glow card above.
#C	Spell art
Layer	Pick a layer, then its art below. None switches a layer off.
Art
Over the map	Off: under the map, showing only round its edge.
Colour and opacity
Blend	Glow brightens what is under it; Normal paints over it.
Art size	% of the map's size.
Spin	Degrees a second; minus turns the other way.
#C	
Hide by itself	The minimap and everything on it (zone name, clock, buttons, the bar under it) hide while you are in these places, and come back when you leave.
#C	Hide by itself
In battlegrounds
In arenas
In raids
In dungeons
Say so in chat
#P	mmparts	Buttons and text
#C	
Buttons and text	Everything on and around the map. Pick a part - here or by clicking it in the preview - then set when it shows, its size and its place. Drag parts in the preview to fit any shape.
Put every part back	Every button and text around the map goes back to UpsiUI's own place and size.
Side bar	The map's buttons in one tidy bar along a side of the map, all the same size. Mail and the battleground queue take a place only while they show.
#C	Side bar
Side	Where the bar goes. Off: each button sits on the map.
Tracking	In the bar. Off: it sits on the map as before.
Mail	In the bar. Off: it sits on the map as before.
Battleground queue	In the bar. Off: it sits on the map as before.
Addon buttons arrow	In the bar. Off: it sits on the map as before.
Zoom in / out	In the bar. Off: it sits on the map as before.
Friends button	A small icon that opens that window. Only in the bar.
Quest log button	A small icon that opens that window. Only in the bar.
UpsiUI options button	A small icon that opens that window. Only in the bar.
Friends, quests and options at the other end	The bar's own icons sit at the far end of the side, apart from the map's buttons.
Button size
Gap between buttons
Distance from the map
Buttons start	From which end of the bar the buttons line up.
Shows
Strip behind the buttons	A dark strip round all the boxes, in UpsiUI's frame colour. Off: just the boxes.
#C	
Part	The part you picked. Click a part in the preview to pick it there.
#C	Part
Part	The part to change. Or click it in the preview.
Shows	Mouse over the map: it shows while the mouse is over the map.
Size	Or Shift + wheel over it in the preview.
Left / right	Or drag it in the preview.
Up / down
Put it back	UpsiUI's own place and size for this part.
#C	
Details	Settings that belong to one part only.
#C	Details
Clock time
Zone name in a black box	A plain box behind the name, just as wide as the name.
Coordinates corner	Picking a corner puts the coordinates in it.
Bar under the map says	What the bar shows. Takes a reload.
Box behind the bar	Off: only the bar's words, no box.
Tracking when off	A question mark when no tracking is on. Takes a reload.
#C	
Addon buttons	Other addons' minimap buttons, gathered into a panel the arrow opens.
#C	Addon buttons
Gather addon buttons	Off: every addon button stays on the map. Takes a reload.
Panel opens	The arrow moves to that edge unless you dragged it.
Open at login
Close in combat
Buttons a row
Button size	0 = as big as fits the map's width (they never grow then); more = that size in px.
Gap
#P	bfbuffs	Buffs
#C	
Buffs	Your buffs, debuffs and weapon buffs by the minimap, the buff bars on your unit frames, and your totems. The Blizzard switch above puts the game's own buff frame back.
Move frames	Drag your buffs, debuffs and bars where you want them.
Reload for buff bars	The buff bars are made when you log in: switching one on or off shows after a reload.
Buffs and debuffs	The icons next to the minimap.
#C	Buffs and debuffs
Show buffs
Show debuffs
Icon size	Or Shift + wheel over the icons in the preview.
Spacing
Buffs per row
Debuffs per row
Buffs grow	Which way a row of buffs fills from its first icon.
Debuffs grow
New rows go	Under the first row, or above it (for buffs at the bottom of the screen).
#C	
Time left	How the time left shows on your buffs, debuffs and weapon buffs. The preview shows each change.
#C	Time left
Time style	How the time left is written.
Time colour	UpsiUI colours: the colours of Action Bars > Buttons > Cooldowns (minutes, hours, the last seconds). Fade: green when fresh, yellow at half, red at the end.
My time colour	Used with Time colour: My colour.
Time position	Under the icon, or inside it: in the middle, along its top or along its bottom edge.
Text outline	A black edge round the numbers, a thick one, or only a soft shadow.
Text size	-1 = UpsiUI's own text size.
No time above	Long buffs (an hour of Fortitude) show no time until they are this close to the end. 0 = always show the time.
Running out at	The last seconds of a buff: the time turns UpsiUI's "low" colour (and the icon can blink). 0 = off.
Blink when running out	The icon blinks in the last seconds set just above.
Time left as a sweep	A clock wipe over each buff as it runs out.
Sweep the other way	The dark part grows as the time runs out (with ClassicAPI).
#C	
Hidden buffs	Hold Ctrl and right-click a buff on your screen to hide it. These never show: not by the minimap, not on your player frame, not on your timer bar.
#C	Hidden buffs
Buffs to hide	Ctrl + right-click a buff on your screen and its name is added here. Or write names, with # between them. Take a name out to show that buff again.
Hide Defensive State and similar	Defensive State, Defensive State 2, a priest's Enlighten Dummy and the Berserking a troll gets from being hit. The game means them to be hidden. The real troll Berserking still shows.
Hide the tracking buff	Find Herbs, Find Minerals, Track Beasts... count as buffs on 1.12. On: they stay off the buff bar and your player frame (the tracking button by the map still shows them).
#C	
Weapon buffs	Poisons, oils and sharpening stones on your weapons.
#C	Weapon buffs
Show weapon buffs
In a row of their own	Off: first in the buff row.
Per row
Weapon buffs grow	In a row of their own.
#C	
Consolidated buffs	Like WotLK: long buffs go into one icon in the buff row. Hover it to see them, click it to keep the box open.
#C	Consolidated buffs
Consolidate long buffs	Raid buffs, world buffs and food go into one icon, so the short ones stand out.
Longer than	Buffs with more time left than this go into the icon. When they run lower they come back out, so you see them run out.
Buffs without a timer too	Auras, stances, tracking and other buffs that never run out.
Per row in the box
#C	
Buff bars	Bars with each aura's time left, on your unit frames. Switching a bar on or off needs a reload.
#C	Buff bars
Your buffs	Change the your buffs bar.
Your debuffs	Change the your debuffs bar.
Target's debuffs	Change the target's debuffs bar.
Show this bar	Shows after a reload.
Unit frame fonts
Order
Width	-1 = as wide as the unit frame.
Height
Bar
Border
Text
#C	
Buff bar colours
#C	Buff bar colours
Bar in the aura's type colour	Magic blue, curse purple, poison green, disease brown.
Border in the aura's type colour
Text in the aura's type colour
Colour by stacks
#C	
Buff bar filter
#C	Buff bar filter
Only your own debuffs	Target's debuffs only (experimental).
Filter
Only under	Auras with more time left than this are not shown (seconds).
Always show	On this bar only. Aura names, separated by #.
Never show	On this bar only. For your buffs everywhere: the Hidden buffs tab. Aura names, separated by #.
#C	
Totems	Your shaman totems with their time left.
#C	Totems
Direction
Icon size
Spacing
Background
Sweep the other way	With ClassicAPI.
#P	home	Home
#C	
Home	The quickest way to everything. The buttons along the top and bottom work on every page.
Your DLLs are out of date
Easy on the eyes
#C	Easy on the eyes
No flashing or moving	One click for a calm window: no NEW marks, no moving glows, twinkling lights or flames in the options. Click again and it is all back. (/upsinew still lists what is new.)
#C	
Quick setup	Too much on screen? Pick how much of UpsiUI you want. The core UI (frames, bars, chat, bags, map) always stays.
#C	Quick setup
Clean screen while idle	Your player frame, action bars, buffs, meters and panels fade away while you are at full health, out of combat and have no target, and come back at once when anything happens or the mouse is on them. Chat and minimap stay. What fades, and when: Quality of Life > Frame fade.
Like the original pfUI	UpsiUI's own nameplates, bags, tooltips and windows, and every extra off, so your own Outfitter, aux and threat meter can do their jobs. Your layout stays.
#C	
First steps
#C	First steps
Show me the basics	Five short steps: open the options, move a frame, right-click a preview, add an extra, and where to get help.
#C	
Set up your screen
Play
Christmas lights	The lights round this window, with the Christmas skin.
#C	Christmas lights
Twinkle	How the lights round the window flash.
Light colours	Warm gold like the picture, or red, green, gold and blue.
#P	bagsocto	Bags
#C	
Bags	One window for all your bags and one for the bank, in the Octo look: a title bar to drag them by, a search box, a bag bar that shows or hides each bag's slots, free slots and money at the bottom, and a sort button. Bagnon's ideas, written fresh for 1.12 on UpsiUI's own bag slots. Bank bags not bought yet show red in the bank's bag bar: click one at the banker to buy it.
Open my bags	Shows or hides your real bag window.
Sort my bags	Sorts your bags (instantly with ClassicAPI, else one item at a time).
Reset positions	Puts both windows back where they start.
Window	Size and shape of both windows.
#C	Window
Bag columns	Slots per row in the bag window.
Bank columns	Slots per row in the bank window.
Slot size
Spacing	Gap between slots.
Scale
Background opacity
Lock position	The windows no longer move when dragged.
#C	
What it shows	Parts of the windows, each on or off.
#C	What it shows
Title	Your name in the title bar.
Search box	Type to dim every item that does not match (names and tooltip text).
Bag bar	A button per bag: click to show or hide its slots, drag to move the bag. The arrow in the title bar toggles it too.
Free slots	Free / all slots at the bottom (red when full, gold when nearly).
Money	Your gold at the bottom of the bag window.
Sort button	Sorts the window's items: instantly with ClassicAPI, else one item at a time.
#C	
Item marks	Small marks on items so you can see at a glance what is new, junk, for a quest or no use to you.
#C	Item marks
New item glow	A breathing glow on items you got since you logged in (looted, bought, made, from mail or a trade). Mouse over an item and its glow stops. With ClassicAPI the client marks them itself; without it, an item counts as new when you had none of it a moment before.
Glow colour
Clear when the bags close	Closing your bag window stops every glow. Off: they glow until you mouse over them.
Junk coin	A coin on grey (poor) items: the ones a vendor buys for scrap.
Quest marks	A ? on quest items, a yellow ! on items that start a quest.
Red tint on items you can't use	Gear you can't wear and items you can't use show red (UpsiUI's tooltip check; ClassicAPI answers first when you have it). Switching it on without ClassicAPI takes a reload.
Its colour
Clear new items	Stops every new-item glow now.
#C	
Slot order	How the slots fill the grid.
#C	Slot order
Each bag on a new row	Every bag starts its own row, so you can tell them apart.
Last slot first	Reverses the order: the last bag's last slot comes first.
#C	
Which bags	Hidden bags keep their items; their slots are just not drawn. Same as clicking them in the bag bar.
#C	Which bags
Backpack	Show this bag's slots.
Bag 1	Show this bag's slots.
Bag 2	Show this bag's slots.
Bag 3	Show this bag's slots.
Bag 4	Show this bag's slots.
Bank	Show this bag's slots.
Bank bag 1	Show this bag's slots.
Bank bag 2	Show this bag's slots.
Bank bag 3	Show this bag's slots.
Bank bag 4	Show this bag's slots.
Bank bag 5	Show this bag's slots.
Bank bag 6	Show this bag's slots.
#C	
Title bar colour	A soft wash of colour behind each window's title.
#C	Title bar colour
Bag window
Bag window: my own colour	Used when the bag window is set to My own colour.
Bank window
Bank window: my own colour	Used when the bank window is set to My own colour.
#P	bagcats	Bag categories
#C	
Bag categories	Your bag and bank windows sorted into labelled groups - Quest Items, BoE, Gear, Food, Metal & Stone and the rest - side by side where they fit (Bagshui's idea, written fresh). Each category has a rule made of simple checks; an item goes to the first category in the list that it matches, or to one that names it, and anything left goes to Other. The loot filter uses the same rules.
Categories	In order: an item goes to the first one it matches. Click a name to edit it.
#C	Categories
New category	Adds a category at the end of the list.
Back to the defaults	The list as it came, close to Bread's: Quest Items, BoE, Gear, Food ... Junk.
#C	
Edit: Quest Items	The picked category's name, rule and assigned items.
#C	Edit: Quest Items
Name	Shown over its group in the bags.
Save rule	Uses the rule in your bags now.
Undo	Back to the saved rule.
Try it on an item	An item ID, or part of the name of something in your bags or bank.
Assign the Try it item	Adds the item in the Try it box to this category's items.
Remove this category	Its items go to the next category they match.
#C	
Look	How the groups show in the bags.
#C	Look
Group names	Each group's name in small gold letters over its slots.
#C	
How rules work	The checks a rule can use.
#P	mtwindows	Meter windows
#C	
Meter windows	Pick a window with the tabs above the preview (or make a new one), then change it card by card: each card is one part of the window - the picture on its title says which. Every window has its own settings; the preview shows the one you are editing and every change shows at once. Click a part of the preview to jump to its card. Hover any setting for what it does.
Where your windows go	Bottom panel: the window sits in the window above the bottom-right bar, sharing it edge to edge with the others there (one fills it, two take half each, three a third) - up to 3. Floating: it stays exactly where you put it on the screen (Move frames, or drag its title bar).
#C	Where your windows go
Panel side	Which bottom panel the docked windows sit in. Left: over the left chat window.
Open / shut the bottom panel	The same as the arrow at the right end of the bottom-right bar.
Panel arrow options  >	The arrow on or off (Chat & Panels > Panels).
#C	
Start with a look	Ready-made looks: background, border, title bar, bar texture, spacing and icons in one click. Change anything afterwards in the cards below.
What it shows	The display this window opens with and the fight it follows (its title bar changes both while you play).
#C	What it shows
Display	Damage done, healing, interrupts, deaths, threat... the same list as the title bar's menu.
Fight	Current: the fight you are in (or the last one). Overall: everything since the last reset.
#C	
The window	Size, background, border, and how it shows in and out of combat.
#C	The window
Width	How wide the window is when it floats. You can also drag its corner. In the bottom panel the windows share the panel evenly instead.
Height	How tall the window is when it floats (more height = more bars). In the bottom panel: the panel's height.
Background	The colour and see-through of the window behind the bars.
Border	The edge round the window. Soft glow and Accent follow your accent colour.
Border colour	Used by the border choice "Own colour".
Opacity in combat	How solid the whole window is while you fight.
Opacity out of combat	How solid it is when nothing is going on. 0 hides it.
Hide	Keep the window off the screen in or out of combat.
Lock size and place	Locked: it cannot be dragged or resized by accident.
#C	
Title bar	The strip at the top: the display's name, the fight, and the buttons.
#C	Title bar
Show the title bar	Off: only the bars show. Right-click the window for its menu.
Height	How tall the strip is.
Background	The colour behind the title.
Title in the accent colour	On: the title takes your accent colour. Off: the colour below.
Title colour	The title's colour when it is not in the accent colour.
Title font	The writing of the title and the fight.
Title size	How big the title is.
Show the fight	The time and name of the fight beside the title.
#C	
Title bar buttons
#C	Title bar buttons
Menu button	The button that opens the display menu.
Report button	The button that sends the window to chat.
Reset button	The button that clears the data (it asks first).
Padlock button	Lock or unlock the window: unlocked, drag the title to move it and the corner to resize it.
#C	
Bars	The coloured bars, one per player or row.
#C	Bars
Height	How tall each bar is.
Spacing	The gap between bars.
Texture	The pattern of the bar's fill.
Colour	Class colour: each bar takes its player's class. One colour: every bar the same.
One colour	The colour used when Colour is "One colour".
Bar opacity	How solid the coloured part is.
Behind the bars	The empty part of each row (what is left of the bar).
Grow	Which end the first bar is at.
#C	
Bar borders and your bar
#C	Bar borders and your bar
A border round each bar	A thin line round every bar.
Bar border colour	The colour of that line.
Under the mouse	The colour a bar lights up in when you point at it (click it for its breakdown).
Mark my own bar	Find yourself fast: a border or a different colour on your own bar.
My bar's colour	The border or bar colour used by "Mark my own bar".
#C	
Pictures	The class picture on each bar.
#C	Pictures
Class picture	A small picture of each player's class on their bar.
Picture size	How big it is. Bar height: as tall as the bar.
Where	On the left of the name, or at the right end of the bar.
#C	
Words	The name on the left and the numbers on the right.
#C	Words
Font	The writing of the names and numbers.
Name size	How big the names are.
Number size	How big the numbers on the right are.
Outline	A dark edge round the letters so they read on any bar.
Shadow	A soft shadow under the letters.
Rank numbers	1. 2. 3. before the names.
Numbers	The order of total, per second and percent on the right.
Per second	Show the per-second figure.
Percent	Show the share of the whole.
In brackets	(472, 22%) or just 472, 22%.
#C	
Colours of the words	A colour for each kind of text. Pick "My own colour" and set it with the colour box beside it.
#C	Colours of the words
Names	White, the player's class colour, or one colour of your own.
Names: my colour	Used when Names is "My own colour".
Numbers	The main number on the right.
Numbers: my colour	Used when Numbers is "My own colour".
Small numbers	The per-second and percent figures and their brackets.
Rank numbers	The 1. 2. 3. before each name.
#C	
Status bar	A strip under the bars with three things of your choice.
#C	Status bar
Show the status bar	The strip under the bars.
Left	What the left third shows (time, your value, fight, clock, fps, ping).
Middle	What the middle shows.
Right	What the right shows.
#C	
Share this look	Copy this window's look as text to give to a friend, or paste one in. What the window shows, its fight and its lock are not part of it.
#C	Share this look
This window's look	Click, then Ctrl+A and Ctrl+C to copy.
Copy this look	ClassicAPI puts the look on your clipboard: paste it anywhere with Ctrl+V.
Paste a look here	Paste (Ctrl+V) and press Enter: this window takes it.
#C	
Where they are	Lost a window off the screen? Reset puts it back.
#C	Where they are
Find my meters	Every meter window back on the screen: its starting place, a size you can see, not see-through, shown. Use it when a window is off the screen, tiny or gone.
Reset positions	Every meter window back to its starting place in the middle of the screen.
Move frames	Layout mode: drag the meter windows (and everything else) where you want them.
Show / hide all	The same as clicking the meters button on your screen.
Meters button on the screen	A small button that shows or hides every meter window. Shift + drag moves it; right-click opens these options.
#C	
Try it without a fight	A made-up fight so you can try every display and its breakdown.
#C	Try it without a fight
Open a breakdown	Turns test mode on and opens the breakdown of window 1's top bar.
#C	
Remove this window	Window 1 stays; the others can go.
#C	Remove this window
Remove window	Takes this window away for good (window 1 cannot be removed).
#P	mtdata	Meter data
#C	
Meter data	What the meters track and keep.
Every window	How every meter window draws - damage, healing, threat and the rest.
#C	Every window
Smooth bars	With ClassicAPI the bars glide to their new size in the client itself (no extra work for the add-on, the same speed at any frame rate); a bar that now shows someone else jumps. Without ClassicAPI: plain bars (threat keeps its own glide).
Neat columns	Per second, total and % in columns of their own, right-aligned, so the numbers line up down the window; a narrow window drops per second first, then total. Off: one line of numbers on the right.
Column headings	Small grey "/s  Total  %" over the numbers (the threat window's own: Meters > Threat window).
Fit the lines	Windows shrink to the lines they show (no empty space under them), up to their size. Off: they stay the size you drag them to.
#C	
Meters
#C	Meters
Use the meters	After a reload.
Ask to reset in a new instance
#C	
Combat log source	Where the meters read what happens. ClassicAPI's combat log gives every hit, heal, cast, interrupt, dispel and aura exactly - with the spell's own number, who cast a debuff and what a dispel removed. Without it the meters read the chat log's text lines, which works with less detail.
#C	Combat log source
Use ClassicAPI's combat log	On: exact events when ClassicAPI is installed. Off: always the chat log's text lines.
#C	
ClassicAPI's damage meter	ClassicAPI 1.22 and newer counts your group's damage, healing, interrupts, dispels, damage taken, deaths and damage to enemies inside the DLL, one session per fight, a boss fight always its own. With this on, windows showing the current fight or Overall take those numbers from it - less work for the game in big raids. Earlier fights, the breakdown, uptime, threat and every other display stay ours.
#C	ClassicAPI's damage meter
Use ClassicAPI's damage meter numbers	Current fight and Overall: damage, DPS, healing, HPS, interrupts, dispels, damage taken, deaths and enemy damage taken come from ClassicAPI. Switches its counting on for this character, which also loads ClassicAPI's own meter window. |cffff8c4dOff by default: with some d3d9.dll graphics wrappers the game crashed while that window loaded (ERROR #132). Try it, and switch it off again if the game crashes.|r
Show ClassicAPI's own meter window too	Its retail-style window. Off: it stays hidden and only our windows show.
Compare our numbers with ClassicAPI	Prints ours and ClassicAPI's totals for the current fight in chat (also /upsimetercheck, /upsimetercheck overall).
#C	
Tracking
#C	Tracking
Merge pets into their owner
Everyone nearby (battlegrounds)
Fights kept
Keep fights after a relog	Overall and your last fights are still there after you log out or /reload. Very long raids keep the newest fights. Reset the meters to clear them.
#C	
Avoidable damage	Damage a player took from something they could have stepped out of: breath, sweeps, fire on the ground. Show it with the display "Avoidable Damage Taken" (the title menu > Damage).
#C	Avoidable damage
Falling, lava, slime and fire	Damage from the environment counts as avoidable.
Spells that count	Names (English, as the combat log spells them) separated by ;. Damage from these that a player takes counts as avoidable. Change it as you learn the fights.
Add the last spell that hit me	Takes the last spell that damaged you (in a fight) and adds it to the list.
Put the list back	Back to the built-in list.
#C	
Fights	How fights are kept and timed, as in Details!.
#C	Fights
Merge trash	Trash fights in a row become one "Trash" fight; boss fights stay apart.
New fight after a pause of	Pack to pack: when nobody in your group deals or takes damage for this long, the fight ends and the next pack is a new one, even if you never left combat. Boss fights never split. 0 = only when the whole group leaves combat.
Switch to the new fight	When a fight starts, windows showing an earlier one show it.
Per second over	Active: each player's own active time (Details' activity). Whole fight: the fight's length (Details' effective time).
Do not keep trash fights	Only boss fights stay in the list (the overall still counts the trash).
#C	
Numbers, reports and tooltips
#C	Numbers, reports and tooltips
Numbers
Report lines	How many players a report sends.
Tooltips on the bars
Tooltip lines
Windows snap together	A window dropped near another sits flush against it.
Snapped windows move together	Off by default. When on, dragging a window moves every window snapped against it. Hold Alt while you start dragging to move one on its own (and pull it away).
#C	
Custom displays	Your own displays: one spell's damage, healing, casts or damage taken, or one buff's or debuff's uptime, per player. They show under Custom in a window's title menu once a spell is set.
#C	Custom displays
Display 1: name	Leave empty to use the spell's name.
Display 1: shows
Display 1: spell or aura	Exactly as the game writes it, e.g. Sunder Armor.
Display 2: name	Leave empty to use the spell's name.
Display 2: shows
Display 2: spell or aura	Exactly as the game writes it, e.g. Sunder Armor.
Display 3: name	Leave empty to use the spell's name.
Display 3: shows
Display 3: spell or aura	Exactly as the game writes it, e.g. Sunder Armor.
Display 4: name	Leave empty to use the spell's name.
Display 4: shows
Display 4: spell or aura	Exactly as the game writes it, e.g. Sunder Armor.
Display 5: name	Leave empty to use the spell's name.
Display 5: shows
Display 5: spell or aura	Exactly as the game writes it, e.g. Sunder Armor.
#P	thwindow	Threat meter
#C	
Threat meter	Your threat on the mob you target, from the server (the same answers TWThreat shows): only in a party or raid, on a mob in combat. Your threat window lists everyone; the line at its top says where you pull aggro and - with what your DoTs and casts still add - when. A label by your target's nameplate turns yellow near your cap and red past it, and a popup and a sound warn you.
Open my threat window	Opens your threat window (a meter window locked to threat - its display menu cannot switch it away). An existing window showing threat becomes it.
Find my meters	Every meter window back on the screen, at a size you can see, and shown.
Unlock it	The window stays, but its display menu can switch it to damage, healing... again.
Its look  >	Bars, fonts, colours and size of the window: Meters > Windows, on its tab.
Try it in a demo	A pretend raid fight: the threat window fills, and the demo bar's Events menu has Overthreat and DoTs pull.
Hide	Keep the threat window off the screen out of combat (or in combat). Same as Hide on its Windows tab.
#C	Threat meter
Ask the server for threat	After a reload.
Keep threat in fight reports	Everyone's threat on your target is kept with each fight, once a second. Open a player in the meter and pick the Threat tab: the top 5 through the fight, with the tank's line, so you can see who burst and when. Only while the server sends threat (in a group, target in combat).
Players kept per fight	How many people's threat each fight keeps (the highest at each moment). 40 = the whole raid. Applies to fights from now on.
Lines on the Threat chart	How many lines the Threat tab draws: the one you opened, the tank, then the highest. The table under the lines always lists everyone kept.
Also while I target a friend	For healers: target the tank and see the threat on the tank's enemy. Uses the numbers the server sends your group; until some come in, an estimate from the fight.
Solo with a pet too	Out of a group with your pet tanking (Voidwalker, hunter pet): you and your pet's threat on your target, ESTIMATED from your hits (the server sends threat to groups only). In a group the server's exact numbers are used as before.
% of the pull point	Each player's % is of where THEY pull aggro (110% of the tank in melee range, 130% at range): 100% = the boss turns to them. Nobody but the one the boss is on ever shows 100%. Off: % of the tank's threat.
Update speed	How often the server is asked (seconds). Lower = faster numbers, a little more traffic. Each answer is on screen the moment it arrives.
Window redraw	How often all meter windows redraw (seconds). Lower = smoother, a little more work.
#C	
Info lines	The panel at the top: where you pull aggro, and what DoTs still add or who pulls next (whoever is soonest). It always takes the same room, so number 1 and everyone under it never move for it.
#C	Info lines
Calm bars	Deep bar colours with the full class colour only as a thin line at the bar's end, and info lines as plain words. Off: every bar filled in its full colour.
Pull line	Where the boss turns to you and how much room is left (its number green with room, gold when close, red past it). With what is on its way: "Pull in 4 s". As the tank: your lead on the next player.
DoTs line	Whose DoTs take them closest to their pull point - you or anyone - by name in class colour, "in 4 s" when they will pull, and the threat their DoTs still add.
Next to pull line	Whoever pulls aggro next at their pace within the countdown's seconds (the DoTs line names whose DoTs do it). Each player's line shows their own seconds as well.
Column headings	Small grey "Threat  %" over the numbers.
TPS column	Threat per second for everyone, over the last few seconds (it goes first when the window is narrow).
Ground	Behind the info lines.
Fill	How far along a line is (your threat towards the pull point), with Calm bars off.
Room left	The pull line's number and mark while you have room.
Getting close	Within 10% of the pull point.
Past it / countdown	Past the pull point, and every player's seconds before they pull.
Your DoTs	The DoTs line's mark and number.
Next to pull	The next-to-pull line's mark and number.
Back to our colours	Every info line's colour (and the label's safe / close / past colours) back to UpsiUI's own.
#C	
What is on the way	Like incoming heals on a health bar: the threat your DoTs will still add with the ticks they have left, and the spell you are casting. Warlocks and other DoT classes see when they will pull aggro - even if they stop now - and can stop or move to the tank in time. Learnt from your own ticks and hits in the fight (a DoT counts once it has ticked once).
#C	What is on the way
Show threat on the way	Your line and the pull line in the threat window get a lighter part (red when it pulls you), the pull line says "DoTs pull in 4 s" or "aggro in 4 s", and the label shows "72% > 88%".
Show "aggro in" from	Seconds before you pull that the countdown shows on the label and the threat window.
Popup before I pull	"AGGRO IN 3 s" / "DOTS PULL AGGRO IN 3 s" in the middle of the screen, with the sound on the Label & warnings page.
Popup at	Seconds before you pull.
#P	mtthreat	Threat meter
#C	
Threat meter	Your threat on the mob you target, from the server (the same answers TWThreat shows): only in a party or raid, on a mob in combat. Your threat window lists everyone; the line at its top says where you pull aggro and - with what your DoTs and casts still add - when. A label by your target's nameplate turns yellow near your cap and red past it, and a popup and a sound warn you.
Sample on my target (8 s)	Your threat label shows a made-up reading on your target for 8 seconds. Click again to stop.
Test the popup
Test "DoTs pull"	The popup a few seconds before what is already on its way pulls you.
I am a tank	A tank is never told to hold off on threat and gets no popups or sounds; damage dealers keep every warning.
#C	I am a tank
Never warn me as a tank	Auto: you count as a tank while you hold aggro, in Defensive Stance, (Dire) Bear Form, with Righteous Fury or Rockbiter Weapon, or marked tank on the raid frames - and once seen in a fight you stay one until it ends, so stance dancing never sets the warnings off. Always: never warn me. Never: warn me like a damage dealer.
#C	
Your cap	How much threat you allow yourself before the label turns red and the popup shouts.
#C	Your cap
Stay under	Your threat as a share of the reference below.
...of	The pull point: where the mob turns to you (110% of the tank's threat in melee, 130% at range). The top player: stay behind the tank; the top two or three: behind the off-tank or a big hitter too.
Yellow from	The label turns yellow at this share of your cap.
Safe 70%
Push 90%
Edge 100%
#C	
Label	The label by your target's nameplate (or in a box you place).
#C	Label
Show the label
Show it as
Where	A box I place: move the "Threat Box" with Move frames.
Across
Up / down
Text size
Outline
With aggro: the next player	"Aggro  next 92%" - for tanks.
...and their name	"Aggro  next Jaina 92%".
#C	
Colours	Safe, near and past your cap: Threat window > Info lines - the label uses the same colours.
#C	Colours
Aggro
#C	
Popups	A big line in the middle of the screen, once each time you cross your cap.
#C	Popups
Shout when I pass my cap
Also when I pull aggro	"AGGRO!" - tanks may want this off.
Message
Sound
Which sound	Picking one plays it.
#P	stbars	Swing Timer
#C	
Swing Timer	Bars counting down to your next swing, your target's next swing and your next Auto Shot or wand shot - WeaponSwingTimer's bars, built in. Swings come from SuperWoW, ClassicAPI or nampower when one runs (the exact hand), else from the combat log.
Test on my bars (20 s)	Your real bars run a made-up fight for 20 seconds, so you can place them. Click again to stop.
Move frames	Drag the bars where you want them.
Look	The same looks for every bar.
#C	Look
Style	A whole look in one pick: texture, border, shadow, spark, height and colours. The settings under it change one piece at a time.
Bar	The bars' texture: any of UpsiUI's bar textures.
Border
Thickness	In screen pixels. 0 = the border's own.\n(behind the "..." on Border)
My own colour	(behind the "..." on Border)
Border colour	(behind the "..." on Border)
Shadow	A soft shadow round the bars. 0 = none.
How dark	(behind the "..." on Shadow)
Back opacity	The empty part of the bar.
Back colour	(behind the "..." on Back opacity)
Texture on it too	The empty part shows the bar's texture instead of a flat colour.\n(behind the "..." on Back opacity)
Gap between hands	The space between the main and the off hand bar.
#C	
Spark and hit	What shows as the bar moves and as the swing lands.
#C	Spark and hit
Spark	A bright line where the bar ends.
Kind	(behind the "..." on Spark)
Size	(behind the "..." on Spark)
Spark colour	(behind the "..." on Spark)
Flash on a hit	The bar lights up for a moment as the swing lands.
Warn before the hit	The bar changes colour this long before the swing. 0 = off.
Warning colour
#C	
Text	The letters on every bar. Their size is on each bar's Height line.
#C	Text
Font
Outline
Time as	The second number is your attack speed right now, with every haste and slow on you.
#C	
Your swing	Main hand on top; the off hand under it when you dual wield.
#C	Your swing
Show it
Texture	Only for this bar.\n(behind the "..." on Show it)
Border	Only for this bar.\n(behind the "..." on Show it)
Grows to the	(behind the "..." on Show it)
Icon	A picture beside the bar: your weapon, your target's face or the shot.
Width
Height	Or Shift + wheel over it in the preview.
Text size	(behind the "..." on Height)
Opacity in combat	(behind the "..." on Height)
Opacity out of combat	(behind the "..." on Height)
Fade when idle	Goes to its out-of-combat opacity a moment after the last swing.\n(behind the "..." on Height)
Off hand bar
Both in one bar	The off hand as a thin bar inside the main hand's.
Bar fills up	Off: the bar empties as the swing comes.
#C	
Your swing: text
#C	Your swing: text
Hand's name	Main hand / Off hand.
Where	(behind the "..." on Hand's name)
Time left
Colours
Main hand
Off hand
Text
While you cast (Slam)	What your swing does while you cast a spell with a cast time, like Slam. Pauses: it waits and goes on from where it was when the cast ends (this server). Starts again: a new full swing when the cast lands (the old 1.12 rule). As the game client says: ClassicAPI's own timer, untouched.
#C	
Queued attacks	The main hand bar changes colour while an attack waits on your next swing.
#C	Queued attacks
Heroic Strike / Raptor Strike
Cleave
Maul
#C	
Target's swing	Your target's swing at you; shows while you fight it.
#C	Target's swing
Show it
Texture	Only for this bar.\n(behind the "..." on Show it)
Border	Only for this bar.\n(behind the "..." on Show it)
Grows to the	(behind the "..." on Show it)
Icon	A picture beside the bar: your weapon, your target's face or the shot.
Width
Height	Or Shift + wheel over it in the preview.
Text size	(behind the "..." on Height)
Opacity in combat	(behind the "..." on Height)
Opacity out of combat	(behind the "..." on Height)
Fade when idle	Goes to its out-of-combat opacity a moment after the last swing.\n(behind the "..." on Height)
Bar fills up
Name
Where	(behind the "..." on Name)
Time left
Bar
Text
#C	
Auto Shot and wand	A wand: one bar, full when the next shot is ready. Auto Shot (hunters): the reload, then the half-second aim (moving restarts it).
#C	Auto Shot and wand
Show it
Texture	Only for this bar.\n(behind the "..." on Show it)
Border	Only for this bar.\n(behind the "..." on Show it)
Grows to the	(behind the "..." on Show it)
Icon	A picture beside the bar: your weapon, your target's face or the shot.
Width
Height	Or Shift + wheel over it in the preview.
Text size	(behind the "..." on Height)
Opacity in combat	(behind the "..." on Height)
Opacity out of combat	(behind the "..." on Height)
Fade when idle	Goes to its out-of-combat opacity a moment after the last swing.\n(behind the "..." on Height)
One bar	Auto Shot: reload and aim in one bar (its colour changes for the aim). A wand is always one bar.
Bar fills up
Texts
Name	(behind the "..." on Texts)
Time	(behind the "..." on Texts)
Text	(behind the "..." on Texts)
Reload / wand
Aim
Multi-Shot clip zone	A red zone on the reload: a Multi-Shot started in it pushes your next Auto Shot back.
Clip zone
#C	
Aimed and Multi-Shot	A cast bar for your Aimed Shot and Multi-Shot.
#C	Aimed and Multi-Shot
Show it
Texture	Only for this bar.\n(behind the "..." on Show it)
Border	Only for this bar.\n(behind the "..." on Show it)
Grows to the	(behind the "..." on Show it)
Icon	A picture beside the bar: your weapon, your target's face or the shot.
Width
Height	Or Shift + wheel over it in the preview.
Text size	(behind the "..." on Height)
Opacity in combat	(behind the "..." on Height)
Opacity out of combat	(behind the "..." on Height)
Fade when idle	Goes to its out-of-combat opacity a moment after the last swing.\n(behind the "..." on Height)
Aimed Shot
Multi-Shot
Bar fills up
Texts	The shot's name and the time left.
Name	(behind the "..." on Texts)
Time	(behind the "..." on Texts)
Text	(behind the "..." on Texts)
Latency	A red part at the cast's end as long as your latency: you can move once the bar reaches it.
Bar
Latency part
#C	
Warrior: Slam	Marks on your main hand bar for Slam (warriors who know it).
#C	Warrior: Slam
Show Slam marks
Slam window	How much of the swing's end is marked: Slam started in it delays your next swing the least.
GCD mark	A spark 1.5 s before the swing: an attack after it still leaves the global cooldown done in time for Slam.
With one-handers too	Off: only with a two-hander.
#C	
Paladin: seal twisting	Lines on your main hand bar for seal twisting (paladins).
#C	Paladin: seal twisting
Twist line	0.4 s before the swing: change seal after it and both seals hit.
GCD line	1.5 s before the swing: the last moment to start a 1.5 s global cooldown that ends in time.
Line height	How far the lines stand out above and below the bar.
#P	autoloot	Auto Loot
#C	
Auto Loot	Loots every corpse near you in one go when a mob dies, when you stop moving and when a fight ends - no clicking. Right-click one corpse yourself and the others around it are looted too (hold Shift: only that one). It waits while you move, cast, hold a loot window open or a scan is still running. Needs the ClassicAPI DLL (Install UpsiUI DLLs.bat).
Loot filter	Rules for what is taken and what is left on the corpse.
When to loot	Each reason is its own switch. A request that has to wait (moving, casting) is kept and done as soon as it can.
#C	When to loot
A mob dies near you	Loots right after a kill. Only mobs inside loot range count.
You stop moving	Loots whatever is around you each time you come to a stop.
During combat	Off: waits until the fight is over, then does one pass.
Remind me when loot is left	Once a session, when one of your rules leaves loot on a corpse, a small window says which rule and can switch it off. Never in a fight.
#C	
In a group	Under the group's loot threshold anyone may take an item. This is what Auto Loot and the loot key take of it.
#C	In a group
In a group, take	Only for items under the loot threshold, and only in a party or raid; alone nothing changes. Coins and quest items are always taken. A Take rule of the Loot Filter still takes its items. What is left stays on the corpse: right-click it to take it yourself.
#C	
Loot key	One key loots every corpse around you, also with Auto Loot off.
#C	Loot key
Loot everything around me	Loots all corpses in reach without opening a window or changing your target. As master looter it then opens the corpses with loot to hand out; press it again for the next one.
Improve the DLL's loot keys	DucielPerf's, WeirdUtils' and ClassicAPI's loot keys run Auto Loot: your target stays and the loot filter and master loot rules count. Off: the keys work as their DLL made them.
One click opens a corpse	A corpse you right-click always opens, also while Auto Loot is busy: if the game ignored the click it is asked again.
#C	
Master looter	Only while you are the master looter. Everything under the loot threshold is looted as usual; these are for the rest.
#C	Master looter
Items that don't bind	Bind on equip items at or over the loot threshold: which ones stay on the corpse for you to hand out. The rest goes straight to you while you have bag space. Bind on pickup always stays. WhoDidIt's auto master looting, when on, gives them out instead.
Open what's left to hand out	After a kill or a stop, corpses with loot to hand out open one after the other and stay open until you close them; never in a fight. Off: only the loot key does this.
#C	
Timing	The defaults suit most people.
#C	Timing
Kill range	A death further away than this is ignored.
After a kill	How long to wait after a death before looting (the corpse needs a moment).
After stopping	You must stand still this long before it loots; moving again cancels it.
#C	
Loot log	What it picked up: items from your loot messages and the money you gained.
#C	Loot log
Keep a log
Combine matching items	One row per item with its total. Off: every loot with its time, newest first.
Chat summary	One line in chat after each pass: how many items and how much money.
Open the log at login
Lock the log window	It stays where it is (Move Frames still moves it).
Window width
Window height	Shows as many rows as fit.
Open the log	Show the loot log window.
Clear the log	Forget everything in the log.
Add sample rows	Fill the log with a few made-up rows to see how it looks.
#P	lootfilter	Loot filter
#C	
Loot filter	Auto Loot asks these rules about every item on the corpses around you. Top to bottom, the first rule that matches decides: take it or leave it on the corpse. An item no rule matches is taken. With a Leave rule on, corpses are opened one after the other instead of all in one go. Nothing is looted and then thrown away. In a group, items at or over the loot threshold are always left for the master looter or the roll.
How rules work	Each rule is a box of items, plus (advanced) a text rule that matches whole kinds of items.
#C	How rules work
Show the text rules (advanced)	Text rules match whole kinds of items, like every grey item or every piece of ore, without listing them one by one.
#C	
1.  Quest items	Rules are checked from the top; the first that matches decides.
#C	1.  Quest items
Use this rule
When it matches
Name
Move up	Checked one place earlier.
Move down	Checked one place later.
Delete	Remove this rule.
#C	
2.  Grey items (vendor trash)	Rules are checked from the top; the first that matches decides.
#C	2.  Grey items (vendor trash)
Use this rule
When it matches
Name
Move up	Checked one place earlier.
Move down	Checked one place later.
Delete	Remove this rule.
#C	
3.  White armour and weapons	Rules are checked from the top; the first that matches decides.
#C	3.  White armour and weapons
Use this rule
When it matches
Name
Move up	Checked one place earlier.
Move down	Checked one place later.
Delete	Remove this rule.
#C	
4.  Cloth, ore, bars and herbs	Rules are checked from the top; the first that matches decides.
#C	4.  Cloth, ore, bars and herbs
Use this rule
When it matches
Name
Move up	Checked one place earlier.
Move down	Checked one place later.
Delete	Remove this rule.
#C	
More rules	Add a rule, or go back to the four this started with.
#C	More rules
Add a rule	A new rule at the bottom.
Back to the defaults	Throws your rules away and puts the starting four back.
#C	
Try it	See what the filter would do with an item.
#C	Try it
Item	An item ID (2589) or a link (Shift-click an item while typing here). The game must have seen the item.
#P	gather	Gathering
#C	
Gathering	Lists the herb and ore nodes near you with how far away they are and an arrow pointing at them, so you don't have to keep watching the minimap on a route. It only sees what the game has loaded around you (about the range you can see the node in the world). Priority nodes go to the top and can ping when they appear. Needs the ClassicAPI DLL (Install UpsiUI DLLs.bat).
What to look for	Which kinds of node the box looks for.
#C	What to look for
Herbs
Ore and stone
Fishing pools	Schools and wreckage you can fish from.
Treasure chests	Every chest in the quest database.
Only what I can gather	Hides nodes your Herbalism, Mining or Fishing skill is too low for, and a whole profession you don't have.
Extra object IDs	More objects to look for by their game object ID, for example a custom node or a chest: 12345=Name, 67890 (the name is optional).
#C	
Priority	Nodes set to Priority on the lists below.
#C	Priority
Tell me when one appears	When a priority node comes into sight the box flashes.
With a sound
With a chat line
#C	
The box	Move it with Move Frames.
#C	The box
Rows	How many nodes it lists at most.
Width
Looks per second	How often it checks. 2 is plenty; more costs a little more.
Hide when nothing is near	Off: it says "No nodes in sight".
Show a sample	Fill the box with three made-up nodes to place and size it. Click again to stop.
Check the client	Prints what the game answers for the nodes near you (for bug reports).
#C	
Remembered on the map	Every node you come near is remembered - for all your characters - and shown on the world map, so zones the quest database knows nothing about (Moonwhisper Coast...) fill in as you play. Works with the box above switched off too. Needs ClassicAPI.
#C	Remembered on the map
Remember the nodes I pass	Herbs, veins and pools the finder sees are kept with their place.
Show them on the world map	A small flower, pick or fish where each one was seen; hover for its name.
Show / hide button on the world map	A "Show / hide map icons" button at the map's top right, under the quest menus: switches for your remembered herbs, ore and pools and for every list of the quest database (herbs, ore, chests, rares, vendors...), and Hide everything. They stay as you set them.
Where the button goes	Top right: under the quest menus, and it steps down past another add-on's button (Softspoken, Atlas...). Or put it in a corner of its own.
Pin size
Ask for this zone's	Asks your guild and group for the nodes they remember in the zone you are in. It also asks by itself when you enter a zone.
Forget this zone's	Drops the nodes remembered in the zone you are in.
Forget all	Click twice: every remembered node, in every zone.
#C	
Herbs	Off, Show or Priority for each herb.
#C	Herbs
Peacebloom	Needs 1 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Silverleaf	Needs 1 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Earthroot	Needs 15 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Mageroyal	Needs 50 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Briarthorn	Needs 70 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Stranglekelp	Needs 85 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Bruiseweed	Needs 100 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Wild Steelbloom	Needs 115 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Grave Moss	Needs 120 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Kingsblood	Needs 125 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Liferoot	Needs 150 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Fadeleaf	Needs 160 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Goldthorn	Needs 170 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Khadgar's Whisker	Needs 185 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Wintersbite	Needs 195 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Firebloom	Needs 205 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Purple Lotus	Needs 210 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Arthas' Tears	Needs 220 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Sungrass	Needs 230 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Blindweed	Needs 235 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Ghost Mushroom	Needs 245 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Gromsblood	Needs 250 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Golden Sansam	Needs 260 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Dreamfoil	Needs 270 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Mountain Silversage	Needs 280 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Plaguebloom	Needs 285 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Icecap	Needs 290 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Black Lotus	Needs 300 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
#C	
Ore and stone	Off, Show or Priority for each vein and deposit.
#C	Ore and stone
Copper Vein	Needs 1 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Tin Vein	Needs 65 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Incendicite Mineral Vein	Needs 65 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Silver Vein	Needs 75 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Ooze Covered Silver Vein	Needs 75 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Lesser Bloodstone Deposit	Needs 75 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Iron Deposit	Needs 125 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Indurium Mineral Vein	Needs 150 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Gold Vein	Needs 155 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Ooze Covered Gold Vein	Needs 155 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Mithril Deposit	Needs 175 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Ooze Covered Mithril Deposit	Needs 175 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Truesilver Deposit	Needs 230 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Ooze Covered Truesilver Deposit	Needs 230 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Dark Iron Deposit	Needs 230 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Small Thorium Vein	Needs 245 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Ooze Covered Thorium Vein	Needs 245 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Hakkari Thorium Vein	Needs 250 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Rich Thorium Vein	Needs 275 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Ooze Covered Rich Thorium Vein	Needs 275 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Small Obsidian Chunk	Needs 305 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
Large Obsidian Chunk	Needs 305 skill. Off: never shown. Priority: listed first and pings when it comes into sight.
#C	
Fishing pools	Off, Show or Priority for each kind of pool.
#P	qolgeneral	Quality of life
#C	
Quality of life	The small helpers in one place: vendor and loot, the map, tooltips, screen glows, error messages, and helpers that are whole modules. Each setting is in one place only.
Proc check	Find the internal cooldown of a weapon's proc. Press Watch and attack a level 60 dummy for a few minutes: it shows how often each proc fires, how many a minute, and the shortest gap between two procs, which is about the internal cooldown. Buff procs (Crusader) and damage procs (like Decapitate) both show.
#C	Proc check
Open Proc check	A small window: press Watch, then hit a dummy. Also /upsiproc.
#C	
Quiver	Keeps your quiver or ammo pouch topped up from your bags by itself: an empty quiver slot gets a stack, a part stack is filled up.
#C	Quiver
Fill my quiver	Moves ammo from your normal bags into your quiver or ammo pouch whenever there is room.
Which ammo
Also in combat	Off: it waits until you leave combat.
Say it in chat	A line in your chat for each stack moved.
Fill now	One step now, and what it found (also /lazy quiver).
#C	
World buffs	When a head is handed in (Onyxia, Nefarian, Rend, Hakkar), a bar counts down to the buff landing, with its name and where. Passed on to your guild and group with UpsiUI, so you see it anywhere. /wb lists the last drops.
#C	World buffs
World buff warnings	A bar with the buff, where it lands and the seconds to it. Takes a reload to switch on or off.
Popup	A line in the middle of the screen when a drop starts.
Sound	The raid warning sound when a drop starts.
#C	
Vendor
#C	Vendor
Auto sell grey items	Grey items are sold when you open a vendor.
Always sell...	Pick an item from your bags: it is sold at every vendor, with the greys.
Never sell...	Pick an item from your bags: it is never sold, even when it is grey.
Take off a list...	Pick an item on either list to take it off.
Auto repair	Everything is repaired when you open a vendor that repairs.
#C	
Map and tooltips
#C	Map and tooltips
UpsiUI minimap button	A button on the minimap: click opens these options, right-click moves frames, drag moves it round the map. The Esc menu's UpsiUI button is there too, skin or not.
Reveal the whole map	Areas you have not been to show on the world map.
Map exploration points	Marks the spots that count for exploration.
Colour of unseen areas	The tint of the parts you have not been to.
Class colours on the map	Your group's names on the world map and the battle map.
Group dots	How big your group and raid show on the map.
Map tooltip size
Zoom into the world map	Mouse wheel over the map zooms in where the cursor is (up to 4x), drag moves the view, a new zone starts whole again (Magnify built in). Shift + wheel: map opacity, Ctrl + wheel: window size. Steps aside when Magnify, Cartographer or MetaMap is loaded. Takes a reload.
Ping on you when the map opens	The game's ring that marks you each time the world map opens. Off: no ring.
Boats and zeppelins on the map	Where each boat and zeppelin is right now, worked out from its route. It gets exact once you or a guild / group member with UpsiUI sees one move (ClassicAPI).
Never open the battle map	The game's small zone map (Shift-M) pops up by itself whenever the server shows a battle or world PvP bar. This keeps it shut.
Tooltip settings	What every tooltip shows and how it looks, with a live preview: the Tooltip page.
#C	
Screen and messages
#C	Screen and messages
Glow: in combat	A soft glow round the screen's edge while you fight.
Glow: you have aggro	The edge glows while a mob is on you.
Glow: low health	The edge glows when your health is low.
Glow strength	For the three glows above.
Add-on errors in chat	Lua errors print in chat instead of a pop-up.
One line of red errors	"Not enough mana" and friends: one line at a time.
No red error text	Hides the red error messages in the middle of the screen.
"Screen Captured" message	The game's message after a screenshot.
#C	
Combat logging	While combat logging is on every fight is written to the Logs folder three times (the game, SuperWoW and ClassicAPI), and nothing cleans it up. You only need it to upload raid logs. /upsilogs off | raids | keep.
#C	Combat logging
Combat logging	Leave it: as you or your add-ons set it. Always off: switched off at every login and loading screen. Raids only: on inside raids, off everywhere else. With OctoLink on, its raid logging wins.
LOG button while logging	A small red LOG button under the map while combat logging is on: click switches it off, right-click opens the Logs window.
Logs window	What fills the Logs folder, and how big ClassicAPI's logs are.
#C	
Auto attack	Your auto attack starts by itself on the target you pick once it is in melee reach. Stop it yourself and it leaves that target alone until you pick another. /autoattack on | off | why, or a key: Key Bindings > UpsiUI: auto attack.
#C	Auto attack
Players too	Also start on enemy players (PvP).
Neutral mobs too	Also start on yellow (neutral) mobs you target.
Only in combat	Only once you are in combat - it never starts a fight.
Not on crowd control	Never on a target that is sheeped, sapped, gouged, blinded, asleep or trapped.
Melee reach	Yards counted as in reach when the game's own check is not there (ClassicAPI has it).
#C	
Helpers	Whole little modules: on or off takes a reload (the Reload button turns gold).
#C	Helpers
Cancel form when needed	A spell that needs you out of a form or off a mount cancels it for you. (Takes a reload.)
Feign death health	Shows a feigning hunter's real health. (Takes a reload.)
Click items to auction / trade	Clicking a bag item puts it in the auction search, the sell slot or trade. (Takes a reload.)
Mouseover casting	/upsicast and /upsimouse cast on the unit under the mouse without changing target. (Takes a reload.)
Farm map	/farm: a big see-through map for gathering. (Takes a reload.)
AFK camera	The camera spins round you with a clock while you are away. (Takes a reload.)
Chat copy button	A button on the chat to copy its last lines. (Takes a reload.)
Whisper forwarding	A chat button that forwards whispers to another character. (Takes a reload.)
Friend and guild list extras	Last seen, class and zone colours, notes on friends. (Takes a reload.)
Friend groups	Your own groups in the friends list, such as Raiders or PvP. Right-click a friend > Move to group. Click a heading to fold it, right-click it to rename, move or remove it. (Needs the extras above.)
Clean macro history	/run, /script and /cast lines stay out of the chat history. (Takes a reload.)
Minigames on flights (OctoArcade)	The quiz and aim trainer: pop up on flights, /arcade, /quiz, /aim. (Takes a reload.)
#C	
Add-ons UpsiUI already does	At login UpsiUI asks about each switched-on add-on that does the same as a part of UpsiUI. "No" is remembered; the button below asks again.
#C	Add-ons UpsiUI already does
Ask about them again	Asks about each switched-on add-on that UpsiUI already does, even ones you said No to.
#P	qolraid	Raid tools
#C	
Raid tools	A small window with Ready Check, Convert to Raid, Disband, a pull countdown and the eight target markers. Move it in layout mode (Move Frames). 1.12 has no world markers of its own: WeirdUtils' marker bar below adds them when its DLL is installed.
Window
#C	Window
Show it	When the Raid Tools window is on screen.
Start folded	Only its title bar until you open it.
Size	The window's scale.
Show it now	Shows the window whatever the group (Show it: Always).
Move it	Layout mode: drag its box.
#C	
Molten Core runes	Sees a raid member douse a rune in Molten Core and says in raid chat which one and by whom, with the count; on the 7th, that Majordomo is up. Needs SuperWoW to see douses. Only one person with UpsiUI posts (the raid leader first). /douse lists the runes.
#C	Molten Core runes
Molten Core runes	Rune douses in raid chat. Takes a reload to switch on or off.
Say it	Who posts a douse in raid chat.
Ask for douses	After each boss with a rune, asks the raid (twice) to douse it, unless it is done.
#C	
World bosses	Notes when a world boss dies near you or is your target alive, and tells your guild - nobody else. Everyone in the guild with this on sees the same list. /bosses
#C	World bosses
World boss timers	Shared with your guild only.
Show the list	A small window, there only when a boss is on it. Move it in layout mode.
Tell me in chat	A line when a boss dies or is seen.
Respawn times of	How long this boss stays dead. The game does not say, so your guild fills it in once.
Back at the earliest	Hours after the kill. Goes to your guild too.
Back at the latest	Hours after the kill. Goes to your guild too.
#C	
World markers	Needs DucielPerf or WeirdUtils (world markers on).
#C	World markers
World markers	Place and clear them, and the marker bar: the WeirdUtils page.
#P	qolshots	Screenshots
#C	
Screenshots	Screenshots taken for you at moments worth keeping, with a line saying what happened.
Take one when
#C	Take one when
You level up
Your PvP rank goes up
A reputation level goes up
You get an honourable kill
Battlegrounds	The score at the end of a battleground.
Loot	When you loot an item this good.
Every few minutes	A screenshot every so many minutes; 0 = off.
#C	
The picture
#C	The picture
A line saying what happened
The line's font
The line's size
Hide the interface	Everything but the game world is hidden for the picture.
#P	idtimer	ID Timer
#C	
ID Timer	The server lets you into 5 different instances an hour (per account). ID Timer counts them: each instance you entered with a countdown to when its slot frees, walking back into the same one costs nothing, a reset makes the next entry a new slot - and your saved raid IDs with their reset timers.\n\nOff as it comes: the first time you reset an instance it asks once. /idt opens it (and /idt help lists its commands).
#P	enchwork	Enchant requests
#C	
Enchant requests	For enchanters: watches chat for people who want an enchant and shows the ones you can do, with a button that types the whisper. Nothing is sent until you press Enter.
What it listens to
#C	What it listens to
Show requests that name no enchant	Someone only says "LF enchanter". Off: only requests for an enchant you know.
Also say, yell and guild chat	Off: only the channels you are in (World, Trade...).
#C	
The alert	Move it with Move Frames.
#C	The alert
Sound
Hide it in a fight	It comes back when the fight ends.
With a chat line
Keep a request for
Width
Show a sample	A made-up request, to place the box and hear the sound.
#C	
Your whisper	What the Whisper button types. You can still change it before you press Enter.
#C	Your whisper
When you know it	[enchant] becomes what they asked for.
When they did not say
#P	octoshare	Data sharing
#C	
Data sharing	UpsiUI shares small pieces of crowd data with other UpsiUI players, so everyone's prices, timers and boards are better. It goes over the hidden addon channel to your guild and raid - short text only, a few times a minute at most, no personal data and nothing that affects your game. It is paced so it can never make the server throttle your chat, and it stops entirely while you are in combat.\n\nThis page lists everything that is shared and lets you turn any of it, or the lot, off. Nothing identifies you beyond your character name on public counts you already broadcast.
What is shared
#C	What is shared
Auction prices	The lowest buyout you see each day, so guildmates get a going rate. Never your own listings.
Flight times	How long a flight path took, to fill in the flight timer for others.
Transport times	When a boat, zeppelin or tram left, so the timers line up for everyone.
Gathering nodes	Herb and ore spots you pass, for the shared map nodes.
World buffs	Rend, Onyxia and Nefarian head drops as they happen, for the world-buff board.
Battlegrounds, population, deaths & records	Your BG queue waits and win/loss, your current zone now and then, where you died and what hit you last, and a new best crit or crit heal (amount and spell) - for queue-time, win-rate, 'where is everyone', death and record boards. With the zone ping, a heartbeat goes to your realm's data bot only (zone, level, class, your latency, your UpsiUI version, and AFK / DND / BG queue / in an instance, and which client DLLs you run: SuperWoW, nampower, ClassicAPI, UnitXP - no versions or machine data) - for the 'who runs UpsiUI' list and version counts. When the realm bot pings your guild, that heartbeat is sent at once (at most once a minute). Your own worn gear (item, enchant and random suffix of the 19 equipment slots, never bags or bank) goes to the same bot after you change it, for the boards' Armory. UpsiUI only reports: it never takes commands from anyone.
My characters	Tells your realm's data bot which characters you play on this account (name, faction, level, class, guild), so they show as one player. A link counts once both characters have reported each other. Only the board's owners see it - never on Discord or the public boards. Sent only when the list changes.
...and my other accounts on this PC (SuperWoW)	With SuperWoW, accounts played from this same WoW folder share a small file (imports\pfui_octoalts.txt), so their characters are linked too - marked as found through SuperWoW, because the same PC is not always the same player.
Leave this character out	This character is never listed, and the others stop listing it.
Other players' gear	For the boards' Armory: the worn items and enchants of a player whose Inspect window you open yourself (nobody is ever inspected for you). Only to your realm's data bot, only what changed, and one UpsiUI user per person a day. It has its own extra-slow lane: at most one message every 15 s, never while you type or for 20 s after you said anything, never in combat or AFK, and it stops for the session at any chat-speed warning - it can never take your chat away.
#C	
How it is sent
#C	How it is sent
Send spacing	Seconds between messages. Higher is safer and slower; the default is already far under the server's limit. Lower it only if you know what you are doing.
#C	
Collector	For the ONE character that gathers the realm's shared data into a database. Leave off unless that is you.
#C	Collector
Collect on this character (master)	Writes every share message this character hears into UpsiUI's saved data for export (tools\Sync-OctoShare.ps1). It only keeps the same public data players already broadcast. Turn this on only on your own master character.
Make this my master	Turns on collecting here. Run tools\Sync-OctoShare.ps1 to pull it into the database.
Clear collected	Empties this character's collector log.
Status in chat	/octoshare
#P	arcade	Minigames
#C	
Minigames	OctoArcade: a classic Azeroth quiz and an aim trainer to pass the time on flights - they pop up when a flight starts, and open any time from here, /arcade, /quiz or /aim. Your bests go to your guild and group, and theirs show in Scores.
On flights
#C	On flights
When a flight starts	What opens by itself when you take a flight.
Close when you land	A round that is running is finished first.
#C	
Quiz
#C	Quiz
Practice: next question by itself	Goes on a moment after you answer (longer after a wrong one, to read why).
#C	
Aim trainer
#C	Aim trainer
Mode
Targets	What the targets look like (only the look - every round is the same).
Sounds	A click on a hit, a buzz on a miss, a fanfare for a new best.
#C	
Scores
#C	Scores
Share my bests	New bests go to your guild and group, so they show on their Scores too.
Share on the realm channel	UpsiUI joins a hidden OctoArcade channel: every new best you set goes to everyone on the realm with UpsiUI, and when you log in your boards fill from the top scores. You never see the channel in your chat.
Window size
Clear my records	Your quiz runs and aim trainer bests start again.
Clear the scoreboard	Forgets the other players' scores (your own stay).
#P	lootwin	Loot window and rolls
#C	
Loot window and rolls	The window you loot from, the roll bars and what is said about rolls. What is picked up by itself: Auto Loot. What is left behind: Loot Filter.
Loot window
#C	Loot window
Open at the mouse	The loot window opens where your mouse is.
Fit its items	The loot window grows and shrinks with what is in it.
No loot confirmation (solo)	Bind-on-pickup loot is taken without asking while you are not in a group.
Advanced master loot menu	A bigger master loot menu.
#C	
Rolls
#C	Rolls
Timer in the item's colour	The roll timer bar in the item's rarity colour.
Announce who won	Who won and with what, in chat.
Announce from	The lowest quality that is announced.
#P	orank	OctoRanks
#C	
OctoRanks	Nothing to switch on. Every level-60 5-man run is timed by itself: from the first pull after you zone in to the last boss, with each boss's split and the deaths. When the last boss dies the run goes to every OctoRanks, OctoRank and WhoDidIt user on your realm over a hidden channel - nothing is said in chat - so the boards fill up across the realm.\n\nThe raid boards are every guild's kill and clear times from Chronicle's public logs.\n\nWith WhoDidIt installed, WhoDidIt runs it and this copy stands aside: the same channel, and the times of both are copied into each other at every login, so nothing is lost when you turn either off.
Your best times	Your fastest run in each dungeon (any group you were in), where it stands on your realm's board, and the realm's fastest group. Click a row for that dungeon's board.
Run timer	Your run time live while you are in a 5-man, the way the boards count it.
#C	Run timer
Show the run timer	Your run time live in a 5-man: bosses down, ahead / behind your best, the realm's fastest. Off: the time is still taken and shared, you just do not see it.
Boss splits under it	Each boss and the time it died, as you go.
"Starts at your first pull" at the door	Inside a 5-man at 60, before the first pull: the timer shows waiting, and a line at the top of the screen says the clock starts when you pull.
Size	How big the timer is.
Move it	Layout mode: drag the run timer where you want it.
#C	
Sharing and the timer	What goes out, what comes in and what shows on your screen.
#C	Sharing and the timer
Share my 5-man runs	Your group's finished runs go to the realm's boards. Off: they stay on your PC, and nobody's add-on shares a run you are in.
Realm channel	The hidden channel that brings everyone's runs and the raid times. Off: nothing comes in or goes out.
Raid times feed	Newer raid times from the maintainer's feed on the channel, on top of the ones that come with updates.
Minimap button	OctoRank's own button on the minimap (this page and /ranks open it too).
Name my group	The name your group shows under on the boards, remembered for these players.
#C	
How it works	Where the times come from and where they go.
#P	scrmmain	SCRM
#C	
SCRM	SuperCleveRoidMacros (SCRM) is built into UpsiUI: no separate add-on needed. It gives every macro conditionals - /cast [@mouseover,harm] Frostbolt; [mod:alt] Blink - and commands like /use, /equip, /startattack, /stopattack, /cancelaura, /castpet and /unshift, and shows the right spell, icon, cooldown and range on your action bars. It needs ClassicAPI 1.15.8 or newer; without it, or with a separate SuperCleveRoidMacros switched on, the built-in copy steps aside by itself. Made by DWG, _brain, Torio, yani9o and Avitasia (MIT licence).
#P	octoloot	OctoLoot
#C	
OctoLoot	Every dungeon, raid and world boss with what it drops on this server: the drop chances and the groups the server rolls once a kill come from the OctoWoW database (octowow.st/db), so they include OctoWoW's own bosses and items. Only green and better, and quest drops - never greys.\n\nIt costs nothing in fights: the data is one text that is read into tables only while the window is open, and let go a minute after you close it. No events, nothing running while it is shut.\n\nMaps: Atlas-CFM's map pictures are built into UpsiUI and show on the Map and Entrance buttons - no other add-on needed.
The window
#C	The window
Open on the instance I am in	Inside a dungeon or raid the window opens on it; elsewhere on the last one you looked at.
Let go of the data when closed	A minute after the window closes its tables are dropped, so it holds no memory. Off keeps them for a faster open.
Dungeon quests note when I go in	Walking into a dungeon or raid with quests still to do for it: one chat line with how many are in your log and how many to do (/ol quests opens the guide).
Tick quests done before a later step	A quest counts as done when a later quest of its chain is done or in your log, so quests finished before UpsiQuest was there get their tick too. "Check completed" in a quest list saves what it finds; right-click a quest there to tick it by hand.
Minimap button	The gold chest on the minimap's edge: click opens OctoLoot, right-click this page, drag it round.
Keep the button on the map's edge	Off (as it comes): the button goes into UpsiUI's minimap button menu with every other add-on's. On: it stays on the minimap's edge, where you can drag it round. (Takes a reload.)
Markers on the world map	Every dungeon and raid entrance and world boss gets a pin on its zone's map: green doorway = dungeon, orange skull = raid, purple horned skull = world boss. Hover for what it is, click to open it here.
Window size	The whole OctoLoot window's scale.
Key to open it	Opens and closes the OctoLoot window.
#C	
Item tooltips	Lines OctoLoot adds to every item tooltip in the game - bags, bank, chat links, the auction house. Worked out once per item, no tables kept.
#C	Item tooltips
OctoLoot lines in item tooltips	The set it is in, what it swaps for, the faction / PvP / event / crafting page it is on, the recipe that makes it and what it is used to make. Where it drops comes from UpsiUI's own tooltip lines (UpsiQuest's database); turn those off (QoL > Tooltips) and OctoLoot shows the server's drop chances instead.
Swaps for / Swapped from	What the item swaps for and what swaps into it.
Faction / PvP / event pages	The OctoLoot pages the item is on.
What it is used to make	"Used in Blacksmithing 8, Engineering 4" on reagents.
Only my professions	"Used in" names only the professions this character has.
Pages and drops shown	How many faction / PvP / event pages (and drops, when shown) a tooltip lists.
#C	
Using it
#P	qstpfquest	UpsiQuest
#C	
UpsiQuest	Quest objectives, quest givers and hand-ins on the world map and minimap, the quest tracker, routes and the /db database of every mob, object, item and quest. Built into UpsiUI; pfQuest and pfQuest-turtle as the OctoWoW launcher installs them, by Shagu, Rivi and contributors (MIT).
#C	UpsiQuest
Use UpsiQuest	Off puts it away at login: the game's quest log and quest watch work as without it, and its map pins, tracker, minimap button and /db are gone. (Takes a reload.)
Off also frees its memory	With UpsiQuest off, its quest and mob data is emptied too (about 15-25 MB). Gathering, auctions and item names keep working; "dropped by" on tooltips and OctoLoot's quest pages go. (Takes a reload.)
Only off in raids: Raid Settings!	UpsiQuest put away by itself when you go into a raid, with lighter graphics and the fight settings.
#P	qsthelpers	Quest helpers
#C	
Quest helpers	UpsiUI's own quest extras, each on the page it belongs to: quest marks on nameplates, ? and ! marks in bags, and the quest lines in item tooltips.
Where they are
#C	Where they are
Nameplate marks	Nameplates > Extras: quest marks, quest mob colours, their pictures and size.
Bag marks	Bags: the ? and ! marks on quest items.
Item tooltips	Quality of Life > Map and tooltips: the quest of a quest item and how many it wants.
#P	chdesign	Chat design
#C	
Chat design	Pick a layout, a frame and a sidebar, then the colours and text. The preview at the top shows every change. Picking anything turns the new chat on.
Show test lines in my chat	A line of every kind in your real chat. Only you see them.
Reset this frame	Its colours, opacity and lettering back to how the frame came. Other frames keep theirs.
1   Layout	Where the buttons are. Hover a picture for what it is.
2   Frame	How the layout is drawn. Each layout remembers its own frame.
3   Sidebar	A column of buttons beside the chat instead of a bar over it.
#C	3   Sidebar
Sidebar (names)	Every channel by name, with its count.
Side rail (icons)	A column of icon buttons.
Slim rail	A thin column of icons on the chat's edge.
No sidebar	Back to the Top bar.
Side	Which side of the chat the column stands on.
Show every button	Off: as tall as the chat - extra channels scroll with the mouse wheel and # lists them all. On: the column reaches up past the chat so every button shows.
Small title	The name of what you read, small, in the chat's top line.
#C	
4   Colours	The chat window, the frame's accent and the strip. The bars round the chat: next card.
#C	4   Colours
Chat background	The chat windows' background, old chat and new.
Chat background opacity	0% = fully see-through; your messages stay.
Highlight colour	The glow and mark on the open button, and the frame's gold lines and gems. Untouched: the UI's accent colour.
Highlight style	How the open button is marked. Folder and under tabs keep their tab shape.
Highlight strength	How bright the glow and fill are.
UI's colour	The highlight back to the UI's accent colour (Layouts & Art > Window skins).
Strip in the frame's colours	Off: the strip under the chat keeps UpsiUI's panel colours. Its words: Panels tab.
#C	
Bar backgrounds	The bar above the chat (its buttons) and the two strips under the chats (Guild / Armor on the left, time / fps on the right): a colour and an opacity each. 0% = see-through; the buttons and words stay. Top bar and left strip: for the frame in use (each frame keeps its own).
#C	Bar backgrounds
Top bar colour
Top bar opacity	0% = only the buttons, over the world.
Bottom-left strip colour	Guild / Armor / Ammo. Untouched: the frame's colour.
Bottom-left strip opacity
Bottom-right strip colour	Time / fps / gold. Untouched: UpsiUI's panel colour.
Bottom-right strip opacity
See-through	All three bars 0%: only the buttons and words show.
As before	Full opacity and the usual colours.
#C	
5   Text	The lettering on the chat's buttons, for this frame.
#C	5   Text
Text style	How the words on the buttons are written, for this layout.
Font
Text size
Text edge	Shadow is the sharpest at small sizes; outline is bolder.
Icons	Line icons: sharp, coloured like the words. Game icons: the game's pictures.
Channel names	Letters (G O P) or full words (Guild, Officer). Columns and the dock use letters; the Sidebar words.
#C	
6   Buttons	Which buttons the chat has, in every layout. A channel button keeps its history (Whispers tab).
#C	6   Buttons
Whispers	Your conversations, in the chat.
History	Everyone you whispered with in the kept days.
Raid chat	Opens and shuts our raid chat window (Raid chat tab).
Adverts	Groups, trade and guild adverts, sorted (Adverts tab). Off: it does not run at all. With Raid chat on too, they share one button with a menu.
Guild	Guild history: read it in the chat and talk there.
Officer	Officer history: read it in the chat and talk there.
Party	Party history: read it in the chat and talk there.
Raid	Raid history: read it in the chat and talk there.
Battleground	Battleground history: read it in the chat and talk there.
Say and yell	Say and yell history: read it in the chat and talk there.
Channels in a # menu	One # button lists the channels - tidier. Off: a button each.
Click the title for a menu	The title lists your chat windows, Whispers, every channel and the raid chat.
Same bar on the right chat	The right chat gets this bar too, as a top row.
#C	
Alerts and glow	How a button with something new calls you. The preview has 3 new whispers.
#C	Alerts and glow
New message effect
Effect colour
Effect speed
Channels too	Guild, officer, party and the rest call you the same way.
Glowing words
#C	
Fade when idle	The buttons and the strip fade while you are not using the chat.
#C	Fade when idle
Fade when idle	They come back the moment you point at the chat.
Faded opacity	0% = gone until you point at the chat.
Fade after
#P	chpanels	Panels
#C	
Panels	The info strips under the chats (guild, durability, friends, fps, clock, gold) and the minimap's: their words, what each slot shows, their size and when they hide. On the new chat the left strip takes the frame's colours (Design tab). The strips' colour and opacity: Design tab, Bar backgrounds.
Text on the strips	Both strips' words. Auto: the new chat's frame lettering (UpsiUI's own on the old chat).
#C	Text on the strips
Font
Text size	0 = auto.
Text edge
Own text colour	Off: as UpsiUI colours it. Values UpsiUI colours itself (fps, durability) keep theirs.
Text colour
CAPITALS	The strips' words in capitals.
#C	
Labels, values and glow	"Guild: 10": the label is "Guild:", the value "10"; in "100% Armor" the number is the value. Words UpsiUI colours itself (fps, latency) keep their colours.
#C	Labels, values and glow
Own label colour
Label colour
Own value colour
Value colour
Glow on the words
Own glow colour
Glow colour
Dividers between slots	A thin line between the three things a strip shows.
#C	
What each slot shows	Three slots on each strip. The bar under the map: Minimap > Buttons and text. Takes a reload.
#C	What each slot shows
Left strip: left
Left strip: middle
Left strip: right
Right strip: left
Right strip: middle
Right strip: right
#C	
Size	0 = as before (the chat's width, UpsiUI's height). Takes a reload.
#C	Size
Left strip width
Left strip height
Right strip width
Right strip height
#C	
Clock and more	Takes a reload.
#C	Clock and more
24 hour clock
Seconds on the clock
Server time	Off: your computer's time.
Colour fps and latency	Green, yellow, red by how good they are.
Bag space: regular bags only	Quivers, ammo and soul bags not counted.
Use the unit frames' font	The strips in the unit frames' font instead of the main one (when the text font is Auto).
#C	
Hide when not used	A panel hides until the mouse comes to it. Takes a reload.
#C	Hide when not used
Left chat
Right chat
Minimap strip
Micro bar
#C	
Panel arrow	The small arrow at the right end of the bottom-right strip (time and fps), as UpsiUI always had it: a click opens or shuts the window above it. Loot & Spam: the window opens with Loot & Spam in it, and on shutting Loot & Spam goes back to a tab in the left chat. Meters: the window opens with your meter windows docked in it, side by side. In Move frames, right-click that strip to come here.
#C	Panel arrow
The arrow	The small arrow at the right end of the bottom-right strip.
The window above the bar holds
Open / shut it now	What a click on the arrow does.
Which meter windows dock  >	Meters > Windows: tick the meter windows that sit in the panel's window.
#P	chwindows	Chat
#C	
Chat	Your chat panels, their tabs and windows. Old or New chat: the switch at the top; the new chat's looks: the Design tab. "Show test lines in my chat" puts a line of every kind in your real chat.
Windows	Which chat windows and tabs you have, and the quickest look settings. "Show test lines" fills your real chat with a line of every kind so you see each change.
#C	Windows
System	System messages in the main chat: logins and logouts, rolls, /played and other game lines.
Loot & Spam window	The second chat panel, with loot, experience and reputation.
Whispers tab	Whispers get a tab of their own in the left chat.
Combat log tab	The game's combat log in its own tab.
Show test lines in my chat	A line of every kind in your real chat, so you see the real thing. Only you see them.
#C	
Looks	Timestamps, channel names, colours, background and dock in one click. Some parts take a reload.
Left window	The main chat panel. Move it with Move frames.
#C	Left window
Width
Height
My own colours	Off: UpsiUI's panel colours.
Border
Shadow	A soft shadow round the panels. Takes a reload.
#C	
Loot & Spam window	A second panel on the right for loot, experience, reputation and skills.
#C	Loot & Spam window
Use it
Width
Height
#C	
Tabs and dock	The tabs over each chat panel.
#C	Tabs and dock
Dock background	A dark strip behind the tabs. Takes a reload.
Tabs on mouse-over only	Takes a reload.
Tabs flash on new messages
#C	
Lines	How many lines a window keeps, fading and scrolling.
#C	Lines
Lines kept
Fade old lines
Fade after
Mouse wheel speed	Lines a wheel step scrolls.
Sticky channels	Enter keeps the last channel you typed in (whisper, officer, raid warning, channels).
Keep chat history	Your chat comes back after a reload or relog.
#C	
Fade when idle	A whole panel - its chat windows, tabs and the bars they are docked on - fades as one when nothing happens. A new message, the mouse over it or pressing Enter brings it back at once. Off by default.
#C	Fade when idle
Fade the chat panel	The left panel: the chat windows, their tabs and the bar under them.
Fade the right panel	The right panel and what is docked on it.
Fade after
Fade to	0 = gone until something happens.
#P	chmessages	Messages
#C	
Messages	How every line reads: the time in front, channel tags, names, links and whispers.
Timestamps
#C	Timestamps
Show the time
Format
Own format	Like %H:%M:%S (hours, minutes, seconds; %I = 12-hour, %p = AM / PM).
Brackets	Takes a reload.
Colour	Takes a reload.
#C	
Channel names
#C	Channel names
Channel numbers only	[2] instead of [2. Trade].
Brackets	Round the tags and names. Takes a reload.
Own tags	Your own short tag per channel, like: Trade=T, LookingForGroup=LFG, World=W, LocalDefense=LD. A channel listed here shows its tag instead of its number.
#C	
Names
#C	Names
Class colours
Level next to names	From everyone the game has shown you (group, target, mouse-over, /who).
Colour unknown classes
Unknown class colour
Look up unknown classes	Asks /who for names it has not seen. Experimental.
Clickable names	Names in system messages become links.
#C	
Links
#C	Links
Web links	Addresses become links you can copy.
Item tooltip on mouse-over	Takes a reload.
#C	
Whispers	Incoming whispers stand out. Whisper windows of their own come in phase 3.
#C	Whispers
Own whisper look	[W] tags and their own colour. Takes a reload.
Incoming whisper colour	Takes a reload.
#C	
Text
#C	Text
Text shadow	Takes a reload.
#C	
Highlights	Your name and words you pick stand out in chat, with a sound and a popup if you like.
#C	Highlights
My name	Your name in other people's messages.
Name colour
Words	Words to highlight, like: Onyxia, summon, guild bank (at least 3 letters each).
Word colour
Sound	Picking one plays it.
Popup	The line in big letters at the top of the screen for a few seconds.
Try the popup
#C	
Sounds	A sound when a message of that kind comes in (not your own).
#C	Sounds
Whispers	Picking one plays it.
Guild	Picking one plays it.
Officer	Picking one plays it.
Party	Picking one plays it.
Raid	Picking one plays it.
Battleground	Picking one plays it.
Say and yell	Picking one plays it.
Channels	Picking one plays it.
#C	
Filters	Less spam: lines from players that have a word you hide, or say the same thing again too soon.
#C	Filters
Hide lines with	Words, like: gold, cheap, www (lines from players only).
Same line again within	0 = off.
#P	chwhispers	Whispers
#C	
Whispers	One whisper window: a tab per person down the left, their conversation and a box to answer in, one bar on top for invite, target, who, fold and close - or a tab in the left chat. A new whisper never takes the tab you are on: its tab lights up and counts. Tab in the answer box jumps to the next unread one.
Whisper windows	How whispers show up.
#C	Whisper windows
Whispers go
The window sits	Inside the chat: conversations open in the new chat itself. Floating: a window of its own in front of the rest - it opens above the chat, drag its bar to move it and its corner to size it. The old chat always has the floating one.
Also in the chat	Off: whispers show only in their windows.
In combat	What a new whisper does while you fight.
Sound	On a new whisper (the game plays its own too). Picking one plays it.
Open a test window	Made-up conversations with Thrall and two bidders: try the tabs, type in it - nothing is sent.
Close all	Every tab and the window (conversations are kept).
Put it back above the chat	The floating window, if you lost it or moved it.
#C	
Window look	Drag the bar to move the window, its corner to size it.
#C	Window look
Width
Height
Name tabs width	The list of people down the left.
Text size
Lines kept per person	Shown again when their tab opens.
#C	
Chat history	Whispers, guild, officer, party, raid and battleground chat kept for days, per character. In the whisper window: History at the top of the list opens old whispers, the row of letters at the bottom opens a channel's history (and you can talk there from the box), the small arrow on the dividing line hides the list.
#C	Chat history
Keep chat history	Off: nothing new is kept (what is kept stays until it is too old).
Keep for	Older lines are dropped at login.
Most lines a channel keeps	A busy guild's month fits in 4 000. Each person's whispers keep a quarter of this.
Whispers
Guild
Officer
Party
Raid and raid warnings
Battleground
Say and yell	Busy cities fill this fast.
Channel row in the window	The G O P R B S buttons at the bottom of the whisper window's list.
Open guild history	The whisper window on your guild's history (/chathistory raid, party ...).
Old whispers	Everyone you whispered with in the kept days.
#P	chraid	Raid chat
#C	
Raid chat	A combat-ready chat window for raids: raid chat and warnings (calls stand out, the "+" answers gather under them), taunts, overaggro, the healers' mana after a fight, the master looter's links and epic loot. Links and names click as in any chat; the box at the bottom talks to the raid.
Show a test raid	A made-up raid in the window: a call with its + answers, a taunt, a resist, an overaggro, loot and healer mana.
End the test	Clears the made-up lines.
When it shows	It opens by itself when you join a raid.
#C	When it shows
Open in a raid	Shows the window when you join a raid.
Hide when you leave
Quiet the other chat in raids	No General / Trade / LFG / World channels in your chat windows while you are in a raid. Back the moment you leave (or click Q on the window).
Also say, yell and emotes	Quiet those too while in a raid.
#C	
What it shows	Only what matters in a fight.
#C	What it shows
Everyone's raid chat	Off: only the leader's and assists' calls, raid warnings and the master looter's links.
Gather the + answers	"+", "1", "ok"... under a call become one line: + 4 heard: names.
Taunts	Who taunted what, and resists, misses, dodges and parries (SuperWoW shows every taunt; without it only the failed ones).
Overaggro	A boss turning to someone who is not tanking it, and tank swaps.
Elites too	Overaggro on raid trash elites as well as bosses.
Healer mana after a fight	Priests, druids, shamans and paladins, lowest first, with the average.
Fights shorter than this say nothing
Loot	Items the raid receives.
Loot from
#C	
Window look	Drag the bar to move it, the corner to size it.
#C	Window look
Width
Height
Text size
#P	chadverts	Adverts
#C	
Adverts	Groups, PvP, trade and guild adverts from the chat channels you are in, sorted into a window of their own. Your chat stays as it is. Open it with the chat bar's button or /adverts. Reading by OctoScanner (Kropackova).
Open the window	Opens or shuts it.
Show test adverts	Made-up adverts and the popup, to see and place them.
End the test	Clears the made-up adverts.
Tell me	A popup or sound when an advert fits you. Click the popup to whisper; place it with Move frames.
#C	Tell me
Tell me about adverts	Needs a role or words below.
Groups that need a
Only with these words	Like: mc, brd, arcane crystal. Dungeon short names work. With a role: both must fit. Empty: every group that needs the role.
Popup
Sound
#C	
Whisper line	What a click writes. {level} {class} = yours, {name} = theirs, {what} = the dungeon or item.
#C	Whisper line
To a group or guild
To a trader
Send it at once	Off: the line waits in your typing box until you press Enter.
#C	
Window	Drag the bar to move it, the corner to size it.
#C	Window
Keep adverts for
Width
Height
Text size
#P	chtranslate	Translator
#C	
Translator	Lines in another language get their translation right under them, and a button at the typing box turns what you write into their language. The kinds of chat you tick below leave your PC: they go through Cloudflare to our own translation server, which writes nothing of them down.
Set it up	Three steps, only once. Each one turns green by itself when it is done.
#C	Set it up
Turn it on	Click again to turn it off. Off: it hears nothing and uses nothing.
Show test lines	Made-up players write in your chat window and get their translation. Only you see them; nothing is sent to the chat.
#C	
How to use it	Reading works by itself; writing is one click.
How it works	What does the translating, and what leaves your PC.
Languages	Which language you read, and which you write to others.
#C	Languages
I read
I write to others in	The one they use: the last other language heard from that player or in that channel.
Other languages with my alphabet	Hungarian for an English reader, for example. Off: only other alphabets, like Russian or Chinese.
#C	
What is translated	Only the ticked kinds are listened to and sent to the translation service.
#C	What is translated
Say and yell
Channels	General, Trade, World and the others.
Party
Raid
Battleground
Guild and officers	Your guild's own chat would leave your PC: off unless you want it.
Whispers	Private lines would leave your PC: off unless you want it.
#C	
While you play	How it shows and when it waits.
#C	While you play
Rest in fights	Public chat waits while you fight. Party, raid and whispers go on.
Chinese letters in chat	The chat windows and typing boxes use the game's own font, which has Chinese, Japanese and Korean letters. Off: those lines show without them, the translation still comes.
Button at the typing box	Turns what you typed into their language. You read it first; Enter sends it.
Colour of translated lines
#P	chinput	Typing and tools
#C	
Typing and tools	The box you type in, speech bubbles, invites, scrolling, searching and commands.
Typing box
#C	Typing box
Width	0 = as wide as the bar it sits on. Takes a reload.
Height	0 = 22. Takes a reload.
#C	
Chat bubbles
#C	Chat bubbles
Bubbles	Speech bubbles over players who talk near you.
Party bubbles
Bubble borders	Takes a reload.
Bubble opacity	Takes a reload.
#C	
Invites
#C	Invites
Alt-click a name to invite
Invite on a whispered word	Someone whispering just that word gets an invite (when you can invite).
The word
#C	
Scrolling
#C	Scrolling
Shift / Ctrl + wheel jumps	Shift + wheel: top or bottom. Ctrl + wheel: a page.
#C	
Search
#C	Search
Lines kept for /find
#P	consumes	OctoConsumes
#C	
OctoConsumes	Pick the flasks, elixirs, food, oils and scrolls you want up, and the bar shows each one: red when it is missing, gold with a timer when it runs out soon. A warning on screen (and a sound) says what is missing as you enter a raid. Click an icon - or press its key - to use it from your bags. Lists are per character; each list has the places (raid, dungeon, battleground...) it is for, and can be tied to a talent spec or a UI layout.
Check now	Looks at your buffs and bags again and says what is missing (also /consumes check).
Use the next missing	Uses the first missing consumable from your bags (the same as its key).
Move frames	Drag the consumables bar where you want it.
Bar to the middle	Cannot find the bar? This puts it back in the middle of the screen, above the centre, and says in chat where it is.
Lists	One list per kind of night out. The first list (in this order) that fits where you are is the one watched.
#C	Lists
New list	An empty list (raid and dungeon ticked).
Copy this list	A copy of this list with the same items, to change for another place or spec.
Move up	Earlier lists win when two fit the same place.
Delete this list	Asks first. The last list is never empty-handed: a new Raid list takes its place.
Name	The list's name.
#C	
When this list is on	Where you are (as UI layouts and the minimap see it), and optionally your talent spec and UI layout.
#C	When this list is on
In a raid
In a dungeon
In a battleground
In an arena
In the open world
Only for talent spec	Your specs from the Goblin Brainwashing Device (Gear > Talent specs).
Only in UI layout	Your UI layouts (Normal, Raid, PvP...).
#C	
Items on Raid	Each row: the item, the buff it is tracked by, how many you have. The switch takes it off the bar without removing it. "Join..." puts two items that give the same thing on one icon: either one being up counts, and the one in your bags is used.
Add items	From the list of OctoWoW consumables, from your bags, by dropping an item, or by its name or ID.
#C	Add items
By name or ID	Part of the item's name (your bags first, then the list of consumables, then every item) or its ID.
#P	consumesbar	Bar and alerts
#C	
Bar and alerts	When the tracker warns you and how, the look of the bar, and the key that puts the next missing one on.
Warnings	Each missing or running-out item is said once; again when it changes, or every few minutes if you want.
#C	Warnings
Running out under	A buff with less time left than this is "running out" (gold, with a timer).
Oils and stones under	The same for weapon enchants.
Text on screen	A line in the middle of the screen: "Missing: ...".
Also in chat
Sound
Quiet in combat	No warnings while you fight: they come when combat ends.
Say it again every	Repeat the warning while something is still missing; off = once.
Learn the buff an item gives	After you use an item of the list, the new buff that shows up is the one it is tracked by (for items that are not in the list of consumables, or whose buff is named differently on this server).
Read buffs with ClassicAPI	Faster, no tooltip reading. Without ClassicAPI the buffs are read from their tooltips either way.
#C	
The bar
#C	The bar
Show the bar
Show on it
Icon size	Or Shift + wheel over the preview.
Spacing
Icons per row
Up and down	Off: side by side.
Opacity
#C	
On the icons
#C	On the icons
Timers on every icon	Off: only on the ones running out.
How many in your bags	Off: only a red 0 when you have none.
Missing ones pulse
Hide the bar in combat
Move frames	Drag the consumables bar where you want it.
#C	
Putting them on again	Click an icon on the bar, or press this key: the first missing one (then the one running out soonest) is used from your bags.
#C	Putting them on again
Use the next missing	Uses the first missing consumable from your bags; food only out of combat; an oil goes on its hand.
#P	cdmbars	Cooldown bars
#C	
Cooldown bars	Bars of your cooldowns, apart from the action bars: each icon shows ready, on cooldown, or active while its effect is on you. They fill by themselves from your spell book - a new spell with a cooldown finds its bar and its place - and you can add any spell, trinket or item.
Fill again	Reads your spell book again and puts every spell with a cooldown on its bar - also the ones you removed.
Move frames	Drag the bars where you want them.
Bars	Up to 6 bars. Pick the one the rest of the page is about.
#C	Bars
Cooldowns	0 on it.
Utility	0 on it.
New bar	An empty bar that only holds what you add.
Delete this bar	Asks first.
Name	The bar's name.
Fills by itself with	Which of your spells' cooldowns come onto this bar by themselves, now and when you learn new ones.
Keep in order of cooldown length	Shortest first; a new spell slots in where it belongs. Moving an icon by hand switches this off.
#C	
Layout of Cooldowns	Size, rows and when the bar shows.
#C	Layout of Cooldowns
Show the bar
Icon size	Also Shift + wheel on the preview.
Row width	0 = as wide as its icons. More: the row is always exactly this wide and the icons share it, up to the icon size above.
Gap
Icons in a row
Downwards	Icons run down instead of across.
Centred	Icons that hide leave no hole: the rest close up round the middle. Off: they close up to the left.
Opacity
Dark panel behind
#C	
Clicks
#C	Clicks
Icons take the mouse	On: clicks on the icons do what is picked below, and their tooltips show. Off: the bar is only a display and the mouse goes through it.
Left-click an icon	What a left-click on one of this bar's icons does (with the mouse on, above).
Right-click an icon	What a right-click on one of this bar's icons does (with the mouse on, above).
Show keybinds	The key of the action button the spell, item or macro sits on, in the icon's top right corner (the main bar as it shows now first, then the other bars). Nothing when it is on no bound button.
#C	
Look of all icons	Shared by every bar.
#C	Look of all icons
Time left on the icons
Number size	Against the icon's size.
Icon zoom	Cuts the icon's own border off.
Edge
Active (edge and time)	While the spell's effect is on you.
Glow
#C	
On Cooldowns	Every spell and item on the bar, in its order. Ones you do not know (yet) take no room on the bar.
Add to Cooldowns	Any spell of your spell book (also ones with no cooldown, to see their effect's time and stacks - Inner Fire), a trinket or an item.
#C	Add to Cooldowns
By name	The exact name of a spell, an item, a macro or an effect; Enter adds it. An item if you carry or wear it, a spell if it is in your spell book, a macro if you have one by that name, else an effect (a proc) followed by its name.
#C	
The picked icon	Click an icon in the preview (or Settings in the list) to pick it.
#P	rares	Rare tracker
#C	
Rare tracker	Finds rare mobs near you and helps you farm them. It reads UpsiQuest's own rare list - every rare on the realm, with its spawn spots and respawn time - so there is nothing to set up. When a rare's nameplate is in range it warns you; it can put a raid marker on it, show its spots on the map with UpsiQuest's arrow pointing the way, and remember when you killed it so it can count down the respawn. /rares
Warn me	What happens when a rare comes into range.
#C	Warn me
Warn when a rare is near	A message on screen and in chat the moment a rare's nameplate is in range.
Play a sound	Play a sound with the warning.
Alert sound	Which sound to play.
Play the sound	Hear the chosen alert sound now.
Put a raid marker on it	When you are in a group and the rare is your target, mark it so the group can see it. It never moves a marker you set yourself.
Which marker	The raid icon to use.
Seconds between warnings	How long to wait before warning about the same rare again.
#C	
Map and arrow	Show a rare's spots on the world map and minimap, and point UpsiQuest's arrow at the nearest. The arrow needs UpsiQuest's own arrow turned on.
#C	Map and arrow
Point me to a rare when it is near	When a rare comes into range, put its spots on the map and aim the arrow at it.
Arrow to the next one	Point the arrow at the tracked rare that is due back soonest. Also /rares due.
Clear rare pins	Take the rare spots and arrow off the map. Also /rares clean.
#C	
Tracking	Remember when rares die so you know when to come back.
#C	Tracking
Count down the respawn	When you kill a rare, remember it and count down until it is back. Shown in the list.
Open the rare list	List the rares you are tracking with their respawn countdowns. Also /rares.
#C	
Share with the realm	Pool sightings and kills with everyone on the realm, and the roaming bots, so the list and map show when a rare was last killed and when it is due - live, not just your own. Needs Data sharing turned on.
#C	Share with the realm
Share rare timers with the realm	Report the rares you see and kill, and show everyone's live timers in the list. Needs Data sharing turned on (the button below); nothing is shared without it.
Open Data sharing	Data sharing must be on for realm rare timers - it is how the realm bot is reached.
#C	
What counts	Which rares to bother with.
#C	What counts
Also warn for rare-elites	Rare-elites as well as ordinary rares. Off = ordinary rares only.
Only this zone's rares	Only warn and track rares that belong to the zone you are in. Off = any rare near you.
#P	rinsegeneral	OctoRinse
#C	
OctoRinse	Strips debuffs off your group with one key: the most important first, the right spell, the right player, in range. UpsiRinse built into UpsiUI, with its boss lists. Every UpsiRinse setting is here.
Test on my bar (20 s)	Shows the bar with made-up debuffs for 20 seconds. Click again to stop.
Move frames	Drag the bar where you want it.
Reset position	Puts the bar back on its first place.
Boss lists	What to skip, hide or cure first, boss by boss.
Look	How the bar looks. Picking one shows the bar with made-up debuffs for 12 seconds. Everything under The bar still changes on top of it.
Title bar	The strip with OctoRinse's name and the Boss lists / Players / Options pictures. With no debuffs up, it is all you see of the bar.
#C	Title bar
Show the title bar	Off: no title at all; reach its pages with /orinse bosses, quick, options.
Hidden until the mouse is over it	The title is invisible and fades in while your mouse is on it (or the quick menu is open). Its buttons still work when it shows.
#C	
Where it runs	The bar works only in the places switched on here.
#C	Where it runs
Raids
Dungeons
Battlegrounds
Arenas
Open world	Everywhere else: questing, world bosses, duels.
#C	
Curing
#C	Curing
Show debuffs already under Abolish	Off: a poison or disease on a player who has Abolish Poison / Disease running is left to it (UpsiRinse's Ignore Abolish).
Pets	Cure pets too. Off: only a pet's Cure first debuffs show.
#C	
Schools to show	Schools switched off are never shown. Schools your class cannot cure are always off.
#C	Schools to show
|cff3399ffMagic|r |cff666e7a(not your class)|r	Your class has no spell for it.
|cff9900ffCurse|r |cff666e7a(not your class)|r	Your class has no spell for it.
|cff996600Disease|r |cff666e7a(not your class)|r	Your class has no spell for it.
|cff009900Poison|r |cff666e7a(not your class)|r	Your class has no spell for it.
|cffcc0000Snare|r |cff666e7a(not your class)|r	Your class has no spell for it.
#C	
The bar
#C	The bar
Debuffs shown	How many rows the bar has.
Width
Row height
Gap
Text size
Scale	The same size as dragging the wheel over the bar in layout mode.
Opacity
Background
Grow upwards	The title at the bottom, rows above it.
Border	A border in the debuff school's colour round each row (0 = none).
Out of range	How see-through a row is while its player is out of your cure's range.
Pulse the top row	The next cure - the top row - softly pulses in its school's colour.
#C	
Order and calm	What comes first, and how much the rows move.
#C	Order and calm
Sort	Inside the list (totems and Cure first debuffs always stay on top).
Rows stay put	A player keeps their row while the debuff lasts; new ones take the free rows. Nothing jumps under your mouse. The Calm look always does this.
Out of range at the bottom	Players you cannot reach drop under the ones you can cure now.
Seconds left on the icons	The debuff's time left on its icon, red in the last 3 s (ClassicAPI tells the time; without it nothing shows). Timer bars and Tiles always show it.
Columns (Tiles)	How many icons a row in the Tiles look.
#C	
Range	When a player counts as in range of your cure.
#C	Range
My cure range	Yards, when the range read from your spell is wrong for you (a talent the tooltip does not show). 0 = read it from the spell. With ClassicAPI the action bar's own check wins.
#C	
Messages and sounds
#C	Messages and sounds
Say what was cured	A chat line for each cure (or when a queued cure goes off, with nampower).
In MikSBT	The line goes to MikScrollingBattleText when it is loaded.
Sounds	A bell when the first debuff shows, a buzz when the player is out of range.
#C	
Keys and commands
#C	Keys and commands
Cure the top debuff	The key healers spam: cures the first debuff that can go.
Open the boss lists
Version check	Who in your group runs Rinse, UpsiRinse or OctoRinse.
Copy from UpsiRinse again	Copies UpsiRinse's settings, lists and learned debuffs again (it must be loaded).
Boss defaults again	Puts UpsiRinse's shipped ticks back on their bosses (Wyvern Sting on Huhuran...). Your own ticks stay.
#P	rinsebosses	Boss lists
#C	
Boss lists	Every raid and dungeon from UpsiRinse with each boss's curable debuffs. A switch here counts only in that fight: while the boss or its adds are in combat with you, or the debuff came from them. Trash counts in its zone while no boss is up. "Everywhere" holds the lists that count in every fight, PvP too.
#P	rinseeverywhere	Everywhere
#C	
Everywhere	Lists that count in every fight - bosses, trash, battlegrounds, the open world. Use the Boss lists for anything that belongs to one fight. These were UpsiRinse's Blacklisted, Hidden and Class hidden lists.
Skip school	Never cured, and nothing else of its school on that player either.
#C	Skip school
Add a debuff	The exact name, then Enter.
#C	
Hidden	Only this debuff is left alone. A school name (Magic...) hides the whole school.
#C	Hidden
Add a debuff	The exact name, then Enter.
#C	
Cure first	Cured before anything else, everywhere.
#C	Cure first
Add a debuff	The exact name, then Enter.
#C	
Hidden for one class	Left alone on that class only (Ignite Mana on warriors and rogues).
#C	Hidden for one class
Class
#C	
Hidden on that class
#C	Hidden on that class
Add a debuff	The exact name, then Enter.
#P	rinseplayers	Players
#C	
Players	Who is cured first, in this order, and who is never cured. Everyone else is checked in a shuffled order, so the healers running OctoRinse do not all go for the same player.
Cure first	Checked first, top to bottom (tanks, other healers).
#C	Cure first
Add a player	The name, then Enter.
Add my target	Adds the friendly player you have targeted.
Add a group...	Everyone in one raid group (a party is group 1).
Add a class...	Everyone of one class in your group.
Clear	Empties this list.
#C	
Never cure	Left out of every scan (a mind-controlled player, someone who wants to keep a debuff).
#C	Never cure
Add a player	The name, then Enter.
Add my target	Adds the friendly player you have targeted.
Add a group...	Everyone in one raid group (a party is group 1).
Add a class...	Everyone of one class in your group.
Clear	Empties this list.
#P	totembars	OctoTotems
#C	
OctoTotems	Every totem you know on four bars, one per element, like action buttons with timers, cooldowns and range. Sets of four totems go down with one key (all at once with nampower), the advisor lights the cleansing or Tremor totem your group needs, and alerts tell you when a totem runs out, dies or is left behind. Your earthen bulwark (Rockbiter tanks) has its own page here. Call of Elements' features, written our own way.
Reset set	Takes every totem out of the set being edited, to pick a new one.
Make active	Your set key throws this set.
New set	An empty set to fill in.
Throw it	Throws the edited set now (as the key does).
Move frames	Drag the totem bars where you want them.
Layout	Where the bars are and how they open.
#C	Layout
Bars	Together: one box in layout mode with the four bars side by side. Apart: each element its own box.
Element order	The four bars from left to right (also the boxes' order with Together).
First button	Which totem sits on the first button of each bar.
Always shown	With "the rest on hover": how many buttons stay out without hovering.
Close after	Seconds a hovered bar stays open after the mouse leaves.
Keep busy totems out	Totems that are down, advised or cooling down stay on a closed bar.
Hide out of combat	Only while you fight or have a totem down.
Totemic Recall button	After the bars; it glows when every totem is out of range.
Shield button	Your shield after the totems: charges and time left, glows red while it is off. Right-click it to pick another.
Weapon imbue button	Your weapon imbue after the totems: time left, glows red while it is off. Right-click it to pick another.
#C	
Each element	How each bar opens and which way.
#C	Each element
Fire: shows
Fire: opens
Earth: shows
Earth: opens
Water: shows
Water: opens
Air: shows
Air: opens
Fire colour	Its button edges, the active glow and the timer line.
Earth colour	Its button edges, the active glow and the timer line.
Water colour	Its button edges, the active glow and the timer line.
Air colour	Its button edges, the active glow and the timer line.
#C	
Order and hidden totems	Left-click a totem: one place earlier. Right-click: hide / show.
Buttons	Sizes, what each button shows.
#C	Buttons
Button size	Also Shift + wheel on the preview.
Space between
Scale
Opacity
Timer text size
#C	
Timers and marks
#C	Timers and marks
Timers	Time left on a totem's button while it is down.
Timer line	A line along the bottom that empties as the totem runs out.
Cooldown swipe
Red cooldown numbers	Seconds until you can drop it again, once it is gone.
Glow on the totem that is down
Edges in the element's colour
Gold dot on the set's totems
Tooltips
Tooltip side
#C	
Clicks	What clicking a totem does.
#C	Clicks
Rank 1 with	Hold this while clicking to drop rank 1 (cheap mana, same effect for Tremor, Grounding ...).
Ctrl-click puts it in the set	Ctrl-click a totem: dropped and made the active set's totem for its element.
#P	totemsets	Totem sets
#C	
Totem sets	Up to four totems, one per element, thrown in your order with one key. A press throws the next totem that is not down yet (or is out of range / about to run out); with nampower every missing one is queued on the same press. Enemy players switch to their class's set, and a set named exactly like your target is picked for it.
Reset set	Takes every totem out of the set being edited, to pick a new one.
Make active	Your set key throws this set.
New set	An empty set to fill in.
Throw it	Throws the edited set now (as the key does).
Move frames	Drag the totem bars where you want them.
The set	Pick a set to edit; the preview's left-clicks change it too.
#C	The set
Edit set
Name	A set named exactly like a mob ("Nefarian") is picked when you target it.
Make active	This set is thrown by the set key.
New set
Delete	The last set cannot be deleted.
Fire
Earth
Water
Air
Thrown 1st	Swaps places with the element that had this turn.
Thrown 2nd	Swaps places with the element that had this turn.
Thrown 3rd	Swaps places with the element that had this turn.
Thrown 4th	Swaps places with the element that had this turn.
#C	
Throwing	How a press of the set key decides.
#C	Throwing
Whole set on one press (nampower)	Queues every missing totem at once with nampower's QueueSpellByName. Without nampower: one a press.
Drop again when out of range	A totem left more than the range behind counts as missing.
Drop again below	A totem with less time left than this counts as missing (0 = never).
Say which set and when all are down
Throw the set
Throw the whole set again	Every totem of the set, down or not.
Next set
Previous set
Totemic Recall
#C	
PvP and targets	Sets picked by who you target.
#C	PvP and targets
Enemy players pick their class's set	Back to your own set when you target something else.
A set named like the target is picked
Warrior
Rogue
Mage
Warlock
Hunter
Priest
Druid
Paladin
Shaman
#P	totemalerts	Timers and alerts
#C	
Timers and alerts	Words in the middle of the screen (and a sound) when a totem is about to run out, has run out, was destroyed or is left out of range; reminders for your shield and weapon imbue; the advisor for what your group needs cleansed.
Totem alerts
#C	Totem alerts
Time running out
First warning
Second warning	With a sound.
It has run out
It was destroyed	Gone before its time: killed, or replaced.
Out of range	You moved away from it.
Totem range	How far a totem reaches (most are 20 yd; Windfury and Grace of Air 20, Tremor 30).
All out of range: recall?	Every totem left behind: a reminder and the recall button glows.
#C	
How alerts show
#C	How alerts show
Middle of the screen
In chat
Sound
#C	
Shield and weapon	Reminders while they are off.
#C	Shield and weapon
Shield reminder
Shield
Weapon imbue reminder
Imbue
Button to put it back	A glowing button over the bars: click to cast the shield / imbue.
Also out of combat
Say it again after
Reminder sound
Put it back on
#C	
Totem advisor	Poison, disease, fear / charm / sleep on your group.
#C	Totem advisor
Advise totems	Your group's poisons light Poison Cleansing, diseases Disease Cleansing, fear / charm / sleep Tremor (party only - in a raid only you are checked).
Throw the advised totem
#P	totemheal	Smart heals
#C	
Smart heals	Two keys that heal the most hurt member of your group with the smallest rank that covers what they are missing. Battle heal prefers Lesser Healing Wave (fast); best heal prefers Healing Wave (more healing per mana). With SuperWoW it heals them without changing your target.
Heals
#C	Heals
Only below	Members above this much health are left alone.
Cover	The rank picked heals at least this share of what they are missing.
Battle heal
Best heal
#P	bulwark	Earthen Bulwark
#C	
Earthen Bulwark	For shamans with Elemental Weapons and Rockbiter on the weapon: your physical damage builds an earthen bulwark (20% of the damage, three times as much with a shield), up to 20% of your maximum health. When you are hit it absorbs 15% of the damage for 8 seconds or until it is used up. The bar fills with how full it is (the server's own "integrity" number) and turns bright with a timer line while it is absorbing. The amount is worked out from your maximum health, so it is marked ~.
Move frames	Drag the bulwark bar where you want it.
When it shows	Only ever on shamans.
#C	When it shows
Show
Stick it under the totem bars	Sits right under OctoTotems' bars (when they are together), as wide as them. Off = move it anywhere in layout mode.
Gap under the totems
#C	
What it shows	The parts of the bar.
#C	What it shows
Text	The amount is how full it is times 20% of your maximum health.
Text on the bar
Timer while absorbing	A thin line along the bottom and the seconds left of the 8 s.
"x3" while wearing a shield	With a shield the bulwark builds three times as fast.
Picture	The bulwark's icon left of the bar, grey while empty.
#C	
Look	Sizes and colours.
#C	Look
Width	Also Shift + wheel on the preview.
Height
Text size
Opacity
Filling up
Absorbing
Empty part
Timer line
Text
#P	flight	Flight timer
#C	
Flight timer	While you fly, a line from where you took off to where you land: a tick for every flight point on the way, a marker for where you are and the time left. With ClassicAPI the route and its length are read from the game's own flight paths, so the time is right on the first flight and the marker follows where you really are. Without it, a route's time is a guess until you have flown it once. Every flight is timed and remembered.
Move frames	Drag the flight bar where you want it.
What it shows	The parts of the bar.
#C	What it shows
Time left	Left of the line. A "~" in front = a guess (the route has not been flown yet and the client gave no path).
The stops on the way	A tick and the name of every flight point you pass.
"You" over the marker
A flyer on the marker
Short names	"Crossroads" instead of "Crossroads, The Barrens".
The picture at the end
Dark panel behind	A soft dark panel behind the whole bar, for bright places.
Flight times on the flight map	Hovering a flight point on the flight master's map shows how long the flight takes and how many stops it has.
#C	
Look	Sizes and colours.
#C	Look
Line length	Also Shift + wheel on the preview.
Line thickness
Text size
Flyer size
Picture size
Opacity
Line
Flown part, flyer and passed stops
Ends and stops ahead
Text
Own picture	Empty = a feather. Else a texture path, for example Interface\Icons\Ability_Mount_Gryphon_01.
#C	
Flight times	Kept for all your characters.
#C	Flight times
Forget all times	Click twice: every timed flight is dropped and timed again as you fly.
#P	framefade	Frame fade
#C	
Frame fade	For a clean screen while nothing is going on: the parts you pick fade away when you are at full health and mana, out of combat, not casting and have no target, and come back the moment any of that changes. Hover a faded part or hold a key to see it. UpsiUI's own fading (range, action bar fades) keeps working underneath. The idea comes from FrameFade by Grylls (MIT), which did this for the player and pet frames. /framefade
Try it: fade now	Fades the picked parts for 8 seconds, whatever is going on (also with the switch off).
Show everything	Everything back now; the wait before fading starts again.
What fades	The parts of your screen that fade. The rest is never touched.
#C	What fades
Player and pet	Your own unit frame and your pet's (UpsiUI's or the game's).
Action bars	Every action bar, the stance bar and the pet bar.
Buffs and debuffs	Your buffs, debuffs and weapon buffs at the top right.
Minimap	The minimap with its border, buttons and clock. Fully faded, the map itself hides.
Chat	The chat windows and their tabs. They come back for new messages and while you type.
Panels and XP bar	UpsiUI's info panels, the micro menu panel, the XP and reputation bars.
Meters	The damage / healing meter windows and their button.
#C	
Shown again when	Any of these brings the faded parts back at once. Untick one to let them stay faded through it.
#C	Shown again when
In combat
You have a target	Anything targeted: an enemy, a friend or yourself.
Health is low	Your health is under the mark below.
Health mark	100% = shown whenever your health is not full.
Mana or energy is low	Your mana or energy is under the mark below. Warriors: any rage.
Mana / energy mark	100% = shown whenever it is not full.
Casting	While you cast or channel a spell.
Your pet needs you	Your pet is hurt or unhappy.
In a group	Always shown while you are in a party or raid.
In a dungeon, raid or battleground	Always shown inside instances, battlegrounds and arenas; fading only out in the world.
Resting	Shown in inns and cities.
#C	
Seeing them while faded	Ways to look at a faded part without bringing it back for good.
#C	Seeing them while faded
Hover to show	Moving the mouse over a faded part shows it while the mouse is there.
Hovering one shows all	Hovering any faded part shows every part.
Hold a key to peek	While this key is held everything is shown.
Chat after a message	Seconds the chat stays shown after a new say, whisper, party, raid or guild message (0 = not at all). It also shows while you type.
#C	
The fade	How far, how fast and after how long.
#C	The fade
Faded to	0% = gone completely; higher keeps a faint outline of each part.
Wait before fading	Seconds of calm before the parts start to fade.
Fade out time	How long the fade away takes.
Fade in time	How long coming back takes (0 = at once).
Fade on flight paths	On a flight path the parts fade at once, even at low health or mana.
#P	qolcursor	Cursor ring & crosshair
#C	
Cursor ring & crosshair	A ring that follows your mouse, so you never lose it in a fight, with your casts and the global cooldown running round it. And a crosshair over your character that turns green, yellow or red with your target's range. Both are off until you tick them below. /upsicursor and /upsicrosshair open this page; add on or off to switch them (/upsicursor on).
Try the ring	Shows the ring at your mouse with a pretend cast and global cooldown (also when it is off).
Line up the crosshair	Shows the crosshair for 20 seconds (also when it is off) so you can move it over your character with the sliders below.
Cursor ring	A ring round your mouse pointer.
#C	Cursor ring
Cursor ring	A ring that follows your mouse pointer.
Show it	When the ring is there. Casts and the global cooldown always show while the ring is on.
Size	How big the ring is (its outer edge from the pointer).
Thickness
Ring colour
Own colour	The ring's colour when "My own colour" is picked. Its see-through-ness counts for the class colour too.
Centre dot	A small dot in the middle of the ring.
Dot size
#C	
Casts and the global cooldown	Your casts fill the ring; the global cooldown runs round a smaller ring inside it.
#C	Casts and the global cooldown
Cast ring	Your casts fill the ring as they go; channels start full and drain.
Cast colour
Flash when a cast lands	A quick flash of the ring when a cast finishes.
Global cooldown ring	The global cooldown runs round a smaller ring inside.
Global cooldown colour
Hide the GCD while casting	Only the cast shows while a cast runs; the GCD comes back if any is left after it.
GCD bar too	The global cooldown as a bar, under your cast bar or anywhere (Swing Timer > GCD bar).
#C	
Finding your mouse	Extras that help you keep track of the pointer.
#C	Finding your mouse
Shake to find	Shake the mouse and the ring grows big for a moment, so you can see where the pointer is.
Hide while turning the camera	The game hides the pointer while you hold the right mouse button; the ring hides with it.
#C	
Crosshair	A mark over your character.
#C	Crosshair
Crosshair	A mark over your character, coloured by your target's range.
Show it
Shape
Size
Line thickness
Gap in the middle	Space between the cross's lines and the middle.
See-through
Black outline	A thin black edge so it shows on bright ground.
#C	
Lining it up	The 1.12 game cannot tell an addon where your character is on the screen, so the crosshair sits at the middle and you move it over your character here.
#C	Lining it up
Left / right
Up / down
Back to the middle	Puts the crosshair back at the middle of the screen.
#C	
Range colours	The crosshair's colour says how far your target is.
#C	Range colours
Colour by range	Off: always the first colour.
No enemy target
In melee range
In spell range
Too far
Melee range	Used when there is no Attack button on your bars.
Spell range	30 for most spells, 35 for hunters, 40 for heals.
#P	gcdbar	GCD bar
#C	
GCD bar	A bar for the global cooldown: the 1.5 seconds (1 second for rogues and cat form) after a spell when your other spells wait. Watch it to press the next spell the moment it is ready. It reads the global cooldown from nampower or ClassicAPI when you have them (exact), else from your spellbook. /upsigcd opens this page; /upsigcd on or off switches it.
Try it on screen	Shows the real bar for 6 seconds with pretend global cooldowns (also when it is off).
Move it	Frees the bar from the cast bar and opens Move Frames so you can drag it anywhere.
Where	Under your cast bar, or anywhere you move it.
#C	Where
Where
Side of the cast bar
Gap to the cast bar
As wide as the cast bar	Takes the cast bar's width (the width slider is used otherwise).
#C	
Size and look	How the bar looks.
#C	Size and look
Width	Its length (height for an up / down bar).
Height	Its thickness.
Direction
Fill
Bar texture
Bar colour
Own colour	Used with "My own colour". Its see-through-ness counts for the class colour too.
Background
Border	UpsiUI's thin border round the bar.
Spark	A bright line at the bar's moving edge.
Spark colour
See-through
#C	
Text and icon	The time left and the spell that started the global cooldown.
#C	Text and icon
Time left	Seconds left on the global cooldown.
Time place
Decimals
Text size
Text colour
Spell icon	The icon of the spell that started the global cooldown. With SuperWoW any spell (macros too); without it, the action button you pressed.
Icon size
#C	
When it shows	When the bar is on the screen.
#C	When it shows
Show it
Hide while casting	The cast bar already shows a cast: the GCD bar waits until it ends.
Flash when ready	A quick flash the moment the global cooldown ends.
Fade time	How long it takes to fade in and out (0 = at once).
#P	bigwigs	BigWigs
#C	
BigWigs	BigWigs is a separate add-on by Hapto and others and keeps updating itself; this page shows it in UpsiUI's look. Everything here is BigWigs' own setting: changing it here is the same as in its /bw menu, and new BigWigs settings appear here by themselves.
Get BigWigs + the new raid visuals	What you get and how to put it in: two minutes.
#P	bigwigsboss	Boss modules
#C	
Boss modules	Each raid's bosses and what BigWigs warns you about for them. Pick a raid; a raid whose modules are not loaded yet has a button to load them.
Get BigWigs + the new raid visuals	What you get and how to put it in: two minutes.
#P	bigwigsextra	Extras
#C	
Extras	BigWigs' extra tools (range, proximity, respawn timers and more), from its own settings.
Get BigWigs + the new raid visuals	What you get and how to put it in: two minutes.
#P	honor	Honor
#C	
Honor	Your Honor tab (character window > PvP) in battle colours: rank and badge, your honor points, a big rank progress bar with today's gain lit, the honor still needed for the next rank (learnt from your own kills), the week's honor against the cap with the reset countdown, the game's numbers and your last days. Every honor gain, battleground win and loss and step of rank % is kept per character. HonorSpy's history is copied in once when it is loaded. /honor opens it.
The page	How the Honor tab looks. The Arena tab and the server's own honor points are left as they are.
#C	The page
Our Honor page	Off: the game's own Honor tab (needs a reload).
Battle art	The battleground scene behind it, worn and burnt at the edges. Off: plain and dark.
Scene darkness	How dark the battle scene behind the numbers is.
Bar colour	The rank bar's colour. Faction: Horde red, Alliance blue.
Your own colour	Used when the bar colour is "Your own colour".
Honor to the next rank	Under the bar: about how much honor the next rank still takes, learnt from your own records at this rank (shows once 8 steps of rank % are seen).
Weekly cap	The honor a week can hold (OctoWoW: 20 000).
Open my Honor tab	The character window on its PvP tab (/honor).
#C	
Character window	The whole character window in the same battle look: worn and burnt, your faction's crest behind your character, your name in gold with your rank badge, and a glow round your rare and better gear.
#C	Character window
Battle look	Off: UpsiUI's plain window (fully gone after a reload).
Window darkness	How dark the window is under the grime.
Faction crest behind you
Rank badge by your name
Glow round rare+ gear	A soft glow in the item's quality colour round each worn item of rare or better.
Stats tab	A tab in your character window with this character's numbers: gold, kills, deaths, quests, bosses, travel, PvP and more. /upsistats opens it.
Same look on the other windows	Spellbook, talents, quest log and the profession windows get the worn finish too.
New profession windows	Trade skills and Enchanting laid out anew: search and filters above the list, categories as gold bars, the profession's picture behind the recipe. Off: UpsiUI's own skin (needs a reload).
Missing recipes button	In the new profession windows: a "Missing" button beside the search box lists every recipe you do not know yet, easiest first, with where it comes from (trainer, vendor, drop).
Craft cost and profit	What the reagents cost against what the craft sells for, from the auction house's usual prices (else the vendor's): under the picked recipe, and the profit at the end of every recipe row.
#C	
Your records	Every honor gain, battleground result and step of rank %, per character.
#C	Your records
Keep for	Older records are dropped.
Copy HonorSpy's history	The first time TurtleHonorSpyEnhanced is loaded, its history comes over to this character (HonorSpy keeps one per realm and faction). Its own records are left as they are.
Copy from HonorSpy now	Copies anything new from HonorSpy's history (it must be loaded).
#P	demo	Demo mode
#C	
Demo mode	A pretend raid, dungeon, battleground, target dummy or AFK screen on your own screen, with all your settings running: your real frames fill with a made-up group and enemy, with cast bars, debuffs to cure, raid warnings, threat, meters and combat text. It loops until you stop it. Nothing real happens: the game and other add-ons see none of it, nothing is sent to anyone, and Stop puts everything back. Use Edit on the bar at the top of the screen to change things while it runs.
Start a demo	Pick one; it runs until you press Stop.
#C	Start a demo
Stop the demo	Everything back as it really is.
Skip to the next part	Trash, boss, kill, rest.
#C	
Make it happen	While a demo runs (not AFK or the target dummy): press one to see how your setup shows it. One that needs a fight starts the boss first.
#C	Make it happen
Overthreat	You climb past the pull point and the boss turns to you: your threat window, label, popup and sound.\n\nLit while it is on - click again to stop it and go back to the normal fight.
DoTs pull aggro	Just under the pull point with DoTs still ticking: "DoTs pull in 5 s" counts down, the popup comes, then you pull.\n\nLit while it is on - click again to stop it and go back to the normal fight.
Tank dies	The main tank dies: the off-tank takes the boss, the threat list changes holder.
Raid-wide damage	A big hit on everyone: low health bars, heal prediction, your incoming damage text.
Boss casts a big spell	A 4 second cast on the boss's cast bar (target frame, nameplate) that hits the raid when it ends.
Debuffs to cure	Curses, poisons, diseases and magic on ten raiders: raid frame debuff colours, OctoRinse, dispel markers.
Boss enrages	A raid warning and an emote: the boss hits the tank twice as hard until you click it off.\n\nLit while it is on - click again to stop it and go back to the normal fight.
Healers run out of mana	Every healer's mana stays near zero until you click it off: mana bars, low-mana warnings; healing stops.\n\nLit while it is on - click again to stop it and go back to the normal fight.
Someone dies	A random raider dies: grey frame, the meters' deaths, a res to come.
Battle res	One dead raider is brought back mid-fight (Rebirth).
Res everyone	Every dead raider is resurrected, one after another in chat.\n\nLit while it is on - click again to stop it and go back to the normal fight.
Wipe	The raid goes down over a few seconds; after it, the same boss again (Res everyone to bring them up at once).\n\nLit while it is on - click again to stop it and go back to the normal fight.
Kill the boss	The boss dies at once: kill message, meters' fight ends, the rest after it.
#C	
What joins in
#C	What joins in
Boss on your target frame	Your target frame, target of target and the raid's targets show the boss (its crest or dragons, its cast bar).
Meters	The meter windows show the test fight while the demo runs.
Combat text	Sample combat text while the demo runs.
Raid warnings	Boss abilities and pulls in the middle of the screen, with the raid warning sound.
Wipe every ... bosses	0 = never, 1 = every boss, 3 = every third. The raid goes down on that pull and tries the same boss again.
#P	auction	Auction house
#C	
Auction house	UpsiUI's own auction window, in place of the game's at an auctioneer: search every page at once and sort by price each, bid or buy out, sell stacks of any size at a price taken from what is up now, see and cancel your auctions, and bid again where you were outbid. It remembers what things sell for. Off = the game's own window (or another auction add-on), and nothing of this is loaded.
Selling	What the Sell tab fills in for you.
#C	Selling
Undercut by	How far under the cheapest other seller "Undercut cheapest" goes: copper, or percent with the box below.
Undercut in percent	Off: the number above is copper. On: it is a share of their price.
Starting price	The starting price as a share of the buyout, when you only fill in a buyout.
Auctions last	The length picked when an item has no saved choice.
Start with every stack I have	Off: the number of stacks starts at 1.
Look prices up when I pick an item	Picking an item on the Sell tab searches the auction house for it at once.
A picked item's price	What the price starts at once the item has been looked up. Clicking an auction under "On the auction house now" always lines your price up with it.
#C	
Window	Drag its title bar to move it; the place is kept.
#C	Window
Size
Open on the tab I was on	Off: it always opens on Browse.
Categories on the Browse tab	The game's list of kinds, sorts and slots on the left of Browse (also the Categories button there).
Search when I pick a category or rarity	Off: pick them, then press Search.
Offer item names while I type	A list of matching item names under the search box: click one, or Tab / arrow keys and Enter. Items seen on the auction house come first.
Alt + click a row buys it out	In the auction lists, Alt + click buys the auction out at once, with no Buyout button press. Off: only the Buyout button buys. (Ctrl + click always tries the item on.)
One line for the same auctions	Auctions of the same item from the same seller at the same stack size and price are one line with how many there are ("9x"). Click the line to open the rest under it. Takes a reload.
Right-click a bag item to sell it	While the auction window is up, right-clicking an item in your bags puts it on the Sell tab.
Auction price in item tooltips	An item's usual auction price (each, and for the stack) in its tooltip, everywhere.
Back to its first place	Forget where you dragged the window.
#C	
Sales, ledger and sharing	The Ledger tab notes every sale, purchase, expiry and outbid as it happens; the auction house's mail then gives the exact gold.
#C	Sales, ledger and sharing
Tell me when something sells	A line in the middle of the screen and in chat the moment a buyer is found - also when you are won or outbid on a bid - wherever you are.
With a coin sound
Empty the ledger	Click twice: every line of the ledger of this realm and faction is dropped.
#C	
Speed	Why a full search is fast or slow.
Price history	Per realm and faction, for all your characters.
#C	Price history
Forget all prices	Click twice: the price history of this realm and faction is dropped.
#P	mail	Mailbox
#C	
Mailbox	UpsiUI's own mail window, in place of the game's at a mailbox: every mail in one list, Collect all that never gets stuck (a mail it cannot take is left and the rest still come), and sending many items at once. Off = the game's own window (or another mail add-on), and nothing of this is loaded.
Collecting	What Collect all does.
#C	Collecting
Collect as soon as the mailbox opens	Takes everything (or what the Inbox's choice says) without a click.
Throw away emptied letters	Off: letters stay in the inbox after their gold and items are taken.
Keep letters players wrote in	A letter from a player with text in it stays, even when emptied.
Keep bag slots free	Collecting stops taking items when only this many bag slots are left (gold still comes).
Wait for each mail	How long a mail may take before it is left and the next one goes. Raise it on a slow connection.
Say what was collected in chat
#C	
Sending	The Send tab.
#C	Sending
Right-click bag items to attach them	While the mailbox is open, a right-click in your bags puts the item on the Send tab.
Forget names	The To box stops suggesting the names you sent mail to (guild and friends still come).
#C	
Mail history	The History tab of the mail window.
#C	Mail history
Keep a mail history	What you send and receive is listed on the History tab for seven days, with a search. It stays on this PC.
#C	
Cash on delivery	Who may ask you for money.
#C	Cash on delivery
Block C.O.D. from strangers	Cash on delivery is only paid to the people ticked below and to your allowed list. Off: to everyone but the blocked list.
Allow my own characters
Allow friends
Allow guild members
Ask before paying	A second click within 5 seconds pays. Off: one click pays.
Always allowed	Names with a comma between them, for this realm.
Always blocked	Names with a comma between them, for this realm. A blocked name is never paid.
#C	
Window	Drag its title bar to move it; the place is kept.
#C	Window
Size
#P	lzrolls	Loot rolls
#C	
Loot rolls	OctoLazy rolls for you by your rules: top to bottom, the first rule that matches an item decides Need, Greed, Pass or Ask me. An item no rule matches is left to you, as always. Switched off = _LazyPig's jobs are the game's again and nothing of OctoLazy is loaded.
Your rules	Asked from the top; the first that matches decides. Click a roll to change it, a name to edit the rule.
#C	Your rules
+ Need rule	A new rule at the top: Need on the items you put in its box.
+ Greed rule	A new rule at the top: Greed.
+ Pass rule	A new rule at the top: Pass.
Starting rules	Throws your rules away and puts the starting ones back (rep items of Zul'Gurub, The Black Morass, Naxxramas, Ahn'Qiraj...).
#C	
Roll settings	When and how OctoLazy rolls for you.
#C	Roll settings
Roll for me by my rules	Off: every roll is yours, the rules wait.
Roll by itself up to	Items of a higher quality always stay for you to roll.
Wait before rolling	Time to look at the item first; 0 = at once.
Hold Shift when the roll shows = it is mine	Holding Shift as the roll window comes up leaves that one roll to you.
Never Need what I cannot use	A rule's Need becomes Greed for an item your class or skills cannot use.
Answer the bind on pickup question	Rolls made by OctoLazy say yes to "this item binds when picked up".
A chat line for each roll	What was rolled, on what, and which rule did it.
Yes to bind on pickup when I loot alone	Out of a group, a bind on pickup item is looted without asking.
Ctrl + Alt rolls every open green item	_LazyPig's key: hold Ctrl and Alt for a moment while green roll windows are up.
Ctrl + Alt rolls
#C	
Try an item, and what it rolled	See what OctoLazy would roll on an item.
#C	Try an item, and what it rolled
Item	An item ID (19708) or a link (Shift-click an item while typing here).
#P	lzgroup	Groups
#C	
Groups	Invites, summons, resurrections and duels answered for you, the way you pick here.
Group invites	Who you join without being asked.
#C	Group invites
Join guild members
Join friends
Join anyone	Also people who are not friends or in your guild.
Say no to everyone else	Invites from people who are not friends or guild members are turned down at once.
Not while in a battleground or its queue	There the invite window stays for you.
Say no to guild invites	Guild invites are turned down (a chat line says who).
#C	
Summons	A warlock's or meeting stone summon.
#C	Summons
Take summons	Say no on the summon window to stop it.
When
Wait	With "After a few seconds".
Wait while I am in combat	Taken once the fight ends, if there is time left.
#C	
Resurrections	A priest's, paladin's or shaman's resurrection.
#C	Resurrections
Take resurrections
Where
Not from someone in combat	Then the window stays for you (you might land in the fight).
#C	
Duels	Duel requests.
#C	Duels
Turn duels down	Hold Shift when it comes to see it.
But not from friends and guild members
#P	lzbg	Battlegrounds
#C	
Battlegrounds	Queues, entering and leaving, and the small chores of a battleground.
When the queue pops	The "enter battleground" window.
#C	When the queue pops
Enter by myself	Leave Queue on its window to stop it.
When
Wait	With "After a few seconds".
Not while I am away (AFK)
#C	
In the battleground	Dying, the end, shared quests.
#C	In the battleground
Release at once when I die	Not with a soulstone up.
Leave when it is over
Leave after	Time to see the scores.
Turn down quests shared by players	No more "Empty Stables" pop-ups.
#C	
At the battle master	Talking to a battle master.
#C	At the battle master
Queue at once	As a group when you lead one; hold Shift to pick yourself.
Tell the group I queued us
#C	
Flag carriers	Read from the battleground's lines.
#P	lznpc	NPCs & quests
#C	
NPCs & quests	Fewer clicks at people: menus skipped, quests taken and handed in.
Skip the talking	When a menu has just one of these, it opens at once.
#C	Skip the talking
Skip the menu	Hold Ctrl as you talk to see it all the same.
Flight masters
Vendors
Bankers
Battle masters
Trainers	Off by default: some trainers also reset talents.
Always pick these lines	Menu lines picked at once, split by commas.
#C	
Quests	Taking and handing in quests.
#C	Quests
Quest help
Take new quests	Also accepts the quest text.
Repeat the last quest at the same person	Token and repeat quests (scourge stones, marks, coins) go round fast.
With a choice of rewards	"Remember": pick the reward yourself once (a Zanza, a token reward), and from then on that quest is handed in with the same one.
List them	Every remembered quest and its reward, in chat.
Forget them all	The next hand-in of each quest asks again.
#P	lzmore	Bags, chat & more
#C	
Bags, chat & more	Bag clicks, quieter chat, Salvation, the camera and key combinations.
Bags	Clicks on bag items.
#C	Bags
Right-click puts an item in the trade or the mail	With the trade or mail window up. (At the auction house: Auctions > Right-click a bag item to sell it.)
Shift + right-click: make stacks of a number	A small window asks how many in each stack (not at a vendor).
#C	
Chat	Lines you would rather not see.
#C	Chat
Hide other players' rolls on green and blue items	Who won is still shown.
Hide other players' grey and white loot
Hide my own grey and white loot	Only the chat line - you still loot it. What you buy or craft still shows.
Hide "your share of the loot" lines
Quiet the World channel
Its name
In raids
In dungeons
In battlegrounds
Everywhere
#C	
Salvation	Blessing of Salvation lowers threat - bad for a tank.
#C	Salvation
Take Salvation off
#C	
Camera	How far the camera can go out.
#C	Camera
Farther camera
Up to
#C	
Key combinations	Held for a moment, with nothing else pressed.
#C	Key combinations
Use key combinations	Ctrl + Alt: open a trade with your target, or accept the trade. Ctrl + Shift: follow your target. Alt + Shift: inspect them.
Ctrl + Alt + Shift logs out
#P	tttips	Tooltip
#C	
Tooltip	What every tooltip shows and how it looks. Pick a look with one click (Plain, Neat, Everything) or set each part yourself: show it always, only while Shift is held, or never. The box always grows to hold its lines.
Plain	Only what the game and UpsiQuest put there: name, level, quest progress. Every extra below is switched off.
Neat	Everything on, each value as short as it can be.
Everything	Everything on, each value in full.
Reload for font / place	The tooltip's place and status bar are set when you log in: changes to them show after a reload.
Players and NPCs	The lines UpsiUI adds to a player's or NPC's tooltip.
#C	Players and NPCs
Health bar	The bar above the tooltip.
Health numbers	356 / 356 on the bar.
Health always in %	100% instead of the numbers.
Names in class colour	Players' names in their class colour.
Border in their colour	The tooltip's edge in the class / reaction colour. Off: the normal border.
PvP rank title	[Sergeant] after a player's name.
Guild	<Guild> under the name.
Guild rank	The guild rank beside the guild, a star on the guild master.
Their target	Who they are targeting, under the name.
Movement speed	How fast you, a player or an NPC moves: 100% is running on foot. Grey while standing still (ClassicAPI).
Who cast a buff	"Cast by" on buff and debuff tooltips (ClassicAPI).
#C	
Enemy mobs	An enemy's numbers (MobStats' formulas; MobStats' own lines are hidden while these are on).
#C	Enemy mobs
Mob stats (all three)	Never = none of the three below.
  Hits	Its melee hit, how often and its damage per second, coloured by how hard it hits you.
  Armor	Its armor and how much of your physical damage that takes off.
  Resists	How much of your spells each school's resistance takes. More than three schools: three a line.
#C	
Items	Item tooltips.
#C	Items
Item level	An item's level beside its name (ClassicAPI).
Where it drops	Who drops the item and how often, where it is found, who sells it (UpsiQuest's database). Hold Shift for more of them.
Drops listed	How many creatures "Drops from" names before "N more - hold Shift".
Disenchants into	What the item turns into, the Enchanting it needs and what that is worth at the auction house.
Item IDs	The item's number in its tooltip (and the spell's on auras).
How many you have	Bags, bank and worn counts (and your other characters'). Takes a reload.
Always compare items	The item you wear shows next to every item tooltip.
Compare base stats	The comparison lists the base stats too.
Quest of a quest item	Quest items name their quest.
Quest item count	How many a quest wants.
#C	
Sell price	What a vendor gives you for an item, on its tooltip. The same look in your bags, on links and at the vendor.
#C	Sell price
Sell price	Where it shows. At a vendor the game always shows it.
Price style	Coins, or letters: 12s 84c.
"Sell:" in front	The word before the price.
Buy price too	Sell and Buy, with the price of one for a stack. Off: hold Shift to see them.
Coin size
Number colour	The numbers before the coins. Their font and size are the tooltip's (Font and box).
#C	
Herbs, ore and skinning	Gathering and skinning: the skill it needs against yours (red can't, orange / yellow / green how often it teaches you) and what it gives.
#C	Herbs, ore and skinning
Herbs and ore	On a herb or ore node.
Skinning	On a creature you can skin; what it gives once it is dead (or with Shift).
#C	
How values read	How long each value is. Short keeps the tooltip narrow.
#C	How values read
Hits shown as
Armor shown as
Resists shown as
Skill shown as	Herbs, ore and skinning.
Chances in colour	Drop chances: likely green, fair white, rare grey. Off: all in the value colour.
Gap above the extras	A blank line between the item's own lines and UpsiUI's.
#C	
Colours	The colours of UpsiUI's extra lines.
#C	Colours
Labels	Hits, Armor, Drops from, Skinning...
Values	The numbers on the right.
Names	Creatures, vendors and items in the lists.
Notes	The grey words after a value (every 2.0s, you 123, zones).
Default colours	Soft blue labels, white values and names, grey notes.
Gold labels	Labels in the game's gold.
#C	
Font and box	The text and the box itself.
#C	Font and box
Keep every line inside the box	The box grows so no line runs past its edge (other add-ons' lines too).
Font
Text size
Background	How solid the tooltip's background is.
Health bar texture	Takes a reload.
#C	
When it shows	Hidden in combat, and how it goes away.
#C	When it shows
In combat	Hide tooltips while you fight.
Disappear at once	The tooltip is gone as soon as the mouse leaves. Off: it fades out slowly, as the game does.
#C	
Where it shows	Where tooltips without a place of their own show. Takes a reload.
#C	Where it shows
Tooltip anchor	Bottom right, above the right chat (dodges it), at the mouse, or your own spot.
At the mouse: side
At the mouse: distance
Move the anchor	Sets the place to your own spot and opens layout mode: drag the Tooltip Anchor box, then click Done.
#L	Bags & Bank	
Anchor Bags Above Chat
Bagslots Per Row
Bankslots Per Row
Disable Item Quality Color For "Common" Items
Enable Full-Text Search
Enable Item Quality Color For Equipment Only
Enable Movable Bags
Hide Chat When Bags Are Opened
Item Slot Size
#L	Components	Modules
Disable Module actionbar-octo
Disable Module actionbar-options
Disable Module addonbuttons
Disable Module addoncompat
Disable Module addons
Disable Module addonskin
Disable Module adverts
Disable Module art-manager
Disable Module art-options
Disable Module auction-ledger
Disable Module auction-options
Disable Module auction-window
Disable Module autoattack
Disable Module autoloot
Disable Module autoloot-log
Disable Module autoloot-options
Disable Module autovendor
Disable Module bagcategories
Disable Module bagcategories-options
Disable Module bags
Disable Module bags-octo
Disable Module bags-options
Disable Module bigwigs
Disable Module bigwigs-options
Disable Module bosstimers
Disable Module bubbles
Disable Module buff
Disable Module buffs-options
Disable Module buffwatch
Disable Module bulwark
Disable Module bulwark-options
Disable Module castbar
Disable Module castbar-options
Disable Module cdm-options
Disable Module charframe
Disable Module charpage-stats
Disable Module chat
Disable Module chat-bar
Disable Module chat-history
Disable Module chat-options
Disable Module chat-plus
Disable Module chat-raid
Disable Module chat-whispers
Disable Module clickcheck
Disable Module coffee
Disable Module combo
Disable Module combo-options
Disable Module combopoints
Disable Module consumes-options
Disable Module cooldown
Disable Module cursor
Disable Module cursor-options
Disable Module custom
Disable Module custommedia
Disable Module demo-options
Disable Module dll-check
Disable Module dll-extras
Disable Module dll-options
Disable Module dots-options
Disable Module dots-target
Disable Module easteregg
Disable Module enchantwork
Disable Module enchantwork-options
Disable Module energytick
Disable Module eqcompare
Disable Module escapefix
Disable Module firstrun
Disable Module flight
Disable Module flight-options
Disable Module focus
Disable Module framefade
Disable Module framefade-options
Disable Module gather
Disable Module gather-options
Disable Module gcdbar
Disable Module gcdbar-options
Disable Module gear-events
Disable Module gear-options
Disable Module gear-queue
Disable Module gear-sheet
Disable Module gear-slots
Disable Module gear-specs
Disable Module gm
Disable Module group
Disable Module gryphons
Disable Module hdgraphic
Disable Module home-options
Disable Module honor
Disable Module honor-options
Disable Module hoverbind
Disable Module hunterbar
Disable Module idtimer
Disable Module idtimer-options
Disable Module infight
Disable Module keybinds
Disable Module keymap
Disable Module layouts-forever
Disable Module layouts-pvp
Disable Module layouts-ready
Disable Module logsnotice
Disable Module loot
Disable Module lootfilter
Disable Module lootfilter-options
Disable Module macroicons
Disable Module mail
Disable Module mail-history
Disable Module mail-options
Disable Module mail-window
Disable Module map
Disable Module mapcolors
Disable Module mapreveal
Disable Module mcrunes
Disable Module meters-breakdown
Disable Module meters-capi
Disable Module meters-clog
Disable Module meters-hover
Disable Module meters-options
Disable Module meters-test
Disable Module meters-threat
Disable Module meters-window
Disable Module minigames-options
Disable Module minimap-options
Disable Module minimap-style
Disable Module mirrortimers
Disable Module movers
Disable Module movers-options
Disable Module nameplates
Disable Module octo-blizzard
Disable Module octo-context
Disable Module octo-layouts
Disable Module octo-new
Disable Module octo-options
Disable Module octo-windows
Disable Module octoaccounts
Disable Module octobg-info
Disable Module octoboards
Disable Module octoboards-window
Disable Module octolazy-options
Disable Module octolink
Disable Module octoloot
Disable Module octoloot-options
Disable Module octoloot-quests
Disable Module octorank
Disable Module octorank-options
Disable Module octorank-timer
Disable Module octoshare
Disable Module octoshare-alts
Disable Module octoshare-feeds
Disable Module octoshare-groupgear
Disable Module octoshare-options
Disable Module octototems-options
Disable Module panel
Disable Module panelfade
Disable Module perf
Disable Module perf-checkup
Disable Module perf-options
Disable Module perf-pc
Disable Module perf-window
Disable Module pet
Disable Module pettarget
Disable Module pixelperfect
Disable Module pixelsnap
Disable Module plates
Disable Module plates-auras
Disable Module plates-fx
Disable Module plates-lists
Disable Module plates-options
Disable Module player
Disable Module powerbar
Disable Module procwatch
Disable Module professions-missing
Disable Module professions-octo
Disable Module professions-profit
Disable Module qol-options
Disable Module questing
Disable Module questing-options
Disable Module questitem
Disable Module raid
Disable Module raidpets
Disable Module raidtools
Disable Module range
Disable Module range-options
Disable Module rares
Disable Module rares-options
Disable Module rinse-options
Disable Module roll
Disable Module screens-share
Disable Module screenshot
Disable Module scrm-options
Disable Module sct
Disable Module sct-options
Disable Module sct-preview
Disable Module sellvalue
Disable Module share
Disable Module skin
Disable Module superwow
Disable Module swing-options
Disable Module talentplan
Disable Module talentplan-options
Disable Module target
Disable Module targettarget
Disable Module targettargettarget
Disable Module text-engine
Disable Module text-options
Disable Module themes
Disable Module thirdparty
Disable Module thirdparty-vanilla
Disable Module tooltip
Disable Module tooltip-extras
Disable Module tooltip-options
Disable Module totems
Disable Module tracking
Disable Module transports
Disable Module turtle-wow
Disable Module tutorial
Disable Module uf_tukui
Disable Module unitframes-blizz
Disable Module unitframes-clean
Disable Module unitframes-looks
Disable Module unitframes-octo
Disable Module unitframes-options
Disable Module unitxp
Disable Module unlock
Disable Module unusable
Disable Module updatenotify
Disable Module weirdutils-bar
Disable Module weirdutils-guard
Disable Module weirdutils-options
Disable Module weirdutils-tracking
Disable Module worldbuffs
Disable Module xmas-skin
Disable Module xpbar
#L	Components	Skins
Disable Skin Auctionhouse
Disable Skin Battlefield
Disable Skin Battlefield Minimap
Disable Skin Battlefield Score
Disable Skin Books
Disable Skin Character
Disable Skin Coin Pickup
Disable Skin Color Picker
Disable Skin Dress Up Frame
Disable Skin Flightmaster
Disable Skin Friends
Disable Skin GM Survey
Disable Skin Game Menu
Disable Skin Gossip and Quest
Disable Skin Group Finder
Disable Skin Guild Registrar
Disable Skin Guild Tabard
Disable Skin Help
Disable Skin Inspect
Disable Skin KeyBindings
Disable Skin Macro
Disable Skin Mailbox
Disable Skin Merchant
Disable Skin Opacity
Disable Skin Options - Sound
Disable Skin Options - Video
Disable Skin Pet Stable Master
Disable Skin Petition
Disable Skin Popup Dialogs
Disable Skin Profession
Disable Skin Quest Log
Disable Skin Quest Timer
Disable Skin Readycheck
Disable Skin Spellbook
Disable Skin Stack Split
Disable Skin Talents
Disable Skin Tooltips
Disable Skin Trade
Disable Skin Trainer
Disable Skin Tutorial
#L	Settings	Appearance
Accent Color
Action Bar Border Size
Background Color
Bags Border Size
Border Color
Chat Border Size
Custom Accent Color
Enable Frame Shadow
Enable Pixel Perfect Borders
Force Blizzard Borders (|cffffaaaaExperimental|r)
Frame Shadow Intensity
Global Border Size
Nameplate Border Size
Panel Border Size
Scale Border On HiDPI Displays
Unit Frame Border Size
#L	Settings	GM-Mode
Disable GM-Mode
Selected Core
#L	Settings	General
Enable Offscreen Frame Positions
Estimate Enemy Health Points
Highlight Settings That Require Reload
Login Screen Account Panel (next game start)
Required Damage In Percent
Show Incompatible Config Entries
Threshold To Trust Health Estimation
#L	Thirdparty	Integrations
AtlasLoot
BetterCharacterStats
CleverMacro
Crafty
DPSMate (Dock)
DPSMate (Skin)
DruidManaBar
FlightMap
HealComm
KLH Threat Meter (Dock)
KLH Threat Meter (Skin)
MrPlow
MyRolePlay
NoteIt
SWStats (Dock)
SWStats (Skin)
ShaguDPS (Dock)
ShaguDPS (Skin)
Show Meters By Default
SortBags
SuperMacro
TW Threatmeter (Dock)
TW Threatmeter (Skin)
TheoryCraft
Use Chat Colors for Meters
WIM
#L	XP Bar	Experience Bar
Aligned Position
Always Show
Bar Texture
Display Mode
Don't overlap rested
Experience Color
Frame Anchor
Height
Hide Timeout
Only Show On Mouse Over
Orientation
Rested Color
Show Text
Vertical Text Offset
Width
#L	XP Bar	Reputation Bar
Aligned Position
Always Show
Display Mode
Frame Anchor
Height
Hide Timeout
Only Show On Mouse Over
Orientation
Show Text
Vertical Text Offset
Width
]]
