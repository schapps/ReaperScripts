-- @noindex
-- Messy hair, a ring in its ear and a twig to chew on. See PunkBear.lua for what goes where.

local HEAD = {0, -44, -32, -44, -53, -24, -58, 4, -52, 30, -33, 46, 0, 50, 33, 46, 52, 30, 58, 4, 53, -24, 32, -44}
local FRINGE = {-38, -34, -42, -54, -27, -52, -24, -72, -9, -58, 4, -78, 11, -60, 30, -70, 31, -53, 45, -48, 35, -35, 25, -38, 18, -24, 6, -37, -5, -26, -15, -38, -27, -27}
local EAR, TUFT, SLEEVE = {}, {}, {}
for q = -1, 1, 2 do
  EAR[q] = {q * 32, -42, q * 44, -62, q * 60, -60, q * 66, -68, q * 80, -56, q * 88, -54, q * 88, -38, q * 95, -26, q * 84, -16, q * 80, -4, q * 66, -6, q * 50, -6}
  SLEEVE[q] = {q * 19, -97, q * 46, -84, q * 50, -56, q * 34, -56, q * 27, -74}
end
TUFT = {46, -42, 56, -50, 62, -46, 74, -46, 74, -36, 82, -26, 70, -22, 66, -12, 58, -18, 50, -16}   -- inside the right one
local LEAF = {0, 4, -5, -8, 0, -24, 5, -8}

return {
  name = "Punk koala",
  W = 41, width = 324, height = 316, ear_height = 80,
  skins = {
    {id = "grey", name = "Grey", b = 0x93A0C4FF, s = 0x66719AFF, hi = 0xD4DCF2FF, h = 0xFF7A2BFF, ac = 0x1FB86AFF, halo = 0xFF7A2BFF, tee = 0xF4EFE2FF},
    {id = "brown", name = "Brown", b = 0xB58E74FF, h = 0x35D6C8FF, ac = 0x35A85AFF, halo = 0x35D6C8FF, tee = 0xF4EFE2FF},
    {id = "rainbow", name = "Rainbow", special = true, b = 0xF4F0FAFF, s = 0xC9BFE0FF, h = 0xFFE22EFF, ac = 0x5FD96AFF, halo = 0xFF4FA3FF,
      bands = {0xFF5A5AFF, 0xFF9A3CFF, 0xFFE22EFF, 0x5FD96AFF, 0x35B6FFFF, 0xA45CFFFF}},
  },
  head = HEAD, eyes = {26, -8}, mouth = 34, mouth_width = 0.85,
  fit = {buds = {60, -2}, head = {0, 3, 1}, cans = 60, halo = 12},
  teeth = function() end,
  behind = function(D, c, p, P)
    for q = -1, 1, 2 do
      D.push()
      D.translate(q * 50, -30 - p.ear_perk * 3); D.rotate((q < 0 and p.ear_l or p.ear_r) - q * p.ear_perk * 0.1); D.translate(q * -50, 30)
      P.shape(EAR[q], c.b, 7)
      if P.fine then
        D.push(); D.scale(q, 1); D.shape(TUFT, c.light, nil, nil, true); D.pop()
        if q < 0 then D.ellipse(-82, -17, 6, 6, nil, P.INK, 6); D.ellipse(-82, -17, 6, 6, nil, 0xE9EDF2FF, 3) end
      end
      D.pop()
    end
  end,
  face = function(D, c, p, P)
    D.blob({0, 22, 20, 20, 29, 30, 18, 43, 0, 46, -18, 43, -29, 30, -20, 20}, c.light)
    D.shape({-9, -4, 0, -7, 9, -4, 14, 12, 10, 23, 0, 27, -10, 23, -14, 12}, 0x2B2340FF, P.INK, 4)
    D.line({-7, 2, -8, 11}, 0xFFFFFFB0, 4)
  end,
  over = function(D, c, p, P)
    D.push()   -- eucalyptus twig, in the corner of its mouth
    D.translate(16 + p.face_x * 6, 33 + p.face_y * 4); D.rotate(p.ear_r * 0.4 + p.breath * 0.03 - p.smile * 0.1)
    if P.fine then D.line({0, 0, 34, 7}, P.INK, 7) else D.line({0, 0, 34, 7}, c.halo, 17) end
    for _, l in ipairs({{32, 5, 1.2}, {22, 3, 0.2}, {26, 6, 2.5}}) do
      D.push(); D.translate(l[1], l[2]); D.rotate(l[3]); P.shape(LEAF, c.ac, 4.4); D.pop()
    end
    if P.fine then D.line({0, 0, 32, 6.6}, 0x9A6A35FF, 3) end
    D.pop()
    if c.hat then return end
    P.shape(FRINGE, c.h)
    if P.fine then
      local line = D.mix(c.h, 0x1A1030FF, 0.35)
      D.line({-20, -44, -22, -60}, line, 4); D.line({3, -46, 4, -65}, line, 4); D.line({20, -44, 26, -60}, line, 4)
    end
  end,
  outfit = function(D, c, p, P)
    for q = -1, 1, 2 do P.shape(SLEEVE[q], c.h) end   -- raglan shirt
    if not P.fine then return end
    for _, z in ipairs({{-25, -50, 15, 17}, {-5, -55, 12, 14}, {11, -61, 9, 11}}) do   -- they sleep 20 hours a day
      local x, y, w, h = z[1], z[2], z[3], z[4]
      D.line({x, y, x + w, y, x, y + h, x + w + 1, y + h}, P.INK, 8)
      D.line({x, y, x + w, y, x, y + h, x + w + 1, y + h}, c.ac, 3.6)
    end
  end,
}
