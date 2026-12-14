-- @noindex
-- See RoundBody.lua for what goes where.

-- The tail bends along this curve, from the body to the tip
local X1, Y1, X2, Y2 = 60, 12, 50, -44
local function at(t) return 2 * (1 - t) * t * X1 + t * t * X2, 2 * (1 - t) * t * Y1 + t * t * Y2 end

return {
  name = "Raccoon",
  skins = {
    {id = "grey", name = "Grey", fur = 0xA19FA8FF, light = 0xFAF8F4FF, line = 0x3C3843FF, mask = 0x57515EFF, sock = 0x57515EFF, inner = 0xC9B4B8FF},
    {id = "brown", name = "Brown", fur = 0xB0937AFF, light = 0xFCF4E8FF, line = 0x45332EFF, mask = 0x644A40FF, sock = 0x644A40FF, inner = 0xD9B8A4FF},
    {id = "rainbow", name = "Rainbow", special = true, fur = 0xF0AA6CFF, light = 0xFFF4E4FF, line = 0x6A4660FF, inner = 0xFBDCD8FF, accent = 0xF3D37AFF,
      ears = 0xE8827FFF, head = 0xF0AA6CFF, arms = 0xF3D37AFF, body = 0x96CB90FF, feet = 0x7DB5DFFF, tail = 0xA691D6FF},
  },
  head = {0, -47, 36, -43, 57, -20, 68, 11, 48, 37, 0, 49, -48, 37, -68, 11, -57, -20, -36, -43},
  ear = function(D, c, side)   -- dark, with a pale rim
    D.blob({-18, 10, -17, -12, -8, -27, 8, -27, 17, -12, 18, 10, 0, 14}, c.light, c.line, 2.6)
    D.blob({-11, 8, -11, -9, -5, -19, 5, -19, 11, -9, 11, 8, 0, 11}, c.mask)
  end,
  ear_pos = {43, -36}, ear_angle = 0.5, ear_swing = 0.28, ear_hit = {52, -52, 22, 22},
  eyes = {26, -3}, muzzle = {22, 16}, masked = true,
  markings = function(D, c, p)
    D.translate(-p.face_x * 5, -p.face_y * 3)   -- stays inside the outline
    D.blob({-6, -44, 6, -44, 7, -24, 4, -6, -4, -6, -7, -24}, c.mask)
    for q = -1, 1, 2 do
      D.push(); D.scale(q, 1)   -- mirrored, so it stays clockwise
      D.blob({9, -10, 14, -25, 32, -30, 50, -22, 61, -2, 46, -8, 28, -12}, c.light)   -- brows
      D.blob({42, 14, 63, 9, 50, 30, 32, 38, 22, 34, 30, 22}, c.light)   -- cheeks
      D.blob({6, 1, 12, -14, 27, -20, 43, -15, 58, 4, 60, 14, 44, 19, 26, 15, 12, 14}, c.mask)
      D.pop()
    end
    D.translate(p.face_x * 5, p.face_y * 3)
    local open = p.eye_open * (1 - p.eye_happy)   -- a pale rim, so the eyes stand out
    if open < 0.14 then return end
    local grow = 1 + math.max(0, open - 1) * 0.6
    for q = -1, 1, 2 do
      D.ellipse_cut(q * 26, -3, 8.8 * grow, 10.8 * grow, open < 0.95 and -12 + 18 * (1 - open) * 0.92 or -20, D.mix(c.mask, 0xFFFFFFFF, 0.5))
    end
  end,
  nose = function(D, c)
    D.blob({-7.5, -4, 0, -6, 7.5, -4, 5.5, 1, 0, 4.5, -5.5, 1}, 0x2E2430FF)
    D.ellipse(-2.4, -2.6, 2.4, 1.2, 0xFFFFFF90)
  end,
  tail = function(D, c)   -- thick and ringed
    D.rotate(0.1)
    D.limb(0, 0, X1, Y1, X2, Y2, 18, c.tail, c.line, 2.6)
    for i = 0, 2 do
      local x0, y0 = at(0.38 + i * 0.21)
      local x1, y1 = at(0.485 + i * 0.21)
      D.line({x0, y0, x1, y1}, c.mask, 33)
    end
    D.ellipse(X2, Y2 - 8, 13, 9, c.mask)
  end,
  tail_pos = {32, -18},
  ground = 32, width = 280, height = 299, top = -190,
}
