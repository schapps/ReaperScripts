-- @noindex
-- See PunkBear.lua for what goes where.

local HEAD = {0, -30, -30, -34, -54, -20, -67, 4, -62, 28, -36, 44, 0, 48, 36, 44, 62, 28, 67, 4, 54, -20, 30, -34}
local SPIKES = {-15, -26, -22, -62, -8, -50, 1, -80, 9, -50, 24, -60, 15, -26}
local BRACES = {[-1] = {-25, -94, -17, -95, -14, -30, -22, -30}, [1] = {25, -94, 17, -95, 14, -30, 22, -30}}

return {
  name = "Punk frog",
  W = 37, fit = {cap = {-9, -20, 0.7}, head = {0, -6, 0.8}, behind = {0, -18, 0.9}, hats = {antlers = {0, 2}, spiky_hair = {0, -20, 1.05, behind = true}}, cans = 64, cans_arch = 62, mask = 34}, height = 316, width = 266, ear_height = 70,
  skins = {
    {id = "green", name = "Green", b = 0x5FD14AFF, s = 0x2F9A3CFF, hi = 0xC4F59AFF, h = 0xFF3DA0FF, ac = 0xFF3DA0FF, halo = 0x35D6FFFF, tee = 0xF4EFE2FF},
    {id = "toad", name = "Toad", b = 0xA88A4EFF, h = 0x8CF03CFF, ac = 0x8CF03CFF, halo = 0xFF8A3CFF, tee = 0xF4EFE2FF},
    {id = "rainbow", name = "Rainbow", special = true, b = 0xF4F0FAFF, s = 0xC9BFE0FF, h = 0x5FD96AFF, ac = 0xFF5A5AFF, halo = 0xFF4FA3FF,
      bands = {0xFF5A5AFF, 0xFF9A3CFF, 0xFFE22EFF, 0x5FD96AFF, 0x35B6FFFF, 0xA45CFFFF}},
  },
  wig_ears = false,   -- its eye bumps are its ears, and wigs go behind them
  head = HEAD, eyes = {31, -35}, eye_bump = 18.5, hands = {peer = {-41, -38, 46, -137}}, mouth = 17, mouth_width = 1.75, fangs = {{-9, 6, 8}},
  shade = {38, -26, 54, -14, 60, 6, 54, 26, 34, 38, 46, 18, 48, -4},
  behind = function(D, c, p, P)
    if not c.hat then
    D.push()
    D.translate(0, -28); D.rotate((p.ear_l + p.ear_r) * 0.12); D.scale(1, 1 + p.puff * 0.25 + p.ear_perk * 0.08); D.translate(0, 28)
    P.shape(SPIKES, c.h)
    D.pop()
    end
    for q = -1, 1, 2 do P.round(q * 31, -34 - p.ear_perk, 22, 22, c.b, 7) end
  end,
  face = function(D, c, p, P)
    -- Fill in where the eye bumps meet the head
    for q = -1, 1, 2 do D.ellipse(q * 31, -34, 18.5, 18.5, c.b) end
    D.blob({0, 10, 40, 8, 56, 20, 36, 38, 0, 43, -36, 38, -56, 20, -40, 8}, c.light)
    D.ellipse(-6, 4, 2.4, 2, P.INK); D.ellipse(6, 4, 2.4, 2, P.INK)
    D.curve(6, 8, 13, 13, 8, 4, 0xE9EDF2FF, 2.4)   -- nose ring
    for _, s in ipairs({{-50, 0, 4}, {-43, -9, 2.6}, {50, -4, 3.4}}) do D.ellipse(s[1], s[2], s[3], s[3] * 0.85, c.s) end
  end,
  over = function() end,
  outfit = function(D, c, p, P)
    if not P.fine then return end
    for row = 0, 2 do   -- checkerboard
      for col = -3, 3 do
        if (row + col) % 2 == 0 then
          D.shape({col * 10.5 - 5.2, -58 + row * 9, col * 10.5 + 5.2, -58 + row * 9, col * 10.5 + 5.2, -49 + row * 9, col * 10.5 - 5.2, -49 + row * 9}, P.INK)
        end
      end
    end
    for q = -1, 1, 2 do D.shape(BRACES[q], c.ac, P.INK, 3) end
    D.shape({-20, -94, 20, -94, 18, -84, -18, -84}, P.INK)   -- spiked collar
    for i = -2, 2 do D.shape({i * 8 - 3.6, -84, i * 8 + 3.6, -84, i * 8, -75}, 0xE9EDF2FF, P.INK, 1.8) end
  end,
}
