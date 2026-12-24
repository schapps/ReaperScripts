-- @noindex
-- Dressed for a premiere. The dome on its head is a needle meter, and the beak is a real one
-- in front of the screen.

local SIDE = {25, -81, 33, -81, 44, -72, 44, -27, 34, -18, 25, -18, 35, -36, 35, -60}   -- the right one

return {
  name = "Robot penguin",
  W = 44, height = 302, accent_feet = true,
  skins = {
    {id = "classic", name = "Classic", case = 0x46526AFF, shade = 0x2F394CFF, body = 0xF2EFE8FF, accent = 0xF79A3AFF, glow = 0xD8F0FFFF},
    {id = "blue", name = "Blue", case = 0x5C93C9FF, shade = 0x3F6E9EFF, body = 0xF4F4F0FF, accent = 0xF58B74FF, glow = 0xC8F4FFFF},
    {id = "rainbow",  name = "Rainbow",  special = true, case = 0xF1EEE8FF, accent = 0xF0964CFF, glow = 0xFFFFFFFF,
      bands = {0xE8625FFF, 0xF0964CFF, 0xF0C84AFF, 0x6DBB68FF, 0x55A0DAFF, 0x8F76CEFF}},
  },
  ear_height = 72,
  ear = function(D, c, p, side, turn)
    if side > 0 or c.hat then return end   -- one dome, in the middle
    local y = -42 - p.ear_perk * 4
    D.ellipse(0, y, 27, 26, c.shade)
    D.ellipse(0, y, 23, 22, 0xFFF4D6FF)
    for i = 0, 4 do
      local a = -2.5 + i * 0.465
      D.line({math.cos(a) * 15, y + math.sin(a) * 15, math.cos(a) * 19, y + math.sin(a) * 19}, i > 2 and c.hot or c.dark, 1.8)
    end
    local a = -2.5 + math.max(0, math.min(1.1, 0.25 + p.level * 0.8 + p.ear_perk * 0.2 + (p.ear_l + p.ear_r) * 0.4 + p.breath * 0.02)) * 1.86
    D.line({0, y, math.cos(a) * 18, y + math.sin(a) * 18}, c.dark, 2.2)
  end,
  chin = function(D, c, p)
    for q = -1, 1, 2 do   -- the yellow patches beside its face
      D.push(); D.scale(q, 1)   -- mirrored, so it stays clockwise
      D.blob({51, -14, 57, -10, 57, 8, 52, 20, 50.5, 4}, D.mix(c.accent, 0xFFE27AFF, 0.6))
      D.pop()
    end
    D.shape({-22, 21, 22, 21, 17, 35, -17, 35}, c.light)
    local open, smile = p.mouth_open, p.smile   -- the beak
    D.translate(0, 25)
    local low = D.mix(c.accent, 0x2A2430FF, 0.25)
    if open > 0.08 then D.blob({-9, 0, 9, 0, 5, 4 + open * 8, 0, 6 + open * 9, -5, 4 + open * 8}, low) end
    D.blob({-13, -1, -6, -7, 0, -8.5, 6, -7, 13, -1, 5, 4, 0, 6, -5, 4}, c.accent)
    if open <= 0.08 then D.curve(-10, -1 - smile * 0.5, 0, 2 + smile * 2, 10, -1 - smile * 0.5, low, 2) end
    D.ellipse(-3, -5, 2.6, 1.2, 0xFFFFFF80)
  end,
  panel = function(D, c, p, knob, meter, grille)
    for q = -1, 1, 2 do   -- tailcoat
      D.push(); D.scale(q, 1)
      D.shape(SIDE, c.case, nil, nil, true)
      D.pop()
    end
    meter(D, c, p, -23, -73)
    knob(D, 20, -68, 6, 0.2 + p.level * 0.7)
    grille(D, c, 5)
  end,
  back = function(D, c, p)
    D.translate(36, -24)
    D.rotate(p.head_tilt * 0.5 - p.lean * 0.5 + p.tail)
    D.blob({-6, -10, 14, -8, 28, -10, 22, 5, 6, 11, -6, 8}, c.shade)
  end,
}
