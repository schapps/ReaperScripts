-- @noindex
-- Fin antenna, gill vents and a toothy grille.

return {
  name = "Robot shark",
  W = 46, fit = {head = {0, 0, 0.95}}, height = 318, width = 264,
  skins = {
    {id = "blue",   name = "Blue",   case = 0x6C9CC0FF, shade = 0x4A7596FF, accent = 0xF0656AFF, glow = 0x9BF0FFFF},
    {id = "hammer", name = "Slate",  case = 0x9AA6AEFF, shade = 0x73808AFF, accent = 0xF3C14BFF, glow = 0xFFE3A3FF},
    {id = "rainbow",  name = "Rainbow",  special = true, case = 0xF1EEE8FF, accent = 0x55A0DAFF, glow = 0xFFFFFFFF,
      bands = {0xE8625FFF, 0xF0964CFF, 0xF0C84AFF, 0x6DBB68FF, 0x55A0DAFF, 0x8F76CEFF}},
  },
  ear_height = 84,
  ear = function(D, c, p, side, turn)
    for i = 0, 2 do D.line({side * 54.5, -8 + i * 8, side * 58, -11 + i * 8}, c.dark, 2.4) end
    if side < 0 and not c.hat then   -- one fin in the middle, leaning as it moves
      D.translate(4, -38)
      D.rotate((p.ear_l + p.ear_r) * 0.3 - p.ear_perk * 0.08)
      D.blob({-24, 4, -14, -16, 10, -44 - p.ear_perk * 4, 14, -40 - p.ear_perk * 4, 12, -18, 22, 4}, c.shade, c.shade, 2)
      D.line({4, -8, 9, -30}, 0xFFFFFF40, 3)
      D.ellipse(12, -43 - p.ear_perk * 4, 4, 4, p.level > 0.75 and c.hot or c.accent)
    end
  end,
  chin = function(D, c, p)
    local up, low = p.smile * 2, 32 + p.mouth_open * 7
    D.shape({-35, 23 - up, -18, 23, 18, 23, 35, 23 - up, 30, low - up, 16, low + 1, -16, low + 1, -30, low - up}, c.dark)
    for i = 0, 6 do
      local x = -31 + i * 9
      local y = math.abs(i - 3) == 3 and 23 - up * 0.6 or 23
      D.shape({x, y, x + 9, y, x + 4.5, y + 7.5}, c.light)
    end
  end,
  back = function(D, c, p)
    D.translate(42, -26)
    D.rotate(p.head_tilt * 0.8 - p.lean + p.tail)
    D.blob({-4, -8, 26, -12, 46, -44, 58, -50, 54, -18, 62, 10, 50, 14, 30, 4, -4, 10}, c.shade)
  end,
}
