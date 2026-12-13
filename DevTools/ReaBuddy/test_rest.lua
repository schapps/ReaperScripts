-- Tests for idle time, breaks and bedtime. No REAPER needed:
--   lua DevTools/ReaBuddy/test_rest.lua
local here = arg[0]:match("^(.*[/\\])") or "./"
local Rest = dofile(here .. "../../ReaBuddy/Lib/Rest.lua")
local ok, bad = 0, 0
local function is(name, a, b) if a == b then ok = ok + 1 else bad = bad + 1; print("FAIL", name, a, b) end end

-- Runs for a while, one update a second. what(t) returns what's different from doing nothing.
local now, mouse, change
local function start() now, mouse, change = 1000, 0, 0; return Rest.new() end
local function go(r, seconds, what)
  local woke = 0
  for _ = 1, seconds do
    now = now + 1
    local w = what and what(now) or {}
    if w.move then mouse = mouse + 1 end
    if w.edit then change = change + 1 end
    if r:update(now, {mouse = mouse, change = change, cursor = 0, busy = w.busy, away = w.away, hour = w.hour or 12,
                      bedtime = 23, breaks = w.breaks ~= false}) then woke = woke + 1 end
  end
  return woke
end
local function work(t) return {edit = t % 60 == 0} end

-- Dozing off
local r = start(); go(r, 299); is("awake", r.asleep or false, false); go(r, 3); is("asleep", r.asleep, true)
is("stays asleep", go(r, 1000), 0); is("wakes once", go(r, 5, function() return {move = true} end), 1); is("awake again", r.asleep, false)
r = start(); go(r, 4000, function() return {busy = true} end); is("playback keeps it awake", r.asleep, false)
go(r, 290); is("five minutes after playback", r.asleep, false); go(r, 12); is("then dozes", r.asleep, true)
r = start(); go(r, 600, function() return {move = true, away = true} end); is("awake while you're in another program", r.asleep, false)

-- Breaks
r = start(); go(r, 5390, work); is("not yet", r.due, false); go(r, 20, work); is("due", r.due, true)
r:reminded(now); go(r, 5380, work); is("once", r.due, false); go(r, 30, work); is("and again 90 minutes later", r.due, true)
r = start(); go(r, 5000, work); go(r, 320); go(r, 5000, work); is("a break starts it over", r.due, false); go(r, 500, work); is("due after that", r.due, true)
r = start(); go(r, 5000, work); go(r, 200); go(r, 300, work); is("a short pause isn't a break", r.due, true)
r = start(); go(r, 5000, work); go(r, 400, function() return {move = true, away = true} end); go(r, 600, work); is("another program is a break", r.due, false)
r = start(); go(r, 6000, work); go(r, 310); is("taking one settles it", r.due, false)
r = start(); go(r, 6000, function(t) return {edit = t % 60 == 0, breaks = false} end); is("turned off", r.due, false)
r = start(); go(r, 5000, work); now = now + 30000; go(r, 600, work); is("the computer slept", r.due, false)

-- Late nights
local function at(hour, bedtime)
  local q = Rest.new(); q:update(0, {hour = hour, bedtime = bedtime}); return q.stage
end
for _, c in ipairs{{12, 23, 0}, {22.9, 23, 0}, {23, 23, 1}, {23.9, 23, 1}, {0, 23, 2}, {1.4, 23, 2}, {1.5, 23, 3}, {4.9, 23, 3}, {5, 23, 0},
                   {21, 21, 1}, {23.5, 21, 3}, {0, 0, 1}, {23.5, 0, 0}, {1, 0, 2}, {2, 2, 1}, {4.6, 2, 3}, {5, 2, 0}, {12, nil, 0}, {1, nil, 0}} do
  is(("%s with bedtime %s"):format(c[1], c[2]), at(c[1], c[2]), c[3])
end
local last = 0
for h = 0, 5.9, 0.1 do local q = Rest.new(); q:update(0, {hour = (23 + h) % 24, bedtime = 23}); is("sleepier and sleepier", q.sleepy >= last and q.sleepy <= 0.9, true); last = q.sleepy end

print(ok .. " passed, " .. bad .. " failed")
os.exit(bad == 0)
