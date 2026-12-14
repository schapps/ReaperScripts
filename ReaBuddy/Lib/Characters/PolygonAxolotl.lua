-- @noindex
-- See Polygon.lua for what goes where.

local GILLS = {{4, 25, 1.7, 1.02}, {0, 0, 1.12, 1.2}, {-16, -21, 0.55, 1.18}}   -- x and y from the middle one, lean, size

return {
  name = "Polygon axolotl",
  skins = {   -- accent: gills and fin
    {id = "pink", name = "Pink", fur = 0xF9C3D2FF, light = 0xFFEFF2FF, line = 0x8A4A66FF, inner = 0xFFE3EAFF, accent = 0xE8678FFF},
    {id = "golden", name = "Golden", fur = 0xF6D98AFF, light = 0xFFF8E0FF, line = 0x86602EFF, inner = 0xFFF0C4FF, accent = 0xF0955AFF},
    {id = "wild", name = "Wild", fur = 0x7F8A6AFF, light = 0xD8DCBCFF, line = 0x3A4232FF, inner = 0xB4BC98FF, accent = 0xA65F7AFF},
  },
  head = {36, -40, 59, -18, 66, 10, 46, 37}, top = -43, bottom = 46,
  eyes = {34, -1, 44}, smile = {9, 17}, no_brows = true,
  markings = function(t, c)
    local spot = {}
    for i = 1, 3 do spot[i] = c.head[i] * 0.4 + c.accent[i] * 0.6 end
    for q = -1, 1, 2 do
      t:ellipse(q * 3.8, 1, 2, 1.8, c.line)
      for _, s in ipairs({{44, -20, 3}, {52, -11, 2.4}, {36, -26, 2.4}}) do t:ellipse(q * s[1], s[2], s[3], s[3], spot) end
    end
  end,
  ear = function(m, c, q)   -- gills
    for _, g in ipairs(GILLS) do
      local x, y, dx, dy = q * (g[1] - 7), -g[2], q * math.sin(g[3]) * g[4], math.cos(g[3]) * g[4]
      m:tube({{x, y, -4, 5, c.accent}, {x + dx * 16, y + dy * 16, -8, 10, c.accent, 0.5}, {x + dx * 28, y + dy * 28, -11, 6, c.accent, 0.5}, {x + dx * 42, y + dy * 42, -14, 1, c.accent}}, 5)
      m:tube({{x, y, 0, 3.4, c.head}, {x + dx * 28, y + dy * 28, -5, 2.4, c.head}}, 4)
    end
  end,
  ear_pos = {57, -13}, ear_swing = 0.24, ear_hit = {68, -24, 34, 38},
  tail = function(c)   -- a fin around a thick tail
    return {{10, 16, -28, 11, c.tail, 1.6}, {32, 18, -44, 15, c.accent, 0.5}, {52, 42, -50, 17, c.accent, 0.4}, {58, 72, -50, 3, c.accent, 0.4}}
  end,
  fit = {cans = 66},
  width = 310, top_y = -192,
}
