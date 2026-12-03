-- @noindex
-- Inserts the audio selected in the Rolling Recorder window on the first
-- selected track (or a new track if none is selected), at the edit cursor.

local dir = ({reaper.get_action_context()})[2]:match("^(.*[/\\])")
local RR = dofile(dir .. "Lib/RollingRecorderCore.lua")
if not RR.check_dependencies("Rolling Recorder") then return end

local start, len = RR.get_selection()
if not start then
  reaper.MB(len, "Rolling Recorder", 0)
else
  local ok, err = RR.export(reaper.GetSelectedTrack(0, 0), "region", start, len)
  if not ok then reaper.MB(err, "Rolling Recorder", 0) end
end
reaper.defer(function() end)
