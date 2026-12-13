-- @noindex
-- See RoundBody.lua for what goes where.

return {
  name = "Shark",
  skins = {
    {id = "blue", name = "Blue", fur = 0x6FA3CCFF, light = 0xF7FAF8FF, inner = 0xA9CBE3FF},
    {id = "grey", name = "Grey", fur = 0x929DA9FF, light = 0xF6F6F3FF, inner = 0xBDC5CDFF},
    {id = "rainbow", name = "Rainbow", special = true, fur = 0xF0AA6CFF, light = 0xFFF4E4FF, line = 0x6A4660FF, inner = 0xFBDCD8FF,
      ears = 0xE8827FFF, head = 0xF0AA6CFF, arms = 0xF3D37AFF, body = 0x96CB90FF, feet = 0x7DB5DFFF, tail = 0xA691D6FF},
  },
  head = {0, -54, 30, -46, 53, -20, 61, 12, 42, 41, 0, 49, -42, 41, -61, 12, -53, -20, -30, -46},
  eyes = {27, -6}, muzzle = false, mouth = 0, mouth_width = 1.9,
  behind = function(D, c, p)   -- fin, folded down under a hat
    if c.hat then return end
    D.push()
    D.translate(-p.face_x * 4, -44)
    D.rotate((p.ear_l + p.ear_r) * 0.3 - math.min(0, p.ear_perk) * 0.3)
    D.scale(1, 1 + p.ear_perk * 0.12)
    D.blob({-22, 6, -13, -20, 2, -38, 21, -46, 17, -30, 20, -12, 25, 6}, c.ears, c.line, 2.6)
    D.pop()
  end,
  markings = function(D, c, p)
    D.translate(-p.face_x * 5, -p.face_y * 3)   -- stays inside the outline
    D.blob({0, 11, 24, 10, 52, 12, 49, 22, 36, 37, 0, 44, -36, 37, -49, 22, -52, 12, -24, 10}, c.light)
    for q = -1, 1, 2 do
      D.ellipse(q * 4.5, 4, 1.8, 1.4, c.line)
      for i = 0, 1 do D.curve(q * (45 + i * 5), -14 + i * 2, q * (42 + i * 5), -8, q * (45 + i * 5), -2 - i * 2, c.line, 2) end   -- gills
    end
  end,
  teeth = function(D, c, open)
    for i = -1, 1 do
      local y = open > 0 and 0 or 4.5 - math.abs(i) * 1.6
      D.shape({i * 8 - 3.6, y - 1, i * 8 + 3.6, y - 1, i * 8, y + 6}, 0xFFFFFFFF, c.line, 1.4)
    end
  end,
  tail = function(D, c)
    D.blob({-4, 2, 14, -8, 30, -22, 38, -44, 54, -62, 55, -38, 50, -22, 62, -14, 70, 0, 52, -2, 34, 0, 14, 12}, c.tail, c.line, 2.6)
  end,
  tail_pos = {32, -24},
  foot = function(D, c, ry)
    D.ellipse(0, 0, 18, ry, c.feet, c.line, 2.6)
    D.ellipse(0, 2, 10, 7, c.inner)
  end,
  fit = {head = {0, 2, 0.95}},
  ear_hit = {0, -66, 26, 28},
  width = 264, height = 302, ground = 26, top = -210,
}
