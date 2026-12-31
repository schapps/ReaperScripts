-- @noindex
-- Decides the pose each frame. Layers add up into a target pose, and springs carry the
-- buddy toward it, so every change is soft. No REAPER calls here: the main script passes
-- in what's going on (see M:update), which keeps this testable with a fake clock.
-- Nothing here knows what a character looks like: hands move to spots the character names.

local sin, cos, pi, max, min, abs, exp, floor = math.sin, math.cos, math.pi, math.max, math.min, math.abs, math.exp, math.floor

local M = {}
M.__index = M

-- The pose: what every character has to be able to show. Hand positions are filled in from
-- the character's own "rest" spot.
M.REST = {
  x = 0, y = 0,            -- whole body offset (y < 0 is in the air)
  lean = 0,                -- whole body rotation, around the feet
  over = 0,                -- turned head over heels, on top of lean. Tails and scarves swing with lean, not with this
  squash = 0,              -- > 0 shorter and wider, < 0 stretched
  spin = 1,                -- horizontal scale, for twirls
  yaw = 0,                 -- the same twirl as an angle, for characters that can really turn
  breath = 0,
  head_x = 0, head_y = 0, head_tilt = 0,
  face_x = 0, face_y = 0,  -- -1..1, where the face points
  eye_open = 1,            -- 0 closed, 1 open, up to 1.25 wide
  eye_happy = 0,           -- closed eyes curve up instead of down
  brow = 0,                -- 0 hidden, 1 raised
  mouth_open = 0,
  smile = 0.5,
  blush = 0.35,
  tear = 0,
  ear_perk = 0,            -- > 0 up, < 0 drooping
  ear_l = 0, ear_r = 0,    -- extra angle per ear, for twitches
  hand_lx = 0, hand_ly = 0, hand_rx = 0, hand_ry = 0,
  feet_drop = 0,           -- 0 sitting, 1 legs dangling
  feet_swing = 0,
  foot_l = 0, foot_r = 0,  -- extra angle per foot
  tail = 0,                -- extra angle, for wagging
  puff = 0,                -- startled: fur stands on end, a robot's head pops up
  level = 0,               -- how loud playback is, for meters
  roll = 0,                -- turns while it plays, for reels and wheels
  peer = 0,                -- looking through a magnifying glass
  thumb = 0,               -- right paw gives a thumbs up
  cans = 0,                -- recording headphones: 0 off, 1 on
  focus = 0,               -- concentrating: brows down a little
  doze = 0,                -- asleep or nodding off
  cap = 0, blanket = 0,    -- nightcap on, tucked in
  held = 1,                -- how far out the held accessory is: put away while the paw is busy
  turn = 0,                -- keeps turning, for propellers and keys
  prop = 0, ink = 0,       -- how far out the prop is, and lines written (see Props.lua)
  press_l = 0, press_r = 0,   -- a paw just played a note on the synth: 1, fading to 0
  palm = 0,                -- the right paw is open, palm out, for a high five: 0..1
  front_r = 0,             -- 1: the right paw goes in front of the face, however low it is
  knob = 0, knob_v = 0, knob_grip = 0,   -- a big knob beside it: how far out, its value, a paw on it
  sleepy = 0,              -- late at night: 0 wide awake .. 1 can't keep its eyes open
  spot = 0,                -- in a spotlight, for a soloed track: 0..1
  glass = 0, sand = 1,     -- the hourglass: how far out it is, and how much has run through
  calm = 0,                -- its sand is the color for work at 0, for a break at 1
  flip = 0, tip = 0,       -- being turned over, 0..1; lying on its side while paused
  flag1 = 0, flag2 = 0, flag3 = 0,   -- flags for new markers and regions: how far out they are
  flag_up = 0, flag_grip = 0,        -- the first one is still in the air; the paw is on it
  jets = 0,                -- blue thruster flames under the feet, 0..1
  mic = 0, mic_turn = 0,   -- a microphone in the right paw: how far out it is, and its angle (see EmoteProps.lua)
  mic_free = 0, mic_x = 0, mic_y = 0,   -- 1: it's been let go of, and is there instead
  gum = 0, gum_pop = 0, gum_mess = 0,   -- a gum bubble's size, how far its bits have flown, gum stuck to the face
}

-- Moves the hands from where they are toward one of the character's named spots.
local function hands(q, spot, amount)
  amount = amount or 1
  for i, k in ipairs({"hand_lx", "hand_ly", "hand_rx", "hand_ry"}) do
    q[k] = q[k] + (spot[i] - q[k]) * amount
  end
end

local function clamp(v, a, b) return max(a, min(b, v)) end
local function smooth(t) t = clamp(t, 0, 1); return t * t * (3 - 2 * t) end
-- 0 -> 1 between a and b, holds, -> 0 between c and d
local function envelope(t, a, b, c, d) return smooth((t - a) / (b - a)) * (1 - smooth((t - c) / (d - c))) end
local function rnd(a, b) return a + (b - a) * math.random() end

-- Spring stiffness (how fast) and damping ratio (1 = no overshoot, lower = bouncier)
local SPRING = {
  default = {14, 0.9},
  eye_open = {38, 1}, eye_happy = {26, 1}, mouth_open = {18, 0.95},
  ear_perk = {20, 0.42}, ear_l = {24, 0.35}, ear_r = {24, 0.35},
  head_tilt = {9, 0.65}, lean = {10, 0.45}, squash = {20, 0.38},
  face_x = {10, 1}, face_y = {10, 1}, puff = {16, 0.5}, prop = {17, 0.5}, peer = {16, 1}, thumb = {22, 0.6}, palm = {20, 0.5},
  cans = {15, 0.75}, focus = {14, 1},
  doze = {6, 1}, cap = {11, 0.6}, blanket = {8, 0.75},
  glass = {15, 0.6}, calm = {8, 1}, tip = {11, 0.5},
  flag1 = {19, 0.5}, flag2 = {19, 0.5}, flag3 = {19, 0.5}, flag_up = {15, 0.7},
  held = {18, 0.6}, mic = {22, 0.6}, gum_mess = {26, 0.6}, feet_swing = {9, 0.25}, foot_l = {30, 0.5}, foot_r = {30, 0.5}, tail = {30, 0.6}, hand_lx = {13, 0.7}, hand_ly = {13, 0.7}, hand_rx = {13, 0.7}, hand_ry = {13, 0.7},
}
-- Driven directly by their clips
local DIRECT = {y = true, spin = true, yaw = true, breath = true, ink = true, level = true, roll = true, turn = true,
  sand = true, flip = true, flag_grip = true, jets = true,
  mic_free = true, mic_x = true, mic_y = true, mic_turn = true, gum = true, gum_pop = true,
  press_l = true, press_r = true, front_r = true, knob_v = true, knob_grip = true, sleepy = true}

local CLIPS = {yawn = 3.6, hop = 0.62, startle = 0.75, twirl = 0.8, land = 0.5, cheer = 1.5,
  five = 1.5, thumbs = 1.9, nod = 0.7, proud = 3.4, clap = 2.6,
  stretch = 2.8, rub = 2.4, nodoff = 6.4,
  swipe = 1.9, flip = 1.3, plant = 1.5, wince = 1.4, tumble = 1.1, shh = 1.6, spotlight = 2.6}
local FLIPPED = 0.75       -- how far into the clip the hourglass is the right way up again
local FLAGS_FOR = 5        -- seconds the flags stay up after the last new one
M.MOST_FLAGS = 3
local CLAP_AFTER = 0.55    -- taking the headphones off comes first
local CLAPPING = {45, 0.9}  -- springs for hands, or they couldn't keep up: clapping and playing keys

-- A jump scare is rare: the peak on the master has to be nearly at full scale, far over what
-- it's been hearing lately, and not right after pressing play. Levels in dB, times in seconds.
local STARTLE = {peak = -6, rise = 30, after = 1.5, cooldown = 90}

-- A paw swipe at the cursor, when it's been dangled beside the buddy for a moment. Now and then,
-- so it stays a surprise. Where counts is measured from the face, in buddy units; on the buddy
-- itself it's there to pet it, and that shouldn't get swatted.
local SWIPE = {near = 62, far = 190, above = 80, below = 110, speed = 50, lured = 0.7, first = 8, every = {40, 90}}

-- Clips that can be done with something in the right paw. For the rest it's put away first.
local KEEPS_HELD = {twirl = true, hop = true, startle = true, land = true, cheer = true, nod = true, proud = true,
  flip = true, nodoff = true, disco = true, headbang = true, pirouette = true, backflip = true}

-- Emotes: dances and poses to pick from in the shop. t: seconds since it started, n: 0..1
-- through it. They only set pose numbers, so every character can do all of them.
-- check: moments worth looking at on the check sheet.
-- quick: paws move too fast for the usual springs. flips: sets over and x directly.
local function beat(t, bpm) return t * bpm / 60 end
-- Face tucked into one elbow, the other arm flung up and out. side 1: face to the right paw
local function dab(q, s, e, side)
  if side > 0 then hands(q, {s.up[1] - 8, s.up[2] - 6, s.yawn[3] - 22, s.yawn[4] - 4}, e)
  else hands(q, {22 - s.yawn[3], s.yawn[4] - 4, s.up[3] + 8, s.up[4] - 6}, e) end
  q.head_tilt, q.head_y, q.head_x = 0.3 * e * side, 6 * e, 5 * e * side
  q.lean, q.face_x, q.face_y = 0.1 * e * side, 0.8 * e * side, 0.8 * e
  q.eye_happy, q.smile = e, 1
