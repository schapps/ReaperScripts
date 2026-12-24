-- @noindex
-- Smooth felt with a big stuffed snout. light is the snout. See Plush.lua.

-- The curl of the tail
local CURL = {}
for i = 0, 22 do
  local t = i / 22
  local a = t * 2.9 * math.pi
  CURL[#CURL + 1] = t * 24 + 9 * math.sin(a)
  CURL[#CURL + 1] = -t * 8 - 9 + 9 * math.cos(a)
end

local function pig(id, name, fur, snout, tummy, hoof, ear)
  return {id = id, name = name, fur = fur, light = snout, pad = snout, tummy = tummy, parts = {ears = {ear}, arms = {fur, fur, hoof}, legs = {fur, hoof}}}
end

return {
  name = "Plush pig",
  fluff = 0.5, curls = 0.35,
  width = 250, ear_height = 58,
  skins = {
    pig("pink", "Pink", 0xF2BBB0FF, 0xE79A94FF, 0xFBE0D8FF, 0xCB8480FF, 0xE5A79CFF),
    pig("black", "Black", 0x625B66FF, 0xDFA19DFF, 0x857C88FF, 0xE9DCD6FF, 0x4A4450FF),
    pig("ginger", "Ginger", 0xD89B68FF, 0xEFB898FF, 0xF2D9BCFF, 0x956244FF, 0xBF7F4CFF),
    {id = "rainbow", name = "Rainbow", special = true, fur = 0xF0AE70FF, light = 0xF2A8A0FF, pad = 0x8A74BEFF, inner = 0xF8C9C4FF, tummy = 0xFFF4E4FF,
      parts = {ears = {0xE8827FFF}, head = {0xE8827FFF, 0xF0AA6CFF, 0xF3D37AFF}, body = {0xF3D37AFF, 0x96CB90FF, 0x7DB5DFFF, 0xA691D6FF},
        arms = {0xF3D37AFF, 0x96CB90FF, 0x7DB5DFFF}, legs = {0x7DB5DFFF, 0xA691D6FF}}},
  },
  head = {0, -38, 27, -36, 46, -16, 51, 7, 44, 28, 24, 39, 0, 41},
  eyes = {26, -3},
  muzzle = {17.5, 12, 11},
  mouth = 10,
  ear_pos = {35, -32}, ear_swing = 0.1, ear_lift = 0.5, ears_front = true,
  ear = function(piece, oval, seed, side)   -- folded over
    return {
      fur = piece({-side * 15, 2, -side * 8, -14, side * 6, -19, side * 19, -9, side * 26, 12, side * 22, 30, side * 10, 20, -side * 2, 12}, seed, 1, 7, 2),
      inner = function(D, c) D.blob({-side * 4, 0, 0, -8, side * 7, -10, side * 14, -2, side * 17, 12, side * 7, 7}, c.pad) end,
    }
  end,
  nose = function(D) for q = -1, 1, 2 do D.ellipse(q * 5.6, 0, 2.7, 4, 0x6A3A3EFF) end end,
  fit = {head = {0, 2, 0.88}},
  extra = function()
    return {
      back = function(D, c, p)
        D.translate(45, -24)
        D.rotate(p.head_tilt * 0.5 - p.lean * 0.5 - p.smile * 0.2 + p.tail)
        D.line(CURL, c.edge, 12)
        D.ellipse(CURL[#CURL - 1], CURL[#CURL], 6, 6, c.edge)
        D.line(CURL, c.fur, 8.4)
        D.ellipse(CURL[#CURL - 1], CURL[#CURL], 4.2, 4.2, c.fur)
      end,
    }
  end,
}
