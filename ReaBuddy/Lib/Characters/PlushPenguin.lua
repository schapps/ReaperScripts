-- @noindex
-- Short velvet, with a felt beak and feet. See Plush.lua.

local function penguin(id, name, fur, light, pad, felt)
  return {id = id, name = name, fur = fur, light = light, pad = pad, parts = {legs = {felt}}}
end

return {
  name = "Plush penguin",
  fluff = 0.6, curls = 0.35,
  width = 256, ear_height = 58,
  skins = {   -- pad is the beak, a little darker than the feet
    penguin("classic", "Classic", 0x4E586BFF, 0xFAF8F3FF, 0xE08F3CFF, 0xF2AE5CFF),
    penguin("blue", "Blue", 0x6C97C0FF, 0xF7F9FAFF, 0xDE8A78FF, 0xF2AD9CFF),
    penguin("chick", "Chick", 0xB1B6BFFF, 0xFCFBF8FF, 0x666C79FF, 0x8A909DFF),
    {id = "rainbow", name = "Rainbow", special = true, fur = 0xF0AE70FF, light = 0xFFF4E4FF, pad = 0x8A74BEFF, inner = 0xF8C9C4FF,
      parts = {ears = {0xE8827FFF}, head = {0xE8827FFF, 0xF0AA6CFF, 0xF3D37AFF}, body = {0xF3D37AFF, 0x96CB90FF, 0x7DB5DFFF, 0xA691D6FF},
        arms = {0xF3D37AFF, 0x96CB90FF, 0x7DB5DFFF}, legs = {0x7DB5DFFF, 0xA691D6FF}}},
  },
  head = {0, -40, 24, -37, 43, -20, 49, 5, 43, 27, 23, 39, 0, 41},
  eyes = {22, -2}, light_face = true,
  muzzle = {15, 10, 13},
  ear_pos = {0, -36}, hat_hides_ears = true,
  ear = function(piece, oval, seed, side)   -- one tuft, in the middle
    if side < 0 then return end
    return {fur = piece({-9, 7, -11, -8, -4, -7, 1, -18, 5, -7, 12, -9, 9, 7}, seed, 0, 6, 1.6)}
  end,
  nose = function() end,
  beak = function(D, c, open, smile)
    if open > 0.08 then
      D.ellipse(0, 4 + open * 5, 4 + open * 4, 3 + open * 6, 0x7A3B40FF)
      D.ellipse(0, 6 + open * 7, 3 + open * 2, open * 3, 0xE58E8CFF)
    end
    D.blob({-12, 0, -6, -6, 0, -7.5, 6, -6, 12, 0, 5, 5.5, 0, 7.5, -5, 5.5}, c.pad, D.mix(c.pad, 0x4A2C33FF, 0.3), 1.6)
    if open <= 0.08 then D.curve(-8.5, 0.4 - smile * 0.6, 0, 3 + smile * 2, 8.5, 0.4 - smile * 0.6, 0x33241FFF, 1.8) end
  end,
  fit = {head = {0, 2, 0.88}},
  extra = function(kit)
    local mask = kit.piece(kit.mirrored{0, -13, 10, -22, 26, -23, 39, -8, 40, 12, 29, 30, 0, 36}, 30, 4, 8, 2)
    local tail = kit.piece({-6, -10, 14, -10, 32, -16, 30, -2, 14, 12, -4, 12}, 43, 1)
    return {
      back = function(D, c, p)
        D.translate(42, -14)
        D.rotate(p.head_tilt * 0.5 - p.lean * 0.5 + p.tail)
        kit.draw(D, tail, p.puff, c.fur, c.mark, c.dark)
      end,
      face = function(D, c, p)
        D.translate(p.face_x * 3, p.face_y * 2)
        kit.draw(D, mask, p.puff * 0.5, c.light, c.light_mark, c.light_dark)
      end,
    }
  end,
}
