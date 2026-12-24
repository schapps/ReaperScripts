-- @noindex
-- A beagle whose hanging ears are level meters. The tail is an antenna that wags.

return {
  name = "Robot beagle",
  fit = {buds = {54, 16}, ear_cans = false},   -- earbuds in the ear, headphones over the floppy ears
  W = 46, width = 274, height = 306,
  skins = {
    {id = "tricolor", name = "Tricolor", case = 0xC98A50FF, body = 0xF0E9DBFF, ear = 0x7B4A30FF, accent = 0x7B4A30FF, glow = 0xFFE7B8FF},
    {id = "lemon", name = "Lemon", case = 0xEACB92FF, body = 0xF8F2E4FF, ear = 0xC9995AFF, accent = 0xC9995AFF, glow = 0xFFF0C4FF},
    {id = "rainbow",  name = "Rainbow",  special = true, case = 0xF1EEE8FF, ear = 0x8F76CEFF, accent = 0xF0964CFF, glow = 0xFFFFFFFF,
      bands = {0xE8625FFF, 0xF0964CFF, 0xF0C84AFF, 0x6DBB68FF, 0x55A0DAFF, 0x8F76CEFF}},
  },
  ear = function(D, c, p, side, turn)
    D.translate(side * 55, -32)
    D.rotate(turn * 0.6 - side * (0.16 + math.max(-0.1, p.ear_perk) * 0.6 + p.level * 0.12))
    D.blob({-side * 10, -8, side * 8, -10, side * 19, 4, side * 23, 40, side * 17, 62, side * 3, 64, -side * 7, 48, -side * 8, 16}, c.ear, D.mix(c.ear, 0x1A1418FF, 0.35), 2)
    -- Fills from the bottom up
    D.translate(side * 8, 10)
    D.shape({-7, -3, 7, -3, 7, 44, -7, 44}, c.dark, c.dark, 3)
    local v = p.level > 0.03 and p.level or 0.25 + p.breath * 0.08
    local lit = math.floor(v * 7 + (side < 0 and 0.3 or 0.6))
    for i = 0, 6 do
      local y = 38 - i * 6.4
      D.shape({-5, y, 5, y, 5, y + 4, -5, y + 4}, i < lit and (i > 5 and c.hot or c.glow) or 0xFFFFFF1E)
    end
  end,
  chin = function(D, c, p, mouth)
    D.blob({-28, 21, 0, 19.5, 28, 21, 26, 33, 0, 38, -26, 33}, c.light)   -- white muzzle
    D.shape({-6, -43.5, 6, -43.5, 5, -34, -5, -34}, c.light)               -- and blaze
    mouth(29.5, 9, c.dark)
    D.blob({-7.5, 20.5, 0, 19, 7.5, 20.5, 5.5, 25.5, 0, 27.5, -5.5, 25.5}, c.dark)
    D.ellipse(-3, 22, 2.4, 1.2, 0xFFFFFF80)
  end,
  back = function(D, c, p)
    D.translate(38, -30)
    D.rotate(0.5 + p.head_tilt * 0.6 - p.lean + (p.smile - 0.5) * 0.5 + p.ear_l * 0.5 + p.tail)
    D.line({0, 4, 0, -30}, c.hose, 7)
    D.line({0, -28, 0, -54}, c.rib, 4.4)
    D.ellipse(0, -30, 5.5, 4, c.dark)
    D.ellipse(0, -58, 8, 8, c.light, c.dark, 2)
  end,
}
