-- Tests for how the buddy picks a reaction. No REAPER needed:
--   lua DevTools/ReaBuddy/test_brain.lua
local here = arg[0]:match("^(.*[/\\])") or "./"
local Brain = dofile(here .. "../../ReaBuddy/Lib/Brain.lua")
local ok, bad = 0, 0
local function is(name, a, b) if a == b then ok = ok + 1 else bad = bad + 1; print("FAIL", name, a, b) end end

-- Steps a new brain through a list of {time, inputs} and returns the last answer
local function run(steps, b)
  b = b or Brain.new()
  local out
  for _, s in ipairs(steps) do out = b:update(s[1], s[2]) end
  return out, b
end
local CLOCK = 1000000

-- Greeting
local o = run{{0, {opened = true, clock = CLOCK}}}
is("greets", o.clip, "wave"); is("greets with sparkles", o.show, "sparkles"); is("remembers greeting", o.greeted, true)
is("not again within the hour", run{{0, {opened = true, clock = CLOCK, greeted = CLOCK - 3599}}}.clip, nil)
is("again after an hour", run{{0, {opened = true, clock = CLOCK, greeted = CLOCK - 3600}}}.clip, "wave")
is("no greeting while recording", run{{0, {opened = true, clock = CLOCK, recording = true}}}.clip, nil)

-- Saving
local b; o, b = run{{0, {}}, {10, {saved = true}}}
is("thumbs up", o.clip, "thumbs"); is("star", o.show, "star")
is("then nods", run({{20, {saved = true}}}, b).clip, "nod"); is("nod has no star", run({{30, {saved = true}}}, b).show, nil)
is("still nods just before ten minutes", run({{609, {saved = true}}}, b).clip, "nod")
is("thumbs up again", run({{611, {saved = true}}}, b).clip, "thumbs")
is("ignores saves in a row", run({{611.5, {saved = true}}}, b).clip, nil)
o, b = run{{0, {saved = true, recording = true}}}
is("no thumbs while recording", o.clip, nil)
is("a dropped one doesn't count", run({{20, {saved = true}}}, b).clip, "thumbs")

-- Rendering
o, b = run{{0, {rendering = true}}}; is("too soon to watch", b.activity, nil)
run({{1.5, {rendering = true}}}, b); is("watches", b.activity, "await"); is("no dots yet", b.hold, nil)
run({{21, {rendering = true}}}, b); is("dots", b.hold, "dots")
run({{22, {rendering = true, hands = true}}}, b); is("no dots while petted", b.hold, nil)
o = run({{30, {rendered = 30}}}, b)
is("party", o.clip, "proud"); is("confetti", o.confetti, true); is("sparkles", o.show, "sparkles"); is("stops watching", b.activity, nil); is("dots gone", b.hold, nil)
o = run({{50, {rendered = 12}}}, b); is("cheer right after a party", o.clip, "cheer"); is("no more confetti", o.confetti, nil)
is("party again later", run({{91, {rendered = 12}}}, b).clip, "proud")
o = run{{0, {rendered = 4.9}}}; is("short render", o.clip, "cheer"); is("short: no confetti", o.confetti, nil)
o, b = run{{0, {rendering = true}}, {9, {rendering = true}}, {10, {}}}; is("cancelled", o.clip, nil); is("cancelled: stops watching", b.activity, nil)
is("petting wins over a render", run{{0, {rendered = 30, hands = true}}}.clip, nil)

-- A high five after a long render
local function rendered(secs, steps, more)
  local i = {rendered = secs, fives = true}
  for k, v in pairs(more or {}) do i[k] = v end
  local _, b = run{{0, i}}
  if steps then run(steps, b) end
  return b
