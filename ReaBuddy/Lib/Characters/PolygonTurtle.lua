-- @noindex
-- See Polygon.lua for what goes where. The shell is the body color and the plastron the belly.

local function darker(c, k) return {c[1] * k, c[2] * k, c[3] * k} end

return {
  name = "Polygon turtle",
  skins = {
    {id = "green", name = "Green", fur = 0x9DCB7CFF, body = 0x5E8C55FF, light = 0xF5E8B2FF, line = 0x2F4A2CFF, inner = 0xCFE6A6FF},
    {id = "box", name = "Box", fur = 0xBFA874FF, body = 0x8B5C36FF, light = 0xF6D77AFF, line = 0x42291CFF, inner = 0xE8D6A6FF},
  },
  head = {36, -43, 56, -14, 57, 16, 38, 42}, top = -49, bottom = 49,
  eyes = {24, -4}, smile = {14, 22}, belly = {34, 36},
  shell = function(m, c)
    -- A dome over the back, wider than the body so its rim shows from the front
    m:ball(0, 50, -12, 62, 52, 44, c.body, nil, 12, 6)
    local plate = darker(c.body, 0.82)
    m:ball(0, 62, -50, 20, 17, 9, plate, nil, 6, 3)   -- the big plates down the middle
    m:ball(0, 28, -46, 18, 14, 9, plate, nil, 6, 3)
    for q = -1, 1, 2 do m:ball(q * 38, 46, -42, 15, 20, 9, plate, nil, 6, 3) end
  end,
  chest = function(t, c)   -- the plates of the plastron
    local ink = darker(c.belly, 0.78)
    t:line({0, -74, 0, -4}, 2.4, ink)
    for _, y in ipairs({-52, -26}) do t:line({-30, y, 0, y + 4, 30, y}, 2.4, ink) end
  end,
  markings = function(t, c)
    local dark = darker(c.head, 0.86)
    for _, s in ipairs({{-14, -33, 5, 3.4}, {6, -38, 4, 2.8}, {20, -28, 3.4, 2.4}, {-28, -22, 3, 2.2}}) do t:ellipse(s[1], s[2], s[3], s[4], dark) end
    for q = -1, 1, 2 do t:ellipse(q * 4.5, 8, 2.2, 1.8, c.line) end   -- nostrils
  end,
  sole = function(t, c)   -- three claws
    for i = -1, 1 do t:ellipse(i * 8, -7 + math.abs(i) * 2, 3.6, 3, c.light) end
  end,
  tail = function(c) return {{0, 10, -40, 9, c.tail}, {6, 6, -56, 3, c.tail}} end,
  ear_hit = {30, -30, 16, 16},
  top_y = -176,
}
