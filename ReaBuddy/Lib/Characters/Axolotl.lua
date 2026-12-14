-- @noindex
-- See RoundBody.lua for what goes where.

-- One gill, pointing up from its base
local FROND = {-5, 6, -11, -5, -8, -10, -12, -17, -8, -22, -5, -30, 0, -38, 5, -30, 8, -22, 12, -17, 8, -10, 11, -5, 5, 6}
local GILLS = {{61, 12, 1.7, 1.02}, {57, -13, 1.12, 1.2}, {41, -34, 0.55, 1.18}}   -- x, y, lean, size

return {
  name = "Axolotl",
  skins = {   -- accent: gills and fin
    {id = "pink", name = "Pink", fur = 0xF9C3D2FF, light = 0xFFEFF2FF, line = 0x8A4A66FF, inner = 0xFFE3EAFF, accent = 0xE8678FFF},
    {id = "golden", name = "Golden", fur = 0xF6D98AFF, light = 0xFFF8E0FF, line = 0x86602EFF, inner = 0xFFF0C4FF, accent = 0xF0955AFF},
    {id = "wild", name = "Wild", fur = 0x7F8A6AFF, light = 0xD8DCBCFF, line = 0x3A4232FF, inner = 0xB4BC98FF, accent = 0xA65F7AFF},
    {id = "rainbow", name = "Rainbow", special = true, fur = 0xF0AA6CFF, light = 0xFFF4E4FF, line = 0x6A4660FF, inner = 0xFBDCD8FF, accent = 0xE8827FFF,
      ears = 0xE8827FFF, head = 0xF0AA6CFF, arms = 0xF3D37AFF, body = 0x96CB90FF, feet = 0x7DB5DFFF, tail = 0xA691D6FF},
  },
  -- Wide and flat, with the eyes far apart
  head = {0, -43, 36, -40, 59, -18, 66, 10, 46, 37, 0, 46, -46, 37, -66, 10, -59, -18, -36, -40},
  eyes = {34, -1}, muzzle = false, mouth = -8, mouth_width = 1.9, no_brows = true,
  behind = function(D, c, p)
    for side = -1, 1, 2 do
      local twitch = side < 0 and p.ear_l or p.ear_r
      for i, g in ipairs(GILLS) do
        D.push()
        D.translate(side * g[1] - p.face_x * 4, g[2] - p.face_y * 3)
        D.rotate(side * (g[3] - p.ear_perk * 0.24) + twitch * (0.5 + i * 0.25))
        D.scale(g[4], g[4] * (1 + p.ear_perk * 0.12))
        D.blob(FROND, c.accent, c.line, 2.6)
        D.curve(0, 0, 0, -14, 0, -27, c.head, 4)
        D.pop()
      end
    end
  end,
  markings = function(D, c, p)
    for q = -1, 1, 2 do
      D.ellipse(q * 3.6, 1, 1.6, 1.3, c.line)
      for _, s in ipairs({{44, -18, 2.4}, {51, -10, 1.8}, {38, -24, 1.7}}) do D.ellipse(q * s[1], s[2], s[3], s[3], D.alpha(c.accent, 0.6)) end
    end
  end,
  tail = function(D, c)   -- a fin around a thick tail
    D.blob({-8, -10, 14, -20, 34, -42, 52, -70, 64, -50, 60, -16, 38, 8, 12, 14, -8, 12}, c.accent, c.line, 2.6)
    D.limb(0, 2, 36, 2, 50, -42, 8, c.tail, c.tail, 0.1)
  end,
  tail_pos = {32, -16},
  foot = function(D, c, ry)   -- stubby toes
    D.blob({-19, 0, -16, -ry + 1, -8, -ry + 5, 0, -ry - 3, 8, -ry + 5, 16, -ry + 1, 19, 0, 13, 11, 0, 14, -13, 11}, c.feet, c.line, 2.6)
    D.ellipse(0, 3, 8.5, 5.5, c.inner)
  end,
  fit = {cans = 66},
  ear_hit = {68, -24, 34, 38},
  width = 294, top = -192,
}
