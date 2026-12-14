-- @noindex
-- See RoundBody.lua for what goes where.

-- The curl of the tail
local CURL = {}
for i = 0, 22 do
  local t = i / 22
  local a = t * 2.9 * math.pi
  CURL[#CURL + 1] = t * 24 + 8 * math.sin(a)
  CURL[#CURL + 1] = -t * 8 - 8 + 8 * math.cos(a)
end

return {
  name = "Pig",
  skins = {   -- accent: snout
    {id = "pink", name = "Pink", fur = 0xF8BFB4FF, light = 0xFFE6DDFF, line = 0x84484CFF, inner = 0xF09A96FF, accent = 0xF09A96FF, sock = 0xD98583FF},
    {id = "black", name = "Black", fur = 0x5C5560FF, light = 0x8A808AFF, line = 0x2B2430FF, inner = 0xE8A3A0FF, accent = 0xE8A3A0FF, sock = 0xF0E2DCFF},
    {id = "ginger", name = "Ginger", fur = 0xDE9A62FF, light = 0xF8DDBCFF, line = 0x6A3C28FF, inner = 0xF2BE9CFF, accent = 0xF2B696FF, sock = 0x9A6040FF},
    {id = "rainbow", name = "Rainbow", special = true, fur = 0xF0AA6CFF, light = 0xFFF4E4FF, line = 0x6A4660FF, inner = 0xFBDCD8FF, accent = 0xE8827FFF,
      ears = 0xE8827FFF, head = 0xF0AA6CFF, arms = 0xF3D37AFF, body = 0x96CB90FF, feet = 0x7DB5DFFF, tail = 0xA691D6FF},
  },
  head = {0, -48, 37, -42, 59, -13, 60, 16, 41, 42, 0, 49, -41, 42, -60, 16, -59, -13, -37, -42},
  -- Floppy: folds over outward, and lifts when something catches its attention
  ear = function(D, c, side)
    D.blob({-side * 17, 2, -side * 10, -16, side * 6, -24, side * 20, -12, side * 27, 8, side * 25, 25, side * 12, 17, side * 2, 12}, c.ears, c.line, 2.6)
    D.blob({-side * 8, -1, -side * 4, -11, side * 5, -15, side * 14, -6, side * 19, 8, side * 19, 15, side * 8, 8}, c.inner)
  end,
  ear_pos = {37, -38}, ear_angle = 0.12, ear_swing = 0.5, ears_front = true, ear_hit = {50, -44, 22, 24},
  eyes = {28, -7}, muzzle = false, mouth = 9, mouth_width = 1.1,
  nose = function(D, c)
    D.ellipse(0, -2, 19, 13.5, c.accent, c.line, 2.6)
    D.ellipse(-5, -9, 8, 2.6, 0xFFFFFF50)
    for q = -1, 1, 2 do D.ellipse(q * 6.5, -1.5, 3, 4.6, c.line) end
  end,
  tail = function(D, c)
    D.line(CURL, c.line, 10.5)
    D.ellipse(CURL[#CURL - 1], CURL[#CURL], 5.2, 5.2, c.line)
    D.line(CURL, c.tail, 5.6)
    D.ellipse(CURL[#CURL - 1], CURL[#CURL], 2.8, 2.8, c.tail)
  end,
  tail_pos = {43, -22},
  foot = function(D, c, ry)   -- trotters
    D.ellipse(0, 0, 17, ry, c.feet, c.line, 2.6)
    D.line({0, -ry + 1, 0, 1}, c.line, 2.6)
  end,
  belly = {31, 31},
}
