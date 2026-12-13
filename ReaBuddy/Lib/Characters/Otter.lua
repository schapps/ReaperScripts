-- @noindex
-- A sea otter, with its paws together on its chest. See RoundBody.lua for what goes where.

return {
  name = "Sea otter",
  skins = {
    {id = "brown", name = "Brown", fur = 0x84604DFF, light = 0xFFF6E8FF, head = 0xDDC3A2FF, inner = 0xD9A898FF, belly = 0xB08E74FF},
    {id = "silver", name = "Silver", fur = 0x7D7F8BFF, light = 0xFBFAF7FF, head = 0xD5D4D6FF, inner = 0xC9B3B8FF, belly = 0xA9AAB4FF},
    {id = "rainbow", name = "Rainbow", special = true, fur = 0xF0AA6CFF, light = 0xFFF4E4FF, line = 0x6A4660FF, inner = 0xFBDCD8FF,
      ears = 0xE8827FFF, head = 0xF0AA6CFF, arms = 0xF3D37AFF, body = 0x96CB90FF, feet = 0x7DB5DFFF, tail = 0xA691D6FF},
  },
  -- Wide and low, with puffy cheeks
  head = {0, -46, 34, -43, 56, -22, 65, 10, 50, 37, 0, 48, -50, 37, -65, 10, -56, -22, -34, -43},
  light_head = true,
  ear = function(D, c, side)
    D.ellipse(0, -2, 11, 10, c.ears, c.line, 2.6)
    D.ellipse(-side, -1, 5.5, 5, c.inner)
  end,
  ear_pos = {51, -28}, ear_angle = 1, ear_hit = {56, -32, 14, 14},
  eyes = {29, -6}, muzzle = false, mouth = 5, cat_mouth = 10,
  markings = function(D, c, p)
    D.translate(p.face_x * 2, p.mouth_open * 3)
    for q = -1, 1, 2 do D.ellipse(q * 13, 19, 18, 14 + p.mouth_open * 4, c.light) end
    local ink = D.alpha(c.line, 0.75)
    for q = -1, 1, 2 do   -- whiskers
      for i = -1, 1 do D.curve(q * 25, 19 + i * 5, q * 38, 17 + i * 7, q * 50, 20 + i * 9, ink, 1.8) end
    end
  end,
  nose = function(D, c)
    D.blob({-11.5, -5, 0, -8, 11.5, -5, 10, 2, 0, 8, -10, 2}, 0x33232AFF)
    D.ellipse(-3.4, -3.6, 3.4, 1.5, 0xFFFFFF90)
  end,
  tail = function(D, c)   -- thick and tapered
    D.blob({-6, -10, 18, -10, 40, -20, 58, -42, 68, -44, 68, -26, 54, 2, 28, 13, -4, 12}, c.tail, c.line, 2.6)
  end,
  tail_pos = {30, -16},
  hands = {rest = {-15, -47, 15, -47}},
  ground = 25, width = 264, top = -180,
}
