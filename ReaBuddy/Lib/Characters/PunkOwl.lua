-- @noindex
-- A night owl in a hoodie with the moon on it. See PunkBear.lua for what goes where.

local HEAD = {0, -42, -32, -46, -54, -26, -60, 4, -53, 30, -32, 46, 0, 50, 32, 46, 53, 30, 60, 4, 54, -26, 32, -46}
local TUFT, WING = {}, {}
for q = -1, 1, 2 do
  TUFT[q] = {q * 18, -36, q * 30, -56, q * 41, -55, q * 62, -82, q * 59, -60, q * 72, -58, q * 60, -42, q * 62, -24, q * 46, -22}
  WING[q] = {q * 36, -74, q * 60, -66, q * 74, -38, q * 68, -36, q * 72, -20, q * 61, -23, q * 58, -8, q * 36, -22}
end
local BROW = {0, -8, 9, -27, 34, -36, 53, -34, 46, -26, 22, -24, 9, -12}   -- the right one
local HOOD = {-37, -80, -31, -101, 31, -101, 37, -80, 20, -70, 0, -66, -20, -70}

return {
  name = "Punk owl",
  W = 42, width = 310, height = 322, ear_height = 88,
  skins = {
    {id = "tawny", name = "Tawny", b = 0xD98A34FF, s = 0xA55F1AFF, hi = 0xFFCB85FF, h = 0x8A4A1CFF, ac = 0xFFD23EFF, halo = 0xA86BFFFF, tee = 0x4A2F9EFF, light = 0xFFEBC8FF, eye = 0xFFE22EFF},
    {id = "snowy", name = "Snowy", b = 0xF1EEF6FF, s = 0xC4BDD4FF, h = 0x9C93B4FF, ac = 0xFFD23EFF, halo = 0x35D6FFFF, tee = 0x1F5FA8FF, eye = 0xFFE22EFF},
    {id = "dusk", name = "Dusk", b = 0x6C7AB8FF, h = 0x3A437CFF, ac = 0xFF9A3CFF, halo = 0xFF6A3CFF, tee = 0x8E2454FF, light = 0xE6E8F8FF, eye = 0xFFC02EFF},
    {id = "rainbow", name = "Rainbow", special = true, b = 0xF4F0FAFF, s = 0xC9BFE0FF, h = 0xA45CFFFF, ac = 0xFFD23EFF, halo = 0xFF4FA3FF, tee = 0x4A2F9EFF,
      bands = {0xFF5A5AFF, 0xFF9A3CFF, 0xFFE22EFF, 0x5FD96AFF, 0x35B6FFFF, 0xA45CFFFF}},
  },
  head = HEAD, eyes = {24, -6}, light_face = true, mouth = 18,
  fit = {buds = {46, -6}, head = {0, 2, 1}, halo = 14},
  behind = function(D, c, p, P)
    for q = -1, 1, 2 do
      D.push()
      D.translate(q * 42, -34); D.rotate((q < 0 and p.ear_l or p.ear_r) - q * p.ear_perk * 0.18); D.translate(q * -42, 34)
      P.shape(TUFT[q], c.h, 7)
      D.pop()
    end
  end,
  face = function(D, c, p, P)
    for q = -1, 1, 2 do D.ellipse(q * 25, -2, 27, 28, c.light) end
    for q = -1, 1, 2 do   -- lines around the discs
      D.push(); D.scale(q, 1)
      for _, l in ipairs({{48, 12, 54, 15}, {41, 21, 46, 27}, {30, 26, 33, 33}}) do D.line(l, c.h, 3.4) end
      D.pop()
    end
  end,
  beak = function(D, c, open)
    local INK = 0x15111CFF
    if open > 0.1 then D.shape({-9, 0, 9, 0, 6, 9 + open * 9, 0, 13 + open * 12, -6, 9 + open * 9}, 0xFF3D5EFF, INK, 4) end
    D.shape({-10, -7, 0, -13, 10, -7, 7, 4, 1, 15, -6, 5}, c.ac, INK, 4.4)   -- hooked
    D.line({-4, -5, -2, 2}, 0xFFFFFFA0, 3)
  end,
  over = function(D, c, p, P)
    if not P.fine then return end
    D.push()
    D.translate(p.face_x * 4, p.face_y * 3 - p.brow * 4 + p.focus * 2)
    for q = -1, 1, 2 do
      D.push(); D.scale(q, 1); D.shape(BROW, c.h, P.INK, 4, true); D.pop()
    end
    D.pop()
  end,
  outfit = function(D, c, p, P)
    P.shape(HOOD, c.tee)
    if not P.fine then return end
    D.ellipse(0, -55, 13, 13, c.ac)   -- moon and stars
    D.ellipse(5.5, -58, 11, 11, c.tee)
    for _, s in ipairs({{12, -58, 3.6}, {20, -47, 2.6}, {-21, -62, 2.8}}) do
      local x, y, r = s[1], s[2], s[3]
      D.shape({x, y - r * 1.6, x + r * 0.4, y - r * 0.4, x + r * 1.6, y, x + r * 0.4, y + r * 0.4, x, y + r * 1.6, x - r * 0.4, y + r * 0.4, x - r * 1.6, y, x - r * 0.4, y - r * 0.4}, P.PAPER, nil, nil, true)
    end
    D.line({-23, -28, -17, -39, 17, -39, 23, -28}, P.INK, 3.4)   -- pocket
    for q = -1, 1, 2 do   -- strings
      D.line({q * 12, -72, q * 13, -60}, P.PAPER, 3)
      D.ellipse(q * 13, -59, 2.4, 2.4, P.PAPER)
    end
  end,
  tail = false,   -- the back is wings
  back = function(D, c, p, P)   -- wing tips
    for q = -1, 1, 2 do
      D.push()
      D.translate(q * 38, -70); D.rotate(q * -p.puff * 0.5 - p.lean * 0.3); D.translate(q * -38, 70)
      P.shape(WING[q], c.h)
      D.pop()
    end
  end,
}
