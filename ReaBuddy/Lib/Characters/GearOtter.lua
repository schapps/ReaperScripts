-- @noindex
-- A sea otter for recording underwater: there's water behind the porthole, which rises with
-- playback, and the tail is a hydrophone. The ears are jack sockets.

local sin, cos, pi = math.sin, math.cos, math.pi

-- The part of a round window below a wavy waterline. y: its height from the middle
local function water(r, y, turn)
  local pts = {}
  local half = math.sqrt(r * r - y * y)
  for i = 0, 10 do
    local k = i / 10 * 2 - 1
    pts[#pts + 1] = k * half
    pts[#pts + 1] = y + sin(k * 5 + turn) * 1.8 * (1 - k * k)
  end
  local a = math.asin(y / r)
  for i = 1, 11 do
    local t = a + (pi - 2 * a) * i / 12
    pts[#pts + 1] = cos(t) * r
    pts[#pts + 1] = sin(t) * r
  end
  return pts
end

return {
  name = "Robot sea otter",
  fit = {buds = {49, 10}},   -- earbuds, in the ear
  W = 48, width = 272,
  skins = {
    {id = "brown", name = "Brown", case = 0x9A7561FF, shade = 0x735443FF, accent = 0x4FC3C9FF, glow = 0xB5F5EEFF},
    {id = "silver", name = "Silver", case = 0xA5AAB4FF, shade = 0x7C828EFF, accent = 0xF08A6BFF, glow = 0xFFDCC2FF},
    {id = "rainbow",  name = "Rainbow",  special = true, case = 0xF1EEE8FF, accent = 0x55A0DAFF, glow = 0xFFFFFFFF,
      bands = {0xE8625FFF, 0xF0964CFF, 0xF0C84AFF, 0x6DBB68FF, 0x55A0DAFF, 0x8F76CEFF}},
  },
  ear_height = 56,
  ear = function(D, c, p, side, turn)
    for i = -1, 1 do   -- whiskers, springy
      local y = 22 + i * 8
      local tip = y + i * 5 - p.ear_perk * 5 + turn * 14
      D.curve(side * 50, y, side * 66, y - 2, side * 78, tip, c.hose, 2.4)
      D.ellipse(side * 78, tip, 2.6, 2.6, c.accent)
    end
    local x, y = side * 49, -35 - p.ear_perk * 4
    D.ellipse(x, y, 13, 13, c.shade)
    D.ellipse(x, y, 9, 9, c.accent)
    D.ellipse(x, y, 4.6, 4.6, c.dark)
  end,
  chin = function(D, c, p, mouth)
    for q = -1, 1, 2 do D.ellipse(q * 11, 28.5, 15, 9, c.light) end
    mouth(29, 9, c.dark)
    D.blob({-8, 20, 0, 18.5, 8, 20, 5, 25.5, 0, 27.5, -5, 25.5}, c.dark)
    D.ellipse(-3, 21.6, 2.8, 1.2, 0xFFFFFF80)
  end,
  panel = function(D, c, p, knob, meter)
    D.push(); D.translate(-19, -51)
    D.ellipse(0, 0, 23, 23, c.dark)
    D.ellipse(0, 0, 20.5, 20.5, c.hose)
    D.ellipse(0, 0, 17, 17, 0x14202AFF)
    local y = 4 - math.min(1, p.level) * 11 - p.breath * 0.6
    local turn = p.roll + p.breath * 0.5 + p.head_tilt * 8
    D.shape(water(17, y - 2.5, turn + 1.6), D.alpha(c.accent, 0.5), nil, nil, true)
    D.shape(water(17, y, turn), c.accent, nil, nil, true)
    D.ellipse(-5, 11, 1.8, 1.8, 0xFFFFFF90); D.ellipse(4, 8, 1.2, 1.2, 0xFFFFFF90)
    D.curve(-11, -5, -9, -11, -3, -12.6, 0xFFFFFF70, 2.2)
    for i = 0, 3 do   -- bolts
      local a = (i + 0.5) * pi / 2
      D.ellipse(cos(a) * 18.8, sin(a) * 18.8, 1.5, 1.5, c.dark)
    end
    D.pop()
    meter(D, c, p, 9, -74)
    knob(D, 17, -52, 6.5, 0.35 + p.breath * 0.02)
    knob(D, 34, -52, 6.5, 0.2 + p.level * 0.7)
    for i = 0, 3 do D.ellipse(14 + i * 7.6, -36, 2.1, 2.1, c.bands and c.bands[i + 1] or c.dark) end
  end,
  back = function(D, c, p)
    D.translate(42, -26)
    D.rotate(p.head_tilt * 0.6 - p.lean * 0.8 + p.level * 0.05 + p.tail)
    D.curve(0, 4, 18, 10, 28, 0, c.hose, 9)
    D.translate(26, 2); D.rotate(0.78)
    D.blob({-11, 6, -13, -14, -8, -38, 0, -46, 8, -38, 13, -14, 11, 6, 0, 10}, c.shade)
    D.line({-12, -14, 12, -14}, c.accent, 5)
    D.line({-11, -22, 11, -22}, c.dark, 2.4)
    D.blob({-8.6, -36, -7, -46, 0, -53, 7, -46, 8.6, -36, 0, -33}, c.dark)
    D.ellipse(-2.5, -46, 1.8, 2.6, 0xFFFFFF50)
  end,
}
