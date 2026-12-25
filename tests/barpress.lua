-- (25 Dec 2026, Deathanu, Keen, user: no action button did anything, by key or mouse) every button must reach UseAction, with and without
-- a client whose frames have a HookScript of their own (ClassicAPI). PFUI_CAPIHOOK=1 runs the whole suite on such a client.
local ok = octo_ok
local B = pfUI.bars
ok(B and B[1] and B[1][1], "the action bars are there")
local keep = { use = _G.UseAction, eb = ChatFrameEditBox.shown, ks = rawget(_G, "keystate"), a1 = rawget(_G, "arg1"), down = pfUI_config.bars.keydown }
local used
_G.UseAction = function(slot) used = slot end
ChatFrameEditBox.shown = false
pfUI_config.bars.keydown = "0"

-- the game's own bindings call ActionButtonDown / Up with keystate set
local function Key(down, up, a, b)
  used = nil
  _G.arg1 = nil
  _G.keystate = "down" down(a, b)
  local early = used
  _G.keystate = "up" up(a, b)
  _G.keystate = nil
  return used, early
end
local dead, n = {}, 0
for bar = 1, 10 do
  for i = 1, 12 do
    local f = B[bar] and B[bar][i]
    if f then
      n = n + 1
      used = nil
      _G.keystate = nil
      f:Click()
      if used ~= f.id then table.insert(dead, "bar " .. bar .. " button " .. i) end
    end
  end
end
ok(n >= 12 and table.getn(dead) == 0, "a mouse click on each of " .. n .. " buttons uses its action (" .. (dead[1] or "all") .. ")")
local u, early = Key(ActionButtonDown, ActionButtonUp, 1)
ok(u == B[1][1].id and early == nil, "key 1 uses the first button when it comes up (" .. tostring(u) .. ")")
if B[6] and B[6][3] then
  ok(Key(MultiActionButtonDown, MultiActionButtonUp, "MultiBarBottomLeft", 3) == B[6][3].id, "a key of the bottom left bar too")
end
pfUI_config.bars.keydown = "1"
u, early = Key(ActionButtonDown, ActionButtonUp, 2)
ok(early == B[1][2].id, "with cast on key down it goes off when the key goes down")
pfUI_config.bars.keydown = keep.down
-- the frames of such a client: the button's click may never hang on "is there no HookScript"
if Mock.capiHook then ok(B[1][1].HookScript ~= Mock.capiHook, "ClassicAPI's HookScript there: the buttons use ours") end
local src = io.open("./modules/actionbar.lua", "rb")
local text = src:read("*a")
src:close()
ok(string.find(text, "if pfUI.client <= 11200 or not f.HookScript then", 1, true), "actionbar.lua asks for the client, not only for HookScript")
_G.UseAction, _G.keystate, _G.arg1 = keep.use, keep.ks, keep.a1
ChatFrameEditBox.shown = keep.eb
