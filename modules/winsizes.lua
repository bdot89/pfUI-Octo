if UpsiUI_Skip then return end -- pfUI Octo :: window sizes (12 Dec 2026), OctoOps' Settings > Sizes for pfUI's own windows. User: "they must work to
-- stuff in pfui". Settings > UI look > Sizes: Every window, then each window on top of it (per account, B.Store().sizes).
-- A window's own scale (its module may set one) is kept: ours multiplies it. Applied when the window shows; a window that
-- is open follows at once. Only windows that are seen are looked at, twice a second.
pfUI.octoui = pfUI.octoui or {}
local B = pfUI.octoui
local SZ = {}
pfUI.winsizes = SZ

-- key = the window's global name, its name here, what it is
SZ.LIST = {
  { "pfBag", "Bags", "Your bags." },
  { "pfBank", "Bank", "The bank window." },
  { "pfAuction", "Auction house", "UpsiUI's auction house." },
  { "pfMail", "Mailbox", "UpsiUI's mailbox." },
  { "pfLootFrame", "Loot", "The loot window." },
  { "pfLootHistory", "Loot history", "What dropped and who got it." },
  { "pfOctoLoot", "OctoLoot", "The loot browser." },
  { "pfMeterDetails", "Meter details", "A meter's full breakdown." },
  { "pfOctoBoards", "Leaderboards", "The realm leaderboards." },
  { "pfTalentPlan", "Talent planner", "The talent planner." },
  { "pfKeyMap", "Key map", "The keyboard picture to bind keys on." },
  { "pfKeyBindings", "Key bindings", "Every key binding in a list." },
  { "pfAddons", "Add-ons", "The add-on list." },
  { "pfWhisperHub", "Whispers", "The whisper window." },
  { "pfOctoArcade", "OctoArcade", "The minigames." },
}

local function Store()
  local s = B.Store and B.Store() or {}
  if type(s.sizes) ~= "table" then s.sizes = {} end
  return s.sizes
end
function SZ.Get(key) return tonumber(Store()[key]) or 1 end
function SZ.Want(key) return SZ.Get("all") * SZ.Get(key) end

local function Apply(name)
  local f = _G[name]
  if not f or not f.GetScale or not f:IsShown() then return end
  local now = f:GetScale()
  -- the module changed its own scale since we set ours (or we never did): that is the base
  if not f.szSet or math.abs(now - f.szSet) > .001 then f.szBase = now end
  local want = (f.szBase or 1) * SZ.Want(name)
  if math.abs(want - now) > .001 then f:SetScale(want) end
  f.szSet, SZ.used = want, true
end
function SZ.Set(key, v)
  Store()[key] = math.floor(v * 100 + .5) / 100
  for _, w in ipairs(SZ.LIST) do Apply(w[1]) end
end
function SZ.Reset()
  local s = Store()
  for k in pairs(s) do s[k] = nil end
  for _, w in ipairs(SZ.LIST) do Apply(w[1]) end
end

local tick = CreateFrame("Frame")
pfUI.api.libclient.Every(tick, .5, function()
  if (this.at or 0) > GetTime() then return end
  this.at = GetTime() + .5
  -- (24 Dec 2026: nobody has changed a size - 340 questions a second for nothing)
  if not SZ.used and not next(Store()) then return end
  for _, w in ipairs(SZ.LIST) do
    local f = _G[w[1]]
    if f and f.szSet or SZ.Want(w[1]) ~= 1 then Apply(w[1]) end
  end
end)