end
-- Bits for the emotes below
local function strike(t) t = t % 1; return t < 0.25 and smooth(t / 0.25) or 1 - smooth((t - 0.25) / 0.75) end   -- 0 up .. 1 down, down fast
M.EMOTES = {
  {id = "twirl", name = "Twirl", price = 0, length = 0.8},   -- a clip of its own, below
  {id = "wave", name = "Wave", price = 0, length = 2.2, check = {0.4}, move = function(q, s, t)
    local w = sin(t * 13) * 11
    hands(q, {s.rest[1], s.rest[2], s.up[3] + w, s.up[4] - 4 + abs(w) * 0.3})
    q.head_tilt, q.smile, q.brow, q.ear_perk = 0.1, 1, 0.6, 0.6
    q.face_x, q.face_y = 0, 0
  end},
  {id = "bow", name = "Take a bow", price = 40, length = 2.2, check = {0.45}, move = function(q, s, t, n)
    local e = envelope(n, 0.08, 0.3, 0.6, 0.85)
    hands(q, {s.wide[1], s.wide[2], s.write[3] + 4, s.write[4] + 4}, e)
    q.head_y, q.head_x = 13 * e, -5 * e
    q.head_tilt, q.lean = -0.16 * e, -0.07 * e
    q.squash, q.face_y = 0.13 * e, 0.9 * e
    q.eye_happy, q.smile = e, 1
  end},
  {id = "facepalm", name = "Facepalm", price = 40, length = 2.8, check = {0.5}, move = function(q, s, t, n)
    local e = envelope(n, 0.06, 0.2, 0.78, 0.95)
    local shake = sin(t * 7.5) * envelope(n, 0.28, 0.36, 0.66, 0.76)   -- no, no, no
    q.head_x, q.head_y, q.head_tilt = shake * 5, 7 * e, 0.07 * e + shake * 0.03
    hands(q, {s.rest[1], s.rest[2], s.rub[3] * 0.45 + q.head_x, s.rub[4] + 3 + q.head_y}, e)
    q.front_r = e > 0.3 and 1 or 0
    q.face_x, q.face_y, q.lean = shake * 0.4, 0.5 * e, 0.03 * e
    q.eye_open, q.eye_happy, q.smile = 1 - e, 0, 0.5 - 0.45 * e
    q.ear_perk, q.squash = -0.8 * e, 0.05 * e
  end},
  {id = "shrug", name = "Shrug", price = 40, length = 2, check = {0.45}, move = function(q, s, t, n)
    local e = envelope(n, 0.05, 0.22, 0.68, 0.9)
    local up = 5 * sin(clamp((n - 0.2) / 0.3, 0, 1) * pi)   -- and a bit more
    hands(q, {s.wide[1] - 2, s.wide[2] + 20 - up, s.wide[3] + 2, s.wide[4] + 20 - up}, e)
    q.head_y, q.head_tilt, q.squash = 4 * e, 0.15 * e, -0.03 * e
    q.face_x, q.face_y = 0.35 * e, -0.15 * e
    q.brow, q.smile, q.eye_open, q.ear_perk = e, 0.5 - 0.25 * e, 1, -0.3 * e
  end},
  {id = "peekaboo", name = "Peekaboo", price = 40, length = 3, check = {0.3, 0.68}, move = function(q, s, t, n)
    local hide = envelope(n, 0.03, 0.12, 0.5, 0.55)
    local boo = envelope(n, 0.52, 0.57, 0.82, 0.96)
    local x, y = s.rub[3] - 2, s.rub[4] + 1
    q.front_r = hide > 0.2 and 1 or 0
    hands(q, {-x, y, x, y}, hide)
    hands(q, {s.up[1] + 4, s.up[2] + 2, s.up[3] - 4, s.up[4] + 2}, boo)
    local hop = clamp((n - 0.53) / 0.14, 0, 1)
    q.y = -4 * hop * (1 - hop) * 14
    q.head_y, q.squash = 4 * hide, 0.07 * hide - 0.05 * boo
    q.lean = sin(t * 6) * 0.025 * hide   -- can't wait
    q.face_x, q.face_y, q.ear_perk = 0, 0, 0.9 * boo - 0.3 * hide
    q.eye_open, q.eye_happy = 1 + 0.2 * boo - 0.9 * hide, n > 0.7 and boo or 0
    q.brow, q.mouth_open, q.smile, q.blush = boo, 0.45 * boo, 1, 0.35 + 0.3 * boo
  end},
  {id = "flex", name = "Flex", price = 60, length = 2.8, check = {0.25, 0.6}, move = function(q, s, t)
    local pump = max(0, sin(t * 7))
    local side = t < 1.4 and -1 or 1
    local up, rest = s.cheeks, s.rest
    if side < 0 then hands(q, {up[1] - 16, up[2] - 8 - pump * 7, rest[3], rest[4]})
    else hands(q, {rest[1], rest[2], up[3] + 16, up[4] - 8 - pump * 7}) end
    q.face_x, q.face_y, q.head_tilt = side * 0.8, -0.2, side * 0.12
    q.squash, q.lean = -0.05 * pump, -side * 0.06
    q.eye_open, q.brow, q.smile = 0.75, 0.8, 1
  end},
  {id = "dab", name = "Dab", price = 60, length = 1.9, check = {0.5}, move = function(q, s, t, n)
    dab(q, s, envelope(n, 0.06, 0.16, 0.78, 0.92), 1)
  end},
  {id = "kiss", name = "Chef's kiss", price = 60, length = 2.4, check = {0.25, 0.55}, move = function(q, s, t, n)
    local lips = envelope(n, 0.05, 0.18, 0.36, 0.42)
    local fling = envelope(n, 0.38, 0.46, 0.78, 0.95)
    hands(q, {s.rest[1], s.rest[2], 5, s.cheeks[4] - 8}, lips)
    hands(q, {s.rest[1], s.rest[2], s.up[3] + 8, s.up[4] - 4}, fling)
    q.front_r = lips > 0.3 and 1 or 0
    q.palm = 0.9 * fling
    q.eye_happy, q.smile, q.blush = max(lips, fling), 0.3 + 0.7 * fling, 0.35 + 0.35 * fling
    q.head_y, q.head_tilt, q.lean = 3 * lips - 2 * fling, -0.05 * lips + 0.12 * fling, 0.07 * fling - 0.02 * lips
    q.face_x, q.face_y = 0.5 * fling, 0.2 * lips - 0.4 * fling
    q.squash, q.ear_perk = 0.05 * lips - 0.05 * fling, 0.7 * fling
    q.mouth_open = 0.22 * fling
  end},
  {id = "roof", name = "Raise the roof", price = 60, length = 3.6, check = {0.12, 0.2}, move = function(q, s, t)
    local b = beat(t, 126)
    local push = 0.5 - 0.5 * cos(b * 2 * pi)
    local side = floor(b / 2) % 2 == 0 and 1 or -1
    hands(q, {s.up[1] + 8, s.up[2] + 6 - push * 24, s.up[3] - 8, s.up[4] + 6 - push * 24})
    q.squash, q.head_y = 0.06 - 0.12 * push, 3 - 5 * push
    q.lean, q.head_tilt, q.head_x = side * 0.05, -side * 0.07, side * 3
    q.face_x, q.face_y = side * 0.3, -0.3 * push
    q.eye_happy, q.smile, q.mouth_open, q.ear_perk = 1, 1, 0.2 + 0.2 * push, push
  end},
  {id = "laugh", name = "Belly laugh", price = 60, length = 3.4, check = {0.25, 0.6}, move = function(q, s, t, n)
    local e = envelope(n, 0.03, 0.14, 0.8, 0.97)
    local ha = abs(sin(t * 11)) * e
    local rock = sin(t * 2.6) * e
    hands(q, {s.gift[1] * 0.55, s.gift[2] - 4 + ha * 5, s.gift[3] * 0.55, s.gift[4] - 4 + ha * 5}, e)
    q.lean, q.head_tilt = rock * 0.1, rock * 0.1
    q.head_y, q.squash = -5 * ha, 0.05 * e - 0.09 * ha
    q.face_x, q.face_y = rock * 0.3, -0.45 * e
    q.eye_happy, q.smile, q.mouth_open = e, 1, (0.35 + 0.35 * ha) * e
    q.blush, q.tear = 0.35 + 0.5 * e, envelope(n, 0.35, 0.5, 0.85, 1)
    q.ear_perk, q.foot_l, q.foot_r = -0.3 * e, 0.25 * ha, 0.25 * ha
  end},
  {id = "doubledab", name = "Double dab", price = 80, length = 2.6, check = {0.3, 0.72}, move = function(q, s, t, n)
    local l, r = envelope(n, 0.04, 0.12, 0.4, 0.5), envelope(n, 0.5, 0.58, 0.86, 0.96)
    if n < 0.5 then dab(q, s, l, -1) else dab(q, s, r, 1) end
  end},
  {id = "disco", name = "Disco", price = 80, length = 4.2, check = {0.06, 0.18}, move = function(q, s, t)
    local b = beat(t, 118)
    local up = floor(b) % 2 == 0
    local side = floor(b / 8) % 2 == 0 and 1 or -1
    local a = {s.rest[1], s.rest[2], s.up[3] + 4, s.up[4] - 12}
    if not up then a = {s.rest[1], s.rest[2], s.rest[1] + 26, s.rest[2] - 4} end
    if side < 0 then a = {up and s.up[1] - 4 or s.rest[3] - 26, up and s.up[2] - 12 or s.rest[4] - 4, s.rest[3], s.rest[4]} end
    hands(q, a)
    local k = up and 1 or -1
    q.lean, q.head_tilt = side * k * 0.09, -side * k * 0.1
    q.head_x, q.squash = -side * k * 4, 0.05 * (1 - abs(sin(b * pi)))
    q.face_x, q.face_y = side * k * 0.6, up and -0.5 or 0.4
    q.eye_happy, q.smile = 1, 1
  end},
  {id = "floss", name = "Floss", price = 80, length = 4, check = {0.1, 0.22}, move = function(q, s, t)
    local w = sin(beat(t, 190) * pi)
    local y = max(s.rest[2], s.rest[4]) + 2
    hands(q, {s.rest[1] + 4 + w * 24, y - abs(w) * 10, s.rest[3] - 4 + w * 24, y - abs(w) * 10})
    q.lean, q.head_x = -w * 0.1, -w * 6
    q.head_tilt, q.squash = w * 0.06, 0.04 * (1 - abs(w))
    q.face_x, q.face_y, q.smile, q.brow = 0, 0, 0.9, 0.5
  end},
  {id = "headbang", name = "Headbang", price = 80, length = 3.6, check = {0.1, 0.2}, move = function(q, s, t)
    local w = sin(beat(t, 150) * pi * 2)
    hands(q, {s.rest[1], s.rest[2], s.up[3], s.up[4] - 6 + w * 5})
    q.head_y, q.head_tilt = 5 + w * 15, 0.04 + w * 0.12
    q.face_x, q.face_y = 0.1, w
    q.squash, q.ear_perk = 0.04 + w * 0.05, -w
    q.eye_happy, q.smile, q.mouth_open = 1, 1, 0.3
  end},
  {id = "robot", name = "The robot", price = 80, length = 4.2, check = {0.1, 0.35, 0.6}, move = function(q, s, t)
    -- One stiff position per beat
    local k = floor(beat(t, 105)) % 4
    local l = {s.wide[1] + 12, s.wide[2] + 2}
    local r = {s.rest[3] + 8, s.rest[4] + 2}
    if k == 1 then l, r = {s.cheeks[1] - 16, s.cheeks[2] - 4}, {s.wide[3] - 12, s.wide[4] + 2}
    elseif k == 2 then l, r = {s.rest[1] - 8, s.rest[2] + 2}, {s.wide[3] - 12, s.wide[4] + 2}
    elseif k == 3 then l, r = {s.wide[1] + 12, s.wide[2] + 2}, {s.cheeks[3] + 16, s.cheeks[4] - 4} end
    hands(q, {l[1], l[2], r[1], r[2]})
    local side = k < 2 and -1 or 1
    q.face_x, q.face_y, q.head_tilt = side * 0.9, 0, k % 2 == 0 and side * 0.14 or 0
    q.lean = k % 2 == 0 and -side * 0.06 or side * 0.03
    q.eye_open, q.smile, q.blush, q.brow = 1, 0.1, 0, 0
  end},
  {id = "guitar", name = "Air guitar", price = 80, length = 4.4, quick = true, check = {0.2, 0.68, 0.9}, move = function(q, s, t, n)
    -- One paw up the neck, the other strumming; then a windmill, and it lets the last chord ring
    local b = beat(t, 150)
    local e = smooth(t / 0.25) * (1 - smooth((n - 0.94) / 0.06))
    local neck = {s.wide[1] + 2 + sin(floor(b / 2) * 2.3) * 7, s.wide[2] + 10}
    local bob = sin(b * 2 * pi)
    if n < 0.55 then
      hands(q, {neck[1], neck[2], 13 - bob * 3, s.gift[4] - 6 + bob * 11}, e)
      q.head_y, q.head_tilt = 3 + bob * 6, -0.1 + bob * 0.04
      q.lean, q.squash = -0.06, 0.03 + bob * 0.025
      q.face_x, q.face_y, q.eye_happy = -0.3, 0.3 + bob * 0.3, 1
    else
      local k = clamp((n - 0.55) / 0.28, 0, 1)
      local a = pi * 0.75 + k * 4 * pi   -- twice around, ending down across the strings
      local x, y = s.rest[3] + 8, s.rest[4] - 34
      local r = 36
      local ring = smooth((n - 0.83) / 0.03)
      hands(q, {neck[1], neck[2] - 8 * ring, x - sin(a) * r, y - cos(a) * r}, e)
      hands(q, {neck[1], neck[2] - 8, s.up[3], s.up[4] - 6}, smooth((n - 0.85) / 0.05) * e)
      q.lean, q.squash = -0.06 - 0.05 * ring, -0.05 * (1 - ring) + 0.03 * ring
      q.head_tilt, q.head_y = -0.08 - 0.05 * ring, -3
      q.face_x, q.face_y = -0.1, -0.35
      q.eye_happy, q.mouth_open = 1, 0.35 + 0.2 * ring
    end
    q.smile, q.ear_perk = 1, 0.5
  end},
  {id = "drums", name = "Air drums", price = 80, length = 4.2, quick = true, check = {0.2, 0.62, 0.84}, move = function(q, s, t, n)
    -- A beat, a fill from one side to the other, both paws up, and a crash
    local e = smooth(t / 0.2) * (1 - smooth((n - 0.93) / 0.07))
    local lx, rx, y = s.gift[1] - 6, s.gift[3] + 6, s.gift[2] + 4
    local l, r, side
    if n < 0.45 then
      local b = beat(t, 260)
      l, r, side = strike(b / 2), strike(b / 2 + 0.5), 0
    elseif n < 0.72 then
      local b = beat(t, 460)
      l, r, side = strike(b / 2), strike(b / 2 + 0.5), clamp((n - 0.45) / 0.25, 0, 1) * 2 - 1
      lx, rx = -14 + side * 32, 14 + side * 32
    else
      l = smooth((n - 0.8) / 0.02); r, side = l, 0
      lx, rx = s.wide[1] + 8, s.wide[3] - 8
    end
    local crash = n >= 0.72
    local lift = crash and y - s.up[2] + 14 or 30
    local down = crash and 26 or 0   -- cymbals are higher than drums
    hands(q, {lx, y - down - (lift - down) * (1 - l), rx, y - down - (lift - down) * (1 - r)}, e)
    local hit = max(l, r)
    q.head_y, q.squash = (crash and -4 + 9 * l or 1 + hit * 4) * e, (crash and -0.05 + 0.13 * l or hit * 0.035) * e
    q.head_tilt, q.lean = side * 0.08 + (l - r) * 0.04, side * 0.06
    q.face_x, q.face_y = side * 0.7, crash and -0.5 + l or 0.45
    q.eye_happy, q.focus = crash and 1 or 0, crash and 0 or 0.8 * e
    q.smile, q.mouth_open, q.ear_perk = 1, crash and 0.4 or 0.12, crash and 1 or 0.3
  end},
  {id = "conductor", name = "Conductor", price = 80, length = 5, check = {0.12, 0.45, 0.8, 0.9}, move = function(q, s, t, n)
    -- Two bars of four: down, in, out, up. Then it holds the last note, and cuts it off
    local e = smooth(t / 0.3) * (1 - smooth((n - 0.94) / 0.06))
    local PATH = {{0, 0}, {-16, -14}, {18, -16}, {4, -48}}
    local x, y = s.rest[3] + 16, s.rest[4] - 12
    local px, py
    if n < 0.7 then
      local b = t / (0.7 * 5) * 8
      local from, to = PATH[(floor(b) - 1) % 4 + 1], PATH[floor(b) % 4 + 1]
      local k = smooth(b % 1)
      px, py = from[1] + (to[1] - from[1]) * k, from[2] + (to[2] - from[2]) * k + sin(k * pi) * 9
      local big = b < 4 and 0.8 or 1.15   -- the second time with feeling
      px, py = px * big, py * big
      q.lean, q.head_tilt = sin(b * pi / 2) * 0.05, sin(b * pi / 2) * 0.09
      q.head_y, q.squash = 2 + sin(k * pi) * 3, 0.02 + py * 0.0012
    else
      local hold, cut = smooth((n - 0.7) / 0.06), smooth((n - 0.855) / 0.025)
      local tremble = sin(t * 38) * 1.6 * hold * (1 - cut)
      px, py = 4 + 12 * hold - 26 * cut + tremble, -48 * 1.15 - 6 * hold + 42 * cut
      q.head_y, q.squash = -5 * hold + 10 * cut, -0.07 * hold + 0.12 * cut
      q.face_y, q.ear_perk = -0.5 * hold + 0.8 * cut, 0.6 * hold - 0.4 * cut
    end
    hands(q, {-x - px, y + py, x + px, y + py}, e)   -- the other paw mirrors it
    q.face_x, q.eye_happy, q.eye_open, q.smile = 0, 0, 1 - e, 0.6
    q.brow = 0.8 * e
    if n > 0.94 then q.eye_happy, q.smile = 1, 1 end
  end},
  {id = "dj", name = "DJ", price = 80, length = 4.6, quick = true, check = {0.3, 0.6, 0.8}, move = function(q, s, t, n)
    -- Headphones on, one paw on them and the other scratching a record. Then a paw up for the drop
    local e = envelope(n, 0.02, 0.1, 0.9, 1)
    local b = beat(t, 128)
    local bob = 0.5 - 0.5 * cos(b * 2 * pi)
    local scratch = floor(b / 2) % 2 == 0 and sin(b * 2 * pi) * 8 or sin(b * 4 * pi) * 6
    local drop = envelope(n, 0.68, 0.74, 0.88, 0.95)
    q.cans = n > 0.03 and n < 0.94 and 1 or 0
    q.head_y, q.head_tilt, q.head_x = 2 + bob * 5, -0.12 * (1 - drop) * e, -3 * (1 - drop)
    hands(q, {s.cans[1] + q.head_x, s.cans[2] + 4 + q.head_y, s.gift[3] + 6 + scratch, s.gift[4] + 4 + abs(scratch) * 0.25}, e)
    hands(q, {s.cans[1], s.cans[2] + 4 + q.head_y, s.up[3], s.up[4] - 14 + bob * 16}, drop)
    q.lean, q.squash = 0.04 * (1 - drop), 0.02 + bob * 0.04
    q.face_x, q.face_y = 0.5 * (1 - drop), 0.6 - 0.9 * drop
    q.eye_happy, q.smile, q.mouth_open, q.ear_perk = drop > 0.5 and 1 or 0, 0.7 + 0.3 * drop, 0.35 * drop, 0.4
    q.eye_open = 0.8
  end},
  {id = "armwave", name = "The wave", price = 80, length = 3.6, quick = true, check = {0.14, 0.27, 0.39}, move = function(q, s, t, n)
    -- A ripple goes in one paw, through the body and out the other, then back
    local e = envelope(n, 0, 0.08, 0.9, 1)
    local k = clamp((n - 0.08) / 0.82, 0, 1) * 2
    local back = k > 1
    local at = (back and 2 - k or k) * 2.4 - 1.2   -- where it is: -1 one paw, 1 the other
    local function lift(x) local d = (at - x) / 0.42; return exp(-d * d) end
    local l, mid, r = lift(-1), lift(0), lift(1)
    local y = s.wide[2] + 14
    hands(q, {s.wide[1] - 2 + 5 * l, y - 40 * l + 13 * lift(-0.45), s.wide[3] + 2 - 5 * r, y - 40 * r + 13 * lift(0.45)}, e)
    q.squash, q.head_y = 0.03 - 0.1 * mid, 2 - 6 * mid
    q.lean, q.head_x, q.head_tilt = at * 0.05 * e, at * 4 * e, (l - r) * 0.1
    q.face_x, q.face_y = clamp(at, -1, 1) * 0.8 * e, 0.15 - 0.3 * mid
    q.smile, q.brow, q.ear_l, q.ear_r = 0.9, 0.5 * e, 0.12 * lift(-0.3), -0.12 * lift(0.3)
  end},
  {id = "pirouette", name = "Triple spin", price = 120, length = 2, check = {0.25, 0.8}, move = function(q, s, t, n)
    local turn = smooth(clamp((n - 0.05) / 0.65, 0, 1))
    q.yaw = turn * 6 * pi
    q.spin = cos(q.yaw)
    if n < 0.72 then
      q.y = -10 * envelope(n, 0.05, 0.2, 0.55, 0.7)
      hands(q, {s.up[1] + 26, s.up[2] - 8, s.up[3] - 26, s.up[4] - 8})
      q.squash = -0.06
    else hands(q, s.wide); q.squash = 0.05; q.mouth_open = 0.25 end   -- ta-da
    q.eye_happy, q.smile, q.ear_perk = 1, 1, 0.5
  end},
  {id = "jetjump", name = "Robot Jump", price = 120, length = 2.8, check = {0.3, 0.11, 0.5, 0.92}, move = function(q, s, t, n)
    -- Crouch, blast up on foot thrusters, hover with arms out for balance, float down, land
    local up = smooth((n - 0.1) / 0.22)
    local down = smooth((n - 0.6) / 0.25)
    local air = up * (1 - down)
    q.y = -56 * air + sin(t * 9) * 2.5 * envelope(n, 0.3, 0.36, 0.56, 0.62)
    q.jets = n > 0.08 and n < 0.86 and (n < 0.32 and 1 or 0.55 + 0.45 * (1 - envelope(n, 0.34, 0.4, 0.6, 0.66))) * smooth((n - 0.08) / 0.04) * (1 - smooth((n - 0.8) / 0.06)) or 0
    q.feet_drop = air
    local crouch, land = envelope(n, 0, 0.06, 0.08, 0.13), envelope(n, 0.84, 0.88, 0.9, 1)
    q.squash = 0.15 * (crouch + land) - 0.07 * envelope(n, 0.1, 0.16, 0.22, 0.3)
    local flap = sin(t * 16) * 6 * envelope(n, 0.3, 0.36, 0.58, 0.66)
    hands(q, {s.wide[1] - 6, s.wide[2] + flap, s.wide[3] + 6, s.wide[4] - flap}, air)
    q.lean, q.head_tilt = sin(t * 5) * 0.04 * air, -sin(t * 5) * 0.05 * air
    q.face_y, q.face_x = -0.4 * up + 0.5 * down * (1 - land), 0
    q.eye_open, q.eye_happy = 1 + 0.15 * up * (1 - down), land
    q.smile, q.mouth_open, q.brow, q.ear_perk = 1, 0.35 * air, 0.7 * air, 0.7 * air - 0.3 * crouch
  end},
  {id = "backflip", name = "Backflip", price = 120, length = 1.9, flips = true, check = {0.36, 0.15, 0.45, 0.85}, move = function(q, s, t, n)
    -- Turns to the side, crouches, goes over backwards, and sticks the landing
    local k = clamp((n - 0.2) / 0.46, 0, 1)
    local a, H = -(smooth(k) % 1) * 2 * pi, 80   -- turning around its middle, H up
    q.over, q.x = a, -(H + 2) * sin(a)
    q.y = -H * (1 - cos(a)) - 4 * k * (1 - k) * 50
    local crouch, land = envelope(n, 0, 0.1, 0.15, 0.22), envelope(n, 0.64, 0.69, 0.7, 0.8)
    local air, pose = k > 0 and k < 1, envelope(n, 0.72, 0.78, 0.92, 1)
    q.squash = 0.17 * crouch + 0.17 * land + (air and 0.13 or 0)
    hands(q, {s.rest[1] - 8, s.rest[2] + 6, s.rest[3] + 8, s.rest[4] + 6}, crouch)
    if air then hands(q, s.gift) end   -- tucked in
    hands(q, {s.up[1], s.up[2] - 6, s.up[3], s.up[4] - 6}, pose)
    local turned = 1 - smooth((n - 0.64) / 0.08)
    q.face_x, q.face_y = 0.95 * turned * smooth(n / 0.1), 0
    q.feet_drop = air and 0.6 or 0
    q.focus, q.eye_happy, q.eye_open = crouch, pose, 1
    q.smile, q.mouth_open, q.ear_perk = 1, air and 0.25 or 0.3 * pose, air and 0.6 or 0.8 * pose - 0.5 * crouch
  end},
  {id = "micdrop", name = "Mic drop", price = 120, length = 4.2, check = {0.8, 0.2, 0.4, 0.5}, move = function(q, s, t, n)
    -- A few words, an arm out to the side, and it lets go. Walks away in spirit
    local DROP, GROUND = 1.8, -7
    local talk, out = envelope(t, 0.1, 0.4, 1.15, 1.4), envelope(t, 1.15, 1.5, 2.4, 2.8)
    local hx, hy = s.wide[3] + 2, s.wide[4] + 2
    hands(q, {s.rest[1], s.rest[2], 20, s.cheeks[4] + 6}, talk)
    hands(q, {s.rest[1], s.rest[2], hx, hy}, out)
    q.front_r = talk > 0.3 and 1 or 0
    q.mic = t > 0.12 and t < 3.9 and 1 or 0
    q.mic_turn = -0.55 + 3.3 * smooth((t - 1.2) / 0.35)   -- hanging head down by the time it's out
    if t >= DROP then
      local f, h = t - DROP, GROUND - hy
      local y = GROUND
      if f < 0.34 then y = hy + h * (f / 0.34) ^ 2
      elseif f < 0.64 then local k = (f - 0.34) / 0.3; y = GROUND - 4 * k * (1 - k) * 15
      elseif f < 0.8 then local k = (f - 0.64) / 0.16; y = GROUND - 4 * k * (1 - k) * 4 end
      q.mic_free, q.mic_x, q.mic_y = 1, hx + 5 * smooth(f / 0.8), y
      q.mic_turn = 2.75 - (2.75 - pi / 2) * smooth((f - 0.3) / 0.35)   -- ends up on its side
      q.squash = 0.05 * envelope(f, 0.32, 0.36, 0.38, 0.5)
      q.palm = out * smooth(f / 0.06)
    end
    local cool = envelope(t, 1.3, 1.6, 3.7, 4.1)
    local word = talk * abs(sin(t * 9))
    q.mouth_open, q.smile = 0.35 * word, 0.5 + 0.4 * cool
    q.head_tilt, q.head_y = 0.06 * talk - 0.1 * cool, 2 * word - 2 * cool
    q.face_x, q.face_y = 0.15 * talk - 0.85 * cool, -0.25 * cool   -- doesn't even look
    q.eye_open, q.eye_happy, q.brow = 1 - 0.45 * cool, 0, 0.8 * cool
    q.lean = -0.03 * envelope(t, 2.4, 2.8, 3.7, 4.1)
  end},
  {id = "bubble", name = "Bubble gum", price = 120, length = 4.6, check = {0.55, 0.3, 0.645, 0.75}, move = function(q, s, t, n)
    -- Chews, blows a bubble in three breaths, and it pops all over its face
    local POP = 2.85
    local chew = envelope(t, 0, 0.1, 0.6, 0.75)
    q.face_x, q.face_y, q.smile = 0, 0, 0.6
    if t < POP then
      local size = 0
      for i = 0, 2 do size = size + smooth((t - 0.75 - i * 0.65) / 0.42) / 3 end
      local puff = t > 0.75 and sin(clamp((t - 0.75) / 0.65 % 1 / 0.65, 0, 1) * pi) or 0
      q.gum = size * (1 + sin(t * 15) * 0.025) + 0.12 * smooth((t - 2.5) / 0.35)
      q.mouth_open = 0.16 * chew * abs(sin(t * 12)) + (size > 0 and 0.1 or 0)
      q.squash, q.head_y = -0.04 * size + 0.03 * puff, -3 * size
      q.eye_open, q.brow = 1 + 0.18 * size, 0.9 * size   -- look at the size of it
      q.face_y, q.ear_perk = 0.25 * size, 0.7 * size
      hands(q, {s.gift[1] * 0.8, s.gift[2], s.gift[3] * 0.8, s.gift[4]}, size)
    else
      local f = t - POP
      q.gum_pop = clamp(f / 0.4, 0, 1)
      q.gum_mess = f < 1.1 and 1 or 0
      local shock, glad = 1 - smooth((f - 0.45) / 0.15), envelope(f, 0.95, 1.15, 1.55, 1.75)
      local hop = clamp(f / 0.3, 0, 1)
      q.y = -4 * hop * (1 - hop) * 10
      q.puff, q.brow, q.ear_perk = shock, shock, shock - 0.2 * (1 - shock) + 0.6 * glad
      q.eye_open, q.eye_happy = 1 + 0.25 * shock, glad
      hands(q, s.up, 0.6 * shock)
      local lick = envelope(f, 0.5, 0.6, 0.95, 1.1)
      q.head_tilt, q.mouth_open = sin(f * 13) * 0.07 * lick, 0.25 * lick * abs(sin(f * 13))
      q.smile, q.blush = 0.4 + 0.6 * glad, 0.35 + 0.3 * glad
    end
  end},
}
local EMOTE = {}
for _, e in ipairs(M.EMOTES) do
  EMOTE[e.id] = e
  CLIPS[e.id] = e.length
