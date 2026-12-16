-- @noindex
-- See PunkBear.lua for what goes where.

local HEAD = {0, -42, -32, -40, -52, -18, -57, 10, -48, 34, -24, 48, 0, 50, 24, 48, 48, 34, 57, 10, 52, -18, 32, -40}
local UP = {-34, -30, -42, -72, -37, -106, -26, -114, -14, -104, -8, -72, -8, -32}
local UP_IN = {-28, -42, -31, -76, -26, -98, -19, -76, -17, -42}
local BENT = {8, -32, 14, -86, 34, -95, 68, -76, 63, -58, 38, -66, 34, -32}
local BENT_IN = {37, -83, 60, -71, 57, -65, 38, -74}
local HAIR = {-28, -30, -32, -58, -16, -48, -6, -72, 4, -50, 23, -62, 20, -30}
local TEETH = {-8, 4, 8, 4, 7, 15, 1, 15, 0.5, 13, -1, 14, -7, 14}

return {
  name = "Punk rabbit",
  W = 33, fit = {buds = {22, -10}, head = {-4, 6, 0.9}}, height = 346, width = 304, ear_height = 118,
  skins = {
    {id = "teal", name = "Teal", b = 0x19C9B8FF, s = 0x0C8F8BFF, hi = 0x7DF0DFFF, h = 0xFF3D9AFF, ac = 0xFFE22EFF, halo = 0xFF6DB3FF, boots = 0xD92A68FF, nose = 0xFF3D7FFF},
    {id = "grey", name = "Grey", b = 0xA79FB0FF, h = 0x35D6FFFF, ac = 0xFF8A3CFF, halo = 0xFF8A3CFF, nose = 0xFF7FA6FF},
    {id = "rainbow", name = "Rainbow", special = true, b = 0xF4F0FAFF, s = 0xC9BFE0FF, h = 0xA45CFFFF, ac = 0x8CF0E0FF, halo = 0xFF4FA3FF,
      bands = {0xFF5A5AFF, 0xFF9A3CFF, 0xFFE22EFF, 0x5FD96AFF, 0x35B6FFFF, 0xA45CFFFF}},
  },
  head = HEAD, eyes = {22, -11}, nose = {-8, 12, 8, 12, 0, 20}, mouth = 25, mouth_width = 0.85,
  behind = function(D, c, p, P)
    local inner = D.mix(c.s, P.INK, 0.3)
    D.push()
    D.translate(-20, -34); D.rotate(p.ear_l - 0.03 + math.min(0, p.ear_perk) * 0.5); D.scale(1, 1 + p.puff * 0.08); D.translate(20, 34)
    P.shape(UP, c.b, 7)
    if P.fine then
      D.shape(UP_IN, inner)
      for i = 0, 2 do D.line({-41 + i, -84 + i * 11, -49 + i, -84 + i * 11}, P.PAPER, 3.6) end
    end
    D.pop()
    D.push()
    D.translate(22, -34); D.rotate(p.ear_r - p.ear_perk * 0.1); D.translate(-22, 34)
    P.shape(BENT, c.b, 7)
    if P.fine then D.shape(BENT_IN, inner); D.line({17, -84, 35, -67}, P.INK, 4) end
    D.pop()
    if not c.hat then P.shape(HAIR, c.h) end
  end,
  face = function(D, c, p, P)
    D.blob({0, 10, 18, 8, 28, 22, 21, 38, 0, 43, -21, 38, -28, 22, -18, 8}, c.light, P.INK, 4)
    D.line({35, 14, 51, 7}, P.INK, 3); D.line({38, 6, 42, 16}, P.INK, 3); D.line({45, 3, 49, 13}, P.INK, 3)
  end,
  teeth = function(D, c, p, y, P)
    D.push(); D.translate(0, y); D.shape(TEETH, 0xFBF7ECFF, 0x15111CFF, 2.6); D.line({0, 4, 0, 13}, 0x15111CFF, 2.2); D.pop()
  end,
  over = function() end,
  outfit = function(D, c, p, P)
    if not P.fine then return end
    local K = P.INK   -- LOUD
    D.line({-26, -62, -26, -47, -17, -47}, K, 4)
    D.shape({-12, -62, -2, -61, -3, -47, -12, -48}, nil, K, 4)
    D.line({4, -62, 4, -48, 12, -47, 13, -62}, K, 4)
    D.shape({19, -62, 27, -58, 27, -51, 19, -47}, nil, K, 4)
    for i = 0, 8 do   -- chain with a padlock
      local a = math.pi * (0.06 + i / 8 * 0.88)
      D.ellipse(math.cos(a) * 20, -90 + math.sin(a) * 14, 2.6, 2.6, 0xE9EDF2FF, K, 1.2)
    end
    D.shape({-5.5, -79, 5.5, -79, 5.5, -68, -5.5, -68}, 0xE9EDF2FF, K, 2.6)
  end,
}
