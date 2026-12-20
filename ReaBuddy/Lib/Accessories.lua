-- @noindex
-- Things to wear and hold. One per slot: head, eyes, neck, back, hand. Each is drawn at the character's
-- accessory spot of the same name (see Characters.lua), so it fits everyone; a character
-- adjusts placement with its fit table:
--   head = {x, y, scale}, eyes = {distance from the middle, lens radius}, neck = {y, scale},
--   back = {y, scale}, cans = middle of the head to each headphone cup, cans_y = down to
--   them, cans_arch = extra height for the band, ear_cans = true when the cups are over ears
--   on top of the head (set by the families from buds; false keeps them on the sides), blanket = half its width, cap
--   = like head, for the nightcap, halo = how much higher it floats,
--   mask = from the eyes to a sleep mask that's pushed out of the way, buds = {x, y, angle, scale}
--   from the head spot to the right earbud (angle turns its stem out), turns = true for a head
--   that really turns with p.yaw, face = {x, y} how far the face slides as it looks around.
--   buds.side = true for ones on the sides of the head rather than in ears, in the ear or on the side of the head. All optional.
--   behind = like head, for hats drawn behind what sticks up from the head (the character
--   attaches "head_back" before drawing those), hats = {[id] = {x, y, scale}} moves one hat on
--   this character from where it would sit, and front = true in one keeps it in front. For a
--   wig, behind = true in one puts all of it behind the head, for heads with eyes on top.
--
-- To add one: an id (goes in the save file, so never rename one), name, slot, price, and
-- draw(D, p, fit). Hats sit on y = 0 with the head below. Neckwear centers on y = 10. Held
-- things have the right paw at 0,0, and are put away while it's needed (see Motion.lua).
-- No price means it's earned: add it to MILESTONES in Progress.lua.
-- Optional: icon = {x, y} or {x, y, scale}, moves its shop picture. For headwear, small = true sits with the
-- character's own hair and stays on for recording, and tall = true (only needed with small)
-- puts expressions beside it instead of on top. cans = true marks headphones, which go around
-- the head. buds = true marks earbuds, drawn in each ear at fit.buds. turns = true keeps p.turn going, for things that spin. both = true is for something in each
-- paw, which scales itself by p.held. holiday = true puts it with the others at the end of its tab
-- in the shop, and group = "Game night" does the same for another group. nudge = {[family] =
-- {x, y}} moves it on the characters of one style (a family in Characters.lua), like "Classic".
-- draw_back(D, p, fit, c) makes headwear a wig: it's the hair behind the head, drawn at
-- "head_back" (which every character attaches before its head) from where the rest sits.
-- ears = true has the character's ears poke through it (not on Polygons), and draw_over then
-- goes over the ears.
--
-- Things whose color isn't the point of them come in several: colors = shades(its own first,
-- then others), and draw gets the one to use as c. They're free with the item. Wearing one in
-- another color is written "bowtie.blue", which by_id also knows, so it works anywhere an id
-- does. The first is just "bowtie". Color ids go in the save file too, so never rename those.

local sin, cos, pi, max = math.sin, math.cos, math.pi, math.max
local min, abs = math.min, math.abs

local A = {}

A.SLOTS = {"head", "eyes", "neck", "back", "hand"}

local GOLD, INK = 0xF3C14BFF, 0x33241FFF
local GOLD_EDGE, GOLD_SHINE = 0x8A6018FF, 0xFFE9A8FF   -- for things that are all gold

local function mix(a, b, t)
  local out = 0
  for s = 0, 24, 8 do
    local x, y = a >> s & 255, b >> s & 255
    out = out | math.floor(x + (y - x) * t + 0.5) << s
  end
  return out
end

-- Colors shared by everything, so different things can match. light: highlights, trim: stripes
-- and dots, shade: between fill and edge, worked out if left out
local DYES = {
  red    = {name = "Red",    fill = 0xCF4650FF, edge = 0x8A2834FF, light = 0xE8808AFF, trim = 0xF4E3C6FF},
  orange = {name = "Orange", fill = 0xEC8A3CFF, edge = 0x9E5218FF, light = 0xFFBE82FF, trim = 0xFFF3DCFF},
  yellow = {name = "Yellow", fill = 0xF2C248FF, edge = 0xA3761EFF, light = 0xFFE391FF, trim = 0x3F6FA8FF},
  green  = {name = "Green",  fill = 0x5FA65AFF, edge = 0x32633AFF, light = 0x97CF8CFF, trim = 0xF4E9D0FF},
  teal   = {name = "Teal",   fill = 0x35A29FFF, edge = 0x1B5F63FF, light = 0x7FD0CBFF, trim = 0xF4E9D0FF},
  blue   = {name = "Blue",   fill = 0x4A7FD0FF, edge = 0x284A85FF, light = 0x8DB4F0FF, trim = 0xF4E9D0FF},
  purple = {name = "Purple", fill = 0x8E68C8FF, edge = 0x543A85FF, light = 0xBFA0EAFF, trim = 0xFBE7A4FF},
  pink   = {name = "Pink",   fill = 0xF08FB2FF, edge = 0xB04E74FF, light = 0xFFC4D6FF, trim = 0xFFFFFFFF},
  brown  = {name = "Brown",  fill = 0xA06C40FF, edge = 0x5F3C1EFF, light = 0xC99562FF, trim = 0xF4E3C6FF},
  black  = {name = "Black",  fill = 0x17191EFF, edge = 0x666B76FF, light = 0x4C505BFF, trim = 0xE4E0D6FF},
  white  = {name = "White",  fill = 0xF6F3ECFF, edge = 0xABA598FF, light = 0xFFFFFFFF, trim = 0x4F86B8FF},
}

-- Each is the name of a dye or a table like one, with an id
local function shades(...)
  local list = {...}
  for i, c in ipairs(list) do
    if type(c) == "string" then list[i] = DYES[c]; c = list[i]; c.id = c.id or select(i, ...) end
    c.shade = c.shade or c.edge and mix(c.fill, c.edge, 0.4)
  end
  return list
end

