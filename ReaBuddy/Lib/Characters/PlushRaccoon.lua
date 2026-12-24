-- @noindex
-- A felt mask and a fat ringed tail. See Plush.lua.

local function raccoon(id, name, fur, light, pad, mask)
  return {id = id, name = name, fur = fur, light = light, pad = pad, mask = mask,
    parts = {ears = {light}, arms = {fur, fur, mask}, legs = {fur, mask}}}
end

return {
  name = "Plush raccoon",
  fluff = 1, curls = 0.6,
  width = 284, height = 300, ear_height = 66,
  skins = {
    raccoon("grey", "Grey", 0x9D9BA3FF, 0xF3F1EDFF, 0x8B8490FF, 0x554F5BFF),
    raccoon("brown", "Brown", 0xAB9079FF, 0xF6EDE0FF, 0x9A7C6AFF, 0x644C41FF),
    {id = "rainbow", name = "Rainbow", special = true, fur = 0xF0AE70FF, light = 0xFFF4E4FF, pad = 0x8A74BEFF, inner = 0xF8C9C4FF, mask = 0x6F5C96FF,
      parts = {ears = {0xE8827FFF}, head = {0xE8827FFF, 0xF0AA6CFF, 0xF3D37AFF}, body = {0xF3D37AFF, 0x96CB90FF, 0x7DB5DFFF, 0xA691D6FF},
        arms = {0xF3D37AFF, 0x96CB90FF, 0x7DB5DFFF}, legs = {0x7DB5DFFF, 0xA691D6FF}}},
  },
  head = {0, -38, 25, -36, 46, -19, 55, 7, 46, 27, 24, 38, 0, 41},
  eyes = {23, 0}, masked = true,
  muzzle = {17, 12.5, 21},
  ear_pos = {37, -28}, ear_out = 0.22,
  ear = function(piece, oval, seed, side)
    return {
      fur = piece({-16, 8, -16, -10, -8, -25, 8, -25, 16, -10, 16, 8, 0, 11}, seed, 1),
      inner = function(D, c) D.blob({-9, 4, -9, -8, -4, -17, 4, -17, 9, -8, 9, 4, 0, 6}, c.mask) end,
    }
  end,
  nose = function(D) D.blob({-7, -10.6, 0, -12.6, 7, -10.6, 3.6, -4.6, 0, -4, -3.6, -4.6}, 0x2B2228FF) end,
  fit = {head = {0, 2, 0.85}, cans = 56},
  extra = function(kit)
    local brows, patch = {}, {}
    for q = -1, 1, 2 do
      brows[q] = kit.piece({q * 8, -8, q * 12, -20, q * 28, -25, q * 43, -17, q * 49, -3, q * 30, -8}, 30 + q, 0, 9, 1.5)
      patch[q] = kit.piece({q * 4, 4, q * 11, -10, q * 25, -14, q * 39, -9, q * 49, 6, q * 48, 14, q * 34, 18, q * 18, 16, q * 8, 14}, 34 + q, 1, 10, 1.3)
    end
    local stripe = kit.piece({-5, -35, 5, -35, 6, -18, 4, -2, -4, -2, -6, -18}, 37, 0, 10, 1.2)
    local tail = kit.piece({-6, 10, 10, -14, 22, -28, 26, -52, 34, -74, 52, -84, 70, -72, 75, -46, 66, -14, 44, 8, 16, 16}, 40, 4, 14, 3)
    local rings
    return {
      back = function(D, c, p)
        D.translate(34, -16)
        D.rotate(0.1 + p.head_tilt * 0.6 - p.lean * 0.6 + p.breath * 0.01 + p.tail)
        if not rings or rings.c ~= c then rings = {c = c, c.mask, c.fur, c.mask, c.fur, c.mask, c.fur} end
        kit.draw(D, tail, p.puff, rings, c.mark, c.dark)
      end,
      face = function(D, c, p)
        D.translate(p.face_x * 4, p.face_y * 2.6)
        kit.draw(D, stripe, p.puff * 0.5, c.mask, c.mask, c.mask)
        for q = -1, 1, 2 do
          kit.draw(D, brows[q], p.puff * 0.5, c.light, c.light_mark, c.light_dark)
          kit.draw(D, patch[q], p.puff * 0.5, c.mask, D.mix(c.mask, 0xFFF6EAFF, 0.15), D.mix(c.mask, 0x2A1A22FF, 0.2))
        end
      end,
    }
  end,
}
