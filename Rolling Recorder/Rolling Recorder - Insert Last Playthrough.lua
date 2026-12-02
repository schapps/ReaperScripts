-- @noindex
-- Inserts the audio the Rolling Recorder captured during the last (or
-- current) playback on the first selected track, at the edit cursor.

local dir = ({reaper.get_action_context()})[2]:match("^(.*[/\\])")
local RR = dofile(dir .. "Lib/RollingRecorderCore.lua")
if not RR.check_dependencies("Rolling Recorder") then return end

local ok, err = RR.export(reaper.GetSelectedTrack(0, 0), "playthrough")
if not ok then reaper.MB(err, "Rolling Recorder", 0) end
reaper.defer(function() end)
