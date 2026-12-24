if pfQuestOctoSkip then return end
-- UpsiUI (written by tools\Sync-pfQuest.ps1): is the packed database there? (24 Dec 2026) After an update the game only
-- finds new files once it has been closed completely; with a /reload they are missing. Then the quest part stands
-- aside, and restore.lua says what to do, instead of an error in every file.
local P = pfQuestPack
if not (P and pfDB and P.db == pfDB and next(P.names.zones) and P.looted and next(P.meta) and P.kinds and P.leads) then
  pfQuestOctoSkip, pfQuestOctoNoData, pfDB, pfQuestPack = true, true, nil, nil
end
if pfUI_LoadMark then pfUI_LoadMark("UpsiQuest's data read") end
