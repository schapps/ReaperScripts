-- @noindex
-- A tape machine in a wooden case: the reels turn while it plays. The tail is a patch bay.

local cos, sin = math.cos, math.sin

local function reel(D, c, x, y, turn)
  D.ellipse(x, y, 17, 17, c.dark)
  D.ellipse(x, y, 13, 13, 0x8B5E3CFF)
  D.ellipse(x, y, 8, 8, 0xE6E1D6FF)
  for i = 0, 2 do
    local a = turn + i * 2.094
    D.ellipse(x + cos(a) * 4.6, y + sin(a) * 4.6, 1.8, 1.8, c.dark)
  end
end

return {
  name = "Robot beaver",
  fit = {buds = {45, 6}},   -- earbuds, in the ear
  W = 52, width = 264,
  skins = {
    {id = "walnut", name = "Walnut", case = 0x9E6640FF, shade = 0x754628FF, accent = 0xF0B94FFF, glow = 0xFFDB94FF},
    {id = "birch",  name = "Birch",  case = 0xDDBE92FF, shade = 0xB89566FF, accent = 0x7D9C6BFF, glow = 0xD6F2B0FF},
    {id = "rainbow",  name = "Rainbow",  special = true, case = 0xF1EEE8FF, accent = 0xF0964CFF, glow = 0xFFFFFFFF,
      bands = {0xE8625FFF, 0xF0964CFF, 0xF0C84AFF, 0x6DBB68FF, 0x55A0DAFF, 0x8F76CEFF}},
  },
  ear = function(D, c, p, side, turn, knob)
    local x, y = side * 45, -40 - p.ear_perk * 4
    D.ellipse(x, y, 13.5, 13.5, c.dark)
    knob(D, x, y - 1, 11, 0.5 + side * 0.15 + turn * 0.6 + p.ear_perk * 0.25, c.accent)
  end,
  chin = function(D, c, p, mouth)
    mouth(28, 10)
    local y = 30.5 + p.mouth_open * 2
    for side = -1, 1, 2 do D.shape({side * 0.7, y, side * 8, y, side * 8, y + 12, side * 0.7, y + 12}, c.light, c.dark, 1.4) end
    D.ellipse(0, 23.5, 8, 4.5, c.ink)
  end,
  panel = function(D, c, p, knob, meter)
    D.curve(-44, -74, -10, -77, 30, -74, 0x00000022, 1.6)   -- wood grain
    D.curve(-46, -28, 0, -25, 46, -29, 0x00000022, 1.6)
    reel(D, c, -25, -54, p.roll)
    reel(D, c, 17, -54, p.roll + 0.8)
    D.curve(-25, -37, -4, -30, 17, -37, 0x3B2A20FF, 1.8)
    D.ellipse(42, -62, 3.2, 3.2, c.hot)
    D.ellipse(42, -50, 3.2, 3.2, c.glow)
  end,
  back = function(D, c, p)
    D.translate(48, -22)
    D.rotate(0.95 + p.head_tilt * 0.5 - p.level * 0.1 + p.tail)
    D.blob({-10, 4, -20, -26, -18, -54, 0, -66, 18, -54, 20, -26, 10, 4}, c.shade, 0x4A2E1EFF, 2)
    for row = 0, 3 do
      for col = -1, 1 do
        D.ellipse(col * 10, -16 - row * 12, 3.2, 3.2, 0xC9C2B4FF)
        D.ellipse(col * 10, -16 - row * 12, 1.6, 1.6, c.dark)
      end
    end
  end,
}
