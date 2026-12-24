-- pfUI Octo: the First steps card (modules/tutorial.lua), run by tests\run.lua.
local ok = octo_ok
local TU, FR, W = pfUI.tutorial, pfUI.firstrun, pfUI.octoui and pfUI.octoui.W
ok(TU and TU.Start and table.getn(TU.STEPS) == 5, "First steps loaded, five steps")
if TU and FR and W then
  local keepInit, keepStep = _G.pfUI_init, FR.NextStep
  local wasGui, wasUnlock = pfUI.gui:IsShown(), pfUI.unlock:IsShown()
  local function Shown() return TU.frame and TU.frame:IsShown() and true or false end
  local function Click(b) _G.this = b b:GetScript("OnClick")() end
  local function All() local t = {} for _, s in ipairs(FR.steps) do t[s.name] = true end return t end

  -- who sees it
  _G.pfUI_init = {}
  FR.NextStep = function() end
  FR:Start()
  FR.NextStep = keepStep
  ok(pfUI_init.tour == "wait" and not Shown(), "a new character: waits for the installer to finish")
  for k in pairs(All()) do pfUI_init[k] = true end
  FR:NextStep()
  ok(Shown() and TU.at == 1 and pfUI_init.tour == "done", "installer finished: the card is up at step 1")
  TU.Stop()
  FR:NextStep()
  ok(not Shown() and not pfUI_init.tourstep, "closed: never by itself again")
  _G.pfUI_init = { tour = "wait" }
  FR:Done()
  FR:NextStep()
  ok(not Shown(), "installer skipped: no card")
  _G.pfUI_init = All()
  FR:Start()
  ok(pfUI_init.wizarddone and not Shown(), "a character that had UpsiUI: no card")

  -- the steps tick when they were done
  pfUI.gui:Hide() pfUI.unlock:Hide()
  SlashCmdList.PFUI("tutorial")
  ok(Shown() and not TU.did and not TU.frame.back:IsShown(), "/pfui tutorial shows it")
  Click(TU.frame.go)
  TU.Check()
  ok(pfUI.gui:IsShown() and TU.did and TU.frame.ok:IsShown(), "step 1: the button opens the options, ticked")
  Click(TU.frame.next)
  ok(TU.at == 2 and pfUI_init.tourstep == 2 and not TU.did, "step 2 waits for a move")
  Click(TU.frame.go)
  TU.Check()
  ok(pfUI.unlock:IsShown() and not TU.did, "layout mode open: not done yet")
  pfUI.unlock:Hide()
  TU.Check()
  ok(TU.did, "layout mode closed: ticked")
  Click(TU.frame.next)
  Click(TU.frame.go)
  TU.Check()
  ok(TU.at == 3 and not TU.did, "step 3: a preview on screen is not enough")
  W.ByClick(function() end)
  TU.Check()
  ok(not TU.did, "a left click does not tick it")
  W.PartMenu("ufframes", nil, {})
  TU.Check()
  ok(TU.did, "a preview's right-click menu does")
  W.CloseMenus()
  Click(TU.frame.back)
  ok(TU.at == 2, "Back goes back")
  TU.Step(4)
  TU.frame:Hide()
  local before = pfUI_init.tourstep
  ok(before == 4, "the step is kept for a reload")
  if Mock.Shot and os.getenv("PFUI_SHOT") then
    TU.Step(3) TU.did = nil W.menuSeen = true TU.Check() Mock.Shot("tutorial3", TU.frame)
    TU.Step(5) Mock.Shot("tutorial5", TU.frame)
  end
  TU.Step(5)
  ok(not TU.frame.go:IsShown(), "the last step has no button to show something")
  Click(TU.frame.next)
  ok(not Shown() and not pfUI_init.tourstep, "Finish closes it")

  W.CloseMenus()
  if wasGui then pfUI.gui:Show() else pfUI.gui:Hide() end
  if wasUnlock then pfUI.unlock:Show() else pfUI.unlock:Hide() end
  _G.pfUI_init = keepInit
end
