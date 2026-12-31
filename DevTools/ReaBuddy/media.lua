-- Draws the README's pictures and GIF frames for ReaBuddy without REAPER, by running the real
-- Motion, Brain, Expressions and character code against a stand-in for ImGui that writes SVG.
-- Use it through ./media, which turns the pages into images.
-- Usage: lua media.lua <repo>/ReaBuddy/Lib/ <out folder>

local lib, out = arg[1], arg[2]
reaper = {new_array = function(n)
  local a = {n = n}
  a.copy = function(t) for i = 1, n do a[i] = t[i] end end
  return a
end}

-- Stand-in for ImGui ---------------------------------------------------------
local svg
local function color(c) return ("#%06x"):format(c >> 8), (c & 255) / 255 end
local function pts(a)
  local t = {}
  for i = 1, a.n, 2 do t[#t + 1] = ("%.1f,%.1f"):format(a[i], a[i + 1]) end
  return table.concat(t, " ")
end
local function add(s, ...) svg[#svg + 1] = s:format(...) end
local function fill(_, a, c) local h, o = color(c); add('<polygon points="%s" fill="%s" opacity="%.3f"/>', pts(a), h, o) end
local ImGui = {
  DrawFlags_Closed = 1,
  DrawList_AddConcavePolyFilled = fill, DrawList_AddConvexPolyFilled = fill,
  DrawList_AddPolyline = function(_, a, c, flags, w)
    local h, o = color(c)
    add('<%s points="%s" fill="none" stroke="%s" stroke-opacity="%.3f" stroke-width="%.2f"/>', flags == 1 and "polygon" or "polyline", pts(a), h, o, w)
  end,
  DrawList_AddBezierCubic = function(_, x0, y0, x1, y1, x2, y2, x3, y3, c, w)
    local h, o = color(c)
    add('<path d="M%.1f,%.1f C%.1f,%.1f %.1f,%.1f %.1f,%.1f" fill="none" stroke="%s" stroke-opacity="%.3f" stroke-width="%.2f"/>', x0, y0, x1, y1, x2, y2, x3, y3, h, o, w)
  end,
}
local D = dofile(lib .. "Draw.lua")(ImGui)
local Characters = dofile(lib .. "Characters.lua")(lib)
local Motion = dofile(lib .. "Motion.lua")
local Props = dofile(lib .. "Props.lua")
Motion.EASEL, Motion.ITEM, Motion.GLASS, Motion.FLAG, Motion.KNOB = Props.EASEL, Props.ITEM, Props.GLASS, Props.FLAG, Props.KNOB   -- for the paws to line up with
local Accessories = dofile(lib .. "Accessories.lua")
local Expressions = dofile(lib .. "Expressions.lua")
local Brain = dofile(lib .. "Brain.lua")

local function skin_of(char, id)
  for _, s in ipairs(char.skins) do if s.id == id then return s end end
  return char.skins[1]
end

-- One buddy, reacting the way the main script would have it react -------------
local CONFETTI = {0xE8827FFF, 0xF0AA6CFF, 0xF3D37AFF, 0x96CB90FF, 0x7DB5DFFF, 0xA691D6FF}
local Buddy = {}
Buddy.__index = Buddy

local function new(o)   -- o: {char, skin, worn, script}
  local b = setmetatable(o, Buddy)
  b.c = Characters[o.char]
  b.worn = o.worn or {}
  b.motion, b.brain, b.expressions = Motion.new(b.c), Brain.new(), Expressions.new()
  b.motion.next_yawn, b.motion.next_look = 1e9, o.look or 1e9
  b.now, b.confetti, b.x, b.y = 1000, {}, 0, 0
  b.brain.thumbs_t = nil
  b:wear(o.skin)
  return b
end

function Buddy:wear(id)
  self.skin = skin_of(self.c, id)
  self.colors = self.c.colors(D, self.skin)
end

function Buddy:throw_confetti()
  for i = 1, 36 do
    local a = math.random() * 2 * math.pi
    self.confetti[i] = {x = 0, y = -50, vx = math.cos(a) * math.random(30, 120), vy = -60 - math.random(40, 190),
      t = 0, life = 1.3 + math.random() * 0.8, turn = math.random() * 6, col = CONFETTI[i % #CONFETTI + 1]}
  end
end

-- script(t, b, e, i): t seconds in; set things for the brain in e and for Motion in i. It runs
-- once a step, so use b:at(t, when) for things that happen once.
function Buddy:at(t, when) return t >= when and t - self.dt < when end

function Buddy:step(t, dt)
  self.dt, self.now = dt, self.now + dt
  local e, i = {clock = 1e6, greeted = 1e6, clip = self.motion.clip, flags = #self.motion.flags, fives = self.fives}, {db = -150}
  if self.script then self.script(t, self, e, i) end
  local act = self.brain:update(self.now, e)
  if act.stop then self.motion.clip = nil; self.expressions.id = nil end
  if act.plant then self.motion:plant(act.plant) end
  if act.clip then self.motion:play(act.clip) end
  if act.show then self.expressions:show(act.show) end
  if act.confetti then self:throw_confetti() end
  i.activity, i.five = i.activity or self.brain.activity, self.brain.five
  i.recording, i.asleep, i.edited = e.recording, e.asleep, e.edited
  if self.cursor then i.mouse_x, i.mouse_y = self.cursor[1] - self.c.face[1], self.cursor[2] - self.c.face[2] end
  i.holding, i.turning = self.worn.hand ~= nil, Accessories.turns(self.worn)
  self.input = i
  self.pose = self.motion:update(dt, i)
  -- Music notes float up from the synth while it plays along, as in the main script
  if i.activity == "keys" and #(i.keys or {}) > 0 and self.motion.prop == "keys" and self.pose.prop > 0.9 and self.now - (self.note_t or 0) > 0.3 then
    local side = math.random() < 0.5 and -1 or 1
    self.expressions:note(side * math.random(52, 72), -62 - math.random(0, 20))
    self.note_t = self.now
  end
  self.expressions:update(dt, self.hold or self.brain.hold)
  for k = #self.confetti, 1, -1 do
    local c = self.confetti[k]
    c.t = c.t + dt
    if c.t > c.life then table.remove(self.confetti, k)
    else
      c.vy, c.vx = c.vy + 260 * dt, c.vx * (1 - dt * 0.8)
      c.x, c.y = c.x + c.vx * dt, c.y + c.vy * dt
    end
  end
end

function Buddy:draw(x, y, scale)
  local p, c = self.pose, self.colors
  c.hat = Accessories.hides_hair(self.worn, p)
  D.push()
  D.translate(x + self.x * scale, y + self.y * scale)
  D.scale(scale)
  self.c.draw(D, c, p, not self.input.dragging, function(spot)
    Accessories.draw(D, self.worn, spot, p, self.c, c)
    if self.motion.prop then Props.draw(D, self.motion.prop, spot, p, c) end
    Props.thumb(D, spot, p, c)
    Props.blanket(D, spot, p, self.c)
  end)
  Props.scene(D, p, self.motion.flags, c)
  for _, b in ipairs(self.confetti) do
    D.push()
    D.translate(b.x, b.y)
    D.rotate(b.turn + b.t * 5)
    D.scale(1, math.cos(b.t * 9 + b.turn))
    D.shape({-3.5, -2.2, 3.5, -2.2, 3.5, 2.2, -3.5, 2.2}, D.alpha(b.col, math.min(1, (b.life - b.t) * 3)))
    D.pop()
  end
  self.expressions:draw(D, self.c, p, c, Accessories.over_head(self.worn, p), false)
  D.pop()
  if self.cursor then   -- a mouse pointer
    D.push()
    D.translate(x + (self.x + self.cursor[1]) * scale, y + (self.y + self.cursor[2]) * scale)
    D.shape({0, 0, 15, 15, 8.5, 15.5, 12.5, 24, 8.5, 25.8, 4.8, 17.3, 0, 21.5}, 0x111111FF, 0xFFFFFFFF, 1.8, true)
    D.pop()
  end
end

-- Pages ----------------------------------------------------------------------
-- Each image is a page of equal frames; manifest.txt tells ./media how to cut it up.
local manifest = assert(io.open(out .. "/manifest.txt", "w"))
local HEAD = '<meta charset="utf-8"><style>*{margin:0}body{background:%s;font:14px -apple-system,Helvetica,sans-serif}svg{display:block;float:left;overflow:hidden}text{fill:#ddd;text-anchor:middle}</style>'
local BG = "#282828"
local function page(name, w, h, cols, frames, fps)
  local rows = math.max(1, 7000 // h)
  local pages = math.ceil(#frames / (cols * rows))
  for n = 1, pages do
    local f = assert(io.open(("%s/%s.%d.html"):format(out, name, n), "w"))
    f:write(HEAD:format(BG))
    for k = (n - 1) * cols * rows + 1, math.min(#frames, n * cols * rows) do
      f:write(('<svg width="%d" height="%d" viewBox="0 0 %d %d">%s</svg>\n'):format(w, h, w, h, frames[k]))
    end
    f:close()
  end
  manifest:write(("%s %d %d %d %d %d %d %d\n"):format(name, w, h, cols, rows, pages, #frames, fps))
end

-- cast: {{x, y (the ground), scale, buddy}}
local FPS = 20
local function animate(name, w, h, secs, cast)
  math.randomseed(11)
  for _, m in ipairs(cast) do m[4] = new(m[4]) end
  local frames, sub = {}, 3
  local dt = 1 / FPS / sub
  local function steps(t) for _, m in ipairs(cast) do m[4]:step(t, dt) end end
  for k = 60, 1, -1 do steps(-k * dt - dt) end   -- settle first; the script sees negative times
  for n = 0, math.floor(secs * FPS) - 1 do
    for k = 0, sub - 1 do steps(n / FPS + k * dt) end
    svg = {}
    D.begin(1)
    for _, m in ipairs(cast) do m[4]:draw(m[1], m[2], m[3]) end
    frames[#frames + 1] = table.concat(svg)
  end
  page(name, w, h, math.max(1, 1600 // w), frames, FPS)
end

-- A moment: one buddy in a square
local SIZE = 220
local function moment(name, secs, o)
  local c = Characters[o.char]
  local room = o.room or 0   -- more space around it; o.shift moves it right, for a prop on its left
  local scale = math.min(SIZE / (c.width + room), SIZE / (c.height + room))
  animate(name, SIZE, SIZE, secs, {{SIZE / 2 + (o.shift or 0) * scale, SIZE - c.ground * scale - 2, scale, o}})
end

-- Steady music: a beat at 112 bpm, in dB
local function music(t) local b = (t * 112 / 60) % 1; return -10 - 24 * b end

-- Moving pictures --------------------------------------------------------------
do   -- one of each style
  local function dance(clip, start) return function(t, b, e, i)
    i.playing, i.db = true, music(t)
    b.motion.startle_cool = 5
    if b:at(t, start) then b.motion:play(clip) end
    if b:at(t, 5.0) then b.expressions:show("sparkles") end
  end end
  animate("hero", 880, 270, 6.4, {
    {115, 246, 0.82, {char = "bear", worn = {neck = "scarf"}, script = dance("disco", 0.5)}},
    {332, 242, 0.82, {char = "plush_fox", worn = {eyes = "stars"}, script = dance("floss", 0.5)}},
    {548, 242, 0.82, {char = "gear_cat", worn = {head = "horns", back = "devil_wings"}, script = dance("robot", 0.5)}},
    {765, 242, 0.76, {char = "punk_bear", script = dance("headbang", 0.5)}},
  })
end

moment("greeting", 3.2, {char = "bear", script = function(t, b, e) if b:at(t, 0.4) then e.opened, e.greeted = true, 0 end end})
moment("playback", 4.3, {char = "dog", script = function(t, b, e, i)
  i.playing, i.db, e.busy = true, music(t), true
  b.motion.startle_cool = 5   -- already used to it
end})
moment("recording", 7.6, {char = "punk_fox", script = function(t, b, e)
  e.recording = t > 0.4 and t < 4.2
  if b:at(t, 4.2) then e.recorded = 30 end
end})
moment("render", 7.2, {char = "gear_frog", script = function(t, b, e)
  if b:at(t, -0.9) then b.brain.render_t = b.now - 25 end   -- long enough for the dots
  e.rendering = t < 2.6
  if b:at(t, 2.6) then e.rendered = 30 end
end})
moment("saving", 2.8, {char = "cat", script = function(t, b, e) if b:at(t, 0.4) then e.saved = true end end})
moment("editing", 5.6, {char = "rabbit", script = function(t, b, e)   -- takes out the keyboard, then mashes away
  if b:at(t, 0.4) then for _ = 1, 20 do b.brain:update(b.now, {edited = true}) end; b.brain.sweat_t = b.now + 2.6 end
  e.edited = t > 0.4 and t % 0.3 < b.dt
end})
moment("renaming", 7, {char = "plush_beaver", script = function(t, b, e) e.tool = t > 0.3 and t < 6.2 and "notes" or nil end})
moment("searching", 6.4, {char = "fox", script = function(t, b, e) e.tool = t > 0.3 and t < 5.6 and "search" or nil end})
moment("boxing", 5.6, {char = "plush_redpanda", script = function(t, b, e) e.tool = t > 0.3 and t < 4.9 and "box" or nil end})
moment("painting", 9, {char = "penguin", script = function(t, b, e) e.tool = t > 0.3 and t < 8.3 and "paint" or nil end})
moment("splitting", 6, {char = "otter", script = function(t, b, e) e.tool = t > 0.3 and t < 5.3 and "split" or nil end})
moment("focus", 9.6, {char = "bear", script = function(t, b, e, i)   -- a very short round, and the break
  if b:at(t, 0.4) or b:at(t, 7) then b.motion:flip() end
  if b:at(t, 4.4) then e.bell = "focus" end
  e.settling = t > 0.4 and t < 4.1
  i.glass = t > 0.2 and t < 9.1 and {sand = t < 4.4 and math.max(0, t - 1.5) / 2.9 or t < 7 and 1 or math.max(0, t - 8) / 5, calm = t > 6.8} or nil
end})
moment("markers", 8.6, {char = "cat", room = 30, script = function(t, b, e)
  if b:at(t, 0.4) or b:at(t, 2.8) then e.marked = "marker" elseif b:at(t, 2.2) then e.marked = "region" end
end})
moment("dozing", 8.4, {char = "plush_cat", script = function(t, b, e) e.asleep = t > 0.2 and t < 5; e.woke = b:at(t, 5) end})
moment("break", 7.2, {char = "gear_bear", script = function(t, b, e) e.due = b:at(t, 0.5) end})
moment("late", 8, {char = "plush_rabbit", script = function(t, b, e, i)
  i.sleepy, i.cap, e.stage = 0.8, true, 3
  b.brain.rub_t = 1e9
  if t < 0.4 then b.brain.nod_t = b.now + 1e6 elseif b:at(t, 0.4) then b.brain.nod_t = b.now end
end})
moment("goodnight", 5, {char = "plush_bear", script = function(t, b, e, i)
  i.tuck, e.hands = t > 0.4, t > 0.4
  b.hold = t > 1.4 and "zzz" or nil
end})
moment("petting", 3.6, {char = "shark", script = function(t, b)
  local f = b.c.face
  local near = math.min(1, math.max(0, (t + 0.1) / 0.7)) * math.min(1, math.max(0, (3.5 - t) / 0.6))
  b.cursor = {f[1] + 18 + (1 - near) * 110, f[2] - 34 + (1 - near) * 60}
  if b:at(t, 0.9) or b:at(t, 1.6) then b.motion:petted(); b.expressions:hearts(b.c.hearts.spread, b.c.hearts.y) end
end})
-- where: see touch in Characters.lua. x, y: where the cursor goes; times: clicks
local function petting(name, char, where, x, y, times, ...)
  local hearts = {...}
  moment("petting-" .. name, 4, {char = char, script = function(t, b)
    local near = math.min(1, math.max(0, (t + 0.1) / 0.7)) * math.min(1, math.max(0, (3.9 - t) / 0.6))
    b.cursor = {x + (1 - near) * 110, y + (1 - near) * 60}
    for _, at in ipairs(times) do
      if b:at(t, at) then b.motion:petted(where); b.expressions:hearts(hearts[1], b.c.hearts.y, table.unpack(hearts, 2)) end
    end
  end})
end
petting("belly", "bear", "belly", 12, -40, {0.8, 1.2, 1.6, 2}, 45)
petting("ear", "plush_fox", "ear_r", 40, -172, {0.8, 1.7}, 18, 38)
petting("nose", "gear_cat", "nose", 2, -114, {0.9}, 8, 0, 1, 0.8)
petting("feet", "plush_raccoon", "foot_r", 52, -12, {0.8, 1.2, 1.6, 2}, 45)
petting("tail", "dog", "tail", 72, -44, {0.8, 1.6, 2}, 45, 0, 3, 0.4)
moment("swipe", 4.4, {char = "cat", script = function(t, b, e, i)   -- the cursor wiggles beside it
  local near = math.min(1, math.max(0, (t + 0.1) / 0.6)) * math.min(1, math.max(0, (4.3 - t) / 0.6))
  local hit = math.max(0, 1 - math.abs(t - 2.02) / 0.12) + math.max(0, 1 - math.abs(t - 2.42) / 0.12)   -- knocked about a little
  b.cursor = {88 + (1 - near) * 60 + math.sin(t * 9) * 8 + hit * 8, -100 + math.sin(t * 6) * 10 + hit * 10}
  if b:at(t, 1.4) then b.motion:play("swipe") end
end})
moment("highfive", 7, {char = "plush_dog", fives = true, script = function(t, b, e)   -- the end of the dance, then smack
  if b:at(t, 0.3) then e.rendered = 30 end
  local u = b.c.hands.up
  local near = math.min(1, math.max(0, (t - 4.2) / 0.7)) * math.min(1, math.max(0, (6.8 - t) / 0.5))
  b.cursor = {u[3] + 4 + (1 - near) * 70, u[4] - 4 + (1 - near) * 90}
  if b:at(t, 5.1) then b.brain:fived(); b.motion:play("five"); b.expressions:smack(u[3] + 6, u[4] - 2) end
end})
moment("dragging", 4.4, {char = "frog", room = 150, script = function(t, b, e, i)
  local held = t > 0.5 and t < 3.2
  local n = math.min(1, math.max(0, (t - 0.5) / 2.7))
  local up = math.sin(n * math.pi) ^ 0.6
  local x = math.sin(n * math.pi * 3) * 62 * math.sin(n * math.pi)
  i.dragging, e.hands = held, held
  i.drag_vx = held and (x - (b.last_x or x)) / b.dt or 0
  b.last_x, b.x, b.y = x, x, held and -62 * up or 0
  local f = b.c.face
  b.cursor = {f[1] + 8, f[2] - 24}
end})
moment("wearing", 6, {char = "gear_cat", worn = {head = "propeller", eyes = "vu_glasses", back = "jetpack", hand = "sticks"}, room = 30, script = function(t, b, e, i)
  i.playing, i.db = t < 3.6, music(t)
  b.motion.startle_cool = 5
  if b:at(t, 3.9) then b.motion:play("cheer") end
end})
moment("present", 6.4, {char = "plush_dog", script = function(t, b, e)
  e.present = t < 2.6
  b.cursor = {40 + math.max(0, 1 - (t + 0.2) / 2) * 60, -44}
  if t > 4 then b.cursor = nil end
  if b:at(t, 2.6) then b:wear("rainbow"); b:throw_confetti(); b.motion:play("cheer") end
end})

-- Playing along, and the mixer and plugins
local function ramp(t, a, b) return math.min(1, math.max(0, (t - a) / (b - a))) end
local TUNE = {{60, 64, 67}, {62}, {64}, {65, 69}, {67}, {65}, {64, 67}, {62}, {60, 64, 67}, {67}, {72}, {71}, {69, 72}, {67}, {65}, {64}}
moment("keys", 6, {char = "plush_cat", script = function(t, b, e, i)
  local n = math.floor(t / 0.22)
  if t > 0.3 and t < 4.6 and b:at(t, n * 0.22) then
    i.keys = TUNE[n % #TUNE + 1]
    e.notes = #i.keys
  end
end})
moment("groove", 4.3, {char = "gear_dog", script = function(t, b, e, i)
  i.playing, i.db, i.beat, e.busy = true, music(t), t * 112 / 60, true
  b.motion.startle_cool = 5
end})
moment("panning", 5, {char = "fox", script = function(t, b, e, i)
  if t > 0.4 and t < 4 then i.pan = math.sin((t - 0.4) / 3.6 * math.pi * 2) * math.min(1, (t - 0.4) * 1.5) end
end})
moment("width", 6, {char = "punk_rabbit", script = function(t, b, e, i)
  if t > 0.4 and t < 5.2 then   -- wide, then mono, then flipped, then back
    local k = (t - 0.4) / 4.8
    i.width = k < 0.3 and 1 - ramp(k, 0.05, 0.3) or k < 0.6 and -ramp(k, 0.38, 0.55) or -1 + 2 * ramp(k, 0.68, 0.92)
  end
end})
moment("fader", 6.4, {char = "beaver", script = function(t, b, e, i)
  if t > 0.4 and t < 2 then i.fader = 12 * ramp(t, 0.4, 0.9) end
  if t > 2.8 and t < 5.6 then i.fader = -21 * ramp(t, 2.9, 5) end
end})
moment("knob", 5.6, {char = "gear_cat", room = 70, shift = 40, script = function(t, b, e, i)
  if t > 0.4 and t < 4.6 then
    local v = 0.5 + 0.4 * math.sin((t - 0.4) * 1.6)
    i.knob = {value = v, up = math.cos((t - 0.4) * 1.6) >= 0}
  end
end})
moment("zooming", 5.4, {char = "plush_owl", script = function(t, b, e, i)
  if t > 0.4 and t < 2.2 then i.zoom = 3 * ramp(t, 0.4, 1) end
  if t > 2.8 and t < 4.8 then i.zoom = -3 * ramp(t, 2.8, 3.4) end
end})
moment("polarity", 2.6, {char = "penguin", room = 40, script = function(t, b, e) e.phased = b:at(t, 0.4) end})
moment("muting", 2.8, {char = "punk_cat", script = function(t, b, e) e.muted = b:at(t, 0.4) end})
moment("soloing", 3.8, {char = "plush_bear", room = 30, script = function(t, b, e) e.soloed = b:at(t, 0.4) end})
moment("clipping", 3, {char = "pig", room = 40, script = function(t, b, e, i)
  i.playing, i.db = true, t > 0.4 and t < 0.9 and 1 or music(t)
  b.motion.startle_cool = 5
  e.clipped = b:at(t, 0.4)
end})

SIZE = 170
local DANCERS = {twirl = "bear", wave = "plush_frog", bow = "gear_dog", flex = "punk_shark", dab = "fox", doubledab = "plush_fox",
  disco = "punk_cat", floss = "gear_rabbit", headbang = "punk_bear", robot = "gear_fox", pirouette = "plush_rabbit", jetjump = "gear_owl",
  facepalm = "gear_bear", shrug = "raccoon", peekaboo = "koala", kiss = "pig", roof = "punk_frog", laugh = "plush_bear", guitar = "punk_fox", drums = "plush_cat",
  conductor = "penguin", dj = "gear_dog", armwave = "axolotl", backflip = "cat", micdrop = "punk_raccoon", bubble = "redpanda"}
for _, m in ipairs(Motion.EMOTES) do
  moment("emote-" .. m.id, m.length + 1, {char = DANCERS[m.id] or "bear", room = (m.id == "pirouette" or m.id == "backflip") and 20 or m.id == "jetjump" and 60 or 0,
    script = function(t, b) if b:at(t, 0.3) then b.motion:play(m.id) end end})
end

-- Still pictures ---------------------------------------------------------------
local function still(o)
  local b = new(o)
  for k = 1, 60 do b:step(k / 60, 1 / 60) end
  return b
end
local function label(x, y, text, size) svg[#svg + 1] = ('<text x="%.1f" y="%.1f" font-size="%g">%s</text>'):format(x, y, size or 14, text) end
local function grid(name, w, h, body)
  svg = {}
  D.begin(1)
  body()
  page(name, w, h, 1, {table.concat(svg)}, 0)
end

for _, family in ipairs({"Classic", "Softies", "Gearheads", "Punks"}) do
  local ids = {}
  for _, id in ipairs(Characters.order) do if Characters[id].family == family then ids[#ids + 1] = id end end
  grid("style-" .. family:lower(), 880, 240 * math.ceil(#ids / 4), function()
    for k, id in ipairs(ids) do
      local row = (k - 1) // 4
      local n = math.min(4, #ids - row * 4)   -- a short last row is centered
      local x, y = 440 + ((k - 1) % 4 - (n - 1) / 2) * 220, 200 + row * 240
      local c = Characters[id]
      still({char = id}):draw(x, y, 0.74)
      label(x, y + 30, c.name)
    end
  end)
end

grid("outfits", 880, 720, function()
  local LOOKS = {
    {"bear", {head = "halo", back = "wings"}}, {"punk_shark", {head = "horns", neck = "spikes", back = "devil_wings"}},
    {"plush_rabbit", {eyes = "stars", back = "butterfly"}}, {"gear_bear", {head = "crown", neck = "medal", back = "cape"}},
    {"cat", {eyes = "pixel_shades", neck = "bandana"}}, {"plush_dog", {head = "beanie", eyes = "round_glasses", neck = "scarf"}},
    {"gear_fox", {head = "party", eyes = "hearts", neck = "bowtie"}}, {"punk_beaver", {head = "cans", eyes = "shades"}},
    {"fox", {head = "wizard", neck = "pearls", hand = "wand"}}, {"gear_frog", {head = "pirate", hand = "saber"}},
    {"plush_bear", {head = "cone", neck = "pass", back = "backpack", hand = "boom"}}, {"punk_rabbit", {head = "cowboy", neck = "necktie", back = "guitar"}},
  }
  for k, l in ipairs(LOOKS) do
    still({char = l[1], worn = l[2]}):draw(110 + (k - 1) % 4 * 220, 215 + (k - 1) // 4 * 240, 0.74)
  end
end)

grid("holidays", 880, 480, function()
  local LOOKS = {
    {"plush_pig", {head = "boppers", neck = "locket", back = "cupid", hand = "roses"}}, {"frog", {head = "leprechaun", neck = "clover_beads", back = "rainbow", hand = "pot_of_gold"}},
    {"plush_dog", {head = "bunny_ears", hand = "egg_basket"}}, {"gear_bear", {head = "star_hat", back = "fireworks", hand = "sparkler"}},
    {"punk_cat", {head = "witch", neck = "candy_corn", back = "ghost", hand = "candy_pail"}}, {"fox", {head = "turkey", neck = "leaves", back = "turkey_tail", hand = "pie"}},
    {"gear_penguin", {eyes = "snow_glasses", neck = "scarf.blue", hand = "dreidel"}}, {"plush_bear", {head = "santa", neck = "lights", back = "sack", hand = "candy_cane"}},
  }
  for k, l in ipairs(LOOKS) do
    still({char = l[1], worn = l[2]}):draw(110 + (k - 1) % 4 * 220, 215 + (k - 1) // 4 * 240, 0.74)
  end
end)

grid("game-night", 880, 480, function()
  local LOOKS = {
    {"fox", {head = "spiky_hair", back = "big_sword"}}, {"plush_cat", {head = "sneak_band", neck = "memory_card", hand = "gamepad"}},
    {"gear_bear", {back = "save_crystal", hand = "key_sword"}}, {"punk_fox", {head = "straw_hat", hand = "katana"}},
    {"bear", {head = "red_braids", back = "glow_bow"}}, {"plush_owl", {head = "tricorne", neck = "desert_scarf", hand = "potion"}},
    {"gear_raccoon", {eyes = "thief_mask", back = "singing_blob", hand = "wrench"}}, {"dog", {head = "race_helmet", neck = "memory_card_green", hand = "monkey_net"}},
  }
  for k, l in ipairs(LOOKS) do
    still({char = l[1], worn = l[2]}):draw(110 + (k - 1) % 4 * 220, 215 + (k - 1) // 4 * 240, 0.74)
  end
end)

grid("golden", 880, 480, function()   -- all twelve
  local LOOKS = {
    {"fox", {head = "gold_crown", back = "gold_flag"}}, {"plush_cat", {eyes = "gold_shades", neck = "gold_floppy"}},
    {"gear_bear", {neck = "gold_bowtie", hand = "gold_hourglass"}}, {"punk_rabbit", {back = "gold_wings", hand = "gold_scissors"}},
    {"penguin", {neck = "gold_paw", hand = "gold_glove"}}, {"plush_dog", {head = "gold_cans", back = "gold_reels"}},
  }
  for k, l in ipairs(LOOKS) do
    still({char = l[1], worn = l[2]}):draw(440 + ((k - 1) % 3 - 1) * 240, 215 + (k - 1) // 3 * 240, 0.74)
  end
end)

-- rows: {{character, skin}, ...} each, centered
local function skins(name, scale, tall, rows)
  grid(name, 880, #rows * tall + 8, function()
    for row, list in ipairs(rows) do
      for k, l in ipairs(list) do
        local x, y = 440 + (k - (#list + 1) / 2) * 880 / #rows[1], row * tall - 28
        local b = still({char = l[1], skin = l[2]})
        assert(b.skin.id == l[2], l[1] .. " has no skin " .. l[2])
        b:draw(x, y, scale)
        label(x, y + 26, b.skin.name, 13)
      end
    end
  end)
end
skins("skins-special", 0.74, 240, {
  {{"fox", "gold"}, {"gear_cat", "chrome"}, {"plush_rabbit", "rosegold"}, {"punk_owl", "holo"}},
  {{"axolotl", "galaxy"}, {"gear_frog", "aurora"}, {"plush_dog", "sunset"}, {"punk_bear", "sundae"}},
  {{"koala", "patchwork"}, {"gear_penguin", "littlebot"}, {"plush_pig", "cow"}, {"punk_shark", "candy"}},
  {{"otter", "midnight"}, {"gear_beaver", "burlap"}, {"plush_redpanda", "rainbow"}, {"punk_cat", "spartan"}}})
skins("skins", 0.68, 240, {
  {{"bear", "panda"}, {"plush_cat", "calico"}, {"gear_shark", "tiger"}, {"punk_fox", "ember"}, {"dog", "dalmatian"}},
  {{"plush_rabbit", "strawberry"}, {"frog", "dart"}, {"punk_redpanda", "matcha"}, {"gear_beaver", "lumberjack"}, {"penguin", "watermelon"}},
  {{"plush_owl", "barn"}, {"pig", "porcelain"}, {"punk_raccoon", "blueberry"}, {"gear_axolotl", "lagoon"}, {"plush_koala", "eucalyptus"}}})
manifest:close()
