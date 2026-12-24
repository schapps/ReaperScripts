-- @noindex
-- The snout is a pair of input jacks, and the curly tail is a coiled cable.

local COIL = {}   -- from the body to the plug
for i = 0, 64 do
  local t = i / 64
  local a = t * 9.5 * math.pi
  COIL[#COIL + 1] = t * 38 + 8.5 * math.sin(a)
  COIL[#COIL + 1] = -t * 30 - 8.5 + 8.5 * math.cos(a)
end
local PX, PY = COIL[#COIL - 1], COIL[#COIL]

return {
  name = "Robot pig",
  fit = {buds = {44, 0}},   -- earbuds, in the ear
  W = 52, width = 284, height = 302,
  skins = {
    {id = "pink", name = "Pink", case = 0xF4B5A9FF, shade = 0xCB887EFF, accent = 0xE06F6BFF, glow = 0xFFE0D2FF},
    {id = "black", name = "Black", case = 0x5A5463FF, shade = 0x3D3846FF, accent = 0xEC9A95FF, glow = 0xFFC9C4FF},
    {id = "ginger", name = "Ginger", case = 0xDC9459FF, shade = 0xAE6C38FF, accent = 0xF6CBA2FF, glow = 0xFFE3B0FF},
    {id = "rainbow",  name = "Rainbow",  special = true, case = 0xF1EEE8FF, accent = 0xE8625FFF, glow = 0xFFFFFFFF,
      bands = {0xE8625FFF, 0xF0964CFF, 0xF0C84AFF, 0x6DBB68FF, 0x55A0DAFF, 0x8F76CEFF}},
  },
  ear_height = 66,
  ear = function(D, c, p, side, turn)   -- folded sheet metal
    D.translate(side * 43, -38)
    D.rotate(turn * 0.6 + side * (0.16 - p.ear_perk * 0.3))
    D.scale(side, 1)
    D.shape({-17, 8, -15, -18, 8, -24, 20, -14, 17, 8}, c.shade)
    D.shape({-12, -19, 8, -24, 20, -14, 27, 9, 14, 2}, D.mix(c.case, 0xFFFFFFFF, 0.2))
    D.ellipse(-8, -8, 2.2, 2.2, c.dark)
  end,
  chin = function(D, c, p)
    local x, y, open = p.face_x * 2, 21 + p.face_y, p.mouth_open
    if open > 0.08 then D.ellipse(0, 32, 9 + open * 3, 3 + open * 5, c.dark) end
    D.curve(-25, 29 - p.smile * 2, 0, 40 + p.smile * 4, 25, 29 - p.smile * 2, c.ink, 2.8)   -- a smile, under the snout
    D.ellipse(x, y + 2, 22, 12, D.mix(c.accent, 0x2A2430FF, 0.28))
    D.ellipse(x, y, 22, 11.5, c.accent)
    for q = -1, 1, 2 do
      D.ellipse(x + q * 9, y, 6.5, 6.5, 0xD5DADFFF)
      D.ellipse(x + q * 9, y, 4, 4, c.dark)
    end
  end,
  back = function(D, c, p)
    D.translate(54, -26)
    D.rotate(p.head_tilt * 0.6 - p.lean * 0.8 - (p.smile - 0.5) * 0.3 + p.tail)
    D.line(COIL, c.dark, 7)
    D.line(COIL, c.accent, 4)
    D.translate(PX, PY); D.rotate(0.6)
    D.shape({-5, 2, -5, -13, 5, -13, 5, 2}, c.dark)
    D.shape({-2.6, -13, -2.6, -25, 0, -28, 2.6, -25, 2.6, -13}, 0xD5DADFFF)
    D.line({-2.6, -19, 2.6, -19}, c.dark, 1.8)
  end,
}
