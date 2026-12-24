-- @noindex
-- Soft velour, with a padded shell sewn on the back and a felt plastron. See Plush.lua.
-- The shell is the body color.

local RAINBOW = {ears = {0xE8827FFF}, head = {0xE8827FFF, 0xF0AA6CFF, 0xF3D37AFF}, body = {0xF3D37AFF, 0x96CB90FF, 0x7DB5DFFF, 0xA691D6FF},
  arms = {0xF3D37AFF, 0x96CB90FF, 0x7DB5DFFF}, legs = {0x7DB5DFFF, 0xA691D6FF}}

-- Stitches as dashes along a line
local function stitches(D, x0, y0, x1, y1, n, ink)
  for i = 0, n - 1 do
    local a, b = (i + 0.2) / n, (i + 0.7) / n
    D.line({x0 + (x1 - x0) * a, y0 + (y1 - y0) * a, x0 + (x1 - x0) * b, y0 + (y1 - y0) * b}, ink, 1.3)
  end
end

local plastron, kit_draw
return {
  name = "Plush turtle",
  fluff = 0.5, curls = 0.35,
  width = 256, ear_height = 46,
  skins = {
    {id = "green", name = "Green", fur = 0x9AC47CFF, light = 0xF2E6B4FF, pad = 0x6E9A5AFF, parts = {body = {0x5F8E57FF}}},
    {id = "box", name = "Box", fur = 0xC4AE7CFF, light = 0xF4D985FF, pad = 0x8E6A44FF, parts = {body = {0x8E5E3AFF}}},
    {id = "rainbow", name = "Rainbow", special = true, fur = 0xF0AE70FF, light = 0xFFF4E4FF, pad = 0x8A74BEFF, parts = RAINBOW},
  },
  head = {0, -39, 25, -36, 44, -17, 48, 6, 42, 27, 22, 38, 0, 40},
  eyes = {23, 0},
  muzzle = {26, 12, 18},
  mouth = -7, mouth_width = 1.8,
  ear_pos = {30, -20},
  ear = function() end,   -- none
  nose = function(D) for q = -1, 1, 2 do D.ellipse(q * 4.5, -10, 1.6, 1.2, 0x33241FFF) end end,
  chest = function(D, c, p)
    kit_draw(D, plastron, p.puff * 0.4, c.tummy, c.tummy_mark, c.tummy_dark)
    local ink = D.alpha(0x4A2C33FF, 0.38)
    stitches(D, 0, -82, 0, -8, 10, ink)
    stitches(D, -30, -60, 30, -60, 7, ink)
    stitches(D, -33, -34, 33, -34, 7, ink)
  end,
  fit = {head = {0, 6, 0.86}, buds = {44, 44, side = true}},   -- no ears: earbuds on the sides
  tail = false,   -- the back is a shell, and a foot hides the tail
  extra = function(kit)
    local mirrored = kit.mirrored
    local shell = kit.piece(mirrored{0, -110, 30, -104, 52, -82, 61, -50, 58, -22, 42, -5, 0, -1}, 41, 4, 10, 2)
    local tail = kit.piece({-6, -8, 12, -6, 26, 2, 10, 8, -6, 6}, 43, 0)
    plastron = kit.piece(mirrored{0, -88, 21, -84, 33, -58, 36, -30, 28, -9, 0, -4}, 42, 3, 9, 2)
    kit_draw = kit.draw
    return {
      back = function(D, c, p)
        D.push()
        D.translate(44, -12)
        D.rotate(p.head_tilt * 0.5 - p.lean * 0.5)
        kit.draw(D, tail, p.puff, c.fur, c.mark, c.dark)
        D.pop()
        kit.draw(D, shell, p.puff, c.body, c.mark, c.dark)
        local ink = D.alpha(0x4A2C33FF, 0.4)
        for q = -1, 1, 2 do   -- quilted around the rim
          for _, s in ipairs({{48, -92, 40, -84}, {59, -64, 49, -62}, {60, -36, 50, -38}, {52, -14, 44, -20}}) do
            stitches(D, q * s[1], s[2], q * s[3], s[4], 3, ink)
          end
        end
      end,
      face = function(D, c)
        for _, s in ipairs({{-12, -29, 4.4, 3}, {6, -33, 3.6, 2.6}, {19, -24, 3, 2.2}}) do D.ellipse(s[1], s[2], s[3], s[4], c.dark) end
      end,
    }
  end,
}
