# Parked: Art > Animations (6 Dec 2026)

User: "put the glow and animation work into a safe folder for now until we get it working properly leave it out of
the next release". `docs` is export-ignored, so nothing here ships or loads. Never seen in game.

## What is here
- `art-anim.lua` - the module (engine + the Art > Animations page). Goes back to `modules\art-anim.lua`.
- `tests-art.lua` - the test block. Append to `tests\art.lua`.

## To put it back
1. `modules\art-anim.lua`, and in `init\modules.xml` after `art-manager.lua`:
   `<Include file="..\modules\art-anim.lua"/>`
2. `api\config.lua`, after the `optframe` line:
   ```lua
   for _, k in ipairs({ "gem", "shimmer", "lowhp", "boss", "window", "full", "heal" }) do
     pfUI:UpdateConfigOptIn("art",  nil,           "anim_" .. k,       "1", "0")
   end
   pfUI:UpdateConfig("art",        nil,           "anim_speed",       "1")
   pfUI:UpdateConfig("art",        nil,           "anim_bright",      ".6")
   pfUI:UpdateConfig("art",        nil,           "anim_lowhpat",     ".3")
   ```
3. `tests\run.lua` MUST_LOAD: add `"art-anim"`.
4. `modules\octo-new.lua` SEED (set `ver` to the release it ships in):
   ```lua
   { id = "artanim", page = "artanim", ver = "x.y.z",
     text = "Art > Animations: breathing gems, shimmering fills, a red pulse on low health, boss glows, glinting window frames and flashes on full power and big heals." },
   { id = "animgem", page = "artanim", label = "Gems breathe", ver = "x.y.z",
     text = "The centre ornament of every bar outline glows in and out." },
   { id = "animlowhp", page = "artanim", label = "Low health pulses red", ver = "x.y.z",
     text = "Under the health level you pick, the frame's outline pulses red." },
   ```
5. Russian, at the end of `env\octo4_ruRU.lua`'s table:
   ```lua
   ["Animations"] = "Анимация",
   ["Gems breathe"] = "Камни дышат",
   ["Shimmer on the fills"] = "Блики на заливке",
   ["Low health pulses red"] = "Мало здоровья - красная пульсация",
   ["Low health under"] = "Мало здоровья ниже",
   ["Bosses glow red"] = "Боссы светятся красным",
   ["Flash when power is full"] = "Вспышка при полной энергии",
   ["Flash on a big heal"] = "Вспышка при большом исцелении",
   ["Windows"] = "Окна",
   ["Window frames shimmer"] = "Рамки окон мерцают",
   ["Speed and brightness"] = "Скорость и яркость",
   ["Speed"] = "Скорость",
   ["Brightness"] = "Яркость",
   ["Test the flashes"] = "Проверить вспышки",
   ["See it on a frame..."] = "Посмотреть на рамке...",
   ["All on"] = "Всё вкл.",
   ["All off"] = "Всё выкл.",
   ```

## Left in the live code (harmless without the module)
`modules\unitframes-octo.lua`: `f.octoKind = kind` (the unit's classification) and `o.midu0` / `o.midu1` (the centre
slice's texture coords) in `LayBarFrame`. The module reads them; nothing else does.

## Ideas not done
Pipes flicker, spinning gears (user: "all but the pipes and gears for now").
