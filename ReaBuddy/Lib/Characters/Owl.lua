-- @noindex
-- See RoundBody.lua for what goes where.

return {
  name = "Owl",
  skins = {   -- accent: beak and feet
    {id = "tawny", name = "Tawny", fur = 0xA9754AFF, light = 0xF8E6C8FF, line = 0x4A2E24FF, ears = 0x7C5033FF, accent = 0xF2AE48FF},
    {id = "snowy", name = "Snowy", fur = 0xF2F0EEFF, light = 0xFFFFFFFF, line = 0x5E5A66FF, ears = 0xC9C6CEFF, accent = 0x6C6874FF},
    {id = "dusk", name = "Dusk", fur = 0x7D8296FF, light = 0xE6E6EEFF, line = 0x353848FF, ears = 0x5A5E74FF, accent = 0xEFA75AFF},
    {id = "rainbow", name = "Rainbow", special = true, fur = 0xF0AA6CFF, light = 0xFFF4E4FF, line = 0x6A4660FF, inner = 0xFBDCD8FF, accent = 0xF2B25AFF,
      ears = 0xE8827FFF, head = 0xF0AA6CFF, arms = 0xF3D37AFF, body = 0x96CB90FF, feet = 0x7DB5DFFF, tail = 0xA691D6FF},
  },
  head = {0, -46, 34, -45, 56, -22, 61, 8, 45, 38, 0, 49, -45, 38, -61, 8, -56, -22, -34, -45},
  eyes = {23, -5}, muzzle = false, belly = {32, 34}, accent_feet = true, no_shine = true, dark_ears = true,
  ear = function(D, c, side)   -- a tuft of feathers
    D.blob({-side * 13, 10, -side * 6, -8, side * 2, -16, side * 8, -33, side * 13, -17, side * 17, -6, side * 14, 10}, c.ears, c.line, 2.6)
  end,
  ear_pos = {37, -38}, ear_angle = 0.34, ear_swing = 0.3, ear_hit = {46, -56, 18, 22},
  markings = function(D, c, p)
    D.translate(-p.face_x * 3, -p.face_y * 2)
    for q = -1, 1, 2 do
      D.push(); D.scale(q, 1)   -- mirrored, so it stays clockwise
      D.ellipse(24, -2, 26, 27, c.light)
      D.blob({0, -9, 9, -25, 30, -38, 47, -35, 37, -28, 18, -22}, c.ears)   -- brows
      D.pop()
    end
    D.translate(p.face_x * 3, p.face_y * 2)
    -- Yellow eyes, behind the pupils; the top goes down with the eyelids
    local open = p.eye_open * (1 - p.eye_happy)
    if open < 0.14 then return end
    local r = 14.5 * (1 + math.max(0, open - 1) * 0.5)
    for q = -1, 1, 2 do
      if open < 0.95 then D.ellipse_cut(q * 23, -5, r, r, -5 - 9 + 18 * (1 - open) * 0.92, 0xFFD25CFF)
      else D.ellipse(q * 23, -5, r, r, 0xFFD25CFF, c.line, 2) end
    end
  end,
  beak = function(D, c, open, smile)
    if open > 0.06 then
      D.blob({-6, 2, 6, 2, 5, 8 + open * 9, 0, 11 + open * 12, -5, 8 + open * 9}, 0x6B2A33FF, c.line, 2.2)
      D.ellipse(0, 7 + open * 8, 3.4, 3 * open, 0xF08A90FF)
    end
    D.blob({-7.5, -3, 0, -8, 7.5, -3, 5, 5, 0, 12, -5, 5}, c.accent, c.line, 2.2)
    D.ellipse(-2.2, -3, 1.8, 2.2, 0xFFFFFF80)
  end,
  chest = function(D, c)   -- feathers
    for row = 0, 2 do
      for i = 0, 2 - row % 2 do
        local x, y = (i - (2 - row % 2) / 2) * 17, -52 + row * 11
        D.curve(x - 5, y, x, y + 7, x + 5, y, D.alpha(c.ears, 0.75), 2.6)
      end
    end
  end,
  tail = function(D, c) D.blob({-6, -12, 14, -10, 32, -8, 30, 1, 34, 8, 14, 12, -6, 10}, c.ears, c.line, 2.6) end,
  tail_pos = {34, -15},
  foot = function(D, c, ry)   -- three toes
    D.blob({-19, 2, -15, -ry + 2, -8, -ry + 7, 0, -ry - 3, 8, -ry + 7, 15, -ry + 2, 19, 2, 12, 11, 0, 13, -12, 11}, c.feet, c.line, 2.6)
    for q = -1, 1, 2 do D.line({q * 5, 5, q * 7, -3}, D.alpha(c.line, 0.6), 2) end
  end,
  fit = {eyes = {23, 17}, head = {0, 2, 1}},
  height = 296, top = -196,
}
