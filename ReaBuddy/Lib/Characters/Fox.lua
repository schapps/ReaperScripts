-- @noindex
-- See RoundBody.lua for what goes where.

return {
  name = "Fox",
  skins = {
    {id = "red", name = "Red", fur = 0xE58445FF, light = 0xFFF4E6FF, sock = 0x6B4038FF, inner = 0xF2B9A6FF},
    {id = "arctic", name = "Arctic", fur = 0xDCE4ECFF, light = 0xFFFFFFFF, sock = 0xA9B7C6FF, line = 0x5E6B7EFF, inner = 0xF3C3C6FF},
    {id = "rainbow", name = "Rainbow", special = true, fur = 0xF0AA6CFF, light = 0xFFF4E4FF, line = 0x6A4660FF, inner = 0xFBDCD8FF,
      ears = 0xE8827FFF, head = 0xF0AA6CFF, arms = 0xF3D37AFF, body = 0x96CB90FF, feet = 0x7DB5DFFF, tail = 0xA691D6FF},
  },
  -- Wide cheeks that come to a soft point
  head = {0, -50, 36, -43, 55, -18, 68, 14, 46, 32, 22, 45, 0, 49, -22, 45, -46, 32, -68, 14, -55, -18, -36, -43},
  ear = function(D, c, side)
    D.blob({-21, 6, -13, -20, 0, -43, 13, -20, 21, 6, 0, 10}, c.ears, c.line, 2.6)
    D.blob({-6.5, -30, 0, -40, 6.5, -30, 0, -26}, c.sock or c.line)
    D.blob({-11, 2, -6, -14, 0, -24, 6, -14, 11, 2}, c.inner)
  end,
  ear_pos = {35, -36}, ear_angle = 0.34, ear_swing = 0.26, ear_hit = {44, -62, 22, 28},
  muzzle = {19, 14},
  markings = function(D, c, p)
    D.translate(-p.face_x * 5, -p.face_y * 3)   -- stays inside the outline
    D.blob({0, 10, 22, 11, 42, 12, 58, 14, 41, 28, 20, 40, 0, 44, -20, 40, -41, 28, -58, 14, -42, 12, -22, 11}, c.light)
  end,
  nose = function(D, c)
    D.blob({-7, -4, 0, -5.5, 7, -4, 5, 1, 0, 4.5, -5, 1}, 0x3A2620FF)
    D.ellipse(-2.2, -2.4, 2.2, 1.2, 0xFFFFFF90)
  end,
  tail = function(D, c)
    D.blob({0, 8, 4, -12, 22, -24, 32, -46, 46, -64, 62, -50, 64, -22, 50, 2, 26, 12}, c.tail, c.line, 2.6)
    D.blob({32, -45, 46, -62.5, 60.5, -49, 62, -32, 54, -38, 48, -32, 41, -40}, c.light)
  end,
  tail_pos = {28, -16},
  width = 264, height = 302, top = -202,
}
