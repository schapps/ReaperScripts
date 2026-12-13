-- @noindex
-- c = colors derived from the fur: fur, dark, light, line, inner.

return {
  name = "Bear",
  skins = {
    {id = "brown", name = "Brown", fur = 0xB97F52FF},
    {id = "grey", name = "Grey", fur = 0x9A9CA8FF},
    {id = "rainbow", name = "Rainbow", special = true, fur = 0xF0AA6CFF, light = 0xFFF4E4FF, line = 0x6A4660FF, inner = 0xFBDCD8FF,
      ears = 0xE8827FFF, head = 0xF0AA6CFF, arms = 0xF3D37AFF, body = 0x96CB90FF, feet = 0x7DB5DFFF, tail = 0xA691D6FF},
  },
  -- side: -1 left, 1 right. Drawn around the ear's base, pointing up.
  ear = function(D, c, side)
    D.ellipse(0, -9, 20, 19, c.ears, c.line, 2.6)
    D.ellipse(-side * 1.5, -7, 11.5, 11, c.inner)
  end,
  ear_pos = {44, -42},   -- from the head's center
  ear_angle = 0.62,      -- how far the ears lean outward
  nose = function(D, c)
    D.blob({-8, -4, 0, -5.5, 8, -4, 8.2, 0, 3, 5, -3, 5, -8.2, 0}, 0x3A2620FF)
    D.ellipse(-2.6, -2.4, 2.6, 1.3, 0xFFFFFF90)
  end,
}
