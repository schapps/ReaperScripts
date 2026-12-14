-- @noindex
-- See Polygon.lua for what goes where.

return {
  name = "Polygon rabbit",
  skins = {
    {id = "white", name = "White", fur = 0xF3ECE6FF, light = 0xFFFFFFFF, line = 0x7A625FFF, inner = 0xF5B5B5FF},
    {id = "brown", name = "Brown", fur = 0xB08D70FF},
    {id = "grey", name = "Grey", fur = 0xA3A6B2FF},
  },
  head = {35, -43, 55, -14, 58, 16, 39, 42}, top = -50, bottom = 49,
  muzzle = {21, 15, 22}, nose = {6, 4, {0.85, 0.45, 0.49}},
  ear = function(m, c, q)   -- the right one is only as long as where it folds
    if q < 0 then
      m:tube({{0, -4, 0, 9, c.ears, 0.6}, {-1, 18, 0, 14, c.ears, 0.45}, {-2, 44, 0, 14, c.ears, 0.4}, {-2, 64, 0, 8, c.ears, 0.4}, {-2, 70, 0, 3, c.ears, 0.4}}, 7)
      m:slab({-7, 8, -9, 34, -7, 56, -1, 62, 5, 56, 7, 34, 5, 8}, 5.6, 1.5, c.inner)
    else
      m:tube({{0, -4, 0, 9, c.ears, 0.6}, {0, 16, 0, 14, c.ears, 0.45}, {0, 34, 0, 14, c.ears, 0.45}}, 7)
      m:slab({-6, 8, -8, 24, -8, 36, 8, 36, 8, 24, 6, 8}, 5.8, 1.5, c.inner)
    end
  end,
  fold = {32, 2.15},
  folded = function(m, c)
    m:tube({{0, -4, 0, 13, c.ears, 0.45}, {0, 16, 0, 14, c.ears, 0.42}, {0, 34, 0, 8, c.ears, 0.4}, {0, 40, 0, 3, c.ears, 0.4}}, 7)
    m:slab({-8, 0, -9, 12, -6, 26, 0, 33, 6, 26, 9, 12, 8, 0}, -6.6, -1.5, c.inner)   -- on what's the back, until it folds
    m:slab({-8, 0, -9, 12, -6, 26, 0, 33, 6, 26, 9, 12, 8, 0}, 5.6, 1.5, c.inner)
  end,
  ear_pos = {22, -42}, ear_angle = 0.16, ear_swing = 0.1, ear_hit = {28, -78, 20, 40},
  teeth = function(t, c, open)
    if open > 0 then t:poly({-4, 19, 4, 19, 4, 25, -4, 25}, {1, 1, 1}) end
  end,
  tail = function(c) return {{0, 16, -36, 14, c.light}, {0, 20, -48, 10, c.light}} end,
  width = 278, height = 336, top_y = -232,
}
