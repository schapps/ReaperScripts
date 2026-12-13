-- @noindex
-- The bulging eyes are needle meters, and the wide mouth is a speaker slot.

return {
  name = "Robot frog",
  W = 46, height = 304,
  skins = {
    {id = "green", name = "Green", case = 0x86BF5AFF, shade = 0x629640FF, accent = 0xF3C14BFF, glow = 0xD9FF9BFF},
    {id = "brown", name = "Brown", case = 0xA98B62FF, shade = 0x836944FF, accent = 0x9CC46BFF, glow = 0xFFE3A3FF},
    {id = "rainbow",  name = "Rainbow",  special = true, case = 0xF1EEE8FF, accent = 0x6DBB68FF, glow = 0xFFFFFFFF,
      bands = {0xE8625FFF, 0xF0964CFF, 0xF0C84AFF, 0x6DBB68FF, 0x55A0DAFF, 0x8F76CEFF}},
  },
  ear = function(D, c, p, side, turn)
    local x, y = side * 34, -42 - p.ear_perk * 4
    D.ellipse(x, y, 24, 24, c.shade)
    D.ellipse(x, y - 1, 22.5, 22.5, c.case)
    D.ellipse(x, y - 2, 17, 17, c.dark)
    D.ellipse(x, y - 2, 15, 15, 0xFFF4D6FF)
    -- Scale and needle
    for i = 0, 4 do
      local a = -2.5 + i * 0.47
      D.line({x + math.cos(a) * 10, y + 3 + math.sin(a) * 10, x + math.cos(a) * 13, y + 3 + math.sin(a) * 13}, i > 2 and c.hot or c.dark, 1.6)
    end
    local a = -2.5 + math.max(0, math.min(1.1, 0.25 + p.level * 0.8 + p.ear_perk * 0.2 + turn * 0.5 + p.breath * 0.02)) * 1.88
    D.line({x, y + 5, x + math.cos(a) * 13, y + 5 + math.sin(a) * 13}, c.dark, 2)
    D.ellipse(x, y + 5, 3, 3, c.dark)
  end,
  chin = function(D, c, p)
    D.curve(-40, 27, 0, 36 + p.smile * 3, 40, 27, c.dark, 3.6)
    D.ellipse(-5, 27.5, 1.6, 1.3, c.dark)
    D.ellipse(5, 27.5, 1.6, 1.3, c.dark)
  end,
}
