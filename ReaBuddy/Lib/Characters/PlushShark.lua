-- @noindex
-- Smooth fleece, a soft fin and felt teeth. See Plush.lua.

return {
  name = "Plush shark",
  fluff = 0.4, curls = 0.25,
  width = 280, height = 312, ear_height = 88,
  skins = {
    {id = "blue", name = "Blue", fur = 0x7FA6C4FF, light = 0xF4F6F4FF, pad = 0x56789AFF},
    {id = "grey", name = "Grey", fur = 0x98A1ABFF, light = 0xF4F4F2FF, pad = 0x6C7580FF},
    {id = "rainbow", name = "Rainbow", special = true, fur = 0xF0AE70FF, light = 0xFFF4E4FF, pad = 0x8A74BEFF,
      parts = {ears = {0xE8827FFF}, head = {0xE8827FFF, 0xF0AA6CFF, 0xF3D37AFF}, body = {0xF3D37AFF, 0x96CB90FF, 0x7DB5DFFF, 0xA691D6FF},
        arms = {0xF3D37AFF, 0x96CB90FF, 0x7DB5DFFF}, legs = {0x7DB5DFFF, 0xA691D6FF}}},
  },
  head = {0, -40, 25, -36, 44, -18, 50, 6, 45, 26, 24, 38, 0, 40},
  eyes = {27, -2},
  muzzle = {33, 14, 21},
  mouth = -8, mouth_width = 2,
  ear_pos = {0, -32}, hat_hides_ears = true,
  ear = function(piece, oval, seed, side)   -- one fin, in the middle
    if side < 0 then return end
    return {fur = piece({-15, 8, -12, -10, -2, -25, 17, -38, 11, -18, 13, 8}, seed, 1)}
  end,
  nose = function(D) for q = -1, 1, 2 do D.ellipse(q * 5, -21, 1.6, 1.2, 0x33241FFF) end end,
  teeth = function(D, c, p, y)
    if p.mouth_open > 0.08 then return end
    local d = 3 + 4 * p.smile
    y = y - 1
    for i = -2, 2 do
      local top = y - 1.4 + d * (0.66 - i * i * 0.12)
      D.shape({i * 2.9 - 1.3, top, i * 2.9 + 1.3, top, i * 2.9, top + 4.6}, 0xFFFFFFFF, 0xA9B4BCFF, 0.7)
    end
  end,
  fit = {head = {0, 3, 0.85}, cans = 55},
  extra = function(kit)
    local tail = kit.piece({-6, 8, 22, -4, 40, -24, 56, -50, 66, -46, 58, -20, 72, 4, 64, 12, 42, 2, 18, 16}, 44, 1)
    return {
      back = function(D, c, p)
        D.translate(36, -18)
        D.rotate(p.head_tilt * 0.8 - p.lean * 0.6 + p.breath * 0.012 + p.tail)
        kit.draw(D, tail, p.puff, c.legs and type(c.legs) == "table" and c.legs[#c.legs] or c.fur, c.mark, c.dark)
      end,
      face = function(D, c)
        for q = -1, 1, 2 do   -- stitched gills
          for i = 0, 2 do D.curve(q * (42 + i * 1.5), 6 + i * 6, q * (39 + i * 1.5), 8 + i * 6, q * (38 + i * 1.5), 11 + i * 6, 0x33241F90, 1.6) end
        end
      end,
    }
  end,
}
