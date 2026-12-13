-- @noindex
-- Things the buddy takes out for an activity. Each has a drawing per accessory spot:
-- "front" is under the paws, "hand" is the right paw, over everything else. c is the
-- character's palette. p.prop is how far out it is (0..1).

local max, min, sin = math.max, math.min, math.sin

local Props = {}

-- A paw drawn again on top of something it holds, at x, y
local function paw(D, c, x, y, r) D.ellipse(x, y, r, r * 0.92, c.thumb[1], c.thumb[2], c.thumb[3]) end

-- Notepad and pencil. p.ink: lines written on the page so far, 0..4
Props.notes = {
  front = function(D, p)
    D.translate(-6, -42)
    D.rotate(-0.07)
    D.scale(p.prop)
    D.shape({-22, -25, 22, -25, 22, 27, -22, 27}, 0x8A6A3CFF)             -- cardboard
    D.shape({-22, -27, 22, -27, 22, 24, -22, 24}, 0xFFF3C4FF, 0xC9AE74FF, 1.2)
    D.shape({-22.6, -29, 22.6, -29, 22.6, -21, -22.6, -21}, 0xD9604CFF)   -- binding
    for i = 0, 3 do
      local y = -11 + i * 9
      D.line({-17, y + 3, 17, y + 3}, 0xA9C4D888, 1)
      local done = max(0, min(1, p.ink - i))
      if done > 0.03 then
        local pts, n = {}, 14
        for k = 0, n do
          local t = k / n * done
          pts[#pts + 1] = -15 + t * (i % 2 == 0 and 29 or 22)
          pts[#pts + 1] = y + sin(t * 34 + i * 2) * 2.3
        end
        D.line(pts, 0x4A4A66FF, 1.6)
      end
    end
  end,
  hand = function(D, p)
    D.rotate(1.15)          -- tip down and to the left
    D.scale(p.prop)
    D.shape({-2.8, -24, 2.8, -24, 2.8, 11, -2.8, 11}, 0xF2B53CFF, 0xA8741FFF, 1)
    D.shape({-2.8, -30, 2.8, -30, 2.8, -26, -2.8, -26}, 0xEE8C92FF)
    D.shape({-2.8, -26.5, 2.8, -26.5, 2.8, -23, -2.8, -23}, 0xB9C0C8FF)
    D.shape({-2.8, 11, 2.8, 11, 0, 19}, 0xF1D5A8FF)
    D.shape({-1.1, 16, 1.1, 16, 0, 19.5}, 0x33241FFF)
  end,
}

-- Magnifying glass. p.peer: how much it's held up to the eye, which looks huge through it.
Props.search = {
  hand = function(D, p, c)
    D.rotate(-0.52)         -- lens up and toward the face
    D.scale(p.prop)
    D.shape({-3.4, -14, 3.4, -14, 4, 11, -4, 11}, 0x6B4430FF, 0x4A2E22FF, 1)
    D.shape({-2.6, -18, 2.6, -18, 2.6, -13, -2.6, -13}, 0xD9B45BFF)
    D.translate(0, -35)
    D.rotate(0.52)
    if p.peer > 0.5 then D.ellipse(0, 0, 18, 18, c.face or c.fur) end
    D.ellipse(0, 0, 18, 18, 0xCFEFFF38)
    if p.peer > 0.5 and c.big_eye then c.big_eye(D, c, p)   -- the character draws its own
    elseif p.peer > 0.5 then
      local open = max(0.08, min(1.1, p.eye_open))
      local x, y = p.face_x * 4, p.face_y * 3
      if open < 0.25 then D.curve(-11, -1, 0, 7, 11, -1, 0x33241FFF, 3.2)
      else
        D.ellipse(x, y, 12.5, 12.5 * open, 0x33241FFF)
        D.ellipse(x - 3.8, y - 4.2 * open, 3.8, 3.8 * open, 0xFFFFFFFF)
        D.ellipse(x + 3.8, y + 4.4 * open, 1.7, 1.7 * open, 0xFFFFFFB0)
      end
    end
    D.ellipse(0, 0, 18, 18, nil, 0xD9B45BFF, 3.6)
    D.curve(-12, -4, -10, -11, -3, -13, 0xFFFFFFB0, 2)   -- glint
  end,
}

-- A wrapped present, held in front with both paws
Props.gift = {
  front = function(D, p)
    D.translate(0, -44)
    D.scale(p.prop)
    D.shape({-25, -14, 25, -14, 25, 26, -25, 26}, 0x6FA8DCFF, 0x3F6F9EFF, 1.4)
    D.shape({-5, -14, 5, -14, 5, 26, -5, 26}, 0xFFD666FF)
    D.shape({-28, -22, 28, -22, 28, -10, -28, -10}, 0x82B8E8FF, 0x3F6F9EFF, 1.4)
    D.shape({-5.5, -22, 5.5, -22, 5.5, -10, -5.5, -10}, 0xFFD666FF)
    for side = -1, 1, 2 do   -- bow
      D.blob({0, -23, side * 7, -33, side * 17, -33, side * 16, -24, side * 7, -21}, 0xFFD666FF, 0xC99A2EFF, 1.2)
    end
    D.ellipse(0, -24, 4.2, 4, 0xFFE28AFF, 0xC99A2EFF, 1.2)
  end,
}

-- A big cardboard box, labeled with a marker. Drawn over the arms, so they don't cover the label.
local LABEL = {   -- S U B P R O J, each 7 wide and 12 tall
  {7, 1.8, 4.8, 0, 1.4, 0.8, 0.5, 3.4, 2.6, 5.4, 5.6, 6.8, 6.6, 9.4, 4, 12, 0, 10.6},
  {0, 0, 0.2, 8.6, 1.6, 11.4, 3.6, 12, 5.6, 11.2, 6.8, 8.6, 7, 0},
  {0.4, 6, 4.6, 6.2, 6.6, 8, 6.2, 10.8, 4, 12, 0, 12, 0, 0, 4, 0, 6, 1.6, 5.8, 4.4, 3.6, 6},
  {0, 12, 0, 0, 4.4, 0, 6.8, 1.8, 6.7, 4.6, 4.4, 6.6, 0.4, 6.6},
  {0, 12, 0, 0, 4.4, 0, 6.6, 1.8, 6.4, 4.4, 4.2, 6.2, 0.4, 6.4, 3.4, 6.4, 7, 12},
  {3.5, 0, 1, 1.8, 0, 6, 1, 10.2, 3.5, 12, 6, 10.2, 7, 6, 6, 1.8, 3.5, 0, 2.6, 0.5},
  {2.4, 0, 6.6, 0, 6.6, 8.6, 5.2, 11.4, 2.8, 12, 0.4, 9.8},
}
Props.box = {
  hand = function(D, p, c)
    D.translate(-p.hand_rx, -p.hand_ry)   -- back to the middle of the body
    local x, y = (p.hand_lx + p.hand_rx) / 2, (p.hand_ly + p.hand_ry) / 2
    D.push()
    D.translate(x, y)
    D.rotate((p.hand_ry - p.hand_ly) * 0.008)
    D.scale(p.prop)
    D.shape({-41, -38, 41, -38, 46, -26, -46, -26}, 0x7A5533FF, 0x6B4726FF, 1.6)   -- inside
    for q = -1, 1, 2 do   -- open flaps
      D.push(); D.scale(q, 1)
      D.shape({41, -38, 57, -42, 61, -32, 46, -26}, 0xDDB27CFF, 0x6B4726FF, 1.6)
      D.pop()
    end
    D.shape({-46, -26, 46, -26, 45, 28, -45, 28}, 0xC9965AFF, 0x6B4726FF, 1.8)
    D.shape({-45, 20, 45, 20, 45, 27, -45, 27}, 0x8A5E3438)
    D.shape({-8, -25, 8, -25, 8, -17, 4, -15, 0, -17, -4, -15, -8, -17}, 0xEAD3A4C8, nil, nil, true)   -- tape
    D.translate(-33.5, -10.5)
    D.rotate(-0.02)
    D.scale(1.03, 1.45)
    for i, l in ipairs(LABEL) do
      D.push(); D.translate((i - 1) * 9.7, i % 2 * 0.7); D.line(l, 0x2B2430FF, 2.1); D.pop()
    end
    D.pop()
    if p.prop > 0.6 then
      paw(D, c, p.hand_lx, p.hand_ly, 9.5)
      paw(D, c, p.hand_rx, p.hand_ry, 9.5)
    end
  end,
}

-- An easel with a rainbow being painted on it (p.ink: bands so far, 0..4), a brush, and a
-- palette in the left paw. Motion.lua moves the paw along the same arcs.
Props.EASEL = {x = 80, y = -45, r = 20, band = 4.4, reach_x = 15, reach_y = -13}
local PAINTS = {0xE8625FFF, 0xF2B23CFF, 0x5DB56AFF, 0x4C92DBFF}
Props.paint = {
  front = function(D, p)
    local e = Props.EASEL
    D.translate(e.x, 0)
    D.scale(p.prop)
    local WOOD, EDGE = 0xB98450FF, 0x7A5230FF
    D.line({0, -92, 4, -6}, EDGE, 4)
    for q = -1, 1, 2 do
      D.line({q * 2, -101, q * 21, 0}, EDGE, 6.4)
      D.line({q * 2, -100, q * 20.6, -1.4}, WOOD, 4)
    end
    D.shape({-25, -86, 25, -86, 25, -38, -25, -38}, 0xFFFCF3FF, 0xC9BDA4FF, 1.6)
    for i = 0, 3 do
      local done = max(0, min(1, p.ink - i))
      if done > 0.03 then
        local pts, r = {}, e.r - i * e.band
        for k = 0, 12 do
          local a = math.pi * (1 + k / 12 * done)
          pts[#pts + 1] = math.cos(a) * r
          pts[#pts + 1] = e.y + sin(a) * r * 1.5
        end
        D.line(pts, PAINTS[i + 1], e.band + 0.8)
      end
    end
    D.shape({-28, -38, 28, -38, 28, -32, -28, -32}, WOOD, EDGE, 1.4)
  end,
  hand = function(D, p, c)
    D.push()   -- brush, pointing up at the canvas
    D.rotate(math.atan(Props.EASEL.reach_x, -Props.EASEL.reach_y))
    D.scale(p.prop)
    D.shape({-1.6, -11, 1.6, -11, 2.4, 6, 1.2, 17, -1.2, 17, -2.4, 6}, 0xD9604CFF, 0x8E372BFF, 1)
    D.shape({-2.4, -14, 2.4, -14, 2, -9, -2, -9}, 0xC6CCD3FF)
    D.shape({-2.6, -13.6, -2.9, -17, 0, -22, 2.9, -17, 2.6, -13.6}, PAINTS[min(4, math.floor(p.ink) + 1)])
    D.pop()
    D.translate(p.hand_lx - p.hand_rx, p.hand_ly - p.hand_ry)
    D.push()
    D.translate(5, -5)
    D.rotate(-0.2)
    D.scale(p.prop)
    D.blob({-20, -2, -12, -14, 4, -16, 19, -9, 21, 4, 11, 12, 3, 8, -5, 12, -16, 10}, 0xDDB27CFF, 0x7A5230FF, 1.6)
    for i, s in ipairs({{-11, -5}, {-2, -10}, {8, -9}, {14, -1}}) do D.ellipse(s[1], s[2], 3.7, 3.2, PAINTS[i]) end
    D.ellipse(10, 6, 2.8, 2.4, 0xFFFFFFFF)
    D.pop()
    if p.prop > 0.6 then D.ellipse(0, 1, 5, 4.4, c.thumb[1], c.thumb[2], min(2.6, c.thumb[3])) end   -- thumb
  end,
}

-- A media item being snipped into pieces with scissors. p.ink: cuts so far, 0..4, with the
-- blades closing halfway through each. Motion.lua lines the scissors up with the next cut.
Props.ITEM = {x = 2, y = -9, length = 60, piece = 13}
local ITEM, ITEM_EDGE, WAVE = 0x6DBE8CFF, 0x2F6B48FF, 0x1F4A33FF
local function item(D, x0, x1, alpha)   -- from x0 to x1, with its part of the waveform
  D.shape({x0, -11, x1, -11, x1, 11, x0, 11}, D.alpha(ITEM, alpha), D.alpha(ITEM_EDGE, alpha), 1.4)
  D.line({x0 + 0.6, -8.6, x1 - 0.6, -8.6}, D.alpha(ITEM_EDGE, alpha * 0.45), 4)
  for x = math.ceil((x0 + 1.5) / 3.25) * 3.25, x1 - 1.5, 3.25 do
    local h = 1 + 5.5 * math.abs(sin(x * 0.242)) * (0.65 + 0.35 * sin(x * 2.1))
    D.line({x, 2 - h, x, 2 + h}, D.alpha(WAVE, alpha), 1.7)
  end
end
Props.split = {
  front = function(D, p)
    local I = Props.ITEM
    D.translate(p.hand_lx + I.x, p.hand_ly + I.y)
    D.scale(p.prop)
    local cuts = math.floor(p.ink)
    local f = p.ink - cuts
    local x1 = I.length - cuts * I.piece
    if f < 0.5 then item(D, -6, x1, 1)
    else
      local t = (f - 0.5) * 2   -- the piece drops off
      item(D, -6, x1 - I.piece, 1)
      D.translate(x1 - I.piece / 2 + 5 * t, 46 * t * t)
      D.rotate(t * 0.9)
      D.translate(-x1 + I.piece / 2, 0)
      item(D, x1 - I.piece, x1, 1 - t * t)
    end
  end,
  hand = function(D, p, c)
    D.scale(p.prop)
    local f = p.ink % 1
    local open = f < 0.2 and 0.2 + f * 1.1 or f < 0.5 and 0.42 * (0.5 - f) / 0.3 or 0.2 * min(1, (f - 0.5) * 3)
    D.translate(0, -13)   -- the screw
    for q = -1, 1, 2 do
      D.push()
      D.scale(q, 1)
      D.rotate(open * 0.85)
      D.shape({-2.6, 3, -2.8, -6, -0.4, -33, 2.8, -8, 2.6, 3}, q < 0 and 0xC3CBD3FF or 0xE3E9EEFF, 0x68727CFF, 1.1)
      D.line({0, 2, -4.5, 9}, 0xE2574CFF, 4.6)
      D.ellipse(-7.5, 15.5, 6.2, 7.6, nil, 0x8E2F28FF, 5.6)
      D.ellipse(-7.5, 15.5, 6.2, 7.6, nil, 0xE2574CFF, 3.6)
      D.pop()
    end
    D.ellipse(0, 0, 1.9, 1.9, 0x68727CFF)
  end,
}

-- The thumb of a thumbs up, on top of the right paw. c.thumb = {color, ink, ink width}
function Props.thumb(D, spot, p, c)
  if spot ~= "hand" or p.thumb < 0.05 then return end
  local k = min(1.15, p.thumb)
  D.limb(-4, -2, -8, -8 * k, -5, -14.5 * k, 6, c.thumb[1], c.thumb[2], c.thumb[3])
end

-- A blanket, pulled up to the chest, for saying goodnight. p.blanket: 0..1
function Props.blanket(D, spot, p, char)
  if spot ~= "front" or p.blanket < 0.03 then return end
  local w = char.fit.blanket or 66
  D.push()
  D.scale(1, p.blanket)
  D.blob({-w + 14, -58, 0, -62, w - 14, -58, w, -24, w + 2, 2, 0, 8, -w - 2, 2, -w, -24}, 0x7F8FD0FF, 0x515E9CFF, 2.2)
  for i = -1, 1 do for j = 0, 1 do
    local x = (i + j * 0.5 - 0.25) * w * 0.62
    D.ellipse(x, -30 + j * 20, 3.2, 3.2, 0xFFE9A0FF)
  end end
  D.blob({-w + 13, -62, 0, -67, w - 13, -62, w - 8, -46, 0, -51, -w + 8, -46}, 0xF3EDDFFF, 0xC4BBA5FF, 1.8)   -- folded edge
  D.pop()
end

function Props.draw(D, activity, spot, p, c)
  local f = p.prop > 0.02 and Props[activity] and Props[activity][spot]
  if not f then return end
  D.push(); f(D, p, c); D.pop()
end

return Props
