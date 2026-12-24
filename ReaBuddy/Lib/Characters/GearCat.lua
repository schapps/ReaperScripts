-- @noindex
-- The ears are lamps that light up with playback, and the tail is a cable with a jack plug.

return {
  name = "Robot cat",
  fit = {buds = {40, -4}},   -- earbuds, in the ear
  W = 40, width = 274, height = 318, ear_height = 86,
  cheeks = 0xFF8FA3FF, brows = true,
  skins = {
    {id = "white", name = "White", case = 0xF4F1EAFF, shade = 0xCFCABFFF, accent = 0xF7D26BFF, glow = 0xFFF3CFFF},
    {id = "grey", name = "Grey", case = 0x9AA3ADFF, accent = 0xF0B45FFF, glow = 0xFFE0B0FF},
    {id = "rainbow",  name = "Rainbow",  special = true, case = 0xF1EEE8FF, accent = 0xF0C84AFF, glow = 0xFFFFFFFF,
      bands = {0xE8625FFF, 0xF0964CFF, 0xF0C84AFF, 0x6DBB68FF, 0x55A0DAFF, 0x8F76CEFF}},
  },
  ear = function(D, c, p, side, turn)
    D.translate(side * 38, -38)
    D.rotate(turn * 0.5 + side * (0.06 - p.ear_perk * 0.14))
    local top = -36 - p.ear_perk * 3
    if p.level > 0.03 then   -- glow around the lamp
      D.shape({-27 * side, 6, side * 8, top - 12, side * 28, 6}, D.alpha(c.accent, 0.35 * p.level), D.alpha(c.accent, 0.2 * p.level), 12)
    end
    D.shape({-19 * side, 4, side * 8, top, side * 21, 6}, c.accent, c.accent, 6)
    D.shape({-9 * side, -2, side * 7, top + 10, side * 9, -2}, D.mix(c.accent, 0xFFFFFFFF, 0.3 + 0.6 * math.min(1, p.level)))
    D.line({-23 * side, 4, side * 25, 4}, c.dark, 6)
  end,
  chin = function(D, c, p, mouth)
    for q = -1, 1, 2 do for i = 0, 1 do D.line({q * (24 - i * 4), 25 + i * 5, q * 41, 23.5 + i * 5}, c.ink, 2) end end   -- whisker slots
    mouth(27, 9)
    D.shape({-4.5, 21.5, 4.5, 21.5, 0, 27}, c.hot)
  end,
  back = function(D, c, p)
    D.translate(30, -24)
    D.rotate(p.head_tilt * 0.6 - p.lean - p.ear_perk * 0.05 + p.tail)
    D.curve(0, 0, 50, 22, 50, -26, c.hose, 7)
    D.translate(50, -26)
    D.shape({-8, 4, -8, -20, 8, -20, 8, 4}, c.dark, c.dark, 3)
    for i = 0, 2 do D.line({-5, -3 - i * 5, 5, -3 - i * 5}, 0x565F67FF, 2) end
    D.shape({-5, -21, -5, -37, 5, -37, 5, -21}, c.accent)
    D.line({-5, -28, 5, -28}, c.dark, 2.4); D.line({-5, -35, 5, -35}, c.dark, 2.4)
    D.blob({-5, -38, -4, -46, 0, -51, 4, -46, 5, -38, 0, -37}, c.accent)
  end,
}
