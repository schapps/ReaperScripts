-- @noindex
-- See PunkBear.lua for what goes where.

local HEAD = {0, -44, -34, -43, -56, -20, -67, 12, -46, 34, -24, 47, 0, 50, 24, 47, 46, 34, 67, 12, 56, -20, 34, -43}
local FRINGE = {-38, -35, -44, -58, -26, -54, -20, -76, -4, -60, 12, -80, 18, -60, 40, -66, 36, -50, 50, -40, 32, -36, 18, -27, 10, -36, -4, -28, -14, -37, -26, -29}
local INNER = {40, -38, 43, -56, 51, -62, 59, -55, 60, -40, 54, -26}   -- of the right ear
local EAR, JACKET = {}, {}
for q = -1, 1, 2 do
  EAR[q] = {q * 28, -34, q * 34, -62, q * 50, -74, q * 66, -64, q * 69, -40, q * 58, -14}
  JACKET[q] = {q * 20, -96, q * 45, -83, q * 48, -27, q * 5, -27, q * 5, -62}
end
local X0, Y0, X1, Y1, X2, Y2 = 26, -22, 98, -2, 88, -88   -- the tail bends along this curve
local function at(t)
  local u = 1 - t
  return u * u * X0 + 2 * u * t * X1 + t * t * X2, u * u * Y0 + 2 * u * t * Y1 + t * t * Y2
end

return {
  name = "Punk red panda",
  W = 40, height = 316, width = 304, ear_height = 82,
  skins = {
    {id = "russet", name = "Russet", b = 0xE04A22FF, s = 0xA62C10FF, hi = 0xFF9A78FF, h = 0x9BF03CFF, ac = 0x12A88AFF, halo = 0x9BF03CFF, paw = 0x4A2026FF, tee = 0xF4EFE2FF},
    {id = "golden", name = "Golden", b = 0xF2A23AFF, h = 0xFF4FA3FF, ac = 0x7B4DFFFF, halo = 0xFF4FA3FF, paw = 0x7A4420FF, tee = 0xF4EFE2FF},
    {id = "rainbow", name = "Rainbow", special = true, b = 0xF4F0FAFF, s = 0xC9BFE0FF, h = 0x5FD96AFF, ac = 0xA45CFFFF, halo = 0xFF4FA3FF,
      bands = {0xFF5A5AFF, 0xFF9A3CFF, 0xFFE22EFF, 0x5FD96AFF, 0x35B6FFFF, 0xA45CFFFF}},
  },
  head = HEAD, eyes = {25, -6}, nose = {-10, 14, 10, 14, 4, 22, -4, 22}, mouth = 31, mouth_width = 0.8,
  fangs = {{-9, 7, -7}, {9, 7, -7}},   -- little tusks
  fit = {buds = {50, -2}, head = {0, 3, 1}, halo = 14},
  behind = function(D, c, p, P)
    for q = -1, 1, 2 do
      D.push()
      D.translate(q * 46, -30); D.rotate((q < 0 and p.ear_l or p.ear_r) - q * p.ear_perk * 0.14); D.translate(q * -46, 30 - p.ear_perk * 2)
      P.shape(EAR[q], c.light, 7)
      if P.fine then
        D.push(); D.scale(q, 1); D.shape(INNER, P.INK); D.pop()
        if q > 0 then for i = 0, 1 do D.curve(66 + i, -58 + i * 12, 77 + i, -55 + i * 12, 67 + i, -47 + i * 12, c.ac, 2.8) end end
      end
      D.pop()
    end
  end,
  face = function(D, c, p, P)
    for q = -1, 1, 2 do
      D.push(); D.scale(q, 1)   -- mirrored, so it stays clockwise
      D.shape({10, -22, 18, -34, 38, -33, 45, -20, 28, -14}, c.light, nil, nil, true)   -- brows
      D.shape({43, 2, 54, -4, 61, 12, 46, 30, 34, 35, 36, 16}, c.light, nil, nil, true)   -- cheeks
      D.shape({24, 8, 37, 8, 35, 24, 27, 39, 24, 22}, c.s)   -- streaks, dripping
      D.pop()
    end
    D.blob({0, 6, 18, 11, 25, 26, 17, 40, 0, 44, -17, 40, -25, 26, -18, 11}, c.light, P.INK, 4)
  end,
  over = function(D, c, p, P)
    if c.hat then return end
    P.shape(FRINGE, c.h)
    if P.fine then
      local line = D.mix(c.h, 0x1A2010FF, 0.4)
      D.line({-16, -44, -18, -62}, line, 4); D.line({8, -46, 10, -66}, line, 4); D.line({24, -46, 34, -58}, line, 4)
    end
  end,
  outfit = function(D, c, p, P)
    for q = -1, 1, 2 do   -- track jacket, half open
      P.shape(JACKET[q], c.ac)
      if P.fine then
        for i = 0, 1 do D.line({q * (33 + i * 6), -84 + i * 3, q * (36 + i * 6), -30}, P.PAPER, 2.8) end
      end
    end
    if P.fine then
      D.line({0, -61, 0, -30}, 0xE9EDF2FF, 2.6)
      D.ellipse(0, -60, 2.8, 2.8, 0xE9EDF2FF)
      for i = -1, 1 do   -- bamboo leaves
        D.push(); D.translate(-19, -44); D.rotate(i * 0.75)
        D.blob({0, 2, -3.4, -8, 0, -17, 3.4, -8}, c.h, P.INK, 2)
        D.pop()
      end
      D.line({-19, -43, -18, -34}, P.INK, 2.6)
    end
  end,
  back = function(D, c, p, P)
    D.push()
    D.translate(X0, Y0); D.rotate(p.head_tilt * 0.5 - p.lean * 0.5 + p.tail); D.translate(-X0, -Y0)
    P.limb(X0, Y0, X1, Y1, X2, Y2, c.b, 28)
    if P.fine then
      for i = 0, 3 do
        local x0, y0 = at(0.40 + i * 0.155)
        local x1, y1 = at(0.47 + i * 0.155)
        D.line({x0, y0, x1, y1}, c.ring or c.bands and c.bands[i + 1] or c.light, 28)
      end
      D.ellipse(X2, Y2 - 3, 10, 9, P.INK)
    end
    D.pop()
  end,
}
