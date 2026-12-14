-- @noindex
-- See Polygon.lua for what goes where.

return {
  name = "Polygon sea otter",
  skins = {
    {id = "brown", name = "Brown", fur = 0x84604DFF, light = 0xFFF6E8FF, head = 0xDDC3A2FF, inner = 0xD9A898FF, belly = 0xB08E74FF},
    {id = "silver", name = "Silver", fur = 0x7D7F8BFF, light = 0xFBFAF7FF, head = 0xD5D4D6FF, inner = 0xC9B3B8FF, belly = 0xA9AAB4FF},
  },
  -- Wide and low, with puffy cheeks
  head = {34, -43, 56, -22, 65, 10, 50, 37}, top = -46, bottom = 48, light_head = true,
  eyes = {29, -6}, muzzle = {27, 15, 20}, nose = {11, 7},
  markings = function(t, c)   -- whiskers
    for q = -1, 1, 2 do
      for i = -1, 1 do t:line({q * 33, 18 + i * 6, q * 52, 18 + i * 9}, 2, c.line) end
    end
  end,
  ear = function(m, c, q)
    m:ball(0, 2, 0, 12, 11, 7, c.ears, nil, 7, 4)
    m:ball(-q, 1, 4, 6.5, 6, 4.5, c.inner, nil, 5, 3)
  end,
  ear_pos = {51, -28}, ear_angle = 1, ear_hit = {56, -32, 14, 14},
  tail = function(c)   -- thick and tapered
    return {{12, 12, -26, 15, c.tail}, {42, 13, -42, 14, c.tail}, {66, 28, -48, 11, c.tail}, {80, 48, -48, 5, c.tail}}
  end,
  hands = {rest = {-15, -47, 15, -47}},   -- paws together on its chest
  width = 280, top_y = -180,
}
