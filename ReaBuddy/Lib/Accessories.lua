-- @noindex
-- Things to wear. One per slot: head, eyes, neck, back. Each is drawn at the character's
-- accessory spot of the same name (see Characters.lua), so it fits everyone; a character
-- adjusts placement with its fit table:
--   head = {x, y, scale}, eyes = {distance from the middle, lens radius}, neck = {y, scale},
--   back = {y, scale}, cans = middle of the head to each headphone cup, cans_y = down to
--   them, cans_arch = extra height for the band, blanket = half its width, cap
--   = like head, for the nightcap, halo = how much higher it floats. All optional.
--
-- To add one: an id (goes in the save file, so never rename one), name, slot, price, and
-- draw(D, p, fit). Hats sit on y = 0 with the head below. Neckwear centers on y = 10.
-- Optional: icon = {x, y}, moves its shop picture. For headwear, small = true sits with the
-- character's own hair and stays on for recording, and tall = true (only needed with small)
-- puts expressions beside it instead of on top.

local sin, cos, pi, max = math.sin, math.cos, math.pi, math.max
local min = math.min

local A = {}

A.SLOTS = {"head", "eyes", "neck", "back"}

local GOLD, INK = 0xF3C14BFF, 0x33241FFF

local function glasses(D, gap, r, frame, bridge)
  D.curve(-gap + r, -1, 0, -5, gap - r, -1, frame, bridge)
  for q = -1, 1, 2 do D.line({q * (gap + r), -2, q * (gap + r + 8), -5}, frame, bridge) end
end

local function headphones(D, fit, band, shine, cup, pad)
  local w, drop, arch = fit.cans, fit.cans_y, fit.cans_arch or 0
  D.curve(-w, drop - 10, 0, -drop - 18 - arch, w, drop - 10, band, 8)
  D.curve(-w + 4, drop - 24, 0, -drop - 4 - arch, w - 4, drop - 24, shine, 3)
  for q = -1, 1, 2 do
    D.blob({q * (w - 9), drop - 17, q * (w + 5), drop - 15, q * (w + 8), drop, q * (w + 5), drop + 15, q * (w - 9), drop + 17}, cup, pad, 2.4)
    D.ellipse(q * (w - 9), drop, 6, 17, pad)
  end
end

