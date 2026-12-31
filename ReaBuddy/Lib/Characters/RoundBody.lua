-- @noindex
-- The round, soft-outlined body shared by the classic buddies.
-- A species supplies its name and skins, and whatever makes it that animal:
--   head             outline of the head, clockwise from the top
--   ear(D, c, side, p), ear_pos, ear_angle, ear_swing (how far they move when perked)
--   nose(D, c), muzzle = {width, height}, or false for none
--   eyes = {x, y}, mouth = y and mouth_width, from the middle of the face
--   teeth(D, c, y)   hanging from the top lip at y
--   cat_mouth = width, instead of a muzzle and smile
--   beak(D, c, open, smile)   instead of a nose and mouth
--   belly = {width, height}   a bigger light patch than usual
--   brows = true     thick eyebrows that always show
--   cheeks           how much stronger its blush is
--   ears_front       ears hang in front of the head
--   dark_ears, accent_ears   ear color, for skins that don't set one; accent_feet likewise
--   light_head       head between the fur and light colors, for skins that don't set one
--   behind(D, c, p)  behind the head: fins, eye bumps
--   markings(D, c)   on the head, under the face; moves with the face
--   blaze(D, c)      like markings, but under ears that hang in front
--   chest(D, c, p)   on the belly
--   masked           the eyes are on a dark mask (c.mask), so closed ones are drawn light
--   tail(D, c, p)    behind the body; tail_pos is where it turns
--   shell(D, c, p)   behind the body, in front of the tail; doesn't turn
--   foot(D, c)       instead of paw pads
--   no_brows, no_shine   leave out the eyebrows or the highlight on the forehead
--   fit, hands, width, height, ground, top, ear_hit = {x, y, width, height}
-- Only name, skins and nose or muzzle are required. Skins need fur, and can set light,
-- inner, line, sock (paws), belly, accent and a color per part: ears, head, body, arms, feet, tail.
-- This is one drawing style. A character with a different look doesn't use this file at
-- all: it returns its own table with the fields described in Characters.lua.

local max, min, abs = math.max, math.min, math.abs

local EYE = 0x2B1B1EFF

-- side tilts drooping lids down toward the outside: sleepy rather than cross
local function draw_eye(D, c, p, x, y, side)
  local open = p.eye_open * (1 - p.eye_happy)
  if open < 0.14 then
    local bend = 4 - 10 * p.eye_happy
    D.curve(x - 7.5, y + 1 - bend * 0.3, x, y + 1 + bend, x + 7.5, y + 1 - bend * 0.3, c.closed, 3)
    return
  end
  local grow = 1 + max(0, open - 1) * 0.7
  local rx, ry = 7 * grow, 9 * grow
  if open < 0.95 then
    local top = y - ry + 2 * ry * (1 - open) * 0.92
    D.push()
    D.translate(x, y)
    D.rotate(side * (0.3 - 0.75 * p.focus) * min(1, (1 - open) * 2.5))   -- sleepy droop, or a determined squint
    D.ellipse_cut(0, 0, rx, ry, top - y, c.eye)
    D.curve(-8, top - y + 1.5, 0, top - y - 2.5, 8, top - y + 1.5, c.line, 2.6)
    D.pop()
    if top < y - 1 then D.ellipse(x - 2.2, max(top + 3, y - 3.4), 2.1, 2.1, 0xFFFFFFF0) end
  else
    D.ellipse(x, y, rx, ry, c.eye)
    D.ellipse(x - 2.2, y - 3.6, 2.8 * grow, 3 * grow, 0xFFFFFFF5)
    D.ellipse(x + 2.4, y + 3.6, 1.4, 1.4, 0xFFFFFFB0)
  end
end

