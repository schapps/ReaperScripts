-- @noindex
-- The shop, which is also the wardrobe: spend points on characters, outfits, special skins
-- and emotes, and put on what you own. Clicking something you own puts it on, and clicking an
-- outfit piece that's on takes it off. Clicking something you don't own tries it on in the
-- preview, with a button to get it. Some outfit pieces come in several colors, with a dot for
-- each on the card; they all belong to the one who has the piece. Loadouts are whole looks, saved to switch between.
--
-- What's owned is worked out from an id in the save file: "char:gear_fox", "skin:midnight",
-- "wear:beanie", "emote:disco". Free things are always owned.

local max, min, floor, abs = math.max, math.min, math.floor, math.abs

local CARD_W, CARD_H, PIC_H, GAP = 128, 158, 108, 8
local DOTS_H, DOT_R, DOT_STEP = 20, 6, 19   -- colors to pick from, under the rest of the card
local PREVIEW_W = 250
-- How a card looks: yours, not yours but there are points enough for it, and not yet
local LOOK = {
  yours  = {bg = 0x33363BFF, hot = 0x3E4248FF, name = 0xE6E6E6FF},
  ready  = {bg = 0x40392AFF, hot = 0x4C4432FF, name = 0xF6EBD0FF, edge = 0xF3D37AB0},
  locked = {bg = 0x26282BFF, hot = 0x2F3135FF, name = 0x8C9096FF, veil = 0x99},   -- the veil fades the picture
}