end
is("not during the dance", rendered(30, {{3, {}}}).five, false); is("paw up after it", rendered(30, {{3.5, {}}}).five, true)
is("down again if nobody takes it", rendered(30, {{3.5, {}}, {23.5, {}}}).five, false)
is("not for a shorter render", rendered(19, {{3.5, {}}}).five, false); is("not when turned off", rendered(30, {{3.5, {}}}, {fives = false}).five, false)
b = rendered(30, {{3.5, {}}}); b:fived(); run({{4, {}}}, b); is("only once", b.five, false)
b = rendered(30, {{3.5, {}}, {4, {hands = true}}}); is("down while petted", b.five, false); run({{6, {}}}, b); is("up again after", b.five, true)
for _, w in ipairs{"recording", "rendering", "asleep", "present"} do is("over: " .. w, rendered(30, {{3.5, {}}, {4, {[w] = true}}, {5, {}}}).five, false) end
b = rendered(30, {{3.5, {}}}); is("a save goes first", run({{5, {saved = true}}}, b).clip, "thumbs"); is("paw down for it", b.five, false)
run({{7, {tool = "notes"}}}, b); is("back up", b.five, true); is("over a tool", b.activity, nil)
is("no break reminder meanwhile", run({{8, {due = true}}}, b).rested, nil)

-- Overlaps
o = run{{0, {saved = true, rendered = 30}}}; is("render wins over save", o.clip, "proud")
o = run{{0, {opened = true, clock = CLOCK, saved = true}}}; is("greeting wins over save", o.clip, "wave")
o = run{{0, {saved = true}}, {0.5, {rendered = 30}}}; is("render interrupts thumbs", o.clip, "proud")
o = run{{0, {rendered = 30}}, {1, {saved = true}}}; is("save doesn't interrupt the dance", o.clip, nil)
o, b = run{{0, {rendered = 30}}, {1, {recording = true}}}; is("recording stops it", o.stop, true); is("stops once", run({{1.1, {recording = true}}}, b).stop, nil)
is("petting stops it", run{{0, {saved = true}}, {0.4, {hands = true}}}.stop, true)
is("nothing to stop", run{{0, {saved = true}}, {5, {hands = true}}}.stop, nil)

-- Level ups wait
o, b = run{{0, {leveled = true, recording = true}}}; is("level waits for recording", o.level, nil)
is("still waiting", run({{5, {hands = true}}}, b).level, nil)
is("level after", run({{6, {}}}, b).level, true); is("level once", run({{20, {}}}, b).level, nil)
o, b = run{{0, {rendered = 30}}, {1, {leveled = true}}}; is("level waits for the dance", o.level, nil); is("level after the dance", run({{3.5, {}}}, b).level, true)
o = run{{0, {leveled = true}}, {0.5, {saved = true}}}; is("save doesn't interrupt a level up", o.clip, nil)

-- What it's doing
o, b = run{{0, {present = true, rendering = true, tool = "notes"}}, {3, {present = true, rendering = true, tool = "notes"}}}; is("present first", b.activity, "gift")
is("present doesn't block a render", run({{30, {present = true, rendered = 20}}}, b).clip, "proud")
o, b = run{{0, {rendering = true, tool = "notes"}}, {3, {rendering = true, tool = "notes"}}}; is("render over tool", b.activity, "await")
o, b = run{{0, {tool = "notes"}}}; is("tool", b.activity, "notes")

-- Cues
o, b = run{{0, {tool = "search"}}}; is("not curious yet", o.show, nil)
is("curious", run({{3, {tool = "search"}}}, b).show, "question"); is("once", run({{10, {tool = "search"}}}, b).show, nil)
is("again later", run({{49, {tool = "search"}}}, b).show, "question")
o, b = run{{0, {}}, {1, {clip = "startle"}}}; is("surprise", o.show, "surprise"); is("surprise once", run({{1.2, {clip = "startle"}}}, b).show, nil)
is("no surprise mid-reaction", run{{0, {saved = true}}, {1, {clip = "startle"}}}.show, nil)

-- Recording finished
o, b = run{{0, {recording = true}}, {9, {recorded = 9}}}; is("claps", o.clip, "clap"); is("star comes later", o.show, nil)
is("not yet", run({{9.5, {}}}, b).show, nil); is("star", run({{9.8, {}}}, b).show, "star"); is("one star", run({{9.9, {}}}, b).show, nil)
is("short recording", run{{0, {recorded = 4}}}.clip, nil)
o, b = run{{0, {recorded = 9}}, {0.3, {recording = true}}}; is("recording again stops the clap", o.stop, true); is("and the star", run({{2, {recording = true}}, {3, {}}}, b).show, nil)
o, b = run{{0, {recording = true, tool = "notes", present = true}}}; is("does nothing else while recording", b.activity, nil)
is("save waits out the clap", run{{0, {recorded = 9}}, {1.5, {saved = true}}}.clip, nil)

