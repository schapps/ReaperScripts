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
--   fps              draw at most this often, for a choppy look; optional
--   hit(pose, x, y)  "head", "body", or nil when the point misses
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
}

return function(dir)
  local Finish = dofile(dir .. "Finish.lua")
  local Skins = dofile(dir .. "Skins.lua")(Finish)
  local function family(file)
    local build = dofile(dir .. "Characters/" .. file)
    return function(species)
      local animal = species:gsub("%.lua$", ""):gsub("^Plush", ""):gsub("^Gear", ""):gsub("^Punk", ""):lower()
      species = dofile(dir .. "Characters/" .. species)
      local own, special = Skins.of(file, animal)
      local skins = {}
      for _, s in ipairs(species.skins) do   -- the ones that come with it, then the special ones
        if s.special then table.move(own, 1, #own, #skins + 1, skins); own = {} end
        skins[#skins + 1] = s
      end
      for _, list in ipairs({SHOP_SKINS[file], special}) do table.move(list, 1, #list, #skins + 1, skins) end
      species.skins = skins

      local char = build(species)
      local draw = char.draw
      function char.draw(D, c, p, ...)   -- finishes work on the character, and on nothing else
        D.finish, Finish.shine = Finish, p.face_x + p.head_tilt * 2
        D.stand(p.x, p.y)
        draw(D, c, p, ...)
        D.finish = nil
      end
      return char
    end
  end
  local round, plush, gear = family("RoundBody.lua"), family("Plush.lua"), family("Gearhead.lua")
  local punk = family("Punk.lua")
  -- Being tried out: only in the right-click menu, and without the shop's skins
  local function polygon(species) return dofile(dir .. "Characters/Polygon.lua")(dofile(dir .. "Characters/" .. species), dir) end

  return {
    order = {"bear", "fox", "rabbit", "frog", "beaver", "shark", "cat", "dog", "otter", "redpanda", "penguin", "axolotl", "owl", "pig", "koala", "raccoon",
      "plush_bear", "plush_fox", "plush_rabbit", "plush_frog", "plush_beaver", "plush_shark", "plush_cat", "plush_dog", "plush_otter", "plush_redpanda", "plush_penguin", "plush_axolotl", "plush_owl", "plush_pig", "plush_koala", "plush_raccoon",
      "gear_bear", "gear_fox", "gear_rabbit", "gear_frog", "gear_beaver", "gear_shark", "gear_cat", "gear_dog", "gear_otter", "gear_redpanda", "gear_penguin", "gear_axolotl", "gear_owl", "gear_pig", "gear_koala", "gear_raccoon",
      "punk_bear", "punk_fox", "punk_rabbit", "punk_frog", "punk_beaver", "punk_shark", "punk_cat", "punk_dog", "punk_otter", "punk_redpanda", "punk_penguin", "punk_axolotl", "punk_owl", "punk_pig", "punk_koala", "punk_raccoon"},   -- in the menu
    free = {bear = true, plush_bear = true, gear_bear = true, punk_bear = true, poly_bear = true, poly_fox = true, poly_frog = true, poly_dog = true, poly_penguin = true, poly_axolotl = true},   -- the rest are in the shop
    trial = {"poly_bear", "poly_fox", "poly_frog", "poly_dog", "poly_penguin", "poly_axolotl"},
    price = 200,
    poly_bear = polygon("PolygonBear.lua"),
    poly_fox = polygon("PolygonFox.lua"),
    poly_frog = polygon("PolygonFrog.lua"),
    poly_dog = polygon("PolygonDog.lua"),
    poly_penguin = polygon("PolygonPenguin.lua"),
    poly_axolotl = polygon("PolygonAxolotl.lua"),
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
  }
end
