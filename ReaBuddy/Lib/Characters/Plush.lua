-- @noindex
-- Softies: plush toys. No outlines; the edge is short fur, with a few marks inside to
-- suggest the fabric. The face is tiny (bead eyes, stitched nose and mouth), so emotion
-- also comes from the body: ears droop, and the fur puffs up when startled.
-- A species supplies its name, skins, ears, muzzle and nose; see PlushBear.lua. Optional:
--   fluff, curls   its fabric: how tall the fur is and how many marks it has (1 = the bear)
--   tail = false   what's behind the body isn't a tail that can be petted
--   extra(kit)     returns {back, face}: draws behind the body, and on the head under the
--                  eyes. kit has piece, oval and mirrored to make fur, and draw to draw it
--   ear_out, ear_swing, ear_lift   lean of the ears, how far they drop when sleepy, and
--                  how far they move out when something gets its attention
--   mouth, mouth_width, teeth   a wide smile this high on the muzzle instead of the
--                  stitched one, and what's in it
--   cat_mouth, brows   a "w" mouth this wide, and thick eyebrows that always show
--   beak(D, c, open, smile)   instead of a muzzle, nose and mouth
--   chest(D, c, p)   on the tummy
--   masked         the eyes are on a dark mask (c.mask): eyelids match it, and closed eyes are light
--   light_face     the eyes are on a light patch, so the eyelids are light too
--   ears_front     ears hang in front of the head
--   hat_hides_ears  for a fin, which is in the middle where hats go
--   dark_ears, pad_ears   ear color, for skins that don't set one
--
-- A skin is one fur color, or different ones per part: parts = {ears, head, body, arms,
-- legs}, each a list of colors from the top (or shoulder) down. Parts left out use fur.
-- tummy colors the tummy, if it's not light.
--
-- The fur is generated once, when the character loads, as bumps on each piece's outline.
-- Arms are generated along a line and bent into place every frame, so their fur moves
-- with them.

local sin, cos, pi, max, min, floor = math.sin, math.cos, math.pi, math.max, math.min, math.floor

local THREAD, MOUTH, TONGUE = 0x33241FFF, 0x7A3B40FF, 0xE58E8CFF
local BUMP = {0, 0.8, 1, 0.8}   -- one curl of the edge, as heights
local PUFF = 1.15               -- how much taller the fur gets when fully puffed up

-- Own random numbers, so building fur never disturbs the ones Motion uses.
local function random_from(seed)
  return function(a, b)
    seed = (seed * 1103515245 + 12345) % 2147483648
    return a + (b - a) * seed / 2147483648
  end
end