-- host: {
--   characters, accessories, motion, progress, newdraw (a fresh Draw layer)
--   level       the friendship level's badge and bar, from Level.lua
--   icons       pictures for the tabs, from Icons.lua
--   now()       {char = id, skin = id, worn = {slot = id}, emote = id}: what's in use
--   use(item)   puts it on, or takes it off if it's an outfit piece already worn. One without an
--               id empties its slot
--   dyed(id)    an accessory in the color that was picked for it, as in Accessories.lua
--   dye(id, color)   picks one, whether or not it's owned. If it's worn it changes right away
--   typing(on)  lets the keyboard through, which is off otherwise
--   bought(item)
-- }
return function(ctx, ImGui, theme, host)
  local Characters, Accessories, Motion, progress = host.characters, host.accessories, host.motion, host.progress
  local S = {open = false}

  -- Everything there is ----------------------------------------------------------
  local TABS = {"Buddies", "Outfits", "Skins", "Emotes", "Loadouts"}
  local TAB_ICON = {Buddies = "buddy", Outfits = "outfit", Skins = "skin", Emotes = "emote", Loadouts = "loadout"}
  local items, by_key = {Buddies = {}, Outfits = {}, Emotes = {}}, {}
  local function add(tab, item)
    by_key[item.key] = item
    local list = items[tab]; list[#list + 1] = item
  end
  for _, id in ipairs(Characters.order) do
    add("Buddies", {key = "char:" .. id, kind = "char", id = id, name = Characters[id].name,
      price = Characters.free[id] and 0 or Characters.price, group = Characters[id].family})
  end
  local SLOT_NAME = {head = "Head", eyes = "Glasses", neck = "Neck", back = "Back", hand = "Held"}
  local by_slot = {}   -- one tab each, starting with a card for wearing nothing, which has no id
  for _, slot in ipairs(Accessories.SLOTS) do
    local none = {key = "none:" .. slot, kind = "wear", name = "Nothing", price = 0, slot = slot}
    by_key[none.key], by_slot[slot] = none, {none}
  end
  for _, a in ipairs(Accessories.list) do
    add("Outfits", {key = "wear:" .. a.id, kind = "wear", id = a.id, name = a.name, price = a.price or 0,
      goal = progress.milestone("wear:" .. a.id), slot = a.slot, colors = a.colors, group = a.group or a.holiday and "Holidays" or nil})
    local list = by_slot[a.slot]
    list[#list + 1] = by_key["wear:" .. a.id]
  end
  for _, e in ipairs(Motion.EMOTES) do
    add("Emotes", {key = "emote:" .. e.id, kind = "emote", id = e.id, name = e.name, price = e.price, check = e.check})
  end

  local skin_lists = {}
  local function skins_of(id)   -- they depend on the character
    if not skin_lists[id] then
      local list = {}
      for _, s in ipairs(Characters[id].skins) do
        local key = "skin:" .. s.id
        list[#list + 1] = {key = key, kind = "skin", id = s.id, name = s.name, char = id, price = s.price or 0,
          level = s.special and not s.price and progress.level_for(key) or nil, special = s.special}
      end
      skin_lists[id] = list
    end
    return skin_lists[id]
  end

  local loadout_items, loadout_count = setmetatable({}, {__mode = "k"}), 0
  local function loadout_item(l)   -- the same one every time
    if not loadout_items[l] then
      loadout_count = loadout_count + 1
      loadout_items[l] = {key = "loadout:" .. loadout_count, kind = "loadout", look = l, price = 0}
    end
    return loadout_items[l]
  end

  local function owned(item)
    if item.level or item.goal then return progress:has(item.key) end
    return item.price == 0 or progress:has(item.key)
  end
  S.owned = function(key)
    local item = by_key[key]
    return item ~= nil and owned(item)
  end

  -- Pictures ---------------------------------------------------------------------
  -- Each card keeps its own drawing and only redraws when it moves or changes.
  local POSE = {}   -- one still pose per character and emote
  local function still(char_id, emote, hold, holding)
    local key = char_id .. "/" .. (emote or "") .. (holding and "/holding" or "")
    if not POSE[key] then
      local b = Motion.new(Characters[char_id])
      b.next_blink, b.next_look, b.next_twitch = 1e9, 1e9, 1e9
      if emote then b.hold = hold; b:play(emote) end
      for _ = 1, math.max(48, emote and Motion.length(emote) * hold * 30 + 15 or 0) do b:update(1 / 30, {holding = holding}) end
      POSE[key] = b.pose
    end
    return POSE[key]
  end

  local function skin_by_id(char, id)
    for _, s in ipairs(char.skins) do if s.id == id then return s end end
    return char.skins[1]
  end

  local pictures = {}   -- item key -> its drawing
  local spent = 0       -- seconds on new ones this frame. The rest wait, so opening a tab doesn't hitch
  local palettes = setmetatable({}, {__mode = "k"})
  local function palette(D, char, skin)
    palettes[skin] = palettes[skin] or {}
    if not palettes[skin][char] then palettes[skin][char] = char.colors(D, skin) end
    return palettes[skin][char]
  end

  local function picture(dl, item, x, y, w, h, now)
    local pic = pictures[item.key]
    if not pic then pic = {D = host.newdraw()}; pictures[item.key] = pic end
    local D = pic.D
    local state = ("%.1f %.1f %s %s"):format(x, y, item.kind == "skin" and item.char or item.kind == "emote" and now.char or "",
      item.kind == "emote" and now.skin or item.kind == "char" and host.skin_of(item.id) or item.kind == "loadout" and progress.look(item.look)
      or item.colors and host.dyed(item.id) or "")
    if pic.state == state then D.replay(dl) return end
    if not pic.state and spent > 0.015 then return end
    local began = reaper.time_precise()
    pic.state = state
    D.begin(dl)
    if item.kind == "wear" then
      D.translate(x + w / 2, y + h / 2)
      D.scale(h / 92)
      if item.id then Accessories.icon(D, Accessories.by_id[host.dyed(item.id)], Motion.REST)
      else
        D.ellipse(0, 0, 22, 22, nil, 0x8A9098FF, 4)
        D.line({-15.5, 15.5, 15.5, -15.5}, 0x8A9098FF, 4)
      end
    elseif item.kind == "loadout" then
      local l = item.look
      local char = Characters[l.char]
      local c = setmetatable({hat = Accessories.hides_hair(l.worn)}, {__index = palette(D, char, skin_by_id(char, l.skin))})
      local pose = still(l.char, nil, nil, l.worn.hand ~= nil)
      local scale = min(h / char.height, w / (char.width - 20))
      D.translate(x + w / 2, y + h - char.ground * scale)
      D.scale(scale)
      char.draw(D, c, pose, true, function(spot) Accessories.draw(D, l.worn, spot, pose, char, c) end)
    else
      local id = item.kind == "char" and item.id or item.char or now.char
      local char = Characters[id]
      local skin = item.kind == "skin" and skin_by_id(char, item.id) or item.kind == "emote" and skin_by_id(char, now.skin)
        or item.kind == "char" and skin_by_id(char, host.skin_of(id)) or char.skins[1]   -- a character in the skin it'll come back in
      local scale = min((h - 6) / (40 - char.top), w / 214)
      D.translate(x + w / 2, y + h - 12 * scale)
      D.scale(scale)
      local pose, c = still(id, item.kind == "emote" and item.id, (item.check or {0.6})[1]), palette(D, char, skin)
      char.draw(D, c, pose, true, function(spot) Accessories.draw(D, {}, spot, pose, char, c) end)   -- headphones, for DJ
    end
    spent = spent + reaper.time_precise() - began
  end

  -- Window -----------------------------------------------------------------------
  local selected          -- item
  local tab = "Buddies"
  local want_tab, want_slot
  local D, model, model_char, last_t = host.newdraw(), nil, nil, nil
  local replay_in = 0
  local naming            -- {item, text, ready}: a loadout's name being typed
  local sure              -- clicked Delete once already

  local function tried_on(now)   -- what's in use, with the selected item on top
    local t = {char = now.char, skin = now.skin, worn = {}, emote = nil}
    for k, v in pairs(now.worn) do t.worn[k] = v end
    if not selected then return t end
    if selected.kind == "loadout" then
      local l = selected.look
      return {char = l.char, skin = l.skin, worn = l.worn}
    end
    if selected.kind == "char" and selected.id ~= now.char then t.char, t.skin = selected.id, host.skin_of(selected.id)
    elseif selected.kind == "skin" then t.skin = selected.id
    elseif selected.kind == "wear" then t.worn[selected.slot] = selected.id and host.dyed(selected.id)
    elseif selected.kind == "emote" then t.emote = selected.id end
    return t
  end

  local function in_use(item, now)
    if item.kind == "char" then return now.char == item.id
    elseif item.kind == "skin" then return now.skin == item.id
    elseif item.kind == "wear" then    -- in any color
      local worn = Accessories.by_id[now.worn[item.slot]]
      return (worn and worn.id) == item.id
    elseif item.kind == "loadout" then return progress.look(item.look) == progress.look(now)
    else return now.emote == item.id end
  end

  local function stop_naming(keep)
    if not naming then return end
    if keep then progress:change_loadout(naming.item.look, nil, naming.text) end
    naming = nil
    host.typing(false)
  end

  local function start_naming(item)
    naming = {item = item, text = item.look.name}
    host.typing(true)
  end

  local function select(item)
    stop_naming(true)
    selected, sure = item, false
    replay_in = 0
  end

  local function save_look(now)   -- or finds it, if it's been saved already
    local l = progress:find_loadout(now)
    if l then select(loadout_item(l)) return end
    l = progress:add_loadout(now, Characters[now.char].name)
    if l then select(loadout_item(l)); start_naming(selected) end
  end

  local function remove(item)
    select(nil)
    pictures[item.key] = nil
    progress:remove_loadout(item.look)
  end

  local function buy(item)
    if item.goal or item.level or not progress:buy(item.key, item.price) then return end
    host.bought(item)
    if not in_use(item, host.now()) then host.use(item) end
  end

  local function centered(text, w, color)
    local tw = ImGui.CalcTextSize(ctx, text)
    ImGui.SetCursorPosX(ctx, ImGui.GetCursorPosX(ctx) + max(0, (w - tw) / 2))
    ImGui.TextColored(ctx, color, text)
  end

  local function tip(text)
    if ImGui.IsItemHovered(ctx, ImGui.HoveredFlags_ForTooltip) then ImGui.SetTooltip(ctx, text) end
  end

  local EMOTE_NAME = {}
  for _, e in ipairs(Motion.EMOTES) do EMOTE_NAME[e.id] = e.name end

  local function loadout_details(item, now, w)
    local l, button_h = item.look, theme.PrimaryButtonHeight(ctx)
    if naming then
      ImGui.SetNextItemWidth(ctx, w)
      if naming.ready == 1 then ImGui.SetKeyboardFocusHere(ctx) end   -- the keyboard is on by now
      local _, text = ImGui.InputText(ctx, "##name", naming.text, ImGui.InputTextFlags_AutoSelectAll)
      naming.text = text
      naming.ready = (naming.ready or 0) + 1
      if naming.ready > 1 and ImGui.IsItemDeactivated(ctx) then stop_naming(true) end   -- Esc puts the old text back first
    else
      centered(l.name, w, 0xF0F0F0FF)
    end
    local char = Characters[l.char]
    centered(char.name .. ", " .. skin_by_id(char, l.skin).name, w, 0xA0A0A0FF)
    if EMOTE_NAME[l.emote] then centered("Emote: " .. EMOTE_NAME[l.emote], w, 0xA0A0A0FF) end
    local used = in_use(item, now)
    ImGui.BeginDisabled(ctx, used)
    if theme.PrimaryButton(ctx, used and "In use" or "Wear", w, button_h) then stop_naming(true); host.use(item) end
    ImGui.EndDisabled(ctx)
    local gap = ImGui.GetStyleVar(ctx, ImGui.StyleVar_ItemSpacing)
    local third = (w - gap * 2) / 3
    if ImGui.Button(ctx, "Rename", third) and not naming then start_naming(item) end
    ImGui.SameLine(ctx)
    ImGui.BeginDisabled(ctx, used)
    if ImGui.Button(ctx, "Update", third) then progress:change_loadout(l, now); sure = false end
    ImGui.EndDisabled(ctx)
    tip("Replaces it with what your buddy is wearing now")
    ImGui.SameLine(ctx)
    if ImGui.Button(ctx, (sure and "Sure?" or "Delete") .. "###delete", third) then
      if sure then remove(item) else sure = true end
    end
  end

  local function preview(now, dt)
    local w, h = ImGui.GetContentRegionAvail(ctx)
    local foot = selected and selected.kind == "loadout" and 172 or 118
    local x, y = ImGui.GetCursorScreenPos(ctx)
    local ph = max(120, h - foot)
    local t = tried_on(now)
    local char = Characters[t.char]
    if not model then model = Motion.new(char)
    elseif model_char ~= t.char then model:set_character(char) end
    model_char = t.char
    if t.emote then   -- on a loop, with a rest in between
      replay_in = replay_in - dt
      if replay_in <= 0 and not model.clip then model:play(t.emote); replay_in = 1.2 + Motion.length(t.emote) end
    end
    local scale = min(w / char.width, ph / char.height)
    local gx, gy = x + w / 2, y + ph - char.ground * scale
    local mx, my = ImGui.PointConvertNative(ctx, reaper.GetMousePosition())
    local pose = model:update(dt, {mouse_x = (mx - gx) / scale - char.face[1], mouse_y = (my - gy) / scale - char.face[2],
      holding = t.worn.hand ~= nil, turning = Accessories.turns(t.worn)})
    local dl = ImGui.GetWindowDrawList(ctx)
    local skin = skin_by_id(char, t.skin)
    local c = setmetatable({hat = Accessories.hides_hair(t.worn)}, {__index = palette(D, char, skin)})
    D.begin(dl)
    D.translate(gx, gy)
    D.scale(scale)
    char.draw(D, c, pose, true, function(spot) Accessories.draw(D, t.worn, spot, pose, char, c) end)
    ImGui.Dummy(ctx, w, ph)

    local item = selected
    if not item then
      centered("Click something to put it on.", w, 0xA0A0A0FF)
      return
    end
    if item.kind == "loadout" then loadout_details(item, now, w) return end
    centered(item.name, w, 0xF0F0F0FF)
    local button_h = theme.PrimaryButtonHeight(ctx)
    if not owned(item) then
      local short = item.price - progress.data.points
      if item.goal then
        centered(item.goal.hint, w, 0xA0A0A0FF)
        centered(("%d of %d %s so far"):format(progress:progress(item.goal), item.goal.goal, item.goal.unit), w, 0xA0A0A0FF)
      elseif item.level then
        centered(("A present at friendship level %d"):format(item.level), w, 0xA0A0A0FF)
      elseif short > 0 then
        centered(("%d points. You have %d."):format(item.price, progress.data.points), w, 0xA0A0A0FF)
        centered(("%d more to go!"):format(short), w, 0xA0A0A0FF)
      else
        centered(item.kind == "skin" and "For every character" or "Yours to keep", w, 0xA0A0A0FF)
        if theme.PrimaryButton(ctx, ("Get for %d"):format(item.price), w, button_h) then buy(item) end
      end
    else
      local used = in_use(item, now)
      local nothing = item.kind == "wear" and not item.id
      if item.kind == "emote" then centered("Double-click your buddy to see it", w, 0xA0A0A0FF)
      elseif item.kind == "wear" and not nothing and used then centered("Click it again to take it off", w, 0xA0A0A0FF)
      else centered(used and "In use" or "Yours", w, 0xA0A0A0FF) end
    end
  end

  local function fit(s, w)   -- cuts it short with dots
    if ImGui.CalcTextSize(ctx, s) <= w then return s end
    while s ~= "" and ImGui.CalcTextSize(ctx, s .. "...") > w do s = s:gsub("[^\128-\191][\128-\191]*$", "") end
    return s .. "..."
  end

  -- The colors of a card at x, y. Returns the one under the cursor, if it's over the card
  local function dots(dl, item, x, y, hot)
    local n, picked, over = #item.colors, Accessories.by_id[host.dyed(item.id)].color, nil
    local mx, my = ImGui.GetMousePos(ctx)
    local cx, cy = x + CARD_W / 2 - (n - 1) / 2 * DOT_STEP, y + CARD_H + DOTS_H / 2 - 4
    for _, c in ipairs(item.colors) do
      local on = hot and abs(mx - cx) <= DOT_STEP / 2 and abs(my - cy) <= DOTS_H / 2
      if on then over = c end
      ImGui.DrawList_AddCircleFilled(dl, cx, cy, on and DOT_R + 1 or DOT_R, c.fill)
      ImGui.DrawList_AddCircle(dl, cx, cy, on and DOT_R + 1 or DOT_R, 0xFFFFFF50, 0, 1)   -- so dark ones show
      if c == picked then ImGui.DrawList_AddCircle(dl, cx, cy, DOT_R + 2.5, 0xF0F0F0FF, 0, 1.5) end
      cx = cx + DOT_STEP
    end
    return over
  end

  local function look_of(item, mine)
    if mine then return LOOK.yours end
    local for_sale = not item.goal and not item.level
    return for_sale and progress.data.points >= item.price and LOOK.ready or LOOK.locked
  end

  local function card(item, now)
    local x, y = ImGui.GetCursorScreenPos(ctx)
    local h = item.kind == "wear" and CARD_H + DOTS_H or CARD_H   -- all the same in a tab
    local clicked = ImGui.InvisibleButton(ctx, item.key, CARD_W, h)
    if not ImGui.IsItemVisible(ctx) then return end
    local dl, hot = ImGui.GetWindowDrawList(ctx), ImGui.IsItemHovered(ctx)
    local mine, used = owned(item), in_use(item, now)
    local look = look_of(item, mine)
    local bg = hot and look.hot or look.bg
    ImGui.DrawList_AddRectFilled(dl, x, y, x + CARD_W, y + h, bg, 8)
    if look.edge then ImGui.DrawList_AddRect(dl, x + 0.5, y + 0.5, x + CARD_W - 0.5, y + h - 0.5, look.edge, 8, 0, 1) end
    local color = item.colors and dots(dl, item, x, y, hot)
    if clicked then
      if color then host.dye(item.id, color.id) end   -- a new color for one that's on just changes it
      if item.kind == "loadout" or not mine then select(item)
      elseif used and item.kind == "wear" and item.id and not color then host.use(item); select(nil); used = false   -- off again
      else
        if not used then host.use(item) end
        select(item); used = true
      end
    end
    if selected == item then ImGui.DrawList_AddRect(dl, x, y, x + CARD_W, y + h, theme.GetAccentColor(), 8, 0, 2) end
    if color then ImGui.SetTooltip(ctx, color.name)
    elseif hot and mine and item.kind == "wear" and item.id then ImGui.SetTooltip(ctx, used and "Click to take it off" or "Click to put it on") end
    picture(dl, item, x + 4, y + 6, CARD_W - 8, PIC_H - 6, now)
    if look.veil and selected ~= item then   -- clear while it's being tried on
      ImGui.DrawList_AddRectFilled(dl, x + 3, y + 3, x + CARD_W - 3, y + PIC_H + 2, bg & 0xFFFFFF00 | look.veil, 6)
    end
    local badge = look == LOOK.locked and "locked" or look == LOOK.yours and (item.id and item.kind ~= "loadout") and "owned"
    if badge then host.icons.draw(dl, badge, x + CARD_W - 7 - ImGui.GetFontSize(ctx) * 1.3, y + 7) end
    local function text(s, ty, color)
      local tw = ImGui.CalcTextSize(ctx, s)
      ImGui.DrawList_AddText(dl, x + (CARD_W - tw) / 2, ty, color, s)
    end
    local line = ImGui.GetTextLineHeight(ctx)
    local ty = y + PIC_H + 4
    text(fit(item.name or item.look.name, CARD_W - 12), ty, look.name)
    if item.kind == "loadout" and not used then text(Characters[item.look.char].name, ty + line + 2, 0xA0A0A0FF)
    elseif used then text("In use", ty + line + 2, theme.GetAccentColor())
    elseif item.kind == "wear" and not item.id then   -- nothing to own
    elseif mine then text("Yours", ty + line + 2, 0xA0A0A0FF)
    elseif item.goal then text(("%d of %d %s"):format(min(item.goal.goal, progress:progress(item.goal)), item.goal.goal, item.goal.unit), ty + line + 2, look.name)
    elseif item.level then text(("Level %d present"):format(item.level), ty + line + 2, look.name)
    elseif look == LOOK.ready then   -- the price on a gold tag
      local price = ("%d points"):format(item.price)
      local half = ImGui.CalcTextSize(ctx, price) / 2 + 9
      ImGui.DrawList_AddRectFilled(dl, x + CARD_W / 2 - half, ty + line + 1, x + CARD_W / 2 + half, ty + line * 2 + 4, 0xF3D37AFF, 8)
      text(price, ty + line + 2, 0x2A2418FF)
    else text(("%d points"):format(item.price), ty + line + 2, look.name) end
  end

  local function grid(list, now)
    local width = ImGui.GetContentRegionAvail(ctx)
    local cols = max(1, floor((width + GAP) / (CARD_W + GAP)))
    local group, col = nil, 0
    ImGui.PushStyleVar(ctx, ImGui.StyleVar_ItemSpacing, GAP, GAP)
    for _, item in ipairs(list) do
      if item.group ~= group then
        group, col = item.group, 0
        ImGui.TextDisabled(ctx, group)
      end
      if col > 0 then ImGui.SameLine(ctx) end
      card(item, now)
      col = (col + 1) % cols
    end
    ImGui.PopStyleVar(ctx)
  end

  local function save_card(now)
    local x, y = ImGui.GetCursorScreenPos(ctx)
    if ImGui.InvisibleButton(ctx, "save", CARD_W, CARD_H) then save_look(now) end
    local dl, hot = ImGui.GetWindowDrawList(ctx), ImGui.IsItemHovered(ctx)
    local saved = progress:find_loadout(now) ~= nil
    local color = saved and 0x707070FF or hot and 0xF0F0F0FF or 0xC0C0C0FF
    ImGui.DrawList_AddRect(dl, x + 1, y + 1, x + CARD_W - 1, y + CARD_H - 1, color, 8, 0, 1.5)
    local cx, cy = x + CARD_W / 2, y + PIC_H / 2 + 4
    ImGui.DrawList_AddLine(dl, cx - 14, cy, cx + 14, cy, color, 3)
    ImGui.DrawList_AddLine(dl, cx, cy - 14, cx, cy + 14, color, 3)
    local line = ImGui.GetTextLineHeight(ctx)
    for i, s in ipairs(saved and {"Already saved"} or {"Save what your", "buddy is wearing"}) do
      ImGui.DrawList_AddText(dl, x + (CARD_W - ImGui.CalcTextSize(ctx, s)) / 2, y + PIC_H + 4 + (i - 1) * (line + 2), color, s)
    end
  end

  local function loadouts(now)
    ImGui.TextDisabled(ctx, "A loadout is a character with its skin, outfit and emote.")
    local list = {}
    for _, l in ipairs(progress.data.loadouts) do
      if Characters[l.char] then list[#list + 1] = loadout_item(l) end
    end
    local cols = max(1, floor((ImGui.GetContentRegionAvail(ctx) + GAP) / (CARD_W + GAP)))
    ImGui.PushStyleVar(ctx, ImGui.StyleVar_ItemSpacing, GAP, GAP)
    save_card(now)
    for i, item in ipairs(list) do
      if i % cols > 0 then ImGui.SameLine(ctx) end
      card(item, now)
    end
    ImGui.PopStyleVar(ctx)
  end

  local function outfits(now)
    do   -- Randomize and Remove all, at the right end of the row of slots. First, so the tabs go back over to the left
      local x, y = ImGui.GetCursorScreenPos(ctx)
      local rand, clear = "Randomize", "Remove all"
      local rw, cw = ImGui.CalcTextSize(ctx, rand) + 16, ImGui.CalcTextSize(ctx, clear) + 16
      local right = x + ImGui.GetContentRegionAvail(ctx)
      ImGui.SetCursorScreenPos(ctx, right - cw - 6 - rw, y)
      if ImGui.Button(ctx, rand, rw) then   -- something you own in every slot, each in a random color
        for _, slot in ipairs(Accessories.SLOTS) do
          local mine = {}
          for _, item in ipairs(by_slot[slot]) do if item.id and owned(item) then mine[#mine + 1] = item end end
          local worn = Accessories.by_id[now.worn[slot]]
          if #mine > 1 and worn then   -- something different from what's on, if there's a choice
            for i, item in ipairs(mine) do if item.id == worn.id then table.remove(mine, i) break end end
          end
          local item = mine[math.random(#mine)]
          if item then
            if item.colors then host.dye(item.id, item.colors[math.random(#item.colors)].id) end
            if not (worn and worn.id == item.id) then host.use(item) end   -- use takes off what's already on
          end
        end
        if selected and selected.kind == "wear" then select(nil) end
      end
      if ImGui.IsItemHovered(ctx) then ImGui.SetTooltip(ctx, "Put on something you own in every slot, picked at random") end
      local any = next(now.worn) ~= nil
      ImGui.SetCursorScreenPos(ctx, right - cw, y)
      if not any then ImGui.BeginDisabled(ctx) end
      if ImGui.Button(ctx, clear, cw) then
        for _, slot in ipairs(Accessories.SLOTS) do
          if now.worn[slot] then host.use({kind = "wear", slot = slot}) end   -- no id: empties the slot
        end
        if selected and selected.kind == "wear" then select(nil) end
      end
      if not any then ImGui.EndDisabled(ctx) end
      if ImGui.IsItemHovered(ctx, ImGui.HoveredFlags_AllowWhenDisabled) then ImGui.SetTooltip(ctx, any and "Take off everything your buddy is wearing" or "Your buddy isn't wearing anything") end
      ImGui.SetCursorScreenPos(ctx, x, y)
    end
    if not ImGui.BeginTabBar(ctx, "slots") then return end
    for _, slot in ipairs(Accessories.SLOTS) do
      local flags = want_slot == slot and ImGui.TabItemFlags_SetSelected or 0
      if ImGui.BeginTabItem(ctx, SLOT_NAME[slot], nil, flags) then
        if ImGui.BeginChild(ctx, "items") then grid(by_slot[slot], now); ImGui.EndChild(ctx) end
        ImGui.EndTabItem(ctx)
      end
    end
    want_slot = nil
    ImGui.EndTabBar(ctx)
  end

  -- Over the tabs: points to spend, then the friendship level
  local function header()
    local x, y = ImGui.GetCursorScreenPos(ctx)
    local w = ImGui.GetContentRegionAvail(ctx)
    local dl, level = ImGui.GetWindowDrawList(ctx), host.level
    local left = level.bold(dl, ("%d points"):format(progress.data.points), 1.3, 0xF3D37AFF,
      function(_, th) return x, y + (level.H - th) / 2 end)
    if w > 400 then   -- no room in a narrow window
      ImGui.DrawList_AddText(dl, x + left + 6, y + (level.H - ImGui.GetTextLineHeight(ctx)) / 2, 0xA0A0A0FF, "to spend")
      left = left + 6 + ImGui.CalcTextSize(ctx, "to spend")
    end
    left = left + 20
    ImGui.SetCursorScreenPos(ctx, x + left, y)
    level.draw(w - left)
  end

  local function tabs_fit()   -- in a narrow window there's only room for the pictures
    local w = 0
    for _, name in ipairs(TABS) do
      w = w + ImGui.CalcTextSize(ctx, host.icons.label(name, 3)) + 2 * ImGui.GetStyleVar(ctx, ImGui.StyleVar_FramePadding)
        + ImGui.GetStyleVar(ctx, ImGui.StyleVar_ItemInnerSpacing) + 1
    end
    return w <= ImGui.GetContentRegionAvail(ctx)
  end

  local function tab_icon(icon, shown)   -- for the tab that was just added. Plain on the accent color
    local x, y = ImGui.GetItemRectMin(ctx)
    local right, bottom = ImGui.GetItemRectMax(ctx)
    local pad_x, pad_y = ImGui.GetStyleVar(ctx, ImGui.StyleVar_FramePadding)
    local dl = ImGui.GetWindowDrawList(ctx)
    ImGui.DrawList_PushClipRect(dl, x, y, right, bottom, true)
    host.icons.draw(dl, icon, x + pad_x, y + pad_y, shown and 0xFFFFFFFF or nil)
    ImGui.DrawList_PopClipRect(dl)
  end

  -- Testing: pick a tab or an item, or buy, without a mouse.
  function S.dev(what)
    if what == "buy" then if selected then buy(selected) end
    elseif what == "use" then if selected then host.use(selected) end
    elseif items[what] or what == "Skins" or what == "Loadouts" then want_tab = what
    elseif what == "save" then save_look(host.now())
    elseif what == "rename" then if selected then start_naming(selected) end
    elseif what == "delete" then if selected then remove(selected) end
    elseif what:match("^loadout:%d+$") then select(loadout_item(progress.data.loadouts[tonumber(what:match("%d+"))]))
    else
      local id, color = what:match("^wear:([%w_]+)%.([%w_]+)$")   -- as if its dot was clicked
      if id then host.dye(id, color); what = "wear:" .. id end
      local item = by_key[what]
      for _, s in ipairs(skins_of(host.now().char)) do if s.key == what then item = s end end
      select(item)
      want_slot = item and item.slot
    end
  end

  local focus = false
  function S.show() S.open, focus = true, true end   -- or brings it to the front

  function S.draw()
    spent = 0
    if not S.open then
      if model then select(nil); model, pictures = nil, {} end   -- nothing kept while closed
      return
    end
    local t = reaper.time_precise()
    local dt = min(0.1, t - (last_t or t))
    last_t = t
    local cc, vc = theme.Push(ctx)
    ImGui.SetNextWindowSize(ctx, 860, 560, ImGui.Cond_FirstUseEver)
    ImGui.SetNextWindowSizeConstraints(ctx, 560, 420, 4000, 4000)
    if focus then ImGui.SetNextWindowFocus(ctx); focus = false end
    local visible, open = ImGui.Begin(ctx, "ReaBuddy Shop", true, ImGui.WindowFlags_NoCollapse)
    if visible then
      local now = host.now()
      -- EndChild only when BeginChild returns true: a fully clipped child (in a very short or docked window)
      -- is already ended, and ending it again closes the shop window instead
      if ImGui.BeginChild(ctx, "preview", PREVIEW_W, 0) then preview(now, dt); ImGui.EndChild(ctx) end
      ImGui.SameLine(ctx)
      ImGui.BeginGroup(ctx)
      header()
      if ImGui.BeginTabBar(ctx, "tabs") then
        local names = tabs_fit()
        for _, name in ipairs(TABS) do
          local flags = want_tab == name and ImGui.TabItemFlags_SetSelected or 0
          local shown = ImGui.BeginTabItem(ctx, host.icons.label(names and name or "", names and 3 or 0) .. "###" .. name, nil, flags)
          tab_icon(TAB_ICON[name], shown)
          if not names and ImGui.IsItemHovered(ctx) then ImGui.SetTooltip(ctx, name) end
          if shown then
            if tab ~= name then tab = name; select(nil) end
            if name == "Outfits" then outfits(now)
            else
              if ImGui.BeginChild(ctx, "items") then
                if name == "Skins" then
                  ImGui.TextDisabled(ctx, "Special skins work on every character.")
                  grid(skins_of(now.char), now)
                elseif name == "Loadouts" then loadouts(now)
                else grid(items[name], now) end
                ImGui.EndChild(ctx)
              end
            end
            ImGui.EndTabItem(ctx)
          end
        end
        want_tab = nil
        ImGui.EndTabBar(ctx)
      end
      ImGui.EndGroup(ctx)
      ImGui.End(ctx)
    end
    theme.Pop(ctx, cc, vc)
    if not open then S.open = false end
  end

  return S
end
