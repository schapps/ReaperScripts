-- @noindex
-- See Polygon.lua for what goes where.

return {
  name = "Polygon raccoon",
  skins = {
    {id = "grey", name = "Grey", fur = 0xA19FA8FF, light = 0xFAF8F4FF, line = 0x3C3843FF, mask = 0x57515EFF, sock = 0x57515EFF, inner = 0xC9B4B8FF},
    {id = "brown", name = "Brown", fur = 0xB0937AFF, light = 0xFCF4E8FF, line = 0x45332EFF, mask = 0x644A40FF, sock = 0x644A40FF, inner = 0xD9B8A4FF},
  },
  head = {36, -43, 57, -20, 68, 11, 48, 37}, top = -47, bottom = 49,
  eyes = {26, -3}, muzzle = {22, 15, 26}, nose = {7.5, 5}, masked = true,
  markings = function(t, c)
    t:poly({-6, -60, 6, -60, 7, -24, 4, -4, -4, -4, -7, -24}, c.mask, 0.04)
    t:pair({9, -10, 14, -25, 32, -31, 50, -24, 66, -4, 46, -8, 28, -12}, c.light, 0.04)   -- brows
    t:pair({42, 14, 72, 8, 56, 32, 32, 42, 22, 36, 30, 22}, c.light, 0.04)   -- cheeks
    t:pair({6, 1, 12, -14, 27, -20, 43, -16, 60, 2, 72, 12, 44, 19, 26, 15, 12, 14}, c.mask, 0.04)
  end,
  ear = function(m, c)   -- dark, with a pale rim
    m:slab({-18, -10, -17, 14, -8, 29, 8, 29, 17, 14, 18, -10}, 0, 8, c.light, c.mask)
  end,
  ear_pos = {43, -36}, ear_angle = 0.5, ear_swing = 0.28, ear_hit = {52, -52, 22, 22},
  tail = function(c)   -- thick and ringed
    local f, r = c.tail, c.mask
    return {{16, 14, -28, 12, f}, {38, 12, -42, 17, f}, {50, 15, -46, 18, f}, {62, 24, -48, 19, r}, {68, 37, -48, 19, f}, {70, 50, -48, 19, r}, {68, 63, -48, 18, f}, {64, 75, -48, 15, r}, {59, 86, -48, 7, r}}
  end,
  width = 286, height = 305, top_y = -190,
}