-- A lock of spiky hair: from one side of its base, out along a curve to the tip, and back
-- along another to the other side. sw sways the tip.
local function spike(D, c, sw, x0, y0, c1x, c1y, tx, ty, c2x, c2y, x1, y1)
  tx = tx + sw
  local pts = {x0, y0}
  for i = 1, 7 do
    local t = i / 7
    local u = 1 - t
    pts[#pts + 1] = u * u * x0 + 2 * u * t * c1x + t * t * tx; pts[#pts + 1] = u * u * y0 + 2 * u * t * c1y + t * t * ty
  end
  for i = 1, 7 do
    local t = i / 7
    local u = 1 - t
    pts[#pts + 1] = u * u * tx + 2 * u * t * c2x + t * t * x1; pts[#pts + 1] = u * u * ty + 2 * u * t * c2y + t * t * y1
  end
  D.shape(pts, c.fill, c.edge, 2, true)
  local mx, my = (x0 + x1) / 2, (y0 + y1) / 2
  D.curve(mx, my, (c1x + c2x) / 2, (c1y + c2y) / 2, tx * 0.75 + mx * 0.25, ty * 0.75 + my * 0.25, c.shade, 1.6)
end

local function glasses(D, gap, r, frame, bridge)
  D.curve(-gap + r, -1, 0, -5, gap - r, -1, frame, bridge)
  for q = -1, 1, 2 do D.line({q * (gap + r), -2, q * (gap + r + 8), -5}, frame, bridge) end
end

-- On the sides of the head, or with fit.ear_cans, over ears on top: there the cups face front,
-- the band only has to clear the top of the head, and they go along as the face turns.
-- on_cup(q) draws on each cup, q = -1 left, 1 right.
local function headphones(D, fit, band, shine, cup, pad, p, on_cup)
  local w, drop, arch = fit.cans, fit.cans_y, fit.cans_arch or 0
  D.push()
  if fit.ear_cans then
    local face = fit.face or {0, 0}
    if p then D.translate(p.face_x * face[1] * 0.45, p.face_y * face[2] * 0.45) end
    local top = drop - 13
    local over = 2 * (min(-18, top - 14) - arch) - top
    D.curve(-w, top, 0, over, w, top, band, 8)
    D.curve(-w + 3, top - 3, 0, over - 2, w - 3, top - 3, shine, 3)
    for q = -1, 1, 2 do
      D.push()
      D.translate(q * w, drop)
      D.ellipse(0, 0, 16, 16.5, pad)
      D.ellipse(0, -0.5, 12.5, 13, cup)
      D.ellipse(-4, -5, 4.5, 3, 0xFFFFFF40)
      if on_cup then on_cup(q) end
      D.pop()
    end
  elseif arch > 0 then   -- over something tall, like eye bumps: up from the cups, then a round top
    local peak = (drop - 10) * 0.5 + (-drop - 18 - arch) * 0.5 + arch * 0.16
    local top = (peak - (drop - 10) * 0.25) / 0.75
    D.bezier(-w, drop - 10, -w * 0.92, top, w * 0.92, top, w, drop - 10, band, 8)
    D.bezier(-w + 4, drop - 24, -w * 0.86, top + 14, w * 0.86, top + 14, w - 4, drop - 24, shine, 3)
  end
  if not fit.ear_cans then
    if arch <= 0 then
      D.curve(-w, drop - 10, 0, -drop - 18 - arch, w, drop - 10, band, 8)
      D.curve(-w + 4, drop - 24, 0, -drop - 4 - arch, w - 4, drop - 24, shine, 3)
    end
    for q = -1, 1, 2 do
      D.push()
      D.translate(q * w, drop)
      D.blob({q * -9, -17, q * 5, -15, q * 8, 0, q * 5, 15, q * -9, 17}, cup, pad, 2.4)
      D.ellipse(q * -9, 0, 6, 17, pad)
      if on_cup then on_cup(q) end
      D.pop()
    end
  end
  D.pop()
end

-- Points along joined quadratic curves: a start, then {control x, y, end x, y} for each
local function path(x, y, ...)
  local pts = {x, y}
  for _, c in ipairs({...}) do
    for i = 1, 7 do
      local t = i / 7
      local u = 1 - t
      pts[#pts + 1] = u * u * x + 2 * u * t * c[1] + t * t * c[3]
      pts[#pts + 1] = u * u * y + 2 * u * t * c[2] + t * t * c[4]
    end
    x, y = c[3], c[4]
  end
  pts[#pts], pts[#pts - 1] = nil, nil   -- back at the start
  return pts
end
local HORN = path(-9, 5, {-9, -15, 10, -30}, {7, -12, 10, 3}, {1, 9, -9, 5})
local BAT = path(0, 0, {2, -30, 25, -46}, {50, -44, 69, -18}, {55, -18, 51, -1}, {39, -8, 31, 11}, {20, 1, 6, 18}, {0, 10, 0, 0})

local HEART = {0, -4, 5, -9, 11, -5, 9, 2, 0, 10, -9, 2, -11, -5, -5, -9}
local LEAF = {0, -5, 4, -3, 9, -7, 9, -1, 13, 1, 8, 5, 9, 10, 4, 9, 0, 15, -4, 9, -9, 10, -8, 5, -13, 1, -9, -1, -9, -7, -4, -3}
local DREIDEL = {   -- nun, gimel, hei, shin
  {{-4, -7, 3, -7, 3, 7, -5, 7}},
  {{-3, -7, 3, -7, 3, 2, 5, 7}, {3, 2, -4, 7}},
  {{-6, -7, 6, -7, 6, 7}, {-4, -2, -4, 7}},
  {{-7, -7, -5, 6, 4, 6, 7, -7}, {0, -7, -1, 6}},
}

local function star(x, y, r, inner)
  local pts = {}
  for i = 0, 9 do
    local a, l = -pi / 2 + i * pi / 5, i % 2 == 0 and r or r * inner
    pts[#pts + 1], pts[#pts + 2] = x + cos(a) * l, y + sin(a) * l
  end
  return pts
end

-- A five-petal flower as a single shape
local function petals(x, y, r)
  local pts = {}
  for i = 0, 24 do
    local a = i / 25 * 2 * pi
    local l = r * (0.8 + 0.2 * sin(a * 5))
    pts[#pts + 1], pts[#pts + 2] = x + cos(a) * l, y + sin(a) * l
  end
  return pts
end

-- A four-leaf clover around 0,0, about 20 across to each side
local function clover(D, size, fill, edge, lw)
  for i = 0, 3 do
    D.push(); D.rotate(i * pi / 2 + pi / 4); D.scale(size); D.translate(0, -10)
    D.blob(HEART, fill, edge, lw or 1.6)
    D.pop()
  end
end

local function box(D, x, y, w, h, fill, stroke, lw)
  D.shape({x, y, x + w, y, x + w, y + h, x, y + h}, fill, stroke, lw)
end

-- A fluffy wind cover
local function fluffy(D, rx, ry)
  for i = 0, 17 do
    local a = i / 18 * 2 * pi
    local l = 4 + i * 5 % 3
    D.line({cos(a) * rx * 0.8, sin(a) * ry * 0.8, cos(a + 0.15) * (rx + l), sin(a + 0.15) * (ry + l)}, 0x7D8188FF, 4)
  end
  D.ellipse(0, 0, rx, ry, 0x989CA3FF)
  for i = 0, 6 do
    local a = i / 7 * 2 * pi
    D.line({cos(a) * rx * 0.35, sin(a) * ry * 0.35, cos(a + 0.3) * rx * 0.75, sin(a + 0.3) * ry * 0.75}, 0xBFC3C8FF, 2.4)
  end
end

-- A clear cup with a domed lid, for iced drinks. pour(): draws the second color of the drink
local function iced(D, p, drink, edge, straw, pour)
  D.translate(0, -7)   -- held near the bottom
  D.scale(1.12)
  D.line({1, -30, 6.5, -61}, straw, 4.6)
  D.shape({-12, -35, 12, -35, 9.5, 7, -9.5, 7}, drink)
  pour()
  for i, c in ipairs({{-5.5, -28, 0.3}, {5, -26, -0.25}, {-1, -17.5, 0.75}}) do   -- ice, which bobs a little
    D.push()
    D.translate(c[1], c[2] + p.breath * (i % 2 == 0 and 0.5 or -0.5)); D.rotate(c[3] - p.lean * 0.6)
    box(D, -3.9, -3.9, 7.8, 7.8, 0xFFFFFF70, 0xFFFFFFC0, 1.2)
    D.pop()
  end
  D.shape({-12, -35, 12, -35, 9.5, 7, -9.5, 7}, nil, edge, 1.8)
  D.shape({-12.5, -37, -11, -43, -6.5, -47, 0, -48.5, 6.5, -47, 11, -43, 12.5, -37}, 0xFFFFFF58, 0xB4BEC6FF, 1.4)
  D.shape({-14, -38, 14, -38, 14, -34, -14, -34}, 0xF4F8FAFF, 0x9AA0A8FF, 1.4)
end

-- The crown of a baseball cap: six panels and a button on top
local function cap_crown(D, c)
  D.blob({-30, 5, -29, -12, -17, -26, 0, -30, 17, -26, 29, -12, 30, 5, 0, 2}, c.fill, c.edge, 1.8)
  local seam = c.shade
  D.curve(0, -29, -1, -14, 0, 2, seam, 1.6)
  for q = -1, 1, 2 do D.curve(q * 9, -28, q * 18, -13, q * 19, 3, seam, 1.6) end
  D.curve(-21, -14, -13, -24, -2, -27, c.light, 3)
  D.ellipse(0, -30, 4.2, 2.6, c.fill, c.edge, 1.4)
end

-- How far wings are lifted: they flap in the air and breathe on the ground
local function flapping(p) return p.y < -2 and sin(p.y * 0.35) * 0.35 or 0.04 * p.breath end

-- A heavy gold chain around the neck, and the loop a medallion hangs from
local function gold_chain(D)
  for pass = 0, 1 do   -- a heavy chain: every other link is edge on, through its neighbors
    for i = -6, 6 do
      if i % 2 == pass then
        D.push()
        D.translate(i * 5.2, 17 - i * i * 0.47)
        D.rotate(math.atan(-i * 0.18))
        if pass == 0 then D.ellipse(0, 0, 5, 3.7, GOLD, GOLD_EDGE, 1.5); D.ellipse(0, 0, 2.2, 1.1, GOLD_EDGE)
        else D.ellipse(0, 0, 4.2, 1.9, GOLD_SHINE, GOLD_EDGE, 1.2) end
        D.pop()
      end
    end
  end
end
local function gold_loop(D)
  D.ellipse(0, 2, 3.4, 3.8, nil, GOLD_EDGE, 3.6)
  D.ellipse(0, 2, 3.4, 3.8, nil, GOLD, 1.6)
end

A.list = {
  {id = "beanie", name = "Beanie", slot = "head", price = 40,
    colors = shades({id = "teal", name = "Teal", fill = 0x4C8DA6FF, edge = 0x35687CFF}, "red", "yellow", "green", "purple", "black"), draw = function(D, p, fit, c)
    D.blob({-31, 8, -29, -14, -16, -29, 0, -33, 16, -29, 29, -14, 31, 8, 0, 4}, c.fill, c.edge, 1.6)
    for i = -1, 1 do D.curve(i * 11, -27 + math.abs(i) * 3, i * 15, -14, i * 15, 0, c.edge, 1.8) end
    D.blob({-33, 1, 0, -5, 33, 1, 33, 13, 0, 7, -33, 13}, 0xE9DFCBFF, 0xB9AD93FF, 1.6)
    for i = -3, 3 do D.line({i * 8.5, -1 + i * i * 0.5, i * 8.5, 6 + i * i * 0.5}, 0xC9BDA3FF, 1.8) end
    D.ellipse(0, -36, 9, 9, 0xE9DFCBFF, 0xB9AD93FF, 1.6)
  end},
  {id = "party", name = "Party hat", slot = "head", price = 50,
    colors = shades({id = "pink", name = "Pink", fill = 0xE8729AFF, edge = 0xB84B72FF, trim = 0xFFE28AFF}, "red", "yellow", "green", "blue", "purple"), draw = function(D, p, fit, c)
    D.rotate(0.12)
    D.shape({-20, 4, 0, -45, 20, 4}, c.fill, c.edge, 1.6)
    D.line({-14.6, -9, 16.5, -4}, c.trim, 4.5)
    D.line({-9, -23, 10, -20}, c.trim, 4.5)
    D.curve(-20, 4, 0, 9, 20, 4, c.trim, 4)
    for i = 0, 4 do   -- tassel
      local a = -pi / 2 + (i - 2) * 0.55 + p.head_tilt
      D.line({0, -45, cos(a) * 12, -45 + sin(a) * 12}, i % 2 == 0 and 0x7DB5DFFF or c.trim, 3)
    end
  end},
  {id = "windscreen", name = "Fluffy windscreen", slot = "head", price = 90, draw = function(D, p)
    local function tufts(n, col, w, s, len)
      for i = 0, n - 1 do
        local a = i / n * 2 * pi
        local l, a2 = len + (i * 7 % 4) * 1.5, a + 0.16 + p.head_tilt
        D.line({cos(a) * 25 * s, -17 + sin(a) * 19 * s, cos(a2) * (25 * s + l), -17 + sin(a2) * (19 * s + l)}, col, w)
      end
    end
    tufts(30, 0x74777EFF, 5, 1, 7)
    D.ellipse(0, -17, 28, 22, 0x92969DFF)
    tufts(18, 0xA9ADB4FF, 3, 0.6, 5)
    tufts(10, 0xC6CACFFF, 2.6, 0.22, 5)
  end},
  {id = "cans", name = "Headphones", slot = "head", price = 100, cans = true, icon = {0, -22},
    colors = shades({id = "red", name = "Red", fill = 0xE0584FFF}, "yellow", "teal", "blue", "pink", "white"), draw = function(D, p, fit, c)
    headphones(D, fit, 0x4A525AFF, 0x8C959EFF, c.fill, 0x2F363CFF, p)
  end},
  {id = "earbuds", name = "Earbuds", slot = "head", price = 80, small = true, buds = true, icon = {0, -14, 1.6}, draw = function(D, p, fit, c, side)
    D.rotate(-side * 0.3)   -- the stem leans out
    D.blob({-3.6, 2, 3.6, 2, 3.3, 17, 0, 19.5, -3.3, 17}, 0xF4F5F7FF, 0xB9BEC6FF, 1.4)
    D.ellipse(0, 18, 2.6, 1.6, 0xC9CDD3FF)
    D.ellipse(-side * 1.2, 0, 7.6, 6.8, 0xFFFFFFFF, 0xB9BEC6FF, 1.4)
    D.ellipse(-side * 3.6, 0.4, 2.6, 2.2, 0x6B717BFF)   -- the speaker, in the ear
    D.ellipse(side * 2.2, -2.6, 2, 1.4, 0xFFFFFFFF)
  end},
  {id = "flower", name = "Flower", slot = "head", price = 40, small = true, icon = {-22, -16},
    colors = shades({id = "white", name = "White", fill = 0xFFFFFFFF, edge = 0xE3C7D6FF}, "pink", "red", "orange", "blue", "purple"), draw = function(D, p, fit, c)
    D.translate(22, 4)
    D.rotate(0.2 + p.ear_r * 0.3)
    for q = -1, 1, 2 do D.blob({0, 4, q * 12, 2, q * 20, 10, q * 9, 12}, 0x7DB36AFF) end
    for i = 0, 4 do
      local a = i / 5 * 2 * pi
      D.ellipse(cos(a) * 8.5, sin(a) * 8.5, 7.4, 7.4, c.fill, c.edge, 1.2)
    end
    D.ellipse(0, 0, 5.6, 5.6, GOLD)
  end},
  {id = "crown", name = "Crown", slot = "head", price = 150, draw = function(D, p)
    D.shape({-25, 6, -30, -23, -15, -10, 0, -31, 15, -10, 30, -23, 25, 6}, GOLD, 0xB9872AFF, 2, true)
    D.line({-24.5, 1, 24.5, 1}, 0xB9872AFF, 1.8)
    for i = -1, 1 do D.ellipse(i * 13, -5.5 + math.abs(i) * 1, 3.2, 3.8, i == 0 and 0xE0584FFF or 0x55A0DAFF) end
    for i = -1, 1 do D.ellipse(i * 30, i == 0 and -32 or -24, 3.6, 3.6, 0xFFE28AFF, 0xB9872AFF, 1.4) end
  end},
  {id = "horns", name = "Devil horns", slot = "head", price = 60, small = true, draw = function(D, p)
    for q = -1, 1, 2 do
      D.push()
      D.translate(q * 21, 3)
      D.scale(q, 1)
      D.rotate(0.12)
      D.shape(HORN, 0xD8343FFF, 0x7E1A2AFF, 2, true)
      D.curve(-4, 0, -3, -12, 4, -21, 0xFF8A84FF, 2.6)
      D.pop()
    end
  end},
  {id = "halo", name = "Angel halo", slot = "head", price = 120, small = true, tall = true, icon = {0, 18}, draw = function(D, p, fit)
    D.translate(0, -32 - (fit.halo or 0) - p.breath * 1.5)
    D.rotate(-p.head_tilt * 0.5 - 0.06)
    D.ellipse(0, 0, 27, 8.5, nil, 0xFFE28A40, 13)   -- glow
    D.ellipse(0, 0, 27, 8.5, nil, 0xC9962FFF, 7.5)
    D.ellipse(0, 0, 27, 8.5, nil, 0xFFD95EFF, 5)
    D.curve(-21, 4.6, -8, 9.6, 6, 8, 0xFFF8D8FF, 2)
  end},
  {id = "sprout", name = "Sprout", slot = "head", price = 30, small = true, icon = {0, -8}, draw = function(D, p)
    local s = -p.head_tilt * 14 - p.lean * 10 + p.ear_r * 4
    D.curve(0, 5, -2, -8, s, -16, 0x5E9A4CFF, 4)
    D.translate(s, -16)
    D.rotate(s * 0.03 + p.breath * 0.02)
    D.blob({0, 1, 6, -12, 20, -17, 30, -12, 22, -1, 9, 4}, 0x8CCB6AFF, 0x4C8040FF, 1.8)
    D.blob({0, 1, -9, 2, -18, -5, -21, -14, -10, -14, -3, -8}, 0xA2DA7EFF, 0x4C8040FF, 1.8)
    D.curve(4, -2, 12, -10, 22, -11, 0x4C8040FF, 1.4)
  end},
  {id = "beret", name = "Beret", slot = "head", price = 50,
    colors = shades({id = "red", name = "Red", fill = 0xB8404CFF, edge = 0x7C2733FF, light = 0xD86B74FF}, "yellow", "green", "blue", "pink", "black"), draw = function(D, p, fit, c)
    D.rotate(-0.1)
    D.curve(2, -24, 2, -30, 6, -34, c.edge, 4)
    D.blob({-27, 4, -39, -6, -28, -21, 0, -27, 27, -22, 37, -8, 27, 4, 0, 1}, c.fill, c.edge, 1.8)
    D.curve(-25, -13, -10, -22, 8, -21, c.light, 3)
    D.curve(-27, 4, 0, -2, 27, 4, c.edge, 5)
  end},
  {id = "chef", name = "Chef's hat", slot = "head", price = 60, draw = function(D, p)
    local W, E = 0xFBFAF6FF, 0xBFC4CCFF
    D.ellipse(-18, -30, 15, 13, W, E, 1.8)
    D.ellipse(18, -30, 15, 13, W, E, 1.8)
    D.ellipse(0, -37, 18, 15, W, E, 1.8)
    D.shape({-23, -24, 23, -24, 24, 5, -24, 5}, W)
    D.line({-22, -20, -24, 5, 24, 5, 22, -20}, E, 1.8)
    for i = -1, 1 do D.line({i * 11, -27 - (i == 0 and 4 or 0), i * 12, -9}, E, 1.8) end
    D.line({-23.6, -4, 23.6, -4}, E, 1.8)
  end},
  {id = "cone", name = "Traffic cone", slot = "head", price = 70, draw = function(D, p)
    local function band(y0, y1, col)
      local a, b = 5 + (y0 + 46) * 0.32, 5 + (y1 + 46) * 0.32
      D.shape({-a, y0, a, y0, b, y1, -b, y1}, col)
    end
    D.shape({-30, 3, 30, 3, 35, 11, -35, 11}, 0xD9601FFF, 0x9A3F10FF, 1.8)
    D.shape({-5, -46, 5, -46, 21, 5, -21, 5}, 0xF2762EFF, 0x9A3F10FF, 1.8)
    band(-37, -28, 0xFFF6EAFF)
    band(-17, -6, 0xFFF6EAFF)
  end},
  {id = "frog_hat", name = "Frog hat", slot = "head", price = 80, draw = function(D, p)
    local G, E = 0x8CC663FF, 0x4F7F3CFF
    for q = -1, 1, 2 do D.ellipse(q * 17, -30, 11, 11, G, E, 1.8) end
    D.blob({-32, 8, -31, -12, -18, -27, 0, -30, 18, -27, 31, -12, 32, 8, 0, 3}, G, E, 1.8)
    for q = -1, 1, 2 do
      D.ellipse(q * 17, -31, 8, 8, 0xFFFFFFFF)
      D.ellipse(q * 17 + p.face_x * 2.5, -31 + p.face_y * 2, 4.4, 4.8, INK)
      D.ellipse(q * 17 - 1.6, -33, 1.5, 1.5, 0xFFFFFFFF)
      D.ellipse(q * 21, -12, 4.6, 3, 0xF2A29BFF)
    end
    D.curve(-12, -13, 0, -5, 12, -13, E, 2.4)
  end},
  {id = "propeller", name = "Propeller cap", slot = "head", price = 90, turns = true, draw = function(D, p)
    D.blob({-30, 6, -28, -13, -16, -26, 0, -29, 16, -26, 28, -13, 30, 6, 0, 2}, 0xE3534CFF, 0x8E2B2BFF, 1.8)
    D.blob({-10, 4, -11, -14, 0, -29, 11, -14, 10, 4}, 0xFFD257FF)
    D.blob({-31, 2, -14, -2, 0, -3, 14, -2, 31, 2, 24, 12, 0, 15, -24, 12}, 0x4B8FD6FF, 0x2A5A92FF, 1.8)
    D.line({0, -28, 0, -39}, 0x59626BFF, 3.4)
    local c = cos(p.turn)   -- the blades, seen from the side
    for q = -1, 1, 2 do
      D.ellipse(q * c * 12, -40 - q * sin(p.turn) * 1.5, abs(c) * 12 + 2, 4, q < 0 and 0x66C2A0FF or 0xFF9A4AFF, 0x3D4750FF, 1.4)
    end
    D.ellipse(0, -40, 3.6, 3.6, 0xFFE28AFF, 0x8A6A20FF, 1.2)
  end},
  {id = "cap", name = "Baseball cap", slot = "head", price = 50,
    colors = shades("red", "blue", "green", "yellow", "black", "white"), draw = function(D, p, fit, c)
    cap_crown(D, c)
    -- The brim, coming toward us, a little lower in front
    D.blob({-35, 2, -17, -1, 0, -1.5, 17, -1, 35, 2, 31, 10, 17, 16, 0, 18.5, -17, 16, -31, 10}, c.shade, c.edge, 1.8)
    D.curve(-26, 7, 0, 15, 26, 7, c.edge, 1.4)   -- stitching
    D.curve(-27, 2.6, 0, 0.6, 27, 2.6, c.light, 2.2)
  end},
  {id = "side_cap", name = "Sideways cap", slot = "head", price = 60, icon = {-5, 0},
    colors = shades("blue", "red", "green", "yellow", "black", "white"), draw = function(D, p, fit, c)
    D.rotate(0.05)
    cap_crown(D, c)
    -- The snapback strap, on the side that's left
    D.curve(-29, 4, -23, -9, -14, 4, c.edge, 2)
    D.line({-27, 1, -16, 1}, c.trim, 2.4)
    -- The brim, sticking out to the side
    D.blob({22, -2, 37, -7, 52, -6, 58, -1, 53, 4, 37, 7, 22, 6}, c.shade, c.edge, 1.8)
    D.curve(30, -3, 43, -6, 53, -3, c.light, 2.2)
  end},
  {id = "cowboy", name = "Cowboy hat", slot = "head", price = 100,
    colors = shades({id = "brown", name = "Brown", fill = 0xB07A45FF, edge = 0x6E4522FF, light = 0xC48C53FF, band = 0x5A3519FF}, "black", "white", "red", "pink", "blue"), draw = function(D, p, fit, c)
    D.blob({-25, 5, -24, -16, -18, -33, -8, -35, 0, -30, 8, -35, 18, -33, 24, -16, 25, 5}, c.fill, c.edge, 2)
    D.curve(0, -29, -1, -22, 0, -15, c.edge, 2)
    D.curve(-24, -4, 0, 2, 24, -4, c.band or c.edge, 6)
    D.blob({-54, -13, -38, -2, -18, 1, 0, 2, 18, 1, 38, -2, 54, -13, 44, 7, 22, 12, 0, 13, -22, 12, -44, 7}, c.band and c.light or c.fill, c.edge, 2)
    D.shape(star(0, -2, 6, 0.5), 0xFFE08AFF, 0xA87820FF, 1.2, true)
  end},
  {id = "pirate", name = "Pirate hat", slot = "head", price = 110, draw = function(D, p)
    D.blob({-46, 5, -44, -10, -27, -18, -14, -36, 0, -41, 14, -36, 27, -18, 44, -10, 46, 5, 24, 4, 0, 7, -24, 4}, 0x32343FFF, 0xE2B24AFF, 2.6)
    D.line({-13, -24, 13, -10}, 0xF3EEDFFF, 3.4)
    D.line({13, -24, -13, -10}, 0xF3EEDFFF, 3.4)
    D.ellipse(0, -19, 8.5, 8, 0xF3EEDFFF, 0x32343FFF, 1.4)
    box(D, -4, -13, 8, 5, 0xF3EEDFFF)
    for q = -1, 1, 2 do D.ellipse(q * 3.2, -18.5, 2.1, 2.4, 0x32343FFF) end
  end},
  {id = "wizard", name = "Wizard hat", slot = "head", price = 120,
    colors = shades({id = "purple", name = "Purple", fill = 0x6353B5FF, edge = 0x382C73FF}, "red", "green", "teal", "blue", "black"), draw = function(D, p, fit, c)
    local s = -p.head_tilt * 26 - p.lean * 20 + p.breath * 0.5   -- the tip flops around
    local V, E = c.fill, c.edge
    D.blob({-24, 6, -17, -17, -8, -38, 6, -52, 24 + s * 0.6, -52, 37 + s, -38, 24 + s * 0.6, -41, 16, -34, 18, -16, 25, 6}, V, E, 2)
    D.shape(star(-3, -20, 7, 0.45), 0xFFDF7AFF, nil, nil, true)
    D.shape(star(9, -38, 4.6, 0.45), 0xFFDF7AFF, nil, nil, true)
    D.ellipse(10, -13, 2, 2, 0xFFDF7AFF)
    D.curve(-22, -1, 0, 4, 22, -1, 0xE2B24AFF, 6)
    D.blob({-46, 4, -26, 0, 0, 3, 26, 0, 46, 4, 28, 12, 0, 14, -28, 12}, V, E, 2)
    D.ellipse(38 + s, -35, 4.4, 4.4, 0xFFDF7AFF, 0xA87820FF, 1.2)
  end},
  {id = "miner", name = "Miner's helmet", slot = "head", draw = function(D, p)
    D.blob({-30, 6, -29, -13, -17, -28, 0, -32, 17, -28, 29, -13, 30, 6, 0, 3}, 0xF3BE3AFF, 0x9A6E16FF, 2)
    D.curve(-9, -30, -13, -18, -12, 0, 0x9A6E16FF, 1.8)
    D.curve(9, -30, 13, -18, 12, 0, 0x9A6E16FF, 1.8)
    D.blob({-37, 4, -18, -1, 0, -2, 18, -1, 37, 4, 22, 11, 0, 13, -22, 11}, 0xFFD05AFF, 0x9A6E16FF, 2)
    if p.doze < 0.5 then
      D.ellipse(0, -15, 23, 22, 0xFFF3B030)
      D.ellipse(0, -15, 16, 15, 0xFFF3B050)
    end
    D.ellipse(0, -15, 10, 10, 0x59626BFF, 0x2F363CFF, 1.6)
    D.ellipse(0, -15, 6.8, 6.8, p.doze < 0.5 and 0xFFF9D8FF or 0xA9A78EFF)
  end},
  {id = "gold_cans", name = "Golden headphones", slot = "head", group = "Golden", cans = true, icon = {0, -22}, draw = function(D, p, fit)
    headphones(D, fit, 0xD9A02EFF, 0xFFF0B8FF, 0xF6C94FFF, 0x6B4A12FF, p, function(q) D.shape(star(q, 0, 5.5, 0.5), 0xFFF6D0FF, nil, nil, true) end)
  end},

  {id = "round_glasses", name = "Round glasses", slot = "eyes", price = 40,
    colors = shades({id = "brown", name = "Brown", fill = 0x8A5A2EFF}, "black", "red", "yellow", "blue", "pink"), draw = function(D, p, fit, c)
    local gap, r = fit.eyes[1], fit.eyes[2]
    for q = -1, 1, 2 do
      D.ellipse(q * gap, 0, r, r, 0xDDF2FF26, c.fill, 3)
      D.line({q * gap - r * 0.5, -r * 0.1, q * gap - r * 0.1, -r * 0.6}, 0xFFFFFF70, 2)
    end
    glasses(D, gap, r, c.fill, 3)
  end},
  {id = "shades", name = "Shades", slot = "eyes", price = 70,
    colors = shades({id = "black", name = "Black", fill = 0x1B1D22FF, edge = 0x3B3F47FF}, "white", "red", "yellow", "blue", "pink"), draw = function(D, p, fit, c)
    local gap, r = fit.eyes[1], fit.eyes[2]
    local dark = c.id == "black"   -- other colors are for the frame, and the lenses stay dark
    for q = -1, 1, 2 do
      local x = q * gap
      D.blob({x - r * 1.15, -r * 0.8, x + r * 1.15, -r * 0.8, x + r * 1.05, r * 0.3, x + r * 0.2, r * 0.85, x - r * 0.2, r * 0.85, x - r * 1.05, r * 0.3}, 0x1B1D22FF, dark and c.edge or c.fill, dark and 1.6 or 3)
      D.line({x - r * 0.6, r * 0.2, x - r * 0.1, -r * 0.55}, 0xFFFFFF48, 4)
    end
    glasses(D, gap, r, c.fill, 4.5)
  end},
  {id = "hearts", name = "Heart glasses", slot = "eyes", price = 80,
    colors = shades({id = "pink", name = "Pink", fill = 0xE0446CFF, light = 0xFF6B91FF, shade = 0xC93A62FF}, "red", "orange", "green", "blue", "purple"), draw = function(D, p, fit, c)
    local gap, r = fit.eyes[1], fit.eyes[2]
    glasses(D, gap, r, c.shade, 3)
    for q = -1, 1, 2 do
      D.push(); D.translate(q * gap, 0); D.scale(r / 9)
      D.blob({0, -4, 5, -9, 11, -5, 9, 2, 0, 10, -9, 2, -11, -5, -5, -9}, D.alpha(c.light, 0.44), c.fill, 2.2)
      D.line({-6, 0, -3.5, -4.5}, 0xFFFFFF90, 1.6)
      D.pop()
    end
  end},
  {id = "stars", name = "Star sunglasses", slot = "eyes", price = 80,
    colors = shades({id = "gold", name = "Gold", fill = 0xF2B632FF}, "white", "red", "green", "blue", "pink"), draw = function(D, p, fit, c)
    local gap, r = fit.eyes[1], fit.eyes[2]
    local size = min(r * 1.6, gap * 1.02)
    glasses(D, gap, r, c.fill, 3.5)
    for q = -1, 1, 2 do
      local x = q * gap
      D.shape(star(x, 1, size, 0.6), 0x3A2358FF, c.fill, 3.4, true)
      D.line({x - r * 0.5, r * 0.25, x - r * 0.05, -r * 0.5}, 0xFFFFFF60, 3)
    end
  end},
  {id = "pixel_shades", name = "Pixel shades", slot = "eyes", price = 90, draw = function(D, p, fit)
    local gap, u = fit.eyes[1], fit.eyes[2] / 3.5   -- u: one pixel
    local function box(x, y, w, h, col) D.shape({x, y, x + w, y, x + w, y + h, x, y + h}, col) end
    local w = gap + u * 5
    for pass = 1, 2 do   -- a thin edge first, so they show on dark faces
      local e, col = pass == 1 and 1.3 or 0, pass == 1 and 0x6B7280FF or 0x15161AFF
      local function black(x, y, w2, h) box(x - e, y - e, w2 + e * 2, h + e * 2, col) end
      black(-w, -u * 3, w * 2, u * 1.5)
      for q = -1, 1, 2 do
        local x = q * gap
        black(x - u * 4, -u * 2, u * 8, u * 3)
        black(x - u * 3, u, u * 6, u)
        black(x - u * 2, u * 2, u * 4, u)
      end
    end
    for q = -1, 1, 2 do
      local x = q * gap
      for i = 0, 2 do box(x - u * (1 + i), -u * (1 - i), u, u, 0xFFFFFFFF) end
      for i = 0, 1 do box(x + u * (1 - i), -u * (1 - i), u, u, 0xFFFFFFFF) end
    end
  end},
  {id = "patch", name = "Eye patch", slot = "eyes", price = 50, icon = {6, 4}, draw = function(D, p, fit)
    local gap, r = fit.eyes[1], fit.eyes[2]
    D.line({-gap - r - 9, r * 0.1, -gap, -r * 0.5, gap * 0.4, -r * 1.5, gap + r, -r * 2}, 0x5C606CFF, 3.2)
    D.blob({-gap - r * 1.15, -r * 0.8, -gap, -r * 1.1, -gap + r * 1.15, -r * 0.9, -gap + r, r * 0.5, -gap, r * 1.2, -gap - r, r * 0.5}, 0x24252CFF, 0x8A8F9CFF, 1.8)
    D.curve(-gap - r * 0.7, -r * 0.5, -gap, -r * 0.8, -gap + r * 0.6, -r * 0.6, 0x555862FF, 1.6)
  end},
  {id = "sleep_mask", name = "Sleep mask", slot = "eyes", price = 50, icon = {0, 27},
    colors = shades({id = "purple", name = "Purple", fill = 0x8E7CC8FF, edge = 0x4B3F7CFF, trim = 0xF4ECFFFF}, "red", "green", "blue", "pink", "black"), draw = function(D, p, fit, c)
    local gap, r = fit.eyes[1], fit.eyes[2]
    local w, h = gap + r * 1.25, r * 1.1
    D.translate(0, (fit.mask or -(r + 15)) * (1 - min(1, p.doze)))   -- up on the forehead until it's needed
    D.curve(-w - 8, -h * 0.5, 0, -h * 0.9, w + 8, -h * 0.5, c.edge, 4.5)
    D.blob({-w, -h * 0.6, 0, -h, w, -h * 0.6, w * 0.9, h * 0.6, gap * 0.7, h, 0, h * 0.35, -gap * 0.7, h, -w * 0.9, h * 0.6}, c.fill, c.edge, 1.8)
    for q = -1, 1, 2 do
      D.curve(q * gap - r * 0.55, -r * 0.1, q * gap, r * 0.5, q * gap + r * 0.55, -r * 0.1, c.trim, 2.2)
      for i = -1, 1 do D.line({q * gap + i * r * 0.35, r * (0.22 - abs(i) * 0.08), q * gap + i * r * 0.5, r * 0.55}, c.trim, 1.8) end
    end
  end},
  {id = "glasses_3d", name = "3D glasses", slot = "eyes", price = 50, draw = function(D, p, fit)
    local gap, r = fit.eyes[1], fit.eyes[2]
    glasses(D, gap, r, 0xF6F3EAFF, 5)
    for q = -1, 1, 2 do
      local x = q * gap
      box(D, x - r * 1.2, -r * 0.95, r * 2.4, r * 1.9, 0xF6F3EAFF, 0xB5B0A2FF, 1.4)
      box(D, x - r * 0.85, -r * 0.6, r * 1.7, r * 1.2, q < 0 and 0xE23B4AFF or 0x27AEE0FF)
      D.line({x - r * 0.5, r * 0.3, x, -r * 0.4}, 0xFFFFFF80, 3)
    end
  end},
  {id = "monocle", name = "Monocle", slot = "eyes", price = 60, icon = {-18, -8}, draw = function(D, p, fit)
    local gap, r = fit.eyes[1], fit.eyes[2] * 1.15
    local s = -p.head_tilt * 12 - p.lean * 14
    D.curve(gap + r, 2, gap + r + 7 + s, r * 1.6, gap + r - 3 + s, r * 2.6, 0xD9A02EFF, 2)
    D.ellipse(gap, 0, r, r, 0xDDF2FF38, 0xE2B24AFF, 3.4)
    D.line({gap - r * 0.5, -r * 0.05, gap - r * 0.05, -r * 0.55}, 0xFFFFFFA0, 2.4)
  end},
  {id = "goggles", name = "Ski goggles", slot = "eyes", price = 100,
    colors = shades({id = "orange", name = "Orange", fill = 0xE8693EFF, light = 0xFFB54FFF, edge = 0x2F8F9DFF}, "yellow", "green", "blue", "purple", "pink"), draw = function(D, p, fit, c)
    local gap, r = fit.eyes[1], fit.eyes[2]
    local w, h = gap + r * 1.3, r * 1.2
    for q = -1, 1, 2 do D.line({q * (w - 2), 0, q * (w + 9), -2}, c.edge, 10) end
    local function lens(k, fill, edge, lw)
      D.blob({-w + k, -h * 0.55 + k * 0.3, -w * 0.6, -h + k, w * 0.6, -h + k, w - k, -h * 0.55 + k * 0.3, w - k, h * 0.4, w * 0.55, h - k, w * 0.2, h * 0.75 - k, 0, h * 0.5 - k,
        -w * 0.2, h * 0.75 - k, -w * 0.55, h - k, -w + k, h * 0.4}, fill, edge, lw)
    end
    lens(0, 0xF4F1E8FF, 0x9AA0A8FF, 1.6)
    lens(3.6, c.fill)
    D.blob({-w * 0.82, -h * 0.3, -w * 0.5, -h * 0.62, w * 0.5, -h * 0.62, w * 0.82, -h * 0.3, w * 0.4, -h * 0.12, -w * 0.4, -h * 0.12}, c.light)
    D.line({-w * 0.6, h * 0.3, -w * 0.38, -h * 0.5}, 0xFFFFFF90, 4)
    D.line({-w * 0.42, h * 0.3, -w * 0.24, -h * 0.4}, 0xFFFFFF70, 2)
  end},
  {id = "vu_glasses", name = "VU meter glasses", slot = "eyes", price = 110, draw = function(D, p, fit)
    local gap, r = fit.eyes[1], fit.eyes[2]
    glasses(D, gap, r, 0x2B2E35FF, 4.5)
    for q = -1, 1, 2 do
      D.push()
      D.translate(q * gap, 0)
      D.scale(r / 14)
      D.blob({-17, -12, 0, -14.5, 17, -12, 17, 11, 0, 13, -17, 11}, 0x2B2E35FF, 0x6B7280FF, 1.4)
      D.blob({-13, -9, 0, -11, 13, -9, 13, 7.5, 0, 9, -13, 7.5}, 0xFFE9B8FF)
      D.curve(-10, -2, -3, -8, 4, -6.4, 0x4A3A28FF, 1.8)
      D.curve(4, -6.4, 8, -5, 10, -2, 0xD8343FFF, 2.6)
      local a = -0.95 + 1.8 * max(0, min(1, p.level * (q < 0 and 1 or 0.92)))   -- the needle follows playback
      D.line({0, 8, sin(a) * 14, 8 - cos(a) * 14}, 0x1B1D22FF, 1.8)
      D.ellipse(0, 8, 3, 2.4, 0x2B2E35FF)
      D.pop()
    end
  end},

  {id = "bowtie", name = "Bow tie", slot = "neck", price = 40,
    colors = shades({id = "red", name = "Red", fill = 0xC94B55FF, edge = 0x8F2F3AFF, light = 0xDD6A70FF}, "yellow", "green", "blue", "pink", "black"), draw = function(D, p, fit, c)
    D.translate(0, 10)
    for q = -1, 1, 2 do
      D.blob({0, -2, q * 11, -9, q * 20, -9, q * 20, 9, q * 11, 9, 0, 2}, c.fill, c.edge, 1.6)
      D.line({q * 7, 0, q * 14, 0}, c.edge, 1.6)
    end
    D.ellipse(0, 0, 5, 5.6, c.light, c.edge, 1.6)
  end},
  {id = "scarf", name = "Scarf", slot = "neck", price = 60,
    colors = shades({id = "red", name = "Red", fill = 0xCF5B60FF, edge = 0x97363EFF, shade = 0xB8484FFF, trim = 0xF4E3C6FF}, "yellow", "green", "blue", "purple", "white"), draw = function(D, p, fit, c)
    D.push()   -- loose end, swinging a little
    D.translate(16, 10)
    D.rotate(-0.1 - p.lean * 0.8 - p.head_tilt * 0.4)
    D.shape({-8, 0, 8, 0, 10, 32, -8, 32}, c.shade)
    D.line({-8.2, 12, 9, 12}, c.trim, 5)
    D.line({-8, 24, 9.6, 24}, c.trim, 5)
    for i = 0, 3 do D.line({-6 + i * 4.6, 31, -6.5 + i * 4.8, 38}, c.shade, 2.6) end
    D.pop()
    D.blob({-33, -1, -18, 5, 0, 7, 18, 5, 33, -1, 33, 12, 18, 19, 0, 21, -18, 19, -33, 12}, c.fill, c.edge, 1.4)
    D.curve(-30, 6, 0, 16, 30, 6, c.trim, 4)
  end},
  {id = "medal", name = "Gold record", slot = "neck", price = 90, draw = function(D, p)
    D.line({-19, 0, -3, 20}, 0x4C8DA6FF, 5)
    D.line({19, 0, 3, 20}, 0x4C8DA6FF, 5)
    D.translate(0, 30)
    D.rotate(-p.lean - p.head_tilt * 0.5)
    D.ellipse(0, 0, 14, 14, GOLD, 0xB9872AFF, 1.8)
    D.ellipse(0, 0, 9.5, 9.5, nil, 0xB9872AB0, 1.1)
    D.ellipse(0, 0, 4.6, 4.6, 0xE0584FFF)
    D.ellipse(0, 0, 1.4, 1.4, INK)
    D.line({-9, -5, -6, -8.6}, 0xFFF3C4FF, 2)
  end},
  {id = "spikes", name = "Spiked collar", slot = "neck", price = 60,
    colors = shades({id = "black", name = "Black", fill = 0x17181CFF, light = 0x50545EFF}, "red", "green", "blue", "purple", "pink"), draw = function(D, p, fit, c)
    for i = -2, 2 do
      local x, y = i * 12.5, 13 - i * i * 1.9
      D.push()
      D.translate(x, y)
      D.rotate(-i * 0.24)
      D.shape({-5, 2, 5, 2, 0, 16}, 0xD5DBE2FF, 0x596069FF, 1.6)
      D.pop()
    end
    D.curve(-32, 1, 0, 20, 32, 1, c.fill, 11)
    D.curve(-31, -1, 0, 17, 31, -1, c.light, 1.8)
    for i = -2, 1 do D.ellipse((i + 0.5) * 12.5, 10.6 - (i + 0.5) ^ 2 * 1.5, 2, 2, 0xD5DBE2FF) end
  end},
  {id = "bandana", name = "Bandana", slot = "neck", price = 50,
    colors = shades({id = "teal", name = "Teal", fill = 0x2F8F9DFF, edge = 0x1C5F6BFF, trim = 0xF4E9D0FF}, "red", "orange", "green", "purple", "black"), draw = function(D, p, fit, c)
    D.blob({-33, 0, -16, 5, 0, 7, 16, 5, 33, 0, 31, 10, 17, 24, 3, 37, -3, 37, -17, 24, -31, 10}, c.fill, c.edge, 1.6)
    D.curve(-31, 5, 0, 16, 31, 5, c.edge, 1.6)   -- fold
    D.line({-20, 17.5, 0, 33, 20, 17.5}, c.trim, 1.8)
    for _, d in ipairs({{0, 25}, {-9, 18}, {9, 18}, {0, 16.5}}) do D.ellipse(d[1], d[2], 2.1, 2.1, c.trim) end
  end},
  {id = "bell", name = "Bell collar", slot = "neck", price = 40,
    colors = shades({id = "red", name = "Red", fill = 0xC8434EFF, light = 0xE8828AFF}, "green", "blue", "purple", "pink", "black"), draw = function(D, p, fit, c)
    D.curve(-32, 0, 0, 19, 32, 0, c.fill, 9)
    D.curve(-31, -2, 0, 16, 31, -2, c.light, 1.8)
    D.translate(0, 13)
    D.rotate(-p.lean * 1.5 - p.head_tilt)
    D.ellipse(0, 8, 9.5, 9.5, GOLD, 0x9A6E16FF, 1.8)
    D.line({-9, 8, 9, 8}, 0x9A6E16FF, 1.8)
    D.ellipse(0, 12, 2.2, 2.2, 0x5A3F10FF)
    D.line({0, 13, 0, 17}, 0x5A3F10FF, 1.8)
    D.ellipse(-3.6, 3.6, 2.2, 1.6, 0xFFF3C4FF)
  end},
  {id = "necktie", name = "Necktie", slot = "neck", price = 50, icon = {0, -10},
    colors = shades({id = "blue", name = "Blue", fill = 0x3F66B0FF, edge = 0x25406FFF, light = 0x4F78C4FF, trim = 0xF3D37AFF}, "red", "green", "purple", "pink", "black"), draw = function(D, p, fit, c)
    for q = -1, 1, 2 do D.shape({q * 1, 5, q * 21, -3, q * 15, 13}, 0xFBFAF6FF, 0xBFC4CCFF, 1.4) end
    D.push()
    D.translate(0, 12)
    D.rotate(-p.lean * 0.8 - p.head_tilt * 0.4)
    D.shape({-4, 0, 4, 0, 9, 29, 0, 38, -9, 29}, c.fill, c.edge, 1.6)
    for i = 0, 2 do D.line({-4.6 - i * 1.5, 11 + i * 8, 4.2 + i * 1.5, 6 + i * 8}, c.trim, 2.4) end
    D.pop()
    D.shape({-7, 3, 7, 3, 4.5, 14, -4.5, 14}, c.light, c.edge, 1.6)
  end},
  {id = "lei", name = "Flower lei", slot = "neck", price = 60, draw = function(D, p)
    local COLORS = {0xF2789FFF, 0xFFD257FF, 0xF59A5AFF, 0xFFFFFFFF}
    D.curve(-33, -1, 0, 30, 33, -1, 0x5E9A4CFF, 6)
    for k, i in ipairs({-3, 3, -2, 2, -1, 1, 0}) do
      local x, y = i * 10.6, 14.5 - i * i * 1.6
      D.shape(petals(x, y, 9), COLORS[(i + 3) % 4 + 1], 0x7A3F5AA0, 1.2, true)
      D.ellipse(x, y, 2.4, 2.4, k % 2 == 0 and 0xC9562EFF or 0xE2963AFF)
    end
  end},
  {id = "pass", name = "Backstage pass", slot = "neck", price = 60, icon = {0, -12}, draw = function(D, p)
    D.line({-20, 0, 0, 18}, 0x2F9E8FFF, 4.5)
    D.line({20, 0, 0, 18}, 0x2F9E8FFF, 4.5)
    D.translate(0, 18)
    D.rotate(-p.lean - p.head_tilt * 0.6)
    box(D, -3, -2, 6, 7, 0xAEB6BFFF, 0x596069FF, 1.2)
    box(D, -14, 4, 28, 33, 0xFBF6E8FF, 0x8F8672FF, 1.6)
    box(D, -13.2, 4.8, 26.4, 9, 0xE0584FFF)
    D.shape(star(0, 21.5, 6.5, 0.48), 0xF2B632FF, nil, nil, true)
    D.line({-8.5, 31.5, 8.5, 31.5}, 0x8F8672FF, 2.2)
  end},
  {id = "cable", name = "Cable scarf", slot = "neck", price = 80, icon = {0, -8},
    colors = shades({id = "blue", name = "Blue", fill = 0x3F7FC6FF, edge = 0x234A78FF}, "red", "yellow", "green", "purple", "black"), draw = function(D, p, fit, c)
    local C, E = c.fill, c.edge
    for q = -1, 1, 2 do   -- the two ends, each with its connector
      D.push()
      D.translate(q * 15, 13)
      D.rotate(-p.lean * 0.9 - p.head_tilt * 0.5 - q * 0.08)
      local l = q < 0 and 13 or 20
      D.line({0, 0, 0, l}, E, 7)
      D.line({0, 0, 0, l}, C, 4.4)
      box(D, -3.6, l, 7.2, 5, 0x24272DFF, 0x6B7280FF, 1)
      box(D, -5.5, l + 5, 11, 12, 0xC9D0D8FF, 0x59626BFF, 1.5)
      D.line({-2, l + 8, -2, l + 14}, 0xFFFFFFFF, 1.8)
      D.pop()
    end
    for i = 0, 2 do
      D.curve(-33 + i * 1.5, -3 + i * 5, 0, 10 + i * 8, 33 - i * 1.5, -3 + i * 5, E, 7.6)
      D.curve(-33 + i * 1.5, -3 + i * 5, 0, 10 + i * 8, 33 - i * 1.5, -3 + i * 5, C, 4.8)
    end
  end},
  {id = "pearls", name = "Pearls", slot = "neck", price = 100, draw = function(D, p)
    for i = -7, 7 do
      local x, y = i * 4.7, 15 - i * i * 0.31
      D.ellipse(x, y, 3.6, 3.6, 0xFBF4ECFF, 0xB8A99CFF, 1.1)
    end
    D.ellipse(0, 22.5, 5.4, 5.8, 0xFFF9F2FF, 0xB8A99CFF, 1.3)
    D.ellipse(-1.7, 20.8, 1.6, 1.6, 0xFFFFFFFF)
  end},
  {id = "gold_floppy", name = "Golden floppy disk", slot = "neck", group = "Golden", icon = {0, -10}, draw = function(D, p)
    local EDGE, SHINE = GOLD_EDGE, GOLD_SHINE
    gold_chain(D)
    D.translate(0, 19)
    D.rotate(-p.lean - p.head_tilt * 0.5)
    gold_loop(D)
    D.translate(0, 5)
    D.shape({-15, 0, 11, 0, 15, 4, 15, 29, -15, 29}, GOLD, EDGE, 1.9)
    D.line({-13, 27, -13, 2, 10, 2}, SHINE, 1.3)
    box(D, -8, 0.8, 16, 9.4, 0xFFF3C4FF, EDGE, 1.2)   -- the shutter, and its window
    box(D, 2, 2.6, 3.6, 5.8, EDGE)
    box(D, -10.5, 14.5, 21, 13.6, 0xFFF8E0FF, EDGE, 1.2)   -- the label
    D.line({-7.5, 18.8, 7.5, 18.8}, 0xC99A34FF, 1.5)
    D.line({-7.5, 23, 3.5, 23}, 0xC99A34FF, 1.5)
  end},

  {id = "cape", name = "Hero cape", slot = "back", price = 110,
    colors = shades({id = "red", name = "Red", fill = 0xC9404CFF, edge = 0x8F2635FF, light = 0xDD5A62FF}, "yellow", "green", "blue", "purple", "black"), draw = function(D, p, fit, c)
    local f = -p.lean * 60 + p.breath * 1.2 - p.y * 0.15
    D.blob({-40, -84, 40, -84, 62, -48, 80 + f, -8, 56 + f, -1, 28 + f, -7, f, -1, -28 + f, -7, -56 + f, -1, -80 + f, -8, -62, -48}, c.fill, c.edge, 2)
    for q = -1, 1, 2 do
      D.curve(q * 50, -66, q * 62, -36, q * 66 + f, -9, c.edge, 2.4)
      D.blob({q * 14, -80, q * 34, -104, q * 47, -102, q * 46, -74, q * 24, -66}, c.light, c.edge, 2)   -- collar
    end
  end},
  {id = "wings", name = "Little wings", slot = "back", price = 130, icon = {0, 31}, draw = function(D, p)
    local flap = flapping(p)
    for q = -1, 1, 2 do
      D.push()
      D.translate(q * 30, -64)
      D.rotate(q * (-0.15 - flap))
      D.blob({0, 0, q * 22, -24, q * 50, -30, q * 60, -20, q * 54, -8, q * 50, 2, q * 42, 10, q * 28, 14, q * 10, 14}, 0xFFFFFFFF, 0xC3CCDAFF, 2)
      D.curve(q * 54, -9, q * 40, -6, q * 30, -10, 0xC3CCDAFF, 1.8)
      D.curve(q * 46, 4, q * 34, 5, q * 24, 0, 0xC3CCDAFF, 1.8)
      D.pop()
    end
  end},
  {id = "devil_wings", name = "Devil wings", slot = "back", price = 130, icon = {0, 31}, draw = function(D, p)
    local flap = flapping(p)
    for q = -1, 1, 2 do
      D.push()
      D.translate(q * 30, -62)
      D.scale(q, 1)
      D.rotate(-0.1 - flap)
      D.shape(BAT, 0xB52A3AFF, 0x5E1424FF, 2.2, true)
      D.curve(25, -45, 46, -28, 51, -2, 0x5E1424FF, 2.2)   -- fingers
      D.curve(25, -45, 33, -18, 31, 10, 0x5E1424FF, 2.2)
      D.curve(2, -4, 5, -30, 25, -45, 0x7E1A2AFF, 5)
      D.curve(25, -45, 50, -42, 67, -20, 0x7E1A2AFF, 4)
      D.pop()
    end
  end},
  {id = "butterfly", name = "Butterfly wings", slot = "back", price = 140, icon = {0, 19},
    colors = shades(
      {id = "blue", name = "Blue", fill = 0x62C4E8FF, light = 0xC9F1FBFF, lower = 0x9A7BE0FF},
      {id = "orange", name = "Orange", fill = 0xF28C38FF, light = 0xFFD79AFF, lower = 0xE0603AFF},
      {id = "pink", name = "Pink", fill = 0xF58DB6FF, light = 0xFFDCE8FF, lower = 0xC987E6FF},
      {id = "green", name = "Green", fill = 0x86CF7CFF, light = 0xDDF5CCFF, lower = 0x3FA79EFF},
      {id = "red", name = "Red", fill = 0xE2555CFF, light = 0xFFC0B4FF, lower = 0x8E3A6EFF},
      {id = "yellow", name = "Yellow", fill = 0xF7CF56FF, light = 0xFFF3C0FF, lower = 0xF0964AFF}), draw = function(D, p, fit, c)
    local flap = flapping(p)
    for q = -1, 1, 2 do
      D.push()
      D.translate(q * 30, -60)
      D.scale(q * (1 - math.abs(flap) * 0.5), 1)
      D.rotate(-flap * 0.5)
      D.blob({0, 4, 28, 4, 50, 14, 52, 30, 38, 40, 20, 34, 4, 18}, c.lower, 0x3B2A66FF, 3.4)
      D.blob({0, 4, 8, -22, 32, -46, 58, -48, 68, -34, 62, -10, 44, 6, 20, 10}, c.fill, 0x3B2A66FF, 3.4)
      D.blob({22, -6, 34, -28, 52, -34, 54, -18, 42, -4}, c.light)
      D.ellipse(38, 24, 7, 6, 0xFFD0EAFF)
      for _, d in ipairs({{60, -38}, {62, -27}, {59, -16}}) do D.ellipse(d[1], d[2], 2.2, 2.2, 0xFFFFFFFF) end
      D.pop()
    end
  end},
  {id = "backpack", name = "Field backpack", slot = "back", price = 100, icon = {-8, 14, 0.85},
    colors = shades({id = "green", name = "Green", fill = 0x66936AFF, edge = 0x2E4A33FF, shade = 0x4D7350FF}, "red", "orange", "blue", "purple", "black"), draw = function(D, p, fit, c)
    D.line({48, -30, 82, -134}, 0x2F363CFF, 5)
    D.line({48, -30, 82, -134}, 0x66717CFF, 2)
    D.push()
    D.translate(85, -143)
    D.rotate(0.3 - p.lean * 0.6)
    fluffy(D, 11, 17)
    D.pop()
    for q = -1, 1, 2 do D.blob({q * 50, -54, q * 68, -50, q * 71, -20, q * 50, -12}, c.shade, c.edge, 2) end
    D.blob({-48, -86, 0, -96, 48, -86, 60, -50, 58, -12, 0, -5, -58, -12, -60, -50}, c.fill, c.edge, 2)
    for q = -1, 1, 2 do D.line({q * 53, -58, q * 68, -58 + 12}, 0xE2B24AFF, 4) end
  end},
  {id = "balloons", name = "Balloons", slot = "back", price = 110, icon = {-70, 72}, draw = function(D, p)
    local s = -p.lean * 70 - p.head_tilt * 12 + p.breath * 1.5
    for k, b in ipairs({{60, -176, 0xF3C14BFF, 0xB9872AFF}, {72, -112, 0x5FB0E6FF, 0x2F6F9EFF}, {87, -146, 0xE85D6CFF, 0x9A2E40FF}}) do
      local x, y = b[1] + s * (0.7 + k * 0.1), b[2] - p.breath * (k - 1)
      D.curve(36, -50, 62, -80, x, y + 22, 0xE9EDF2C0, 1.6)
      D.shape({x, y + 18, x + 4, y + 25, x - 4, y + 25}, b[3], b[4], 1.2)
      D.ellipse(x, y, 17, 20, b[3], b[4], 1.8)
      D.curve(x - 10, y - 3, x - 9, y - 11, x - 3, y - 13, 0xFFFFFFB0, 3)
    end
  end},
  {id = "key", name = "Wind-up key", slot = "back", price = 120, turns = true, icon = {-73, 68, 1.5}, draw = function(D, p)
    local C, E = 0xE2B24AFF, 0x8A6018FF
    D.translate(45, -64)
    D.rotate(-0.3)
    D.line({0, 0, 34, 0}, E, 9)
    D.line({0, 0, 34, 0}, C, 6)
    local c = cos(p.turn)   -- turning around the shaft, seen from the side
    local h = max(0.14, abs(c))
    for q = -1, 1, 2 do
      D.ellipse(46, q * 12 * h, 12.5, 12 * h, C, E, 2)
      if h > 0.3 then D.ellipse(46, q * 12 * h, 5.5, 5 * h, E) end
    end
    D.ellipse(36, 0, 5, 5.5, c > 0 and 0xFFE08AFF or C, E, 1.6)
  end},
  {id = "guitar", name = "Guitar", slot = "back", price = 130, icon = {-4, 34},
    colors = shades({id = "teal", name = "Teal", fill = 0x35A7A2FF, edge = 0x17494DFF, shade = 0x2B8C8AFF}, "red", "orange", "blue", "pink", "black"), draw = function(D, p, fit, c)
    D.translate(6, -84)
    D.rotate(0.85 - p.lean * 0.4)
    D.line({0, 60, 0, -88}, 0x4A2E1CFF, 10)
    D.line({0, 60, 0, -88}, 0x8A5A34FF, 6.5)
    for i = 0, 6 do D.line({-3.2, -82 + i * 9, 3.2, -82 + i * 9}, 0xE6D9B8FF, 1.3) end
    D.shape({-5, -87, 5, -87, 8, -110, -5, -114}, c.shade, c.edge, 1.8)
    for i = 0, 2 do D.ellipse(-8.5, -93 - i * 7, 2.6, 2.2, 0xD5DBE2FF) end
    D.blob({-9, 56, -22, 40, -29, 52, -22, 70, -30, 86, -20, 103, 0, 107, 20, 103, 30, 86, 22, 70, 27, 50, 18, 42, 9, 56}, c.fill, c.edge, 2.2)
    D.blob({-12, 66, 4, 62, 16, 70, 17, 90, 4, 94, -10, 86}, 0xF6F1E2FF)
    for i = 0, 1 do box(D, -8, 70 + i * 10, 16, 5, 0x24272DFF) end
    D.line({-9, 96, 9, 96}, 0xD5DBE2FF, 4)
  end},
  {id = "jetpack", name = "Jetpack", slot = "back", price = 150, icon = {0, 18}, draw = function(D, p)
    local air = max(0, min(1, (-p.y - 1) / 7))
    for q = -1, 1, 2 do
      D.push()
      D.translate(q * 59, -62)
      D.rotate(q * 0.06)
      if air > 0.05 then   -- only lit in the air
        local l = air * (30 + 7 * sin(p.y * 1.9 + p.feet_swing * 60 + q))
        D.blob({-8, 32, 0, 30, 8, 32, 6, 34 + l * 0.6, 0, 36 + l, -6, 34 + l * 0.6}, 0xFF8A2EFF)
        D.blob({-4.5, 32, 0, 31, 4.5, 32, 3, 33 + l * 0.4, 0, 34 + l * 0.65, -3, 33 + l * 0.4}, 0xFFE68AFF)
      end
      D.shape({-7, 21, 7, 21, 10, 33, -10, 33}, 0x4A525AFF, 0x24282DFF, 1.8)
      D.blob({-14, -20, -9, -34, 0, -40, 9, -34, 14, -20, 14, 18, 0, 24, -14, 18}, 0xD9DEE4FF, 0x59626BFF, 2)
      D.blob({-13, -22, -8, -34, 0, -39, 8, -34, 13, -22, 0, -18}, 0xE0584FFF)
      D.line({-14, 6, 14, 6}, 0xE0584FFF, 5)
      D.line({-8, -14, -8, 0}, 0xFFFFFFFF, 3)
      D.pop()
    end
  end},
  {id = "gold_reels", name = "Golden tape reels", slot = "back", group = "Golden", icon = {0, 18}, draw = function(D, p)
    D.curve(-60, -28, 0, 8, 60, -28, 0x5A3A22FF, 4)   -- the tape between them
    for q = -1, 1, 2 do
      D.push()
      D.translate(q * 62, -64)
      D.rotate(p.roll)   -- they turn while it plays
      D.ellipse(0, 0, 36, 36, GOLD, 0x8A6018FF, 2.2)
      D.ellipse(0, 0, 31, 31, nil, 0xFFE9A8FF, 1.6)
      for i = 0, 2 do
        local a = i * 2 * pi / 3 + 0.5
        D.ellipse(cos(a) * 18, sin(a) * 18, 9.5, 9.5, 0x5A3A22FF, 0x8A6018FF, 1.6)
      end
      D.ellipse(0, 0, 6.5, 6.5, 0xFFF3C4FF, 0x8A6018FF, 1.6)
      D.pop()
    end
  end},

  {id = "mug", name = "Coffee mug", slot = "hand", price = 40, icon = {20, -21},
    colors = shades({id = "red", name = "Red", fill = 0xE0584FFF, edge = 0x8F2F3AFF, shade = 0xC94F50FF, trim = 0xFFF3E4FF}, "yellow", "green", "blue", "black", "white"), draw = function(D, p, fit, c)
    D.translate(-25, 13)   -- held by the handle
    for q = -1, 1, 2 do   -- steam
      local w = p.breath * 1.6 * q
      D.bezier(q * 5, -36, q * 5 + 5 + w, -42, q * 5 - 5 - w, -48, q * 5 + w, -55, 0xFFFFFF80, 2.6)
    end
    D.ellipse(15, -13, 10, 11.5, nil, c.edge, 7.5)
    D.ellipse(15, -13, 10, 11.5, nil, c.shade, 4.5)
    D.shape({-14, -31, 14, -31, 12.5, 5, -12.5, 5}, c.fill, c.edge, 1.8)
    D.ellipse(0, -31, 14, 4, 0x5A3722FF, c.edge, 1.8)
    for i = -3, 3 do local h = ({3, 6, 4, 8, 5, 7, 3})[i + 4]; D.line({i * 3, -18 - h / 2, i * 3, -18 + h / 2}, c.trim, 1.8) end
  end},
  {id = "ice_cream", name = "Ice cream", slot = "hand", price = 40, icon = {0, 4}, draw = function(D, p)
    D.rotate(0.1 - p.lean * 0.4)
    D.shape({-12, -24, 12, -24, 0, 17}, 0xE5AC62FF, 0x9A6630FF, 1.8)
    for _, l in ipairs({{-6, -24, 4.6, 1}, {3, -24, 7.4, -8}, {6, -24, -4.6, 1}, {-3, -24, -7.4, -8}}) do D.line(l, 0xB57A3CFF, 1.4) end
    D.ellipse(0, -47, 11.5, 11.5, 0xFFF1D2FF, 0xC9A878FF, 1.6)
    D.blob({-14, -27, -13, -38, 0, -43, 13, -38, 14, -27, 9, -22, 5, -25, 1, -18, -4, -24, -9, -21}, 0xF7A3B8FF, 0xC0647EFF, 1.6)
    D.curve(-8, -32, -7, -36, -3, -38, 0xFFD3DEFF, 2.4)
    for _, k in ipairs({{-6, -49, -3, -51, 0x6FB3E0FF}, {1, -54, 4, -53, 0xE0584FFF}, {4, -47, 6, -50, 0x7CC47AFF}, {-2, -45, 1, -46, 0xF3A03CFF}}) do
      D.line({k[1], k[2], k[3], k[4]}, k[5], 2)
    end
  end},
  {id = "pizza", name = "Pizza slice", slot = "hand", price = 40, icon = {0, 13}, draw = function(D, p)
    D.rotate(0.14 - p.lean * 0.4)   -- held by the crust, point up
    D.translate(0, -11)
    D.shape({-19, 1, 19, 1, 0, -54}, 0xFFD166FF, 0xB9782AFF, 1.8)
    D.blob({-14, -3, 14, -3, 11, -11, 9, -20, 6, -14, 1, -17, -3, -26, -6, -16, -11, -12}, 0xFFE08CFF)
    for _, c in ipairs({{-8, -12}, {8, -13}, {0, -27}}) do D.ellipse(c[1], c[2], 4.6, 4.6, 0xD2483EFF, 0x97292AFF, 1.4) end
    for _, l in ipairs({{-2, -18, 2, -15}, {1, -40, -1, -36}}) do D.line(l, 0x5E9A48FF, 2.4) end
    D.blob({-23, 2, -20, 9, 0, 13, 20, 9, 23, 2, 18, -2, 0, 1, -18, -2}, 0xD99A4EFF, 0x93602AFF, 1.8)
    D.curve(-18, 3, 0, 6, 18, 3, 0xF0C07AFF, 2.4)
  end},
  {id = "celery", name = "Foley celery", slot = "hand", price = 40, icon = {0, 4}, draw = function(D, p)
    D.rotate(0.12 - p.lean * 0.5)
    for _, q in ipairs({-1, 1, 0}) do   -- stalks, the middle one in front
      D.push(); D.translate(q * 4.5, 0); D.rotate(q * 0.16)
      for _, l in ipairs({{-6, -45}, {6, -45}, {0, -52}}) do D.shape(petals(l[1], l[2], 8), 0x5FA844FF, 0x3B7430FF, 1.3, true) end
      D.shape({-3.4, -42, 3.4, -42, 5, 16, -5, 16}, 0xB5DB84FF, 0x6C9C48FF, 1.5)
      D.line({0, -39, 0, 13}, 0xDCF0B8FF, 1.8)
      D.pop()
    end
  end},
  {id = "sticks", name = "Drumsticks", slot = "hand", price = 50, icon = {0, 8}, both = true, draw = function(D, p)
    local function stick(q)
      D.push()
      D.scale(p.held)
      D.rotate(q * (0.42 + sin(p.roll * 2 + q) * 0.25 * p.level))
      D.shape({-2.4, 17, -1.8, -42, 1.8, -42, 2.4, 17}, 0xE8C48AFF, 0x9A6E3AFF, 1.4)
      D.ellipse(0, -45, 3.4, 5, 0xF3D8A8FF, 0x9A6E3AFF, 1.4)
      D.pop()
    end
    D.push(); D.translate(p.hand_lx - p.hand_rx, p.hand_ly - p.hand_ry); stick(-1); D.pop()
    stick(1)
  end},
  {id = "iced_coffee", name = "Iced coffee", slot = "hand", price = 50, icon = {0, 18}, draw = function(D, p)
    iced(D, p, 0x6E4022FF, 0x3F2415FF, 0x4FB0A5FF, function()   -- cream sinking in
      D.blob({-10.4, -34, 10.4, -34, 10, -24, 7.6, -11, 5.5, -21, 2, -18, -1, -5, -4, -19, -7, -15, -10, -23}, 0xC99A6AFF)
      D.blob({-10.4, -34, 10.4, -34, 10.2, -28, 7, -20, 3, -27, -2, -15, -6, -26, -10.2, -27}, 0xF1DDC0FF)
    end)
  end},
  {id = "iced_matcha", name = "Iced matcha", slot = "hand", price = 50, icon = {0, 18}, draw = function(D, p)
    iced(D, p, 0xFAF4E4FF, 0x5C7F3CFF, 0xD9B77AFF, function()   -- matcha floating on milk
      D.blob({-10.4, -34, 10.4, -34, 9.8, -19, 8, -9, 4, -14, 0, -6, -4, -14, -8, -11, -9.8, -18}, 0xC5DB97FF)
      D.blob({-10.4, -34, 10.4, -34, 10, -22, 6, -16, 2, -20, -3, -13, -7, -19, -9.9, -20}, 0x86B44EFF)
    end)
  end},
  {id = "tea", name = "Bubble tea", slot = "hand", price = 60, icon = {0, 2}, draw = function(D, p)
    D.translate(0, -6)   -- held near the bottom
    D.line({3, -30, 9, -58}, 0xF2789FFF, 5)
    D.shape({-12, -36, 12, -36, 9.5, 7, -9.5, 7}, 0xE3B98CFF, 0x8E6440FF, 1.8)
    D.shape({-12, -36, 12, -36, 11.5, -28, -11.5, -28}, 0xFBEBD6FF)
    for _, b in ipairs({{-6, -13}, {0, -15}, {6, -13}, {-3.4, -19}, {4, -20}}) do D.ellipse(b[1], b[2], 2.7, 2.7, 0x3A2320FF) end
    D.shape({-14, -40, 14, -40, 14, -35, -14, -35}, 0xFFFFFFFF, 0x9AA0A8FF, 1.4)
  end},
  {id = "shoe", name = "Foley shoe", slot = "hand", price = 60, icon = {4, 0},
    colors = shades({id = "red", name = "Red", fill = 0xD8343FFF, edge = 0x5E1424FF, light = 0xFF9A94FF, shade = 0x8E1F2EFF}, "yellow", "blue", "purple", "pink", "black"), draw = function(D, p, fit, c)
    D.translate(-2, -10)
    D.rotate(-0.12 - p.lean * 0.5)
    D.shape({13, -12, 20, -14, 17, 13, 14, 13}, c.shade, c.edge, 1.6)   -- heel
    D.blob({-30, 6, -22, -3, -8, -9, 2, -12, 13, -24, 21, -30, 23, -14, 14, -5, 2, 1, -10, 9, -24, 10}, c.fill, c.edge, 1.8)
    D.curve(-21, 0, -12, -4, -5, -6, c.light, 2.4)
  end},
  {id = "maracas", name = "Maracas", slot = "hand", price = 60, icon = {0, 8}, both = true, draw = function(D, p)
    local function maraca(q, fill, edge)
      D.push()
      D.scale(p.held)
      D.rotate(q * (0.3 + sin(p.roll * 2 + q) * 0.3 * p.level))
      D.line({0, 17, 0, -22}, 0x9A6E3AFF, 6)
      D.line({0, 16, 0, -22}, 0xE8C48AFF, 3.4)
      D.ellipse(0, -36, 12.5, 15.5, fill, edge, 1.8)
      D.curve(-11, -33, 0, -28, 11, -33, 0xFFF3E4FF, 2.6)
      D.curve(-11, -39, 0, -34, 11, -39, 0xFFD95EFF, 2.6)
      D.ellipse(-4.5, -44.5, 2.4, 3, 0xFFFFFF90)
      D.pop()
    end
    D.push(); D.translate(p.hand_lx - p.hand_rx, p.hand_ly - p.hand_ry); maraca(-1, 0x3FA7A0FF, 0x226B68FF); D.pop()
    maraca(1, 0xE0584FFF, 0x8F2F3AFF)
  end},
  {id = "mic", name = "Microphone", slot = "hand", price = 70, icon = {-3, 4}, draw = function(D, p)
    D.rotate(0.2 - p.lean * 0.5)
    D.shape({-7, -26, 7, -26, 4.4, 19, -4.4, 19}, 0x3B4149FF, 0x1F2429FF, 1.8)
    D.line({-3, -22, -1.6, 15}, 0x7D8791FF, 2)
    D.ellipse(0, -39, 13, 13.5, 0xC9D0D8FF, 0x59626BFF, 1.8)
    for q = -1, 1 do   -- the grille
      D.line({q * 6 - 5, -39 - (q == 0 and 11 or 8), q * 6 + 5, -39 + (q == 0 and 11 or 8)}, 0x8C959EFF, 1.3)
      D.line({q * 6 + 5, -39 - (q == 0 and 11 or 8), q * 6 - 5, -39 + (q == 0 and 11 or 8)}, 0x8C959EFF, 1.3)
    end
    D.line({-13, -37, 13, -37}, 0x59626BFF, 4)
    D.shape({-9, -28, 9, -28, 7.5, -22, -7.5, -22}, 0x8C959EFF, 0x59626BFF, 1.4)
  end},
  {id = "wand", name = "Magic wand", slot = "hand", price = 80, icon = {-8, 8, 0.95}, draw = function(D, p)
    D.rotate(0.35 - p.lean * 0.5)
    D.line({0, 16, 0, -34}, 0x6B4A9AFF, 6)
    D.line({0, 16, 0, -34}, 0xC9A6F0FF, 3.4)
    D.shape(star(0, -45, 15, 0.5), 0xFFD95EFF, 0xB9872AFF, 1.8, true)
    local k = 0.75 + p.breath * 0.14 + p.level * 0.5   -- sparkles
    for _, s in ipairs({{-18, -60, 5}, {17, -62, 4}, {20, -38, 5}, {-17, -32, 3.5}}) do
      D.shape(star(s[1], s[2], s[3] * k, 0.35), 0xFFF3B8FF, nil, nil, true)
    end
  end},
  {id = "recorder", name = "Field recorder", slot = "hand", price = 100, icon = {0, -6}, draw = function(D, p)
    D.translate(0, -14)
    for q = -1, 1, 2 do   -- a stereo pair
      D.push(); D.translate(q * 5, -27); D.rotate(-q * 0.6)
      box(D, -3.4, -10, 6.8, 15, 0xC9D0D8FF, 0x59626BFF, 1.4)
      D.pop()
    end
    D.shape({-11, -24, 11, -24, 14, -21, 14, 16, 11, 19, -11, 19, -14, 16, -14, -21}, 0x3B4149FF, 0x7D8791FF, 1.8)
    box(D, -10, -18, 20, 13, 0x12282AFF)
    for i = 0, 1 do   -- its meters follow playback
      local w = 2 + 14 * max(0, min(1, p.level * (1 - i * 0.12)))
      D.line({-8, -14.5 + i * 5, -8 + w, -14.5 + i * 5}, 0x7CF0C0FF, 2.6)
    end
    D.ellipse(0, 1, 4, 4, p.cans > 0.5 and 0xFF4A44FF or 0xA83A3AFF)
  end},
  {id = "boom", name = "Boom mic", slot = "hand", price = 110, icon = {-14, 8, 0.8}, draw = function(D, p)
    D.rotate(0.28 - p.lean * 0.5)
    D.line({0, 26, 0, -52}, 0x22272CFF, 6)
    D.line({0, 26, 0, -52}, 0x66717CFF, 2.4)
    D.line({0, -22, 0, -27}, 0xF08A3CFF, 7)
    D.translate(0, -64)
    D.rotate(-1.25)
    fluffy(D, 10, 18)
  end},
  {id = "saber", name = "Laser sword", slot = "hand", price = 140, icon = {-13, 8, 0.8},
    colors = shades(
      {id = "green", name = "Green", fill = 0x53F07AFF, light = 0xEFFFF2FF},
      {id = "blue", name = "Blue", fill = 0x45A6FFFF, light = 0xEEF8FFFF},
      {id = "red", name = "Red", fill = 0xFF4242FF, light = 0xFFEFECFF},
      {id = "purple", name = "Purple", fill = 0xB35CFFFF, light = 0xF8EFFFFF},
      {id = "yellow", name = "Yellow", fill = 0xFFD23CFF, light = 0xFFFBE6FF},
      {id = "pink", name = "Pink", fill = 0xFF62C0FF, light = 0xFFF0F9FF}), draw = function(D, p, fit, c)
    D.rotate(0.38 - p.lean * 0.5)
    local glow = 1 + p.breath * 0.06 + p.level * 0.5
    D.curve(0, -18, 0, -40, 0, -78, D.alpha(c.fill, 0.22), 17 * glow)
    D.curve(0, -18, 0, -40, 0, -78, D.alpha(c.fill, 0.5), 10.5)
    D.curve(0, -18, 0, -40, 0, -78, c.light, 5)
    D.line({0, 15, 0, -15}, 0x59626BFF, 9)
    D.line({0, 14, 0, -14}, 0xC9D0D8FF, 6.4)
    for i = 0, 2 do D.line({-3.4, 11 - i * 3.5, 3.4, 11 - i * 3.5}, 0x2F363CFF, 1.8) end
    D.line({-4.5, -13, 4.5, -13}, 0x2F363CFF, 3)
  end},
  {id = "cake", name = "Birthday cake", slot = "hand", icon = {0, -4}, draw = function(D, p)
    D.translate(0, -9)
    D.ellipse(0, 1, 22, 5, 0xF6F3EAFF, 0xA9B0B8FF, 1.6)
    D.shape({-16, -21, 16, -21, 16, 0, -16, 0}, 0xF6D79AFF, 0xA8763EFF, 1.6)
    D.line({-16, -10, 16, -10}, 0xE8728AFF, 3.4)
    D.blob({-18, -24, 0, -27, 18, -24, 17, -15, 11, -19, 5, -13, -2, -19, -8, -14, -13, -19, -18, -15}, 0xFFF0F4FF, 0xD69AAEFF, 1.4)
    D.line({0, -25, 0, -38}, 0x6FB3E0FF, 4)
    local w = p.breath * 0.8 - p.lean * 12
    D.blob({0, -38, -3.6, -42, w, -50, 3.6, -42}, 0xFFB03AFF)
    D.ellipse(0, -41, 1.6, 2.4, 0xFFF6C8FF)
  end},

  -- Holidays, in the order they come. They're last, so the shop has them together at the end of
  -- each tab, and they're sold all year
  {id = "boppers", name = "Heart boppers", slot = "head", price = 50, holiday = true, small = true, tall = true, icon = {0, 2},
    colors = shades("red", "pink", "purple", "blue", "yellow", "white"), draw = function(D, p, fit, c)
    D.curve(-27, 10, 0, -9, 27, 10, c.edge, 5)
    D.curve(-27, 9.4, 0, -9.6, 27, 9.4, c.fill, 2.4)
    for q = -1, 1, 2 do
      local s = q * 5 - p.head_tilt * 22 - p.lean * 18 + p.breath * 0.8   -- they wobble on their springs
      D.curve(q * 13, 1, q * 14, -14, q * 15 + s, -25, 0x8C959EFF, 2.2)
      D.push(); D.translate(q * 15 + s, -33); D.rotate(q * 0.15 + s * 0.02); D.scale(1.05)
      D.blob(HEART, c.fill, c.edge, 1.8)
      D.curve(-6.5, -2.5, -6.5, -5.5, -4, -6, 0xFFFFFFB0, 2)
      D.pop()
    end
  end},
  {id = "leprechaun", name = "Lucky hat", slot = "head", price = 80, holiday = true, icon = {0, 4}, draw = function(D, p)
    local G, E = 0x3F9A52FF, 0x1F5A30FF
    D.shape({-23, -44, 23, -44, 21, 4, -21, 4}, G, E, 2)
    D.line({-18, -39, -17, -14}, 0x74C47EFF, 3)
    D.shape({-21.6, -10, 21.6, -10, 21.2, 1, -21.2, 1}, 0x24302AFF)
    D.shape({-8, -12, 8, -12, 8, 3, -8, 3}, nil, 0xA87820FF, 5)
    D.shape({-8, -12, 8, -12, 8, 3, -8, 3}, nil, GOLD, 3)
    D.blob({-42, 1, -24, 1, 0, 3, 24, 1, 42, 1, 28, 11, 0, 13, -28, 11}, G, E, 2)
    D.push(); D.translate(15, -17); D.rotate(0.25 - p.head_tilt * 0.5); clover(D, 0.75, 0x8EDB7CFF, E); D.pop()
  end},
  {id = "bunny_ears", name = "Bunny ears", slot = "head", price = 50, holiday = true, small = true, tall = true, icon = {0, 10, 0.9},
    colors = shades("white", "pink", "brown", "black", "yellow", "purple"), draw = function(D, p, fit, c)
    for q = -1, 1, 2 do
      D.push()
      D.translate(q * 13, 2)
      D.rotate(q * 0.16 - p.head_tilt * 0.5 - p.lean * 0.5 + (q < 0 and p.ear_l or p.ear_r) * 0.4)
      D.blob({-7, 3, -11, -20, -7, -44, 0, -52, 7, -44, 11, -20, 7, 3}, c.fill, c.edge, 1.8)
      D.blob({-3.4, -3, -5.6, -21, -3.4, -38, 0, -43, 3.4, -38, 5.6, -21, 3.4, -3}, c.id == "pink" and 0xFFE0EAFF or 0xF7B6C8FF)
      D.pop()
    end
    D.curve(-28, 10, 0, -9, 28, 10, c.edge, 6)
    D.curve(-28, 9.6, 0, -9.4, 28, 9.6, c.fill, 3.4)
  end},
  {id = "star_hat", name = "Stars and stripes hat", slot = "head", price = 80, holiday = true, icon = {0, 4}, draw = function(D, p)
    local W, E = 0xFBF8F0FF, 0x2A3A66FF
    local function half(y) return 25 - (y + 46) * 0.08 end   -- a little wider at the top
    D.shape({-half(-46), -46, half(-46), -46, half(4), 4, -half(4), 4}, W)
    for i = -1, 1 do D.shape({i * 17 - 4.4, -46, i * 17 + 4.4, -46, i * 14.6 + 3.8, 4, i * 14.6 - 3.8, 4}, 0xD2414CFF) end
    D.shape({-half(-46), -46, half(-46), -46, half(4), 4, -half(4), 4}, nil, E, 2)
    D.shape({-half(-14), -14, half(-14), -14, half(2), 2, -half(2), 2}, 0x3A569EFF, E, 1.6)
    for i = -1, 1 do D.shape(star(i * 14, -6, 5.4, 0.45), 0xFFFFFFFF, nil, nil, true) end
    D.blob({-41, 1, -24, 2, 0, 4, 24, 2, 41, 1, 28, 11, 0, 13, -28, 11}, 0x3A569EFF, E, 2)
  end},
  {id = "witch", name = "Witch hat", slot = "head", price = 90, holiday = true, icon = {0, 4, 0.9},
    colors = shades({id = "black", name = "Black", fill = 0x2B2733FF, edge = 0x6E6480FF, trim = 0xEC8A3CFF}, "purple", "green", "red", "blue", "orange"), draw = function(D, p, fit, c)
    local s = p.head_tilt * 22 + p.lean * 18 - p.breath * 0.5
    D.blob({-25, 5, -19, -14, -13, -33, -20 - s * 0.4, -46, -36 - s, -50, -18 - s * 0.6, -59, 0, -53, 10, -36, 18, -14, 25, 5}, c.fill, c.edge, 2)
    D.curve(-13, -33, -6, -32, -2, -36, c.edge, 1.8)   -- creases
    D.curve(13, -28, 7, -26, 3, -28, c.edge, 1.8)
    D.shape({-21.5, -9, 21.5, -9, 24, 3, -24, 3}, c.trim)
    D.shape({-6.5, -10, 6.5, -10, 6.5, 2, -6.5, 2}, nil, 0x7A5410FF, 4.6)
    D.shape({-6.5, -10, 6.5, -10, 6.5, 2, -6.5, 2}, nil, 0xFFD95EFF, 2.8)
    D.blob({-53, 5, -28, 0, 0, 3, 28, 0, 53, 5, 30, 13, 0, 15, -30, 13}, c.fill, c.edge, 2)
  end},
  {id = "pumpkin", name = "Jack-o'-lantern", slot = "head", price = 100, holiday = true, icon = {0, 2}, draw = function(D, p)
    local O, E = 0xEE8630FF, 0xA04E12FF
    D.shape({-4, -32, -6, -45, 3, -48, 4, -32}, 0x6E8F45FF, 0x40592AFF, 1.8)
    D.curve(5, -36, 16, -46, 20, -36, 0x6E8F45FF, 2.4)
    for q = -1, 1, 2 do D.ellipse(q * 21, -13, 15, 20, O, E, 1.8) end
    for q = -1, 1, 2 do D.ellipse(q * 11, -14, 15, 22, 0xF5933CFF, E, 1.8) end
    D.ellipse(0, -14, 11, 23, 0xFBA04AFF)
    local glow = D.mix(0xFFC93CFF, 0xFFF6B8FF, max(0, min(1, 0.4 + p.breath * 0.25 + p.level * 0.6)))   -- the candle
    for q = -1, 1, 2 do D.shape({q * 11 - 6, -15, q * 11, -26, q * 11 + 6, -15}, glow, 0x7A3508FF, 1.8) end
    D.shape({-20, -10, -11, -6, -7, -9, -3, -5, 3, -5, 7, -9, 11, -6, 20, -10, 13, 2, 5, 5, 2, 1, -2, 1, -5, 5, -13, 2}, glow, 0x7A3508FF, 1.8, true)
  end},
  {id = "turkey", name = "Roast turkey", slot = "head", price = 90, holiday = true, icon = {0, -4}, draw = function(D, p)
    local B, E = 0xC57A38FF, 0x74401AFF
    D.ellipse(0, 4, 42, 7.5, 0xF3EFE4FF, 0xA9A294FF, 1.8)
    for i = -3, 3 do D.ellipse(i * 11.5, 3 - abs(i) * 0.4, 7, 5, i % 2 == 0 and 0x7CB658FF or 0x97CB6CFF, 0x4C7F36FF, 1.2) end
    D.blob({-28, 1, -30, -14, -18, -29, 0, -33, 18, -29, 30, -14, 28, 1, 0, 4}, B, E, 2)
    D.curve(-14, -22, -4, -28, 8, -26, 0xE9AC68FF, 3.4)
    for q = -1, 1, 2 do   -- drumsticks
      D.push()
      D.translate(q * 22, -6); D.rotate(q * (0.5 + p.head_tilt * 0.1 * q))
      D.line({0, -14, 0, -31}, 0xA9A294FF, 7)
      for k = -1, 1, 2 do D.ellipse(k * 3.2, -32, 4, 4, 0xFBF6EAFF, 0xA9A294FF, 1.4) end
      D.line({0, -14, 0, -31}, 0xFBF6EAFF, 4.6)
      D.blob({-5, -19, 5, -19, 11, -4, 8, 6, 0, 9, -8, 6, -11, -4}, 0xD28743FF, E, 1.8)
      D.curve(-5, -3, -5, -9, -2, -13, 0xF0BA7AFF, 2.4)
      D.pop()
    end
  end},
  {id = "santa", name = "Santa hat", slot = "head", price = 80, holiday = true, icon = {-9, 0, 0.95},
    colors = shades({id = "red", name = "Red", fill = 0xD23A42FF, edge = 0x8A2230FF}, "green", "blue", "purple", "pink", "black"), draw = function(D, p, fit, c)
    local W, E = 0xFBF8F2FF, 0xB9B4AAFF
    local s = -p.head_tilt * 26 - p.lean * 20 + p.breath * 0.6
    D.blob({-30, 4, -26, -18, -10, -35, 13, -40, 34, -31, 46 + s * 0.6, -14, 50 + s, 3, 42 + s, 6, 35 + s * 0.5, -6, 27, -13, 30, 4, 0, 1}, c.fill, c.edge, 1.8)
    D.curve(28, -13, 23, -21, 14, -24, c.edge, 1.8)
    for _, b in ipairs({{-29, 4}, {29, 4}, {-15, 1}, {15, 1}, {0, 0}}) do D.ellipse(b[1], b[2], 10, 8.5, W, E, 1.6) end
    for i = -3, 2 do D.ellipse(i * 10 + 5, 2 + abs(i + 0.5) * 0.5, 7.5, 6.5, W) end
    D.ellipse(47 + s, 10, 9, 9, W, E, 1.6)
  end},
  {id = "antlers", name = "Reindeer antlers", slot = "head", price = 60, holiday = true, small = true, tall = true, icon = {0, 6}, draw = function(D, p)
    for q = -1, 1, 2 do
      D.push()
      D.translate(q * 15, 4); D.scale(q, 1); D.rotate(0.12)
      for pass = 1, 2 do
        local col, w = pass == 1 and 0x5F3C1EFF or 0xB5824EFF, pass == 1 and 9 or 5.6
        D.curve(0, 2, 1, -20, 13, -42, col, w)
        D.curve(2, -14, 14, -16, 19, -26, col, w * 0.9)
        D.curve(5, -25, -4, -30, -4, -41, col, w * 0.9)
      end
      D.pop()
    end
    D.curve(-27, 10, 0, -9, 27, 10, 0x8A2230FF, 6)
    D.curve(-27, 9.6, 0, -9.4, 27, 9.6, 0xD23A42FF, 3.4)
    for q = -1, 1, 2 do   -- bells
      D.ellipse(q * 15, 4.5, 5.4, 5.4, GOLD, 0x9A6E16FF, 1.5)
      D.ellipse(q * 15, 6.5, 1.5, 1.5, 0x5A3F10FF)
    end
  end},

  {id = "clover_glasses", name = "Clover glasses", slot = "eyes", price = 70, holiday = true, draw = function(D, p, fit)
    local gap, r = fit.eyes[1], fit.eyes[2]
    glasses(D, gap, r, 0x2E7D42FF, 3.5)
    for q = -1, 1, 2 do
      D.push(); D.translate(q * gap, r * 0.12); D.scale(min(r * 1.35, gap * 0.98) / 20)
      D.curve(0, 4, 1, 14, q * 6, 21, 0x2E7D42FF, 5)
      clover(D, 1, 0x56B765D0, 0x2E7D42FF, 3)
      D.line({-8, -11, -4, -15}, 0xFFFFFFA0, 2.6)
      D.pop()
    end
  end},
  {id = "bat_glasses", name = "Bat glasses", slot = "eyes", price = 70, holiday = true,
    colors = shades({id = "black", name = "Black", fill = 0x2B2733FF, edge = 0x7A6C94FF, light = 0xB48CF0FF}, "purple", "orange", "green", "red", "pink"), draw = function(D, p, fit, c)
    local gap, r = fit.eyes[1], fit.eyes[2]
    local w = gap + r * 1.75
    for q = -1, 1, 2 do   -- a wing around each eye
      D.push(); D.scale(q, 1)
      D.shape({0, -r * 0.5, gap * 0.5, -r * 0.8, gap, -r * 1.2, gap + r * 0.9, -r * 1.35, w, -r * 1.75, w - r * 0.1, -r * 0.3, gap + r * 1.1, r * 0.75, gap + r * 0.55, r * 0.95,
        gap, r * 1.3, gap - r * 0.5, r * 0.95, gap * 0.35, r * 0.6, 0, r * 0.7}, c.fill, nil, nil, true)
      D.line({0, -r * 0.5, gap * 0.5, -r * 0.8, gap, -r * 1.2, gap + r * 0.9, -r * 1.35, w, -r * 1.75, w - r * 0.1, -r * 0.3, gap + r * 1.1, r * 0.75, gap + r * 0.55, r * 0.95,
        gap, r * 1.3, gap - r * 0.5, r * 0.95, gap * 0.35, r * 0.6, 0, r * 0.7}, c.edge, 1.8)
      D.pop()
      D.ellipse(q * gap, -r * 0.05, r * 0.82, r * 0.82, 0x15131AFF, c.light, 2.2)
      D.line({q * gap - r * 0.42, r * 0.1, q * gap - r * 0.05, -r * 0.45}, 0xFFFFFF70, 2.6)
      D.shape({q * 5 - 3, -r * 0.5, q * 5 + q, -r * 0.5 - 8, q * 5 + 3, -r * 0.5}, c.fill, c.edge, 1.4)   -- its ears
    end
  end},
  {id = "snow_glasses", name = "Snowflake glasses", slot = "eyes", price = 80, holiday = true, draw = function(D, p, fit)
    local gap, r = fit.eyes[1], fit.eyes[2]
    glasses(D, gap, r, 0x5FA9DCFF, 3.5)
    for q = -1, 1, 2 do
      D.push(); D.translate(q * gap, 0); D.scale(min(r * 1.45, gap * 0.98) / 20)
      for pass = 1, 2 do   -- an edge first, so it shows on white faces
        local col, w = pass == 1 and 0x4B93C8FF or 0xE9F7FFFF, pass == 1 and 6 or 3
        for i = 0, 5 do
          local a = i * pi / 3 + pi / 6
          local x, y = cos(a), sin(a)
          D.line({x * 10, y * 10, x * 20, y * 20}, col, w)
          for k = -1, 1, 2 do D.line({x * 14, y * 14, x * 14 + cos(a + k * 0.9) * 6, y * 14 + sin(a + k * 0.9) * 6}, col, w * 0.9) end
        end
      end
      D.ellipse(0, 0, 12, 12, 0xBFE6FA60, 0x4B93C8FF, 4.6)
      D.ellipse(0, 0, 12, 12, nil, 0xE9F7FFFF, 2.2)
      D.line({-6, 0, -2, -6}, 0xFFFFFFB0, 2.4)
      D.pop()
    end
  end},

  {id = "locket", name = "Heart locket", slot = "neck", price = 80, holiday = true, icon = {0, -4}, draw = function(D, p)
    for pass = 1, 2 do D.curve(-30, 0, 0, 26, 30, 0, pass == 1 and 0x9A6E16FF or 0xF7D470FF, pass == 1 and 4 or 2) end
    D.translate(0, 13)
    D.rotate(-p.lean - p.head_tilt * 0.6)
    D.ellipse(0, 1, 3.4, 3.4, nil, 0xB9872AFF, 2)
    D.translate(0, 15); D.scale(1.45)
    D.blob(HEART, GOLD, 0x9A6E16FF, 1.5)
    D.push(); D.scale(0.58); D.translate(0, 0.5); D.blob(HEART, 0xE0446CFF, 0x9A2A4AFF, 1.8); D.pop()
    D.curve(-8, -2.5, -8, -6, -5, -7, 0xFFF6D0FF, 1.6)
  end},
  {id = "clover_beads", name = "Lucky beads", slot = "neck", price = 50, holiday = true, icon = {0, -8}, draw = function(D, p)
    for i = -6, 6 do
      local x, y = i * 5.3, 17 - i * i * 0.45
      D.ellipse(x, y, 3.8, 3.8, i % 2 == 0 and 0x4FB564FF or 0xF3C14BFF, i % 2 == 0 and 0x24663AFF or 0x9A6E16FF, 1.2)
      D.ellipse(x - 1.2, y - 1.3, 1.1, 1.1, 0xFFFFFFC0)
    end
    D.translate(0, 29)
    D.rotate(-p.lean - p.head_tilt * 0.6)
    D.ellipse(0, 0, 13, 13, GOLD, 0x9A6E16FF, 1.8)
    D.translate(0, 1); clover(D, 0.5, 0x3F9A52FF, 0x1F5A30FF, 2)
  end},
  {id = "candy_corn", name = "Candy corn necklace", slot = "neck", price = 50, holiday = true, draw = function(D, p)
    D.curve(-32, -1, 0, 20, 32, -1, 0x4A3A58FF, 2.6)
    for _, i in ipairs({-2, 2, -1, 1, 0}) do
      D.push()
      D.translate(i * 12.6, 9 - i * i * 1.9)
      D.rotate(-i * 0.22 - p.lean * 0.8 - p.head_tilt * 0.4)
      D.blob({-3, 1, 0, -1, 3, 1, 7.5, 14, 5.5, 18, 0, 19, -5.5, 18, -7.5, 14}, 0xF58A2EFF, 0xA8561AFF, 1.6)   -- point up
      D.shape({-3.2, 1.6, 0, -0.4, 3.2, 1.6, 4.6, 6, -4.6, 6}, 0xFFF8E8FF)
      D.blob({-6.6, 13, 6.6, 13, 5, 17.2, 0, 18.2, -5, 17.2}, 0xFFD34AFF)
      D.pop()
    end
  end},
  {id = "leaves", name = "Autumn leaves", slot = "neck", price = 60, holiday = true, draw = function(D, p)
    local COLORS = {{0xD9582FFF, 0x86301AFF}, {0xEFA638FF, 0x96611AFF}, {0xB93A35FF, 0x6E1E22FF}, {0xC98A3CFF, 0x75481AFF}}
    D.curve(-33, -1, 0, 26, 33, -1, 0x6B4A2AFF, 4)
    for _, i in ipairs({-3, 3, -2, 2, -1, 1, 0}) do
      local c = COLORS[i % 4 + 1]
      D.push()
      D.translate(i * 10.6, 11 - i * i * 1.5); D.rotate(-i * 0.28 - p.lean * 0.6 + (i % 2 == 0 and 0.15 or -0.15))
      D.shape(LEAF, c[1], c[2], 1.4, true)
      D.line({0, -3, 0, 12}, c[2], 1.4)
      for q = -1, 1, 2 do D.line({0, 6, q * 5, 2}, c[2], 1.1) end
      D.pop()
    end
    for q = -1, 1, 2 do D.ellipse(q * 5, 6, 3, 3, 0xD2333FFF, 0x7E1A2AFF, 1.2) end
  end},
  {id = "lights", name = "String lights", slot = "neck", price = 80, holiday = true, turns = true, draw = function(D, p)
    local COLORS = {0xFF5148FF, 0xFFD23CFF, 0x4FD870FF, 0x4FA8FFFF, 0xFF74C4FF}
    D.curve(-32, 0, 0, 19, 32, 0, 0x2C6B3CFF, 4)
    D.curve(-32, 3, 0, 14, 32, 3, 0x2C6B3CFF, 2.4)
    for i = -3, 3 do
      local col = COLORS[(i + 3) % 5 + 1]
      local on = 0.5 + 0.5 * sin(p.turn * 3 + i * 2.1)   -- they take turns, faster with the music
      D.push()
      D.translate(i * 9.6, 10 - i * i * 0.95); D.rotate(-i * 0.2 - p.lean * 0.5)
      D.ellipse(0, 9, 10, 11, D.alpha(col, 0.1 + 0.28 * on))
      box(D, -2.6, -1, 5.2, 5, 0x2C6B3CFF)
      D.blob({-3.6, 4, 3.6, 4, 4.8, 9, 0, 16, -4.8, 9}, D.mix(D.mix(col, 0x2A2430FF, 0.4), col, on), 0x2A243090, 1.2)
      D.ellipse(-1.4, 8, 1.2, 2, D.alpha(0xFFFFFFFF, 0.35 + 0.6 * on))
      D.pop()
    end
  end},

  {id = "cupid", name = "Cupid's bow", slot = "back", price = 110, holiday = true, icon = {0, 34, 0.85}, draw = function(D, p)
    D.translate(0, -78)
    D.rotate(0.85 - p.lean * 0.4)
    D.line({-86, 4, 0, 34, 86, 4}, 0xF4ECE0FF, 1.8)   -- the string, pulled back
    for pass = 1, 2 do
      local col, w = pass == 1 and 0x9A2A4AFF or 0xF27A9EFF, pass == 1 and 10 or 6.4
      D.curve(-86, 4, -62, -44, 0, -44, col, w)
      D.curve(0, -44, 62, -44, 86, 4, col, w)
    end
    for q = -1, 1, 2 do D.ellipse(q * 86, 4, 5, 5, GOLD, 0x9A6E16FF, 1.6) end
    D.line({0, 78, 0, -98}, 0x75481AFF, 6.5)
    D.line({0, 78, 0, -98}, 0xE0B070FF, 3.6)
    for i = 0, 2 do for q = -1, 1, 2 do D.shape({0, 62 + i * 9, q * 11, 70 + i * 9, q * 11, 77 + i * 9, 0, 69 + i * 9}, 0xFFFFFFFF, 0xD08AA0FF, 1.2) end end
    D.translate(0, -104); D.rotate(pi); D.scale(1.6, 2.1)   -- point first
    D.blob(HEART, 0xE0446CFF, 0x8A2040FF, 1.4)
  end},
  {id = "rainbow", name = "Rainbow", slot = "back", price = 140, holiday = true, icon = {0, 46, 0.72}, draw = function(D, p)
    local COLORS = {0xF0605AFF, 0xF79A45FF, 0xFBD64FFF, 0x6CC46AFF, 0x55A6E8FF, 0x9A74DCFF}
    for i, col in ipairs(COLORS) do
      local rx, ry, pts = 98 - i * 7, 168 - i * 7, {}
      for k = 0, 24 do
        local a = pi + k / 24 * pi
        pts[#pts + 1], pts[#pts + 2] = cos(a) * rx, -14 + sin(a) * ry
      end
      D.line(pts, col, 7.6)
    end
    for q = -1, 1, 2 do   -- a cloud at each end
      local y = p.breath * 0.8 * q
      for pass = 1, 2 do
        for _, b in ipairs({{58, -10, 13}, {89, -9, 11}, {74, -18, 17}, {76, -6, 15}}) do
          D.ellipse(q * b[1], b[2] + y, b[3], b[3] * 0.85, 0xFFFFFFFF, pass == 1 and 0xB4C6D8FF or nil, 3.4)
        end
      end
    end
  end},
  {id = "fireworks", name = "Fireworks", slot = "back", price = 150, holiday = true, turns = true, icon = {0, 64, 0.85}, draw = function(D, p)
    for k, b in ipairs({{-74, -146, 0xFF6A5EFF, 0xFFD9A0FF}, {72, -160, 0xFFD34AFF, 0xFFF6D0FF}, {77, -90, 0x5FB4FFFF, 0xDDF2FFFF}, {-77, -70, 0xC48BFFFF, 0xF2E2FFFF}}) do
      local t = (p.turn * 3 / (2 * pi) + k * 0.31) % 1   -- each bursts when its turn comes
      local r, fade = 6 + 22 * t ^ 0.5, 1 - t ^ 3
      for i = 0, 9 do
        local a = i * pi / 5 + k
        local x, y, drop = cos(a), sin(a), t * t * 7
        D.line({b[1] + x * r * (0.3 + 0.4 * t), b[2] + y * r * (0.3 + 0.4 * t) + drop * 0.5, b[1] + x * r, b[2] + y * r + drop}, D.alpha(b[3], fade), 3.4)
        D.ellipse(b[1] + x * (r + 3), b[2] + y * (r + 3) + drop, 2.3, 2.3, D.alpha(b[4], fade))
      end
      if t < 0.3 then D.ellipse(b[1], b[2], 8, 8, D.alpha(0xFFFFFFFF, 0.8 - t * 2.6)) end
    end
  end},
  {id = "ghost", name = "Little ghost", slot = "back", price = 120, holiday = true, icon = {-78, 110, 1.6}, draw = function(D, p)
    local s = -p.lean * 60 - p.head_tilt * 14
    D.translate(80 + s, -140 - p.breath * 3)   -- it floats along
    D.rotate(0.1 - p.lean * 0.6)
    D.blob({-18, 22, -20, 0, -15, -19, 0, -27, 15, -19, 20, 0, 21, 22, 14, 30, 8, 23, 1, 31, -6, 23, -13, 30}, 0xF8F7FFF4, 0xA9A3CCFF, 2)
    for q = -1, 1, 2 do
      D.ellipse(q * 7 + p.face_x * 2 - 1, -7 + p.face_y * 2, 3, 4.2, 0x3A3350FF)
      D.ellipse(q * 7 + p.face_x * 2 - 2, -9 + p.face_y * 2, 1, 1.3, 0xFFFFFFFF)
      D.ellipse(q * 12 - 1, 0, 3.4, 2.2, 0xF7B6C8FF)
      D.curve(q * 19, 5, q * 26, 3, q * 25, -4 - p.breath, 0xA9A3CCFF, 7)
      D.curve(q * 18, 5, q * 26, 3, q * 25, -4 - p.breath, 0xF8F7FFFF, 4)
    end
    D.ellipse(-1 + p.face_x * 2, 2 + p.face_y, 2.8, 3 + p.level * 2.5, 0x3A3350FF)
  end},
  {id = "turkey_tail", name = "Turkey tail", slot = "back", price = 110, holiday = true, icon = {0, 46, 0.78}, draw = function(D, p)
    local COLORS = {{0xD9582FFF, 0x86301AFF}, {0xEFA638FF, 0x96611AFF}, {0xA0592FFF, 0x5A2E18FF}}
    local spread = 0.27 + p.breath * 0.004 + min(0.03, p.level * 0.04)
    for _, i in ipairs({-5, 5, -4, 4, -3, 3, -2, 2, -1, 1, 0}) do
      local c = COLORS[abs(i) % 3 + 1]
      D.push()
      D.translate(0, -52); D.rotate(i * spread - p.lean * 0.3)
      local l = 102 + (5 - abs(i)) * 5
      D.blob({-6, -20, -15, -l + 24, -11, -l + 5, 0, -l, 11, -l + 5, 15, -l + 24, 6, -20}, c[1], c[2], 2)
      D.blob({-5, -l + 25, -7, -l + 14, 0, -l + 7, 7, -l + 14, 5, -l + 25, 0, -l + 31}, 0xFBE6BCFF)
      D.line({0, -20, 0, -l + 18}, c[2], 1.8)
      D.pop()
    end
  end},
  {id = "sack", name = "Sack of presents", slot = "back", price = 130, holiday = true, icon = {-54, 22, 1.05}, draw = function(D, p)
    D.translate(-4, -p.breath * 0.4)
    local function gift(x, y, r, w, h, fill, edge, bow)
      D.push(); D.translate(x, y); D.rotate(r - p.lean * 0.3)
      box(D, -w, -h, w * 2, h * 2, fill, edge, 1.8)
      D.line({0, -h, 0, h}, bow, 5)
      D.line({-w, 0, w, 0}, bow, 5)
      for q = -1, 1, 2 do D.blob({0, -h, q * 5, -h - 9, q * 12, -h - 8, q * 9, -h - 1}, bow, edge, 1.4) end
      D.pop()
    end
    gift(64, -124, -0.25, 14, 14, 0x4FA862FF, 0x245A36FF, 0xFFE08AFF)
    gift(90, -112, 0.35, 12, 13, 0x5C9BE0FF, 0x2A4F85FF, 0xFFFFFFFF)
    D.blob({50, -104, 72, -110, 100, -98, 98, -88, 106, -60, 102, -24, 74, -4, 20, -2, -10, -30, 14, -70}, 0xC9404CFF, 0x7E2230FF, 2.2)
    D.curve(62, -84, 82, -70, 84, -34, 0x8F2635FF, 2.4)
    D.curve(88, -82, 98, -62, 94, -34, 0x8F2635FF, 2.4)
    D.curve(50, -97, 74, -95, 100, -89, 0xA87820FF, 7.5)   -- tied with a rope
    D.curve(50, -97, 74, -95, 100, -89, 0xF3D37AFF, 4.6)
  end},

  {id = "lantern", name = "Paper lantern", slot = "hand", price = 60, holiday = true, icon = {-10, 9},
    colors = shades({id = "red", name = "Red", fill = 0xE2403AFF, edge = 0x8E1E22FF}, "orange", "yellow", "pink", "blue", "purple"), draw = function(D, p, fit, c)
    D.line({-5, 16, 9, -52, 23, -56}, 0x5F3C1EFF, 5)
    D.line({-5, 16, 9, -52, 23, -56}, 0xA06C40FF, 2.6)
    D.translate(22, -55)
    D.rotate(-p.lean * 1.2 - p.head_tilt * 0.6 - sin(p.hand_ry * 0.05) * 0.1)   -- hangs from the tip
    D.line({0, 0, 0, 9}, 0x5F3C1EFF, 1.6)
    D.ellipse(0, 23, 23, 20, D.alpha(0xFFD27AFF, 0.16 + p.breath * 0.04 + p.level * 0.2))
    D.ellipse(0, 23, 16, 13.5, c.fill, c.edge, 1.8)
    D.ellipse(0, 23, 8.5, 12.4, D.alpha(0xFFF0B0FF, 0.4 + p.level * 0.4))
    for q = -1, 1, 2 do D.curve(q * 5, 10.6, q * 12, 23, q * 5, 35.4, D.alpha(c.edge, 0.55), 1.3) end
    for _, y in ipairs({8, 35}) do box(D, -6.5, y, 13, 3.6, GOLD, 0x9A6E16FF, 1.2) end
    for i = -1, 1 do D.line({i * 2.6, 39, i * 3.6, 51}, GOLD, 2) end
  end},
  {id = "roses", name = "Roses", slot = "hand", price = 60, holiday = true, icon = {0, 6},
    colors = shades("red", "pink", "white", "yellow", "orange", "purple"), draw = function(D, p, fit, c)
    D.rotate(0.12 - p.lean * 0.4)
    for _, l in ipairs({{-20, -33, -0.9}, {20, -33, 0.9}, {-9, -47, -0.3}, {10, -47, 0.35}}) do
      D.push(); D.translate(l[1], l[2]); D.rotate(l[3]); D.blob({0, 8, -6, -2, 0, -13, 6, -2}, 0x5FA65AFF, 0x32633AFF, 1.4); D.pop()
    end
    D.blob({-24, -29, 0, -35, 24, -29, 7, 8, 10, 18, 0, 15, -10, 18, -7, 8}, 0xF8F0E2FF, 0xB9AD93FF, 1.6)
    for _, f in ipairs({{0, -45, 9.5}, {-13, -35, 9.5}, {13, -35, 9.5}, {0, -29, 10}}) do
      D.ellipse(f[1], f[2], f[3], f[3], c.fill, c.edge, 1.6)
      D.curve(f[1] - 5, f[2] + 1, f[1] - 2, f[2] + 7, f[1] + 5, f[2] + 2, c.edge, 1.5)
      D.curve(f[1] - 3, f[2] - 2, f[1] + 1, f[2] - 7, f[1] + 4, f[2] - 1, c.edge, 1.5)
      D.curve(f[1] - 1, f[2] + 1, f[1] + 1, f[2] + 2, f[1] + 2, f[2] - 1, c.edge, 1.3)
    end
    D.shape({-13, -15, 24, -29, 7, 8, -7, 8}, 0xFFF9EEFF, 0xB9AD93FF, 1.4)
    for q = -1, 1, 2 do D.blob({0, 5, q * 10, -1, q * 15, 4, q * 10, 11}, c.id == "white" and 0x8DB4F0FF or c.light, c.edge, 1.4) end
  end},
  {id = "pot_of_gold", name = "Pot of gold", slot = "hand", price = 90, holiday = true, icon = {0, -2}, draw = function(D, p)
    D.translate(0, -10)
    for _, b in ipairs({{-11, -26}, {11, -26}, {0, -28}, {-6, -32}, {6, -32}, {0, -36}}) do
      D.ellipse(b[1], b[2], 7, 5.6, 0xFFD95EFF, 0x9A6E16FF, 1.4)
      D.ellipse(b[1], b[2] - 0.4, 3.6, 2.6, nil, 0xC9962FFF, 1.1)
    end
    D.blob({-17, -22, 17, -22, 23, -8, 18, 6, 8, 10, -8, 10, -18, 6, -23, -8}, 0x3A3F49FF, 0x7D8791FF, 1.8)
    D.curve(-17, -10, -17, 0, -10, 5, 0x6E7683FF, 2.6)
    D.blob({-21, -26, 0, -23.5, 21, -26, 21, -19, 0, -16.5, -21, -19}, 0x4C525EFF, 0x7D8791FF, 1.6)
    local k = 0.7 + p.breath * 0.16 + p.level * 0.5
    for _, s in ipairs({{-18, -40, 5}, {17, -42, 4.4}, {4, -47, 3.6}}) do D.shape(star(s[1], s[2], s[3] * k, 0.35), 0xFFF6C8FF, nil, nil, true) end
  end},
  {id = "egg_basket", name = "Egg basket", slot = "hand", price = 60, holiday = true, icon = {0, -21, 0.95}, draw = function(D, p)
    D.rotate(-p.lean * 0.8); D.scale(0.9)   -- hangs from the paw
    D.curve(-18, 22, 0, -24, 18, 22, 0x75481AFF, 6)
    D.curve(-18, 22, 0, -24, 18, 22, 0xD9A564FF, 3.4)
    for _, e in ipairs({{-11, 17, -0.25, 0xF59AB8FF, 0xFFFFFFFF}, {11, 17, 0.25, 0x86C8F0FF, 0xFFE28AFF}, {0, 14, 0, 0xFFE07AFF, 0x9A74DCFF}}) do
      D.push(); D.translate(e[1], e[2]); D.rotate(e[3])
      D.blob({0, -13, 7, -5, 8.5, 4, 0, 11, -8.5, 4, -7, -5}, e[4], 0x6E5A6AFF, 1.4)
      D.line({-7, -3.5, -3.5, -0.5, 0, -3.5, 3.5, -0.5, 7, -3.5}, e[5], 2)
      D.pop()
    end
    D.shape({-21, 20, 21, 20, 16, 43, -16, 43}, 0xD9A564FF, 0x75481AFF, 1.8)
    for i = 0, 1 do D.line({-18.6 + i * 1.6, 28 + i * 7, 18.6 - i * 1.6, 28 + i * 7}, 0xA87238FF, 1.8) end
    for i = -2, 2 do D.line({i * 7.4, 21, i * 6, 42}, 0xA87238FF, 1.6) end
    D.line({-22.5, 20, 22.5, 20}, 0x75481AFF, 7)
    D.line({-21.5, 20, 21.5, 20}, 0xECC389FF, 4)
  end},
  {id = "sparkler", name = "Sparkler", slot = "hand", price = 70, holiday = true, turns = true, icon = {-7, 8, 0.95}, draw = function(D, p)
    D.rotate(0.28 - p.lean * 0.5)
    D.line({0, 18, 0, -44}, 0x59626BFF, 3.6)
    D.line({0, 18, 0, -20}, 0xB4BCC4FF, 1.8)
    D.translate(0, -44)
    D.ellipse(0, 0, 18, 18, 0xFFD27A30)
    for i = 0, 13 do   -- sparks that jump around
      local a = i * pi / 7 + sin(p.turn * 5 + i * 2.4) * 0.2
      local l = 12 + 7 * sin(p.turn * 9 + i * 4.1) + (i % 2) * 4
      D.line({cos(a) * 4, sin(a) * 4, cos(a) * l, sin(a) * l}, i % 2 == 0 and 0xFFD95EFF or 0xFFF3C0FF, 2)
      if i % 3 == 0 then D.shape(star(cos(a) * (l + 5), sin(a) * (l + 5), 4, 0.35), i % 2 == 0 and 0xFFB347FF or 0xFFF3C0FF, nil, nil, true) end
    end
    D.ellipse(0, 0, 5, 5, 0xFFFFFFFF)
  end},
  {id = "candy_pail", name = "Candy pail", slot = "hand", price = 60, holiday = true, icon = {0, -21, 0.95}, draw = function(D, p)
    D.rotate(-p.lean * 0.8); D.scale(0.9)   -- hangs from the paw
    D.curve(-17, 20, 0, -22, 17, 20, 0x2B2733FF, 4)
    D.push(); D.translate(-9, 13); D.rotate(-0.35)   -- lollipop
    D.line({0, 10, 0, -2}, 0xF8F5ECFF, 2.6); D.ellipse(0, -5, 7, 7, 0xE85D8CFF, 0x8F2A52FF, 1.4); D.ellipse(0, -5, 3.4, 3.4, nil, 0xFFD0E0FF, 1.6)
    D.pop()
    D.push(); D.translate(8, 14); D.rotate(0.4)   -- a wrapped one
    for q = -1, 1, 2 do D.shape({q * 5, 0, q * 12, -5, q * 12, 5}, 0x8E68C8FF, 0x4A3080FF, 1.2) end
    D.ellipse(0, 0, 6.4, 5.4, 0xA98AE0FF, 0x4A3080FF, 1.4)
    D.pop()
    D.blob({-19, 18, 0, 20, 19, 18, 22, 31, 15, 43, 0, 45, -15, 43, -22, 31}, 0xEE8630FF, 0xA04E12FF, 1.8)
    for q = -1, 1, 2 do
      D.curve(q * 10, 21, q * 15, 31, q * 9, 42, 0xC8661CFF, 1.6)
      D.shape({q * 7 - 4, 29, q * 7, 22.5, q * 7 + 4, 29}, 0x2B2733FF)
    end
    D.shape({-12, 32, -5, 34, -2, 32, 2, 32, 5, 34, 12, 32, 7, 39, 0, 41, -7, 39}, 0x2B2733FF, nil, nil, true)
  end},
  {id = "pie", name = "Pumpkin pie", slot = "hand", price = 50, holiday = true, icon = {0, -8}, draw = function(D, p)
    D.translate(0, -9)
    D.ellipse(0, 1, 25, 5.5, 0xF6F3EAFF, 0xA9B0B8FF, 1.6)
    D.shape({-20, -12, 15, -15, 15, 0, -18, -1}, 0xD9772CFF, 0x8E4A1AFF, 1.6)   -- the cut side
    D.shape({-20, -12, 4, -22, 18, -20, 15, -15}, 0xEE9040FF, 0x8E4A1AFF, 1.6)
    D.line({-18, -2, 15, -1}, 0xE8BC78FF, 3.6)
    D.blob({13, -19, 18, -24, 24, -19, 22, -8, 20, 1, 14, 1, 14, -9}, 0xE8BC78FF, 0x93602AFF, 1.7)   -- crust
    D.blob({-11, -15, -10, -22, -3, -25, 0, -32, 4, -25, 9, -21, 8, -15, -2, -13}, 0xFFFDF6FF, 0xC9BFA8FF, 1.5)
    D.curve(-6, -18, 0, -17, 5, -20, 0xC9BFA8FF, 1.4)
  end},
  {id = "dreidel", name = "Dreidel", slot = "hand", price = 50, holiday = true, turns = true, icon = {0, 10}, draw = function(D, p)
    D.translate(0, -12)
    D.rotate(0.06 * sin(p.turn * 2) - p.lean * 0.3)
    D.line({0, -32, 0, -46}, 0x284A85FF, 6.5)
    D.line({0, -33, 0, -45}, 0xF3D37AFF, 3.4)
    -- A square block turning: one whole side in front, and some of the next one
    local at = p.turn * 3 / (pi / 2)
    local n = at // 1
    local a = (at - n) * pi / 2
    local r, left, right = 17, -sin(a), cos(a)
    local function side(x0, x1, k, shade)
      x0, x1 = x0 * r, x1 * r
      if x1 - x0 < 0.6 then return end
      D.shape({x0, -33, x1, -33, x1, -10, 0, 8, x0, -10}, shade, nil, nil, true)
      D.push(); D.translate((x0 + x1) / 2, -21); D.scale((x1 - x0) / 22, 1)
      for _, l in ipairs(DREIDEL[(k % 4 + 1) // 1]) do D.line(l, 0xFFE9A0FF, 2.8) end
      D.pop()
    end
    if right > -left then side(-right, left, n - 1, 0x3767AEFF) else side(right, -left, n + 1, 0x3767AEFF) end
    side(left, right, n, 0x4A7FD0FF)
    local w = max(right, -left) * r
    D.shape({-w, -33, w, -33, w, -10, 0, 8, -w, -10}, nil, 0x284A85FF, 2)
  end},
  {id = "candy_cane", name = "Candy cane", slot = "hand", price = 40, holiday = true, icon = {-9, 5, 0.9},
    colors = shades("red", "green", "blue", "pink", "purple", "orange"), draw = function(D, p, fit, c)
    D.rotate(0.12 - p.lean * 0.4)
    local pts = {0, 18, 0, 6, 0, -6, 0, -18, 0, -30, 0, -42}
    for i = 1, 8 do local a = pi + i / 8 * pi * 1.08; pts[#pts + 1], pts[#pts + 2] = 11 + cos(a) * 11, -42 + sin(a) * 11 end
    local n = #pts
    for pass = 1, 2 do
      local col, w = pass == 1 and c.edge or 0xFFFBF4FF, pass == 1 and 11.5 or 8.4
      D.ellipse(pts[1], pts[2], w / 2, w / 2, col); D.ellipse(pts[n - 1], pts[n], w / 2, w / 2, col)
      D.line(pts, col, w)
    end
    for i = 0, 4 do D.shape({-4.2, 13 - i * 12, 4.2, 8 - i * 12, 4.2, 13 - i * 12, -4.2, 18 - i * 12}, c.fill) end
    for i = 0, 2 do   -- stripes around the bend
      local a = pi * (1.14 + i * 0.36)
      D.shape({11 + cos(a) * 15.2, -42 + sin(a) * 15.2, 11 + cos(a + 0.34) * 15.2, -42 + sin(a + 0.34) * 15.2, 11 + cos(a + 0.62) * 6.8, -42 + sin(a + 0.62) * 6.8, 11 + cos(a + 0.2) * 6.8, -42 + sin(a + 0.2) * 6.8}, c.fill)
    end
    D.line({-2, 14, -2, -38}, 0xFFFFFF80, 1.6)
  end},
  {id = "gingerbread", name = "Gingerbread cookie", slot = "hand", price = 40, holiday = true, icon = {0, 8}, draw = function(D, p)
    D.rotate(0.1 - p.lean * 0.4)
    D.translate(0, -6)
    local B, E = 0xC07C40FF, 0x6E4220FF
    D.blob({-6, -30, 6, -30, 21, -30, 23, -21, 9, -18, 10, -8, 16, 8, 8, 13, 0, 0, -8, 13, -16, 8, -10, -8, -9, -18, -23, -21, -21, -30}, B, E, 1.8)
    D.ellipse(0, -40, 13, 12.5, B, E, 1.8)
    D.ellipse(0, -31, 6, 4, B)
    for q = -1, 1, 2 do
      D.ellipse(q * 4.6, -42, 1.8, 2.1, 0x3A2418FF)
      D.line({q * 17.5, -29, q * 16, -25.5, q * 18.5, -22}, 0xFFF8ECFF, 2)
      D.line({q * 7, 7, q * 10, 4, q * 13.5, 4.5}, 0xFFF8ECFF, 2)
    end
    D.curve(-5, -37, 0, -32.5, 5, -37, 0xFFF8ECFF, 2)
    for i, col in ipairs({0xE0584FFF, 0x5FA65AFF}) do D.ellipse(0, -28 + i * 8, 2.5, 2.5, col, 0xFFF8ECFF, 1) end
  end},

  -- Game night: nods to favorite games, by shape and color only. No names, logos or exact designs.
  {id = "sneak_band", name = "Sneaky bandana", slot = "head", price = 60, group = "Game night", small = true, icon = {-16, 6, 0.62}, draw = function(D, p)
    local NAVY, EDGE = 0x2C3346FF, 0x161A26FF
    local f = -p.lean * 70 - p.head_tilt * 20 - p.y * 0.25   -- the tails stream out behind
    for k = 0, 1 do   -- two tails from the knot, the lower one shorter
      local len, drop = 46 - k * 10, 10 + k * 9
      local w = sin(p.breath * 2 + k * 1.7) * 3
      D.bezier(40, 13, 56 + f * 0.3, 10 + drop * 0.3 + w, 70 + f * 0.7, 16 + drop - w, 40 + len + f, 22 + drop + w, EDGE, 8.5 - k * 1.5)
      D.bezier(40, 13, 56 + f * 0.3, 10 + drop * 0.3 + w, 70 + f * 0.7, 16 + drop - w, 40 + len + f, 22 + drop + w, NAVY, 6 - k * 1.5)
    end
    D.blob({-47, 7, -24, 3, 0, 2, 24, 3, 47, 7, 47, 19, 24, 15, 0, 14, -24, 15, -47, 19}, NAVY, EDGE, 1.6)
    D.curve(-44, 10, 0, 5, 44, 10, 0x5A6580FF, 1.6)
    D.ellipse(42, 13, 6, 6.5, NAVY, EDGE, 1.6)   -- the knot
  end},
  {id = "ghost_band", name = "Ghost headband", slot = "head", price = 80, group = "Game night", small = true, icon = {24, -2, 0.48},
    colors = shades({id = "white", name = "White", fill = 0xF1EEE6FF, edge = 0x9C968AFF, trim = 0xB8323CFF}, "red", "black", "blue", "yellow"),
    draw = function(D, p, fit, c)
    local f = -p.lean * 70 - p.head_tilt * 20 - p.y * 0.25   -- long tails, out on the wind
    for k = 0, 1 do   -- tied behind the head, both tails trailing off one side
      local len, drop = 56 - k * 12, 26 + k * 14
      local w = sin(p.breath * 2 + k * 1.9) * 4
      drop = drop - min(20, math.abs(f) * 0.3)   -- lifts as it streams
      local ex, ey = -44 - len + f, 14 + drop + w
      D.bezier(-42, 10, -56 + f * 0.3, 4 - w, -66 + f * 0.6, 14 + drop * 0.7 + w, ex, ey, c.edge, 11 - k * 2)
      D.bezier(-42, 10, -56 + f * 0.3, 4 - w, -66 + f * 0.6, 14 + drop * 0.7 + w, ex, ey, c.fill, 8.4 - k * 2)
      D.shape({ex - 1, ey - 4.5 + k, ex + 2, ey + 4.5 - k, ex - 6, ey + 7 - k}, c.fill, c.edge, 1.2)   -- cut on a slant
    end
    D.blob({-48, 4, -24, -1, 0, -2, 24, -1, 48, 4, 48, 20, 24, 16, 0, 15, -24, 16, -48, 20}, c.fill, c.edge, 1.8)   -- a wide cloth band
    D.curve(-45, 8, 0, 2, 45, 8, D.alpha(c.trim or c.edge, 0.75), 1.4)
    D.curve(-45, 16, 0, 11, 45, 16, D.alpha(c.trim or c.edge, 0.75), 1.4)
  end},
  {id = "straw_hat", name = "Ronin straw hat", slot = "head", price = 90, group = "Game night", icon = {0, 0, 0.7}, draw = function(D, p)
    local STRAW, EDGE, DARK = 0xD8B46CFF, 0x8A6A32FF, 0xB8924EFF
    D.translate(0, 8)
    D.blob({-80, 8, -48, -8, -14, -32, 0, -36, 14, -32, 48, -8, 80, 8, 36, 12, 0, 13, -36, 12}, STRAW, EDGE, 2)
    for i = -5, 5 do   -- woven ribs from the top
      D.line({i * 3, -33, i * 15.5, 9 - math.abs(i) * 0.5}, DARK, 1.4)
    end
    for i = 1, 2 do D.curve(-80 + i * 22, 5 - i * 7, 0, -8 - i * 11, 80 - i * 22, 5 - i * 7, DARK, 1.2) end
    D.ellipse(0, -35, 4.5, 3, EDGE)
  end},
  {id = "siren_helmet", name = "Siren helmet", slot = "head", price = 80, group = "Game night", turns = true, icon = {0, 4}, draw = function(D, p)
    local on = sin(p.turn * 4) > 0   -- the light flashes
    D.blob({-44, 8, -40, -16, -22, -32, 0, -36, 22, -32, 40, -16, 44, 8, 0, 10}, 0xF6F3ECFF, 0xA9A39AFF, 2)
    D.blob({-44, 8, 0, 4, 44, 8, 44, 16, 0, 13, -44, 16}, 0x5D88C8FF, 0x355585FF, 1.6)
    D.curve(-30, -18, -18, -30, 0, -32, 0xFFFFFFB0, 3)
    D.shape({-7, -34, 7, -34, 8, -40, -8, -40}, 0x8C959EFF, 0x4A525AFF, 1.4)
    if on then D.ellipse(0, -47, 15, 12, 0xFF4A4A40) end
    D.blob({-8, -40, -7, -49, 0, -53, 7, -49, 8, -40}, on and 0xFF4A4AFF or 0xA33A3AFF, 0x6B1E1EFF, 1.6)
    D.ellipse(-2.5, -49, 2, 3, on and 0xFFE0E0FF or 0xE08A8AFF)
  end},
  {id = "tricorne", name = "Hunter's tricorne", slot = "head", price = 110, group = "Game night",
    nudge = {Classic = {0, 8}, Softies = {0, 8}, Polygons = {0, 8}}, draw = function(D, p)
    local HAT, EDGE = 0x2E2A2CFF, 0x141213FF
    D.translate(0, 8)   -- down onto the head
    D.scale(1.15)
    D.blob({-50, 2, -46, -16, -30, -16, -18, -34, 0, -38, 18, -34, 30, -16, 46, -16, 50, 2, 26, -2, 0, 8, -26, -2}, HAT, EDGE, 2.4)
    D.curve(-44, -6, -22, -14, 0, 0, 0x4A4446FF, 2.4)   -- the brim, turned up
    D.curve(44, -6, 22, -14, 0, 0, 0x4A4446FF, 2.4)
    D.curve(-24, -22, 0, -18, 24, -22, 0x5B2B2EFF, 4)   -- band
    for _, t in ipairs({{-40, 0}, {-13, 4}, {33, -1}}) do   -- worn out edges
      D.shape({t[1], t[2], t[1] + 5, t[2] + 1, t[1] + 2, t[2] + 5}, EDGE)
    end
    D.ellipse(20, -21, 3, 3, 0xB9BEC6FF, 0x6B717BFF, 1)
  end},
  {id = "race_helmet", name = "Racing helmet", slot = "head", price = 130, group = "Game night", icon = {0, 2, 0.8},
    colors = shades({id = "white", name = "White", fill = 0xF6F3ECFF, edge = 0x8F8A80FF, light = 0xFFFFFFFF, trim = 0xE0584FFF}, "red", "yellow", "blue", "purple", "black"), draw = function(D, p, fit, c)
    D.blob({-50, 32, -52, 0, -40, -26, 0, -38, 40, -26, 52, 0, 50, 32, 40, 34, 38, 10, 0, 4, -38, 10, -40, 34}, c.fill, c.edge, 2.2)
    D.blob({-6, -37, 6, -37, 10, 6, 0, 5, -10, 6}, c.trim)   -- stripe
    for q = -1, 1, 2 do D.line({q * 16, -32, q * 20, 4}, c.trim, 3) end
    D.blob({-40, 2, -36, -12, 0, -18, 36, -12, 40, 2, 0, -4}, 0x2A3E5AFF, 0x1A2436FF, 1.8)   -- visor, flipped up
    D.curve(-30, -9, -10, -15, 8, -14, 0xFFFFFF70, 3)
    D.curve(-34, -24, -20, -32, 0, -34, c.light, 3)
  end},

  -- A wig: a big wavy mane, with two braids over the top that hang down one side. draw_back is the
  -- hair that hangs behind the head; the rest goes over it, like a hat.
  {id = "red_braids", name = "Huntress braids", slot = "head", price = 120, group = "Game night", icon = {0, -66, 0.5},
    colors = shades({id = "copper", name = "Copper", fill = 0xC8572CFF, edge = 0x7E2E16FF, light = 0xEC8C55FF},
      {id = "blonde", name = "Blonde", fill = 0xE5BE5AFF, edge = 0x9E7A28FF, light = 0xFFE69CFF},
      {id = "brown", name = "Brown", fill = 0x7A4A2AFF, edge = 0x45260FFF, light = 0xA8703FFF},
      {id = "black", name = "Black", fill = 0x34303AFF, edge = 0x141218FF, light = 0x605A6AFF},
      {id = "pink", name = "Pink", fill = 0xEE88B6FF, edge = 0xAE4C7EFF, light = 0xFFBCD9FF},
      {id = "blue", name = "Blue", fill = 0x5A8CDCFF, edge = 0x2C58A4FF, light = 0x9CBEF5FF}),
    draw_back = function(D, p, fit, c)
      local sw = -p.lean * 12   -- the ends swing a little
      -- The right half, top to tips and back in; the left is its mirror
      local half = {0, -48, 34, -44, 58, -26, 72, 6, 76, 40, 80, 74, 78, 102, 72, 128, 64, 112, 58, 130, 50, 108, 44, 120, 40, 92, 36, 62, 24, 42, 0, 34}
      local pts, n = {}, #half // 2
      for i = 1, n do
        local x, y = half[i * 2 - 1], half[i * 2]
        pts[#pts + 1] = x + (y > 60 and sw * (y - 60) / 70 or 0); pts[#pts + 1] = y
      end
      for i = n - 1, 2, -1 do
        local x, y = -half[i * 2 - 1], half[i * 2]
        pts[#pts + 1] = x + (y > 60 and sw * (y - 60) / 70 or 0); pts[#pts + 1] = y
      end
      D.blob(pts, c.fill, c.edge, 2)
      for q = -1, 1, 2 do   -- waves
        D.bezier(q * 64, 0, q * 72, 40, q * 62, 70, q * 66 + sw, 116, c.shade, 2)
        D.bezier(q * 50, 40, q * 56, 70, q * 46, 90, q * 50 + sw * 0.8, 110, c.shade, 1.8)
      end
    end,
    draw = function(D, p, fit, c)
      D.blob({-58, -6, -54, -28, -36, -42, -12, -48, 12, -48, 36, -42, 54, -28, 60, -4, 62, 24, 60, 52, 54, 76, 48, 62, 44, 74, 42, 46, 38, 22,
              26, 4, 8, -2, -6, 0, -16, -10, -28, 0, -38, 18, -44, 44, -48, 72, -54, 58, -60, 30}, c.fill, c.edge, 2)
      D.bezier(-16, -44, -40, -36, -52, -6, -54, 34, c.shade, 1.8)   -- waves from the part
      D.bezier(-14, -44, -26, -30, -36, -6, -42, 30, c.shade, 1.6)
      D.bezier(-12, -42, 10, -24, 30, -6, 44, 30, c.shade, 1.6)
      D.curve(-46, -22, -34, -38, -18, -42, c.light, 3)
      -- Two braids from the part, over the top and down the side, with beads at the ends
      for k = 0, 1 do
        local x0, y0, cx1, cy1, cx2, cy2, x1, y1 = -8 + k * 7, -46 + k * 9, 26, -48 + k * 11, 52 - k * 9, -24 + k * 6, 54 - k * 9, 18
        local pts = {}
        for i = 0, 10 do
          local t = i / 10
          local u = 1 - t
          pts[#pts + 1] = u * u * u * x0 + 3 * u * u * t * cx1 + 3 * u * t * t * cx2 + t * t * t * x1
          pts[#pts + 1] = u * u * u * y0 + 3 * u * u * t * cy1 + 3 * u * t * t * cy2 + t * t * t * y1
        end
        for i = 1, 6 do pts[#pts + 1] = x1 - p.lean * i * 1.6; pts[#pts + 1] = y1 + i * 9 end   -- then down, swinging a little
        D.line(pts, c.edge, 9)
        D.line(pts, mix(c.fill, c.light, 0.45), 6.4)
        for i = 2, #pts // 2 - 1 do   -- the weave
          local x, y = pts[i * 2 - 1], pts[i * 2]
          local dx, dy = x - pts[i * 2 - 3], y - pts[i * 2 - 2]
          local l = math.sqrt(dx * dx + dy * dy)
          dx, dy = dx / l, dy / l
          D.line({x - dy * 3 - dx * 2.2, y + dx * 3 - dy * 2.2, x, y, x + dy * 3 - dx * 2.2, y - dx * 3 - dy * 2.2}, c.edge, 1.5)
        end
        local bx, by = pts[#pts - 1], pts[#pts]
        D.ellipse(bx, by + 3, 4.2, 3.6, k == 0 and 0x3FA7A0FF or 0xC8433AFF, k == 0 and 0x1F6862FF or 0x7A2420FF, 1.2)
        D.ellipse(bx, by + 10, 3.2, 3.6, 0xEDE2C6FF, 0xA89C80FF, 1.2)
        D.shape({bx - 2.5, by + 13, bx + 2.5, by + 13, bx + 4, by + 22, bx, by + 19, bx - 4, by + 22}, c.fill, c.edge, 1.2)
      end
    end},

  -- A wig: big spikes swept up and back, with spiky bangs in front
  {id = "spiky_hair", name = "Soldier spikes", slot = "head", price = 120, group = "Game night", ears = true, nudge = {Classic = {0, 16}, Softies = {0, 14}, Gearheads = {0, 10}, Punks = {0, 10}, Polygons = {0, 4}}, icon = {0, -50, 0.5},
    colors = shades({id = "blonde", name = "Blonde", fill = 0xF2CF55FF, edge = 0xA9842AFF, light = 0xFFF0A8FF},
      {id = "silver", name = "Silver", fill = 0xD9DCE3FF, edge = 0x8A8F9CFF, light = 0xFFFFFFFF},
      {id = "black", name = "Black", fill = 0x34303AFF, edge = 0x141218FF, light = 0x605A6AFF},
      {id = "brown", name = "Brown", fill = 0x7A4A2AFF, edge = 0x45260FFF, light = 0xA8703FFF},
      {id = "red", name = "Red", fill = 0xD8483AFF, edge = 0x8A2218FF, light = 0xF58A78FF},
      {id = "blue", name = "Blue", fill = 0x5A8CDCFF, edge = 0x2C58A4FF, light = 0x9CBEF5FF}),
    draw_back = function(D, p, fit, c)
      local sw = -p.lean * 10   -- the tips sway a little
      D.translate(0, 10)   -- down onto the head
      spike(D, c, sw, 10, -30, 72, -70, 86, 40, 50, -6, 30, 10)        -- arcs over the right and hangs down beside the face
      spike(D, c, sw, -20, -20, -70, -42, -82, 8, -50, 0, -30, 10)     -- under the big one, on the left
    end,
    draw = function(D, p, fit, c)
      -- Only spikes, all growing from the crown: two lying over the top, the big one up to the
      -- left, a narrow one standing up, and separate ones hanging over the forehead and face.
      local sw = -p.lean * 8
      D.translate(0, 10)   -- down onto the head
      spike(D, c, sw * 0.4, 2, -46, 34, -60, 64, -26, 38, -30, 8, -30)          -- over the top, to the right
      spike(D, c, sw * 0.4, 4, -44, -30, -58, -60, -12, -30, -26, -6, -28)      -- over the top, to the left
      spike(D, c, sw, -6, -40, -4, -58, 6, -76, 12, -54, 16, -38)               -- standing up in the middle
      spike(D, c, sw, -46, -16, -70, -44, -74, -74, -30, -52, -4, -42)          -- the big one, up to the left
    end,
    draw_over = function(D, p, fit, c)   -- the hanging ones go over the ears
      local sw = -p.lean * 8
      D.translate(0, 10)
      spike(D, c, sw * 0.5, 40, -36, 62, -14, 48, 26, 36, -8, 14, -42)            -- down the right side of the face
      spike(D, c, sw * 0.5, 0, -44, 0, -16, 4, 4, 14, -14, 18, -42)              -- short, over the forehead
      spike(D, c, sw * 0.5, -20, -42, -32, -14, -28, 16, -12, -10, 2, -44)         -- long, over the forehead
      spike(D, c, sw * 0.5, -16, -44, -30, -4, -50, 36, -60, -20, -40, -36)     -- down the left side of the face
    end},

  {id = "thief_mask", name = "Master thief mask", slot = "eyes", price = 60, group = "Game night", draw = function(D, p, fit)
    local gap, r = fit.eyes[1], fit.eyes[2]
    local MASK = 0x262A3AFF
    D.shape({-gap * 0.4, -r * 0.7, gap * 0.4, -r * 0.7, gap * 0.3, r * 0.2, -gap * 0.3, r * 0.2}, MASK)   -- over the nose
    for q = -1, 1, 2 do
      D.push()
      D.translate(q * gap, 0)
      D.ellipse(0, 0, r * 1.5, r * 1.25, nil, MASK, r * 0.75)   -- a ring, so the eye shows
      D.shape({q * r * 1.5, -r * 0.9, q * (r * 1.5 + 13), -r * 1.6, q * r * 1.7, r * 0.2}, MASK)   -- the pointed ends
      D.pop()
    end
  end},
  {id = "tech_focus", name = "Tech focus", slot = "eyes", price = 70, group = "Game night", icon = {-26, 0, 1.4}, draw = function(D, p, fit)
    local gap, r = fit.eyes[1], fit.eyes[2]
    local glow = 0.55 + 0.25 * p.breath + 0.4 * p.level
    D.translate(gap + r + 9, -r * 0.6)
    D.curve(-6, 8, 2, 14, 6, 22, 0x59626BFF, 3)   -- the clip, behind the ear
    D.ellipse(0, 0, 13, 13, D.alpha(0x6FE0FFFF, 0.3 * glow))
    D.shape({0, -9, 8.5, 6, -8.5, 6}, 0x2E3A44FF, 0x8C959EFF, 1.6)
    D.shape({0, -4.5, 4.4, 3.2, -4.4, 3.2}, D.alpha(0x8FF0FFFF, 0.6 + 0.4 * glow))
  end},

  {id = "memory_card", name = "Memory card pendant", slot = "neck", price = 50, group = "Game night", draw = function(D, p)
    D.line({-19, 0, -3, 18}, 0x3A3F47FF, 3)
    D.line({19, 0, 3, 18}, 0x3A3F47FF, 3)
    D.translate(0, 20)
    D.rotate(-p.lean - p.head_tilt * 0.5)
    D.scale(1.3)
    D.shape({-8, 0, 4, 0, 8, 4, 8, 20, -8, 20}, 0x5E636CFF, 0x2A2E35FF, 1.4)
    box(D, -5.5, 9, 11, 8, 0xE8E4DAFF)
    for i = 0, 3 do D.line({-6 + i * 3.4, 17.5, -6 + i * 3.4, 19.5}, 0xE2B24AFF, 1.4) end   -- contacts
    D.line({-3, 12, 3, 12}, 0x5E636CFF, 1.2); D.line({-3, 14.5, 1, 14.5}, 0x5E636CFF, 1.2)
    D.ellipse(0, -1, 3, 3, nil, 0x3A3F47FF, 1.6)
  end},
  {id = "memory_card_green", name = "Clear green memory card", slot = "neck", price = 60, group = "Game night", draw = function(D, p)
    local CASE, EDGE = 0x3BC46CA6, 0x1E7A40FF
    D.line({-19, 0, -3, 18}, 0x3A3F47FF, 3)
    D.line({19, 0, 3, 18}, 0x3A3F47FF, 3)
    D.translate(0, 20)
    D.rotate(-p.lean - p.head_tilt * 0.5)
    D.scale(1.3)
    D.shape({-8, 0, 4, 0, 8, 4, 8, 20, -8, 20}, CASE, EDGE, 1.4)   -- see-through
    box(D, -6.5, 10.5, 13, 8, 0x1B5E3480)   -- the board inside, and its chip
    box(D, -3.5, 12, 6, 4, 0x1F2A24C0)
    D.line({3.5, 12.5, 5.5, 12.5, 5.5, 16}, 0x9FE8B8A0, 0.8)
    for i = 0, 3 do D.line({-6 + i * 3.4, 17.5, -6 + i * 3.4, 19.5}, 0xE2B24AFF, 1.4) end   -- contacts
    box(D, -6, 2.5, 11.5, 5.5, 0xEFFFF470)   -- a frosted label, blank
    D.line({-6.8, 1.5, -6.8, 18.5}, 0xFFFFFF70, 1)   -- light along the edge
    D.ellipse(0, -1, 3, 3, nil, 0x3A3F47FF, 1.6)
  end},
  {id = "desert_scarf", name = "Desert scarf", slot = "neck", price = 90, group = "Game night", icon = {-14, -14, 0.7}, draw = function(D, p)
    local RED, EDGE, GLYPH = 0xC23A3AFF, 0x7E1F25FF, 0xF2C94CFF
    local f = -p.lean * 80 - p.head_tilt * 20 - p.y * 0.3
    local w = sin(p.breath * 2.2) * 4
    local out = min(1, abs(f) / 40)   -- hangs down at rest, streams out as it moves
    local x1, y1 = 34 + f * 0.5 + 8 * (1 - out), 40 - 20 * out + w * 0.5
    local x2, y2 = 44 + f + 14 * (1 - out) + w, 72 - 52 * out - w   -- the far end
    D.blob({14, 4, 36, 4 + w * 0.3, x1, y1 - 6, x2, y2 - 6, x2 + 4, y2 + 2, x1 + 2, y1 + 7, 36, 17, 14, 18}, RED, EDGE, 1.6)
    for k = 1, 3 do   -- glyphs along it
      local t = k / 4
      local gx, gy = 30 + (x2 - 30) * t, 11 + (y2 - 11) * t + (k == 2 and w * 0.4 or 0)
      D.line({gx - 3, gy - 2, gx, gy + 2, gx + 3, gy - 2}, GLYPH, 1.6)
      D.line({gx, gy - 3, gx, gy - 1}, GLYPH, 1.6)
    end
    D.blob({-33, -1, -18, 5, 0, 7, 18, 5, 33, -1, 33, 12, 18, 19, 0, 21, -18, 19, -33, 12}, RED, EDGE, 1.6)
    D.curve(-30, 6, 0, 15, 30, 6, GLYPH, 2)
  end},

  {id = "big_sword", name = "Way too big sword", slot = "back", price = 150, group = "Game night", icon = {-8, 26, 0.41}, draw = function(D, p)
    D.translate(-8, -84)   -- left of middle, so the hilt stays inside the canvas
    D.rotate(1.0 - p.lean * 0.4)   -- low enough to show the blade past the body
    D.translate(0, -22)   -- the guard and holes peek over the shoulder
    D.shape({-19, -46, 19, -46, 19, 128, -19, 94}, 0xB7C0CAFF, 0x4F5862FF, 2.2)   -- broad and straight, the tip cut on a slant
    D.shape({-19, -46, -8, -46, -8, 104, -19, 94}, 0x98A2AEFF)   -- the flat, in shade
    D.shape({12, -40, 19, -40, 19, 128, 12, 122}, 0xD6DCE3FF)   -- the edge
    D.line({-19, 94, 19, 128}, 0x4F5862FF, 2.2)
    D.line({4, -36, 4, 108}, 0xE4E9EFFF, 1.6)
    for _, y in ipairs({-30, -12}) do D.ellipse(0, y, 5, 5, 0x3A4048FF, 0x4F5862FF, 1.6) end   -- two round holes by the hilt
    box(D, -21, -60, 42, 15, 0x5A6068FF, 0x2C3036FF, 1.8)   -- a chunky block of a guard
    D.ellipse(0, -52.5, 2.6, 2.6, 0x8A929CFF)
    box(D, -5, -104, 10, 44, 0x4A3A2CFF, 0x261C14FF, 1.6)   -- the long wrapped grip
    for i = 0, 5 do D.line({-5, -100 + i * 7, 5, -96 + i * 7}, 0x7A6248FF, 2) end
    D.ellipse(0, -108, 6.5, 5.5, 0x5A6068FF, 0x2C3036FF, 1.6)
  end},
  {id = "glow_bow", name = "Glowing bow", slot = "back", price = 120, group = "Game night", icon = {6, 20, 0.6}, draw = function(D, p)
    local glow = 0.6 + 0.2 * p.breath + 0.4 * p.level
    D.translate(-4, -84)
    D.rotate(-1.05 - p.lean * 0.4)
    D.line({-16, -98, -16, 98}, 0xE9E4D6C0, 1.4)   -- the string
    D.bezier(-16, -98, 22, -70, 18, -20, 6, 0, 0x5A3A26FF, 7)
    D.bezier(-16, 98, 22, 70, 18, 20, 6, 0, 0x5A3A26FF, 7)
    D.bezier(-16, -98, 22, -70, 18, -20, 6, 0, 0x8A5E3CFF, 3.5)
    D.bezier(-16, 98, 22, 70, 18, 20, 6, 0, 0x8A5E3CFF, 3.5)
    box(D, 2, -12, 9, 24, 0x7A4A2EFF, 0x3E2414FF, 1.4)   -- grip
    for q = -1, 1, 2 do   -- glowing tips
      D.ellipse(-14, q * 94, 9, 9, D.alpha(0x6FE0FFFF, 0.3 * glow))
      D.shape({-18, q * 90, -10, q * 92, -14, q * 101}, D.alpha(0x8FF0FFFF, 0.7 + 0.3 * glow))
      D.line({4, q * 30, 14, q * 50}, D.alpha(0x8FF0FFFF, 0.5 + 0.4 * glow), 2)
    end
  end},
  {id = "save_crystal", name = "Save crystal", slot = "back", price = 120, group = "Game night", turns = true, icon = {64, 104}, draw = function(D, p)
    local bob = sin(p.turn * 1.5) * 5
    local c = cos(p.turn)   -- spinning, seen from the side
    D.translate(-76 - p.lean * 40, -128 + bob)
    D.ellipse(0, 0, 30, 34, 0x7FD6FF22)
    D.ellipse(0, 0, 21, 25, 0x7FD6FF30)
    D.ellipse(0, 54 - bob, 14, 3, 0x7FD6FF40)   -- its light on the ground
    local w = 14 * max(0.25, abs(c))
    D.shape({0, -28, w, -6, 0, 26, -w, -6}, 0x6CC6F2FF, 0x2C6E9EFF, 1.6)
    D.shape({0, -28, w * c, -6, 0, 26}, 0x9FE2FFFF)   -- the facet catching the light
    D.line({-w, -6, w, -6}, 0x2C6E9E90, 1.2)
    D.shape(star(-6 * c, -14, 3.5, 0.35), 0xFFFFFFE0, nil, nil, true)
  end},
  {id = "cargo_pack", name = "Porter pack", slot = "back", price = 110, group = "Game night", icon = {0, 150, 0.42}, draw = function(D, p)
    local sway = -p.lean * 30
    local function crate(x, y, w, h, fill, edge)
      box(D, x, y, w, h, fill, edge, 1.8)
      D.line({x + w * 0.5, y + 2, x + w * 0.5, y + h - 2}, 0xF39A2EFF, 3.5)   -- strap
      box(D, x + 4, y + 4, w * 0.3, 6, 0x5C636CFF)   -- label
    end
    for q = -1, 1, 2 do D.line({q * 40, -96, q * 40, -20}, 0x3A3F47FF, 5) end   -- the frame
    crate(-44, -100, 88, 50, 0xD9DCD6FF, 0x6B7068FF)
    local tower = {{68, 42, 0xC7CABFFF, 0x5F6359FF, 4}, {62, 40, 0xE6E7E1FF, 0x6B7068FF, -3},
                   {66, 38, 0xD9DCD6FF, 0x6B7068FF, 3}}
    local y = -100
    for k, t in ipairs(tower) do   -- stacked straight up past the head, swaying more toward the top
      y = y - t[2]
      crate(-t[1] / 2 + t[5] + sway * k * 0.25, y, t[1], t[2], t[3], t[4])
    end
    for q = -1, 1, 2 do D.blob({q * 46, -60, q * 62, -56, q * 64, -30, q * 46, -24}, 0x5C636CFF, 0x2C3036FF, 1.6) end
  end},
  {id = "singing_blob", name = "Singing blob", slot = "back", price = 90, group = "Game night", icon = {-78, 144}, draw = function(D, p)
    local beat = abs(sin(p.roll * 2)) * min(1, p.level * 2)   -- hops along with playback
    local hop, sing = beat * 14, min(1, p.level * 1.6)
    local s = 1 + beat * 0.12 - (1 - beat) * min(1, p.level * 2) * 0.08
    D.translate(80 - p.lean * 30, -140 - hop)   -- up where the little ghost floats, clear of held items
    D.scale(1 / s, s)
    D.ellipse(0, 22 + hop / s, 15 * (1 - beat * 0.4), 3, 0x00000030)
    D.blob({0, -21, 17, -15, 23, 2, 17, 18, 0, 22, -17, 18, -23, 2, -17, -15}, 0xFFD23EFF, 0xC9971EFF, 2)
    D.ellipse(-9, -10, 6, 4, 0xFFF3B8B0)
    for q = -1, 1, 2 do
      D.ellipse(q * 7, -4, 3, 4.4, 0x2A2420FF)
      D.ellipse(q * 7 - 1, -5.6, 1.1, 1.3, 0xFFFFFFFF)
    end
    if sing > 0.05 then
      D.ellipse(0, 8, 4 + sing * 2, 2 + sing * 5, 0x7A2E2EFF)
      for i = 0, 1 do   -- a note now and then
        local t = (p.roll * 0.5 + i * 0.5) % 1
        D.push(); D.translate(24 + t * 14, -14 - t * 26 + i * 6)
        D.ellipse(0, 0, 3.4, 2.6, D.alpha(0x3A3F47FF, (1 - t) * sing))
        D.line({3, 0, 3, -10}, D.alpha(0x3A3F47FF, (1 - t) * sing), 1.6)
        D.pop()
      end
    else D.curve(-5, 6, 0, 11, 5, 6, 0x2A2420FF, 2) end
  end},

  {id = "frost_axe", name = "Frost-forged axe", slot = "hand", price = 140, group = "Game night", icon = {-16, 14, 0.65}, draw = function(D, p)
    local glow = 0.6 + 0.2 * p.breath + 0.4 * p.level
    D.rotate(0.16 - p.lean * 0.5)
    D.line({0, 22, 0, -64}, 0x3E2A1CFF, 8)
    D.line({0, 22, 0, -64}, 0x7A5638FF, 5)
    for _, y in ipairs({-10, 4, -40}) do D.line({-4, y, 4, y - 3}, 0x2C2E36FF, 3) end   -- leather wraps
    D.ellipse(0, 24, 5, 4, 0x8C959EFF, 0x4A525AFF, 1.4)
    D.translate(0, -58); D.scale(0.76); D.translate(0, 58)   -- the head, a bit smaller than its handle wants
    D.ellipse(16, -56, 24, 26, D.alpha(0x8FE3FFFF, 0.18 * glow))   -- cold air
    D.blob({-4, -70, 10, -72, 22, -84, 32, -78, 36, -56, 32, -34, 22, -28, 10, -40, -4, -42}, 0xC9D8E6FF, 0x4F6276FF, 2)
    D.blob({-4, -68, -12, -64, -14, -54, -10, -45, -4, -44}, 0x9AAABBFF, 0x4F6276FF, 1.6)   -- back of the head
    D.curve(33, -76, 40, -56, 32, -36, 0xF4FBFFFF, 2.4)   -- the edge
    local RUNE = {{12, -64, 18, -56, 12, -48}, {20, -66, 20, -46}, {24, -60, 28, -55}}
    for _, l in ipairs(RUNE) do D.line(l, 0x1F4C78E0, 4.4) end   -- cut into the steel, dark, so the glow stands out
    local rune = D.alpha(0x3FD8FFFF, 0.75 + 0.25 * min(1, glow))
    for _, l in ipairs(RUNE) do D.line(l, rune, 2.4) end
  end},
  {id = "chain_blades", name = "Twin chain blades", slot = "hand", price = 150, group = "Game night", both = true, icon = {0, -6, 0.68}, draw = function(D, p)
    local lx, ly = p.hand_lx - p.hand_rx, p.hand_ly - p.hand_ry
    local glow = 0.6 + 0.2 * p.breath + 0.4 * p.level
    -- The chain, from one hilt to the other, sagging between them
    local sag = 34 * p.held
    for i = 0, 14 do
      local t = i / 14
      local u = 1 - t
      local x = u * u * 0 + 2 * u * t * (lx / 2) + t * t * lx
      local y = u * u * 14 + 2 * u * t * (ly / 2 + 14 + sag * 2) + t * t * (ly + 14)
      D.ellipse(x, y, 3, 2.2, nil, 0x6B717BFF, 1.6)
    end
    local function blade(q)
      D.push()
      D.scale(p.held)
      D.rotate(q * (0.35 + sin(p.roll * 2 + q) * 0.2 * p.level))
      D.line({0, 14, 0, -6}, 0x3A2A22FF, 6)
      D.shape({-8, -6, 8, -6, 6, -10, -6, -10}, 0x5A6068FF, 0x2C3036FF, 1.2)
      D.blob({-5, -10, 6, -10, 8, -30, 2, -50, -2, -54, -4, -36}, 0xBFC6CEFF, 0x4F5862FF, 1.6)
      D.curve(7, -12, 9, -32, 1, -51, D.alpha(0xFF8A2EFF, 0.6 + 0.4 * glow), 2.6)   -- hot edge
      D.pop()
    end
    D.push(); D.translate(lx, ly); blade(-1); D.pop()
    blade(1)
  end},
  {id = "katana", name = "Ronin katana", slot = "hand", price = 130, group = "Game night", icon = {-18, 20, 0.6}, draw = function(D, p)
    D.rotate(0.22 - p.lean * 0.5)
    D.bezier(-1, -12, -1, -48, 2, -74, 7, -96, 0x6B737EFF, 6)
    D.bezier(-1, -12, -1, -48, 2, -74, 7, -96, 0xE4E9EFFF, 4)
    D.bezier(1, -14, 1, -48, 4, -72, 7, -92, 0xFFFFFFFF, 1.2)   -- the temper line
    D.ellipse(0, -11, 9, 3, 0xC9A04AFF, 0x6B4A12FF, 1.4)   -- round guard
    D.line({0, 20, 0, -9}, 0x1E1C22FF, 7)
    for i = 0, 3 do D.line({-3, 16 - i * 7, 3, 12 - i * 7}, 0xC23A3AFF, 1.8) end   -- wrapped grip
    D.ellipse(0, 21, 3.6, 2.4, 0xC9A04AFF)
  end},
  {id = "key_sword", name = "Skeleton key sword", slot = "hand", price = 130, group = "Game night", icon = {-22, -12, 0.52}, draw = function(D, p)
    local BRASS, DARK, LIGHT = 0xD9A93EFF, 0x6B4A12FF, 0xF6DE8AFF
    local SILVER, SHADE, SHINE = 0xC9D2DBFF, 0x4F5862FF, 0xF4F7FAFF   -- the top half
    D.rotate(0.2 - p.lean * 0.5)
    local s = -p.lean * 40 + p.breath * 1.2   -- a tassel on the bow, swinging
    D.curve(0, 38, 2 + s * 0.2, 46, -1 + s * 0.4, 54, SHADE, 2.4)
    D.shape({-4 + s * 0.4, 53, 2 + s * 0.4, 53, 4 + s * 0.45, 64, -6 + s * 0.45, 64}, SILVER, SHADE, 1.2)
    D.line({0, -24, 0, -92}, SHADE, 10)   -- the shank, long enough to swing
    D.line({0, -24, 0, -92}, SILVER, 6.6)
    D.line({-1.4, -28, -1.4, -88}, SHINE, 1.4)
    D.line({0, 14, 0, -24}, DARK, 10)
    D.line({0, 14, 0, -24}, BRASS, 6.6)
    D.line({-1.4, 10, -1.4, -24}, LIGHT, 1.4)
    -- The bit: square teeth on one side, near the tip
    D.shape({3, -92, 25, -92, 25, -85, 13, -85, 13, -80, 25, -80, 25, -71, 18, -71, 18, -66, 25, -66, 25, -59, 3, -59}, SILVER, SHADE, 1.8, true)
    D.line({5, -88, 22, -88}, SHINE, 1.4)
    D.ellipse(0, -94, 5.5, 5.5, SILVER, SHADE, 1.6)
    box(D, -7, -20, 14, 6, BRASS, DARK, 1.6)   -- collars above the paw
    box(D, -6, -29, 12, 5, BRASS, DARK, 1.4)
    -- The bow, below the paw, with an eighth note cut through it
    D.ellipse(0, 27, 12, 12, BRASS, DARK, 1.8)
    D.ellipse(0, 27, 8.5, 8.5, nil, LIGHT, 1)
    D.ellipse(-2, 31, 3, 2.2, DARK)
    D.line({1, 31, 1, 21}, DARK, 1.6)
    D.curve(1, 21, 4, 23, 4.5, 26, DARK, 1.6)
  end},
  {id = "wrench", name = "Galactic wrench", slot = "hand", price = 110, group = "Game night", icon = {5, 12, 0.8}, draw = function(D, p)
    local STEEL, DARK, NAVY, EDGE = 0xA9B4BFFF, 0x4F5862FF, 0x3A5590FF, 0x16203AFF
    D.rotate(0.16 - p.lean * 0.5)
    D.line({0, 16, 0, -50}, DARK, 7.5)   -- the shaft
    D.line({0, 16, 0, -50}, STEEL, 4.5)
    D.line({-1, -16, -1, -48}, 0xE4E9EFFF, 1.2)
    box(D, -5.5, -13, 11, 26, 0x2A2E36FF, 0x15171CFF, 1.4)   -- rubber grip, in the paw
    for k = 0, 3 do D.line({-5, -8 + k * 6, 5, -8 + k * 6}, 0x15171CFF, 1.6) end
    D.bezier(0, -14, -18, -12, -18, 12, 0, 14, DARK, 6.5)   -- a loop around the paw
    D.bezier(0, -14, -18, -12, -18, 12, 0, 14, STEEL, 3.5)
    D.ellipse(0, 17, 4.5, 4.5, STEEL, DARK, 1.4)
    box(D, -6.5, -20, 13, 6, 0xC9D2DBFF, DARK, 1.2)   -- collar
    D.translate(0, -56); D.scale(0.8)   -- the head: two plain jaws on a crossbar, square to the shaft
    D.line({-22, 0, 22, 0}, DARK, 7)
    D.line({-22, 0, 22, 0}, STEEL, 4)
    for q = -1, 1, 2 do
      D.push(); D.scale(q, 1)
      box(D, 19, -24, 15, 44, NAVY, EDGE, 1.8)
      D.line({23.5, -19, 23.5, 15}, 0x6C86BAFF, 2.4)
      D.pop()
    end
    box(D, -8, -11, 16, 22, 0x3A4658FF, EDGE, 1.8)   -- the hub, with one screw
    D.ellipse(0, 0, 4.2, 4.2, STEEL, DARK, 1.2)
    D.line({-2.6, 1, 2.6, -1}, DARK, 1.3)
  end},
  {id = "monkey_net", name = "Monkey net", slot = "hand", price = 80, group = "Game night", icon = {-12, 12, 0.8}, draw = function(D, p)
    D.rotate(0.18 - p.lean * 0.5)
    D.line({0, 20, 0, -58}, 0x8A5E3CFF, 5)
    D.line({0, 20, 0, -58}, 0xC48A58FF, 2.4)
    local s = -p.lean * 30 + p.breath * 1.5   -- the net swings
    D.blob({-20, -78, -14, -50 + s * 0.1, 4 + s * 0.5, -38, 20, -50, 20, -78}, 0xFFFFFF30, 0xFFFFFFA0, 1.2)
    for i = 1, 3 do D.line({-20 + i * 10, -78, -10 + i * 6 + s * 0.3, -42}, 0xFFFFFF80, 1) end
    for i = 1, 2 do D.curve(-19, -78 + i * 11, 2 + s * 0.2, -70 + i * 13, 20, -78 + i * 9, 0xFFFFFF80, 1) end
    D.ellipse(0, -78, 21, 7, nil, 0xF2C94CFF, 3)
  end},
  {id = "gamepad", name = "Retro gamepad", slot = "hand", price = 100, group = "Game night", both = true, icon = {0, 0, 1.1}, draw = function(D, p)
    local lx, ly = p.hand_lx - p.hand_rx, p.hand_ly - p.hand_ry
    D.translate(lx / 2, ly / 2 - 4)   -- between the paws
    D.scale(p.held)
    local tilt = math.atan(ly, lx)   -- level between the paws, but never upside down: grips always point down
    if tilt > pi / 2 then tilt = tilt - pi elseif tilt < -pi / 2 then tilt = tilt + pi end
    D.rotate(tilt)
    local BODY, EDGE, DEEP, DARK = 0xC9CBCFFF, 0x6E737AFF, 0xADB1B7FF, 0x3E434BFF
    D.bezier(0, -11, 0, -26, 30, -30, 44, -12, 0x3A3F47FF, 2.4)   -- the cord, out of the top and off to the side
    for q = -1, 1, 2 do D.ellipse(q * 24, -12, 10, 3.6, DEEP, EDGE, 1.4) end   -- shoulder buttons
    D.blob({-30, -12, -14, -13, 0, -10, 14, -13, 30, -12, 39, -3, 41, 11, 37, 23, 28, 25, 22, 15,
            14, 6, 0, 5, -14, 6, -22, 15, -28, 25, -37, 23, -41, 11, -39, -3}, BODY, EDGE, 2)   -- body and long grips
    D.curve(-28, -9, 0, -6, 28, -9, 0xFFFFFF70, 1.6)
    for q = -1, 1, 2 do D.ellipse(q * 24, -1, 10.5, 10.5, DEEP) end   -- the two round wells
    box(D, -26, -9, 4, 5, DARK); box(D, -26, 2, 4, 5, DARK)   -- D-pad, four separate arrows
    box(D, -33, -3, 5, 4, DARK); box(D, -20, -3, 5, 4, DARK)
    for _, b in ipairs({{24, -7, 0x7BD3A0FF}, {30, -1, 0xEE6B6BFF}, {24, 5, 0x7DAEEAFF}, {18, -1, 0xE99ACDFF}}) do
      D.ellipse(b[1], b[2], 3.2, 3.2, DARK)
      D.ellipse(b[1], b[2], 1.5, 1.5, b[3])   -- a dot of color, no symbols
    end
    box(D, -9, -3, 6, 2.4, EDGE); box(D, 3, -3, 6, 2.4, EDGE)   -- select, start
  end},
  {id = "potion", name = "Health potion", slot = "hand", price = 50, group = "Game night", icon = {4, 8}, draw = function(D, p)
    D.translate(0, -24)
    local tilt = p.lean * 0.8 + sin(p.breath * 3) * 0.04   -- the potion sloshes
    D.ellipse(0, 4, 17, 17, 0xE6F0F4A0, 0x8FA3AEFF, 1.8)
    D.push()
    D.rotate(-tilt)
    D.ellipse_cut(0, 4, 15, 15, 0, 0xE0384AFF)
    D.pop()
    D.ellipse(0, 4, 17, 17, nil, 0x8FA3AEFF, 1.8)
    D.shape({-5, -12, 5, -12, 5, -24, -5, -24}, 0xE6F0F4C0, 0x8FA3AEFF, 1.4)
    box(D, -6, -30, 12, 7, 0xB98A58FF, 0x6E4A2AFF, 1.2)   -- cork
    D.push(); D.translate(0, 6); D.scale(0.7); D.shape(HEART, 0xFFFFFFE0, nil, nil, true); D.pop()
    D.curve(-11, -4, -12, 6, -7, 13, 0xFFFFFFB0, 2.4)
  end},

  {id = "gold_bowtie", name = "Golden bow tie", slot = "neck", group = "Golden", draw = function(D, p)
    D.translate(0, 11)
    for q = -1, 1, 2 do
      D.blob({0, -3, q * 13, -12.5, q * 25, -12, q * 23, 0, q * 25, 12, q * 13, 12.5, 0, 3}, GOLD, GOLD_EDGE, 1.9)
      D.line({q * 8, -1.5, q * 17, -5.5}, GOLD_EDGE, 1.5)   -- folds, and the light on the satin
      D.line({q * 8, 1.5, q * 17, 5.5}, GOLD_EDGE, 1.5)
      D.curve(q * 13, -9.6, q * 18, -10.6, q * 22.4, -9.4, GOLD_SHINE, 2)
    end
    D.ellipse(0, 0, 6, 6.8, 0xFFDC7AFF, GOLD_EDGE, 1.8)
    D.ellipse(-1.8, -2.3, 1.8, 1.8, 0xFFFFFFFF)
    D.shape(star(19.5, -9, 5 * (1 + p.breath * 0.1), 0.3), 0xFFFFFFFF, nil, nil, true)
  end},
  {id = "gold_paw", name = "Golden paw medallion", slot = "neck", group = "Golden", icon = {0, -10}, draw = function(D, p)
    gold_chain(D)
    D.translate(0, 19)
    D.rotate(-p.lean - p.head_tilt * 0.5)
    gold_loop(D)
    D.translate(0, 19)
    D.ellipse(0, 0, 15.5, 15.5, GOLD, GOLD_EDGE, 2)
    D.ellipse(0, 0, 12.6, 12.6, 0xFFDC7AFF, GOLD_SHINE, 1.2)
    D.blob({0, -1.5, 5, 1.5, 6, 6, 2.5, 7.6, 0, 6.8, -2.5, 7.6, -6, 6, -5, 1.5}, GOLD_EDGE)
    for q = -1.5, 1.5 do D.ellipse(q * 4.6, -5.8 + q * q * 1.5, 2.1, 2.7, GOLD_EDGE) end
  end},
  {id = "gold_shades", name = "Golden shades", slot = "eyes", group = "Golden", draw = function(D, p, fit)
    local gap, r = fit.eyes[1], fit.eyes[2]
    for q = -1, 1, 2 do   -- mirrored lenses, in aviator frames
      local x = q * gap
      local o = q * r   -- toward the ear
      D.blob({x - o * 1.05, -r * 0.8, x + o * 1.2, -r * 0.85, x + o * 1.2, r * 0.15, x + o * 0.6, r * 1.05, x - o * 0.35, r * 0.95, x - o * 1.0, r * 0.1}, 0xC98A1EFF, GOLD_EDGE, 5)
      D.blob({x - o * 1.05, -r * 0.8, x + o * 1.2, -r * 0.85, x + o * 1.2, r * 0.15, x + o * 0.6, r * 1.05, x - o * 0.35, r * 0.95, x - o * 1.0, r * 0.1}, nil, 0xFFD665FF, 2.4)
      D.line({x - r * 0.6, r * 0.35, x + r * 0.15, -r * 0.55}, 0xFFF3C4D0, 5)
      D.line({x + r * 0.05, r * 0.5, x + r * 0.6, -r * 0.2}, 0xFFF3C4A0, 2.2)
    end
    D.curve(-gap + r * 0.9, -r * 0.75, 0, -r * 1.05, gap - r * 0.9, -r * 0.75, GOLD_EDGE, 4.4)   -- the double bridge
    D.curve(-gap + r * 0.9, -r * 0.75, 0, -r * 1.05, gap - r * 0.9, -r * 0.75, 0xFFD665FF, 2.2)
    glasses(D, gap, r * 1.1, 0xFFD665FF, 3)
  end},
  {id = "gold_wings", name = "Golden wings", slot = "back", group = "Golden", icon = {0, 21, 0.85}, draw = function(D, p)
    local flap = flapping(p)
    for q = -1, 1, 2 do
      D.push()
      D.translate(q * 26, -62)
      D.scale(q, 1)
      D.rotate(-0.1 - flap)
      for layer = 1, 2 do   -- long feathers, then short ones over them
        local n, long = layer == 1 and 6 or 4, layer == 1 and 1 or 0.6
        for i = n, 0, -1 do
          local k = i / n   -- 0 at the top, 1 at the bottom
          local l = (80 - 38 * k) * long
          D.push()
          D.translate(8 - 4 * k, -6 + 16 * k)
          D.rotate(-0.72 + 1.25 * k)
          D.blob({0, -5, l * 0.55, -7.5, l * 0.92, -5, l, 1, l * 0.85, 5.5, l * 0.5, 6.5, 0, 5}, layer == 1 and GOLD or 0xFFDC7AFF, GOLD_EDGE, 1.7)
          D.line({l * 0.45, -0.5, l * 0.86, -0.5}, layer == 1 and GOLD_SHINE or 0xFFF8E0FF, 1.5)
          D.pop()
        end
      end
      D.pop()
    end
  end},
  {id = "gold_flag", name = "Golden flag", slot = "back", group = "Golden", icon = {-74, 46, 0.9}, draw = function(D, p)
    D.translate(40, -24)
    D.rotate(0.21 - p.lean * 0.4)
    D.line({0, 6, 0, -144}, GOLD_EDGE, 6)
    D.line({0, 6, 0, -144}, 0xFFDC7AFF, 3.2)
    local function wave(x) return sin(x * 0.13 + p.lean * 9 + p.y * 0.1) * 2.6 * x / 44 + p.breath * x / 60 end
    local pts = {}   -- it waves more the further it is from the pole
    for x = 1, 37, 6 do pts[#pts + 1] = x; pts[#pts + 1] = -140 + wave(x) end
    pts[#pts + 1] = 29; pts[#pts + 1] = -124 + wave(29)   -- the notch
    for x = 37, 1, -6 do pts[#pts + 1] = x; pts[#pts + 1] = -108 + wave(x) end
    D.shape(pts, GOLD, GOLD_EDGE, 2)
    D.line({4, -136 + wave(4), 18, -136 + wave(18), 31, -136 + wave(31)}, GOLD_SHINE, 2)
    D.shape(star(14, -123 + wave(14), 7.5, 0.48), 0xFFF8E0FF, GOLD_EDGE, 1.1, true)
    D.ellipse(0, -147, 5, 5, 0xFFDC7AFF, GOLD_EDGE, 1.7)
  end},
  {id = "gold_scissors", name = "Golden scissors", slot = "hand", group = "Golden", icon = {0, -2}, draw = function(D, p)
    D.rotate(0.22 - p.lean * 0.5)
    D.translate(0, -15)   -- the screw. Held by the handles
    local open = 0.2 + 0.05 * p.breath + 0.25 * p.level * abs(sin(p.roll * 2))   -- snips along with playback
    for q = -1, 1, 2 do
      D.push()
      D.scale(q, 1)
      D.rotate(open)
      D.shape({-3, 3, -3.2, -7, -0.4, -42, 3.4, -9, 3, 3}, q < 0 and 0xE3A92FFF or 0xFFDC7AFF, GOLD_EDGE, 1.4)
      D.line({0.6, -9, 0.2, -32}, GOLD_SHINE, 1.2)
      D.line({0, 2, -5, 10}, GOLD_EDGE, 6.4)
      D.line({0, 2, -5, 10}, GOLD, 4)
      D.ellipse(-8.5, 17, 7, 8.4, nil, GOLD_EDGE, 6.2)
      D.ellipse(-8.5, 17, 7, 8.4, nil, GOLD, 3.8)
      D.pop()
    end
    D.ellipse(0, 0, 2.6, 2.6, 0xFFF8E0FF, GOLD_EDGE, 1.2)
  end},
  {id = "gold_hourglass", name = "Golden hourglass", slot = "hand", group = "Golden", icon = {0, -9, 0.95}, draw = function(D, p)
    D.rotate(0.12 - p.lean * 0.5)
    D.translate(0, -10)
    for q = -1, 1, 2 do D.line({q * 14.5, -24, q * 14.5, 24}, GOLD_EDGE, 5); D.line({q * 14.5, -24, q * 14.5, 24}, GOLD, 2.6) end
    for q = -1, 1, 2 do D.blob({-2, 0, -9, q * 8, -11.5, q * 16, -10.5, q * 23, 10.5, q * 23, 11.5, q * 16, 9, q * 8, 2, 0}, 0xE4F4FFD8, 0x9FB4C4FF, 1.3) end
    D.blob({-7.5, -11, 0, -9.5, 7.5, -11, 4.6, -5, 1, 0, -1, 0, -4.6, -5}, 0xFFC22EFF)   -- golden sand, still running
    D.line({0, -2, 0, 20}, 0xFFC22EFF, 1.6)
    D.blob({-9.6, 21.5, -8, 15, 0, 10.5, 8, 15, 9.6, 21.5}, 0xFFC22EFF)
    D.line({-7.6, -19, -8, -14}, 0xFFFFFFFF, 2)
    for q = -1, 1, 2 do
      box(D, -19, q * 26 - 4, 38, 8, GOLD, GOLD_EDGE, 1.8)
      D.line({-16, q * 26 - 1.6, 13, q * 26 - 1.6}, GOLD_SHINE, 1.6)
    end
  end},
  {id = "gold_glove", name = "Golden glove", slot = "hand", group = "Golden", icon = {0, 8, 0.9}, draw = function(D, p)
    D.rotate(0.16 - p.lean * 0.6 + sin(p.roll * 2) * 0.14 * p.level)   -- cheers along with playback
    local function finger(x, y, x1, y1, w)
      D.line({x, y, x1, y1}, GOLD_EDGE, w + 3.6); D.ellipse(x1, y1, w / 2 + 1.8, w / 2 + 1.8, GOLD_EDGE)
      D.line({x, y, x1, y1}, GOLD, w); D.ellipse(x1, y1, w / 2, w / 2, GOLD)
    end
    for i, f in ipairs({{-11, -50}, {-4, -56}, {4, -56}, {11.5, -49}}) do finger((i - 2.5) * 6.4, -28, f[1] * 1.25, f[2], 8.6) end
    finger(-10, -18, -23, -31, 8.6)   -- the thumb
    D.blob({-14, -30, 0, -34, 14, -30, 15, -16, 9, -4, -9, -4, -15, -16}, GOLD, GOLD_EDGE, 1.8)
    for i = 1, 4 do D.line({(i - 2.5) * 6.4, -27, (i - 2.5) * 6.8, -36}, GOLD, 8.4) end   -- no line where the fingers start
    D.line({-11, -19, -16, -24}, GOLD, 8)
    D.shape(star(0, -19, 8.5, 0.48), 0xFFF8E0FF, GOLD_EDGE, 1.2, true)
    for i, f in ipairs({{-11, -50}, {-4, -56}, {4, -56}, {11.5, -49}}) do D.line({f[1] * 1.25 - 1.6, f[2], f[1] * 1.2 - 1.6, f[2] + 8}, GOLD_SHINE, 1.8) end
    box(D, -11.5, -6, 23, 10, 0xFFDC7AFF, GOLD_EDGE, 1.8)   -- the cuff
  end},
  {id = "gold_crown", name = "Golden crown", slot = "head", group = "Golden", turns = true, icon = {0, 9, 0.9}, draw = function(D, p)
    -- Taller than the one that's sold, with jewels on every point and a twinkle
    local TIPS = {{-34, -30}, {-18, -42}, {0, -48}, {18, -42}, {34, -30}}
    D.blob({-26, -2, -20, -22, 0, -28, 20, -22, 26, -2, 0, -6}, 0xB03A48FF, 0x7A2432FF, 1.6)   -- velvet, inside
    D.shape({-27, 7, TIPS[1][1], TIPS[1][2], -19, -16, TIPS[2][1], TIPS[2][2], -8, -19, TIPS[3][1], TIPS[3][2], 8, -19,
      TIPS[4][1], TIPS[4][2], 19, -16, TIPS[5][1], TIPS[5][2], 27, 7}, GOLD, GOLD_EDGE, 2.2)
    D.line({-27, -13, -23.5, -2}, GOLD_SHINE, 2.2)
    D.line({-14, -28, -12, -13}, GOLD_SHINE, 2)
    D.shape({-28, -3, 28, -3, 27, 8, -27, 8}, 0xFFDC7AFF, GOLD_EDGE, 2)
    D.line({-25.5, -0.6, 25.5, -0.6}, 0xFFF8E0FF, 1.5)
    for i = -2, 2 do
      local col = i == 0 and 0xE8475BFF or i % 2 == 0 and 0x4FB0F0FF or 0x57C785FF
      D.ellipse(i * 10.6, 3, i == 0 and 4.2 or 3.2, 3.2, col, GOLD_EDGE, 1.2)
    end
    for i, t in ipairs(TIPS) do D.ellipse(t[1], t[2], i == 3 and 5.2 or 4, i == 3 and 5.2 or 4, i == 3 and 0xE8475BFF or 0xFFF3C4FF, GOLD_EDGE, 1.6) end
    for i, s in ipairs({{-24, -38, 8}, {12, -54, 7}, {29, -14, 7.5}, {-5, -15, 6}}) do   -- one sparkle after another
      local k = max(0, cos(p.turn * 2 + (i - 1) * pi / 2))
      if k > 0.1 then D.shape({s[1], s[2] - s[3] * k, s[1] + 1.8 * k, s[2] - 1.8 * k, s[1] + s[3] * k, s[2], s[1] + 1.8 * k, s[2] + 1.8 * k,
        s[1], s[2] + s[3] * k, s[1] - 1.8 * k, s[2] + 1.8 * k, s[1] - s[3] * k, s[2], s[1] - 1.8 * k, s[2] - 1.8 * k}, 0xFFFFFFFF) end
    end
  end},
}
-- Everything golden goes last, so it's one section in each tab of the shop
do
  local rest, golden = {}, {}
  for _, a in ipairs(A.list) do local to = a.group == "Golden" and golden or rest; to[#to + 1] = a end
  A.list = table.move(golden, 1, #golden, #rest + 1, rest)
end

A.by_id = {}
for _, item in ipairs(A.list) do
  A.by_id[item.id] = item
  for i, c in ipairs(item.colors or {}) do   -- the same thing in another color. Its id is still the item's
    if i == 1 then item.color = c
    else A.by_id[item.id .. "." .. c.id] = setmetatable({color = c}, {__index = item}) end
  end
end

-- How to write down an item in one of its colors. color: an id, or anything else for its own
function A.dyed(id, color)
  local key = id .. "." .. (color or "")
  return A.by_id[key] and key or id
end

local NONE = {}

-- Studio headphones for recording, put on from above. on: 0 off .. 1 on
local function studio(D, fit, on, p)
  D.push()
  D.translate(0, -34 * (1 - on))
  D.scale(0.75 + 0.25 * on)
  headphones(D, fit, 0x2F363CFF, 0x8C959EFF, 0x66717CFF, 0x24292EFF, p, function(q)
    D.ellipse(q * 2, 0, 2.6, 3.4, 0xFF5A4FFF)   -- recording light
  end)
  D.pop()
end

-- Nightcap for late nights, with a floppy end that swings
local function nightcap(D, p)
  local NIGHT, EDGE, TRIM = 0x6A78C2FF, 0x47528FFF, 0xF3EDDFFF
  local s = -p.head_tilt * 26 - p.lean * 20 + p.breath * 0.6
  D.blob({-31, 4, -27, -18, -10, -33, 14, -37, 36, -28, 50 + s * 0.6, -8, 55 + s, 10, 47 + s, 12, 38 + s * 0.5, -2, 30, -8, 31, 4, 0, 1}, NIGHT, EDGE, 1.8)
  for _, d in ipairs({{-15, -13}, {3, -24}, {9, -8}, {27, -21}}) do D.ellipse(d[1], d[2], 2.6, 2.6, 0xFFE9A0FF) end
  D.ellipse(52 + s, 16, 8.5, 8.5, TRIM, 0xC4BBA5FF, 1.6)
  D.blob({-34, 0, 0, -7, 34, 0, 34, 12, 0, 6, -34, 12}, TRIM, 0xC4BBA5FF, 1.6)
end

-- A real hat replaces a character's own hair or headwear, and comes off for recording.
local function real_hat(id)
  local item = A.by_id[id or ""]
  return item ~= nil and not item.small and not item.cans
end

-- Earbuds, one in each ear at fit.buds, put away for the studio headphones and the nightcap
local function earbuds(D, item, p, fit, size)
  local at = fit.buds or {(fit.cans or 60) - 8, (fit.cans_y or 50) - 2, side = true}
  local across = fit.turns and cos(p.yaw) or 1   -- a head that really turns takes them around with it
  -- A drawn head turns by sliding its face: they go along, less in the ears than on the sides
  local face, k = fit.face or {0, 0}, at.side and 0.75 or 0.45
  local fx, fy = p.face_x * face[1] * k, p.face_y * face[2] * k
  for side = -1, 1, 2 do
    if fit.turns and (across < -0.2 or side * sin(p.yaw) > 0.3) then goto behind end
    D.push()
    local twitch = at.side and 0 or side < 0 and p.ear_l or p.ear_r   -- the ear swings from below
    D.translate(side * at[1] * across + fx + twitch * 10, at[2] + fy - p.ear_perk * 4)
    D.rotate(-side * (at[3] or 0) + twitch + p.face_x * 0.12)   -- more out, and leaning into the turn
    local away = max(0, side * p.face_x)   -- the side turning away narrows
    D.scale((at[4] or 1) * min(1, size) * (1 - away * (at.side and 0.35 or 0.2)), (at[4] or 1) * min(1, size))
    item.draw(D, p, fit, item.color, side)
    D.pop()
    ::behind::
  end
end
-- "ears" for headwear with ears = true, which characters draw their ears over (unless
-- species.wig_ears = false).
function A.hides_hair(worn, p)
  if p and p.cans >= 0.4 then return false end
  if p and p.cap > 0.4 then return true end
  local item = A.by_id[worn.head or ""]
  if item and item.ears then return "ears" end
  return real_hat(worn.head)
end
-- Whether something is in the way of expressions over the head
function A.over_head(worn, p)
  local item = A.by_id[worn.head or ""]
  return A.hides_hair(worn, p) or item ~= nil and item.tall == true
end

-- Whether anything worn needs p.turn to keep going
function A.turns(worn)
  for _, id in pairs(worn) do if A.by_id[id] and A.by_id[id].turns then return true end end
  return false
end

-- Fingers around whatever it's holding. c.thumb = {color, ink, ink width}
local function grip(D, c, p, both)
  D.ellipse(0, 0, 8.6, 7.8, c.thumb[1], c.thumb[2], c.thumb[3] * 0.8)
  if both then D.ellipse(p.hand_lx - p.hand_rx, p.hand_ly - p.hand_ry, 8.6, 7.8, c.thumb[1], c.thumb[2], c.thumb[3] * 0.8) end
end

-- Called at every accessory spot. worn: {head = id, eyes = id...}, c: the character's palette
function A.draw(D, worn, spot, p, char, c)
  local fit = char.fit or NONE
  -- Hats can sit behind what sticks up from a head, like a frog's eyes: the character attaches
  -- "head_back" before drawing those, and its fit.behind places hats there instead of on top.
  -- A wig's hair behind the head goes there too, and with ears = true, its draw_over goes at
  -- "head_over", which characters attach after drawing their ears over it.
  local back, over = spot == "head_back", spot == "head_over"
  if back or over then spot = "head" end
  local item = A.by_id[worn[spot]]
  local own = item and fit.hats and fit.hats[item.id]
  local function placed(f)   -- where the wig sits
    local size = min(1 - p.cap * 2.5, 1 - p.cans * 2.5)
    if size <= 0.02 then return end
    local at = fit.head or NONE
    D.push()
    D.translate(at[1] or 0, at[2] or 0)
    D.scale((at[3] or 1) * min(1, size))
    if own then D.translate(own[1] or 0, own[2] or 0); D.scale(own[3] or 1) end
    local nudge = item.nudge and item.nudge[char.family]
    if nudge then D.translate(nudge[1], nudge[2]) end
    f(D, p, fit, item.color)
    D.pop()
  end
  if over then
    if item and item.draw_over and not (own and own.behind) then placed(item.draw_over) end
    return
  end
  if back and item and item.draw_back then
    placed(function(...)
      item.draw_back(...)
      if own and own.behind then   -- all of it, behind a frog's eyes
        item.draw(...)
        if item.draw_over then item.draw_over(...) end
      end
    end)
    return
  end
  local behind = spot == "head" and fit.behind ~= nil and real_hat(worn.head) and not (item and item.draw_back) and not (own and own.front)
  if back and not behind then return end
  local at = back and fit.behind or fit[spot] or NONE
  local cans = item ~= nil and item.cans == true
  local size = 1   -- headwear shrinks away to make room
  if spot == "head" then
    if not back and p.cans > 0.04 and not cans then studio(D, fit, p.cans, p) end
    local cap = p.cap * max(0, 1 - p.cans * 2.5)
    if not back and cap > 0.04 then
      D.push()
      local on = fit.cap or at
      D.translate(on[1] or 0, on[2] or 0); D.scale((on[3] or 1) * cap)
      nightcap(D, p)
      D.pop()
    end
    size = 1 - p.cap * 2.5
    if real_hat(worn.head) or item and item.buds then size = min(size, 1 - p.cans * 2.5)
    elseif cans then size = max(size, p.cans) end
  end
  if spot == "hand" then size = p.held end   -- how far out it is
  if not item or size <= 0.02 then return end
  if (behind or item.draw_back and own and own.behind) and not back then return end   -- it's been drawn already, further back
  if item.buds then return earbuds(D, item, p, fit, size) end
  D.push()
  if cans then   -- goes around the head, wherever hats sit
    D.scale(min(1, size))
  elseif spot == "head" then
    D.translate(at[1] or 0, at[2] or 0)
    D.scale((at[3] or 1) * min(1, size))
    if own then D.translate(own[1] or 0, own[2] or 0); D.scale(own[3] or 1) end
  elseif spot == "neck" or spot == "back" then
    D.translate(0, at[1] or 0)
    D.scale(at[2] or 1)
  elseif spot == "hand" and not item.both then D.scale(size * 1.15) end
  local nudge = item.nudge and item.nudge[char.family]
  if nudge then D.translate(nudge[1], nudge[2]) end
  item.draw(D, p, fit, item.color)
  if item.draw_over and not (char.wig_ears and item.ears) then item.draw_over(D, p, fit, item.color) end   -- no "head_over" coming
  D.pop()
  if spot == "hand" and size > 0.5 then grip(D, c, p, item.both) end
end

-- The item by itself, centered on 0,0 and about 70 units across, for the shop.
local ICON = {head = {0, 14}, eyes = {0, 0}, neck = {0, -16}, back = {0, 46, 0.5}, hand = {0, 18}}
local ICON_FIT = {eyes = {17, 13}, cans = 34, cans_y = 22}
function A.icon(D, item, p)
  local at = ICON[item.slot]
  D.push()
  D.translate(at[1], at[2] * (at[3] or 1))
  D.scale(at[3] or 1)
  if item.icon then D.scale(item.icon[3] or 1); D.translate(item.icon[1], item.icon[2]) end
  if item.buds then
    for side = -1, 1, 2 do D.push(); D.translate(side * 13, 0); item.draw(D, p, ICON_FIT, item.color, side); D.pop() end
  else
    if item.draw_back then item.draw_back(D, p, ICON_FIT, item.color) end
    item.draw(D, p, ICON_FIT, item.color)
    if item.draw_over then item.draw_over(D, p, ICON_FIT, item.color) end
  end
  D.pop()
end

return A
