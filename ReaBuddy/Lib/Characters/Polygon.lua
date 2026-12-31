-- @noindex
-- Polygons: low-poly 3D, like a PlayStation 1 game. The drawing is done by Raster.lua.
-- A species supplies its name and skins, and whatever makes it that animal:
--   head             right half of the head's outline from the top down, {x1, y1, x2, y2...}, y going down
--   top, bottom      where the head ends above and below, from its middle
--   muzzle = {width, height, depth}, nose = {width, height, color}
--   smile = {y, width}   a mouth painted on the face itself. cat = true gives it two curves
--   teeth(t, c, open)    painted over the mouth. open: 0 to 3
--   beak(m, c, z, lower)   instead of a mouth. z: the face's depth there; lower: the half that opens
--   eyes = {x, y, z}     z: how far forward glasses sit
--   rings(t, c, x, y)   around an open eye, under the pupil. lid: name of the color of its eyelid
--   masked           the eyes are on a dark mask (c.mask)
--   brows, no_brows  thick eyebrows that always show, or none
--   markings(t, c)   painted on the face, under the eyes. t is a tile from Raster.lua
--   nape(t, c)       the same for the back of the head
--   extra(m, c, uv, depth)   more shapes on the head. uv puts the face's paint on them; depth(y): where the face is
--   tuft(m, c)       on top of the head, left out under a hat
--   ear(m, c, side, R), ear_pos, ear_angle, ear_swing, ears_hang
--   fold = {y, angle}, folded(m, c)   the outer half of the right ear, bent over until something catches its attention
--   light_head, dark_ears, accent_ears, accent_feet   colors, for skins that don't set them
--   belly = {width, height}, chest(t, c)   painted on it
--   sole(t, c)       instead of paw pads
--   flippers         flat arms
--   shell(m, c)      more shapes on the body, like a shell on its back
--   tail(c)          points for Mesh:tube, from the body out; tail_paint(t, c) its pattern
--   tail_end(m, c)   more shapes on the tail
--   ear_hit = {x, y, width, height}, fit, hands, width, height, top_y
-- Colors in c are {r, g, b}; skins are the same as the Classic ones. The face is a texture,
-- swapped for another when it blinks or opens its mouth.

local max, min, sqrt, floor = math.max, math.min, math.sqrt, math.floor

local HEAD_Y, PIXEL = 121, 1.6    -- middle of the head; size of a pixel in units
local FACE, BACK, BELLY, SPINE, SOLE, FUR, TAILS = 0, 1, 2, 3, 4, 5, 6   -- tiles
local BODY, HEAD, EAR_L, EAR_R, TAIL, FOOT_L, FOOT_R, ARM_L, ARM_R, JAW = 0, 1, 2, 3, 4, 5, 6, 7, 11, 15   -- bones; an arm has 4
local EYE, BLUSH, WHITE = {0.17, 0.11, 0.12}, {1, 0.44, 0.49}, {1, 1, 1}
local MAC = reaper.GetOS and reaper.GetOS():match("^[Om][Sa][Xc]")
-- The screen's pixels per point. Only a Mac has more than one, and not on every screen
local function density()
  if not MAC then return 1 end
  local _, v = reaper.ThemeLayout_GetLayout("tcp", -3)
  return max(1, (tonumber(v) or 512) / 256)
end

-- Shared by all of them. made: every look there is, at most MOST, since browsing the shop goes through a lot
local R, raster
local made, clock, MOST = {}, 0, 32