end

-- Where things are in Props.lua, for the paws to line up with. Set by whoever loads both.
M.EASEL, M.ITEM, M.GLASS, M.FLAG, M.KNOB = nil, nil, nil, nil, nil

-- What it does along with you. n: seconds since it started. Each is lively for a few
-- seconds and then mostly just holds its prop, so it's a joke and not a distraction.
local ACTS = {}

-- Once the first act is over: true for a moment every now and then
local function encore(self, n, dt, length)
  if n > 16 and self.t > self.next_note then
    self.next_note = self.t + rnd(18, 35)
    self.jot = length
  end
  self.jot = max(0, self.jot - dt)
  return self.jot > 0
end

-- Writes a few lines, thinks, writes some more
function ACTS.notes(self, q, n, dt)
  local w = self.spots.write
  if (n > 0.6 and n < 3.4) or (n > 5.2 and n < 8) or encore(self, n, dt, 1.6) then
    self.ink = self.ink + dt * 0.75
    if self.ink >= 4 then self.ink = 0 end   -- fresh page
    local line = math.floor(self.ink)
    local along = self.ink - line
    hands(q, {w[1], w[2], w[3] + along * 28 + sin(self.t * 31) * 1.5, w[4] + line * 8.5 + sin(self.t * 37) * 1.8})
    q.head_tilt = 0.06 + sin(self.t * 3) * 0.02
    q.face_x, q.face_y, q.brow = -0.15 + along * 0.3, 0.85, 0
    q.smile = 0.35
  elseif n >= 3.4 and n <= 5.2 then
    hands(q, self.spots.think)
    q.face_x, q.face_y, q.brow = 0.5, -0.7, 0.8
    q.head_tilt = -0.11
    q.ear_perk = 0.4
  else
    hands(q, {w[1], w[2], w[3] + 26, w[4] + 22})
  end
