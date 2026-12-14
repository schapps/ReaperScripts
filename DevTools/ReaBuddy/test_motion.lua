-- Checks how often the buddy is startled by playback. No REAPER needed:
--   lua DevTools/ReaBuddy/test_motion.lua [Motion.lua]
local here = arg[0]:match("^(.*[/\\])") or "./"
local lib = here .. "../../ReaBuddy/Lib/"
reaper = {}
local Motion = dofile(arg[1] or lib .. "Motion.lua")
local Characters = dofile(lib .. "Characters.lua")(lib)

local passed, failed = 0, 0
local function is(name, got, want)
  if got == want then passed = passed + 1
  else failed = failed + 1; print(("FAILED %s: got %s, wanted %s"):format(name, got, want)) end
end

-- level(t): master peak in dB, or nil while stopped. Returns how many times it jumped.
local function startles(secs, level)
  math.randomseed(3)
  local m, n, was = Motion.new(Characters.bear), 0, nil
  for k = 1, secs * 30 do
    local db = level(k / 30)
    m:update(1 / 30, {playing = db ~= nil, db = db or -150})
    if m.clip == "startle" and was ~= "startle" then n = n + 1 end
    was = m.clip
  end
  return n
end

is("pressing play on something loud", startles(20, function(t) return t % 5 > 1 and -3 or nil end), 0)
is("steady music", startles(120, function(t) return -4 - 24 * (t * 2 % 1) end), 0)
is("loud one-shots, 3 s apart", startles(60, function(t) return t % 3 < 0.4 and t > 1 and -3 or -150 end) <= 1, true)
is("a fairly loud hit", startles(20, function(t) return t > 10 and t < 10.5 and -9 or -50 end), 0)
is("a very loud hit in the quiet", startles(20, function(t) return t > 10 and t < 10.5 and -2 or -50 end), 1)
is("a very loud hit during music", startles(20, function(t) return t > 10 and t < 10.5 and -1 or -20 end), 0)
is("not again for a while", startles(80, function(t) return t % 20 > 10 and t % 20 < 10.5 and -2 or -50 end), 1)
is("again later", startles(125, function(t) return (t > 10 and t < 10.5 or t > 120 and t < 120.5) and -2 or -50 end), 2)

-- The hourglass and flags
local Props = dofile(lib .. "Props.lua")
Motion.GLASS, Motion.FLAG = Props.GLASS, Props.FLAG
local function run(m, secs, i) for _ = 1, secs * 30 do m:update(1 / 30, i) end return m.pose end
local m = Motion.new(Characters.bear)
local g = {sand = 0.01}
m:flip()
is("sand at the bottom before it's turned", run(m, 0.2, {glass = g}).sand, 1)
run(m, 2.5, {glass = g}); is("turned", m.pose.sand, 0.01); is("upright", m.pose.flip, 0); is("clip over", m.clip, nil)
m:flip(); run(m, 0.2, {glass = g, recording = true}); is("sits still while recording", m.clip, nil); is("turned anyway", m.pose.sand, 0.01)
run(m, 2, {}); is("put away", m.pose.glass < 0.01, true)
m:plant("marker"); is("plants", m.clip, "plant"); run(m, 2, {}); m:plant("region"); is("the next pops up", m.clip, nil); is("two flags", #m.flags, 2)
for _ = 1, 9 do m:plant("marker") end; is("no more than fit", #m.flags, Motion.MOST_FLAGS)
run(m, 4, {}); is("still up", #m.flags, 3); run(m, 3, {}); is("gone", #m.flags, 0)
m:plant("marker"); run(m, 2, {}); run(m, 2, {recording = true}); is("gone for a recording", #m.flags, 0)

-- Faces you during an emote and after it, even with the cursor still on it from the double-click
local on = {mouse_x = -60, mouse_y = 60}
m = Motion.new(Characters.bear)
run(m, 2, on); is("looks at the cursor", m.pose.face_x < -0.3, true)
for _, id in ipairs({"twirl", "pirouette"}) do
  m:play(id); run(m, Motion.length(id), on); is(id .. " ends facing you", math.abs(m.pose.face_x) < 0.1, true)
  run(m, 2, on); is(id .. " stays that way", math.abs(m.pose.face_x) < 0.1 and m.pose.yaw == 0, true)
  run(m, 2, {mouse_x = -120, mouse_y = 60}); is(id .. " follows it again once it moves", m.pose.face_x < -0.3, true)
end

print(("%d passed, %d failed"):format(passed, failed))
os.exit(failed == 0)
