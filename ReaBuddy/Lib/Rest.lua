-- @noindex
-- Time passing: noticing when nobody's there, how long the user has been at it without a
-- break, and how late it is. No REAPER calls, so it can be tested with a fake clock: see
-- DevTools/ReaBuddy/test_rest.lua.

local R = {}
R.__index = R

local IDLE = 300           -- seconds without anything happening: dozes off, and counts as a break
local BREAK_EVERY = 5400   -- 90 minutes
R.MORNING = 5              -- late nights end here
R.BEDTIME = 23             -- and start here, unless changed

local PAJAMAS, NODDING = 1, 2.5   -- hours after bedtime

function R.new() return setmetatable({stage = 0, sleepy = 0}, R) end

-- now: seconds, from a clock that keeps going while the computer sleeps. i: {
--   mouse, change, cursor   anything that's different when the user does something
--   busy                    playing, recording or rendering
--   away                    the mouse is being used in another program
--   hour                    0..24
--   bedtime                 hour, or nil when late nights are off
--   breaks                  wants to be reminded
-- }
-- Returns true on the moment it wakes up. Afterward: asleep, due (time for a break), stage (0
-- daytime, 1 past bedtime, 2 pajamas, 3 nodding off) and sleepy (0..1).
function R:update(now, i)
  local worked = i.busy or i.change ~= self.change or i.cursor ~= self.cursor or (i.mouse ~= self.mouse and not i.away)
  local there = worked or i.mouse ~= self.mouse
  self.mouse, self.change, self.cursor = i.mouse, i.change, i.cursor

  local last_there, last_worked = self.there_t or now, self.worked_t or now
  if not self.start_t or now - last_worked >= IDLE then self.start_t = now end
  local woke = false
  if there then
    woke = self.asleep or false
    self.asleep, self.there_t = false, now
  else
    self.there_t = last_there
    if now - last_there >= IDLE then self.asleep = true end
  end
  self.worked_t = worked and now or last_worked
  self.due = i.breaks and now - self.start_t >= BREAK_EVERY or false

  self.stage, self.sleepy = 0, 0
  if i.bedtime then
    local late = (i.hour - i.bedtime) % 24
    if R.past(i.hour, i.bedtime) then
      self.stage = late >= NODDING and 3 or late >= PAJAMAS and 2 or 1
      self.sleepy = math.min(0.9, 0.35 + late * 0.2)
    end
  end
  return woke
end

function R.past(hour, bedtime) return (hour - bedtime) % 24 < (R.MORNING - bedtime) % 24 end

-- The reminder was shown: the next one is as far away again
function R:reminded(now) self.start_t = now end

return R
