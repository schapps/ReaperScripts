-- @noindex
-- Where a character's tail is, for petting it. Runs the character's own tail drawing against a
-- stand-in for Draw.lua that keeps the outlines, so clicks always match the picture.

local sin, cos, pi, sqrt, max, min = math.sin, math.cos, math.pi, math.sqrt, math.max, math.min
local EASY = 5   -- how far off the tail still counts, in buddy units

local function tracer()
  local list, stack = {}, {}
  local m = {1, 0, 0, 1, 0, 0}
  local T = {list = list}
  -- r: half the line's width, for things that aren't filled
  local function keep(pts, r, filled)
    local k, out = sqrt(math.abs(m[1] * m[4] - m[2] * m[3])), {r = 0, filled = filled}
    out.r = r * k + EASY
    for i = 1, #pts, 2 do
      out[i], out[i + 1] = m[1] * pts[i] + m[3] * pts[i + 1] + m[5], m[2] * pts[i] + m[4] * pts[i + 1] + m[6]
    end
    list[#list + 1] = out
  end
  function T.push() stack[#stack + 1] = {table.unpack(m)} end
  function T.pop() m = table.remove(stack) end
  function T.translate(x, y) m[5], m[6] = m[5] + m[1] * x + m[3] * y, m[6] + m[2] * x + m[4] * y end
  function T.scale(x, y) m[1], m[2], m[3], m[4] = m[1] * x, m[2] * x, m[3] * y, m[4] * y end
  function T.rotate(r)
    local c, s = cos(r), sin(r)
    m[1], m[2], m[3], m[4] = m[1] * c + m[3] * s, m[2] * c + m[4] * s, m[3] * c - m[1] * s, m[4] * c - m[2] * s
  end
  function T.shape(pts) keep(pts, 0, true) end
  T.blob = T.shape
  function T.line(pts, _, w) keep(pts, (w or 2) / 2) end
  function T.ellipse(x, y, rx, ry)
    local pts = {}
    for i = 0, 11 do pts[#pts + 1] = x + cos(i / 6 * pi) * rx; pts[#pts + 1] = y + sin(i / 6 * pi) * ry end
    keep(pts, 0, true)
  end
  function T.curve(x0, y0, cx, cy, x1, y1, _, w)
    local pts = {}
    for i = 0, 8 do
      local t = i / 8; local u = 1 - t
      pts[#pts + 1] = u * u * x0 + 2 * u * t * cx + t * t * x1; pts[#pts + 1] = u * u * y0 + 2 * u * t * cy + t * t * y1
    end
    keep(pts, (w or 2) / 2)
  end
  function T.limb(x0, y0, cx, cy, x1, y1, r) T.curve(x0, y0, cx, cy, x1, y1, nil, r * 2) end
  function T.bezier() end   -- only fur marks inside the outline
  function T.mix(a) return a end
  function T.alpha(a) return a end
  return T
end

local STILL = setmetatable({}, {__index = function() return 0 end})   -- a pose with nothing going on

-- char.tail(D, c, p) draws just the tail, in the body's own space. half: how wide the body is
-- there. Returns nil for no tail, or one that's hidden behind the body.
local function trace(char)
  if not char.tail then return end
  local T = tracer()
  char.tail(T, char.colors(T, char.skins[1]), STILL)
  local box = {1e9, 1e9, -1e9, -1e9}
  for _, s in ipairs(T.list) do
    for i = 1, #s, 2 do
      box[1], box[2] = min(box[1], s[i] - s.r), min(box[2], s[i + 1] - s.r)
      box[3], box[4] = max(box[3], s[i] + s.r), max(box[4], s[i + 1] + s.r)
    end
  end
  if box[3] < char.half + 8 then return end
  T.list.box = box
  return T.list
end

local function on(s, x, y)
  local inside, n = false, #s
  for i = 1, s.filled and n or n - 2, 2 do
    local x0, y0, x1, y1 = s[i], s[i + 1], s[(i + 1) % n + 1], s[(i + 2) % n + 1]
    local dx, dy = x1 - x0, y1 - y0
    local t = max(0, min(1, ((x - x0) * dx + (y - y0) * dy) / max(1e-6, dx * dx + dy * dy)))
    if (x - x0 - dx * t) ^ 2 + (y - y0 - dy * t) ^ 2 < s.r ^ 2 then return true end
    if (y0 > y) ~= (y1 > y) and x < dx * (y - y0) / dy + x0 then inside = not inside end
  end
  return s.filled and inside
end

local M, known = {}, setmetatable({}, {__mode = "k"})

-- The outlines, or false. Worked out the first time they're needed.
function M.of(char)
  if known[char] == nil then known[char] = trace(char) or false end
  return known[char]
end

-- x, y: from the ground between its feet, as if it sat up straight
function M.hit(char, x, y)
  if x < char.half then return false end   -- the body is in front
  local list = M.of(char)
  local b = list and list.box
  if not b or x > b[3] or y < b[2] or y > b[4] then return false end
  for _, s in ipairs(list) do if on(s, x, y) then return true end end
  return false
end

return M
