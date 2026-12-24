-- @noindex
-- Round cheeks, felt teeth and a quilted tail. See Plush.lua.

return {
  name = "Plush beaver",
  fluff = 1, curls = 0.8,
  width = 270, ear_height = 52,
  skins = {
    {id = "chestnut", name = "Chestnut", fur = 0x95603FFF, light = 0xDDB78EFF, pad = 0x5C4034FF},
    {id = "honey", name = "Honey", fur = 0xC79A5CFF, light = 0xF2DDB4FF, pad = 0x7C5C3EFF},
    {id = "rainbow", name = "Rainbow", special = true, fur = 0xF0AE70FF, light = 0xFFF4E4FF, pad = 0x8A74BEFF, inner = 0xF8C9C4FF,
      parts = {ears = {0xE8827FFF}, head = {0xE8827FFF, 0xF0AA6CFF, 0xF3D37AFF}, body = {0xF3D37AFF, 0x96CB90FF, 0x7DB5DFFF, 0xA691D6FF},
        arms = {0xF3D37AFF, 0x96CB90FF, 0x7DB5DFFF}, legs = {0x7DB5DFFF, 0xA691D6FF}}},
  },
  head = {0, -40, 23, -37, 41, -20, 50, 6, 48, 26, 26, 39, 0, 41},
  eyes = {22, -3},
  muzzle = {25, 15, 18},
  ear_pos = {40, -28},
  ear = function(piece, oval, seed)
    return {
      fur = piece(oval(10.5, 10.5), seed, 1),
      inner = function(D, c) D.ellipse(0, 1.5, 5.4, 5.2, c.inner) end,
    }
  end,
  nose = function(D)
    D.blob({-9.5, -12, 0, -14.6, 9.5, -12, 5, -4.4, 0, -3.6, -5, -4.4}, 0x33241FFF)
    D.line({-5, -10.6, 5, -10.6}, 0x6F625EFF, 0.9)
    for q = -1, 1, 2 do for i = 0, 1 do D.ellipse(q * (14 + i * 4), -2 + i * 3, 1.1, 1.1, 0x33241FFF) end end
  end,
  teeth = function(D, c, p, y)
    y = y + (p.mouth_open > 0.08 and -1 or 1.5)
    for q = -1, 1, 2 do D.shape({q * 0.3, y, q * 6, y, q * 5.6, y + 10, q * 0.3, y + 10}, 0xFFFDF6FF, 0xC9B090FF, 1) end
  end,
  fit = {head = {0, 2, 0.9}},
  extra = function(kit)
    local tail = kit.piece({-4, 8, 16, -2, 34, -26, 50, -42, 64, -36, 70, -20, 62, 0, 42, 14, 16, 18}, 43, 0, 9, 1.4)
    return {
      back = function(D, c, p)
        D.translate(34, -16)
        D.rotate(p.head_tilt * 0.4 - p.level * 0.08 + p.breath * 0.008 + p.tail)
        kit.draw(D, tail, p.puff * 0.4, c.pad, c.mark, c.dark)
        for i = 0, 3 do   -- quilting
          D.line({18 + i * 11, -4 - i * 7, 30 + i * 10, 14 - i * 5}, c.stitch, 1.2)
          if i < 3 then D.line({20 + i * 3, 12 - i * 11, 52 + i * 6, 2 - i * 12}, c.stitch, 1.2) end
        end
      end,
    }
  end,
}
