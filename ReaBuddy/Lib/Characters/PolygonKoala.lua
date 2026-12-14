-- @noindex
-- See Polygon.lua for what goes where.

return {
  name = "Polygon koala",
  skins = {
    {id = "grey", name = "Grey", fur = 0xA7AEBDFF, light = 0xF4F3F2FF, line = 0x4A4C5CFF, inner = 0xF3D9DAFF},
    {id = "brown", name = "Brown", fur = 0xAE9484FF, light = 0xF8EEE2FF, line = 0x54403AFF, inner = 0xF2D2C4FF},
  },
  head = {36, -42, 57, -14, 59, 14, 42, 40}, top = -47, bottom = 49,
  eyes = {28, -5}, muzzle = {21, 14, 18},
  extra = function(m, _, _, depth)   -- a big nose
    m:ball(0, -1, depth(0) + 3, 11, 14, 9, {0.25, 0.22, 0.27}, nil, 7, 4)
  end,
  ear = function(m, c, q)   -- big, with white fluff
    m:ball(0, 2, 0, 28, 27, 10, c.ears, nil, 9, 4)
    m:slab({-q * 14, -8, -q * 17, 6, -q * 8, 18, q * 3, 15, q * 9, 22, q * 12, 10, q * 22, 8, q * 15, 0, q * 20, -10, q * 8, -10, q * 3, -18, -q * 4, -11}, 9, 4, c.light)
    m:ball(-q * 4, 1, 12, 9, 10, 4, c.inner, nil, 6, 3)
  end,
  ear_pos = {57, -27}, ear_angle = 0.1, ear_swing = 0.22, ear_hit = {64, -30, 29, 29},
  tail = function(c) return {{0, 16, -34, 10, c.tail}, {0, 18, -42, 7, c.tail}} end,
  fit = {cans = 64},
  width = 284, top_y = -186,
}