local function draw_face(D, species, c, p)
  local fx, fy = p.face_x * 9, p.face_y * 6

  local eyes = species.eyes
  if c.patch then   -- dark fur around the eyes, with a pale rim so they stand out
    for side = -1, 1, 2 do
      D.push(); D.translate(side * (eyes[1] + 2) + fx * 0.6, eyes[2] + 3 + fy * 0.6); D.rotate(side * 0.5)
      D.ellipse(0, 0, 14, 18, c.patch)
      D.pop()
      local open = p.eye_open * (1 - p.eye_happy)
      if open >= 0.14 then
        local grow = 1 + max(0, open - 1) * 0.6
        D.ellipse_cut(side * eyes[1] + fx, eyes[2] + fy, 8.6 * grow, 10.6 * grow, eyes[2] + fy + (open < 0.95 and -9 + 18 * (1 - open) * 0.92 or -17), D.mix(c.patch, 0xFFFFFFFF, 0.55))
      end
    end
  end
  if species.markings then
    D.push(); D.translate(fx, fy); species.markings(D, c, p); D.pop()
  end
  if c.visor then   -- one dark visor across both eyes, like a little robot's
    local x0, x1, y = -eyes[1] - 19 + fx * 0.9, eyes[1] + 19 + fx * 0.9, eyes[2] + fy * 0.9
    D.blob({x0 + 6, y - 15, 0 + fx * 0.9, y - 17, x1 - 6, y - 15, x1, y - 2, x1 - 5, y + 13, 0 + fx * 0.9, y + 15, x0 + 5, y + 13, x0, y - 2}, c.visor, D.mix(c.visor, 0xFFFFFFFF, 0.25), 2)
    D.curve(x0 + 8, y - 9, (x0 + x1) / 2, y - 14, x1 - 14, y - 10, 0xFFFFFF30, 2.4)
  end

  for side = -1, 1, 2 do
    D.ellipse(side * 41 + fx * 0.8, 15 + fy * 0.8, 10, 6.5, D.alpha(0xFF6F7DFF, p.blush + (species.cheeks or 0)))
  end

  for side = -1, 1, 2 do
    local x, y = side * eyes[1] + fx, eyes[2] + fy
    draw_eye(D, c, p, x, y, side)
    if species.brows then
      local by = y - 14 - 5 * p.brow
      D.curve(x - side * 5.5, by + 1.5 - p.brow + p.focus * 2, x, by - 3 + p.focus * 3, x + side * 7, by - 1 + p.brow * 2 + p.focus * 1.5, c.brow, 4.6)
    elseif p.focus > 0.05 then
      D.curve(x - side * 7, y - 15.5, x, y - 18, x + side * 8, y - 16, D.alpha(c.line, p.focus), 3.2)
    elseif p.brow > 0.05 and not species.no_brows then
      D.curve(x - 6, y - 15 - 4 * p.brow - side * 2, x, y - 18 - 5 * p.brow,
              x + 6, y - 15 - 4 * p.brow + side * 2, D.alpha(c.line, p.brow), 2.6)
    end
    if p.tear > 0.05 then
      D.ellipse(x + side * 9, y + 5 + 3 * p.tear, 2.4 * p.tear, 3.4 * p.tear, 0xA9DCFFF0)
    end
  end

  -- Muzzle stretches with the jaw.
  local mx, my, open = fx * 1.3, 17 + fy * 1.2, p.mouth_open
  local muzzle, wide = species.muzzle, species.mouth_width
  if muzzle then D.ellipse(mx, my + open * 4, muzzle[1] - open * 1.5, muzzle[2] + open * 8, c.light) end
  if species.beak then
    D.push(); D.translate(mx, my - 6)
    species.beak(D, c, open, p.smile)
    D.pop()
    return
  end
  local lip = my + species.mouth
  if species.cat_mouth then
    D.cat_mouth(mx, lip, species.cat_mouth, p.smile, open > 0.06 and open or 0, EYE, 3, 0x9B3B45FF, 0xF08A90FF)
  elseif open > 0.06 then
    local rx, ry = (5 + open * 7) * wide, open * 12.5
    local cy = lip + ry * 0.8
    D.ellipse(mx, cy, rx, ry, 0x6B2A33FF)
    D.ellipse(mx, cy + ry * 0.5, rx * 0.66, ry * 0.42, 0xF08A90FF)
    if species.teeth then D.push(); D.translate(mx, lip - ry * 0.2); species.teeth(D, c, open); D.pop() end
  else
    local s = p.smile
    local w, d = (6 + s * 3) * wide, 3 + s * 5
    if muzzle then
      D.curve(mx - w, lip - s, mx - w * 0.5, lip + d, mx, lip - 1.5, c.line, 2.4)
      D.curve(mx + w, lip - s, mx + w * 0.5, lip + d, mx, lip - 1.5, c.line, 2.4)
    end
    if species.teeth then D.push(); D.translate(mx, lip); species.teeth(D, c, 0); D.pop() end
    if not muzzle then   -- one wide smile, over the teeth
      D.curve(mx - w, lip - s * 2, mx, lip + d * 1.5, mx + w, lip - s * 2, c.line, 2.6)
    end
  end
  if species.nose then
    D.push(); D.translate(mx + fx * 0.1, my - 6 - open * 2)
    species.nose(D, c)
    D.pop()
  end
