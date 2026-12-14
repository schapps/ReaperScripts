-- @noindex
-- The fluffiest ears of them all, and a smooth leather nose. See Plush.lua.

return {
  name = "Plush koala",
  fluff = 1.25, curls = 0.9,
  width = 274, ear_height = 62,
  skins = {
    {id = "grey", name = "Grey", fur = 0xA3A9B6FF, light = 0xECEBEAFF, pad = 0x6E7180FF, inner = 0xF4F1EFFF},
    {id = "brown", name = "Brown", fur = 0xAC9483FF, light = 0xF1E6D8FF, pad = 0x7E6658FF, inner = 0xF7EDE0FF},
    {id = "rainbow", name = "Rainbow", special = true, fur = 0xF0AE70FF, light = 0xFFF4E4FF, pad = 0x8A74BEFF, inner = 0xF8C9C4FF,
      parts = {ears = {0xE8827FFF}, head = {0xE8827FFF, 0xF0AA6CFF, 0xF3D37AFF}, body = {0xF3D37AFF, 0x96CB90FF, 0x7DB5DFFF, 0xA691D6FF},
        arms = {0xF3D37AFF, 0x96CB90FF, 0x7DB5DFFF}, legs = {0x7DB5DFFF, 0xA691D6FF}}},
  },
  head = {0, -39, 25, -36, 45, -17, 50, 6, 43, 27, 23, 39, 0, 41},
  eyes = {25, 0},
  muzzle = {18, 13, 20},
  ear_pos = {54, -23}, ear_swing = 0.16,
  ear = function(piece, oval, seed, side)
    local tuft = piece({-side * 11, 8, -side * 13, -6, -side * 4, -14, side * 8, -13, side * 14, -2, side * 12, 12, side * 3, 16}, seed + 30, 0, 7, 5)
    return {
      fur = piece(oval(25, 24), seed, 4, 9, 3.4),
      inner = function(D, c, p, draw) draw(D, tuft, p.puff, c.inner, c.mark, c.dark) end,
    }
  end,
  nose = function(D)
    D.blob({-7, -22, 0, -24.5, 7, -22, 10, -11, 7, -5.5, 0, -3.5, -7, -5.5, -10, -11}, 0x3A3238FF)
    D.ellipse(-3, -17, 2.6, 3.8, 0xFFFFFF50)
  end,
  fit = {cans = 58},
}
