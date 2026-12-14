-- @noindex
-- See RoundBody.lua for what goes where.

return {
  name = "Koala",
  skins = {
    {id = "grey", name = "Grey", fur = 0xA7AEBDFF, light = 0xF4F3F2FF, line = 0x4A4C5CFF, inner = 0xF3D9DAFF},
    {id = "brown", name = "Brown", fur = 0xAE9484FF, light = 0xF8EEE2FF, line = 0x54403AFF, inner = 0xF2D2C4FF},
    {id = "rainbow", name = "Rainbow", special = true, fur = 0xF0AA6CFF, light = 0xFFF4E4FF, line = 0x6A4660FF, inner = 0xFBDCD8FF, accent = 0xF3D37AFF,
      ears = 0xE8827FFF, head = 0xF0AA6CFF, arms = 0xF3D37AFF, body = 0x96CB90FF, feet = 0x7DB5DFFF, tail = 0xA691D6FF},
  },
  head = {0, -47, 36, -42, 57, -14, 59, 14, 42, 40, 0, 49, -42, 40, -59, 14, -57, -14, -36, -42},
  ear = function(D, c, side)   -- big, with white fluff
    D.push(); D.scale(side, 1)   -- mirrored, so it stays clockwise
    D.blob({-20, 14, -25, -4, -19, -20, -10, -23, -2, -31, 8, -26, 20, -25, 24, -14, 31, -6, 26, 5, 27, 15, 16, 19, 8, 26, -4, 21}, c.ears, c.line, 2.6)
    D.blob({-12, 9, -15, -4, -9, -15, 3, -18, 8, -10, 17, -10, 13, -2, 19, 6, 9, 7, 5, 16, -3, 11}, c.light)
    D.ellipse(-4, -1, 8, 10, c.inner)
    D.pop()
  end,
  ear_pos = {57, -27}, ear_angle = 0.1, ear_swing = 0.22, ear_hit = {64, -30, 29, 29},
  eyes = {28, -5}, muzzle = {21, 14}, mouth = 8,
  nose = function(D, c)
    D.blob({-8, -15, 0, -18, 8, -15, 11.5, -2, 8, 7, 0, 9.5, -8, 7, -11.5, -2}, 0x3B3440FF)
    D.ellipse(-3.4, -9.5, 3, 4.4, 0xFFFFFF70)
  end,
  fit = {cans = 64},
  width = 280, top = -186,
}
