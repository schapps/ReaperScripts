-- @noindex
-- Short velvet, with three felt gills on each side and a finned tail. See Plush.lua.

local function axolotl(id, name, fur, light, gill)
  return {id = id, name = name, fur = fur, light = light, pad = gill, parts = {ears = {gill}}}
end

return {
  name = "Plush axolotl",
  fluff = 0.55, curls = 0.35,
  width = 292, ear_height = 60,
  skins = {
    axolotl("pink", "Pink", 0xF3BECCFF, 0xFDEBEEFF, 0xDC7089FF),
    axolotl("golden", "Golden", 0xEFD08AFF, 0xFBF1D4FF, 0xE29258FF),
    axolotl("wild", "Wild", 0x858F73FF, 0xD3D6BBFF, 0x9F6478FF),
    {id = "rainbow", name = "Rainbow", special = true, fur = 0xF0AE70FF, light = 0xFFF4E4FF, pad = 0x8A74BEFF, inner = 0xF8C9C4FF,
      parts = {ears = {0xE8827FFF}, head = {0xE8827FFF, 0xF0AA6CFF, 0xF3D37AFF}, body = {0xF3D37AFF, 0x96CB90FF, 0x7DB5DFFF, 0xA691D6FF},
        arms = {0xF3D37AFF, 0x96CB90FF, 0x7DB5DFFF}, legs = {0x7DB5DFFF, 0xA691D6FF}}},
  },
  head = {0, -35, 28, -33, 49, -15, 55, 6, 45, 27, 24, 37, 0, 39},
  eyes = {29, -2},
  muzzle = {30, 11, 17},
  mouth = -8, mouth_width = 1.5,
  ear_pos = {43, -8}, ear_out = 0.06, ear_lift = 0.2, ear_swing = 0.24, pad_ears = true,
  ear = function(piece, oval, seed, side)   -- all three gills in one piece
    local gills = {-14, -12, -8, -30, 3, -47, 12, -44, 8, -24, 24, -31, 42, -32, 43, -22, 25, -9, 38, 0, 45, 11, 38, 17, 20, 10, 2, 18, -14, 12}
    for i = 1, #gills, 2 do gills[i] = gills[i] * side end
    return {
      fur = piece(gills, seed, 0, 6, 2.4),
      inner = function(D, c)   -- stitched down the middle
        for _, g in ipairs({{0, -16, 5, -38}, {12, -16, 35, -26}, {14, 2, 34, 10}}) do
          D.line({g[1] * side, g[2], g[3] * side, g[4]}, D.mix(c.pad, 0xFFFFFFFF, 0.45), 2.4)
        end
      end,
    }
  end,
  nose = function(D) for q = -1, 1, 2 do D.ellipse(q * 4, -14, 1.5, 1.2, 0x33241FFF) end end,
  fit = {cans = 57, head = {0, 3, 0.95}},
  extra = function(kit)
    local fin = kit.piece({-6, -10, 16, -20, 34, -44, 50, -70, 64, -50, 60, -16, 40, 8, 14, 14, -6, 12}, 40, 0, 8, 2.4)
    local tail = kit.piece({-6, -4, 18, -8, 34, -24, 48, -50, 54, -34, 46, -10, 28, 6, -6, 8}, 41, 2, 8, 2)
    return {
      back = function(D, c, p)
        D.translate(38, -16)
        D.rotate(p.head_tilt * 0.6 - p.lean * 0.6 + p.breath * 0.01 + p.tail)
        kit.draw(D, fin, p.puff, c.pad, c.mark, c.dark)
        kit.draw(D, tail, p.puff, c.fur, c.mark, c.dark)
      end,
      face = function(D, c, p)
        D.translate(p.face_x * 5, p.face_y * 3)
        for q = -1, 1, 2 do
          for _, s in ipairs({{38, -17, 2.2}, {44, -10, 1.7}, {32, -22, 1.6}}) do D.ellipse(q * s[1], s[2], s[3], s[3], D.alpha(c.pad, 0.55)) end
        end
      end,
    }
  end,
}
