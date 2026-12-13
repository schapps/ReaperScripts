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

print(("%d passed, %d failed"):format(passed, failed))
os.exit(failed == 0)
