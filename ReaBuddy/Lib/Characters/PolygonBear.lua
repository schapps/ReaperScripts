-- @noindex
-- See Polygon.lua for what goes where.

return {
  name = "Polygon bear",
  skins = {
    {id = "brown", name = "Brown", fur = 0xB97F52FF},
    {id = "grey", name = "Grey", fur = 0x9A9CA8FF},
  },
  head = {38, -42, 60, -10, 59, 18, 38, 43}, top = -51, bottom = 50,
  muzzle = {24, 17, 24}, nose = {8, 5},
  ear = function(m, c)
    m:ball(0, 10, 0, 20, 19, 9, c.ears, nil, 8, 4)
    m:ball(0, 9, 6, 12, 11, 6, c.inner, nil, 6, 4)
  end,
  ear_pos = {44, -40}, ear_angle = 0.5, ear_hit = {52, -48, 22, 22},
  tail = function(c) return {{0, 16, -34, 13, c.tail}, {0, 18, -46, 9, c.tail}} end,
}
