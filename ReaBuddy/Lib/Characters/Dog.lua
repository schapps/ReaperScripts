-- @noindex
-- A beagle. See RoundBody.lua for what goes where.

return {
  name = "Beagle",
  fit = {ear_cans = false},   -- headphones over the floppy ears
  skins = {
    {id = "tricolor", name = "Tricolor", fur = 0xC98848FF, light = 0xFFF8EEFF, line = 0x4E3029FF, inner = 0xE9A9A0FF,
      ears = 0x8F5530FF, body = 0x6B534AFF, sock = 0xFFF8EEFF},
    {id = "lemon", name = "Lemon", fur = 0xEBC587FF, light = 0xFFFDF6FF, line = 0x7A5A3CFF, inner = 0xF2B9AEFF,
      ears = 0xDDA75EFF, sock = 0xFFFDF6FF, body = 0xF3DDB4FF},
    {id = "rainbow", name = "Rainbow", special = true, fur = 0xF0AA6CFF, light = 0xFFF4E4FF, line = 0x6A4660FF, inner = 0xFBDCD8FF,
      ears = 0xE8827FFF, head = 0xF0AA6CFF, arms = 0xF3D37AFF, body = 0x96CB90FF, feet = 0x7DB5DFFF, tail = 0xA691D6FF},
  },
  head = {0, -51, 32, -45, 50, -18, 52, 14, 38, 41, 0, 50, -38, 41, -52, 14, -50, -18, -32, -45},
  -- Long ears, hanging down beside the face. They lift when something gets its attention
  ear = function(D, c, side)
    D.blob({-side * 12, -4, side * 5, -9, side * 18, 6, side * 25, 34, side * 18, 58, side * 3, 62, -side * 7, 44, -side * 7, 20}, c.ears, c.line, 2.6)
  end,
  ear_pos = {42, -32}, ear_angle = 0, ear_swing = 0.75, ear_hit = {54, 0, 18, 40}, ears_front = true, dark_ears = true,
  blaze = function(D, c)
    D.blob({-5, -46, 5, -46, 7, -24, 8, -6, 20, 8, -20, 8, -8, -6, -7, -24}, c.light)
  end,
  eyes = {23, -4}, muzzle = {25, 18}, mouth = 6, mouth_width = 1.15,
  nose = function(D, c)
    D.blob({-9.5, -5, 0, -7.5, 9.5, -5, 9.5, 0.5, 3.5, 5.5, -3.5, 5.5, -9.5, 0.5}, 0x2B1F1FFF)
    D.ellipse(-3, -3.4, 3, 1.5, 0xFFFFFF90)
  end,
  tail = function(D, c, p)   -- held up, with a white tip
    D.rotate((p.smile - 0.5) * 0.3)
    D.limb(0, 0, 40, -2, 38, -46, 8, c.tail, c.line, 2.6)
    D.limb(38.8, -30, 39, -38, 38, -47, 6.8, c.light, c.light, 0.1)
  end,
  tail_pos = {32, -14},
  width = 264, height = 292, top = -184,
}
