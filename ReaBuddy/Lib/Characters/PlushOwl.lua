-- @noindex
-- Felt circles around the eyes, and rows of stitched feathers. See Plush.lua.

local function owl(id, name, fur, light, felt, dark)
  return {id = id, name = name, fur = fur, light = light, pad = felt, parts = {ears = {dark}, legs = {felt}}}
end

return {
  name = "Plush owl",
  fluff = 0.8, curls = 0.4,
  width = 246, ear_height = 72,
  skins = {   -- pad: beak and feet
    owl("tawny", "Tawny", 0xA87C55FF, 0xF3E2C6FF, 0xE5A64CFF, 0x7C573CFF),
    owl("snowy", "Snowy", 0xEFEDEAFF, 0xFFFFFFFF, 0x85818CFF, 0xC6C3CBFF),
    owl("dusk", "Dusk", 0x80869AFF, 0xE3E4ECFF, 0xE29F5CFF, 0x5F657BFF),
    {id = "rainbow", name = "Rainbow", special = true, fur = 0xF0AE70FF, light = 0xFFF4E4FF, pad = 0x8A74BEFF, inner = 0xF8C9C4FF,
      parts = {ears = {0xE8827FFF}, head = {0xE8827FFF, 0xF0AA6CFF, 0xF3D37AFF}, body = {0xF3D37AFF, 0x96CB90FF, 0x7DB5DFFF, 0xA691D6FF},
        arms = {0xF3D37AFF, 0x96CB90FF, 0x7DB5DFFF}, legs = {0x7DB5DFFF, 0xA691D6FF}}},
  },
  head = {0, -37, 25, -38, 45, -20, 51, 5, 44, 27, 24, 39, 0, 41},
  eyes = {20, -2}, light_face = true,
  muzzle = {10, 8, 12},
  ear_pos = {34, -30}, ear_out = 0.28, dark_ears = true,
  ear = function(piece, oval, seed, side)
    return {fur = piece({-side * 12, 8, -side * 7, -10, side * 2, -18, side * 8, -33, side * 12, -18, side * 15, -4, side * 12, 10}, seed, 1, 7, 2)}
  end,
  nose = function() end,
  beak = function(D, c, open)
    if open > 0.08 then
      D.ellipse(0, 4 + open * 6, 3.5 + open * 2.5, 3 + open * 6, 0x7A3B40FF)
      D.ellipse(0, 6 + open * 8, 2.5 + open * 1.5, open * 3, 0xE58E8CFF)
    end
    D.blob({-6.5, -4, 0, -8, 6.5, -4, 4.5, 4, 0, 10, -4.5, 4}, c.pad, D.mix(c.pad, 0x4A2C33FF, 0.3), 1.6)
  end,
  chest = function(D, c)
    local ink = D.mix(c.tummy, 0x4A2C33FF, 0.34)
    for row = 0, 3 do
      for i = 0, 2 - row % 2 do
        local x, y = (i - (2 - row % 2) / 2) * 14, -68 + row * 13
        D.curve(x - 4.4, y, x, y + 6, x + 4.4, y, ink, 2)
      end
    end
  end,
  fit = {head = {0, 2, 0.88}, eyes = {20, 13}},
  extra = function(kit)
    local discs, brows = {}, {}
    for q = -1, 1, 2 do
      local c = kit.oval(21.5, 22)
      for i = 1, #c, 2 do c[i] = c[i] + q * 20 end
      discs[q] = kit.piece(c, 30 + q, 0, 7, 1.8)
      brows[q] = kit.piece({q * 1, -6, q * 7, -22, q * 24, -33, q * 38, -33, q * 31, -24, q * 14, -19}, 34 + q, 0, 7, 1.4)
    end
    local tail = kit.piece({-6, -10, 14, -12, 34, -12, 32, -2, 36, 6, 14, 12, -4, 12}, 43, 1)
    return {
      back = function(D, c, p)
        D.translate(40, -14)
        D.rotate(p.head_tilt * 0.5 - p.lean * 0.5 + p.tail)
        kit.draw(D, tail, p.puff, c.ears, c.mark, c.dark)
      end,
      face = function(D, c, p)
        D.push()
        D.translate(p.face_x * 3, p.face_y * 2)
        for q = -1, 1, 2 do kit.draw(D, discs[q], p.puff * 0.5, c.light, c.light_mark, c.light_dark) end
        for q = -1, 1, 2 do kit.draw(D, brows[q], p.puff * 0.5, c.ears, c.mark, c.dark) end
        D.pop()
        -- Yellow felt behind the eyes; the top goes down with the eyelids
        local open = p.eye_open * (1 - p.eye_happy)
        if open < 0.2 then return end
        local r = 11.5 * (1 + math.max(0, open - 1) * 0.5)
        for q = -1, 1, 2 do
          D.ellipse_cut(q * 20 + p.face_x * 6, -2 + p.face_y * 4, r, r, -2 + p.face_y * 4 - (open < 0.93 and 5.2 - 10.4 * (1 - open) or r), 0xF6C957FF)
        end
      end,
    }
  end,
}
