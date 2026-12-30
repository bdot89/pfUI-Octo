-- UpsiUI: groups in the friends list (modules/socialmod.lua; 30 Dec 2026, Bread), run by tests\run.lua
local ok = octo_ok
local FG = pfUI.friendgroups
ok(FG, "friend groups loaded")
if not FG then return end
local T = pfUI.octoui.W.T
local NAMES = { "GetNumFriends", "GetFriendInfo", "GetSelectedFriend", "SetSelectedFriend", "FauxScrollFrame_Update",
  "FauxScrollFrame_GetOffset", "FRIENDS_TO_DISPLAY", "UnitPopupShown", "UIDROPDOWNMENU_INIT_MENU", "this" }
local keep = {}
for _, n in ipairs(NAMES) do keep[n] = rawget(_G, n) end
local cfg, store = pfUI_config.friendgroups.enable, pfUI_cache.friendgroups
pfUI_cache.friendgroups = nil

local people = { { "Alba", 1 }, { "Bran" }, { "Cora", 1 }, { "Dain" }, { "Edda", 1 } }
local sel, off, asked = 1, 0, nil
_G.FRIENDS_TO_DISPLAY = 10
_G.GetNumFriends = function() return table.getn(people) end
_G.GetFriendInfo = function(i)
  local p = people[i]
  if p then return p[1], 60, "Mage", "Stormwind", p[2], "" end
end
_G.GetSelectedFriend = function() return sel end
_G.SetSelectedFriend = function(i) sel = i end
_G.FauxScrollFrame_GetOffset = function() return off end
_G.FauxScrollFrame_Update = function(_, n) asked = n if off > n then off = 0 _G.FriendsList_Update() end end
local function Btn(i) return _G["FriendsFrameFriendButton" .. i] end
local function List()
  local out = {}
  for i = 1, 10 do
    local b = Btn(i)
    if b:IsShown() then
      if b.octoHead then
        local s = string.gsub(string.gsub(b.octoHeadText:GetText(), "|c%x%x%x%x%x%x%x%x", ""), "|r", "")
        table.insert(out, "[" .. s .. "]")
      else
        table.insert(out, people[b:GetID()] and people[b:GetID()][1] or "?")
      end
    end
  end
  return table.concat(out, " ")
end

pfUI_config.friendgroups.enable = "0"
FG.New("Raiders", "Cora")
octoFriendsStock = 0
_G.FriendsList_Update()
ok(octoFriendsStock == 1, "switched off: the game's own list")
pfUI_config.friendgroups.enable = "1"
FG.Drop("Raiders")
octoFriendsStock = 0
_G.FriendsList_Update()
ok(octoFriendsStock == 1, "no group yet: the game's own list")

FG.New("Raiders", "Cora")
FG.Move("Bran", "Raiders")
FG.New("PvP", "Edda")
octoFriendsStock = 0
_G.FriendsList_Update()
local want = "[-  Raiders  (1/2)] Bran Cora [-  PvP  (1/1)] Edda [-  " .. T("Other friends") .. "  (1/2)] Alba Dain"
ok(List() == want and octoFriendsStock == 0 and asked == 8, "headings with online / all, everybody under theirs: " .. List())
-- a click on a friend still reaches the right one
_G.this = Btn(3)
octoFriendClicked = nil
_G.FriendsFrameFriendButton_OnClick("LeftButton")
ok(octoFriendClicked == 3, "a friend's line still means that friend for the game")
-- fold
_G.this = Btn(1)
octoFriendClicked = nil
_G.FriendsFrameFriendButton_OnClick("LeftButton")
_G.FriendsList_Update()
ok(not octoFriendClicked and string.find(List(), "[+  Raiders  (1/2)] [-  PvP", 1, true) == 1, "a click on a heading folds it")
FG.Fold("Raiders")
-- scrolled further than a folded list is long
off = 99
ok(pcall(_G.FriendsList_Update) and not FG.busy and string.find(List(), "Raiders", 1, true), "scrolled too far: back at the start, no endless loop")
off = 0
-- order, rename, clean names, twice the same
FG.Shift("PvP", -1)
_G.FriendsList_Update()
ok(string.find(List(), "[-  PvP", 1, true) == 1, "Move up")
ok(FG.Rename("PvP", " Arena|cff ") and FG.Of("Edda") == "Arenacff", "renamed, friends keep it, no | in a name")
ok(not FG.Rename("Raiders", "arenacff"), "two groups never get the same name")
ok(FG.New("RAIDERS", "Alba") == "Raiders" and FG.Of("alba") == "Raiders", "a group that exists is used, whatever the letters")
ok(not FG.New("   "), "no name, no group")
-- right-click menus
local shows
local W = pfUI.octoui.W
local tree = W.TreeMenu
W.TreeMenu = function(f) shows = f() end
_G.this = Btn(1)
_G.FriendsFrameFriendButton_OnClick("RightButton")
ok(shows and shows[2].label == "Rename", "right-click on a heading: its menu")
_G.UIDROPDOWNMENU_INIT_MENU = "octoFriendsDrop"
_G.octoFriendsDrop = { which = "FRIEND", name = "Dain" }
local at
for i, v in ipairs(UnitPopupMenus["FRIEND"]) do if v == "PFUI_FRIEND_GROUP_MOVE" then at = i end end
ok(at and at < table.getn(UnitPopupMenus["FRIEND"]), "Move to group stands in a friend's menu, before Cancel")
local function Seen(name)
  octoFriendsDrop.name = name
  _G.UnitPopupShown = {}
  for i = 1, table.getn(UnitPopupMenus["FRIEND"]) do UnitPopupShown[i] = 1 end
  pcall(_G.UnitPopup_HideButtons)
  return UnitPopupShown[at] == 1
end
ok(Seen("Dain") and not Seen("Stranger"), "only for friends, not for guild members or names in chat")
octoFriendsDrop.name = "Dain"
_G.this = { value = "PFUI_FRIEND_GROUP_MOVE" }
shows = nil
_G.UnitPopup_OnClick()
ok(shows and shows[2] and shows[2].fn, "it lists the groups")
if shows and shows[2] then local g = shows[2].label shows[2].fn() ok(FG.Of("Dain") == g, "a click puts the friend in") end
W.TreeMenu = tree
FG.Drop("Raiders")
ok(FG.Of("Alba") == "" and GetNumFriends() == 5, "a removed group: its friends stay")

pfUI_config.friendgroups.enable, pfUI_cache.friendgroups = cfg, store
for _, n in ipairs(NAMES) do _G[n] = keep[n] end
