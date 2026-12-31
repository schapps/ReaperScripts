-- @noindex
-- Every character the user can pick, by id. Ids go in the save file, so never rename one.
--
-- A character owns everything about how it looks. Motion.lua only decides a pose (see
-- Motion.REST for what the numbers mean) and the character interprets it however suits its
-- style. To add one, return a table with:
--
--   name             display name
--   skins            color palettes to pick from, the default first. Each has an id (goes in
--                    the save file, so never rename one), a name, and whatever colors the
--                    character's style needs (0xRRGGBBAA). special = true marks an earned one
--   width, height    canvas size in units, with headroom for hops and stretched arms
--   ground           height of the ground line above the bottom of the canvas
--   face = {x, y}    middle of the face, for looking at the cursor
--   hearts           {spread, y}: where petting hearts start
--   nose             height of the nose, for boops
--   top              highest point at rest, for expressions and labels
--   family           name of the style, for grouping
--   fit              how accessories sit on it (see Accessories.lua); optional
--   hands            named hand positions, each {left x, left y, right x, right y}:
--                    rest, cheeks, up, wide, dangle, yawn, write, think, peer, lowered, gift,
--                    cans, rub
--   colors(D, skin)  every color worked out from a skin, handed back to draw as c. Includes
--                    thumb = {color, ink, ink width} for Props.thumb
--   draw(D, c, pose, with_shadow, attach)
--   pixelate(D, key, f)   draws what f does in the character's big pixels; optional
--   hit(pose, x, y)  "head", "body", or nil when the point misses
--   feet             {x, y, width, height}: the right foot sitting, an ellipse; the left mirrors it
--   half             half the width of the body, down where a tail comes out from behind it
--   tail(D, c, pose) draws only the tail, in the body's space; nil for none (see Tails.lua)
--   touch(pose, x, y)   what a click there pets: "nose", "ear_l", "ear_r", "belly", "foot_l",
--                    "foot_r", "tail", "head" or nil. Made here from hit, nose, feet, tail and
--                    fit.buds, which is where its ears are
--   has_tail()       whether there's a tail to click. Made here too
--   on_paw(pose, x, y)   whether that's on its right paw, for a high five. Made here too
--
-- Units: the ground between the feet is 0,0 and y gets more negative going up. Aim for
-- about 190 units tall sitting, so hops and sways look right.
--
-- draw must call attach(spot) at each of these spots, with the transform moved there, so
-- accessories land in the right place and layer: back, neck, eyes, head (the top), hand.
-- Also "front" without moving: after the body and legs, before the lowered arms, for things
-- it holds in front of itself.

-- The first skins sold in the shop, for every character; the rest are in Skins.lua. Buying one unlocks it for all of them, so
-- each family needs the same ids.
local SHOP_SKINS = {
  ["RoundBody.lua"] = {
    {id = "midnight", name = "Midnight", special = true, price = 150, fur = 0x5A63A0FF, accent = 0xE8C66AFF},
    {id = "candy", name = "Candy", special = true, price = 150, fur = 0xF2A7C3FF, light = 0xFFF0F0FF, inner = 0xFFD9E2FF, accent = 0x9ED6D2FF},
  },
  ["Plush.lua"] = {
    {id = "midnight", name = "Midnight", special = true, price = 150, fur = 0x545C94FF, light = 0xB9BEE6FF, pad = 0xE8C66AFF},
    {id = "candy", name = "Candy", special = true, price = 150, fur = 0xF2AFC8FF, light = 0xFFF0F4FF, pad = 0x9ED6D2FF},
  },
  ["Gearhead.lua"] = {
    {id = "midnight", name = "Midnight", special = true, price = 150, case = 0x3B4372FF, shade = 0x2A3056FF, accent = 0xF3C14BFF, glow = 0xFFE9A8FF},
    {id = "candy", name = "Candy", special = true, price = 150, case = 0xF4B3CBFF, shade = 0xD68BA8FF, accent = 0x8AD4CEFF, glow = 0xFFD9E8FF},
  },
  ["Punk.lua"] = {
    {id = "midnight", name = "Midnight", special = true, price = 150, b = 0x3A4390FF, h = 0xFFD23EFF, ac = 0xFFD23EFF, halo = 0xF6F1FFFF, tee = 0x8A7BE8FF},
    {id = "candy", name = "Candy", special = true, price = 150, b = 0xFF9CC8FF, h = 0x62E0D8FF, ac = 0x62E0D8FF, halo = 0xFFFFFFFF, tee = 0xFFF3A8FF},
  },
  ["Polygon.lua"] = {
    {id = "rainbow", name = "Rainbow", special = true, fur = 0xF0AA6CFF, light = 0xFFF4E4FF, line = 0x6A4660FF, inner = 0xFBDCD8FF, accent = 0xE8827FFF,
      ears = 0xE8827FFF, head = 0xF0AA6CFF, arms = 0xF3D37AFF, body = 0x96CB90FF, feet = 0x7DB5DFFF, tail = 0xA691D6FF},
    {id = "midnight", name = "Midnight", special = true, price = 150, fur = 0x5A63A0FF, accent = 0xE8C66AFF},
    {id = "candy", name = "Candy", special = true, price = 150, fur = 0xF2A7C3FF, light = 0xFFF0F0FF, inner = 0xFFD9E2FF, accent = 0x9ED6D2FF},
  },
}

