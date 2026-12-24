-- @noindex
-- See RoundBody.lua for what goes where.

-- An ear along a bending spine, length n. bend is how far the tip turns over.
local function ear(n, half, bend, base)
  local left, right, x, y = {}, {}, 0, base
  local STEPS = 5
  for i = 0, STEPS do
    local t = i / STEPS
    local a = bend * t * t
    local w = half * math.sqrt(math.max(0, 1 - ((t - 0.44) / 0.6) ^ 2))
    left[#left + 1] = {x - math.cos(a) * w, y - math.sin(a) * w}
    right[#right + 1] = {x + math.cos(a) * w, y + math.sin(a) * w}
    x, y = x + math.sin(a) * n / STEPS, y - math.cos(a) * n / STEPS
  end
  local pts = {}
  for _, p in ipairs(left) do pts[#pts + 1] = p[1]; pts[#pts + 1] = p[2] end
  for i = #right, 1, -1 do pts[#pts + 1] = right[i][1]; pts[#pts + 1] = right[i][2] end
  return pts
end

return {
  name = "Rabbit",
  skins = {
    {id = "white", name = "White", fur = 0xF3ECE6FF, light = 0xFFFFFFFF, line = 0x7A625FFF, inner = 0xF5B5B5FF},
    {id = "brown", name = "Brown", fur = 0xB08D70FF},
    {id = "grey", name = "Grey", fur = 0xA3A6B2FF},
    {id = "rainbow", name = "Rainbow", special = true, fur = 0xF0AA6CFF, light = 0xFFF4E4FF, line = 0x6A4660FF, inner = 0xFBDCD8FF,
      ears = 0xE8827FFF, head = 0xF0AA6CFF, arms = 0xF3D37AFF, body = 0x96CB90FF, feet = 0x7DB5DFFF, tail = 0xA691D6FF},
  },
  head = {0, -50, 35, -43, 55, -14, 58, 16, 39, 42, 0, 49, -39, 42, -58, 16, -55, -14, -35, -43},
  -- One ear flops over until something catches its attention
  ear = function(D, c, side, p)
    local up = math.max(0, math.min(1, p.ear_perk))
    local bend = side > 0 and 2.3 - 2.1 * up or -0.15 + 0.5 * math.min(0, p.ear_perk)
    D.blob(ear(74, 14.5, bend, 8), c.ears, c.line, 2.6)
    D.blob(ear(60, 7.5, bend * 0.9, 1), c.inner)
  end,
  ear_pos = {22, -45}, ear_angle = 0.16, ear_swing = 0.1, ear_hit = {28, -78, 20, 40},
  muzzle = {21, 15},
  nose = function(D, c)
    D.blob({-6, -3.5, 0, -4.5, 6, -3.5, 3.5, 1.5, 0, 3.5, -3.5, 1.5}, 0xD9737DFF)
    D.ellipse(-2, -2, 1.8, 1, 0xFFFFFF90)
  end,
  teeth = function(D, c, open)
    if open == 0 then return end
    D.shape({-4.2, -1, 4.2, -1, 3.8, 6, -3.8, 6}, 0xFFFFFFFF, c.line, 1.5)
    D.line({0, 0, 0, 6}, c.line, 1.2)
  end,
  tail = function(D, c, p)
    D.translate(p.tail * 14, 0)   -- turning a ball wouldn't show
    D.blob({0, -14, 10, -12, 15, -2, 11, 9, 0, 13, -11, 9, -15, -2, -10, -12}, c.light, c.line, 2.6)
  end,
  tail_pos = {46, -17},
  width = 278, height = 328, top = -232,
}
