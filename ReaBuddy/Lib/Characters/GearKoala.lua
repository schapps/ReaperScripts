-- @noindex
-- The ears are furry microphone windscreens, and the nose is a foam one.

-- A shaggy circle
local function fluff(r, n, deep, seed)
  local pts = {}
  for i = 0, n * 2 - 1 do
    local a = i / n * math.pi + 0.2
    seed = (seed * 16807) % 2147483647
    local k = i % 2 == 0 and r * (0.96 + seed / 2147483647 * 0.14) or r * deep
    pts[#pts + 1] = math.cos(a) * k; pts[#pts + 1] = math.sin(a) * k
  end
  return pts
end
local OUTER, INNER = fluff(31, 12, 0.86, 77), fluff(19, 9, 0.78, 41)

return {
  name = "Robot koala",
  fit = {buds = {62, 18}},   -- earbuds, in the ear
  W = 48, width = 302, height = 302,
  skins = {
    {id = "grey", name = "Grey", case = 0xA0A9BBFF, shade = 0x767F93FF, accent = 0x6FBF8BFF, glow = 0xC9FFD9FF},
    {id = "brown", name = "Brown", case = 0xAF9280FF, shade = 0x846A5AFF, accent = 0x9CC46BFF, glow = 0xEDFFC0FF},
    {id = "rainbow",  name = "Rainbow",  special = true, case = 0xF1EEE8FF, accent = 0x6DBB68FF, glow = 0xFFFFFFFF,
      bands = {0xE8625FFF, 0xF0964CFF, 0xF0C84AFF, 0x6DBB68FF, 0x55A0DAFF, 0x8F76CEFF}},
  },
  ear_height = 68,
  ear = function(D, c, p, side, turn)
    local s = 1 + p.level * 0.06 + math.max(0, p.ear_perk) * 0.07
    D.line({side * 44, -22, side * 60, -28}, c.rib, 12)
    D.translate(side * 64, -28 - p.ear_perk * 3)
    D.rotate(turn * 0.7 + side * p.breath * 0.02)
    D.scale(s)
    D.blob(OUTER, c.shade)
    D.scale(0.9); D.blob(OUTER, D.mix(c.case, 0xFFFFFFFF, 0.12)); D.scale(1 / 0.9)
    D.blob(INNER, c.light)
  end,
  chin = function(D, c, p)
    local x, y, open = p.face_x * 2, 20 + p.face_y * 1.5, p.mouth_open
    if open > 0.08 then D.ellipse(0, 32, 5 + open * 4, 2 + open * 5, c.dark) end
    for q = -1, 1, 2 do D.curve(q * 2, 34, q * 13, 35 + p.smile * 2, q * 19, 28 - p.smile * 2, c.ink, 2.8) end   -- a smile, around the nose
    D.blob({x - 8, y - 11, x, y - 13.5, x + 8, y - 11, x + 11.5, y + 2, x + 8, y + 10, x, y + 12, x - 8, y + 10, x - 11.5, y + 2}, 0x3A3F45FF, c.dark, 2)
    for row = -1, 1 do
      for i = -1, 1 do D.ellipse(x + i * 5.4 + (row % 2) * 1.2, y + row * 6, 1.3, 1.3, 0x7A838CFF) end
    end
  end,
  panel = function(D, c, p, knob, meter, grille)
    D.push()   -- a leaf that lights up
    D.translate(-28, -66); D.rotate(0.6)
    D.blob({0, 12, -7, 2, 0, -13, 7, 2}, D.mix(c.accent, 0xFFFFFFFF, p.level * 0.5), c.dark, 2)
    D.line({0, 9, 0, -7}, c.dark, 1.6)
    D.pop()
    knob(D, -9, -67, 6.5, 0.2 + p.level * 0.7)
    meter(D, c, p, 5, -73)
    grille(D, c, 7)
  end,
}
