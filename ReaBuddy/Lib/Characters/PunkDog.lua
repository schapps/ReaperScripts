-- @noindex
-- A beagle. See PunkBear.lua for what goes where.

local HEAD = {0, -50, -30, -46, -50, -24, -54, 4, -46, 30, -28, 46, 0, 50, 28, 46, 46, 30, 54, 4, 50, -24, 30, -46}
local BLAZE = {-6, -45, 6, -45, 9, -20, 8, 2, -8, 2, -9, -20}
local EAR = {}
for q = -1, 1, 2 do EAR[q] = {q * 30, -44, q * 50, -44, q * 68, -22, q * 78, 18, q * 70, 38, q * 54, 34, q * 46, 10, q * 46, -14} end
local TAIL = {28, -42, 52, -44, 66, -66, 66, -94, 78, -108, 88, -92, 86, -58, 66, -28, 34, -20}
local TIP = {65, -86, 67, -97, 78, -108, 88, -92, 87, -78, 76, -84}

return {
  name = "Punk beagle",
  fit = {buds = {52, 10}, ear_cans = false},   -- earbuds in the ear, headphones over the floppy ears
  W = 41, height = 316, width = 284, ear_height = 66,
  skins = {
    {id = "tricolor", name = "Tricolor", b = 0xE8923AFF, s = 0xB9641EFF, hi = 0xFFC98AFF, h = 0x3CF0A0FF, ac = 0xFF3D5EFF, halo = 0x3CF0A0FF, ear = 0x6A3420FF, paw = 0xFBF7ECFF, tee = 0x3A3350FF},
    {id = "lemon", name = "Lemon", b = 0xF5D48CFF, h = 0xA45CFFFF, ac = 0x35B6FFFF, halo = 0xA45CFFFF, ear = 0xD08F3CFF, paw = 0xFBF7ECFF, tee = 0x3A3350FF},
    {id = "rainbow", name = "Rainbow", special = true, b = 0xF4F0FAFF, s = 0xC9BFE0FF, h = 0x5FD96AFF, ac = 0xFF5A5AFF, halo = 0xFF4FA3FF, ear = 0x7B5BEFFF, tee = 0x3A3350FF,
      bands = {0xFF5A5AFF, 0xFF9A3CFF, 0xFFE22EFF, 0x5FD96AFF, 0x35B6FFFF, 0xA45CFFFF}},
  },
  head = HEAD, eyes = {22, -10}, nose = {-12, 7, 12, 7, 5, 17, -5, 17}, mouth = 28,
  fangs = {{-7, 8, -8}},   -- an underbite
  shade = {30, -40, 44, -22, 47, 4, 40, 26, 26, 42, 36, 18, 36, -10},
  behind = function() end,
  face = function(D, c, p, P)
    D.shape(BLAZE, c.light)
    D.blob({0, 0, 20, 4, 33, 21, 27, 38, 10, 45, -10, 45, -27, 38, -33, 21, -20, 4}, c.light, P.INK, 4)
    for _, s in ipairs({{-21, 22}, {-25, 28}, {21, 22}, {25, 28}}) do D.ellipse(s[1], s[2], 1.5, 1.5, P.INK) end
  end,
  over = function(D, c, p, P)
    for q = -1, 1, 2 do
      D.push()
      D.translate(q * 40, -36); D.rotate((q < 0 and p.ear_l or p.ear_r) - q * math.max(-0.1, p.ear_perk) * 0.45); D.translate(q * -40, 36)
      P.shape(EAR[q], c.ear, 7)
      if P.fine and q > 0 then
        for i = 0, 1 do D.curve(74 + i * 1.5, -2 + i * 12, 84 + i * 1.5, 0 + i * 12, 76 + i * 1.5, 8 + i * 12, P.PAPER, 2.8) end
      end
      D.pop()
    end
    if not c.hat then   -- goggles, pushed up
      P.shape({-44, -42, -20, -50, 20, -50, 44, -42, 44, -34, 20, -41, -20, -41, -44, -34}, 0x3A3350FF, 5)
      for q = -1, 1, 2 do
        P.round(q * 16, -47, 13, 11, c.h, 5)
        if P.fine then D.line({q * 16 - 6, -46, q * 16 - 1, -52}, P.PAPER, 3) end
      end
    end
  end,
  outfit = function(D, c, p, P)
    if not P.fine then return end
    for s = -1, 1, 2 do   -- crossed bones
      D.push()
      D.translate(0, -52); D.rotate(s * 0.6)
      D.line({-19, 0, 19, 0}, P.PAPER, 6)
      for e = -1, 1, 2 do D.ellipse(e * 20, -3.6, 4.4, 4.4, P.PAPER); D.ellipse(e * 20, 3.6, 4.4, 4.4, P.PAPER) end
      D.pop()
    end
    D.shape({-24, -96, 24, -96, 20, -84, -20, -84}, c.ac, P.INK, 4)   -- collar and tag
    for i = -1, 1 do P.stud(i * 12, -90, 2.6) end
    D.ellipse(0, -77, 6.5, 6.5, 0xFFE22EFF, P.INK, 3)
  end,
  back = function(D, c, p, P)
    D.push()
    D.translate(30, -30); D.rotate(p.head_tilt * 0.5 - p.lean * 0.5 + (p.smile - 0.5) * 0.3 + p.tail); D.translate(-30, 30)
    P.shape(TAIL, c.b)
    if P.fine then D.shape(TIP, c.light, P.INK, 4.5, true) end
    D.pop()
  end,
}