end

-- Holds a magnifying glass to one eye and looks around with it
function ACTS.search(self, q, n, dt)
  if (n > 0.5 and n < 4.2) or (n > 5.6 and n < 8.6) or encore(self, n, dt, 2.6) then
    local look = clamp(sin(self.t * 1.9) * 1.8, -1, 1)   -- one side, then the other
    q.peer = 1
    q.face_x, q.face_y = look * 0.6, 0.15
    q.head_x = q.head_x + look * 6
    q.head_tilt = look * 0.05
    q.lean = q.lean + look * 0.035
    q.eye_open, q.brow = min(q.eye_open, 1), 0.7
    q.ear_perk = 0.5
    local s = self.spots.peer
    -- The glass stays on the eye as the head moves
    hands(q, {s[1], s[2], s[3] + q.head_x + look * 3.5, s[4] + q.head_y + look * 1.5})
  else
    hands(q, self.spots.lowered)
  end
end

-- Watches a render: leans in with its paws together, and bounces now and then
function ACTS.await(self, q, n, dt)
  local s = self.spots.gift
  local bounce = max(0, sin(n * 0.9) - 0.75) * 4 * abs(sin(self.t * 9))
  hands(q, {-12, s[2] - 12 - bounce * 3, 12, s[4] - 12 - bounce * 3})
  q.squash = q.squash - bounce * 0.05
  q.ear_perk, q.brow, q.smile = 0.5, 0.55, 0.7
  q.eye_open = max(q.eye_open, 1.06)
  q.head_y = q.head_y + 2
end

-- Lots of quick edits: takes out a keyboard and mashes away at it, squinting. Each edit
-- sets it off hard for a moment; in between, its paws rest on the keys.
function ACTS.focus(self, q, n, dt, i)
  local s = self.spots.gift
  if i.edited then self.tap = 0.9 end
  self.tap = max(0, (self.tap or 0) - dt)
  q.focus, q.brow = 1, 0
  q.smile, q.ear_perk = 0.1, 0.15
  q.eye_open = min(q.eye_open, 0.64)   -- squinting at it
  q.face_x, q.face_y = q.face_x * 0.3, 0.8
  q.head_y = q.head_y + 3
  local y = s[2] + 7   -- paws on the keys
  if n < 0.45 then hands(q, {s[1] + 8, y, s[3] - 8, y}); return end
  local hard = self.tap > 0 and 1 or 0
  local speed = 14 + 10 * hard
  local l = max(0, sin(self.t * speed)) * 11 * hard   -- up off the keys
  local r = max(0, sin(self.t * speed + 2.4)) * 11 * hard
  local roam = sin(self.t * 2.1) * 7 * hard
  hands(q, {s[1] + 10 + roam, y - l, s[3] - 10 + roam * 0.7, y - r})
  q.head_tilt = q.head_tilt + sin(self.t * speed * 0.5) * 0.025 * hard
  q.squash = q.squash + (l + r) * 0.0018
end

-- Playing a MIDI keyboard: plays along on a little synth. Each note brings a paw down on about
-- the right spot, low notes on its left and high ones on its right, and its head bops along.
-- i.keys: the pitches played this frame.
local KEY_LOW, KEY_HIGH, KEY_SPAN, KEY_GAP, PRESS = 36, 96, 38, 14, 0.18
M.KEY_SPAN = KEY_SPAN
function ACTS.keys(self, q, n, dt, i)
  local s = self.spots.gift
  local y = s[2] + 7   -- paws on the keys
  self.key_l, self.key_r = self.key_l or -16, self.key_r or 16
  self.press_l, self.press_r = max(0, (self.press_l or 0) - dt), max(0, (self.press_r or 0) - dt)
  self.bop = max(0, (self.bop or 0) - dt * 3)
  for _, pitch in ipairs(i.keys or {}) do
    local x = (1 - clamp((pitch - KEY_LOW) / (KEY_HIGH - KEY_LOW), 0, 1) * 2) * KEY_SPAN   -- low notes on its left, our right
    if abs(x - self.key_l) <= abs(x - self.key_r) then
      self.key_l, self.press_l = clamp(x, -KEY_SPAN, self.key_r - KEY_GAP), PRESS
    else
      self.key_r, self.press_r = clamp(x, self.key_l + KEY_GAP, KEY_SPAN), PRESS
    end
    self.bop = 1
  end
  q.smile, q.ear_perk, q.brow = 0.85, 0.35, 0.3
  q.face_x, q.face_y = q.face_x * 0.3 + (self.key_l + self.key_r) / KEY_SPAN * 0.25, 0.75
  q.head_y = q.head_y + 2 + self.bop * 3
  q.head_tilt = q.head_tilt + sin(self.t * 4.2) * 0.05
  q.lean = q.lean + sin(self.t * 2.1) * 0.02
  if n < 0.45 then hands(q, {self.key_l, y, self.key_r, y}); return end
  local l, r = self.press_l / PRESS, self.press_r / PRESS   -- up off the key, then down on it
  hands(q, {self.key_l, y - sin(l * math.pi) * 9, self.key_r, y - sin(r * math.pi) * 9})
  q.press_l, q.press_r = l, r
  q.squash = q.squash + (l + r) * 0.006
end

-- Holds out a present until it's opened, with a little shake now and then
function ACTS.gift(self, q, n, dt)
  local s = self.spots.gift
  local shake = max(0, sin(n * 1.3) - 0.8) * 5
  local jolt = sin(self.t * 34) * 2.2 * shake
  hands(q, {s[1] + jolt, s[2], s[3] + jolt, s[4]})
  q.smile, q.ear_perk, q.brow = 1, 0.6, 0.5
  q.eye_open = max(q.eye_open, 1.05)
  q.squash = q.squash + 0.02 * sin(self.t * 5)
end

-- Hugs a big box: gives it a shake, peeks in, then holds on to it
function ACTS.box(self, q, n, dt)
  local shaking = n > 0.5 and n < 1.7 or encore(self, n, dt, 1)
  local jolt = shaking and sin(self.t * 24) * 3 or 0
  hands(q, {-47, -38 + jolt, 47, -38 - jolt})
  q.smile, q.ear_perk = 0.75, 0.3
  q.lean = q.lean + jolt * 0.006
  if shaking then q.brow, q.face_y, q.head_tilt = 0.7, 0.5, 0.1
  elseif n > 2.1 and n < 4.4 then   -- what's in there?
    local look = sin((n - 2.1) * 2.7)
    q.face_x, q.face_y, q.brow = look * 0.5, 1, 0.8
    q.head_y, q.head_tilt = q.head_y + 3, look * 0.07
    q.eye_open = max(q.eye_open, 1.04)
  end
end

-- Paints a rainbow on an easel, then leans back to admire it
function ACTS.paint(self, q, n, dt)
  local w = self.spots.write
  q.smile = 0.6
  if encore(self, n, dt, 6.4) and self.ink >= 4 and self.jot > 6 then self.ink = 0 end   -- fresh canvas
  if n > 0.6 and self.ink < 4 then
    self.ink, self.done_t = min(4, self.ink + dt * 0.8), self.t
    local e, band = M.EASEL, min(3, floor(self.ink))
    local a, r = pi * (1 + min(1, self.ink - band)), e.r - band * e.band
    hands(q, {w[1], w[2] - 8, e.x + cos(a) * r - e.reach_x, e.y + sin(a) * r * 1.5 - e.reach_y})
    q.face_x, q.face_y = 0.75 + cos(a) * 0.15, 0.2
    q.head_tilt, q.brow = 0.06, 0.2
    q.lean = q.lean + 0.02
  else
    hands(q, {w[1], w[2] - 8, M.EASEL.x - 34, w[2]})
    if self.ink >= 4 and self.t - (self.done_t or -1e9) < 2.6 then   -- not bad!
      q.face_x, q.face_y, q.head_tilt = 0.7, 0, -0.13
      q.eye_happy, q.smile, q.ear_perk = 1, 1, 0.5
    end
  end