-- Points along joined quadratic curves: a start, then {control x, y, end x, y} for each
local function path(x, y, ...)
  local pts = {x, y}
  for _, c in ipairs({...}) do
    for i = 1, 7 do
      local t = i / 7
      local u = 1 - t
      pts[#pts + 1] = u * u * x + 2 * u * t * c[1] + t * t * c[3]
      pts[#pts + 1] = u * u * y + 2 * u * t * c[2] + t * t * c[4]
    end
    x, y = c[3], c[4]
  end
  pts[#pts], pts[#pts - 1] = nil, nil   -- back at the start
  return pts
end
local HORN = path(-9, 5, {-9, -15, 10, -30}, {7, -12, 10, 3}, {1, 9, -9, 5})
local BAT = path(0, 0, {2, -30, 25, -46}, {50, -44, 69, -18}, {55, -18, 51, -1}, {39, -8, 31, 11}, {20, 1, 6, 18}, {0, 10, 0, 0})

local function star(x, y, r, inner)
  local pts = {}
  for i = 0, 9 do
    local a, l = -pi / 2 + i * pi / 5, i % 2 == 0 and r or r * inner
    pts[#pts + 1], pts[#pts + 2] = x + cos(a) * l, y + sin(a) * l
  end
  return pts
end

-- How far wings are lifted: they flap in the air and breathe on the ground
local function flapping(p) return p.y < -2 and sin(p.y * 0.35) * 0.35 or 0.04 * p.breath end

A.list = {
  {id = "beanie", name = "Beanie", slot = "head", price = 40, draw = function(D, p)
    D.blob({-31, 8, -29, -14, -16, -29, 0, -33, 16, -29, 29, -14, 31, 8, 0, 4}, 0x4C8DA6FF, 0x35687CFF, 1.6)
    for i = -1, 1 do D.curve(i * 11, -27 + math.abs(i) * 3, i * 15, -14, i * 15, 0, 0x35687CFF, 1.8) end
    D.blob({-33, 1, 0, -5, 33, 1, 33, 13, 0, 7, -33, 13}, 0xE9DFCBFF, 0xB9AD93FF, 1.6)
    for i = -3, 3 do D.line({i * 8.5, -1 + i * i * 0.5, i * 8.5, 6 + i * i * 0.5}, 0xC9BDA3FF, 1.8) end
    D.ellipse(0, -36, 9, 9, 0xE9DFCBFF, 0xB9AD93FF, 1.6)
  end},
  {id = "party", name = "Party hat", slot = "head", price = 50, draw = function(D, p)
    D.rotate(0.12)
    D.shape({-20, 4, 0, -45, 20, 4}, 0xE8729AFF, 0xB84B72FF, 1.6)
    D.line({-14.6, -9, 16.5, -4}, 0xFFE28AFF, 4.5)
    D.line({-9, -23, 10, -20}, 0xFFE28AFF, 4.5)
    D.curve(-20, 4, 0, 9, 20, 4, 0xFFE28AFF, 4)
    for i = 0, 4 do   -- tassel
      local a = -pi / 2 + (i - 2) * 0.55 + p.head_tilt
      D.line({0, -45, cos(a) * 12, -45 + sin(a) * 12}, i % 2 == 0 and 0x7DB5DFFF or 0xFFE28AFF, 3)
    end
  end},
  {id = "windscreen", name = "Fluffy windscreen", slot = "head", price = 90, draw = function(D, p)
    local function tufts(n, col, w, s, len)
      for i = 0, n - 1 do
        local a = i / n * 2 * pi
        local l, a2 = len + (i * 7 % 4) * 1.5, a + 0.16 + p.head_tilt
        D.line({cos(a) * 25 * s, -17 + sin(a) * 19 * s, cos(a2) * (25 * s + l), -17 + sin(a2) * (19 * s + l)}, col, w)
      end
    end
    tufts(30, 0x74777EFF, 5, 1, 7)
    D.ellipse(0, -17, 28, 22, 0x92969DFF)
    tufts(18, 0xA9ADB4FF, 3, 0.6, 5)
    tufts(10, 0xC6CACFFF, 2.6, 0.22, 5)
  end},
  {id = "cans", name = "Headphones", slot = "head", price = 100, icon = {0, -22}, draw = function(D, p, fit)
    headphones(D, fit, 0x4A525AFF, 0x8C959EFF, 0xE0584FFF, 0x2F363CFF)
  end},
  {id = "flower", name = "Flower", slot = "head", price = 40, small = true, icon = {-22, -16}, draw = function(D, p)
    D.translate(22, 4)
    D.rotate(0.2 + p.ear_r * 0.3)
    for q = -1, 1, 2 do D.blob({0, 4, q * 12, 2, q * 20, 10, q * 9, 12}, 0x7DB36AFF) end
    for i = 0, 4 do
      local a = i / 5 * 2 * pi
      D.ellipse(cos(a) * 8.5, sin(a) * 8.5, 7.4, 7.4, 0xFFFFFFFF, 0xE3C7D6FF, 1.2)
    end
    D.ellipse(0, 0, 5.6, 5.6, GOLD)
  end},
  {id = "crown", name = "Crown", slot = "head", price = 150, draw = function(D, p)
    D.shape({-25, 6, -30, -23, -15, -10, 0, -31, 15, -10, 30, -23, 25, 6}, GOLD, 0xB9872AFF, 2, true)
    D.line({-24.5, 1, 24.5, 1}, 0xB9872AFF, 1.8)
    for i = -1, 1 do D.ellipse(i * 13, -5.5 + math.abs(i) * 1, 3.2, 3.8, i == 0 and 0xE0584FFF or 0x55A0DAFF) end
    for i = -1, 1 do D.ellipse(i * 30, i == 0 and -32 or -24, 3.6, 3.6, 0xFFE28AFF, 0xB9872AFF, 1.4) end
  end},
  {id = "horns", name = "Devil horns", slot = "head", price = 60, small = true, draw = function(D, p)
    for q = -1, 1, 2 do
      D.push()
      D.translate(q * 21, 3)
      D.scale(q, 1)
      D.rotate(0.12)
      D.shape(HORN, 0xD8343FFF, 0x7E1A2AFF, 2, true)
      D.curve(-4, 0, -3, -12, 4, -21, 0xFF8A84FF, 2.6)
      D.pop()
    end
  end},
  {id = "halo", name = "Angel halo", slot = "head", price = 120, small = true, tall = true, icon = {0, 18}, draw = function(D, p, fit)
    D.translate(0, -32 - (fit.halo or 0) - p.breath * 1.5)
    D.rotate(-p.head_tilt * 0.5 - 0.06)
    D.ellipse(0, 0, 27, 8.5, nil, 0xFFE28A40, 13)   -- glow
    D.ellipse(0, 0, 27, 8.5, nil, 0xC9962FFF, 7.5)
    D.ellipse(0, 0, 27, 8.5, nil, 0xFFD95EFF, 5)
    D.curve(-21, 4.6, -8, 9.6, 6, 8, 0xFFF8D8FF, 2)
  end},

  {id = "round_glasses", name = "Round glasses", slot = "eyes", price = 40, draw = function(D, p, fit)
    local gap, r = fit.eyes[1], fit.eyes[2]
    for q = -1, 1, 2 do
      D.ellipse(q * gap, 0, r, r, 0xDDF2FF26, 0x8A5A2EFF, 3)
      D.line({q * gap - r * 0.5, -r * 0.1, q * gap - r * 0.1, -r * 0.6}, 0xFFFFFF70, 2)
    end
    glasses(D, gap, r, 0x8A5A2EFF, 3)
  end},
  {id = "shades", name = "Shades", slot = "eyes", price = 70, draw = function(D, p, fit)
    local gap, r = fit.eyes[1], fit.eyes[2]
    for q = -1, 1, 2 do
      local x = q * gap
      D.blob({x - r * 1.15, -r * 0.8, x + r * 1.15, -r * 0.8, x + r * 1.05, r * 0.3, x + r * 0.2, r * 0.85, x - r * 0.2, r * 0.85, x - r * 1.05, r * 0.3}, 0x1B1D22FF, 0x3B3F47FF, 1.6)
      D.line({x - r * 0.6, r * 0.2, x - r * 0.1, -r * 0.55}, 0xFFFFFF48, 4)
    end
    glasses(D, gap, r, 0x1B1D22FF, 4.5)
  end},
  {id = "hearts", name = "Heart glasses", slot = "eyes", price = 80, draw = function(D, p, fit)
    local gap, r = fit.eyes[1], fit.eyes[2]
    glasses(D, gap, r, 0xC93A62FF, 3)
    for q = -1, 1, 2 do
      D.push(); D.translate(q * gap, 0); D.scale(r / 9)
      D.blob({0, -4, 5, -9, 11, -5, 9, 2, 0, 10, -9, 2, -11, -5, -5, -9}, 0xFF6B9170, 0xE0446CFF, 2.2)
      D.line({-6, 0, -3.5, -4.5}, 0xFFFFFF90, 1.6)
      D.pop()
    end
  end},
  {id = "stars", name = "Star sunglasses", slot = "eyes", price = 80, draw = function(D, p, fit)
    local gap, r = fit.eyes[1], fit.eyes[2]
    local size = min(r * 1.6, gap * 1.02)
    glasses(D, gap, r, 0xF2B632FF, 3.5)
    for q = -1, 1, 2 do
      local x = q * gap
      D.shape(star(x, 1, size, 0.6), 0x3A2358FF, 0xF2B632FF, 3.4, true)
      D.line({x - r * 0.5, r * 0.25, x - r * 0.05, -r * 0.5}, 0xFFFFFF60, 3)
    end
  end},
  {id = "pixel_shades", name = "Pixel shades", slot = "eyes", price = 90, draw = function(D, p, fit)
    local gap, u = fit.eyes[1], fit.eyes[2] / 3.5   -- u: one pixel
    local function box(x, y, w, h, col) D.shape({x, y, x + w, y, x + w, y + h, x, y + h}, col) end
    local w = gap + u * 5
    for pass = 1, 2 do   -- a thin edge first, so they show on dark faces
      local e, col = pass == 1 and 1.3 or 0, pass == 1 and 0x6B7280FF or 0x15161AFF
      local function black(x, y, w2, h) box(x - e, y - e, w2 + e * 2, h + e * 2, col) end
      black(-w, -u * 3, w * 2, u * 1.5)
      for q = -1, 1, 2 do
        local x = q * gap
        black(x - u * 4, -u * 2, u * 8, u * 3)
        black(x - u * 3, u, u * 6, u)
        black(x - u * 2, u * 2, u * 4, u)
      end
    end
    for q = -1, 1, 2 do
      local x = q * gap
      for i = 0, 2 do box(x - u * (1 + i), -u * (1 - i), u, u, 0xFFFFFFFF) end
      for i = 0, 1 do box(x + u * (1 - i), -u * (1 - i), u, u, 0xFFFFFFFF) end
    end
  end},

  {id = "bowtie", name = "Bow tie", slot = "neck", price = 40, draw = function(D, p)
    D.translate(0, 10)
    for q = -1, 1, 2 do
      D.blob({0, -2, q * 11, -9, q * 20, -9, q * 20, 9, q * 11, 9, 0, 2}, 0xC94B55FF, 0x8F2F3AFF, 1.6)
      D.line({q * 7, 0, q * 14, 0}, 0x8F2F3AFF, 1.6)
    end
    D.ellipse(0, 0, 5, 5.6, 0xDD6A70FF, 0x8F2F3AFF, 1.6)
  end},
  {id = "scarf", name = "Scarf", slot = "neck", price = 60, draw = function(D, p)
    D.push()   -- loose end, swinging a little
    D.translate(16, 10)
    D.rotate(-0.1 - p.lean * 0.8 - p.head_tilt * 0.4)
    D.shape({-8, 0, 8, 0, 10, 32, -8, 32}, 0xB8484FFF)
    D.line({-8.2, 12, 9, 12}, 0xF4E3C6FF, 5)
    D.line({-8, 24, 9.6, 24}, 0xF4E3C6FF, 5)
    for i = 0, 3 do D.line({-6 + i * 4.6, 31, -6.5 + i * 4.8, 38}, 0xB8484FFF, 2.6) end
    D.pop()
    D.blob({-33, -1, -18, 5, 0, 7, 18, 5, 33, -1, 33, 12, 18, 19, 0, 21, -18, 19, -33, 12}, 0xCF5B60FF, 0x97363EFF, 1.4)
    D.curve(-30, 6, 0, 16, 30, 6, 0xF4E3C6FF, 4)
  end},
  {id = "medal", name = "Gold record", slot = "neck", price = 90, draw = function(D, p)
    D.line({-19, 0, -3, 20}, 0x4C8DA6FF, 5)
    D.line({19, 0, 3, 20}, 0x4C8DA6FF, 5)
    D.translate(0, 30)
    D.rotate(-p.lean - p.head_tilt * 0.5)
    D.ellipse(0, 0, 14, 14, GOLD, 0xB9872AFF, 1.8)
    D.ellipse(0, 0, 9.5, 9.5, nil, 0xB9872AB0, 1.1)
    D.ellipse(0, 0, 4.6, 4.6, 0xE0584FFF)
    D.ellipse(0, 0, 1.4, 1.4, INK)
    D.line({-9, -5, -6, -8.6}, 0xFFF3C4FF, 2)
  end},
  {id = "spikes", name = "Spiked collar", slot = "neck", price = 60, draw = function(D, p)
    for i = -2, 2 do
      local x, y = i * 12.5, 13 - i * i * 1.9
      D.push()
      D.translate(x, y)
      D.rotate(-i * 0.24)
      D.shape({-5, 2, 5, 2, 0, 16}, 0xD5DBE2FF, 0x596069FF, 1.6)
      D.pop()
    end
    D.curve(-32, 1, 0, 20, 32, 1, 0x17181CFF, 11)
    D.curve(-31, -1, 0, 17, 31, -1, 0x50545EFF, 1.8)
    for i = -2, 1 do D.ellipse((i + 0.5) * 12.5, 10.6 - (i + 0.5) ^ 2 * 1.5, 2, 2, 0xD5DBE2FF) end
  end},
  {id = "bandana", name = "Bandana", slot = "neck", price = 50, draw = function(D, p)
    D.blob({-33, 0, -16, 5, 0, 7, 16, 5, 33, 0, 31, 10, 17, 24, 3, 37, -3, 37, -17, 24, -31, 10}, 0x2F8F9DFF, 0x1C5F6BFF, 1.6)
    D.curve(-31, 5, 0, 16, 31, 5, 0x1C5F6BFF, 1.6)   -- fold
    D.line({-20, 17.5, 0, 33, 20, 17.5}, 0xF4E9D0FF, 1.8)
    for _, d in ipairs({{0, 25}, {-9, 18}, {9, 18}, {0, 16.5}}) do D.ellipse(d[1], d[2], 2.1, 2.1, 0xF4E9D0FF) end
  end},

  {id = "cape", name = "Hero cape", slot = "back", price = 110, draw = function(D, p)
    local f = -p.lean * 60 + p.breath * 1.2 - p.y * 0.15
    D.blob({-40, -84, 40, -84, 62, -48, 80 + f, -8, 56 + f, -1, 28 + f, -7, f, -1, -28 + f, -7, -56 + f, -1, -80 + f, -8, -62, -48}, 0xC9404CFF, 0x8F2635FF, 2)
    for q = -1, 1, 2 do
      D.curve(q * 50, -66, q * 62, -36, q * 66 + f, -9, 0x8F2635FF, 2.4)
      D.blob({q * 14, -80, q * 34, -104, q * 47, -102, q * 46, -74, q * 24, -66}, 0xDD5A62FF, 0x8F2635FF, 2)   -- collar
    end
  end},
  {id = "wings", name = "Little wings", slot = "back", price = 130, icon = {0, 31}, draw = function(D, p)
    local flap = flapping(p)
    for q = -1, 1, 2 do
      D.push()
      D.translate(q * 30, -64)
      D.rotate(q * (-0.15 - flap))
      D.blob({0, 0, q * 22, -24, q * 50, -30, q * 60, -20, q * 54, -8, q * 50, 2, q * 42, 10, q * 28, 14, q * 10, 14}, 0xFFFFFFFF, 0xC3CCDAFF, 2)
      D.curve(q * 54, -9, q * 40, -6, q * 30, -10, 0xC3CCDAFF, 1.8)
      D.curve(q * 46, 4, q * 34, 5, q * 24, 0, 0xC3CCDAFF, 1.8)
      D.pop()
    end
  end},
  {id = "devil_wings", name = "Devil wings", slot = "back", price = 130, icon = {0, 31}, draw = function(D, p)
    local flap = flapping(p)
    for q = -1, 1, 2 do
      D.push()
      D.translate(q * 30, -62)
      D.scale(q, 1)
      D.rotate(-0.1 - flap)
      D.shape(BAT, 0xB52A3AFF, 0x5E1424FF, 2.2, true)
      D.curve(25, -45, 46, -28, 51, -2, 0x5E1424FF, 2.2)   -- fingers
      D.curve(25, -45, 33, -18, 31, 10, 0x5E1424FF, 2.2)
      D.curve(2, -4, 5, -30, 25, -45, 0x7E1A2AFF, 5)
      D.curve(25, -45, 50, -42, 67, -20, 0x7E1A2AFF, 4)
      D.pop()
    end
  end},
  {id = "butterfly", name = "Butterfly wings", slot = "back", price = 140, icon = {0, 19}, draw = function(D, p)
    local flap = flapping(p)
    for q = -1, 1, 2 do
      D.push()
      D.translate(q * 30, -60)
      D.scale(q * (1 - math.abs(flap) * 0.5), 1)
      D.rotate(-flap * 0.5)
      D.blob({0, 4, 28, 4, 50, 14, 52, 30, 38, 40, 20, 34, 4, 18}, 0x9A7BE0FF, 0x3B2A66FF, 3.4)
      D.blob({0, 4, 8, -22, 32, -46, 58, -48, 68, -34, 62, -10, 44, 6, 20, 10}, 0x62C4E8FF, 0x3B2A66FF, 3.4)
      D.blob({22, -6, 34, -28, 52, -34, 54, -18, 42, -4}, 0xC9F1FBFF)
      D.ellipse(38, 24, 7, 6, 0xFFD0EAFF)
      for _, d in ipairs({{60, -38}, {62, -27}, {59, -16}}) do D.ellipse(d[1], d[2], 2.2, 2.2, 0xFFFFFFFF) end
      D.pop()
    end
  end},
}

A.by_id = {}
for _, item in ipairs(A.list) do A.by_id[item.id] = item end

local NONE = {}

-- Studio headphones for recording, put on from above. on: 0 off .. 1 on
local function studio(D, fit, on)
  D.push()
  D.translate(0, -34 * (1 - on))
  D.scale(0.75 + 0.25 * on)
  headphones(D, fit, 0x2F363CFF, 0x8C959EFF, 0x66717CFF, 0x24292EFF)
  for q = -1, 1, 2 do D.ellipse(q * (fit.cans + 2), fit.cans_y, 2.6, 3.4, 0xFF5A4FFF) end   -- recording light
  D.pop()
end

-- Nightcap for late nights, with a floppy end that swings
local function nightcap(D, p)
  local NIGHT, EDGE, TRIM = 0x6A78C2FF, 0x47528FFF, 0xF3EDDFFF
  local s = -p.head_tilt * 26 - p.lean * 20 + p.breath * 0.6
  D.blob({-31, 4, -27, -18, -10, -33, 14, -37, 36, -28, 50 + s * 0.6, -8, 55 + s, 10, 47 + s, 12, 38 + s * 0.5, -2, 30, -8, 31, 4, 0, 1}, NIGHT, EDGE, 1.8)
  for _, d in ipairs({{-15, -13}, {3, -24}, {9, -8}, {27, -21}}) do D.ellipse(d[1], d[2], 2.6, 2.6, 0xFFE9A0FF) end
  D.ellipse(52 + s, 16, 8.5, 8.5, TRIM, 0xC4BBA5FF, 1.6)
  D.blob({-34, 0, 0, -7, 34, 0, 34, 12, 0, 6, -34, 12}, TRIM, 0xC4BBA5FF, 1.6)
end

-- A real hat replaces a character's own hair or headwear, and comes off for recording.
local function real_hat(id)
  local item = A.by_id[id or ""]
  return item ~= nil and not item.small and id ~= "cans"
end
function A.hides_hair(worn, p)
  if p and p.cans >= 0.4 then return false end
  return p ~= nil and p.cap > 0.4 or real_hat(worn.head)
end
-- Whether something is in the way of expressions over the head
function A.over_head(worn, p)
  local item = A.by_id[worn.head or ""]
  return A.hides_hair(worn, p) or item ~= nil and item.tall == true
end

-- Called at every accessory spot. worn: {head = id, eyes = id...}
function A.draw(D, worn, spot, p, char)
  local item = A.by_id[worn[spot]]
  local fit = char.fit or NONE
  local at = fit[spot] or NONE
  local size = 1   -- headwear shrinks away to make room
  if spot == "head" then
    if p.cans > 0.04 and worn.head ~= "cans" then studio(D, fit, p.cans) end
    local cap = p.cap * max(0, 1 - p.cans * 2.5)
    if cap > 0.04 then
      D.push()
      local on = fit.cap or at
      D.translate(on[1] or 0, on[2] or 0); D.scale((on[3] or 1) * cap)
      nightcap(D, p)
      D.pop()
    end
    size = 1 - p.cap * 2.5
    if real_hat(worn.head) then size = min(size, 1 - p.cans * 2.5)
    elseif worn.head == "cans" then size = max(size, p.cans) end
  end
  if not item or size <= 0.02 then return end
  D.push()
  if item.id == "cans" then   -- goes around the head, wherever hats sit
    D.scale(min(1, size))
  elseif spot == "head" then
    D.translate(at[1] or 0, at[2] or 0)
    D.scale((at[3] or 1) * min(1, size))
  elseif spot == "neck" or spot == "back" then
    D.translate(0, at[1] or 0)
    D.scale(at[2] or 1)
  end
  item.draw(D, p, fit)
  D.pop()
end

-- The item by itself, centered on 0,0 and about 70 units across, for the shop.
local ICON = {head = {0, 14}, eyes = {0, 0}, neck = {0, -16}, back = {0, 46, 0.5}}
local ICON_FIT = {eyes = {17, 13}, cans = 34, cans_y = 22}
function A.icon(D, item, p)
  local at = ICON[item.slot]
  D.push()
  D.translate(at[1], at[2] * (at[3] or 1))
  D.scale(at[3] or 1)
  if item.icon then D.translate(item.icon[1], item.icon[2]) end
  item.draw(D, p, ICON_FIT)
  D.pop()
end

return A
