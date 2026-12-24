-- @noindex
-- See PunkBear.lua for what goes where.

local HEAD = {0, -42, -32, -42, -52, -22, -59, 4, -56, 28, -36, 46, 0, 50, 36, 46, 56, 28, 59, 4, 52, -22, 32, -42}
local CAP = {-46, -30, -44, -54, -26, -70, 4, -74, 32, -66, 46, -48, 48, -30}
local FRONT = {-12, -36, -10, -62, 8, -70, 28, -62, 36, -36}
local BILL = {-44, -38, -78, -40, -88, -30, -70, -24, -38, -24}   -- worn sideways
local TAIL = {26, -22, 50, -42, 74, -70, 92, -76, 104, -62, 100, -42, 76, -16, 50, -4, 28, -8}
local SHIRT = {
  [-1] = {-20, -96, -46, -83, -50, -28, -14, -28, -13, -72},
  [1] = {20, -96, 46, -83, 50, -28, 14, -28, 13, -72},
}
local TOOTH_L, TOOTH_R = {-10, 1, 0, 1, 0, 17, -9, 16}, {0, 1, 10, 1, 9, 13, 5, 17, 0, 17}   -- one chipped

return {
  name = "Punk beaver",
  W = 41, fit = {buds = {53, 12}, head = {0, 4, 1}, halo = 14}, height = 312, width = 292, ear_height = 78,
  skins = {
    {id = "rust", name = "Rust", b = 0xB9582CFF, s = 0x83381AFF, hi = 0xF0A070FF, h = 0x2E6BFFFF, ac = 0xFFC62EFF, halo = 0xFF8A2EFF, tee = 0xF4EFE2FF},
    {id = "dark", name = "Dark", b = 0x6E5648FF, h = 0xD92A4AFF, ac = 0x9BE03CFF, halo = 0x9BE03CFF, tee = 0xF4EFE2FF},
    {id = "rainbow", name = "Rainbow", special = true, b = 0xF4F0FAFF, s = 0xC9BFE0FF, h = 0xFF9A3CFF, ac = 0x35B6FFFF, halo = 0xFF4FA3FF,
      bands = {0xFF5A5AFF, 0xFF9A3CFF, 0xFFE22EFF, 0x5FD96AFF, 0x35B6FFFF, 0xA45CFFFF}},
  },
  head = HEAD, eyes = {22, -8}, nose = {-13, 11, 13, 11, 7, 20, -7, 20}, mouth = 28, mouth_width = 0.85,
  behind = function(D, c, p, P)
    for q = -1, 1, 2 do
      D.push()
      D.translate(q * 50, -28 - p.ear_perk * 3); D.rotate(q < 0 and p.ear_l or p.ear_r)
      P.round(0, 0, 11, 11, c.b, 6)
      if P.fine then D.ellipse(0, 1, 4, 4.6, P.INK) end
      D.pop()
    end
  end,
  face = function(D, c, p, P)
    D.blob({0, 8, 22, 8, 36, 22, 28, 38, 0, 42, -28, 38, -36, 22, -22, 8}, c.light, P.INK, 4)
    for q = -1, 1, 2 do for i = 0, 1 do D.ellipse(q * (21 + i * 6), 24 + i * 4, 1.6, 1.6, P.INK) end end
  end,
  teeth = function(D, c, p, y)
    D.push(); D.translate(0, y + 2)
    D.shape(TOOTH_L, 0xFBF7ECFF, 0x15111CFF, 2.8)
    D.shape(TOOTH_R, 0xFFC62EFF, 0x15111CFF, 2.8)
    D.pop()
  end,
  over = function(D, c, p, P)
    if c.hat then return end
    P.shape(BILL, c.h)
    P.shape(CAP, c.h)
    if P.fine then
      D.shape(FRONT, P.PAPER, P.INK, 4)
      D.shape({14, -62, 4, -48, 12, -48, 8, -39, 22, -53, 13, -53, 20, -62}, c.ac, P.INK, 2, true)
      D.line({-40, -35, -18, -38}, 0xFFFFFF50, 3)
    end
  end,
  outfit = function(D, c, p, P)
    if P.fine then D.line({-8, -60, 8, -46}, P.INK, 4.5); D.line({8, -60, -8, -46}, P.INK, 4.5) end
    for q = -1, 1, 2 do   -- open flannel
      P.shape(SHIRT[q], 0xD92A4AFF)
      if P.fine then
        for i = 0, 3 do D.line({q * 17, -76 + i * 13, q * (44 + i), -76 + i * 13}, 0x15111C90, 4) end
        for i = 0, 2 do D.line({q * (22 + i * 10), -84 + i * 4, q * (22 + i * 10), -31}, 0x15111C70, 3.4) end
        D.line({q * 30, -82, q * 30, -31}, 0xFBF7EC60, 1.6)
      end
    end
  end,
  back = function(D, c, p, P)
    D.push()
    D.translate(30, -18); D.rotate(p.head_tilt * 0.5 - p.level * 0.08 + p.tail); D.translate(-30, 18)
    P.shape(TAIL, c.s)
    if P.fine then
      for i = 0, 3 do D.line({48 + i * 13, -14 - i * 11, 60 + i * 12, -44 - i * 8}, P.INK, 2.6) end
      for i = 0, 2 do D.line({52 + i * 5, -36 + i * 10, 84 + i * 6, -64 + i * 11}, P.INK, 2.6) end
    end
    D.pop()
  end,
}
