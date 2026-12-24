-- @noindex
-- A rockhopper in a torn tailcoat. See PunkBear.lua for what goes where.

local HEAD = {0, -50, -28, -47, -48, -28, -58, 4, -52, 30, -32, 46, 0, 50, 32, 46, 52, 30, 58, 4, 48, -28, 28, -47}
local SPIKES = {-20, -38, -27, -62, -13, -56, -8, -76, 2, -60, 14, -72, 15, -56, 28, -58, 22, -38}
local MASK = {0, 2, 10, -10, 40, -10, 51, 6, 46, 28, 29, 40, 0, 44, -29, 40, -46, 28, -51, 6, -40, -10, -10, -10}
local CREST, COAT, TAILS = {}, {}, {}
for q = -1, 1, 2 do
  CREST[q] = {q * 5, -29, q * 24, -37, q * 48, -44, q * 78, -62, q * 68, -47, q * 88, -42, q * 70, -35, q * 82, -22, q * 60, -28, q * 30, -28}
  COAT[q] = {q * 20, -96, q * 45, -83, q * 48, -30, q * 30, -26, q * 19, -56, q * 13, -72}
  TAILS[q] = {q * 14, -46, q * 46, -46, q * 60, -8, q * 50, -14, q * 44, -2, q * 34, -12, q * 26, -6}
end

return {
  name = "Punk penguin",
  W = 41, height = 316, width = 306, ear_height = 82,
  skins = {   -- h: the long brow feathers, ac: beak
    {id = "classic", name = "Classic", b = 0x38406AFF, s = 0x232848FF, hi = 0x8590CCFF, h = 0xFFE22EFF, ac = 0xFF7A2BFF, halo = 0xFFE22EFF, tee = 0xF4EFE2FF},
    {id = "blue", name = "Blue", b = 0x2F8FE0FF, h = 0xFF4FA3FF, ac = 0xFFB02EFF, halo = 0xFF4FA3FF, tee = 0xF4EFE2FF},
    {id = "rainbow", name = "Rainbow", special = true, b = 0xF4F0FAFF, s = 0xC9BFE0FF, h = 0xFFE22EFF, ac = 0xFF9A3CFF, halo = 0xFF4FA3FF,
      bands = {0xFF5A5AFF, 0xFF9A3CFF, 0xFFE22EFF, 0x5FD96AFF, 0x35B6FFFF, 0xA45CFFFF}},
  },
  head = HEAD, eyes = {24, -7}, mouth = 20,
  fit = {head = {0, 4, 0.95}, halo = 14},
  behind = function(D, c, p, P)
    if c.hat then return end
    D.push()
    D.translate(0, -40); D.rotate((p.ear_l + p.ear_r) * 0.2); D.scale(1, 1 + p.puff * 0.25 + p.ear_perk * 0.08); D.translate(0, 40)
    P.shape(SPIKES, c.b, 7)
    D.pop()
  end,
  face = function(D, c, p, P) D.shape(MASK, c.light, nil, nil, true) end,
  beak = function(D, c, open, smile)
    local INK = 0x15111CFF
    if open > 0.1 then
      D.shape({-12, -2, 12, -2, 8, 6 + open * 10, 0, 12 + open * 12, -8, 6 + open * 10}, 0xFF3D5EFF, INK, 4)
    end
    D.shape({-18, -2, -7, -10, 0, -12, 7, -10, 18, -2, 7, 5, 1, 13, -6, 5}, c.ac, INK, 4.4)   -- hooked
    D.line({-8, -5, -2, -8}, 0xFFFFFFA0, 3)
    if open <= 0.1 then D.curve(-14, -1 - smile, 0, 3 + smile * 2, 14, -1 - smile * 3, INK, 3) end
  end,
  over = function(D, c, p, P)
    for q = -1, 1, 2 do
      D.push()
      D.translate(q * 8, -30)
      D.rotate((q < 0 and p.ear_l or p.ear_r) * 0.6 - q * (p.ear_perk * 0.2 + p.brow * 0.08 - p.focus * 0.12))
      D.translate(q * -8, 30)
      P.shape(CREST[q], c.h, 5)
      D.pop()
    end
  end,
  outfit = function(D, c, p, P)
    if P.fine then
      for i = 0, 2 do D.ellipse(0, -62 + i * 12, 2.3, 2.3, P.INK) end   -- shirt buttons
    end
    for q = -1, 1, 2 do
      P.shape(COAT[q], 0x4B3A8CFF)
      if P.fine then D.push(); D.scale(q, 1); D.shape({18, -93, 33, -84, 27, -70, 22, -60, 14, -74}, P.INK); D.pop() end   -- lapel
    end
    if P.fine then
      D.shape({0, -80, -14, -71, -14, -88}, 0xFF3D5EFF, P.INK, 3.4)   -- bow tie, coming loose
      D.shape({0, -80, 14, -86, 12, -69}, 0xFF3D5EFF, P.INK, 3.4)
      D.ellipse(0, -79, 3.6, 3.6, 0xFF3D5EFF, P.INK, 2.6)
      D.line({31, -56, 41, -52}, 0xE9EDF2FF, 3); D.ellipse(31, -56, 2.4, 2.4, 0xE9EDF2FF)   -- safety pins
      D.line({30, -48, 40, -44}, 0xE9EDF2FF, 3); D.ellipse(30, -48, 2.4, 2.4, 0xE9EDF2FF)
      D.shape({-40, -58, -28, -58, -28, -47, -40, -47}, c.h, P.INK, 2.4)   -- patch
    end
  end,
  tail = false,   -- the back is a coat
  back = function(D, c, p, P)   -- coat tails
    for q = -1, 1, 2 do
      D.push()
      D.translate(q * 28, -46); D.rotate(p.feet_swing * 0.6 - p.lean * 0.4 - q * p.puff * 0.2); D.translate(q * -28, 46)
      P.shape(TAILS[q], 0x4B3A8CFF)
      D.pop()
    end
  end,
}
