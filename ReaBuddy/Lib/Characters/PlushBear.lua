-- @noindex
-- c = the plush palette: fur, mark, dark, edge, light, pad... (see colors in Plush.lua)

return {
  name = "Plush bear",
  -- fur, light (tummy and muzzle), pad (paw pads), inner (inner ears, if not like the pads),
  -- parts (see Plush.lua). special: earned through friendship, once that exists.
  skins = {
    {id = "brown", name = "Brown", fur = 0xB88860FF, light = 0xE2C6A4FF, pad = 0x8F6448FF},
    {id = "grey",  name = "Grey",  fur = 0x9A9BA3FF, light = 0xDEDCDDFF, pad = 0x6A6872FF},
    {id = "rainbow", name = "Rainbow", special = true,
      fur = 0xF0AE70FF, light = 0xFFF4E4FF, pad = 0x8A74BEFF, inner = 0xF8C9C4FF,
      parts = {
        ears = {0xE8827FFF},
        head = {0xE8827FFF, 0xF0AA6CFF, 0xF3D37AFF},
        body = {0xF3D37AFF, 0x96CB90FF, 0x7DB5DFFF, 0xA691D6FF},
        arms = {0xF3D37AFF, 0x96CB90FF, 0x7DB5DFFF},
        legs = {0x7DB5DFFF, 0xA691D6FF},
      }},
  },
  -- Right half of the head, top to chin, around the head's center; mirrored for the left
  head = {0, -41, 24, -38, 44, -20, 50, 4, 43, 27, 22, 39, 0, 41},
  eyes = {24, 3},            -- distance from the middle, height
  muzzle = {19, 15, 19},     -- width, height, and how far below the head's center
  ear_pos = {40, -32},
  ear = function(piece, oval, seed)
    return {
      fur = piece(oval(15, 14.5), seed, 4),
      inner = function(D, c) D.ellipse(0, 2, 8.4, 8, c.inner) end,
    }
  end,
  nose = function(D, c)      -- around the muzzle's center
    D.blob({-7.4, -11.6, 0, -13.6, 7.4, -11.6, 3.7, -4.8, 0, -4.2, -3.7, -4.8}, 0x33241FFF)
    D.line({-4.4, -10.8, 4.4, -10.8}, 0x6F625EFF, 0.9)
    D.line({-3.2, -8.4, 3.2, -8.4}, 0x6F625EFF, 0.9)
  end,
}
