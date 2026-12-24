-- @noindex
-- Spiky neon gills and a tie-dye shirt. See PunkBear.lua for what goes where.

local HEAD = {0, -40, -32, -41, -56, -24, -66, 4, -58, 29, -34, 45, 0, 48, 34, 45, 58, 29, 66, 4, 56, -24, 32, -41}
-- One gill, pointing up from its base
local FROND = {-7, 8, -13, -10, -6, -13, -10, -27, 0, -44, 10, -27, 6, -13, 13, -10, 7, 8}
local GILLS = {{58, 12, 1.66, 0.85}, {54, -14, 1.14, 1}, {38, -32, 0.55, 1.05}}   -- x, y, lean, size
local FIN = {28, -36, 52, -34, 72, -62, 92, -98, 112, -66, 104, -26, 74, -4, 30, -6}

return {
  name = "Punk axolotl",
  W = 40, width = 312, height = 316, ear_height = 78,
  skins = {   -- h: gills and fin
    {id = "pink", name = "Pink", b = 0xFF9EC4FF, s = 0xD9649AFF, hi = 0xFFE0EDFF, h = 0xF5266FFF, ac = 0x7B4DFFFF, halo = 0x35E6F0FF, tee = 0xFFE22EFF},
    {id = "golden", name = "Golden", b = 0xFFD046FF, h = 0xFF5A2BFF, ac = 0x12A88AFF, halo = 0xFF5A2BFF, tee = 0xF4EFE2FF},
    {id = "wild", name = "Wild", b = 0x7A8F4AFF, h = 0xC03CFFFF, ac = 0xFF3D7FFF, halo = 0xB8F52EFF, tee = 0xF4EFE2FF},
    {id = "rainbow", name = "Rainbow", special = true, b = 0xF4F0FAFF, s = 0xC9BFE0FF, h = 0xFF3D7FFF, ac = 0x35B6FFFF, halo = 0xFF4FA3FF,
      bands = {0xFF5A5AFF, 0xFF9A3CFF, 0xFFE22EFF, 0x5FD96AFF, 0x35B6FFFF, 0xA45CFFFF}},
  },
  head = HEAD, eyes = {30, -9}, mouth = 22, mouth_width = 1.45,
  fangs = {{-9, 5, 6}, {-3, 5, 5}},   -- two tiny ones, side by side
  fit = {cans = 66, head = {0, 4, 1}},
  behind = function(D, c, p, P)
    for q = -1, 1, 2 do
      for i, g in ipairs(GILLS) do
        D.push()
        D.translate(q * g[1], g[2])
        D.rotate(q * (g[3] - p.ear_perk * 0.22) + (q < 0 and p.ear_l or p.ear_r) * (0.5 + i * 0.25))
        D.scale(g[4], g[4] * (1 + p.puff * 0.2))
        P.shape(FROND, c.h, 6)
        if P.fine then D.line({0, 0, 0, -26}, D.mix(c.h, 0xFFFFFFFF, 0.45), 4) end
        D.pop()
      end
    end
  end,
  face = function(D, c, p, P)
    D.ellipse(-4.5, 11, 2.2, 1.8, P.INK); D.ellipse(4.5, 11, 2.2, 1.8, P.INK)
    for q = -1, 1, 2 do
      for _, s in ipairs({{49, 13, 2.6}, {43, 20, 2}, {52, 21, 1.8}}) do D.ellipse(q * s[1], s[2], s[3], s[3], c.h) end
    end
  end,
  over = function(D, c, p, P)
    if P.fine then   -- a ring through the brow
      D.push(); D.translate(p.face_x * 6, p.face_y * 4)
      D.ellipse(47, -27, 4.6, 4.6, nil, P.INK, 5); D.ellipse(47, -27, 4.6, 4.6, nil, 0xE9EDF2FF, 2.6)
      D.pop()
    end
  end,
  outfit = function(D, c, p, P)
    if not P.fine then return end
    D.ellipse(0, -55, 34, 25, c.h)   -- tie-dye
    D.ellipse(0, -55, 25, 19, c.tee)
    D.ellipse(0, -55, 18, 13.5, c.ac)
    D.ellipse(0, -55, 10, 7.5, c.tee)
    D.ellipse(0, -55, 4, 3, c.h)
    for i = 0, 6 do
      local a = i / 7 * 2 * math.pi + 0.3
      D.line({math.cos(a) * 12, -55 + math.sin(a) * 9, math.cos(a + 0.3) * 36, -55 + math.sin(a + 0.3) * 26}, c.tee, 2.6)
    end
    D.curve(-17, -86, 0, -70, 17, -86, P.INK, 5)   -- choker with a star
    D.shape({0, -84, 3, -77.5, 10, -77, 4.6, -72.6, 6.6, -66, 0, -69.8, -6.6, -66, -4.6, -72.6, -10, -77, -3, -77.5}, 0xE9EDF2FF, P.INK, 2.4, true)
  end,
  back = function(D, c, p, P)
    D.push()
    D.translate(30, -24); D.rotate(p.head_tilt * 0.5 - p.lean * 0.5 + p.tail); D.translate(-30, 24)
    P.shape(FIN, c.h)
    if P.fine then
      D.curve(34, -18, 76, -14, 90, -72, c.b, 17)
      D.curve(72, -8, 92, -22, 102, -58, D.mix(c.h, 0x1A1030FF, 0.35), 3)
    end
    D.pop()
  end,
}
