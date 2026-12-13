-- @noindex
-- See RoundBody.lua for what goes where.

return {
  name = "Beaver",
  skins = {
    {id = "chestnut", name = "Chestnut", fur = 0x9A6544FF, light = 0xE6C39CFF, tail = 0x6E4A3CFF},
    {id = "honey", name = "Honey", fur = 0xCB9C5DFF, light = 0xF6E2BBFF, tail = 0x8C6747FF},
    {id = "rainbow", name = "Rainbow", special = true, fur = 0xF0AA6CFF, light = 0xFFF4E4FF, line = 0x6A4660FF, inner = 0xFBDCD8FF,
      ears = 0xE8827FFF, head = 0xF0AA6CFF, arms = 0xF3D37AFF, body = 0x96CB90FF, feet = 0x7DB5DFFF, tail = 0xA691D6FF},
  },
  -- Low, chubby cheeks
  head = {0, -50, 34, -44, 54, -16, 64, 18, 44, 43, 0, 50, -44, 43, -64, 18, -54, -16, -34, -44},
  ear = function(D, c, side)
    D.ellipse(0, -5, 13, 12.5, c.ears, c.line, 2.6)
    D.ellipse(-side, -3.5, 7, 6.5, c.inner)
  end,
  ear_pos = {43, -36}, ear_angle = 0.8, ear_hit = {49, -42, 15, 15},
  muzzle = {29, 17}, mouth = 4, mouth_width = 1.25,
  nose = function(D, c)
    D.blob({-10, -4.5, 0, -7, 10, -4.5, 10, 1, 4, 5, -4, 5, -10, 1}, 0x3A2620FF)
    D.ellipse(-3, -3.2, 3, 1.4, 0xFFFFFF90)
  end,
  teeth = function(D, c, open)
    D.shape({-7.5, -1, 7.5, -1, 7, 11, 5.5, 12.5, -5.5, 12.5, -7, 11}, 0xFFFDF2FF, c.line, 1.8)
    D.line({0, 0, 0, 12}, c.line, 1.5)
  end,
  tail = function(D, c)   -- a paddle, crosshatched
    D.rotate(0.62)
    D.blob({-9, 4, -13, -18, -21, -42, -15, -66, 0, -73, 15, -66, 21, -42, 13, -18, 9, 4}, c.tail, c.line, 2.6)
    local mark = D.alpha(c.line, 0.55)
    for i = 0, 3 do
      local y, w = -24 - i * 11, ({12, 15, 15, 9})[i + 1]
      D.line({-w, y + 4, w, y - 8}, mark, 1.8)
      D.line({-w, y - 8, w, y + 4}, mark, 1.8)
    end
  end,
  tail_pos = {30, -12},
  width = 256, top = -184,
}
