-- @noindex
-- See RoundBody.lua for what goes where.

return {
  name = "Penguin",
  skins = {   -- accent: beak and feet
    {id = "classic", name = "Classic", fur = 0x4B566BFF, light = 0xFFFFFFFF, line = 0x252B3AFF, inner = 0xFFCF8AFF, accent = 0xF7A140FF},
    {id = "blue", name = "Blue", fur = 0x5F93C6FF, light = 0xF8FCFFFF, line = 0x2C4566FF, inner = 0xF9CFC0FF, accent = 0xF09A86FF},
    {id = "chick", name = "Chick", fur = 0xB3B9C4FF, light = 0xFFFFFFFF, line = 0x565B6AFF, inner = 0x9299A8FF, accent = 0x6F7686FF},
    {id = "rainbow", name = "Rainbow", special = true, fur = 0xF0AA6CFF, light = 0xFFF4E4FF, line = 0x6A4660FF, inner = 0xFBDCD8FF, accent = 0xF2B25AFF,
      ears = 0xE8827FFF, head = 0xF0AA6CFF, arms = 0xF3D37AFF, body = 0x96CB90FF, feet = 0x7DB5DFFF, tail = 0xA691D6FF},
  },
  head = {0, -51, 35, -44, 55, -16, 58, 14, 40, 41, 0, 49, -40, 41, -58, 14, -55, -16, -35, -44},
  eyes = {25, -5}, muzzle = false, belly = {34, 36}, accent_feet = true,
  behind = function(D, c, p)   -- a tuft, flattened by hats
    if c.hat then return end
    D.push()
    D.translate(-p.face_x * 4, -46)
    D.rotate((p.ear_l + p.ear_r) * 0.4)
    D.scale(1, 1 + p.ear_perk * 0.25)
    D.blob({-9, 5, -13, -9, -5, -7, 1, -19, 5, -8, 14, -11, 9, 5}, c.head, c.line, 2.6)
    D.pop()
  end,
  markings = function(D, c, p)
    D.translate(-p.face_x * 4, -p.face_y * 3)   -- stays inside the outline
    D.blob({0, -13, 12, -26, 32, -27, 47, -9, 48, 14, 34, 35, 0, 43, -34, 35, -48, 14, -47, -9, -32, -27, -12, -26}, c.light)
  end,
  beak = function(D, c, open, smile)
    if open > 0.06 then
      D.blob({-9, 2, 9, 2, 6, 7 + open * 11, 0, 10 + open * 13, -6, 7 + open * 11}, 0x6B2A33FF, c.line, 2.2)
      D.ellipse(0, 6 + open * 9, 4.6, 3.6 * open, 0xF08A90FF)
    end
    D.blob({-14, 1, -7, -6, 0, -8, 7, -6, 14, 1, 6, 6, 0, 8.5, -6, 6}, c.accent, c.line, 2.2)
    if open <= 0.06 then D.curve(-11, 1 - smile, 0, 4 + smile * 2, 11, 1 - smile, c.line, 1.8) end
    D.ellipse(-3.4, -4, 2.8, 1.3, 0xFFFFFF80)
  end,
  tail = function(D, c)
    D.blob({-4, -12, 14, -8, 30, -10, 24, 4, 8, 11, -6, 10}, c.tail, c.line, 2.6)
  end,
  tail_pos = {36, -14},
  foot = function(D, c, ry)   -- webbed
    D.blob({-19, -7, -9, -ry + 6, 0, -ry - 1, 9, -ry + 6, 19, -7, 14, 8, 0, 13, -14, 8}, c.feet, c.line, 2.6)
    for q = -1, 1, 2 do D.line({q * 5, 6, q * 8, -4}, D.alpha(c.line, 0.6), 2) end
  end,
  ear_hit = {0, -56, 14, 16},
  top = -188,
}
