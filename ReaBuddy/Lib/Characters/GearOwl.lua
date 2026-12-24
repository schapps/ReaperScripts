-- @noindex
-- A night owl: lenses around its eyes, and a clock on its chest that tells the right time.

local clock, read_at = {hour = 10, min = 9}, nil
local function now()   -- asks once every few seconds is plenty
  local t = os.time()
  if not read_at or t - read_at > 4 then clock, read_at = os.date("*t", t), t end
  return clock
end
local WING = {38, -78, 52, -74, 62, -52, 62, -28, 52, -8, 44, -14, 38, -30}

return {
  name = "Robot owl",
  fit = {buds = {42, -2}},   -- earbuds, in the ear
  W = 46, width = 280, height = 304, accent_feet = true,
  skins = {
    {id = "tawny", name = "Tawny", case = 0xA87447FF, shade = 0x7E5230FF, accent = 0xF2A93CFF, glow = 0xFFDB70FF},
    {id = "snowy", name = "Snowy", case = 0xEDEBE8FF, shade = 0xBDBAC2FF, accent = 0x7B7886FF, glow = 0xFFE07AFF},
    {id = "dusk", name = "Dusk", case = 0x666E8CFF, shade = 0x484F6AFF, accent = 0xF0994AFF, glow = 0xFFD98AFF},
    {id = "rainbow",  name = "Rainbow",  special = true, case = 0xF1EEE8FF, accent = 0xF0964CFF, glow = 0xFFFFFFFF,
      bands = {0xE8625FFF, 0xF0964CFF, 0xF0C84AFF, 0x6DBB68FF, 0x55A0DAFF, 0x8F76CEFF}},
  },
  ear_height = 78,
  ear = function(D, c, p, side, turn)   -- tufts made of heatsink fins
    D.translate(side * 40, -36)
    D.rotate(turn * 0.6 + side * (0.36 - p.ear_perk * 0.22))
    D.scale(side, 1)
    D.shape({-19, 8, -13, -14, 8, -42, 20, 8}, c.shade)
    for i = 0, 3 do D.line({-9 + i * 3.6, -8 - i * 7, 16 - i * 2, -8 - i * 7}, D.mix(c.shade, 0x1A1418FF, 0.4), 2.6) end
  end,
  chin = function(D, c, p)
    D.push()
    D.translate(p.face_x * 9, p.face_y * 6)
    for q = -1, 1, 2 do D.ellipse(q * 21, -9, 18.5, 18.5, nil, D.alpha(c.glow, 0.5), 2.6) end   -- lenses
    D.pop()
    for q = -1, 1, 2 do   -- brows
      D.push(); D.scale(q, 1)   -- mirrored, so it stays clockwise
      D.shape({2, -31, 10, -40, 46, -42, 40, -35, 14, -34}, c.light)
      D.pop()
    end
    local open = p.mouth_open   -- the beak
    D.translate(0, 25)
    local low = D.mix(c.accent, 0x2A2430FF, 0.25)
    if open > 0.08 then D.blob({-6, 0, 6, 0, 4, 5 + open * 7, 0, 7 + open * 9, -4, 5 + open * 7}, low) end
    D.blob({-7.5, -7, 0, -11, 7.5, -7, 5, 1, 0, 8, -5, 1}, c.accent)
    D.ellipse(-2.4, -6, 1.8, 2.4, 0xFFFFFF80)
  end,
  panel = function(D, c, p, knob, meter)
    local t = now()
    D.ellipse(-14, -51, 22, 22, c.dark)
    D.ellipse(-14, -51, 18.5, 18.5, 0xFFF4D6FF)
    for i = 0, 11 do
      local a = i * math.pi / 6
      local r = i % 3 == 0 and 12.5 or 14.5
      D.line({-14 + math.cos(a) * r, -51 + math.sin(a) * r, -14 + math.cos(a) * 16.5, -51 + math.sin(a) * 16.5}, c.dark, i % 3 == 0 and 2 or 1.2)
    end
    local h, m = (t.hour % 12 + t.min / 60) * math.pi / 6 - math.pi / 2, t.min * math.pi / 30 - math.pi / 2
    D.line({-14, -51, -14 + math.cos(h) * 8.5, -51 + math.sin(h) * 8.5}, c.dark, 3)
    D.line({-14, -51, -14 + math.cos(m) * 13.5, -51 + math.sin(m) * 13.5}, c.hot, 2)
    D.ellipse(-14, -51, 2.4, 2.4, c.dark)
    meter(D, c, p, 11, -73)
    knob(D, 19, -51, 6, 0.35 + p.breath * 0.02)
    knob(D, 35, -51, 6, 0.2 + p.level * 0.7)
    for i = 0, 3 do D.ellipse(15 + i * 8, -35, 2.1, 2.1, c.bands and c.bands[i + 1] or c.dark) end
  end,
  tail = false,   -- the back is wings
  back = function(D, c, p)   -- folded wings, with louvers
    for q = -1, 1, 2 do
      D.push(); D.scale(q, 1)
      D.translate(38, -74); D.rotate(-p.puff * 0.5 - p.level * 0.08); D.translate(-38, 74)
      D.shape(WING, c.shade, nil, nil, true)
      for i = 0, 2 do D.line({48, -54 + i * 14, 61, -50 + i * 14}, D.mix(c.shade, 0x1A1418FF, 0.4), 2.4) end
      D.pop()
    end
  end,
}
