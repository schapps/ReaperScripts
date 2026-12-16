-- @noindex
-- The ears are faders; they ride up when it perks up or hears something.

return {
  name = "Robot rabbit",
  fit = {buds = {27, -8}},   -- earbuds, in the ear
  W = 42, height = 350, width = 296, ear_height = 112,
  skins = {
    {id = "teal",  name = "Teal",  case = 0x4FA79BFF, shade = 0x37827AFF, accent = 0xF3C35BFF, glow = 0xFFB8CEFF},
    {id = "cream", name = "Cream", case = 0xE9DFCBFF, shade = 0xC6B99EFF, accent = 0xE58E8CFF, glow = 0xFFC9D6FF},
    {id = "rainbow",  name = "Rainbow",  special = true, case = 0xF1EEE8FF, accent = 0x55A0DAFF, glow = 0xFFFFFFFF,
      bands = {0xE8625FFF, 0xF0964CFF, 0xF0C84AFF, 0x6DBB68FF, 0x55A0DAFF, 0x8F76CEFF}},
  },
  ear = function(D, c, p, side, turn, knob, box)
    D.translate(side * 27, -40)
    D.rotate(side * (0.12 - p.ear_perk * 0.08) + turn * 0.4 + (p.ear_perk < 0 and side * -p.ear_perk * 0.5 or 0))
    D.blob({-13, 8, -13, -66, 0, -78, 13, -66, 13, 8}, c.shade)
    D.blob({-12, 4, -12, -66, 0, -77, 12, -66, 12, 4}, c.case)
    D.line({0, -62, 0, -10}, c.dark, 5)
    local v = math.max(0, math.min(1, (side < 0 and 0.72 or 0.4) + p.ear_perk * 0.25 + p.level * 0.35 - p.puff * 0.1))
    D.translate(0, -14 - v * 44)
    D.shape({-9, -6, 9, -6, 9, 7, -9, 7}, c.accent, c.dark, 2.2)
    D.line({-6, 0.5, 6, 0.5}, c.dark, 2)
  end,
  chin = function(D, c, p, mouth)
    mouth(27, 9)
    local y = 29 + p.mouth_open * 2
    for side = -1, 1, 2 do D.shape({side * 0.6, y, side * 5.5, y, side * 5.5, y + 9, side * 0.6, y + 9}, c.light, c.dark, 1) end
    D.shape({-5, 20.5, 5, 20.5, 3.5, 26, -3.5, 26}, c.ink)
  end,
}
