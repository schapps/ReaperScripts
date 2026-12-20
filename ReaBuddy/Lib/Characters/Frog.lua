-- @noindex
-- See RoundBody.lua for what goes where.

return {
  name = "Frog",
  skins = {
    {id = "green", name = "Green", fur = 0x86BF63FF, light = 0xEFF5CDFF, inner = 0xC9E3A0FF},
    {id = "toad", name = "Toad", fur = 0xA98E5FFF, light = 0xF0E4C4FF, inner = 0xD6C193FF},
    {id = "rainbow", name = "Rainbow", special = true, fur = 0xF0AA6CFF, light = 0xFFF4E4FF, line = 0x6A4660FF, inner = 0xFBDCD8FF,
      ears = 0xE8827FFF, head = 0xF0AA6CFF, arms = 0xF3D37AFF, body = 0x96CB90FF, feet = 0x7DB5DFFF, tail = 0xA691D6FF},
  },
  head = {0, -38, 34, -36, 57, -14, 66, 14, 44, 41, 0, 49, -44, 41, -66, 14, -57, -14, -34, -36},
  no_brows = true, no_shine = true,
  eyes = {33, -37}, muzzle = false, mouth = -3, mouth_width = 2.3,
  behind = function(D, c, p)
    for q = -1, 1, 2 do D.ellipse(q * 33, -37 - p.ear_perk * 2, 20, 20, c.head, c.line, 2.6) end
  end,
  markings = function(D, c, p)
    -- Fill in where the eye bumps meet the head
    for q = -1, 1, 2 do D.ellipse(q * 33 - p.face_x * 9, -35 - p.face_y * 6 - p.ear_perk * 2, 18.6, 18.6, c.head) end
    for _, s in ipairs({{-9, -27, 4.2}, {3, -31, 2.8}, {8, -23, 3.2}}) do D.ellipse(s[1], s[2], s[3], s[3] * 0.8, c.dark) end
    for q = -1, 1, 2 do D.ellipse(q * 5, 3, 1.9, 1.6, c.line) end
  end,
  foot = function(D, c, ry)   -- round toes
    for i = -1, 1 do D.ellipse(i * 12, -ry + 3 + math.abs(i) * 4, 7.5, 7.5, c.feet, c.line, 2.6) end
    D.ellipse(0, 1, 18, ry - 1, c.feet, c.line, 2.6)
    for i = -1, 1 do D.ellipse(i * 11, -ry + 6 + math.abs(i) * 4, 6, 6, c.feet) end
    D.ellipse(0, 3, 9, 6, c.inner)
  end,
  fit = {cap = {-4, -1, 0.5}, head = {0, 5, 0.6}, behind = {0, -2, 0.9}, hats = {red_braids = {0, -4, 1.75, behind = true}, spiky_hair = {0, -39, 1.5, behind = true}, beanie = {0, 5}, party = {0, 6}, windscreen = {0, 4}, crown = {0, 6}, gold_crown = {0, 6}, beret = {0, 10}, chef = {0, 8}, frog_hat = {0, 9}, side_cap = {0, 10, 1.25}, pirate = {0, 5, 1.25}, pumpkin = {0, 6}, santa = {0, 5, 1.25}, race_helmet = {0, 8}, boppers = {0, 4}, antlers = {0, 3}, bunny_ears = {0, 3}, tricorne = {0, -12}}, cans = 66, cans_arch = 62, halo = 20, mask = 30},
  hands = {peer = {-33, -33, 49, -126}},
  ear_hit = {33, -40, 21, 21},
  top = -182,
}