-- Closed smooth curve through control points, as evenly spaced points, clockwise.
local function outline(c, spacing)
  local n, d = #c // 2, {}
  local function p(i) i = (i % n) * 2; return c[i + 1], c[i + 2] end
  for i = 0, n - 1 do
    local x0, y0 = p(i - 1); local x1, y1 = p(i)
    local x2, y2 = p(i + 1); local x3, y3 = p(i + 2)
    for s = 0, 15 do
      local t = s / 16; local t2, t3 = t * t, t * t * t
      d[#d + 1] = {0.5 * (2 * x1 + (x2 - x0) * t + (2 * x0 - 5 * x1 + 4 * x2 - x3) * t2 + (3 * x1 - x0 - 3 * x2 + x3) * t3),
                   0.5 * (2 * y1 + (y2 - y0) * t + (2 * y0 - 5 * y1 + 4 * y2 - y3) * t2 + (3 * y1 - y0 - 3 * y2 + y3) * t3)}
    end
  end
  local length, area = 0, 0
  for i = 1, #d do
    local a, b = d[i], d[i % #d + 1]
    length = length + math.sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2)
    area = area + a[1] * b[2] - b[1] * a[2]
  end
  if area < 0 then
    local r = {}
    for i = #d, 1, -1 do r[#r + 1] = d[i] end
    d = r
  end
  local count = max(6, floor(length / spacing + 0.5)) * #BUMP
  local out, step, walked, want = {}, length / count, 0, 0
  for i = 1, #d do
    local a, b = d[i], d[i % #d + 1]
    local l = math.sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2)
    while want < walked + l and #out < count do
      local t = (want - walked) / l
      out[#out + 1] = {a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t}
      want = want + step
    end
    walked = walked + l
  end
  -- Keep whole curls, whatever rounding did at the seam
  while #out % #BUMP ~= 0 do out[#out] = nil end
  return out
end

local function inside(pts, x, y)
  local r, j = false, #pts
  for i = 1, #pts do
    local a, b = pts[i], pts[j]
    if (a[2] > y) ~= (b[2] > y) and x < (b[1] - a[1]) * (y - a[2]) / (b[2] - a[2]) + a[1] then r = not r end
    j = i
  end
  return r
end

-- A curl: most of a small circle, open at the bottom right. Returned as Bezier points.
local CURL = 1.25 * pi
local CURL_PULL = 4 / 3 * math.tan(CURL / 4)
local function curl(x, y, r, turn)
  local a = turn + pi * 0.95
  local ca, sa, cb, sb = cos(a) * r, sin(a) * r, cos(a + CURL) * r, sin(a + CURL) * r
  local k = CURL_PULL
  return x + ca, y + sa, x + ca - sa * k, y + sa + ca * k, x + cb + sb * k, y + sb - cb * k, x + cb, y + sb
end

-- A piece of fur fabric from control points. marks: roughly how many curls inside.
local fluff = 1   -- fabric of the species being built: how tall its fur is
local function piece(control, seed, marks, spacing, height)
  local rnd = random_from(seed)
  local base = outline(control, spacing or 9)
  local n = #base
  local self = {n = n, base = {}, rise = {}, pts = {}, marks = {}, puff = nil}
  local h = 0
  for i = 1, n do
    local a, b = base[(i - 2) % n + 1], base[i % n + 1]
    local dx, dy = b[1] - a[1], b[2] - a[2]
    local l = math.max(0.001, math.sqrt(dx * dx + dy * dy))
    local k = (i - 1) % #BUMP + 1
    if k == 1 then h = (height or 2.6) * fluff * rnd(0.8, 1.2) end
    self.base[i * 2 - 1], self.base[i * 2] = base[i][1], base[i][2]
    self.rise[i * 2 - 1], self.rise[i * 2] = dy / l * h * BUMP[k], -dx / l * h * BUMP[k]
  end
  local x0, y0, x1, y1 = 1e9, 1e9, -1e9, -1e9
  for _, p in ipairs(base) do
    x0, x1, y0, y1 = min(x0, p[1]), max(x1, p[1]), min(y0, p[2]), max(y1, p[2])
  end
  for _ = 1, marks * 12 do
    if #self.marks >= marks then break end
    local x, y = rnd(x0, x1), rnd(y0, y1)
    local ok = inside(base, x, y)
    for _, m in ipairs(self.marks) do
      if (m.x - x) ^ 2 + (m.y - y) ^ 2 < 60 then ok = false end   -- not on top of each other
    end
    if ok then
      self.marks[#self.marks + 1] = {x = x, y = y, r = rnd(1.8, 2.7), turn = rnd(-0.4, 0.4),
        light = rnd(0, 1) > 0.3 + 0.5 * (y - y0) / (y1 - y0)}
    end
  end
  return self
end

-- An arm or leg, laid out along a line so it can be bent: each point is a distance along
-- (0..1), a side (-1..1) and, around the end, an angle.
local function limb_piece(seed, marks)
  local rnd = random_from(seed)
  local self = {spots = {}, marks = {}, pts = {}}
  local function bumps(count, at)
    for c = 0, count - 1 do
      local h = 2.6 * fluff * rnd(0.8, 1.2)
      for k = 1, #BUMP do self.spots[#self.spots + 1] = at((c + (k - 1) / #BUMP) / count, h * BUMP[k]) end
    end
  end
  bumps(6, function(t, h) return {t = t, side = -1, h = h} end)
  bumps(4, function(t, h) return {t = 1, cap = -pi / 2 + pi * t, h = h} end)
  bumps(6, function(t, h) return {t = 1 - t, side = 1, h = h} end)
  bumps(3, function(t, h) return {t = 0, cap = pi / 2 + pi * t, h = h} end)
  for i = 1, marks do
    self.marks[i] = {t = (i - 0.5) / marks + rnd(-0.05, 0.05), side = rnd(-0.6, 0.6), r = rnd(1.8, 2.6),
                     turn = rnd(-0.4, 0.4), light = rnd(0, 1) > 0.45}
  end
  return self
end

return function(species)
  -- Pieces, around their own origins
  local function mirrored(c)
    local full = {}
    for i = 1, #c do full[i] = c[i] end
    for i = #c - 1, 1, -2 do
      if c[i] ~= 0 then full[#full + 1] = -c[i]; full[#full + 1] = c[i + 1] end
    end
    return full
  end
  fluff = species.fluff or 1
  local curls = species.curls or 1   -- how many marks the fabric has
  local function marks(n) return floor(n * curls + 0.5) end
  local function oval(rx, ry)
    local c = {}
    for i = 0, 11 do c[#c + 1] = cos(i / 12 * 2 * pi) * rx; c[#c + 1] = sin(i / 12 * 2 * pi) * ry end
    return c
  end

  local body  = piece(mirrored{0, -96, 20, -92, 31, -70, 42, -38, 47, -16, 36, -2, 0, 1}, 11, marks(10))
  local tummy = piece({-14, -84, 0, -88, 14, -84, 24, -48, 26, -22, 0, -10, -26, -22, -24, -48}, 12, marks(9), 9, 2.2)
  local head  = piece(mirrored(species.head), 13, marks(26))
  local muzzle = piece(oval(species.muzzle[1], species.muzzle[2]), 14, marks(6), 7.5, 2)
  local ears = {[-1] = species.ear(piece, oval, 15, -1), [1] = species.ear(piece, oval, 16, 1)}
  local arms = {[-1] = limb_piece(17, marks(7)), [1] = limb_piece(18, marks(7))}
  local legs = {[-1] = limb_piece(19, marks(5)), [1] = limb_piece(20, marks(5))}

  local function draw_marks(D, list, light, dark)
    for _, m in ipairs(list) do
      local x0, y0, x1, y1, x2, y2, x3, y3 = curl(m.x, m.y, m.r, m.turn)
      D.bezier(x0, y0, x1, y1, x2, y2, x3, y3, m.light and light or dark, 1.5)
    end
  end

  -- Scalloped lower edge of a color band, so the fur of one color hangs over the next.
  -- Adds points from x0, y0 to x1, y1; dx, dy is the way it hangs.
  local function tufts(out, x0, y0, x1, y1, dx, dy)
    local n = max(2, floor(math.sqrt((x1 - x0) ^ 2 + (y1 - y0) ^ 2) / 8 + 0.5))
    for i = 0, n * 4 do
      local t, h = i / (n * 4), BUMP[i % 4 + 1] * 3.2
      out[#out + 1] = x0 + (x1 - x0) * t + dx * h
      out[#out + 1] = y0 + (y1 - y0) * t + dy * h
    end
  end

  -- The part of a piece above height y, as a polygon
  local function above(f, y)
    local n, first = f.n, nil
    for i = 1, n do
      if f.base[i * 2] < y and f.base[((i - 2) % n + 1) * 2] >= y then first = i; break end
    end
    if not first then return end
    local out, i = {}, first
    repeat
      out[#out + 1], out[#out + 2] = f.pts[i * 2 - 1], f.pts[i * 2]
      i = i % n + 1
    until f.base[i * 2] >= y or i == first
    tufts(out, out[#out - 1], y, out[1], y, 0, 1)
    return out
  end

  -- fill: a color, or a list of them from top to bottom
  local function draw_piece(D, f, puff, fill, light, dark)
    if f.puff ~= puff then
      f.puff, f.bands = puff, nil
      local k = 1 + puff * PUFF
      for i = 1, f.n * 2 do f.pts[i] = f.base[i] + f.rise[i] * k end
    end
    if type(fill) == "number" then D.shape(f.pts, fill, nil, nil, true)
    else
      local n = #fill
      if not f.bands or #f.bands ~= n - 1 then
        local top, bottom = 1e9, -1e9
        for i = 2, f.n * 2, 2 do top, bottom = min(top, f.base[i]), max(bottom, f.base[i]) end
        f.bands = {}
        for i = 1, n - 1 do f.bands[i] = above(f, top + (bottom - top) * i / n) end
      end
      D.shape(f.pts, fill[n], nil, nil, true)
      for i = n - 1, 1, -1 do D.shape(f.bands[i], fill[i], nil, nil, true) end
    end
    draw_marks(D, f.marks, light, dark)
  end

  local extra = species.extra and species.extra({piece = piece, oval = oval, mirrored = mirrored, draw = draw_piece}) or {}

  -- Bends a limb along a quadratic curve, with radius r0 -> r1.
  local function draw_limb(D, f, puff, x0, y0, cx, cy, x1, y1, r0, r1, c, fill)
    local k, pts = 1 + puff * PUFF, f.pts
    local function at(t)
      local u = 1 - t
      local dx, dy = u * (cx - x0) + t * (x1 - cx), u * (cy - y0) + t * (y1 - cy)
      return u * u * x0 + 2 * u * t * cx + t * t * x1, u * u * y0 + 2 * u * t * cy + t * t * y1,
             math.atan(dy, dx), r0 + (r1 - r0) * t
    end
    -- Fur on the inside of a bend would bunch into spikes, so it lies flatter there
    local turn = (cx - x0) * (y1 - cy) - (cy - y0) * (x1 - cx)
    local bend = min(1, math.abs(turn) / 250)
    local inner = turn > 0 and 1 or -1
    for i, s in ipairs(f.spots) do
      local x, y, a, r = at(s.t)
      r = r + s.h * (s.side == inner and 1 + (k - 1) * (1 - bend) - 0.6 * bend or k)
      a = s.cap and a + s.cap or a + s.side * pi / 2
      pts[i * 2 - 1], pts[i * 2] = x + cos(a) * r, y + sin(a) * r
    end
    if type(fill) == "number" then D.shape(pts, fill, c.edge, 2, true, true)
    else
      local n = #fill
      D.shape(pts, nil, c.edge, 3.4, nil, true)   -- under the colors, which hide it inside creases
      D.shape(pts, fill[n], nil, nil, true)
      for b = n - 1, 1, -1 do
        -- Everything from the shoulder to the cut: up one side, across, back down the other
        local cut, out = b / n, {}
        local x, y, a, r = at(cut)
        local nx, ny = -sin(a) * r, cos(a) * r
        local crossed = false
        for i, s in ipairs(f.spots) do
          if s.t < cut then out[#out + 1], out[#out + 2] = pts[i * 2 - 1], pts[i * 2]
          elseif not crossed then
            crossed = true
            tufts(out, x - nx, y - ny, x + nx, y + ny, cos(a), sin(a))
          end
        end
        D.shape(out, fill[b], nil, nil, true)
      end
    end
    for _, m in ipairs(f.marks) do
      local x, y, a, r = at(max(0.08, min(1, m.t)))
      local ax, ay, bx, by, ex, ey, fx, fy = curl(x - sin(a) * m.side * r, y + cos(a) * m.side * r, m.r, m.turn)
      D.bezier(ax, ay, bx, by, ex, ey, fx, fy, m.light and c.mark or c.dark, 1.5)
    end
  end

  local function draw_leg(D, c, p, side)
    D.push()
    D.translate(side * 28, -19)
    -- Sitting, the legs splay outward; picked up, they hang
    D.rotate(side * 1.05 * p.feet_drop + p.feet_swing + (side < 0 and p.foot_l or p.foot_r))
    draw_limb(D, legs[side], p.puff, 0, 0, side * 14, -7, side * 28, 6, 13, 16, c, c.legs)
    local x, y = side * 31, 7
    D.ellipse(x, y, 10.6, 11.8, c.pad)
    for i = 0, 8 do   -- stitching around the pad
      local a = i / 9 * 2 * pi
      D.line({x + cos(a) * 7.6, y + sin(a) * 8.6, x + cos(a + 0.38) * 7.6, y + sin(a + 0.38) * 8.6}, c.stitch, 1)
    end
    D.pop()
  end

  local function draw_arms(D, c, p, raised)
    for side = -1, 1, 2 do
      local x, y = p.hand_rx, p.hand_ry
      if side < 0 then x, y = p.hand_lx, p.hand_ly end
      if (y < -62 or side > 0 and (p.front_r or 0) > 0.5) == raised then   -- front_r: in front of the face anyway
        local sx, sy = side * 27, -78
        local reach = math.sqrt((x - sx) ^ 2 + (y - sy) ^ 2)
        local bow = min(max(4, 30 - reach * 0.28), reach * 3)   -- a short arm can only bend so far
        draw_limb(D, arms[side], p.puff, sx, sy, (sx + x) / 2 + side * bow, (sy + y) / 2 + 2, x, y, 10, 12.5, c, c.arms)
      end
    end
  end

  local function draw_eye(D, c, p, x, y, side)
    local open = p.eye_open * (1 - p.eye_happy)
    if open < 0.2 then
      local up = p.eye_happy
      D.curve(x - 7.5, y - 1 + 4 * up, x, y + 6 - 14 * up, x + 7.5, y - 1 + 4 * up, c.closed, 3)
      if up < 0.4 then D.curve(x + side * 6, y + 1, x + side * 8, y + 2, x + side * 9.5, y + 3.4, c.closed, 2) end
      return
    end
    local r = 5.2 * (1 + max(0, open - 1) * 0.95)
    D.ellipse(x, y, r + 1.6, r + 1.6, c.socket)
    D.ellipse(x, y, r, r, c.eye or THREAD)
    D.ellipse(x - r * 0.33 + p.face_x, y - r * 0.36 + p.face_y * 0.6, r * 0.33, r * 0.33, 0xFFFFFFFF)
    if open < 0.93 then   -- a lid of the same fabric, lower toward the outside
      D.push()
      D.translate(x, y)
      D.rotate(side * 0.22)
      local lid = -r + 2 * r * (1 - open)
      D.shape({-8.4, -8.4, 8.4, -8.4, 8, lid, -8, lid}, c.face)
      D.curve(-7.6, lid + 0.6, 0, lid - 0.8, 7.6, lid + 0.6, THREAD, 2.2)
      D.pop()
    end
  end

  local function draw_face(D, c, p)
    local fx, fy = p.face_x * 6, p.face_y * 4
    local blush = max(0, p.blush - 0.35)   -- only when petted
    if c.visor then   -- one dark band of felt across both eyes
      local ex, ey, vx = species.eyes[1], species.eyes[2] + fy * 0.8, fx * 0.8
      D.blob({vx - ex - 11, ey - 12, vx, ey - 14, vx + ex + 11, ey - 12, vx + ex + 17, ey, vx + ex + 11, ey + 11, vx, ey + 12, vx - ex - 11, ey + 11, vx - ex - 17, ey}, c.visor, D.mix(c.visor, 0xFFFFFFFF, 0.3), 1.6)
    end
    if c.patch then   -- dark felt around the eyes
      for side = -1, 1, 2 do
        D.push(); D.translate(side * (species.eyes[1] + 1.5) + fx * 0.7, species.eyes[2] + 2 + fy * 0.7); D.rotate(side * 0.5)
        D.ellipse(0, 0, 11.5, 14.5, c.patch)
        D.pop()
      end
    end
    for side = -1, 1, 2 do
      local x, y = side * species.eyes[1] + fx, species.eyes[2] + fy
      if blush > 0.02 then D.ellipse(x + side * 11, y + 12, 8.5, 5.5, D.alpha(0xFF7F86FF, blush)) end
      draw_eye(D, c, p, x, y, side)
      if species.brows then
        local by = y - 12 - 5 * p.brow
        D.curve(x - side * 5, by + 1.5 - p.brow + p.focus * 2, x, by - 2.6 + p.focus * 3, x + side * 6.5, by - 0.5 + p.brow * 2 + p.focus * 1.5, c.brow, 4)
      elseif p.focus > 0.05 then
        D.curve(x - side * 6.5, y - 11, x, y - 13.5, x + side * 7, y - 11.5, D.alpha(THREAD, p.focus), 2.8)
      elseif p.brow > 0.05 then
        local by = y - 11 - 6 * p.brow
        D.curve(x - 6.5, by - side * 1.4, x, by - 3, x + 6.5, by + side * 1.4, D.alpha(THREAD, p.brow), 2.5)
      end
      if p.tear > 0.05 then D.ellipse(x + side * 10, y + 7, 2.2 * p.tear, 3 * p.tear, 0xBFE3F2F0) end
    end

    local open = p.mouth_open
    D.push()
    D.translate(fx * 1.25, species.muzzle[3] + fy * 1.2)
    if species.beak then species.beak(D, c, open, p.smile); D.pop() return end
    D.push()
    D.translate(0, open * 3); D.scale(1 - open * 0.04, 1 + open * 0.2)
    draw_piece(D, muzzle, p.puff * 0.5, c.muzzle, c.muzzle_mark, c.muzzle_dark)
    D.pop()
    species.nose(D, c)
    local y = species.mouth or -4
    if species.cat_mouth then D.cat_mouth(0, y + 1, species.cat_mouth, p.smile, open > 0.08 and open or 0, THREAD, 2.6, MOUTH, TONGUE)
    elseif not species.mouth then D.curve(0, y, 0, y + 2, 0, y + 4, THREAD, 2.3) end
    D.scale(species.mouth_width or 1, 1)
    if species.cat_mouth then   -- already drawn
    elseif open > 0.08 then
      local ry = 1.5 + open * 8
      D.ellipse(0, y + 2 + ry, 3 + open * 5.4, ry, MOUTH)
      D.ellipse(0, y + 2 + ry * 1.5, (3 + open * 5.4) * 0.62, ry * 0.4, TONGUE)
    elseif species.mouth then   -- one long smile
      D.curve(-9, y + 2.6 - p.smile, 0, y + 4 + 7 * p.smile, 9, y + 2.6 - p.smile, THREAD, 2.2)
    else
      local w, d = 5 + 4 * p.smile, 1.5 + 3.5 * p.smile
      for side = -1, 1, 2 do
        D.curve(0, y + 4, side * w * 0.55, y + 4 + d, side * w, y + 4.6 - p.smile, THREAD, 2.3)
      end
    end
    if species.teeth then species.teeth(D, c, p, y + 4) end
    D.pop()
  end

  local function draw(D, c, p, with_shadow, attach)
    if with_shadow then
      local k = max(0.35, 1 + p.y / 90)
      D.ellipse(p.x, 0, 72 * k, 6.5 * k, D.alpha(0x000000FF, 0.20 * k))
    end

    D.push()
    D.translate(p.x, p.y)
    D.rotate(p.lean + p.over)
    D.scale((1 + p.squash * 0.5) * p.spin, 1 - p.squash)
    attach("back")
    if extra.back then D.push(); extra.back(D, c, p); D.pop() end

    D.push()
    D.scale(1 + p.breath * 0.006, 1 + p.breath * 0.008)
    draw_piece(D, body, p.puff, c.body, c.mark, c.dark)
    draw_piece(D, tummy, p.puff * 0.5, c.tummy, c.tummy_mark, c.tummy_dark)
    for i = 0, 10 do D.line({i * 0.1, -80 + i * 6, i * 0.1 + 0.1, -76.8 + i * 6}, c.tummy_dark, 1.3) end   -- seam
    if species.chest then species.chest(D, c, p) end
    D.pop()

    for side = -1, 1, 2 do draw_leg(D, c, p, side) end
    D.push(); attach("front"); D.pop()
    draw_arms(D, c, p, false)
    D.push(); D.translate(p.head_x * 0.5, -90); attach("neck"); D.pop()

    local hx, hy = p.head_x, -126 + p.head_y - p.breath * 1.2
    D.ellipse(hx * 0.5, -91 + min(0, p.head_y), 25, 5, 0x3A243024)
    D.push()
    D.translate(hx, hy + 38)   -- the head tilts around the neck
    D.rotate(p.head_tilt)
    D.translate(0, -38)
    local function draw_ears()
    for side = -1, 1, 2 do
      local ear = ears[side]
      if ear and not (c.hat and species.hat_hides_ears) then
      D.push()
      D.translate(side * (species.ear_pos[1] - min(0, p.ear_perk) * 4) - p.face_x * 3,
                  species.ear_pos[2] - p.face_y * 2 - p.ear_perk * 5)
      D.rotate((side < 0 and p.ear_l or p.ear_r) + side * ((species.ear_out or 0) - (p.ear_perk > 0 and (species.ear_lift or 0.15) or species.ear_swing or 0.2) * p.ear_perk))
      D.scale(1, 1 + max(0, p.ear_perk) * 0.1)
      draw_piece(D, ear.fur, p.puff, c.ears, c.mark, c.dark)
      if ear.inner then ear.inner(D, c, p, draw_piece) end
      D.pop()
      end
    end
    end
    D.push(); D.translate(-p.face_x * 3, species.head[2] - 1); attach("head_back"); D.pop()   -- wig hair, and hats behind what sticks up (fit.behind)
    if not species.ears_front then draw_ears() end
    draw_piece(D, head, p.puff, c.head, c.mark, c.dark)
    if extra.face then D.push(); extra.face(D, c, p); D.pop() end   -- markings, under the eyes
    if species.ears_front then draw_ears() end
    D.ellipse(-p.face_x * 3, -20, 27, 12, 0xFFF6EA17)
    D.ellipse(-p.face_x * 3, -24, 18, 7, 0xFFF6EA17)
    draw_face(D, c, p)
    D.push(); D.translate(p.face_x * 6, species.eyes[2] + p.face_y * 4); attach("eyes"); D.pop()
    D.push(); D.translate(-p.face_x * 3, species.head[2] - 1); attach("head"); D.pop()
    if c.hat == "ears" and species.wig_ears ~= false then   -- poking through the hair, under what hangs down
      draw_ears()
      D.push(); D.translate(-p.face_x * 3, species.head[2] - 1); attach("head_over"); D.pop()
    end
    D.pop()

    draw_arms(D, c, p, true)
    D.push(); D.translate(p.hand_rx, p.hand_ry); attach("hand"); D.pop()
    D.pop()
  end

  local function hit(p, x, y)
    x, y = x - p.x, y - p.y
    local hx, hy = x - p.head_x, y + 126 - p.head_y
    if (hx / 53) ^ 2 + (hy / 45) ^ 2 <= 1 then return "head" end
    if math.abs(hx) < species.ear_pos[1] + 16 and hy < 0 and hy > -(species.ear_height or 50) then return "head" end
    if (x / 52) ^ 2 + ((y + 46) / 52) ^ 2 <= 1 or (x / 78) ^ 2 + ((y + 14) / 20) ^ 2 <= 1 then return "body" end
  end

  local function colors(D, skin)
    local shade, glow, fur, light = 0x4A2C33FF, 0xFFF6EAFF, skin.fur, skin.light
    local c = {
      fur = fur, face = fur, mark = D.mix(fur, glow, 0.24), dark = D.mix(fur, shade, 0.10),
      edge = D.mix(fur, shade, 0.24), socket = D.mix(fur, shade, 0.22),
      light = light, light_mark = D.mix(light, glow, 0.3), light_dark = D.mix(light, shade, 0.17),
      pad = skin.pad, inner = skin.inner or skin.pad, stitch = D.mix(skin.pad, 0xFFFFFFFF, 0.35),
    }
    -- The muzzle moves with the face, so marks meant to line up with the head's can't be on it
    local muzzle = skin.muzzle or light
    c.muzzle, c.muzzle_mark, c.muzzle_dark = muzzle, D.mix(muzzle, glow, 0.3), D.mix(muzzle, shade, 0.17)
    local parts = skin.parts or {}
    for _, part in ipairs({"ears", "head", "body", "arms", "legs"}) do
      local list = parts[part]
      c[part] = not list and fur or #list == 1 and list[1] or list
    end
    local paw = parts.arms and parts.arms[#parts.arms] or fur
    c.thumb = {paw, D.mix(paw, shade, 0.24), 2}
    if not parts.ears then
      if species.dark_ears then c.ears = D.mix(fur, shade, 0.3) elseif species.pad_ears then c.ears = skin.pad end
    end
    if skin.parts or skin.finished then
      -- Shading that works over any of the colors
      c.mark, c.dark = D.alpha(glow, 0.34), D.alpha(shade, 0.12)
      c.edge, c.socket = D.alpha(shade, 0.26), D.alpha(shade, 0.22)
      local h = parts.head
      if h and not species.light_face then c.face = h[floor(#h / 2) + 1] end   -- the band the eyes are in, for eyelids
    end
    local tummy = skin.tummy or light
    c.tummy, c.tummy_mark, c.tummy_dark = tummy, D.mix(tummy, glow, 0.3), D.mix(tummy, shade, 0.17)
    if species.light_face then c.face, c.socket = light, D.mix(light, shade, 0.22) end
    c.mask, c.closed = skin.mask or D.mix(fur, shade, 0.6), THREAD
    c.brow, c.ring = skin.brow or THREAD, skin.ring
    if skin.patch then c.patch, c.face, c.socket, c.closed = skin.patch, skin.patch, D.mix(skin.patch, 0xFFFFFFFF, 0.5), light end
    if skin.visor then c.visor, c.face, c.socket, c.closed, c.eye = skin.visor, skin.visor, D.alpha(skin.eye, 0.35), skin.eye, skin.eye end
    if species.masked then c.face, c.socket, c.closed = c.mask, D.mix(c.mask, 0xFFFFFFFF, 0.5), light end
    return c
  end

  local function with_own(hands)
    for spot, at in pairs(species.hands or {}) do hands[spot] = at end
    return hands
  end
  local fit = {eyes = {species.eyes[1], 11}, neck = {5}, back = {0, 1.1}, head = {0, 3, 0.9}, cans = 53, cans_y = 46, blanket = 86, face = {6, 4},
    buds = not species.hat_hides_ears and {species.ear_pos[1] + 2, species.ear_pos[2] - species.head[2] - 6} or nil}   -- in the ear
  for k, v in pairs(species.fit or {}) do fit[k] = v end
  if fit.buds and not fit.buds.side and fit.ear_cans ~= false then fit.cans, fit.cans_y, fit.ear_cans = fit.buds[1] + 2, fit.buds[2] - 4, true end   -- headphones over the ears

  return {
    name = species.name,
    family = "Softies",
    skins = species.skins,
    wig_ears = species.wig_ears ~= false,   -- draws its ears over wigs with ears = true, then "head_over"
    width = species.width or 240, height = species.height or 296, ground = 32,   -- room below for dangling feet
    face = {0, -126 + species.eyes[2]},
    top = -126 - (species.ear_height or 58),
    fit = fit,
    hearts = {spread = 45, y = -168},
    nose = -126 + species.muzzle[3] - (species.mouth == 10 and 0 or 8),   -- the pig's is the whole muzzle
    hands = with_own{  -- left x, y, right x, y
      write   = {-36, -34, -3, -61},    -- holding a notepad, pencil at the start of the page
      think   = {-36, -34, 24, -88},    -- same, pencil to the chin
      peer    = {-33, -33, 41, -92},    -- holding a magnifying glass to the right eye
      lowered = {-33, -33, 42, -46},    -- holding it down
      gift    = {-31, -40, 31, -40},    -- both paws around a present
      rest    = {-33, -33, 37, -33},
      cheeks  = {-38, -100, 38, -100},
      up      = {-64, -116, 64, -116},
      wide    = {-72, -98, 72, -98},
      dangle  = {-62, -66, 62, -66},
      rub     = {-33, -33, species.eyes[1] + 5, -119 + species.eyes[2]},   -- right paw on an eye
      cans    = {-fit.cans - (fit.ear_cans and 14 or -2), -127 + species.head[2] + fit.cans_y, fit.cans + (fit.ear_cans and 14 or -2), -127 + species.head[2] + fit.cans_y},   -- on headphones, from outside
      yawn    = {-74, -124, 26, -98},   -- left stretches out, right covers the mouth
    },
    colors = colors,
    draw = draw,
    feet = {51, -12, 24, 17}, half = 47,
    sole = function(p)   -- under the right foot, like draw_leg: in the air the legs swing down
      local a = 1.05 * p.feet_drop
      return 28 + 29 * cos(a) - 7 * sin(a), -7 + 29 * sin(a) + 7 * cos(a)
    end,
    tail = extra.back and species.tail ~= false and function(D, c, p) D.push(); extra.back(D, c, p); D.pop() end,
    hit = hit,
  }
end
