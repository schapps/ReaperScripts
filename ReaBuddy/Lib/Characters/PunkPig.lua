-- @noindex
-- Mohawk, nose ring and overalls. See PunkBear.lua for what goes where.

local HEAD = {0, -46, -34, -44, -55, -22, -61, 6, -55, 31, -34, 47, 0, 50, 34, 47, 55, 31, 61, 6, 55, -22, 34, -44}
local HAWK = {-12, -36, -22, -60, -13, -62, -17, -88, -3, -74, 4, -100, 11, -74, 25, -88, 19, -62, 29, -58, 15, -36}
local EAR = {}
for q = -1, 1, 2 do EAR[q] = {q * 24, -42, q * 38, -62, q * 60, -58, q * 74, -36, q * 72, -12, q * 58, -18, q * 48, -28} end
local BIB = {-25, -76, 25, -76, 28, -50, 48, -50, 50, -26, -50, -26, -48, -50, -28, -50}
-- The curl of the tail
local CURL = {}
for i = 0, 22 do
  local t = i / 22
  local a = t * 2.9 * math.pi
  CURL[#CURL + 1] = 46 + t * 34 + 11 * math.sin(a)
  CURL[#CURL + 1] = -36 - t * 10 - 11 + 11 * math.cos(a)
end

return {
  name = "Punk pig",
  W = 42, width = 284, height = 336, ear_height = 98,
  skins = {
    {id = "pink", name = "Pink", b = 0xFF9C9CFF, s = 0xD9605FFF, hi = 0xFFDAD4FF, h = 0x2FE08AFF, ac = 0xFFD23EFF, halo = 0x2FE08AFF, tee = 0xF4EFE2FF, ear = 0xF2606BFF, jeans = 0x2F66C9FF},
    {id = "black", name = "Black", b = 0x5A4E72FF, h = 0xFF3DA0FF, ac = 0xFF3DA0FF, halo = 0xFF3DA0FF, tee = 0xFFE22EFF, ear = 0xFF8C9AFF, jeans = 0x2B2538FF},
    {id = "ginger", name = "Ginger", b = 0xF08A3CFF, h = 0x35B6FFFF, ac = 0xFFE22EFF, halo = 0x35B6FFFF, tee = 0xF4EFE2FF, ear = 0xFFBE8AFF, jeans = 0x1F7A5CFF},
    {id = "rainbow", name = "Rainbow", special = true, b = 0xF4F0FAFF, s = 0xC9BFE0FF, h = 0xFF5A5AFF, ac = 0xFFD23EFF, halo = 0xFF4FA3FF, tee = 0xF4EFE2FF, ear = 0xFF9FC4FF, jeans = 0x7B5BEFFF,
      bands = {0xFF5A5AFF, 0xFF9A3CFF, 0xFFE22EFF, 0x5FD96AFF, 0x35B6FFFF, 0xA45CFFFF}},
  },
  head = HEAD, eyes = {25, -13}, mouth = 37, mouth_width = 0.8,
  fangs = {{-11, 8, -9}, {12, 7, -7}},   -- tusks
  fit = {buds = {38, -2}, head = {0, 3, 1}},
  behind = function(D, c, p, P)
    if c.hat then return end
    D.push()
    D.translate(0, -36); D.rotate((p.ear_l + p.ear_r) * 0.12); D.scale(1, 1 + p.puff * 0.2 + p.ear_perk * 0.06); D.translate(0, 36)
    P.shape(HAWK, c.h, 7)
    if P.fine then
      local line = D.mix(c.h, 0x10202AFF, 0.4)
      D.line({-5, -50, -9, -74}, line, 4); D.line({5, -50, 6, -82}, line, 4); D.line({13, -50, 18, -74}, line, 4)
    end
    D.pop()
  end,
  face = function(D, c, p, P)
    D.blob({0, 0, 15, 2, 24, 14, 16, 27, 0, 29, -16, 27, -24, 14, -15, 2}, c.ear, P.INK, 5)
    D.line({-11, 6, -2, 4.6}, 0xFFFFFF90, 3)
    for q = -1, 1, 2 do D.ellipse(q * 8, 15, 4, 6, P.INK) end
  end,
  over = function(D, c, p, P)
    for q = -1, 1, 2 do
      D.push()
      D.translate(q * 34, -44); D.rotate((q < 0 and p.ear_l or p.ear_r) - q * math.max(-0.1, p.ear_perk) * 0.35); D.translate(q * -34, 44)
      P.shape(EAR[q], c.b, 7)
      if P.fine then
        D.push(); D.scale(q, 1); D.shape({36, -45, 44, -52, 56, -49, 65, -34, 65, -24, 52, -32}, c.ear, nil, nil, true); D.pop()
        if q > 0 then D.shape({66, -34, 78, -32, 76, -20, 64, -22}, c.ac, P.INK, 3) end   -- tag
      end
      D.pop()
    end
    if P.fine then   -- nose ring
      D.push(); D.translate(p.face_x * 6, p.face_y * 4)
      D.bezier(-7, 19, -12, 39, 12, 39, 7, 19, P.INK, 7)
      D.bezier(-7, 19, -12, 39, 12, 39, 7, 19, 0xF2C14EFF, 3.4)
      D.pop()
    end
  end,
  outfit = function(D, c, p, P)
    for q = -1, 1, 2 do P.shape(q < 0 and {-17, -72, -26, -70, -36, -90, -25, -95} or {17, -72, 26, -70, 36, -90, 25, -95}, c.jeans, 5) end
    P.shape(BIB, c.jeans)
    if not P.fine then return end
    for q = -1, 1, 2 do D.ellipse(q * 20, -69, 4, 4, c.ac, P.INK, 2.6) end
    D.shape({-13, -62, 11, -62, 10, -46, -1, -41, -12, -46}, D.mix(c.jeans, 0x10101EFF, 0.3), P.INK, 3)   -- pocket
    D.line({-9, -58.5, 7, -58.5}, c.ac, 2)
    D.push(); D.translate(31, -39); D.rotate(0.2)   -- patch
    D.shape({-9, -8, 9, -8, 9, 8, -9, 8}, c.h, P.INK, 3)
    D.line({-4, -4, 4, 4}, P.INK, 3); D.line({4, -4, -4, 4}, P.INK, 3)
    D.pop()
  end,
  back = function(D, c, p, P)
    D.push()
    D.translate(46, -36); D.rotate(p.head_tilt * 0.5 - p.lean * 0.5 - (p.smile - 0.5) * 0.3 + p.tail); D.translate(-46, 36)
    local x, y = CURL[#CURL - 1], CURL[#CURL]
    if P.fine then
      D.line(CURL, P.INK, 15); D.ellipse(x, y, 7.5, 7.5, P.INK)
      D.line(CURL, c.b, 7); D.ellipse(x, y, 3.5, 3.5, c.b)
    else
      D.line(CURL, c.halo, 25); D.ellipse(x, y, 12.5, 12.5, c.halo)
    end
    D.pop()
  end,
}
