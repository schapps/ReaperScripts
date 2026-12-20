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

-- A keyboard held in front, for mashing at during lots of quick edits. Keys under a paw
-- that's down on them light up.
local CASE, CASE_EDGE, KEY, KEY_TOP, KEY_LIT = 0x3A3F47FF, 0x1E2228FF, 0x5A616CFF, 0xDDE2E8FF, 0x7FD8FFFF
Props.focus = {
  front = function(D, p)
    D.translate(0, -29)
    D.scale(p.prop)
    D.shape({-45, -14, 45, -14, 51, 14, -51, 14}, CASE, CASE_EDGE, 1.8)   -- tipped toward us
    D.line({-50, 12.4, 50, 12.4}, 0x00000050, 2.6)
    local down = {}
    for _, h in ipairs({{p.hand_lx, p.hand_ly}, {p.hand_rx, p.hand_ry}}) do
      if h[2] > -34 then down[#down + 1] = h[1] end
    end
    local function key(x0, y0, x1, y1, wide)
      local lit = false
      if not wide then for _, x in ipairs(down) do if x > x0 - 2 and x < x1 + 2 then lit = true end end end
      D.shape({x0, y0 + 1.4, x1, y0 + 1.4, x1, y1 + 1.4, x0, y1 + 1.4}, KEY)
      D.shape({x0, y0, x1, y0, x1, y1, x0, y1}, lit and KEY_LIT or KEY_TOP)
    end
    for row = 0, 2 do
      local y, w = -10.5 + row * 6.2, 43 + row * 1.5
      for k = 0, 9 do
        local x = -w + 1.5 + k * (2 * w - 3) / 10
        key(x + 0.6, y, x + (2 * w - 3) / 10 - 0.6, y + 4.4)
      end
    end
    key(-46, 8.4, -28, 11.6, true)
    key(-25, 8.4, 25, 11.6, true)   -- space bar
    key(28, 8.4, 46, 11.6, true)
  end,
}

-- A little synth, for playing along with a MIDI keyboard. Its keys face the buddy, so from out
-- here it's seen from the back: knobs and screen nearest us, low notes on the right. The key a
-- paw just played lights up (p.press_l, p.press_r: 1 just played, fading).
local SYNTH, SYNTH_EDGE, IVORY, IVORY_EDGE, EBONY, SCREEN = 0x2E3440FF, 0x171B22FF, 0xF4F1EAFF, 0xB9B4A8FF, 0x23262DFF, 0x5FE3C0FF
local WHITES, BLACK_AFTER = 15, {[0] = true, [1] = true, [3] = true, [4] = true, [5] = true}
Props.keys = {
  front = function(D, p)
    D.translate(0, -22)
    D.scale(p.prop)
    D.shape({-50, -17, 50, -17, 54, 14, -54, 14}, SYNTH, SYNTH_EDGE, 1.8)   -- tipped toward us
    D.line({-53, 12.4, 53, 12.4}, 0x00000050, 2.6)
    local x0, x1, top, bottom = -47, 47, -15, 1
    local w = (x1 - x0) / WHITES
    local lit = {}
    for _, h in ipairs({{p.hand_lx, p.press_l}, {p.hand_rx, p.press_r}}) do
      if h[2] > 0.05 then lit[math.floor((h[1] - x0) / w)] = h[2] end
    end
    for k = 0, WHITES - 1 do
      local a = x0 + k * w
      local col = lit[k] and D.mix(IVORY, 0x7FD8FFFF, min(1, lit[k] * 1.6)) or IVORY
      D.shape({a + 0.4, top, a + w - 0.4, top, a + w - 0.4, bottom, a + 0.4, bottom}, col, IVORY_EDGE, 0.8)
    end
    for k = 0, WHITES - 2 do   -- counted from the right, where the low notes are
      if BLACK_AFTER[k % 7] then
        local a = x1 - (k + 1) * w
        D.shape({a - w * 0.3, bottom - 9.5, a + w * 0.3, bottom - 9.5, a + w * 0.3, bottom, a - w * 0.3, bottom}, EBONY)
      end
    end
    D.ellipse(41, 7.5, 3, 3, 0xC9CED6FF, SYNTH_EDGE, 1)   -- knobs
    D.ellipse(32, 7.5, 3, 3, 0xC9CED6FF, SYNTH_EDGE, 1)
    D.line({41, 7.5, 42.2, 5.2}, SYNTH_EDGE, 1.2)
    D.line({32, 7.5, 30.4, 5.4}, SYNTH_EDGE, 1.2)
    D.shape({-44, 4.5, -26, 4.5, -26, 10.5, -44, 10.5}, SCREEN, SYNTH_EDGE, 1)   -- little screen
    D.line({-41, 7.5, -38, 6, -35, 9, -32, 6.5, -29, 8}, 0x1E5E4FFF, 1.2)
  end,
}

-- An open paw held up for a high five, palm out. p.palm: 0..1
local function palm(D, p, c)
  local k, col, ink, w = min(1.4, p.palm), c.thumb[1], c.thumb[2], c.thumb[3]
  local pad = D.mix(col, 0xFF9DA6FF, 0.6)
  D.push(); D.scale(k)
  for q = -1.5, 1.5 do D.ellipse(q * 6.4, -11.5 + q * q * 1.9, 4.8, 5.6, col, ink, w) end
  D.ellipse(0, 0, 12, 11, col, ink, w)
  for q = -1.5, 1.5 do
    local x, y = q * 6.4, -11 + q * q * 1.9
    D.ellipse(x, y + 1, 4, 5, col)   -- no line between fingers and palm
    D.ellipse(x, y - 0.5, 2.3, 2.7, pad)
  end
  D.ellipse(0, 1.5, 6, 4.6, pad)
  D.pop()
end

-- What the right paw does by itself: the thumb of a thumbs up, on top of it, or opening up
-- for a high five. c.thumb = {color, ink, ink width}
function Props.thumb(D, spot, p, c)
  if spot == "hand" and p.palm > 0.05 then palm(D, p, c) end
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

-- Things on the ground around the buddy, so they don't move along with it --------------------

-- The focus timer's hourglass. y: its middle
Props.GLASS = {x = -91, y = -29, reach = 20, tall = 31}
local WOOD, WOOD_EDGE = 0xB9793FFF, 0x6B4322FF

-- Half the width of the glass at a distance from the middle
local function bulb(y) return 2 + 10.5 * math.sqrt(min(1, math.abs(y) / 17)) end

-- The part of the glass between two heights, y0 above y1
local function sand(D, y0, y1, col)
  if y1 - y0 < 0.4 then return end
  local pts = {}
  for k = 0, 6 do local y = y0 + (y1 - y0) * k / 6; pts[#pts + 1] = bulb(y) - 1.6; pts[#pts + 1] = y end
  for k = 6, 0, -1 do local y = y0 + (y1 - y0) * k / 6; pts[#pts + 1] = 1.6 - bulb(y); pts[#pts + 1] = y end
  D.shape(pts, col, nil, nil, true)
end

local function hourglass(D, p)
  local G = Props.GLASS
  D.ellipse(G.x, 0, 19 * p.glass, 3.6 * p.glass, 0x00000030)
  D.translate(G.x, 0)
  D.scale(p.glass)
  D.translate(0, G.y + 10 * min(1, math.abs(p.tip)))   -- lower when it lies down
  D.rotate(p.flip * math.pi + p.tip * math.pi / 2)
  local col = D.mix(0xF2A93BFF, 0x5FC2B0FF, max(0, min(1, p.calm)))
  local glass = {}
  for k = -6, 6 do glass[#glass + 1] = bulb(k / 6 * 22); glass[#glass + 1] = k / 6 * 22 end
  for k = 6, -6, -1 do glass[#glass + 1] = -bulb(k / 6 * 22); glass[#glass + 1] = k / 6 * 22 end
  D.shape(glass, 0xDDF1FAB0, 0x5D7886FF, 1.8, true)
  -- The level goes by volume, roughly, so it's quick near the neck and slow where it's wide
  local done = max(0, min(1, p.sand))
  sand(D, -17 * (1 - done) ^ 0.6, -0.5, col)
  sand(D, 21 - 17 * (1 - (1 - done) ^ 0.6), 21, col)
  if done > 0 and done < 1 and math.abs(p.tip) < 0.5 then D.line({0, -2, 0, 20}, col, 1.8) end
  D.curve(-7.5, -17, -9, -11, -5, -6, 0xFFFFFFB0, 1.8)
  for q = -1, 1, 2 do
    D.line({q * 14.5, -24, q * 14.5, 24}, WOOD_EDGE, 4.2)
    D.line({q * 14.5, -24, q * 14.5, 24}, WOOD, 2)
    D.shape({-18.5, q * 25 - 3.4, 18.5, q * 25 - 3.4, 18.5, q * 25 + 3.4, -18.5, q * 25 + 3.4}, WOOD, WOOD_EDGE, 1.6)
  end
end

-- Flags for new markers and regions, the first one planted by hand. A marker gets a pennant,
-- a region a wide banner between two poles.
Props.FLAG = {x = 70, grip = -27, lift = 34, tall = 62}
local SPOTS = {{0, 0, 1}, {14, -3, 1.24}, {29, 1, 0.8}}   -- x and y from the first one, and size
local function flag(D, kind)
  local top = -Props.FLAG.tall
  D.line({0, 0, 0, top}, 0x6A5A4AFF, 4.4)
  D.line({0, 0, 0, top}, 0xE9DCC3FF, 2.2)
  if kind == "region" then
    D.blob({1, top + 3, 8, top + 1, 16, top + 5, 23, top + 3, 23, top + 21, 16, top + 23, 8, top + 19, 1, top + 21}, 0x4FA3E3FF, 0x22567FFF, 1.6)
    D.line({7, top + 8, 5, top + 11.5, 7, top + 15}, 0xFFFFFFFF, 2)
    D.line({17, top + 9.5, 19, top + 13, 17, top + 16.5}, 0xFFFFFFFF, 2)
    D.line({6, top + 11.5, 18, top + 13}, 0xFFFFFFFF, 2)
  else
    D.shape({1, top + 2, 22, top + 11, 1, top + 21}, 0xEE5A4FFF, 0x8C2A25FF, 1.6)
  end
  D.ellipse(0, top - 1, 3, 3, 0xFFD257FF, 0x9A6E1EFF, 1.2)
end

-- A big knob on a stand on the left, for turning along with an FX parameter. p.knob: how far out it is;
-- p.knob_v: the parameter's value, 0..1, all the way left to all the way right.
Props.KNOB = {x = -94, y = -92, r = 20, sweep = 0.75 * math.pi}
local KNOB_PLATE, KNOB_EDGE, KNOB_CAP, KNOB_LIT = 0x2E3440FF, 0x171B22FF, 0xC9CED6FF, 0x5FE3C0FF
local function knob(D, p)
  local K = Props.KNOB
  D.ellipse(K.x, 0, 16 * p.knob, 3.4 * p.knob, 0x00000030)
  D.translate(K.x, 0)
  D.scale(p.knob)
  D.shape({-9, 0, 9, 0, 6, -5, -6, -5}, KNOB_PLATE, KNOB_EDGE, 1.6)   -- foot
  D.line({0, -4, 0, K.y + 18}, KNOB_EDGE, 6)
  D.line({0, -4, 0, K.y + 18}, 0x5A616CFF, 3)
  D.translate(0, K.y)
  D.ellipse(0, 0, K.r + 11, K.r + 11, KNOB_PLATE, KNOB_EDGE, 2)
  local v = max(0, min(1, p.knob_v))
  local function at(t, r) local a = -K.sweep + 2 * K.sweep * t; return sin(a) * r, -math.cos(a) * r end
  for k = 0, 10 do   -- ticks, lit up to the value
    local x0, y0 = at(k / 10, K.r + 4)
    local x1, y1 = at(k / 10, K.r + 8.5)
    D.line({x0, y0, x1, y1}, k / 10 <= v + 0.001 and KNOB_LIT or 0x5A616CFF, 2.2)
  end
  D.ellipse(0, 2, K.r, K.r, KNOB_EDGE)
  D.ellipse(0, 0, K.r, K.r, KNOB_CAP, KNOB_EDGE, 1.8)
  local px, py = at(v, K.r - 3)
  D.line({px * 0.35, py * 0.35, px, py}, 0x2A2F38FF, 3.6)   -- the pointer
  D.curve(-12, -8, -8, -15, 0, -16.5, 0xFFFFFF90, 2)
end

-- flags: the kind of each one that's up, from Motion.lua. The transform is at 0,0 on the ground.
function Props.scene(D, p, flags, c)
  if (p.spot or 0) > 0.02 then   -- a spotlight from above, for a soloed track
    local a = min(1, p.spot)
    D.shape({-20, -260, 20, -260, 84, 0, -84, 0}, 0xFFF3B000 | math.floor(0x14 * a))   -- a soft edge
    D.shape({-12, -260, 12, -260, 62, 0, -62, 0}, 0xFFF3B000 | math.floor(0x1C * a))
    D.ellipse(0, 0, 70, 10, 0xFFF3B000 | math.floor(0x40 * a))
  end
  if p.glass > 0.02 then D.push(); hourglass(D, p); D.pop() end
  if p.knob > 0.02 then
    D.push(); knob(D, p); D.pop()
    if p.knob_grip > 0.5 then paw(D, c, p.hand_lx, p.hand_ly, 9.5) end   -- on top of it
  end
  local F = Props.FLAG
  for _, k in ipairs({2, 3, 1}) do   -- back to front
    local out = p["flag" .. k] * SPOTS[k][3]
    if flags[k] and out > 0.02 then
      D.push()
      D.translate(F.x + SPOTS[k][1], SPOTS[k][2] - (k == 1 and p.flag_up * F.lift or 0))
      if k > 1 or p.flag_up < 0.3 then D.ellipse(0, 0, 7 * out, 2.4 * out, 0x00000038) end
      D.rotate(k == 2 and 0.08 or k == 3 and -0.03 or 0.04)
      D.scale(out)
      flag(D, flags[k])
      D.pop()
    end
  end
  if #flags > 0 and p.flag_grip > 0.5 then paw(D, c, p.hand_rx, p.hand_ry, 9.5) end
end

function Props.draw(D, activity, spot, p, c)
  local f = p.prop > 0.02 and Props[activity] and Props[activity][spot]
  if not f then return end
  D.push(); f(D, p, c); D.pop()
end

return Props
