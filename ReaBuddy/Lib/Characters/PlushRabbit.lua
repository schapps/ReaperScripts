-- @noindex
-- Long soft ears that flop when it's sleepy. See Plush.lua.

return {
  name = "Plush rabbit",
  fluff = 1.1, curls = 0.6,
  width = 300, height = 346, ear_height = 118,
  skins = {
    {id = "cream", name = "Cream", fur = 0xEADBC6FF, light = 0xFFF9F0FF, pad = 0xE3A9A6FF, inner = 0xF0BFBAFF},
    {id = "brown", name = "Brown", fur = 0xA98467FF, light = 0xEAD6C0FF, pad = 0x7C5A4AFF, inner = 0xD9A899FF},
    {id = "grey", name = "Grey", fur = 0xA9AAB4FF, light = 0xEDECEFFF, pad = 0xD59FA6FF, inner = 0xE0B4B8FF},
    {id = "rainbow", name = "Rainbow", special = true, fur = 0xF0AE70FF, light = 0xFFF4E4FF, pad = 0x8A74BEFF, inner = 0xFBDCD8FF,
      parts = {ears = {0xE8827FFF, 0xEE9675FF}, head = {0xF0AA6CFF, 0xF3D37AFF}, body = {0xF3D37AFF, 0x96CB90FF, 0x7DB5DFFF, 0xA691D6FF},
        arms = {0xF3D37AFF, 0x96CB90FF, 0x7DB5DFFF}, legs = {0x7DB5DFFF, 0xA691D6FF}}},
  },
  head = {0, -38, 22, -36, 41, -20, 47, 4, 43, 26, 24, 38, 0, 40},
  eyes = {23, 2},
  muzzle = {18, 13, 19},
  ear_pos = {19, -30}, ear_out = 0.16, ear_swing = 0.75,
  ear = function(piece, oval, seed, side)
    return {
      fur = piece({-10, 6, -14, -28, -13, -62, 0, -80, 13, -62, 14, -28, 10, 6, 0, 10}, seed, 4),
      inner = function(D, c) D.blob({-5, -6, -7.5, -34, -6, -58, 0, -68, 6, -58, 7.5, -34, 5, -6}, c.inner) end,
    }
  end,
  nose = function(D) D.blob({-5, -9.6, 0, -11, 5, -9.6, 0, -4.4}, 0xC9787CFF) end,
  fit = {head = {0, 4, 0.75}, cans = 50},
  teeth = function(D, c, p, y)
    if p.mouth_open < 0.1 then D.shape({-3.2, y + 1.5, 3.2, y + 1.5, 2.8, y + 7.5, -2.8, y + 7.5}, 0xFFFFFFFF, 0xC9B8A8FF, 0.9); D.line({0, y + 1.5, 0, y + 7}, 0xC9B8A8FF, 0.9) end
  end,
  extra = function(kit)
    local tail = kit.piece(kit.oval(15, 14), 42, 4, 8, 3.4)
    return {
      back = function(D, c, p)
        D.translate(56 + p.tail * 14, -32 + p.breath * 0.4)   -- turning a ball wouldn't show
        kit.draw(D, tail, p.puff, c.light, c.light_mark, c.light_dark)
      end,
    }
  end,
}
