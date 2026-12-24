-- @noindex
-- A sea otter in thick fur, with stitched whiskers and its paws together. See Plush.lua.

return {
  name = "Plush sea otter",
  fluff = 1.05, curls = 0.9,
  width = 268, ear_height = 48,
  skins = {
    {id = "brown", name = "Brown", fur = 0x80604FFF, light = 0xFBF1E1FF, pad = 0x5A4038FF, tummy = 0xAD8E77FF, parts = {head = {0xD6BC9CFF}}},
    {id = "silver", name = "Silver", fur = 0x7C7E89FF, light = 0xF8F7F4FF, pad = 0x565863FF, tummy = 0xA8A9B2FF, parts = {head = {0xCFCED1FF}}},
    {id = "rainbow", name = "Rainbow", special = true, fur = 0xF0AE70FF, light = 0xFFF4E4FF, pad = 0x8A74BEFF, inner = 0xF8C9C4FF,
      parts = {ears = {0xE8827FFF}, head = {0xE8827FFF, 0xF0AA6CFF, 0xF3D37AFF}, body = {0xF3D37AFF, 0x96CB90FF, 0x7DB5DFFF, 0xA691D6FF},
        arms = {0xF3D37AFF, 0x96CB90FF, 0x7DB5DFFF}, legs = {0x7DB5DFFF, 0xA691D6FF}}},
  },
  head = {0, -37, 25, -36, 46, -22, 54, 4, 47, 27, 25, 38, 0, 40},
  eyes = {25, -3},
  muzzle = {26, 14, 18},
  ear_pos = {45, -22},
  ear = function(piece, oval, seed)
    return {
      fur = piece(oval(9.5, 9), seed, 1),
      inner = function(D, c) D.ellipse(0, 1, 4.6, 4.2, c.inner) end,
    }
  end,
  nose = function(D)
    D.blob({-10, -13, 0, -15.6, 10, -13, 7, -6, 0, -3, -7, -6}, 0x33241FFF)
    D.line({-5, -11.6, 5, -11.6}, 0x6F625EFF, 0.9)
    for q = -1, 1, 2 do
      for i = -1, 1 do D.curve(q * 17, i * 3.6, q * 27, -1 + i * 5.4, q * 36, 1 + i * 7.5, 0x33241FB0, 1.5) end
    end
  end,
  hands = {rest = {-15, -50, 15, -50}},
  fit = {head = {0, 2, 0.9}, cans = 56},
  extra = function(kit)
    local tail = kit.piece({-6, 8, 8, -12, 30, -14, 48, -30, 62, -48, 72, -42, 70, -18, 54, 4, 30, 16, 8, 16}, 43, 4)
    return {
      back = function(D, c, p)
        D.translate(34, -18)
        D.rotate(p.head_tilt * 0.5 - p.lean * 0.5 + p.breath * 0.01 + p.tail)
        kit.draw(D, tail, p.puff, c.fur, c.mark, c.dark)
      end,
    }
  end,
}
