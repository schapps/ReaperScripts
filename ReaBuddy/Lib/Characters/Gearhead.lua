-- @noindex
-- Gearheads: friendly little machines with a screen for a face. The parts are audio gear:
-- knobs, faders, speaker grilles, level meters. The meter follows playback, and the head
-- pops up on a spring when startled.
-- A species supplies its name, skins, half body width, ears, chin, and optionally a panel
-- and a back (tail or fin; tail = false if it's neither); see GearBear.lua. Only the eyes, cheeks and brows show on the screen.
-- The nose and mouth are real parts below it, drawn by chin(D, c, p, mouth), where mouth(y, w, ink)
-- draws an ordinary one that smiles and yawns. c.ink shows up on any case. accent_feet colors the feet.

local sin, cos, pi, max, min = math.sin, math.cos, math.pi, math.max, math.min

local HOSE, RIB, FOOT, DARK, SCREEN = 0x87929AFF, 0x555F67FF, 0x7A858DFF, 0x23272BFF, 0x14202AFF
local HEAD_Y = -134

-- Rounded box around 0,0 or from x,y. Made once, when a character loads.
local function box(x, y, w, h, r)
  local pts = {}
  for q = 0, 3 do
    local cx = (q == 0 or q == 3) and x + w - r or x + r
    local cy = q < 2 and y + h - r or y + r
    for i = 0, 4 do
      local a = q * pi / 2 + i / 4 * pi / 2
      pts[#pts + 1] = cx + cos(a) * r
      pts[#pts + 1] = cy + sin(a) * r
    end
  end
  return pts
end

local function tri(x0, y0, x1, y1, x2, y2) return {x0, y0, x1, y1, x2, y2} end

-- A knob with a pointer. turn: 0..1 across its range
local function knob(D, x, y, r, turn, cap, ink)
  D.ellipse(x, y, r, r, cap or DARK)
  local a = pi * (0.75 + 1.5 * max(0, min(1, turn)))
  D.line({x + cos(a) * r * 0.15, y + sin(a) * r * 0.15, x + cos(a) * r * 0.8, y + sin(a) * r * 0.8}, ink or 0xFFFFFFFF, max(1.6, r * 0.24))
end

local HEAD_SHADE, HEAD = box(-60, -44, 120, 88, 24), box(-60, -44, 120, 82, 24)
local BEZEL, GLASS = box(-49, -33, 98, 51, 14), box(-46, -30, 92, 45, 12)
local GLARE = {-40, -28, -8, -28, -27, 13, -40, 13, -45, 8, -45, -23}
local NECK = box(-13, -94, 26, 14, 4)

return function(species)
  local W = species.W
  local BODY_SHADE, BODY = box(-W, -84, W * 2, 72, 16), box(-W, -84, W * 2, 66, 16)
  local SHOE = box(-16, -13, 32, 18, 6)
  local METER = box(0, 0, 32, 10, 3)

  -- Small meter: follows playback, otherwise glows slowly in time with its breathing
  local function meter(D, c, p, x, y)
    D.push(); D.translate(x, y)
    D.shape(METER, DARK)
    local v = p.level > 0.03 and p.level or 0.28 + p.breath * 0.1
    local lit = math.floor(v * 6 + 0.5)
    for i = 0, 5 do
      local on = i < lit
      D.shape({3 + i * 4.5, 2.5, 6.4 + i * 4.5, 2.5, 6.4 + i * 4.5, 7.5, 3 + i * 4.5, 7.5},
        on and (i > 4 and c.hot or c.glow) or 0xFFFFFF1E)
    end
    D.pop()
  end

  local function grille(D, c, cols)
    for i = 0, cols - 1 do
      local col = c.bands and c.bands[i % #c.bands + 1] or DARK
      for j = 0, 2 do D.ellipse(-W * 0.62 + i * W * 1.24 / (cols - 1), -51 + j * 8, 2.1, 2.1, col) end
    end
  end

  local function panel(D, c, p)
    if species.panel then return species.panel(D, c, p, knob, meter, grille) end
    if W > 45 then
      knob(D, -30, -68, 6.5, 0.35 + p.breath * 0.02)
      knob(D, -12, -68, 6.5, 0.2 + p.level * 0.7)
      meter(D, c, p, 6, -73)
      grille(D, c, 7)
    else
      meter(D, c, p, -29, -73)
      knob(D, 18, -68, 6.5, 0.2 + p.level * 0.7)
      grille(D, c, 5)
    end
  end

  -- Ribbed hose along a quadratic curve
  local function hose(D, x0, y0, cx, cy, x1, y1, w)
    D.curve(x0, y0, cx, cy, x1, y1, HOSE, w)
    for i = 1, 6 do
      local t = i / 7
      local u = 1 - t
      local x, y = u * u * x0 + 2 * u * t * cx + t * t * x1, u * u * y0 + 2 * u * t * cy + t * t * y1
      local dx, dy = u * (cx - x0) + t * (x1 - cx), u * (cy - y0) + t * (y1 - cy)
      local l = max(0.01, math.sqrt(dx * dx + dy * dy)) * 2 / w
      D.line({x - dy / l, y + dx / l, x + dy / l, y - dx / l}, RIB, 1.6)
    end
  end

  local function draw_arms(D, c, p, raised)
    for side = -1, 1, 2 do
      local x, y = p.hand_rx, p.hand_ry
      if side < 0 then x, y = p.hand_lx, p.hand_ly end
      if (y < -78 or side > 0 and (p.front_r or 0) > 0.5) == raised then   -- front_r: in front of the face anyway
        local sx, sy = side * (W - 3), -66
        local reach = math.sqrt((x - sx) ^ 2 + (y - sy) ^ 2)
        local bow = min(max(6, 36 - reach * 0.3), reach * 3)   -- a short arm can only bend so far
        hose(D, sx, sy, (sx + x) / 2 + side * bow, (sy + y) / 2 + 3, x, y, 9)
        D.ellipse(x, y, 10, 10, c.accent)
        D.ellipse(x, y, 4, 4, DARK)
      end
    end
  end

  local function draw_legs(D, c, p)
    for side = -1, 1, 2 do
      D.push()
      D.translate(side * W * 0.5, -16)
      D.rotate(p.feet_swing + (side < 0 and p.foot_l or p.foot_r))
      local drop = 11 + 13 * p.feet_drop
      D.curve(0, 0, 0, drop / 2, 0, drop, HOSE, 12)
      D.translate(0, drop)
      D.shape(SHOE, species.accent_feet and c.accent or FOOT)
      D.line({-13, 3.6, 13, 3.6}, 0x00000030, 2)
      D.pop()
    end
  end

  -- One eye on the screen, around its own center. s: size
  local function screen_eye(D, c, p, s)
    local open, happy = p.eye_open, p.eye_happy
    if happy > 0.5 then D.curve(-10 * s, 5 * s, 0, -13 * s, 10 * s, 5 * s, c.glow, 5 * s)
    elseif open < 0.22 then D.line({-10 * s, 3 * s, 10 * s, 3 * s}, c.glow, 4.6 * s)
    elseif open > 1.12 then   -- wide: a bigger solid oval. Screen eyes never get pupils
      D.ellipse(0, 0, 11.5 * s, 14 * s, c.glow)
    else   -- a block that lowers from the top
      local h = 23 * min(1, open)
      D.shape({-9 * s, (11.5 - h) * s, 9 * s, (11.5 - h) * s, 9 * s, 11.5 * s, -9 * s, 11.5 * s}, c.glow)
    end
  end

  local function draw_face(D, c, p)
    local fx, fy = p.face_x * 9, p.face_y * 6
    local blush = max(0, p.blush - 0.35)
    if c.patch then   -- rings of it show faintly around the eyes
      for side = -1, 1, 2 do D.ellipse(side * 22 + fx * 0.7, -8 + fy * 0.7, 18, 20, D.alpha(c.glow, 0.2)) end
    end
    for side = -1, 1, 2 do
      D.push()
      D.translate(side * 21 + fx, -9 + fy)
      screen_eye(D, c, p, 1)
      if species.cheeks then
        D.ellipse(side * 13, 18, 8, 4.5, D.alpha(species.cheeks, 0.6 + min(0.4, blush)))
      end
      if species.brows then
        local y = -16 - 4 * p.brow
        D.curve(-side * 7, y + 1.5 - p.brow + p.focus * 1.5, 0, y - 2 + p.focus * 3, side * 8, y + p.brow * 2, c.glow, 4)
      elseif p.focus > 0.1 and p.eye_open > 0.25 then
        D.line({-side * 9, -15.5, side * 9, -16.5}, D.alpha(c.glow, p.focus), 3.4)
      elseif p.brow > 0.1 and p.eye_open > 0.25 then
        local y = -15 - 4 * p.brow
        D.line({-7, y - side * 1.5, 7, y + side * 1.5}, D.alpha(c.glow, p.brow), 3)
      end
      if p.tear > 0.1 then D.shape({side * 11 - 2, 8, side * 11 + 2, 8, side * 11 + 2, 8 + 6 * p.tear, side * 11 - 2, 8 + 6 * p.tear}, 0x7CC4FFFF) end
      if blush > 0.02 and not species.cheeks then
        for k = -1, 1 do D.line({side * 9 + k * 4 + 1.5, 13, side * 9 + k * 4 - 1.5, 18}, D.alpha(c.hot, blush * 2), 2.2) end
      end
      D.pop()
    end
    if (p.sleepy or 0) > 0.69 and p.eye_open < 0.9 and p.eye_happy < 0.2 and p.mouth_open < 0.2 and p.breath > 0.6 and p.doze < 0.2 then   -- z, late at night (not a blink)
      D.line({32, -26, 39, -26, 32, -19, 39, -19}, c.glow, 2)
    end
  end

  local function draw(D, c, p, with_shadow, attach)
    if with_shadow then
      local k = max(0.35, 1 + p.y / 90)
      D.ellipse(p.x, 3, (W + 12) * k, 5.5 * k, D.alpha(0x000000FF, 0.20 * k))
    end
    D.push()
    D.translate(p.x, p.y)
    D.rotate(p.lean + p.over)
    D.scale((1 + p.squash * 0.5) * p.spin, 1 - p.squash)
    attach("back")
    if species.back then D.push(); species.back(D, c, p, box); D.pop() end
    draw_legs(D, c, p)

    -- Neck: a spring that shows when the head pops up
    local pop = p.puff * 16
    if pop > 1 then
      local y0, y1 = -86, HEAD_Y + 42 - pop + p.head_y
      local z = {}
      for i = 0, 8 do z[#z + 1] = (i % 2 == 0 and -8 or 8); z[#z + 1] = y0 + (y1 - y0) * i / 8 end
      D.line(z, RIB, 3)
    else D.shape(NECK, HOSE) end

    D.shape(BODY_SHADE, c.body_shade)
    D.shape(BODY, c.body)
    if c.bands then
      local n = #c.bands
      for i = 1, n do   -- a rainbow stripe around the case
        D.line({-W, -29 + i * 2 - 2, W, -29 + i * 2 - 2}, c.bands[i], 2.2)
      end
    end
    panel(D, c, p)
    D.push(); attach("front"); D.pop()
    draw_arms(D, c, p, false)
    D.push(); D.translate(p.head_x * 0.4, -86); attach("neck"); D.pop()

    D.push()
    D.translate(p.head_x, HEAD_Y + p.head_y - pop + 40)
    D.rotate(p.head_tilt)
    D.translate(0, -40)
    D.push(); D.translate(0, -44); attach("head_back"); D.pop()   -- wig hair, and hats behind the ears (fit.behind)
    for side = -1, 1, 2 do
      D.push()
      species.ear(D, c, p, side, side < 0 and p.ear_l or p.ear_r, knob, box)
      D.pop()
    end
    D.shape(HEAD_SHADE, c.shade)
    D.shape(HEAD, c.case)
    D.shape(BEZEL, DARK)
    D.shape(GLASS, SCREEN)
    D.shape(GLARE, 0xFFFFFF0D)
    draw_face(D, c, p)
    D.push()
    species.chin(D, c, p, function(y, w, ink)
      D.cat_mouth(0, y, w, p.smile, p.mouth_open > 0.08 and p.mouth_open * 0.75 or 0, ink or c.ink, 2.6, c.dark, c.hot)
    end)
    D.pop()
    D.push(); D.translate(p.face_x * 9, -9 + p.face_y * 6); attach("eyes"); D.pop()
    D.push(); D.translate(0, -44); attach("head"); D.pop()
    if c.hat == "ears" and species.wig_ears ~= false then   -- poking through the hair
      for side = -1, 1, 2 do D.push(); species.ear(D, c, p, side, side < 0 and p.ear_l or p.ear_r, knob, box); D.pop() end
      D.push(); D.translate(0, -44); attach("head_over"); D.pop()
    end
    D.pop()

    draw_arms(D, c, p, true)
    D.push(); D.translate(p.hand_rx, p.hand_ry); attach("hand"); D.pop()
    D.pop()
  end

  local function hit(p, x, y)
    x, y = x - p.x, y - p.y
    local hx, hy = x - p.head_x, y - HEAD_Y - p.head_y
    if math.abs(hx) < 62 and math.abs(hy) < 46 then return "head" end
    if math.abs(hx) < 62 and hy < 0 and hy > -(species.ear_height or 62) then return "head" end
    if math.abs(x) < W + 16 and y > -90 and y < 4 then return "body" end
  end

  local function colors(D, skin)
    local shade = skin.shade or D.mix(skin.case, 0x2A2430FF, 0.2)
    local r, g, b = skin.case >> 24 & 255, skin.case >> 16 & 255, skin.case >> 8 & 255
    return {
      body = skin.body or skin.case, body_shade = skin.body and D.mix(skin.body, 0x2A2430FF, 0.2) or shade,
      ear = skin.ear or D.mix(skin.case, 0x2A2430FF, 0.4),
      case = skin.case, shade = shade, accent = skin.accent,
      thumb = {skin.accent, DARK, 2},
      patch = skin.patch,
      glow = skin.glow, hot = skin.hot or 0xFF7B4FFF, light = skin.light or 0xF6F1E6FF, bands = skin.bands,
      dark = DARK, ink = skin.ink or r * 0.3 + g * 0.59 + b * 0.11 < 102 and D.mix(skin.case, 0xF6F1E6FF, 0.7) or DARK, hose = HOSE, rib = RIB,
      face = SCREEN,
      big_eye = function(D2, c, p) screen_eye(D2, c, p, 1.15) end,
    }
  end

  local arm = W + 12
  local fit = {eyes = {21, 16}, cans = 63, cans_y = 44, back = {0, 1.05}, face = {9, 6}}
  for k, v in pairs(species.fit or {}) do fit[k] = v end
  if fit.buds and not fit.buds.side and fit.ear_cans ~= false then fit.cans, fit.cans_y, fit.ear_cans = fit.buds[1] + 2, fit.buds[2] - 4, true end   -- headphones over the ears
  return {
    name = species.name,
    family = "Gearheads",
    skins = species.skins,
    wig_ears = species.wig_ears ~= false,   -- draws its ears over wigs with ears = true, then "head_over"
    width = species.width or 240, height = species.height or 298, ground = 32,
    face = {0, HEAD_Y - 8},
    top = HEAD_Y - (species.ear_height or 62),
    fit = fit,
    hearts = {spread = 45, y = -182},
    nose = HEAD_Y + 20,
    hands = {  -- left x, y, right x, y
      rest    = {-arm, -25, arm, -25},
      cheeks  = {-56, -108, 56, -108},
      up      = {-arm - 14, -118, arm + 14, -118},
      wide    = {-arm - 18, -92, arm + 18, -92},
      dangle  = {-arm - 12, -50, arm + 12, -50},
      rub     = {-arm, -25, 26, HEAD_Y - 3},   -- right hand on an eye
      cans    = {-fit.cans - (fit.ear_cans and 14 or 0), HEAD_Y - 44 + fit.cans_y, fit.cans + (fit.ear_cans and 14 or 0), HEAD_Y - 44 + fit.cans_y},   -- on headphones, from outside
      yawn    = {-arm - 14, -120, 24, -108},
      write   = {-36, -34, -3, -61},
      think   = {-36, -34, 30, -94},
      peer    = {-arm, -25, 38, -112},
      lowered = {-arm, -25, 42, -46},
      gift    = {-31, -40, 31, -40},
    },
    colors = colors,
    draw = draw,
    feet = {W * 0.5, -6, 19, 14}, half = W + 1,
    sole = function(p) return W * 0.5, 13 * p.feet_drop end,   -- under the right shoe, like draw_legs
    tail = species.back and species.tail ~= false and function(D, c, p) D.push(); species.back(D, c, p, box); D.pop() end,
    hit = hit,
  }
end
