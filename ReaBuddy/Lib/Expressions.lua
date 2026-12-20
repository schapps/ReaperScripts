-- @noindex
-- Small graphics around the buddy's head, like anime characters have: it doesn't talk.
-- Each is drawn in the character's own style: ink for the classics, stitched felt for
-- Softies, pixels for Gearheads, and spray paint for Punks.
--
-- To add one: its shape in ICONS, its pixels in PIXELS, and where it goes in E:draw.

local sin, cos, pi, max, min, floor, abs = math.sin, math.cos, math.pi, math.max, math.min, math.floor, math.abs

local INK, CREAM = 0x3A2A30FF, 0xFFF9EBFF
local GOLD, PINK, RED, BLUE, VIOLET = 0xFFD257FF, 0xFF7C93FF, 0xFF6B5EFF, 0x7CC8F5FF, 0xB9A6FFFF

-- How long each one shows, in seconds. The others stay while E.hold names them.
local LENGTH = {sparkles = 2.2, hearts = 1.6, surprise = 1.1, question = 2, star = 1.9, sweat = 1.6, dots = 3, zzz = 3, tea = 6, clipped = 1.4}

-- Shapes, about 36 units across around 0,0 --------------------------------------------------
-- {"blob", points, color}, {"line", width, points, color} or {"curve", width, six numbers, color}