return function(s, dir, finishes)
  if not R then R = dofile(dir .. "Raster.lua"); R.FUR, raster = FUR, R.new() end
  local eyes, muzzle = s.eyes or {25, -3}, s.muzzle
  local ear = s.ear_pos or {0, 0}

  -- Head, from the outline
  local H, rings = s.head, {{-s.top, 0, 0}}
  rings[2] = {-(s.top * 0.93 + H[2] * 0.07), H[1] * 0.62, H[1] * 0.55}
  for i = 1, #H, 2 do rings[#rings + 1] = {-H[i + 1], H[i], min(H[i] * 0.88, 50)} end
  rings[#rings + 1] = {-s.bottom, 0, 0}
  local function depth(y)   -- of the face at a height
    for i = 1, #rings - 1 do
      local a, b = rings[i], rings[i + 1]
      if y <= a[1] and y >= b[1] then return a[3] + (b[3] - a[3]) * (a[1] - y) / (a[1] - b[1]) end
    end
    return 0
  end

  local function build(c, hat)
    local shiny = c.head.shiny
    local m = R.mesh(shiny and 0.85)
    local function on(bone, lift) m.bone, m.lift = bone, lift end
    local function body(p, front) return front and BELLY or SPINE, 0.5 + p[1] / 108, 0.5 - (p[2] - 50) / 108 end
    local function face(p, front) return front and FACE or BACK, 0.5 + p[1] / 144, 0.5 - p[2] / 144 end
    on(BODY, 0)
    m:loft({{92, 0, 0}, {90, 18, 16}, {82, 31, 27}, {50, 44, 38, 2}, {22, 45, 38, 2}, {5, 30, 28}, {0, 0, 0}}, 10, body)
    if s.shell then s.shell(m, c) end
    for q = -1, 1, 2 do   -- around the ankle
      on(q < 0 and FOOT_L or FOOT_R, 14)
      m:ball(0, 0, 0, 18, 15, 10, nil, function(p, front)
        if front then return SOLE, 0.5 + p[1] / 44, 0.5 - p[2] / 44 end
        return SOLE, 0.06, 0.06   -- plain
      end, 8, 4)
      m:tube({{-q * 2, 3, -26, 14, c.body}, {0, 0, -2, 13, c.feet}}, 6)
    end
    on(TAIL, 0)
    if s.tail then m:tube(s.tail(c), 6, s.tail_paint and function(p) return TAILS, 0.5 + p[1] / 108, 0.5 - (p[2] - 50) / 108 end) end
    if s.tail_end then s.tail_end(m, c) end
    on(HEAD, HEAD_Y)
    m:loft(rings, 12, face)
    if muzzle then
      local d = depth(-17) - 8
      m:ball(0, -17, d, muzzle[1], muzzle[2], muzzle[3], nil, face, 8, 4)
      if s.nose then m:ball(0, -11, d + muzzle[3] * 0.9, s.nose[1], s.nose[2], 5, s.nose[3] or {0.23, 0.15, 0.13}, nil, 6, 3) end
    end
    if s.extra then s.extra(m, c, face, depth) end
    if s.tuft and not hat then s.tuft(m, c) end
    if s.beak then
      s.beak(m, c, depth(-11), false)
      on(JAW, HEAD_Y); s.beak(m, c, depth(-11), true)
    end
    if s.ear then for q = -1, 1, 2 do on(q < 0 and EAR_L or EAR_R, HEAD_Y - ear[2]); s.ear(m, c, q, R) end end
    if s.fold then on(JAW, HEAD_Y - ear[2] + s.fold[1]); s.folded(m, c) end
    local first = #m.d // 36
    local upper = c.arms
    local arm = s.flippers and {{10, upper}, {12.5, upper, 0.6}, {12, upper, 0.5}, {7, c.paw, 0.5}} or {{11.5, upper}, {11.5, upper}, {11, c.arms.limb or upper}, {10, c.paw}}
    for i, y in ipairs({66, 56, 46, 38}) do arm[i][4] = y end
    for _, bone in ipairs({ARM_L, ARM_R}) do m:limb(arm, 7, bone) end
    local model = R.model(m.d, first)
    model.shiny = shiny
    return model
  end

  -- The face for a pose, rounded off to a few of each thing
  local function face(c, plain, k)
    local t = plain:copy()
    for q = -1, 1, 2 do t:ellipse(q * 41, 15, 10, 6.5, BLUSH, nil, k.blush * 0.13) end
    if muzzle then t:ellipse(0, 17, muzzle[1] + 1, muzzle[2] + 1 + k.mouth * 2, c.light, 0.04) end
    local dark = c.patch or s.masked and c.mask   -- what the eyes are on, if it's dark
    local shut = c.eye or dark and c.light or EYE
    if c.visor then   -- one dark band across both eyes
      local ex, ey = eyes[1], eyes[2]
      t:poly({-ex - 12, ey - 15, 0, ey - 17, ex + 12, ey - 15, ex + 20, ey, ex + 12, ey + 14, 0, ey + 16, -ex - 12, ey + 14, -ex - 20, ey}, c.visor, 0.03)
    end
    for q = -1, 1, 2 do
      local x, y = q * eyes[1], eyes[2]
      if c.patch then t:ellipse(x + q, y + 3, 15, 18, c.patch, 0.05) end
      if k.eye == "happy" then t:line({x - 8, y + 3, x - 3.5, y - 2.5, x + 3.5, y - 2.5, x + 8, y + 3}, 3.4, shut)
      elseif k.eye == "closed" then t:line({x - 8, y + 1, x - 3, y + 4, x + 3, y + 4, x + 8, y + 1}, 3.4, shut)
      else
        local g = k.eye == "wide" and 1.15 or 1
        if s.rings then s.rings(t, c, x, y) end
        if dark then t:ellipse(x, y, 9.8 * g, 12.4 * g, {0.5 + dark[1] / 2, 0.5 + dark[2] / 2, 0.5 + dark[3] / 2}) end
        t:ellipse(x, y, 7.6 * g, 10 * g, c.eye or EYE)
        t:ellipse(x - 2.4, y - 4, 3.2 * g, 3.4 * g, WHITE)
        t:ellipse(x + 3, y + 4.5, 1.7, 1.7, {0.78, 0.74, 0.78})
        if k.eye == "half" then   -- a lid, lower on the outside
          local wide, high = s.rings and 15 or 12, s.rings and 16 or 13
          t:poly({x - wide, y - high, x + wide, y - high, x + wide, y + (q > 0 and 1 or -2), x - wide, y + (q < 0 and 1 or -2)}, c.visor or dark or c[s.lid or "head"], 0.05)
          t:line({x - 8, y + (q < 0 and 1 or -2), x + 8, y + (q > 0 and 1 or -2)}, 2.6, c.line)
        end
      end
      if k.focus then t:line({x - q * 7, y - 13, x + q * 8, y - 17}, 3, c.line)
      elseif s.brows then t:line({x - 6, y - 17 - q - (k.brow and 3 or 0), x, y - 20 - (k.brow and 4 or 0), x + 6, y - 17 + q - (k.brow and 3 or 0)}, 4, c.brow)
      elseif k.brow and not s.no_brows then t:line({x - 6, y - 19 - q, x, y - 22, x + 6, y - 19 + q}, 2.6, c.line) end
      if k.tear then t:ellipse(x + q * 9, y + 10, 3, 4, {0.66, 0.86, 1}) end
    end
    if s.beak then   -- the inside shows when it opens
      if k.mouth > 0 then t:ellipse(0, 15 + k.mouth * 2, 9, 3 + k.mouth * 2.5, {0.42, 0.16, 0.2}) end
    elseif s.smile then
      local y, w = s.smile[1], s.smile[2]
      if k.mouth > 0 then
        local rx, ry = w * (0.55 + k.mouth * 0.12), 2 + k.mouth * 3.4
        t:ellipse(0, y + ry * 0.7, rx, ry, {0.42, 0.16, 0.2})
        t:ellipse(0, y + ry * 1.2, rx * 0.66, ry * 0.45, {0.94, 0.54, 0.56})
      elseif s.smile.cat then t:line({-w, y - 3, -w * 0.55, y + 1.5, 0, y - 3, w * 0.55, y + 1.5, w, y - 3}, 2.6, c.line)
      else t:line({-w, y - 2, -w * 0.5, y + 2, 0, y + 3.5, w * 0.5, y + 2, w, y - 2}, 2.6, c.line) end
    elseif k.mouth > 0 then
      local o = k.mouth / 3
      local rx, ry = 5 + o * 6, 2.5 + o * 9
      t:ellipse(0, 20 + ry * 0.8, rx, ry, {0.42, 0.16, 0.2})
      t:ellipse(0, 20 + ry * 1.35, rx * 0.66, ry * 0.42, {0.94, 0.54, 0.56})
    else
      t:line({-8, 19, -4.5, 23, 4.5, 23, 8, 19}, 2.4, c.line)   -- too few pixels for more than a smile
    end
    if s.teeth then s.teeth(t, c, k.mouth) end
    return t
  end

  -- Everything made for a skin, the first time it's needed
  local looks = {}   -- by skin
  local function look(c)
    local l = looks[c.skin]
    clock = clock + 1
    if l then l.used = clock; return l end
    local k = {}
    for _, n in ipairs({"head", "body", "light", "line", "inner", "ears", "arms", "feet", "tail", "paw", "sock", "accent", "belly", "mask", "brow", "patch", "visor", "eye"}) do k[n] = c[n] and R.rgb(c[n], finishes) end
    local grain = k.head.shiny and 0.02 or 0.08
    local function tile(size, oy, color, lift) local t = R.tile(size, 0, oy, lift); t:fill(color, grain); return t end
    local belly, sole = tile(108, -50, k.body), tile(44, 0, k.feet, 14)
    belly:ellipse(0, -40, s.belly and s.belly[1] or 28, s.belly and s.belly[2] or 30, k.belly, 0.04)
    if s.chest then s.chest(belly, k) end
    if s.sole then s.sole(sole, k)
    else
      sole:ellipse(0, 5, 9, 6.5, k.inner)
      for i = -1, 1 do sole:ellipse(i * 8, -6 + math.abs(i) * 2, 3.3, 3.2, k.inner) end
    end
    local plain, nape = tile(144, 0, k.head, HEAD_Y), tile(144, 0, k.head, HEAD_Y)
    if s.nape then s.nape(nape, k) end
    if s.markings then s.markings(plain, k) end
    local tiles = {nape, belly, tile(108, -50, k.body), sole, tile(64, 0, {0.93, 0.93, 0.93})}
    if s.tail_paint then tiles[6] = tile(108, -50, {0.93, 0.93, 0.93}); s.tail_paint(tiles[6], k) end
    l = {c = k, faces = {}, models = {}, plain = plain, tiles = R.texture(tiles)}
    looks[c.skin] = l
    l.used, l.drop = clock, function() looks[c.skin] = nil end
    made[#made + 1] = l
    if #made > MOST then   -- out goes the one that hasn't been drawn the longest
      local old = 1
      for i, o in ipairs(made) do if o.used < made[old].used then old = i end end
      table.remove(made, old).drop()
    end
    return l
  end
  local function texture(l, p)
    local open = p.eye_open * (1 - p.eye_happy)
    local k = {
      eye = p.eye_happy > 0.5 and "happy" or open < 0.3 and "closed" or open < 0.75 and "half" or open > 1.12 and "wide" or "open",
      mouth = p.mouth_open < 0.08 and 0 or p.mouth_open < 0.4 and 1 or p.mouth_open < 0.75 and 2 or 3,
      blush = floor(max(0, min(1, p.blush)) * 6 + 0.5),
      brow = p.brow > 0.4, focus = p.focus > 0.4, tear = p.tear > 0.35,
    }
    local key = ("%s %d %d %s %s %s"):format(k.eye, k.mouth, k.blush, k.brow, k.focus, k.tear)
    if not l.faces[key] then l.faces[key] = R.texture{face(l.c, l.plain, k)} end
    return l.faces[key]
  end

  -- How far forward a paw has to be, to be in front of the head or the body
  local function reach(x, y)
    local z = 16
    for _, b in ipairs({{HEAD_Y, 62, 52, 50}, {44, 50, 56, 40}}) do
      local inside = 1 - (x / b[2]) ^ 2 - ((y - b[1]) / b[3]) ^ 2
      if inside > 0 then z = max(z, b[4] * sqrt(inside) + 9) end
    end
    return z
  end

  local function pose_bones(p)
    local M, b = R.mul, p.breath
    local root = M(R.rx(0.07), R.move(p.x, -p.y, 0), R.rz(-p.lean - p.over), R.ry(p.yaw), R.scale(1 + p.squash * 0.5, 1 - p.squash, 1 + p.squash * 0.5))
    local puff = 1 + p.puff * 0.05
    local head = M(root, R.move(p.head_x, HEAD_Y - 40 - p.head_y + b * 1.2, 0), R.rz(-p.head_tilt), R.ry(p.face_x * 0.5), R.rx(p.face_y * 0.3), R.move(0, 40, 4), R.scale(puff, puff, puff))
    local bones = {M(root, R.scale(1 + b * 0.008, 1 + b * 0.008, 1 + b * 0.012)), head}
    for q = -1, 1, 2 do
      local perk = s.ears_hang and max(-0.1, p.ear_perk) or p.ear_perk   -- hanging ears can't droop over the eyes
      local turn = q * ((s.ear_angle or 0) - perk * (s.ear_swing or 0.3)) + (q < 0 and p.ear_l or p.ear_r)
      bones[#bones + 1] = M(head, R.move(q * ear[1], -ear[2] + p.ear_perk * 3, 0), R.rz(-turn), R.scale(1, 1 + p.ear_perk * 0.14, 1))
    end
    bones[#bones + 1] = M(root, R.move(0, 16, -26), R.rz(-(p.head_tilt * 0.5 - p.lean * 0.5 + p.feet_swing * 0.5 - p.ear_perk * 0.08 + p.tail)), R.ry(b * 0.05 + p.head_tilt * 0.8), R.move(0, -16, 26))
    for q = -1, 1, 2 do
      local d = p.feet_drop
      bones[#bones + 1] = M(root, R.move(q * (27 - 8 * d), 14 - 13 * d, 36 - 12 * d), R.rz(-q * 0.1 - p.feet_swing - (q < 0 and p.foot_l or p.foot_r)), R.rx(d * 0.5))
    end
    for q = -1, 1, 2 do   -- arms follow a curve from the shoulder to the paw
      local x, y = q < 0 and p.hand_lx or p.hand_rx, -(q < 0 and p.hand_ly or p.hand_ry)
      local sx, sy, sz, z = q * 33, 66, 6, reach(x, y)
      local long = sqrt((x - sx) ^ 2 + (y - sy) ^ 2 + (z - sz) ^ 2)
      local bow = min(max(3, 24 - long * 0.3), long * 3)   -- a short arm can only bend so far
      local cx, cy, cz = (sx + x) / 2 + q * bow, (sy + y) / 2 - 5, (sz + z) / 2 + 2
      for _, t in ipairs({0, 0.36, 0.64, 0.94}) do
        local u = 1 - t
        bones[#bones + 1] = M(root, R.ring(u * u * sx + 2 * u * t * cx + t * t * x, u * u * sy + 2 * u * t * cy + t * t * y, u * u * sz + 2 * u * t * cz + t * t * z,
          u * (cx - sx) + t * (x - cx), u * (cy - sy) + t * (y - cy), u * (cz - sz) + t * (z - cz)))
      end
    end
    if s.fold then
      bones[#bones + 1] = M(bones[EAR_R + 1], R.move(0, s.fold[1], 0), R.rz(-s.fold[2] * (1 - max(0, min(1, p.ear_perk)))))
      return bones, root
    end
    local open = max(0, p.mouth_open)
    bones[#bones + 1] = M(head, R.move(0, -11 - open * 5, 40), R.rx(open * 0.55), R.move(0, 11, -40))
    return bones, root
  end

  local char = {
    name = s.name, family = "Polygons", skins = s.skins,
    width = s.width or 270, height = s.height or 310, ground = 22,
    face = {0, -HEAD_Y}, top = s.top_y or -188,
    fit = {eyes = {eyes[1], 14}, cans = 62, cans_y = 50}, hearts = {spread = 45, y = -165}, nose = 11 - HEAD_Y,
    hands = {
      write = {-36, -34, -3, -61}, think = {-36, -34, 24, -88}, peer = {-33, -33, 41, -92}, lowered = {-33, -33, 42, -46},
      gift = {-31, -40, 31, -40}, rest = {-27, -38, 27, -38}, cheeks = {-33, -82, 33, -82}, up = {-60, -96, 60, -96},
      wide = {-62, -88, 62, -88}, dangle = {-58, -70, 58, -70}, rub = {-27, -38, eyes[1] + 5, -113 + eyes[2]},
      cans = {-60, -119, 60, -119}, yawn = {-66, -104, 21, -84},
    },
  }
  char.fit.turns = true   -- earbuds go around with the head
  if s.ear_pos then char.fit.buds = {ear[1] + 2, ear[2] + 40} end   -- in the ear
  for k, v in pairs(s.fit or {}) do char.fit[k] = v end
  local fit = char.fit
  if fit.buds and not fit.buds.side and fit.ear_cans ~= false then fit.cans, fit.cans_y, fit.ear_cans = fit.buds[1] + 2, fit.buds[2] - 4, true end   -- headphones over the ears
  local out = fit.ear_cans and 14 or -2   -- on headphones, from outside
  char.hands.cans = {-fit.cans - out, -169 + fit.cans_y, fit.cans + out, -169 + fit.cans_y}
  for k, v in pairs(s.hands or {}) do char.hands[k] = v end

  char.feet, char.half = {27, -13, 21, 17}, 46
  function char.sole(p) return 27 - 8 * p.feet_drop, 13 * p.feet_drop end   -- under the right foot, like pose_bones
  char.tail = s.tail and function(D)   -- flat, only for clicks: the mesh is drawn with the rest
    local pts = s.tail({})
    for i = 1, #pts - 1 do
      local a, b = pts[i], pts[i + 1]
      D.line({a[1], -a[2], b[1], -b[2]}, nil, a[4] + b[4])
    end
    if s.tail_end then
      s.tail_end({slab = function(_, flat)
        local o = {}
        for i = 1, #flat, 2 do o[i], o[i + 1] = flat[i], -flat[i + 1] end
        D.shape(o)
      end}, {})
    end
  end

  function char.colors(D, skin)
    local fur, line = skin.fur, skin.line or D.mix(skin.fur, 0x2A1420FF, 0.62)
    local arms = skin.arms or fur
    local light = skin.light or D.mix(fur, 0xFFF3E0FF, 0.62)
    local plain = not finishes or not finishes.list[fur]
    return {skin = skin, fur = fur, head = skin.head or s.light_head and plain and D.mix(fur, light, 0.62) or fur, body = skin.body or fur,
      ears = skin.ears or s.dark_ears and D.mix(fur, 0x3A2030FF, 0.3) or s.accent_ears and skin.accent or fur, arms = arms, tail = skin.tail or fur,
      accent = skin.accent or fur,
      feet = skin.sock or skin.feet or s.accent_feet and skin.accent or fur, paw = skin.sock or arms, sock = skin.sock or line, light = light, belly = skin.belly or light,
      mask = skin.mask or D.mix(fur, 0x2A1420FF, 0.55), patch = skin.patch, visor = skin.visor, eye = skin.eye, brow = skin.brow or 0x2B1C1FFF,
      inner = skin.inner or D.mix(fur, 0xFFB3A7FF, 0.62), line = line, thumb = {skin.sock or arms, line, 2}}
  end

  -- Everything goes into one picture: shapes drawn in between are turned into its pixels too.
  -- A pixel is a whole number of the screen's, and so is where the picture starts
  local caught = {}
  local function start(D)
    local scale, gx, gy = D.place()
    local DPI = density()
    local up = max(1, floor(PIXEL * scale * DPI + 0.5))
    local px = up / DPI
    local w, h = math.ceil(char.width * scale / px), math.ceil(char.height * scale / px)
    local x0 = floor((gx - char.width / 2 * scale) * DPI + 0.5) / DPI
    local y0 = floor((gy + (char.ground - char.height) * scale) * DPI + 0.5) / DPI
    raster.up = min(up, max(1, floor(sqrt(4e6 / (w * h)))))   -- a huge one is stretched the rest of the way
    R.start(raster, D.ImGui, w, h, raster.up)
    D.catch(caught, x0, y0, 1 / px)
    return scale, x0, y0, px
  end
  local function finish(D, key, x0, y0, px)
    R.shapes(raster, D.ImGui, caught)
    D.catch(nil)
    local a, b, e, f, fetch = R.finish(raster, D.ImGui)
    local up = raster.up
    if e > a and f > b then D.picture(key, (e - a) * up, (f - b) * up, x0 + a * px, y0 + b * px, x0 + e * px, y0 + f * px, fetch) end
  end

  function char.draw(D, c, p, with_shadow, attach)
    local l = look(c)
    local hat = s.tuft ~= nil and (c.hat == true or c.hat == "ears")
    local which = hat and 2 or 0
    local model = l.models[which]
    if not model then model = build(l.c, hat); l.models[which] = model end
    local bones, root = pose_bones(p)

    local scale, x0, y0, px = start(D)
    local gx, gy = select(2, D.place())
    R.render(raster, D.ImGui, model, texture(l, p), l.tiles, bones, (gx - x0) / px, (gy - y0) / px, scale / px)
    if with_shadow then
      local k, pts = max(0.35, 1 + p.y / 90), {}
      for i = 0, 9 do local a = i / 10 * 2 * math.pi; pts[#pts + 1] = p.x + math.cos(a) * 60 * k; pts[#pts + 1] = 4 + math.sin(a) * 10 * k end
      D.shape(pts, D.alpha(0x000000FF, 0.28 * k))
    end

    local function at(spot, bone, turn, x, y, z, flat)
      local px, py, k = R.project(bone, x, y, z)
      local facing = flat and bone[11] or 1   -- things on the face narrow as it turns, then are gone
      if facing < 0.15 then return end
      D.push(); D.translate(px, py); D.rotate(turn); D.scale(k * min(1, facing), k); attach(spot); D.pop()
    end
    local lean = p.lean + p.over
    at("back", root, lean, 0, 0, 0)
    at("head_back", bones[2], lean + p.head_tilt, 0, 48, 0)   -- wig hair, and hats behind the head (fit.behind)

    R.shapes(raster, D.ImGui, caught)
    R.layer(raster, D.ImGui, 1)
    local head, tilt = bones[2], lean + p.head_tilt
    at("neck", root, lean, p.head_x * 0.5, 74, 22)
    at("eyes", head, tilt, 0, -eyes[2], eyes[3] or 48, true)
    at("head", head, tilt, 0, 48, 0)
    at("front", root, lean, 0, 0, 30)
    R.shapes(raster, D.ImGui, caught)
    R.layer(raster, D.ImGui, 2)   -- arms
    at("hand", root, lean, p.hand_rx, -p.hand_ry, reach(p.hand_rx, -p.hand_ry))
    finish(D, 1, x0, y0, px)
  end

  -- Anything else drawn by f, in the same pixels. key: 2, 3... for each one in a drawing
  function char.pixelate(D, key, f)
    local _, x0, y0, px = start(D)
    f()
    if caught.count == 0 then D.catch(nil) else finish(D, key, x0, y0, px) end
  end

  function char.hit(p, x, y)
    x, y = x - p.x, y - p.y
    local hx, hy = x - p.head_x, y + HEAD_Y - p.head_y
    if (hx / 66) ^ 2 + (hy / 54) ^ 2 <= 1 then return "head" end
    for q = -1, 1, 2 do
      local e = s.ear_hit or {ear[1] + 8, ear[2] - 24, 22, 28}
      if ((hx - q * e[1]) / e[3]) ^ 2 + ((hy - e[2]) / e[4]) ^ 2 <= 1 then return "head" end
    end
    if (x / 52) ^ 2 + ((y + 44) / 50) ^ 2 <= 1 then return "body" end
  end
  return char
end
