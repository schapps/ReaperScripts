-- @noindex
-- The gills are patch plugs whose tips light up with playback. The tail is ribbon cable.

local PLUGS = {{55, 16, 1.72}, {57, -12, 1.2}, {44, -36, 0.62}}   -- x, y, lean

return {
  name = "Robot axolotl",
  W = 45, width = 284, height = 304,
  skins = {
    {id = "pink", name = "Pink", case = 0xF2ABBEFF, shade = 0xC97F96FF, accent = 0xD94C78FF, glow = 0xFFD3E2FF},
    {id = "golden", name = "Golden", case = 0xF0CB6EFF, shade = 0xC49C42FF, accent = 0xE5763CFF, glow = 0xFFF2B8FF},
    {id = "rainbow",  name = "Rainbow",  special = true, case = 0xF1EEE8FF, accent = 0xE8625FFF, glow = 0xFFFFFFFF,
      bands = {0xE8625FFF, 0xF0964CFF, 0xF0C84AFF, 0x6DBB68FF, 0x55A0DAFF, 0x8F76CEFF}},
  },
  ear_height = 70,
  ear = function(D, c, p, side, turn)
    local v = p.level > 0.03 and p.level or 0.28 + p.breath * 0.1
    for i, g in ipairs(PLUGS) do
      D.push()
      D.translate(side * g[1], g[2])
      D.rotate(side * (g[3] - p.ear_perk * 0.2) + turn * (0.4 + i * 0.2))
      D.shape({-8, 4, -8, -14, 8, -14, 8, 4}, c.accent)
      D.line({-8, -5, 8, -5}, 0x00000030, 2); D.line({-8, -10, 8, -10}, 0x00000030, 2)
      D.shape({-4.6, -14, -4.6, -27, 4.6, -27, 4.6, -14}, 0xC9CED3FF)
      D.line({-4.6, -21, 4.6, -21}, c.dark, 2.4)
      local on = v * 3.4 > i - 0.4
      D.ellipse(0, -30, 5.6, 6.6, on and (i == 3 and v > 0.8 and c.hot or c.glow) or D.mix(c.accent, 0x2A2430FF, 0.4))
      D.pop()
    end
  end,
  chin = function(D, c, p)
    local open, up = p.mouth_open, p.smile * 1.5
    local ink = D.mix(c.accent, c.ink, 0.5)
    if open > 0.08 then D.blob({-34, 27 - up, 0, 29, 34, 27 - up, 20, 33 + open * 4, 0, 34 + open * 6, -20, 33 + open * 4}, c.dark, ink, 2.6) end
    D.curve(-36, 26 - up, 0, 33 + p.smile * 5, 36, 26 - up, ink, 3.6)
    for q = -1, 1, 2 do D.ellipse(q * 5, 22.5, 1.6, 1.3, c.ink) end
  end,
  back = function(D, c, p)
    D.translate(34, -26)
    D.rotate(p.head_tilt * 0.6 - p.lean * 0.8 + p.tail)
    for i = 0, 4 do
      local col = c.bands and c.bands[i + 1] or i % 2 == 0 and c.accent or c.shade
      local o = i * 6.4
      D.curve(-4, 14 - o, 46 - o * 0.5, 16 - o, 70 - o, -46 + math.abs(i - 2) * 3, col, 7)
    end
    D.push()
    D.translate(57.5, -46); D.rotate(0.06)
    D.shape({-17, -6, 17, -6, 17, 5, -17, 5}, c.dark)
    for i = -2, 2 do D.line({i * 6.2, -5, i * 6.2, 1}, 0xC9CED3FF, 2) end
    D.pop()
  end,
}