end

local function draw_ears(D, species, c, p)
  if not species.ear then return end
  local ex, ey = species.ear_pos[1], species.ear_pos[2]
  local perk = p.ear_perk
  if species.ears_front then perk = max(-0.1, perk) end   -- hanging ears can't droop over the eyes
  for side = -1, 1, 2 do
    local twitch = side < 0 and p.ear_l or p.ear_r
    D.push()
    D.translate(side * ex - p.face_x * 4, ey - p.face_y * 3 - p.ear_perk * 3)
    D.rotate(side * (species.ear_angle - perk * (species.ear_swing or 0.3)) + twitch)
    D.scale(1, 1 + p.ear_perk * 0.14)
    species.ear(D, c, side, p)
    D.pop()
  end
end

local function draw_feet(D, species, c, p)
  for side = -1, 1, 2 do
    D.push()
    D.translate(side * (27 - 8 * p.feet_drop), -11 + 13 * p.feet_drop)
    D.rotate(side * (0.22 - 0.1 * p.feet_drop) + p.feet_swing + (side < 0 and p.foot_l or p.foot_r))
    local ry = 14 + 3 * p.feet_drop
    if species.foot then species.foot(D, c, ry)
    else
      D.ellipse(0, 0, 18, ry, c.feet, c.line, 2.6)
      D.ellipse(0, 3, 8.5, 6, c.inner)
      for i = -1, 1 do D.ellipse(i * 7.5, -6 + abs(i) * 1.6, 2.8, 2.6, c.inner) end
    end
    D.pop()
  end
end

-- Arms: lowered ones tuck under the chin, raised ones go in front of the face.
local function draw_arms(D, c, p, raised)
  for side = -1, 1, 2 do
    local x, y = p.hand_rx, p.hand_ry
    if side < 0 then x, y = p.hand_lx, p.hand_ly end
    if (y < -62 or side > 0 and (p.front_r or 0) > 0.5) == raised then   -- front_r: in front of the face anyway
      local sx, sy = side * 33, -64
      -- The elbow bows outward, less as the arm stretches out
      local reach = math.sqrt((x - sx) ^ 2 + (y - sy) ^ 2)
      local bow = min(max(3, 24 - reach * 0.3), reach * 3)   -- a short arm can only bend so far
      local cx, cy = (sx + x) / 2 + side * bow, (sy + y) / 2 + 5
      D.limb(sx, sy, cx, cy, x, y, 11, c.arms, c.line, 2.6)
      if c.sock then   -- the last part of the same curve
        local t = 0.62
        local ax, ay, bx, by = sx + (cx - sx) * t, sy + (cy - sy) * t, cx + (x - cx) * t, cy + (y - cy) * t
        D.limb(ax + (bx - ax) * t, ay + (by - ay) * t, bx, by, x, y, 9.8, c.sock, c.sock, 0.1)
      end
    end
  end
end

local function draw_tail(D, species, c, p)
  local at = species.tail_pos
  D.push()
  D.translate(at[1], at[2])
  D.rotate(p.head_tilt * 0.5 - p.lean * 0.5 + p.feet_swing * 0.5 - p.ear_perk * 0.08 + p.tail)
  species.tail(D, c, p)
  D.pop()
end

