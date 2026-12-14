-- @noindex
-- See Polygon.lua for what goes where.

return {
  name = "Polygon cat",
  skins = {
    {id = "white", name = "White", fur = 0xF8F5F0FF, light = 0xFFFFFFFF, line = 0x5A4C50FF, inner = 0xF6C3C0FF, accent = 0xFBDF95FF},
    {id = "grey", name = "Grey", fur = 0xB3B6C2FF, light = 0xF1F1F4FF, accent = 0xF2D9A6FF},
    {id = "ginger", name = "Ginger", fur = 0xEDB277FF, light = 0xFFF3E2FF, accent = 0xFFF0D2FF},
  },
  -- Wide and flat on top, with an ear on each corner
  head = {36, -44, 58, -32, 63, 0, 54, 30, 30, 45}, top = -45, bottom = 48,
  eyes = {26, -6}, smile = {14, 11, cat = true}, brows = true, accent_ears = true,
  extra = function(m, _, _, depth) m:ball(0, -6, depth(-6), 5.5, 4, 5, {0.91, 0.55, 0.56}, nil, 5, 3) end,
  ear = function(m, c, q) m:slab({-18, -10, -11, 14, q * 3, 40, 12, 14, 19, -10}, 0, 8, c.ears) end,
  ear_pos = {41, -38}, ear_angle = 0.2, ear_swing = 0.22, ear_hit = {46, -58, 18, 24},
  sole = function(t, c)
    for q = -1, 1, 2 do t:line({q * 5.5, -12, q * 5, -4}, 2.6, c.line) end
  end,
  tail = function(c)   -- curls up at the end
    return {{14, 12, -28, 8, c.tail}, {42, 10, -42, 8, c.tail}, {58, 24, -46, 8, c.tail}, {58, 46, -46, 8, c.tail}, {54, 62, -46, 8, c.accent}, {55, 70, -46, 5, c.accent}}
  end,
  height = 306, top_y = -200,
}
