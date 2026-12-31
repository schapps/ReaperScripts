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

-- Petting: every character has a nose, a belly and a head to pet, and ears if it has any,
-- and they're still there when it leans
for _, id in ipairs(Characters.order) do
  local c = Characters[id]
  local p = Motion.new(c).pose
  is(id .. " nose", c.touch(p, 0, c.nose), "nose")
  is(id .. " belly", c.touch(p, 0, -35), "belly")
  is(id .. " forehead", c.touch(p, 0, c.nose - 42), "head")
  is(id .. " misses", c.touch(p, 0, -400), nil)
  local b = c.ears
  if b then
    is(id .. " left ear", c.touch(p, -b[1], c.nose - 58 + b[2]), "ear_l")
    is(id .. " right ear", c.touch(p, b[1], c.nose - 58 + b[2]), "ear_r")
  end
  is(id .. " left foot", c.touch(p, -c.feet[1], c.feet[2]), "foot_l")
  is(id .. " right foot", c.touch(p, c.feet[1], c.feet[2]), "foot_r")
  local tail, left = 0, 0
  for x = -140, 140, 4 do for y = -140, 10, 4 do
    if c.touch(p, x, y) == "tail" then tail = tail + 1; if x < 0 then left = left + 1 end; if c.hit(p, x, y) ~= "body" then left = 1e9 end end
  end end
  is(id .. " tail", tail > 3, c.has_tail()); is(id .. " tail only on its side", left, 0)
  p.lean = 0.12
  is(id .. " nose, leaning", c.touch(p, -c.nose * math.sin(0.12), c.nose * math.cos(0.12)), "nose")
end
m = Motion.new(Characters.bear)
m:petted("belly"); run(m, 0.5, {}); m:petted("belly"); is("more ticklish", m.pet_n, 2)
m:petted("nose"); is("starts over somewhere else", m.pet_n, 1); run(m, 0.5, {}); is("surprised by a boop", m.pose.eye_open > 1.1, true)
run(m, 1, {}); is("then happy", m.pose.eye_happy > 0.8, true); run(m, 3, {}); is("over", m.pet, 0)
m:petted("ear_l"); run(m, 0.8, {}); is("leans into a scratch", m.pose.head_tilt < -0.08, true)
m:petted("foot_l"); run(m, 0.5, {}); is("kicks that foot", math.abs(m.pose.foot_l) + math.abs(m.vel.foot_l) > 0.1, true); is("not the other", math.abs(m.pose.foot_r) < 0.01, true)
for _ = 1, 3 do m:petted("foot_l") end; run(m, 0.5, {}); is("laughs out loud", m.pose.mouth_open > 0.3 and m.pose.tear > 0.5, true); run(m, 4, {}); is("feet still again", math.abs(m.pose.foot_l) < 0.01, true)
m:petted("tail"); run(m, 0.4, {}); is("looks round", m.pose.face_x > 0.4 and m.pose.eye_open > 1.05, true)
local lo, hi = 0, 0
for _ = 1, 40 do run(m, 1 / 30, {}); lo, hi = math.min(lo, m.pose.tail), math.max(hi, m.pose.tail) end
is("wags", lo < -0.15 and hi > 0.15, true); run(m, 4, {}); is("tail still again", math.abs(m.pose.tail) < 0.01, true)
m:petted("elbow"); is("anything else is the head", m.pet_where, "head")

-- The cursor dangled beside it gets a swipe, now and then
local function dangle(secs, o)   -- returns how many swipes, and the pose's furthest reach to either side
  math.randomseed(5)
  local b, n, was, l, r = Motion.new(Characters[o.char or "bear"]), 0, nil, 0, 0
  for k = 1, secs * 30 do
    local i = {playful = true, mouse_x = (o.x or 110) + (o.still and 0 or 12 * math.sin(k / 3)), mouse_y = o.y or 20}
    for key, v in pairs(o.i or {}) do i[key] = v end
    local p = b:update(1 / 30, i)
    if b.clip == "swipe" and was ~= "swipe" then n = n + 1 end
    if b.clip == "swipe" then l, r = math.min(l, p.hand_lx), math.max(r, p.hand_rx) end
    was = b.clip
  end
  return n, l, r
end
is("swipes", dangle(20, {}), 1)
local often = dangle(600, {}); is("now and then", often >= 6 and often <= 15, true)
is("not at a still cursor", dangle(60, {still = true}), 0)
is("not on the buddy", dangle(60, {x = 20}), 0)
is("not far away", dangle(60, {x = 300}), 0)
for name, i in pairs({recording = {recording = true}, asleep = {asleep = true}, sleepy = {sleepy = 0.9}, carried = {dragging = true},
                      ["taking notes"] = {activity = "notes"}, ["turned off"] = {playful = false}}) do
  is("no swipe: " .. name, dangle(60, {i = i}), 0)
end
is("not past the hourglass", dangle(60, {x = -110, i = {glass = {sand = 0.5}}}), 0)
for _, id in ipairs(Characters.order) do
  local _, l, r = dangle(12, {char = id}); is(id .. " swipes right", r > Characters[id].hands.wide[3] and l > Characters[id].hands.wide[1], true)
  _, l, r = dangle(12, {char = id, x = -110}); is(id .. " swipes left", l < Characters[id].hands.wide[1] and r < Characters[id].hands.wide[3], true)
end
m = Motion.new(Characters.bear); m:play("swipe"); run(m, 0.3, {mouse_x = 110, mouse_y = 0}); m:petted("head"); is("petting stops a swipe", m.clip, nil)
m:play("swipe"); run(m, 0.1, {recording = true}); is("so does recording", m.clip, nil)

-- High five: the paw that's up can be clicked, on everyone, and not once it's down
for _, id in ipairs(Characters.order) do
  local c = Characters[id]
  local b = Motion.new(c)
  local p = run(b, 1, {five = true})
  local u = c.hands.up
  is(id .. " paw up", p.palm > 0.8 and c.on_paw(p, u[3] + 6, u[4] - 2), true)
  is(id .. " belly isn't the paw", c.on_paw(p, 0, -35), false); is(id .. " nose isn't the paw", c.on_paw(p, 0, c.nose), false)
  run(b, 2, {}); is(id .. " paw down", p.palm < 0.05, true)
end
m = Motion.new(Characters.bear); m:play("five"); run(m, 0.15, {}); is("smack", m.pose.palm > 0.5 and m.pose.eye_happy > 0.5, true)
run(m, 3, {}); is("over with", m.clip == nil and m.pose.palm < 0.05, true)

-- Every emote ends, and leaves nothing behind, even when something else cuts it short
for _, e in ipairs(Motion.EMOTES) do
  for _, cut in ipairs({false, 0.35, 0.5, 0.7}) do
    local b = Motion.new(Characters.bear)
    b.next_yawn = 1e9
    b:play(e.id)
    if cut then run(b, e.length * cut, {}); b:play("nod") end
    run(b, (cut and 0 or e.length) + 3, {})
    local p, name = b.pose, e.id .. (cut and " cut at " .. cut or "")
    is(name .. " is over", b.clip, nil)
    local left = 0
    for _, k in ipairs({"over", "x", "y", "mic", "mic_free", "gum", "gum_pop", "gum_mess", "palm", "cans", "jets"}) do left = math.max(left, math.abs(p[k])) end
    is(name .. " leaves nothing", left < 0.05, true)
  end
end

print(("%d passed, %d failed"):format(passed, failed))
os.exit(failed == 0)
