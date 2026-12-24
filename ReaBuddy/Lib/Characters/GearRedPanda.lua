-- @noindex
-- The ears are speakers that pump with playback, and the rings on the tail are its level meter.

local X1, Y1, X2, Y2 = 58, 14, 48, -54   -- the tail bends along this curve
local function at(t) return 2 * (1 - t) * t * X1 + t * t * X2, 2 * (1 - t) * t * Y1 + t * t * Y2 end
local RINGS = {}
for i = 0, 4 do
  local x0, y0 = at(0.33 + i * 0.145)
  local x1, y1 = at(0.40 + i * 0.145)
  RINGS[i + 1] = {x0, y0, x1, y1}
end

return {
  name = "Robot red panda",
  fit = {buds = {46, -2}},   -- earbuds, in the ear
  W = 44, width = 286, height = 306,
  skins = {
    {id = "russet", name = "Russet", case = 0xC75F33FF, shade = 0x984321FF, body = 0x7A463AFF, accent = 0xF6E7D2FF, glow = 0xFFD9A0FF},
    {id = "golden", name = "Golden", case = 0xE0A050FF, shade = 0xB57A33FF, body = 0x966440FF, accent = 0xFFF3DCFF, glow = 0xFFF0B8FF},
    {id = "rainbow",  name = "Rainbow",  special = true, case = 0xF1EEE8FF, accent = 0xE8625FFF, glow = 0xFFFFFFFF,
      bands = {0xE8625FFF, 0xF0964CFF, 0xF0C84AFF, 0x6DBB68FF, 0x55A0DAFF, 0x8F76CEFF}},
  },
  ear_height = 78,
  ear = function(D, c, p, side, turn)
    D.translate(side * 42, -36)
    D.rotate(turn * 0.5 + side * (0.42 - p.ear_perk * 0.16))
    D.blob({-21, 10, -20, -14, -6, -33, 6, -33, 20, -14, 21, 10}, c.light, c.shade, 3)
    local r = 12.5 + p.level * 1.5
    D.ellipse(0, -10, 13.5, 13.5, c.dark)
    D.ellipse(0, -10, r * 0.78, r * 0.78, 0x4A5158FF)
    D.ellipse(0, -10, r * 0.36, r * 0.36, p.level > 0.75 and c.hot or c.accent)
  end,
  chin = function(D, c, p, mouth)
    for q = -1, 1, 2 do
      D.push(); D.scale(q, 1)   -- mirrored, so it stays clockwise
      D.shape({12, -41, 34, -41, 30, -35, 16, -35}, c.light)   -- brows
      D.blob({51, 2, 58, 4, 58, 18, 50, 31, 34, 35, 30, 29, 46, 25, 51, 16}, c.light)   -- cheeks
      D.pop()
    end
    D.ellipse(0, 28.5, 15, 9, c.light)
    mouth(28, 7.5, c.dark)
    D.blob({-6, 21.5, 0, 20.5, 6, 21.5, 3.5, 26, 0, 28, -3.5, 26}, c.dark)
  end,
  back = function(D, c, p)
    D.translate(36, -28)
    D.rotate(0.08 + p.head_tilt * 0.6 - p.lean * 0.8 + p.tail)
    D.curve(0, 0, X1, Y1, X2, Y2, c.shade, 31)
    D.curve(0, 0, X1, Y1, X2, Y2, c.case, 26)
    local v = p.level > 0.03 and p.level or 0.28 + p.breath * 0.1
    local lit = math.floor(v * #RINGS + 0.5)
    for i, r in ipairs(RINGS) do
      D.line(r, c.dark, 26)
      D.line(r, i > lit and 0xFFFFFF22 or c.bands and c.bands[i] or i == #RINGS and c.hot or c.glow, 21)
    end
    D.ellipse(X2, Y2 - 5, 8, 7, c.dark)
  end,
}
