-- Shadow Priest "Void" profile: dark, tidy, every module on. Runs after pfUI is loaded offline.
local C = pfUI_config
local FONT = "Interface\\AddOns\\pfUI\\fonts\\"
local IMG = "Interface\\AddOns\\pfUI\\img\\"
local NUM = FONT .. "Expressway.ttf"
local PURPLE = ".62,.42,1,1"
local BG = "0.035,0.035,0.045,0.92"

-- 1. the Octo look as the base (fonts, 1px black borders, ElvUI bars), then darker
pfUI.octo.ApplyLook(C)
C.appearance.border.background = BG
C.appearance.border.color = "0,0,0,1"
C.appearance.border.shadow = "1"
C.appearance.border.shadow_intensity = ".5"
C.appearance.accent.mode = "custom"
C.appearance.accent.color = PURPLE
C.appearance.castbar.castbarcolor = ".55,.35,.95,.9"
C.appearance.castbar.channelcolor = ".42,.25,.8,.9"
C.appearance.questdark = "1"
C.chat.global.background = "0.035,0.035,0.045,0.8"
C.meters.background = "0.035,0.035,0.045,0.85"
C.meters.texture = IMG .. "bar_elvui"

-- 2. unit frames: slim power look, dark bars on your side, class/reaction colour on enemies, no portraits
local CL = pfUI.ufClean
local mine, theirs, all = {}, {}, {}
for u in pairs(CL.ALL) do
  table.insert(all, u)
  if u == "target" or u == "ttarget" or u == "tttarget" or u == "focus" or u == "focustarget" or u == "ptarget" or u == "grouptarget" then
    table.insert(theirs, u)
  else
    table.insert(mine, u)
  end
end
CL.Pick(all, "slim")
CL.Portrait(all, "off")
CL.Colour(mine, "dark")
CL.Colour(theirs, "class")

-- 3. nameplates: clean dark Plater-style, soft shadow edge, your DoTs + CC with timers
local P, N = C.plates, C.nameplates
P.enable = "1"
P.bartexture = IMG .. "plates\\bar-soft"
P.skin = "shadow"
P.bgcolor = "0.035,0.035,0.045,0.9"
P.indicator = "arrows"
P.targetaccent = "1"
P.targetcolor = PURPLE
P.castlayout = "plater"
P.castheight = "12"
P.castbg = ".08,.08,.1,.9"
P.size_target = "112"
P.size_ooc = "90"
P.size_enemyplayer = "110"
P.size_enemynpc = "100"
P.size_friendlynpc = "75"
P.size_friendlyplayer = "75"
P.auras = "1"
P.debuffshow = "mine_cc"
P.auratimer = "1"
P.aurastacks = "1"
P.classicon_enemy = "1"
P.threat = "1"
P.aggroglow = "1"
P.c_safe = ".62,.42,1,1"
N.width = "130"
N.heighthealth = "12"
N.heightcast = "12"
N.showhp = "1"
N.hptextpos = "CENTER"
N.hptextformat = "percent"
N.enemyclassc = "1"
N.targetglow = "0"
N.targetzoom = "0"
N.healthtexture = IMG .. "plates\\bar-soft"

-- 4. combat text: silky floating numbers on screen, fountain off the enemy plate, purple crits that zoom in
local B = pfUI.sctB
local S = C.sct
S.enabled = true
S.style = "octo"
S.font = NUM
S.outline = "OUTLINE"
S.shadow = true
S.speed = 0.9
S.icons = true
S.spellNames = true
S.schoolColors = true
S.merge = true
S.mergeTime = 0.6
S.critLook.outline = "THICKOUTLINE"
S.critLook.tint = true
S.critLook.r, S.critLook.g, S.critLook.b = 0.72, 0.48, 1
S.critLook.glow = true
S.critLook.glowSize = 1.2
S.critLook.mark = "none"
S.critLook.hold = 1.3
S.procs = "Shadow Trance, Clearcasting, Spirit Tap, Shadow Weaving, Blackout, Inner Focus, Power Infusion"
for ak, a in pairs(S.areas) do
  a.anim, a.crit, a.feel = "float", "zoom", "smooth"
  a.critPath, a.critOwn = nil, nil
end
S.areas.note.anim = "static"
S.plates.hit, S.plates.crit, S.plates.feel = "fountain", "zoom", "smooth"
S.plates.critScale = 1.7
S.plates.critPath, S.plates.critOwn = nil, nil

-- 5. every module on (shaman totems / melee auto attack stay as they are)
C.disabled = C.disabled or {}
for k in pairs(C.disabled) do C.disabled[k] = "0" end
C.gcdbar.enable = "1"
C.autoloot.enable = "1"
C.range.enable = "1"
C.meters.enable = "1"
C.meters.windows = "2"
C.meters.mode1, C.meters.mode2 = "damage", "threat"
C.dots.show = "rows"
C.buffbar.pbuff.enable, C.buffbar.pdebuff.enable, C.buffbar.tdebuff.enable = "1", "1", "1"

-- the string: only these sections, compared with the defaults (combat text with its own defaults)
local keep = { global = 1, appearance = 1, chat = 1, tooltip = 1, panel = 1, bars = 1, unitframes = 1,
               plates = 1, nameplates = 1, sct = 1, meters = 1, gcdbar = 1, autoloot = 1, range = 1, dots = 1,
               buffbar = 1, disabled = 1 }
local def = pfUI.share.defaults()
def.sct = B.DEFAULTS.sct
local ignored = {}
for k in pairs(C) do if not keep[k] then ignored[k] = true end end
local text = pfUI.share.serialize(C, def, "pfUI_config", ignored)
local out = pfUI.share.enc(pfUI.share.compress(text))

-- check it reads back
local back = pfUI.share.parse(pfUI.share.decompress(pfUI.share.dec(out)))
assert(back and back.sct and back.plates and back.unitframes, "string does not read back")

local dir = os.getenv("OUTDIR")
local f = io.open(dir .. "/plain.txt", "wb") f:write(text) f:close()
f = io.open(dir .. "/string.txt", "wb") f:write(out) f:close()
local secs = {}
for k in pairs(back) do table.insert(secs, k) end
table.sort(secs)
print("SECTIONS " .. table.concat(secs, " "))
print("PLAIN " .. string.len(text) .. " ENCODED " .. string.len(out))
