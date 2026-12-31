-- @noindex
-- Punks: graffiti characters. Flat loud color, thick black ink, and a spray-paint outline
-- around the whole figure that pulses with playback.
-- A species supplies its name, skins, half body width, the head shape with what's behind
-- and on it, the outfit, and optionally a back, its tail (or tail = false if it isn't one); see PunkBear.lua. cat_mouth (its width) and
-- brows (always showing) are optional, and so is beak(D, c, open, smile) instead of a mouth.
-- fangs = {{x, width, length}, ...} are the teeth sticking out of a closed mouth, upward if the
-- length is negative. Give each character its own; teeth(D, c, p, y) draws something else.
-- light_face makes the eyelids light, for eyes on a light patch; masked makes them the mask's
-- color (c.mask) and closed eyes light. A skin's eye colors the whites of the eyes.
--
-- Everything that makes up the silhouette goes through P.shape or P.limb, because the
-- figure is drawn twice: first only its paint outline, then ink and color. Put details
-- that sit inside the silhouette behind `if P.fine`. Corners are rounded a little, since
-- sharp ones make long spikes in a thick line.

local cos, sin, pi, max, min, sqrt = math.cos, math.sin, math.pi, math.max, math.min, math.sqrt

local INK, PAPER, RED = 0x15111CFF, 0xFBF7ECFF, 0xFF3D5EFF
local HEAD_Y = -134
local FANGS = {{10, 8, 8}}

local rounded = setmetatable({}, {__mode = "k"})
local function soften(pts)
  local out = rounded[pts]
  if out then return out end
  out = {}
  local n = #pts
  local function p(i) i = i % n; return pts[i + 1], pts[i + 2] end
  for i = 0, n - 1, 2 do
    local x0, y0 = p(i - 2); local x1, y1 = p(i); local x2, y2 = p(i + 2)
    local a, b = sqrt((x0 - x1) ^ 2 + (y0 - y1) ^ 2), sqrt((x2 - x1) ^ 2 + (y2 - y1) ^ 2)
    local ka, kb = min(0.42, 5 / max(a, 0.1)), min(0.42, 5 / max(b, 0.1))
    local ax, ay, bx, by = x1 + (x0 - x1) * ka, y1 + (y0 - y1) * ka, x1 + (x2 - x1) * kb, y1 + (y2 - y1) * kb
    for s = 0, 4 do
      local t = s / 4; local u = 1 - t
      out[#out + 1] = u * u * ax + 2 * u * t * x1 + t * t * bx
      out[#out + 1] = u * u * ay + 2 * u * t * y1 + t * t * by
    end
  end
  local area, m = 0, #out
  for i = 1, m, 2 do
    local j = i + 2 > m and 1 or i + 2
    area = area + out[i] * out[j + 1] - out[j] * out[i + 1]
  end
  if area < 0 then   -- fills are only smooth clockwise
    local r = {}
    for i = m - 1, 1, -2 do r[#r + 1] = out[i]; r[#r + 1] = out[i + 1] end
    out = r
  end
  rounded[pts] = out
  return out
end

local function ring(x, y, rx, ry, n)
  local o = {}
  for i = 0, n - 1 do o[#o + 1] = x + cos(i / n * 2 * pi) * rx; o[#o + 1] = y + sin(i / n * 2 * pi) * ry end
  return o
end

return function(species)
  local w = species.W
  local P = {INK = INK, PAPER = PAPER}
  local D, c, p       -- for the frame being drawn
  local paint, parts

  local function halo()
    parts = parts + 1
    return c.bands and c.bands[parts % #c.bands + 1] or c.halo
  end

  -- A filled shape with an ink line. Corner points, or a smooth outline if smooth is set.
  function P.shape(pts, fill, line)
    pts = soften(pts)
    if P.fine then D.shape(pts, fill, INK, line or 6, true)
    else D.shape(pts, nil, halo(), (line or 6) + paint) end
  end
  function P.round(x, y, rx, ry, fill, line)
    if P.fine then D.ellipse(x, y, rx, ry, fill, INK, line or 6)
    else D.ellipse(x, y, rx, ry, nil, halo(), (line or 6) + paint) end
  end
  -- Arm, leg or ear along a quadratic curve
  function P.limb(x0, y0, cx, cy, x1, y1, fill, width)
    if P.fine then
      D.curve(x0, y0, cx, cy, x1, y1, INK, width + 8)
      D.curve(x0, y0, cx, cy, x1, y1, fill, width)
    else D.curve(x0, y0, cx, cy, x1, y1, halo(), width + 8 + paint) end
  end
  function P.stud(x, y, r)
    D.ellipse(x, y, r or 2.6, r or 2.6, 0xE9EDF2FF)
  end

  local TEE = {-22, -96, -w - 4, -82, -w - 7, -28, w + 7, -28, w + 4, -82, 22, -96}

  local function draw_legs()
    for q = -1, 1, 2 do
      D.push()
      D.translate(q * 17, -34 + p.feet_drop * 9)
      D.rotate(p.feet_swing * 0.8 + (q < 0 and p.foot_l or p.foot_r) * 0.8)
      local l = (w - 9) / 2
      P.shape(species.jeans[q], c.jeans)
      P.shape(species.boots[q], c.boots)
      if P.fine then
        D.line({q * 2 - 7, 11, q * 2 + 6, 9}, PAPER, 2.4)   -- rip
        D.line({q * -10, 33, q * 34, 33}, PAPER, 4)          -- sole
        D.line({q * -4, 21, q * 6, 21}, c.ac, 2.4)
        D.line({q * -3, 26.5, q * 7, 26.5}, c.ac, 2.4)
      end
      D.pop()
    end
  end

  local function draw_arms(raised)
    for q = -1, 1, 2 do
      local x, y = p.hand_rx, p.hand_ry
      if q < 0 then x, y = p.hand_lx, p.hand_ly end
      if (y < -84 or q > 0 and (p.front_r or 0) > 0.5) == raised then   -- front_r: in front of the face anyway
        local sx, sy = q * (w - 1), -75
        local reach = sqrt((x - sx) ^ 2 + (y - sy) ^ 2)
        local bow = min(max(5, 46 - reach * 0.42), reach * 3)   -- a short arm can only bend so far
        local ex, ey = (sx + x) / 2 + q * bow, (sy + y) / 2 + 2
        P.limb(sx, sy, ex, ey, x, y, q < 0 and c.b or c.s, 11)
        -- Horns, when the fist goes up
        local up = max(0, min(1, (-104 - y) / 8)) * max(0, 1 - p.prop * 2)
        if up > 0.05 then
          P.limb(x - 7, y - 6, x - 7, y - 10, x - 8, y - 6 - 15 * up, c.b, 5)
          P.limb(x + 7, y - 6, x + 7, y - 10, x + 8, y - 6 - 15 * up, c.b, 5)
        end
        P.round(x, y, 11, 11, c.paw)
        if P.fine then   -- studded wristband, across the arm just before the hand
          local dx, dy = x - ex, y - ey
          local l = max(0.1, sqrt(dx * dx + dy * dy))
          dx, dy = dx / l, dy / l
          local bx, by = x - dx * 14, y - dy * 14
          D.line({bx - dy * 11, by + dx * 11, bx + dy * 11, by - dx * 11}, INK, 8)
          for i = -1, 1 do P.stud(bx - dy * 6.5 * i, by + dx * 6.5 * i, 2) end
        end
      end
    end
  end

  -- One eye around its center. q: side, s: size
  local function eye(q, s)
    local rx, ry = (q < 0 and 13 or 15) * s, (q < 0 and 14 or 17) * s
    local open = p.eye_open
    if p.eye_happy > 0.5 then
      D.shape({-13 * s, 5 * s, 0, -9 * s, 13 * s, 5 * s, 12 * s, 10 * s, 0, -2 * s, -12 * s, 10 * s}, c.visor and c.eye or (species.masked or c.patch) and PAPER or INK, nil, nil, true)
      return
    elseif open < 0.2 then
      D.curve(-rx, 1, 0, ry * 0.5, rx, 1, c.visor and c.eye or (species.masked or c.patch) and PAPER or INK, 6 * s)
      return
    end
    local wide = max(0, min(1, (open - 1.02) / 0.15))
    D.ellipse(0, 0, rx * (1 + wide * 0.15), ry * (1 + wide * 0.15), c.eye, INK, 5 * s)
    local r = (6 - wide * 2.4) * s
    local x, y = p.face_x * 5 * s - q * 2 * (1 - wide) * s, p.face_y * 4 * s + 2 * s
    D.ellipse(x, y, r, r * 1.1, INK)
    D.ellipse(x - r * 0.35, y - r * 0.35, r * 0.32, r * 0.32, PAPER)
    if wide < 0.5 then   -- never quite fully open: attitude
      local lid = -ry + 2 * ry * (1 - min(1, open) * (q < 0 and 0.74 or 0.84))
      local tilt = q * 1.6 * s
      if species.eye_bump then   -- the eyes stick out, so the lid has to follow their shape
        local r2 = species.eye_bump * s
        local a = math.asin(max(-0.95, min(0.95, lid / r2)))
        local pts = {}
        for i = 0, 10 do
          local t = pi - a + i / 10 * (pi + 2 * a)
          pts[#pts + 1] = cos(t) * r2; pts[#pts + 1] = sin(t) * r2
        end
        D.shape(pts, c.lid or c.b)
        D.line({-cos(a) * r2, lid, cos(a) * r2, lid}, INK, 5.4 * s)
        return
      end
      D.shape({-rx - 3.5 * s, -ry - 4 * s, rx + 3.5 * s, -ry - 4 * s, rx + 2.5 * s, lid + tilt, -rx - 2.5 * s, lid - tilt}, c.lid or c.b)
      D.line({-rx - 3 * s, lid - tilt, rx + 3 * s, lid + tilt}, INK, 5.4 * s)
    end
  end

  local function mouth(y)
    local open, smile = p.mouth_open, p.smile
    if species.beak then D.push(); D.translate(0, y); species.beak(D, c, open, smile); D.pop()
    elseif species.cat_mouth then D.cat_mouth(0, y, species.cat_mouth, smile, open > 0.1 and open or 0, INK, 5, RED, 0xFF9FB0FF)
    elseif open > 0.1 then
      local rw, rh = 10 + open * 6, 5 + open * 14
      D.shape({-rw, y - 2, rw - 1, y - 3, rw + 2, y - 2 + rh, 0, y + 1 + rh, -rw + 2, y + rh}, INK, INK, 4)
      D.shape({-rw + 3, y - 1, -2, y - 1.5, -rw / 2, y + 5}, PAPER)
      D.shape({1, y - 1.5, rw - 3, y - 2, rw / 2, y + 4.5}, PAPER)
      D.ellipse(1, y + rh - 2, rw * 0.55, min(5, rh * 0.28), RED)
    elseif smile > 0.8 and not species.teeth then   -- big toothy grin
      D.blob({-23, y - 5, 0, y + 1, 23, y - 5, 18, y + 11, 0, y + 16, -18, y + 11}, INK)
      D.shape({-19, y - 1, -13, y + 6, -8, y + 1, -3, y + 8, 3, y + 1, 9, y + 8, 13, y + 1, 19, y - 1, 0, y + 3}, PAPER, nil, nil, true)
      D.ellipse(0, y + 11, 8, 3, RED)
    else
      D.curve(-16, y + 1, -2, y + 5 + smile * 8, 18, y - 5 * smile, INK, 5)
      if species.teeth then species.teeth(D, c, p, y)
      else
        local function lip(x)   -- height of the smile at x
          local t = (x + 16) / 34
          local u = 1 - t
          return y + u * u + 2 * u * t * (5 + smile * 8) - t * t * 5 * smile
        end
        for _, f in ipairs(species.fangs or FANGS) do
          local x, half, l = f[1], f[2] / 2, f[3]
          local x0, x1 = x - half, x + half
          if l < 0 then x0, x1 = x1, x0 end   -- clockwise either way
          D.shape({x0, lip(x0), x1, lip(x1), x + (x < 0 and -1.5 or 1.5), lip(x) + l}, f[4] or PAPER, INK, 2)
        end
      end
    end
  end

  local function draw_head()
    D.push()
    D.translate(p.head_x, HEAD_Y + p.head_y + 42)
    D.rotate(p.head_tilt + 0.04)
    D.translate(0, -42)
    D.push(); D.translate(0, -44); P.attach("head_back"); D.pop()   -- wig hair, and hats behind the ears (fit.behind)
    species.behind(D, c, p, P)
    P.shape(species.head, c.b, 7)
    if P.fine then
      D.shape(species.shade, c.shade, nil, nil, true)
      local fx, fy = p.face_x * 6, p.face_y * 4
      D.line({-44, -16, -40, -24, -34, -29}, c.hi, 4.5)
      D.ellipse(-46, -8, 2.6, 2.6, c.hi)
      D.push()
      D.translate(fx, fy)
      species.face(D, c, p, P)
      local ex, ey = species.eyes[1], species.eyes[2]
      if c.visor then   -- one dark band across both eyes
        D.blob({-ex - 16, ey - 20, 0, ey - 23, ex + 16, ey - 20, ex + 25, ey, ex + 16, ey + 20, 0, ey + 22, -ex - 16, ey + 20, -ex - 25, ey}, c.visor, INK, 5)
        D.curve(-ex - 12, ey - 12, -ex + 6, ey - 17, 0, ey - 18, 0xFFFFFF40, 3)
      end
      if c.patch then
        for q = -1, 1, 2 do D.push(); D.translate(q * (ex + 2), ey + 3); D.rotate(q * 0.5); D.shape({-6, -24, 10, -22, 20, -6, 18, 14, 4, 26, -12, 22, -20, 4, -18, -14}, c.patch); D.pop() end
      end
      for q = -1, 1, 2 do
        D.push()
        D.translate(q * ex, ey)
        eye(q, 1)
        if species.brows then D.curve(-q * 9, -23 - 5 * p.brow + p.focus * 5, 0, -29 - 5 * p.brow + p.focus * 4, q * 13, -26 - 4 * p.brow, INK, 7)
        elseif p.focus > 0.2 and not species.eye_bump then D.line({-q * 12, -19, q * 12, -23}, INK, 6)
        elseif p.brow > 0.3 and not species.eye_bump then D.line({-11, -23 - 4 * p.brow + q * 2, 11, -23 - 4 * p.brow - q * 2}, INK, 5.5) end
        if p.tear > 0.2 then D.ellipse(q * 13, 14, 3.4 * p.tear, 4.6 * p.tear, 0x7CD6FFFF, INK, 2) end
        if p.blush > 0.45 then
          for k = 0, 2 do D.line({q * 15 + k * 5 - 2, 19, q * 15 + k * 5 - 5, 26}, D.alpha(RED, (p.blush - 0.4) * 2.5), 3) end
        end
        D.pop()
      end
      if species.nose then D.shape(species.nose, c.nose or INK, INK, 3) end
      if species.mouth_width then
        D.push(); D.scale(species.mouth_width, 1); mouth(species.mouth); D.pop()
      else mouth(species.mouth) end
      D.pop()
    end
    species.over(D, c, p, P)
    if P.fine then
      D.push(); D.translate(p.face_x * 6, species.eyes[2] + p.face_y * 4); P.attach("eyes"); D.pop()
      D.push(); D.translate(0, -44); P.attach("head"); D.pop()
      if c.hat == "ears" and species.wig_ears ~= false then   -- ears poking through the hair, under what hangs down
        species.behind(D, c, p, P)
        D.push(); D.translate(0, -44); P.attach("head_over"); D.pop()
      end
      if p.puff > 0.3 then   -- !!
        for i = 0, 1 do
          local x = 78 + i * 12
          D.line({x, -44, x + 4, -64}, INK, 10); D.line({x, -44, x + 4, -64}, c.halo, 5)
          D.ellipse(x - 2, -32, 4.5, 4.5, INK); D.ellipse(x - 2, -32, 2.6, 2.6, c.halo)
        end
      elseif (p.sleepy or 0) > 0.69 and p.eye_open < 0.9 and p.eye_happy < 0.2 and p.mouth_open < 0.1 and p.breath > 0.4 and p.doze < 0.2 then   -- z, late at night (not a blink)
        local z = {56, -58, 70, -58, 56, -43, 71, -43}
        D.line(z, INK, 9); D.line(z, c.halo, 4.5)
      end
    end
    D.pop()
  end

  local SPRAY = {}
  do   -- specks around the figure, the same every time
    local seed = species.W * 7919
    local function rnd() seed = (seed * 16807) % 2147483647; return seed / 2147483647 end
    for i = 1, 16 do
      local a, r = (i + rnd()) / 16 * 2 * pi, 0.95 + rnd() * 0.2
      SPRAY[i] = {cos(a) * 92 * r, -94 + sin(a) * 92 * r, 0.8 + rnd() * 1.9}
    end
  end

  local function draw(D2, c2, p2, with_shadow, attach)
    D, c, p, P.attach = D2, c2, p2, attach
    if with_shadow then
      local k = max(0.35, 1 + p.y / 90)
      D.ellipse(p.x, 2, (w + 26) * k, 5.5 * k, D.alpha(0x000000FF, 0.22 * k))
      if p.y > -3 then   -- paint drips, while it's standing still
        for i, x in ipairs({-38, 12, 41}) do
          local l = 9 + i * 3 % 7
          D.line({x, 1, x, 1 + l}, c.halo, 5)
          D.ellipse(x, 1 + l, 3.4, 4.2, c.halo)
        end
      end
    end
    D.push()
    D.translate(p.x, p.y)
    D.rotate(p.lean + p.over)
    D.scale((1 + p.squash * 0.5) * p.spin, 1 - p.squash)
    attach("back")
    for _, s in ipairs(SPRAY) do D.ellipse(s[1], s[2], s[3], s[3], c.halo) end

    paint = 10 + p.level * 7 + p.breath * 0.35
    for pass = 1, 2 do
      P.fine, parts = pass == 2, 0
      if species.back then species.back(D, c, p, P) end
      draw_legs()
      P.shape(TEE, c.tee)
      species.outfit(D, c, p, P, w)
      if P.fine then D.push(); attach("front"); D.pop() end
      draw_arms(false)
      if P.fine then D.push(); D.translate(p.head_x * 0.4, -84); attach("neck"); D.pop() end
      draw_head()
      draw_arms(true)
    end
    D.push(); D.translate(p.hand_rx, p.hand_ry); attach("hand"); D.pop()
    D.pop()
  end

  local function hit(pose, x, y)
    x, y = x - pose.x, y - pose.y
    local hx, hy = x - pose.head_x, y - HEAD_Y - pose.head_y
    if (hx / 64) ^ 2 + (hy / 54) ^ 2 <= 1 then return "head" end
    if math.abs(hx) < 56 and hy < 0 and hy > -(species.ear_height or 72) then return "head" end
    if math.abs(x) < w + 16 and y > -96 and y < 4 then return "body" end
  end

  -- Outlines given around the head's center as a right half are mirrored and smoothed here
  species.jeans, species.boots = {}, {}
  for q = -1, 1, 2 do
    species.jeans[q] = {q * -13, 0, q * (w - 21), 0, q * (w - 19), 22, q * -10, 22}
    species.boots[q] = {q * -12, 34, q * -12, 18, q * 10, 16, q * 14, 23, q * 30, 22, q * 37, 34}
  end
  if not species.shade then
    species.shade = {30, -38, 46, -20, 53, 2, 50, 24, 34, 42, 43, 18, 42, -10}
  end

  local hands = {  -- left x, y, right x, y
    rest    = {-w - 4, -38, w + 15, -36},      -- one hand on the hip
    cheeks  = {-58, -110, 58, -110},
    up      = {-w - 26, -122, w + 26, -122},   -- horns
    wide    = {-w - 34, -92, w + 34, -92},
    dangle  = {-w - 24, -54, w + 24, -54},
    yawn    = {-w - 26, -112, 26, -106},
    write   = {-36, -34, -3, -61},
    think   = {-36, -34, 34, -96},
    peer    = {-w - 4, -38, 40, -114},
    lowered = {-w - 4, -38, 44, -46},
    gift    = {-31, -40, 31, -40},
  }
  for spot, at in pairs(species.hands or {}) do hands[spot] = at end

  local fit = {eyes = {species.eyes[1], 18}, cans = 62, cans_y = 46, back = {0, 1.2}, face = {6, 4}}
  for k, v in pairs(species.fit or {}) do fit[k] = v end
  if fit.buds and not fit.buds.side and fit.ear_cans ~= false then fit.cans, fit.cans_y, fit.ear_cans = fit.buds[1] + 2, fit.buds[2] - 4, true end   -- headphones over the ears

  hands.rub = {-w - 4, -38, species.eyes[1] + 5, HEAD_Y + species.eyes[2] + 8}   -- right fist on an eye
  hands.cans = {-fit.cans - (fit.ear_cans and 14 or 0), HEAD_Y - 44 + fit.cans_y, fit.cans + (fit.ear_cans and 14 or 0), HEAD_Y - 44 + fit.cans_y}   -- on headphones, from outside

  local function colors(D2, s)
    local dark = s.s or D2.mix(s.b, 0x2A1040FF, 0.32)
    local mask = s.mask or D2.mix(s.b, 0x1A1030FF, 0.72)
    return {
      b = s.b, s = dark, shade = s.finished and 0x2A104040 or dark, patch = s.patch, ring = s.ring, hi = s.hi or D2.mix(s.b, 0xFFFFFFFF, 0.5),
      h = s.h, ac = s.ac, halo = s.halo, tee = s.tee or s.ac, jeans = s.jeans or 0x3C4A7AFF, boots = s.boots or 0x2B2538FF,
      ear = s.ear or D2.mix(s.b, 0x2A1040FF, 0.5), paw = s.paw or s.b,
      thumb = {s.paw or s.b, INK, 5},
      nose = s.nose, bands = s.bands, light = s.light or PAPER,
      fur = s.b, face = PAPER, mask = mask, eye = s.eye or PAPER, visor = s.visor,
      lid = species.light_face and (s.light or PAPER) or species.masked and mask or s.visor or s.patch,
      big_eye = function(D3, c3, p3) D, c, p = D3, c3, p3; D.ellipse(0, 0, 18, 18, c.b); eye(1, 1.05) end,
    }
  end

  return {
    name = species.name,
    family = "Punks",
    skins = species.skins,
    wig_ears = species.wig_ears ~= false,   -- draws its ears over wigs with ears = true, then "head_over"
    width = species.width or 250, height = species.height or 300, ground = 32,
    face = {0, HEAD_Y - 10},
    top = HEAD_Y - (species.ear_height or 72),
    fit = fit,
    hearts = {spread = 45, y = -186},
    nose = HEAD_Y + (species.nose and species.nose[2] + 4 or 12),
    hands = hands,
    colors = colors,
    draw = draw,
    feet = {29, -9, 27, 14}, half = w + 5,
    sole = function(p) return 29, 9 * p.feet_drop end,   -- under the right boot, like draw_legs
    tail = species.back and species.tail ~= false and function(D2, c2, p2)
      D, c, p, P.fine, parts = D2, c2, p2, true, 0
      species.back(D, c, p, P)
    end,
    hit = hit,
  }
end
