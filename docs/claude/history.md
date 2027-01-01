# History and roadmap (moved from CLAUDE.md; read on demand)

## Roadmap (approved 19 Oct 2026)
0. Foundation: branch, toc, this file, tests. DONE.
1. Look and feel. DONE 19 Oct (not seen in game): env/octo.lua - `pfUI.octo.look` (1px black
   borders, 0.06 backdrops, PT Sans Narrow Bold text, Expressway numbers/unit/cooldown/combat,
   img\bar_elvui on unit frames, castbar, nameplates, tooltip, xp bar), `pfUI_profiles["Octo"]` =
   Slim + look (fresh installs and both resets use it; first-run wizard has an Octo button),
   `pfUI.octo.ApplyLook()` = button "Apply Octo Look" at the top of Settings > Appearance (changes
   only look keys, never sizes/positions). Accent colour: `appearance.accent.mode` class|custom +
   `.color`, `pfUI.api.GetAccentColor()` used by SetHighlight / SkinButton / rotate / dropdown
   highlight in api/ui-widgets.lua. Still teal (pfUI's |cff33ffcc / .2,1,.8): options window tree,
   scrollbar thumbs - phase 4 moves those to the accent.
2. Layout mode. DONE 19 Oct (not seen in game), modules/unlock.lua. pfUI already had drag, grid,
   middle-click reset and a right-click box (anchor, X/Y, arrows, Configure). Added: snapping while
   dragging (`SnapBox`: other movers' outer edges (frame + border, so boxes sit flush) and
   centres and the screen edges/centre first, grid lines second, 10 px, accent guide lines, Alt
   or the Snap box = off). Seen in game 19 Oct: the first version (snap on release after the
   client's StartMoving) did not snap - the client reports a moved frame's edges late. Now the
   drag is done by hand: DragOnUpdate moves the selection from the cursor and pulls it onto the
   snap live; the drop saves from those numbers (AnchorFor = screen third, AnchorOffsets) and
   never reads edges back. Reparents to UIParent at drag start, as pfUI did on drop. Grid drawn from the centre
   with exact accent centre lines, top bar (Snap, grid -/+ 32/64/128/256 cells, ?, Reset All,
   Done), Shift on the arrows = 10 px, `/moveui` and `/pfmove`, options window only reopens when
   layout mode was started from it, help box only on first use (`unlock.helpseen`). Config group
   `unlock`: snap, gridsize, helpseen.
3. Installer + profile strings. DONE 19 Oct (not seen in game).
   modules/firstrun.lua rewritten as one ElvUI-style window (step list left, Previous / Next /
   Skip, close X = ask again next login). Steps: init, profile (Octo recommended + stock profiles,
   UI scale; picking one sets pfUI_init.profile before the reload so it does not ask again),
   layout (Tank/DPS vs Healer: `pfUI.firstrun.SetRaidLayout` moves `pfRaidCluster` to bottom centre,
   width from raidlayout columns), cvars, chat_right, chat_position, chat_channels, finalize.
   AddStep(name, func, title) keeps the old two-argument form. `/pfui install` =
   `pfUI.firstrun:Restart()`; `/pfui move`, `/pfui export` also work. Meter / combat text steps
   come with phases 5 and 6.
   modules/share.lua (/export, /import, /share - pfUI's own) fixed: import no longer runs the
   pasted text with loadstring (`parse` reads only `["k"] = "v",` / number / `{` / `}` lines),
   Import shows a per-section change preview, strings without positions/disabled keep the
   importer's own (pfUI used to reset them), Import accepts the encoded string directly. Two
   upstream bugs: enc() cut a real character when the text ended on a 92-char line break, dec()
   used a pattern find (errors on "(" or "["). `pfUI.share` exposes serialize/parse/preview/import.
4. Options window, ElvUI layout. modules/gui.lua. Window 940x600; title bar: accent "pfUI Octo" +
   version, search, Move Frames / Keybinds (hoverbind) / Install / Profiles (share).
   First version (one control per row, zebra) seen in game 19 Oct: the user called it "messy"
   and asked to copy ElvUI. Second version (not seen in game yet):
   - Tree: ONE column 170 wide (`RelayoutTree`); a category's pages are its `children`, listed
     indented under it only while it is open (+/- marker); they used to open a second column.
     Page areas fill the category area (no inner column). Clicking a page opens its category.
   - Pages: title "Category > Page"; every "header" is a titled group box; CreateConfig only
     collects cells (`Place`), `Finish(page)` (called after the page's populate func) lays each
     group out: warnings, then tick boxes / colour swatches / buttons in a 2-column grid, then
     dropdowns / text fields (label above), then lists; same kinds keep their order; a spacer
     CreateConfig(nil) starts a new block. Tick box labels are clickable. Cells record
     `frame.cell` {x,y,w,h} and `frame.cellkind`.
   - Tests check no cells overlap and all sit inside their page and group. PFUI_PREVIEW_DIR=<dir>
     makes tests\run.lua write options-preview.html (a drawing of every page from those numbers;
     serve it over http to view it in the browser pane, which will not screenshot file://).
   Every teal in gui.lua / api/ui-widgets.lua uses GetAccentColor (About logo left teal).
5. Meters, Details!/Recount depth (the user asked "they should tell you everything, all
   interrupts, all casts"): damage / healing / overhealing / absorbs, damage taken, per-spell and
   per-target breakdowns with hits, crits, misses, max/min/avg, interrupts (who kicked what), dispels
   and purges, crowd control and CC breaks, deaths with a log of the last hits and heals, every cast
   per player, buff/debuff uptime, activity time, segments (current / overall / per fight / boss),
   reports to chat. Threat from the server protocol (TWThreat's `TWT_UDTSv4`, unverified on this
   server) with pull-aggro line and tank view. Sources: nampower events (casts, GUIDs, interrupts)
   where present, combat-log strings as fallback. Credit ShaguDPS for the parser; TWThreat code is
   not copied (no licence).
   RELEASE 1 DONE 19 Oct (not seen in game): combat-log strings only (no nampower yet, so no
   in-game probes were needed). modules/meters.lua: SPECS = GlobalStrings template name + kind
   (dmg heal miss interrupt cast start dispel death) + capture roles; templates sorted by fixed
   text length (longest first - "Your %s hits %s..." before "%s hits %s..."), anchored ^$,
   trailers (absorbed/resisted/blocked/vulnerability/glancing/crushing) stripped first. Event name
   picks the kinds tried (KindsFor). Segments: pfUI.meters.current / history (C.meters.history) /
   overall; a fight starts on the first tracked action while the group is in combat, ends 1 s after
   the group leaves combat, named after the enemy that took most damage. Effective heal = min(amount,
   missing HP of the target's unit). Interrupt "with" = the kicker's last spell within 1.5 s.
   Dispels = "X's Y is removed." credited to the last dispel-spell cast on X within 2 s (English
   dispel names via T[]). Casts = cast/perform lines + "begins to cast" + direct hits without a start.
   Deaths keep the last 15 hits/heals (15 s) with HP %. modules/meters-threat.lua: server protocol,
   warn at C.meters.threatwarn % of the pull point (110 melee / 130 range). modules/meters-window.lua:
   2 windows docked in the right chat via pfUI.thirdparty.meters:RegisterMeter (C.thirdparty.pfmeter /
   pfthreat .dock); first load sets C.thirdparty.showmeter = "1" once (C.meters.shown). Options:
   Meters > General / Threat. Offers to DisableAddOn ShaguDPS + TWThreat once (C.meters.asked).
   tests/globalstrings.lua = the client's combat templates (patch-5) for the offline tests.
   Not yet: nampower events, CC / buff uptime, saved fights across reload, multiple-window snapping.
6. Combat text. DONE 19 Oct (not seen in game). OctoBG's SCT.lua / SCTEvents.lua copied as
   modules/sct-engine.lua / sct-events.lua (headers, frame names and the area movers changed, the
   rest as in OctoBG - fix bugs in both or note it), running on modules/sct-core.lua = a stand-in
   for OctoBG's core (`pfUI.sctB`: B:On / B:Fire / B:Every / B:Print, B.db.sct, U.GuidOf, U.Panel,
   SpyData.Font). modules/sct.lua (module "sct"): settings `pfUI_config.sct` in REAL Lua values
   (booleans, numbers), copied once from OctoBGDB.sct (`fromOctoBG`), defaults filled; fires
   OBG_LOADED at load, OBG_INIT at PLAYER_LOGIN, OBG_ZONE on zone change; B.test while /moveui is
   open (sample text per area); `/pfui sct test|on|off`; options "Combat Text" > General, Scroll
   Areas, Nameplates, Crits & Sounds, Messages: Combat, Messages: Alerts, Text & Filters, built
   with `pfUI.gui.Native(get, onchange)` (true/false <-> "1"/"0", numbers, virtual key "rgb") and
   the new "slider" widget (values = { min, max, step }). Areas are pfUI movers
   pfCombatTextIncoming / Outgoing / Healing / Notes / Extra; a drop's x / y come from
   C.position (anchor + offsets), then C.position is cleared (x / y are the truth).
   Media: img\sct (burst.tga, Spy's four wavs, sounds\custom for the user's own).
   Profile strings now carry booleans (share.lua serialize / parse); strings without "sct" keep
   the importer's combat text. Same day, user: "totally moved over out of OBG" - OctoBG's SCT
   files and menu are deleted (OctoBG 2.2.0, not git): OctoBG\modules\SCTLink.lua forwards its
   alerts to pfUI.sct.CT:Notify and keeps the threat label's plate lookup and sounds; its threat
   page is Setup > Threat label. OctoBG's 94 combat text tests moved here as tests\sct.lua
   (events / clock go only to pfSCTCore + pfCombatTextContainer: Fire / Tick in that file);
   tests\globalstrings.lua also has the reward templates (honor, rep, skill, loot, money, extra
   attacks). /sctdisplay is pfUI's now (when SCT itself is not loaded).
7. Map styles (SexyMap). DONE 19 Oct (not seen in game), modules/minimap-style.lua on pfUI's
   minimap, settings C.mapstyle, options Minimap > Map Style / Buttons & Extras. Shapes: square
   (pfUI's img\minimap), round (the game's textures\MinimapMask), and img\minimap\mask-*.tga +
   outline-*.tga made by tools\MakeMinimapMasks.ps1 (rounded, rounder, squircle, octagon, diamond,
   corner-tl/tr/bl/br; white inside, clear outside, 4x4 samples). Border: pfUI frame (square only)
   / shape outline (colour or accent) / none. Three art layers from the game's spell textures
   (names checked against every MPQ's (listfile): AuraRune256/_A-D, Holy/Ice/Fire/Nature/InnerFire
   runes, DemonRune6/7, rings, glows...), size %, colour, ADD/BLEND, above (frame above Minimap) or
   below (level 0 child of the map), spin via 8-value SetTexCoord. Buttons tracking / mail /
   battlefield / addon-button toggle / clock: show | hover (fade while the mouse is over the map)
   | hide (alpha 0 + no mouse). Clock (local/server, 24 h per C.global.twentyfour), ping name
   (MINIMAP_PING arg1), auto zoom-out, opacity in / out of combat, 10 presets
   (`pfUI.minimap.ApplyPreset`). `pfUI.gui.RefreshPage(page)` re-reads a built page's controls.
   Not verified in game: the spell textures' look as minimap art, SetMaskTexture with a 32-bit
   TGA mask, MINIMAP_PING args, art layer stacking under pfUI's backdrop.
8. The user will add more addons "like this" into pfUI Octo.
   22 Oct 2026, action bars (Bartender4 as the model; Bartender4 is All Rights Reserved - the
   user's Bartender4-4.18.3.1.zip was read for its option list only, nothing copied):
   modules/actionbar-octo.lua (`pfUI.barsOcto`) hooks pfUI.bars.UpdateConfig and adds per bar
   scale / alpha / fadeto / vis_combat / vis_pet / vis_target / vis_stealth (C.bars.barN), button
   skins + icon zoom (C.bars.skin / zoom) and 6 looks. api.lua EnableAutohide fades to
   frame.fadeTo and back to frame.octoAlpha. modules/actionbar-options.lua: section "Action Bars"
   (General, Bars with a tab per bar, Buttons and text, Paging, Gryphons), pfUI's Actionbar
   category hidden; pinned preview = real bars on a mini screen (click = its tab, Shift + wheel =
   button size) + a sample button. Not seen in game. tests stub GetNumShapeshiftForms (the
   actionbar module now starts in the mock).
   22 Oct, effects (EllesmereUI's feature list as the model; its licence reserves all rights and
   much of its art is other artists', so nothing copied). Same day the user asked for every
   button option on ONE page: "Buttons" (abbuttons) has cards Button / Hover and press (incl.
   press animation) / Cooldown (swipe + number + colours) / Proc glow / Highlights / Letters /
   Equipped items; the sample's parts open their card, the button itself opens what it is showing
   now; Test buttons replay one effect on the sample (M.Play) or on the real bars (AB.Test). In
   actionbar-octo.lua: hover / press looks (AB.STYLES, AB.Layer / AB.Paint; hover rides on pfUI's
   f.highlight, press on OnMouseDown/Up + keystate in OnClick, 3 s safety), proc glows (AB.GLOWS
   ants / pulse / shine / border + start burst; AB.REACTIVE icons while IsUsableAction, AB.PROCS
   buff icon -> spell icon; 5 Hz watcher), cooldown swipe (AB.CDSTYLES; hooks
   CooldownFrame_SetTimer via cd.octoButton; non-clock styles set cd.pfCooldownStyleAnimation = 0),
   empty slot fill (AB.SLOTS, on f.backdrop), equipped quality border (AB.Quality = scanning
   tooltip's name colour). Art from tools\MakePlateArt.ps1 -> img\bars. The preview's sample
   plays a 13 s loop of all of them; the note under it opens what it shows. Not seen in game;
   unverified: Model SetAlpha(0) hiding the clock, keystate on key presses, tooltip quality colour.
   25 Oct, looks rebuilt (NOT seen in game). User's screenshot: Neon was a thick grey-white box round every
   button, empty ones too - pfUI's glow texture 6 px wide in the accent colour (class colour: a priest's is
   white), on a frame parented to the button (pfUI hides only an empty slot's backdrop). Now AB.SKINS are
   parts (edge {size, off, "bevel"}, line2, outer {size, off, glow|glow2}, gloss, shade, frame =
   UI-Quickslot2) drawn by AB.Draw(f, key, own) on frames under f.backdrop (gloss / shade / frame are BORDER
   textures on f, shown / hidden by the backdrop's OnShow / OnHide). Each part's colour C.bars.skin_<part>
   ("" = the skin's own, "accent" allowed) + _class, sizes skin_edgesize / skin_outersize, bar backdrop
   colour bar_bg; AB.ClearColors on every look / border pick. 14 looks (AB.PRESETS, 5th field = the idea):
   ideas from Masque's Apathy (thin square lines) / Entropy (the same in metal colours) / Dream / Zoomed,
   ElvUI pixel borders and shadows, the game's frame (Bartender / Dominos default) - nothing copied. Slot
   style "game" = UI-Quickslot (crop .14-.86 guessed). Options: General = Looks as picture tiles (7 a row,
   picked one purple and in your colours), Look colours card (12 colours, unused ones dimmed), Behaviour;
   every card's small controls via Grid(p, cols, items) in even columns; tabs purple (pick-one). Preview:
   each bar's buttons are copies at real size scaled by the view (MiniButton) drawn with AB.Draw, empty
   slots only where the bar shows them, the bar's backdrop only where it has one, outline only on hover /
   the open tab. Tests: W.ColorMade(label, get) registers grid colours for the "every colour has a picker"
   check.
9. OctoBG's look for the whole options window (20 Oct, not seen in game). User (ElvUI screenshots +
   OctoBG's options): "copy Octo BGS style of UI and update PFUI into being my own addon", and
   "PLEASE GET SCROLLING COMBAT TEXT OPTION PANEL IT WAS IN OCTO BG" (the CreateConfig pages
   were not what they knew). Also: tree categories did not visibly fold/unfold for them.
   - modules/octo-widgets.lua (plain file, `pfUI.octoui.W`) = OctoBG's core\Widgets.lua: pages of
     folding cards, switches, sliders, dropdowns, Find index. Wider (body 700, card 668, half 326).
     Folded cards + Background in `pfUI_cache.octoui` (per account, not in profile strings).
     Fonts/textures copied from OctoBG into pfUI\fonts and img\octo (Roboto, Fira, Share, ...).
   - modules/octo-options.lua (module, right after gui) turns `pfUI.gui` itself into OctoBG's
     shell (so every pfUI.gui:Show / Hide / Reload keeps working): title row, quick bar (Move
     Frames, Keybinds, Install, Profiles, Background, Find a setting), topic list 196 wide (Octo
     sections first, then one folding section per pfUI category; one open at a time; wheel
     scrolls), page panel. pfUI's category areas are re-anchored onto the page panel, the old
     tree buttons reparented to a hidden frame (gui.lua still drives them; O:ShowLegacy shows
     areas directly, never via Click). Keys: "o:<page>" (Octo) / "l:<Category>[/<Page>]".
     `O:AddPage(group, key, label, build)`, `O:Open(key | category, page)`. Find searches W.index
     and gui.lua's searchDB (now `pfUI.gui.searchDB`). gui.lua calls `pfUI.gui.OnPageBuilt(page)`
     after Finish: O.SkinPage restyles pfUI's pages (cards, blue tick boxes, disc sliders with fill).
   - modules/sct-options.lua = OctoBG's SCTOptions.lua pages (ctgeneral, ctareas, ctplates,
     ctcrits, ctevents, ctfilters) almost verbatim; threat page stays in OctoBG. /sct opens them.
     The CreateConfig "Combat Text" category is gone from sct.lua.
   - Layout mode (unlock.lua): ElvUI boxes (`Paint`: see-through fill, blue edge + label; gold =
     Alt-click source), labels in words (`NiceLabel`). Clicks as ElvUI: left = nudge box, right =
     the frame's options (OpenConfigDialog -> O:Open; frame_configs gained RaidCluster, Meter%d,
     CombatText%a+ -> "ctareas"), middle = reset. Alt-click two boxes: `MatchSize` (unit frame /
     castbar width settings, height too between the same kind; meters width/height; else scale).
     `this.justDragged` (set on drop, cleared on mouse down) keeps the drop from counting as a click.
   - Raid frames: only pfRaidCluster is a mover, sized to the whole grid (raid.lua); individual
     pfRaidN movers are removed (old per-frame positions no longer apply). Healer layout centres
     the cluster with xpos 0. Not verified: a cluster saved with a TOP anchor shifts the grid down
     by its new height once.
   - Sizes in layout mode (25 Oct 2026, NOT seen in game; user: resizing "jump[s] in size ... not
     smooth", wants "match size buttons", raid "messes up" when made bigger, raid options hard to
     find, Unit Frames page "a bit of a mess"). unlock.lua `SZ` (= pfUI.unlock.size): a wheel notch
     is 2% (Shift 10%, Ctrl 0.5%; was 0.1 with round(..., 1)); `KeepPlaces(frames, fn)` keeps each
     frame on the screen point it is saved at (from C.position offsets via SZ.Point / SZ.Offsets,
     never from edges; f.unlockFix keeps the exact point between notches so pfUI's whole-number
     xpos does not creep). Frames on their default place are left there. Size readout = a gold
     tag under the box (d.sizebox, scale 1 / UIScale) on hover and while sizing, and in the nudge
     box, which gained - / + and "Match size..." (pfUnlockMatchMenu: same-kind boxes, purple;
     action bars only list bars, plus gold "Every other bar like this one"; closes on an outside
     click via a full-screen catcher). MatchSize: two bars = pfUI.barsOcto.CopySize (icon_size,
     spacing, scale; also C.position scale) + MatchAll; raid = width per frame from the other box
     (SZ.RaidFrameWidth). Raid wheel (ResizeRaid): C.unitframes.raid width +1 px (Shift 5), height
     keeps the shape, raid:UpdateConfig re-grids; an old cluster scale is folded into the sizes and
     reset to 1 (non-integer scale left uneven gaps - the likely "messed up" raid). raid.lua:
     o_growy UP|DOWN, o_growx RIGHT|LEFT (nil = pfUI's up / right). frame_configs 3rd field = the
     card OpenConfigDialog opens (RaidCluster -> "Raid layout"). Bars page: "Match all bars to this
     one". Unit Frames > Frames (item 11): UF.SECTIONS = 7 section tabs under the preview (Size and
     bars, Text, Buffs, Icons, Look, Raid layout, All frames; purple, game icons) show only that
     section's cards (UF.Filter re-chains shown cards, p.last = last shown; UF.SetSection opens
     them; pfUI.plates.OpenSection is wrapped to switch section first); preview box 170 -> 136,
     Test buttons moved to a "Try it on the preview" card (Look); every card has a picture
     (UF.CARDICON); "All frames: portraits" merged into basics; Raid layout card: live summary,
     columns x rows, fill, growth, frame width / height / power height, gap, labels, Move button;
     the Raid frame tab opens on it. Preview raid grid follows columns and growth.
     Tests: tests\layout-size.lua.
   - Locks (25 Oct 2026, NOT seen in game; user: druid mana bar dragged off the Player frame "wont
     lock back", wants to lock boxes to others and group them, in the Match menu). api.lua:
     C.position[name].attach / relpoint = saved on another movable's point (SaveMovable sets it when
     GetPoint's relative frame is a movable other than the parent; LoadMovable anchors to it, retried
     5 times via QueueFunction if that frame is made later). unlock.lua: LockedTo / HomeOf (posdata's
     relative frame = where its default place hangs, pfDruidMana -> pfPlayer) / Holder / HeldBy;
     LockTo (BOTTOMLEFT on BOTTOMLEFT, stays where it is), Unlock, LockBack (= middle-click reset).
     Nudge-box button "Match / Lock...": first page Match the size of > / Every other bar (bars) /
     Lock to another box > / Lock other boxes to this one > / Lock back on <home> (green, when moved
     off it) / Unlock from X (red); lists nearest first, no loops, Back row. Dropping a locked frame
     keeps it locked at the new offset; boxes that move with the dragged one are not snap lines;
     arrows / X / Y keep the relative frame (they used to re-anchor to the parent); KeepPlaces skips
     locked frames. The size tag says "on <frame>".
   - Zooming previews and copying a frame (25 Oct 2026, NOT seen in game; user: "all preview windows
     able to be zoomed in and out on and dragged ... if you scroll outside of anything you can edit
     it will zoom", and copy ALL settings Player <-> Target). octo-options.lua W.ZoomBox(p, h) = W.Box
     + ScrollFrame (FULLSCREEN, clips) + canvas + stage (returned, box-sized; stage.view = { z, x, y,
     Zoom, Fit, pan, fit }). Wheel zooms 1-5x towards the mouse, drag empty space pans (a Button
     behind the stage), double-click / corner "Fit" resets; parts pushed outside the box get
     EnableMouse(false) (octoNoMouse) since the clip does not stop the mouse. Stage and canvas have
     OnMouseWheel, so every PassWheel(part) reaches the zoom. Used by the previews of action bars
     (+ gryphons), bags, buffs, cast bars, chat, gear bar, meters (+ threat), minimap, nameplates,
     combat text, swing (`(W.ZoomBox or W.Box)`). Unit frame preview: plain wheel zooms (was Alt).
     Copy: unitframes-options UF.COPYPARTS (all / size / text / auras / icons / look by key
     patterns, UF.PartOf; never visible, click casting, raid grid), UF.Copy(from, to, part) keeps
     the old values for UF.Undo; gold "Copy from..." at the end of the section tabs (section "Size and
     bars" is now "Size") = W.Menu of frames, then of parts, and Undo. Cast bars page: CB.Copy /
     CB.Undo / CB.CopyMenu (all but hide_*).
   - Size tag = editor (25 Oct 2026, NOT seen in game; user: "you should be [able to] edit here for
     quick resizing ... clear small and easy"). unlock.lua SizeEditor(d): width x height and % as
     small gold EditBoxes (Enter applies, Esc puts back, wheel over one = +-1, Shift 10), - / + =
     one notch (Resize); a grey line under them (button size, raid grid, "on <frame>"). Stays up
     while the mouse is on it or a number is being typed. Field names wbox / hbox / pbox (the test
     mock keeps sizes in .w / .h). SetBoxSize(f, w, h, scale): unit frames / cast bars set their
     width / height settings (portrait part kept), meters C.meters.winN, raid per-frame sizes from
     the whole raid (grid kept), anything else scaled to the width / height; MatchSize's meter
     branch now writes C.meters.winN too (it wrote the old pre-phase-1 keys).
   - Tests: tests\mock.lua keeps its own bookkeeping in `_parent` / `_kids` (pfUI uses .parent and
     .children on frames) and has a real SetParent.
   - Seen in game 20 Oct ("looking better"). Then: right-click on a box only closed layout mode
     and showed the window (frame_configs pointed at a "Group Frames" category upstream pfUI no
     longer has; gui OnShow also ended layout mode). Now `O:FindLegacy(cat, page)` matches names
     loosely (case, colour codes, punctuation; a page found in any category; a category's first
     page) and `pfUI.gui.keepLayout` keeps the boxes up while the page opens. User also: "use
     actual picture and logos of spells", "get rid of so much text", "sliders ... and numbers
     for accuracy": section icons (`O.ICONS`, every name checked in the MPQ listfile, scratchpad
     icons.txt), card / heading explanations moved into tooltips (W.Card text, W.Heading text ->
     "How it works"), `W.NumberBox` on every Octo slider (typed "40%" -> 0.4 for 0-1 values) and
     on pfUI's sliders, `O.NumberSlider` adds a slider beside every pfUI number field
     (`frame.numtype`, range guessed from the key name / value, typing past the end widens it).
   - Key Map (modules/keymap.lua, `pfUI.keymap`, /keymap /km; quick bar Keybinds = menu: original
     hover binding or Key Map). User's model: a retail "KeyMap" addon screenshot. A keyboard (UK /
     US / QWERTZ / AZERTY rows, F-keys, mouse 3-5 and wheel), layers base / SHIFT- / CTRL- / ALT-
     (click a modifier or layer button to lock, hold one to peek). Keys show the action button's
     icon (binding ACTIONBUTTONn / MULTIACTIONBARmBUTTONn -> slot as actionbar.lua: bar 1 = 0,
     MULTI1 = 60, MULTI2 = 48, MULTI3 = 24, MULTI4 = 36), or "SPELL x" / "MACRO x" bindings' icons,
     or the binding's name. Drop: action key -> PlaceAction(slot); else ClassicAPI GetCursorInfo +
     SetBindingSpell / Item / Macro (found as "Usage:" strings in ClassicAPI.dll - returns assumed
     retail-like, NOT verified); else a free action slot + SetBinding. Left-click pick up / move /
     swap, right-click unbind, Unbound abilities = bar slots with an action and no key. Layout and
     panel choice in pfUI_cache.octoui.keymap. Not verified in game at all.
   - Seen in game 20 Oct: Key Map works (icons on keys, Alt layer, unbound list). Slider fill
     did not follow the knob on stretched sliders (width from GetWidth); now `W.FillToThumb`
     anchors the fill's right edge to the thumb texture (all Octo, pfUI-page and number sliders).
   - Key Bindings (modules/keybinds.lua, `pfUI.keybinds`, /keybinds /kb; third entry of the
     Keybinds menu, "All bindings" on the Key Map). User asked for Blizzard's key binding list
     in our look, folding categories, a right-hand panel explaining things, pictures everywhere.
     GetNumBindings / GetBinding (HEADER_x rows start categories, name BINDING_HEADER_x; BLANK
     joins the previous one; headers from patch-4 Bindings.xml: MOVEMENT CHAT ACTIONBAR
     MULTIACTIONBAR TARGETING INTERFACE MISC CAMERA RAID_TARGET ITUNES_REMOTE), category icons +
     one-line explanations, action button rows show their spell (pfUI.keymap.Describe), raid mark
     rows the mark (UI-RaidTargetingIcons quarters). Key boxes: click then press (modifiers,
     BUTTON3-5, wheel); right-click clears; saved at once. Character specific = SaveBindings(2) /
     LoadBindings(1); Reset = LoadBindings(0). Fold state in pfUI_cache.octoui.kbFold.
     Seen in game 20 Oct: BLANK2 / BLANK3 headers showed as categories (now any HEADER_BLANK*
     joins the one before); categories now start folded (kbFold[id] == false = open).
   - Key Map side panel (user: "move the All bindings next to Unbound abilities ... make them
     both drag drops"): two tabs with icons (Unbound INV_Misc_Key_01 / All bindings
     INV_Misc_Book_09), the All tab = pfUI.keybinds.Read() categories folded in a scroll list
     (open state keymap.open). Our own drag (not the game cursor): a picture follows the mouse,
     on release `KM.KeyUnderMouse` (MouseIsOver over the key cells) -> `KM.Give` = SetBinding.
     Click a list item then a key works too (KM.ability / KM.command). The toolbar's All
     bindings button went; "Unbound" is now "Lists" (show / hide the panel). Not verified in game.
   - Not verified in game: the whole window, Roboto in it, disc slider thumbs on pfUI's pages,
     menus of pfUI dropdowns (parented to pfUI.gui) over the new panels, OnSizeChanged on sliders.
10. Plater-style nameplates (user 20 Oct: "our own version of this name plate addon ... with all
   features and art work"). Spec and phases: docs\plates-spec.md. Plater is All Rights Reserved:
   no code or texture of it is copied; the user's Plater v661 zip was read for setting names only.
   PHASE 1 DONE 21 Oct (not seen in game): modules/plates.lua wraps pfUI.nameplates (OnConfigChange
   / OnDataChanged / OnUpdate / UpdateConfig; nameplates.lua untouched), parts in `plate.octo`.
   Settings C.plates. Art: tools\MakePlateArt.ps1 -> img\plates (bars, arrow, chevron, corner,
   underglow, spark, star, skull, tick). modules/plates-options.lua = Octo section "Nameplates"
   (7 pages, all of pfUI's nameplate settings too); `O.replaced[name]` hides pfUI's own category
   from the topic list and Find. Plater look applied once at first load. Next: phase 2 auras.
   Seen in game 21 Oct, then: looks switched plates off (pfUI's UpdateConfig re-applies
   showhostile; the V key does not change it) - P.Refresh now skips SetGameVariables, only the
   Show tick boxes call it (P.ApplyShow). 8 looks (Plater, Slim, ElvUI, Big and bold, Neon,
   Classic, PvP, pfUI) incl. border skins (C.plates.skin: pfui shadow thick accent neon gold),
   the matching one lit (P.CurrentLook). Preview card (OctoBG's "Icons on nameplates" box) on
   most pages: P.AttachPreview runs pfUI's real OnCreate on 4 fake game plates (`game.preview`
   overrides state / target / combat / mark; own OnUpdate, levels raised above the box);
   "Test on real nameplates" = P.Test(60): pretend threat states + casts on every plate.
   SuperWoW check = P.SuperWoW() (SUPERWOW_VERSION): pfUI's superwow_active is only set at the
   first cast event. Mock: frame level kept in `_level` (pfUI plates have a .level text).
   Seen in game 21 Oct: preview and looks work. PHASE 2 auras DONE 21 Oct (not seen in game):
   modules/plates-auras.lua, see docs\plates-spec.md section 4; options page "Auras" (was
   Debuffs). Mock gained UnitBuff / UnitDebuff (Mock.units[guid].buffs / .debuffs) and
   Get/SetStatusBarColor; run.lua stubs GetDifficultyColor. Note: the map style test leaves a
   global UnitName that only knows party1 - later tests must answer GUIDs themselves.
   Seen in game 21 Oct: auras work. PHASE 3 DONE 21 Oct (not seen in game): modules/plates-lists.lua
   (NPC / cast colours and names, quest marks from pfQuest or the quest log, class / pet icons,
   auto toggles, tank "taking"), pages "Colours and names" and "Quests, icons and auto" (9 pages
   now). Spec section 5. tests\globalstrings.lua gained QUEST_MONSTERS_KILLED. Next: phase 4.
   22 Oct: combat text preview, modules/sct-preview.lua (`CT.Mini(box, onPick)`): a scaled copy of
   the screen, each area box at its x / y, a mock enemy plate, sample texts moved by CT.MOVE with the
   area's anim / dir / size / crit style / time / speed. Area boxes: click = its tab on Scroll areas
   (sct-options `AREA.cur`), drag = moves the real area (CT:PlaceArea), Shift + wheel = text size,
   right-click = default place. On Basics, Scroll areas, Nameplates, Crits.
   22 Oct: combat text pages regrouped: General (looks: CT.LOOKS / ApplyLook / CurrentLook, lit
   button; preview; look of all text with new db.scale / fade / maxLive in sct-engine; where your
   damage goes; game numbers), Scroll areas, Nameplates, Crits, Messages and sounds (grid, then
   warnings and sounds), Text and filters.
   tests\mock.lua: SetVertexColor / SetTextColor take numeric strings (as the client does).
11. Unit frames section (22 Oct 2026, not seen in game). User: "this menu needs updating also and
   making smaller into managable order ... a nice clean preview box ... tabs that you select which
   unit frame ... all parts must be clickable ... taking you to their specific menus".
   modules/unitframes-options.lua (`pfUI.ufOcto`): 3 pages instead of pfUI's 14 - General (shared:
   text, portraits, colours, class extras, party / raid), Frames (12 tabs in the pinned preview,
   UF.cur; cards Frame / Health bar / Health text / Power bar / Power text / Portrait / Buffs /
   Debuffs / Icons / Glow and indicators / Buff and dispel markers / Colours / Raid layout),
   Click casting. pfUI's Unit Frames category is hidden (O.replaced); custom_indicator list is not
   on the new pages. Preview = pfUI's REAL frames: pfUI.uf:CreateUnitFrame("OctoPrev"..key, i,
   C.unitframes[key]) (an unknown unit, so no events), reparented into the box, label set to
   "player" (or target / pet when they exist), UF.Tame: no click / tooltip / OnUpdate, every
   part restrata'd FULLSCREEN (pfUI puts frames on MEDIUM, glow / portrait on BACKGROUND).
   Refreshed every 0.5 s (RefreshUnit in pcall) with sample buffs / debuffs / skull / icons /
   glow so every part can be clicked; text spots are as wide as the words; the stage zooms and
   centres to fit the box. Party = 4 frames, raid = 10 (5 x 2). Hot spots: click = UF.GO card
   (via pfUI.plates.OpenSection), Shift + wheel = UF.SIZE. Layout mode right-click now gives
   unlock's frame_configs Octo keys ("ufframes", tab); `O.tabs[key](page)` in O:Open picks the
   tab. Mock: ManaBarColor / UnitReactionColor (run.lua), Get/SetFrameStrata with inheritance.
   Not verified in game: the preview frames' look, RefreshUnit on a frame whose label was
   changed by hand, libpredict walking pfUI.uf.frames (the previews are in it).
   Same day, TPerl's features (user's "TPerl 1.2.45 Retail v4.zip"; TPerl is GPL-3, pfUI MIT:
   only its option list was read, no code or art used): modules/unitframes-octo.lua
   (`pfUI.ufExtras`) wraps pfUI.uf.UpdateConfig (and every existing frame's copy) and
   pfUI.uf.RefreshUnit. Per frame C.unitframes[unit].o_*: border skin (UO.SKINS), shade behind
   the bars (gradient), fading bar (ghost texture behind the fill), combat flash (UNIT_COMBAT),
   target highlight, debuff highlight (DebuffTypeColor, UO.CURES), class icon / class picture
   portrait (img:classicons + CLASS_ICON_TCOORDS), elite / rare / boss crest or word, AFK /
   offline / dead / ghost / feigning marks; player buffs flash < 30 s; pet happiness only when
   unhappy / flashing; C.unitframes.o_targetsound. 12 more bar textures appended to
   pfUI.gui.dropdowns.uf_bartexture (every texture menu). Art: MakePlateArt.ps1 -> img\bars
   (bar-smooth/bevel/steel/cloud/diagonal/pill/minimal, uf-elite, uf-rare, uf-afk, uf-offline).
   Options: Frames cards "Border and background", "Class and status" + additions; preview
   Test buttons (hit / heal flash, debuff colour, dead, offline). Not on 1.12 or skipped: role
   icons, ready check, summons, absorbs, own-caster auras, stealable glow, talents, sorting.
   Unverified: UnitIsAFK / UnitIsFeignDeath on this client (guarded), UNIT_COMBAT args.
   Cast bars page (22 Oct): modules/castbar-options.lua (`pfUI.castbarOcto`), key "ufcastbar" under
   Unit Frames, replaces pfUI's Castbar page. Tabs Player / Target / Focus (CB.cur); pinned
   preview = a sample cast bar built like castbar.lua's, looping 4 spells (cast fills, channel
   empties, fades out), name / rank / timer / icon / lag per settings; spots: bar (size, Shift +
   wheel height), fill (colours + texture), name, timer, icon, lag. CB.Apply sets show* flags,
   size, texture and text points on pfUI's real cast bars live; on/off, fonts, hide_blizz need a
   reload (settingChanged). The Unit Frames preview shows a cast bar under player / target / focus
   that opens this page on its tab; layout mode's cast bar boxes do too (O.tabs.ufcastbar).
   Then (user: general options under the preview, test the font, textures / shades showed
   nothing): the General page is gone - its cards are on Frames as "All frames: ..." (text first,
   right under the preview; basics, portraits, colours, class extras, party and raid at the end).
   Font / size / outline apply live (UF.FontNow sets pfUI.font_unit, then every frame's
   UpdateConfig). The preview sets its bars to part health (85% / 45% every 3 s) and 60% power, so
   texture, the empty part's colour, the shade and the fading bar show; the fading bar reads the
   bar's own value (bar.val / max) instead of UnitHealth.
   Mouse in the unit frame preview (user: frames too small, "zoom and drag ... an alt scroll",
   "nothing is movable"): Alt + wheel zooms (M.Zoom, .35 - 4x), dragging empty space (M.pan, a
   button under the spots) or a part without a place of its own moves the view, double-click /
   "Fit view" in the corner fits again (M.FitView; also on tab change). While the view is set by
   hand (M.manual) auto-fit stops and a frame whose parts leave the box hides (alpha 0, spots
   hidden). Draggable parts: UF.DRAG (raid mark, PvP flag, power bar, the six texts: x / y offset
   keys with pfUI's pixel factors - left / right texts move 2 px per unit, right one inwards; power
   y in perfect pixels); dragging updates the preview (M.Reconfigure, .04 s) and the real frame on
   release; right-click puts back. Cast bars page: drag name / timer (CB.DRAG), right-click back.
   A two-line help strip under each preview lists every control.
   Text sizes (8 Nov 2026, NOT seen in game; Bread on Discord: health text size also changed the power text):
   pfUI.uf.TextSize(config, pos, base) = txt<pos>size, else txthpsize / txtpowersize, else the frame's font size
   ("0" / "" = not set, defaults "0"). Frames > Text:
   Ghost parts (19 Nov 2026, NOT seen in game; user could not find the Elite Overlay dragons: "stuff in the preview but
   blanked out so we can choose there"): the preview's Samples shows switched-off parts at UF.GHOST alpha with
   region.octoGhost (raid mark, leader, loot, PvP; the elite badge via f.octoGhostElite in UO.Update), the spot's tooltip
   says "Switched off". o_elite "dragon" = Shagu's pfUI-eliteoverlay art (img\eliteoverlay, UO.Dragon).
   ElvUI / EllesmereUI pilot (19 Nov 2026, NOT seen in game; user: options "quite messy ... look at how ellesmere and elv
   do their option lists"): UF.SECTIONS = the frame's parts in frame order (Frame, Health, Power, Text, Portrait, Buffs &
   debuffs, Icons & art, Raid layout) + ONE shared tab (shared = true, "All frames", gold, right end) holding every
   "All frames: ..." card, Enemy buffs and Blizzard's own frames. Cards show in the section's listed order (UF.Filter).
   Plain word tabs (UF.SectionTabs); "Change together" chips (UF.TogetherRow, UF.linked, session only): UF.Apply() with no
   key -> UF.Mirror() copies keys changed since UF.snap (UF.PartOf keys only) to the ticked frames. Elite art card =
   tiles (UF.EliteTiles; per frame o_crest / o_dragon / o_dragonsize; UO.DRAGONS incl. the game's dragons). If the user
   likes it, the same pattern goes to the other sections. "Text colours and font" has Health / Power text size, the Texts
   card a Size per text; Shift + wheel on a text in the preview (UF.SIZE[pos], 4th field = its size now).
12. Meters, Details!-style (22 Oct 2026; user's Details zip is All Rights Reserved - option and
   display names read only, no code or art). Rule from the user: use SuperWoW / ClassicAPI wherever
   they help, in every module. Phases: 1 windows + looks + options preview (DONE, not seen in
   game), 2 the extra data (friendly fire, enemy damage, damage taken by spell, healing taken,
   frags, resources, resurrects, cooldowns, buff / debuff uptime, time measure, trash / boss
   segments; SuperWoW casts / GUIDs where better), 3 Details-style breakdown window + compare.
   Phase 1: per-window settings C.meters.win1..win6 (old shared keys copied once, C.meters.migrated),
   C.meters.windows = count (1-6), M.AddWindow / M.RemoveWindow (later windows move up, positions
   too), only windows 1 / 2 dock (KeyOf). meters-window.lua: M.S(win), M.LOOKS / ApplyLook /
   CurrentLook (octo, minimal, elvui, glass, classic, neon), ApplyStyle (background, border incl.
   glow, title bar height / colours / size, fight text, buttons), Refresh draws bars from the
   window's settings (height, spacing, texture, class / one colour, opacity, background, grow up,
   class icons, rank, font / size / outline / shadow, name colour, value order M.ORDERS via
   M.RightText), M.CombatLook (opacity in / out of combat, hide in / out of combat).
   CreateWindow(id, pv) makes the options' preview window (FULLSCREEN, sample fight M.SampleRows,
   clicks -> M.PreviewClick, grip sets the size). modules/meters-options.lua (`pfUI.metersOcto`):
   pages mtwindows (tabs Window 1-6, + New window, preview, looks, cards Shows / Window / Title bar /
   Bars / Texts / Remove), mtdata, mtthreat; pfUI's Meters category hidden. O:Open(name) of a
   replaced category opens its section's first Octo page.
   Phase 2 (23 Oct, NOT seen in game). meters.lua reads more log lines: POWERGAIN* ("power":
   credited to who gains it, by spell (caster)), AURAADDED* / AURAAPPLICATIONADDED* /
   AURAREMOVED* ("aura"); CHAT_MSG_SPELL_AURA_GONE_PARTY + PERIODIC_CREATURE_BUFFS added. Actor
   fields: ff / ffspells / fftargets (a hit between two of your group is friendly fire, NOT damage
   done - kinds PLAYER / PET both sides), htaken / hsources, frags / fraglist (killer named by the
   log, else the last of your group to hit it within 10 s), power[pow] / psources[pow][from],
   ress / resslist (RESS spells), cds / cdlist (COOLDOWNS, from casts or the cooldown's buff on the
   one who has it, once per 3 s), buffs / debuffs / buffsum / debuffsum (uptime seconds: buffs on
   your group for the one who has them; debuffs on enemies for the last of your group seen using
   that spell within 30 s - 1.12's log does not name the caster). Segment fields: foes (taken / done
   / from / to / tspells / dspells), byspell (what hit your group), boss (M.IsBoss: worldboss or
   skull level on a unit we can see), trash. M.EndFight closes open auras for that fight, names it
   after the boss, and with C.meters.mergetrash merges trash fights in a row (M.Merge: numbers
   summed, max / min kept, lists joined; "Trash (n)"). M.onStart -> windows showing an older fight
   go back to current (C.meters.autocurrent). C.meters.timemeasure active | effective (window's
   ActiveTime). SuperWoW UNIT_CASTEVENT (CAST / CHANNEL) -> M.CastEvent: casts with targets, names
   via UnitName(GUID), SpellInfo(id); a cast seen by the log and the event within 1 s counts once.
   meters-window.lua MODES now have group (Damage / Healing / Resources / Misc, the title menu shows
   them as heads), value | rows(seg) (enemytaken, enemydone, byspell), list / plain (tooltip),
   text (uptime as m:ss); new: ff, enemytaken, enemydone, byspell, frags, htaken, mana, rage,
   energy, ress, cooldowns, buffs, debuffs. Breakdowns for each. Boss fights red with a skull in
   the fight menu. Data page: Fights card (merge trash, switch to new fight, per second over).
   tests\globalstrings.lua gained the power / aura templates and MANA / RAGE / ENERGY.
   Unverified in game: UNIT_CASTEVENT arg order, SpellInfo, aura fade lines for other players
   (range), boss check, the "gains X from Y" templates' source roles.
   Phase 3 (23 Oct, NOT seen in game): modules/meters-breakdown.lua (`pfUI.meters.breakdown`, frame
   pfMeterBreakdown, 720 x 470, DIALOG) replaces M.ShowDetails for player rows (enemy / spell rows
   keep the old pfMeterDetails). Header: class icon, name in class colour, display - fight, < >
   (B.Step: next / previous player of the window's rows), Report (B.ReportLines: the open tab, top
   10, to say / party / raid / guild / officer / whisper target). Tabs: Summary (all stats + top
   spells), Spells (bars; click = detail: hits, normal / critical count and average, biggest crit,
   min / max, ticks, misses by kind, glancing / crushing, overhealing, targets), Targets, Compare
   (another player - same class first - each spell side by side with the gap %; "Pick player..."),
   Deaths (each death; its last hits / heals with health %). Wheel scrolls the list. meters.lua
   spells gained ctotal / cmax / cmin (crits), ttotal (ticks) and targets per spell; M.Merge keeps
   cmax / cmin as max / min. meters-window exports M.SegmentName, M.Clock.
   Phase 4 (23 Oct, NOT seen in game), Details' window extras: status bar per window (S.status,
   statusleft / statusmid / statusright from M.SLOTS: time, mine (your value + rank), segment,
   clock, fps, ping; 1 s ticker; bars leave it room), M.TestBars(30) (every window shows
   M.SampleRows until M.testUntil; button under Looks), right-click the title = recent displays
   (C.meters.recent, M.Recent / M.SetMode), M.Snap on drop (C.meters.snap: flush side by side with
   tops lined up, or stacked with left edges lined up), C.meters.numformat short | comma | full
   (Num), erasetrash (trash fights dropped from the list, overall keeps them), reportlines,
   tooltip / tooltiplines. Options: Windows > Status bar card (preview's status bar clicks to it),
   Data > Numbers, reports and tooltips card.
   23 Oct, more (NOT seen in game): breakdown "Chart" tab (M.Sample once a second into
   seg.timeline, M.Curve = per second smoothed over 5 s; columns in class colour, the group in
   grey behind; merged trash keeps the first fight's timeline), five custom displays
   (C.meters.custom1..5 name / kind / spell; MODES custom1..5 in group "Custom", shown once a
   spell is set; M.CustomValue; Data > Custom displays card), share a window's look
   (M.ExportLook / M.ImportLook "OCTOMETER1:key=value|...", known keys only, not mode / segment /
   lock; Windows > Share this look card). Nameplates phase 4: see docs/plates-spec.md section 6.
   Unit frame preview: UF.PLACES (buffs / debuffs corner, portrait left / right / bar, class icon,
   elite badge) dragged by where the mouse is over the frame (UF.Over), right-click = UF.Default.
   Threat moved from OctoBG (23 Oct; user: "bring the threat section over here and add to it ...
   remove anything to do with threat tracking from OBG"): meters-threat.lua now also has OctoBG's
   label (TH.NewLabel / Paint / Draw on your target's pfUI Octo plate via pfUI.plates.Fx.Plates -
   istarget, else the movable pfThreatBox), cap (TH.Judge: C.meters.threatwarn % of the pull point or
   of the 1st / 2nd / 3rd other player, threatref; yellow from tnear %), popups (pfThreatAlert +
   C.meters.threatsoundkey from combat text's sound list, once per crossing and on aggro), the next
   player's name with aggro, own colours (tcolsafe / near / over / aggro), /pfthreat [70 [pull|1|2|3]].
   TH.ImportOctoBG copies OctoBGDB.threat once (timported). Page mtthreat: preview (mock plate + the
   label cycling safe / near / past / aggro, clicks to Label), status, sample / test popup / open a
   threat window, cards Threat meter, Your cap, Label, Colours, Popups.
   Meter test mode (23 Oct, NOT seen in game; user: "a full test mode ... click on test bars ... the
   extra frames ... every bit of info ... linked with easy click through menus"): modules/meters-test.lua
   records a made-up 2 min Onyxia fight through M.Record on a fake clock (_G.GetTime swapped inside a
   pcall, real overall / history / current / recent / onStart put aside and restored, roster in M.who
   with checked = 1e12), every aura it opens is closed again (the aura tracker `open` is shared).
   M.TestMode(on) / /pfmetertest; while on, M.Segment returns M.testSeg for every key; a real fight
   (M.onStart) turns it off. meters.lua Record: r.over = overheal when the target is not a unit.
   meters-breakdown.lua rewritten: 900 x 500 in the window's look (B.Look: texture, font, bg, border),
   player tabs Summary / Spells / Targets / Taken / Casts / Auras / Utility / Deaths / Chart / Compare
   with a damage / healing / friendly fire switch (B.kind), enemy view (B.foe: Summary, Hit by, Spells
   on it, It hit, Its spells) and spell view (B.bspell) for enemy / spell rows; every name is a link
   (B.Link -> B.Open, Back stack), Summary lines jump to their tab, header name = menu of everyone,
   Enemies = menu of every enemy. Windows page: "Test mode" card (switch, status, Open a breakdown).
   25 Oct 2026 (NOT seen in game; user: breakdown "looks bad ... a lot more professional and easier to select what
   category", icons, linked bars, hover descriptions; the Windows page "a mess ... more custom stuff ... font colour
   changes icons"): meters-breakdown.lua chrome rebuilt, data functions untouched (BD.TABS / KINDS / GROUPS /
   listShown / linesShown keep their shape). 940 x 560: header (picture, name menu, Back / Enemies / < > / Report / X
   with tooltips), a rail on the left (VIEW: the tabs, each with a game icon and a sentence, B.TABINFO; SHOWING:
   the five display groups, B.GROUPINFO, lit one shows the display's name), five figure tiles over the list for a
   player (Damage, Healing, Taken, Active, Deaths: click = that view), the Damage / Healing / Friendly fire strip,
   rows with a picture (class for players, skull for enemies, spell icon via B.SpellIcon = the player's spell book
   by name + a few fixed ones, question mark when unknown), left accent mark on the selected row, row tooltips
   (name, figures, "Click: ..."), panel lines with zebra, accent rules under headings, ">" on links, tooltips
   (`tip` on a line) - Summary lines now explain themselves. LayoutBody(tiles, kinds) sets where the list starts
   and B.maxrows / maxlines / chartW / chartH. Meter windows: new per-window settings (api/config.lua) namecustom,
   valuecolor / valuecustom, subcolor (the grey of the small numbers), rankcolor, valuesize, iconside, iconsize,
   barborder / barbordercolor, selfmark (0 | border | tint) / selfcolor, hovercolor, titlefont (Bar() has hov / rim,
   Refresh applies them; M.Hex). Bar tooltip starts with the display and value. Options > Meters > Windows
   re-ordered into cards with game icons (W.Card o.icon): Start with a look, What it shows, The window, Title bar,
   Bars, Pictures, Words, Colours of the words, Status bar, Share this look, Where they are, Try it without a fight,
   Remove; every setting has a description; MO.GO renamed (Words, The window, What it shows); preview box 250 high.
   25 Oct 2026, test row on the preview (Test fight, Open breakdown, Tour the views, Threat label, Status bar; the
   breakdown is FULLSCREEN_DIALOG so it sits over the options window; its Tour button steps through every view).
   25 Oct 2026, ClassicAPI's combat log (NOT seen in game; user: use the updated ClassicAPI wherever it helps):
   modules/meters-clog.lua listens to COMBAT_LOG_EVENT_UNFILTERED, reads CombatLogGetCurrentEventInfo() (1.12
   handlers only get arg1-arg9) and feeds M.Record the same records the text parser makes (M.ClogHandle, tested
   with synthetic events in tests\run.lua). The first event sets M.clog and the CHAT_MSG parsing and SuperWoW
   UNIT_CASTEVENT casts stop (meters.lua OnEvent); C.meters.clog = "0" or no ClassicAPI = the text lines as before.
   Filter: affiliation bits (mine / party / raid) or pet / guardian type on either side, else only "everyone nearby"
   (trackall); an enemy's UNIT_DIED only if the group hit it. Gains over the text lines: exact crit / glancing /
   crushing flags, interrupted spell AND the interrupting spell (r.with), SPELL_DISPEL names the dispeller and the
   aura, SPELL_AURA_APPLIED names who cast a debuff (M.AuraUp by) so debuff uptime is real, PARTY_KILL names the
   killer (frags), casts from SPELL_CAST_START / SUCCESS (hits carry r.nocast so they do not count a cast again),
   spell ids (M.spellIds: name -> id) so the breakdown's rows show C.Spell.GetSpellTexture pictures for any spell.
   Not in the events: overheal (always 0 - effective healing still from UnitHealth), SPELL_RESURRECT target.
   Report > Copy to the clipboard (window + breakdown) and Copy this look use libclient.Copy. Data page: card
   "Combat log source" (switch + status line). Unverified: that the events fire for party / raid members and
   their pets, that pets carry the pet / group flags, PARTY_KILL arriving before UNIT_DIED.
13. pfUI Octo or Blizzard, per section, live (23 Oct 2026, NOT seen in game; user: "EVERY PAGE / ADDON
   Should be easily toggled on or off at the top ... turning off will put it back to your blizzard
   setup ... no reloads"). modules/octo-blizzard.lua (`pfUI.blizz`) is FIRST in init\modules.xml: it
   snapshots Blizzard's frames (parent, points, size, scale, alpha, shown, OnShow / OnEvent /
   OnMouseWheel), MinimapBorder / mail icon textures, SHOW_MULTI_ACTIONBAR_1-4, and the bag / loot
   functions pfUI replaces (pfUI's versions noted at the first PLAYER_ENTERING_WORLD, BZ.Ready).
   BZ.Set(id, "blizz" | "octo"), C.blizz[id] = "1" for Blizzard's (re-applied 0.5 s after entering
   the world). Blizzard's way back: Restore (snapshot, f.Show = nil) + the frame's FrameXML OnLoad
   (PlayerFrame_OnLoad, TargetFrame_OnLoad, PartyMemberFrame_OnLoad, CastingBarFrame_OnLoad,
   BuffFrame_OnLoad, LootFrame_OnLoad; ComboFrame / MiniMapMailFrame / MiniMapTrackingFrame events
   re-registered by hand - read from patch-4 FrameXML, extracted with OctoBG\tools\MpqRead.ps1);
   pfUI's frames go under the hidden pfOctoBlizzHider (Away / Back). pfUI's way back = what its
   modules do at load (Kill = UnregisterAllEvents + Hide [+ Show no-op]). Sections: unitframes,
   castbar, actionbars (+ micro buttons), minimap (addon buttons back round the map:
   addonbuttons:RestoreAll; ProcessButtons does nothing meanwhile), buffs, nameplates (each plate's
   parts noted in a wrap of pfUI.nameplates.OnCreate before pfUI blanks them), bags, loot,
   combattext (CT:SetEnabled), meters (windows hidden). BZ.GROUPS maps topic list sections to them;
   octo-options shows a strip over the page (O.swap, O:LayoutSwap on Select: content moves to -110)
   with "pfUI Octo" / "Blizzard" per section, the one in use lit. 24 Oct (NOT seen in game): raid
   (pfRaidCluster / pfRaidUpdater away, Blizzard_RaidUI loaded for the Raid tab's pull-outs) and
   worldmap (BZ.map: WorldMapFrame regions, ToggleWorldMap, UIPanelWindows entry, BlackoutWorld, the
   zoom / close buttons' and zone menus' textures noted at load; pfUI's scripts noted at the first
   switch, m.octo; does nothing under Cartographer / MetaMap). The strip has 3 slots now.
   Same day: chat (BZ.chat per window: frame / tab / tab text / tab art / scroll buttons snapped,
   CHAT_FRAME_TEXTURES paths, tab regions, edit box regions and fonts; CHAT_*_GET strings,
   CHAT_FONT_HEIGHTS, SetItemRef swapped; pfUI's tab SetAlpha and TabFlash.Show noted at BZ.Ready
   (BZ.chatOcto) and put back; chat.lua RefreshChat returns early while Blizzard's chat is on),
   tooltip (backdrops, TOOLTIP_DEFAULT_* colours, GameTooltip_SetDefaultAnchor, GameTooltipStatusBar
   from BZ.snap / BZ.osnap = pfUI's own state noted at BZ.Ready; pfUI.tooltip and its status text
   away), panels (pfPanelLeft / Right, XP / rep bars away). The chat / tooltip snapshot is in a pcall.
   Chat does not start in the mock: the chat switch is only checked there when it does.
14. Swing Timer (24 Oct 2026, NOT seen in game; user: WeaponSwingTimer 2.8.6 "in its own category ... identical").
   WeaponSwingTimer is GPL-3 (CurseForge lists GPLv3; the user's 2.8.6 is a fork): user chose "built into pfUI
   Octo", written fresh - its defaults, colours and option list matched, no code or art used. Its 2.8.6 needs
   Classic Era APIs (CLEU, C_Timer, UnitGUID, BackdropTemplate) and cannot run on 1.12 anyway.
   modules/swing.lua (`pfUI.swing`): bars pfSwingPlayer / pfSwingTarget / pfSwingRanged (movers), ST.NewBar /
   Layout / Paint (the options preview runs the same code on its own clock), looks ST.BARS (game UI-StatusBar,
   WHITE8X8, imgarsar-minimal, swing-cdm) and ST.BORDERS (game UI-CastingBar-Border, gold-tinted, our
   swing-frame / swing-back / swing-diamond from tools\MakePlateArt.ps1, 1 px, none), spark = game cast bar spark.
   Swings: SuperWoW UNIT_CASTEVENT MAINHAND / OFFHAND / CAST 75 + 5019 (shots) / next-swing spell ids; else the
   combat log (CHAT_MSG_COMBAT_SELF_* = a swing, hand nearest its end; target by name prefix). Parry haste via
   VSPARRYOTHERSELF / VSPARRYSELFOTHER. Queued attacks: action slots with the HS / Cleave / Maul / Raptor icons
   and IsCurrentAction. Ranged: reload (speed - .5) then aim (.5), moving (map position) restarts the aim.
   Settings C.swing.player / target / ranged / look / warrior. modules/swing-options.lua: section "Swing Timer"
   (after Action Bars), page stbars, preview + Test on my bars (ST.Test).
   Extras (24 Oct, NOT seen in game): pfSwingCast (C.swing.cast) for Aimed Shot / Multi-Shot from SPELLCAST_START
   (ST.CASTS by name, DELAYED adds, STOP / FAILED / INTERRUPTED clear) with a latency part (GetNetStats 3rd return);
   Multi-Shot clip zone on the reload (C.swing.cast.clip); marks via ST.Mark on textures made in Part(): warrior
   Slam window + GCD spark (C.swing.warrior slam*, only for WARRIOR who knows Slam, ST.ScanSpells; two-hander unless
   slamonehand), paladin twist .4 s / GCD 1.5 s lines (C.swing.paladin). The preview state has preview = true so
   every mark shows there for any class.
15. 24 Oct 2026 (NOT seen in game). Colours: tests\run.lua wraps W.Color right after load and, near the end,
   sets every colour string in pfUI_config to an odd value in turn: some Octo picker (or a colour box on a pfUI
   page whose category is not replaced) must show it. PICKED there covers pickers that follow a choice on the
   page (unit frame text UF.text, minimap art MO.layer); meters.background is the old pre-window key. Swing
   mark colours became settings (warrior.gcdcolor, paladin.twistcolor / gcdcolor, cast.latencycolor).
   End art (gryphons.lua): pfUI.gryphons.art = Gryphon, Lion + the client's gold dragons (DialogFrame
   UI-DialogBox-Gold-Dragon / -Dragon2) and the elite / rare target frame dragons (cropped, coords); size =
   height, width from the crop's shape; C.bars.gryphons.sides (both / left / right), mirror. Gryphons page:
   preview of a bar with both ends + one button per picture. Retail art (DF gryphon / wyvern) would need
   the CASC file ids (no name lookup in ~/tools/wowport yet).
   Buffs section: modules/buffs-options.lua (`pfUI.buffsOcto`), page bfbuffs replaces pfUI's Buffs category
   (all its settings: icons, weapon buffs, buff bars with tabs BO.bar pbuff / pdebuff / tdebuff, totems).
   Preview: sample icons with buff.lua's spacing formulas, a sample buff bar in the tab's colours, totems;
   click = card, Shift + wheel = icon size. Buff bars need a reload (button lit once changed). Layout mode
   boxes for buffs / buff bars / totems open it (unlock.lua frame_configs, O.tabs.bfbuffs).
16. Gear sets (24 Oct 2026, phase 1 of 3, NOT seen in game; user: ItemRack-universal-4.56.1 "like we have been
   adding the rest"). ItemRack has no licence (all rights reserved) and needs Classic Era APIs: read for its
   feature list only, written fresh. modules/gear.lua (`pfUI.gear` = GR): sets in C.gear.sets[name] = { icon,
   key, slots = { s<inv> = { id = "item:enchant:suffix", name, tex } | "empty" } } (pfUI_config is per character);
   GR.Equip / Unequip (C.gear.before = what those slots wore) / Toggle / IsEquipped / Current; a queue (GR.Wear,
   GR.Tick every .1 s, one pick-up per tick waiting on item locks, 40 tries a slot) - weapons in combat
   (C.gear.combatweapons), the rest after PLAYER_REGEN_ENABLED; exact copy first, then the same item id.
   Set button pfGearButton (movable), minimap button pfGearMinimapButton (kept out of addonbuttons), menu
   pfGearMenu, Bindings.xml PFGEAR1-10 -> GR.KeyPress(n) (BINDING_NAME_PFGEARn named after its set), /gear,
   EquipSet / UnequipSet / ToggleSet / IsSetEquipped globals when free. gear-sheet.lua: GR.Flyout (item menu,
   pfGearFlyout), GR.ItemsFor(inv) via _G.GetItemInfo (pfUI's compat GetItemInfo is TBC-ordered and drops the
   equip location), character window slot hover menus + pfGearSheet panel (sets list, New from worn, Options),
   trinket bar pfGearTrinkets (use on click, cooldown swipe + numbers, menu: left = slot 13, right = 14).
   gear-options.lua (`pfUI.gearOcto`): section "Gear" (topic after Swing Timer), page gearsets: set tiles,
   19 slots in 3 rows (click = item menu into the set, right-click = leave out, Shift = take off), cards This
   set / Buttons / Swapping / Character window / Trinket bar. Next: phase 2 quick-access slot buttons,
   phase 3 events + auto queue.
   Phase 2 (24 Oct, NOT seen in game): modules/gear-slots.lua - bar pfGearSlots (movable, shown in layout mode)
   of the slots in C.gear.slotlist ("16,17,18", order kept; GR.ToggleSlot, Alt-click a character window slot
   replaces its OnClick while Alt is held), GR.NewSlotButton / GR.LayoutSlots (also the options sample),
   click = UseInventoryItem, menu C.gear.slotmenu hover | right | off, GR.MenuSide (auto = towards the middle).
   gear-sheet.lua gained GR.PaintCooldown (swipe, numbers, cd90, ready / 30 s notices via UIErrorsFrame +
   chat, also used by the trinket bar), hidden items C.gear.hidden[baseid] (Alt-click in a menu, Alt held shows
   them dimmed; not in the Gear page's own lists), only-soulbound filter (pfGearScan tooltip, ITEM_SOULBOUND).
   Options page gearslots "Slot buttons". The colour test's IsColor now needs every number 0..1.
   Next: phase 3 events + auto queue.
   Seen in game 24 Oct: the user found the first Gear sets page confusing ("look at how Outfitter and Item Rack do
   their UIs") and swapping from the character window did nothing - 1.12 has no EquipCursorItem (only
   AutoEquipCursorItem); a bag item goes on with PickupContainerItem + PickupInventoryItem(slot) (the worn one goes
   to that bag slot). The test stub sets EquipCursorItem = nil. The Gear sets page is now an ItemRack-style editor
   (GO.LEFT / RIGHT / BOTTOM slots as on the character sheet with a tick each, saved sets listed left, a
   DressUpModel wearing the set between them, name box, Wear / Take off / Save / Delete). GR.MenuItems(inv) = the
   item worn in the slot's pair (GR.PAIR) + carried items, for every item menu. Not seen in game yet.
   Blank slots (24 Oct, found from the saved file, not a screenshot): Set 1 held
   tex = "Interface\\Icons\\INV_Robe_02" for 8 slots - the picture the game gave for items it had not loaded
   yet; the file is in no MPQ, so it drew blank. GR.GoodTex refuses it; GO.TexOf looks the picture up by the
   item's base id (worn in the slot or its pair, bags, GetItemInfo) before the saved one, and the set icon /
   icon picker use it too. The saved file (WTF\...\SavedVariables\pfUI.lua, written on /reload) is the
   quickest way to see a set's data. Confirmed in game 24 Oct: slots filled, the character (model on
   UIParent, lined up each frame) sits between the slot columns.
   Slot buttons bindable (24 Oct, user: "add into our hover macro / keymap"): Bindings.xml PFGEARSLOT1-19 ->
   GR.UseSlot(inv); GR.Bindable(b, inv) on slot bar + trinket bar buttons (b.pfBinding, key text in the corner,
   GR.ShowKeys on UPDATE_BINDINGS). hoverbind.lua: `pfUI.hoverbind:AddButton(button)` - any button carrying
   pfBinding gets an overlay (the action bar overlays share MakeOverlay). Key Map: KM.Describe shows the worn
   item for PFGEARSLOTn; KM.Unbound lists visible unbound slot buttons ({ cmd, inv } entries).
   Phase 3 (24 Oct, NOT seen in game): queue - GR.Blocked() "dead" (C.gear.waitdead; Equip no longer refuses
   while dead) / "casting" (C.gear.waitcast, UnitCastingInfo / UnitChannelInfo) hold the whole queue; q.waiting
   = "combat" | "dead" | "casting", GR.WaitText for chat and the set button tooltip. modules/gear-events.lua
   (GR.events = GE): events in priority order - mount (ClassicAPI / SuperWoW IsMounted, else a buff whose
   tooltip says "Increases speed"), taxi, swim (only with IsSwimming), stealth (IsStealthed, else Stealth /
   Prowl form), this character's stances / forms ("form:<name>"), bg (GetBattlefieldStatus active), raid /
   dungeon (IsInInstance + its type, else raid group), rest, combat. C.gear.events[key] = { on, set, back }.
   GE.Check every .5 s + events: first happening event with a set wins -> GR.Equip; the gear it replaced
   (snapshot of the set's slots, widened per event set) is put back with GR.Wear when no event is on.
   C.gear.autoswap (master), autotell. Page gearevents "Automatic swaps". /gear events lists what is happening.
   Seen in game 24 Oct: the mount event swaps (and puts back); hover binding gear buttons works (after the
   env "this" fix: never assign `this` in pfUI code - use _G.this); InvTex pictures and the Slot buttons
   preview confirmed. Not tried yet: the other events, waiting while dead / casting.
   Worn pictures (24 Oct): the blank / wrong pictures were DmorphOcto's item morphs (DmorphOctoDB.items per
   slot) - a morph changes what GetInventoryItemTexture reports (main hand 905852 = a sword for Anathema,
   morph ids unknown to the client = Interface\Icons\INV_Robe_02). Proven from WDB\itemcache.wdb (18609 ->
   display 31346) + ItemDisplayInfo.dbc (patch-Z/patch-5: INV_Staff_12). GR.InvTex now asks GetItemInfo
   (real item) first; the character window's slot icons use it (hooksecurefunc PaperDollItemSlotButton_Update).
   GR.TwoHanded (INVTYPE_2HWEAPON): the slot bar leaves an empty off hand out under a two-hander.
   GR.InvTex returns nil for an empty slot (a morph still reports its picture there); the slot bar watches
   the worn links itself every .25 s (UNIT_INVENTORY_CHANGED did not reach it when a staff went to the bag).
   Rename (24 Oct): Rename button beside New set + right-click a saved set -> GO.AskRename (pfUI question box
   with an edit box; any open question box is closed first or CreateQuestionDialog just closes it).
   Trinket queue (24 Oct, seen working in game with Rename; user: TrinketMenu 12.0.6 in Downloads - no licence, rules only):
   modules/gear-queue.lua (GR.tq = Q). C.gear.tqueue["13"/"14"] = { on, order = { base ids..., "stop" },
   paused }, C.gear.tflags[base] = { prio, pause, delay } (shared by both slots). Q.Pick: <= 30 s cooldown
   = ready; worn on cooldown -> first ready above the mark; worn ready -> stays unless a ready Priority one
   above; worn passive (no "Use:" in its tooltip, Q.HasUse) -> a ready one higher up; Delay n holds it n s
   after its cooldown started; Pause holds the queue. Q.Process each second out of combat, not while a set
   swap runs / GR.Blocked, one GR.EquipItem at a time. Trinket bar: Alt-click = GR.ToggleQueue, gear mark
   gold / grey / red. GR.SetQueue(0|1|13|14, ON|OFF|PAUSE|RESUME|SORT, names...). /gear queue [top|bottom]
   [on|off]. Page gearqueue "Trinket queue": per slot a 9-row list (^ v, Priority, Pause, Delay box, the
   red stop mark). Left out: TrinketMenu's "hold while its buff is on" (no item -> buff link on 1.12) and
   sort profiles.
   Birthday suit (24 Oct, works in game): GR.Naked (every worn slot "empty", C.gear.before = snapshot,
   so Unequip dresses again), GR.ToggleNaked (menu entry Birthday suit / Dress again, /gear naked, binding
   PFGEARNAKED). Taking off: FreeBagSlot skips slots filled in the last 3 s (taken) and ones a special bag
   refused (item left on the cursor -> put back on, refused reset per GR.Wear).
   Meters padlock (24 Oct, works in game): win.lockbtn (UI-ChatFrame-LockIcon), M.ToggleLock / M.PaintLock,
   S(win).lock; per-window btnlock.
   Docking removed (24 Oct, user hated the chat-panel toggle: "it just confuses and makes a mess"): CanDock()
   is false, pfmeter / pfthreat .dock and thirdparty.showmeter forced "0", the right chat is shown, dock menu
   entry and options gone; panel.lua hides pfUI.panel.right.hide for good (its Show is a no-op). Reset
   positions (Meters page card "Where they are", window menu, /pfmeterreset): M.ResetPosition clears
   C.position and floats the window at M.HomeX/HomeY (three to a row); Float with no saved spot calls
   UpdateMovable(win, true) so pfUI's remembered default (posdata) is that spot - layout mode used to put a
   reset window back at its first, off-screen spot.
   Meters button (24 Oct, works in game; black panel gone): pfMeterToggle (movable, Shift+drag, layout mode; Ability_Marksmanship icon, grey
   when hidden): M.ToggleAll / ShowAll, C.meters.hidden kept over reloads, right-click = options,
   C.meters.togglebtn. The empty right chat was switched off once (C.meters.rightchatoff, pfUI.chat.
   SetupRightChat(false), ChatFrame3 Loot & Spam docked into the left chat).
17. Switches, map hiding, UI layouts (24 Oct 2026, NOT seen in game). User: "things like this should be
   simply able to be toggled on and off", the map hiding by itself in battlegrounds / raids with everything
   on it, and "RAID UI, NORMAL UI, PVPUI" with an on-screen button and optional automatic switching.
   - Page switches: O.ModuleSwitch(mod, what) (C.disabled[mod], pfUI.gui.settingChanged -> reload offered
     on close), O.KeySwitch(group, key, tip, after). On: Action bars, Gryphons, Buffs, Cast bars, Chat,
     Whispers, Gear sets, Slot buttons (live), Trinket queue (live), Meter windows (live show / hide),
     Threat (C.meters.threat), Minimap, Swing Timer, Unit frames (C.unitframes.disable). O.STANDIN: a page
     that needs its module (actionbar, swing, minimap, meters, gear) gets a stand-in page with the switch
     while that module is off (O:AddStandIns at first open).
   - modules/octo-context.lua: pfUI.context.Zone() bg | arena | raid | dungeon | world (battlefield status,
     IsInInstance + kind, else raid group), listeners on change (+ 2 s poll). C.mapauto[zone] = "1": the
     minimap frame hides, parts outside it (minimap-style PARTS, addon buttons) go alpha 0 + no mouse, put
     back with map.ApplyStyle; card "Hide by itself" on the Minimap page.
     Arenas (5 Nov 2026, tests only, NOT seen in game): this server's arenas have an active battlefield and
     IsInInstance kind "pvp", never "arena" (92 matches in the user's Chronicle logs), so Zone() goes by X.ARENAS
     (Blood Ring, Lordaeron Arena, Sunstrider Court; English names, another client language reads "bg") before
     the battleground test. The name lags about .5 s on the way in, so listeners can get "bg" and then "arena"
     (zone event or 2 s poll): different bg / arena layouts or map settings go through the bg ones first.
     No other pfUI code tests for "arena"; gear-events' "In a battleground" still fires in arenas (no arena event).
   - modules/octo-layouts.lua: pfUI.layouts, C.layouts { current, auto, button, byzone[zone], saved[name] =
     { pos = copy of C.position, meters, gear } }. Switch saves the current layout first, swaps C.position,
     UpdateMovable for every movable, meters ShowAll, optional gear set; waits for combat to end. Button
     pfLayoutButton (click = next, right-click = menu, Shift+drag), /layout [name]. Section "UI layouts"
     second in O.NAV.
   - Own spells per layout (24 Oct, user: "it moves the frames but my spells dont move"): saved[name].bars =
     L.ReadBars() (120 slots, { t = spell | item | macro, name, rank }; kind from ClassicAPI GetActionInfo when
     present - unverified - else GetActionText = macro, spellbook name = spell, else item; name / rank from the
     button tooltip via pfUI.keymap.ActionSpell). Switch writes them back (L.PutSlot: PickupSpell by name +
     rank / PickupMacro / bag or worn item, PlaceAction, ClearCursor; empty = PickupAction + ClearCursor;
     slots already right are left alone; not found -> kept, counted in chat). Per layout "its own spells"
     (ownbars, on by default).
18. Talent specs at the Goblin Brainwashing Device (25 Oct 2026, NOT seen in game). User: Brainwasher Pro
   (Fostercare5988, after Horyoshi; no licence stated) "implement this into our addon ... seamlessly work with
   our itemchanger ... match a set of gear to a spec ... resemble our UI". Written fresh; only the device's
   menu texts (read in play by its author) are taken: "Activate 1st Specialization  (31/20/0)", "Save 1st
   Specialization.", "Buy 4th Specialization tab for 200 gold.", "Reset my talents. (1g0s0c)".
   modules/gear-specs.lua (GR.specs = GS): GOSSIP_SHOW -> GS.Read(GS.Options()) (ClassicAPI C_GossipInfo
   GetOptions / SelectOption + flags when there - unverified; else GetGossipOptions pairs /
   SelectGossipOption(index)); window pfGearSpecs in the Octo palette (W.C): a row per slot - icon (click =
   activate / buy, right-click = GO.IconPicker), name + ACTIVE, split, gear set and UI layout W.MiniDrops,
   own-spells box, Name / Save; Reset talents, Gear sets, Options, Show original. GossipFrame is shrunk
   (alpha 0, scale .01) while it shows, as Brainwasher Pro did; x = CloseGossip, Escape = device menu back.
   Brainwasher Pro's frame is hidden if that addon is on too; its names / icons / splits copied once
   (C.gear.specimport). C.gear.specs["<slot>"] = { name, icon, t1-3, set, layout, ownbars, bars[layout] },
   C.gear.specnow. Switch: GS.Leave (the spec left keeps L.ReadBars() for the layout on now), option picked,
   then CHARACTER_POINTS_CHANGED / SPELLS_CHANGED settle 1.5 s (60 s timeout) -> GS.Apply: GR.Equip(set),
   L.Switch(layout) with L.holdBars, L.WriteBars(spec bars); layout / spells wait for combat. Layouts:
   while a spec with own spells is on, L.SaveCurrent / Switch keep bars in that spec (L.BarSpec) instead of
   the layout. Talents changed some other way that match exactly one spec apply it too (C.gear.specnotice).
   /gear specs, /specs = the window away from the device (links only). Page gearspecs "Talent specs".
   Seen in game 25 Oct: the device's own menu showed (most likely the new file needed a client restart - a
   /reload does not find new files) and the user reset / saved over a spec with no warning. Now: every choice
   asks first with what it does (GS.Question: activate / save "what it holds is lost" / reset with price /
   buy), never trusting the server's confirm flag (1.12 shows no box for it); the game's SelectGossipOption is
   wrapped (GS.rawSelect = the original) so the device's own menu asks too (C.gear.specconfirm). GS.Options
   uses ClassicAPI's list only when it reads as the device, else GetGossipOptions; /specs debug prints both.
   Window recoloured (user: "very dull"): class colour gradient top, a help line, each row striped and washed
   in its main tree's colour (GS.TREE), split numbers per tree colour, green Activate / gold Save here / red
   Reset buttons. UI layouts: your own (L.New / Rename / Delete, up to 12; C.layouts.list / icons / colors,
   L.NAMES follows the list; specs' layout and bars follow renames), layouts page = coloured tiles (click =
   switch, right-click = rename / picture / colour / delete, + New layout), a card per layout in its colour.
   O:Rebuild(key) builds an Octo page again (new layout / new spec).
19. One colour language (25 Oct 2026, NOT seen in game; user after the specs window: "keep it a rule Red for off
   green for on ... purple for multi choice ... keep it all the same ... highly prof", "more artwork"). In
   octo-options.lua (top), on top of octo-widgets so every Octo page follows: W.ROLE go/on green, danger/off red,
   pick purple, save gold, open blue; W.Tint(b, role) (b.PaintRole, kept on mouse up); W.RoleOf(words) via
   W.ROLEWORDS; W.Buttons rows tinted by d.role or their words (lit "on" buttons light green, W.Lit wrapped);
   W.Toggle off = red pill, W.Switch "OFF" red; W.CheckBox ticked = green; W.DropBox (every dropdown) purple edge
   and arrow; W.Card o.icon (false = none) else W.CardArt(title) from W.CARDART keywords (names checked in the
   client's listfile; W.Card's o.icon support came with the meter session's 25 Oct widget change). Spec
   window: rename boxes now select the old name (SetFocus + OnEditFocusGained HighlightText - typing used to
   append: "Spec 1Shadow PvE"; same fix in gear set and layout rename), buy row one line, help line wraps.
20. ClassicAPI update (25 Oct 2026, NOT seen in game; user: "I HAVE UPDATED CLASSIC API USE THIS WHEREEVER WE CAN").
   ClassicAPI.dll of 25 Oct 07:53: 364 "Usage:" strings; docs = brues-code/ClassicAPI docs/API.md (scratchpad
   capidocs). libclient gained ItemGUID(bag, slot | nil, inv) (C_Item.GetItemGUID {bagID, slotIndex} /
   {equipmentSlotIndex}), IsBound (C_Item.IsBound), LineOfSight (UnitInLineOfSight: true / false / nil), Copy
   (CopyToClipboard), SwingEvents (C_SwingTimer + C_EventUtils.IsEventValid "PLAYER_SWING"). Used by:
   - gear: picks / Snapshot keep .guid; Done / Find use the GUID first (GR.GUIDWhere, one bag look per GetTime,
     GR.ForgetWhere each Tick), then .full, then id; a GUID no longer anywhere is ignored. GR.Bound asks
     C_Item.IsBound before the tooltip scan. PLAYER_EQUIPMENT_CHANGED -> GR.Changed (instant slot bar).
   - swing: PLAYER_SWING (arg1 = seconds to the next swing, arg2 = 0 main / 1 off / 2 ranged) sets the bar's
     start so it ends then (a parried swing shortens it); s.cw / s.cwr make SuperWoW's MAINHAND / OFFHAND /
     shot casts and the log stand aside. PLAYER_SWING_RANGE_UPDATE (kind, inRange, checksRange) and
     C_SwingTimer.IsTargetWithinSwingRange on target change -> s.outMelee / outRanged dim the bars (x .4).
   - librange: in range but UnitInLineOfSight false = out of range (C.unitframes.losfade, Frames page box).
   - layouts: GetActionInfo's spell id kept (sid); PutSlot finds it with FindSpellBookSlotByID (player book).
   - share.lua: Export copies the string to the clipboard.
   Left for later / other sessions: COMBAT_LOG_EVENT_UNFILTERED + CombatLogGetCurrentEventInfo for the meters
   (meter session told), LOSS_OF_CONTROL_* / C_LossOfControl.GetSchoolLockout on action buttons,
   NAME_PLATE_UNIT_ADDED for plates, GetInventoryItemsForSlot for item menus, texture:SetRotation for map art,
   UNIT_SPELLCAST_* for cast bars, C_EquipmentSet (Blizzard-style sets saved in a file).
21. The ClassicAPI author's pfUI fork compared (25 Oct 2026, NOT seen in game). User's zip "pfUI-master (2)\pfui.zip"
   = brues-code/pfUI "6.0.0", ClassicAPI + nampower REQUIRED (API_Check.lua gate; ClassicAPI redirects a read of
   pfUI.toc to pfUI_ClassicAPI.toc / pfUI_Turtle.toc when those exist - never add files with those names here).
   Diffed against master (5.5.4); it rewrites most files for ClassicAPI only, so ideas were taken, not code.
   Brought over (each with the plain path kept):
   - unit frames: ClassicAPI frame:RegisterUnitEvent per frame (pfUI.uf.RegisterUnitEvents, re-pointed in
     UpdateVisibility; frames following a name keep plain events); health / power events refresh "base" only
     (pfUI rescanned every aura and the portrait on each tick; coming into / out of sight still does "all");
     heal prediction checked 20x a second (.predictAt, reset after a refresh); frames go quiet on PLAYER_LOGOUT
     (the fork's crash #132 guard).
   - nameplates: P.Calm - plates that are not the target, casting, moused over or animating (o.busy from P.Tick)
     redraw C.plates.calmfps (30) times a second, 60 = every frame (General > Smoothness card). Aura timer loop
     without a table per frame.
   - action bars: usable / cooldown / state passes skip hidden buttons (stale -> full update when they show,
     checked every .05 s). cooldown.lua: throttle first, cooldown frame kept (was a global name lookup per frame).
   - cast bars: idle bar set once (was every frame), timer text only when its tenth changes, red flash when your
     cast is interrupted / fails (SPELLCAST_INTERRUPTED / FAILED), nampower's queued spell icon right of the player
     bar (SPELL_QUEUE_EVENT, C.castbar.player.spellqueue, Cast bars page; libclient.SpellIcon).
   - focus: ClassicAPI's real focus unit - frames follow PLAYER_FOCUS_CHANGED (label "focus" / "focustarget"),
     /focus and /clearfocus call FocusUnit / ClearFocus (both /focus commands now agree); SuperWoW GUID focus and
     the name focus stay without it.
   - map reveal: C_Map.GetMapOverlays tiles (OctoWoW's own zones too) before pfUI's measured table; fixed the
     hover highlight (tiles were cached under the tooltip text) and stale tile caches.
   - sell greys: C_MerchantFrame.SellAllJunkItems (one call, paced in the client), loop as fallback.
   - tooltip: item counts bags / bank / worn (C.tooltip.itemcount; ClassicAPI counts the bank while shut, else
     bags + worn and the bank while open); health text only redrawn on change.
   - friend notes (socialmod.lua: "Note" in a friend's menu, shown on hover; ClassicAPI notes, else
     pfUI_cache.friendnotes); loot roll history window /loothistory /lh (loot.lua, C_LootHistory; at the top of
     the loot module so it runs in the mock); libunitscan reads NAME_PLATE_UNIT_ADDED units.
   - api.lua: GetItemLinkByName cached + 2 misses max + ids to 61000 (custom items), GetColorGradient NaN guard,
     LoadMovable point saved against the frame itself, autohide mouse check 20x a second.
   - also sped up (not from the fork): chat tab hover (FCF_DockUpdate ran every frame while hovering chat),
     minimap-style hover check, XP bar mouse check, libpredict housekeeping twice a second.
   Left out: the ClassicAPI-only gate, Turtle / stock table split and locale rewrite, its EquipmentManager and
   swing timer (Gear and swing.lua do more), libbagsort / C_NewItems / C_Container sort (bags session told, notes
   folder), event-driven plate rewrite (NAME_PLATE_CREATED instead of the WorldFrame count - that check is already
   cheap), raid frames at 10 fps (would delay health bars), libthrottle FPS menus (one Smoothness slider instead),
   libpredict heal guesses from ClassicAPI casts of non-HealComm healers, castbar tradeskill merge, mark tracker
   (markN tokens), macro icon picker, UnitXP behind indicator, BG score mover, Innervate call-out, reactive
   indicator (actionbar-octo has proc glows), /disenchantall, C_EncodingUtil profile strings (would change the
   string format), extra bar grid shapes (action bar session). Tests: tests\clientapi.lua (unit frame events,
   SpellIcon, loot history).
   Then (25 Oct; the user's friend: brues' pfUI was better only at "instant gear swap" and "instant bag sorting"):
   - gear.lua GR.Tick: with ClassicAPI (GR.Instant, C.gear.instant) every slot that may change goes in one
     cursor-free pass, C_Item.EquipItemByName({bagID, slotIndex} | {equipmentSlotIndex}, inv) on the copy GR.Find
     picks (GUID / full / id); q.sent waits 1 s for the server, 3 tries a slot, then the cursor queue. Taking off
     and combat / dead / casting waits stay on the queue. (brues' fork uses C_EquipmentSet.UseEquipmentSet with
     sets saved in ClassicAPI; ours stay ours.)
   - libs\libbagsort.lua (new file, full restart): pfUI.api.libbagsort:Sort("bags" | "bank"), :IsSorting(),
     .onDone. ClassicAPI: C_Container.SortBags / SortBankBags (the client sorts, special bags respected). Plain:
     Step() tops up stacks (SplitContainerItem), then swaps the first wrong slot (hearthstone, gear by slot,
     type / subtype / name, greys from the end), one move per .05 s after locks clear, 30 s / 500 moves cap;
     normal bags only. Sort button via pfUI.thirdparty.RegisterBagSort when no sort addon took it. The bags
     session's window calls the same Sort.
22. Bagnon-style bags (25 Oct 2026, NOT seen in game; user: "we need a addon building in like Bagnon", Bagnon 12.1.7
   zip - All Rights Reserved, so feature list only, written fresh, no art). Picked by the user: the core window only
   (not item glow, other characters / tooltip counts, auto open). modules/bags-octo.lua (`pfUI.bagsOcto` = BO) wraps
   pfUI.bag:CreateBags / UpdateSlot / ReanchorAdditions (bags.lua untouched: its slots, cooldowns, locks, search
   and small buttons stay) and lays both windows out again: BO.Metrics(which, sizes) = the measures (title bar,
   search, bag bar, grid, footer) used by the real windows and the options preview; BO.Places(order, sizes, cols,
   hidden, brk, rev) = slot grid. Title bar = class / accent / own colour wash (SetGradientAlpha only), name,
   pfUI's buttons re-chained into it (close, bag bar arrow, libbagsort's sort, keys, open, pick lock,
   disenchant); drag title or body to move (C.bagsocto bagsx/bagsy = bottom-right, bankx/banky = top-left, in
   UIParent units), right-click title = options. Bag bar: a button per bag (keyring last; bank -1, 5-10): click =
   show / hide its slots (C.bagsocto.hidden "2,5"; keyring = pfUI.bag.showKeyring), item on cursor = put in bag,
   drag = PickupBagFromSlot, red edge = hidden / not bought (click at the banker buys the next). Footer: free / all
   (ClassicAPI C_Container.GetContainerNumFreeSlots for bags 0-4, else counted) and money; refreshed on
   BAG_UPDATE_DELAYED when C_EventUtils says it is valid, else BAG_UPDATE throttled .1 s. Off = needs a reload.
   modules/bags-options.lua: page "Bags" (bagsocto, section "Bags" first under "Bags & Loot"): switch, pinned
   preview (your items, or samples; click its bags), Open / Sort / Reset positions, cards Window, What it shows,
   Slot order, Which bags, Title bar colour. Tests: tests\bags.lua. New files: needs a full client restart.
   Item marks (26 Oct 2026, NOT seen in game; user: "quest / junk / unusable marks and a new-item glow with ClassicAPI
   C_NewItems"): BO.Marks(bag, slot) -> BO.Mark paints parts made once per slot (BO.MarkParts: top frame, ADD glow
   UI-ActionButton-Border pulsing via BO.Pulse on the watch frame, coin top-left for grey, quest ? / starts-quest !
   top-right (pfUI's own "?" text cleared), red tint from ClassicAPI C_PlayerInfo.CanUseItem when present - pfUI's
   unusable.lua tooltip scan stays the fallback, its switch C.appearance.bags.unusable). New: C_NewItems.IsNewItem /
   RemoveNewItem (mouse over, wrapped slot OnEnter) / ClearAll (bag window closes, C.bagsocto.newclear),
   BAG_NEW_ITEMS_UPDATED; without ClassicAPI BO.ScanNew: an item id owned now (bags 0-4 + worn + bank as last seen
   open) that was not owned at the last look, ignored for 4 s after login. Starts-quest = libtipscan Find
   ITEM_STARTS_QUEST, cached per item string. Card "Item marks"; the preview's samples show each mark.
   Bag categories (9 Nov 2026, NOT seen in game; Bread on Discord, Bagshui-style; user: "enabled and disabled just
   like the rest of our modules"): pfUI module "bagcategories" (C.disabled, Heading O.ModuleSwitch; off = plain
   grid). modules/bagcategories.lua (`pfUI.bagCats` = BC) sets BO.grouper / BO.drawLabels: BO.Metrics(which, sizes,
   grouped=true) (only the real windows; the options preview stays plain) lets BC.Group give each place x / y in
   px, the grid w / h and labels; BO.Layout uses e.x / e.y and calls BO.drawLabels(f, m). Rules = libs/librules.lua
   (shared with the loot filter). C.bagcategories.list = { { name, rule, items = "id,id", on } } in order (made
   from BC.DEFAULTS: Quest Items, BoE, Gear, Food, Drink, Potions, Scrolls, Stones & Oils, Herbs, Metal & Stone,
   Gems, Leather, Cloth, Enchanting, Reagents, Trade Goods, Junk); assigned IDs first, then first rule match,
   else Other; empty slots = Empty last. BC.Slot caches per "bag:slot" until its link changes (tooltip read
   from the bag slot for bags >= 0, from the link for bank -1 / keyring). BC.Pack: groups side by side while
   their slots fit in the columns (+BC.GAP px between), name row BC.LABEL. BO.UpdateShown wrapped: BC.Check
   lays a shown window out again when its what-goes-where string changes. UI layouts: L.LIVE.bagcategories
   joined at PLAYER_ENTERING_WORLD. Page "Categories" (bagcats, beside "Bags"; modules/bagcategories-options.lua,
   its own module so the switch stays when off): list with Up / Down / on-off, New, Back to the defaults; the
   picked one's Name, multi-line Rule (live compile check), Save / Undo, Try it (ID or part of a name in your
   bags: match + where it goes), Assigned items (IDs) + assign the Try it item, Remove; card Look (group
   names), How rules work. Tests: tests\bagcats.lua. New files: full client restart.
21. UI layouts keep EVERY setting (25 Oct 2026, NOT seen in game; user: "every setting you have chosen should be saved
   inside that UI layout ... ANY MENU SELECTION ANYTHING", after meters did not follow a layout). octo-layouts.lua:
   saved[name].cfg = L.CfgCopy() (pfUI_config minus L.SHARED: layouts, position (kept as .pos), gear, version);
   L.Switch -> L.ApplyCfg(target.cfg): changed top-level parts are filled into the live pfUI_config IN PLACE (modules
   hold handles on sub-tables; keys missing from an older copy keep their value), then L.LIVE[part]() shows them
   (unitframes UF.ApplyAll, bars UpdateConfig, meters RestyleAll, plates Refresh, castbar CB.Apply, swing ApplyLayout,
   mapstyle ApplyStyle, bagsocto Refresh, abuttons, blizz BZ.Set per C.blizz); a changed part with no live apply (or
   a different meter window count) -> "Reload now?" question, never an automatic reload. A layout saved before this
   has no cfg and takes the settings on now. L.FIXED buttons (gear set, meters, layout) keep one place in all layouts.
23. brues-code's pfUI fork, second look (28 Oct 2026; user's "pfUI-master (3).zip" vs the (2) copy of roadmap 21;
   the fork keeps Shagu's MIT licence). Taken: nine CreateTexture(layer) calls fixed, api/unitframes.lua AuraClock
   (talent-lengthened auras: time left > duration put the start in the future -> 2^32 text), cooldown sweeps on
   player buffs (buff.lua: buff.cd + buff.overlay for the texts; length = time left when first seen or renewed,
   C.buffs.cooldown_anim), sweep direction per kind (cd.pfCooldownReverse; cooldown.lua calls SetReverse only when
   the frame has it = ClassicAPI's cooldown frames; C.buffs / bars / totems / appearance.bags .cooldown_reverse,
   C.unitframes[unit].cooldown_reverse, C.nameplates.debreverse), cooldown numbers resize when their button's
   height changes (pfCooldownFont). Stable skin left alone (its `button` is a fresh local per loop pass).
   Heal prediction (user: "MUST SHOW ALL HEALS IN ALL FRAMES"): libpredict read ClassicAPI's UNIT_SPELLCAST_SENT
   arg4 (spell id) as the target's name on 1.12 - own heals went to a "player" called 10917; now arg2 (unit token).
   New block at the end of libs\libpredict.lua: other players' heal casts from ClassicAPI (UNIT_SPELLCAST_* of every
   unit, deduped by cast GUID, UnitSpellTargetName, C_Spell.UnitCastingInfo) or SuperWoW UNIT_CASTEVENT; sizes from
   that healer's last heal (combat log SPELL_HEAL / chat HEALED*OTHER* lines, crits / 1.5), anyone's, else the
   spell's "for X to Y" text (C_Spell.GetSpellDescription or the own spell book's tooltip, libpredict:Guess, also
   for the first own cast). Incoming bar sized from hp.bar's real width. Not seen in game.
24. Calmer options pages, ideas from EllesmereUI (8 Nov 2026, NOT seen in game; user sent its options window: "I
   really like the clean look ... make ours less overwhelming and organised better"; a Discord player called ours
   "overwhelming" but likes the previews). EllesmereUI's licence reserves rights: ideas only, no code or art.
   Plan in the shared notes (ellesmere-borrow-plan.md): B = shared widgets (done), A = shell (sidebar groups with
   power icons, page tabs, footer Reload / Close, flags into one dropdown) - waits for the user's word.
   octo-widgets.lua: W.Card = small grey capitals label (W.Caps keeps |c / |r codes), 8 px fold arrow, 14 px icon,
   a thin line to the right (stops before the card's switch), the rows on one soft panel under it (c.panel, hidden
   while folded); no head bar. W.Pin the same (its "stays here" note moved into the tooltip). Rows (SettingRow,
   ROW = 28): label left, control right, a faint line under each, the label area lights and shows the tooltip
   (RowHit). W.Check = W.CheckPill (a CheckButton drawn as a pill, green / red-grey; SetChecked repaints) on the
   right, the whole label toggles; W.Slider = slider + boxed number on the label's line (one line, was two);
   W.Dropdown box right (130-190 wide); W.Color swatch right, the label picks. A label too long for half a row
   takes the whole row. octo-options.lua W.Tiles(p, { { title, hint, icon, fn, role } }) = action tiles (role
   wash); Settings > Scale, profiles and look starts with Move frames / Key Map / Run setup again tiles.
   Skipped: folding W.Note text into an "i" (only 14 notes in all the pages). pfUI's own CreateConfig pages
   (O.SkinPage) are unchanged.
   Shell (A, same day, NOT seen in game; user: "Yes, build A now"). octo-options.lua: NAV_W 210; the quick bar and
   the eight top flags are gone. Sidebar (full height): "pfUI Octo" + version (O:BuildSideTop), big entries Move
   Frames / Keybinds (menu) / Profiles / Install, then from NAV_TOP the sections under small capitals headings
   (O.NAVGROUPS, in O.NAV's order: General, Interface, Combat & Items, More; grp.headFrame). Sections no longer
   unfold: a click opens the page last seen there (grp.lastKey) or the first; the open one = wash + accent edge.
   Power dot right of a section (O:PowerFor, made lazily in LayoutNav): BZ.GROUPS sections = green while any part
   is pfUI Octo's, click flips the whole section to the game's frames and back (no reload); Gear = its module via
   O.ModuleSwitch (reload). The topic buttons (grp.buttons, O.nav[key]) are now text tabs in O.tabRow
   (O:LayoutTabs wraps to more lines; picked = white + accent underline), Find (O.quickFind) right of them. The
   window's f.title / f.version = the section's name (22 px) and its line (O.SUBTITLE). Footer (O:BuildFooter,
   O.quick): Reload UI (gold while g.settingChanged), Background slider, language button (flag + name, menu ->
   O.SetLanguage), Close. Content sits between tabs (+ the Octo / Blizzard strip) and footer (LayoutSwap).
   Seen in game 8 Nov; user: the sidebar scrolled ("ALL SHOULD SHOW ALWAYS", scaled to the window), our own
   features belong in the sidebar not in tabs, tabs "don't stand out", pinned cast bar preview dark. Now: Combat
   split into Combat Text / Meters / Swing Timer sections and Auto Loot out of Bags & Loot (O.NAV; BZ.GROUPS
   gained "Combat Text" / "Meters"); LayoutNav sizes rows to the sidebar's height (15-26 px, headings 20 or 15,
   test at 560 px); tabs are 30 px buttons (lit panel, 14 px words; open = accent fill + edge + 3 px line); card
   and pin panels are textures on the card itself (W.Panel) - as a child frame the pin's panel lay over the
   preview at .85 and darkened it.
   W.LongMenu (8 Nov; user: after scrolling a click "just picks any"): a row click took focus from the filter
   box, box.OnFocus ran Filter, which reset the scroll to the top before OnClick - the row then held another
   option. Filter now only rebuilds when the text changed (Filter(true) on show); test in run.lua.
   Sidebar again (8 Nov, user screenshot: 15 px rows, list still scrolled, half the column empty): in game
   navFrame:GetHeight() reported far less than its anchored height. LayoutNav now uses the window's height - 24
   (we set it) and lets rows grow to 32 px so the list fills the column; tests at 740 and 600 with a wrong 120.
   EllesmereUI look, second pass (8 Nov, NOT seen in game; user via the top session: "how open it is, colour
   matching how the header and side columns work together ... selected with an underline ... CENTERED ... IN
   LINE"). Window, header, sidebar and footer = one tone (K.panel; nav / footer backdrops clear, ApplyAlpha), the
   page = darker well (K.bg); thin accent lines (.45) down the sidebar's edge and under the tabs. Title 28 px +
   12 px grey line, TAB_TOP 74; top right: Window Scale slider + % (applies on mouse up, follows ApplyScale) and
   a 26 px X. Tabs = plain 15 px words, grey; open = white + 3 px accent underline on the accent line (they were
   lit buttons an hour before; the user then pointed at the underline). Sidebar: 24 px name + "your whole
   interface", version at its foot, accent capitals headings, sections indented 14. Rows 32 px; every slider 120
   (+ number box) and every dropdown 180 wide, right edges -4, so controls share one column; labels over 172 px
   take the whole row. Footer: Reload UI 120 left, Close 120 right, Background + language centred.
   Third pass (8 Nov, NOT seen in game; user via the top session: "the header shows in BIG what page you are on
   ... ours still looks very unprofesinal"). Their screenshot of Settings had an EMPTY header and no tab: BuildNav
   kept one source per name, so pfUI's "Settings" category replaced the Octo "Settings" section and
   "o:stgeneral" had no topic (shown via OpenSection / O:Open without Select doing anything). Now a source can be
   both (octo pages first, then the category's); test opens Settings by Select / Open / OpenSection and wants
   the title and a tab. Header title 34 px FiraSansCondensed-SemiBold (not for ru / ko / zh), subtitle 13 px,
   TAB_TOP 88. W.Heading = a slim 14 px line (no picture; p.headingIcon brings it back). Setting rows: faint white
   .025 wash, label at 10, controls at -10 (long-label limits 12 px less). MiniDrop with no value shows a grey
   "Pick one..." (was "nil"); the Profile dropdown starts on C.global.profile when that is a saved profile.
   Dark previews, fourth time (8 Nov, user screenshot of the cast bar preview: "STILL DARK PLEASE FIX THIS ALL
   PREVIEWS"). Keeping pfUI's backdrop FRAME one level under its bar (KeepUnder, P.Raise) passed in the mock but
   not in game. W.Underlay(f) (octo-widgets): the backdrop's fill + 1 px edges as textures on f's PARENT (always
   under its children), f.backdrop alpha 0, colours / visibility copied each frame (pfUI recolours borders). Used
   by the cast bar preview (bar, icon), plate samples (P.Raise walk), action bar samples (4), the minimap's bar
   samples and the unit frame page's cast bar sample. NOT the minimap's outer border frame (its fill would cover
   the map). Test: cast bar preview backdrops alpha 0 with 5 underlay textures.
   Tidy-up after EllesmereUI's Nameplates page (8 Nov, NOT seen in game; user: "how messey the options look ...
   overhaul it and make it more prof"). Shared: W.HowTo = one centred grey line (first three hints) + an accent "?"
   with all of them in a tooltip, no box / accent edge (band BACKGROUND + BORDER textures hidden); tabs step down
   15 -> 12 px with less padding to stay on one row (LayoutTabs), the tab row has the full width and Find moved
   into the header under Window Scale (230 wide); the pfUI Octo / Blizzard strip has no box. Nameplates: the
   legend is centred; the status line only says what needs you (no plates, SuperWoW / UnitXP missing). Left as is:
   the four buttons under the preview and the preview grid (C.plates.previewgrid, default "1", user's own toggle).
   Then (user: "Small text links"): W.Links(p, list) in octo-options = W.Buttons' list as a centred row of 12 px
   words in their role colours, "-" between, accent underline while `on`, white on hover, repainted every .25 s.
   The nameplate preview's Reset everything / Put parts back / Test on real nameplates / Grid use it.
   Action Bars like EllesmereUI's (8 Nov, NOT seen in game; user: "match ours to this no need for our big looks
   boxes ... the preview box look like in the first SS"). actionbar-options AB.BarRow(p) = the General and Bars
   pages' pin: a key button (Key Map) + a 260 px bar picker (TAB.cur, AB.ORDER / AB.NAMES) centred, then that
   bar's shown buttons in one centred row, 44 px, in the look (AB.Zoom / Draw / Slot, W.Underlay), the real key
   text; click = Bars page, Shift + wheel = icon size; refreshed every .5 s. The Buttons page keeps the small
   screen + sample button (Preview). The 14 look tiles (Looks) are gone: a "Look" dropdown (LookDrop, "Your own
   mix" when changed) heads the Look card (was "Look colours"); Find's "Look: <name>" entries point at it.
25. Quality of Life section + Raid Tools (8 Nov 2026, NOT seen in game; NEW FILES = full client restart; user with
   EllesmereUI's QoL page: "a QoL section ... adding all of our QoL into one page ... raid markers auto loot
   everything in here"). O.NAV "Quality of Life" (General heading, after Blizzard UI) = qol-options.lua's pages +
   the Auto Loot page (its own sidebar entry is gone). modules/qol-options.lua: QoL (vendor and loot, map and
   tooltips, screen and messages - the same C.* keys as pfUI's own pages, a change marks reload; Helpers = the
   switch-less modules via O.ModuleSwitch: autoshift, feigndeath, itemclick, mouseover, farmmode, afkcam,
   chatcopy, whisperproxy, socialmod, macrotweak), Raid Tools (C.raidtools show / collapsed / scale, Show it now,
   Move it; WeirdUtils' marker bar keys when C.weirdutils exists), Screenshots (C.screenshot.*).
   modules/raidtools.lua (pfUI.raidtools, frame pfRaidTools, a layout mode box): Ready Check (DoReadyCheck, lead or
   assist), Convert to Raid, Disband (asks; UninviteByName everyone, LeaveParty), pull countdown 3 / 5 / 10 / Stop
   (one line a second to RAID_WARNING with assist, else RAID / PARTY, else own chat), the 8 target markers + clear
   (SetRaidTarget, click again = off), fold button. C.raidtools.show = lead (default) | group | raid | always | never.
   1.12 has no world markers or role check. Tests: QoL tabs (QoL, Raid Tools, Screenshots, Auto Loot), pages
   build, the window exists; sidebar order test moved by one.
26. Sidebar like EllesmereUI's (8 Nov 2026, NOT seen in game; NEW TEXTURES = full client restart; user: "headers
   for each section. the icons on ours look childish ... icons ... which are just white and simple ... every page
   should be inline and match the look"). img\octo\icons\*.tga (move, key, profile, install, settings, power) are
   our own 64x64 white line glyphs, drawn by tools\mkicons.c (MinGW gcc ~/tools/winlibs: distance-based
   anti-aliased strokes, 32-bit TGA, shape in alpha). The four big entries use them (tinted .86); section rows are
   plain words indented 20 under 13 px accent headings in title case (h.pic hidden, O.ICONS kept for pages); the
   on / off marker is the power glyph tinted W.ROLE on / off. Pages: actionbar-options Grid() now makes W.Check /
   W.Color rows (two to a line, dimmed colours keep their tooltip note) instead of 4 columns of tick boxes;
   W.Toggles (Heading extras, Bags' bag ticks) = W.Check pill rows. Combat Text's event table keeps its columns.
   Tests: no section pictures, power glyphs, four glyph entries.
   Octo mark (same day; user: "this logo in the background looks nice we could add the octo label in the same
   way"): img\octo\icons\octomark.tga = our own octopus in a ring, 256x256 white line art from tools\mkmark.c.
   O.mark = a BACKGROUND texture of O.content (under every card / control / preview), 380 px, centred, alpha .07;
   B.Store().mark == false hides it (Settings > Scale, profiles and look > Options window, O.PaintMark). Card and
   pin panels (W.Panel) went from .85 to .72 so it shows faintly through them.
27. Consumables tracker (11 Nov 2026, NOT seen in game; NEW FILES = full client restart; Wolfahrt on Discord: "track
   consumes ... pick from the existing OctoWoW consumes, by character like ... gear ... alert when one is missing or
   expiring soon and maybe an option to reapply it"). modules/consumes.lua (`pfUI.consumes` = CS, module "consumes",
   O.ModuleSwitch / power dot): C.consumes.lists = { { name, raid / dungeon / bg / arena / world "1"|"0", spec
   (C.gear.specs slot), layout (L.NAMES), items = { { item, name, buff, kind buff|weapon, hand "16"|"17", cat, on,
   learned } } } }, per character; CS.Active() = first list that fits pfUI.context.Zone() + spec + layout. CS.CATALOG
   (92 items: flasks, elixirs incl. the server's own, Zanza, Blasted Lands, juju, food, drinks, scrolls, protection
   potions, oils / stones / poisons): item ids from pfQuest's item names (items.lua + items-turtle.lua), buff names
   checked against patch-O Spell.dbc (aura spells of that name; Greater Nature Protection's buff is "Nature
   Protection " with a trailing space in the DBC - names are compared trimmed and lower case; Elixir of Greater Frost /
   Arcane Power have no aura of their own name, so their buff is a guess the learner fixes). Food = "Well Fed".
   Buffs: C_UnitAuras.UnitAura first (name + expiry), else GetPlayerBuff / GetPlayerBuffTimeLeft + libtipscan name
   (cached per bid:texture until PLAYER_AURAS_CHANGED); weapons: GetWeaponEnchantInfo, any temp enchant on the hand
   counts, off hand left out with no off-hand item. States missing / low (< C.consumes.warn / warnweapon minutes) / ok.
   Learning: after an item of the list is used (our click / key, or the game's UseContainerItem, wrapped) the first new
   buff within 40 s that is not Food / Drink becomes its buff (chat line, "learned" on the page). Alerts once per change
   (centre text, chat, RaidWarning / MapPing sound; quiet in combat = said when it ends; again every N min); CS.last
   forgets items whose list stops applying, so entering a raid says them again. Bar pfConsumes (layout mode box,
   samples while it is open): red edge + red icon (pulse) = missing, gold + timer = low, red 0 = none in bags;
   click = CS.Use (UseContainerItem; oils then PickupInventoryItem(hand)), right-click = options. Never used while a
   vendor / bank / trade / mail / auction frame is open (the click would sell or move it) or dead; food not in combat.
   Bindings.xml PFCONSUMENEXT = CS.UseNext (first missing, then soonest running out). NO automatic reapply on purpose
   (items used without a key press = botting; also UseContainerItem from an OnUpdate is not something to rely on).
   Drop box: ClassicAPI GetCursorInfo, else the last PickupContainerItem (wrapped). /consumes [check|next|add <name>].
   modules/consumes-options.lua: section "Consumables" (O.NAV after Gear, Combat & Items): Tracker (preview pin with
   the live state line, Lists, When this list is on, Items on <list> rows with Up / switch / X / hand / Buff..., Add
   items: catalogue LongMenu, bag menu (items with a Use: line), drop box, name or ID) and Bar and alerts (Warnings,
   The bar, Putting them on again = W.KeyBind PFCONSUMENEXT). Tests: tests\consumes.lua. Unverified in game: the
   ClassicAPI aura returns, GetWeaponEnchantInfo times, SetHyperlink on items the client has not seen, the
   UseContainerItem / PickupContainerItem wraps next to other bag add-ons, every catalogue buff name on this server.
   Joined items (15 Nov 2026, NOT seen in game; Wolfahrt: "fusion consumables that provides the same buff", +20 str
   foods, Blackroot Brew / Winterfall Firewater): an entry's e.alts = { { item, name, buff, learned, cat } }. CS.Options(e)
   = entry + alts; State = any of their buffs (longest), CS.Total = bags of all, CS.Pick = first one carried (icon,
   use, learning). CS.Has returns index + the entry or alt. Catalogue 5th field = CS.SAME key (str20, ap35): CS.Add joins
   such an item to the entry already on the list (third return = host). CS.Join(list, i, j) / CS.Split(list, i, k);
   Tracker rows: "Join..." menu, "or <item>" sub-rows with Split. Blackroot Brew (42014) / Spicy Beef Burrito (51267)
   ids from pfQuest; Blackroot Brew's buff name is a guess the learner fixes; the stats are Wolfahrt's word.
28. Cooldown bars (15 Nov 2026, seen working in game the same day: bars, right-click menu, Add buttons, glows,
   animations; user with EllesmereUI's Cooldown Manager - its licence reserves all rights: feature list only).
   modules/cdm.lua (`pfUI.cdm` = CDM, module "cdm", /cdm, frames pfCDM1..6 = layout mode boxes) and
   modules/cdm-options.lua (`pfUI.cdmOptions` = CP; section "Cooldowns" after Consumables, page cdmbars).
   C.cdm.bars[i] = { name, auto short|long|all|none (3 min line), sort, size, spacing, per, vertical, center, alpha,
   show, click, bg, spells = { { name, kind spell|item|aura, auto, + the icon's own options } } }; C.cdm.removed /
   known (cooldown lengths learnt) / maxc (most stacks seen). CDM.ScanBook (highest rank, no passives, length from
   the tooltip via CDM.ParseCD or learnt from a running cooldown) -> CDM.Fill puts new spells on the first bar that
   takes their length, sorted by length. Times shown are always GetSpellCooldown's (live, talents included).
   CDM.SPEC = ONE list of per-icon options behind both the right-click menu (CP.OpenMenu / CP.MenuLines: main panel
   + sub panel, picks apply at once, lines in EllesmereUI's order, ours after a rule with `extra`) and the "picked
   icon" card. CDM.Get(e, key) = the entry's choice or the default. Glows (CDM.GLOWLIST, 12) and animations
   (CDM.LOOPS per state, CDM.SHOTS when it comes ready) are drawn every frame by CDM.Animate from what CDM.Paint
   decided (b.lit, b.animLoop, b.animShot / shotAt); Layout stores b.host / bx / by / bsize so an icon moves back.
   Proc glow / "usable now" = CDM.Usable (ClassicAPI C_Spell.IsSpellUsable, else the action button with the
   spell's texture). kind "aura" = an effect followed by name alone (item procs), hidden until up.
   W.Menu / W.LongMenu return their menu HIDDEN: call :Show() (CP.Pop) - the Add buttons "did nothing" at first.
   Left out: anchor to cursor, custom icon shapes, drag-to-reorder. Tests: tests\cdm.lua.
29. Flight timer (15 Nov 2026, NOT seen in game; NEW FILES = full client restart; user's screenshot of another
   client's bar: "yes build it all"). modules/flight.lua (`pfUI.flight` = FL, frame pfFlightBar, /flight) and
   modules/flight-options.lua (page "flight" = tab "Flight Timer" under Quality of Life). TakeTaxiNode is wrapped
   (FL.Capture -> FL.Plan(slot) while the map is open): ClassicAPI C_TaxiMap.GetTaxiRoute + GetTaxiPaths +
   GetTaxiPathWaypoints = names, each stop's place, the path's length (32 yd/s, FL.Cut = learnt corner-cut share
   for chains) and your place on it from UnitPosition (FL.Along tries both x / y orders); plain 1.12 =
   GetNumRoutes / TaxiGetDestX,Y matched to TaxiNodePosition, time a guess from pfUI_cache.flightrate until flown.
   FL.Tick: pending -> FL.Start when UnitOnTaxi, FL.Land times it into pfUI_cache.flighttimes["From>To"] (dropped
   when far off the expected time) and tells guild / group (prefix pfFT); pfUI_cache.flightnow + time() carry a
   flight over a /reload. FL.NewBar / FL.Paint(bar, view) are shared by the screen bar and the preview.
   Landing early at a stop is NOT possible: no client call for it (checked WoW.exe, ClassicAPI, SuperWoW, nampower).
   Icons checked in the MPQs: INV_Feather_01, Ability_Mount_Gryphon_01, TaxiFrame UI-Taxi-Icon-White exist;
   Ability_Mount_Wyvern_01 does not. Tests: tests\flight.lua.
30. Boats, zeppelins and the tram on the world map (15 Nov 2026, NOT seen in game; NEW FILES = full client restart).
   modules/transports.lua (`pfUI.transports` = TR, /transports on|off|forget) + transports-data.lua (14 routes from
   patch-5 TaxiPathNode.dbc, flag 2 = dock with its delay, map change = jump; WorldMapArea boxes). Time = route
   length / speed (30 yd/s until a watch of 8 s+ measures it) + dock waits; ClassicAPI ClosestGameObjectPosition on
   TR.OBJECTS seen MOVING fixes the loop start (pfUI_cache.transports, time() based), shared as "S|route|loop s|age|
   speed" (prefix pfOctoTR, "Q" asks). Deeprun Tram (TransportAnimation.dbc: 143.3 s loop, 13 s at each end): door
   icons on Stormwind / Ironforge maps (spot learnt from UnitPosition just before going in), a line at the top of the
   screen inside, departures seen leaving your platform time it ("T|city|since|gap"). Icons = white glyph on a dark
   disc + coloured ring (tools\mktransport.c -> img\transports), 34 px zone / 28 px continent. Switch: QoL > Map and
   tooltips (C.appearance.worldmap.transports). Not on the whole-world view (no coordinates for it). Tests: tests\transports.lua.
   Timing by hand (16 Nov 2026, NOT seen in game; user: zeppelins keep "loosing timing", time lost docked). The
   length / speed + DBC wait guess runs short (they slow into docks, real waits differ) and slips every loop.
   TR.Mark(r, dock, "arrive" | "leave"): puts it there exactly; arrive then leave the same visit = e.wait[d] (used
   by TR.Build instead of the DBC delay); the same mark 1-4 loops later = e.period -> TR.Retime sets the speed so the
   loop is exactly that long; TR.Timed routes ignore the short speed watches. Marks from: click a map icon (W.Menu
   "Just arrived at / Just left <dock>", Forget its timing), /transports arrived | left (nearest dock, 150 yd), and
   the object watch (still -> moving at a dock = left, moving -> still = arrived). Shared as "P^id^period^d:wait,..."
   (own timings only; taken unless you timed it yourself, e.periodFrom).
30. Auction house, phase 1 (15 Nov 2026, NOT seen in game; NEW FILES = full client restart; user with aux-addon.zip
   and AuctionQueryThrottle: "merge them ... make this AH the best ever", then chose "write our own" - aux (shirsig)
   has no licence, so its feature list only; AuctionQueryThrottle is a GPL-3 DLL that lifts the client's 5 s wait
   between searches: nothing to merge in Lua, tools\install_dlls.ps1 fetches it; the separate "Octo DLL Installer"
   add-on's list was NOT updated). modules/auction.lua (`pfUI.auction` = AH, module "auction"): AH.Search(q, onPage,
   onDone) pages a query as fast as CanSendAuctionQuery allows into AH.rows (row.unit = buyout each, row.next = what
   a bid costs); history pfUI_cache.auction["Realm-Faction"].h[key] = { day, min, days } (one low a day, AH.Value =
   the middle), .p[key] = last asked prices, .recent; AH.Buy finds the row again by what it is (AH.Find / AH.Same)
   and fetches its page first when the client holds another (AH.fetch); AH.Post = a queue that splits / joins bag
   stacks to the asked size (AH.PostTick); AH.Owned / Bids / Cancel. At AUCTION_HOUSE_SHOW the game's AuctionFrame
   loses its own opening and its OnHide (TameBlizzard) and is hidden for 1.5 s (AH.hideGame; the "Game window"
   button brings it back); ours stands aside while aux / Auctionator / Auctioneer is loaded (AH.Other).
   modules/auction-window.lua: frame pfAuction (Esc closes = CloseAuctionHouse), tabs Browse / Sell / My auctions /
   My bids on one list widget (NewList: sort by column, wheel, Shift-click links); Alt-click = buyout, Ctrl-click =
   bid. modules/auction-options.lua: section "Auctions" after Consumables (O.ModuleSwitch "auction": off = neither
   engine nor window is made). Sidebar rows may now shrink to 13 px (22 sections at a 600 px window).
   Next (not built): saved searches / filter language, tooltip prices, scan-all snapshot, disenchant and vendor
   values, undercut check of your own auctions, bag clicks into the Sell tab, deposit shown. Tests: tests\auction.lua.
   Phase 2 (15 Nov 2026, NOT seen in game; phase 1's window and searching confirmed in game the same day): AH.ParseQuery
   (text, base) = "name/word/word; name/word" (exact, usable, uncommon / rare / epic, 20-30, max 1g 20s, a kind of item);
   AH.Search's 4th argument = more queries run after the first into the same list (row.q = the query a row came
   from, used to fetch its page again); q.silent = "Read every auction" (prices noted, nothing listed); saved
   searches in Store().saved (UI.SearchMenu / SearchPick, one menu with recent); AH.Vendor (pfSellData) and
   AH.Deposit (5% per 2 h: an "about" figure); AH.LowestOther + UI.CheckUndercuts on My auctions (one exact search
   per item up, red = undercut); AH.TooltipLine via a frame shown with GameTooltip (libtooltip, as sellvalue.lua);
   UseContainerItem wrapped: right-click a bag item while the window is up = UI.SellKey (C.auction.bagclick).
   Still not built: disenchant values, a scan snapshot to browse offline, auto-buy rules.
   Phase 3 (16 Nov 2026, NOT seen in game; NEW FILE auction-ledger.lua = full client restart; Bread on Discord:
   "a ledger for real-time sales", with Midas - MIT, Classic Era only, so written for 1.12 from its feature list).
   modules/auction-ledger.lua (AH.ledger = L, module "auction-ledger", loaded between the engine and the window):
   L.System reads the game's own lines (ERR_AUCTION_SOLD_S / WON_S / EXPIRED_S / OUTBID_S / REMOVED_S via L.LINES)
   -> L.Add(kind, name, count, copper, est) into Store().ledger; a sale is priced from Store().mine (L.Snapshot of
   the owner list + AH.onPosted; the cheapest of that name leaves first) less the 5% cut, marked est until
   L.ReadMail finds the invoice (GetInboxInvoiceInfo: bid + deposit - cut; a mail is known again by kind, name, bid
   and its expiry within 5 min, Store().mail); L.Toast = centre text + chat + LOOTWINDOWCOINSOUND. AH.onBought:
   buyouts exact at once, bids kept in Store().bids for the "won" line. L.DealFilter(pct, profit, days) /
   L.FindDeals; L.Worth (gold + bags at AH.Value or vendor + what is up less the cut); L.PriceLine; price sharing:
   AH.Record is wrapped - a new low of today from your own search waits in L.out and goes to guild / group every
   1.5 s (prefix pfAP, "Realm-Faction|day|key=copper,..."), L.Receive records others' without sending them on.
   Window: 960 wide, tabs Browse / Deals / Sell / My auctions / My bids / Ledger; UI.NewChart on the Sell tab (a bar
   per day seen, the usual price as a line); right-click a Browse / Deals row = the price line into chat.
   Still not built: disenchant values, auto-buy rules, a watchlist, net worth over time. Tests: tests\auction-ledger.lua.
   Phase 4 (16 Nov 2026, NOT seen in game; user with Auctionator - All Rights Reserved, ideas only: "i like the shopping
   lists ... ours is a bit plain ... PROFESSIONAL"). Name suggestions under the Browse box (AH.Names / AH.Complete from
   pfDB items, seen-on-the-AH first; UI.Suggest / TakeSuggest / NamePart; Tab or arrows + Enter) - seen working in
   game. Shopping lists: Store().lists = { { name, terms } }, AH.ListNew / ListAdd / ListExport ("Name^term^term") /
   ListImport / SearchList (every term's queries in one queued search), AH.Group(rows) = one line an item (count up,
   auctions, cheapest each); tab "Shopping" (UI.PaintShop): lists, the picked list's searches, folded results (click
   one = UI.only on Browse); the Saved menu's "Add to list". Look: window 1000 x 610, rows 20 px with zebra, accent
   column heads + rule, a Stack column (a list's first column with a 5th field: r.stack; "Have" for bags), time left
   coloured (UI.Left), your own name green (UI.Seller), Role(button, go | buy | danger). Tooltip: "Cheapest today"
   under "Auction:" when it differs from the usual price.
- DoT Tracker (16 Nov 2026, NOT seen in game; user: merge Cursive-Raid into pfUI "better faster stronger use any DLLs
  ... enabled/disabled inside pfUI ... its own section on the left called DoT Tracker", then screenshots of Cursive's six
  tabs: "these should still be there"). Cursive-Raid is MIT (Kirchlive / Teto, after Shagu): its spell tables become
  modules\dots-data.lua via tools\Make-DotsData.ps1 (reads ..\Cursive-Raid), its sounds + stripe texture are img\dots.
  modules\dots.lua (module "dots", pfUI.dots, frame pfDotTracker = layout-mode box): rows of mobs (mark, health bar,
  name, hp %, armour, icons). Timers: ClassicAPI C_UnitAuras.GetUnitAuras(guid,"HARMFUL") expirationTime + sourceGUID
  (mine = my GUID), else SuperWoW UnitDebuff(guid) + UNIT_CASTEVENT casts + data durations (Guess), else target only via
  libdebuff (key "target", D.Plain). Mobs from target / mouseover / nameplates / UNIT_COMBAT / casts / raidNtarget;
  evicted when dead, gone, 300 yd. D.Scan reads auras only for the rows shown. Icon groups ownclass / ownraid /
  otherclass / otherraid (D.CatOf) in order1-4 + an otherside group; borders per group; raid order C.dots.raidorder.
  /dot cast|target <spell>[|marks|hp|lowhp][|refresh=,minhp=,range=,ooc] (D.Pick / D.Cast, CastSpellByName(spell, guid)),
  /cursive alias while Cursive is not loaded. Profiles per account pfUI_cache.dotprofiles, export text
  "pfUI-DoTTracker-1" key=value lines (D.Profiles), 7 ready-made looks. Options dots-options.lua: General / Raid / Class /
  Display / Filter / Profiles (Cursive's tabs), live preview on General + Display. Section power dot = O.POWERMOD.
  Tests: tests\dots.lua. Unverified: GetUnitAuras taking a raw GUID, SuperWoW UnitResistance(guid, 0) / SetRaidTarget(guid),
  CreateMacro args; not ported: Expose Armor combo-point guessing, Dark Harvest / Conflagrate timer rules (ClassicAPI's
  timers make them moot when it runs).
- OctoLazy (16 Nov 2026, NOT seen in game; NEW FILES = full client restart; user with _LazyPig: "copy it like for like
  add more rules and make it ALOT better ... full control over what we want to need and what we want to greed or pass",
  "call it octolazy in our tabs make it user friendly", "the dungeon option for example black morass should have full
  control of the rep items"). _LazyPig has no licence: written fresh from its feature list. modules\octolazy.lua (module
  "octolazy", pfUI.octolazy = LZ, frame pfOctoLazy; stands aside when _LazyPig is loaded, LZ.Other / LZ.aside).
  Roll rules C.octolazy.rolllist = { { on, act = need|greed|pass|ask, where = any|raid|dungeon|instance|world,
  zone = "A, B" (LZ.ZoneOk, part of a name), name, rule (librules text), items } }, first match wins (LZ.Decide);
  each rep item its own default rule (ZG bijous, ZG coins, Black Morass sand, Necrotic Runes, AQ idols, shards).
  needsafe (Need -> Greed when not Usable()), rollmax quality, rolldelay (LZ.pending), Shift at the roll = mine,
  CONFIRM_LOOT_ROLL answered only for our rolls (LZ.mine), Ctrl+Alt rolls open greens (LZ.GreenKey), LZ.history.
  librules gained Usable() (red tooltip line, scanner Color; roll items via SetLootRollItem when info.roll), Known(),
  Upgrade() (R.SLOTS, ilvl with ClassicAPI else required level), Owned(n), Zone(), Instance(), InRaid(), InGroup(), Class().
  Also: invites (guild / friends / anyone / decline others / not in BG), guild invites, summons + BG entry (now / wait /
  late, LZ.WHEN), rez (instances or anywhere, not from someone in combat), duels (Shift bypass, friends allowed), BG
  leave / release / queue at battle master / announce / shared-quest decline (UnitIsPlayer("npc")), flag carriers from
  CHAT_MSG_BG_SYSTEM_* (LZ.efc / LZ.fc), gossip skip by kind (Ctrl = show menu, binder never) + own lines (gtext),
  quests (off / Shift / always; done first, then new, last one per NPC repeated, reward by sell value), right-click to
  trade / Blizzard mail (pfUI's mail window goes first), Shift+right-click split window pfOctoLazySplit (LZ.Split /
  SplitTick, C_Container.MoveItem when there), chat (others' green/blue roll lines, junk loot, money, World muted by
  place) via a ChatFrame_OnEvent wrapper, Salvation off (always / tank), camera distance, key combos, bindings PFLAZY*.
  /lazy, /octolazy (/lp while _LazyPig is absent). Options octolazy-options.lua: section "OctoLazy" (after Questing),
  tabs Loot rolls (lzrolls) / Groups / Battlegrounds / NPCs & quests / Bags, chat & more; a rule's "Matches" dropdown
  fills its text rule (KINDS), "Only in" + "Add a dungeon" (LZ.ZONES). Tests: tests\octolazy.lua. Not taken: ".save"
  (would be said aloud where the server lacks it), nameplate rules (pfUI's own). Unverified: CONFIRM_LOOT_ROLL /
  LOOT_BIND_CONFIRM event names, GetLootRollItemID, IsEquippedItemType, Turtle zone names in LZ.ZONES.
- game-icons crests (16 Nov 2026, NOT seen in game; NEW FILES = full client restart; user: "Download about 100 icons
  and put them in tidy the best rated ones that look good put if there are any raid markers also"). 106 icons from
  game-icons.net (CC BY 3.0; authors credited on the Art page and in tools\gameicons\list.txt), sources in
  tools\gameicons\*.png (512 px white on black, https://game-icons.net/icons/ffffff/000000/1x1/<author>/<icon>.png).
  tools\MakeIconArt.ps1: picture -> 256 grid mask -> signed distance field (Felzenszwalb EDT) -> MakeMarkArt's metal
  lighting. Writes img\elite\gi\<id>-elite|rare|boss.tga (64 px gold / silver / red), img\plates\gi\<id>.tga (32 px chrome,
  tinted on plates), img\marks\emblems.tga + fantasy.tga (raid mark sheets, list groups marks1 / marks2), and
  modules\art-icons.lua (GENERATED: pfUI.artIcons, loaded before art.lua). art.lua: A.ELITE gains key "gi-<id>" with group,
  A.GROUPS, A.ICONSQ, A.Crest -> path, w, h (icons 32 x 32, drawn 46 x 23), A.PlateArt; C.art.elitesize scales the crest
  (unitframes-octo). plates.lua P.MARKART gains every icon before "None". Art page: preview of the picked crest + a grid by
  group (click to pick), size slider, credits. Dropped: skoll rank-1..3 (hollow outlines). Tests: tests\art.lua.
- Performance (16 Nov 2026, NOT seen in game; NEW FILES = full client restart; user: "optimize this addon ... it should not
  stutter in any raids ... use DLLs where needed"). modules\perf.lua (pfUI.perf = PF, frame pfOctoPerf, /pfperf):
  Lua 5.0 GC held in fights (PLAYER_REGEN_DISABLED: collectgarbage(gcinfo() + C.perf.gcextra MB)), full collectgarbage()
  2 s after the fight (out of combat) and 1 s after a loading screen (PF.last = why / freed / ms). Raid graphics PF.FX
  (ffxGlow, weatherDensity, particleDensity 0.4, showfootprintparticles, farclip only lowered) inside raids / instances,
  the player's values in pfUI_cache.perfsaved, put back outside. Measuring: ClassicAPI GetAddOnCPUUsage / GetFrameCPUUsage
  / EnumerateFrames with CVar scriptProfile (PF.SetProfiling reloads); while it is on, CreateFrame is wrapped at file load
  and frames made during a module's start get PF.tags[f] = module (pfUI.loading, set in pfUI.lua Start). Options:
  Settings > Performance (perf-options.lua, key stperf). Also: api RunOOC's frame sleeps when its queue is empty.
  Checked and already fine: libcast's combat log parsing off with SuperWoW (superwow.lua), unit frames' RegisterUnitEvent,
  heal prediction 20/s, plates' calm throttle, plate scan only on new children, bubbles/raid layout one-shots, cooldown
  text .1 s. Not used: weirdutils weirdperformance (froze loading, 29 Oct); PerfBoost DLL (gitea avitasia/perf_boost) is
  only named on the page - the user installs DLLs. Tests: tests\perf.lua.
- Combat text overhaul, part 1 (16 Nov 2026, NOT seen in game; user: "more options more styles more animations ... easier
  to understand ... crits should be merged into the tab ... extra smooth"). Ideas from MSBT / SCT / NameplateSCT /
  ClassicFCT feature lists only. sct-engine.lua: 8 new movements (float, rocket, drop, boomerang, orbit, pendulum,
  scatter, helix; CT.AIM + CT.RANDOM_POOL), 6 new crit entrances (elastic, punch, heartbeat, jiggle, throb, stamp) in
  CT.Entrance(cs, e) -> scale, shake (shared with sct-preview.lua), per area / plates `feel` (CT.FEELS steady | smooth |
  snappy | lazy, CT.Ease on the time; default steady = old look). Smoother: fade read once per text (o.fo), plate GUID
  checked 7x a second (o.guidAt), text re-sized only on a real size change. Options: the Crits page is gone (5 pages):
  CritCards(p, T, plate, sample) = "Crits" + "Crits: own time and travel" on each Scroll areas tab and on Nameplates
  (Your text tab); CritLookCards = General's "Crits everywhere" (Loud / Clean / Blizzard / Springy + crit look + big
  messages). 11 looks (LOOKS 7th field = tooltip; every look sets feel). Tests in tests\sct.lua.
  Part 2 (same day; user: "it should be clear if we have name plate or scrolling enabled or a mixture"): sct-options
  CT.Usage() (place -> kinds of message switched on), CT.Setup() plates | mix | screen | own and CT.SetSetup (damage
  DMG + your heals HEALS moved; other plate messages go back to their default area; used areas switched on).
  SetupButtons (lit = in use) on General ("1. Where your numbers go" + a what-goes-where list; cards numbered 1-4),
  Nameplates (in use / not in use line first) and Messages; scroll area tabs show "Incoming 14" or grey, with an
  in use / not in use / switched off line. The old AllOut buttons are gone.
- OctoRinse (17 Nov 2026, NOT seen in game; NEW FILES = full client restart; user: UpsiRinse "FULLY implement it into
  pfUI keeping all the settings ... classicAPI or any DLL ... all boss lists ... ignore a spell on the boss list ... only for
  that boss ... wont affect PvP ... dont generalise spells", sidebar top of Combat & Items, featured like OctoDoTs, page
  "its own clean layout", "all options where you want it enabled", "use art"). UpsiRinse (..\UpsiRinse, MIT: Otari's Rinse
  + Upsilon's encounter browser) rebuilt: modules\rinse-data.lua = its EncounterDB.lua unchanged (pfUI.rinseData.zones);
  modules\rinse.lua (module "rinse", pfUI.rinse = R, bar pfRinse = layout-mode box, /orinse, /rinse + Rinse() while
  UpsiRinse is not loaded, bindings PFRINSE / PFRINSEBOSSES / PFRINSEOPTIONS); modules\rinse-options.lua (section
  "OctoRinse": General, Boss lists, Everywhere, Players). Rules: C.rinse.black / hide / priority / prioclass / hideclass =
  "Everywhere" (UpsiRinse's global lists; hide also takes a school name); C.rinse.boss["<zone>^<boss>"][spell] = { b, h,
  p, pc = {CLASS}, hc = {CLASS} } count ONLY while that key is in R.active (R.UpdateActive: boss / R.ALIAS names seen
  hostile + in combat via target / mouseover / focus / raidNtarget / aura casters, in one of the zone's GetRealZoneText
  names; stays on while you stay in combat, 8 s after; "Trash & Adds" / "* Wing Trash" = in that zone while no boss of it
  is on; World Bosses = any zone). Key separator "^" (never "|": edit boxes eat it). R.Seed puts UpsiRinse's shipped
  defaults on the bosses that list them (Wyvern Sting -> Huhuran, Mutating Injection -> Grobbulus), the rest Everywhere;
  R.Import copies RINSE_CONFIG / RINSE_CHAR_CONFIG / RINSE_ENCOUNTERS once (boss debuffs onto their bosses) when UpsiRinse
  is loaded, then ours stands aside (R.aside) and asks to DisableAddOn it. Learned debuffs + icons per account:
  pfUI_cache.rinselearned / rinseicons. Instant: UNIT_AURA -> rescan next frame (<= 20/s), else every .25 s. Debuffs from
  ClassicAPI C_UnitAuras.UnitAura (school + caster, > 16 debuffs), else SuperWoW UnitDebuff spell id, else tooltip; range
  UnitXP -> ClassicAPI IsSpellInRange -> libclient.Distance (33) -> CheckInteractDistance; LOS UnitXP / ClassicAPI; cast
  SuperWoW CastSpellByName(spell, unit) -> ClassicAPI C_Spell.CastAtUnit(spell, unit) (args unverified, pcall) -> target
  swap. Where it runs: C.rinse.inraid / indungeon / inbg / inarena / inworld via pfUI.context.Zone(). Boss browser: zone
  icons + loading-screen banners (RO.ZONEART, names checked in the listfile), pills Skip school / Hide / Cure first,
  Classes menu, "Everywhere" = UpsiRinse's "Unsorted" zone writing the global lists. Sidebar rows may now be 12 px
  (24 rows at 600 px). Tests: tests\rinse.lua. Unverified in game: all of it, the alias names, loading-screen crop.
- Memory ceiling (18 Nov 2026, NOT seen in game; NEW FILE pfquest\gcmid.lua = full client restart). Wolfahrt: #132 crash at
  a profile import's /reload and at logins; the user's own Errors\2026-11-18 10.30.58 Crash.txt is the same: DXVK's d3d9.dll
  memset writing near address 0 = an allocation that came back NULL - the game ran out of memory (WoW.exe is
  large-address-aware; dxvk.conf d3d9.maxAvailableMemory = 1024). pfUI + pfQuest ~290 MB of Lua; Lua 5.0 lets garbage
  reach twice the live heap, and perf.lua's fight hold added 150 MB on top. perf.lua PF.Steer (once a second, libclient.Every):
  threshold = live + C.perf.gcroom (64 MB) out of fights / gcextra in fights, never past C.perf.gcmax (600 MB; at it a
  clean-up runs at once, even in a fight); C.perf.gccap switches it off. Load peaks: pfquest\gcmid.lua (after the base
  database) and the end of pfquest\restore.lua call collectgarbage() - both written by tools\Sync-pfQuest.ps1.
  PFUI_MEMPROF=1 makes tests\run.lua print each file's / module start's memory (pfQuest's db is not loaded there).
- Move anything (18 Nov 2026, NOT seen in game; NEW FILES modules\movers.lua + movers-options.lua = full client restart;
  Lo5t1ncyb3r asked for MoveAnything). movers.lua (pfUI.movers = MV): MV.BLIZZ (quest tracker, quest timers, BG score,
  raid warnings, error text, zone / subzone text, item link tooltip, follow text, GM ticket, zone map, capture bar) and
  picked frames (C.movers.picked) are always looked after (MV.mine: saved C.position put on via LoadMovable, opacity
  C.movers.alpha) but are in pfUI.movables - i.e. have layout-mode boxes - only while C.movers.show = "1" (user: "so the
  unlock mode doesn't get cluttered"); pfUI.unlock.AddBox / DropBox add / drop boxes live. UIParent_ManageFramePositions
  and UpdateUIPanelPositions are wrapped (MV.Wrap) so the game moving a frame / window is undone. Pick: MV.StartPick =
  GetMouseFocus walk to the first usable named frame, Enter / Up (parent) / Down / Esc; /moveany [name]. Game windows
  (MV.WINDOWS): Shift + drag (pfUI.api.DragStart, never StartMoving) -> C.movers.win[name] {x, y} TOPLEFT on UIParent
  BOTTOMLEFT, put on at OnShow and after UpdateUIPanelPositions (C.movers.windows). Right-click on their boxes opens
  Settings > Move anything (GetConfigTable fallback). DurabilityFrame left out (skin.lua makes its SetPoint a no-op).
  Layout mode top bar rebuilt the same day (user: "very clear and visible what things do ... fast to edit"): 880 x 40,
  groups with grey headings (Snapping, Grid, Move anything) and separators, tooltips on every control, the Move anything
  switch (green ON / grey OFF) + Pick a frame (dim while off), a line of the clicks under the bar (bar.keys).
  Tests: tests\movers.lua.
- OctoDoTs Target bar (18 Nov 2026, NOT seen in game; NEW FILE modules\dots-target.lua = full client restart; a druid
  friend: bleeds and DoTs on his target as a movable row of spell icons, pick what to track / ignore with icons, "a menu in
  Octo Dots at the top"). dots-target.lua (module "dots-target", pfUI.dotsTarget = TB = D.tbar, frame pfDotTargetBar =
  layout-mode box, right-click -> page "dottarget"): reads the target with OctoDoTs' own D.Read (ClassicAPI / SuperWoW /
  libdebuff) ten times a second, keeps a.kind == "mine"; C.dots.tb_* (off by default), per spell C.dots.tb_list[lower
  name] = track | ignore, icons of seen debuffs in C.dots.tb_seen (the picker's pictures; else the spell book's). Mode all
  (mine minus ignored) | list (tracked only); tracked-but-missing greyed at the end. Its page is registered before
  dots-options.lua, so it is OctoDoTs' first tab. Tests: tests\dots-target.lua.
- ClassicAPI damage meter as a source (18 Nov 2026, NOT seen in game; NEW FILE = full client restart). ClassicAPI 1.22
  (brues-code, docs/API.md "DamageMeter") counts damage / dps / healing / hps / interrupts / dispels / damage taken /
  deaths / enemy damage taken per session in the DLL (C_DamageMeter, Enum.DamageMeterType / SessionType, events
  DAMAGE_METER_*; cvar damageMeterEnabled per character, which also loads its own window ClassicAPI_DamageMeter, frame
  DamageMeter). modules/meters-capi.lua (M.capi = CA) wraps M.Rows: for segment "current" / "overall" and those displays
  the rows come from GetCombatSessionFromType (r.capi = the source; r.actor / r.foe = ours, so the breakdown still works);
  earlier fights and every other display are ours (the DLL cuts fights differently). Not while the test fight / bars run.
  C.meters.capi (default "1", set in the module) sets the cvar; C.meters.capiwindow "0" sets its window Hidden via
  DamageMeter:OnSystemSettingChange(DamageMeterSystemSetting.Visibility, Enum.DamageMeterVisibility.Hidden). M.Reset also
  calls ResetAllCombatSessions. /pfmetercheck [overall] = our totals vs the DLL's. Meters > Data card. Tests: tests\meterscapi.lua.
- OctoTotems (19 Nov 2026, NOT seen in game; NEW FILES = full client restart; user with Call of Elements 3.4.1 (sica42's
  fork, no licence: feature list only): "our own version ... its own page and preview all the options + more merge with the
  bulwark", "use dlls where we can"). NAMES: modules\octototems.lua (module "octototems", pfUI.octototems = TT, C.octototems,
  frames pfOctoTotems + pfOctoTotemFire/Earth/Water/Air). NEVER "totems": pfUI's own small totem bar is modules\totems.lua
  (pfUI.totems, C.totems, pfTotems) - on 19 Nov a Write first overwrote it (tests\octototems.lua now guards it).
  Data: modules\octototems-data.lua (pfUI.totemData) GENERATED by tools\Make-TotemData.ps1 from patch-O Spell.dbc (effects
  61-63 = 87..90 SUMMON_TOTEM_SLOT1-4 = fire / earth / water / air, family 160 = 11), durations per rank (Windfury rank 3 is
  90 s here). Active totems: TT.TotemInfo = libtotem's GetTotemInfo (ClassicAPI's real slots first), GetTotemTimeLeft; range
  = distance from the player's position when the slot's start changed (UnitPosition), else the totem's buff on you
  (TT.BUFF). Sets C.octototems.sets { name, t1-t4, order "2,1,3,4" }, TT.Needed / ThrowSet (one a press, nampower
  QueueSpellByName = all), PvP class sets (C.octototems.pvp[CLASS] = index), sets named like the target. TT.Watch alerts
  (warn1 / warn2 / expired / destroyed = slot gone with > 1.5 s left / range / all far -> recall), advisor (UnitDebuff type
  Poison / Disease, Tremor names by picture), shield / imbue reminders + button, smart heals (TT.Heal battle | best: lowest
  % member, smallest rank whose tooltip "X to Y" covers healcover % of the missing health; SuperWoW CastSpellByName(spell,
  unit)). Bars: TT.LayoutInto(frame, el, now, all, hover) shared by the real bars and the preview (TT.Preview with TT.fake =
  TT.Sample). Options octototems-options.lua: section "OctoTotems" (Combat & Items, after OctoDoTs): Bars, Sets, Timers &
  alerts, Smart heals, + the Earthen Bulwark page (bulwark-options.lua; C.bulwark.attach sticks pfBulwark under
  pfOctoTotems). Stands aside when CallOfElements is loaded (TT.aside); /totems, /coe without it. Bindings PFTOTEM*.
  Unverified in game: all of it, GetTotemInfo's name format (rank numerals stripped by pattern), QueueSpellByName with a
  "(Rank n)" name, the CooldownFrameTemplate on 1.12 buttons.
  Then (18-19 Nov, NOT seen in game): the source is OFF by default (C.meters.capi; switching ClassicAPI's meter on loads its
  window and the game crashed once in d3d9.dll while it loaded - reset once via capireset, cvar put back if we set it,
  capicvar). The Meters strip has a third choice (octo-options swap part.third, from BZ.S[id].third = { label, tip,
  shown, on, pick, off }): pfUI Octo / ClassicAPI / Blizzard. ClassicAPI = C.meters.mode "capi": our windows away
  (BZ.Set "blizz"), its window shown (its Visibility kept in C.meters.capivis while hidden), and the Windows page is
  MO.capiPage.Build: a preview drawn like its bars (Style / bar height / padding / text size / icons / class colour /
  opacity) and every DamageMeterSystemSetting via DamageMeter:OnSystemSettingChange (CA.Get / CA.Set), unlock, new
  window, reset, damageMeterResetOnNewInstance. modules/meters-hover.lua: M.HoverPanel(bar) = our bar hover as spell
  rows with pictures and class-coloured bars (plain GameTooltip only for the threat pull line). One chat line per
  character when ClassicAPI 1.22 is first seen (capitold).
- Demo mode, phase 1 (19 Nov 2026, NOT seen in game; NEW FILES modules\demo.lua + demo-options.lua = full client restart;
  user: "a full demo mode button ... under quality of life ... pvp demo raid demo 5man demo afk demo ... run full raid
  cycles until you quit it"). pfUI.demo = DM. The game cannot make units, so while a demo runs DM.Install puts answers
  for unit questions into pfUI.env (rawset; DM.saved keeps what was there, DM.Uninstall puts it back exactly): DM.ANS
  (one-unit: UnitName / UnitHealth / UnitDebuff / UnitCastingInfo ...), DM.TWO (UnitIsUnit / UnitCanAttack / UnitIsFriend /
  UnitReaction ...), DM.ROSTER (GetNumRaidMembers 40, GetNumPartyMembers 4, GetRaidRosterInfo; 1 = the real player).
  DM.Fake(token): raid2-40 made up (DM.MakeRaid: 39 raiders, two warrior tanks with marks), party1-4 = raid2-5,
  target / raidNtarget / partyNtarget = DM.boss, targettarget = the main tank; raid1 / player stay real. Only pfUI code
  sees it (_G is untouched). Frames are told through their own flags (update_base / update_aura / update_full, DM.Touch)
  and DM.Regroup (raid sort + UpdateVisibility). Script: DM.SetPhase trash -> boss (DM.BOSSES: abilities with timers,
  casts, debuffs by type cured after 3-7 s, raid warnings via RaidWarningFrame) -> ended (kill / wipe every C.demo.wipes
  bosses, a wipe retries the same boss) -> rest -> ...; DM.Step(dt) at 5 Hz x speed. Meter test fight (M.TestMode) and
  combat text test (CT.testUntil) join in. Bar pfDemoBar at the top: Pause, speed 0.5-4x, Next, Edit (O:Open("demo")),
  Stop; a real PLAYER_REGEN_DISABLED stops it; /demo [stop|next]. Page "Demo mode" (O.NAV group "Demo Mode", 4th tab of
  Quality of Life). Next phases: target dummy (rank stepping normal -> elite -> rare -> boss), dungeon, PvP / arena, AFK,
  showcase. Unverified in game: every part; ClassicAPI paths (C_UnitAuras, UnitGUID) ignore pretend units.
  Phase 2 (19 Nov 2026, NOT seen in game; the raid demo itself WAS seen working: 40 raid frames, boss + dragons on the
  target, raid warning, meters). Fixes from that screenshot: the target's health text said "0" (libhealth asks _G -
  pfUI.libhealth.GetUnitHealth is wrapped while a demo runs) and the threat window was empty (TH.Ask is a no-op during
  the demo; DM.Threat writes TH.list each step: tank on top, you climbing to ~98% every other 20 s). SendAddonMessage /
  SendChatMessage to RAID / PARTY / RAID_WARNING / BATTLEGROUND are dropped in pfUI.env while not really grouped.
  Target dummy demo (kind "dummy", DM.DUMMIES normal -> elite -> rare -> rare elite -> world boss, DM.RANKTIME 12 s, Next =
  next rank, never dies; only the target is pretend - no raid roster). Demo Mode is its own featured sidebar row under
  More, above Add-ons (O.NAV / NAVGROUPS / FEATURED; sidebar rows may now be 11 px); the QoL page has tiles to it.
  Phase 3 (19 Nov 2026, NOT seen in game; user: "do all the demos before we release"). DM.ROSTERS: raid / showcase = raid
  roster, dungeon / pvp = DM.PARTYROSTER (party1-4 made by DM.MakeParty: warrior tank, priest, mage, rogue; DM.offtank
  replaces the old raid3 fallback; ANS.UnitInRaid only with the raid roster), dummy / afk = none. Dungeon: phase "trash" =
  a pack (DM.PACKS, NextInPack: marked order, the cc mob polymorphed until last), DM.packsDone -> "boss" (DM.DBOSSES) ->
  rest; abilities with kick = true are interrupted 60% of the time 0.6 s in (party chat line, not in the raid). PvP:
  "trash" = an enemy player (DM.EnemyDef: class spells DM.ENEMY, other faction, PvP flag, no threat list), "ended" =
  killing blow + honour line, the dead return after 12 s, flag lines (DM.BGLINES) every 18-30 s - all via DM.Chat
  (AddMessage on DEFAULT_CHAT_FRAME in ChatTypeInfo colours; nothing is sent). AFK: pfAFKCam:start() + DM.afkNote on its
  overlay, pretend chat into its chat frame; SendChatMessage(.., "AFK") is dropped while kind == "afk" (the overlay's own
  click / key would mark you AFK), the screen closing ends the demo, Stop calls pfAFKCam:stop() (it shows UIParent again:
  tests must close it with cam:stop(), or UIParent stays hidden). Showcase: the raid demo + DM.SHOW captions every 9 s
  (bar.caption under the bar), each step's own test (R.Test, TH.Sample, P.Test, AB.Test, ST.Test, D.Test); Next = next
  caption. DM.KillTime per kind and phase; damage scales by the dps alive vs DM.dpsFull.
  Phase 4 (19-20 Nov 2026, NOT seen in game; user's dungeon run: "no party frames are showing up ... does the cooldown manager
  all feature this also ... make sure it is all cycling properly"). The empty party could NOT be reproduced in the test host
  (the user's WTF: party frames on, raidforgroup 0, hide_in_raid 1, positions half off the left edge): DM.Ensure now shows
  every frame DM.Expected() names (party / raid-for-party / raid / target) and, once 1.5 s in, says in chat which are still
  not on screen and why (DM.Why: switched off, hidden in raids, hidden parent, off the screen). DM.Cycle runs each module's
  own test (DM.TESTS plates / bars / swing / dots / dottarget / range per DM.CYCLES[kind]) again every DM.CYCLETIME 20 s and
  ends them at Stop; cdm.lua, octototems.lua and consumes.lua draw their layout-mode samples while DM.ShowSamples(). The
  user has CoolDownManager and OctoConsumes switched off - the Demo page lists switched-off modules. AFK without pfUI's
  afkcam (user's is off): DM.OwnAfk (pfDemoAfk on WorldFrame: gradients, clock, chat, camera turn, UIParent hidden; click /
  key ends it). Wipe slider label "Wipe every ... bosses" (its number box showed "sses"). tests\demo.lua runs every demo
  for 2 minutes at 4x and checks it keeps cycling.
  Phase 5 (20 Nov 2026, NOT seen in game; user: "the demo uses spells that are to your class also the procs ... a direct
  test to you"). DM.KITS[class] (hits with school / cooldown, dots, debuffs, heals, procs, reactive) -> DM.MakeKit (your
  spellbook's icons, the spells you know first, C.bars.glow_names joins reactive). DM.YouStep in every fight: GCD 1.5 s,
  missing DoT / debuff first, then a hit off cooldown, then the filler; healers heal a hurt raider half the time; melee
  swings; DoT ticks; a proc every 14-24 s, a reactive window every 10-16 s. Out: combat text via CT.EV:Fire (outSpell /
  outDot / outMelee / outHeal / buffGain / reactive; inSpell from raid-wide boss hits, inHeal from pretend healers) - the
  combat text's own test round is no longer used; your DoTs on DM.boss.debuffs (mine = true); env GetSpellCooldown /
  GetActionCooldown (by the action's texture -> kit.byTex), IsUsableAction (reactive), UnitBuff("player") (procs after
  your real buffs); DM.Poke fires the bars' own OnEvent (ACTIONBAR_UPDATE_COOLDOWN / _USABLE / PLAYER_AURAS_CHANGED) since
  the bars redraw only on events. DM.YourDots swaps D.FAKE / TB.FAKE for your DoTs, DM.YourMeters puts your name + kit into
  your class's row of the meters' test fight (M.test.ROSTER; M.testSeg rebuilt) - both put back at Stop.
- Monitor Hz, Linux mode, PerfBoost (20 Nov 2026, NOT seen in game; user: "optimizes the UI for linux ... using DLLS
  everywhere" + "a hz option ... optimize the hidden settings"). In perf.lua / perf-options.lua (Settings > Performance,
  cards Your monitor / Playing on Linux / Fewer far-away players). Facts checked in WoW.exe: gxRefresh, gxVSync,
  gxTripleBuffer, gxFixLag, gxCursor, gxWindow, RestartGx(), GetRefreshRates() exist; NO maxFPS CVar (1.12 cannot cap
  frames), ClassicAPI's only framerate call is SetMaxAnimFramerate (its animations, default 30; the "Usage:
  SetMaxFramerate" string in the DLL is that function's message, no global of that name). So the cap is DXVK's:
  PF.CapLines -> DXVK_FRAME_RATE / dxvk.conf d3d9.maxFrameRate (copied with libclient.Copy; C.perf.vrr = 3 under).
  PF.GxChange(list, what): SetCVar each, RestartGx once, PF.ShowKeep = pfOctoGxKeep box, put back after PF.KEEPSECS (15)
  unless kept (a wrong rate can blank the screen); refused in combat. PF.SetDisplay(hz, vsync, triple); PF.Rates() reads
  GetRefreshRates (strings / numbers / a table), else PF.HZ_FALLBACK. C.perf.linux (the game cannot tell it runs in
  Wine): PF.LINUX parts gxFixLag 0 (lxfixlag) / gxCursor 1 (lxcursor), own values in pfUI_cache.perflinux; lxfx = raid
  graphics in dungeons too + memory ceiling on (raidfx / raidfxwhere kept to put back). At the first world entry
  PF.ApplyAnim + PF.ApplyLinux(quiet) (no restart). PerfBoost: PB_* CVars (-1 = no limit, yards up to 100; meaning of -1
  from PerfBoostSettings' ranges, unverified), PF.PBLOOKS all / balanced / raid; PerfBoostSettings re-sets them at
  login (note on the page). Left out on purpose: M2Faster / M2UseShaders (exist, effect on this client unknown).
  Tests at the end of tests\perf.lua. Unverified in game: GetRefreshRates' return shape, RestartGx under DXVK, the
  keep box, gxFixLag's gain through DXVK.
- OctoArcade minigames (22 Nov 2026, NOT seen in game; NEW FILES = full client restart; user with Naowh Forever's quiz and
  aim trainer: pop up on flights, open from the menu, "all the questions + more about classic wow lore", aim trainers "our
  own version but better"). Naowh Forever is all rights reserved: features read only; the quiz bank is our own wording.
  modules\minigames-quiz1-3.lua = pfUI.minigameData.quiz (660 questions; c = category of minigames.lua QZ.CATS, q, a = 4
  answers with the right one first, shuffled when asked, f = optional fact). modules\minigames.lua (module "minigames",
  pfUI.minigames = MG, window pfOctoArcade, tabs quiz / aim / board; /arcade /quiz /aim, bindings PFARCADEQUIZ / AIM):
  quiz deck (no repeats until all seen, categories off in C.minigames.cats), optional timer and auto-next; aim modes
  gridshot hexakill reflex precision tracking kick (MG.aim.MODES; kick = casters with cast bars, a landed cast is a miss);
  faces enemy (INV_Misc_Head_* of the other faction) / creatures / class / marks / spells; bests per character in
  pfUI_cache.arcade.me[name], others' in .board[mode][name] via prefix pfArc "B^mode^score^acc". Flights: UnitOnTaxi
  polled .5 s; C.minigames.onflight pick (launcher pfOctoArcadeLauncher) | quiz | aim | off; closeland (a running round
  finishes first, MG.after). Combat closes it. Options: Quality of Life > Minigames (minigames-options.lua, key arcade).
  Settings defaults live in MG.S(). Tests: tests\minigames.lua (checks every question: 4 different answers, a category, no repeats).
  Then (22 Nov): arcade look for the aim trainer (mode row, stat panels in BigNoodleTitling / Hooge, timer bar, scanline
  screen, AM.Begin = 3-2-1-GO then AM.Start, bursts, callouts, AM.Grade S..D, shake on a miss; a mode chip mid-round stops
  it). Realm channel: SendAddonMessage cannot reach a chat channel on 1.12, so MG.JoinRealm joins the hidden custom channel
  "OctoArcade" (removed from every chat frame; a ChatFrame_OnEvent wrapper drops its lines and notices) and MG.SayRealm
  sends ONE "OA1 mode:score:acc ..." line ~25 s after the first login world entry (MG.realmSaid); MG.ReadRealm reads others'
  (max 8 pairs) into the board. C.minigames.realm "0" leaves it. Tests: pfUI.env.SendChatMessage shadows _G in the mock.
- Frame fade (24 Nov 2026, NOT seen in game; NEW FILES modules\framefade.lua + framefade-options.lua = full client restart;
  Lo5t1ncyb3r: FrameFade by Grylls, MIT, archive github.com/neimad-mp/FrameFade - it hid pfPlayer / pfPet at once by
  stopping pfUI's frame OnUpdate). pfUI.framefade = FF, C.framefade (off by default). Parts FF.GROUPS (player, bars, buffs,
  minimap, chat, panels, meters; g_<key>), each frame's SetAlpha / GetAlpha wrapped on first fade (ffBase = what pfUI asked,
  shown x ffMul) so pfUI's range / bar fades keep working; a frame inside another of the same part is skipped; Minimap
  itself hides at 0 (its ground ignores alpha); 3D portraits hidden at 0 and RefreshUnit(f, "portrait") after. Reasons
  (FF.Reasons, each a switch): combat, target, health / mana under a mark (rage > 0), casting, pet hurt / unhappy, group,
  instance (pfUI.context.Zone), resting; chat part back for chat messages (chatshow s) and while typing. Wait (delay), own
  fade out / in times, faded opacity, hover (or hover one = all), modkey peek, taxi = fade at once, layout mode shows all.
  FF.Try(8) works with the switch off. Stands aside when the FrameFade add-on is loaded. Page: Quality of Life > Frame Fade
  (O.NAV) + a tile on the QoL page; /framefade [on|off|try]. Tests: tests\framefade.lua (feigndeath.lua's UnitHealth lives
  in pfUI's env: stub both).
- Calmer pages, EllesmereUI's nameplate page as the model (24 Nov 2026, NOT seen in game; user: "people are finding our UI
  overwhelming and time consuming to setup i want to keep all our options but make stuff just more simple ... his preview
  box is ... just the frames on top rather than a big box"). W.Pin: no capitals label bar, no panel; a quiet "Hide preview"
  word top right (pin.fold) and one thin line under the strip (PIN_HEAD 16); containers inside a pin carry inPin and W.Box
  there draws no fill or frame (so every W.Box / W.ZoomBox preview in a pin floats on the page). Action bars' mini screen lost
  its gradient panel. O.CardTabs = plain 12 px words centred, open one white with an accent underline (were boxed buttons
  with pictures; the icon field stays in the lists, unused). Nameplates: nine tabs -> five (Look, Colours, Target & casts,
  Auras, Extras) via plates-options Merged(title, builds, sections): the first build's heading + preview stay, a later
  build's heading with a switch becomes a card (Head), its Preview is skipped (p.pin), the merge's card tabs are made at its
  first Card. Old keys nplook / npcast / npfx / npbg live on in O.ALIAS (O:Open, O:Select, P.OpenSection follow it).
  Not done yet (next phase if wanted): EllesmereUI's inline rows (a tick + dropdown or colour + switch on one line, extra
  settings behind a "..." menu) to shorten every page.
  Inline rows (24 Nov 2026, same day, NOT seen in game; user: "Yes, build them"): octo-widgets W.AddColor(p, label, desc,
  get, set, def) = a swatch on the row just made, left of its control (BindSwatch shared with W.Color; calls W.ColorMade so
  the colour test sees it); W.More(p, title, build, tip) = a "..." there opening a one-column panel (q.single; FULLSCREEN
  level 40, under the row, one open at a time via W.openMore, shut when the row hides) built at once so Find a setting
  indexes it - those entries are moved to the page with region = the row. Rows record c.lastRow + row.ctrlW (Check 32,
  Slider sw+60, Dropdown dw, Color 18); row.inlineW stacks extras leftwards. Used: nameplates (name / level / health text /
  combo / raid mark / cast bar / aura / special / quest / elite / class icon nudges and fine sizes behind "...", "My own
  colour" + swatch on one line, combat state switch + colour on one line), unit frames (text nudges, power bar place,
  buff / debuff nudges, own font). Tests: tests\inline.lua. Next candidates: the same on cast bars, meters, action bars.
- Puppeteer + click casting (24 Nov 2026, NOT seen in game; Khijazi: pfUI "interfering with Puppeteer", his Gemini-patched
  Puppeteer 1.1.3 changed only core\Bindings.lua RunBinding_Macro to cast "/cast X" lines itself with CastSpellByName(X, unit)).
  Cause found in SCRM: Puppeteer sets the game's mouseover with SuperWoW SetMouseoverUnit on hover, but SCRM had no source for
  it, so it only counted as "native" (priority 2); any GameTooltip Hide / FadeOut cleared "native" and SCRM pushed
  SetMouseoverUnit("") while the mouse was still on the Puppeteer frame (and a non-unit tooltip cleared it directly) -
  [@mouseover] macros in Puppeteer bindings missed. scrm\Utility.lua CleveRoids.PuppeteerHover() (Puppeteer.MouseoverFrame
  .hovered + GetResolvedUnit; hovered goes false before its OnLeave clears the mouseover) is a priority 3 source in getBest;
  GameTooltip.lua OnNonUnitTooltip skips the clear while it is set. Both are patches in tools\Sync-SCRM.ps1 (patches now keyed
  by the .toc path, so sub-folder files can be patched; checked against HEAD's files: output identical to scrm\).
  Also C.unitframes.clickcasttarget ("Left-click spells also target", Click casting page > Targeting): a spell / macro on a
  left click also targets the unit (SuperWoW: TargetUnit after the cast; plain: no TargetLastTarget). Tests: tests\clickcast.lua.
- OctoRanks (24 Nov 2026, NOT seen in game; NEW FILES + NEW SAVED VARIABLES = full client restart; user: OctoRank "merge this
  into our pfUI making it very light ... above move frames ... its own section saying OctoRanks ... NEVER clash with WDI ... if
  both are installed they work as 1 ... nothing ever lost ... make sure people know the ranking is done automatically").
  octorank\ = the OctoRank add-on copied by tools\Sync-OctoRank.ps1 (never edit it: fix WhoDidIt, sync OctoRank from it, then
  run the tool). EVERY NAME KEPT (OctoRank table, OctoRankFrame, /orank, OctoRankDB / OctoRankChronDB / OctoRankChronCharDB in
  pfUI.toc): the add-on and pfUI are one save. Guard: ORANK_SKIP = WhoDidIt or the OctoRank add-on loaded (pfUI.toc
  OptionalDeps WhoDidIt, OctoRank, ChronicleCompanion load them first) - then nothing of the copy runs. ORANK_SKIP is false,
  never nil (the test mock reads an unset ALL_CAPS global as a string). Changes in the copy: ADDON_LOADED waits for "pfUI",
  C.disabled.octorank silences its event frame, minimap buttons start hidden, Fira fonts from pfUI\fonts.
  modules\octorank.lua (pfUI.octorank = OR): OR.Engine() wdi | addon | pfui; with WhoDidIt, OR.Sync merges the 5-man runs
  (faster time wins, withdrawals win, myRuns once, newest group name) both ways at PLAYER_LOGIN and WhoDidIt -> ours at
  logout; offers once to switch the OctoRank add-on off; one welcome line + one line the first time in each 5-man zone at 60;
  /ranks (/orank when only WhoDidIt is there). modules\octorank-options.lua: page "orank" (section OctoRanks, O.TOPENTRY),
  gold big entry with img\octo\icons\rank (tools\mkicons.c) above Move Frames (entries 20 px apart, NAV_TOP 184).
  Other realm's runs come in RaidTimes.lua (R5 lines) with each update. Tests: tests\octorank.lua (run.lua stubs CreateFont).
- Missing recipes (25 Nov 2026, NOT seen in game; NEW FILES = full client restart; Javelin on Discord).
  modules\professions-data.lua (pfUI.recipeData) is GENERATED by tools\Make-RecipeData.ps1 from SkillLine / SkillLineAbility
  (patch-5) + Spell / SpellIcon (patch-O): one "\n"-joined string per profession (English names), "name^need^yellow^spell^icon"
  (need 0 = taught by a recipe item; the client's tables do not say what it needs). modules\professions-missing.lua
  (pfUI.professionsMissing = PM): "Missing N" button beside the search box swaps the list for a panel of unknown recipes,
  sorted by where they turn yellow, filtered by the search box; known = every line seen in this character's window
  (pfUI_cache.profknown[name-realm][prof]); sources from pfQuest's pfDB: recipe item "Recipe:/Plans:/Pattern:/Formula:/
  Schematic:/Manual:/Design:/Sketch: <name>" -> V vendors (with zone) / U drops (best chance) / O objects / else quest;
  no recipe item = trainer. Smelting window = Mining's list (PM.ALIAS). C.charframe.missing. English clients only.
  Same day: PO.SolidMenus used list:HookScript (no such method on 1.12) - now pfUI's HookScript.
- OctoLoot (26 Nov 2026, NOT seen in game; NEW FILES = full client restart; user with Atlas-CFM: "own load-on-demand",
  the OctoWoW database as the source, "Keep loot the same so it isn't showing greys ... artwork ... each instance",
  "We call this OctoLoot"). Atlas-CFM is GPL-2: its boss lists were read for facts (which boss, which instance, map number);
  no code or art of it is in pfUI. modules\octoloot-data.lua (pfUI.octolootData) is GENERATED by tools\Make-OctoLootData.ps1
  (tools\octoloot\*.ps1: Atlas facts -> pfQuest names -> octowow.st/db pages cached in %TEMP%\octoloot-work -> drops,
  groups "#chance", icons from the site's g_items; AoWoW's name digit = 6 - quality). ONE Lua 5.0 long string [[...]]
  (never [=[ - 5.1 only; the builder refuses [[ / ]] in the data). modules\octoloot.lua (pfUI.octoloot = OL, frame
  pfOctoLoot, /octoloot /ol [search], /atlas /atlasloot while those are off, binding PFOCTOLOOT): OL.Load parses the text
  into tables when the window opens, OL.Unload drops them 60 s after it closes (C.octoloot.unload); no events, OnUpdate
  only while shown. Banners / row strips = the game's loading screens (OL.ART, names from the MPQ listfiles); maps =
  Interface\AddOns\Atlas-CFM\Images\Maps\<key> when that folder exists (OL.HasMaps via GetAddOnInfo reason ~= MISSING).
  Page "octoloot" (octoloot-options.lua, O.TOPENTRY); gold big entry img\octo\icons\loot under OctoRanks - the big
  entries are 18 px apart now so NAV_TOP stays 184 (a 600 px window keeps every row). Tests: tests\octoloot.lua.
  26 Nov, sections (NOT seen in game; user: Atlas-CFM's bar "PvP sets, collections, pvp rewards, crafting ... EVERYTHING",
  set swaps "interlinked and fast", Atlas's options "our own version"): modules\octoloot-pages.lua (pfUI.octolootPages, kinds
  e c f p x as I / B lines, B field 4 "p" = page; tokens "@heading", "id[:pct][~note]", "s<spell>"; R recipe, S set, X swap
  lines) and octoloot-items.lua (pfUI.octolootItems, every N line, indexed by OL.ItemIndex on first need; the dungeon data
  has no N lines any more). Builder steps 5-8 in Make-OctoLootData.ps1: dump-atlas.lua runs Atlas-CFM's tables / menus on a
  stand-in (LuaHost; submenu functions caught through PrepMenu) -> atlas-tables.txt; items.ps1 crawls ?items=c[.s[.slot]]
  (~340 lists, 19k items); recipes.ps1 ?spells=11.<skill> + ?itemsets; pages.ps1. OL.LoadPages on first section tab /
  search; OL.ShowItem = an item's own page (swaps both ways, set, sources incl. pages, recipe, Used to make; Back stack);
  wishlist C.octoloot.wish (Alt-click), QuickLook C.octoloot.quick (6, right-click a row / Pin); tooltips anywhere
  (pfOctoLootTip child of GameTooltip): OL.TipFacts searches the texts for the id (no tables, 300 kept) - set, swaps,
  pages, made by, used in by profession; drops only while C.tooltip.x_sources is off (pfQuest's lines). Minimap button
  pfOctoLootMinimapButton (addonbuttons ignores it). PowerShell traps hit here: an empty ArrayList is falsy (`if ($cur)`),
  $ENT and $ent are one variable, LuaHost stderr under ErrorActionPreference Stop aborts the script.
  26 Nov, dungeon quests (NOT seen in game; user with Naowh Forever's Dungeon Journal - all rights reserved, ideas only):
  modules\octoloot-quests.lua (pfUI.octoloot.quests = Q). Q lines in octoloot-data.lua (tools\octoloot\quests.ps1: instance /
  side / quest id / pick / reward ids, facts from Atlas-CFM's QuestData; its notes not taken). Everything else live from
  pfDB (name, objective, levels, start / end, pre = the chain, giver coords). State: ClassicAPI C_QuestLog.IsQuestFlaggedCompleted
  + GetLogIndexForQuestID, else pfQuest_history and the quest log by title. Banner button "Quests N" (N to do), OL.view
  "quests" = Q.ListEntries (in log / ready / needs first / low / done); OL.ShowQuest(id) = Q.PageEntries (objective as a
  paragraph line, Given by / Hand in to / everything on the map = waypoints, the chain with each step's state, asks for,
  rewards). Waypoints: pfMap nodes addon "OCTOLOOT" with meta.arrow = true (pfQuest's route takes arrow nodes) +
  pfQuest.route.SetTarget; /ol clear. Share quests (QuestLogPushQuest one a second), entering-instance chat note
  (C.octoloot.questhint), /ol quests.
  16 Dec, exotico's report (NOT seen in game): enchants (id 0) link as |Henchant| and go on the wishlist as "s<spell>"
  (OL.WishKey); quests 508 -> 2402: quests.ps1 follows Atlas-CFM's shared-quest aliases and runs
  tools\octoloot\allquests.lua (LuaHost, pfQuest's merged/lazy db: a quest belongs where a mob / drop / object / giver
  is ONLY inside the instance; no rewards for those); BG quests on p- pages. OL.Related(inst) = "Related items" last page
  of every dungeon / raid (quest rewards, hand-ins via X lines, sets via S lines, OL.REP faction page), made on Select.
  Search also lists every pfQuest quest / item (kind "quest" / "pfitem", OL.AnyItem, OL.PfSources). octowow.st/db is
  behind BlazingFast's bot check: no crawling; the server team's DB export or an allowlisted IP is the way to refresh.
Discord fixes 27 Nov 2026 (NOT seen in game; NEW FILE tests\buffs-cons.lua only, no new game files):
  Tracking filter (Javelin: Track Dragonkin hid the Onyxia / Nefarian buff, same icon): pfUI.api.PlayerBuffIndex skips
  only ONE same-icon buff and only one with no time left. Buff grow direction (Andayko, "as in VCB"): C.buffs.buffgrow /
  debuffgrow / wepgrow left|right, rowgrow down|up; frames keep size + place (movers unchanged). Consolidated buffs
  (WotLK): C.buffs.consolidate (off as it comes), consmin minutes, consnotimer, consrowsize; buff.lua BuildLists splits
  slots into mainList / consList, re-checked once a second; the box icon (pfConsBuffButton) takes the first buff place,
  hover / click shows pfConsBuffFrame (32 buttons, right-click cancels). Map (mechanism): the game's WorldMapPing model
  is always hidden and our texture pulse (Z.ping, img:circleparty) plays on WorldMapPlayer's centre once per opening;
  quest dots tiny after a new quest while zoomed = pfquest\turtle-pfQuest-worldmap.lua already sizes pins by
  1 / WorldMapButton effective scale (incl. our zoom), our 1 / zoom made it squared - Z.PinsSelfScale() leaves pins
  to it and calls pfMap:UpdateNodes after a zoom step. Fullscreen map button (pfWorldMapFullscreenButton, left of
  close; C.appearance.worldmap.fullscreen kept between openings; Ctrl-wheel / drag wait while full).
OctoShare, phase 1 (27 Nov 2026, NOT seen in game; NEW FILES modules\octoshare.lua + octoshare-options.lua = full
client restart; emp + Upsilon on Discord: "put something into pfui ... sends me the master advanced info to make more
fun boards", "we will make users aware ... lightweight none impactable"). pfUI Octo already shares prices (pfAP),
flights (pfFT), transports (pfOctoTR), nodes (pfGN), world buffs (pfWB) and boards (pfLB) in guild/raid. OctoShare adds,
both OFF as it comes: (1) Collector - C.octoshare.collect on ONE char logs every heard share message into
pfUI_cache.octoshare.log as "ts`kind`sender`chan`payload" (backtick sep, never in a payload), capped MAXLOG 20000,
drops oldest quarter; (2) OctoShare.Emit(kind, payload) broadcasts NEW feeds on prefix pfOS over Channels() when
C.octoshare.enable = "1" (throttled 2.5 s, refuses "|"). Realm-wide needs C.octoshare.channel (JoinChannelByName +
SendAddonMessage "CHANNEL" idx) - UNVERIFIED on this server, guild/raid is the proven default. Disclosure: the Data
sharing page (Quality of Life, 5th tab - tests\run.lua QoL-tabs assertion updated) lists every feed with its own switch,
the collector + new-feed toggles, the channel box. tools\Sync-OctoShare.ps1 reads a collector account's SavedVariables
pfUI.lua, parses the log (regex on the octoshare block), appends to prices.csv (realm,faction,day,itemkey,copper,sender,ts
from pfAP) + events.csv (everything raw), UTF8 no BOM, cross-run dedupe via seen.txt MD5. Smoke-tested with synthetic SV.
tests\octoshare.lua (9 checks). NOT done: BG-queue / population / meta producers (just Emit calls), making the existing
feeds use the custom channel too, SQLite/Postgres load step. BEFORE enabling realm-wide: confirm server allows custom-channel
addon messages, and confirm Chronicle-style terms for storing/republishing.
OctoShare governor + realm-wide (27 Nov 2026, NOT seen in game; emp confirmed addon msgs allowed; user: throttle "needs
to NEVER happen", must go quiet in raids/combat, "none noticable", wants realm-wide to a master, "I want to be the master
account"). On top of phase 1: (1) SEND GOVERNOR - every pfUI Octo broadcast goes through OS.Send -> ONE paced outbound
stream: >= OS.Gap() s between wire msgs (C.octoshare.gap default 2 = ~30/min, far under the server limit), FULL stop
while in combat (PLAYER_REGEN_DISABLED sets combatUntil huge, REGEN_ENABLED +3 s grace; late net via UnitAffectingCombat),
hard backoff OS.BACKOFF 45 s + queue wiped on a CHAT_MSG_SYSTEM throttle warning (strings: "too quickly"/"too fast"/
"muted"/"spamming"...), queue capped OS.QCAP 300 dropping OLDEST (no later flood), refuses "|". (2) ALL feeds routed
through it via OS.Broadcast(prefix,msg,chans): auction-ledger pfAP, gather pfGN, transports pfOctoTR, flight pfFT,
worldbuffs pfWB, octoboards pfLB (local OSend; "Q" too) - each guarded, falls back to direct send if pfUI.octoshare
absent (tests flight/gather/worldbuffs set pfUI.octoshare=nil to keep asserting the direct send; restore after). (3)
REALM CHANNEL default C.octoshare.channel = "OctoShare", joined quietly and ChatFrame_RemoveChannel'd off every chat
window, re-join retry in the drain; OS.ExtraChannel adds {"CHANNEL",idx} to every feed's fan-out, so existing feeds now
reach the whole realm, not just guild/raid. collect + enable still OFF by default. Options "Data sharing" page: new "How
it is sent" card (throttle-safe note + Send spacing slider + Realm channel box) and "Make this my master" button
(collect=1). tests\octoshare.lua extended (governor pace/cap/refuse-pipe, Broadcast fan-out incl. channel) = 14 checks.
QoL-tabs assertion already updated. Released 1.2.74. STILL NOT done: BG-queue/population/meta producers (Emit calls),
SQLite/Postgres load + new boards. VERIFY IN GAME: the channel join is truly invisible, combat pause works, no throttle.
OctoShare phase 2 (27 Nov 2026, NOT seen in game; user: "Build phase 2"). NEW FILE modules\octoshare-feeds.lua
(pfUI.octoshare.feeds = F), new producers via OS.Emit (prefix pfOS), gated by C.octoshare.enable (now DEFAULT "1").
Feeds: bgq (queue wait: UPDATE_BATTLEFIELD_STATUS, on queued->confirm read GetBattlefieldTimeWaited) "bgq^map^faction^secs";
bgr (result: UPDATE_BATTLEFIELD_SCORE, GetBattlefieldWinner 0=Horde/1=Alliance vs our faction, once per match)
"bgr^map^faction^1|0"; pop (heatmap: OnUpdate every ~6 min + jitter, GetRealZoneText, governor already holds it in combat)
"pop^zone^faction". Clean() strips ^|,` from values. Client has all APIs (grep WoW.exe). Sync-OctoShare.ps1 splits pfOS
by subkind into bgq.csv/bgr.csv/pop.csv (smoke-tested). Data sharing page: "Battlegrounds & population" feed row bound to
octoshare/enable. tests\octoshare-feeds.lua (6 checks; a GetBattlefieldStatus mock must return status AND map).
Released 1.2.75. STILL NOT done: consumable/gear meta (inspect-heavy), SQLite/Postgres load + the actual new in-game
boards built from the collected CSVs. VERIFY IN GAME with the 1.2.74 channel checks.
OctoShare CHANNEL fix (27 Nov 2026, SEEN IN GAME - the user's screenshot: red "Unknown addon chat type (prefix pfLB /
pfOctoTR / pfGN)"). This 5875 client does NOT carry SendAddonMessage over a custom "CHANNEL" (WHISPER/PARTY/RAID/GUILD/
BATTLEGROUND do; grep WoW.exe shows CHANNEL as a type string but the runtime rejects it for addon). So the whole custom-
channel path is removed: OS.JoinChannel/ExtraChannel/channelIndex gone, PLAYER_ENTERING_WORLD join + drain rejoin gone,
OS.Channels returns plain "GUILD"/"RAID"/"PARTY" strings. Realm-wide is now an opt-in ADDON WHISPER to C.octoshare.master
(the collector's char name), added in OS.Broadcast + octoboards OSend; default "" (guild/raid only) until the user sets
it and confirms no "no such player" line when the master is offline. config: channel default dropped, master "" added
(old saved channel="OctoShare" is inert). Options "Master character" box replaces "Realm channel". Note: the "[5. World]"
join in the log is pfUI's OWN chat.lua JoinChannelByName("World"), not OctoShare. tests updated (Broadcast whispers
master). Released 1.2.76. Governor/combat-pause/feeds unchanged. STILL verify in game: whisper path + no throttle.

Chat layouts x frames (28 Nov 2026, NOT seen in game except the first frame tiles; Javelin: bar see-through like the
window? user: "a full sharp restyle", "Create 5 different designs", then "i wanted full remodels different styles of
layout different text styles and tab styles ... within each layout there is the framing option", "use ANY ART YOU CAN
FIND OR MAKE SIMILAR ... not cheap looking"). chat-bar.lua: an instance (CB.New(host, o): room = the chat's top line,
WH.embedTop; bar; buttons chat / whispers / chanmenu / history / fold / #<kind>) drawn by CB.Draw for a LAYOUT
(C.chat.bar.layout: bar | folder | header | rail | dock; CB.L rules mode text|title|icon, nobg, boxed, vertical, lit)
and a FRAME (CB.V: hd glass minimal tabs("Boxed") royal classic). Real one CB.R on the left chat with st = CB.realState;
previews CB.Preview(parent, w, h, {layout, look, passive, nofade, small}) use CB.previewState - same code. Per layout
"<layout>_frame" ("" = C.chat.bar.look) / _case (normal|upper|spaced, CB.Case keeps |c codes lower-case) / _title,
rail_side; per frame "<frame>_<key>" (tint alpha stripalpha strip accent font fontsize edge icons; icons glyph|game|0,
"1" = game; one-time artv=2 moved untouched "1"/"default" to the new art). Art: tools\MakeChatArt.ps1 (C# via Add-Type,
SDF 4x4) -> img\chat\ chat whisper history hash left down diamond (32), circle glow (64), frost (128x64); fonts =
pfUI's own fonts\ (Fira Sans Cond SemiBold, Expressway, PT Sans Narrow, Myriad Pro Cond, Roboto, Big Noodle...). Glass:
frost + sheen, pill caps (circle halves), round dock ends; Royal: diamond gems at the bar ends, soft halo under the
open one. NEW FILES = full client restart. Options: Chat & Panels tabs Design (1 Layout tiles, 2 Frame tiles, 3 Make
it yours + Fade), Panels (new Octo page replacing pfUI's legacy "Panel", O.replaced[T["Panel"]]: strip text C.panel.ot*
via CB.StripTextStyle - capitals wrap the strip font strings' SetText; slots / sizes / clock / auto hide take a reload;
panel arrow card, O.ALIAS.chpanel = "chpanels"), Windows (+ "Blizzard's own"); strip at the top only Chat: Old | New
(O.SWAPONLY). tests\chathistory.lua: every layout x frame folded / not, round dock, rail / folder anchors, Case, strip
capitals, Panels tab order + alias; tests\run.lua colour-picker check sets chat.bar.look per frame.
Chat designs round 4 (28 Nov 2026, NOT seen in game; user with tile screenshots: "make sure these are TIDY! ... there
are overlaps ... 4 more of each design ... custom glows and effects ... text glow ... a simple slider which changes the
background opacity and colour the one atm doesn't seem to work ... make the panel info editable ... The side bar also
looks amazing more of this"). Overlaps: rows squeeze in CB.Draw (Labels level 0-4: carets, History icon, Whispers icon
+ count badge (x.count/x.countBg circle), chat name maxW) until PlaceRow fits; icon counts are corner badges; preview
lines only as many as fit above the strip. +4 layouts (under = tabs hanging below, chips = floating capsules, slim =
thin attached rail, sidebar = labelled list column, mode "list"; rail_side for every column) = 9; +4 frames (neon =
accent lines + glowLine + glowing words, aurora = accent wash, elevated = drop shadow pfUI.backdrop_shadow + solid lit,
stone = the game's UI-DialogBox-Background + UI-Tooltip-Border backdrop) = 10. Alerts: C.chat.bar.alert pulse|glow|
shine|flash|none, alertcolor, alertspeed, alertchan; CB.Animate (real Tick + previews). Text glow: x.ghost (same words,
THICKOUTLINE) per textglow frame|off|lit|alerts|both. Chat background: CB.ChatBG / SetChatBG / ApplyChatBG (sets
custombg=1; the old Windows pickers now turn it on too); chat-whispers EmbedLook uses it (the open conversation drew a
fixed .97 dark over everything - why the old control "did nothing"). Strip words: CB.StripWords (label / value colours
via the SetText wrapper, skips words with |c codes), glow ghost fs.cbGhost, dividers f.cbDivs (C.panel.otlabel otvalue
otglow otglowcolor otdivs). Options: tiles 4 a row, 88 px, description in the tooltip; Design: Chat window card
(colour + opacity), 1 Layout, 2 Frame, 3 Make it yours, Alerts and glow, Fade; Panels: Labels, values and glow card.
Chat designs round 5 (28 Nov 2026, NOT seen in game; user with the Slim rail in game: "it only has the guild tab ther
for history ? could we add the rest ? ... clickable and changeable ... add our raid chat to the option bar ... make all
channels a toggle option on first page ... full words ... or just single letters"). Why only G: a short chat (~115 UI)
left room for one channel in a full-height column. Columns now grow up past the chat's top (anchored BOTTOM) when they
need the room (C.chat.bar.railgrow), else the rest go behind # (b.chanmenu); rows / dock overflow to # too, or all
channels in # by option (<layout>_chanmenu). New b.raid button (ART.raid crossed swords, game icon
Ability_Warrior_BattleShout) toggles chat-raid.lua's window (CB.ToggleRaid; lit = RC.frame shown; hooksecurefunc(RC,
"Show") + HookScript on RC.frame OnShow/OnHide in CB.Apply); state RaidAvail / RaidOn. show_<key> per button (whispers
history raidchat + each channel kind; raid window = "raidchat", the R channel = "raid"); chanlabels letter | word.
The small title (I.titleBtn) and the Header's big title open CB.ViewMenu (chat windows, Whispers, channels coloured,
raid chat); titlemenu. Design tab: "What the chat shows" card (all toggles, channel names, # menu, title menu, columns
grow). Unlit glyphs in icon mode brighter (.8). Tests: short-chat slim grows / # fallback, raid button, toggles, words.
Fix (28 Nov 2026, SEEN IN GAME as a bug: the Design tab's small tiles with a column layout grew up past the tile and
over the whole options window - railgrow treated every short preview like a short chat). Previews pass nogrow = true
(CB.Preview -> CB.New o.nogrow; PlaceColumn skips growing), so their columns stay in the tile and use the # menu; the
strip words in small tiles are capped at 9-10 px (fs.cbSmall) so the three slots stop cutting off. The real chat still
grows. Test: rail / slim / sidebar tiles never grow with railgrow on.
Columns as tall as the chat again (28 Nov 2026; user: "they should only ever be as tall as the chat unless they purposley
change it the model before that fit was good just make the button clickable so u can toggle channels"). railgrow
default "0" (artv 3 turns it off once for the build that had it on). More channels than spots: the spots show a turning
window of them (R.chanOff; CB.TurnChannels via the mouse wheel over the column - EnableMouseWheel only then - or a
right-click on a channel); with 3+ spots the last is # for the full list. Growing stays an opt-in on the Design tab.

Unit Frames page header, compact (3 Dec 2026, NOT seen in game; user with a v1.3.13 screenshot: "this page needs a
rework ... the preview doesn't need to be this big ... options can go around it ... make the tabs look better").
unitframes-options.lua Preview(): one 132 px block - the preview in a 400 px framed box (W.Flat on the box itself,
window layer, so the FULLSCREEN samples stay bright) and beside it FRAME drop-down + Copy from..., then
UF.TogetherBlock (was UF.TogetherRow: CHANGE TOGETHER label, framed chips that wrap in the column; on All frames a
note instead), then one help line + "?" tooltip (the accent help band and W.HowTo call are gone here). UF.SectionTabs:
one framed bar, tabs share the spare width (up to 30 px each), soft accent fill + 2 px line on the open one, faint
lines between tabs, All frames gold at the right behind a stronger line; the "PLAYER:" label went. Tests pass.

DaddyT's three asks (3 Dec 2026, NOT seen in game; Discord). (1) Mouseover highlight per unit frame: o_hover none |
line | thick | wash | both + o_hovercolor (default orange); unitframes-octo.lua UO.Hover on layer f.octoHover (level
+19), called from pfUI.uf.OnEnter / OnLeave; Border and background card; copies with "look". (2) Buff filter per
frame: o_bufflist none | white | black, o_buffwhite / o_buffblack (# , ; separated, any part of a name, case-blind);
api/unitframes.lua RefreshUnit packs passing buffs from button 1, button.id = real slot (UO.Auras reads b.id);
names via pfUI.uf.BuffName (ClassicAPI, icon cache, tooltip scan cached by icon). Rows in the Buffs card (a section
holds at most four cards - tests). (3) Nameplate bar colour per kind: C.nameplates.c_friendplayer / c_friendnpc /
c_neutral / c_enemynpc / c_enemyplayer (pfUI's colours as defaults), nameplates.lua UnitColor; Plates > "Class and
name colours" card. Class colours still win for players when their switch is on.

Colour picker panel (3 Dec 2026, NOT seen in game; user: "colour picker needs to be amazing ... clear what you are
editing"). W.PickerExtras grew from a 30 px strip into a panel under ColorPickerFrame: EDITING <page > card > setting>
(ColorPickerFrame.octoWhat via W.PickerWhat, W.ColorWhere builds it; gui.lua and sct-options.lua send their captions),
Was > Now chips (Was = colour when opened, click = back), hex box + Default as before, Class / Common / Recent rows
(Recent = last 10 colours kept with Okay, pfUI_cache.octopicker.recent, W.PickerRemember). s.Opened refreshes it when
a swatch is clicked while the picker is open (no OnShow then). W.Color rows: 40 px chip + hex text (ctrlW 100).
Released with the NEW marks and the nameplate / unit frame work above in 1.3.16.

Update reminder + launcher link (3 Dec 2026, 1.3.17, NOT seen in game; user: "people without the newest version get a
popup at least once a day to remind them to update. make sure launcher link is working as it should perfectly with any
link we put in"). updatenotify.lua: UP.Wanted = every login while newer; skip ("Quiet for a day", pfUI_init.octoupdateskip)
or C.global.updatepopup "0" only quiet it until UP.DayDue (pfUI_init.octoupdatelast, time(), 24 h); the updater checks
every 10 min so a long session gets it daily too. UP.OWNERS (octolink's name list) vouch alone, still UP.Likely only -
the author was first on every new version, never reached 3 vouches, so nobody got the window. Launcher link: read from
OctoLauncher's app.asar (toGitUrl / isAllowedGitUrl / checkGitUrl): https only, hosts github/gitlab/gitea/codeberg/
octowow.st, folder = the link's LAST path part (".../pfUI-Octo" = a dead "pfUI-Octo" folder - gui.lua's About fallback
was exactly that). UP.LauncherLink normalises to https://host/owner/pfUI (drops .git, /tree/.., ?#, www, http) or nil;
the link comes from pfUI.toc ## X-Octo-Launcher (needs a client restart; default otherwise). tests\updatepopup.lua.

Talent planner (4 Dec 2026, NOT seen in game; NEW FILES modules\talentplan.lua + talentplan-options.lua = full client
restart; Lo5t1ncyb3r on Discord, idea from KrekoG/SpecialTalentUI - no licence, none of its code used; user: merge it
into "our talent changer"). Part of gear-specs: GS.plan = pfUI.talentplan. Plans are octowow.st calculator codes:
C.gear.plan (main) and C.gear.specs[n].plan; the spec on now (specnow) with a plan is learned, else main. Code read from
the site's JS (page chunk module 8106): ?points=<t1>-<t2>-<t3>, 28 places a tree (place = (tier-1)*4+col-1), 3 bits
each, bytes (last 4 bits as their own byte), base64, "=" and trailing A cut; older one-piece code ends in "=".
Learning: one LearnTalent, wait for the rank to rise (4 s), never resent; main tree first, low tiers first; out of
combat; waits while GS.Busy() (device menu / switch). C.gear.planauto (opt-in), planask (>5 points asks), plantell.
Window pfTalentPlan (/plan, /plan <link>, /plan learn); specs window: Talent planner button, shift-click a spec
picture. Page ItemRack > talentplan. tests\talentplan.lua.

Buff time-left styles (4 Dec 2026, NOT seen in game; user: "more options to our buff / debuff timers styles in how they
show time left"). pfUI.api.AuraTimeText(t, len, s) in api/api.lua (formats in pfUI.api.AURA_TIME_FORMATS: pfui, clock,
clock10, blizz, exact; colours pfui | white | fade | custom; timelong hides long ones; timelow = low colour). buff.lua
uses it (own TimeKey cache, cleared in UpdateConfigBuffButton), blinks in the last timelow s (timeblink), timeanchor
center|top|bottom inside, timeoutline OUTLINE|THICKOUTLINE|none. Buffs page: new "Time left" tab (card) with all timer
settings; the preview draws its samples with AuraTimeText. Defaults = the old look. 5 N.LIST lines (ver 1.3.24);
tests in tests/perf.lua. Unit frame aura timers (cooldown.lua) not changed yet.

Sharp window look, second pass (4 Dec 2026, NOT seen in game; user on the first pass - swirly slate tga, 32% header,
2 px corners - "remove the ... artwork and old looks ... HIGH QUALITY ALL WINDOWS", then "make a new look that matches
our UI for all and make them SHARP"). modules\octo-windows.lua: no tga art any more (img\octo\win-*.tga deleted), only
WHITE8X8 shapes in the options window's tones (OW.Tones = octo-widgets W.C bg / panel / line): panel, 30 px header bar
(windows >= OW.SMALL 220 px tall) + 2 px accent rule + shadow, 1 px line-grey outline, 18x3 accent corners, emblem in a
1 px accent frame. 50+ windows (every CreateBackdrop'd window in skins\blizzard). Spellbook: rows behind spells,
accent bar on the checked side tab (hooks SpellButton_UpdateButton). While on (C.appearance.octowin), charframe.lua's
worn finish (grime / scratch / burn / bronze lines, CF.Sharp) and professions-octo.lua's faint profession picture +
wooden honor-bar skill bar are off (flat img:bar in the accent colour). OW.Refresh repaints those too.

Craft cost line overlap (4 Dec 2026, NOT seen in game; user, Enchanting "Requires: Runed Truesilver Rod" under the Cost
line, then Engineering's wrapped "Requires: Blacksmith Hammer, Arclight Spanner, / Anvil"). professions-profit.lua:
k.headLines (T / Cr) - the line goes under the LOWEST shown one (wrapped lines counted from GetStringWidth / GetWidth,
a wrapped FontString's box bottom is not its text's); Craft has no CraftRequirementsLabel (it fell back to CraftName).
k.reagentLabel is moved under the line when it would touch (home point saved in .octoHome, put back by PP.Blocked).
The line is now made on the detail scroll child (scrolls with the recipe).
Third pass (same day, user: "the enchanting skill you can hardly read ... what are the white corners about ... poor"):
corner brackets removed (white accent = stray marks), header rule 1 px. professions-octo.lua with the sharp look: skill
bar fill = accent * .4, its SkillName / SkillRank white OUTLINE, bar at -36 / 16 px (clear of the header bar);
category rows slate gradient + accent line, white text; the picked-row highlight re-tinted after every update (the
game paints it the difficulty colour - a solid green bar) to an accent light .3 -> .03.

Spellbook + profession redesign (4 Dec 2026, after 1.3.24; NOT seen in game; user: "Yes, redesign them"). octo-windows.lua
OW.SpellLayout (sharp look only, every moved part's points saved in .octoHome and put back when off): spell grid right
under the header (OW.SPELL top 14 / left 14 / colw 160 / gap 14), each spell a card (panel tone +.02, 1 px grey edge,
accent strip), footer bar (30 px, panel tone + line) holding Prev / page text / Next, SpellBookTitleText to the header's
right in K.dim. professions-octo.lua (sharp): wells flat dark with a 1 px grey outline (bronze line hidden), footer bar
under the recipe for the buttons, accent line after "Reagents:" (white), recipe name font +3 OUTLINE (not put back
when switched off until a reload).

Talent window picture frame (6 Dec 2026, NOT seen in game; NEW FILES = full client restart; user with their framed
talent mock-up "Character frame.png": "fit this around our ... window like you did the UI frame", then "talent frame").
modules\talentframe-art.lua, img\octo\talentframe.tga + talenttab.tga from tools\MakeTalentFrameArt.ps1 (wipes the
baked title / tab text, cuts the baked tabs off, prints the TA.ART numbers). Opening 655 x 825 of the 861 x 1091 crop =
the talent backdrop (342 x 430). Title "<tree>  N points  Talents" on the plate, the picture's red X closes, frame
parts drag the window, tree tabs in the tab art under the bottom bar. octo-windows.lua's header strip / crest / outline
hidden under it (OW.Paint calls pfUI.talentart.Cover). C.charframe.talentart, opt-in (Honor page, Character window
card, NEW mark).

Profession window picture frame (6 Dec 2026, NOT seen in game; NEW FILES modules\profframe-art.lua + img\octo\profframe.tga,
profbutton.tga = full client restart; user with "prof window.png": "Profession window time make them all fit snug").
Same fixed-numbers method as the talent / character frames. Both TradeSkillFrame and CraftFrame. The opening is the
window's full 720 width from 26 px below its top; professions-octo.lua's PO.Height() makes the window PA.TOP + PA.BH
(572) tall inside the frame (490 without) and PO.Size() resizes list rows / wells / recipe on every open. PO.Buttons
hands Create / Create all / Exit and the count box to PA.Buttons (the frame's bottom bar, profbutton art). Plate =
profession name, red X closes, glow = charglow. C.charframe.profart "1", profscale "0.85" (the frame at 1.0 is ~766 UI
units tall). Picture made by tools\MakeTalentFrameArt.ps1 -Kind profession (the painted buttons cloned over with the
bar's stone, CFArt.Clone).

Spellbook picture frame (6 Dec 2026, NOT seen in game; NEW FILES modules\spellframe-art.lua + img\octo\spellframe.tga,
spelltab.tga = full client restart; user with "newmainprof.png", a green-screen mock-up: "make sure it fits and covers
the WHOLE green background!"). Opening = the green AND the black Prev/Next bar under it (both cleared), mapped onto the
spellbook backdrop (342 x 428) below its 31 px header, so octo-windows.lua's spell grid fills the green and its footer
sits where the painted bar was (picture stretched ~11 % taller). "General" wiped off the top bar: the open tab's name
(octo-windows' header label) drawn there; the 8 side-slot icons blanked, SpellBookSkillLineTab1-8 placed in the slots
(SA.ART.slots, scale 1 while framed); bottom tab cut off as spelltab.tga for SpellBookFrameTabButton1-3. Header strip,
title, close hidden (SA.Cover from OW.Paint). C.charframe.spellart "1", spellscale "1".

Bar art (6 Dec 2026, NOT seen in game; NEW TEXTURES img\bars\frame-hp|pw-<gold|steel|frost|lava>.tga + fill-1..16.tga
= full client restart; user's "Frames 1.png" (health outlines), "Framepwoer.png" (power outlines), "infillpower.png"
(16 fills): "merge these 3"). unitframes-octo.lua UO.BarArt (after UO.Configure): per frame o_hpframe / o_pwframe
(outline style) and o_hpfill / o_pwfill (fill 1-16), all "none" by default. Outline: the picture's opening laid on the
bar, scaled by bar height (UO.BARFRAMES source px), drawn in 5 slices (ends 1.2 x opening height past the opening,
middle ornament 1.6 x, plain runs stretch; UO.LayBarFrame on OnSizeChanged); horizontal bars only. Fill: the bar
channel crop; ui-widgets.lua DisplayValue crops texcoords when bar.octoCrop (filled = left part, bar.octoEmpty = the
rest at .28) and the bar's SetStatusBarColor is wrapped to keep white. Options: frame page > Power tab > "Bar art".
Made by tools\MakeTalentFrameArt.ps1 -Kind bars.
Bar art, second set (6 Dec 2026; "Frames 3.png", "power 3.png", "one full power and frames.png"; user: "they are for the
power bars to go in", "left is with power right is without (drained)", "USE ALL IVE UPLOADED"): 12 power-only outlines
(frame-x-<key>.tga, UO.BARFRAMES.pw with tex, menu UO.PWSTYLES), fills 17-32. Fills 25-32 are the paired sheet's full
bars; their empty part is the drained picture (UO.DRAINED: drain-29 / drain-31 solid panels, the rest see-through).
Temple / crimson outlines had solid middles: cleared in the outline, kept as drain-29 / drain-31. -Kind bars2.

Art manager (6 Dec 2026, NOT seen in game; NEW FILE modules\art-manager.lua = full client restart; user: "the art section should now host a full inventory of all our art and frames and power bars with FULL edit layout"). Two Art tabs: Overview (first, via O.TABFIRST["Art"]) = a tile per art family (marks, crests, window frames, borders, outlines, fills, dragons, bar end art, custom media) with count / in use / Open, All window frames on/off, and a table of every unit frame's art with Edit; Unit frames (artunits) = frame chips, live mock frame (pfUI.api.CreateStatusBar holders + octoBorder / octoDragon parts, UO.BarArt / Border / Dragon on it, health / power % sliders), tabbed picture galleries (border, health outline, health fill, power outline, power fill, dragon) setting the frame's own o_* keys, Use on every frame / Clear this frame. pfUI.artManager; tests\art.lua.

Bar art, third and fourth sets + per-frame border mirror (6 Dec 2026, NOT seen in game; NEW TEXTURES img\bars\frame-x-<13 keys>.tga = full client restart). User: "more health frames" (Downloads\top power frames.png -> tools\MakeTalentFrameArt.ps1 -Kind bars3: wildroot, felspike, voideye, gearworks, runeforge; the rest of that sheet was the second set again) and "last lot for now do what you can with them" (frames more.png, 8 SOLID plates -> -Kind bars4: middle cleared to the rim either side of the centre ornament, kept whole; stained copper keeps its window ends). UO.BARFRAMES entries may carry mid / cx (centre ornament width / centre x, source px) and capl / capr (end widths) - UO.LayBarFrame uses them instead of BARMID / BARCAP. Both bars list every outline (33 each: gold/steel/frost/lava in both cuts as "II"). Clicking a bar wearing art in the Unit Frames preview opens the Bar art card (UF.HasBarArt); Bar art card has "Pick with pictures..." to Art > Unit frames. c.o_borderflip ("Mirror the border", per frame, off): UO.MirrorStyle + flipped tex coords in UO.Border.

Art > Animations (6 Dec 2026, PARKED the same day in docs\parked\art-anim - user: "leave it out of the next release";
README there says how to put it back; NOT seen in game; user: "do all but
the pipes and gears for now add a menu ingame for all this alongside the art window"). pfUI.artAnim wraps UO.BarArt /
UO.Border to track frames (weak table); one driver frame, OnUpdate at 30/s, hidden when every effect is off. Effects,
each C.art.anim_* opt-in: gem (ADD copy of the outline's centre slice, texcoords o.midu0..midu1 set in LayBarFrame),
shimmer (two gradient halves inside the filled width; 1.12 cannot clip), lowhp (hp outline else border tinted red under
anim_lowhpat), boss (border pulses red when f.octoKind == "worldboss"), window (ADD copy of each window frame picture),
full / heal (flash on sb). anim_speed / anim_bright / anim_lowhpat sliders. Page "artanim" in the Art group; tests\art.lua.
Not done: pipes flicker, spinning gears (user said later).

Christmas skin (10 Dec 2026, NOT seen in game; NEW FILES + TEXTURES = full client restart; user: "remove all the skins we added ... this as our main skin")
- modules\xmas-skin.lua (pfUI.xmas: frame, red buttons, snowflake sliders, 69 bulbs in 3 groups glowing in turn, slow = 5 s), modules\home-options.lua (Home page + lights options), img\xmas\*, all cut from docs\src\xmas-skin.png by tools\MakeXmasArt.ps1 (`-Check <dir>` for check pictures). Options: art.xmaslights slow / faster / steady / off, art.xmascolor warm / party.
- Lights default to faster + party (user, 10 Dec 2026).
- Top bar: Leaderboards & OctoRanks, Keybinds, Profiles, Quality of Life, Home, Window Scale. Bottom: Reload UI, Move Frames, Add-ons, Background, Language, Save Layout, Close. Sections reached from a bar have no sidebar row (O.TOPENTRY).
- ONLINE asks `.server info` at most every 5 min and hides only its own reply; unproven from the addon (works for the bots).
- The old window frames and the talent / profession / spellbook / character / friends page art are parked in docs\parked\old-frames (README there). Unit-frame art (dragons, crests) stays.
- Look at the window without the game: PFUI_SHOT=<dir> on tests\run.ps1 writes page dumps (tests\windowshot.lua), tools\windowshot.html draws them (needs tex\ = img as .png and fonts\ beside it). A few GetPoint tests fail in that mode only.
- PowerShell: [Math]::Min(1, $double) rounds to int; write 1.0.

Floating whispers, map menus (10 Dec 2026, NOT seen in game; dennis on Discord)
- C.chat.whisper.place "chat" (default) | "float": with the new chat the whisper window can float again (WH.ApplyPlace, CB.Apply; layer HIGH, opens above the left chat until dragged, ResetPlace). Whispers button: left = open / shut it, right = the Whispers page. Chat & Panels > Whispers > "The window sits".
- Inside the chat the window ends above the info strip (WH.BottomRoom): fps / clock / friends drew through its typing box.
- map.lua Z.HoldMenus: the stand-alone pfQuest's and ModernMapMarkers' menus sit on WorldMapButton, inside our zoomed picture; they move to WorldMapFrame, stacked top right. The bundled pfQuest's were right already.
- Raid visuals crash (10 Dec 2026, Rcee at Firemaw; cause NOT proven, no crash file yet): pfUI draws nothing, BigWigs' Areas.lua does through ducielperf.dll (at Firemaw: Shadow Flame / Wing Buffet cones). pfUI's switch off now also calls BigWigsAreas:RemoveAll. DucielPerf 1.0 came out 9 Dec; the Octo Installer still pins 0.9.67. 1.0's notes name no drawing crash; 1.0.1 (unreleased) adds Logs\ducielperf_crash.log.
- DucielPerf download (10 Dec 2026): the octowow.st mirror keeps only the newest release (0.9.67 = 404); tools/install_dlls.ps1 and the Octo Installer (Windows + Linux) now fetch the same pinned 0.9.67 from git.duciel.dev.
- Then moved to DucielPerf 1.0 the same day (user: "just switch it to the new version"); SHA-256 checked on downloads from both sites. NOT run in game yet.

Old-DLL warning (10 Dec 2026, NOT seen in game; NEW FILE modules\dll-check.lua = full client restart)
- DC.NEWEST is held against what each DLL tells the game: a box 12 s after login (once a day), a red card on Home, Settings > DLLs. C.perf.dllalert "0" = no box. Raising a pin in tools\install_dlls.ps1 = raise DC.NEWEST too (tests\dllcheck.lua compares them).
- DucielPerf tells add-ons its version only as WeirdUtils.ducielperf; DucielPerf_GetVersion is a DLL export (the Performance page never showed a version because of it).
- AuctionQueryThrottle does not tell a version (UnitXP_SP3 does since v91); SuperWoW says 2.2 for every build of 2.2. Newness is what THIS pfUI knows, so people hear of a new DLL only after updating pfUI.
- Whisper buttons on the chat bar (10 Dec 2026, dennis; NOT seen in game): Add player / Days / Invite / Target / Who always used the top room, where the Top bar and Header layouts put the bar itself. There they now sit in R.cvRow under the bar and WH.Drop moves the conversation down by that row.
- Recipe colours (10 Dec 2026, Keeyn; NOT seen in game): the profession list reuses its rows, and PO.Paint set category words white on the FontString, which beats Button:SetTextColor from then on, so recipes on that row stayed white. Use b:SetTextColor on rows the client colours itself.
- Mac (10 Dec 2026, Deathanu): install-linux.sh 1.7.0 runs on a Mac (bash 3.2 / BSD tools; tests/mac.sh there, .github/workflows/mac.yml on a real Mac). Its PC report says os = "Mac": PC.OnMac, a Mac card on Performance, Mac steps in the old-DLL warning.
UnitXP_SP3 v93 + missing letters (10 Dec 2026, NOT seen in game; NEW FILE modules\unitxp.lua = full client restart)
- v92+ keeps every setting as a CVar UXP_* (README of brues-code/UnitXP_SP3): Settings > UnitXP (pfUI.unitxp: Here, Version, Ready, Get, Set). Its add-on is inside the DLL and loads before pfUI. It caches CombatText / NotifyFlash / NotifySound: UX.Set runs its FPS box's OnEditFocusLost so it reads them again. Its window is skinned by widget kind (after brues-code's pfUI).
- The game has its OWN UnitXP (experience). Ask pfUI.api.libclient.HasSP3() before UnitXP("distanceBetween" / "inSight").
- Missing letters (dennis, after a new UI scale): WoW.exe 0x5CFC50 sends a font's 256x256 letter picture to the card once (0x58AC70) and clears the dirty flag (+8) without a check; a lost send = an empty letter with its space kept. Font pages: 8 per font size, 0x5CABD0 hands out letters, 0x5CF4D0 makes the page. /fixtext = scale nudge + RestartGx. Why the send fails is NOT known (memory is likely).
- Crash "instruction at 0x00000000" on Reload UI (Lev): ReloadUI only sets a flag (0xB4B3F4), so it is not our button; a DLL called an empty address during the reload. They had nampower 4.x. Needs their Errors\*.txt to go further.
- #132 at 004492E5 (.tga) / 005A87F1 (.blp) = a picture over 512 x 512 unpacked past the game's one decode buffer. ClassicAPI (DimensionGate.cpp) and DucielPerf 0.9.67+ (texguard, logs it in Logs\ducielperf.log) guard it. Our img\xmas\frame.tga was 1024 x 1024 (1.4.34-1.4.37): now frame1-4.tga, guarded by tests\xmas.lua. Skillgore (10 Dec 2026, BigWigs + DucielPerf, not pfUI) had the same crash: BigWigs has nothing over 512.
Loot key, one click, master looting (10 Dec 2026, NOT seen in game; new key binding PFLOOTALL; modules\autoloot.lua, modules\loot.lua)
- User: "work with ducieperfs loot all mobs keybind ... when people are masterlooting seemlessly"; "i have to right click loot a few times ... i want it PERFECT".
- Why clicks failed: (1) our LOOT_OPENED shut EVERY window during a pass and up to ~1 s after it ("closewin", now gone: ClassicAPI's walks hide their own windows, since June 2026, so it only ever shut the player's). (2) The client refuses a loot request while another is out (player +0x1D28), so a click during a walk is lost. AL.OnClick remembers the corpse (GLOBAL_MOUSE_DOWN's mouseover) and StepClick asks again. (3) loot.lua errored on an item without a quality yet (unseen item): empty window; now drawn and redrawn (L.waiting).
- DucielPerf / WeirdUtils: bindings "Loot All Corpses" / "Loot Corpse" call the GLOBAL LootAllCorpses([max]) (dp src/modules/interact.cpp: right-clicks each, sets your target, 1.5 s per open window). AL.Hook replaces the global and C_Loot.LootAllCorpses (ClassicAPI's AOELOOT key) with AL.GlobalKey / CapiKey; the originals stay in AL.origGlobal / origCapi and run without ClassicAPI or with C.autoloot.key "0".
- Master looter: after a sweep AL.MasterQueue lists corpses holding loot at or over the threshold (or of unknown quality); StepHand opens one at a time, HandWindow gives you what doesn't bind below C.autoloot.mlleave ("4" epics stay = default, "3" blues too, "all", "0" none; AL.LeaveQ; a quality under the loot threshold switches to the item-by-item pass) and leaves the rest open with the key (or mlopen after automatic passes, never in combat). WhoDidIt.AutoML on = nothing given by us.
- st.known: corpses with only group / filtered loot left are not asked about again for 60 s (600 s once handed out), so passes no longer run at every stop in a raid. The key ignores it.
- ClassicAPI's scan field is coin (we read money): coins stayed on corpses whose items the filter left. A walk may run long (0.2 s a corpse): never time it out while IsScanInProgress.
- tests\autoloot-keys.lua simulates client + server (latency, one request at a time): clicks at 8 moments into a pass.

Clean unit frame looks (10 Dec 2026, NOT seen in game; NEW FILES + TEXTURES = full client restart; user: "reset back to standard frame ... HIGH QUALITY normal frames ... optional player portrait ... very simple")
- modules\unitframes-clean.lua (pfUI.ufClean = CL): C.unitframes[unit].o_clean "" | split | slim | inset | strip | bold | card | round | float. CL.Lay runs after UO.Configure and re-anchors hp / power / portrait / texts INSIDE the frame pfUI sized; no size setting is changed. pfUI's backdrops are hidden (holder.octoNoBack, also read by W.Underlay). Bar plates are textures on f.hp / f.power, the big plate on f, the portrait's on f.octoPtBack, one level UNDER portrait.model (pfUI keeps the model on level 1, below f.portrait's own textures; drawn on f.portrait they hid the 3D model, seen in game 10 Dec). CL.Levels = inset power over health, corner covers; UF.Tame calls it after Restrata. Off with o_bz or the Tukui layout.
- Power bar place / width settings do nothing while a look is on (Height does, except slim and inset).
- o_port2d = a flat portrait per frame (api\unitframes.lua RefreshUnit). img\bars\clean-*.tga from tools\MakeCleanArt.ps1.
- modules\unitframes-looks.lua = Unit Frames > Looks (key uflooks); tiles are CL.Lay on sample frames. CL.Pick / Portrait / SwapSide / Picture / Colour / ClearArt / Reset / Undo (8 steps, this session only). Standard = pfUI_profiles.Octo over configDefaults; UF.NOCOPY keys and click casting kept. Frames tab: Reset... (UF.ResetMenu).
- tests\unitlooks.lua; with PFUI_SHOT it writes uflooks-1..3 and ufframes. windowshot.html now draws mirrored textures.

Unit frames on one page (10 Dec 2026, NOT seen in game; user: "all the options and art for them should be in ONE PLACE AND EASY TO USE")
- Unit Frames > Frames (ufframes) is the only unit frame page; uflooks and artunits are O.ALIAS of it. This replaces the "Looks page" and "UF.EliteCard / UF.BorderCard / Bar art card" of older notes.
- UF.SECTIONS: looks (open = 3 cards), art, bars, text, auras, icons, frame ("Fade & glow"), raid, all. Opens on looks.
- Nothing twice: Show / width / heights / icon on-off / buff + debuff place, count, size live ONLY in the columns beside the preview (UFLeft / UFRight); the rest only on its card. Add a setting to one of them, never both. "Blizzard's own frames" card went (the pfUI Octo / Blizzard switch at the top does it).
- LK.Cards(p) (unitframes-looks.lua) = Pick a look, Portrait, Health bar colour. AM.Card(p) (art-manager.lua) = the gallery with tabs border, hpframe, hpfill, pwframe, pwfill, crest, dragon; AM.Open(tab, unit) goes there (Art > Overview). Both act on UF.cur + the frames lit under "Also change" (UF.linked, chip "all", UF.Picked()).
- UF.previewFill (0-1) holds the preview's bars; cleared by UF.SetSection.
- The test mock keeps a widget's width in .w: never name an own field b.w.
Names cut to "..." at UI scale .711 (10 Dec 2026, NOT seen in game; dennis' reputation window)
- WoW.exe 0x771EC0 shortens texts: a box within 1e-5 of the line height is used as it is (0x771FB8), but 0x5C22C2 refuses a line more than 9.5e-7 higher than the box, so no letter fits. A 3-digit scale (.711 for 768/1080) lands in between when box = font size (reputation names 10, headers 12). pixelperfect.lua own() makes a rounded pixel perfect scale exact; character.lua gives the reputation texts higher boxes. /fixtext does not help this one.
- With pfUI's own fonts the names are size 11 and miss the gap; the case needs "Use Original Game Fonts" (headers hit it either way). Not asked of dennis.
- UnicodeFont (Daribon) only sets ChatFontNormal + NAMEPLATE_FONT, an 8.4 MB font. Lexara = github xnobus/lexara112, leaves the client's measuring alone.
Corpse you walk up to: window swallowed (10 Dec 2026, NOT seen in game; modules\autoloot.lua, tests\autoloot-keys.lua)
- User: "it just glitches down and loots nothing opens no window". Right-click a corpse out of reach: the game walks there and asks itself. Our "stop" pass started .15 s later; ClassicAPI's Request::Send returns true when the player already holds that corpse (the game's own request), so the walk took the answer, hid LOOT_OPENED and shut it. AL.OnClick ignored clicks out of reach. Now st.click.far blocks passes until you are there.
- Empty corpses that stay lootable (others' loot) are in st.known for 60 s: ScanNearbyLoot, unlike LootAllCorpses, does not remember them. In a fight, mlopen corpses wait (st.later, st.known emptied at PLAYER_REGEN_ENABLED). AL.SayLeft: the key names what it left.
Clean names and marks over friends (10 Dec 2026, NOT seen in game; modules\nameplates.lua Clean, plates.lua P.SetClean)
- User: "our markers over our heads they are out of scale and hiding behind stuff". Names and marks over heads are drawn by the client in the 3D world (grow up close, cut by geometry); no DLL gives world-to-screen. C.plates.cleanfriends (opt-in, Nameplates > Look): friendly plates become name + mark only (cleanmark px, cleansize %), one scale, 1 px parent (no pushing apart), no mouse, name lifted over the head. Own character and people out of plate range keep the game's mark; DucielPerf raid_icons_walls is a switch on the same card.
- Also fixed: in every name-only plate the raid mark vanished with the hidden bar (its parent), and friendclassnamec did a full plate update every frame (class colour written into cache.namecolor).
Filtered loot without a scan (10 Dec 2026, NOT seen in game; modules\autoloot.lua, loot.lua, tests\autoloot-keys.lua)
- User, after the fix above: "recheck the looting its still iffy". Loot filter on = item mode: ScanNearbyLoot opened and released every corpse, then LootUnit opened them again. A scan that waits (you move) keeps taking the answer to your own click, hides the window and shuts it. Now no scan: AL.Run queues AL.Near(), each corpse is opened once, AL.ReadWindow records it (st.seen replaces the scan result), TakeWindow, Close, next at once. Casts, moving and clicks come between corpses (a loot request breaks a cast).
- An unanswered CMSG_LOOT stays held by the client and refuses all later loot; CloseLoot without a window does not free it. Unstick(guid) = C_Loot.LootUnitItem(guid, 0), which releases after 180 ticks. Used on a timeout and on the 2nd / 3rd try of a click.
- AL.Look: twice a second, standing still, a fresh lootable corpse starts a pass (3 tries, 10 s apart). AL.Unseen: pfUI's loot window is not shown for corpses pfUI empties itself. This WoW.exe has the quickloot patch (75 at 0xC1ECF): a plain right-click takes everything by itself.
- pfUI_cache.loottrace = the last 300 steps (saved at /reload or logout), /autoloot trace prints 25: READ IT FIRST on the next loot report.
Solid frames, no fading (10 Dec 2026, dennis + user: "NO FADING ... MAKE ALL THE FRAMES SOLID"; NOT seen in game)
- Frames are there or gone; nothing dims by time or idleness. Never add a fade-when-idle option again. Removed: Frame Fade (parked in docs\parked\framefade), chat-bar fade when idle, chat line fading, tabs on mouse-over, the panels' autohide (it had no off until a reload, so an unticked panel kept going), swing Fade when idle, gcdbar Fade time.
- Kept, but instant: EnableAutohide (action bars on mouse-over; fadeTo = opacity without the mouse), minimap elements on hover, marker bar, OctoRinse title, combo bar with no points. Cast bar: .15 s after the end, .4 s red when it failed.
- Kept on purpose: raid frames dim out of range / sight, dots' crowd control rows, opacity sliders, effects (damage text, glows). tests\solid.lua.
- The header watch (10 Dec 2026): hands = img\xmas\hand-*.tga turned by X.Turn (8-number SetTexCoord), set once a minute by X.PaintHeader; after MakeXmasArt.ps1 run tools\MakeWatchHands.pl.

## Text & fonts page, whole pixels (10 Dec 2026, in 1.4.42, not seen in game)
- `modules/text-engine.lua` (`pfUI.text`): E.PLACES = 21 places by frame name patterns. Each FontString found gets its own SetFont /
  GetFont / SetShadowOffset / SetShadowColor (instance methods; the client's metatable __index is a C function, so it cannot be
  hooked once for all). The module's own values are kept in `o.octoBase`, GetFont answers with them, so "read + 2" never adds up.
  Frames are found with EnumerateFrames (120 per update, again every 6 s) and ONLY while a setting is on. Nameplates are tagged in
  P.Configure. C.text[place] = font ("" = as Everything, "own" = pfUI's), style, size (added), shade.
- 3D = outline + solid SetShadowOffset of 10 / 16 % of the letters' height in whole pixels. No copies of the text.
- `modules/text-options.lua`: page `sttext`, /fonts, /pftext. Gallery = pfUI\fonts and custommedia\fonts ("+").
- `modules/pixelsnap.lua`: every CreateBackdrop / W.Flat border is in the weak table pfUI.edges; a pass gives frames with their own
  scale a border of whole pixels at that scale, puts layout-mode frames on a whole pixel and thin window lines at whole pixels.
- api.lua: UIScale() (the real scale, also under .64), ScreenPixel(scale), Px(size, movable name). GetPerfectPixel read the uiScale
  CVar (clamped .64-1) and was capped at 1: both fixed. New sizes of icons / bars / gaps: go through pfUI.api.Px.
- tests/text.lua. tools/windowshot.html draws each font file, outlines and shadows now.

## Auto Loot: In a group, take (11 Dec 2026, in 1.4.42, not seen in game)
- C.autoloot.grouptake all (default) | green | coins: AL.GroupTake / AL.Decide, only under the threshold and only grouped. Nothing of
  ours sets the loot threshold (checked in every add-on).

## Speed, macro icons, calmer options window (21 Dec 2026, committed after 1.5.0, NOT seen in game; NEW FILE modules\macroicons.lua = full client restart)
- Macro icons (Big Ouwl): the client's EditMacro / CreateMacro take a string as an icon file NAME and Lua numbers pass as strings, so
  a numeric icon is saved as "3" (Interface\Icons\3, blank). Not a ClassicAPI version bug: ClassicAPI only fills in #showtooltip icons
  while the stored icon is the question mark. modules\macroicons.lua repairs stored ones and every reader of GetActionTexture is guarded.
- SCRM /startattack uses the real swing state (scrm\*.lua, kept by tools\Sync-SCRM.ps1).
- Speed: tests\run.lua PFUI_FRAMEPROF=count = exact Lua instructions and game calls (the ms clock is too coarse);
  PFUI_FRAMEPROF_WHO=<frame name> = which lines of it call the game. Idle 1424k -> 1189k instructions/s, 41.6k -> 29.9k game calls/s;
  own spell hit 281 -> 200 calls, own melee hit 123 -> 77. tests\speed.lua holds the "same answers" checks.
- Proc glow: lines go round corners, macros glow for the spell they cast (AB.MacroSpell, needs ClassicAPI), "few" list + full round / 2 s.
- Window Scale slider sizes the window round the knob while dragging (O:ApplyScale(s, hold), ws.pad).
- Options window, less clutter: sidebar power sign only under the mouse, red stays while off (O:PaintPower, O:RowOver); one text tone, grey
  = off (O.FEATURED is gone); W.Heading leaves its name out when tab or section says it; What / Why / How lines are in the "How it
  works" tip, the box only with B.Store().guides; pfUI Octo / Blizzard strip on the section's first tab only, on all while something is
  the game's (O:LayoutSwap); one page = no tab; Settings in Simple hides pfUI's old pages.
- Home > "Clean screen while idle" = FF.Clean (frame fade with bars, buffs, meters, panels; own choices are kept). Off by default.
- Pictures of any page: PFUI_SHOT_PAGES="abbuttons:glow npgeneral" and PFUI_SHOT_SIMPLE=1 with PFUI_SHOT (tests\xmas.lua). A white box
  there is only W.flash caught mid-flash.

## Themes for everything (21-22 Dec 2026, NOT seen in game; NEW FILE modules\themes.lua = full client restart)
- Settings > Themes, /pftheme. A theme = every LOOK setting of every module (TH.IsLook: name has a look word, no size / place /
  switch word; SKIPKEY = look words that are switches or the user's own lists; EXTRA = looks whose names say nothing).
- TH.Apply writes only look settings that exist: a pasted theme string cannot switch features on. A font this PC lacks is skipped.
- TH.Keep saves the look you have as "Before <theme>" and never writes over a kept one; the same look is not kept twice.
- Everything a ready-made theme sets must be captured (tests\themes.lua checks it), or going back leaves it changed.
- Buttons read the text boxes themselves: W.Edit only stores on Enter.

## Wide options window, combat pass, memory (22 Dec 2026, NOT seen in game; no new game files = /reload is enough)
- User: "COMBAT NEEDS TO BE SUPER SMOOTH", settings "never duplicated", "save memory anywhere", window "as clean as" EllesmereUI's.
- Window: landscape, cards in up to three columns, one place per setting (tests\options-audit.lua, PFUI_AUDIT_OPTIONS=<file>).
- Measure a fight: `PFUI_FRAMEPROF=raid` + LuaHost tests\run.lua (tests\raidprof.lua, ~15 s, 40 players, ~480 events a second).
  PFUI_RAIDPROF_WHO=<part of a handler's name> = its lines (-O instructions, -L game calls); PFUI_RAIDPROF_KB=1 = garbage only;
  PFUI_RAIDPROF_DLL=1 = ClassicAPI's combat log feeds the meters (what most players have). RAIDPROF-1 = single moments (stance, roster,
  gear). "RAIDPROF meters" must stay 41 people / 182129 damage (523509 with DLL). Compare only runs of the same raidprof.lua.
- Rules it left: raid frames leave OnUpdate at once (octoIdle); uf.FULL_PER_FRAME full redraws per drawn frame; action buttons 12 per
  frame, hidden ones go stale; meter lines get only new numbers while their look is the same (LookRev / SameLook: a NEW look setting
  must be in C.meters or the window's table to be noticed); one meter window per frame; pixelsnap looks at one frame in a fight.
  tests\combat.lua guards them.
- Fight recorder: /pfperf raid (on, reloads; again = off), /pfperf fights. Saved in pfUI_cache.fightrec (account SavedVariables pfUI.lua,
  after /reload): fps, low = slowest second, slow = the 20 slowest frames with the scripts in them, top / parts in ms a second. For the
  80-bot raid on the test realm: play a fight, /reload, read that file.
- Memory 12.3 -> 9.8 MB (PFUI_MEMWALK=1; PFUI_MEMWALK_IN=<pfUI key> shows what is inside one owner): the options' sidebar was rebuilt
  for every page added at login (10,000 pieces); now O:NavDirty() + built on first read. pfSellData is one text (pfUI.PackedList, ids
  must go up); never pairs() over it. pfUI.module[x] is `true` once started.
- Look at the options pages as pictures after touching the sidebar: pfUI's old category list stood over the page for an hour.

## Glows fitted, ten different ones, light (22 Dec 2026, NOT seen in game; /reload is enough)
- User's pictures: glows .53 of the size of what they surround, too high; "GLOWS JUST LOOK SAME SAME ... LAG". Cause: 728dac5a (1.7.0)
  placed them by GetWidth / GetHeight, and this client gives far too small a number for a frame sized by its anchors (honor.lua HN.Wid
  met it too). RULE: measure such a frame by its edges (GetRight - GetLeft), or better, anchor to its corners.
- The wrong height (< 26) also put every style into one plain cloud (g.soft). That mode is gone: thin rows get the picked style.
- octo-glow.lua: a ring = one frame with nine pieces placed once; swelling moves that frame. 1,220 -> 125 game calls per draw for the
  ten previews, 60 draws a second at most. Each style has its own mix of line / cloud / lights / fill (tests\run.lua checks no two match).
- Pictures: PFUI_SHOT_NEW=<seconds> PFUI_SHOT_PAGES="stlook:glow" (":tab" now works on every page with tabs).

## Buff time gone, small coins, cast bar jumping back (22 Dec 2026, NOT seen in game; /reload is enough; Morlitanan on Discord)
- Buff time text: a timer started this very frame has start == GetTime(). cooldown.lua's "start < now" sent it into the 2^32 wrap-round,
  less than nothing left, text hidden. CooldownSoon (22 Nov) sets a timer only once, so it never came back. RULE: start == now is normal;
  only a start more than a day ahead is the wrap-round. UpdateConfig also clears cdStart, so a changed setting shows at once.
- Cast bar 98% -> 92% -> 100%: with ClassicAPI the cast ends a moment before libcast's own copy (from SPELLCAST_START, later by the
  latency), and the bar fell back to that copy. libcast.lua FromLog: a cast ClassicAPI has shown is over when ClassicAPI says so.
- Coins in tooltips: SmallMoneyFrame writes in NumberFontNormal; tooltip.lua gives its buttons GameTooltipText (SetTextFontObject).

## Loot: black empty box, corpse asked twice (22 Dec 2026, NOT seen in game; /reload is enough; user's video + own loottrace)
- Video (friend, Dreadmaul Brute): kneels three times, an empty box for .25 s twice, the corpse keeps sparkling, the third time it goes.
  loot.lua showed its window with no row in it; now ShowRows makes it invisible (alpha 0) until a row is there.
- User's trace: "took ... left 0", .1 s later "ask" the same corpse, "no answer" for 1.1 s. A request without an answer blocks ALL looting.
  autoloot.lua Rest(guid, 2): a corpse just emptied is left alone 2 s (10 s when nothing at all was in it), by st.known.
- A click made while our request hangs: its window was taken for ours, hidden and shut. OnOpened now gives it to you.
- NOT explained: some corpses still held one slot after "took 1 of 1". Read on GitHub: ClassicAPI src/loot (an empty window on a lootable
  corpse = loot for someone else) and vmangos (take, coins and release share one queue, in order: closing early loses nothing there).
  The trace now names the items ("3 slots: coin 2589q1") and the server's reason ("error ... Inventory is full."): READ IT on the next report.

## Loot: the whole pile in one (22 Dec 2026, NOT seen in game; /reload is enough; user: "one auto loot should loot EVERYTHING IN ONE")
- Cause: the loot filter's starting rules (Quest items = take, Grey items = leave) were on for everybody, and ANY rule on made
  AL.ItemMode() true: corpse by corpse, never ClassicAPI's LootAllCorpses. Now only a Leave rule does (LF.Leaves), and the grey rule
  starts off; an untouched old list gets it switched off once (C.lootfilter.greyoff). Changed lists are left alone.
- One right-click loots the pile: OnOpened (yours, Auto Loot on, no Shift) sets st.pile, OnClosed asks for a pass ("pile").
  Your window is shut the moment its slots are empty instead of after .3 s. A corpse where you left something: known for 60 s.
- Master looter: same area loot first, then MasterQueue / the hand-out rules as before.
- Still corpse by corpse: your own Leave rules, "In a group, take" not on Everything, master looter whose leave quality is under the threshold.
- Reminder (same day, user: "pop up and remind you once a session as it leaves loot", all such rules OFF as standard): AL.LeftOne marks it when a
  rule of yours left an item, StepRemind asks after the fight: "Switch off" (AL.LeftBy: Leave rules off, In a group = Everything, master looter
  back to Leave epics, then loots again) / "Keep it". Session = pfUI_cache.lootremind[name], a load within 120 s of leaving is a /reload.
  C.autoloot.remind = "1". Master looter's "Leave epics" is the standard and does not remind.

## Pages squared up, combat text overhaul (22 Dec 2026, NOT seen in game; /reload is enough; user: "everyone hates killing blow message", "own scroll areas ... right clicks on areas similar to our cdm preview")
- Pages (f730292d): menu row, centred pages, each page its own preview. CT.Mini(box, onPick, mode): nil = map, "plate", "letters".
- Killing blow: db.killStyle "number" = a skull on the hit that killed (EV:Kill / EV:Hit / EV:LateKills, .5 s wait, else a normal line in
  Messages), "line" = the message. Never big by default. Rewards add up in one line for 3 s, the same message counts "x2" for 1.5 s.
- Sharp letters: CT.Letters sets the font at whole screen pixels (never SetTextHeight), CT.Snap puts texts on whole pixels; nothing is sent
  while nothing changes.
- Own areas: db.own / names / gone, CT:NewArea, RenameArea, RemoveArea, Send, Unsend, BringHealing; at most 6. CT.AREA_ORDER = shown now,
  CT.AREA_ALL = all with settings; both are made by CT:Order(), so never keep a copy.
- Right-click menus: W.TreeMenu(lines) in octo-widgets.lua (list + list beside it, stays open after a tick); CT.AreaMenu, CT.ScreenMenu in
  sct-preview.lua. The map is fitted to the areas (Fit), measured again after a drag; its samples are messages that really go there (EV.Sample).
- Look "Clean" is the new standard. CT.Upgrade (db.system = 2, once): untouched settings get Clean, picked or changed ones stay; the old
  big + crit killing blow is switched off for everyone. The old standard is the look "Fountain Octo".
- Gryphons page: 37 art buttons removed, the Art menu has them all.
- Same day, after 1.7.3 (NOT seen in game; user: "2 options. OVER NAMEPLATES / SCROLLING AREAS", "Make all these CLEAR AS FUCK"): WhereLead =
  two big buttons on top of ctplates and ctareas (CT.OnPlates / SetWhere; db.was = the area each message had), "Plate off screen? Show it in
  a scrolling area" under them. W.Pin's 5th argument lead = { height, build }: stays above the preview, also when it is folded.
  W.HowTo draws one bar on every page: gold "EDIT IN THE PREVIEW", a button per key; zoom keys only under "?". Pages without their own line
  get it from W.PINHOW[page key] (octo-options.lua). A new editable preview: call W.HowTo or add its key there.

## Section buttons and right-click menus on every preview (22 Dec 2026, NOT seen in game)
User on a stack of folded headers: "tidy up and make a new way to display all this info ... hidden and hard to read ...
overwhelming all menus do"; then on the Unit Frames preview: "make this preview squared fully interactable ... all menus can
use right click options on preview to help reduce UI load and make it clear what everything does".
- Cards never fold any more (W.IsOpen is always true; o.folded only still marks a card as an extra for Simple). Title = gold
  edge + band. Long pages show one group at a time: O.CardTabs draws big equal buttons (max 6 a line).
- O.SECTIONS (octo-options.lua): page key -> { { button, { card titles, "*" at the end = starts with } } }. O.AutoSections
  puts the buttons above the first card after a page is built. A NEW card on a listed page goes in that list (else it lands
  in the last section). Pages calling O.CardTabs themselves (and Unit Frames, Action Bars > Buttons) keep their own lists.
  tests\run.lua checks every title, that names fit, and Find a setting. O.tabMem = last open section, this session only.
- Right-click on a preview: W.Check / Slider / Dropdown / Color each leave a record in card.ctls; W.PartMenu(page, card,
  { back, extra, name }) makes a W.TreeMenu of them (On / Off, - value +, wheel, lists of up to 20 beside it, colours open
  the picker, Put it back, Open its page). No card = the whole page, card by card. So menu and page can never differ.
- A preview part: W.PartClick(button, function that opens its card), or W.ByClick(fn, opt) inside an own OnClick. While
  W.rightMenu is set, plates OpenSection and O:Open show the menu instead of going there. Empty space: W.Pin and W.ZoomBox.
- W.Ctls(build) = the settings a builder would make, nothing drawn (UF.Quick: the columns beside the preview head the menu).
- "Put it back" moved from the right-click itself into that menu. Previews with their own menus (combat text areas, cooldown
  bars, totem set, target bar) keep them. W.HowTo adds "Right-click" to every bar by itself.
- Unit Frames preview: fitted from the first picture (M.guessed), then drawn at quarter steps of the real size (Whole).
- tests\xmas.lua: PFUI_SHOT_MENU="Buffs/Where" draws a page with that menu open.

## Fast search, combat text off is off, names per area (22 Dec 2026, NOT seen in game; NEW FILE modules\search-index.lua = full client restart)
- "Find a setting" was slow because the second letter built all 53 pages (22,000 frames). Now it reads modules\search-index.lua, made by
  tools\Make-SearchIndex.ps1: RUN IT after adding or renaming a setting and before every release (PFUI_SEARCHINDEX=check fails
  otherwise; part of tests\run.ps1). O:Reveal builds only the page you click. Dropdown lists are made on the first click (W.MiniDrop f.MenuOf).
- Same lag elsewhere: OctoLoot (OL.StartSearch, a part a frame), /db browser (one kind a frame, also in tools\Sync-pfQuest.ps1), key
  bindings, gear icon picker, bags (item texts read a few a frame from the click on).
- Area / nameplate menus: Crits, Glow, Colours (CT.PlaceCtls), "Mob or player name" and "Spell name" (EV.Says(place, "names" / "spellNames"):
  the place's own value, else db.names / db.spellNames; the switches on Text and filters clear the own values).
- Discord "I have it turned off" / "I cant tick it off", four causes: (1) Test switched it on for good - now db.testOnly, off again after
  the test or at login; (2) the sidebar's switch (C.blizz.combattext) and db.enabled were apart - CT.SameSwitch, off wins at login; (3) off
  switched Blizzard's scrolling text on for everyone - off now puts back db.gameHad, and db.gameOff keeps what you switched off;
  (4) unticking a message in a menu sent it to its usual place (CT:Unsend) - now it is off.
- Nameplate distance needed a touch every login (Morlitanan): P.TouchPlateRange moves the CVar by 1 yd and back, 3 times after login.
  A guess at the cause: the DLL takes no notice of the same number again. Ask if it holds.
- Open: ProcDoc shows Lacerate on any target. It looks for a BUTTON with Lacerate's icon and asks IsUsableAction: a macro showing that icon
  counts as usable with any target (likely, not proven). OctoProcs asks by spell name. Also open: the game's own numbers miss last hits.
- After 1.7.5 (user: "clicking any of these does nothing just closes menu"): the click-outside handler (GLOBAL_MOUSE_DOWN, octo-options.lua)
  did not know W.tree.sub, the list beside a right-click menu, so with ClassicAPI no click in it ever arrived. A menu with a second window
  sets m.sub. W.TreeTip keeps the tooltip off the menu. Broken in 1.7.3 to 1.7.5.
Stats tab, pet mood, Lacerate (22 Dec 2026, NOT seen in game; NEW FILE = full client restart)
   User with a picture of another addon's "Stats" tab in the character window: "could we make our own version of this and
   make it clean and skinned and perfect". That addon was not found (not in AddOns, FrameXML, DLLs). modules/charpage-stats.lua
   (pfUI.charstatspage = ST, /pfstats, C.charframe.stats, opt-in; option on Quality of Life > Honor, "Character window").
   - Numbers: OctoBoards' own counts (LB.Me().all / .week) + pfUI_cache.stats[name-realm] (kills by type, bosses, killers,
     places, gold in / out, groups, battlegrounds) + the game (skills, reputation, mounts, honor, time played) on open.
   - In a fight only the last line that hurt you is remembered (no parsing); ST.Died reads it .5 s after PLAYER_DEAD.
   - Time played: RequestTimePlayed once a session with ChatFrame_DisplayTimePlayed silenced until the answer.
   - The tab is CharacterFrameTab<numTabs + 1>, made at PLAYER_ENTERING_WORLD; stays away if a tab is called "Stats".
   - tests\charpage-stats.lua; with PFUI_SHOT it writes charstats-*.js pictures.
   Pet happiness sign "gone out of nowhere since latest update": o_happysad ("only when unhappy") was "1" for everybody and
   did nothing until 1.4.76 repaired it, so a happy pet's sign went. Default "0" now, old "1" reset once (o_happyonce).
   ProcDoc shows Lacerate on every target (Morlitanan): ProcDoc takes the FIRST bar slot with Lacerate's icon and asks
   IsUsableAction; a macro with that icon can always be usable (likely, not proven on their PC). The real spell 48049 needs
   aura state 6 (a crit). SCRM only publishes the icon. OctoProcs asks by spell name. Also: a usable answer of 0 is a no now.

## Hidden buffs, one price line (22 Dec 2026, NOT seen in game; /reload is enough; Discord, a hunter)
- Coins "still smaller": measured in their picture, the digits were as tall as the other text (the SetTextFontObject fix works). They looked
  small between the game's little coin icons, and the same price stood above as "Sell:". sellvalue.lua no longer calls SetTooltipMoney:
  one "Sell: 5g 91s 86c" text line. At a merchant the game still draws its own coins.
- Buffs > Hidden buffs: buffs.hidden (whole names, # between them) and buffs.hideserver (opt-in). Ctrl + right-click a buff on the bar hides it.
  The buff row, the consolidated box, the player frame and "Your buffs" timer bar follow. "Hide the tracking buff" moved to that tab.
- Server's inner buffs, attribute 0x80 (hidden) in Spell.dbc yet sent by OctoWoW: Defensive State 5301 5302 13358 16092, Defensive State 2
  24948 24949, Berserking 23270 23301 23303. The troll racial's effect is 26635 and stays. Told apart by id (SuperWoW GetPlayerBuffID,
  +65536 when negative); without it by the tooltip (inner Berserking has no text line).
- api.lua PlayerBuffIndex works the slots out once for a pass 1, 2, 3 ... (n ~= last + 1 starts a new one).
- buffwatch.lua: the bars' Always / Never show lists were read once, so a change did nothing until a reload. They are per bar, never the icons.
## Swing timer redrawn, saved lists that sleep (22 Dec 2026, NOT seen in game; no new files = /reload is enough)
- User: "should be full control", "look at the edges of the bars also the shadowing etc make it all perfect pixel"; Discord: "u can't
  change Swing bar texture" - it did change; the old standard colour .1,.1,.9 hid every texture. That exact colour becomes .25,.5,1.
- modules\swing.lua drawing: Pixel(f) = one screen pixel in the frame's units; every size, gap and offset goes through Snap. Borders are
  ST.RINGS (rings of plain lines, cut = round corner), no stretched pictures; the shadow is a frame of its own (img:glow2). ST.LookOf(set)
  reads a bar's look once per layout: a new look setting belongs there. ST.Align puts a dragged bar back on whole pixels.
- Draw touches a texture only when the fill is a pixel longer, the text only when a digit changes. s.dirty = draw on the very next frame
  (swing, shot, target, queued attack). In the 40-player fight: 3079 -> 1713 game calls a second.
- Swings also from nampower: AUTO_ATTACK_SELF / _OTHER (hit info 4 = off hand), only without SuperWoW / ClassicAPI; SPELL_QUEUE_EVENT for
  the queued colour.
- Page: Look has its own button; own texture / border / direction per bar behind the "..." on Show it. PFUI_SHOT draws every style
  ("swing-styles").
- env\tables.lua pfUI.SleepPack / SleepWake / pfUI.sleepers: saved lists nobody looks at are kept as text, packed at logout (table work
  only) after waking and comparing them. Asleep: own profiles (read them with pfUI.Profile(name), never pfUI_profiles[name]), gathering
  zones (GF.ZoneOf(key)), other characters' honor logs, other realms' auction prices. On the user's file: 24,452 -> 13,964 tables.
- VanillaFixes only works at start (it measures the processor's clock for half a second, then stops the game's timer thread): nothing to
  gain per frame. The client's DXVK is 2.7.1 gplasync; 3.x makes the old fixed-function shaders ahead of time and limits upload memory
  (needs a Vulkan 1.4 driver; AMD RX 5000 / 6000 on Windows should stay on 2.x). tests\sleep.lua, tests\run.lua.
## OctoWoW's own Stats tab (22 Dec 2026, user saw it in game: "Looks good")
- In the client since its patch of 15 Dec 2026: FrameXML\OctoStatistics in patch-5 (OctoStatisticsFrame, last CharacterFrameTab<n>).
  skins\blizzard\character.lua dresses it; its per-frame tab fit (OS.fitter, OS.FitCheck) is off, ours runs on open / PetTab_Update.
- charpage-stats.lua: ST.Attach stops there when OctoStatisticsFrame exists (no tab, no counting); /pfstats opens the game's.
- tests\gamestats.lua; OCTOSTATS_DIR=<OctoStatisticsData.lua + OctoStatistics.lua from patch-5> runs the game's real code.
## Graphics version: standard or new DXVK, picked in game (22 Dec 2026, user ran New in game: "Yes, it's better"; for 1.7.10)
- User: "could we keep both options on table for people and let them choose ingame". Settings > Performance > Graphics version
  (perf.lua PF.Gfx / SetGfx / GfxText). No card without OctoGfx.dll, without dxvk3\d3d9.dll, or on Wine.
- OctoGfx.dll v1, source ~/tools/OctoGfx (build.sh, test.c = stand-in for the game). VanillaFixes calls its Load() before the game asks
  for "d3d9.dll"; with New picked it loads <game>\dxvk3\d3d9.dll (DXVK 3.2 x32, SHA-256 6DB168CD...) first, and Windows gives the game
  the module already loaded under that name. The usual d3d9.dll is never touched.
- Choice in <game>\OctoGfx.txt (want, trying, failed). trying=1 from the start until the world's interface loads or 20 s; found there at
  the next start = back to standard. Also back: Shift held, no usable graphics card, a broken file. All tried with test.exe.
- On the user's PC since 22 Dec, set to Standard; before: <game>\DLL-backups\before-OctoGfx-2026-12-22. In the Octo Installer since 3.5.0 ("Graphics choice",
  ticked, Standard until picked; DXVK from its makers' release, SHA-256 checked). No FPS numbers were measured. Shift way back not tried.
## Sell price: coins everywhere, editable (22 Dec 2026, NOT seen in game; /reload is enough; for 1.7.11)
- Morlitanan: "I really like and want the coins look ... just with UI font"; the text line of 1.7.8 with its gap was wrong. User: "make them
  able to edit it also". sellvalue.lua SV.Write draws every price: bags, links and the game's own row at a merchant (_G.SetTooltipMoney
  is taken over for GameTooltip / ItemRefTooltip, _G.GameTooltip_ClearMoney empties the rows). Width: the game's SetMinimumWidth.
- C.tooltip.vendor: show 1 | vendor, style coins | text, label, coinsize, color, showalways (Buy too, price of one for a stack).
  Tooltip page > What shows > Sell price; the preview uses SV.Write too. Right-click a sample = its card's menu (Hot in tooltip-options.lua).
## ProcDoc: "Lacerate is ready" at every action (22 Dec 2026, NOT seen in game; /reload is enough; for 1.7.11)
- Morlitanan uses the real ProcDoc addon (2.5.10). It takes the FIRST button with the spell's icon and asks IsUsableAction (likely a macro
  there: always yes; not proven on their PC), and its alert, gone after 4 s, comes back at every button event (target, mining, smelting).
- addoncompat.lua pfUI.procdocfix (PD): while ProcDocActionFrame's own handler runs, IsUsableAction answers for the SPELL (C_Spell.
  IsSpellUsable by name, off cooldown, only for its window); put back right after, also after an error. ProcDoc's files are untouched.
  Covers every button proc of ProcDoc (PD.SPELLS). OctoProcs (procs.lua) is still parked. tests\procdoc.lua (a stand-in, not ProcDoc itself).
## One buff in every place, price gone on gear (22 Dec 2026, both from 1.7.8 / 1.7.11, NOT seen in game; /reload is enough; for 1.7.12)
- Morlitanan's picture: one new buff in every free place of the row (32 icons). pfUI.api.PlayerBuffIndex kept the slot list of the last pass:
  weapon buffs in a row of their own ask for place 0, so the next pass (1) counted on with the old list, and its "empty" slot now held the
  new buff. Needs hidden buffs, hideserver or hidetracking on. n <= 1 always reads again, and an empty place is checked to be empty.
- Price missing on armor and weapons, an empty line where it was: a transmog add-on ("Not collected", not on this PC, source not seen)
  empties the tooltip and writes the lines again. SV.Write puts a mark (|cffNNNNNN|r) in its line; SV.Look finds it for two frames after a
  change and hangs the coins on it again. SV.watch is hidden the rest of the time.
## Coins flashing / missing with Tmog (22 Dec 2026, from 1.7.12, NOT seen in game; /reload is enough; for 1.7.13)
- Morlitanan: coins flashing on about half the items, missing on some. Tmog = github Otari98/Tmog. Versions before 5.0.0 (their picture: "Not
  collected" as line 2) read every line, empty the tooltip with SetText and write it again on gear; newer ones only add a line.
- The game's bag button writes its tooltip again every 0.2 s (ContainerFrameItemButton_OnUpdate -> OnEnter -> SetOwner + SetBagItem).
  1.7.12 hid the coins on every clear and looked for their line a frame later: that was the flashing.
- sellvalue.lua now: SV.Hook wraps GameTooltip's Set... methods 3 frames after PLAYER_ENTERING_WORLD (after Tmog's own hooks), so the price
  is written last. SV.Clear only marks rows stale; the same price takes the same row and touches nothing; the line's mark is the safety
  net for add-ons that hook later. Never hide and show coins on a redraw. tests\sellprice.lua plays the redraw + an older Tmog (a
  stand-in written from reading its code; the real addon was not run).
## Pet bar blue when YOU have no mana (22 Dec 2026, NOT seen in game; /reload is enough; for 1.7.14)
- actionbar.lua ButtonUsableUpdate: usable / oom are shared by all buttons, the stance and pet branches never set oom (since pfUI 2018).
  They kept the answer of the last own button, so the bar's colour changed at random. oom = nil first. tests\speed.lua.
## Bagshui next to pfUI (22 Dec 2026, NOT seen in game; /reload is enough; for 1.7.15)
- Big Ouwl: "We need to add Bagshui support in PFUI xD have had to mod the crap out of it to not make the game crash". The CRASH is not
  found: nothing in Bagshui's or our source explains it, no crash file seen. Ask for Errors\*Crash.txt and which Bagshui version.
- addoncompat.lua pfUI.bagshui (BG): the login question asks which bags to use. Bagshui = C.disabled.bags "1" (Bagshui's own check
  reads the same key), pfUI Octo = Bagshui off. Bagshui gone later: pfUI's bags are offered back (pfUI_init.bagshui).
- octo-blizzard.lua: Bags on Blizzard's put the game's bag functions back at login over Bagshui's hooks. Left alone now (BG.On).
- tooltip.lua BagshuiCorner: tooltips step above BagshuiBagsFrame while it covers their corner (place = above the chat).
- pfUI starts without new errors when its bags module is off (checked in the mock). Bagshui has its own pfUI skin.
- Tests: tests\bagshui.lua, a stand-in, not the real Bagshui.
## Graphics version went back to Standard after good starts (22 Dec 2026, OctoGfx.dll v2, Octo Installer 3.5.1, pfUI 1.7.15; NOT seen in game)
- User: "The last start with New didn't finish" with no crash that day. v1 (see Graphics version above) counted any start closed within 20 s,
  or a second client opened while the first loads, as failed, and went back after ONE.
- v2: OctoGfx.txt has trying=<failed starts in a row> and start=<pid>/<made>. Good = the game's device (0xC0ED38 -> +0x38A8) is the new DLL's
  and its window answers three times in a row, or the interface loads, or 20 s and it answers. Two in a row = Standard. A v1 file with failed=1 tries New once more.
- Test: ~/tools/OctoGfx/test.sh <empty folder> <d3d9.dll> <dxvk3\d3d9.dll> (16 cases, stand-in game). v1 kept in old-v1.
## Prices twice, tab error, blots on parchment, art gallery memory, zip without the marks scripts (22 Dec 2026, for 1.7.16, NOT seen in game)
- Price lines twice / jumping (Lo5t1ncyb3r, Deathanu): SV.Inside compared GetTime(), which reads the live clock in 1.12 (WoW.exe 515EA0 ->
  42B790), so OnShow wrote the price and SV.Hook wrote it again. Now SV.deep alone, put back to 0 by the next frame (SV.Look); SV.Once /
  SV.Has never write a price that stands there. NEVER use "same GetTime()" as "same frame".
- character.lua:423 "CharacterFrameTab7 is dependent on this" (Deathanu): the game's Stats tab only hangs on tabs before it.
- Quest / gossip text as black blots (Anasterian): E.PAPER fonts take font and size, never outline / 3D (text-engine.lua).
- "Not enough memory", M2.cpp:111, on Linux (Lurtzimus): a creature model did not fit any more. The dragons tab of Painted art loaded all 96
  pictures (24 MB of files) and tabs kept theirs: AM.InView loads what is in view and lets go of the rest. What else filled it: unknown.
- The release zip left out tools\Sync-RaidMarks.ps1 and Sync-LoginScreen.ps1 (launcher copy: the second), so the DLL bat skipped both.
  .gitattributes and Publish-Launcher.ps1 $keep hold the same three tools now.
## Threat while a friend is targeted (22 Dec 2026, Bread, for 1.7.16, NOT seen in game)
- C.meters.threatassist (opt-in, thwindow page "Also while I target a friend"). TH.unit = "targettarget" or TH.follow .. "target" (the group member
  followed last, so a heal on yourself keeps the mob), nil = your own target; use TH.U() for the mob, never "target".
- The server answers about the ASKER's target, to the whole group. So nothing is asked in this mode; others' answers are read (TWThreat, BigWigs,
  pfUI), only when their tank is the one the mob attacks. None for 2.5 s = the estimate (no popups from it). An answer has only as many players as
  the asker wanted (limit=), so a healer far down the list can be missing. Two mobs on one tank cannot be told apart.
## Adverts window, one chat button for our windows (22 Dec 2026, Bread + user, for 1.7.17, NOT seen in game; NEW FILES = full client restart)
- modules/adverts.lua (pfUI.adverts): group / PvP / trade / guild adverts from CHAT_MSG_CHANNEL in a window of its own; no chat function hooked.
  modules/adverts-words.lua = OctoScanner 1.0.0's reading code (Kropackova, MIT, licence in the file), wrapped: pfUI.BuildAdvertWords() makes the
  word lists only while switched on. C.chat.adverts.enable (opt-in) works at once, no reload. /adverts, /adverts test; page chadverts.
- The reader was cut from 48 to 5 KB of garbage a line (Match without a table); compared with the original on 586 sample lines: same results.
- One line read per .05 s, none in a fight (newest 40 wait), a line said again word for word is not read again, 200 rows at most, lists hold still
  under the mouse. Not kept over a reload.
- Chat bar: b.raid is the button for both (RaidWord: Raid / Adverts / Tools; CB.ToolLines, CB.PickTool). Both on = menu; one on = opens it;
  right-click = always the menu, where picking Adverts while off switches it on.
## Ready-made layouts: one per class and spec (22 Dec 2026, user + a friend's screen, for 1.7.18, NOT seen in game; NEW FILES = full client restart)
- modules/layouts-ready.lua (pfUI.readylayouts = RL), page readylayouts in UI layouts. 28 specs in RL.SPECS on 10 shapes. RL.Plan(spec, W, H, known, all)
  gives boxes in screen pixels (middle block, then RL.Around for everything else); RL.Write + RL.WriteAround turn them into settings and positions.
- RL.Around: each edge part has places best first and takes the first free one (chat, 2 meters, tooltip, party, raid, focus, range, DoTs on all, cures,
  quests, food, rolls, buff drops, flight, raid tools, combat text in/out/heals/messages). No room = left out. New part: Put() there, write in WriteAround.
- Combat text: Clean look, area = its box, letters bigger for what the spec does (tank in, healer heals, caster out), 40 texts at most.
- RL.Needs: swing, dots, octototems, rinse, bulwark go in C.disabled for specs without use for them (not loaded at all).
- Apply is a UI layout of its own (C.layouts.ready made/from/added). Go back = the layout before. added = settings only the ready-made one had: a layout
  switch fills in and never removes, RL.TakeOut removes them. octo-layouts ApplyCfg: a part missing from the layout's disabled list is on again.
- modules/powerbar.lua (own power bar, page ufpower), cdm bar.fit (row exactly this wide), map parts (docksplit, zonebox, barbox), flat micro menu
  (img/octo/glyphs.tga from tools/MakeGlyphs.ps1).
- dots-target: its clock frame hides itself while off; TB.Wake (test, options, layout mode) shows it.
- tests/layouts-ready.lua: no overlap / nothing off screen over 6 screen sizes, all parts placed at 1080p, go back = every setting as before.
## Layouts & Art area, save-first pop-up, pictures of saved screens (22 Dec 2026, user, for 1.7.18, NOT seen in game; NEW TEXTURE = full client restart)
- One section "Layouts & Art" (O.NAV sources UI layouts, Themes, Art, WeirdUtils) with its own big button under OctoLoot (O.lookButton, NAV_TOP = two buttons).
  Window skins (stlook) moved from Settings to Art; Art's switch sits on the page "Crests & media"; All art shows in Simple.
- layouts-ready.lua: RL.Paint(frame, spec or picture, w, h, each, big) draws a small real screen (game loading screen cut under its logo, class colours, own
  spells and action buttons), every edge on whole pixels, pieces used again. big = whole screen with words, else close up on the spec's own parts.
  Painted on OnShow only (RL.Look), and only when the spell book, screen size or layout changed: first open 99k instructions, again 100.
- RL.Shoot() -> text of where every frame stands, kept as saved[name].pic by L.SaveCurrent; RL.Shot(text) -> RL.Paint input. Used by Your screens.
- RL.SaveFirst = the pop-up before a change: name box (L.Rename), says where to find it. RL.Use / RL.Redo (copy first) / RL.Fit (another screen size,
  r.screen[name], asked once per size 5 s after login). L.Go = switch from the options, one reload only if L.needsReload.
- RL.Apply: everything in hand first (cfg, places, zones, ready); an error puts all of it back and removes settings that were added. Tests break Write,
  WriteAround and Plan on purpose. L.Rename calls RL.Renamed, else a renamed ready-made layout was forgotten.
- Transports: TR.Tick returns the seconds to the next look, pins only while the world map is open: 919 calls a second -> 1. libclient.Soon(frame).
- Pictures: PFUI_SHOT_LUA=<file> runs before the page pictures (spell book, action buttons); the test client fires OnShow only on the frame itself.
## Shared screens + mailbox fix (22 Dec 2026, user + Lobo, for 1.7.18, NOT seen in game; NEW FILE = full client restart; needs the new bot jar)
- modules/screens-share.lua (pfUI.screens = SC), page sharedscreens. A screen = title~CLASS.spec.role~picture~info~settings, sent in 150-letter pieces
  (scr^put) over octoshare's paced line to the realm bot (ScreenDesk.scala, source in C:\OctoWoW HQ\4 - Bots\build; protocol in its header).
- Never more than 2 pieces in OS.q (SC.Feed), 1 a second only on the TW route (OS.quickUntil). Bot away / kicked / reload: chk asks what is missing,
  only that goes again; pfUI_cache.screenup resumes 30 s after login. Bot: /who sweep + talent checks wait while a screen is under way (holdWho, 5 min at most).
- The list is kept here (pfUI_cache.screens.rows, one string, 600 = under 40 KB); idx^rev asks only for what is new; filters never ask the bot
  (0.05-0.15 ms for 600). Tables exist only while the page is open (SC.Drop). Pictures: last 48 as text.
- Untrusted: SC.Read (size cap in S.decompress(input, max), last line "." = whole), SC.Fits, SC.Write (whitelist SC.PARTS, own kind of value, own art paths).
- Another class's screen: only the looks of the cooldown rows. Parts it was made with go on (disabled is kept per layout, so yours comes back).
- Creators: pfUI_cache.creator (key = one name for all your characters), stars only after using, level = all stars (SC.LEVELS).
- Mail: M.TakeOne went on by PLACE in the list; the server removes an emptied letter and the next slides in. Now the job ends when the list got shorter or
  another mail stands there (M.IsMail); clicks check the mail they were made on; a double click never takes the twin.
- Test with the real bot code: build\desk-test (DeskMain.java + desk.sh, OCTO_DESK / OCTO_DESK_DIR).

## Login froze: a loop that wrote to its own counter (22 Dec 2026, user: it loads)
Unreleased (1.7.18 working copy only, commit 94f7f2fe): with pfUI on, the game hung at 100 % of one core on the first frame.
libclient's shared clock had `for k = from, tick do k = mod(k, RING)`; in Lua 5.0 the visible variable IS the counter, so it
went back below 128 on every turn. LuaJIT keeps its own counter: all 7710 checks passed. Now the clock takes a counted
number of places (never over 128) and measures time from the login. libclient.Soon(frame, secs) sets a next turn; never set
job.at from outside. Same mistake, smaller: group gear sharing skipped slots, a SuperCleveRoid debug command, movers-options.
Functions made in a loop share its variables: meter "Recent" menu, OctoBoards tooltips, pfQuest sliders got own copies.
tests\loopvars.lua finds writes in every file; PFUI_CLOSURES idea: M.Scan also reports kind "closure" (read those by hand).

## Layouts & Art stopped, shared list never came (22 Dec 2026, NOT seen in game)
- "layouts-ready.lua:180: attempt to call field `tab' (a number value)": `ipairs(RL.Mine())`, and Mine returns two values. Lua 5.0's
  ipairs(t, x) is a step of the loop, not its start, so it gave back 1 and the for loop called it. Write ipairs((F())). The page
  stopped halfway and the one before stayed under the new tab. tests\mock.lua's ipairs now raises an error for it.
- "Getting the list..." for ever: OctoShare's queue waits OS.TALKHOLD (10 s) after any chat line, and WhoDidIt / OctoRanks send
  rankings as channel chat every 1.6 to 4 s, OctoOps its commands. Now only lines typed in the chat box count (ChatEdit_SendText),
  2 s while OS.quickUntil runs. OS.SendFirst = front of the queue, OS.Why() = why nothing goes out (page status, /octoshare).
  The sharing test had switched OS.UserBusy off and so could not see it.

## Layout too small for the screen, layouts of every class (23 Dec 2026, NOT seen in game)
- Shadow on 2560 x 1600 at UI scale .711 stood in the left 73%: UIParent:GetWidth() / GetHeight() leave the UI scale out here
  (1229 x 768 for a screen of 1728 x 1080; the layout said "1820 x 1138"). pfUI.api.ScreenSize() (api.lua) works it out: the
  screen is 768 high at scale 1. NEVER UIParent:GetWidth() for the screen. Replaced in 16 modules (shared screens, UI scale
  change keeping places, fullscreen map, combat text map, options window on screen, hover sides). GetScreenWidth() is untouched.
- A layout made for a wrong size is offered to be fitted by itself 5 s after login (RL.Misfit, RL.Fit; a copy first).
- Ready-made screens has a row of classes and "All" (28 small pictures, one painted a frame). RL.ForMe(spec) = another
  class's arrangement with your own spec's spells, timers and points; key "DRUID.resto", RL.SpecOf(key) finds it.
- Buttons far too big (97 px spells on 1600): RL.Button() = size factor (normal .7, C.layouts.readysize small / large), action
  bars too; ready.btn[layout] = the size it was made with, the page offers "Use this button size" when it differs.
- RL.Paint: textures of ONE draw layer have no fixed order in the game (the view covered bar backs, empty slots, some icons).
  Whatever overlaps needs different layers (T's last argument); a test checks no two pieces of a layer overlap.
- (23 Dec) Picking a Button size asks at once and once after login (RL.Resize, RL.OtherSize): the user had picked Small, reloaded, and nothing changed.
- Layouts stand on the bottom edge: experience bar over the buttons (none at 60 = a gap under them), chat in the corner.
- The page fits without scrolling: picture .52 of the width, the specs two by two beside it.
- Key names on action buttons: actionbar.lua SetKey: a name that does not fit gets a short one (sSp, sM5, sWD), then smaller
  letters (6 at least); worked out once per key, size and font.
- Leveling choice (C.layouts.readylevel yes / no / nil = by level, RL.Leveling, ready.lvl[layout]): big experience bar with numbers, more
  quests, one meter, no raid parts; picking asks at once, reaching 60 asks at the next login.
- Your screens: a click on a tile asks (L.AskSwitch), its right-click menu (L.TileMenu) opens at the mouse, kept on the tile.
- Beast Training (Morlitanan): professions-octo.lua PO.Plain (profession look off: 21 rows, search and ticks under the list) and
  PO.Points (own training points text; the client only shows its own with iconIndex 3 and it lay under the panels).

## Combat text and BigWigs per layout, 36 layouts for everyone, two frame leaks (23 Dec 2026, NOT seen in game)
- User: "none of the layouts changed my combat text or bigwigs and octo dots will colide". Combat text was switched OFF in the
  user's own layout and a ready-made one never switched it on; BigWigs was not touched; the DoT tracker only had a place in DoT specs.
- RL.TEXT[class][key] / spec.text = each layout's own combat text (places RL.PLACES, movement, sizes, crit, letters, colour, plate or
  beside you), read by RL.StyleOf. Arrange: CT:SetEnabled(true) (C.layouts.readytext "0" = leave it). L.LIVE.sct follows the switch both ways.
- Around(): Near(id, x, y, w, h) = the free spot nearest to where RL.EDGES[shape] wants it. RL.SMALL = the small frames (threat box,
  errors, raid warning, breath bars, durability, OctoRank timer, bag bar ...). Fixed ones are put first, Near ones after.
- BigWigs: C.bigwigs.place (per layout), BW.Place at login / switch, BW.Keep before a save, C.layouts.bwown = the user's own places,
  put back in a layout without. BigWigs' own files are never touched.
- RL.VERSION (2): raise it when what a layout arranges changes; layouts made before are offered "Update it" once after login.
- RL.GROUPS: TANKS, HEALERS, MELEE, RANGED, ANYONE, SCREENS, six each, keys "TANKS.wall". RL.ListOf(which) = SPECS or GROUPS. Not in
  RL.SPECS on purpose (shared screens count places in that). job = the spells of your spec that does it. New shapes: eyes, cross, crown,
  split, dock, classic, tiny, story, gridlow; bars "line"; spec.pull (ultrawide: edges come in), light (1 | 2), rich, hover, edge.
- Leaks: api/unitframes.lua dropped 32 buff buttons when buffs went "off" and made new ones when on (170 frames per layout switch);
  now kept in f.buffspool / f.debuffspool. chat-whispers.lua made a window per person: a closed one is used again, 30 open at most
  (never one with unread lines).
- (23 Dec) The view behind the pictures is a faint hint (RL.DIM; user: "this back ground makes stuff hard to see"); timer numbers only on icons of 15 or more.
- (23 Dec, Big Ouwl) What players read says "layout", never "screen", and never names the bots: Ready-made / Shared / Your layouts, Share my layout. Ids, files and saved keys keep their names. For the version after 1.7.18.
- (23 Dec, user) Click casting belongs to the character: unitframes.clickcast* and <unit>.clickcast are never in a layout (StripShared), a shared layout or a ready-made one leaves them alone (SC.Write), loading a profile keeps yours if you have rules (L.HasClicks / L.KeepClicks). L.FindClicks takes them once from an older layout that still has them. tests\clicks.lua.
- (23 Dec, Bread) Cast bars: C.castbar.<bar>.decimals "2" = timer as 1.25 / 2.50 (cb.decimals), one decimal is the standard. For the version after 1.7.19.
- (23 Dec, J...) Combat text db.names was used twice since 1.7.3: the mob name switch AND the names of your areas; a list is "on", and every login made it a list again. Area names are db.areaNames now, CT.SortNames moves saved lists. Lua: a key twice in one table constructor = the last one wins, silently.

### World boss timers (23 Dec 2026, Fqte on Discord; NOT seen in game; new file = full client restart)
- modules/bosstimers.lua (pfUI.bosstimers = BT), tests/bosstimers.lua, options: Quality of Life > Raid Tools > World bosses, /bosses.
- GUILD only: raw SendAddonMessage(prefix "pfBT", GUILD), never OctoShare (that also reaches the realm bots). Kept per realm^guild in
  pfUI_cache.bosstimers; another guild = empty page and the waiting messages are dropped.
- A kill counts only in the boss's own zone (Kurinnaxx is in the raid too). Seen alive = your target. "gone" = taken out, old kills stay out.
- No respawn times built in: none published for this realm. The guild sets earliest / latest hours; they travel with the kills (K, W).
- Fqte's trinket wish was there already: ItemRack > Trinket queue (gear-queue.lua, READY = 30).

### Memory map, meter memory check, doubled raider (24 Dec 2026, NOT seen in game)
- modules/perf-window.lua: third tab "map" (/pfperf map). PW.MapList (blocks), PW.Squarify (places), PW.DrawMap, PW.StepMap (counts every
  PW.MAPEVERY s, each count goes over all Lua memory). ClassicAPI counts per add-on: pfUI is one block. tests/memorymap.lua.
- modules/meters.lua M.TooFull: gcinfo counts garbage too, so clean up first, then compare with MEM_LOAD / MEM_SAVE.
- api/unitframes.lua UpdateVisibility: a frame whose label or id changed gets update_full. The raid sorter runs AFTER the slots redrew for
  the roster event; since 25 Nov it no longer hides them in between, so a slot kept its old raider. tests/raidslots.lua.

## 24 Dec 2026: add-on check-up (modules/perf-checkup.lua, /pfperf check) + DucielPerf bundling switch, for 1.7.23
User: "Build the check-up", "find stuff that doesn't work on the others and add stuff of our own thats unique to increasing the games perf".
- PF.checkup (CU): Start wraps OnUpdate/OnEvent of every frame for 60 s (own time only, nested scripts pay for themselves), counts
  new frames (EnumerateFrames before/after), SendAddonMessage per sender (debugstack), memory held (ClassicAPI), worst frame, stops for
  memory clean-up. CU.Owner: DucielPerf_FuncSource -> frame:GetSourceLocation -> frame name -> "Could not be told". Everything put back;
  a script somebody set meanwhile stays theirs. CU.LIMIT = yellow/red marks. r.save = ms a second saved if every-frame scripts ran 20 a second.
- PF.DUCIELTRY: rostercoalesce + coalesce_aura/health/power/bags, off in DucielPerf, own switch on its page, never part of "All on".
- DucielPerf 1.0.1's own findings: luavm/luahget (rebuilt Lua engine) OFF: 40-man replay 8.7% slower. particlefill, fxcache: no difference
  measured. Not covered by any DLL here: every-frame scripts of add-ons, a warning before Lua memory runs out.
- Tests: tests/checkup.lua (also draws the window with PFUI_SHOT).
- 24 Dec, after a player's report ("how do we know what's good or bad", "no stutter in the minute, how to know the cause?"), for 1.7.25,
  NOT seen in game: red only for time (over 100 ms a second; yellow from 30), stutters and message floods; memory, script counts and new
  windows are yellow at most (pfUI at 2.7% was "heavy"). Verdict line, CU.GUIDE under the list, warning from 200 MB. "Catch a stutter"
  (/pfperf stutter, CU.Start(nil, true)): up to 10 min or 3 frames of 50+ ms that are twice the usual; CU.Slow names the add-on with
  40% or more of that frame, else a memory clean-up, else the game / PC. Limits are our own rule of thumb, not measured.

## 24 Dec 2026: 100 adds, macros come along, for 1.7.23 (NOT seen in game)
User (in bed, no raid until Monday): "do some tests yourself", "a big AoE fight ... 100 adds getting aoed"; "make sure when we try a new layout our macros come over too".
- Simulator: PFUI_FRAMEPROF=raid PFUI_RAIDPROF_ADDS=100 = that many adds with a real pfUI plate each, AoE lines, deaths (tests/raidprof.lua).
  Before -> after, a second: 6433k -> 3929k instructions, 1429 -> 804 KB garbage, worst frame 948k -> 357k. Without adds unchanged (~1020k).
- plates.lua P.Calm: over P.CROWD (30) plates share the redraws (P.CrowdFps, never under 8 a second); target / mouseover / casting / animating
  as before. calmAt and the half second tick are spread at random: plates that came up together redrew in one frame for ever.
- nameplates.lua QuickHealth: in a crowd a hit sets bar + text only (NP.QuickOk: not when it crosses execute range), the rest with the tick.
- NOT a fault, do not "fix": the UNIT_AURA mark in nameplates.lua goes on the game's plate and is read from pfUI's overlay, so it does
  nothing. Making it work would redraw every plate for every aura in the raid.
- Percent text was one too high at some values (55% read 56%): hp*100/hpmax.
- Macros: RL.Macros(cfg) finds action bars with a macro and macros on cooldown rows. Ready-made: KeepRows adds bar4 (only when the layout
  hides it and a macro is on it) and a "Macros" row over the action bars; RL.VERSION 3 offers the new arrangement once. Shared:
  SC.OwnMacros / SC.PutMacros keep your bar where it was and add your row after theirs. tests/macros-along.lua.
- Asked session "KEENHOOF" (OurServer) for a repeatable 40 bots + 100 adds fight on the PRIVATE server.

## 24 Dec 2026: 1000 adds, 3 bosses, two raids, for 1.7.23 (NOT seen in game)
User: "1000 adds getting aoed with data and plate changes and debuff data. 3 bosses to track and a 2 40man raids in open world", "20 tanks fighting for aggro use of all spells in game at once".
- Simulator: PFUI_FRAMEPROF=raid PFUI_RAIDPROF_OPEN=1 PFUI_RAIDPROF_ADDS=1000 PFUI_RAIDPROF_SECS=1 (7 s to run). PFUI_RAIDPROF_MS=1 with _KB=1 = real
  time per part (the instruction count cannot see slow text patterns). For before / after: git archive HEAD to a folder, copy tests into it.
- Against the commit before (1000 adds): 30.9M -> 17.9M instructions a second, worst frame 2598k -> 1275k, real time 361 -> about 220 ms a second.
  100 adds 3945k -> 3393k, no adds 1020k -> 949k.
- plates.lua: calmAt in the future = asleep, one look a frame (NP.OnUpdate top); whatever must redraw every frame sets calmAt = 0. New target /
  mouseover = .1 s awake (crowd.wake). UNIT_CASTEVENT START wakes the caster's plate (crowd.guids). Never under 3 redraws a second (was 8).
  nameplates.tickevery: full refresh .4 s -> 1 s at 300+ plates. A due refresh no longer makes a hit redraw everything.
- meters.lua Group(): needles sharing letters are looked for only when the line has those letters; events with the same kinds share one list;
  templates in plain order skip the capture sorting. tests/macros-along.lua compares with trying every template.
- sct-engine.lua NoteSeats(40), dots.lua ScanPlates(100): spread over frames. meters-threat.lua TH.lastPlate. chat-raid.lua: plain check first.

## 24 Dec 2026: first real 100-add fight (11 fps with pfUI, about 25 without)
- Script timers miss what the client does because of our calls. Counted in the simulator (100 adds): nameplates made 7k SetParent, 19k SetText, 54k SetPoint, 97k SetAlpha, nearly all changing nothing. nameplates.lua `Put` / `Alpha` / `Mouse`, `plate.octoLaid` (parents and places only when bar / name / guild layout changes; OnConfigChange clears it), plates.lua `P.Alpha`, `o.tickx`, plates-auras `o.abigx`.
- `/pfperf parts` (perf-checkup.lua, PT): one fight, each part of pfUI off for 6 s with everything on before and after; result in chat and in `pfUI_cache.perfparts`.
- The /pfperf HUD no longer measures by itself after login; HUD off = scripts unhooked.
- Result of the first `/pfperf parts` (100 adds, 13 fps on, 23 with all scripts off = 32 ms a frame): unit frames 14, hidden combat log tab 12.7, nameplates 8.8, cooldown bars / DoTs 8.2, meters 5.7 (one round each: +-15 ms of noise).
- chat.lua `HoldCombatLog`: combat log windows (`pfCombatLog`) keep their newest maxlines events in a ring; written 5 times a second while visible, on show otherwise, and before any other line of that window.
- unitframes-octo UNIT_COMBAT: only frames with o_flash (list made twice a second). Crowd plates over 60: 40% fewer redraws. `/pfperf parts`: 3 rounds of 2 s, plus macros and libs. Simulator: `PFUI_RAIDPROF_REAL=1` = the real fight's rates.
- Second `/pfperf parts` (24 Dec 10:17, 3 rounds): all scripts 39 ms, libs 13, macros (scrm) 12, nameplates 12, meters 10.5; unit frames (0.9) and the combat log tab (0.1) are gone from the list.
- scrm: another unit's aura / health / mana / cast queued a test of EVERY macro past the refresh rate = every frame in a raid. Now `CleveRoids.QueueSoftUpdate` (at the refresh rate, 5 a second); your own auras and casts and your target's casts stay instant. RAW_COMBATLOG went through the immunity parsers twice; no lower-case copy or debug text for lines that need none. All in `tools/Sync-SCRM.ps1` (`$speed`).
- libs: heal prediction no longer fetches each combat log event itself, the meter hands heals over (`libpredict.HealFromLog`, `LogShared`); no chat-line heal parsing when the combat log teaches the sizes. superwow.lua: cheap checks first.
- Third `/pfperf parts` (24 Dec 10:26, started too early): 16.3 fps on, 27.9 off = 25 ms; macros 10, libs 9, plates 6, rest noise. So parts now waits until no more plates come up (5 s, at most 40), says how many were up, and ends with 8 s of timing every script of ours by event: `pfUI_cache.perfdetail`.
- scrm: SPELL_GO of other players stops after the cast bookkeeping (their misses were noted as yours), aura entries are reused, swings that are neither yours nor at you are skipped. In Sync-SCRM.ps1 too.
- Fourth `/pfperf parts` (24 Dec 10:34, first full crowd: 139 plates): 15.7 fps on, 22.5 off = 19.5 ms; exact timing: our scripts 14.7 ms a frame by the old sum (the shared clock's parts counted twice, so less), plates 3.95, shared clock 2.74, meter's combat log 1.81, macros all together about 1.
- Cause for the plates: UPDATE_MOUSEOVER_UNIT 1.8 times a frame (bots running under the mouse) woke every plate each time. With SuperWoW only the plate under the mouse wakes now.
- Plate cast bars: no by-name look when SuperWoW answers anyway. Meter's chat lines are unregistered while ClassicAPI's combat log is read (M.TextLines). Combat text does not register that log with nampower there.
- perfdetail: clock parts no longer counted twice, KB and calls a frame, a list per event.
- Fifth `/pfperf parts` (24 Dec 10:42, 140 plates): 18.3 fps on, 28.8 off = 20 ms; OnUpdate + OnEvent of ours only 9.8 ms. Not timed until now: OnValueChanged (every hit on every mob, about 65 a frame, wrote bar and text) and the game's combat log window.
- A crowd plate draws the first hit at once, then at most every .2 s with the newest health (`plate.hitDue`, `nameplates.HITEVERY`); calm redraws and whole refreshes a little rarer over 60 plates; an open combat log in a flood moves on once a second.
- perfdetail also times OnValueChanged, OnShow, OnHide, OnSizeChanged and ChatFrame2.
- NOT a cause: UNIT_AURA sets `eventcache` on the plates' PARENT frames (registry), which nothing reads.

## Same behaviour, less work (24 Dec 2026, NOT seen in game; user: "NOTHING SHOULD CHANGE HOW IT WORKS")
- Taken back from 13c66191: plate refresh speed (CrowdFps .6, tickevery /300), open combat log every .2 s, the .2 s wait
  between hits. Kept: several hits on one plate inside one frame are one draw (nameplates.frame counts frames; GetTime is
  live within a frame, never compare it with == for "same frame").
- libclient.UnitAuras(unit, filter, buf): ClassicAPI's 6th argument refills our tables. Checked against the plain call the
  first time, falls back when they differ or it errors. A.Read / A.Pick (plates-auras) and D.Read (dots) make no new
  tables; what they return is good only until the next read.
- plates: tickUp / indUp / markUp / hlUp / cpoff / debuffsUp / pool.n.. remember what is shown. P.Off resets the first four.
- meters: Owner() hands back Who()'s entry; TH.EstRecord(r, est) group questions once per .01 s; each threat reader only
  gets the records it uses. libdebuff.ReadAfflicted cuts "X is afflicted by Y." instead of matching.
- energytick (your mana only), feigndeath, chat-plus mouseover (group levels once a second), libhealth keys.
- Simulator (tests/raidprof.lua: PFUI_RAIDPROF_FPS, PFUI_RAIDPROF_SET), 140 adds, 17 fps, against 38e0fe1d with the same
  refresh speeds: instructions 5159k -> 4810k, game calls 234k -> 196k, screen setters 19.0k -> 11.7k a second. The aura
  garbage is not in the simulator (it has no ClassicAPI list).
- Seen, left alone: plates.lua P.Update passes cls to P.MarkArt outside the block that declares it (always nil).
- In game, 24 Dec 11:18, 140 plates: 18.9 fps on, 28.5 off = 17.7 ms (rounds 15-21; was 20.0, 17-25), garbage 129 -> 61 KB a
  frame, scripts 9.8 ms with the normal refresh speeds and OnValueChanged now timed (.66). pfdebuffsScanner .41 -> .10.

## 24 Dec 2026: First steps tutorial, extras really off at the start, for 1.7.25 (NOT seen in game)
Bread: "octo-pfui is beginning to get to much ... instead of having everything turned on from the start"; user: "Build it".
- modules/tutorial.lua (pfUI.tutorial): five steps the player does, TU.STEPS with done() ticking each. Only after the installer of a new
  character (pfUI_init.tour: wait -> done; skipped or closed = done). pfUI_init.tourstep keeps the step over a reload. /pfui tutorial, Home > First steps.
- pfUI.PartsOff(): a new character and both settings resets (gui.lua) start with every pfUI.PARTS extra off. Before, a reset had them all on.
- chat.adverts and bosstimers start off on a new character too. A new BIG extra goes into pfUI.PARTS: UpdateConfigOptIn is ON for new characters.
- W.PartMenu sets W.menuSeen, which the third step waits for. Tests: tests/tutorial.lua, tests/run.lua.

## Folder UpsiUI or pfUI, UpsiQuest, UpsiUI window skin (24 Dec 2026, NOT seen in game; NEW FILES = full client restart)
User: "our folder everything should work from UpsiUI", "our launcher link", "anyone who has it in the launcher already it will just
change". OctoLauncher (app.asar, gitPull worker + verifyOne): an update pulls inside the folder it has, never renames, and needs
<folder>.toc; so one set of files runs from both names (folder.lua: UpsiUI_Folder, pfUI_DIR, UpsiUI_FixPaths) and bdot89/pfUI stays
online next to bdot89/UpsiUI (Publish-Launcher.ps1 pushes one commit to both). Both folders on: the old one (any version, Shagu's
too) runs once more, the new one steps aside (UpsiUI_Skip) but its toc saves the same globals, DisableAddOn("pfUI") + "Reload now"; the
next start walks the saved paths once (UpsiUI_account / UpsiUI_char .folder). Skipping must leave no global behind:
tests\folder.lua plays the logins and compares. Shared strings are written with the pfUI folder name so old versions read them
(share.lua compress / decompress / parse). The Octo Installer's Move-ToUpsiUI / Linux upsi_folder rename the folder, copy
pfUI.lua to UpsiUI.lua and change .git\config.
UpsiUI is the standard window skin (24 Dec 2026, user: "Yes, make it standard"): X.Skin() falls back to "upsi"; pfUI.KeepSkin (pfUI.lua,
before LoadConfig) writes skin = "xmas" once per account (pfUI_cache.skinkept) for whoever had our version and never picked one.
Forever, Forever Classic and Classic layouts (24 Dec 2026, NOT seen in game; NEW FILE modules\layouts-forever.lua = full client restart; shiki. on
Discord: "a layout that looks like wow forever ui"; user: one per class, more for everyone, a page each for Forever, Forever Classic and Classic)
- 32 layouts: FOREVER 18 (9 class, 9 for all), FOREVERCLASSIC 6, CLASSIC 8 (25 Dec, were 12 copies), in FV.LIST; looks in LOOKS / CLASSICS / BOTH. Three pages next to
  Ready-made layouts. They are RL specs with spec.fv: RL.Plan hands over to RL.ForeverPlan (own bar arrangements BARS, everything placed from
  a corner by spec.at, Fit = nearest free place), RL.Write calls RL.ForeverWrite (FV.Dress), RL.WriteAround calls RL.ForeverAround, RL.Paint
  calls RL.ForeverPaint. Applying, saving first, going back, macros: all RL's own.
- Purely looks: FV.Set writes only settings that exist and never one named in FV.NEVER; modules you have on stay on.
- User rules: no painted health fills or ornate frames of ours ("clean bars are best here"), tints yes; bar textures and gryphons are fine.
  tint = your own health bar only, others keep class / reaction colours.
- Frames only Move anything can move (zone name, capture point score, zone map) get a place too (FV.MOVE).
- A box's art (glow, round portrait) is inside its box: b.i = insets, RL.ForeverInner takes them off before writing.
- THE GAME'S OWN FRAMES (25 Dec, user after a try in game: "not that good we need to use the original blizzard style we have built in but move
  them about rather than trying to emulate its looks", "do plenty 8 layouts all using this classic"). spec.game = the Blizzard UI parts (C.blizz)
  a layout turns on; CLASSIC all five, FOREVERCLASSIC all but the bars. Boxes with b.game = pixels for each unit of the game's frame;
  FV.WriteGame writes C.position for PlayerFrame, MainMenuBar... (offsets in the frame's own scale); PaintGame draws them from the game's art.
  MultiBarBottomLeft / Right get only a scale: BZ.Settle puts them back on the main bar, HookManage leaves such ones to the game.
- C.blizz is ONE setting for all layouts, so RL.Frames(left, live) swaps it: ready.bz[layout] = what that layout uses, ready.bzown = your own
  choice (with extra bars and target of target), put back by Back, L.Switch, Guard and Delete. BZ.Keep = parts of ours that stay
  (raid, focus, the target's cast bar), BZ.WantBars = the extra bars it needs, BZ.ClickCast = click casting on the game's unit frames.
- Placement ideas from wago.io (PanzaUI, SarinkaUI, "classic classic fresh"): faces level beside the character, map low right, empty middle.
- tests\layouts-forever.lua (every class x 9 screens, only looks written, on and back). Pictures: PFUI_SHOT + PFUI_DO, tools\windowshot.html.
Delay my hits (24 Dec 2026, NOT seen in game; Lo5t1ncyb3r on Discord: "the damage number will show a few splits second before the animation is finished")
- db.hitDelay (0-1 s, 0 = off; Combat Text > Letters, size and speed). The server tells of a hit when the swing starts. EV:Fire holds EV.HOLD keys
  (own melee, spells, misses, pet, totem, heals; NOT damage over time or anything done to you) in EV.held, EV:Release shows them (0.05 s clock).
- Time spent adding hits up (mergeTime, info.at) counts. Sounds go with the number. A kill marks the waiting hit (info.kill); filtered = a line.
- The seat of a dead mob's plate is kept hitDelay longer. Tests: end of tests\sct.lua.

## The big clean-up: memory, login, idle work (24-25 Dec 2026, NOT seen in game; user: "find ANYTHING we can save", "every single piece")
Measured in the simulators, before -> after. Memory in the world without quests (memwalk, Lua 5.0 sizes): new player 18.0 -> 8.7 MB, the
user's save 25.3 -> 16.2 MB; quest data ~35 -> ~4.3 MB more. Frames, textures and texts made at login 16,265 -> 6,277. Idle game calls a
second 19,185 -> 17,362. Raid second (40 players) 935k -> 905k instructions, worst frame 151.9k -> 123.1k.
- Rule: a window, page or button nobody has opened is not made at login. Made on first use now: options window (O.Shell, called by g.Show
  and by whoever reads a part: SHELL list), pages' scroll parts (area.MakeScroll), mail (UI.Build; a failed build gives the game's mailbox
  back), auction (UI.Build), rankings, arcade, Honor page (first OnShow of HonorFrame), unit frame buffs (pfUI.uf.AuraButton(f, kind, i);
  f.buffs / f.debuffs only hold what was needed: test b before use), long buffs' box, action button animation / highlight / active borders
  (nil until first used), swing second part (f.off) and ring lines.
- A page made the moment it shows may have no place yet: gui.lua Flow falls back to g.pageWidth.
- Long lists are one [[ text ]] each (pfUI.PackedList) or sleep as text (pfUI.SleepPack / SleepWake). Rankings (octorank) read their text on
  demand; quest database: pfquest\db\pack.lua, tools\Sync-pfQuest.ps1 -MakePatch; engines keep our changes in tools\octorank.patch / scrm.patch.
- tests\waste.lua (runs right after login) fails when any of it comes back. Profilers: PFUI_MADE, PFUI_MADE_BY, PFUI_MEMWALK, PFUI_FRAMEPROF,
  PFUI_SWAP + PFUI_DO to compare an old file with a new one.
- Fixed on the way: loot roll lost to another system line, combat text drawing while off, transports share switch, stale run timer pace, guild
  and ammo tooltips, MobHealth values, buffs past a lowered limit staying on a unit frame, three reused quests' data.
- Left alone on purpose: visited maps / spell schools not remembered, version messages of pfUI / pfQuest, "HealComm" option without effect.
Threat window (24 Dec 2026, NOT seen in game; user: "number one should be ontop of 2 but NEVER MOVE"): headings and number 1 are fixed, also while
  scrolling; Pull at and DoTs / Next share one slim panel at the TOP (the user refused it at the bottom) that always takes the same room.
  meters.tclean = calm bars. tests\threatpin.lua.

## Coffee button (25 Dec 2026, NOT seen in game; NEW FILE + NEW TEXTURE = full client restart; user: "a coffee icon and a button putting on the top of our addon")
modules\coffee.lua (pfUI.coffee): yellow cup left of the cog in the options window's header, 24 px clear of it in skins that paint their own cog
  plate, else 8 (CO.Place, again after a skin swap from xmas-skin.lua). Mouse over = own big panel with the user's words (CO.HOVER), click = box
  with the link. CO.LINK is the one place for the address; empty = no button. Never opens or prints by itself.
- Icon (img\octo\coffee.tga = OctoBG\media\coffee.tga, Buy Me a Coffee's own cup, the user's choice), words and link are the same in OctoBG and
  DMorph: change them together. tests\coffee.lua.
- Same day, seen in game (user: text too small, address cut off): bigger box, the address box 312 px with letters that grow with the text size. The
  panel also says the hours of work (CO.HOURS, written by tools/WorkHours.pl from our saves in git and the work logs of every account on this PC: run it before a release) and when the
  maker is around most (CO.FROM / CO.TO in UTC, shown in the player's own clock, green while it is that time; nothing is sent or asked).

## Classic layouts rearranged (25 Dec 2026, from the user's own picture: "they aint great we need to make them better")
The previews only drew the layout's own boxes, so nobody saw what else stood on the screen. Now:
- spec.even: main / util / save rows have icons of ONE size, the swing timer and debuffs are as wide as the longest row; no power row in the
  14 layouts on the game's frames (its own player frame has the mana bar). Classic looks write in the game's own fonts ("@FRIZQT__").
- Bags: pfUI.panel.bagbar.Return() puts the game's bag buttons back in their slots on MainMenuBar when S.actionbars is Blizzard's (whoever uses
  it, not only these layouts), .Fill() takes them into our bar again.
- pfUI.addonbuttons:AroundMap(): on the game's map, add-on buttons stand evenly on its edge (SLOTS), clear of the game's own buttons and the
  screen's edge. RestoreButton put them where OUR map had been (SafePoint is in screen units), hence the heap. Only again when one comes or goes.
- L.FIXED (gear, meters, layout button) keep one saved place in all layouts; RL.Tidy() moves those lying under the bar to plan.dock (saved as
  C.position.pfLayoutDock, not a frame) and back with the next layout. Nothing of the user's own places is written.
- RL.GAMEVERSION: only layouts on the game's frames offer "Update it" at login. tests\classic-tidy.lua; quick picture check: PFUI_SHOT + RL.Paint.

## Add-on buttons at the game's map: one round button and a neat block (25 Dec 2026, NOT seen in game)

User's picture (Two Banners, 17 add-on buttons in three rings, the lowest off the screen): "why is the minimap like this with addon buttons so bad".
- addonbuttons.lua: the panel of our own map (same settings: buttons a row, spacing, size, open at login, close in combat) now also opens beside
  the game's map, from pfMapDrawerButton on its edge. Up to AB.FEW (4) buttons stand on the edge instead, and so do those set to "On map".
- AroundMap() places only what stands on the edge, again when the map has moved too (it used to run before the map was in its corner).
- GetTopFrame stops at MinimapCluster: a button made right on the cluster (the shop's) took the whole map along.
- RL.SaveFirst: a FontString needs SetWidth to break lines (two anchors alone = "..."); an edit box filled before its first draw looks empty, so
  the name goes in again in the next frame; "Save it as" over the box.

## Click casting: pick spells and ranks (25 Dec 2026, user: "works"; released in 2.0.1; no new files = /reload is enough; user: "access to every spell and rank on our toon so we dont have to type the name and rank each time")
modules\unitframes-options.lua, CC = pfUI.clickPicker. The page is one table (CC.cells: 5 mouse buttons x no key / Shift / Alt / Ctrl), no section
buttons any more. Click a box = the picker (CC.Open, made on first use, pfClickPicker): CC.Book() reads the spell book (each spell once, passives
out, General last), a line per spell with Highest and a button per rank, tabs, search (Enter = the first one), Target / Menu / Nothing, own text
or /macro at the bottom. Right-click a box empties it. Stored as before in C.unitframes.clickcast<button><key>: "Flash Heal" (highest),
"Flash Heal(Rank 4)", "target", "menu", "/...". CC.Read understands what people typed before; another class's spell shows red.
- Fixed on the way: a changed or emptied click, or a frame switched off, only counted after a reload (EnableClickCast starts from nothing now,
  CC.Apply runs it on every frame). "Faerie Fire (Feral)" alone cast nothing: pfUI.uf.SpellText puts the rank behind such names.
- Tests: end of tests\clickcast.lua.

## Key Map: held keys light up, extra bars, ranks; keys per layout (25 Dec 2026, NOT seen in game, not released; no new files = /reload is enough)

User: "when i am pressing my keybinds they dont react in this board ... it should show in my keyboard on screen im pressing it", "double check
everything here", then "we should also have it per layout ... default for all though unless you change make it clear which layout".
- KM.Lights: ClassicAPI's IsKeyDown(name, true) for every cell, each drawn frame while the window is open; a tap stays lit .15 s. The mouse
  wheel has no "held" to ask for. Taps go to b.lit; borders through KM.Border.
- PFPAGING / PFSTANCEn were not in BARS: those keys showed only "Paging Actionbar Bu..." (Will of the Forsaken sat there), were missing from
  Unbound. ACTIONBUTTONn follows the page / stance (KM.Live = bars[1][n].id). Self-cast, pet, stance, gear set and item keys have pictures.
- The rank picked in the spell book was thrown away (the key cast the highest): KM.SpellCommand. Highest = the name alone. Macros go by name
  (a number moves when a macro is added). Middle-click picks the rank of a spell bound to the key itself.
- ALT-CTRL-SHIFT layers by holding both; Unbound scrolls; key texts on two lines; events redraw once per frame (KM.dirty).
- Keys per layout: pfUI.keys (end of api\api.lua). Saved game keys = every layout. A layout's own keys = pfUI_cache.layoutkeys[char][layout]
  = { KEY = command | "NONE" }, laid on top with SetOverrideBinding (never written to the bindings file; cleared by a loading screen, KS.Apply
  puts them back). GetBindingKey / GetBindingAction do not see them and no UPDATE_BINDINGS comes: display code uses pfUI.keys.For / .Action,
  listeners in pfUI.keys.listeners. Hover binding, /keybinds and W.KeyBind use KS.Set: a key the layout has of its own changes there only.
  In pfUI_cache, not in the profile: a profile switch keeps them. Not part of shared screens.
- Tests: tests\keymap.lua.

## Action bars dead in the UpsiUI folder (25 Dec 2026; hotfix 2.0.2; no new files = /reload is enough)

Deathanu (macOS), Keen, user: no action button did anything, by key or mouse; the spell book worked.
- ClassicAPI gives every frame a HookScript. CreateActionButton set the OnClick only "if not f.HookScript". ClassicAPI's own AddOnCompat.lua
  hid HookScript on pfActionBar buttons, but only for an add-on folder called pfUI: gone with the UpsiUI folder. Now the 1.12 client always
  takes that way (pfUI.client <= 11200).
- Tests: tests\barpress.lua presses every button by mouse and key; PFUI_CAPIHOOK=1 gives the test client's frames a HookScript (released 2.0.1
  fails it, all 120 buttons).

## Quest database error spam (25 Dec 2026; hotfix 2.0.3; no new files)

Antimuggles: "database.lua:1915: attempt to index global 'record'" in every frame. In GetQuestIDs a replace had put `record` for quests[id]; only
run when several quests share a name and the client gives no usable quest link. Tests: questlife.lua (seven Defias Brotherhood quests, no link),
globals.lua (compiled code of every file: a name that is read and set nowhere; its KNOWN list holds the harmless ones).

## Wrong items: another realm's numbers, DMorph looks, the lost slot field (25 Dec 2026; no new files)

User: "why is this saying he has a wand on his legs". The server numbers every transmogrified item (1000000+), each realm for itself; the game keeps
ONE item list (WDB\itemcache.wdb, also in memory) for all realms and never asks again. Proof: raid logs of Y'Shaarj reached 1003125 on 20 Dec, the
list goes to 1040000; Dindus' head 1001764 = Blooddrenched Mask, Tactician's Satin Pants (22 Nov - 3 Dec), Blooddrenched Mask again. 880001-999999 are
DMorph's looks, read as gear by inspect and by the raid logs (17 Dec BWL: 30 players). pfUI.api.WrongItem(link, slot) = "realm" / "look" / nil; used by
libtooltip, charstats (list + stats), the inspect slots, octoshare-groupgear, combatant.lua (3 copies: here, OctoRank, WhoDidIt). A wrong item of the
RIGHT slot cannot be seen from Lua. The cure is a DLL: at 0x555740 (every world entry, no world objects) drop the entries >= 1000000 of the item cache
at 0xC0E2A0 (list of entries +0xC, link offset +4, delete = vtable[0](entry)). Not built.
compat/vanilla.lua's GetItemInfo left out the equipment slot: dropping a new bag on a full one (1.4.18) never worked in the game. Tests: wornitem.lua,
charstats.lua, octoshare-groupgear.lua.

## Every text in Russian (25 Dec 2026, options seen in game, names + quest texts NOT; NEW FILES = full client restart; not released)

User, after Лев on Discord (options page half English): "translations to be 100% on everything ... start with russian", "we do this for all languages
after russian first to test". api\translate.lua (pfUI.lang) translates when a text is DRAWN: SetText of every font string, button and check button,
tooltip lines, chat and error lines. Code keeps writing plain English; GetText still answers the English. English players: nothing runs.
- FIRST TRY IN GAME (25 Dec): only headings were Russian. The setters were written into getmetatable(widget).__index as if it were a table; in this client
  ALL widgets share ONE metatable and its __index is a C function (WoW.exe 0x7039E0 makes it, 0x7020B0 is it). Now that function is wrapped once
  (Hook / Lookup; WATCH = the few method names we have, kinds[type] = ours; English players get the game's own back in Start). The test hosts had tables,
  so every check was green: mock.lua and lang.lua now have the one metatable with a function, and tests\inlanguage.lua reads what is really drawn.
- Words: env\octo6 / octo7 / world / game_ruRU.lua (7,478 + 217 + 1,536 + 4,070) on top of the older files. "%s of %s" lines are fitted by shape, glued
  lines by their known beginning / end. Player names are never translated (TL.Name). (Item, spell, quest and creature names: below, since the same day.)
- A new text: write English, then `perl tools/Missing.pl ruRU`, or see it fail in tests\russian.lua (every drawn text needs Russian or a line in
  docs\english-only.txt; PFUI_RUSSIAN=<file> writes the missing ones). Correct one: tools\FixWords.pl.
- The NEXT LANGUAGE (deDE, esES, frFR, koKR, zhCN, zhTW; only after Russian was tested in game): tools\Missing.pl <lang> <folder> <parts> writes numbered
  lists, translators get docs\translate.md, tools\PutWords.pl <lang> <env\file.lua> <folder> <first> <last> checks and writes the Lua file; list it in
  init\env.xml. TL.FONTS: fonts without that alphabet. MakeGameWords.ps1 makes the game's own texts.
- PFUI_LANG=ruRU: tests\run.lua in Russian, then tests\inlanguage.lua. It found: the meter kept its spells under the translated name (dispels,
  resurrections, cooldowns were never counted), reports, roll calls and rerolls went to the group in Russian, Totemic Recall was not seen, Open("Meters")
  stayed on the old page, "Find a setting" missed capitals. RULE: a translated word is never a table key, never compared with the game's text, never sent
  to other players: keep English in the data, translate when drawn; T["Spell"] AND "Spell" for the game's own names. TL.Lower, not string.lower, for
  searching.
- WORKS IN GAME (user, 25 Dec: "working now but can we go more tooltip everything"; "i want 100% translation"; "code all our translation database like
  we did our quest ... super light never loaded unless needed only 1 language loaded ever"). So since then EVERYTHING the game shows, in add-ons of its own:
  - `..\UpsiUI_ruRU` (words.lua: UpsiUI's newer texts + the client's own; names.lua: names of items, creatures, objects, quests, zones, spells, sets,
    enchants, and what spells do) read in TL.Start, only when Russian is picked. `..\UpsiUI_ruRU_Texts` (quests, NPC talk, books) read at the first
    quest / gossip / book / creature's line (TL.PackText, TALK events). Load on demand: other players read nothing. Neither folder is in this git repo.
  - Source: OctoWoW's own translation. The client's DBC files (patch-5) carry 8 languages in every text field (en ko fr de zh ru es pt), and the world
    database (DarkCore's tw_world backup, ~\tools\darkcore-backups) has locales_* tables (loc8 = Russian). Then pfQuest-turtle's quests, then our own for the
    custom content: lang\ruRU\*.tsv (English <tab> Russian). `perl tools/MakeLangPack.pl ruRU <sql> <dbc> ..` makes both (25 s); how it is packed
    stands at its top. After a new UpsiUI text only `perl tools/MakeLangPack.pl ruRU words`. Never put DarkCore's own unreleased rows in (id ranges, first backup).
  - A text is found by the key of its English (no English in the pack). Spells: the key leaves the numbers out, TL.SpellText puts them back. "Use: ... (2 Min
    Cooldown)", "(3) Set: ...", "Level 60 Tauren Warrior (Player)", "Linen Cloth: 3/10" are put together from their parts.
  - Names of players AND guilds are never translated (TL.Name, also friends, who, mail). Links in chat show the Russian name; clicked they carry the English
    one again (TL.Back in SetItemRef), or the server would refuse them. Shift-click into the auction search therefore types English.
  - Settings > General "Item's English name in tooltips" (global.langenglish, off).
  - Not possible from an add-on: names the game itself draws in the 3D world (over heads without nameplates). The client set to Russian does that.
  - tests\langpack.lua (PACK_DUMP=<file>: every name that went in must come out), tests\langaddon.lua = the game's LoadAddOn for the tests.
  - lang\ruRU\names.tsv, texts.tsv, spells.tsv: 22,350 lines of our own for what Turtle and OctoWoW added (translated 25 Dec by helpers with lang\RULES.md, checked by
    script and by samples, not by a Russian reader). A mistake: correct it there, then the full MakeLangPack. Emotes, restart messages and Hearthstone: tools\MakeEmotes.pl.
  - The database tables: `mkdir sql; cd sql; zcat <tw_world backup> | perl <UpsiUI>/tools/LangSql.pl`. The DBC files: patch-5.mpq with the MPQ extractor. pfQuest's
    language files (pfQuest-turtle) in ..\pfq\enUS and ..\pfq\<lang> beside sql.
  - For a release: the two folders must go out beside UpsiUI (zip, Octo Installer, launcher: open question). The other languages are the same command
    with another code; the server has koKR frFR deDE zhCN esES too, only the custom content and UpsiUI's own words need translating.

## Chat translator (25 Dec 2026, NOT seen in game)
- An add-on of its own, LoadOnDemand, in `ondemand\UpsiUI_Translate\`. UpsiUI carries the page entry (chat-options.lua) and one look at a setting per
  loading screen (chat-plus.lua P.Translator). User: "NONE OF THIS SHALL PUT EXTRA LOAD ON OUR ADDON!" Settings in `pfUI_cache.translate`, never in a layout.
- Set-up (user: "easy and bullet proof"): one tick "Chat translator" in the Octo Installer puts in the DLL alone; T.Apply switches an old WoWTranslate add-on off.
- The full notes (service, engine, models, DLL calls) are kept outside this public repo. User, 25 Dec: "hide the server address": T.SERVER is a go-between
  that passes lines on; our server's own address is never written here (tests\chattranslate.lua looks for it).

## Languages are add-ons of their own (25 Dec 2026, NOT seen in game; user: "move the old language files out too")
- `ondemand\UpsiUI_<lang>` (deDE esES frFR koKR ruRU zhCN zhTW: translations_, octo_, octo2_... , for ruRU also words.lua + names.lua) and
  `ondemand\UpsiUI_Client` (locales_*: the game's own words for a client that is not English). All LoadOnDemand. env\ keeps English only.
  At login an English player reads 201 KB of language files instead of 4950 (test host: 1 ms instead of 14, 10 MB less memory at the peak).
- api\translate.lua: TL.Start reads UpsiUI_<lang> (retry at PLAYER_LOGIN), the end of the file reads UpsiUI_Client when GetLocale() is not English.
  LoadAddOn while our own files are being read is safe: WoW.exe 0x48E980 -> 0x51F240 has no phase check and calls itself for dependencies.
  pfUI_LangFile runs a "text" file only for pfUI.langpick and adds its words to the list that is there (same table, others hold it).
- OctoLauncher installs ONE folder per link and makes no links (read in its app.asar), the game only sees direct children of AddOns: so they lie inside
  UpsiUI and `tools\Link-OnDemand.ps1` makes junctions beside it. It runs from "Add languages.bat" (players), Sync-RaidMarks.ps1 ("Play OctoWoW" shortcut,
  "Install UpsiUI DLLs.bat", Octo Installer); Linux / Mac: tools\link-ondemand.sh, run by
  install-linux.sh and by the "Play OctoWoW.sh" it makes (Octo Installer tests\languages.sh, all good on Ubuntu 25 Dec; not released).
  Not linked = the UI is English and a window in the player's language says what to double-click (TL.WANTS, TL.Load, Missing).
- An unticked box in the AddOns list makes LoadAddOn answer "DISABLED": TL.Load ticks it (EnableAddOn) and asks again; that counts at once (WoW.exe
  0x51E470 reads the list 0x51EA20 writes). Only for what the player picked, never for a missing add-on (2.0.6).
- A NEW language file goes in ondemand\UpsiUI_<lang>\ and its .toc, never in init\env.xml (tests\waste.lua). MakeLangPack.pl writes into ondemand\ now.
- O:FindLegacy compared names without any letter outside A-Z: in Russian and Chinese right-click settings found nothing. Asks in both languages now.

## What to translate, channel spam, deleted language folders (26 Dec 2026, Лев; NOT seen in game)
- `C.global.langgame / langnames / langquests / langaddons` ("1" = translated, the default), Settings > General > "What to translate" and the
  language button's last line. `TL.Choose` reads them once at the start. Whose a text is: `TL.Whose` reads debugstack for the first file that is
  not ours to pass it on, asked only while game or addons is off and only for a text that has a translation. tests\langwhat.lua (LANGWHAT=all|ui|names).
- A hole right behind a letter ("Up%s", "death%s") only takes an ending: "Up%s" made "ДействуетsiUI". `TL.Keep(name)`: an add-on's name stays.
- "You can only be in 10 channels at a time" over and over: the ranking engine's sender tried to join every 5 s for ever. Full = never asked; else
  three tries, then every ten minutes. Same change in OctoRank and WhoDidIt (Board.lua).
- Link-OnDemand.ps1 / link-ondemand.sh write what they put in to WTF\UpsiUI-extras.txt; what the player deleted stays away, "Add languages.bat" (-All) brings it back.

## Auction posting stuck at "0 up" (26 Dec 2026, Deathanu; NOT seen in game)
Stack size 1 splits a bigger stack into a free place, and `Free()` took the first one it saw, a quiver's or soul bag's too: refused by the game,
tried for ever. Now normal bags only (AH.FamilyOf); a stack that does not split (8 tries) or stays locked (10 s) ends the job with the reason.

## Mail next to "Mail" / TurtleMail (26 Dec 2026, F...; NOT seen in game)
Several items did not send. F's list of frames whose octoEdge is a function (the pixelsnap error) named SendMailSubjectEditBox and a nameless one: shirsig's
"Mail" and TurtleMail both put a stand-in there and in SendMailMailButton, and take over ClickSendMailItemButton. "Mail" was not on our list, so both
mailboxes ran and nothing could be attached. `pfUI.api.MailAddon()`: by name, or by the stand-in; ours stands aside, and OctoLazy's right-click too
(their attach waits a frame, ours cleared the cursor before that).

## PvP layouts: 66 of them on a page of their own (26 Dec 2026, NOT seen in game; NEW FILE = full client restart; released 2.1.0)
User: "add some pvp layout presets using our rules all modules for our classes ... move all frames use killing blow text ... look at wago ... 10 freestyle
ones and 2 for each class spec go make them AMAZING". modules\layouts-pvp.lua (pfUI.pvplayouts = FP), Layouts & Art > PvP.
- RL specs with spec.pvp: RL.Plan -> RL.PvpPlan; RL.Write / RL.WriteAround end with RL.PvpWrite / RL.PvpAround; RL.Paint -> RL.PvpPaint, RL.PvpShows.
  Saving first, going back, macros, sizes: all RL. The page is FV.AddPage(key, title, words): the Forever page builder with a row of choices on top.
- FP.FRAMES = the arrangements as "x from,x,y from,y,w,h" (read the comment above it), "<name" in a line = the other way round, FP.CORNERS = map, chat, meters,
  quests, buffs. FREE = the freestyle ones, SPECS = spells per spec + its arena and battleground line. Nothing is built before FP.Lists() is called (page
  opened or such a layout on). Keys: "PVP.x" and "PVP<CLASS>.x".
- RL.PvpForMe: any class can use any of them, the spells are always those of YOUR spec (healer arrangements: your healing spec); your race and worn usable
  trinkets (kind "item") go to the life savers. Not the same for everybody, so the cache key holds class, spec and trinkets.
- Each has: enemy cast bar >= 30 high with icon, focus + its cast bar, enemy list (dots.lua, players only), the target with a row of debuffs AND of buffs,
  range for every class, enemy swing for melee, second meter = kills, killing blow = the "extra" combat text area with killStyle "line".
- Order in the plan matters: target, its auras, then the cast bar, enemy swing, focus. What does not fit goes to the nearest free place, never on the character.
- A layout name must not be a spell, item or NPC name: the Russian name of a layout would replace the ability's ("Ambush" became Cornered).
- tests\layouts-pvp.lua (28 s: 5,346 plans). Contact sheet of all plans and pictures: PFUI_DO + PFUI_SHOT, as for Forever.

## Windows showing through each other + "Only this zone" (27 Dec 2026, Lobo, Morlitanan; NOT seen in game)
- Three causes. (1) The quest log's Translate / link buttons were on the screen itself in DIALOG: now children of the log (pfquest\quest.lua InLog).
  (2) The floating whisper window opened in HIGH, the bags' layer, so their parts mixed: now MEDIUM + SetToplevel. (3) Most of our windows, the bags
  too, had no SetToplevel(true): Raise() most likely does nothing without it, so 2.0.11's "bags on top" could not work. All windows have it now.
- Chat strips (panel.lua) MEDIUM for good (was DIALOG); BO.Strips is gone. pfSpellQueue and pfCombo1-5 HIGH -> MEDIUM.
- The options window has parts on fixed levels: not toplevel; it raises the other DIALOG windows that are open when it opens (gui.lua).
- tests\layers.lua: every window in UISpecialFrames needs SetToplevel(true). A new window that lacks it fails the test.
- Quest map in mode 5: UpdateNodes hid all pins on other zones. Now the tracker is filled from your own zone (TrackOwnZone), the map shows its zone.
- tools\pfquest.patch made again (checked: it gives exactly our files).

## Inspect talents: asks again, says what is missing (27 Dec 2026, NOT seen in game, released 2.1.2)
InspectTalentsFrame.lua:34 (2.0.15 guard). Lev: a druid and a warlock WERE targeted. Cause still unknown: the game's list (patch-4) has all nine
classes, no DLL or add-on here replaces UnitClass or the list. The old guard left an empty page without a word in that case.
- modules\turtle-wow.lua Page: player targeted but no class / no talents = up to 5 more tries (QueueFunction, 0.2 s), then ONE chat line
  "class <name>, <token>, list <count>". That line tells the cause: token nil = client, list below 9 or missing = another talent list.
- tests\inspecttalents.lua; PFUI_INSPECTFILE / PFUI_INSPECTDATA = the game's real files (both classes work).

## Combat text that says ON and does nothing, combat log lines lost, Blizzard's text (27 Dec 2026, Morlitanan; NOT seen in game, released 2.1.3)
Three things, two of them ours since 24 Dec 2026.
- Combat log: HoldCombatLog (chat.lua) writes the waiting lines later. The game's ChatFrame_OnEvent starts with strlen(arg4) at EVERY chat event; with no
  event going on arg4 is nil, the line failed inside a pcall and was gone ("one in 60-100 spells" came through). Flush now sets arg2-arg11 as a combat line has
  them and puts them back; an error there is said once. Whoever runs a chat handler later must give it all eleven.
- Part "Combat Text" off (disabled.sct, every new character) = B.live nil = no events, no timers, but the page read the saved setting and said ON; the test
  did nothing, only "Test on nameplates" worked. Now CT.IsOn() is the truth (page, sidebar through BZ.Shown, ready-made layouts), and CT:SetEnabled(true) /
  CT:TestMode(true) start the part at once (CT:Wake -> pfUI:LoadModule("sct") + pfUI.sct.Login). A test does not switch the part on for good.
- Blizzard's text: the button "Blizzard" for combat text now asks for it (CT:GiveGameText: scrolling text, damage, pet damage). The ON box, the power sign,
  a login and a layout do not: they only put back what was there (rule of 22 Dec). A number switched on in the game's options after ours had it off is kept
  (gameOff is dropped then); at login only SuperWoW's heal numbers are held off, the client saves the others itself.
- Quest map, "Now there are only dots": not found in the code. The sword / bag / cog pins are made and drawn over the dots in both tracking modes and after
  progress (tests\questlife.lua). They go only with "Quest Objective Icons (World Map)", which the first-start choice "Spawn Points" switches off; its
  tooltip says sword, bag and cog now. Asked Morlitanan to look there.

## Party gap, Enlighten Dummy, mobs' nameplates in Alterac Valley (27 Dec 2026, NOT seen in game, released 2.1.4)
- Morlitanan: "how to reduce spacing between party members unit frames? I cannot find the setting". There was none: every party frame has a place of its
  own in C.position. group.lua `group:Gap()` measures, `group:Gap(v)` moves frames 2-4 into even rows / columns v apart, the first one stays (a column that
  grows up, a row and two by two are kept). Nothing else is stored, nothing runs. Slider: Unit Frames > All frames > "All frames: party and raid".
- "Enlighten Dummy" (spell 51475, 30 min, next to the priest's Enlighten 51476) is marked hidden in Spell.dbc (attribute 0x80) like Defensive State:
  added to the list of "Hide Defensive State and similar" (api.lua SERVER). That box is off where UpsiUI was set up before it came; Ctrl + right-click ticks it.
- Mobs without nameplates in AV: our own battleground filter (bg_enemynpc, bg_friendnpc, bg_neutral are on by default since 16 Nov). "Even if I click them":
  not repeated offline, a targeted mob gets its plate back at once (tests\partygap.lua, real plates). User: "we need it optional" ->
  box "Show mobs in Alterac Valley" (Nameplates > Extras > Battlegrounds > Where; C.plates.bg_avmobs, off for everybody): enemy NPCs, friendly NPCs and
  neutral mobs keep their plates there whatever the other boxes say (P.AV: the zone's name in each client language).
- Click casting "not working at all ... I changed specs" (user, priest, 27 Dec evening): the spells were set, but clickcast was "0" on all 13 frames, already in
  the save file of 26 Dec 09:20, so before the spec change. Layout switches, ready-made and PvP layouts keep both the spells and the frames (checked). The page let
  you pick spells with every frame off. Now a spell picked while no frame is on switches on player, target, target of target, focus, pet, party, party pets
  and raid (CC.FramesOn), and the button "Switch on for my frames" does it for spells already set.

### Two Create Firestones, seals past the buff cap (28 Dec 2026, NOT seen in game, released 2.1.4)

- Morlitanan (warlock): the buff Firestone on the bar is the off-hand one after every login, also with the UI before. OctoWoW's Spell.dbc (patch-5) has two
  "Create Firestone" without a rank (17951 off hand -> item 13699, 51692 buff -> item 51932) and two "Create Spellstone" (2362 / 51695, items 5522 / 51933); the
  items share their names too. What swaps them is NOT known (no supersede in SkillLineAbility; our layouts leave a button of the same name alone). octo-layouts.lua
  L.twins (TW), warlocks only: remembers by number (GetActionInfo; pfUI_cache.twins) what you put there, puts it back 4 s after login or when it changes
  without PlaceAction / PickupAction; an item not made yet waits for BAG_UPDATE; five tries per slot. A layout's own spells tell the two apart as well. tests\twins.lua.
- Clank (paladin, SuperCleveRoidMacros): `[nomybuff:"Seal of Righteousness"]` past 32 buffs. Buffs without a slot are remembered in CleveRoids.OverflowBuffs and only
  left when their time ran out, so after Judgement the seal counted as on for up to 30 s: no new seal, and the next Judgement had nothing to judge. Now
  Judgement (SPELL_GO_SELF 20271) and a new seal drop it (CleveRoids.DropOverflowSeals). Built-in copy only (a separate SuperCleveRoidMacros has the
  same fault); patch also in Sync-SCRM.ps1. tests\scrm.lua runs the real code.

### Money line for area loot (28 Dec 2026, NOT seen in game, released 2.1.5)

- Eldriq (UpsiUI 2.1.3, ClassicAPI 1.27.2): coins taken by Auto Loot never show in chat or combat text, a right-clicked corpse does. Alone, the client writes
  "You loot ..." itself when a loot window's coins are taken; C_Loot.LootAllCorpses opens no window, so CHAT_MSG_MONEY never comes (in a group the server's
  share message should still come). autoloot.lua: AL.Gained (PLAYER_MONEY during a pass) and AL.Heard (CHAT_MSG_MONEY, quest reward) cancel each other out;
  what is left after .4 s of quiet gets one line (AL.MoneyLine): combat text, OctoBoards' gold looted, and the game's ChatFrame_OnEvent for every window
  that shows loot. Vendor, mail, trade, auction house open or just closed: not loot. Tests at the end of tests\autoloot.lua.

### Looted items in combat text: colour, icon, lowest quality (28 Dec 2026, NOT seen in game, released 2.1.6)

- Eldriq's wish; user: "all optional with on and off". db.lootColor, db.lootIcon (UpdateConfigOptIn in sct.lua: on for a new character, off on existing
  ones), db.lootMin (0 = off). EV:Loot reads colour, item number and name from the link in CHAT_MSG_LOOT; a colour nobody knows is always shown. The icon
  is separate from "spell icons" (opts.itemIcon in CT:Show); an area's "No icon here" still wins. Card "Looted items" on Messages and sounds with the
  message's own switch, every change shows EV:LootDemo's samples. Tests at the end of tests\sct.lua.

### Firestone again, quest mark beside the health bar (28 Dec 2026, NOT seen in game, released 2.1.7)

- Morlitanan after 2.1.4: the buff Firestone is still gone after login, and saved bars of an add-on bring the off-hand one. OUR mistake in 2.1.4: the game sends
  ACTIONBAR_SLOT_CHANGED before PlaceAction is over, so a post-hook on PlaceAction came too late: the player's own Firestone counted as a swap and the old
  one was put back. Now L.twins looks .5 s after the last change (TW.Wait) and asks when the hand last took something (PickupSpell / PickupAction /
  PickupContainerItem): more than .05 s before the drop = the player, the same moment = a script loading saved bars by name -> put back what the player had.
  UpsiUI's own placing: L.Mine(slot) (key map) and L.WriteBars (a layout's own is the right one from then on). SuperWoW's third return of GetSpellName
  (the spell's number) is tried first. tests\twins.lua plays the events in the game's order; the old test did not, that is why it passed.
- Quest marks were anchored to the name's end, so they moved with its length. plates.questbeside "name" (default) | "bar": L.PlaceMark in plates-lists.lua,
  set once per change; a plate without a bar uses the name. Tests in tests\run.lua after "quest mark on the plate".
- 28 Dec 2026, evening, released 2.1.8, NOT seen in game: the user wants the health bar as the standard. New key plates.questat ("bar" | "name";
  questbeside of 2.1.7 is dead). The right target arrow sat at the very same place: L.Update moves it outside the mark (o.qshift), the mark never moves.
- 28 Dec 2026, evening, released 2.1.8, NOT seen in game: LockStar's XP / reputation bar, hidden in layout mode and brought back, could not be
  moved until /reload (video). SetParent gives a frame the new parent's strata, with everything in it: the bar (BACKGROUND) came back in MEDIUM, its box
  dropped to BACKGROUND (d.liftStrata), under the bar. unlock.lua LayersOf / LayersBack note the layers in HideAway and put them on in HideBack.
- 28 Dec 2026, evening, released 2.1.9, NOT seen in game: LockStar's wish: micro menu and bag bar in columns, main bag only. C.panel.micro.perrow (8 =
  one row, as before), C.panel.bagbar.perrow (6), .bags (all | keys | main); panel.lua mb.Place (game's buttons and flat icons), bar.Fill, VIS.Place from
  the options (Action Bars > Bars > Micro menu & bag bar). UpdateTalentButton (the game) ties the quest button to the talent button: hooked, only does
  something with more than one row. A ready-made layout with its flat menu sets one row again.

### Keenhoof's raid log: ShaguScan's list, a better fight recorder (28 Dec 2026, NOT seen in game, released 2.1.10)
- Keenhoof's `/pfperf raid` (2.1.6, MC + Onyxia): UpsiUI 5 - 9% of the time; an unnamed frame on UIParent took 20 - 32 ms
  twice a second, most likely ShaguScan's ui.lua (its `core.guids` is never emptied, every window asks every filter about
  every unit ever met). `pfUI.shaguscanfix` in addoncompat.lua: every 10 s, units UnitExists has not known for 120 s go out
  of that list. Only runs with ShaguScan loaded and working. ShaguScan notes a unit again at its next event.
- Recorder (perf.lua): ClassicAPI counts CPU per script FUNCTION, so frames sharing one all give the same number.
  PF.Measure lists them once ("pfPlayer (x42)") and counts them once in the parts; the 40 watched scripts are now 40
  different ones, also in the first fight (PF.RecPick at its start, that frame not counted). PF.OwnLabel puts the add-on in
  front ("ShaguScan: UIParent > Frame", from CU.Owner). New in each fight: `addons` (ms a second) and `mem` (MB, growth
  since the fight before; first look behind the loading screen).
- "Parts of UpsiUI" was always empty: profiler.lua's P.Init puts the game's CreateFrame back at ADDON_LOADED and dropped
  perf.lua's wrapper with it. Now PF.NoteFrames(), called by pfUI.lua right after P.Init, only while measuring.
- Tests: tests\shaguscan.lua, tests\perf.lua.

### Swing timer: exact attack speed; character window's line (29 Dec 2026, Clank, NOT seen in game, released 2.1.10)
- Swing Timer > Text > "Time as" has a fourth choice "1.42 / 2.63" (C.swing.look.timefmt = "of2"): time left and attack
  speed, both with two decimals ("1.4 / 2.6" = "of" was there already).
- The class-coloured line on the character window (charLook.Head) ran through the guild's name: 42 -> 55, under it.
- Raymon (Execute without a target, Charge in Berserker Stance: only the icon gone, the key stays): most likely Action
  Bars > Highlights > "Not usable colour" with its opacity at 0. ClassicAPI shows a "?" for a macro whose conditions
  do not match, never an empty button. Not confirmed.

### Marked mails (29 Dec 2026, user, NOT seen in game, released 2.1.11)
- Tick box on every inbox row (or Ctrl + click; Shift + click on a box = a range), under the list: Mark all / Unmark (n),
  Take marked, Return marked, Delete marked (second click within 3 s). M.DoMarked(what), StepMarked; same pace and time
  limit as Collect all. Mails that will not go keep their mark and show why in red.
- The game gives mails no id: M.Follow (run by M.List) walks the old and new list side by side and keeps one record per mail
  (m.rec: mark, why). Call M.Touch(i) before taking / returning / deleting mail i, else equal mails can swap marks.

### The separate pfQuest, said out loud (29 Dec 2026, vibraloop, NOT seen in game, released 2.1.11)
- vibraloop's /pfmem: 90.8 MB "pfQuest", taken for UpsiQuest. The list shows real folder names (ADDON_LOADED): it is the
  separate add-on, kept by pfExtend (its toc: Dependencies: pfQuest). addoncompat never asked about pfQuest when another
  add-on needed it, and pfQuest-turtle always does. Now asked once, naming what goes off with it (NeededBy, also through
  others); not asked when UpsiQuest is switched off in the options. /pfmem says whose pfQuest it is.

### View distance above 777 crashes the game: warned about (29 Dec 2026, Lobo + brues, NOT seen in game, released 2.1.12)
- #132 around 0069C6DA..0069C8A9: the line from the mouse to farclip goes into a list of 0x800 entries with no bounds check
  (0xC962C0, see DmorphOcto history 2.8.4). perf-pc.lua: PC.TooFar, PC.FixFar, PC.WarnFar (StaticPopup 3 s after login,
  "Leave it" remembered per distance in pfUI_cache.farclipok), a red line on the Performance page, Go back to before never
  above 777. The raid graphics' kept value (perfsaved.farclip) is put right too.

### First Aid: Blizzard_TradeSkillUI.lua:191 skillOffset nil (29 Dec 2026, Лев, NOT seen in game, released 2.1.13)
- patch-4's TradeSkillListScrollFrame has its own OnLoad, which replaces the template's ScrollFrame_OnLoad (offset = 0). A redraw
  before TradeSkillFrame_Show reaches SetOffset fails; CraftUI has "or 0". turtle-wow.lua sets offset 0 when the add-on loads.

### Chat starting halfway up (29 Dec 2026, Not + Barbeque_Squirrel, cause WRONG, see the end of this file, released 2.1.13)
- WoW.exe 0x788750: the newest line always hangs at the message frame's bottom, an empty text counts as a line. The picture's gap = 6
  lines, so probably empty messages. chat.lua pfUI.chat.Readable drops them; /pfchat says how many, from which event, and text
  window against box (if those differ: the window's size is the cause instead).

### Hungarian: vibraloop's quest translation (30 Dec 2026, NOT seen in game, NEW FILES = "Add languages.bat" + full restart, released 2.2.0)
- He sent it for the separate pfQuest (db\huHU, 11,095 records, titles + objectives + descriptions, machine-made, names left English). Ours is the
  Russian way: lang\huHU\names.tsv + texts.tsv (tools\QuestTsv.pl reads his folder) -> `perl tools/MakeLangPack.pl huHU own` -> ondemand\UpsiUI_huHU
  (titles) + _Texts (1.8 MB, read at the first quest). Titles, objectives, descriptions.
- 456 titles that are also an interface word, an item, a creature or a spell stay English: a title is translated wherever it is drawn. Texts the older list
  cut at 511 characters are left out. A correction: his line in the .tsv, then MakeLangPack. TL.FONTS.huHU: fonts without long o / u; Myriad-Pro instead.
- UpsiUI itself, the game's windows and the emotes: 21,950 texts, env\octo6_huHU.lua (made by tools\PutWords.pl from numbered lists, twelve helpers, rules
  lang\RULES-huHU.md) + env\octo7_huHU.lua (by hand: new texts go HERE), then `perl tools/MakeLangPack.pl huHU words`. Stays English: docs\english-only-huHU.txt.
  tests\russian.lua checks both languages: a new text needs Russian AND Hungarian now (`perl tools/Missing.pl huHU`).
- Items, creatures, places and spells stay English (vibraloop's choice), so "Bag %s" would have made nonsense of "Bag of ...": TL.NAMESEN lets such a one-word
  pattern take only a number or a known word. Checked over 57,123 names of the game.
- STILL ENGLISH, waiting for vibraloop: hand-in texts, short goals, NPC talk, books, spell descriptions. Lists: AddOns\UpsiUI-Hungarian-lists (tools\TodoTexts.pl; keep
  the todo folder, the answers go by its numbers). His done\ files: `perl tools/TakeTexts.pl huHU <todo> <done>`, then `perl tools/MakeLangPack.pl huHU own`.
- Chat translator: Hungarian on our server (live 30 Dec) and in ondemand\UpsiUI_Translate: hu pairs, detection by words and long o / u, three test lines. "Other
  languages with my alphabet" shows for our server too now.

### Postie beside UpsiUI (30 Dec 2026, Postie 0.6.2 seen in game with our mailbox switched OFF by hand; the automatic stepping aside NOT seen in game, released 2.2.0)
- Apollyx's (vibraloop's) mail add-on. "Postie" in MAILERS (api\api.lua): while it is on for the character our mailbox, its hooks and OctoLazy's right-click stand
  aside, also before its window is loaded (Postie itself starts at login, only Postie_Mailbox waits). Not in addoncompat.lua on purpose: no "already built in".
- Octo Installer 3.7.0 offers the official zip (gitlab.com/apollyx/postie-releases) as an unticked row, one release by SHA-256: test a new one, then change its Pin.
- NEXT, allowed by UPSIUI-PERMISSION.txt in the zip: mail history (7 days, search) and C.O.D. rules in our own mailbox, with the credit "Mail history and C.O.D.
  rules: Powered by Postie · Created by Apollyx" + link (octowow.st/git/vibraloop/Postie-1.12) on History, Mail settings, About and in the README.

## Mail history + C.O.D. rules from Postie (30 Dec 2026, NOT seen in game, released 2.3.0; NEW FILE = full client restart)
User: "add the mail history and C.O.D. rules now", then "make sure he is credited like we said and he has a link in our addon".
- Adapted from Postie 0.6.2 (Core\History.lua, UI\COD.lua) with Apollyx's written permission (UPSIUI-PERMISSION.txt in Postie's
  zip): ONLY history recording / seven-day clean-up / search, and C.O.D. blocking + approvals. No other Postie code, art or docs.
- The credit is agreed word for word and stays English in every language (docs\english-only*.txt): "Mail history and C.O.D.
  rules: Powered by Postie · Created by Apollyx" + https://octowow.st/git/vibraloop/Postie-1.12, on the History tab, the Mail
  page, About and in the README. tests\mail.lua checks the words and the link.
- modules\mail-history.lua (pfUI.mail.history = H). H.Install at our first MAIL_SHOW wraps TakeInboxItem / TakeInboxMoney /
  ReturnInboxItem / DeleteInboxItem / SendMail; the wraps do nothing while another mail add-on (Postie) is on. A line is written
  when the game shows it happened (H.Wait -> H.Check by M.Follow's records; a send at MAIL_SEND_SUCCESS).
- Saved: pfUI_cache.mailhistory["Realm-Name"], seven days, 500 lines a character. Names: Store().codok / codno per realm + side.
- C.mail.history (opt-in), codblock ("0"), codalts / codfriends / codguild, codask. M.PayCOD asks H.Pay; the take wrap blocks too.

### Chat starting halfway up, the real cause (30 Dec 2026, Not, NOT seen in game, released 2.3.1)
- Not's /pfchat: "text 97 to 140, box 1 to 161", 0 empty messages. The game's UIParent_ManageFramePositions (patch-4) pins ChatFrame1's
  bottom at 85 + 17 (lower left bar) - 5 (last level) = 97, unless IsUserPlaced. Right-click on a tab = StopMovingOrSizing = our
  RefreshChat, so it went away until the game placed its frames again. octo-blizzard.lua held it back only for players with a Blizzard part on.
- chat.lua: UIParent_ManageFramePositions and FCF_UpdateDockPosition wrapped for everybody; pfUI.chat.FixSize once a second
  (f.pfPad / pfPadTop, five tries a session); /pfchat says "put back to size". The 2.1.13 empty-message filter stays, harmless.
- Lesson: /pfchat's "text X to Y" is the window itself; compare it with the box before thinking about the lines in it.

### NPC rides on the flight bar, own name in item counts (30 Dec 2026, LockStar, NOT seen in game, released 2.3.1)
- flight.lua FL.Ride: a taxi without TakeTaxiNode (Auberdine boat to Icepoint Rock) used to be FL.Resume's bare "In flight". Kept in
  pfUI_cache.flightrides["<place>^<gossip line>"] = { to, secs }; only when FL.ground >= 8 ticks (a /reload in the air stays unknown).
  15 s over its time = the time so far again. Never shared.
- tooltip.lua AddAlts(own): "Bank: 20" was the current character's, read as nobody's. With others in the list: own name first, Total last.
  Alone: as before. Without ClassicAPI the own bank comes from altitems while it is shut. tests\itemcount.lua.

### Home: "No flashing or moving" (30 Dec 2026, reksiu, NOT seen in game, released 2.3.1)
- N.Calm / N.SetCalm (octo-new.lua), B.Store().calm, per account. Anything new that moves in the options window asks N.Calm() first:
  N.Paint, X.PaintLights, X.Anim, octo-glow's timer (one still picture), About's NEW. A plain window skin without pictures: asked for, not built.

### Friend groups (30 Dec 2026, Bread, NOT seen in game, released 2.3.1)
- modules\socialmod.lua, pfUI.friendgroups = FG; pfUI_cache.friendgroups[realm] = { order, of[lower name], fold }, all characters of the realm.
  C.friendgroups.enable, opt-in. FriendsList_Update is replaced only while FG.Active() (on AND at least one group): FG.Rows = headings +
  friends, button IDs stay the game's friend numbers (0 on a heading), PaintFriend shared with the colours hook. FauxScrollFrame_Update
  runs first behind FG.busy (it calls the update again). Menu: W.TreeMenu from "Move to group" (friends only) and right-click on a heading.

### Header: online number and server time (30 Dec 2026, NOT seen in game, released 2.3.2)
- xmas-skin.lua X.Reply reads every ".server info" answer (also the player's own), X.ASK 60 s, X.ServerTime from the "Server Time:" line:
  GetGameTime is 12 hours off on Kalimdor. The panel and minimap clocks set to server time still use GetGameTime.

### Nameplates: "Overlap - no jumping" did nothing (30 Dec 2026, Khijazi, NOT seen in game, released 2.3.2)
- nameplates.Motion (nameplates.lua): the 1-pixel plate only stops the game's own layout. SuperWoW 2's NameplateMotion (0 overlap, 1 game,
  2 smart, 3 compact) and ClassicAPI's nameplateStackingTypes (C_CVar.Get/SetCVarBitfield, 1 enemies, 2 friends) lay plates out first.
  Old values in pfUI_cache.platemotion while the switch is on. Cause read from their sources, Khijazi's own setting not seen.

### The translator's own DLL (30 Dec 2026, works in game (user), released 2.3.3)
- vibraloop: "The translation service could not be set up." WoWTranslate v1.5, which the Octo Installer gave out, has no `configure_custom`: it never worked for
  anybody. tests\chattranslate.lua's stand-in said "ok" to every command; it answers like the real DLL now, an old DLL included.
- Ours: ~/tools/UpsiTranslate (same file name, same commands; only our own go-between, nothing written down, a thread only after the first line). Octo Installer 3.8.0.
- Chat > Translator: "How it works" (user: "be explained in the addon also"); a DLL that is too old says so and what to do. "keeps nothing" was not quite true: the
  server remembers recent lines in memory for a while, the page says so.
- Whispers (30 Dec, Apollyx: "hello meg tudod érteni?", user: "it should know all slang all words etc"): T.speaks remembers the language each player was last heard in
  (memory only, 200 players); from then on every line of theirs without an English word counts. Looks(w) = letters only Hungarian puts together. Whispers still start OFF.
  The slang itself is on the server (OctoWoW-Boards\translate\words_hu.py: BARE, SHORT, TALK, GIVE).
- Quest goals in tooltips stayed English until a quest or the quest log had been opened (user, 30 Dec): pfDatabase:FormatQuestText leaves its text in pfUI.lang.shown, and the
  quest texts are read when that line is drawn; TL.Fresh forgets the "no translation" of lines looked for too early. Long descriptions are translated before they are cut.

### Totemic Recall was four raid warnings at once (31 Dec 2026, NOT seen in game, released 2.3.4)
- Pellesnosk: "is there a way to turn off the totem recall sound? it blows my ears out". TT.Watch called every totem that went early "destroyed", with a sound each:
  a recall = up to four RaidWarning.wav in one tick. libtotem.recalled (set by the cast hooks) = no lines and no sound for 2 s; everything else makes one sound per look.
  Whether the recall spell has a loud sound of its own besides was not checked. "Sound" on Timers & alerts switches ours off in every version.
- Same player: a key could not be picked while the cursor was still in the set's name box. W.EndTyping() (octo-widgets.lua) before any "Press a key...", in the Key Map too.

### Combo points hidden behind the crest/dragon target frame (31 Dec 2026, NOT seen in game, released 2.3.5)
- Wolfahrt: combo points "in background of the target frame" next to the crest/dragon design. The elite dragon/crest (f.octoDragon, a child of the unit
  frame at level +8, wraps the frame's right side) sat over the combo dots, which anchor top-right of the target at plain MEDIUM strata. combopoints.lua
  now makes the five combo frames HIGH strata, so they draw above the decoration while staying below tooltips and menus. No new text; LuaCheck + full run.ps1 green.

### Proc check: a weapon proc's internal cooldown (1 Jan 2027, NOT seen in game, released 2.4.0)
- Ire on Discord: an addon to estimate the internal cooldown (ICD) of a weapon proc on an axe. New file modules\procwatch.lua (pfUI.procwatch), loaded
  after cdm-options.lua; a Proc check card + "Open Proc check" button on Quality of Life, slash /upsiproc and /procicd. Press Watch while you hit a level 60
  dummy: it reads your buffs each tick, counts a buff's rising edge (up now, not up last scan) as one proc fire (C_UnitAuras path, GetPlayerBuff/tipscan
  fallback), ignores gaps under 0.1s (the same swing counted twice), and keeps only running totals per proc - n, first, last, shortest gap - so memory never
  grows (NO list of every fire; tests\waste.lua spirit). Shows fires, procs per minute (n / attack-minutes) and the shortest gap, which is about the ICD; the
  read line is fixed text so it translates. Lazy window (built on first Open), OnUpdate set only while watching and cleared on Stop. Food/drink buffs filtered.
  NEW mark (octo-new SEED, qolgeneral card "Proc check", ver 2.4.0), RU + HU in env\octo7_*.lua + MakeLangPack, tests\procwatch.lua (16 checks: held buff
  counts once, fresh proc recounts, sub-0.1s ignored, PPM, ranking, 1000 fires stay flat, food ignored, Reset). LuaCheck + full run.ps1.

### The OctoBG page for players without OctoBG (1 Jan 2027, NOT seen in game, released 2.5.0)
- User: "if people dont have it installed when they click the tab it shows them full instructuions and what they are missing out on with the octobg
  features". New file modules\octobg-info.lua (pfUI.octobgInfo, page octobginfo, full client restart): sidebar row OctoBG under Combat with the red word
  "not installed"; page = what it does (R.FEATURES, 12 tiles), three ways to install (Octo Installer, OctoLauncher's custom git addon, zip) with links
  to copy, what to do after. Switched off: one button ticks it and reloads. An OctoBG from before it had pages here: how to update.
- With OctoBG running its own OctoBG\modules\UpsiPage.lua fills the section: nothing of our page is made, or R.Remove() takes it out again.
- octo-options.lua: the red word in the sidebar is for any section now: O.TAGS[section] = function, O.TAGTIPS[section][word] = its tooltip line.
- tests\octobg-info.lua (in run.lua); both add-ons together: OctoBG\tests\withupsi.ps1.

### The DLL pages in Quality of Life, BigWigs' colours (1 Jan 2027, NOT seen in game, released 2.5.0)
- User: "add full support in our QoL section for all dlls and what they can do superwow classic api etc all in our style sliders and tabs ... colour
  options for stuff we can change" + "Big wigs also needs implementing". New files (full client restart): modules\dll-options.lua (pfUI.dlloptions, pages
  dlls, dllsuper, dllcapi, dlltarget, dllpad, dllrings), modules\dll-extras.lua, img\blips\*.tga (tools\MakeBlips.pl).
- One tab "DLLs" in Quality of Life opens a room of tabs: O.TABROOM[key] = room, O.TABDOOR[key] = shows on both sides (O:LayoutTabs). nampower and
  UnitXP moved there from Settings (keys stnampower / stunitxp as before); DucielPerf, WeirdUtils and the versions page stayed in Settings.
- The settings are tables (X.SUPER, X.CAPI, X.TARGET, X.PAD): { cvar, label, tip, default, min, max, step, format } or a list; a CVar the DLL lacks has
  no row; X.Defaults writes only what differs. GetCVar raises an error for an unknown CVar: always pcall. They are game CVars, not in profiles.
- One switch, two places: NameplateMotion / nameplateStackingTypes and our C.nameplates.overlap follow each other; action camera rows set
  CameraKeepCharacterCentered 0; ClassicAPI's follow-target switches UnitXP's off; UncapSounds also sets the two channel CVars.
- pfUI.groundring (DucielPerf DP_AttachGroundShape: ring under the target / round you) and pfUI.mapdots (VanillaHelpers SetUnitBlip /
  SetObjectTypeBlip; cannot tint, one tga per colour; kinds only without WeirdUtils' minimapicons). All off by default: no events, no timer then.
- UnitXP page: combat text details (colours, icons, size, height, font, crits) and the "behind" angle. Which way the angle counts: not in its README.
- bigwigs-options.lua Render: colours (BW.Colour: all four values; hidden = function still shows, hidden = true not), typed text (get = false = a
  command), headers with a name. BigWigs' other plugin names have no Russian / Hungarian yet (about 700 texts, as before).
- tests\dll-options.lua (every row, defaults, rings, dots, tabs; with PFUI_SHOT pictures), tests\bigwigs.lua. RU + HU in env\octo7_*.lua.

### Rare mob tracker (1 Jan 2027, NOT seen in game, released 2.5.0; NEW FILES = full client restart; Discord - Fqte/Upsilon, user: "full tracking ... best alert ... full UI control ... all options ... made live via our bots")
- modules\rares.lua (pfUI.rares) + rares-options.lua. DATA = pfQuest's bundled DB, already installed: pfDB.meta.rares (453 rares, 440 coords, custom
  OctoWoW ids to 92212) + pfDB.units.data[id].coords{x,y,zone,respawn}. LIGHT: keeps only a name<->id map; a rare's coords are fetched only when needed;
  the scan loop runs only while on. Detection = the nameplate GUID scan (dots.lua pattern), by NAME, no tab-targeting.
- Alert: on-screen + chat + a chosen sound (R.SOUNDS) + auto raid-marker on your target in a group (never steals an existing mark); repeat-gap. Map pins +
  arrow REUSE pfQuest: pfDatabase:SearchMobID(id, {addon="UPSIRARE"}) + pfMap:DeleteNode + pfQuest.route.SetTarget. Kills/respawn in pfUI_cache.rares;
  respawn countdown. Full "Rare Tracker" page under Quality of Life with every option (alert/sound/soundid/marker/markicon/alertgap/autopin/killtrack/
  elites/zoneonly); /rares (show <name> / due / clean / list / on / off). Say UpsiQuest not pfQuest in drawn text.
- PHASE 2, realm-wide live timers over the bots (same day): opt-in C.rares.share, and only while Data sharing (OctoShare) is on. R.Report shares a
  sighting/kill as pfOS "rs" (zone^id^x^y^s|k, throttled 30 s); R.AskRealm asks the realm bot "rare^get^<zone>" on zone change (throttled 60 s/zone);
  R.Receive reads "~LK~rare^<zone>^id:killedAgo:seenAgo;..." into R.realm; R.RealmDueIn + R.Line show "realm: due in ...". Mirrors OctoLink exactly.
  SERVER HALF (deploy on Hetzner, see 3 - Boards\DEPLOY-rare-timers.md): schema.sql rare_timers; worker.py pfOS "rs" ingest + link-rares.txt writer (+ SQL/
  ORDER/TABLES); LinkDesk.scala "rare" case reads link-rares.txt and replies. DEPLOYED to Hetzner 1 Jan 2027 (server worker.py is DIVERGED from the
  PC copy - has KoS/watch_chat/char-link features the PC lacks, so only the rare additions were applied to the server's OWN copy, never overwritten;
  bot jar rebuilt with bundled JDK17 + Maven under "4 - Bots\build", scp'd to bridge/wowchat/wowchat.jar, octo-bot@* restarted). Round-trip tested:
  insert rare -> per-realm bot inbox (Y'Shaarj / N'Zoth isolated) -> stable hash, no churn. Awaiting a live player with Data sharing on to exercise it.
- tests\rares.lua (43 checks incl. the realm report/ask/receive/due-in). Opt-in: new chars ON, existing OFF + NEW glow 2.5.0. RU + HU done.

### Damage meter: Power Overwhelming no longer inflates DPS (1 Jan 2027, NOT seen in game, released 2.5.0; Discord - Tom)
- Demonology's Power Overwhelming (spell 51714) damages your OWN pet. With pets merged the pet's owner is you, so srcname == tgtname, and the friendly-fire
  guard (meters.lua M.Record, "dmg") - which required srcname ~= tgtname - skipped it, so the self-damage landed in your damage done and showed as a spell.
  Fix: drop the srcname ~= tgtname clause, so any own-unit damage (you->your pet, self) is friendly fire + taken, never damage done. tests\run.lua clog test
  adds a Power Overwhelming onto a merged pet and checks damage is unchanged while ff + taken rise. The quest-accept/decline keybind (octolazy.lua +
  Bindings.xml, JCriterio) also wired + shipped in 2.5.0.

### BigWigs' own settings in Russian and Hungarian (1 Jan 2027, NOT seen in game, released 2.6.0; user: "Translate them")
- The BigWigs pages draw BigWigs' own English. All of it (1,969 texts: core, 48 plugins, every raid and battleground module) is in docs\bigwigs-texts.txt,
  written by `perl tools/BigWigsTexts.pl` (runs BigWigs' files with stand-ins, tools\BigWigsTexts.lua; says what is new). Run it after every BigWigs update.
- Words: env\octo8_ruRU.lua + env\octo8_huHU.lua (about 1,650 each; the rest comes from `%s` lines and the game's own names pack). MakeLangPack.pl puts
  them at the end of words.lua behind GetAddOnInfo("BigWigs") enabled: English players load nothing, Russian / Hungarian players without BigWigs
  do not keep them (with BigWigs about 0.4 MB).
- A hole right behind letters ("request%s") is no pattern for the translator: those 16 macro tooltips are written out.
- Hungarian: names of bosses, spells and zones stay English. Names with no official Russian are our own: Эззел Темновар, Командир стаи Акселус ...
- What BigWigs calls out in a fight is not part of this. New dictionary file = .gitattributes, Publish-Launcher.ps1 $drop, Missing.lua.
- tests\bigwigs-words.lua (in run.lua): every listed text in both languages, no lost %s / new line, no half English, nothing kept without BigWigs.

### Proc check: damage procs, then a rebuild - clearer, better looking, save + compare (1 Jan 2027, NOT seen in game, released 2.6.0 then 2.7.0; Ire: "not tracking the weapon's decapitate procs" / "compare it with and without other items")
- 2.6.0: damage procs (a proc with no buff, e.g. a "Decapitate" axe) read from the combat log - nampower SPELL_DAMAGE_EVENT_SELF, else ClassicAPI's log; a hit
  is a proc when its spell is NOT in your spellbook (PW.ReadBook / PW.HitProc), white/ranged/thrown in PW.HITIGNORE. Detail panel with every number (PW.Detail).
- 2.7.0 fix: it showed NO damage procs in game because the spell-name resolver never tried GetSpellInfo (the call OctoWoW has). Added it first in PW.SpellName,
  plus a "Proc #id" fallback so an unnamed proc still shows, plus PW.KNOWN[id] / PW.KNOWNNAME (hard-coded known procs, e.g. Decapitate always counts).
- 2.7.0 clarity: buffs you CAST (in your spellbook: Battle Shout, auras, seals) are no longer counted (PW.Scan skips PW.book). The detail LEADS with the answer -
  PW.Verdict: a big "Internal cooldown <n>s", or a plain sentence ("need a few more procs") when too early. "Internal cooldown" moved out of the grid to the headline.
- 2.7.0 looks: window 360x504, gold title, right-aligned Fires / /min / ~CD columns, row highlight, divider lines.
- 2.7.0 save + compare: PW.Save(name) snapshots the run (summary only, tiny) into pfUI_cache.procwatch[char] (account cache, per-character key; not UpsiUI_char,
  which folder.lua can overwrite). PW.Compare(key) lines one proc up across Now + every setup; PW.AllKeys for the picker; Compare button toggles PW.mode.
  Name box (UpsiProcName EditBox) for "With Ring" etc. Green = more procs/min than the live run.
- New texts (note, Proc, Setup, name-box, two compare lines) in env\octo7_ruRU + huHU ("Proc" -> HU "Prokk" so it differs). tests\procwatch.lua: 71 checks incl a
  window build/drive smoke test (list + compare + empty). Full suite + Missing.pl ru/hu clean.
