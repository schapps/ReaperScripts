-- @noindex
-- A surfer. See PunkBear.lua for what goes where.

local HEAD = {0, -44, -32, -43, -54, -24, -65, 6, -54, 32, -32, 45, 0, 49, 32, 45, 54, 32, 65, 6, 54, -24, 32, -43}
local MASK = {0, -18, 14, -30, 38, -30, 54, -6, 58, 8, 48, 29, 30, 40, 0, 44, -30, 40, -48, 29, -58, 8, -54, -6, -38, -30, -14, -30}
local CROWN = {-37, -38, -32, -68, -14, -76, 14, -76, 32, -68, 37, -38}
local BRIM = {-36, -46, 36, -46, 64, -26, 58, -20, 30, -31, -30, -31, -58, -20, -64, -26}
local TAIL = {24, -38, 52, -34, 78, -50, 98, -76, 108, -70, 104, -38, 84, -14, 56, -4, 26, -12}
local WAVE = {-42, -32, -44, -50, -30, -62, -12, -68, 6, -64, 12, -54, 6, -48, -2, -51, -2, -44, 8, -38, 24, -40, 44, -48, 45, -32}

return {
  name = "Punk sea otter",
  W = 40, height = 316, width = 296, ear_height = 80,
  skins = {
    {id = "brown", name = "Brown", b = 0x9A5E3CFF, s = 0x6B3C24FF, hi = 0xD59A72FF, h = 0xFF5FA2FF, ac = 0xFFD23EFF, halo = 0x2EE6E0FF, tee = 0xFFD23EFF, light = 0xFFE9CCFF},
    {id = "silver", name = "Silver", b = 0x7F8BA3FF, h = 0xFFB02EFF, ac = 0xFF5A4BFF, halo = 0xFF6B5AFF, tee = 0xF4EFE2FF},
    {id = "rainbow", name = "Rainbow", special = true, b = 0xF4F0FAFF, s = 0xC9BFE0FF, h = 0x35B6FFFF, ac = 0xFFE22EFF, tee = 0xFFE22EFF, halo = 0xFF4FA3FF,
      bands = {0xFF5A5AFF, 0xFF9A3CFF, 0xFFE22EFF, 0x5FD96AFF, 0x35B6FFFF, 0xA45CFFFF}},
  },
  light_face = true,
  head = HEAD, eyes = {27, -9}, nose = {-14, 7, 14, 7, 9, 17, 0, 20, -9, 17}, mouth = 27, cat_mouth = 12,
  fit = {buds = {60, 18}, head = {0, 3, 1}, halo = 14},
  behind = function(D, c, p, P)
    for q = -1, 1, 2 do
      D.push()
      D.translate(q * 58, -22 - p.ear_perk * 3); D.rotate(q < 0 and p.ear_l or p.ear_r)
      P.round(0, 0, 10, 10, c.b, 6)
      if P.fine then D.ellipse(0, 1, 3.6, 4, P.INK) end
      D.pop()
    end
  end,
  face = function(D, c, p, P)
    D.shape(MASK, c.light, nil, nil, true)
    for q = -1, 1, 2 do
      for i = 0, 2 do D.curve(q * 25, 20 + i * 5, q * 38, 17 + i * 7, q * 51, 17 + i * 9, P.INK, 2.6) end
    end
  end,
  over = function(D, c, p, P)   -- bucket hat
    if c.hat then return end
    P.shape(CROWN, c.h)
    P.shape(BRIM, c.h)
    if P.fine then
      D.line({-33, -50, 33, -50}, P.INK, 4)
      D.line({-50, -29, -32, -38, 32, -38, 50, -29}, 0xFFFFFF70, 2.4)
      D.ellipse(0, -63, 6.5, 6.5, P.PAPER, P.INK, 2.6)   -- smiley badge
      D.ellipse(-2.3, -64.6, 1.1, 1.5, P.INK); D.ellipse(2.3, -64.6, 1.1, 1.5, P.INK)
      D.curve(-3, -61.6, 0, -58.6, 3, -61.6, P.INK, 1.5)
    end
  end,
  outfit = function(D, c, p, P)
    if not P.fine then return end
    D.ellipse(22, -68, 8, 8, 0xFF5A4BFF, P.INK, 2.6)   -- sun, and a wave
    D.shape(WAVE, 0x2C9BE8FF, P.INK, 3.4, true)
    for _, s in ipairs({{-26, -62, 4}, {-14, -67, 4.6}, {-1, -66, 4.4}, {8, -57, 4.4}}) do D.ellipse(s[1], s[2], s[3], s[3], P.PAPER) end
    D.line({-34, -42, -26, -46, -18, -46, -10, -40}, P.PAPER, 2.6)
    for i = -2, 2 do D.ellipse(i * 8, -84 - i * i * 1.6, 4, 3.6, P.PAPER, P.INK, 1.8) end   -- shell necklace
  end,
  back = function(D, c, p, P)
    D.push()
    D.translate(28, -24); D.rotate(p.head_tilt * 0.6 - p.lean * 0.5 + p.tail); D.translate(-28, 24)
    P.shape(TAIL, c.b)
    if P.fine then D.curve(60, -16, 84, -24, 96, -48, c.s, 6) end
    D.pop()
  end,
}