local function star_points(n, outer, inner, turn)
  local pts = {}
  for i = 0, n * 2 - 1 do
    local a, r = (turn or 0) - pi / 2 + i * pi / n, i % 2 == 0 and outer or inner
    pts[#pts + 1], pts[#pts + 2] = cos(a) * r, sin(a) * r
  end
  return pts
end
local function oval(x, y, rx, ry)
  local pts = {}
  for i = 0, 7 do pts[#pts + 1] = x + cos(i / 8 * 2 * pi) * rx; pts[#pts + 1] = y + sin(i / 8 * 2 * pi) * ry end
  return pts
end

local ICONS = {
  sparkle  = {{"blob", star_points(4, 18, 6.5), GOLD}},
  heart    = {{"blob", {0, -5, 7, -12, 15, -7, 12, 4, 0, 14, -12, 4, -15, -7, -7, -12}, PINK}},
  star     = {{"blob", star_points(5, 19, 9.5), GOLD}},
  surprise = {{"blob", {-5, -20, 0, -22, 5, -20, 3.4, 1, 0, 4, -3.4, 1}, RED}, {"blob", oval(0, 14, 4.6, 4.6), RED}},
  question = {{"curve", 7, {-9, -11, -7, -21, 1, -20}, BLUE}, {"curve", 7, {1, -20, 11, -18, 8, -9}, BLUE},
              {"curve", 7, {8, -9, 5, -3, 0, 2}, BLUE}, {"blob", oval(0, 14, 4.6, 4.6), BLUE}},
  sweat    = {{"blob", {0, -15, 5, -5, 9, 4, 6, 11, 0, 13, -6, 11, -9, 4, -5, -5}, BLUE}},
  z        = {{"line", 5.5, {-9, -9, 9, -9, -9, 9, 9, 9}, VIOLET}},
  bubble   = {{"blob", {-24, -8, -12, -15, 0, -16, 12, -15, 24, -8, 24, 6, 12, 13, 0, 14, -12, 13, -24, 6}, CREAM}},
  note     = {{"line", 4, {5, 9, 5, -15}, VIOLET}, {"curve", 4, {5, -15, 10, -8, 14, -4}, VIOLET},
              {"blob", {-8, 7, -3, 4, 3, 4, 6, 7, 5, 12, 0, 15, -6, 15, -9, 11}, VIOLET}},
  tea      = {{"curve", 5, {13, -2, 25, 1, 11, 11}, CREAM}, {"blob", {-15, -5, 0, -6, 15, -5, 13, 7, 7, 15, -7, 15, -13, 7}, CREAM},
              {"blob", oval(0, -4.5, 13, 3.4), 0xC98B52FF}},
}
local SHINE = {sweat = {-3.5, 4, 2.2, 3.4}, star = {-5, -5, 3, 2.2}, heart = {-7, -5, 3, 2.4}}

-- Pixels: # main color, o second color
local PIXELS = {
  sparkle  = {"...#...", "...#...", "..###..", "#######", "..###..", "...#...", "...#..."},
  heart    = {".##.##.", "#######", "#######", ".#####.", "..###..", "...#..."},
  star     = {"....#....", "...###...", "...###...", "#########", ".#######.", "..#####..", ".###.###.", ".#.....#."},
  surprise = {"##", "##", "##", "##", "##", "..", "##", "##"},
  question = {".####.", "##..##", "....##", "...##.", "..##..", "......", "..##..", "..##.."},
  sweat    = {"...#...", "..###..", "..###..", ".#####.", ".#o###.", ".#oo##.", "..###.."},
  z        = {"#####", "...#.", "..#..", ".#...", "#####"},
  note     = {"...#.", "...##", "...#.#", "...#..", ".###..", "####..", ".##..."},
  tea      = {"..o..o..", ".o..o...", "........", "#######.", "#######.##", "#######..#", "#######.##", "#######.", ".#####.."},
}
local PIXEL_COLOR = {sparkle = {0xFFE27AFF}, heart = {0xFF8FA3FF}, star = {0xFFD84DFF}, surprise = {0xFF7B5EFF}, question = {0x7FE3FFFF},
                     sweat = {0x7FC9FFFF, 0xFFFFFFFF}, z = {0xC6B4FFFF}, note = {0xC6B4FFFF}, tea = {0xFFF3D6FF, 0x9FB4C4FF}}
local DARK, SIGN = 0x14202AFF, 0x2B343CFF
local CELL = 4

for id, rows in pairs(PIXELS) do   -- rows -> runs of {x, y, length, color}
  local w, runs = 0, {}
  for _, r in ipairs(rows) do w = max(w, #r) end
  for y, r in ipairs(rows) do
    local x = 1
    while x <= #r do
      local ch = r:sub(x, x)
      local n = #r:match("^" .. (ch == "." and "%." or ch) .. "+", x)
      if ch ~= "." then runs[#runs + 1] = {x - 1 - w / 2, y - 1 - #rows / 2, n, ch == "o" and 2 or 1} end
      x = x + n
    end
  end
  PIXELS[id] = {runs = runs, w = w, h = #rows}
end

local function rect(D, x, y, w, h, col) D.shape({x, y, x + w, y, x + w, y + h, x, y + h}, col) end

local function draw_pixels(D, id, on_sign)
  local px, col = PIXELS[id], PIXEL_COLOR[id]
  if on_sign then
    local w, h = px.w * CELL / 2 + 8, px.h * CELL / 2 + 8
    D.shape({-w + 5, -h, w - 5, -h, w, -h + 5, w, h - 5, w - 5, h, -w + 5, h, -w, h - 5, -w, -h + 5}, DARK, 0x7A858DFF, 2.6)
  else
    for _, r in ipairs(px.runs) do rect(D, r[1] * CELL - 2, r[2] * CELL - 2, r[3] * CELL + 4, CELL + 4, SIGN) end
  end
  for _, r in ipairs(px.runs) do rect(D, r[1] * CELL, r[2] * CELL, r[3] * CELL, CELL + 0.2, col[r[4]] or col[1]) end
end

local function stroke(D, part, grow, col)
  if part[1] == "blob" then D.blob(part[2], nil, col, grow)
  elseif part[1] == "line" then
    local p = part[3]
    D.line(p, col, part[2] + grow)
    D.ellipse(p[1], p[2], (part[2] + grow) / 2, (part[2] + grow) / 2, col)
    D.ellipse(p[#p - 1], p[#p], (part[2] + grow) / 2, (part[2] + grow) / 2, col)
  else local p = part[3]; D.curve(p[1], p[2], p[3], p[4], p[5], p[6], col, part[2] + grow) end
end

local function fill(D, part)
  if part[1] == "blob" then D.blob(part[2], part[3]) else stroke(D, part, 0, part[4]) end
end

-- One icon around 0,0. family: of the character, c: its colors
local function icon(D, id, family, c)
  if family == "Gearheads" then return draw_pixels(D, id, id == "star" or id == "surprise" or id == "question" or id == "tea") end
  local parts = ICONS[id]
  local thin = id == "sparkle" and 0.6 or 1   -- small, so less ink
  if family == "Punks" then
    for _, part in ipairs(parts) do stroke(D, part, 15 * thin, c.halo) end
    for _, part in ipairs(parts) do stroke(D, part, 8 * thin, 0x15111CFF) end
  elseif family == "Softies" then
    for _, part in ipairs(parts) do stroke(D, part, 5, D.mix(part[#part], 0x5A2E3AFF, 0.45)) end
  else
    for _, part in ipairs(parts) do stroke(D, part, 5 * thin, INK) end
  end
  for _, part in ipairs(parts) do fill(D, part) end
  if family == "Softies" then   -- a running stitch just inside the edge
    for _, part in ipairs(parts) do
      local p, thread = part[2], D.mix(part[#part], 0xFFFFFFFF, 0.6)
      if part[1] == "blob" and #p >= 14 and id ~= "tea" then
        for k = 1, #p, 2 do
          local x, y, x2, y2 = p[k], p[k + 1], p[k + 2] or p[1], p[k + 3] or p[2]
          D.line({(x + (x2 - x) * 0.2) * 0.72, (y + (y2 - y) * 0.2) * 0.72, (x + (x2 - x) * 0.75) * 0.72, (y + (y2 - y) * 0.75) * 0.72}, thread, 1.5)
        end
      end
    end
  elseif SHINE[id] then
    local s = SHINE[id]
    D.ellipse(s[1], s[2], s[3], s[4], 0xFFFFFFC0)
  end
end

-- Showing them ------------------------------------------------------------------------------

local E = {IDS = {"sparkles", "hearts", "surprise", "question", "star", "sweat", "dots", "zzz", "tea", "clipped"}}
E.__index = E

function E.new() return setmetatable({bits = {}}, E) end

-- Shows one for a moment. Only one at a time, besides the hearts from petting.
function E:show(id)
  if not LENGTH[id] then return end
  self.id, self.t = id, 0
end

function E:clear() self.id = nil end

-- A few hearts floating up. spread, y: where they start. x: the middle, count: how many,
-- wait: seconds before the first; all optional
function E:hearts(spread, y, x, count, wait)
  for _ = 1, count or 3 do
    self.bits[#self.bits + 1] = {x = (x or 0) + math.random(-floor(spread), floor(spread)), y = y - math.random(0, 15), t = -(wait or 0) - math.random() * 0.35,
                                 r = 0.34 + math.random() * 0.24, sway = math.random() * 6}
  end
end

-- A music note floating up, from x, y
function E:note(x, y)
  self.bits[#self.bits + 1] = {x = x, y = y, t = 0, r = 0.42 + math.random() * 0.2, sway = math.random() * 6, icon = "note"}
end

-- Sparkles flying out from x, y, for a high five
function E:smack(x, y)
  for k = 1, 6 do
    local a = k / 6 * 2 * pi + 0.3
    self.bits[#self.bits + 1] = {x = x, y = y, t = 0.35, r = 0.5, sway = 0, icon = "sparkle", dx = cos(a) * 44, dy = sin(a) * 44}
  end
end

-- hold: one to keep showing while nothing else is, or nil
function E:update(dt, hold)
  if self.id then
    self.t = self.t + dt
    if self.t >= LENGTH[self.id] then self.id = nil end
  end
  if hold ~= self.holding then
    if hold then self.holding, self.hold_t = hold, 0
    else   -- shrinks away
      self.out_t = (self.out_t or 0) + dt
      if self.out_t > 0.2 then self.holding, self.out_t = nil, nil end
    end
  else self.out_t = nil end
  if self.holding then self.hold_t = self.hold_t + dt end
  for k = #self.bits, 1, -1 do
    local h = self.bits[k]
    h.t = h.t + dt
    if h.t >= 1.4 then table.remove(self.bits, k) end
  end
end

function E:active() return self.id ~= nil or self.holding ~= nil or #self.bits > 0 end

-- 0 -> 1 with a little bounce, and back to 0 at the end
local function pop(t, left)
  if left < 0.18 then return max(0, left / 0.18) end
  if t <= 0 then return 0 end
  if t > 0.45 then return 1 end
  return 1 + cos(t * 14) * -math.exp(-t * 9)
end

local SPARKLES = {{-70, -44, 1, 0}, {68, -52, 1.15, 0.18}, {80, -4, 0.7, 0.42}, {-80, 6, 0.75, 0.55}, {-40, -80, 0.65, 0.7}, {44, -88, 0.6, 0.3}}

-- char: the character, p: its pose, c: its colors. hat: something tall is on its head.
-- quiet: leave out the one over the head, because there's text there.
function E:draw(D, char, p, c, hat, quiet)
  local family = char.family
  for _, h in ipairs(self.bits) do
    local n = h.t / 1.4
    if n > 0 then
      D.push()
      if h.dx then   -- flies out, and slows down
        local out = 1 - (1 - min(1, (n - 0.25) / 0.75)) ^ 3
        D.translate(h.x + h.dx * out, h.y + h.dy * out)
      else D.translate(h.x + sin(h.t * 3 + h.sway) * 5, h.y - n * 38) end
      D.scale(h.r * min(1, n * 6, (1 - n) * 4))
      icon(D, h.icon or "heart", family, c)
      D.pop()
    end
  end

  local id, t, left = self.id, self.t, nil
  if id then left = LENGTH[id] - t
  elseif self.holding then id, t, left = self.holding, self.hold_t, self.out_t and 0.18 - self.out_t or 9
  else return end

  local fx, fy = p.x + p.head_x + char.face[1], char.face[2] + p.y
  -- Over the head, or beside a hat, and never past the top of the window
  local top = char.ground - char.height
  local x, y = p.x + p.head_x + (hat and 56 or 0), max(top + 27, char.top - 22 + p.y * 0.6 + (hat and 18 or 0))
  local grow = pop(t, left)
  D.push()
  if id == "sparkles" then
    for _, s in ipairs(SPARKLES) do
      local at = (t - s[4]) % 1.1
      local k = t > s[4] and sin(min(1, at / 0.8) * pi) or 0
      if k > 0.02 then
        D.push()
        D.translate(fx + s[1], max(top + 16, fy + s[2]))
        D.scale(s[3] * k * min(1, left * 4))
        icon(D, "sparkle", family, c)
        D.pop()
      end
    end
  elseif id == "hearts" then
    for q = -1, 1 do
      D.push(); D.translate(x + q * 25, y + abs(q) * 9 - sin(t * 4 + q) * 2); D.rotate(q * 0.25); D.scale(grow * (q == 0 and 0.95 or 0.65)); icon(D, "heart", family, c); D.pop()
    end
  elseif id == "sweat" then   -- slides down beside the forehead
    D.translate(fx + 56, fy - 32 + min(1, t / 1.2) * 16)
    D.scale(grow * 0.9)
    icon(D, "sweat", family, c)
  elseif id == "zzz" then
    for i = 0, 2 do   -- drifting up and away, each bigger than the last
      local n = (t * 0.36 + i / 3) % 1
      D.push()
      D.translate(fx + 46 + n * 34 + sin(n * 7) * 3, max(top + 14, fy - 34 - n * 62))
      D.rotate(0.12 * sin(n * 6))
      D.scale((0.5 + n * 0.75) * min(1, n * 6, (1 - n) * 5, t * 3 + (i == 0 and 0 or 0)) * min(1, left * 5))
      icon(D, "z", family, c)
      D.pop()
    end
  elseif id == "dots" then
    if not quiet then
      D.translate(x, y + 2)
      D.scale(grow)
      if family == "Gearheads" then D.shape({-21, -12, 21, -12, 26, -7, 26, 7, 21, 12, -21, 12, -26, 7, -26, -7}, DARK, 0x7A858DFF, 2.6)
      else icon(D, "bubble", family, c) end
      for q = -1, 1 do   -- one after the other, then all again
        local lit = floor(t * 2) % 4 > q + 1
        local dot = family == "Gearheads" and (lit and 0x7FE3FFFF or 0x3A4A55FF) or family == "Punks" and (lit and 0x15111CFF or 0xD9D0C0FF)
          or (lit and 0x6B5660FF or 0xE3D6C6FF)
        if family == "Gearheads" then rect(D, q * 14 - 4, -4, 8, 8, dot) else D.ellipse(q * 13, -1, 4.4, 4.4, dot) end
      end
    end
  elseif not quiet then
    local big = id == "clipped"   -- the master clipped: a big red "!", shaking
    D.translate(x, big and max(y - 8, top + 40) or y)
    if big then D.rotate(0.1 + sin(t * 40) * 0.09 * max(0.3, 1 - t)); D.scale(1.6); id = "surprise"
    elseif id == "surprise" then D.rotate(0.1 + sin(t * 40) * 0.07 * max(0, 1 - t * 2))
    elseif id == "question" then D.rotate(sin(t * 4) * 0.12)
    elseif id == "star" then D.rotate((1 - min(1, t * 2.5)) * -2 + sin(t * 3) * 0.08) end
    D.scale(grow * (hat and 0.85 or 1))
    icon(D, id, family, c)
    if id == "tea" and family ~= "Gearheads" then   -- steam
      for q = -1, 1, 2 do
        local s = sin(t * 3 + q) * 3
        D.bezier(q * 5, -11, q * 5 + s, -15, q * 5 - s, -19, q * 5 + s * 0.6, -23, family == "Punks" and c.halo or 0xFFFFFFD0, 2.6)
      end
    end
  end
  D.pop()
end

return E
