-- Draws a check sheet for one ReaBuddy character without REAPER: runs the real Motion and
-- character code against a stand-in for ImGui that writes SVG. Use it through ./sheet.
-- Usage: lua sheet.lua <repo>/ReaBuddy/Lib/ <character id> <out.html>

local lib, id, out_path = arg[1], arg[2], arg[3]

-- Stand-ins ------------------------------------------------------------------
reaper = {new_array = function(n)
  local a = {}
  a.copy = function(t) for i = 1, n do a[i] = t[i] end end
  a.n = n
  return a
end}

local svg, box, calls, points
local function color(c) return ("#%06x"):format(c >> 8), (c & 255) / 255 end
local function grow(x, y, r)
  box[1], box[2] = math.min(box[1], x - r), math.min(box[2], y - r)
  box[3], box[4] = math.max(box[3], x + r), math.max(box[4], y + r)
end
local function pts(a, r)
  local t = {}
  for i = 1, a.n, 2 do
    assert(a[i] == a[i] and math.abs(a[i]) < 1e6, "bad number in a shape")
    grow(a[i], a[i + 1], r or 0)
    t[#t + 1] = ("%.2f,%.2f"):format(a[i], a[i + 1])
  end
  points = points + a.n // 2
  return table.concat(t, " ")
end
local function add(s, ...) calls = calls + 1; svg[#svg + 1] = s:format(...) end
local function fill(_, a, c) local h, o = color(c); add('<polygon points="%s" fill="%s" opacity="%.3f"/>', pts(a), h, o) end
local ImGui = {
  DrawFlags_Closed = 1,
  DrawList_AddConcavePolyFilled = fill, DrawList_AddConvexPolyFilled = fill,
  DrawList_AddPolyline = function(_, a, c, flags, w)
    local h, o = color(c)
    add('<%s points="%s" fill="none" stroke="%s" stroke-opacity="%.3f" stroke-width="%.2f"/>', flags == 1 and "polygon" or "polyline", pts(a, w / 2), h, o, w)
  end,
  DrawList_AddBezierCubic = function(_, x0, y0, x1, y1, x2, y2, x3, y3, c, w)
    local h, o = color(c); grow(x0, y0, w / 2); grow(x3, y3, w / 2)
    add('<path d="M%.2f,%.2f C%.2f,%.2f %.2f,%.2f %.2f,%.2f" fill="none" stroke="%s" stroke-opacity="%.3f" stroke-width="%.2f"/>', x0, y0, x1, y1, x2, y2, x3, y3, h, o, w)
  end,
}

local D = dofile(lib .. "Draw.lua")(ImGui)
local Characters = dofile(lib .. "Characters.lua")(lib)
for i = #Characters.order, 1, -1 do   -- only REAPER can draw these: see gallery
  if Characters[Characters.order[i]].family == "Polygons" then table.remove(Characters.order, i) end
end
assert(not id:match("^poly_"), "Polygons can only be drawn in REAPER: use DevTools/ReaBuddy/gallery")
local Motion = dofile(lib .. "Motion.lua")
local Props = dofile(lib .. "Props.lua")
Motion.EASEL, Motion.ITEM, Motion.GLASS, Motion.FLAG = Props.EASEL, Props.ITEM, Props.GLASS, Props.FLAG   -- for the paws to line up with
local Accessories = dofile(lib .. "Accessories.lua")
local Expressions = dofile(lib .. "Expressions.lua")
local dressed = id:match("^skins_(.+)")   -- an animal
local lineup = dressed or id == "finishes" or id == "timer" or id == "props" or id == "lineup" or id == "outfits" or id == "buds" or id == "held" or id == "items" or id == "colors" or id == "expressions" or id == "working" or id == "resting" or id == "petting" or id == "swipe" or id == "five" or id == "emote"
local char = assert(Characters[lineup and Characters.order[1] or id], "no character called " .. id)

-- Poses ----------------------------------------------------------------------
-- secs: how long to let it settle; clip/hold: freeze a clip partway; i: what's going on
local POSES = {
  {"Rest", secs = 2, still = true}, {"Blink", secs = 2, blink = true},
  {"Looks left", secs = 2, i = {mouse_x = -300, mouse_y = 40}}, {"Looks up right", secs = 2, i = {mouse_x = 250, mouse_y = -200}},
  {"Petted", secs = 1.2, pet = true}, {"Sleepy", secs = 3, i = {sleepy = 0.9}, still = true},
  {"Yawn", clip = "yawn", hold = 0.5}, {"Startled", clip = "startle", hold = 0.5},
  {"Perks up", secs = 1, perk = true}, {"Loud playback", secs = 3.2, i = {playing = true, db = -8}},
  {"Twirl", clip = "twirl", hold = 0.12}, {"Cheer", clip = "cheer", hold = 0.25},
  {"Land", clip = "land", hold = 0.1}, {"Picked up", secs = 1.5, i = {dragging = true}},
  {"Swung", secs = 1.5, i = {dragging = true, drag_vx = 900}}, {"Notes", secs = 2.4, i = {activity = "notes"}},
  {"Notes, thinking", secs = 4.4, i = {activity = "notes"}}, {"Magnifying glass", secs = 2.2, i = {activity = "search"}},
  {"Thumbs up", clip = "thumbs", hold = 0.5}, {"Nod", clip = "nod", hold = 0.5}, {"Render: watching", secs = 2, i = {activity = "await"}},
  {"Proud 12%", clip = "proud", hold = 0.12}, {"Proud 25%", clip = "proud", hold = 0.25}, {"Proud 90%", clip = "proud", hold = 0.9},
  {"Recording", secs = 2, i = {recording = true}}, {"Putting them on", secs = 0.2, i = {recording = true}}, {"Taking them off", secs = 2.3, i = {recording = true}, stop = 2},
  {"Clap, together", clip = "clap", hold = 0.38}, {"Clap, apart", clip = "clap", hold = 0.45}, {"Taking out the keyboard", secs = 0.3, i = {activity = "focus"}}, {"Focused", secs = 3, i = {activity = "focus"}}, {"Mashing", secs = 3.05, i = {activity = "focus", edited = true}},
  {"Asleep", secs = 4, i = {asleep = true}, still = true}, {"Stretch", clip = "stretch", hold = 0.36}, {"Stretch, other side", clip = "stretch", hold = 0.58},
  {"Pajamas", secs = 2, i = {sleepy = 0.55, cap = true}}, {"Rubs an eye", clip = "rub", hold = 0.5, i = {sleepy = 0.55, cap = true}},
  {"Nods off", clip = "nodoff", hold = 0.62, i = {sleepy = 0.85, cap = true}}, {"Catches itself", clip = "nodoff", hold = 0.72, i = {sleepy = 0.85, cap = true}}, {"Wide awake, honest", clip = "nodoff", hold = 0.82, i = {sleepy = 0.85, cap = true}},
  {"Sleepy dance", clip = "proud", hold = 0.12, i = {sleepy = 0.85, cap = true}}, {"Tucked in", secs = 3, i = {tuck = true}},
  {"Glass lowered", secs = 11, i = {activity = "search"}}, {"Present", secs = 2, i = {activity = "gift"}},
  {"Round starts", clip = "flip", hold = 0.5, i = {glass = {sand = 0}}}, {"Focus", secs = 2, i = {glass = {sand = 0.5}}},
  {"Paused", secs = 2, i = {glass = {sand = 0.3, paused = true}}}, {"On a break", secs = 2, i = {glass = {sand = 0.7, calm = true}}},
  {"Flag up", clip = "plant", hold = 0.35, plant = {"marker"}}, {"Planted", clip = "plant", hold = 0.6, plant = {"marker"}},
  {"Region", clip = "plant", hold = 0.6, plant = {"region"}}, {"Three flags", secs = 2.4, plant = {"marker", "region", "marker"}},
  {"Box", secs = 2, i = {activity = "box"}}, {"Painting", secs = 4.4, i = {activity = "paint"}}, {"Snipping", secs = 2.2, i = {activity = "split"}},
}
for _, e in ipairs(Motion.EMOTES or {}) do
  for _, h in ipairs(e.check or {0.3, 0.6}) do POSES[#POSES + 1] = {e.name .. (" %.0f%%"):format(h * 100), clip = e.id, hold = h} end
end

local problems = {}
local function draw(pose_def, skin, accessories, show, at)
  math.randomseed(7)
  local b = Motion.new(char)
  b.next_twitch, b.next_yawn = 1e9, 1e9
  if not pose_def.blink then b.next_blink = 1e9 end
  local i = {}
  for k, v in pairs(pose_def.i or {}) do i[k] = v end
  i.holding, i.turning = (accessories or {}).hand ~= nil, Accessories.turns(accessories or {})
  for _, kind in ipairs(pose_def.plant or {}) do b:plant(kind) end
  if pose_def.clip then b.hold = pose_def.hold; b:play(pose_def.clip) end
  local pose
  local secs = pose_def.secs or math.max(1.6, Motion.length(pose_def.clip) * (pose_def.hold or 0) + 0.4)
  for s = 1, math.floor(secs * 30) do
    b.next_look = 1e9
    if i.db and i.db > -14 then b.startle_cool = 5 end
    if s > (pose_def.stop or 1e9) * 30 then i.recording = false end
    if pose_def.pet == true then b:petted() elseif s == 1 then for _ = 1, pose_def.pet and (pose_def.times or 1) or 0 do b:petted(pose_def.pet) end end
    if pose_def.perk then b.perk = 1 end
    if pose_def.blink then b.blink_t = 0 end
    pose = b:update(1 / 30, i)
  end
  local c = char.colors(D, skin)
  c.hat = Accessories.hides_hair(accessories or {}, pose)
  svg, box, calls, points = {}, {1e9, 1e9, -1e9, -1e9}, 0, 0
  D.begin(1)
  char.draw(D, c, pose, not i.dragging, function(spot)
    if b.prop then Props.draw(D, b.prop, spot, pose, c) end
    Props.thumb(D, spot, pose, c)
    Props.blanket(D, spot, pose, char)
    Accessories.draw(D, accessories or {}, spot, pose, char, c)
  end)
  Props.scene(D, pose, b.flags, c)
  if show then
    local e = Expressions.new()
    if show == "dots" or show == "zzz" then e:update(0, show); e:update(at or 1.3, show) else e:show(show); e:update(at or 0.6) end
    e:draw(D, char, pose, c, Accessories.over_head(accessories or {}, pose))
  end
  local w2, top, bottom = char.width / 2, char.ground - char.height, char.ground
  local over = {}
  if box[1] < -w2 then over[#over + 1] = ("left %.0f"):format(-w2 - box[1]) end
  if box[3] > w2 then over[#over + 1] = ("right %.0f"):format(box[3] - w2) end
  if box[2] < top then over[#over + 1] = ("top %.0f"):format(top - box[2]) end
  if box[4] > bottom then over[#over + 1] = ("bottom %.0f"):format(box[4] - bottom) end
  if #over > 0 then problems[#problems + 1] = (lineup and char.name .. ", " or "") .. pose_def[1] .. " leaves the canvas: " .. table.concat(over, ", ") end
  return table.concat(svg), calls, points
end

-- Sheet ----------------------------------------------------------------------
local html = {'<meta charset="utf-8"><style>body{margin:0;width:1500px;background:#464a50;font:15px Verdana;color:#eee}figure{display:inline-block;margin:0;width:250px;text-align:center}figcaption{height:26px}svg{display:block;margin:auto;overflow:hidden}h2{font-size:17px;margin:14px 20px 4px}</style>'}
local function put(title, body, scale)
  local w, h = char.width, char.height
  html[#html + 1] = ('<figure style="width:%gpx"><svg width="%g" height="%g" viewBox="%g %g %g %g">%s</svg><figcaption>%s</figcaption></figure>'):format(
    math.max(250 * scale, 90), w * scale, h * scale, -w / 2, char.ground - h, w, h, body, title)
end
if id == "outfits" then   -- everyone, wearing things
  local OUTFITS = {
    {head = "beanie", eyes = "round_glasses", neck = "scarf"}, {head = "crown", neck = "medal", back = "cape"},
    {head = "party", eyes = "hearts", neck = "bowtie"}, {head = "cans", eyes = "shades"},
    {head = "flower", back = "wings"}, {head = "windscreen", eyes = "round_glasses"},
    {head = "horns", neck = "spikes", back = "devil_wings"}, {head = "halo", eyes = "stars", back = "wings"},
    {eyes = "pixel_shades", neck = "bandana", back = "butterfly"},
    {head = "horns", back = "devil_wings", pose = 12}, {head = "halo", back = "butterfly", pose = 12},
    {head = "halo", eyes = "stars", pose = 25},
    {head = "wizard", neck = "pearls", hand = "wand"}, {head = "propeller", eyes = "glasses_3d", back = "key"},
    {head = "frog_hat", neck = "bell", hand = "tea"}, {head = "pirate", eyes = "patch", hand = "saber"},
    {head = "cowboy", neck = "necktie", back = "guitar"}, {head = "chef", eyes = "monocle", hand = "mug"},
    {head = "sprout", neck = "lei", back = "balloons"}, {head = "beret", eyes = "vu_glasses", neck = "cable"},
    {head = "cone", neck = "pass", back = "backpack", hand = "boom"}, {eyes = "goggles", back = "jetpack", pose = 12},
    {head = "miner", eyes = "sleep_mask", back = "gold_reels"}, {head = "gold_cans", neck = "gold_floppy", hand = "cake"},
    {head = "gold_crown", eyes = "gold_shades", neck = "gold_paw", back = "gold_wings", hand = "gold_glove"}, {head = "gold_crown", neck = "gold_bowtie", back = "gold_flag", hand = "gold_hourglass", pose = 12},
    {head = "boppers", neck = "locket", back = "cupid", hand = "roses"}, {head = "leprechaun", eyes = "clover_glasses", neck = "clover_beads", back = "rainbow", hand = "pot_of_gold"},
    {head = "bunny_ears", hand = "egg_basket"}, {head = "star_hat", back = "fireworks", hand = "sparkler"},
    {head = "witch", eyes = "bat_glasses", neck = "candy_corn", hand = "candy_pail"}, {head = "pumpkin", back = "ghost", hand = "lantern"},
    {head = "turkey", neck = "leaves", back = "turkey_tail", hand = "pie"}, {head = "santa", eyes = "snow_glasses", back = "sack", hand = "candy_cane"},
    {head = "antlers", neck = "lights", hand = "gingerbread"}, {head = "bunny_ears", back = "sack", hand = "dreidel", pose = 12},
    {head = "cap", eyes = "round_glasses", neck = "necktie"}, {head = "side_cap", eyes = "shades", neck = "cable", pose = 12},
    {head = "earbuds", neck = "bowtie"},
    {head = "sneak_band", eyes = "tech_focus", neck = "memory_card", back = "big_sword", hand = "frost_axe"},
    {head = "straw_hat", neck = "desert_scarf", back = "glow_bow", hand = "katana"},
    {head = "siren_helmet", eyes = "thief_mask", back = "singing_blob", hand = "monkey_net"},
    {head = "tricorne", back = "save_crystal", hand = "chain_blades"}, {head = "race_helmet", back = "cargo_pack", hand = "gamepad"},
    {head = "sneak_band", back = "cargo_pack", hand = "wrench", pose = 12}, {eyes = "thief_mask", neck = "desert_scarf", hand = "potion", pose = 12},
  }
  for _, cid in ipairs(Characters.order) do
    char = Characters[cid]
    for k, o in ipairs(OUTFITS) do put(k == 1 and char.name or "", (draw(POSES[o.pose or k == 5 and 12 or 1], char.skins[1], o)), 1) end
  end
  local f = assert(io.open(out_path, "w")); f:write(table.concat(html)); f:close()
  for _, p in ipairs(problems) do print("  ! " .. p) end
  return
end
if id == "finishes" then   -- everyone, moving about in the skins that aren't flat colors
  local TRY = {{5, "gold"}, {3, "chrome"}, {4, "galaxy"}, {15, "holo"}, {12, "patchwork"}, {6, "sunset"}, {32, "cow"}, {33, "rosegold"}, {16, "aurora"}, {2, false}}   -- false: the last of its own
  if os.getenv("SKIN") then TRY = {{1, os.getenv("SKIN")}, {12, os.getenv("SKIN")}} end   -- SKIN=<id>: just that one, resting and cheering
  for n, cid in ipairs(Characters.order) do
    char = Characters[cid]
    html[#html + 1] = "<div>"
    for _, t in ipairs(TRY) do
      local skin
      for _, s in ipairs(char.skins) do if s.id == t[2] or not t[2] and not s.special then skin = s end end
      put(skin.name .. ", " .. POSES[t[1]][1]:lower(), (draw(POSES[t[1]], skin)), 0.58)
    end
    html[#html + 1] = "</div>"
  end
  local f = assert(io.open(out_path, "w")); f:write(table.concat(html)); f:close()
  for _, p in ipairs(problems) do print("  ! " .. p) end
  return
end
if dressed then   -- one animal in all its skins, in every style
  local most = {0, 0}
  for _, style in ipairs({"", "plush_", "gear_", "punk_"}) do
    char = assert(Characters[style .. dressed], "no animal called " .. dressed)
    html[#html + 1] = "<div>"
    for _, s in ipairs(char.skins) do
      local body, n, k = draw(POSES[1], s)
      put(s.name, body, 0.65)
      if k > most[1] then most = {k, n, char.name .. ", " .. s.name} end
    end
    html[#html + 1] = "</div>"
  end
  local f = assert(io.open(out_path, "w")); f:write(table.concat(html)); f:close()
  print(("%s: at most %d points in %d calls (%s)"):format(dressed, most[1], most[2], most[3]))
  return
end
if id == "held" then   -- everyone, doing things with something in the paw
  local pose = {}
  for _, p in ipairs(POSES) do pose[p[1]] = p end
  for n, cid in ipairs(Characters.order) do
    char = Characters[cid]
    for k, o in ipairs({{"Rest", "mug"}, {"Rest", "saber"}, {"Loud playback", "sticks"}, {"Cheer", "boom"}, {"Picked up", "tea"}, {"Recording", "recorder"}, {"Petted", "wand"}, {"Notes", "shoe"}, {"Asleep", "cake"}, {"Disco 18%", "wand"}}) do
      put(k == 1 and char.name or o[1], (draw(pose[o[1]], char.skins[1], {hand = o[2]})), 0.6)
    end
  end
  local f = assert(io.open(out_path, "w")); f:write(table.concat(html)); f:close()
  for _, p in ipairs(problems) do print("  ! " .. p) end
  return
end
if id == "colors" then   -- the accessories that come in several, in each of them
  char = Characters.bear
  for _, a in ipairs(Accessories.list) do
    if a.colors then
      html[#html + 1] = '<div style="white-space:nowrap">'
      for _, c in ipairs(a.colors) do
        local wid = Accessories.dyed(a.id, c.id)
        svg, box, calls, points = {}, {1e9, 1e9, -1e9, -1e9}, 0, 0
        D.begin(1)
        Accessories.icon(D, Accessories.by_id[wid], Motion.REST)
        html[#html + 1] = ('<figure style="width:100px"><svg width="100" height="100" viewBox="-60 -46 120 92">%s</svg><figcaption>%s</figcaption></figure>'):format(table.concat(svg), c.name)
        put(a.name, (draw(POSES[1], char.skins[1], {[a.slot] = wid})), 0.55)
      end
      html[#html + 1] = "</div>"
    end
  end
  local f = assert(io.open(out_path, "w")); f:write(table.concat(html)); f:close()
  for _, p in ipairs(problems) do print("  ! " .. p) end
  return
end
if id == "items" then   -- every accessory by itself and on one of each style, at rest and in the air
  local MODELS = {"bear", "plush_cat", "gear_bear", "punk_dog"}
  for _, a in ipairs(Accessories.list) do
    if os.getenv("GROUP") and a.group ~= os.getenv("GROUP") or os.getenv("ONLY") and a.id ~= os.getenv("ONLY") then goto next end   -- GROUP="Game night" or ONLY=<id>
    html[#html + 1] = '<div style="white-space:nowrap">'
    svg, box, calls, points = {}, {1e9, 1e9, -1e9, -1e9}, 0, 0
    D.begin(1)
    Accessories.icon(D, a, Motion.REST)
    html[#html + 1] = ('<figure style="width:200px"><svg width="200" height="200" viewBox="-60 -46 120 92">%s</svg><figcaption>%s (%d calls)%s</figcaption></figure>'):format(
      table.concat(svg), a.name, calls, (box[1] < -58 or box[3] > 58 or box[2] < -46 or box[4] > 46) and " TOO BIG" or "")
    local before = #problems
    for _, cid in ipairs(os.getenv("ALL") and Characters.order or MODELS) do   -- ALL=1 to try it on everyone
      char = Characters[cid]
      put("", (draw(POSES[1], char.skins[1], {[a.slot] = a.id})), 0.85)
      if os.getenv("ALL") then put("", (draw(POSES[12], char.skins[1], {[a.slot] = a.id})), 0.85) end
    end
    if not os.getenv("ALL") then put("", (draw(POSES[12], char.skins[1], {[a.slot] = a.id})), 0.85) end
    for k = before + 1, #problems do problems[k] = a.name .. ": " .. problems[k] end
    html[#html + 1] = "</div>"
    ::next::
  end
  local f = assert(io.open(out_path, "w")); f:write(table.concat(html)); f:close()
  for _, p in ipairs(problems) do print("  ! " .. p) end
  return
end
if id == "buds" then   -- everyone in earbuds, looking about and with the ears moving
  html[#html + 1] = "<div>"
  for _, cid in ipairs(Characters.order) do
    char = Characters[cid]
    if os.getenv("HEADS") then   -- close up, at rest and looking left
      for _, k in ipairs({1, 3}) do
        local y0 = char.top - 30
        html[#html + 1] = ('<figure style="width:185px"><svg width="180" height="150" viewBox="-96 %g 192 160">%s</svg><figcaption>%s</figcaption></figure>'):format(
          y0, (draw(POSES[k], char.skins[1], {head = os.getenv("ITEM") or "earbuds"})), k == 1 and char.name or "")
      end
    else for _, k in ipairs({1, 3, 8, 15}) do put(k == 1 and char.name or "", (draw(POSES[k], char.skins[1], {head = os.getenv("ITEM") or "earbuds"})), 0.5) end end
  end
  html[#html + 1] = "</div>"
  local f = assert(io.open(out_path, "w")); f:write(table.concat(html)); f:close()
  for _, p in ipairs(problems) do print("  ! " .. p) end
  return
end
if id == "expressions" then   -- everyone, with every graphic over their head
  local HAT = {head = "beanie"}
  for _, cid in ipairs(Characters.order) do
    char = Characters[cid]
    for k, e in ipairs(Expressions.IDS) do put(k == 1 and char.name or e, (draw(POSES[1], char.skins[1], nil, e, e == "sparkles" and 0.9 or nil)), 0.6) end
    put("with a hat", (draw(POSES[1], char.skins[1], HAT, "star")), 0.6)
  end
  local f = assert(io.open(out_path, "w")); f:write(table.concat(html)); f:close()
  for _, p in ipairs(problems) do print("  ! " .. p) end
  return
end
if id == "timer" then   -- everyone, with the hourglass and flags
  local pose = {}
  for _, p in ipairs(POSES) do pose[p[1]] = p end
  for _, cid in ipairs(Characters.order) do
    char = Characters[cid]
    for k, o in ipairs({{"Round starts"}, {"Focus"}, {"Focus", {back = "wings", hand = "mug"}}, {"Paused"}, {"On a break", nil}, {"Flag up"}, {"Planted"}, {"Region"}, {"Three flags"}, {"Three flags", {back = "cape", hand = "boom"}}}) do
      put(k == 1 and char.name or o[1], (draw(pose[o[1]], char.skins[1], o[2])), 0.6)
    end
  end
  local f = assert(io.open(out_path, "w")); f:write(table.concat(html)); f:close()
  for _, p in ipairs(problems) do print("  ! " .. p) end
  return
end
if id == "props" then   -- everyone, with the props that go with a tool
  for _, cid in ipairs(Characters.order) do
    char = Characters[cid]
    for k, o in ipairs({{"box", 1.9}, {"box", 1.1}, {"box", 3}, {"paint", 2.4}, {"paint", 4.4}, {"paint", 7}, {"split", 1.1}, {"split", 2.2}, {"split", 3.3}, {"split", 6}}) do
      put(k == 1 and char.name or o[1], (draw({o[1], secs = o[2], i = {activity = o[1]}}, char.skins[1])), 0.6)
    end
  end
  local f = assert(io.open(out_path, "w")); f:write(table.concat(html)); f:close()
  for _, p in ipairs(problems) do print("  ! " .. p) end
  return
end
if id == "working" or id == "resting" then   -- everyone, recording and editing, or winding down
  local pose = {}
  for _, p in ipairs(POSES) do pose[p[1]] = p end
  local HAT, FLOWER = {head = "crown", eyes = "shades"}, {head = "flower", neck = "scarf"}
  for _, cid in ipairs(Characters.order) do
    char = Characters[cid]
    if os.getenv("CHAR") and not cid:find(os.getenv("CHAR")) then goto skip end   -- CHAR=bear: those with it in their id
    for k, o in ipairs(id == "resting" and {{"Asleep", nil, "zzz"}, {"Stretch"}, {"Stretch, other side", nil, "tea"}, {"Pajamas", HAT}, {"Rubs an eye"}, {"Nods off", nil, "zzz"}, {"Catches itself", nil, "surprise"}, {"Wide awake, honest"}, {"Sleepy dance"}, {"Tucked in", nil, "zzz"}} or {{"Recording"}, {"Recording", HAT}, {"Recording", FLOWER}, {"Putting them on"}, {"Taking them off", HAT}, {"Clap, together"}, {"Clap, apart"}, {"Taking out the keyboard"}, {"Focused"}, {"Mashing"}, {"Focused", nil, "sweat"}}) do
      put(k == 1 and char.name or o[1], (draw(pose[o[1]], char.skins[1], o[2], o[3])), 0.6)
    end
    ::skip::
  end
  local f = assert(io.open(out_path, "w")); f:write(table.concat(html)); f:close()
  for _, p in ipairs(problems) do print("  ! " .. p) end
  return
end
if id == "petting" then   -- everyone, petted in each place. On the first: what's a nose (red), ear (blue), belly (green), foot (purple), tail (cyan) or head (yellow)
  local COLOR = {nose = "#f33", ear_l = "#39f", ear_r = "#06c", belly = "#3c3", head = "#fd3", foot_l = "#f0f", foot_r = "#a0f", tail = "#0ff"}
  for _, cid in ipairs(Characters.order) do if not os.getenv("ONLY") or cid:gsub("^%l+_", "") == os.getenv("ONLY") then   -- ONLY=<animal>
    char = Characters[cid]
    local body = draw(POSES[1], char.skins[1])
    local pose, dots = Motion.new(char).pose, {}
    for x = -120, 120, 5 do for y = -250, 15, 5 do
      local on = char.touch(pose, x, y)
      if on then dots[#dots + 1] = ('<circle cx="%d" cy="%d" r="1.6" fill="%s"/>'):format(x, y, COLOR[on]) end
    end end
    put(char.name, body .. table.concat(dots), 0.6)
    for _, p in ipairs({{"head", 0.9}, {"belly", 0.5}, {"belly", 0.72, 5}, {"ear_l", 0.8}, {"ear_r", 0.9}, {"nose", 0.14}, {"nose", 0.5}, {"nose", 1.25},
        {"foot_l", 0.8}, {"foot_r", 0.8}, {"foot_r", 0.6, 4}, {"tail", 0.35}, {"tail", 0.6, 4}, {"tail", 0.75, 4}}) do
      if p[1] ~= "tail" or char.has_tail() then put(p[1], (draw({p[1], secs = p[2], pet = p[1], times = p[3]}, char.skins[1])), 0.6) end
    end
  end end
  local f = assert(io.open(out_path, "w")); f:write(table.concat(html)); f:close()
  for _, p in ipairs(problems) do print("  ! " .. p) end
  return
end
if id == "swipe" then   -- everyone, going for the cursor (the dot): getting ready, then batting at it
  for _, cid in ipairs(Characters.order) do
    char = Characters[cid]
    for _, p in ipairs({{"Ready", 0.2, 110, 20}, {"Swipe", 0.37, 110, 20}, {"Swipe, high", 0.37, 110, -70}, {"Swipe, low", 0.37, 90, 100}, {"Left, ready", 0.2, -110, 0}, {"Left", 0.37, -110, 0}, {"Pleased", 0.9, 110, 20}}) do
      local dot = ('<circle cx="%d" cy="%d" r="4" fill="#f33"/>'):format(char.face[1] + p[3], char.face[2] + p[4])
      put(char.name .. ": " .. p[1], draw({p[1], clip = "swipe", hold = p[2], i = {mouse_x = p[3], mouse_y = p[4]}}, char.skins[1]) .. dot, 0.6)
    end
  end
  local f = assert(io.open(out_path, "w")); f:write(table.concat(html)); f:close()
  for _, p in ipairs(problems) do print("  ! " .. p) end
  return
end
if id == "five" then   -- everyone, asking for a high five and getting it. The ring is where to click
  for _, cid in ipairs(Characters.order) do
    char = Characters[cid]
    local u = char.hands.up
    for _, p in ipairs({{"Asks", secs = 1.2, i = {five = true}}, {"Smack", clip = "five", hold = 0.07}, {"Hop", clip = "five", hold = 0.35}}) do
      local ring = p.clip and "" or ('<circle cx="%d" cy="%d" r="24" fill="none" stroke="#f33"/>'):format(u[3] + 6, u[4] - 6)
      put(char.name .. ": " .. p[1], draw(p, char.skins[1]) .. ring, 0.6)
    end
  end
  local f = assert(io.open(out_path, "w")); f:write(table.concat(html)); f:close()
  for _, p in ipairs(problems) do print("  ! " .. p) end
  return
end
if id == "emote" then   -- everyone doing one emote, at its check moments: EMOTE=<id>, or several with commas. CHARS=<ids> for some
  local want, only = "," .. assert(os.getenv("EMOTE"), "set EMOTE=<id>") .. ",", os.getenv("CHARS")
  for _, cid in ipairs(Characters.order) do
    if not only or ("," .. only .. ","):find("," .. cid .. ",", 1, true) then
      char = Characters[cid]
      for _, p in ipairs(POSES) do if p.clip and want:find("," .. p.clip .. ",", 1, true) then put(p[1], (draw(p, char.skins[1])), 0.6) end end
    end
  end
  local f = assert(io.open(out_path, "w")); f:write(table.concat(html)); f:close()
  for _, p in ipairs(problems) do print("  ! " .. p) end
  return
end
if lineup then   -- everyone, a few poses each
  for _, cid in ipairs(Characters.order) do
    char = Characters[cid]
    for _, n in ipairs({1, 5, 8, 16, 19}) do put(n == 1 and char.name or POSES[n][1], (draw(POSES[n], char.skins[1])), 1) end
    put("", (draw(POSES[1], char.skins[#char.skins])), 1)
  end
  local f = assert(io.open(out_path, "w")); f:write(table.concat(html)); f:close()
  return
end
html[#html + 1] = ("<h2>%s (%s)</h2>"):format(char.name, id)
local first_calls, first_points
for _, p in ipairs(POSES) do
  local body, n, k = draw(p, char.skins[1])
  first_calls, first_points = first_calls or n, first_points or k
  put(p[1], body, 1)
end
html[#html + 1] = "<h2>Skins</h2>"
for _, s in ipairs(char.skins) do put(s.name, (draw(POSES[1], s)), 1); put("", (draw(POSES[5], s)), 0.6) end
html[#html + 1] = '<h2>Small</h2><div style="background:#2b2d2f">'
for _, n in ipairs({1, 5, 7, 10, 16, 18}) do put("", (draw(POSES[n], char.skins[1])), 0.5) end
html[#html + 1] = "</div>"

local f = assert(io.open(out_path, "w")); f:write(table.concat(html)); f:close()
print(("%s: %d drawing calls, %d points at rest"):format(id, first_calls, first_points))
for _, p in ipairs(problems) do print("  ! " .. p) end