local function around(x, y, cx, cy, a)
  x, y = x - cx, y - cy
  return cx + x * math.cos(a) + y * math.sin(a), cy + y * math.cos(a) - x * math.sin(a)
end

local function touch(char, hit, Tails, p, x, y)
  local part = hit(p, x, y)
  local ears = char.ears
  if not part and ears then   -- ears reach past the head on some
    local ex, ey = math.abs(x - p.x - p.head_x) - ears[1], y - p.y - p.head_y - char.nose + 58 - ears[2]
    if ex * ex + ey * ey < 17 ^ 2 then part = "head" end
  end
  local mid = char.nose - 12   -- about the middle of the head
  x, y = around(x, y, p.x, p.y, p.lean)   -- as if it sat up straight
  if part ~= "head" then
    local bx, by, f = x - p.x, y - p.y, char.feet
    if ((math.abs(bx) - f[1]) / f[3]) ^ 2 + ((by - f[2]) / f[4]) ^ 2 <= 1 then return bx < 0 and "foot_l" or "foot_r" end
    if Tails.hit(char, bx, by) then return "tail" end
  end
  if not part then return end
  x, y = around(x - p.x - p.head_x, y - p.y - p.head_y, 0, mid + 40, p.head_tilt)
  if ((x - p.face_x * 10) / 15) ^ 2 + ((y - char.nose - p.face_y * 7) / 11) ^ 2 <= 1 then return "nose" end
  if part == "body" then return "belly" end
  if ears then   -- the ear itself, or where it joins the head
    local side = x < 0 and -1 or 1
    local ex, ey = side * ears[1], mid - 46 + ears[2]
    local outside = (x / 54) ^ 2 + ((y - mid) / 46) ^ 2 > 1
    if (x - ex) ^ 2 + (y - ey) ^ 2 < 17 ^ 2 or outside and math.abs(x) > 10 and y < mid + (ears[2] > 5 and 30 or 0) then
      return side < 0 and "ear_l" or "ear_r"
    end
  end
  return "head"
end

