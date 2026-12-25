if UpsiUI_Skip and UpsiUI_SkipEnd then UpsiUI_SkipEnd() end -- the last file: the other folder is running, its names go back (folder.lua)
-- the standalone pfQuest started with a pfUI of its own (folder.lua): what it calls on a click is the real one now, so
-- every helper only the stand-in has goes across (as pfquest\restore.lua does for the built-in one)
if UpsiUI_StandIn then
  local from, real = UpsiUI_StandIn, pfUI
  UpsiUI_StandIn = nil
  if type(real) == "table" and type(from.api) == "table" then
    real.api = real.api or {}
    for k, v in pairs(from.api) do
      if k ~= "emulated" and real.api[k] == nil then real.api[k] = v end
    end
    for _, k in ipairs({ "font_default", "backdrop", "backdrop_small", "backdrop_no_top" }) do
      if real[k] == nil then real[k] = from[k] end
    end
  end
end