end

-- Snips an item into pieces, and starts on a new one now and then
function ACTS.split(self, q, n, dt)
  local w, I = self.spots.write, M.ITEM
  local x, y = w[1] - 2, w[2] - 12
  if encore(self, n, dt, 4) and self.ink >= 4 and self.jot > 3.6 then self.ink = 0 end
  if n > 0.7 and self.ink < 4 then
    self.ink = min(4, self.ink + dt * 1.15)
    local cut = min(3, floor(self.ink))
    local f = self.ink - cut
    local along = cut + (self.ink < 4 and smooth((f - 0.6) / 0.4) or 0)   -- on to the next cut
    hands(q, {x, y, x + I.x + I.length - min(3, along) * I.piece - I.piece, y + I.y + 32})
    q.face_x, q.face_y = 0.2 - cut * 0.12, 0.85
    q.focus, q.smile = 1, 0.5
    q.eye_open = min(q.eye_open, 0.98)
    if f > 0.4 and f < 0.6 then q.head_y = q.head_y + 2 end
  else
    hands(q, {x, y, self.spots.lowered[3], self.spots.lowered[4] + 8})
    q.smile = 0.7
  end
end

function M.new(character)
  local self = setmetatable({pose = {}, vel = {}, t = 0}, M)
  self:set_character(character)
  for k, v in pairs(self.rest) do self.pose[k], self.vel[k] = v, 0 end
  self.clip, self.clip_t = nil, 0
  self.flipping = false
  self.next_blink, self.blink_t = 2, nil
  self.next_look, self.look_x, self.look_y = 3, 0, 0
  self.next_twitch, self.next_yawn = 5, 20
  self.next_swipe, self.lure, self.moved_t = SWIPE.first, 0, -1e9
  self.pet, self.pet_t, self.pet_n, self.wag = 0, 0, 0, 0
  self.sway, self.slow_db, self.quiet_t, self.play_t = 0, -60, 0, 0
  self.perk, self.startle_cool, self.was_dragging = 0, 0, false
  self.level = 0
  self.turn, self.turn_v = 0, 0
  self.flags, self.flag_t, self.sand = {}, 0, 1
  self.prop, self.busy_t, self.ink, self.jot, self.next_note = nil, 0, 0, 0, 0
  return self
end

-- Can be called at any time: the hands glide to the new character's spots.
function M:set_character(character)
  self.spots, self.rest, self.nose = character.hands, {}, character.nose
  self.face = character.face
  for k, v in pairs(M.REST) do self.rest[k] = v end
  hands(self.rest, self.spots.rest)
end

function M:play(clip)
  if CLIPS[clip] then self.clip, self.clip_t, self.swipe_side = clip, 0, nil end
end

function M.length(clip) return CLIPS[clip] or 0 end

-- Turns the hourglass over, as soon as its paws are free
function M:flip() self.flipping = true end

-- Puts up a flag for a new "marker" or "region". The first is planted by hand, and more pop up
-- next to it. With no room left they just bounce.
function M:plant(kind)
  self.flag_t = 0
  if #self.flags == 0 then self:play("plant") end
  if #self.flags < M.MOST_FLAGS then self.flags[#self.flags + 1] = kind
  else for k = 1, #self.flags do self.vel["flag" .. k] = self.vel["flag" .. k] + 5 end end
end

-- Where it's petted decides what it does: "belly" tickles, "ear_l" and "ear_r" get a scratch,
-- "nose" is a boop, "foot_l" and "foot_r" tickle, "tail" gets a wag, and anything else is a pat
-- on the head. Again in the same place before it's over keeps it going: a belly and feet get
-- more ticklish each time, and a tail wags faster.
local PETS = {head = 1.6, belly = 1.7, ear_l = 1.9, ear_r = 1.9, nose = 1.8, foot_l = 1.7, foot_r = 1.7, tail = 2.2}
function M:petted(where)
  if not PETS[where] then where = "head" end
  if self.pet > 0 and where == self.pet_where and where ~= "nose" then self.pet_n = self.pet_n + 1
  else self.pet_t, self.pet_n = 0, 1 end
  self.pet, self.pet_where = PETS[where], where
  if self.clip == "swipe" then self.clip = nil end   -- caught
end

