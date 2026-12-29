-- (29 Dec 2026, Лев) the recipe list of the profession window starts at 0 before its first Show. Runs modules\turtle-wow.lua's
-- own lines. Run by tests\run.lua.
local ok = rawget(_G, "octo_ok") or ok
local h = io.open((rawget(_G, "octo_dir") or ".") .. "/modules/turtle-wow.lua", "r")
local src = string.gsub(h:read("*a"), "\r", "")
h:close()
local _, _, body = string.find(src, "(  HookAddonOrVariable%(\"Blizzard_TradeSkillUI\", function%(%)\n    local list = .-\n  end%)\n)")
ok(body, "turtle-wow.lua: the recipe list's start is there")
if body then
  local env, addon = {}, nil
  env._G = env
  env.HookAddonOrVariable = function(a, fn) addon = a fn() end
  local function Run(list)
    env.TradeSkillListScrollFrame = list
    local fn = loadstring(body)
    setfenv(fn, env)
    fn()
  end
  local list = {}
  Run(list)
  ok(addon == "Blizzard_TradeSkillUI" and list.offset == 0, "a list with no start gets 0")
  list = { offset = 7 }
  Run(list)
  ok(list.offset == 7, "one that has a start keeps it")
  ok(pcall(Run, nil), "no such list: nothing happens")
end
