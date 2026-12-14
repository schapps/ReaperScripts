-- @noindex
-- See RoundBody.lua for what goes where. The shell is the body color and the plastron the belly.

local SHELL = {0, -112, 40, -104, 63, -78, 69, -46, 63, -18, 42, -5, 0, -2, -42, -5, -63, -18, -69, -46, -63, -78, -40, -104}
local RIM = {}   -- the same, smaller: the line inside the rim
for i = 1, #SHELL, 2 do RIM[i], RIM[i + 1] = SHELL[i] * 0.84, -52 + (SHELL[i + 1] + 52) * 0.84 end
local SEAMS = {}   -- between the plates around the rim
for i = 3, #SHELL, 2 do
  local x, y = SHELL[i], SHELL[i + 1]
  if i ~= 13 then SEAMS[#SEAMS + 1] = {x * 0.98, -52 + (y + 52) * 0.98, x * 0.84, -52 + (y + 52) * 0.84} end
end

return {
  name = "Turtle",
  skins = {   -- body: the shell; light: the plastron
    {id = "green", name = "Green", fur = 0x9DCB7CFF, body = 0x5E8C55FF, light = 0xF5E8B2FF, line = 0x2F4A2CFF, inner = 0xCFE6A6FF},
    {id = "box", name = "Box", fur = 0xBFA874FF, body = 0x8B5C36FF, light = 0xF6D77AFF, line = 0x42291CFF, inner = 0xE8D6A6FF},
    {id = "rainbow", name = "Rainbow", special = true, fur = 0xF0AA6CFF, light = 0xFFF4E4FF, line = 0x6A4660FF, inner = 0xFBDCD8FF,
      ears = 0xE8827FFF, head = 0xF0AA6CFF, arms = 0xF3D37AFF, body = 0x96CB90FF, feet = 0x7DB5DFFF, tail = 0xA691D6FF},
  },
  -- Rounder and a little narrower than most, so the shell shows at the shoulders
  head = {0, -49, 36, -43, 56, -14, 57, 16, 38, 42, 0, 49, -38, 42, -57, 16, -56, -14, -36, -43},
  eyes = {24, -4}, muzzle = false, mouth = 3, mouth_width = 1.7, belly = {34, 35},
  shell = function(D, c, p)
    D.blob(SHELL, c.body, c.line, 2.6)
    D.blob(RIM, nil, D.alpha(c.line, 0.45), 2)
    for _, s in ipairs(SEAMS) do D.line(s, D.alpha(c.line, 0.45), 2) end
  end,
  chest = function(D, c, p)   -- the plates of the plastron
    local y, ink = -38 - p.breath * 0.6, D.alpha(c.line, 0.3)
    D.line({0, y - 33, 0, y + 33}, ink, 2)
    for _, r in ipairs({{-14, 30}, {11, 32}}) do D.curve(-r[2], y + r[1], 0, y + r[1] + 5, r[2], y + r[1], ink, 2) end
  end,
  markings = function(D, c, p)
    for q = -1, 1, 2 do D.ellipse(q * 4.5, 8, 1.8, 1.4, c.line) end   -- nostrils
    for _, s in ipairs({{-14, -33, 5, 3.4}, {6, -38, 4, 2.8}, {20, -28, 3.4, 2.4}, {-28, -22, 3, 2.2}}) do D.ellipse(s[1], s[2], s[3], s[4], D.alpha(c.line, 0.16)) end
  end,
  tail = function(D, c)
    D.blob({-6, -7, 12, -5, 27, 3, 10, 9, -6, 7}, c.tail, c.line, 2.6)
  end,
  tail_pos = {48, -14},
  foot = function(D, c, ry)   -- stumpy, with three claws
    D.ellipse(0, 0, 18, ry, c.feet, c.line, 2.6)
    for i = -1, 1 do D.ellipse(i * 8, -ry + 4.5 + math.abs(i) * 2, 3.4, 2.8, c.light, c.line, 1.6) end
  end,
  ear_hit = {30, -30, 16, 16},
  top = -176,
}
