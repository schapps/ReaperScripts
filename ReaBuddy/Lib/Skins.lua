-- @noindex
-- Skins shared by the five styles: each animal's extra ones, and the special ones everybody can
-- wear. A look is described once and translated into what each style's builder wants. The
-- original colors are still in the species files.
--
-- A look: {id, name, fur, ...}. Ids go in the save file, so never rename one. Colors can be
-- finishes (see Finish.lua). Only fur is required:
--   light    muzzle, tummy and other pale parts     accent   gills, beak, snout, rings, knobs
--   ears, sock (paws), body, belly, mask, line, inner
--   patch    dark fur around the eyes
--   visor, eye   one dark band across both eyes, and the eyes' own color (glowing, on a visor)
--   glow     the Gearheads' screen; knobs, if accent doesn't suit them
--   ink      the Gearheads' mouth, if the fur is dark but not around it
--   sleeves, feet, head, tail, brow   other parts, where the style has them
--   muzzle   a Softie's muzzle, if not light: it moves with the face, so marks on light don't line up
--   punk     {h = hair, ac = accent, halo = outline, tee = shirt, bands = outline in several
--            colors}, and anything else from a Punk skin
--   price    makes it special: sold in the shop, once for every character

return function(F)
  local spot, poly = F.spot, F.poly

  -- Marks -----------------------------------------------------------------------
  local function both(list)   -- the same on the other side
    local out = {}
    for _, o in ipairs(list) do
      out[#out + 1] = o
      local m = {}
      for i = 1, #o, 2 do m[i], m[i + 1] = -o[i], o[i + 1] end
      out[#out + 1] = m
    end
    return out
  end
  local STRIPES = both{
    {-21, -54, -12, -54, -11, -29}, {-66, -20, -64, -11, -41, -10}, {-70, -1, -70, 8, -43, 5}, {-64, 18, -60, 27, -42, 18},
    {-50, -76, -50, -67, -22, -68}, {-52, -60, -52, -53, -27, -55}}
  local function stripes(color)
    local t = {poly(color, -5, -56, 5, -56, 0, -24)}
    for _, s in ipairs(STRIPES) do t[#t + 1] = poly(color, table.unpack(s)) end
    return t
  end
  local function spots(color, at, size)
    local t = {}
    for i, s in ipairs(at) do
      local r = s[3] * (size or 1)
      t[i] = spot(s[1], s[2], r, r * (0.8 + i % 3 * 0.12), s[4] or color, i * 1.3, 0.12)
    end
    return t
  end
  local FEW = {{-38, -33, 8}, {-14, -41, 5}, {22, -38, 9}, {47, -20, 6}, {-54, 2, 6}, {53, 8, 8}, {-41, 25, 7}, {36, 32, 5}, {4, -27, 3.5},
    {-30, -68, 8}, {14, -82, 5}, {32, -62, 7}, {-38, -50, 5}, {-5, -62, 4}, {-36, -8, 4}, {40, -42, 4}, {8, -60, 3}}
  local TINY = {{-44, -24, 2.6}, {-31, -36, 3}, {-15, -43, 2.4}, {0, -35, 3}, {16, -42, 2.6}, {31, -34, 2.8}, {45, -22, 2.6}, {-52, -8, 2.8}, {52, -6, 2.8},
    {-55, 10, 2.4}, {55, 11, 2.4}, {-46, 26, 2.6}, {46, 27, 2.6}, {-18, -27, 2}, {17, -26, 2}, {-34, -62, 2.8}, {-22, -76, 2.6}, {0, -84, 2.4},
    {21, -75, 2.8}, {35, -60, 2.6}, {-38, -46, 2.2}, {38, -44, 2.2}, {-8, -66, 2.2}, {10, -62, 2.2}}

  local function calico(orange, black)
    return {spot(-40, -32, 30, 25, orange, 0.5, 0.12), spot(42, -38, 24, 20, black, -0.5, 0.14), spot(52, 18, 14, 17, orange, 0.3, 0.1),
      spot(-34, -70, 18, 14, black, 0.4, 0.12), spot(34, -62, 17, 15, orange, -0.3, 0.14), spot(-58, 24, 10, 12, black, 0.2, 0.1)}
  end
  local function blotches(color)   -- cow
    return {spot(-44, -30, 25, 20, color, 0.6, 0.16), spot(30, -44, 19, 13, color, 0.2, 0.18), spot(56, 10, 13, 18, color, 0.3, 0.14), spot(-40, 34, 15, 9, color, 0.3, 0.16),
      spot(-38, -66, 16, 13, color, 0.8, 0.16), spot(36, -70, 14, 17, color, 0.2, 0.18)}
  end
  local function sky(list)
    local t = {}
    for i, s in ipairs(TINY) do
      local r = i % 4 == 0 and 2.4 or i % 2 == 0 and 1.5 or 1
      t[i] = i % 4 == 0 and poly(0xFFFFFFFF, s[1], s[2] - r * 1.7, s[1] + r, s[2], s[1], s[2] + r * 1.7, s[1] - r, s[2]) or spot(s[1], s[2], r, r, i % 3 == 0 and 0xFFD9F4FF or 0xE6E4FFFF)
    end
    return t
  end
  -- A quilt: squares of fabric, edge to edge
  local function quilt(colors)
    local t, n = {}, 0
    for row = 0, 5 do
      for col = 0, 4 do
        local x, y = -70 + col * 28, -112 + row * 28
        n = n + 1
        local c = colors[(col * 2 + row * 3) % #colors + 1]
        if c then t[#t + 1] = poly(c, x, y, x + 28, y, x + 28, y + 28, x, y + 28) end
      end
    end
    return t
  end

  -- Everybody's ------------------------------------------------------------------
  local GOLD = F.metal{0xF0B93CFF, 0xFFF0A8FF, 0xB06E14FF}
  local PALE_GOLD = F.metal{0xFCE5A4FF, 0xFFFBE4FF, 0xE3B95CFF, plain = true}
  local CHROME = F.metal{0xAEBBC9FF, 0xF6FAFEFF, 0x5F6E82FF, streak = 0xFFFFFF98}
  local PALE_CHROME = F.metal{0xE4EBF1FF, 0xFFFFFFFF, 0xB4C1CEFF, plain = true}
  local ROSE = F.metal{0xE8A292FF, 0xFFE2D6FF, 0xA85E56FF}
  local PALE_ROSE = F.metal{0xFADFD6FF, 0xFFF8F4FF, 0xE2AFA2FF, plain = true}
  local HOLO = F.foil{0xC7C4F2FF, {{0, 0xFFD0EAFF}, {0.14, 0xE2C6FFFF}, {0.28, 0xB9D2FFFF}, {0.42, 0xB2F2F4FF}, {0.53, 0xC6FBD2FF}, {0.63, 0xFBF7BEFF}, {0.73, 0xFFD2C6FF}, {0.84, 0xF6BEEAFF}, {0.94, 0xCBC2FFFF}}}
  local NIGHT = F.gradient{0x5A3C9AFF, {{0, 0x1E1A48FF}, {0.35, 0x3A2A82FF}, {0.65, 0x7A3A9EFF}, {1, 0xD05A9EFF}}}
  local GALAXY = F.pattern{NIGHT, sky()}
  local SUNSET = F.gradient{0xF0786EFF, {{0, 0xFFD980FF}, {0.3, 0xFFA25EFF}, {0.55, 0xF26B78FF}, {0.8, 0xB25299FF}, {1, 0x6A459EFF}}}
  local AURORA = F.gradient{0x3F9DB8FF, {{0, 0x6A4FC8FF}, {0.3, 0x3F7FD6FF}, {0.6, 0x32BFB0FF}, {1, 0x8DECA0FF}}}
  local COW = F.pattern{0xFBF8F2FF, blotches(0x3B353CFF)}
  local QUILT = F.pattern{0xE9A7A0FF, quilt{0xE9A7A0FF, 0x8FBFC4FF, 0xF2D28CFF, 0xA9C490FF, 0xC4A6D4FF, 0xF6E9D6FF, 0x7FA0CCFF}}

  local SPRINKLES = {}
  for i, s in ipairs(TINY) do   -- tiny bars
    local a, c = i * 1.9, ({0xF2587AFF, 0x4FC4D8FF, 0xFFD34AFF, 0x7CCB6AFF, 0xFFFFFFFF})[i % 5 + 1]
    local dx, dy = math.cos(a) * 3.2, math.sin(a) * 3.2
    local nx, ny = -math.sin(a) * 1.2, math.cos(a) * 1.2
    SPRINKLES[i] = poly(c, s[1] - dx - nx, s[2] - dy - ny, s[1] + dx - nx, s[2] + dy - ny, s[1] + dx + nx, s[2] + dy + ny, s[1] - dx + nx, s[2] - dy + ny)
  end
  local SUNDAE = F.pattern{0xF6A9BAFF, SPRINKLES}
  -- Ash white, with a red stripe from the scalp down over the left eye. The body shares the head's
  -- units, so the same stripe carries on down the chest
  local ASH, WAR = 0xE6E3DDFF, 0xB8242CFF
  local STREAK = {poly(WAR, 13, -62, 28, -62, 29, -20, 28, 4, 25, 30, 15, 30, 17, 4, 14, -20)}   -- over the eye on the face, down the chest on the body
  local MARKED, MARKED_LIGHT = F.pattern{ASH, STREAK}, F.pattern{0xF4F2EEFF, STREAK}   -- on the pale parts too, so it runs unbroken
  -- Burlap: a coarse weave of darker threads, across and down
  local function weave(dark)
    local t = {}
    for y = -113, 58, 7 do t[#t + 1] = poly(dark, -80, y, 80, y, 80, y + 2, -80, y + 2) end
    for x = -78, 78, 9 do t[#t + 1] = poly(dark, x, -116, x + 1.6, -116, x + 1.6, 60, x, 60) end
    return t
  end
  local BURLAP = F.pattern{0xA2693CFF, weave(0x7A482670)}
  local BURLAP_LIGHT = F.pattern{0xB98050FF, weave(0x8A552E70)}
  -- White, with a dark visor over the eyes and blue trim, like a little robot
  local BOT_BLUE, VISOR = 0x2F86E8FF, 0x1A1F2AFF

  local SPECIAL = {
    {id = "cow", name = "Cow", price = 200, fur = COW, light = 0xFBDCD5FF, accent = 0xF0A49AFF, ears = 0x3B353CFF, sock = 0x3B353CFF, mask = 0x3B353CFF, line = 0x453C42FF, inner = 0xF7C9C2FF, glow = 0xFFD9D2FF,
      punk = {h = 0xFF5FA2FF, ac = 0x3CF0A0FF, halo = 0xFF8FC0FF, tee = 0x3CBF8AFF}},
    {id = "sundae", name = "Ice cream", price = 200, fur = SUNDAE, light = 0xFFF6E2FF, accent = 0x7A4B38FF, body = 0xFFF1D2FF, sock = 0x7A4B38FF, ears = 0x7A4B38FF, belly = 0xF8DCA8FF, mask = 0x7A4B38FF, line = 0x7A4048FF, inner = 0xE8B48CFF, glow = 0xFFE9C8FF,
      punk = {h = 0x7A4B38FF, ac = 0x4FD8D0FF, halo = 0xFFF1D2FF, tee = 0xFFF1D2FF}},
    {id = "patchwork", name = "Patchwork", price = 250, fur = QUILT, light = 0xFBF1E0FF, accent = 0xD9705FFF, sock = 0x7FA0CCFF, ears = 0xE9A7A0FF, belly = 0xFBF1E0FF, mask = 0x6F6A9CFF, line = 0x5A4450FF, inner = 0xF2D28CFF, glow = 0xFFE7B4FF,
      punk = {h = 0xFF5A5AFF, ac = 0xFFD23EFF, halo = 0xFFE7B4FF, tee = 0x3F6FC0FF}},
    {id = "sunset", name = "Sunset", price = 250, fur = SUNSET, light = 0xFFF0D8FF, accent = 0xFFC45CFF, mask = 0x7A3A7CFF, line = 0x6A2E58FF, inner = 0xFFD3A8FF, glow = 0xFFE3A0FF,
      punk = {h = 0x7B3FE0FF, ac = 0xFFE22EFF, tee = 0x3A2A6EFF, bands = {0xFFD34AFF, 0xFF9A3CFF, 0xFF5A5AFF, 0xE0489EFF}, halo = 0xFF7A4AFF}},
    {id = "aurora", name = "Aurora", price = 250, fur = AURORA, light = 0xE8FFF2FF, accent = 0xB48CFFFF, mask = 0x2B3A80FF, line = 0x25406CFF, inner = 0xBFF7E0FF, glow = 0xB9FFD9FF,
      punk = {h = 0xC86BFFFF, ac = 0x8CFFB0FF, tee = 0x1E2A5EFF, bands = {0x8CFFB0FF, 0x35E6D0FF, 0x4A9CFFFF, 0x9A6BFFFF}, halo = 0x4FF0C0FF}},
    {id = "galaxy", name = "Galaxy", price = 300, fur = GALAXY, light = 0xC9B6F2FF, accent = 0xFF8FD0FF, mask = 0x17133AFF, line = 0x14102EFF, inner = 0xF2A6DCFF, glow = 0xE6C9FFFF,
      punk = {h = 0xFF6BC8FF, ac = 0x6BE0FFFF, tee = 0x17133AFF, bands = {0x8F6BFFFF, 0xD65CE8FF, 0xFF6BC8FF, 0x6BB0FFFF}, halo = 0xC98CFFFF}},
    {id = "spartan", name = "Ghost of Sparta", price = 300, fur = MARKED, light = MARKED_LIGHT, accent = WAR, ears = 0xD8D4CCFF, sock = 0xD8D4CCFF, mask = 0x8A2026FF, line = 0x3A3436FF, inner = 0xE9C9C4FF, glow = 0xFF8A80FF, knobs = WAR,
      sleeves = ASH,   -- plain, or the stripe would show on an arm in front of the chest
      muzzle = 0xF4F2EEFF,   -- and on a Softie's muzzle, which moves with the face
      punk = {h = 0x2A2426FF, ac = 0xE8333CFF, halo = 0xE8333CFF, tee = 0x5A3A2AFF}},
    {id = "littlebot", name = "Little Robot", price = 300, fur = 0xF5F7FAFF, visor = VISOR, eye = 0x6FD4FFFF, brow = 0x6FD4FFFF, light = 0xFFFFFFFF, belly = BOT_BLUE, accent = BOT_BLUE, ears = BOT_BLUE, sock = BOT_BLUE, feet = BOT_BLUE, tail = BOT_BLUE,
      line = 0x2A303AFF, inner = 0x9CCBFFFF, mask = VISOR, glow = 0x7FD8FFFF, knobs = BOT_BLUE, body = 0xF5F7FAFF,
      punk = {h = BOT_BLUE, ac = 0x4FB4FFFF, halo = 0x4FB4FFFF, tee = 0x1A1F2AFF}},
    {id = "burlap", name = "Burlap", price = 250, fur = BURLAP, light = BURLAP_LIGHT, accent = 0x7A4826FF, line = 0x4A2A16FF, inner = 0xD39C68FF, glow = 0xFFD9A0FF, knobs = 0x7A4826FF,
      punk = {h = 0x5A3318FF, ac = 0xE8546EFF, halo = 0xF2C06AFF, tee = 0x6B7A3AFF}},
    {id = "holo", name = "Holographic", price = 400, fur = HOLO, light = 0xFFFFFFFF, accent = 0x8FE6F2FF, mask = 0x7C78B8FF, line = 0x6A6496FF, inner = 0xFFE0F2FF, glow = 0xE6F8FFFF,
      punk = {h = 0xFF9AE0FF, ac = 0x7CF0FFFF, tee = 0x5A4FA8FF, bands = {0xFFB0E0FF, 0xB9C6FFFF, 0xA8F4F0FF, 0xFFF3A8FF}, halo = 0xE0C8FFFF}},
    {id = "rosegold", name = "Rose gold", price = 400, fur = ROSE, light = PALE_ROSE, accent = 0xB5685CFF, mask = 0x8A4A44FF, line = 0x6E3836FF, inner = 0xFFE3D9FF, glow = 0xFFDCD0FF,
      punk = {h = 0xFFC6B5FF, ac = 0xFFE9DFFF, halo = 0xFFD2C4FF, tee = 0x6E2F3CFF}},
    {id = "chrome", name = "Chrome", price = 400, fur = CHROME, light = PALE_CHROME, accent = 0x66758AFF, mask = 0x48566AFF, line = 0x36404FFF, inner = 0xEDF3F8FF, glow = 0xD6F0FFFF,
      punk = {h = 0xDCE6F0FF, ac = 0x4FC8FFFF, halo = 0xF2F8FFFF, tee = 0x27303EFF}},
    {id = "gold", name = "Gold", price = 500, fur = GOLD, light = PALE_GOLD, accent = 0xB97A1CFF, mask = 0x8A5A14FF, line = 0x6B4310FF, inner = 0xFFF0BEFF, glow = 0xFFF0B4FF,
      punk = {h = 0xFFE38AFF, ac = 0xFFF1C0FF, halo = 0xFFE27AFF, tee = 0x3A2A1AFF}},
  }

  -- Each animal's ----------------------------------------------------------------
  local CREAM, INK = 0xFFF8ECFF, 0x3B363FFF
  local CRESCENT = {poly(0xF8E3B0FF, -30, -72, -21, -75, 2, -62, 0, -52), poly(0xF8E3B0FF, 30, -72, 21, -75, -2, -62, 0, -52)}
  local LOOKS = {
    bear = {
      {id = "panda", name = "Panda", fur = 0xF7F4EEFF, light = 0xFFFFFFFF, ears = 0x46414BFF, sock = 0x46414BFF, belly = 0xFFFFFFFF, patch = 0x4E4954FF, line = 0x3F3A44FF, inner = 0x8C8590FF, accent = 0x58B07AFF, glow = 0xC9FFD9FF,
        punk = {h = 0x3CE07AFF, ac = 0x3CE07AFF, halo = 0x3CE07AFF, tee = 0xE8334FFF}},
      {id = "polar", name = "Polar", fur = 0xEFF3F7FF, light = 0xFFFFFFFF, line = 0x66788FFF, inner = 0xBFD3E6FF, accent = 0x5AA9E0FF, glow = 0xBDEBFFFF, punk = {h = 0x35B6FFFF, ac = 0x35B6FFFF, halo = 0x8CE8FFFF, tee = 0x1F5FA8FF}},
      {id = "moon", name = "Moon bear", fur = F.pattern{0x4A434DFF, CRESCENT}, light = 0xC9A888FF, belly = F.pattern{0x5A525DFF, CRESCENT}, line = 0x231E28FF, inner = 0x8A7A80FF, accent = 0xF2CF7AFF, glow = 0xFFEBB0FF,
        punk = {h = 0xFFE27AFF, ac = 0xFFE27AFF, halo = 0xFFE27AFF, tee = 0x3F51A8FF}},
    },
    fox = {
      {id = "charcoal", name = "Charcoal", fur = 0x5C6270FF, light = 0xE8EBF0FF, sock = 0x34363FFF, line = 0x2A2C36FF, inner = 0xB9A8B0FF, accent = 0xB9C4D4FF, glow = 0xDDEBFFFF, punk = {b = 0x565F7CFF, h = 0xFF3D7FFF, ac = 0x8CF0E0FF, halo = 0xB9C8FFFF, tee = 0xF4EFE2FF}},
      {id = "fennec", name = "Fennec", fur = 0xF0D3A4FF, light = 0xFFFBF2FF, sock = 0xD9A66CFF, line = 0x7F5B3AFF, inner = 0xF6BBA8FF, accent = 0x4FA79BFF, glow = 0xFFE9C0FF, punk = {h = 0x19C9B8FF, ac = 0xFF7A4AFF, halo = 0x19C9B8FF, tee = 0xF4EFE2FF}},
      {id = "ember", name = "Ember", fur = F.gradient{0xF0703AFF, {{0, 0xFFD65AFF}, {0.4, 0xFF8F3CFF}, {0.7, 0xE2482EFF}, {1, 0x8A2230FF}}}, light = 0xFFF0CCFF, sock = 0x4A1E28FF, line = 0x5A1E20FF, inner = 0xFFD98AFF, accent = 0xFFC83CFF, glow = 0xFFD060FF,
        punk = {h = 0xFFE22EFF, ac = 0xFFE22EFF, halo = 0xFF8A2EFF, bands = {0xFFE22EFF, 0xFF9A2EFF, 0xFF4A2EFF}, tee = 0x3A2230FF}},
    },
    rabbit = {
      {id = "dutch", name = "Dutch", fur = F.pattern{0xFCF8F3FF, {spot(-47, -14, 25, 36, 0x57505CFF, 0.2, 0.05), spot(47, -14, 25, 36, 0x57505CFF, -0.2, 0.05)}}, light = 0xFFFFFFFF, ears = 0x57505CFF, line = 0x453E48FF, inner = 0xF3B8B8FF, accent = 0xF08A94FF, glow = 0xFFD2DAFF, punk = {h = 0xFF3D9AFF, ac = 0xFFE22EFF, halo = 0xFF6DB3FF}},
      {id = "harlequin", name = "Harlequin", fur = F.pattern{0xE9A25AFF, {poly(0x4A3F46FF, 0, -60, 80, -60, 80, 4, 0, 4), poly(0x4A3F46FF, -80, 4, 0, 4, 0, 60, -80, 60), poly(0x4A3F46FF, -60, -76, 0, -76, 0, -60, -60, -60)}}, light = 0xFCEBD2FF, ears = 0x4A3F46FF, line = 0x3C2C2CFF, inner = 0xF3C0A0FF, accent = 0xE9A25AFF, sock = 0xE9A25AFF, glow = 0xFFD9A0FF, punk = {h = 0x35D6FFFF, ac = 0xFF8A3CFF, halo = 0xFF8A3CFF}},
      {id = "strawberry", name = "Strawberry", fur = F.pattern{0xF0697CFF, spots(0xFFE3A0FF, TINY, 0.75)}, light = 0xFFE8E4FF, ears = 0x86BF6AFF, line = 0x7C2A3CFF, inner = 0xC9E6A8FF, accent = 0x86BF6AFF, sock = 0x86BF6AFF, glow = 0xFFD2D8FF, punk = {h = 0x5FD14AFF, ac = 0x5FD14AFF, halo = 0xFF7A94FF, tee = 0x2F8A3CFF}},
    },
    frog = {
      {id = "dart", name = "Poison dart", fur = F.pattern{0x3C8FE0FF, spots(0x1D2A50FF, FEW), limb = 0x1D2A50FF}, light = 0xBFE4FFFF, sock = 0x24408AFF, line = 0x16264EFF, inner = 0x6FB8F0FF, accent = 0xF2D23CFF, glow = 0x9BE0FFFF, punk = {h = 0xFFE22EFF, ac = 0xFFE22EFF, halo = 0xFFE22EFF, tee = 0x1D2A50FF}},
      {id = "treefrog", name = "Tree frog", fur = F.pattern{0x7FCB4CFF, {spot(-50, -66, 18, 22, 0x3F7FD0FF, 0.1), spot(50, -66, 18, 22, 0x3F7FD0FF, -0.1)}}, light = 0xFBF6DAFF, sock = 0xF5893CFF, line = 0x2E5A2EFF, inner = 0xFFC48AFF, accent = 0xF5893CFF, ears = 0x6AB23AFF, glow = 0xFFC08AFF, punk = {h = 0xFF5A2BFF, ac = 0x2E7BFFFF, halo = 0xFF8A2EFF, tee = 0xF4EFE2FF, paw = 0xFF8A2EFF}},
      {id = "tomato", name = "Tomato", fur = F.gradient{0xE8593CFF, {{0, 0xF8923EFF}, {0.45, 0xEE5A3AFF}, {1, 0xB92E36FF}}}, light = 0xFFE3B4FF, line = 0x6E1E22FF, inner = 0xFFB884FF, accent = 0x6DB45AFF, glow = 0xFFD39AFF, punk = {h = 0x5FD14AFF, ac = 0x5FD14AFF, halo = 0xFFB02EFF, tee = 0x1F6A4AFF}},
    },
    beaver = {
      {id = "ebony", name = "Ebony", fur = 0x5A4C4EFF, light = 0xC7A58AFF, tail = 0x3A3034FF, line = 0x2A2024FF, inner = 0xA08078FF, accent = 0xE0734AFF, glow = 0xFFC59AFF, punk = {h = 0xFF7A2BFF, ac = 0xFF7A2BFF, halo = 0xFF7A2BFF, tee = 0xF4EFE2FF}},
      {id = "lumberjack", name = "Lumberjack", fur = 0xA8714AFF, light = 0xEBCBA2FF, tail = 0x6A4636FF, line = 0x482A22FF, accent = 0xC8383CFF, glow = 0xFFD0A8FF,
        body = F.pattern{0xC8383CFF, {poly(0x6E1E2AFF, -60, -82, 60, -82, 60, -75, -60, -75), poly(0x6E1E2AFF, -60, -60, 60, -60, 60, -53, -60, -53), poly(0x6E1E2AFF, -60, -38, 60, -38, 60, -31, -60, -31), poly(0x6E1E2AFF, -60, -16, 60, -16, 60, -9, -60, -9),
          poly(0x4A1420B0, -35, -100, -28, -100, -28, 10, -35, 10), poly(0x4A1420B0, 28, -100, 35, -100, 35, 10, 28, 10)}}, sleeves = 0xC8383CFF,
        punk = {h = 0xD92A4AFF, ac = 0xFFD23EFF, halo = 0xFF5A4BFF, tee = 0xF4EFE2FF}},
      {id = "river", name = "River", fur = F.gradient{0x3F9AA8FF, {{0, 0x8FE0CCFF}, {0.5, 0x3FA3B4FF}, {1, 0x2A5C94FF}}}, light = 0xE2F8EEFF, tail = 0x2F6F8AFF, line = 0x1E4560FF, inner = 0xB4EEDCFF, accent = 0xF2B04FFF, glow = 0xC2FFF0FF, punk = {h = 0xFF8A4AFF, ac = 0xFFD23EFF, halo = 0x4FF0E0FF, tee = 0x1F3F78FF}},
    },
    shark = {
      {id = "tiger", name = "Tiger shark", fur = F.pattern{0x86A3ACFF, stripes(0x46606CFF), limb = 0x46606CFF}, light = 0xF6F7F0FF, line = 0x2E444EFF, inner = 0xC2D3D6FF, accent = 0xF2A03CFF, glow = 0xFFD9A0FF, punk = {h = 0xFF8A2EFF, ac = 0xFF8A2EFF, halo = 0xFF8A2EFF, tee = 0xF4EFE2FF}},
      {id = "whale", name = "Whale shark", fur = F.pattern{0x3D5C86FF, spots(0xCFE6F6FF, TINY)}, light = 0xF2F8FCFF, line = 0x1E3050FF, inner = 0x86AACCFF, accent = 0x5FD0E0FF, glow = 0xC4F2FFFF, punk = {h = 0x35E6F0FF, ac = 0x35E6F0FF, halo = 0x8CE0FFFF, tee = 0xF4EFE2FF}},
      {id = "lemonshark", name = "Lemon shark", fur = 0xF0D262FF, light = 0xFFFBE4FF, line = 0x7A5E28FF, inner = 0xFFE9A0FF, accent = 0x4FA7C0FF, glow = 0xFFF6B0FF, punk = {h = 0x2E9BFFFF, ac = 0x2E9BFFFF, halo = 0x2E9BFFFF, tee = 0xF4EFE2FF}},
    },
    cat = {
      {id = "calico", name = "Calico", fur = F.pattern{0xFDF8F0FF, calico(0xEBA050FF, 0x4E454CFF)}, light = 0xFFFFFFFF, ears = 0x4E454CFF, accent = 0xEBA050FF, line = 0x54444AFF, inner = 0xF6C3C0FF, glow = 0xFFDDAAFF, punk = {h = 0xFF8A2EFF, ac = 0x19C9B8FF, halo = 0x19E0C8FF, tee = 0xFFD23EFF}},
      {id = "tuxedo", name = "Tuxedo", fur = F.pattern{0x4B4752FF, {spot(0, 34, 34, 27, 0xFDFAF5FF), poly(0xFDFAF5FF, -7, 12, 0, -14, 7, 12)}}, light = 0xFDFAF5FF, sock = 0xFDFAF5FF, accent = 0x4B4752FF, ears = 0x4B4752FF, line = 0x221F28FF, inner = 0xF3B4B4FF, glow = 0xE4FFC4FF, knobs = 0xE8334FFF, ink = 0x23272BFF, brow = 0x8E8896FF, punk = {h = 0x4B4752FF, ac = 0xE8334FFF, halo = 0xFFFFFFFF, tee = 0xFDFAF5FF}},
      {id = "tabby", name = "Tabby", fur = F.pattern{0xB99C7CFF, stripes(0x6B5443FF), limb = 0x6B5443FF}, light = 0xF8ECD8FF, accent = 0x6B5443FF, ears = 0xA5876AFF, line = 0x4A382EFF, inner = 0xF0BFAEFF, glow = 0xE8F5A8FF, punk = {h = 0x9BE03CFF, ac = 0xFF5A2BFF, halo = 0x9BE03CFF, tee = 0xF4EFE2FF}},
      {id = "siamese", name = "Siamese", fur = F.pattern{0xF5E8D2FF, {spot(0, 16, 36, 27, 0xA07A64FF), spot(0, 18, 27, 20, 0x7E5C4CFF)}}, light = 0xFFF8EAFF, sock = 0x7E5C4CFF, accent = 0x7E5C4CFF, ears = 0x7E5C4CFF, line = 0x4E3A34FF, inner = 0xC79A88FF, glow = 0x9AD8FFFF, punk = {h = 0x7E5C4CFF, ac = 0x35B6FFFF, halo = 0x35B6FFFF, tee = 0x2F5FA8FF}},
    },
    dog = {
      {id = "dalmatian", name = "Dalmatian", fur = F.pattern{0xFCFAF6FF, spots(0x3B363FFF, FEW, 0.8)}, light = 0xFFFFFFFF, body = F.pattern{0xFCFAF6FF, spots(0x3B363FFF, FEW, 0.8)}, ears = INK, sock = 0xFCFAF6FF, line = 0x3F3A44FF, inner = 0xE9A9A0FF, accent = 0xE8443CFF, glow = 0xFFD0C4FF, punk = {h = 0xFF3D3DFF, ac = 0xFF3D3DFF, halo = 0xFF5A5AFF, tee = 0xD92A3AFF}},
      {id = "husky", name = "Husky", fur = 0x7C8797FF, light = 0xFAFBFCFF, body = 0x66707FFF, ears = 0x4F5866FF, sock = 0xFAFBFCFF, line = 0x2F3744FF, inner = 0xC8B2B8FF, accent = 0x5AB4E8FF, glow = 0x9ADFFFFF, punk = {h = 0x35D6FFFF, ac = 0x35D6FFFF, halo = 0x8CE8FFFF, tee = 0x22304EFF}},
      {id = "chocolate", name = "Chocolate", fur = 0x8A5B42FF, light = 0xF2DCC2FF, body = 0x6A4232FF, ears = 0x5A3628FF, sock = 0xF2DCC2FF, line = 0x3A221CFF, inner = 0xD9A090FF, accent = 0xF08A9AFF, glow = 0xFFD6C0FF, punk = {h = 0xFF7AB0FF, ac = 0x3CE0C0FF, halo = 0xFF7AB0FF, tee = 0x2E2238FF}},
    },
    otter = {
      {id = "cocoa", name = "Cocoa", fur = 0x55403AFF, light = 0xF6E4CCFF, head = 0x9A745CFF, belly = 0x7E6152FF, line = 0x2E1F1CFF, inner = 0xC79C88FF, accent = 0xF0B060FF, glow = 0xFFDDA8FF, punk = {h = 0x35B6FFFF, ac = 0xFF8A2EFF, halo = 0xFFB02EFF, tee = 0xFF8A2EFF}},
      {id = "kelp", name = "Kelp", fur = F.gradient{0x5B8F6AFF, {{0, 0xCFE39AFF}, {0.45, 0x7DB57AFF}, {1, 0x2F6B62FF}}}, light = 0xF4F9DCFF, line = 0x23483EFF, inner = 0xD6E8A8FF, belly = 0xA9CC8CFF, accent = 0xF08A6BFF, glow = 0xDFFFC0FF, punk = {h = 0xFF7A5AFF, ac = 0xFFE22EFF, halo = 0xB8F52EFF, tee = 0x2E8AB0FF}},
      {id = "coral", name = "Coral", fur = 0xE8836FFF, light = 0xFFF3E6FF, head = 0xFBC9B2FF, belly = 0xF6AE98FF, line = 0x7C3A3CFF, inner = 0xFFD9CCFF, accent = 0x3FB8B0FF, glow = 0xFFE0D0FF, punk = {h = 0x19C9B8FF, ac = 0xFFE22EFF, halo = 0x35E6E0FF, tee = 0x1F9AA8FF}},
    },
    redpanda = {
      {id = "snow", name = "Snow", fur = 0xF3EEEAFF, light = 0xFFFFFFFF, sock = 0xC9573AFF, belly = 0xE9A58CFF, line = 0x6A4640FF, inner = 0xF0B8A4FF, accent = 0xE58A68FF, glow = 0xFFD9C8FF, punk = {h = 0xFF4A2BFF, ac = 0x12A88AFF, halo = 0xFF7A5AFF, tee = 0xF4EFE2FF}},
      {id = "autumn", name = "Autumn", fur = F.gradient{0xD8692EFF, {{0, 0xF4C04AFF}, {0.4, 0xE5812FFF}, {0.75, 0xB8402EFF}, {1, 0x6E2A3AFF}}}, light = 0xFFF2D6FF, sock = 0x5A2434FF, belly = 0x8A3A34FF, line = 0x4A1C24FF, inner = 0xE8B070FF, accent = 0xF8D070FF, glow = 0xFFE09AFF, punk = {h = 0xFFC62EFF, ac = 0x8CB83CFF, halo = 0xFFB02EFF, tee = 0xF4EFE2FF}},
      {id = "matcha", name = "Matcha", fur = 0xA3BF7AFF, light = 0xFBFBE8FF, sock = 0x5A6E44FF, belly = 0x7D9760FF, line = 0x3C4C2EFF, inner = 0xCFDCA8FF, accent = 0xE4EEC2FF, glow = 0xEAFFC0FF, punk = {b = 0x8CC850FF, h = 0xFF8FB8FF, ac = 0xFF5FA2FF, halo = 0xFFB0D0FF, tee = 0xF4EFE2FF}},
    },
    penguin = {
      {id = "emperor", name = "Emperor", fur = F.pattern{0x3C424FFF, {spot(-52, 8, 13, 19, 0xF8C23EFF), spot(52, 8, 13, 19, 0xF8C23EFF), spot(0, -78, 34, 12, 0xF8C23EFF)}}, light = 0xFFFDF6FF, line = 0x1C202AFF, inner = 0x6A7080FF, accent = 0xE8833CFF, feet = 0x4A505EFF, glow = 0xFFE7A0FF, punk = {h = 0xFFC62EFF, ac = 0xFF8A2EFF, halo = 0xFFC62EFF, tee = 0xF4EFE2FF}},
      {id = "mint", name = "Mint", fur = 0x8FD6BEFF, light = 0xFAFFFCFF, line = 0x35665AFF, inner = 0xD8F5EAFF, accent = 0x8A5A48FF, glow = 0xD2FFEEFF, punk = {h = 0x7A4B38FF, ac = 0xFF7AB0FF, halo = 0x8CFFD8FF, tee = 0xF4EFE2FF}},
      {id = "watermelon", name = "Watermelon", fur = F.pattern{0x57A85AFF, stripes(0x2F7444FF), limb = 0x2F7444FF}, light = F.pattern{0xFB7F86FF, spots(0x4A2A34FF, TINY, 0.7)}, line = 0x1F4C30FF, inner = 0xC9EFA0FF, accent = 0xC9E88AFF, glow = 0xFFC4CAFF, punk = {h = 0xFF4F6EFF, ac = 0xB8F52EFF, halo = 0xFF6B86FF, tee = 0xF4EFE2FF}},
    },
    axolotl = {
      {id = "white", name = "White", fur = 0xFBF3F2FF, light = 0xFFFFFFFF, accent = 0xF08A9CFF, line = 0x8A5A68FF, inner = 0xFBD3D8FF, glow = 0xFFD8E0FF, punk = {h = 0xFF3D7FFF, ac = 0x35B6FFFF, halo = 0xFF7AB0FF, tee = 0x35B6FFFF}},
      {id = "shadow", name = "Shadow", fur = 0x55506AFF, light = 0xA79FC4FF, accent = 0x8A5AC8FF, line = 0x262238FF, inner = 0x8C84B0FF, glow = 0xD8C0FFFF, punk = {b = 0x4B4378FF, h = 0xA45CFFFF, ac = 0x8CF03CFF, halo = 0xA45CFFFF, tee = 0x8CF03CFF}},
      {id = "lagoon", name = "Lagoon", fur = F.pattern{F.gradient{0x5CC0CCFF, {{0, 0xA6EEDCFF}, {0.5, 0x5FC6D2FF}, {1, 0x3F82C4FF}}}, spots(0x2F7FA8FF, TINY, 0.8)}, light = 0xEAFFF8FF, accent = 0x9A6BD8FF, line = 0x24587AFF, inner = 0xC8F5ECFF, glow = 0xC4FFF6FF, punk = {h = 0xC04FFFFF, ac = 0xFF8A4AFF, halo = 0x4FF0E0FF, tee = 0xFFE22EFF}},
    },
    owl = {
      {id = "barn", name = "Barn", fur = F.pattern{0xDBA862FF, spots(0x9A7450FF, TINY, 0.8)}, light = 0xFFFBF2FF, ears = 0xC48D48FF, accent = 0xE9C7A0FF, line = 0x6B4A2CFF, inner = 0xF3D6A8FF, glow = 0xFFE8B8FF, punk = {h = 0xA8641EFF, ac = 0xFFD23EFF, halo = 0xFFD98AFF, tee = 0x7A2E3EFF, eye = 0xFFE22EFF}},
      {id = "berry", name = "Berry", fur = F.gradient{0x9460B8FF, {{0, 0xE58AC0FF}, {0.5, 0x9A66C4FF}, {1, 0x53489CFF}}}, light = 0xFBE9F8FF, ears = 0x6B4A9CFF, accent = 0xFFC45CFF, line = 0x3C2A62FF, inner = 0xF0C0E4FF, glow = 0xFFD0F0FF, punk = {h = 0x5A35B0FF, ac = 0xFFD23EFF, halo = 0xFF7AD0FF, tee = 0x1F7A8CFF, eye = 0xFFE22EFF}},
      {id = "forest", name = "Forest", fur = 0x64875AFF, light = 0xEAF0D2FF, ears = 0x45613FFF, accent = 0xE8A24AFF, line = 0x263B26FF, inner = 0xC2D6A4FF, glow = 0xE2FFB8FF, punk = {h = 0x2F5F38FF, ac = 0xFFD23EFF, halo = 0x9BF03CFF, tee = 0x8A4A2AFF, eye = 0xFFE22EFF}},
    },
    pig = {
      {id = "spotted", name = "Spotted", fur = F.pattern{0xF8C4B8FF, blotches(0x5A4E56FF)}, light = 0xFFE9E1FF, accent = 0xF09A96FF, sock = 0x5A4E56FF, line = 0x5E3C44FF, inner = 0xF09A96FF, ears = 0xE5A79CFF, glow = 0xFFDCD2FF, punk = {h = 0xFFE22EFF, ac = 0xFF3D7FFF, halo = 0xFFE22EFF, tee = 0xF4EFE2FF, ear = 0xF2606BFF, jeans = 0x7A3FC0FF}},
      {id = "saddleback", name = "Saddleback", fur = F.pattern{0x4E4854FF, {poly(0xF8C0B6FF, -70, -88, 70, -88, 70, -56, -70, -56)}}, light = 0x7A707CFF, accent = 0xF0A09AFF, sock = 0xF8C0B6FF, line = 0x241F2AFF, inner = 0xE89A98FF, ears = 0x3C3742FF, glow = 0xFFC9C4FF, punk = {h = 0x35E6F0FF, ac = 0x35E6F0FF, halo = 0x35E6F0FF, tee = 0xFF9C9CFF, ear = 0xFF8C9AFF, jeans = 0x2F5F8AFF}},
      {id = "porcelain", name = "Porcelain", fur = F.pattern{0xF6F8FBFF, spots(0x4A78C4FF, {{-42, -27, 4}, {-42, -35.5, 3.4}, {-42, -18.5, 3.4}, {-50.5, -27, 3.4}, {-33.5, -27, 3.4}, {42, 30, 3.4}, {49, 24, 2.8}, {46, 36, 2.6}, {30, -40, 3}, {38, -35, 2.4}, {-32, -68, 4}, {-32, -76, 3}, {-32, -60, 3}, {-40, -68, 3}, {-24, -68, 3}, {34, -60, 3}})}, light = 0xFFFFFFFF, accent = 0x7FA6E0FF, sock = 0x4A78C4FF, line = 0x2F4A7CFF, inner = 0xA9C4ECFF, ears = 0xDCE7F6FF, glow = 0xC9E0FFFF, punk = {h = 0x2E6BFFFF, ac = 0xFFD23EFF, halo = 0x5AA0FFFF, tee = 0xF4EFE2FF, ear = 0x7FB0FFFF, jeans = 0x2747A0FF}},
    },
    koala = {
      {id = "eucalyptus", name = "Eucalyptus", fur = F.gradient{0x8FB59AFF, {{0, 0xC2DCBCFF}, {0.5, 0x93BBA0FF}, {1, 0x5C8C84FF}}}, light = 0xF4FAEEFF, line = 0x38564CFF, inner = 0xE2F0D4FF, accent = 0x5FA86AFF, glow = 0xD4FFD8FF, punk = {h = 0x2FC46AFF, ac = 0x1F8A50FF, halo = 0x8CF0A0FF, tee = 0xF4EFE2FF}},
      {id = "lavender", name = "Lavender", fur = 0xB9A6D8FF, light = 0xFAF5FFFF, line = 0x54447AFF, inner = 0xEFD9F5FF, accent = 0x7E5FB8FF, glow = 0xEBD8FFFF, punk = {h = 0xFFE22EFF, ac = 0x7B3FE0FF, halo = 0xD08CFFFF, tee = 0xF4EFE2FF}},
      {id = "cream", name = "Cream", fur = 0xF3E6D4FF, light = 0xFFFFFFFF, line = 0x7A6250FF, inner = 0xF6CFC4FF, accent = 0xE58E7CFF, glow = 0xFFE4D0FF, punk = {h = 0xFF5F7AFF, ac = 0x12A88AFF, halo = 0xFF8A9AFF, tee = 0xF4EFE2FF}},
    },
    raccoon = {
      {id = "cinnamon", name = "Cinnamon", fur = 0xD98E5AFF, light = 0xFFF4E4FF, mask = 0x7A3E2CFF, sock = 0x7A3E2CFF, line = 0x4E261CFF, inner = 0xF0BE98FF, accent = 0x3F9A8CFF, glow = 0xFFDDB0FF, punk = {h = 0x19C9B8FF, ac = 0xFFE22EFF, halo = 0x19E0C8FF, tee = 0x35305AFF}},
      {id = "blonde", name = "Blonde", fur = 0xF3E8D2FF, light = 0xFFFFFFFF, mask = 0xBD9B74FF, sock = 0xBD9B74FF, line = 0x75593EFF, inner = 0xF3C9B4FF, accent = 0xE88A5AFF, glow = 0xFFEAC0FF, punk = {h = 0xFF5FA2FF, ac = 0x35D6FFFF, halo = 0xFF8FC0FF, tee = 0x35305AFF}},
      {id = "blueberry", name = "Blueberry", fur = 0x8FA0DAFF, light = 0xF2F3FFFF, mask = 0x3F3F86FF, sock = 0x3F3F86FF, line = 0x28285CFF, inner = 0xC8C6F2FF, accent = 0xE87AB0FF, glow = 0xDCDCFFFF, punk = {h = 0xFF4FA3FF, ac = 0xFFD23EFF, halo = 0x6B8CFFFF, tee = 0x2A2560FF}},
    },
    turtle = {   -- body: the shell
      {id = "sea", name = "Sea", fur = 0x8CC6B6FF, body = 0x3F7F76FF, light = 0xF4F1D4FF, line = 0x1E4642FF, inner = 0xCBE8DCFF, accent = 0xF2C46AFF, glow = 0xC8FFF0FF, punk = {h = 0x35E6F0FF, ac = 0xFFD23EFF, halo = 0x35E6F0FF, tee = 0x1F5FA8FF}},
      {id = "painted", name = "Painted", fur = 0x5F6456FF, body = 0x3D4339FF, light = 0xF7B046FF, line = 0x1E2119FF, inner = 0xE9C680FF, accent = 0xE8563AFF, glow = 0xFFE0A0FF, punk = {h = 0xFF4A2BFF, ac = 0xFFD23EFF, halo = 0xFF8A2EFF, tee = 0x2E2238FF}},
      {id = "tortoise", name = "Tortoise", fur = 0xCDB68CFF, body = F.pattern{0x8E6236FF, spots(0xD9A653FF, FEW, 0.7)}, light = 0xF2E2B8FF, line = 0x4A3220FF, inner = 0xE8D4AAFF, accent = 0xD9A653FF, glow = 0xFFE6B4FF, punk = {h = 0xFFC62EFF, ac = 0x8CB83CFF, halo = 0xFFC62EFF, tee = 0x5A3A22FF}},
    },
  }

  -- Into each style --------------------------------------------------------------
  local function mix(a, b, t)
    local out = 0
    for s = 0, 24, 8 do
      local x, y = (a >> s) & 0xFF, (b >> s) & 0xFF
      out = out | math.floor(x + (y - x) * t + 0.5) << s
    end
    return out
  end
  local function finished(color) return F.list[color] ~= nil end
  -- Pushes a color away from grey, for the Punks
  local function loud(color)
    if finished(color) then return color end
    local r, g, b = color >> 24, color >> 16 & 0xFF, color >> 8 & 0xFF
    local mid = (r + g + b) / 3
    local function ch(v) return math.max(0, math.min(255, math.floor(mid + (v - mid) * 1.45 + 0.5))) end
    return ch(r) << 24 | ch(g) << 16 | ch(b) << 8 | 0xFF
  end

  local CONVERT = {}
  CONVERT["RoundBody.lua"] = function(l)
    return {fur = l.fur, light = l.light, accent = l.accent, ears = l.ears, sock = l.sock, body = l.body, belly = l.belly, head = l.head, tail = l.tail, finished = finished(l.fur),
      arms = l.sleeves, feet = l.feet, mask = l.mask, line = l.line, inner = l.inner, patch = l.patch, brow = l.brow, visor = l.visor, eye = l.eye}
  end
  CONVERT["Polygon.lua"] = CONVERT["RoundBody.lua"]
  -- How a plush is cut from its colors differs a little per animal
  CONVERT["Plush.lua"] = function(l, animal)
    local fur, paw = l.fur, l.sock or l.fur
    local pad = l.sock and l.inner or l.accent or mix(fur, 0x3A2030FF, 0.35)
    local light = l.light or mix(fur, 0xFFF3E0FF, 0.6)
    local parts = {arms = l.sleeves and {l.sleeves, l.sleeves, l.sock or fur} or l.sock and {fur, fur, paw} or nil, legs = l.sock and {fur, paw} or nil,
      ears = l.ears and {l.ears} or nil, body = l.body and {l.body} or nil, head = l.head and {l.head} or nil}
    local tummy = l.belly
    if animal == "penguin" or animal == "owl" then
      pad = l.accent
      parts.arms, parts.legs = nil, {l.feet or mix(l.accent, 0xFFFFFFFF, 0.15)}
      parts.ears = animal == "owl" and {l.ears or mix(fur, 0x4A2C33FF, 0.35)} or nil
    elseif animal == "axolotl" then pad, parts.ears, parts.arms, parts.legs = l.accent, {l.accent}, nil, nil
    elseif animal == "pig" then
      light, tummy, pad = l.accent, l.light, l.accent
      parts.ears = {l.ears or mix(fur, 0x4A2C33FF, 0.18)}
    elseif animal == "raccoon" then parts.ears = {light}
    elseif animal == "redpanda" then parts.ears = {light}; tummy = l.belly or l.mask or l.sock
    elseif animal == "beaver" then pad = l.tail or pad
    elseif animal == "cat" then pad = l.ears or l.accent; parts.ears = nil
    end
    if animal == "cat" or animal == "dog" then parts.ears = {l.ears or l.accent} end
    return {fur = fur, light = light, muzzle = l.muzzle, pad = pad, inner = l.inner, tummy = tummy, mask = l.mask, patch = l.patch, ring = l.accent, brow = l.brow, visor = l.visor, eye = l.eye, finished = finished(fur), parts = next(parts) and parts or nil}
  end
  CONVERT["Gearhead.lua"] = function(l, animal)
    return {case = l.fur, body = l.body or (animal == "penguin" and l.light) or (animal == "redpanda" and l.belly) or (animal == "dog" and not finished(l.fur) and l.light) or (animal == "otter" and l.head and l.fur) or nil,
      accent = l.knobs or l.accent or l.ears or l.sock, ear = animal == "raccoon" and l.mask or l.ears, glow = l.glow, light = l.light, patch = l.patch, ink = l.ink}
  end
  CONVERT["Punk.lua"] = function(l, animal)
    local s = {b = loud(l.fur), light = l.light, paw = l.sock and loud(l.sock), mask = l.mask and loud(l.mask), ear = animal == "pig" and l.accent or l.ears, patch = l.patch, ring = animal == "redpanda" and l.accent or nil, finished = finished(l.fur), visor = l.visor, eye = l.eye}
    for k, v in pairs(l.punk) do s[k] = v end
    return s
  end

  local S = {}
  -- The looks for an animal in a style, as skins: the ones that come with it, and the special ones
  function S.of(file, animal)
    local own, special = {}, {}
    local function add(list, l)
      local s = CONVERT[file](l, animal)
      s.id, s.name, s.price, s.special = l.id, l.name, l.price, l.price and true or nil
      list[#list + 1] = s
    end
    for _, l in ipairs(LOOKS[animal]) do add(own, l) end
    for _, l in ipairs(SPECIAL) do add(special, l) end
    return own, special
  end
  return S
end
