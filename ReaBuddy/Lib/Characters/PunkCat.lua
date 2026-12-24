-- @noindex
-- See PunkBear.lua for what goes where.

local HEAD = {0, -42, -36, -44, -60, -32, -65, 2, -56, 32, -32, 46, 0, 49, 32, 46, 56, 32, 65, 2, 60, -32, 36, -44}
local EAR_L = {-60, -24, -57, -84, -20, -40}
local EAR_R = {60, -24, 60, -58, 52, -62, 57, -84, 40, -66, 20, -40}   -- torn
local TAIL = {28, -38, 58, -30, 74, -52, 66, -82, 84, -104, 98, -86, 88, -70, 94, -44, 72, -14, 34, -18}
local TIP = {72, -90, 84, -104, 98, -86, 89, -72, 81, -80, 76, -78}
local HOOD = {
  [-1] = {-20, -96, -42, -83, -45, -27, -14, -27, -16, -72},
  [1] = {20, -96, 42, -83, 45, -27, 14, -27, 16, -72},
}

return {
  name = "Punk cat",
  W = 37, height = 324, width = 296, ear_height = 90,
  skins = {
    {id = "white", name = "White", b = 0xFFFDF6FF, s = 0xD9D3E6FF, hi = 0xFFFFFFFF, h = 0xFFDE4AFF, ac = 0xFF4F8BFF, halo = 0x35D6FFFF, tee = 0x35D6FFFF},
    {id = "grey", name = "Grey", b = 0xA6A9BAFF, h = 0xFF8A3CFF, ac = 0x8CF03CFF, halo = 0xFF8A3CFF, tee = 0xF4EFE2FF},
    {id = "rainbow", name = "Rainbow", special = true, b = 0xF4F0FAFF, s = 0xC9BFE0FF, h = 0xFFE22EFF, ac = 0x35B6FFFF, halo = 0xFF4FA3FF,
      bands = {0xFF5A5AFF, 0xFF9A3CFF, 0xFFE22EFF, 0x5FD96AFF, 0x35B6FFFF, 0xA45CFFFF}},
  },
  head = HEAD, eyes = {25, -8}, mouth = 17, cat_mouth = 17, brows = true,
  fit = {buds = {46, -6}, head = {0, 2, 0.95}},
  shade = {40, -34, 54, -24, 57, 2, 50, 26, 32, 40, 44, 18, 46, -8},
  behind = function(D, c, p, P)
    for q = -1, 1, 2 do
      D.push()
      D.translate(q * 42, -32 - p.ear_perk * 3); D.rotate((q < 0 and p.ear_l or p.ear_r) - q * p.ear_perk * 0.1); D.translate(q * -42, 32)
      P.shape(q < 0 and EAR_L or EAR_R, c.h, 7)
      if P.fine and q < 0 then
        for i = 0, 1 do D.curve(-57 + i, -62 + i * 13, -68 + i, -59 + i * 13, -59 + i, -52 + i * 13, P.PAPER, 2.8) end
      end
      D.pop()
    end
  end,
  face = function(D, c, p, P)   -- sprayed cheeks, one of them dripping
    for q = -1, 1, 2 do D.ellipse(q * 45, 17, 10.5, 7, 0xFF7FA6FF) end
    D.line({-48, 19, -48, 31}, 0xFF7FA6FF, 4); D.ellipse(-48, 31, 2.6, 3.2, 0xFF7FA6FF)
    D.ellipse(39, 27, 1.8, 1.8, 0xFF7FA6FF)
  end,
  over = function() end,
  outfit = function(D, c, p, P)
    if P.fine then   -- fishbone
      D.line({-10, -52, 9, -52}, P.INK, 3.4)
      for i = 0, 2 do D.line({-5 + i * 5, -58, -5 + i * 5, -46}, P.INK, 3) end
      D.shape({8, -59, 17, -52, 8, -45}, P.INK)
      D.shape({-15, -58, -9, -52, -15, -46}, P.INK)
    end
    for q = -1, 1, 2 do P.shape(HOOD[q], c.ac) end
    if P.fine then
      D.line({-15, -80, -16, -64}, P.PAPER, 3); D.line({15, -80, 16, -66}, P.PAPER, 3)   -- drawstrings
      D.line({-38, -44, -24, -42}, P.INK, 3.4); D.line({38, -44, 24, -42}, P.INK, 3.4)
      D.shape({-21, -95, 21, -95, 18, -85, -18, -85}, P.INK)   -- collar and bell
      for q = -1, 1, 2 do P.stud(q * 13, -90, 2.4) end
      D.ellipse(0, -82, 7, 7, c.h, P.INK, 3); D.line({-4, -82, 4, -82}, P.INK, 2); D.ellipse(0, -79, 1.5, 1.5, P.INK)
    end
  end,
  back = function(D, c, p, P)
    D.push()
    D.translate(30, -28); D.rotate(p.head_tilt * 0.6 - p.lean * 0.5 - p.ear_perk * 0.05 + p.tail); D.translate(-30, 28)
    P.shape(TAIL, c.b)
    if P.fine then D.shape(TIP, c.h, P.INK, 4.5, true) end
    D.pop()
  end,
}
