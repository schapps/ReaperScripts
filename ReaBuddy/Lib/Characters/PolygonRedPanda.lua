-- @noindex
-- See Polygon.lua for what goes where.

return {
  name = "Polygon red panda",
  skins = {
    {id = "russet", name = "Russet", fur = 0xC9602FFF, light = 0xFFF5E8FF, sock = 0x54302CFF, belly = 0x6B3B32FF, line = 0x48251FFF, inner = 0xB98072FF, accent = 0xF2B679FF},
    {id = "golden", name = "Golden", fur = 0xDE9C52FF, light = 0xFFFAEFFF, sock = 0x7E5236FF, belly = 0x966640FF, line = 0x5E3C28FF, inner = 0xD9AC8CFF, accent = 0xFBE0B0FF},
  },
  head = {36, -43, 58, -17, 67, 14, 46, 39}, top = -49, bottom = 49,
  eyes = {25, -4}, muzzle = {20, 14, 24}, nose = {7.5, 5},
  markings = function(t, c)
    for q = -1, 1, 2 do t:line({q * 29, 6, q * 34, 22, q * 28, 40}, 8, c.sock) end   -- streaks under the eyes
    t:pair({13, -20, 20, -30, 33, -29, 38, -20, 26, -18}, c.light, 0.04)
    t:pair({41, 0, 54, -4, 72, 8, 60, 30, 40, 32, 42, 14}, c.light, 0.04)
  end,
  ear = function(m, c, q)   -- white, with a dark middle
    m:slab({-20, -10, -19, 14, q * 2 - 5, 34, q * 2 + 5, 34, 19, 14, 20, -10}, 0, 8, c.light, c.sock)
  end,
  ear_pos = {42, -34}, ear_angle = 0.5, ear_swing = 0.26, ear_hit = {52, -54, 24, 25},
  tail = function(c)   -- big and ringed
    local f, r = c.tail, c.accent
    return {{16, 14, -28, 11, f}, {38, 12, -42, 16, f}, {52, 16, -46, 17, r}, {62, 26, -48, 18, f}, {67, 38, -48, 18, r}, {68, 50, -48, 18, f}, {66, 62, -48, 17, r}, {62, 73, -48, 14, f}, {57, 84, -48, 7, c.sock}}
  end,
  width = 282, height = 300, top_y = -194,
}
