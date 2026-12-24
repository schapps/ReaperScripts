-- @noindex
-- Fluffy, with felt face markings, dark limbs and a big ringed tail. See Plush.lua.

local function panda(id, name, fur, light, pad, dark)
  return {id = id, name = name, fur = fur, light = light, pad = pad, tummy = dark,
    parts = {ears = {light}, arms = {fur, dark, dark}, legs = {dark}}}
end

return {
  name = "Plush red panda",
  fluff = 1.1, curls = 0.6,
  width = 276, height = 306, ear_height = 72,
  skins = {
    panda("russet", "Russet", 0xC0623AFF, 0xFBEFDFFF, 0x8F5F52FF, 0x5A3731FF),
    panda("golden", "Golden", 0xD69A58FF, 0xFFF8EAFF, 0xB58763FF, 0x7F583DFF),
    {id = "rainbow", name = "Rainbow", special = true, fur = 0xF0AE70FF, light = 0xFFF4E4FF, pad = 0x8A74BEFF, inner = 0xF8C9C4FF,
      parts = {ears = {0xE8827FFF}, head = {0xE8827FFF, 0xF0AA6CFF, 0xF3D37AFF}, body = {0xF3D37AFF, 0x96CB90FF, 0x7DB5DFFF, 0xA691D6FF},
        arms = {0xF3D37AFF, 0x96CB90FF, 0x7DB5DFFF}, legs = {0x7DB5DFFF, 0xA691D6FF}}},
  },
  head = {0, -38, 25, -36, 45, -20, 54, 6, 46, 26, 24, 38, 0, 41},
  eyes = {23, -1},
  muzzle = {17, 12.5, 20},
  ear_pos = {37, -26}, ear_out = 0.25,
  ear = function(piece, oval, seed, side)
    return {
      fur = piece({-17, 6, -16, -14, side * 2 - 6, -31, side * 2 + 6, -31, 16, -14, 17, 6, 0, 10}, seed, 2),
      inner = function(D, c) D.blob({-9, 2, -8, -10, side, -21, 8, -10, 9, 2, 0, 5}, c.tummy) end,
    }
  end,
  nose = function(D) D.blob({-7, -10.6, 0, -12.6, 7, -10.6, 3.6, -4.6, 0, -4, -3.6, -4.6}, 0x33241FFF) end,
  fit = {head = {0, 2, 0.85}, cans = 56},
  extra = function(kit)
    local brows, cheeks = {}, {}
    for q = -1, 1, 2 do
      brows[q] = kit.piece({q * 12, -15, q * 18, -25, q * 30, -25, q * 35, -16, q * 24, -13}, 30 + q, 0, 7, 1.6)
      cheeks[q] = kit.piece({q * 36, 3, q * 47, 0, q * 51, 12, q * 43, 25, q * 32, 28, q * 35, 14}, 34 + q, 1, 7, 1.6)
    end
    local tail = kit.piece({-6, 8, 8, -12, 24, -22, 30, -48, 36, -76, 52, -88, 68, -76, 72, -48, 64, -16, 44, 6, 16, 14}, 40, 5, 12, 3)
    local rings
    return {
      back = function(D, c, p)
        D.translate(32, -16)
        D.rotate(0.1 + p.head_tilt * 0.6 - p.lean * 0.6 + p.breath * 0.01 + p.tail)
        if not rings or rings.c ~= c then
          local pale = c.ring or D.mix(c.fur, c.light, 0.6)
          rings = {c = c, c.tummy, pale, c.fur, pale, c.fur, pale, c.fur}
        end
        kit.draw(D, tail, p.puff, rings, c.mark, c.dark)
      end,
      face = function(D, c, p)
        D.translate(p.face_x * 3, p.face_y * 2)
        for q = -1, 1, 2 do
          kit.draw(D, brows[q], p.puff * 0.5, c.light, c.light_mark, c.light_dark)
          kit.draw(D, cheeks[q], p.puff * 0.5, c.light, c.light_mark, c.light_dark)
          D.curve(q * 26, 9, q * 30, 20, q * 25, 31, D.alpha(0x5A3731FF, 0.6), 6.5)   -- streaks under the eyes
        end
      end,
    }
  end,
}
