-- @noindex
-- Smooth fleece, felt cheeks and a curling tail. See Plush.lua.

return {
  name = "Plush cat",
  fluff = 0.55, curls = 0.3,
  width = 272, height = 306, ear_height = 76,
  skins = {
    {id = "white", name = "White", fur = 0xF3EFE8FF, light = 0xFFFDFAFF, pad = 0xF3D489FF},
    {id = "grey", name = "Grey", fur = 0xADB0BCFF, light = 0xEFEFF2FF, pad = 0xEBCF98FF},
    {id = "ginger", name = "Ginger", fur = 0xE2A96FFF, light = 0xFFF2E0FF, pad = 0xFBE6C0FF},
    {id = "rainbow", name = "Rainbow", special = true, fur = 0xF0AE70FF, light = 0xFFF4E4FF, pad = 0x8A74BEFF, inner = 0xF8C9C4FF,
      parts = {ears = {0xE8827FFF}, head = {0xE8827FFF, 0xF0AA6CFF, 0xF3D37AFF}, body = {0xF3D37AFF, 0x96CB90FF, 0x7DB5DFFF, 0xA691D6FF},
        arms = {0xF3D37AFF, 0x96CB90FF, 0x7DB5DFFF}, legs = {0x7DB5DFFF, 0xA691D6FF}}},
  },
  head = {0, -35, 28, -37, 48, -28, 54, 0, 46, 26, 26, 38, 0, 40},
  eyes = {23, -3}, brows = true,
  muzzle = {15, 10, 17}, cat_mouth = 9,
  ear_pos = {35, -27}, ear_out = 0.14, pad_ears = true,
  ear = function(piece, oval, seed, side)
    return {fur = piece({-15, 5, -10, -16, side * 4, -39, 11, -16, 16, 5, 0, 10}, seed, 1)}
  end,
  nose = function(D) D.blob({-3.6, -7.6, 0, -8.6, 3.6, -7.6, 0, -4}, 0xE08F92FF) end,
  fit = {head = {0, 3, 0.85}, cans = 55},
  extra = function(kit)
    local tail = kit.piece({-6, 8, 22, 8, 44, -4, 50, -28, 44, -50, 33, -52, 31, -42, 35, -28, 28, -14, -4, -8}, 43, 3)
    local tip = kit.piece({51, -34, 47, -52, 37, -59, 28, -51, 31, -38, 40, -34}, 44, 1, 8, 2.2)
    return {
      back = function(D, c, p)
        D.translate(38, -18)
        D.rotate(p.head_tilt * 0.6 - p.lean * 0.6 + p.breath * 0.015 - p.ear_perk * 0.06 + p.tail)
        kit.draw(D, tail, p.puff, c.fur, c.mark, c.dark)
        kit.draw(D, tip, p.puff, c.ears, c.mark, c.dark)
      end,
      face = function(D, c, p)   -- felt cheeks
        for q = -1, 1, 2 do D.ellipse(q * 37 + p.face_x * 5, 12 + p.face_y * 3, 9, 6, 0xF49AA0C0) end
      end,
    }
  end,
}