-- dt: seconds. i: {
--   mouse_x, mouse_y   cursor relative to the face, in buddy units, or nil to ignore it
--   five               holding up a paw for a high five
--   playful            may swipe at the cursor
--   dragging, drag_vx  picked up, and how fast it's being moved (units/s)
--   playing, recording, db   transport, and the master level in dB
--   sleepy             0 wide awake .. 1 can't keep its eyes open
--   edited             on the frame the project was edited
--   asleep             nobody's there
--   cap, tuck          wears a nightcap; tucked in for the night
--   holding, turning   wears something in its paw; something that spins
--   glass              the hourglass is out: {sand = 0..1 run through, calm = it's a break, paused,
--                      ready = waiting for the next round}, or nil
--   activity           what the buddy is doing along with you, like "notes" (see ACTS), or nil
--   keys               pitches played on a MIDI keyboard this frame, for "keys"
--   pan                a track being panned: where to, -1 left .. 1 right, or nil
--   fader              a track's fader being moved: by how many dB, or nil
--   width              a track's width being set: to what, -1 .. 1, or nil
--   zoom               the arrange view being zoomed: by how many doublings, in > 0, or nil
--   beat               the project's position in beats while playing, to groove to, or nil
--   knob               an FX parameter being turned: {value = 0..1, up = it went up last}, or nil
--   sway, perk, startle, cans   false turns off swaying to playback, perking up at quiet details,
--                      jumping at loud hits, and the recording headphones
-- }
function M:update(dt, i)
  self.t = self.t + dt
  local t, q = self.t, {}
  for k, v in pairs(self.rest) do q[k] = v end
  local sleepy = i.sleepy or 0
  local busy = i.dragging or self.clip
  local asleep = (i.asleep or i.tuck) and not i.dragging and self.pet <= 0

  q.sleepy = sleepy

  -- Breathing, always on
  q.breath = 1 + sin(t * (2.1 - sleepy * 0.7)) * (1 + sleepy * 0.5)
  q.head_y = sin(t * 2.1 - 0.6) * 0.8
  q.head_tilt = sin(t * 0.43) * 0.025

  -- Looking around: follows the cursor when it's close, otherwise wanders
  if t > self.next_look then
    self.next_look = t + rnd(2, 6)
    if math.random() < 0.4 then self.look_x, self.look_y = 0, 0
    else self.look_x, self.look_y = rnd(-0.8, 0.8), rnd(-0.4, 0.5) end
  end
  local lx, ly = self.look_x, self.look_y
  if i.mouse_x then
    local d = (i.recording or asleep) and 1e9 or math.sqrt(i.mouse_x ^ 2 + i.mouse_y ^ 2)
    if d < 420 then
      lx, ly = i.mouse_x / (d + 60), i.mouse_y / (d + 60)
    end
  end
  -- Performs to the viewer, and stays that way until the cursor moves: after a double-click it's still on the buddy
  if EMOTE[self.clip] or self.clip == "proud" then
    self.front = {t = t, x = i.mouse_x or 0, y = i.mouse_y or 0}
    self.next_look, self.look_x, self.look_y = t + 4, 0, 0
  end
  local front = self.front
  if front then
    if t - front.t < 1 or abs((i.mouse_x or 0) - front.x) + abs((i.mouse_y or 0) - front.y) < 12 then lx, ly = self.look_x, self.look_y
    else self.front = nil end
  end
  if i.recording then lx, ly = 0, 0 end   -- sits still

  -- The cursor dangled beside it: watches closely, then takes a swipe at it
  local mx, my = i.mouse_x, i.mouse_y
  if mx then
    if self.toy_x and dt > 0 and abs(mx - self.toy_x) + abs(my - self.toy_y) > SWIPE.speed * dt then self.moved_t = t end
    self.toy_x, self.toy_y = mx, my
  end
  if self.clip == "swipe" and (i.recording or asleep) then self.clip = nil end
  local lured = i.playful and mx and t > self.next_swipe and t - self.moved_t < 0.25
    and abs(mx) > SWIPE.near and abs(mx) < SWIPE.far and my > -SWIPE.above and my < SWIPE.below
    and not busy and not i.recording and not asleep and self.pet <= 0 and sleepy < 0.5 and not i.activity and not i.five
    and not (i.pan or i.fader or i.width or i.zoom or i.knob)
    and not (i.glass and mx < 0) and not (#self.flags > 0 and mx > 0)   -- something's in the way there
  self.lure = clamp(self.lure + (lured and dt or -dt * 2), 0, SWIPE.lured)
  if lured and self.lure >= SWIPE.lured then
    self:play("swipe")
    self.lure, self.next_swipe = 0, t + rnd(SWIPE.every[1], SWIPE.every[2])
  elseif self.lure > 0 then
    local k = self.lure / SWIPE.lured
    q.ear_perk, q.eye_open = 0.7 * k, 1 + 0.1 * k
  end
  q.face_x, q.face_y = lx, ly
  q.head_tilt = q.head_tilt + lx * 0.05

  -- Sleepy: heavy lids, drooping head and ears, an occasional yawn
  if sleepy > 0 then
    q.eye_open = 1 - sleepy * 0.55
    q.head_y = q.head_y + sleepy * 4
    q.ear_perk = -sleepy * 0.7
    q.smile = 0.5 - sleepy * 0.2
    if t > self.next_yawn and not busy and not i.recording and not asleep then
      self:play("yawn")
      self.next_yawn = t + rnd(50, 100) / sleepy
    end
  end

  -- Listening to playback
  self.startle_cool = max(0, self.startle_cool - dt)
  self.perk = max(0, self.perk - dt)
  local want = 0
  if i.playing and not i.recording then
    local db = i.db or -150
    want = clamp((db + 48) / 42, 0, 1)
    if db > -60 and db < -32 and self.quiet_t > 0.6 and i.perk ~= false then self.perk = 1.6 end
    self.play_t = self.play_t + dt
    if db > STARTLE.peak and db - self.slow_db > STARTLE.rise and self.play_t > STARTLE.after
      and self.startle_cool == 0 and not busy and i.startle ~= false then
      self:play("startle")
      self.startle_cool = STARTLE.cooldown
    end
    self.quiet_t = db < -60 and self.quiet_t + dt or 0
    q.smile = max(q.smile, 0.5 + want * 0.5)
    q.ear_perk = q.ear_perk + 0.25
  else
    self.play_t, self.quiet_t = 0, 1
  end
  -- What it's used to: catches up with loud sounds quickly, and takes a while to forget them
  local heard = max(want > 0 and i.db or -60, -60)
  self.slow_db = self.slow_db + (heard - self.slow_db) * (1 - exp(-dt * (heard > self.slow_db and 3 or 0.12)))
  self.level = self.level + (want - self.level) * (1 - exp(-dt * (want > self.level and 14 or 3.5)))
  q.level = self.level   -- for things that follow playback, like a Punk's outline, swaying or not
  self.roll = ((self.roll or 0) + dt * 7 * self.level) % (2 * pi)
  q.roll = self.roll
  local lv = i.sway ~= false and self.level or 0
  self.sway = self.sway + dt * (2.6 + lv * 2.2)
  if i.beat then   -- grooving: the sway goes with the beat, one way and back every two, with a nod on each
    self.sway = i.beat * pi
    lv = max(lv, 0.45)
    if not busy and not asleep then q.head_y = q.head_y + 4 * max(0, cos(i.beat * 2 * pi)) ^ 3 end
  end
  q.lean = q.lean + sin(self.sway) * 0.075 * lv
  q.head_tilt = q.head_tilt + sin(self.sway - 0.5) * 0.13 * lv
  q.head_x = q.head_x + sin(self.sway) * 4 * lv
  q.squash = q.squash + lv * 0.03 * (1 + sin(self.sway * 2))
  q.hand_lx, q.hand_rx = q.hand_lx - 5 * lv, q.hand_rx + 5 * lv
  q.hand_ly = q.hand_ly - (8 + 6 * sin(self.sway * 2)) * lv
  q.hand_ry = q.hand_ry - (8 - 6 * sin(self.sway * 2)) * lv
  if self.perk > 0 then
    q.ear_perk, q.brow, q.head_tilt = 1, 0.8, q.head_tilt + 0.14
    q.eye_open = max(q.eye_open, 1.08)
  end

  -- Ear twitch
  if t > self.next_twitch and not i.recording and not asleep then
    self.next_twitch = t + rnd(4, 11)
    local ear = math.random() < 0.5 and "ear_l" or "ear_r"
    self.vel[ear] = self.vel[ear] + rnd(5, 8) * (math.random() < 0.5 and -1 or 1)
  end

  -- Blinks, slower when sleepy
  if t > self.next_blink and not self.blink_t then self.blink_t = 0 end
  if self.blink_t then
    self.blink_t = self.blink_t + dt
    if self.blink_t < 0.11 + sleepy * 0.5 then q.eye_open = 0
    else
      self.blink_t = nil
      self.next_blink = t + (math.random() < 0.18 and 0.22 or rnd(1.8, 5.5))
    end
  end

  -- A held accessory, up where it can be seen. Other things it does move the paw from here.
  if i.holding then
    q.hand_rx = q.hand_rx + max(0, 54 - self.spots.rest[3]) * 0.75
    q.hand_ry = q.hand_ry - 7
  end

  -- Joining in with the tool in use. Puts the prop away for anything else, and before
  -- taking out a different one.
  local act = not i.recording and ACTS[i.activity] and i.activity or nil
  if act ~= self.prop and self.pose.prop < 0.05 then
    self.prop, self.busy_t, self.jot, self.ink = act, 0, 0, 0
    self.key_l, self.key_r = nil, nil
  end
  self.playing_keys = false
  if act and act == self.prop and not busy and self.pet <= 0 then
    q.prop = 1
    self.playing_keys = act == "keys" and self.busy_t > 0.45
    self.busy_t = self.busy_t + dt
    ACTS[act](self, q, self.busy_t, dt, i)
  end
  q.ink = self.ink

  -- Reacting to the mixer and plugins, over whatever it's doing with its paws
  -- A track being panned: leans that way, and looks, arms out for balance like on a tightrope.
  -- All the way over, it wobbles a little and flaps.
  if i.pan and not busy and not i.recording and not asleep then
    local k, s = i.pan, self.spots
    local flap = abs(k) > 0.95 and sin(t * 12) * 4 or 0
    hands(q, {s.wide[1], s.wide[2] - k * 16 + flap, s.wide[3], s.wide[4] + k * 16 - flap}, min(1, 0.45 + abs(k)))
    q.lean = q.lean + k * 0.14
    q.head_x, q.head_tilt = q.head_x + k * 8, q.head_tilt + k * 0.12
    q.face_x, q.face_y = k * 0.9, 0.1
    if abs(k) > 0.95 then
      q.lean = q.lean + sin(t * 9) * 0.015
      q.eye_open, q.smile, q.ear_perk = max(q.eye_open, 1.08), 0.8, q.ear_perk + 0.3
    end
  end
  -- Zooming the arrange view: way in, it leans in for a curious closer look; way out, it pulls back,
  -- eyes wide. (A squint was tried for in, and looked like it was up to something.)
  -- From about 1.4 times, all the way at 8.
  local z = i.zoom and not busy and not i.recording and not asleep and i.zoom
  local zk = z and clamp((abs(z) - 0.5) / 2.5, 0, 1) or 0
  if zk > 0 and z > 0 then
    q.head_y, q.squash, q.face_y = q.head_y + 5 * zk, q.squash + 0.03 * zk, 0.35 * zk
    q.head_tilt, q.head_x = q.head_tilt + 0.12 * zk, q.head_x + 3 * zk
    q.eye_open, q.brow, q.eye_happy = max(q.eye_open, 1 + 0.06 * zk), 0.6 * zk, 0
    q.mouth_open, q.smile, q.ear_perk = 0.12 * zk, 0.4, q.ear_perk + 0.5 * zk
  elseif zk > 0 then
    q.head_y, q.squash, q.face_y = q.head_y - 6 * zk, q.squash - 0.04 * zk, -0.2 * zk
    q.eye_open, q.brow, q.mouth_open = max(q.eye_open, 1 + 0.2 * zk), zk, 0.15 * zk
    q.ear_perk, q.eye_happy = q.ear_perk + 0.6 * zk, 0
  end

  -- An FX parameter being turned: a big knob pops up on its left, and it reaches up and turns it
  -- along with the parameter, right for up and left for down. The hourglass makes room.
  if i.knob then self.knob_v = i.knob.value end
  q.knob_v = self.knob_v or 0
  if i.knob and not busy and not i.recording and not asleep then
    local K, up = M.KNOB, i.knob.up and 1 or -1
    q.knob = 1
    if self.pose.knob > 0.6 then
      local a = -K.sweep + 2 * K.sweep * clamp(i.knob.value, 0, 1)
      a = a + 0.95   -- gripping it beside the pointer, so the pointer still shows
      hands(q, {K.x + sin(a) * 10, K.y - cos(a) * 10, q.hand_rx, q.hand_ry})
      q.knob_grip = 1
    end
    q.face_x, q.face_y = -0.85, 0.15
    q.lean, q.head_tilt = q.lean - 0.05, q.head_tilt + 0.06 * up
    q.smile, q.ear_perk, q.brow = 0.8, 0.4 + 0.2 * up, 0.35
    q.eye_open = max(q.eye_open, 1.04)
  end

  -- A track's width being set: shows how wide with its paws, like "this big". Pressed together
  -- for mono, crossed over for a flipped image.
  if i.width and not busy and not i.recording and not asleep then
    local s, w = self.spots, clamp(i.width, -1, 1)
    local half, y = 5 + 47 * w, s.gift[2] - 22
    hands(q, {-half, y + (w < 0 and 4 or 0), half, y})
    q.face_x, q.face_y = 0, 0.55
    q.ear_perk, q.brow, q.smile = q.ear_perk + 0.3, 0.4, 0.8
    q.eye_open = max(q.eye_open, 1 + 0.08 * abs(w))
    q.squash = q.squash - 0.02 * abs(w)
  end

  -- A fader pushed way up: whoa! Pulled down: a paw comes up to its chin, palm down, and
  -- presses lower the further it goes, like tamping the sound down. Shows from 3 dB.
  local f = i.fader and not busy and not i.recording and not asleep and i.fader
  local k = f and clamp((abs(f) - 3) / 9, 0, 1) or 0
  if k > 0 and f > 0 then
    q.ear_perk, q.brow, q.eye_open = q.ear_perk + k, k, max(q.eye_open, 1 + 0.22 * k)
    q.head_y, q.squash, q.puff = q.head_y - 5 * k, q.squash - 0.04 * k, 0.35 * k
    q.mouth_open, q.eye_happy = 0.25 * k, 0
    hands(q, {q.hand_lx - 10, q.hand_ly - 14, q.hand_rx + 10, q.hand_ry - 14}, k)   -- paws up a little
  elseif f and f < -3 then
    local s = self.spots
    local on = clamp((-f - 3) / 2, 0, 1)    -- up to the chin quickly
    local deep = clamp((-f - 3) / 18, 0, 1)   -- then down to the lap by 21 dB
    local y = s.cheeks[4] + 8 + (s.rest[4] - 6 - s.cheeks[4] - 8) * deep + sin(t * 9) * 1.5 * on
    hands(q, {q.hand_lx, q.hand_ly, 14, y}, on)
    q.front_r = on > 0.3 and 1 or 0
    q.face_x, q.face_y = q.face_x * (1 - on), 0.5 + 0.4 * deep
    q.head_y, q.head_tilt = q.head_y + 3 * deep, q.head_tilt + 0.06 * on
    q.eye_open, q.smile, q.brow = min(q.eye_open, 1 - 0.12 * on), 0.6, 0.2
    q.ear_perk = q.ear_perk - 0.3 * deep
  end
  -- The hourglass. Until it's been turned over, all of its sand is still at the bottom.
  local g = i.glass
  if g then
    if self.flipping and (i.recording or asleep) then self.flipping = false end
    if self.flipping and not busy and self.pet <= 0 and self.pose.glass > 0.9 and q.knob == 0 then self.flipping = false; self:play("flip") end
    local turned = not self.flipping and not (self.clip == "flip" and self.clip_t < FLIPPED * CLIPS.flip)
    self.sand, self.glass_t = turned and g.sand or 1, (self.glass_t or 0) + dt
    q.glass, q.calm, q.tip = q.knob > 0 and 0 or 1, g.calm and 1 or 0, g.paused and 1 or 0   -- out of the knob's way
    local k = self.glass_t % 15
    if g.ready and k < 0.7 and not i.recording and not asleep then q.tip = sin(k * 18) * 0.22 end   -- over here
  else self.flipping, q.calm = false, self.pose.calm end
  q.sand = self.sand

  -- Flags for markers stay up for a bit
  self.flag_t = self.flag_t + dt
  if #self.flags > 0 then
    local out = self.flag_t < FLAGS_FOR and not i.recording
    for k = 1, #self.flags do q["flag" .. k] = out and 1 or 0 end
    if not out and self.pose.flag1 < 0.03 then self.flags = {} end
  end

  -- Headphones for recording, put on and taken off with both hands
  local recording = i.recording and i.cans ~= false or false
  if recording ~= (self.was_recording or false) then self.was_recording, self.cans_t = recording, 0 end
  if self.cans_t then
    self.cans_t = self.cans_t + dt
    q.cans = (recording and self.cans_t > 0.12 or not recording and self.cans_t < 0.2) and 1 or 0
    if self.cans_t < CLAP_AFTER then
      local s, lift = self.spots.cans, recording and 0 or smooth((self.cans_t - 0.2) / 0.3) * 24
      hands(q, {s[1], s[2] - lift, s[3], s[4] - lift})
    elseif not recording then self.cans_t = nil end
  end

  -- Waiting for a high five: a paw up, with a little "come on" bounce now and then
  self.five_n = i.five and (self.five_n or 0) + dt or nil
  if i.five and not busy and not i.recording and not asleep and self.pet <= 0 then
    local s, k = self.spots, self.five_n % 2.4
    local bounce = k > 1.5 and k < 2.1 and abs(sin((k - 1.5) / 0.6 * 2 * pi)) or 0
    hands(q, {q.hand_lx, q.hand_ly, s.up[3] + 6, s.up[4] - 2 - bounce * 6})
    q.palm = 1
    q.squash, q.lean = q.squash - 0.03 * bounce, q.lean + 0.02
    q.head_tilt, q.ear_perk, q.brow = q.head_tilt - 0.06, 0.5 + 0.4 * bounce, 0.6
    q.smile, q.eye_open = 1, max(q.eye_open, 1.05)
    q.face_x, q.face_y = q.face_x * 0.6, q.face_y * 0.6
  end

  -- Asleep: slow deep breaths, and nothing else
  q.cap = (i.cap or i.tuck) and 1 or 0
  if asleep then
    q.doze, q.eye_open, q.eye_happy, q.brow, q.focus = 1, 0, 0, 0, 0
    q.breath = 1 + sin(t * 1.1) * 1.7
    q.head_x, q.head_y, q.head_tilt = 2, 8 + sin(t * 1.1 - 0.5) * 1.2, 0.13
    q.face_x, q.face_y, q.ear_perk, q.smile = 0, 0.5, -0.6, 0.45
    q.squash = 0.03
    if i.tuck then
      q.blanket = 1
      hands(q, {-24, -58, 24, -58})
    end
  end

  -- Being petted: melts into it
  if self.pet > 0 then
    self.pet, self.pet_t = max(0, self.pet - dt), self.pet_t + dt
    local s, n, where = self.spots, self.pet_t, self.pet_where
    q.eye_happy, q.smile, q.blush = 1, 1, 0.75
    if where == "belly" then   -- tickles: squirms and giggles, paws trying to cover it
      local k = min(1, 0.4 + 0.2 * self.pet_n)
      local y, squirm = (s.gift[2] + s.gift[4]) / 2 - 2, sin(n * 15)
      hands(q, {-17 + squirm * 5 * k, y - 5 * k * abs(sin(n * 12)), 17 + squirm * 5 * k, y - 5 * k * abs(cos(n * 12))})
      q.lean, q.head_tilt = squirm * 0.08 * k, -squirm * 0.12 * k
      q.head_x, q.head_y = squirm * 5 * k, q.head_y + 3 + sin(n * 22) * 2.5 * k
      q.squash = q.squash + 0.05 + sin(n * 22) * 0.025 * k
      q.mouth_open = 0.35 + 0.2 * k + 0.12 * sin(n * 22)
      q.ear_perk, q.feet_swing = 0.3, sin(n * 13) * 0.35 * k
      q.face_x, q.face_y = 0, 0.35
      if self.pet_n > 3 then q.tear = 1 end   -- laughing that hard
    elseif where == "ear_l" or where == "ear_r" then   -- leans into the scratch, that ear fluttering
      local side = where == "ear_l" and -1 or 1
      local e = smooth(n / 0.25)
      q.head_tilt, q.lean = side * (0.17 + sin(n * 9) * 0.03) * e, side * 0.05 * e
      q.head_x, q.head_y = side * 6 * e, q.head_y + 3 * e
      q[where] = sin(n * 24) * 0.22
      q.ear_perk = -0.25
      q.face_x, q.face_y = side * 0.35, -0.15
      q.squash = q.squash + 0.03 + abs(sin(n * 12)) * 0.03   -- a foot thumping along
      q.feet_swing = sin(n * 24) * 0.12
    elseif where == "nose" then   -- boop: scrunches up, stares, then rubs it, delighted
      q.face_x, q.face_y = 0, 0.1
      if n < 0.16 then
        q.eye_happy, q.eye_open, q.smile, q.head_y, q.squash, q.ear_perk = 0, 0, 0.2, 7, 0.1, -0.8
      elseif n < 0.75 then
        q.eye_happy, q.eye_open, q.brow, q.smile, q.mouth_open = 0, 1.22, 1, 0.3, 0.14
        q.head_y, q.squash, q.ear_perk = -4, -0.04, 1
      else
        local e = envelope(n, 0.75, 0.95, 1.45, 1.75)
        hands(q, {q.hand_lx, q.hand_ly, 4 + sin(n * 16) * 5, self.nose + 6}, e)
        q.front_r = e > 0.3 and 1 or 0
        q.head_tilt, q.ear_perk = 0.1 * e, 0.4
      end
    elseif where == "foot_l" or where == "foot_r" then   -- ticklish: that foot kicks, and it tries not to laugh
      local side, k = where == "foot_l" and -1 or 1, min(1, 0.45 + 0.2 * self.pet_n)
      q[where] = sin(n * 26) * 0.34 * k
      q.lean, q.head_tilt = -side * 0.06 * k, side * 0.08 + sin(n * 17) * 0.03 * k
      q.head_y = q.head_y + sin(n * 24) * 2 * k
      q.face_x, q.face_y = side * 0.45, 0.6   -- looks down at it
      q.squash, q.ear_perk = q.squash + 0.03 + sin(n * 24) * 0.015 * k, 0.5
      if self.pet_n < 3 then   -- a paw over its mouth
        hands(q, {q.hand_lx, q.hand_ly, 4, s.cheeks[4] - 8 + sin(n * 24) * 1.5})
        q.front_r = n > 0.12 and 1 or 0
      else   -- no use: laughs out loud, both feet going and its arms flapping
        local flap = sin(n * 19) * 9
        hands(q, {s.wide[1] + 8, s.wide[2] + 16 + flap, s.wide[3] - 8, s.wide[4] + 16 - flap})
        q[side < 0 and "foot_r" or "foot_l"] = sin(n * 26 + 2) * 0.26
        q.mouth_open, q.face_y = 0.55 + 0.12 * sin(n * 24), 0.1
        if self.pet_n > 3 then q.tear = 1 end
      end
    elseif where == "tail" then   -- looks round to see who that was, then wags it
      if n < 0.45 then
        q.eye_happy, q.eye_open, q.brow, q.smile, q.blush = 0, 1.18, 0.8, 0.5, 0.35
        q.face_x, q.face_y, q.head_tilt, q.ear_perk = 0.9, 0.35, 0.1, 1
        q.tail, self.wag = -0.16, 0
      else
        local k = min(1, 0.55 + 0.15 * self.pet_n)
        self.wag = self.wag + dt * (11 + 2.5 * min(self.pet_n, 5))   -- faster each time, without a jump
        local w = sin(self.wag) * min(1, self.pet / 0.4)
        q.tail = w * 0.34 * k
        q.lean, q.head_x, q.head_tilt = -w * 0.035 * k, w * 3 * k, 0.05 - w * 0.05 * k   -- so happy that all of it wags
        q.squash = q.squash + abs(cos(self.wag)) * 0.03 * k
        q.face_x, q.face_y, q.ear_perk = 0.25, 0, 0.6
        hands(q, s.cheeks, 0.3)
        if self.pet_n > 2 then q.mouth_open = 0.35 end
      end
    else   -- melts into it
      q.head_tilt = sin(t * 7) * 0.07
      q.squash = q.squash + 0.045 + sin(t * 14) * 0.012
      q.ear_perk = -0.5
      hands(q, s.cheeks)
    end
  end

  -- Clips
  if self.clip then
    self.clip_t = self.clip_t + dt
    if self.hold then self.clip_t = min(self.clip_t, self.hold * CLIPS[self.clip]) end  -- testing: freeze partway
    local n = self.clip_t / CLIPS[self.clip]
    if n >= 1 then
      self.clip = nil
    elseif self.clip == "tumble" then   -- a track's polarity flipped: so does it, head over heels
      local a, H = smooth((n - 0.1) / 0.72) % 1 * 2 * pi, 88   -- turning around its middle, H up
      q.over, q.x = a, -H * sin(a)
      q.y = -H * (1 - cos(a)) - 4 * n * (1 - n) * 34
      hands(q, self.spots.up)
      q.eye_open, q.eye_happy, q.mouth_open, q.ear_perk = 0, 0, 0.3, 1
      if n > 0.85 then q.squash, q.eye_happy, q.smile = 0.1 * (1 - n) / 0.15, 1, 1 end
    elseif self.clip == "shh" then   -- a track muted: a paw up to its mouth, shh
      local e = envelope(n, 0.02, 0.18, 0.75, 0.95)
      hands(q, {q.hand_lx, q.hand_ly, 4, self.spots.cheeks[4] - 10}, e)
      q.front_r = e > 0.3 and 1 or 0
      q.eye_happy, q.smile, q.mouth_open = 0.9 * e, 0.3, 0
      q.head_tilt, q.lean, q.face_x = q.head_tilt + 0.08 * e, q.lean - 0.03 * e, 0.3 * e
    elseif self.clip == "spotlight" then   -- a track soloed: a moment in the spotlight
      local e = envelope(n, 0, 0.12, 0.8, 0.98)
      local bounce = abs(sin(self.clip_t * 6)) * 6 * e
      local s = self.spots
      hands(q, {s.wide[1] + 10, s.wide[2] + 14 - bounce, s.wide[3] - 10, s.wide[4] + 14 - bounce}, e)
      q.spot, q.eye_happy, q.smile, q.ear_perk = 1, e, 1, 0.8 * e
      q.face_y, q.head_tilt, q.squash = -0.4 * e, sin(self.clip_t * 3) * 0.06, -0.03 * e
    elseif self.clip == "swipe" then   -- crouches, wiggles, then bats at the cursor, twice
      local s, c = self.spots, self.clip_t
      local tx, ty = (self.toy_x or 100) + self.face[1], (self.toy_y or 20) + self.face[2]
      self.swipe_side = self.swipe_side or (tx < 0 and -1 or 1)
      local side, k = self.swipe_side, self.swipe_side < 0 and 1 or 3
      -- From about the shoulder, as far as an arm goes. Angles are down from straight out.
      local x, y = side * 24, (s.rest[k + 1] + s.wide[k + 1]) / 2
      local reach = math.sqrt((s.wide[k] - x) ^ 2 + (s.wide[k + 1] - y) ^ 2) + 8
      local at = clamp(math.atan(ty - y, max(1, (tx - x) * side)), -0.8, 0.5)
      local crouch, done = envelope(c, 0, 0.2, 0.45, 0.6), smooth((c - 1.3) / 0.35)
      local ready = max(at - 0.9, -0.7)   -- up beside its cheek; any higher covers an eye
      local hit = max(envelope(c, 0.55, 0.64, 0.72, 0.9), envelope(c, 0.95, 1.04, 1.12, 1.3))
      local paw = ready + (at + 0.4 - ready) * hit
      local far = reach * (0.95 + 0.05 * hit)
      local px, py = x + cos(paw) * far * side, y + sin(paw) * far
      if side < 0 then hands(q, {px, py, q.hand_rx, q.hand_ry}, smooth(c / 0.25) * (1 - done))
      else hands(q, {q.hand_lx, q.hand_ly, px, py}, smooth(c / 0.25) * (1 - done)) end
      q.squash, q.head_y = q.squash + 0.09 * crouch - 0.03 * hit, q.head_y + 4 * crouch
      q.lean = q.lean + sin(c * 26) * 0.035 * crouch + side * 0.1 * hit
      q.head_x, q.head_tilt = q.head_x + side * 5 * hit, q.head_tilt + side * 0.05 * hit
      q.eye_open, q.eye_happy = 1 + 0.2 * (1 - done), done
      q.ear_perk, q.brow = 0.8 - 0.4 * done, 0.4 * (1 - done)
      q.mouth_open, q.smile = 0.22 * hit, 0.6 + 0.4 * done
    elseif self.clip == "yawn" then
      local e = envelope(n, 0.05, 0.32, 0.62, 0.8)
      q.mouth_open = e * (1 + sin(t * 22) * 0.025 * e)
      q.eye_happy = 0
      q.eye_open = q.eye_open * (1 - envelope(n, 0.02, 0.2, 0.8, 0.98))
      q.head_tilt = -0.12 * e
      q.head_y = q.head_y - 5 * e
      q.face_x, q.face_y = q.face_x * (1 - e), -0.55 * e
      q.brow = 0.9 * e
      q.ear_perk = -1.0 * e
      q.squash = -0.035 * e
      q.tear = envelope(n, 0.4, 0.6, 0.88, 1)
      hands(q, self.spots.yawn, e)
    elseif self.clip == "hop" or self.clip == "startle" then
      local big = self.clip == "startle"
      q.y = -4 * n * (1 - n) * (big and 26 or 18)
      q.squash = n < 0.75 and -0.08 or 0.12
      hands(q, self.spots.up)
      q.ear_perk = 1
      if big then
        q.eye_open, q.brow, q.mouth_open, q.eye_happy = 1.25, 1, 0.35, 0
        q.puff = 1
      else q.eye_happy, q.smile = 1, 1 end
    elseif self.clip == "wince" then   -- the master clipped: paws over its ears, eyes squeezed shut
      local e = envelope(n, 0.02, 0.14, 0.72, 0.95)
      local s = self.spots
      hands(q, {s.wide[1] + 4, s.cheeks[2] - 22, s.wide[3] - 4, s.cheeks[4] - 22}, e)   -- on the sides of its head
      q.eye_open, q.eye_happy, q.focus = q.eye_open * (1 - e), 0, e
      q.ear_perk, q.squash, q.puff = -0.8 * e, 0.06 * e, 0.4 * envelope(n, 0, 0.06, 0.2, 0.4)
      q.smile, q.mouth_open = 0.5 - 0.5 * e, 0.12 * e
      q.head_y, q.head_x = q.head_y + 4 * e, q.head_x + sin(self.clip_t * 30) * 2.5 * e
    elseif self.clip == "cheer" then   -- two happy bounces, arms up
      local b = (n * 2) % 1
      q.y = -4 * b * (1 - b) * 20 * (1 - 0.4 * floor(n * 2))
      q.squash = b < 0.8 and -0.06 or 0.1
      q.eye_happy, q.smile, q.ear_perk, q.mouth_open = 1, 1, 1, 0.3
      q.head_tilt = sin(n * 4 * pi) * 0.08
      hands(q, self.spots.up)
    elseif self.clip == "five" then   -- smack! Then a happy hop, paws in the air
      local s, c = self.spots, self.clip_t
      local smack, b = envelope(c, 0, 0.06, 0.12, 0.3), clamp((c - 0.3) / 0.5, 0, 1)
      local e = 1 - smooth((c - 1.1) / 0.35)
      q.palm = (1 + 0.35 * smack) * e
      hands(q, {s.rest[1], s.rest[2], s.up[3] + 6 - 4 * smack, s.up[4] - 2 + 9 * smack}, e)
      if b > 0 then hands(q, {s.up[1], s.up[2], q.hand_rx, q.hand_ry}, e) end
      q.y = -4 * b * (1 - b) * 22
      q.squash = 0.1 * smack + (b > 0 and b < 0.8 and -0.06 or 0.04 * e)
      q.lean, q.head_tilt = -0.07 * smack, -0.05 * e
      q.eye_happy, q.smile, q.ear_perk, q.mouth_open, q.blush = 1, 1, 1, 0.35 * e, 0.7
      q.face_x, q.face_y = 0, 0
    elseif self.clip == "thumbs" then
      local e = envelope(n, 0.02, 0.16, 0.8, 0.97)
      local s, push = self.spots, sin(clamp(n * 5, 0, 1) * pi) * 7
      hands(q, {s.rest[1], s.rest[2], s.wide[3] + 2, s.wide[4] + 2 - push}, e)
      q.thumb = n > 0.06 and n < 0.86 and 1 or 0
      q.eye_happy, q.smile, q.ear_perk = e, 1, 0.5 * e
      q.head_tilt, q.face_x = 0.09 * e, 0.3 * e
    elseif self.clip == "clap" then
      q.eye_happy, q.smile, q.ear_perk = 1, 1, 0.6
      if self.clip_t > CLAP_AFTER and n < 0.92 then
        local s, k = self.spots.gift, (self.clip_t - CLAP_AFTER) * 3.4
        local apart = abs(cos(k * pi))
        hands(q, {-9 - 17 * apart, s[2] - 14, 9 + 17 * apart, s[4] - 14})
        q.squash, q.head_tilt = 0.04 * (1 - apart), sin(k * pi) * 0.05
      end
    elseif self.clip == "stretch" then   -- up and to both sides, then a happy sigh
      local e = envelope(n, 0.04, 0.24, 0.62, 0.82)
      local s, side = self.spots, sin(clamp((n - 0.22) / 0.46, 0, 1) * 2 * pi)
      hands(q, {s.up[1] - 4, s.up[2] - 30, s.up[3] + 4, s.up[4] - 30}, e)
      q.squash, q.lean, q.head_tilt = -0.09 * e, side * 0.1 * e, side * 0.08 * e
      q.head_y, q.face_y = -4 * e, -0.4 * e
      q.eye_happy, q.eye_open, q.smile, q.ear_perk = n > 0.1 and 1 or 0, 1, 1, 0.4 * e
      q.mouth_open = 0.35 * envelope(n, 0.15, 0.3, 0.5, 0.62)
    elseif self.clip == "rub" then   -- rubs an eye
      local e, s = envelope(n, 0.04, 0.2, 0.78, 0.96), self.spots
      local a = self.clip_t * 11
      hands(q, {s.rest[1], s.rest[2], s.rub[3] + cos(a) * 3.5, s.rub[4] + sin(a) * 3}, e)
      q.eye_open, q.eye_happy = q.eye_open * (1 - e), 0
      q.head_tilt, q.face_x, q.face_y = 0.09 * e, q.face_x * (1 - e), 0.2 * e
      q.smile = 0.35
    elseif self.clip == "nodoff" then   -- eyes fall shut, head sinks... wide awake the whole time, really
      local sink = smooth(self.clip_t / 3.6)
      q.face_x = q.face_x * (1 - sink)
      if self.clip_t < 4.3 then
        q.doze = sink
        q.eye_open, q.eye_happy = q.eye_open * (1 - smooth(self.clip_t / 2.2)), 0
        q.head_y, q.head_tilt, q.face_y = q.head_y + 13 * sink, 0.2 * sink, 0.6 * sink
        q.lean, q.ear_perk = 0.05 * sink, -0.9
      elseif self.clip_t < 4.8 then
        q.eye_open, q.brow, q.ear_perk, q.head_y = 1.2, 1, 1, -5
      else
        local k = self.clip_t - 4.8
        q.eye_open, q.smile, q.ear_perk = 1, 1, 0.3
        q.face_x, q.face_y, q.head_tilt = k < 0.8 and 0.9 or -0.5, -0.45, k < 0.8 and 0.07 or -0.05
      end
    elseif self.clip == "flip" then   -- turns the hourglass over
      local e, turn = envelope(n, 0, 0.22, 0.78, 1), smooth((n - 0.25) / (FLIPPED - 0.25))
      local a, G = turn * pi, M.GLASS
      q.flip = n < FLIPPED and turn or 0
      hands(q, {G.x + 13 + 5 * sin(a), G.y - cos(a) * 13, q.hand_rx, q.hand_ry}, e)
      q.face_x, q.face_y, q.head_tilt = -0.8 * e, 0.5 * e, -0.06 * e
      q.lean, q.smile, q.eye_happy = -0.04 * e, 0.8, 0
    elseif self.clip == "plant" then   -- up with the flag, then into the ground with it
      local F, down = M.FLAG, n > 0.42
      local e = envelope(n, 0, 0.14, 0.66, 0.9)
      q.flag_up, q.flag_grip = down and 0 or 1, n < 0.72 and 1 or 0
      if n < 0.14 then q.flag1 = 0 end   -- not before the paw is there
      hands(q, {self.spots.rest[1], self.spots.rest[2], F.x, F.grip - (down and 0 or F.lift)}, e)
      q.face_x, q.face_y = 0.7 * e, down and 0.4 or -0.3
      q.squash = down and 0.09 * (1 - n) or -0.04
      q.smile, q.ear_perk, q.brow = 1, 0.6, down and 0 or 0.6
      if n > 0.6 then q.eye_happy = 1 end
    elseif self.clip == "nod" then
      q.head_y, q.face_y = q.head_y + sin(n * pi) * 8, sin(n * pi) * 0.9
      q.smile = 0.9
      if n > 0.15 and n < 0.7 then q.eye_happy = 1 end
    elseif self.clip == "proud" then   -- a little dance, a spin, ta-da
      local s, b = self.spots, beat(self.clip_t, 136)
      q.eye_happy, q.smile, q.ear_perk = 1, 1, 0.8
      if n < 0.55 then
        local f, side = b % 1, floor(b) % 2 == 0 and 1 or -1
        q.y = -4 * f * (1 - f) * 15
        q.lean, q.head_tilt, q.head_x = side * 0.08, -side * 0.1, side * 4
        hands(q, side > 0 and {s.rest[1] - 8, s.rest[2] - 8, s.up[3], s.up[4] - 8} or {s.up[1], s.up[2] - 8, s.rest[3] + 8, s.rest[4] - 8})
      elseif n < 0.74 then
        local k = (n - 0.55) / 0.19
        q.yaw = smooth(k) * 2 * pi
        q.y, q.spin = -4 * k * (1 - k) * 22, cos(q.yaw)
        hands(q, s.up)
      else
        hands(q, s.wide)
        q.squash, q.mouth_open, q.head_y = -0.04, 0.3, q.head_y - 3
      end
    elseif self.clip == "twirl" then
      q.y = -4 * n * (1 - n) * 24
      q.yaw = smooth(n) * 2 * pi
      q.spin = cos(q.yaw)
      q.eye_happy, q.smile, q.ear_perk = 1, 1, 0.6
      hands(q, self.spots.wide)
    elseif EMOTE[self.clip] then EMOTE[self.clip].move(q, self.spots, self.clip_t, n)
    elseif self.clip == "land" then
      q.squash = 0.16 * (1 - n)
      q.brow = 0.6
    end
    if sleepy > 0.5 and (self.clip == "proud" or self.clip == "cheer") then   -- a very sleepy dance
      local e = 1 - sleepy * 0.6
      q.y, q.lean, q.mouth_open = q.y * e, q.lean * e, 0
      q.eye_happy, q.eye_open, q.ear_perk = 0, 0.4, -0.4
      hands(q, self.spots.rest, 1 - e)
    end
  end

  -- Picked up: dangles, and swings against the movement
  if i.dragging then
    local v = clamp((i.drag_vx or 0) / 900, -1, 1)
    q.lean = v * 0.36
    q.feet_drop, q.feet_swing = 1, v * 0.8 + sin(t * 5) * 0.1
    q.squash, q.eye_happy = -0.07, 0
    q.eye_open, q.brow, q.ear_perk = 1.15, 0.6, 0.3 - abs(v)
    hands(q, self.spots.dangle)
    q.y = -8
  elseif self.was_dragging then
    self:play("land")
  end
  self.was_dragging = i.dragging

  local free = i.dragging or (not self.clip or KEEPS_HELD[self.clip] or self.clip == "swipe" and self.swipe_side == -1) and self.pet <= 0 and not act and not i.five
    and not (self.cans_t and self.cans_t < CLAP_AFTER)
  q.held = i.holding and free and not asleep and 1 or 0

  -- Propellers, keys, lights and fireworks: slow by themselves, faster with the music and when
  -- it reacts. Not while it is carried or set down, which shakes things about enough already.
  if i.turning then
    local speed = (i.recording or asleep) and 0 or self.clip and self.clip ~= "land" and not i.dragging and 13 or 0.7 + self.level * 7
    self.turn_v = self.turn_v + (speed - self.turn_v) * (1 - exp(-dt * 3))
    self.turn = (self.turn + self.turn_v * dt) % (2 * pi)
  end
  q.turn = self.turn

  -- Springs, in small fixed steps so a slow frame can't blow them up
  local steps = max(1, math.ceil(dt / 0.008))
  local h = dt / steps
  local doing = EMOTE[self.clip] or {}
  for k, target in pairs(q) do
    if DIRECT[k] or (self.clip == "tumble" or doing.flips) and (k == "over" or k == "x") then self.pose[k] = target
    else
      local s = (self.clip == "clap" or self.clip == "swipe" or self.playing_keys or doing.quick) and k:find("^hand") and CLAPPING or SPRING[k] or SPRING.default
      local w, x, v = s[1], self.pose[k], self.vel[k]
      for _ = 1, steps do
        v = v + (w * w * (target - x) - 2 * s[2] * w * v) * h
        x = x + v * h
      end
      self.pose[k], self.vel[k] = x, v
    end
  end
  self.pose.eye_open = clamp(self.pose.eye_open, 0, 1.3)
  self.pose.eye_happy = clamp(self.pose.eye_happy, 0, 1)
  for _, k in ipairs({"prop", "held", "mic", "gum_mess", "glass", "flag1", "flag2", "flag3"}) do self.pose[k] = max(0, self.pose[k]) end
  self.pose.mouth_open = max(0, self.pose.mouth_open)
  return self.pose
end

-- Roughly how many units the edge of the buddy moves per unit of each pose value
local REACH = {
  lean = 170, over = 170, head_tilt = 60, squash = 170, spin = 80, yaw = 60, breath = 1.2, face_x = 8, face_y = 6,
  eye_open = 10, eye_happy = 14, brow = 8, mouth_open = 20, smile = 5, blush = 6, tear = 4,
  ear_perk = 8, ear_l = 22, ear_r = 22, feet_drop = 40, feet_swing = 45, foot_l = 25, foot_r = 25, tail = 60, puff = 6,
  peer = 40, prop = 45, thumb = 20, palm = 25, cans = 45, focus = 10, doze = 25, held = 60, turn = 12, cap = 50, blanket = 70, ink = 30, level = 25, roll = 8,
  glass = 60, sand = 40, calm = 20, flip = 90, tip = 50, flag1 = 70, flag2 = 70, flag3 = 70, flag_up = 45, flag_grip = 20,
  mic = 30, mic_turn = 25, mic_free = 20, gum = 45, gum_pop = 50, gum_mess = 20,
}

-- How far, in units, the buddy has visibly moved between two poses.
function M.distance(a, b)
  local sum = 0
  for k, v in pairs(a) do sum = sum + abs(v - (b[k] or 0)) * (REACH[k] or 1) end
  return sum
end

return M