local function draw(D, species, c, p, with_shadow, attach)
  if with_shadow then
    local k = max(0.35, 1 + p.y / 90)
    D.ellipse(p.x, 0, 56 * k, 7 * k, D.alpha(0x000000FF, 0.20 * k))
  end

  D.push()
  D.translate(p.x, p.y)
  D.rotate(p.lean + p.over)
  D.scale((1 + p.squash * 0.5) * p.spin, 1 - p.squash)

  attach("back")

  if species.tail then draw_tail(D, species, c, p) end
  if species.shell then species.shell(D, c, p) end

  -- Body
  local b = p.breath
  D.blob({0, -92, 31, -82, 44, -50 - b, 45, -22, 26, -4, 0, -2, -26, -4, -45, -22, -44, -50 - b, -31, -82},
    c.body, c.line, 2.6)
  D.ellipse(0, -38 - b * 0.6, species.belly[1] + b * 0.5, species.belly[2] + b * 0.6, c.belly)
  if species.chest then species.chest(D, c, p) end
  draw_feet(D, species, c, p)

  D.push(); attach("front"); D.pop()
  draw_arms(D, c, p, false)

  D.push(); D.translate(p.head_x * 0.5, -74); attach("neck"); D.pop()

  -- Head
  local hx, hy = p.head_x, -121 + p.head_y - b * 1.2
  D.ellipse(hx * 0.5, -72, 30, 8, D.alpha(c.line, 0.28))  -- shadow under the chin
  D.push()
  D.translate(hx, hy + 40)   -- the head tilts around the neck
  D.rotate(p.head_tilt)
  D.translate(0, -40)
  D.push(); D.translate(-p.face_x * 4, -48); attach("head_back"); D.pop()   -- wig hair, and hats behind what sticks up (fit.behind)
  if not species.ears_front then draw_ears(D, species, c, p) end
  if species.behind then species.behind(D, c, p) end
  D.blob(species.head, c.head, c.line, 2.6)
  if not species.no_shine then D.ellipse(-p.face_x * 4, -33, 27, 9, 0xFFFFFF1C) end
  if species.ears_front then
    if species.blaze then D.push(); D.translate(p.face_x * 5, p.face_y * 3); species.blaze(D, c); D.pop() end
    draw_ears(D, species, c, p)
  end
  draw_face(D, species, c, p)
  D.push(); D.translate(p.face_x * 9, species.eyes[2] + p.face_y * 6); attach("eyes"); D.pop()
  D.push(); D.translate(-p.face_x * 4, -48); attach("head"); D.pop()
  if c.hat == "ears" and species.wig_ears ~= false then   -- poking through the hair, under what hangs down
    draw_ears(D, species, c, p)
    D.push(); D.translate(-p.face_x * 4, -48); attach("head_over"); D.pop()
  end
  D.pop()

  draw_arms(D, c, p, true)
  D.push(); D.translate(p.hand_rx, p.hand_ry); attach("hand"); D.pop()

  D.pop()
end

local function hit(ear, p, x, y)
  x, y = x - p.x, y - p.y
  local hx, hy = x - p.head_x, y + 121 - p.head_y
  if (hx / 64) ^ 2 + (hy / 54) ^ 2 <= 1 then return "head" end
  for side = -1, 1, 2 do
    if ((hx - side * ear[1]) / ear[3]) ^ 2 + ((hy - ear[2]) / ear[4]) ^ 2 <= 1 then return "head" end
  end
  if (x / 52) ^ 2 + ((y + 44) / 50) ^ 2 <= 1 then return "body" end
end

