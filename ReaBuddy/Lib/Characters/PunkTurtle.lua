-- @noindex
-- See PunkBear.lua for what goes where. A spiked shell worn like a battle jacket, and a
-- short mohawk on a bald head. The shell is c.s, the darker body color.

local HEAD = {0, -46, -30, -42, -50, -22, -57, 4, -51, 28, -32, 45, 0, 49, 32, 45, 51, 28, 57, 4, 50, -22, 30, -42}
local HAWK = {-12, -38, -22, -62, -8, -56, 0, -84, 8, -56, 22, -64, 12, -38}
local JAW = {-44, 14, -24, 10, 0, 13, 24, 10, 44, 14, 40, 30, 24, 41, 0, 45, -24, 41, -40, 30}
local SHELL = {0, -110, 44, -104, 66, -80, 73, -48, 67, -20, 45, -6, 0, -4, -45, -6, -67, -20, -73, -48, -66, -80, -44, -104}
local SPIKES = {{62, -88, 74, -98, 69, -78}, {72, -62, 86, -60, 73, -46}, {71, -34, 82, -24, 67, -20}}   -- right side
local BOLT = {-6, -84, 10, -84, 3, -66, 13, -66, -8, -38, -1, -59, -10, -59}

return {
  name = "Punk turtle",
  W = 38, height = 316, width = 290, ear_height = 86,
  skins = {
    {id = "green", name = "Green", b = 0x46CC86FF, s = 0x1F8A58FF, hi = 0xB4F5D0FF, h = 0xFF8A2EFF, ac = 0xFFE22EFF, halo = 0xFF3DA0FF, tee = 0x2A2538FF},
    {id = "box", name = "Box", b = 0xC9A35AFF, s = 0x8A5A2AFF, h = 0x35D6FFFF, ac = 0x35D6FFFF, halo = 0x8CF03CFF, tee = 0xF4EFE2FF},
    {id = "rainbow", name = "Rainbow", special = true, b = 0xF4F0FAFF, s = 0xC9BFE0FF, h = 0x5FD96AFF, ac = 0xFF5A5AFF, halo = 0xFF4FA3FF,
      bands = {0xFF5A5AFF, 0xFF9A3CFF, 0xFFE22EFF, 0x5FD96AFF, 0x35B6FFFF, 0xA45CFFFF}},
  },
  head = HEAD, eyes = {24, -12}, mouth = 22, mouth_width = 1.3, fangs = {{0, 9, 7}},   -- the tip of the beak
  behind = function(D, c, p, P)
    if c.hat then return end
    D.push()
    D.translate(0, -40); D.rotate((p.ear_l + p.ear_r) * 0.15); D.scale(1, 1 + p.puff * 0.25 + p.ear_perk * 0.08); D.translate(0, 40)
    P.shape(HAWK, c.h, 6)
    D.pop()
  end,
  face = function(D, c, p, P)
    D.shape(JAW, c.light, nil, nil, true)
    D.ellipse(-6, 7, 2.4, 1.9, P.INK); D.ellipse(6, 7, 2.4, 1.9, P.INK)
    for _, s in ipairs({{-26, -30, 5}, {-12, -36, 3.4}, {38, -22, 4}, {28, -32, 2.6}}) do D.ellipse(s[1], s[2], s[3], s[3] * 0.8, c.s) end
  end,
  over = function() end,
  outfit = function(D, c, p, P)
    if not P.fine then return end
    D.shape(BOLT, c.ac, P.INK, 3, true)
    D.shape({-20, -96, 20, -96, 18, -86, -18, -86}, P.INK)   -- studded collar
    for i = -2, 2 do P.stud(i * 7.5, -91, 2.2) end
  end,
  tail = false,   -- the back is a shell
  back = function(D, c, p, P)
    for q = -1, 1, 2 do
      for _, s in ipairs(SPIKES) do P.shape({q * s[1], s[2], q * s[3], s[4], q * s[5], s[6]}, 0xE9EDF2FF, 4) end
    end
    P.shape(SHELL, c.s, 7)
    if P.fine then   -- plates around the rim
      local seam = D.alpha(P.INK, 0.5)
      for q = -1, 1, 2 do
        for _, s in ipairs({{44, -103, 38, -90}, {66, -80, 56, -74}, {73, -48, 61, -48}, {67, -20, 56, -24}}) do D.line({q * s[1], s[2], q * s[3], s[4]}, seam, 4) end
        D.curve(q * 38, -90, q * 60, -66, q * 56, -24, seam, 4)
      end
    end
  end,
}
