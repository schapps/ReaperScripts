-- @noindex
-- Built out of whatever was in the bin: an odd ear, a patched case, and old batteries for a tail.

local CELLS = {{16, 9, 1.75}, {41, 5, 1.25}, {59, -14, 0.5}, {64, -41, 0}}   -- x, y, lean

return {
  name = "Robot raccoon",
  fit = {buds = {44, -2}},   -- earbuds, in the ear
  W = 46, width = 288, height = 304,
  skins = {
    {id = "grey", name = "Grey", case = 0x9A9CA6FF, shade = 0x70727DFF, accent = 0xE0843CFF, glow = 0xB8F2D0FF, ear = 0x4A464FFF},
    {id = "brown", name = "Brown", case = 0xAD8F76FF, shade = 0x826853FF, accent = 0x4FA39AFF, glow = 0xFFE0A8FF, ear = 0x574238FF},
    {id = "rainbow",  name = "Rainbow",  special = true, case = 0xF1EEE8FF, ear = 0x4A464FFF, accent = 0x55A0DAFF, glow = 0xFFFFFFFF,
      bands = {0xE8625FFF, 0xF0964CFF, 0xF0C84AFF, 0x6DBB68FF, 0x55A0DAFF, 0x8F76CEFF}},
  },
  ear_height = 72,
  ear = function(D, c, p, side, turn, knob)
    D.translate(side * 42, -36)
    D.rotate(turn * 0.5 + side * (0.4 - p.ear_perk * 0.18))
    if side < 0 then
      D.blob({-20, 10, -19, -13, -8, -29, 8, -29, 19, -13, 20, 10}, c.light, c.shade, 3)
      D.blob({-11, 8, -11, -9, -5, -19, 5, -19, 11, -9, 11, 8}, c.ear)
    else   -- a tin lid, screwed on
      D.ellipse(0, -10, 20, 20, 0xB9C0C6FF, 0x868E95FF, 2.6)
      D.ellipse(0, -10, 13.5, 13.5, nil, 0x9AA2A9FF, 2)
      knob(D, 0, -10, 7, 0.5 + turn * 0.6 + p.ear_perk * 0.25, c.accent)
    end
  end,
  chin = function(D, c, p, mouth)
    for q = -1, 1, 2 do
      D.push(); D.scale(q, 1)   -- mirrored, so it stays clockwise
      D.shape({49, -24, 60, -17, 60, 11, 49, 17}, c.ear)   -- the mask carries on past the screen
      D.blob({8, -41, 38, -42.5, 53, -36, 60, -19, 50, -25, 44, -34, 14, -34}, c.light)   -- brows
      D.blob({50, 18, 60, 12, 58, 27, 44, 36, 27, 36, 31, 28, 46, 26}, c.light)   -- cheeks
      -- and shows faintly around the eyes
      D.blob({5, -9, 16, -27, 34, -27, 45, -14, 45, 3, 30, 7, 12, 4}, D.alpha(c.glow, 0.16))
      D.pop()
    end
    D.shape({-5, -43.5, 5, -43.5, 4, -34, -4, -34}, c.ear)
    D.ellipse(0, 28.5, 18, 9, c.light)
    mouth(28, 8, c.dark)
    D.blob({-7, 21, 0, 19.5, 7, 21, 4, 26, 0, 28, -4, 26}, c.dark)
    D.push(); D.translate(42, 31); D.rotate(-0.12)   -- tape
    D.shape({-11, -4.5, 11, -4.5, 11, 4.5, -11, 4.5}, 0xE8DDB0FF)
    D.pop()
  end,
  panel = function(D, c, p, knob, meter)
    D.push(); D.translate(-24, -50); D.rotate(-0.07)   -- patch from some other machine
    D.shape({-17, -23, 17, -23, 17, 23, -17, 23}, D.mix(c.accent, 0x2A2430FF, 0.1))
    for qx = -1, 1, 2 do for qy = -1, 1, 2 do D.ellipse(qx * 13, qy * 19, 2, 2, 0xD5DADFFF) end end
    for i = 0, 3 do D.line({-9, -9 + i * 6, 9, -9 + i * 6}, c.dark, 2.6) end
    D.pop()
    meter(D, c, p, 6, -73)
    knob(D, 12, -50, 6.5, 0.35 + p.breath * 0.02)
    knob(D, 30, -50, 8, 0.2 + p.level * 0.7, 0xE8DDB0FF, c.dark)
    for i = 0, 2 do D.ellipse(12 + i * 8, -34, 2.1, 2.1, c.bands and c.bands[i * 2 + 1] or c.dark) end
  end,
  back = function(D, c, p)
    D.translate(36, -28)
    D.rotate(0.04 + p.head_tilt * 0.6 - p.lean * 0.8 + p.tail)
    D.curve(0, 4, 62, 16, 63, -50, c.rib, 8)
    local pale = D.mix(c.case, 0xFFFFFFFF, 0.25)
    for i, b in ipairs(CELLS) do
      D.push()
      D.translate(b[1], b[2]); D.rotate(b[3])
      D.shape({-6, -10, -6, -16, 6, -16, 6, -10}, 0xD5DADFFF)
      D.shape({-14, 13, -14, -11, 14, -11, 14, 13}, c.bands and c.bands[i] or pale)
      D.shape({-14, 1, -14, -11, 14, -11, 14, 1}, c.ear)
      D.line({-9, 11, -9, -10}, 0xFFFFFF50, 3)
      D.pop()
    end
  end,
}
