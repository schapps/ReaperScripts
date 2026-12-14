-- @noindex
-- See Polygon.lua for what goes where.

return {
  name = "Polygon pig",
  skins = {   -- accent: snout
    {id = "pink", name = "Pink", fur = 0xF8BFB4FF, light = 0xFFE6DDFF, line = 0x84484CFF, inner = 0xF09A96FF, accent = 0xF09A96FF, sock = 0xD98583FF},
    {id = "black", name = "Black", fur = 0x5C5560FF, light = 0x8A808AFF, line = 0x2B2430FF, inner = 0xE8A3A0FF, accent = 0xE8A3A0FF, sock = 0xF0E2DCFF},
    {id = "ginger", name = "Ginger", fur = 0xDE9A62FF, light = 0xF8DDBCFF, line = 0x6A3C28FF, inner = 0xF2BE9CFF, accent = 0xF2B696FF, sock = 0x9A6040FF},
  },
  head = {37, -42, 59, -13, 60, 16, 41, 42}, top = -48, bottom = 49,
  eyes = {28, -7, 52}, smile = {22, 9}, belly = {31, 31},
  extra = function(m, c, _, depth)   -- snout
    local z = depth(0)
    m:tube({{0, 0, z - 8, 18, c.accent, 0.74}, {0, 0, z + 11, 17, c.accent, 0.74}}, 8)
    for q = -1, 1, 2 do m:ball(q * 6.5, 0, z + 15.5, 3, 4.6, 2.5, c.line, nil, 5, 3) end
  end,
  ear = function(m, c, q)   -- folds over outward
    m:tube({{-q * 4, -4, 0, 13, c.ears, 0.5}, {q * 2, 12, 4, 15, c.ears, 0.45}, {q * 16, 14, 10, 14, c.ears, 0.4}, {q * 27, -2, 15, 9, c.ears, 0.4}, {q * 30, -14, 16, 2, c.ears, 0.5}}, 6)
    m:tube({{q * 3, 8, 11, 7, c.inner, 0.2}, {q * 15, 8, 16, 8, c.inner, 0.2}, {q * 24, -3, 19.5, 5, c.inner, 0.2}}, 5)
  end,
  ear_pos = {37, -38}, ear_angle = 0.12, ear_swing = 0.5, ear_hit = {50, -44, 22, 24},
  sole = function(t, c) t:line({0, -16, 0, 2}, 3.4, c.line) end,   -- trotters
  tail = function(c)   -- a curl
    local t = c.tail
    return {{28, 18, -28, 5, t}, {46, 20, -38, 5, t}, {57, 28, -42, 5, t}, {58, 40, -44, 5, t}, {49, 45, -46, 5, t}, {42, 37, -48, 5, t}, {50, 28, -50, 5, t}, {66, 30, -52, 4, t}, {74, 40, -52, 2.5, t}}
  end,
}
