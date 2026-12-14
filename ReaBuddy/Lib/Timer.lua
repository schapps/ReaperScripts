-- @noindex
-- The focus timer: rounds of work with breaks in between. It never starts a round by itself,
-- and the end of one waits until the buddy has had a chance to say so. No REAPER calls, so it
-- can be tested with a fake clock: see DevTools/ReaBuddy/test_timer.lua.

local T = {}
T.__index = T

T.FOCUS, T.SHORT, T.LONG = 25, 5, 15   -- minutes, unless changed in the settings
T.LONG_EVERY = 4           -- rounds
local READY_FOR = 600      -- seconds to wait for the next round before putting the hourglass away
local GONE = 1800          -- no updates for this long: the computer slept, so never mind
local SETTLE = 14          -- getting down to work at the start of a round

-- prefs: {focus, short_break, long_break} in minutes, read when each one starts
function T.new(prefs) return setmetatable({prefs = prefs, phase = "off", round = 0}, T) end

-- phase: "off", "focus", "break", or "ready" for the next round. due: this phase has run out,
-- and that hasn't been announced yet.
local function begin(self, now, phase, minutes)
  self.phase, self.length, self.from = phase, (minutes or 0) * 60, now
  self.due, self.paused = false, nil
end

function T:start(now)   -- the first round, or the next one
  self.round, self.last = self.round + 1, now
  begin(self, now, "focus", self.prefs.focus)
end

function T:stop() self.round = 0; begin(self, 0, "off") end

function T:running() return self.phase == "focus" or self.phase == "break" end

function T:pause(now)   -- or go on
  if not self:running() or self.due then return end
  if self.paused then self.from, self.paused = self.from + now - self.paused, nil
  else self.paused = now end
end

-- now: seconds, from a clock that keeps going while the computer sleeps. asleep: nobody's there
function T:update(now, asleep)
  if self.phase == "off" then return end
  if now - self.last > GONE then return self:stop() end
  self.last = now
  if self.phase == "ready" then
    if now - self.from >= READY_FOR then self:stop() end
  elseif not self.paused and now - self.from >= self.length then
    self.due = true
    if asleep and self.phase == "focus" then self:next(now) end   -- already on a break
  end
end

-- On to what comes after this phase: once it's been announced, or to skip the rest of it
function T:next(now)
  if self.phase == "focus" then
    begin(self, now, "break", self.round % T.LONG_EVERY == 0 and self.prefs.long_break or self.prefs.short_break)
  elseif self.phase == "break" then begin(self, now, "ready") end
end

function T:left(now) return self:running() and math.max(0, self.length - ((self.paused or now) - self.from)) or 0 end

-- How much of the sand has run through, 0..1
function T:sand(now) return self:running() and 1 - self:left(now) / self.length or 1 end

function T:settling(now) return self.phase == "focus" and not self.paused and now - self.from < SETTLE end

function T:status(now)
  if self.phase == "ready" then return ("Ready for round %d"):format(self.round + 1) end
  local left = self:left(now)
  return ("%s, %s%s"):format(self.phase == "focus" and "Round " .. self.round or "Break",
    left > 60 and math.ceil(left / 60) .. " min left" or "less than a minute left", self.paused and " (paused)" or "")
end

return T
