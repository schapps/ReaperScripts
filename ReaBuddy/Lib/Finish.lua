-- @noindex
-- Finishes: fills that aren't one flat color. Each is stood for by an ordinary color number,
-- so a skin can use one anywhere it would use a color, and mixing with it gives the flat
-- color underneath. Draw.lua paints the finish wherever that exact number is used as a fill.
--
--   F.metal{color, light, dark}   each part rounded from light to dark, with streaks of
--                              reflected light that slide as the buddy looks around
--   F.foil{color, stops}       bands of color across each part, which slide too.
--                              stops = {{0..1, color}, ...} from the top
--   F.gradient{color, stops}   one gradient over the whole figure. stops from its top to the ground
--   F.pattern{color, marks}    marks stay put on each part and are cut off at its edges.
--                              color can be a gradient, and limb = color puts bars on the limbs
--   F.spot, F.poly             marks, in the part's own units: the head is around 0,0 (about 120 x
--                              100), and the body stands on it (y from -95 to 0). So below y = 2 is
--                              only on the head and above y = -52 only on the body
--
-- Characters.lua sets this up around drawing a character, so nothing else is affected.

local F = {list = {}, shine = 0}
local list = F.list
local cos, sin, pi, min, max, sqrt = math.cos, math.sin, math.pi, math.min, math.max, math.sqrt

local function register(color, finish)
  repeat color = color + (color & 0xFF00 < 0xFF00 and 0x100 or -0x1500) until not list[color]   -- a shade off, so no plain color matches
  finish.color = color
  list[color] = finish
  return color
end

local function mix(a, b, t)
  local out = 0
  for s = 0, 24, 8 do
    local x, y = (a >> s) & 0xFF, (b >> s) & 0xFF
    out = out | math.floor(x + (y - x) * t + 0.5) << s
  end
  return out
end

function F.foil(o)
  return register(o[1], {foil = o[2], slant = o.slant or 0.7, hi = mix(o[1], 0xFFFFFFFF, 0.6), low = mix(o[1], 0x2A1430FF, 0.12), glint = true})
end

function F.metal(o)
  local color, light, dark = o[1], o[2], o[3]
  return register(color, {foil = {{0, light}, {0.1, mix(light, color, 0.35)}, {0.22, mix(light, color, 0.7)}, {0.36, color}, {0.56, mix(color, dark, 0.4)}, {0.72, mix(color, dark, 0.8)}, {0.87, mix(color, dark, 0.45)}, {0.95, mix(color, light, 0.3)}},
    slant = 0.12, hi = light, low = dark, streaks = o.streak or 0xFFFFFF78, still = true, glint = not o.plain})
end

