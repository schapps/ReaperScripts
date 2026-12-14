-- Tests for the focus timer. No REAPER needed:
--   lua DevTools/ReaBuddy/test_timer.lua
local here = arg[0]:match("^(.*[/\\])") or "./"
local Timer = dofile(here .. "../../ReaBuddy/Lib/Timer.lua")
local ok, bad = 0, 0
local function is(name, a, b) if a == b then ok = ok + 1 else bad = bad + 1; print("FAIL", name, a, b) end end

local now
local function new() now = 1000; return Timer.new{focus = 25, short_break = 5, long_break = 15} end
local function go(t, seconds, asleep) for _ = 1, seconds do now = now + 1; t:update(now, asleep) end end

local t = new(); go(t, 100); is("off", t.phase, "off"); is("nothing to say", t.due or false, false)
t:start(now); is("focus", t.phase, "focus"); is("sand on top", t:sand(now), 0); is("settling", t:settling(now), true)
is("status", t:status(now), "Round 1, 25 min left")
go(t, 750); is("halfway", t:sand(now), 0.5); is("settled", t:settling(now), false)
go(t, 749); is("not yet", t.due, false); is("last minute", t:status(now), "Round 1, less than a minute left")
go(t, 1); is("due", t.due, true); is("still focus until announced", t.phase, "focus")
go(t, 300); is("waits for a recording to end", t.phase, "focus"); is("no less than nothing", t:left(now), 0)
t:next(now); is("break", t.phase, "break"); is("the whole break is left", t:left(now), 300)
go(t, 300); is("break due", t.due, true); t:next(now); is("ready", t.phase, "ready"); is("ready status", t:status(now), "Ready for round 2")
go(t, 500); is("doesn't start by itself", t.phase, "ready")
t:start(now); is("round 2", t.round, 2)
t:next(now); t:next(now); t:start(now); t:next(now); is("short break after 3", t.length, 300); t:next(now); t:start(now)
t:next(now); is("long break after 4", t.length, 900); t:next(now); t:start(now); t:next(now); is("short after 5", t.length, 300)
t:next(now); go(t, 601); is("put away in the end", t.phase, "off"); t:start(now); is("starts over", t.round, 1)

t = new(); t:start(now); go(t, 100); t:pause(now); go(t, 1000); is("paused", t:left(now), 1400)
is("paused status", t:status(now), "Round 1, 24 min left (paused)"); t:pause(now); go(t, 100); is("goes on", t:left(now), 1300)
t:pause(now); t:next(now); is("skipping unpauses", t.paused, nil)
t:stop(); is("stopped", t.phase, "off"); t:pause(now); is("nothing to pause", t.paused, nil)

t = new(); t:start(now); go(t, 1501, true); is("asleep: on a break already", t.phase, "break")
go(t, 400, true); is("the end of it waits", t.phase == "break" and t.due, true)
t = new(); t:start(now); now = now + 1700; t:update(now); is("a long freeze", t.due, true)
t = new(); t:start(now); now = now + 30000; t:update(now); is("the computer slept", t.phase, "off")

print(ok .. " passed, " .. bad .. " failed")
os.exit(bad == 0)
