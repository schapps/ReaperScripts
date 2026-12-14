-- @noindex
-- See Polygon.lua for what goes where.

return {
  name = "Polygon fox",
  skins = {
    {id = "red", name = "Red", fur = 0xE58445FF, light = 0xFFF4E6FF, sock = 0x6B4038FF, inner = 0xF2B9A6FF},
    {id = "arctic", name = "Arctic", fur = 0xDCE4ECFF, light = 0xFFFFFFFF, sock = 0xA9B7C6FF, line = 0x5E6B7EFF, inner = 0xF3C3C6FF},
  },
  head = {36, -43, 55, -18, 68, 14, 46, 32, 22, 45}, top = -50, bottom = 49,
  muzzle = {18, 13, 34}, nose = {7, 5},
  markings = function(t, c) t:poly({0, 10, 22, 11, 42, 10, 72, 12, 72, 50, 0, 60, -72, 50, -72, 12, -42, 10, -22, 11}, c.light, 0.05) end,
  ear = function(m, c)
    m:slab({-21, -6, -13, 20, 0, 43, 13, 20, 21, -6}, 0, 8, c.ears, c.inner)
    m:slab({-7, 30, 0, 44, 7, 30, 0, 27}, 0, 7, c.sock)
  end,
  ear_pos = {35, -34}, ear_angle = 0.3, ear_swing = 0.26,
  tail = function(c)
    return {{18, 14, -28, 7, c.tail}, {42, 18, -44, 14, c.tail}, {62, 44, -48, 19, c.tail}, {64, 68, -46, 14, c.tail}, {56, 90, -44, 3, c.light}}
  end,
  width = 290, height = 320, top_y = -202,
}
