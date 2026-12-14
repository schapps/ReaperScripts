-- @noindex
-- See Polygon.lua for what goes where.

return {
  name = "Polygon owl",
  skins = {   -- accent: beak and feet
    {id = "tawny", name = "Tawny", fur = 0xA9754AFF, light = 0xF8E6C8FF, line = 0x4A2E24FF, ears = 0x7C5033FF, accent = 0xF2AE48FF},
    {id = "snowy", name = "Snowy", fur = 0xF2F0EEFF, light = 0xFFFFFFFF, line = 0x5E5A66FF, ears = 0xC9C6CEFF, accent = 0x6C6874FF},
    {id = "dusk", name = "Dusk", fur = 0x7D8296FF, light = 0xE6E6EEFF, line = 0x353848FF, ears = 0x5A5E74FF, accent = 0xEFA75AFF},
  },
  head = {34, -45, 56, -22, 61, 8, 45, 38}, top = -46, bottom = 49,
  eyes = {23, -5}, belly = {32, 36}, accent_feet = true, dark_ears = true, flippers = true, lid = "light", no_brows = true,
  markings = function(t, c)
    for q = -1, 1, 2 do t:ellipse(q * 24, -2, 27, 28, c.light, 0.04) end
    t:pair({0, -9, 9, -25, 30, -40, 52, -38, 38, -27, 18, -20}, c.ears, 0.05)   -- brows
  end,
  rings = function(t, c, x, y)   -- yellow eyes
    t:ellipse(x, y, 15.5, 15.5, c.line)
    t:ellipse(x, y, 13.5, 13.5, {1, 0.82, 0.36})
  end,
  beak = function(m, c, z, lower)
    local shade = lower and 0.75 or 1
    local col = {c.accent[1] * shade, c.accent[2] * shade, c.accent[3] * shade}
    local function uv() return 5, 0.5, 0.5 end
    if lower then m:ball(0, -13, z - 1, 5, 4, 5, col, uv, 5, 3)
    else   -- points down
      local l, r, top, tip, mid = {-8, -5, z - 3}, {8, -5, z - 3}, {0, 1, z - 1}, {0, -19, z + 4}, {0, -6, z + 10}
      for _, s in ipairs({{top, r, {0.5, 0.6, 0.6}}, {r, tip, {0.8, -0.2, 0.5}}, {tip, l, {-0.8, -0.2, 0.5}}, {l, top, {-0.5, 0.6, 0.6}}}) do
        m:tri({p = s[1], n = s[3], c = col}, {p = s[2], n = s[3], c = col}, {p = mid, n = s[3], c = col}, uv)
      end
    end
  end,
  ear = function(m, c, q)   -- a tuft of feathers
    m:slab({-q * 14, -10, -q * 8, 8, q * 2, 18, q * 10, 37, q * 14, 18, q * 18, 6, q * 15, -10}, 0, 7, c.ears)
  end,
  ear_pos = {37, -38}, ear_angle = 0.34, ear_swing = 0.3, ear_hit = {46, -56, 18, 22},
  chest = function(t, c)   -- feathers
    for row = 0, 2 do
      for i = 0, 2 - row % 2 do
        local x, y = (i - (2 - row % 2) / 2) * 18, -54 + row * 13
        t:line({x - 5, y, x, y + 5, x + 5, y}, 2.6, c.ears)
      end
    end
  end,
  sole = function(t, c)   -- toes
    for q = -1, 1, 2 do t:line({q * 5, 8, q * 8, -10}, 3, c.line) end
  end,
  tail = function(c) return {{0, 16, -30, 15, c.ears, 0.5}, {0, 8, -54, 11, c.ears, 0.4}} end,
  fit = {eyes = {23, 17}, head = {0, 2, 1}},
  top_y = -196,
}
