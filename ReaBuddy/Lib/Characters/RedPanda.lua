-- @noindex
-- See RoundBody.lua for what goes where.

-- The tail bends along this curve, from the body to the tip
local X1, Y1, X2, Y2 = 54, 8, 44, -50
local function at(t) return 2 * (1 - t) * t * X1 + t * t * X2, 2 * (1 - t) * t * Y1 + t * t * Y2 end

return {
  name = "Red panda",
  skins = {
    {id = "russet", name = "Russet", fur = 0xC9602FFF, light = 0xFFF5E8FF, sock = 0x54302CFF, belly = 0x6B3B32FF, line = 0x48251FFF, inner = 0xB98072FF, accent = 0xF2B679FF},
    {id = "golden", name = "Golden", fur = 0xDE9C52FF, light = 0xFFFAEFFF, sock = 0x7E5236FF, belly = 0x966640FF, line = 0x5E3C28FF, inner = 0xD9AC8CFF, accent = 0xFBE0B0FF},
    {id = "rainbow", name = "Rainbow", special = true, fur = 0xF0AA6CFF, light = 0xFFF4E4FF, line = 0x6A4660FF, inner = 0xFBDCD8FF, accent = 0xF3D37AFF,
      ears = 0xE8827FFF, head = 0xF0AA6CFF, arms = 0xF3D37AFF, body = 0x96CB90FF, feet = 0x7DB5DFFF, tail = 0xA691D6FF},
  },
  head = {0, -49, 36, -43, 58, -17, 67, 14, 46, 39, 0, 49, -46, 39, -67, 14, -58, -17, -36, -43},
  ear = function(D, c, side)   -- white, with a dark middle
    D.blob({-20, 8, -19, -14, -side * 2 - 4, -33, -side * 2 + 8, -32, 19, -14, 20, 8, 0, 12}, c.light, c.line, 2.6)
    D.blob({-11, 4, -10, -10, 0, -22, 10, -10, 11, 4, 0, 7}, c.sock or c.ears)
  end,
  ear_pos = {42, -34}, ear_angle = 0.5, ear_swing = 0.26, ear_hit = {52, -54, 24, 25},
  eyes = {25, -4}, muzzle = {20, 14.5},
  markings = function(D, c, p)
    D.translate(-p.face_x * 3, -p.face_y * 2)   -- stays inside the outline
    for q = -1, 1, 2 do
      D.push(); D.scale(q, 1)   -- mirrored, so it stays clockwise
      D.blob({13, -20, 20, -30, 33, -29, 38, -20, 26, -18}, c.light)   -- brows
      D.blob({40, 0, 52, -4, 60, 12, 50, 28, 38, 29, 41, 14}, c.light)   -- cheeks
      D.pop()
      D.curve(q * 28, 8, q * 33, 22, q * 27, 35, D.alpha(c.sock or c.line, 0.6), 8)   -- streaks under the eyes
    end
  end,
  nose = function(D, c)
    D.blob({-7.5, -4, 0, -6, 7.5, -4, 5.5, 1, 0, 4.5, -5.5, 1}, 0x2E1D1DFF)
    D.ellipse(-2.4, -2.6, 2.4, 1.2, 0xFFFFFF90)
  end,
  tail = function(D, c, p)   -- big and ringed
    D.rotate(0.12)
    D.limb(0, 0, X1, Y1, X2, Y2, 16, c.tail, c.line, 2.6)
    for i = 0, 3 do
      local x0, y0 = at(0.36 + i * 0.17)
      local x1, y1 = at(0.43 + i * 0.17)
      D.line({x0, y0, x1, y1}, c.accent, 29)
    end
    D.ellipse(X2, Y2 - 5, 9.5, 8.5, c.sock or c.line)
  end,
  tail_pos = {32, -18},
  ground = 25, width = 272, height = 292, top = -194,
}
