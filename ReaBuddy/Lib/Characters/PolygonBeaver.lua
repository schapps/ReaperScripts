-- @noindex
-- See Polygon.lua for what goes where.

return {
  name = "Polygon beaver",
  skins = {
    {id = "chestnut", name = "Chestnut", fur = 0x9A6544FF, light = 0xE6C39CFF, tail = 0x6E4A3CFF},
    {id = "honey", name = "Honey", fur = 0xCB9C5DFF, light = 0xF6E2BBFF, tail = 0x8C6747FF},
  },
  head = {34, -44, 54, -16, 64, 18, 44, 43}, top = -50, bottom = 50,
  muzzle = {28, 17, 24}, nose = {10, 6.5},
  teeth = function(t, c)
    t:poly({-6, 23, 6, 23, 6, 32, -6, 32}, {1, 0.99, 0.94})
    t:line({0, 23, 0, 32}, 2, c.line)
  end,
  ear = function(m, c, q)
    m:ball(0, 5, 0, 14, 13.5, 8, c.ears, nil, 7, 4)
    m:ball(-q, 4, 5, 8, 7, 5, c.inner, nil, 6, 3)
  end,
  ear_pos = {43, -36}, ear_angle = 0.8, ear_hit = {49, -42, 15, 15},
  tail = function(c)   -- a paddle
    return {{14, 12, -28, 10, c.tail}, {36, 18, -42, 14, c.tail, 0.5}, {60, 36, -50, 22, c.tail, 0.3}, {76, 58, -52, 19, c.tail, 0.3}, {86, 72, -52, 8, c.tail, 0.3}}
  end,
  tail_paint = function(t)   -- crosshatched
    for i = -4, 8 do
      t:line({i * 14 - 60, -110, i * 14 + 60, 10}, 2.6, {0.64, 0.62, 0.62})
      t:line({i * 14 + 60, -110, i * 14 - 60, 10}, 2.6, {0.64, 0.62, 0.62})
    end
  end,
  width = 280, top_y = -184,
}
