-- @noindex
-- The tail is a microphone on a cable.

return {
  name = "Robot fox",
  fit = {buds = {36, -4}},   -- earbuds, in the ear
  W = 38, width = 268, height = 322,
  skins = {
    {id = "orange", name = "Orange", case = 0xF07F36FF, shade = 0xC65B1EFF, accent = 0xF6F1E6FF, glow = 0xFFE3A3FF},
    {id = "arctic", name = "Arctic", case = 0xE3E8ECFF, shade = 0xB4BEC7FF, accent = 0x6FA8DCFF, glow = 0xA9DCFFFF},
    {id = "rainbow",  name = "Rainbow",  special = true, case = 0xF1EEE8FF, accent = 0xE8625FFF, glow = 0xFFFFFFFF,
      bands = {0xE8625FFF, 0xF0964CFF, 0xF0C84AFF, 0x6DBB68FF, 0x55A0DAFF, 0x8F76CEFF}},
  },
  ear = function(D, c, p, side, turn)
    D.translate(side * 33, -36)
    D.rotate(turn * 0.5 + side * (0.05 - p.ear_perk * 0.16))
    D.shape({-21 * side, 4, side * 16, -46 - p.ear_perk * 4, side * 23, 10}, c.shade, c.shade, 6)
    D.shape({-5 * side, 0, side * 12, -28, side * 15, 4}, c.dark)
  end,
  chin = function(D, c, p, mouth)
    mouth(28.5, 8)
    D.shape({-8.5, 20, 8.5, 20, 0, 29}, c.ink)
  end,
  back = function(D, c, p, box)
    D.curve(28, -22, 62, -6, 80, -44, c.hose, 7)
    D.translate(82, -44)
    D.rotate(0.28 + p.head_tilt * 0.6 - p.lean + p.tail)
    D.blob({-15, 32, -19, 10, -19, -54, 0, -72, 19, -54, 19, 10, 15, 32, 0, 36}, 0x2F363CFF, 0x565F67FF, 1.5)
    for row = 0, 4 do
      for col = -1, 1 do D.line({col * 9 - 2, -36 + row * 11, col * 9 + 2, -31 + row * 11}, 0x6B757DFF, 2) end
    end
    D.blob({-18.5, -46, -17, -60, 0, -72.5, 17, -60, 18.5, -46, 0, -41}, c.light)
  end,
}
