-- @noindex
-- See Polygon.lua for what goes where.

return {
  name = "Polygon penguin",
  skins = {   -- accent: beak and feet
    {id = "classic", name = "Classic", fur = 0x4B566BFF, light = 0xFFFFFFFF, line = 0x252B3AFF, inner = 0xFFCF8AFF, accent = 0xF7A140FF},
    {id = "blue", name = "Blue", fur = 0x5F93C6FF, light = 0xF8FCFFFF, line = 0x2C4566FF, inner = 0xF9CFC0FF, accent = 0xF09A86FF},
    {id = "chick", name = "Chick", fur = 0xB3B9C4FF, light = 0xFFFFFFFF, line = 0x565B6AFF, inner = 0x9299A8FF, accent = 0x6F7686FF},
  },
  head = {35, -44, 55, -16, 58, 14, 40, 41}, top = -51, bottom = 49,
  eyes = {25, -5}, belly = {34, 38}, accent_feet = true, flippers = true,
  markings = function(t, c)
    t:poly({0, -13, 12, -26, 32, -27, 47, -9, 48, 14, 34, 35, 0, 43, -34, 35, -48, 14, -47, -9, -32, -27, -12, -26}, c.light, 0.05)
  end,
  beak = function(m, c, z, lower)
    local function p(x, y, pz, n) return {p = {x, y, z + pz}, n = n, c = lower and {c.accent[1] * 0.82, c.accent[2] * 0.78, c.accent[3] * 0.78} or c.accent} end
    local l, r, tip, mid = {-14, -11, -3}, {14, -11, -3}, {0, -13, lower and 15 or 20}, lower and {0, -21, -3} or {0, -2, -1}
    local out = lower and -1 or 1
    for _, side in ipairs({{l, -1}, {r, 1}}) do
      local a, n = side[1], {side[2] * 0.5, out * 0.7, 0.5}
      m:tri(p(a[1], a[2], a[3], n), p(tip[1], tip[2], tip[3], n), p(mid[1], mid[2], mid[3], n), function() return 5, 0.5, 0.5 end)
    end
    local n = {0, -out, 0.1}   -- the inside, for when it's open
    m:tri(p(l[1], l[2], l[3], n), p(r[1], r[2], r[3], n), p(tip[1], tip[2], tip[3], n), function() return 5, 0.5, 0.5 end)
  end,
  tuft = function(m, c)
    for _, t in ipairs({{-5, 60, -0.3}, {2, 68, 0}, {9, 62, 0.3}}) do
      m:tube({{t[1] * 0.5, 46, 0, 5, c.head}, {t[1] + t[3] * 8, t[2], -3, 1, c.head}}, 4)
    end
  end,
  sole = function(t, c)   -- webbed
    for q = -1, 1, 2 do t:line({q * 5, 8, q * 8, -10}, 3, c.line) end
  end,
  tail = function(c) return {{0, 16, -30, 13, c.tail, 0.5}, {0, 12, -54, 4, c.tail, 0.5}} end,
  ear_hit = {0, -56, 14, 16},
}
