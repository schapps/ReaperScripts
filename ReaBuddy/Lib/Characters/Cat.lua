-- @noindex
-- See RoundBody.lua for what goes where.

return {
  name = "Cat",
  skins = {
    {id = "white", name = "White", fur = 0xF8F5F0FF, light = 0xFFFFFFFF, line = 0x5A4C50FF, inner = 0xF6C3C0FF, accent = 0xFBDF95FF},
    {id = "grey", name = "Grey", fur = 0xB3B6C2FF, light = 0xF1F1F4FF, accent = 0xF2D9A6FF},
    {id = "ginger", name = "Ginger", fur = 0xEDB277FF, light = 0xFFF3E2FF, accent = 0xFFF0D2FF},
    {id = "rainbow", name = "Rainbow", special = true, fur = 0xF0AA6CFF, light = 0xFFF4E4FF, line = 0x6A4660FF, inner = 0xFBDCD8FF, accent = 0xF3D37AFF,
      ears = 0xE8827FFF, head = 0xF0AA6CFF, arms = 0xF3D37AFF, body = 0x96CB90FF, feet = 0x7DB5DFFF, tail = 0xA691D6FF},
  },
  -- Wide and flat on top, with an ear on each corner
  head = {0, -44, 36, -45, 58, -32, 63, 0, 54, 30, 30, 45, 0, 48, -30, 45, -54, 30, -63, 0, -58, -32, -36, -45},
  ear = function(D, c, side)   -- one solid color
    D.blob({-16, 12, -9, -12, side * 3, -36, 11, -12, 18, 12, 0, 16}, c.ears, c.line, 2.6)
  end,
  ear_pos = {41, -40}, ear_angle = 0.2, ear_swing = 0.22, ear_hit = {46, -58, 18, 24}, accent_ears = true,
  muzzle = false, cat_mouth = 12, mouth = -3, brows = true, cheeks = 0.3,
  eyes = {26, -6},
  foot = function(D, c, ry)
    D.ellipse(0, 0, 18, ry, c.feet, c.line, 2.6)
    for q = -1, 1, 2 do D.line({q * 5, -ry + 2, q * 4.5, -ry + 7}, c.line, 2.2) end
  end,
  tail = function(D, c, p)   -- curls up at the end
    local sway = p.ear_perk * 4
    D.limb(0, 0, 44, 12, 42, -34 - sway, 7.5, c.tail, c.line, 2.6)
    D.limb(43.4, -20 - sway * 0.6, 43.6, -28 - sway, 42, -36 - sway, 6.3, c.accent, c.accent, 0.1)
  end,
  tail_pos = {32, -12},
  width = 260, height = 296, top = -200,
}
