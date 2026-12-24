-- @noindex
-- See PunkBear.lua for what goes where.

local HEAD = {0, -40, -34, -36, -58, -10, -68, 12, -38, 30, -10, 50, 10, 50, 38, 30, 68, 12, 58, -10, 34, -36}
local CHEEKS = {-61, 10, -38, 6, -18, 11, 0, 20, 18, 11, 38, 6, 61, 10, 36, 27, 9, 47, -9, 47, -36, 27}
local BEANIE = {-47, -30, -43, -52, -28, -66, 0, -71, 28, -66, 43, -52, 47, -30}
local RIM = {-53, -41, -28, -48, 0, -50, 28, -48, 53, -41, 53, -24, 28, -32, 0, -34, -28, -32, -53, -24}
local EAR, INNER, JACKET = {}, {}, {}
for q = -1, 1, 2 do
  EAR[q] = {q * 10, -30, q * 50, -88, q * 62, -8}
  INNER[q] = {q * 33, -40, q * 47, -66, q * 52, -26}
end
JACKET[-1] = {-20, -96, -38, -83, -41, -28, -7, -28, -7, -72}
JACKET[1] = {20, -96, 38, -83, 41, -28, 12, -28, 12, -72}
local TAIL = {22, -28, 52, -14, 84, -24, 99, -52, 97, -86, 80, -112, 72, -84, 54, -62, 24, -54}
local TIP = {97, -84, 80, -112, 73, -86, 80, -90, 85, -79, 91, -88}

return {
  name = "Punk fox",
  W = 33, fit = {buds = {44, -12}, head = {0, 6, 1}, halo = 16}, height = 324, width = 290, ear_height = 92,
  skins = {
    {id = "orange", name = "Orange", b = 0xFF5A2BFF, s = 0xCC3410FF, hi = 0xFF9A6EFF, h = 0x19D3E6FF, ac = 0xFFE22EFF, halo = 0xFFF04AFF, tee = 0xF4EFE2FF},
    {id = "silver", name = "Silver", b = 0x9AA3B5FF, h = 0xFF3D7FFF, ac = 0x8CF0E0FF, halo = 0x35D6FFFF, tee = 0xF4EFE2FF},
    {id = "rainbow", name = "Rainbow", special = true, b = 0xF4F0FAFF, s = 0xC9BFE0FF, h = 0x35B6FFFF, ac = 0xFFE22EFF, halo = 0xFF4FA3FF,
      bands = {0xFF5A5AFF, 0xFF9A3CFF, 0xFFE22EFF, 0x5FD96AFF, 0x35B6FFFF, 0xA45CFFFF}},
  },
  head = HEAD, eyes = {23, -9}, nose = {-11, 14, 11, 14, 4, 22, -4, 22}, mouth = 32, mouth_width = 0.8,
  fangs = {{-9, 7, 8}, {10, 7, 8}},
  shade = {32, -32, 52, -10, 62, 10, 38, 26, 48, 6, 44, -14},
  behind = function(D, c, p, P)
    for q = -1, 1, 2 do
      D.push()
      D.translate(q * 36, -30); D.rotate((q < 0 and p.ear_l or p.ear_r) - q * p.ear_perk * 0.12); D.translate(q * -36, 30 - p.ear_perk * 2)
      P.shape(EAR[q], c.b, 7)
      if P.fine then
        D.shape(INNER[q], P.INK)
        if q > 0 then for i = 0, 2 do D.curve(51 + i * 2.5, -64 + i * 13, 63 + i * 2, -62 + i * 13, 54 + i * 2.5, -54 + i * 13, P.PAPER, 2.8) end end
      end
      D.pop()
    end
  end,
  face = function(D, c) D.shape(CHEEKS, c.light, nil, nil, true) end,
  over = function(D, c, p, P)
    if c.hat then return end
    P.shape(BEANIE, c.h)
    P.shape(RIM, 0x3A3350FF, 5)
    if P.fine then
      for i = -2, 2 do D.line({i * 18, -45 + math.abs(i) * 2, i * 18, -37 + math.abs(i) * 2}, c.h, 3.4) end
      D.line({-14, -66, -2, -55}, P.INK, 4.4); D.line({-2, -66, -14, -55}, P.INK, 4.4)
    end
  end,
  outfit = function(D, c, p, P)
    for q = -1, 1, 2 do P.shape(JACKET[q], 0x3A3350FF) end
    if P.fine then
      for i = 0, 5 do D.ellipse(-7, -68 + i * 7, 1.5, 1.5, 0xE9EDF2FF); D.ellipse(12, -68 + i * 7, 1.5, 1.5, 0xE9EDF2FF) end
      D.line({20, -58, 33, -62}, 0xE9EDF2FF, 3.2)
      D.shape({-25, -96, 25, -96, 14, -80, 3, -62, -5, -70, -16, -79}, c.ac, P.INK, 4.5, true)   -- bandana
      for _, s in ipairs({{-9, -86}, {2, -82}, {12, -87}, {1, -73}}) do D.ellipse(s[1], s[2], 2, 2, P.INK) end
    end
  end,
  back = function(D, c, p, P)
    D.push()
    D.translate(24, -38); D.rotate(p.head_tilt * 0.5 - p.lean * 0.5 + p.tail); D.translate(-24, 38)
    P.shape(TAIL, c.b)
    if P.fine then D.shape(TIP, c.light, P.INK, 4.5, true) end
    D.pop()
  end,
}
