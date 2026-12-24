-- @noindex
-- The shell is a dome of drum pads that light up in turn while it plays, and the
-- plastron is a padded plate. body colors the shell and case, light the plate.

local SHELL = {0, -106, 40, -101, 62, -81, 69, -50, 65, -22, 46, -7, 0, -5, -46, -7, -65, -22, -69, -50, -62, -81, -40, -101}
local PADS = {{40, -94}, {57, -74}, {61, -50}, {57, -26}}   -- down the right side, mirrored on the left

local function hexagon(D, x, y, r, fill)
  local pts = {}
  for i = 0, 5 do
    local a = i / 6 * 2 * math.pi + math.pi / 6
    pts[#pts + 1], pts[#pts + 2] = x + math.cos(a) * r, y + math.sin(a) * r
  end
  D.shape(pts, fill)
end

return {
  name = "Robot turtle",
  W = 46, width = 256, ear_height = 6,
  skins = {
    {id = "green", name = "Green", case = 0x8CC271FF, shade = 0x6A9C52FF, body = 0x55834CFF, light = 0xF0E2A8FF, accent = 0xF3C14BFF, glow = 0xD9FF9BFF},
    {id = "box", name = "Box", case = 0xC4AE7CFF, shade = 0x9C8656FF, body = 0x86593AFF, light = 0xF4D985FF, accent = 0x6FB0A8FF, glow = 0xFFE3A3FF},
    {id = "rainbow",  name = "Rainbow",  special = true, case = 0xF1EEE8FF, accent = 0x6DBB68FF, glow = 0xFFFFFFFF,
      bands = {0xE8625FFF, 0xF0964CFF, 0xF0C84AFF, 0x6DBB68FF, 0x55A0DAFF, 0x8F76CEFF}},
  },
  ear = function() end,   -- none
  chin = function(D, c, p, mouth)
    mouth(27, 12)
    for q = -1, 1, 2 do D.ellipse(q * 5, 21.5, 1.6, 1.3, c.ink) end
  end,
  panel = function(D, c, p, knob, meter)
    D.blob({0, -80, 26, -78, 34, -56, 32, -30, 20, -18, 0, -16, -20, -18, -32, -30, -34, -56, -26, -78}, c.light, 0x00000030, 1.6)
    D.line({0, -80, 0, -17}, 0x00000026, 1.6)
    for _, y in ipairs({-60, -38}) do D.line({-31, y, 31, y}, 0x00000026, 1.6) end
    meter(D, c, p, -16, -76)
  end,
  tail = false,   -- the back is a shell
  back = function(D, c, p)
    D.blob(SHELL, c.body, c.body_shade, 2.4)
    -- The pads chase around the rim with the music; otherwise one glows now and then
    local n, beat = #PADS * 2, p.level > 0.03 and p.roll * 1.6 or p.breath * 0.6
    for side = -1, 1, 2 do
      for i, s in ipairs(PADS) do
        local k = side < 0 and i or n + 1 - i
        local on = math.max(0, 1 - math.abs((beat * n) % n - (k - 1)) * 0.7) * (p.level > 0.03 and 1 or 0.5)
        hexagon(D, side * s[1], s[2], 9.5, c.body_shade)
        local lit = c.bands and c.bands[(k - 1) % #c.bands + 1] or c.glow
        hexagon(D, side * s[1], s[2], 7.5, D.mix(0x2A3036FF, lit, 0.25 + on * 0.75))
      end
    end
  end,
}