local TALL, STEP = 196, 12
function F.gradient(o)
  local stops, bands = o[2], {}
  for i = 0, TALL // STEP do
    local t = (i + 0.5) * STEP / TALL
    local col = stops[#stops][2]
    for k = 2, #stops do
      local a, b = stops[k - 1], stops[k]
      if t <= b[1] then col = mix(a[2], b[2], max(0, (t - a[1]) / (b[1] - a[1]))); break end
    end
    bands[i + 1] = {i * STEP - TALL, col}
  end
  return register(o[1], {bands = bands})
end

local function mark(pts, color)
  local area, n = 0, #pts
  for i = 1, n, 2 do local j = (i + 1) % n + 1; area = area + pts[i] * pts[j + 1] - pts[j] * pts[i + 1] end
  if area < 0 then   -- clockwise
    local r = {}
    for i = n - 1, 1, -2 do r[#r + 1] = pts[i]; r[#r + 1] = pts[i + 1] end
    pts = r
  end
  local x0, y0, x1, y1 = 1e9, 1e9, -1e9, -1e9
  for i = 1, n, 2 do x0, x1, y0, y1 = min(x0, pts[i]), max(x1, pts[i]), min(y0, pts[i + 1]), max(y1, pts[i + 1]) end
  return {pts = pts, color = color, x0, y0, x1, y1}
end

-- An oval mark. turn: radians. wobble makes it less regular
function F.spot(x, y, rx, ry, color, turn, wobble)
  local pts, n, c, s = {}, max(rx, ry) > 9 and 14 or max(rx, ry) > 3 and 10 or 6, cos(turn or 0), sin(turn or 0)
  for i = 0, n - 1 do
    local a = i / n * 2 * pi
    local k = 1 + (wobble or 0) * sin(a * 2 + x)
    local px, py = cos(a) * rx * k, sin(a) * ry * k
    pts[#pts + 1] = x + px * c - py * s; pts[#pts + 1] = y + px * s + py * c
  end
  return mark(pts, color)
end
-- A mark from corner points. It has to be convex.
function F.poly(color, ...) return mark({...}, color) end

function F.pattern(o)
  local under = list[o[1]]
  return register(o[1], {marks = o[2], bands = under and under.bands, limb = o.limb})
end

-- Painting -------------------------------------------------------------------
-- The part of a polygon where a*x + b*y + c >= 0
local function cut(pts, a, b, c)
  local out, n = {}, #pts
  if n < 6 then return end
  local px, py = pts[n - 1], pts[n]
  local pd = a * px + b * py + c
  for i = 1, n, 2 do
    local x, y = pts[i], pts[i + 1]
    local d = a * x + b * y + c
    if (d >= 0) ~= (pd >= 0) then
      local t = pd / (pd - d)
      out[#out + 1] = px + (x - px) * t; out[#out + 1] = py + (y - py) * t
    end
    if d >= 0 then out[#out + 1] = x; out[#out + 1] = y end
    px, py, pd = x, y, d
  end
  if #out >= 6 then return out end
end

local function inside(pts, x, y)
  local r, n = false, #pts
  local px, py = pts[n - 1], pts[n]
  for i = 1, n, 2 do
    local qx, qy = pts[i], pts[i + 1]
    if (qy > y) ~= (py > y) and x < (px - qx) * (y - qy) / (py - qy) + qx then r = not r end
    px, py = qx, qy
  end
  return r
end

local function bounds(pts)
  local x0, y0, x1, y1 = 1e9, 1e9, -1e9, -1e9
  for i = 1, #pts, 2 do x0, x1, y0, y1 = min(x0, pts[i]), max(x1, pts[i]), min(y0, pts[i + 1]), max(y1, pts[i + 1]) end
  return x0, y0, x1, y1
end

-- Where the figure stands. m: the transform now; x, y: the ground under it
local ground, size = 0, 1
function F.stand(m, x, y)
  ground, size = m[2] * x + m[4] * y + m[6], max(0.01, sqrt(math.abs(m[1] * m[4] - m[2] * m[3])))
end

-- Fills a polygon with bands across it, where a*x + b*y + c grows downward. at(i): where band i
-- starts, or nil after the last. Each reaches a little under the next, so no gap shows.
local function banded(D, pts, concave, a, b, c, first, at, color)
  local rest, i = pts, first
  while rest do
    local y = at(i + 1)
    local below = y and cut(rest, a, b, c - y)
    local part = below and cut(rest, -a, -b, y + 1 - c) or not below and rest
    if part then D.shape(part, color(i), nil, nil, concave) end
    rest, i = below, i + 1
  end
end

-- Fills a polygon. D.shape with a plain color does the actual drawing.
function F.fill(D, finish, pts, concave, m)
  local x0, y0, x1, y1 = bounds(pts)
  if finish.bands then
    local a, b, c = m[2] / size, m[4] / size, (m[6] - ground) / size   -- height in the figure, from a point
    local low, high = 1e9, -1e9
    for i = 1, #pts, 2 do
      local v = a * pts[i] + b * pts[i + 1] + c
      low, high = min(low, v), max(high, v)
    end
    local bands, first = finish.bands, 1
    while bands[first + 1] and bands[first + 1][1] <= low do first = first + 1 end
    banded(D, pts, concave, a, b, c, first,
      function(i) return bands[i] and bands[i][1] < high and bands[i][1] end, function(i) return bands[i][2] end)
  elseif finish.foil and min(x1 - x0, y1 - y0) > 15 then
    local s = finish.slant
    local low, high = 1e9, -1e9
    for i = 1, #pts, 2 do
      local v = s * pts[i] + pts[i + 1]
      low, high = min(low, v), max(high, v)
    end
    local stops, slide = finish.foil, finish.still and 0 or F.shine * 0.09
    banded(D, pts, concave, s, 1, 0, 1,
      function(i) return stops[i] and low + (high - low) * max(0, min(1, stops[i][1] + slide)) end, function(i) return stops[i][2] end)
    if finish.streaks and min(x1 - x0, y1 - y0) > 45 then
      local wide, tall = x1 - x0, y1 - y0
      for _, k in ipairs({{0.2, 0.15}, {0.4, 0.045}}) do   -- leaning, from top right to bottom left
        local at = x0 + tall * 0.25 + wide * (k[1] + F.shine * 0.12)   -- where it crosses the middle
        local c = at + (y0 + y1) / 2 * 0.5
        local bar = cut(pts, 1, 0.5, -c + wide * k[2] / 2)
        bar = bar and cut(bar, -1, -0.5, c + wide * k[2] / 2)
        if bar then D.shape(bar, finish.streaks, nil, nil, concave) end
      end
    end
    if finish.glint and x1 - x0 > 90 and y1 - y0 > 70 then
      local x, y = x0 + (x1 - x0) * 0.77, y0 + (y1 - y0) * 0.2
      D.shape({x, y - 11, x + 2.4, y - 2.4, x + 9, y, x + 2.4, y + 2.4, x, y + 11, x - 2.4, y + 2.4, x - 9, y, x - 2.4, y - 2.4}, 0xFFFFFFF0, nil, nil, true)
    end
  else D.shape(pts, finish.color & 0xFFFFFF00 | 0xFE, nil, nil, concave) end

  for _, k in ipairs(finish.marks or {}) do
    if k[1] < x1 and k[3] > x0 and k[2] < y1 and k[4] > y0 then
      local q, whole = k.pts, true
      for i = 1, #q, 2 do if not inside(pts, q[i], q[i + 1]) then whole = false; break end end
      if whole then D.shape(q, k.color)
      else
        local rest, n = pts, #q
        for i = 1, n, 2 do
          local j = (i + 1) % n + 1
          local dx, dy = q[j] - q[i], q[j + 1] - q[i + 1]
          rest = cut(rest, -dy, dx, dy * q[i] - dx * q[i + 1])
          if not rest then break end
        end
        if rest then D.shape(rest, k.color, nil, nil, true) end
      end
    end
  end
end

-- The color for the round ends of a thick line: bands there wouldn't line up with the line's.
function F.cap(color)
  local finish = list[color]
  return finish and finish.foil and color & 0xFFFFFF00 | 0xFE or color
end

-- Draws a thick line through points.
function F.stroke(D, finish, pts, w, m)
  local n = #pts
  if finish.bands then
    local a, b, c = m[2] / size, m[4] / size, (m[6] - ground) / size
    local function color(x, y) return finish.bands[max(1, min(#finish.bands, (a * x + b * y + c + TALL) // STEP + 1))][2] end
    local i = 1
    while i < n - 2 do
      local col, run = color(pts[i + 2], pts[i + 3]), {pts[i], pts[i + 1], pts[i + 2], pts[i + 3]}
      i = i + 2
      while i < n - 2 and color(pts[i + 2], pts[i + 3]) == col do
        run[#run + 1] = pts[i + 2]; run[#run + 1] = pts[i + 3]
        i = i + 2
      end
      if i < n - 2 then   -- under the next one, so a bend leaves no gap
        run[#run + 1] = pts[i] + (pts[i + 2] - pts[i]) * 0.5; run[#run + 1] = pts[i + 1] + (pts[i + 3] - pts[i + 1]) * 0.5
      end
      D.line(run, col, w)
    end
    return
  end
  D.line(pts, finish.color & 0xFFFFFF00 | 0xFE, w)
  local function side(amount)   -- the same line, moved toward the light
    local out = {}
    for i = 1, n, 2 do
      local a, b = max(1, i - 2), min(n - 1, i + 2)
      local dx, dy = pts[b] - pts[a], pts[b + 1] - pts[a + 1]
      local l = max(0.01, sqrt(dx * dx + dy * dy))
      local nx, ny = dy / l, -dx / l
      if nx * 0.6 + ny > 0 then nx, ny = -nx, -ny end
      out[i], out[i + 1] = pts[i] + nx * amount, pts[i + 1] + ny * amount
    end
    return out
  end
  if finish.foil then
    if w > 7 then D.line(side(-w * 0.33), finish.low, w * 0.3); D.line(side(w * 0.2), finish.hi, w * 0.24) end
  elseif finish.limb and w > 9 then
    local count = n // 2
    for _, t in ipairs({0.45, 0.62, 0.79}) do
      local i = math.floor(t * (count - 1)) * 2 + 1
      D.line({pts[i], pts[i + 1], pts[i + 2], pts[i + 3]}, finish.limb, w)
    end
  end
end

return F
