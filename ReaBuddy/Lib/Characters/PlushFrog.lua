-- @noindex
-- Short velvety fabric, with eyes on top and a wide stitched smile. See Plush.lua.

return {
  name = "Plush frog",
  fluff = 0.45, curls = 0.3,
  ear_height = 66,
  skins = {
    {id = "green", name = "Green", fur = 0x8DB86AFF, light = 0xEAF0C8FF, pad = 0xE9C878FF},
    {id = "moss", name = "Moss", fur = 0x6F8360FF, light = 0xD6D9B4FF, pad = 0xB98F5CFF},
    {id = "rainbow", name = "Rainbow", special = true, fur = 0xE8827FFF, light = 0xFFF4E4FF, pad = 0x8A74BEFF,
      parts = {ears = {0xE8827FFF}, head = {0xE8827FFF, 0xF0AA6CFF, 0xF3D37AFF}, body = {0xF3D37AFF, 0x96CB90FF, 0x7DB5DFFF, 0xA691D6FF},
        arms = {0xF3D37AFF, 0x96CB90FF, 0x7DB5DFFF}, legs = {0x7DB5DFFF, 0xA691D6FF}}},
  },
  head = {0, -30, 26, -30, 46, -14, 55, 6, 46, 26, 24, 37, 0, 39},
  eyes = {29, -34},
  muzzle = {38, 14, 18},
  mouth = -6, mouth_width = 2.3,
  ear_pos = {29, -33},
  ear = function(piece, oval, seed) return {fur = piece(oval(17, 17), seed, 1)} end,
  nose = function(D, c)
    for q = -1, 1, 2 do D.ellipse(q * 5, -18, 1.7, 1.3, 0x33241FFF) end
  end,
  wig_ears = false,   -- its ears are its eye bumps, and wigs go behind them
  fit = {buds = {50, 44, side = true}, cap = {-4, 5, 0.48}, head = {0, -6, 0.66}, behind = {0, -6, 0.9}, hats = {red_braids = {0, 2, 1.4, behind = true}, spiky_hair = {0, -27, 1.3, behind = true}, beret = {0, 4}, frog_hat = {0, 3}, side_cap = {0, 4, 1.25}, pirate = {0, 0, 1.25}, santa = {0, 0, 1.25}, boppers = {0, 6}, antlers = {0, 5}, bunny_ears = {0, 5}, tricorne = {0, -12}, cowboy = {0, -4}}, eyes = {29, 12}, cans = 57, cans_y = 48, cans_arch = 56, halo = 34, mask = 24},
  hands = {peer = {-33, -33, 46, -124}},
  extra = function(kit)
    return {
      face = function(D, c, p)
        -- The eye bumps grow out of the head, so cover the edge between them
        for q = -1, 1, 2 do D.ellipse(q * 29, -32, 14.5, 14.5, type(c.ears) == "number" and c.ears or c.fur) end
        for _, s in ipairs({{-44, 2, 4.4}, {-37, -7, 2.8}, {45, -2, 3.6}}) do D.ellipse(s[1], s[2], s[3], s[3] * 0.85, c.dark) end
      end,
    }
  end,
}