local function colors(D, skin, species)
  local fur = skin.fur
  local light = skin.light or D.mix(fur, 0xFFF3E0FF, 0.62)
  return {
    thumb = {skin.sock or skin.arms or fur, skin.line or D.mix(fur, 0x2A1420FF, 0.62), 2.6},
    fur   = fur,
    ears  = skin.ears or species.dark_ears and D.mix(fur, 0x3A2030FF, 0.3) or species.accent_ears and skin.accent or fur,
    accent = skin.accent or fur, head = skin.head or species.light_head and not skin.finished and D.mix(fur, light, 0.62) or fur, body = skin.body or fur,
    arms  = skin.arms or fur, feet = skin.sock or skin.feet or species.accent_feet and skin.accent or fur, tail = skin.tail or fur,
    sock  = skin.sock,
    dark  = D.mix(fur, 0x3A2030FF, 0.16),
    light = light, belly = skin.belly or light,
    line  = skin.line or D.mix(fur, 0x2A1420FF, 0.62),
    inner = skin.inner or D.mix(fur, 0xFFB3A7FF, 0.62),
    mask = skin.mask or D.mix(fur, 0x2A1420FF, 0.55), closed = skin.eye or (species.masked or skin.patch) and light or EYE, eye = skin.eye or EYE, visor = skin.visor,
    patch = skin.patch, brow = skin.brow or EYE,
  }
end

local HEAD = {0, -51, 38, -42, 60, -10, 59, 18, 38, 43, 0, 50, -38, 43, -59, 18, -60, -10, -38, -42}
local EAR_HIT = {52, -48, 22, 22}

return function(species)
  species.head = species.head or HEAD
  species.eyes = species.eyes or {25, -3}
  species.mouth = species.mouth or 5
  species.belly = species.belly or {28, 28}
  species.mouth_width = species.mouth_width or 1
  if species.muzzle == nil then species.muzzle = {24, 17} end
  local own, fit = species.hands or {}, {eyes = {species.eyes[1], 14}, cans = 62, cans_y = 50, face = {9, 6}}
  if species.ear_pos then fit.buds = {species.ear_pos[1] + 2, species.ear_pos[2] + 40} end   -- in the ear
  for k, v in pairs(species.fit or {}) do fit[k] = v end
  if fit.buds and not fit.buds.side and fit.ear_cans ~= false then fit.cans, fit.cans_y, fit.ear_cans = fit.buds[1] + 2, fit.buds[2] - 4, true end   -- headphones over the ears
  local char = {
    name = species.name,
    family = "Classic",
    skins = species.skins,
    wig_ears = species.wig_ears ~= false,   -- draws its ears over wigs with ears = true, then "head_over"
    width = species.width or 256, height = species.height or 286, ground = species.ground or 22,
    face = {0, -121},
    top = species.top or -188,
    fit = fit,
    hearts = {spread = 45, y = -165},
    nose = species.nose_y or -110,
    hands = {  -- left x, y, right x, y
      write   = {-36, -34, -3, -61},    -- holding a notepad, pencil at the start of the page
      think   = {-36, -34, 24, -88},    -- same, pencil to the chin
      peer    = {-33, -33, 41, -92},    -- holding a magnifying glass to the right eye
      lowered = {-33, -33, 42, -46},    -- holding it down
      gift    = {-31, -40, 31, -40},    -- both paws around a present
      rest    = {-27, -38, 27, -38},
      cheeks  = {-33, -82, 33, -82},
      up      = {-60, -96, 60, -96},
      wide    = {-62, -88, 62, -88},
      dangle  = {-58, -70, 58, -70},
      rub     = {-27, -38, species.eyes[1] + 5, -113 + species.eyes[2]},   -- right paw on an eye
      cans    = {-fit.cans - (fit.ear_cans and 14 or -2), -169 + fit.cans_y, fit.cans + (fit.ear_cans and 14 or -2), -169 + fit.cans_y},   -- on headphones, from outside
      yawn    = {-66, -104, 21, -84},   -- left stretches out, right covers the mouth
    },
    colors = function(D, skin) return colors(D, skin, species) end,
    draw = function(D, c, p, with_shadow, attach) draw(D, species, c, p, with_shadow, attach) end,
    feet = {27, -11, 21, 16}, half = 45,
    sole = function(p) return 27 - 8 * p.feet_drop, 3 + 16 * p.feet_drop end,   -- under the right foot, like draw_feet
    tail = species.tail and function(D, c, p) draw_tail(D, species, c, p) end,
    hit = function(p, x, y) return hit(species.ear_hit or EAR_HIT, p, x, y) end,
  }
  for k, v in pairs(own) do char.hands[k] = v end
  return char
end
