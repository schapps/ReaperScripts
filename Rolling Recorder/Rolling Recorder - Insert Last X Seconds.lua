-- @noindex
-- Inserts the last X seconds the Rolling Recorder captured on the first
-- selected track, at the edit cursor.

local dir = ({reaper.get_action_context()})[2]:match("^(.*[/\\])")
local RR = dofile(dir .. "Lib/RollingRecorderCore.lua")
if not RR.check_dependencies("Rolling Recorder") then return end

local EXT = "SPS_RollingRecorder"
local last = reaper.GetExtState(EXT, "last_secs")
local ok, s = reaper.GetUserInputs("Insert Last X Seconds", 1, "Seconds", last ~= "" and last or "10")
local secs = ok and tonumber(s)
if not secs or secs <= 0 then return end
reaper.SetExtState(EXT, "last_secs", tostring(secs), true)

local done, err = RR.export(reaper.GetSelectedTrack(0, 0), "seconds", secs)
if not done then reaper.MB(err, "Rolling Recorder", 0) end
reaper.defer(function() end)
