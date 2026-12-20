-- @noindex
-- See Polygon.lua for what goes where.

return {
  name = "Polygon frog",
  skins = {
    {id = "green", name = "Green", fur = 0x86BF63FF, light = 0xEFF5CDFF, inner = 0xC9E3A0FF},
    {id = "toad", name = "Toad", fur = 0xA98E5FFF, light = 0xF0E4C4FF, inner = 0xD6C193FF},
  },
  head = {34, -36, 57, -14, 66, 14, 44, 41}, top = -38, bottom = 49,
  eyes = {33, -37, 30}, smile = {14, 20}, no_brows = true,
  extra = function(m, c, uv)
    for q = -1, 1, 2 do m:ball(q * 33, 37, 8, 20, 20, 22, nil, uv, 8, 5) end
  end,
  markings = function(t, c)
    local dark = {c.head[1] * 0.8, c.head[2] * 0.8, c.head[3] * 0.8}
    for _, s in ipairs({{-9, -22, 5}, {4, -27, 4}, {10, -17, 4}}) do t:ellipse(s[1], s[2], s[3], s[3] * 0.8, dark) end
    for q = -1, 1, 2 do t:ellipse(q * 5, 4, 2.3, 2, c.line) end
  end,
  ear_hit = {33, -40, 21, 21},
  fit = {cap = {-4, -1, 0.5}, head = {0, 5, 0.6}, behind = {0, -2, 0.9}, hats = {red_braids = {0, -4, 1.75, behind = true}, spiky_hair = {0, -21, 1.5, behind = true}, beanie = {0, 5}, party = {0, 6}, windscreen = {0, 4}, crown = {0, 6}, gold_crown = {0, 6}, beret = {0, 10}, chef = {0, 8}, frog_hat = {0, 9}, side_cap = {0, 10, 1.25}, pirate = {0, 5, 1.25}, pumpkin = {0, 6}, santa = {0, 5, 1.25}, race_helmet = {0, 8}, boppers = {0, 4}, antlers = {0, 3}, bunny_ears = {0, 3}, tricorne = {0, -12}}, cans = 66, cans_arch = 62, halo = 20, mask = 30},
  hands = {peer = {-33, -33, 46, -126}},
  top_y = -182,
}