return function(dir)
  local Finish = dofile(dir .. "Finish.lua")
  local Skins = dofile(dir .. "Skins.lua")(Finish)
  local Tails = dofile(dir .. "Tails.lua")
  local EmoteProps = dofile(dir .. "EmoteProps.lua")
  local function family(file)
    local build = dofile(dir .. "Characters/" .. file)
    return function(species)
      local animal = species:gsub("%.lua$", ""):gsub("^Plush", ""):gsub("^Gear", ""):gsub("^Punk", ""):gsub("^Polygon", ""):lower()
      species = dofile(dir .. "Characters/" .. species)
      local own, special = Skins.of(file, animal)
      local skins = {}
      for _, s in ipairs(species.skins) do   -- the ones that come with it, then the special ones
        if s.special then table.move(own, 1, #own, #skins + 1, skins); own = {} end
        skins[#skins + 1] = s
      end
      for _, list in ipairs({own, SHOP_SKINS[file], special}) do table.move(list, 1, #list, #skins + 1, skins) end
      species.skins = skins

      local char = build(species, dir, Finish)
      local draw = char.draw
      function char.draw(D, c, p, with_shadow, attach)   -- finishes work on the character, and on nothing else
        D.finish, Finish.shine = Finish, p.face_x + p.head_tilt * 2
        D.stand(p.x, p.y)
        if p.jets and p.jets > 0.02 then   -- blue thruster flames under the feet, behind the body
          local sx, sy = char.sole(p)
          sx, sy = sx * (1 + p.squash * 0.5), sy * (1 - p.squash)
          for q = -1, 1, 2 do
            local x, y = p.x + q * sx * math.cos(p.lean) - sy * math.sin(p.lean), p.y + sy * math.cos(p.lean) + q * sx * math.sin(p.lean)
            local len = math.min(52 * p.jets * (0.85 + 0.15 * math.sin(p.turn * 9 + q * 1.7)), 14 - y)   -- squashed against the ground near it
            local w = 9 + 4 * p.jets
            if len > 2 then D.ellipse(x, y + len * 0.5, w * 1.5, len * 0.55, D.alpha(0x4FB4FFFF, 0.22 * p.jets)) end
            D.blob({x - w, y, x - w * 0.7, y + len * 0.45, x, y + len, x + w * 0.7, y + len * 0.45, x + w, y, x, y - 3}, D.alpha(0x2F86E8FF, 0.85 * p.jets))
            D.blob({x - w * 0.6, y, x - w * 0.4, y + len * 0.35, x, y + len * 0.7, x + w * 0.4, y + len * 0.35, x + w * 0.6, y, x, y - 2}, D.alpha(0x8FDCFFFF, 0.95 * p.jets))
            D.blob({x - w * 0.28, y, x, y + len * 0.4, x + w * 0.28, y, x, y - 1}, D.alpha(0xFFFFFFFF, p.jets))
          end
        end
        draw(D, c, p, with_shadow, function(spot)
          attach(spot)
          if spot == "hand" then EmoteProps.hand(D, p, c) end
        end)
        D.finish = nil
        EmoteProps.scene(D, p, char)
      end
      local hit, buds = char.hit, char.fit.buds
      char.ears = buds and not buds.side and buds or animal == "axolotl" and {59, 27} or nil   -- gills count
      function char.touch(p, x, y) return touch(char, hit, Tails, p, x, y) end
      function char.has_tail() return Tails.of(char) and true or false end
      function char.on_paw(p, x, y)
        x, y = around(x, y, p.x, p.y, p.lean)
        return (x - p.x - p.hand_rx) ^ 2 + (y - p.y - p.hand_ry + 4) ^ 2 < 24 ^ 2
      end
      function char.hit(p, x, y)
        local on = char.touch(p, x, y)
        return on and ((on == "belly" or on == "tail" or on:find("^foot")) and "body" or "head")
      end
      return char
    end
  end
  local round, plush, gear = family("RoundBody.lua"), family("Plush.lua"), family("Gearhead.lua")
  local punk = family("Punk.lua")
  local polygon = family("Polygon.lua")

  return {
    order = {"bear", "fox", "rabbit", "frog", "beaver", "shark", "cat", "dog", "otter", "redpanda", "penguin", "axolotl", "owl", "pig", "koala", "raccoon", "turtle",
      "poly_bear", "poly_fox", "poly_rabbit", "poly_frog", "poly_beaver", "poly_shark", "poly_cat", "poly_dog", "poly_otter", "poly_redpanda", "poly_penguin", "poly_axolotl", "poly_owl", "poly_pig", "poly_koala", "poly_raccoon", "poly_turtle",
      "plush_bear", "plush_fox", "plush_rabbit", "plush_frog", "plush_beaver", "plush_shark", "plush_cat", "plush_dog", "plush_otter", "plush_redpanda", "plush_penguin", "plush_axolotl", "plush_owl", "plush_pig", "plush_koala", "plush_raccoon", "plush_turtle",
      "gear_bear", "gear_fox", "gear_rabbit", "gear_frog", "gear_beaver", "gear_shark", "gear_cat", "gear_dog", "gear_otter", "gear_redpanda", "gear_penguin", "gear_axolotl", "gear_owl", "gear_pig", "gear_koala", "gear_raccoon", "gear_turtle",
      "punk_bear", "punk_fox", "punk_rabbit", "punk_frog", "punk_beaver", "punk_shark", "punk_cat", "punk_dog", "punk_otter", "punk_redpanda", "punk_penguin", "punk_axolotl", "punk_owl", "punk_pig", "punk_koala", "punk_raccoon", "punk_turtle"},   -- in the menu
    free = {bear = true, plush_bear = true, gear_bear = true, punk_bear = true, poly_bear = true},   -- the rest are in the shop
    price = 200,
    bear = round("Bear.lua"),
    fox = round("Fox.lua"),
    rabbit = round("Rabbit.lua"),
    frog = round("Frog.lua"),
    beaver = round("Beaver.lua"),
    shark = round("Shark.lua"),
    cat = round("Cat.lua"),
    dog = round("Dog.lua"),
    otter = round("Otter.lua"),
    redpanda = round("RedPanda.lua"),
    penguin = round("Penguin.lua"),
    axolotl = round("Axolotl.lua"),
    owl = round("Owl.lua"),
    pig = round("Pig.lua"),
    koala = round("Koala.lua"),
    raccoon = round("Raccoon.lua"),
    turtle = round("Turtle.lua"),
    plush_bear = plush("PlushBear.lua"),
    plush_fox = plush("PlushFox.lua"),
    plush_rabbit = plush("PlushRabbit.lua"),
    plush_frog = plush("PlushFrog.lua"),
    plush_beaver = plush("PlushBeaver.lua"),
    plush_shark = plush("PlushShark.lua"),
    plush_cat = plush("PlushCat.lua"),
    plush_dog = plush("PlushDog.lua"),
    plush_otter = plush("PlushOtter.lua"),
    plush_redpanda = plush("PlushRedPanda.lua"),
    plush_penguin = plush("PlushPenguin.lua"),
    plush_axolotl = plush("PlushAxolotl.lua"),
    plush_owl = plush("PlushOwl.lua"),
    plush_pig = plush("PlushPig.lua"),
    plush_koala = plush("PlushKoala.lua"),
    plush_raccoon = plush("PlushRaccoon.lua"),
    plush_turtle = plush("PlushTurtle.lua"),
    gear_bear = gear("GearBear.lua"),
    gear_fox = gear("GearFox.lua"),
    gear_rabbit = gear("GearRabbit.lua"),
    gear_frog = gear("GearFrog.lua"),
    gear_beaver = gear("GearBeaver.lua"),
    gear_shark = gear("GearShark.lua"),
    gear_cat = gear("GearCat.lua"),
    gear_dog = gear("GearDog.lua"),
    gear_otter = gear("GearOtter.lua"),
    gear_redpanda = gear("GearRedPanda.lua"),
    gear_penguin = gear("GearPenguin.lua"),
    gear_axolotl = gear("GearAxolotl.lua"),
    gear_owl = gear("GearOwl.lua"),
    gear_pig = gear("GearPig.lua"),
    gear_koala = gear("GearKoala.lua"),
    gear_raccoon = gear("GearRaccoon.lua"),
    gear_turtle = gear("GearTurtle.lua"),
    punk_bear = punk("PunkBear.lua"),
    punk_fox = punk("PunkFox.lua"),
    punk_rabbit = punk("PunkRabbit.lua"),
    punk_frog = punk("PunkFrog.lua"),
    punk_beaver = punk("PunkBeaver.lua"),
    punk_shark = punk("PunkShark.lua"),
    punk_cat = punk("PunkCat.lua"),
    punk_dog = punk("PunkDog.lua"),
    punk_otter = punk("PunkOtter.lua"),
    punk_redpanda = punk("PunkRedPanda.lua"),
    punk_penguin = punk("PunkPenguin.lua"),
    punk_axolotl = punk("PunkAxolotl.lua"),
    punk_owl = punk("PunkOwl.lua"),
    punk_pig = punk("PunkPig.lua"),
    punk_koala = punk("PunkKoala.lua"),
    punk_raccoon = punk("PunkRaccoon.lua"),
    punk_turtle = punk("PunkTurtle.lua"),
    poly_bear = polygon("PolygonBear.lua"),
    poly_fox = polygon("PolygonFox.lua"),
    poly_rabbit = polygon("PolygonRabbit.lua"),
    poly_frog = polygon("PolygonFrog.lua"),
    poly_beaver = polygon("PolygonBeaver.lua"),
    poly_shark = polygon("PolygonShark.lua"),
    poly_cat = polygon("PolygonCat.lua"),
    poly_dog = polygon("PolygonDog.lua"),
    poly_otter = polygon("PolygonOtter.lua"),
    poly_redpanda = polygon("PolygonRedPanda.lua"),
    poly_penguin = polygon("PolygonPenguin.lua"),
    poly_axolotl = polygon("PolygonAxolotl.lua"),
    poly_owl = polygon("PolygonOwl.lua"),
    poly_pig = polygon("PolygonPig.lua"),
    poly_koala = polygon("PolygonKoala.lua"),
    poly_raccoon = polygon("PolygonRaccoon.lua"),
    poly_turtle = polygon("PolygonTurtle.lua"),
  }
end