-- Bursts of edits: n edits, a second apart or every step seconds
local function edit(n, step, b, from)
  b, from = b or Brain.new(), from or 0
  local out
  for k = 1, n do out = b:update(from + k * (step or 1), {edited = true}) end
  return out, b, from + n * (step or 1)
end
local at
o, b = edit(19); is("not focused yet", b.activity, nil)
o, b, at = edit(20); is("focused", b.activity, "focus"); is("no sweat yet", o.show, nil)
is("sweat", run({{at + 7, {}}}, b).show, "sweat"); is("not again soon", run({{at + 7.5, {edited = true}}}, b).show, nil)
at = at + 7.5
run({{at + 7.9, {}}}, b); is("still focused", b.activity, "focus")
run({{at + 8, {}}}, b); is("relaxes", b.activity, nil)
o, b = edit(19, 1, b, 100); is("starts counting again", b.activity, nil)
o, b = edit(40, 4); is("slow edits don't count", b.activity, nil)
o, b, at = edit(20); run({{at + 1, {tool = "notes"}}}, b); is("tool over focus", b.activity, "notes")
o, b, at = edit(20); run({{at + 1, {recording = true}}}, b); is("not while recording", b.activity, nil)
is("no sweat while petted", run({{at + 7, {hands = true}}}, b).show, nil)
b = Brain.new(); for k = 1, 30 do b:update(k, {edited = true, recording = true}) end; b:update(31, {}); is("recording isn't editing", b.activity, nil)

-- Waking up
o = run{{0, {woke = true}}}; is("stretches", o.clip, "stretch"); is("surprised", o.show, "surprise")
is("wakes up to a recording", run{{0, {woke = true, recording = true}}}.clip, nil)
o, b = run{{0, {asleep = true, present = true, tool = "notes"}}}; is("asleep does nothing", b.activity, nil); is("zzz", b.hold, "zzz")
is("autosave while asleep", run{{0, {asleep = true, saved = true}}}.clip, nil)

-- Break reminder
o = run{{0, {due = true}}}; is("break", o.clip, "stretch"); is("tea", o.show, "tea"); is("break shown", o.rested, true)
for _, w in ipairs{{"busy", {due = true, busy = true}}, {"petted", {due = true, hands = true}}, {"tool", {due = true, tool = "notes"}}, {"clip", {due = true, clip = "yawn"}}} do
  o, b = run{{0, w[2]}}; is("break waits: " .. w[1], o.rested, nil); is("break after: " .. w[1], run({{9, {due = true}}}, b).rested, true)
end
is("break waits for a thumbs up", run{{0, {saved = true}}, {1, {due = true}}}.rested, nil)
is("a save can interrupt tea", run{{0, {due = true}}, {2, {saved = true}}}.clip, "thumbs")

-- Focus timer
o = run{{0, {bell = "focus"}}}; is("round done", o.bell, "focus"); is("stretches after a round", o.clip, "stretch")
o = run{{0, {bell = "break"}}}; is("break over", o.bell, "break"); is("waves", o.clip, "wave")
for _, w in ipairs{{"recording", {bell = "focus", recording = true}}, {"petted", {bell = "focus", hands = true}}, {"asleep", {bell = "break", asleep = true}}, {"another reaction", {bell = "focus", saved = true, leveled = true}}} do
  o, b = run{{0, w[2]}}; is("timer waits: " .. w[1], o.bell, nil); is("timer after: " .. w[1], run({{9, {bell = "focus"}}}, b).bell, "focus")
end
is("not held up by playback or a tool", run{{0, {bell = "focus", busy = true, tool = "notes"}}}.bell, "focus")
o, b = run{{0, {settling = true}}}; is("gets down to work", b.activity, "notes")
o, b = run{{0, {settling = true, tool = "search"}}}; is("tool over settling", b.activity, "search")

