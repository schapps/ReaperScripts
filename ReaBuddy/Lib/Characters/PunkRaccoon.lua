-- @noindex
-- Out at night with a spray can, in a hi-vis vest. See PunkBear.lua for what goes where.

local HEAD = {0, -44, -34, -43, -56, -21, -68, 12, -48, 34, -24, 47, 0, 50, 24, 47, 48, 34, 68, 12, 56, -21, 34, -43}
local EAR_L = {-24, -38, -32, -66, -48, -72, -64, -58, -62, -22}
local EAR_R = {24, -38, 31, -64, 43, -72, 47, -62, 56, -68, 65, -56, 62, -22}   -- a notch out of it
local MASK = {2, 2, 10, -14, 25, -25, 44, -22, 62, 4, 63, 15, 46, 22, 26, 17, 11, 15}   -- right half
local VEST = {
  [-1] = {-20, -96, -47, -83, -50, -27, -12, -27, -13, -70},
  [1] = {20, -96, 47, -83, 50, -27, 12, -27, 13, -70},
}
local X0, Y0, X1, Y1, X2, Y2 = 26, -22, 104, -8, 92, -78   -- the tail bends along this curve
local function at(t)
  local u = 1 - t
  return u * u * X0 + 2 * u * t * X1 + t * t * X2, u * u * Y0 + 2 * u * t * Y1 + t * t * Y2
end

return {
  name = "Punk raccoon",
  W = 42, width = 312, height = 316, ear_height = 80,
  skins = {
    {id = "grey", name = "Grey", b = 0xA7A2C4FF, s = 0x7670A0FF, hi = 0xE2DFF2FF, h = 0xFF3D7FFF, ac = 0xC6F52EFF, halo = 0xFF3D7FFF, tee = 0x35305AFF, mask = 0x3A3160FF, paw = 0x3A3160FF},
    {id = "brown", name = "Brown", b = 0xC09468FF, h = 0x35D6FFFF, ac = 0xFF8A2BFF, halo = 0x35D6FFFF, tee = 0x35305AFF, mask = 0x4A2C28FF, paw = 0x4A2C28FF},
    {id = "rainbow", name = "Rainbow", special = true, b = 0xF4F0FAFF, s = 0xC9BFE0FF, h = 0x35B6FFFF, ac = 0xFFE22EFF, halo = 0xFF4FA3FF, tee = 0x35305AFF, mask = 0x4B3A8CFF,
      bands = {0xFF5A5AFF, 0xFF9A3CFF, 0xFFE22EFF, 0x5FD96AFF, 0x35B6FFFF, 0xA45CFFFF}},
  },
  head = HEAD, eyes = {26, -6}, nose = {-10, 15, 10, 15, 4, 23, -4, 23}, mouth = 32, mouth_width = 0.8, masked = true,
  fangs = {{13, 7, 10, 0xFFD23EFF}},   -- a gold one
  fit = {buds = {48, -4}, head = {0, 3, 1}},
  behind = function(D, c, p, P)
    for q = -1, 1, 2 do
      D.push()
      D.translate(q * 44, -32); D.rotate((q < 0 and p.ear_l or p.ear_r) - q * p.ear_perk * 0.14); D.translate(q * -44, 32 - p.ear_perk * 2)
      P.shape(q < 0 and EAR_L or EAR_R, c.light, 7)
      if P.fine then
        D.push(); D.scale(q, 1); D.shape({37, -38, 39, -54, 47, -58, 55, -51, 55, -30}, c.mask, nil, nil, true); D.pop()
        if q < 0 then D.curve(-65, -48, -77, -44, -66, -36, c.ac, 3) end
      end
      D.pop()
    end
  end,
  face = function(D, c, p, P)
    D.shape({-6, -42, 6, -42, 8, -22, 3, 0, -3, 0, -8, -22}, c.mask, nil, nil, true)
    for q = -1, 1, 2 do
      D.push(); D.scale(q, 1)   -- mirrored, so it stays clockwise
      D.shape({12, -20, 18, -35, 38, -38, 52, -22, 58, -4, 44, -21, 26, -25}, c.light, nil, nil, true)   -- brows
      D.shape({28, 20, 46, 22, 60, 17, 45, 33, 26, 43}, c.light, nil, nil, true)   -- cheeks
      D.shape(MASK, c.mask, nil, nil, true)
      D.pop()
    end
    D.blob({0, 8, 17, 12, 24, 27, 16, 41, 0, 45, -16, 41, -24, 27, -17, 12}, c.light, P.INK, 4)
  end,
  over = function(D, c, p, P)
    if not P.fine then return end
    D.push(); D.translate(p.face_x * 3, 0)   -- a splash of paint
    D.shape({-50, 22, -40, 19, -34, 25, -38, 31, -39, 38, -43, 32, -48, 30}, c.h, nil, nil, true)
    D.ellipse(-31, 32, 2, 2, c.h)
    D.pop()
  end,
  outfit = function(D, c, p, P)
    if P.fine then   -- drips down the shirt
      D.line({-5, -70, -5, -52}, c.h, 4); D.line({3, -70, 3, -42}, c.h, 4); D.ellipse(-5, -51, 2.8, 3.4, c.h); D.ellipse(3, -41, 2.8, 3.4, c.h)
      D.shape({-13, -84, 13, -84, 10, -68, -10, -68}, c.h)
    end
    for q = -1, 1, 2 do P.shape(VEST[q], c.ac) end
    if not P.fine then return end
    for q = -1, 1, 2 do   -- reflective strips
      D.line({q * 33, -86, q * 34, -48}, 0xE9EDF2FF, 6)
    end
    D.line({-47, -44, -15, -44}, 0xE9EDF2FF, 6); D.line({15, -44, 47, -44}, 0xE9EDF2FF, 6)
    -- Spray can in the pocket
    D.shape({21, -66, 33, -66, 33, -44, 21, -44}, c.h, P.INK, 3)
    D.shape({23, -71, 31, -71, 32, -66, 22, -66}, 0xE9EDF2FF, P.INK, 2.6)
    D.shape({25, -76, 29, -76, 29, -71, 25, -71}, P.PAPER, P.INK, 2.4)
    D.shape({17, -54, 38, -54, 38, -34, 17, -34}, D.mix(c.ac, 0x1A1030FF, 0.25), P.INK, 3)
  end,
  back = function(D, c, p, P)
    D.push()
    D.translate(X0, Y0); D.rotate(p.head_tilt * 0.5 - p.lean * 0.5 + p.tail); D.translate(-X0, -Y0)
    P.limb(X0, Y0, X1, Y1, X2, Y2, c.b, 34)
    if P.fine then
      for i = 0, 2 do
        local x0, y0 = at(0.44 + i * 0.2)
        local x1, y1 = at(0.54 + i * 0.2)
        D.line({x0, y0, x1, y1}, c.bands and c.bands[i * 2 + 1] or c.mask, 34)
      end
      D.ellipse(X2, Y2 - 5, 13, 11, c.mask)
    end
    D.pop()
  end,
}
