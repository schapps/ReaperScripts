-- @noindex
-- Everything is around the head's center, except outfit and back, which use the ground.
-- behind: ears and hair; face: markings under the eyes; over: what's on top of the head.

local HEAD = {0, -44, -32, -44, -54, -22, -61, 4, -54, 30, -34, 46, 0, 50, 34, 46, 54, 30, 61, 4, 54, -22, 32, -44}
local EAR_L = {-34, -24, -54, -26, -65, -38, -60, -57, -44, -63, -28, -48}
local EAR_R = {32, -26, 58, -24, 66, -42, 56, -45, 58, -58, 46, -62, 28, -48}   -- a bite out of it
local HAWK = {-22, -32, -38, -68, -21, -60, -23, -98, -4, -70, 8, -106, 16, -70, 35, -90, 31, -58, 46, -60, 27, -32}
local VEST = {
  [-1] = {-20, -96, -47, -83, -50, -27, -39, -23, -31, -30, -24, -23, -16, -30, -13, -70},
  [1] = {20, -96, 47, -83, 50, -27, 39, -23, 31, -30, 24, -23, 16, -30, 13, -70},
}

return {
  name = "Punk bear",
  fit = {buds = {47, -8}},   -- earbuds, in the ear
  W = 42, height = 344, width = 270, ear_height = 104,
  skins = {
    {id = "violet", name = "Violet", b = 0x8A52F0FF, s = 0x5F2FC0FF, hi = 0xB893FFFF, h = 0xB8F52EFF, ac = 0xFF3D7FFF, halo = 0xB8F52EFF},
    {id = "brown",  name = "Brown",  b = 0x9A6A45FF, h = 0xFF5A2BFF, ac = 0x19C9B8FF, halo = 0xFFE22EFF},
    {id = "rainbow", name = "Rainbow", special = true, b = 0xF4F0FAFF, s = 0xC9BFE0FF, h = 0xFF4FA3FF, ac = 0x7B5BEFFF, halo = 0xFF4FA3FF,
      bands = {0xFF5A5AFF, 0xFF9A3CFF, 0xFFE22EFF, 0x5FD96AFF, 0x35B6FFFF, 0xA45CFFFF}},
  },
  head = HEAD, eyes = {23, -12}, nose = {-11, 9, 11, 9, 4, 18, -4, 18}, mouth = 28,
  behind = function(D, c, p, P)
    if not c.hat then
    D.push()
    D.translate(0, -34); D.rotate((p.ear_l + p.ear_r) * 0.12); D.scale(1, 1 + p.puff * 0.2 + p.ear_perk * 0.06); D.translate(0, 34)
    P.shape(HAWK, c.h, 7)
    if P.fine then
      local line = D.mix(c.h, 0x1A3A10FF, 0.45)
      D.line({-12, -46, -18, -78}, line, 4); D.line({6, -48, 8, -84}, line, 4); D.line({20, -46, 30, -74}, line, 4)
    end
    D.pop()
    end
    for q = -1, 1, 2 do
      D.push()
      D.translate(q * 40, -36 - p.ear_perk * 3); D.rotate(q < 0 and p.ear_l or p.ear_r); D.translate(q * -40, 36)
      P.shape(q < 0 and EAR_L or EAR_R, c.b, 7)
      if P.fine then D.ellipse(q * 47, -43, 6.5, 7.5, P.INK) end
      D.pop()
    end
  end,
  face = function(D, c, p, P)
    D.blob({0, 4, 19, 6, 33, 22, 27, 38, 10, 45, -10, 45, -27, 38, -33, 22, -19, 6}, c.light, P.INK, 4)
    D.push()   -- plaster
    D.translate(-42, 15); D.rotate(-0.5)
    D.shape({-11, -5, 11, -5, 11, 5, -11, 5}, 0xFFC9A3FF, P.INK, 2.4)
    D.line({-3, -2, -3, 2}, P.INK, 2); D.line({3, -2, 3, 2}, P.INK, 2)
    D.pop()
  end,
  over = function(D, c, p, P)
    if P.fine then D.curve(60, -36, 72, -30, 66, -22, P.PAPER, 2.8) end   -- safety pin
  end,
  outfit = function(D, c, p, P)
    if P.fine then
      D.line({-16, -54, -11, -54, -8, -66, -3, -42, 2, -62, 6, -51, 9, -55, 16, -55}, P.INK, 4)
    end
    for q = -1, 1, 2 do
      P.shape(VEST[q], 0x3A3350FF)
      if P.fine then
        for i = 0, 2 do P.stud(q * (26 + i * 6.5), -85 + i * 4); P.stud(q * 19, -62 + i * 9, 2.1) end
      end
    end
    if P.fine then
      D.shape({-41, -60, -27, -60, -27, -47, -41, -47}, c.h, P.INK, 2.4)
      D.line({-37, -56.5, -31, -50.5}, P.INK, 3); D.line({-31, -56.5, -37, -50.5}, P.INK, 3)
      D.shape({31, -62, 40, -62, 37, -54, 42, -54, 31, -41, 34, -50, 29, -50}, 0xFFE22EFF)
    end
  end,
}
