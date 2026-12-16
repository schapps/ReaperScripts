-- @noindex
-- See Polygon.lua for what goes where.

return {
  name = "Polygon beagle",
  fit = {ear_cans = false},   -- headphones over the floppy ears
  skins = {
    {id = "tricolor", name = "Tricolor", fur = 0xC98848FF, light = 0xFFF8EEFF, line = 0x4E3029FF, inner = 0xE9A9A0FF,
      ears = 0x8F5530FF, body = 0x6B534AFF, sock = 0xFFF8EEFF},
    {id = "lemon", name = "Lemon", fur = 0xEBC587FF, light = 0xFFFDF6FF, line = 0x7A5A3CFF, inner = 0xF2B9AEFF,
      ears = 0xDDA75EFF, sock = 0xFFFDF6FF, body = 0xF3DDB4FF},
  },
  head = {32, -45, 50, -18, 52, 14, 38, 41}, top = -51, bottom = 50,
  eyes = {23, -4}, muzzle = {25, 18, 28}, nose = {10, 6.5},
  markings = function(t, c) t:poly({-6, -60, 6, -60, 8, -24, 9, -6, 22, 10, -22, 10, -9, -6, -8, -24}, c.light, 0.05) end,
  nape = function(t, c) t:poly({-6, -60, 6, -60, 5, -30, -5, -30}, c.light, 0.05) end,
  ear = function(m, c, q)
    m:tube({{q, 4, 0, 7, c.ears, 1.5}, {q * 9, -8, 2, 10, c.ears, 1.7}, {q * 13, -36, 3, 9, c.ears, 2}, {q * 10, -58, 3, 6, c.ears, 1.9}}, 6)
  end,
  ear_pos = {42, -34}, ear_swing = 0.75, ears_hang = true, ear_hit = {54, 0, 18, 40},
  tail = function(c)   -- held up, with a white tip
    return {{16, 14, -28, 7, c.tail}, {46, 14, -38, 8, c.tail}, {63, 34, -42, 8, c.tail}, {65, 52, -42, 8, c.light}, {62, 66, -42, 5, c.light}}
  end,
  top_y = -184,
}