-- Markers
o, b = run{{0, {marked = "marker"}}}; is("plants a flag", o.clip, "plant"); is("for a marker", o.plant, "marker")
o = run({{0.5, {marked = "region", flags = 1}}}, b); is("another joins it", o.plant, "region"); is("by itself", o.clip, nil)
for _, w in ipairs{"recording", "hands", "asleep"} do
  for flags = 0, 1 do o = run{{0, {marked = "marker", [w] = true, flags = flags}}}; is("no flag: " .. w, o.plant or o.clip, nil) end
end
o = run{{0, {rendered = 30}}, {1, {marked = "marker"}}}; is("no flag during the dance", o.plant, nil)

-- Late at night: counts what it does in an hour
local function night(stage, extra)
  local b2, n, shows = Brain.new(), {rub = 0, nodoff = 0}, {}
  for k = 0, 36000 do
    local i = {stage = stage}
    for key, v in pairs(extra or {}) do i[key] = v end
    local out = b2:update(k / 10, i)
    if out.clip then n[out.clip] = (n[out.clip] or 0) + 1 end
    if out.show then shows[#shows + 1] = out.show end
  end
  return n, shows
end
local n, shows = night(1); is("no rubbing at bedtime", n.rub + n.nodoff, 0)
n = night(2); is("rubs its eyes", n.rub >= 9 and n.rub <= 21, true); is("doesn't nod off yet", n.nodoff, 0)
n, shows = night(3); is("nods off", n.nodoff >= 6 and n.nodoff <= 16, true)
is("zzz, then surprise", shows[1] .. shows[2] .. shows[3], "zzzsurprisezzz"); is("both every time", #shows, n.nodoff * 2)
n = night(3, {busy = true}); is("not while playing", n.rub + n.nodoff, 0)
n = night(3, {asleep = true}); is("not while asleep", n.rub + n.nodoff, 0)

-- Playing a MIDI keyboard
o, b = run{{0, {notes = 1}}, {0.5, {notes = 1}}}; is("two notes aren't playing", b.activity, nil)
run({{1, {notes = 1}}}, b); is("three are", b.activity, "keys")
run({{4.9, {}}}, b); is("still playing between notes", b.activity, "keys")
run({{5.1, {}}}, b); is("stops after a pause", b.activity, nil)
o, b = run{{0, {notes = 1}}, {3, {notes = 1}}, {6, {notes = 1}}}; is("slow single notes don't count", b.activity, nil)
o, b = run{{0, {notes = 3}}}; is("a chord counts", b.activity, "keys")
run({{1, {tool = "notes"}}}, b); is("keys over a tool", b.activity, "keys")
run({{2, {rendering = true}}}, b); run({{3.5, {rendering = true}}}, b); is("keys over a render", b.activity, "keys")
run({{4.5, {notes = 1, recording = true}}}, b); is("not while recording", b.activity, nil)
run({{4.6, {notes = 1, present = true}}}, b); is("a present first", b.activity, "gift")

-- The master clipping
o, b = run{{0, {clipped = true}}}; is("winces", o.clip, "wince"); is("with a big !", o.show, "clipped")
is("not again right away", run({{10, {clipped = true}}}, b).clip, nil)
is("again after a while", run({{20, {clipped = true}}}, b).clip, "wince")
is("not while asleep", run{{0, {clipped = true, asleep = true}}}.clip, nil)
is("not while petted", run{{0, {clipped = true, hands = true}}}.clip, nil)

-- Mute, solo and polarity
is("shh for a mute", run{{0, {muted = true}}}.clip, "shh")
is("spotlight for a solo", run{{0, {soloed = true}}}.clip, "spotlight")
is("flips for polarity", run{{0, {phased = true}}}.clip, "tumble")
is("not while recording", run{{0, {muted = true, recording = true}}}.clip, nil)
is("not while asleep", run{{0, {soloed = true, asleep = true}}}.clip, nil)
o, b = run{{0, {muted = true}}}; is("one at a time", run({{0.5, {phased = true}}}, b).clip, nil)
is("then the next", run({{2, {phased = true}}}, b).clip, "tumble")

print(ok .. " passed, " .. bad .. " failed")
os.exit(bad == 0)
