-- @noindex
-- See PunkBear.lua for what goes where.

local HEAD = {0, -54, -24, -46, -46, -24, -58, 4, -54, 28, -32, 46, 0, 50, 32, 46, 54, 28, 58, 4, 46, -24, 24, -46}
local FIN = {-22, -40, -14, -66, 6, -96, 26, -106, 20, -84, 30, -80, 20, -66, 26, -40}   -- with a notch
local JAW = {-53, 14, -30, 9, 0, 13, 30, 9, 53, 14, 49, 30, 30, 42, 0, 46, -30, 42, -49, 30}
local TAIL = {26, -30, 54, -26, 78, -56, 98, -84, 92, -48, 106, -10, 80, -14, 54, -10, 28, -14}

return {
  name = "Punk shark",
  W = 38, fit = {head = {0, 4, 0.95}}, height = 336, width = 290, ear_height = 108,
  skins = {
    {id = "blue", name = "Blue", b = 0x3C7DFFFF, s = 0x1F4FC4FF, hi = 0xA8CBFFFF, h = 0xFF3D5EFF, ac = 0xFF3D5EFF, halo = 0x3CF0D0FF, tee = 0xF4EFE2FF},
    {id = "grey", name = "Grey", b = 0x8494A6FF, h = 0xFFE22EFF, ac = 0xFFE22EFF, halo = 0xFF5A2BFF, tee = 0xF4EFE2FF},
    {id = "rainbow", name = "Rainbow", special = true, b = 0xF4F0FAFF, s = 0xC9BFE0FF, h = 0x35B6FFFF, ac = 0xFFE22EFF, halo = 0xFF4FA3FF,
      bands = {0xFF5A5AFF, 0xFF9A3CFF, 0xFFE22EFF, 0x5FD96AFF, 0x35B6FFFF, 0xA45CFFFF}},
  },
  head = HEAD, eyes = {25, -10}, mouth = 22, mouth_width = 1.2,
  behind = function(D, c, p, P)
    if c.hat then return end
    D.push()
    D.translate(2, -44); D.rotate((p.ear_l + p.ear_r) * 0.2 - p.ear_perk * 0.05); D.scale(1, 1 + p.puff * 0.12); D.translate(-2, 44)
    P.shape(FIN, c.h, 7)
    if P.fine then
      D.line({-2, -52, 10, -84}, 0x15111C70, 4); D.line({10, -50, 17, -72}, 0x15111C70, 4)
      D.ellipse(22, -82, 4.6, 4.6, nil, P.PAPER, 2.4)
    end
    D.pop()
  end,
  face = function(D, c, p, P)
    D.shape(JAW, c.light, nil, nil, true)
    D.ellipse(-7, 5, 2.6, 1.9, P.INK); D.ellipse(7, 5, 2.6, 1.9, P.INK)
    for q = -1, 1, 2 do for i = 0, 2 do D.curve(q * (45 + i * 4), -8 + i, q * (42 + i * 4), 0, q * (45 + i * 4), 8 + i, P.INK, 2.6) end end
    D.line({-37, -33, -30, -25}, P.INK, 3); D.line({-30, -33, -37, -25}, P.INK, 3)
  end,
  teeth = function(D, c, p, y)
    local s = p.smile
    D.shape({-24, y - 2, 24, y - 4, 18, y + 8 + s * 4, 0, y + 11 + s * 5, -18, y + 9 + s * 4}, 0x15111CFF, 0x15111CFF, 3)
    for i = 0, 4 do
      D.shape({-22 + i * 9, y - 2, -13.5 + i * 9, y - 2.6, -18 + i * 9, y + 5}, 0xFBF7ECFF)
      if i > 0 and i < 4 then D.shape({-19 + i * 9, y + 8 + s * 4, -13 + i * 9, y + 8 + s * 4, -16 + i * 9, y + 3 + s * 2}, 0xFBF7ECFF) end
    end
  end,
  over = function() end,
  outfit = function(D, c, p, P)
    if not P.fine then return end
    for i = 0, 3 do D.line({-40, -70 + i * 12, 40, -70 + i * 12}, 0x2E4A8CFF, 5) end   -- sailor stripes
    D.shape({-26, -96, 26, -96, 20, -80, 4, -70, 10, -54, 0, -62, -9, -54, -4, -70, -20, -80}, c.ac, P.INK, 4.5, true)   -- neckerchief
    P.stud(0, -73, 3.4)
  end,
  back = function(D, c, p, P)
    D.push()
    D.translate(28, -22); D.rotate(p.head_tilt * 0.7 - p.lean * 0.5 + p.tail); D.translate(-28, 22)
    P.shape(TAIL, c.b)
    D.pop()
  end,
}
