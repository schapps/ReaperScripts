-- @noindex
-- ear(D, c, p, side, turn, knob, box) and chin(D, c, p) draw around the head's center.

return {
  name = "Robot bear",
  fit = {buds = {43, 6}},   -- earbuds, in the ear
  W = 52,
  skins = {
    {id = "ivory",    name = "Ivory",    case = 0xDDD8CCFF, accent = 0xF0642FFF, glow = 0x8FF3E8FF},
    {id = "graphite", name = "Graphite", case = 0x6F7A84FF, accent = 0xF3C14BFF, glow = 0xFFD98AFF},
    {id = "rainbow",  name = "Rainbow",  special = true, case = 0xF1EEE8FF, accent = 0xA691D6FF, glow = 0xFFFFFFFF,
      bands = {0xE8625FFF, 0xF0964CFF, 0xF0C84AFF, 0x6DBB68FF, 0x55A0DAFF, 0x8F76CEFF}},
  },
  ear = function(D, c, p, side, turn, knob)   -- knobs that turn as it listens
    local x, y = side * 43, -40 - p.ear_perk * 4
    D.ellipse(x, y, 19, 19, c.dark)
    knob(D, x, y - 1, 15.5, 0.5 + side * 0.12 + turn * 0.6 + p.ear_perk * 0.25, c.accent)
  end,
  chin = function(D, c, p, mouth)
    mouth(30, 8.5)
    D.ellipse(0, 22.5, 7.5, 4.2, c.ink)
  end,
}
