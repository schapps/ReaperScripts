-- @noindex
-- A beagle with long velvety ears. See Plush.lua.

local function beagle(id, name, fur, light, pad, ears, saddle)
  return {id = id, name = name, fur = fur, light = light, pad = pad,
    parts = {ears = {ears}, body = {saddle}, arms = {fur, fur, light}, legs = {fur, light}}}
end

return {
  name = "Plush beagle",
  fluff = 0.7, curls = 0.4,
  width = 272, ear_height = 46,
  skins = {
    beagle("tricolor", "Tricolor", 0xBE824BFF, 0xFBF4E9FF, 0x8A5A4AFF, 0x85502FFF, 0x6A544BFF),
    beagle("lemon", "Lemon", 0xE4C08AFF, 0xFFFCF4FF, 0xC99A72FF, 0xD3A162FF, 0xEBD3A8FF),
    {id = "rainbow", name = "Rainbow", special = true, fur = 0xF0AE70FF, light = 0xFFF4E4FF, pad = 0x8A74BEFF, inner = 0xF8C9C4FF,
      parts = {ears = {0xE8827FFF}, head = {0xE8827FFF, 0xF0AA6CFF, 0xF3D37AFF}, body = {0xF3D37AFF, 0x96CB90FF, 0x7DB5DFFF, 0xA691D6FF},
        arms = {0xF3D37AFF, 0x96CB90FF, 0x7DB5DFFF}, legs = {0x7DB5DFFF, 0xA691D6FF}}},
  },
  head = {0, -41, 24, -38, 42, -18, 46, 8, 38, 28, 22, 38, 0, 41},
  eyes = {21, -2},
  muzzle = {20, 15, 19},
  ear_pos = {36, -26}, ear_out = 0, ear_swing = 0.1, ear_lift = 0.6, ears_front = true, dark_ears = true,
  ear = function(piece, oval, seed, side)
    return {fur = piece({-side * 9, -2, side * 4, -8, side * 16, 4, side * 23, 30, side * 17, 52, side * 4, 56, -side * 6, 40, -side * 4, 16}, seed, 3)}
  end,
  nose = function(D)
    D.blob({-7.5, -11.4, 0, -13.4, 7.5, -11.4, 6, -6, 0, -4, -6, -6}, 0x2B1F1FFF)
    D.ellipse(-2.4, -10.4, 2.2, 1.1, 0xFFFFFF70)
  end,
  fit = {cans = 56, ear_cans = false},   -- headphones over the floppy ears
  extra = function(kit)
    local blaze = kit.piece({-4, -37, 4, -37, 6, -18, 7, -2, 17, 12, -17, 12, -7, -2, -6, -18}, 31, 2, 8, 1.8)
    local tail = kit.piece({-6, 8, 20, 4, 40, -14, 48, -44, 44, -56, 35, -54, 30, -34, 16, -16, -6, -10}, 43, 3)
    local tip = kit.piece({49, -40, 47, -56, 41, -65, 33, -57, 31, -42, 40, -38}, 44, 1, 8, 2.4)
    return {
      back = function(D, c, p)
        D.translate(38, -18)
        D.rotate(p.head_tilt * 0.6 - p.lean * 0.6 + (p.smile - 0.5) * 0.3 + p.tail)
        kit.draw(D, tail, p.puff, c.fur, c.mark, c.dark)
        kit.draw(D, tip, p.puff, c.light, c.light_mark, c.light_dark)
      end,
      face = function(D, c, p)
        D.translate(p.face_x * 4, p.face_y * 2)
        kit.draw(D, blaze, p.puff * 0.5, c.light, c.light_mark, c.light_dark)
      end,
    }
  end,
}
