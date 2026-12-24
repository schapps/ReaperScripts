-- @noindex
-- Brushed fabric, dark paws and a big soft tail. See Plush.lua.

local SOCK = 0x5B3B33FF
local function fox(id, name, fur, light, pad, sock)
  return {id = id, name = name, fur = fur, light = light, pad = pad, parts = {arms = {fur, fur, sock}, legs = {fur, sock}}}
end

return {
  name = "Plush fox",
  fluff = 0.85, curls = 0.55,
  width = 268, height = 306, ear_height = 78,
  skins = {
    fox("orange", "Orange", 0xD9824AFF, 0xFBEBD8FF, 0x8A5A4AFF, SOCK),
    fox("arctic", "Arctic", 0xDCE1E8FF, 0xFFFFFFFF, 0x8C98A8FF, 0xB4BECBFF),
    {id = "rainbow", name = "Rainbow", special = true, fur = 0xF0AE70FF, light = 0xFFF4E4FF, pad = 0x8A74BEFF, inner = 0xF8C9C4FF,
      parts = {ears = {0xE8827FFF}, head = {0xE8827FFF, 0xF0AA6CFF, 0xF3D37AFF}, body = {0xF3D37AFF, 0x96CB90FF, 0x7DB5DFFF, 0xA691D6FF},
        arms = {0xF3D37AFF, 0x96CB90FF, 0x7DB5DFFF}, legs = {0x7DB5DFFF, 0xA691D6FF}}},
  },
  head = {0, -38, 24, -36, 43, -20, 55, 8, 44, 24, 20, 37, 0, 42},
  eyes = {23, 0},
  muzzle = {15, 12, 23},
  ear_pos = {32, -26}, ear_out = 0.2,
  ear = function(piece, oval, seed, side)
    return {
      fur = piece({-17, 4, -12, -22, side * 3, -45, 12, -22, 17, 4, 0, 10}, seed, 2),
      inner = function(D, c) D.blob({-9, 0, -6, -16, side * 2, -31, 6, -16, 9, 0, 0, 4}, c.light) end,
    }
  end,
  nose = function(D) D.blob({-6, -10.6, 0, -12.4, 6, -10.6, 3, -4.6, 0, -4, -3, -4.6}, 0x33241FFF) end,
  fit = {head = {0, 2, 0.85}, cans = 56},
  extra = function(kit)
    local cheeks = {}
    for q = -1, 1, 2 do cheeks[q] = kit.piece({q * 52, 9, q * 34, 8, q * 18, 14, 0, 18, q * 2, 39, q * 19, 34, q * 42, 23}, 30 + q, 3, 8, 2) end
    local tail = kit.piece({-6, 6, 26, 2, 52, -22, 60, -54, 48, -84, 30, -72, 16, -46, -8, -22}, 40, 6)
    local tip = kit.piece({60, -54, 56, -74, 46, -88, 34, -78, 28, -64, 38, -58, 48, -62}, 41, 2, 8, 2.4)
    return {
      back = function(D, c, p)
        D.translate(36, -16)
        D.rotate(0.16 + p.head_tilt * 0.6 - p.lean * 0.6 + p.breath * 0.01 + p.tail)
        kit.draw(D, tail, p.puff, c.fur, c.mark, c.dark)
        kit.draw(D, tip, p.puff, c.light, c.light_mark, c.light_dark)
      end,
      face = function(D, c, p)
        D.translate(p.face_x * 3, p.face_y * 2)
        for q = -1, 1, 2 do kit.draw(D, cheeks[q], p.puff * 0.5, c.light, c.light_mark, c.light_dark) end
      end,
    }
  end,
}
