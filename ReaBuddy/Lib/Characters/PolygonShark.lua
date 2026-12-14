-- @noindex
-- See Polygon.lua for what goes where.

return {
  name = "Polygon shark",
  skins = {
    {id = "blue", name = "Blue", fur = 0x6FA3CCFF, light = 0xF7FAF8FF, inner = 0xA9CBE3FF},
    {id = "grey", name = "Grey", fur = 0x929DA9FF, light = 0xF6F6F3FF, inner = 0xBDC5CDFF},
  },
  head = {30, -46, 53, -20, 61, 12, 42, 41}, top = -54, bottom = 49,
  eyes = {27, -6}, smile = {17, 27}, no_brows = true,
  markings = function(t, c)
    t:poly({0, 11, 24, 9, 52, 8, 72, 4, 72, 60, -72, 60, -72, 4, -52, 8, -24, 9}, c.light, 0.04)
    for q = -1, 1, 2 do
      t:ellipse(q * 5, 4, 2.2, 1.8, c.line)
      for i = 0, 1 do t:line({q * (46 + i * 6), -13 + i * 2, q * (43 + i * 6), -7, q * (46 + i * 6), -1 - i * 2}, 2.4, c.line) end   -- gills
    end
  end,
  teeth = function(t, c, open)
    for i = -1, 1 do
      local y = open > 0 and 16 or 20.5 - math.abs(i) * 1.5
      t:poly({i * 9 - 4, y, i * 9 + 4, y, i * 9, y + 7.5}, {1, 1, 1})
    end
  end,
  tuft = function(m, c)   -- the fin, half turned so it can be seen from the front
    m:slab({-20, 40, -13, 60, 2, 80, 20, 88, 16, 72, 19, 56, 25, 38}, 0, 8, c.ears, nil, 0.6)
  end,
  sole = function(t, c) t:ellipse(0, 1, 11, 8, c.inner) end,
  tail = function(c) return {{12, 14, -26, 14, c.tail}, {34, 20, -40, 11, c.tail}, {52, 30, -46, 8, c.tail}} end,
  tail_end = function(m, c)
    m:slab({44, 34, 54, 54, 70, 76, 88, 88, 86, 66, 76, 44, 62, 26}, -46, 5, c.tail)
    m:slab({46, 26, 58, 40, 76, 38, 98, 24, 84, 18, 64, 16}, -46, 5, c.tail)
  end,
  fit = {head = {0, 2, 0.95}},
  ear_hit = {0, -66, 26, 28},
  width = 296, height = 312, top_y = -210,
}
