-- @description ReaBuddy
-- @author Stephen Schappler
-- @version 0.11.0
-- @about
--   # ReaBuddy
--
--   A small animal that lives in a REAPER window, reacts to what you're doing and cheers you
--   on. It sways along with playback, puts on headphones while you record and throws confetti
--   when a render finishes. Time spent working together earns points for new characters,
--   outfits, skins and emotes.
--
--   - Run **ReaBuddy** to open it, and right-click your buddy for the shop, the focus timer
--     and settings.
--   - **ReaBuddy Shop and Wardrobe** opens the shop directly.
--   - It never changes your project.
--
--   Requires ReaImGui and Schapps ReaImGUI Theme. js_ReaScriptAPI is optional, for reacting
--   to other windows.
--
--   [Guide with pictures](https://github.com/schapps/ReaperScripts/blob/master/ReaBuddy/README.md)
-- @link https://www.stephenschappler.com
-- @provides
--   [main] ReaBuddy Shop and Wardrobe.lua
--   [nomain] Lib/*.lua
--   [nomain] Lib/Characters/*.lua
-- @changelog
--   12/30/26 v0.11.0 - 14 new emotes: Facepalm, Shrug, Peekaboo, Chef's kiss, Raise the roof, Belly laugh, Air guitar, Air drums, Conductor, DJ, The wave, Backflip, Mic drop and Bubble gum.
--   12/30/26 v0.11.0 - Fixed tails and scarves swinging wildly during the polarity flip tumble.
--   12/24/26 v0.10.26 - Robot Jump: the jets come out of the feet on every character.
--   12/24/26 v0.10.25 - More places to pet: tickle its feet, or pet its tail to make it wag.
--   12/19/26 v0.10.24 - Fixed white wrists on Polygons.
--   12/19/26 v0.10.23 - Added ten golden accessories to earn, like a floppy disk on a chain for 1000 saves, and a crown for collecting all the rest.
--   12/19/26 v0.10.22 - Saving a project with unsaved changes earns 2 points, up to 40 a day.
--   12/19/26 v0.10.21 - After a long render, your buddy holds up a paw. Click it for a high five.
--   12/19/26 v0.10.20 - Wiggle the cursor beside your buddy and now and then it takes a swipe at it.
--   12/19/26 v0.10.19 - Petting depends on where you click: tickle its belly, scratch an ear or boop its nose.
--   12/19/26 v0.10.18 - Shop cards are easier to tell apart: a check on what you own, gold for what you can afford, and dimmed with a lock for the rest.
--   12/17/26 v0.10.17 - Fixed a crash when hiding REAPER on a Mac (Cmd+H) with the buddy open.
--   12/16/26 v0.10.16 - Settings has a Reactions tab, where every reaction can be turned off on its own.
--   12/16/26 v0.10.16 - The synth sits a little lower, so paws land on the front of the keys.
--   12/16/26 v0.10.15 - Grooving to the project tempo is on by default.
--   12/16/26 v0.10.14 - Fixed the Ghost of Sparta stripe showing on a Softie's muzzle when it turns its head.
--   12/16/26 v0.10.13 - Reacts to zooming, polarity flips, mutes and solos. Optional grooving to the project tempo (Settings).
--   12/16/26 v0.10.12 - Turning an FX parameter: the buddy turns a big knob along with it. Fixed a sleepy "z" flashing when Punks and Gearheads blink, and the Ghost of Sparta stripe showing through an arm.
--   12/16/26 v0.10.11 - Setting a track's width: the buddy shows how wide with its paws. Arms out for balance while panning, and a paw tamps down a fader pulled down.
--   12/16/26 v0.10.10 - Reacts to panning, big fader moves and the master clipping (that one can be turned off in Settings).
--   12/16/26 v0.10.9 - Playing a MIDI keyboard: the buddy takes out a little synth and plays along.
--   12/16/26 v0.10.8 - Buddies in the shop show the skin they'll come back in, not always their first one.
--   12/16/26 v0.10.7 - New wig: Soldier spikes (120 points), one big spike sweeping up to the side, with smaller ones flaring out, in six hair colors. Ears poke through it.
--   12/16/26 v0.10.7 - New wig: Huntress braids (120 points), a big wavy mane with two beaded braids, in six hair colors.
--   12/16/26 v0.10.7 - The singing blob floats up where the little ghost does, so held items don't hide it.
--   12/16/26 v0.10.6 - New held item: Skeleton key sword (130 points), a giant silver key with a brass handle.
--   12/16/26 v0.10.6 - New necklace: Clear green memory card (60 points), see-through with the board inside.
--   12/16/26 v0.10.6 - The way too big sword sits lower across the back, so more of it shows.
--   12/16/26 v0.10.6 - Renamed the Cargo pack to Porter pack, and the Save point crystal to Save crystal.
--   12/16/26 v0.10.6 - The galactic wrench is simpler: a shorter shaft held inside its loop guard, and two plain upright jaws.
--   12/16/26 v0.10.6 - Hats on frogs sit on the head behind the eyes (and the robot frog's meters), bigger than before.
--   12/16/26 v0.10.6 - The hunter's tricorne sits lower on the head, more so on Classic, Softies and Polygons.
--   12/16/26 v0.10.5 - New emote: Double dab (80 points), a dab to each side.
--   12/16/26 v0.10.5 - Fixed arms flashing into long spikes when a paw passes over the shoulder, as in the dab.
--   12/16/26 v0.10.4 - Lots of quick edits: it now squints and mashes at a keyboard instead of rolling up its sleeves.
--   12/16/26 v0.10.4 - Fixed arms flashing into long spikes for a frame when petted.
--   12/16/26 v0.10.4 - Rapid edits, like splitting over and over, now each count toward it, and it puts the keyboard away 8 seconds after the last edit.
--   12/16/26 v0.10.3 - Robots' eyes stay solid when startled or picked up: no more pupils.
--   12/15/26 v0.10.2 - Added the Burlap skin: warm brown, with a coarse woven texture.
--   12/15/26 v0.10.2 - Everything now earns three times as many points. Levels come at the same pace.
--   12/15/26 v0.10.1 - The galactic wrench has a new shape: a long shaft, a loop grip, and a wide toothed head.
--   12/15/26 v0.10.0 - Added a Game night section to the shop: 22 nods to favorite games.
--   12/15/26 v0.10.0 - Added the Ghost of Sparta skin: ash white, with a red stripe over one eye.
--   12/15/26 v0.10.0 - Added the Little Robot skin: white and blue, with glowing eyes on a dark visor.
--   12/15/26 v0.10.0 - Added the Robot Jump emote: a blast up on foot thrusters and a soft landing.
--   12/15/26 v0.10.0 - In the shop, click something you own to put it on, and click it again to take it off. Randomize and Remove all dress or undress it in one click.
--   12/15/26 v0.9.0 - Added earbuds to the shop. They go in each character's own ears.
--   12/15/26 v0.9.0 - Headphones now go over the ears too, for animals with ears on top.
--   12/15/26 v0.9.0 - Lights, fireworks and propellers no longer race while you drag the buddy.
--   12/14/26 v0.8.0 - New Opacity setting makes your buddy see-through while floating, so you can see REAPER behind it (needs js_ReaScriptAPI). With "Solid while it reacts" on, it turns solid while it reacts, talks or is under the mouse, then fades back.
--   12/14/26 v0.8.0 - Fixed ReaBuddy closing with an "ImGui programming error" when a polygon-style buddy was docked or floated again.
--   12/14/26 v0.7.2 - Fixed an "ImGui_EndChild: Missing EndTabBar()" error in the shop when its window was very short, for example docked in a thin docker.
--   12/14/26 v0.7.1 - Speech bubble text is bigger and uses a bold comic-style font.
--   12/14/26 v0.7.0 - Everyone now starts with 200 points, enough to pick any buddy right away. Existing saves get them once too.
--   12/14/26 v0.6.0 - Added a baseball cap and a sideways cap to the shop, each in six colors.
--   12/14/26 v0.5.0 - Added a turtle in all five styles, with three skins of its own.
--   12/14/26 v0.4.0 - Added 33 holiday accessories to the shop, from Valentine's Day to Christmas.
--   12/14/26 v0.3.0 - Added a friendship level badge and progress bar, and icons in the menu and shop tabs.
--   12/14/26 v0.2.0 - First release on ReaPack.

-- See SPEC.md for the design.

local script_path = ({reaper.get_action_context()})[2]
local script_dir  = script_path:match("^(.*[/\\])")

local imgui_check = script_dir .. "../Common/ReaImGuiCheck.lua"
if not reaper.file_exists(imgui_check) then
  reaper.MB("This script requires the latest \"Schapps ReaImGUI Theme\" package.\n\nInstall or update it via Extensions > ReaPack > Browse packages.", "Missing Dependency", 0)
  return
end
local ImGui = dofile(imgui_check)("0.10")
if not ImGui then return end
local theme   = dofile(script_dir .. "../Common/ReaImGuiTheme.lua")
-- Pictures wait while REAPER is hidden (Cmd+H on a Mac), in every Draw layer: see D.hold in Draw.lua
local paused  = {on = false}
local D       = dofile(script_dir .. "Lib/Draw.lua")(ImGui, paused)
local Characters = dofile(script_dir .. "Lib/Characters.lua")(script_dir .. "Lib/")
local Motion  = dofile(script_dir .. "Lib/Motion.lua")
local Props   = dofile(script_dir .. "Lib/Props.lua")
Motion.EASEL, Motion.ITEM, Motion.GLASS, Motion.FLAG, Motion.KNOB = Props.EASEL, Props.ITEM, Props.GLASS, Props.FLAG, Props.KNOB   -- for the paws to line up with
local Accessories = dofile(script_dir .. "Lib/Accessories.lua")
local Progress = dofile(script_dir .. "Lib/Progress.lua")
local X       = dofile(script_dir .. "Lib/Draw.lua")(ImGui, paused)   -- a layer of its own for effects, so they don't redraw the buddy
local expressions = dofile(script_dir .. "Lib/Expressions.lua").new()
local session = dofile(script_dir .. "Lib/Session.lua").new()
local brain   = dofile(script_dir .. "Lib/Brain.lua").new()
local Rest    = dofile(script_dir .. "Lib/Rest.lua")
local rest    = Rest.new()
local Timer   = dofile(script_dir .. "Lib/Timer.lua")

local EXT = "SPS_ReaBuddy"
local function get_num(key, default) return tonumber(reaper.GetExtState(EXT, key)) or default end
local function set_ext(key, v) reaper.SetExtState(EXT, key, tostring(v), true) end

local data_dir = reaper.GetResourcePath() .. "/Data/ReaBuddy/"
reaper.RecursiveCreateDirectory(data_dir, 0)
local progress = Progress.new(data_dir .. "save.txt", reaper.time_precise())

local TITLE = "ReaBuddy"

-- NoKeyboard: the buddy never takes key presses, so REAPER's shortcuts keep working
-- after it's clicked. The shop turns it off while a loadout is being named.
-- ReaImGui can close it on its own (see context_lost), so it's made here, to be made again.
-- Comic Sans bold for the speech bubble: it ships with both macOS and Windows
local ctx, BUBBLE_FONT
local function new_context()
  ctx = ImGui.CreateContext(TITLE, ImGui.ConfigFlags_NoKeyboard)
  BUBBLE_FONT = ImGui.CreateFont("Comic Sans MS", ImGui.FontFlags_Bold)
  ImGui.Attach(ctx, BUBBLE_FONT)
end
new_context()

local DOCK_BG  = 0x282828
local SIDES, ABOVE = 60, 36   -- extra room when floating, in buddy units, for swinging big accessories around
local prefs    = {            -- what the settings window changes
  size    = get_num("size", 1),
  bedtime = get_num("bedtime", Rest.BEDTIME),
  dock_bg = math.floor(get_num("dock_bg", DOCK_BG)) & 0xFFFFFF,
  opacity = math.max(0.2, math.min(1, get_num("opacity", 1))),   -- when floating
  solid   = get_num("solid", 1) == 1,       -- goes solid while it reacts, when see-through
  focus   = get_num("focus", Timer.FOCUS),   -- minutes
  short_break = get_num("short_break", Timer.SHORT),
  long_break  = get_num("long_break", Timer.LONG),
}
local REACTIONS = dofile(script_dir .. "Lib/Reactions.lua")   -- each on unless turned off, like prefs.react_save
for _, r in ipairs(REACTIONS) do
  if r.key then prefs[r.key] = get_num(r.key, 1) == 1 end
end
local timer   = Timer.new(prefs)
local goodnight               -- when it was tucked in; closes soon after
local dock     = get_num("dock", 0)
local set_dock = dock ~= 0 and dock or nil
local docked   = false
local char_id  = reaper.GetExtState(EXT, "character")
local function owns_char(id)
  return type(Characters[id]) == "table" and Characters[id].draw and (Characters.free[id] or progress:has("char:" .. id))
end
if not owns_char(char_id) then char_id = "bear" end
local char     = Characters[char_id]
local skin, colors            -- set by wear
local worn_items = {}         -- slot -> accessory id, with its color: see Accessories.lua
for _, slot in ipairs(Accessories.SLOTS) do
  local id = reaper.GetExtState(EXT, "wear_" .. slot)
  local item = Accessories.by_id[id]
  if item and progress:has("wear:" .. item.id) then worn_items[slot] = id end
end
local emote = "twirl"         -- what a double-click does
for _, e in ipairs(Motion.EMOTES) do
  if e.id == reaper.GetExtState(EXT, "emote") and (e.price == 0 or progress:has("emote:" .. e.id)) then emote = e.id end
end
local shop
local buddy    = Motion.new(char)
local watch    = dofile(script_dir .. "Lib/Watch.lua")(TITLE)
local activity                -- what it's doing along with the user
local dev_activity
local show_spots = false      -- testing: mark where accessories attach

local last_t = reaper.time_precise()
local over                    -- part under the cursor, from the last frame
local press                   -- {x, y}: button went down on the buddy here
local grab                    -- {dx, dy}: cursor to window corner while dragging
local menu_open = false
local drag_vx, last_mx = 0, nil
local wx, wy = 0, 0           -- window position
local float_x, float_y        -- where it was before docking
local back_x, back_y          -- next step of the way back, when it was left off screen
local confetti = {}
local bubble                  -- {text, t, length}: a label over its head
local running = true
local opened = true           -- until the first time the brain hears about it
local new_level               -- reached, but maybe not celebrated yet
local hands_until = -1        -- busy with something the user asked for until then
local reaction                -- clip the brain started, if it's still the one playing
local dev_recording, dev_nomouse = false, false
local dev_event               -- pretend this just happened
local move_here = false
local dev_hour
local dev_notes               -- pitches to pretend were just played
local dev_pan                 -- {pan, time}: pretend a track is being panned
local dev_fader               -- {dB, time}: pretend a fader is being moved
local dev_width               -- {width, time}: pretend a track's width is being set
local dev_knob                -- {value, up, time}: pretend an FX parameter is being turned
local dev_zoom                -- {doublings, time}: pretend the arrange view is being zoomed
local dev_clip = false        -- pretend the master clips, once
local midi_seen               -- the newest MIDI input event already looked at
local edit_t = -1             -- when an edit last counted toward the golden scissors
local note_t = -1             -- when the last floating note went up
local drawn = {pose = {}}     -- what the last full drawing showed, for reusing it
local redraws = 0
local cost, frames = 0, 0   -- average ms per frame, frames drawn

math.randomseed(math.floor(last_t * 1000) % 2147483647)

local function master_db()
  local m = reaper.GetMasterTrack(0)
  local peak = math.max(reaper.Track_GetPeakInfo(m, 0), reaper.Track_GetPeakInfo(m, 1))
  return peak > 1e-7 and 20 * math.log(peak, 10) or -150
end

-- Notes played on a MIDI keyboard since the last frame, from REAPER's input history: their
-- pitches. Knobs, wheels and pedals aren't notes, and neither is anything from a device that's
-- only enabled for control, like a control surface.
local function played_notes()
  local pitches = {}
  if not reaper.MIDI_GetRecentInputEvent then return pitches end
  local newest
  for idx = 0, 63 do
    local seq, buf, _, dev = reaper.MIDI_GetRecentInputEvent(idx)
    if seq == 0 then break end
    newest = newest or seq
    if not midi_seen or seq <= midi_seen then break end   -- the first time, only from now on
    local status, pitch, vel = buf:byte(1, 3)
    if status and status & 0xF0 == 0x90 and (vel or 0) > 0 and dev & 0x10000 == 0 then pitches[#pitches + 1] = pitch end
  end
  midi_seen = newest or midi_seen
  return pitches
end

-- Skins marked special are earned, once for every character that has them.
local function locked(s) return s.special and not progress:has("skin:" .. s.id) end

-- Puts on one of the character's skins, or its default if there's no such one or it's still
-- locked. Each character remembers its own.
local function wear(id)
  skin = char.skins[1]
  for _, s in ipairs(char.skins) do if s.id == id and not locked(s) then skin = s end end
  colors = char.colors(D, skin)
  colors.hat = Accessories.hides_hair(worn_items)
end

local function worn() return reaper.GetExtState(EXT, "skin_" .. char_id) end
wear(worn())

local function choose(id)
  char_id, char = id, Characters[id]
  wear(worn())
  buddy:set_character(char)
  set_ext("character", id)
end

-- An accessory in the color it last had
local function dyed(id) return Accessories.dyed(id, reaper.GetExtState(EXT, "color_" .. id)) end

-- id: an accessory with its color, or nil to empty the slot. Follow with wear or choose
local function put_on(slot, id)
  worn_items[slot] = id
  set_ext("wear_" .. slot, id or "")
  local item = Accessories.by_id[id]
  if item and item.color then set_ext("color_" .. item.id, item.color.id) end
end

local function dye(id, color)
  set_ext("color_" .. id, color)
  local slot = Accessories.by_id[id].slot
  local now = Accessories.by_id[worn_items[slot]]
  if now and now.id == id then put_on(slot, dyed(id)); wear(skin.id) end
end

local function pet(where)   -- see touch in Characters.lua
  goodnight = nil   -- still awake after all
  buddy:petted(where)
  progress:earn("pet", os.time())
  progress:count("pets", 1)
  local h = char.hearts
  if where == "nose" then expressions:hearts(8, h.y, 0, 1, 0.8)   -- once it's over the surprise
  elseif where == "ear_l" or where == "ear_r" then expressions:hearts(18, h.y, where == "ear_l" and -38 or 38)
  elseif where == "tail" then expressions:hearts(h.spread, h.y, 0, 3, 0.4)   -- after it has looked round
  else expressions:hearts(h.spread, h.y) end
  hands_until = reaper.time_precise() + buddy.pet
end

-- Something the user asked for, so reactions leave it alone
local function perform(clip)
  goodnight = nil
  buddy:play(clip)
  reaction, hands_until = nil, reaper.time_precise() + Motion.length(clip)
end

-- Its paw was clicked while it held it up
local function high_five()
  brain:fived()
  perform("five")
  expressions:smack(char.hands.up[3] + 6, char.hands.up[4] - 2)
  progress:earn("pet", os.time())
  progress:count("fives", 1)
end

local function say(text, length) bubble = {text = text, t = 0, length = length or 4} end

local CONFETTI = {0xE8827FFF, 0xF0AA6CFF, 0xF3D37AFF, 0x96CB90FF, 0x7DB5DFFF, 0xA691D6FF}

local function throw_confetti()
  for i = 1, 36 do
    local a = math.random() * 2 * math.pi
    confetti[i] = {x = 0, y = -50, vx = math.cos(a) * math.random(30, 120), vy = -60 - math.random(40, 190),
                   t = 0, life = 1.3 + math.random() * 0.8, turn = math.random() * 6, col = CONFETTI[i % #CONFETTI + 1]}
  end
end

local function open_present(r)
  progress:unlock(r.id)
  local id = r.id:match("^skin:(.+)")
  local item = Accessories.by_id[r.id:match("^wear:(.+)") or ""]
  if id then   -- try it on right away
    wear(id)
    if skin.id == id then set_ext("skin_" .. char_id, id) end
  elseif item then
    put_on(item.slot, dyed(item.id))
    wear(skin.id)
  end
  throw_confetti()
  perform("cheer")
  say(r.name .. "!" .. (r.thanks and "\n" .. r.thanks or ""), 5)
end

local function draw_confetti(dt)
  for i = #confetti, 1, -1 do
    local c = confetti[i]
    c.t = c.t + dt
    if c.t > c.life then table.remove(confetti, i)
    else
      c.vy = c.vy + 260 * dt
      c.vx = c.vx * (1 - dt * 0.8)
      c.x, c.y = c.x + c.vx * dt, c.y + c.vy * dt
      X.push()
      X.translate(c.x, c.y)
      X.rotate(c.turn + c.t * 5)
      X.scale(1, math.cos(c.t * 9 + c.turn))
      X.shape({-3.5, -2.2, 3.5, -2.2, 3.5, 2.2, -3.5, 2.2}, X.alpha(c.col, math.min(1, (c.life - c.t) * 3)))
      X.pop()
    end
  end
end

-- A label over the head, for things that need words: level ups, presents and new items. In screen pixels so the text stays sharp.
local function draw_bubble(dl, dt, cx, bottom, left, right, scale)
  if not bubble then return end
  bubble.t = bubble.t + dt
  if bubble.t > bubble.length then bubble = nil return end
  local fade = math.max(0, math.min(1, bubble.t * 6, (bubble.length - bubble.t) * 3))
  local px = math.max(15, 18 * math.min(scale, 1.6))
  ImGui.PushFont(ctx, BUBBLE_FONT, px)
  local tw, th = ImGui.CalcTextSize(ctx, bubble.text)
  ImGui.PopFont(ctx)
  local pad = px * 0.6
  local x0 = math.max(left + 2, math.min(right - tw - pad * 2 - 2, cx - tw / 2 - pad))
  local y0 = bottom - th - pad * 1.4
  local paper, ink = D.alpha(0xFFFDF7FF, fade), D.alpha(0x33241FFF, fade)
  ImGui.DrawList_AddRectFilled(dl, x0, y0, x0 + tw + pad * 2, bottom, paper, px * 0.6)
  ImGui.DrawList_AddTriangleFilled(dl, cx - px * 0.5, bottom - 0.5, cx + px * 0.5, bottom - 0.5, cx, bottom + px * 0.6, paper)
  ImGui.DrawList_AddTextEx(dl, BUBBLE_FONT, px, x0 + pad, y0 + pad * 0.7, ink, bubble.text)
end

-- Puts on a whole saved look, without anything that's not owned
local function wear_loadout(l)
  local id = owns_char(l.char) and l.char or char_id
  for _, s in ipairs(Characters[id].skins) do
    if s.id == l.skin and not locked(s) then set_ext("skin_" .. id, s.id) end
  end
  for _, slot in ipairs(Accessories.SLOTS) do
    local item = Accessories.by_id[l.worn[slot]]
    put_on(slot, item and shop.owned("wear:" .. item.id) and l.worn[slot] or nil)
  end
  if shop.owned("emote:" .. l.emote) then emote = l.emote; set_ext("emote", emote) end
  choose(id)
end

local level_bar, icons
local shop_host = {
  characters = Characters, accessories = Accessories, motion = Motion, progress = progress,
  newdraw = function() return dofile(script_dir .. "Lib/Draw.lua")(ImGui, paused) end,
  now = function() return {char = char_id, skin = skin.id, worn = worn_items, emote = emote} end,
  skin_of = function(id)   -- the skin a character goes back to, for its picture
    if id == char_id then return skin.id end
    local want = reaper.GetExtState(EXT, "skin_" .. id)
    for _, s in ipairs(Characters[id].skins) do if s.id == want and not locked(s) then return s.id end end
    return Characters[id].skins[1].id
  end,
  dyed = dyed, dye = dye,
  typing = function(on)
    ImGui.SetConfigVar(ctx, ImGui.ConfigVar_Flags, on and ImGui.ConfigFlags_None or ImGui.ConfigFlags_NoKeyboard)
  end,
  use = function(item)
    if item.kind == "char" then choose(item.id)
    elseif item.kind == "skin" then wear(item.id); set_ext("skin_" .. char_id, skin.id)
    elseif item.kind == "loadout" then wear_loadout(item.look)
    elseif item.kind == "emote" then emote = item.id; set_ext("emote", emote); perform(emote)
    else
      local now = Accessories.by_id[worn_items[item.slot]]
      put_on(item.slot, item.id and not (now and now.id == item.id) and dyed(item.id) or nil)
      wear(skin.id)
    end
  end,
  bought = function(item)
    if item.kind ~= "emote" then perform("cheer") end
    say(item.name .. "!", 4)
  end,
}
-- The parts that keep ctx. Made again with it, so the shop starts over on its first tab
local function new_ui()
  level_bar = dofile(script_dir .. "Lib/Level.lua")(ctx, ImGui, theme, progress)
  icons = dofile(script_dir .. "Lib/Icons.lua")(ctx, ImGui, theme)
  shop_host.level, shop_host.icons = level_bar, icons
  shop = dofile(script_dir .. "Lib/Shop.lua")(ctx, ImGui, theme, shop_host)
end
new_ui()

local settings = dofile(script_dir .. "Lib/Settings.lua")(ImGui, theme, {
  prefs = prefs, DOCK_BG = DOCK_BG, REACTIONS = REACTIONS,
  save = function(key)
    local v = prefs[key]
    if type(v) == "boolean" then v = v and 1 or 0 end
    set_ext(key, v)
  end,
  docked = function() return docked end,
  can_fade = reaper.JS_Window_SetOpacity ~= nil,
  dock = function(on) set_dock = on and -1 or 0 end,
})

-- Called by the character's draw at each accessory spot.
local function attach(spot)
  Accessories.draw(D, worn_items, spot, buddy.pose, char, colors)
  if buddy.prop then Props.draw(D, buddy.prop, spot, buddy.pose, colors) end
  Props.thumb(D, spot, buddy.pose, colors)
  Props.blanket(D, spot, buddy.pose, char)
  if show_spots then
    D.ellipse(0, 0, 5, 5, 0x00E5FFFF, 0x003344FF, 1.5)
    D.curve(0, 0, 0, -6, 0, -14, 0x00E5FFFF, 2)   -- which way is up here
  end
end

local function start_round() timer:start(os.time()); buddy:flip() end
local function next_phase()   -- on to the break, or ready for the next round
  timer:next(os.time())
  if timer.phase == "break" then buddy:flip(); rest:reminded(os.time()) end
end

-- Test hook: the bridge sets this to try things without a mouse.
local function dev_commands()
  local cmd = reaper.GetExtState(EXT, "dev")
  if cmd == "" then return end
  reaper.SetExtState(EXT, "dev", "", false)
  local key, val = cmd:match("^(%w+)=?(.*)$")
  if key == "hour" then dev_hour = tonumber(val)
  elseif key == "pet" then pet(val)   -- or pet=belly, ear_l, ear_r, nose, foot_l, foot_r, tail
  elseif key == "five" and val == "" then high_five()   -- event=rendered makes it ask for one
  elseif key == "dock" then set_dock = tonumber(val)
  elseif key == "at" then back_x, back_y = (val:match("^%-?%d+") or 0) + 0, (val:match(",(%-?%d+)$") or 0) + 0   -- window corner, as if dropped there
  elseif key == "here" then move_here = true   -- put the face under the cursor
  elseif key == "char" then if Characters[val] then choose(val) end
  elseif key == "skin" then wear(val); set_ext("skin_" .. char_id, skin.id)
  elseif key == "zoom" then dev_zoom = {tonumber(val) or 0, reaper.time_precise()}   -- like zoom=-3
  elseif key == "knob" then   -- like knob=0.7
    local v = tonumber(val) or 0.5
    dev_knob = {v, not dev_knob or v >= dev_knob[1], reaper.time_precise()}
  elseif key == "width" then dev_width = {tonumber(val) or 1, reaper.time_precise()}   -- like width=-0.5
  elseif key == "fader" then dev_fader = {tonumber(val) or 0, reaper.time_precise()}   -- like fader=12
  elseif key == "clipped" then dev_clip = true
  elseif key == "pan" then dev_pan = {tonumber(val) or 0, reaper.time_precise()}   -- like pan=-1
  elseif key == "notes" then   -- as if these were just played, like notes=60,64,67
    dev_notes = {}
    for n in val:gmatch("%d+") do dev_notes[#dev_notes + 1] = tonumber(n) end
  elseif key == "activity" then dev_activity = val ~= "" and val or nil   -- as if its tool had focus
  elseif key == "open" then local r = progress:present(); if r then open_present(r) end
  elseif key == "friendship" then   -- set it, forgetting what was unlocked
    local d = progress.data
    d.friendship, d.points, d.unlocked, d.today, d.count, d.first = tonumber(val), tonumber(val), {}, {}, {}, nil
    progress.level, progress.leveled, progress.dirty = Progress.level_at(d.friendship), nil, true
    progress:save(); wear(worn())
  elseif key == "points" then   -- set points to spend, keeping everything else
    progress.data.points, progress.dirty = tonumber(val) or progress.data.points, true
    progress:save()
  elseif key == "count" then   -- add to a total, like count=renders:99, or count=days:365
    local what, n = val:match("^(%a+):(%d+)$")
    if what == "days" then progress.data.first = os.time() - tonumber(n) * 86400
    elseif what then progress:count(what, tonumber(n)) end
  elseif key == "wear" then   -- even if it's not unlocked, until it's closed. wear=hand: takes it off
    local item = Accessories.by_id[val]
    if item then worn_items[item.slot] = val else worn_items[val:gsub(":", "")] = nil end
    wear(skin.id); drawn.colors = nil
  elseif key == "shop" then shop.open = true; if val ~= "" then shop.dev(val) end
  elseif key == "settings" then settings.open, settings.tab = true, val ~= "" and val or nil   -- like settings=Reactions
  elseif key == "dockbg" then prefs.dock_bg = tonumber(val, 16)   -- until it's closed
  elseif key == "nomouse" then dev_nomouse = val == "1"
  elseif key == "idle" then rest.there_t, rest.worked_t = os.time() - tonumber(val), os.time() - tonumber(val)
  elseif key == "worked" then rest.start_t = os.time() - tonumber(val) * 60   -- minutes
  elseif key == "timer" then   -- start, pause, next, stop, or seconds left
    if val == "start" then start_round() elseif val == "next" then next_phase()
    elseif tonumber(val) then timer.from = os.time() - timer.length + tonumber(val)
    else timer[val](timer, os.time()) end
  elseif key == "goodnight" then goodnight = reaper.time_precise()
  elseif key == "show" then expressions:show(val)
  elseif key == "event" then dev_event = val   -- saved, rendered (over 5 s), short (render), recorded, edited (lots), opened, level, marker, region, muted, soloed, phased
  elseif key == "recording" then dev_recording = val == "1"
  elseif key == "spots" then show_spots = not show_spots
  elseif key == "quit" then running = false
  else buddy.hold = tonumber(val); buddy:play(key) end   -- e.g. yawn, or yawn=0.5 to freeze halfway
end

local function timer_menu()
  local now = os.time()
  if timer.phase ~= "off" then ImGui.TextDisabled(ctx, timer:status(now)) end
  if not timer:running() then
    if ImGui.MenuItem(ctx, ("Start round %d (%d min)"):format(timer.round + 1, prefs.focus)) then start_round() end
  elseif not timer.due then
    if ImGui.MenuItem(ctx, timer.paused and "Resume" or "Pause") then timer:pause(now) end
    if timer.phase == "focus" then
      if ImGui.MenuItem(ctx, "Skip to the break") then next_phase() end
    elseif ImGui.MenuItem(ctx, ("Start round %d"):format(timer.round + 1)) then start_round() end
  end
  if timer.phase ~= "off" and ImGui.MenuItem(ctx, "Stop") then timer:stop() end
  ImGui.Separator(ctx)
  if ImGui.MenuItem(ctx, "Change lengths...") then settings.open = true end
end

-- ImGui.MenuItem or BeginMenu with a picture on the left. Returns what it does. The pictures
-- are drawn at the end of the menu, since an open BeginMenu has moved on to the submenu's window.
local menu_icons = {}
local function with_icon(icon, item, label, ...)
  local x, y = ImGui.GetCursorScreenPos(ctx)
  menu_icons[#menu_icons + 1] = {icon, x, y}
  return item(ctx, icons.label(label), ...)
end

local function menu()
  level_bar.draw(math.max(230, (ImGui.GetContentRegionAvail(ctx))))
  ImGui.Separator(ctx)
  if with_icon("shop", ImGui.MenuItem, "Shop and wardrobe...") then shop.show() end
  local loadouts = progress.data.loadouts
  if #loadouts > 0 and with_icon("loadout", ImGui.BeginMenu, "Loadout") then
    local now = Progress.look{char = char_id, skin = skin.id, emote = emote, worn = worn_items}
    for i, l in ipairs(loadouts) do
      if Characters[l.char] and ImGui.MenuItem(ctx, l.name .. "##" .. i, nil, Progress.look(l) == now) then wear_loadout(l) end
    end
    ImGui.EndMenu(ctx)
  end
  if with_icon("buddy", ImGui.BeginMenu, "Buddy") then
    for _, id in ipairs(Characters.order) do   -- the ones you have; the shop shows the rest
      if owns_char(id) and ImGui.MenuItem(ctx, Characters[id].name, nil, id == char_id) then choose(id) end
    end
    ImGui.EndMenu(ctx)
  end
  if #char.skins > 1 and with_icon("skin", ImGui.BeginMenu, "Skin") then
    for _, s in ipairs(char.skins) do
      local level = Progress.level_for("skin:" .. s.id)
      if locked(s) then ImGui.MenuItem(ctx, s.name, level and ("Level %d"):format(level) or "In the shop", false, false)
      elseif ImGui.MenuItem(ctx, s.name, nil, s == skin) then wear(s.id); set_ext("skin_" .. char_id, s.id) end
    end
    ImGui.EndMenu(ctx)
  end
  if with_icon("emote", ImGui.BeginMenu, "Emote") then
    for _, e in ipairs(Motion.EMOTES) do
      if shop.owned("emote:" .. e.id) and ImGui.MenuItem(ctx, e.name, nil, e.id == emote) then
        emote = e.id; set_ext("emote", emote); perform(emote)
      end
    end
    ImGui.EndMenu(ctx)
  end
  if with_icon("timer", ImGui.BeginMenu, "Focus timer") then timer_menu(); ImGui.EndMenu(ctx) end
  if with_icon("dock", ImGui.MenuItem, "Dock", nil, docked) then
    set_dock = docked and 0 or -1
  end
  if with_icon("settings", ImGui.MenuItem, "Settings...") then settings.open = true end
  ImGui.Separator(ctx)
  if with_icon("night", ImGui.MenuItem, "Say goodnight") then goodnight = reaper.time_precise() end
  if with_icon("close", ImGui.MenuItem, "Close") then running = false end
  for _, i in ipairs(menu_icons) do icons.draw(ImGui.GetWindowDrawList(ctx), table.unpack(i)) end
  menu_icons = {}
end

-- ImGui doesn't know about modifier keys here, since it ignores the keyboard (see ctx).
-- 4 is Ctrl, or Cmd on a Mac.
local function cmd_down() return reaper.JS_Mouse_GetState ~= nil and reaper.JS_Mouse_GetState(4) == 4 end

-- How far to move a box so that all of it is on the nearest screen. 0, 0 when it already is.
local function off_screen(x1, y1, x2, y2)
  local ax, ay = ImGui.PointConvertNative(ctx, x1, y1, true)
  local bx, by = ImGui.PointConvertNative(ctx, x2, y2, true)
  -- On a Mac, native y goes up, so the corners swap
  local l, t, r, b = reaper.my_getViewport(0, 0, 0, 0, math.floor(ax), math.floor(math.min(ay, by)),
    math.ceil(bx), math.ceil(math.max(ay, by)), true)
  l, t = ImGui.PointConvertNative(ctx, l, t)
  r, b = ImGui.PointConvertNative(ctx, r, b)
  t, b = math.min(t, b), math.max(t, b)
  if r - l < 1 or b - t < 1 then return 0, 0 end
  return math.max(l, math.min(x1, r - (x2 - x1))) - x1, math.max(t, math.min(y1, b - (y2 - y1))) - y1
end

-- Part of the way there, in whole pixels so it always arrives
local function step(d, dt)
  local s = math.ceil(math.abs(d) * math.min(1, dt * 10))
  return d < 0 and -s or s
end

local hover_t = 0
local TIP = "Click: pet. Try its %s\nDouble-click" .. (reaper.JS_Mouse_GetState and ((reaper.GetOS():find("OSX") or reaper.GetOS():find("mac")) and " or Cmd+click" or " or Ctrl+click") or "") .. ": emote\nDrag: pick up\nRight-click: menu"

-- See-through when floating, to see the arrange view behind it. Fading each shape would show
-- the ones behind it, so this fades the whole window instead, with js_ReaScriptAPI. With
-- prefs.solid it's solid again while it reacts, talks or is under the mouse, then fades back.
-- At full opacity the window is left alone, so nothing changes without the setting.
local fade = {shown = 1, set = nil, hwnd = nil, find_t = 0, check_t = 0, solid_until = -1}
local function apply_fade(dt, now, solid)
  if not reaper.JS_Window_SetOpacity then return end
  if docked then fade.hwnd, fade.shown = nil, 1 return end   -- a new window when it floats again
  if fade.set == nil and prefs.opacity >= 1 then return end
  if solid then fade.solid_until = now + 1.5 end
  local target = prefs.solid and now < fade.solid_until and not settings.open and 1 or prefs.opacity
  local step = dt * (target > fade.shown and 4 or 0.8)   -- quick to show up, slow to fade
  fade.shown = target > fade.shown and math.min(target, fade.shown + step) or math.max(target, fade.shown - step)
  if fade.hwnd and now >= fade.check_t then
    fade.check_t = now + 1
    if not reaper.JS_Window_IsWindow(fade.hwnd) then fade.hwnd = nil end
  end
  if not fade.hwnd then
    if now < fade.find_t then return end
    fade.find_t = now + 0.5
    fade.hwnd, fade.set = reaper.JS_Window_Find(TITLE, true), nil
    if not fade.hwnd then return end
  end
  local a = math.floor(fade.shown * 100 + 0.5) / 100
  if a ~= fade.set then reaper.JS_Window_SetOpacity(fade.hwnd, "ALPHA", a); fade.set = a end
end

local HOLD_FRAMES = 3   -- frames without pictures when it docks or floats: see D.hold in Draw.lua
local hold_pixels = 0
local function frame(dt)
  -- Cursor position without relying on the window, which ignores the mouse when the
  -- cursor isn't on the buddy
  local mx, my = ImGui.PointConvertNative(ctx, reaper.GetMousePosition())

  local flags = ImGui.WindowFlags_NoCollapse | ImGui.WindowFlags_NoScrollbar
    | ImGui.WindowFlags_NoScrollWithMouse | ImGui.WindowFlags_NoFocusOnAppearing | ImGui.WindowFlags_NoNav
  if not docked then
    flags = flags | ImGui.WindowFlags_NoTitleBar | ImGui.WindowFlags_NoBackground
      | ImGui.WindowFlags_NoResize | ImGui.WindowFlags_NoMove
    -- Empty corners let clicks through to REAPER
    if not (over or press or grab or menu_open) then flags = flags | ImGui.WindowFlags_NoMouseInputs end
    ImGui.SetNextWindowSize(ctx, (char.width + SIDES * 2) * prefs.size, (char.height + ABOVE) * prefs.size)
    if move_here then
      ImGui.SetNextWindowPos(ctx, mx - (char.width / 2 + SIDES + char.face[1]) * prefs.size,
        my - (char.height + ABOVE - char.ground + char.face[2]) * prefs.size)
      move_here = false
    end
    if grab then ImGui.SetNextWindowPos(ctx, mx + grab.dx, my + grab.dy)
    elseif back_x then ImGui.SetNextWindowPos(ctx, back_x, back_y) end
  end
  back_x, back_y = nil, nil
  if set_dock then
    hold_pixels = HOLD_FRAMES
    ImGui.SetNextWindowDockID(ctx, set_dock)
    if set_dock == 0 and float_x then ImGui.SetNextWindowPos(ctx, float_x, float_y) end
    set_dock = nil
  end
  D.hold = hold_pixels > 0; X.hold = D.hold
  hold_pixels = math.max(0, hold_pixels - 1)

  ImGui.PushStyleVar(ctx, ImGui.StyleVar_WindowPadding, 0, 0)
  ImGui.PushStyleVar(ctx, ImGui.StyleVar_WindowBorderSize, 0)
  ImGui.PushStyleColor(ctx, ImGui.Col_WindowBg, prefs.dock_bg << 8 | 0xFF)   -- only drawn when docked
  local visible, open = ImGui.Begin(ctx, TITLE, true, flags)
  ImGui.PopStyleColor(ctx)
  ImGui.PopStyleVar(ctx, 2)
  if not open then running = false end
  if not visible then return end

  docked = ImGui.IsWindowDocked(ctx)
  local dock_id = docked and ImGui.GetWindowDockID(ctx) or 0
  if dock_id ~= dock then dock = dock_id; set_ext("dock", dock) end

  wx, wy = ImGui.GetWindowPos(ctx)
  if not docked then float_x, float_y = wx, wy end
  local x0, y0 = ImGui.GetCursorScreenPos(ctx)
  local w, h = ImGui.GetContentRegionAvail(ctx)
  local scale = math.max(0.1, docked and math.min(w / char.width, h / char.height) or prefs.size)
  local gx, gy = x0 + w / 2, y0 + (docked and (h + char.height * scale) / 2 or h) - char.ground * scale
  local ux, uy = (mx - gx) / scale, (my - gy) / scale   -- cursor in buddy units

  -- Left off screen, by a drag, a bigger size or an unplugged monitor: come back where it can be reached
  if not docked and not press then
    local half = char.width * 0.35 * scale   -- the body; the rest is room for waving arms
    local dx, dy = off_screen(gx - half, gy + char.top * scale, gx + half, gy + 10 * scale)
    if math.abs(dx) >= 1 or math.abs(dy) >= 1 then back_x, back_y = wx + step(dx, dt), wy + step(dy, dt) end
  end

  -- Mouse
  local G = Props.GLASS
  local on_glass = not press and buddy.pose.glass > 0.5 and math.abs(ux - G.x) < G.reach and math.abs(uy - G.y) < G.tall
  local on_paw = brain.five and not on_glass and buddy.pose.palm > 0.5 and char.on_paw(buddy.pose, ux, uy)
  over = on_glass and "glass" or on_paw and "paw" or char.hit(buddy.pose, ux, uy)
  local hovered = over and ImGui.IsWindowHovered(ctx)
  if hovered and on_glass then
    ImGui.SetMouseCursor(ctx, ImGui.MouseCursor_Hand)
    if ImGui.IsMouseClicked(ctx, 0) or ImGui.IsMouseClicked(ctx, 1) then ImGui.OpenPopup(ctx, "timer")
    elseif timer.phase ~= "off" and not menu_open then
      local cc, vc = theme.Push(ctx)
      ImGui.SetTooltip(ctx, timer:status(os.time()) .. "\nClick: timer menu")
      theme.Pop(ctx, cc, vc)
    end
    hovered = false   -- the rest is for the buddy itself
  end
  if hovered and ImGui.IsMouseClicked(ctx, 0) then press = {x = mx, y = my, emote = cmd_down(), on = on_paw and "paw" or char.touch(buddy.pose, ux, uy)} end
  if press and not ImGui.IsMouseDown(ctx, 0) then
    if not grab then
      local present = activity == "gift" and progress:present()
      if press.on == "paw" then high_five()
      elseif present then open_present(present)
      elseif press.emote then perform(emote)
      elseif buddy.clip ~= "five" then pet(press.on) end   -- a second click doesn't cut it short
    end
    press, grab = nil, nil
  elseif press and not grab and not docked and (mx - press.x) ^ 2 + (my - press.y) ^ 2 > 36 then
    grab = {dx = wx - press.x, dy = wy - press.y}
  end
  if hovered and ImGui.IsMouseDoubleClicked(ctx, 0) and buddy.clip ~= "five" and not on_paw then perform(emote) end
  if hovered and ImGui.IsMouseClicked(ctx, 1) then ImGui.OpenPopup(ctx, "menu") end
  if hovered then ImGui.SetMouseCursor(ctx, ImGui.MouseCursor_Hand) end

  -- What clicks do, after resting on it for a moment. Not again until the cursor leaves.
  if not hovered then hover_t = 0
  elseif press or menu_open or ImGui.IsMouseClicked(ctx, 1) then hover_t = 100
  elseif mx == last_mx then hover_t = hover_t + dt
  elseif hover_t < 1.2 then hover_t = 0 end
  if hover_t > 1.2 and hover_t < 6 then
    local cc, vc = theme.Push(ctx)
    ImGui.SetTooltip(ctx, on_paw and "Click: high five!" or TIP:format(table.concat({char.ears and "ears, " or "", "nose, belly", char.has_tail() and ", feet and tail" or " and feet"})))
    theme.Pop(ctx, cc, vc)
  end

  local vx = last_mx and dt > 0 and (mx - last_mx) / dt / scale or 0
  last_mx = mx
  drag_vx = drag_vx + (vx - drag_vx) * math.min(1, dt * 12)

  local now = reaper.time_precise()
  local event = session:update(now)
  local play = session.play
  local recording = play & 4 == 4 or dev_recording
  local date = os.date("*t")
  local hour = dev_hour or date.hour + date.min / 60
  progress:together(os.time())
  if event.rendered then progress:earn("render", os.time()); progress:count("renders", 1) end
  if event.saved then progress:earn("save", os.time()); progress:count("saves", 1) end   -- only if there was something to save: see Session.lua
  if event.recorded and event.recorded > 5 then progress:earn("record", os.time()); progress:count("recorded", event.recorded) end
  if event.marked then progress:count("marks", 1) end
  if event.edited and now - edit_t >= 1 then progress:count("edits", 1); edit_t = now end   -- at most one a second, so a script can't rush it
  progress:update(dt, now, {change = reaper.GetProjectStateChangeCount(0), cursor = reaper.GetCursorPosition(),
                            playing = play & 1 == 1, recording = recording,
                            late = Rest.past(hour, prefs.bedtime) and os.time() or nil})
  if dev_event == "saved" then event.saved = true
  elseif dev_event == "rendered" then event.rendered = 30
  elseif dev_event == "short" then event.rendered = 1
  elseif dev_event == "recorded" then event.recorded = 30
  elseif dev_event == "edited" then event.edited = true; for _ = 1, 19 do brain:update(now, {edited = true}) end
  elseif dev_event == "opened" then opened = true; set_ext("greeted", 0)
  elseif dev_event == "marker" or dev_event == "region" then event.marked = dev_event
  elseif dev_event == "level" then progress.leveled = progress.level
  elseif dev_event == "muted" or dev_event == "soloed" or dev_event == "phased" then event[dev_event] = true end
  dev_event = nil

  local notes = played_notes()
  if dev_notes then notes, dev_notes = dev_notes, nil end

  -- Reactions turned off in Settings: the buddy doesn't hear about what they react to.
  -- Progress has already counted saves, renders and recordings above.
  if not prefs.react_save then event.saved = nil end
  if not prefs.react_render_done then event.rendered = nil end
  if not prefs.react_clap then event.recorded = nil end
  if not prefs.react_edits then event.edited = nil end
  if not prefs.react_markers then event.marked = nil end
  if not prefs.react_phase then event.phased = nil end
  if not prefs.react_mute then event.muted = nil end
  if not prefs.react_solo then event.soloed = nil end
  if not prefs.react_greet then opened = false end
  local keys = prefs.react_keys and notes or {}

  local mouse_x, mouse_y = reaper.GetMousePosition()
  local busy = play & 1 == 1 or recording or session.rendering
  local woke = rest:update(os.time(), {
    mouse = dev_nomouse and 0 or mouse_x * 100000 + mouse_y, change = reaper.GetProjectStateChangeCount(0), cursor = reaper.GetCursorPosition(),
    busy = busy or #notes > 0, away = reaper.JS_Window_GetForeground ~= nil and not (reaper.JS_Window_GetForeground() or reaper.JS_Window_GetFocus()),
    hour = hour, bedtime = prefs.late and prefs.bedtime or nil,
    breaks = prefs.breaks and timer.phase == "off",   -- the timer has its own
  })
  timer:update(os.time(), rest.asleep)
  if goodnight and now - goodnight > 5 then running = false end

  -- Over 0 dB on the master, which is where clipping is for real: tracks have headroom to spare
  local clipped = prefs.clipping and play & 1 == 1 and not recording and master_db() > 0 or dev_clip
  dev_clip = false

  local tool = watch.update(now)
  if tool and prefs["react_" .. tool] == false then tool = nil end
  local dozing = prefs.react_doze and rest.asleep

  -- How to react to all that
  local present = progress:present()
  local act = brain:update(now, {
    opened = opened, clock = os.time(), greeted = get_num("greeted", 0),
    recording = recording, hands = grab ~= nil or now < hands_until or goodnight ~= nil,
    leveled = progress.leveled ~= nil, present = present ~= nil,
    rendering = prefs.react_render_wait and session.rendering, rendered = event.rendered, fives = prefs.react_five, saved = event.saved,
    recorded = event.recorded, edited = event.edited, marked = event.marked, flags = #buddy.flags,
    bell = timer.due and timer.phase or nil, settling = timer:settling(os.time()),
    tool = tool, notes = #keys, clip = buddy.clip, clipped = clipped,
    muted = event.muted, soloed = event.soloed, phased = event.phased,
    asleep = dozing, woke = prefs.react_doze and woke, due = rest.due, stage = rest.stage, busy = busy,
  })
  opened = false
  if progress.leveled then new_level, progress.leveled = progress.leveled, nil end
  if act.stop then
    if reaction and buddy.clip == reaction then buddy.clip = nil end
    expressions:clear()
  end
  if act.plant then buddy:plant(act.plant) end
  if act.clip then buddy:play(act.clip); reaction = act.clip end
  if act.show then expressions:show(act.show) end
  if act.confetti then throw_confetti() end
  if act.greeted then
    set_ext("greeted", os.time())
    if rest.sleepy > 0 then buddy.next_yawn = buddy.t + Motion.length("wave") + 0.8 end   -- up late: hi, then a yawn
  end
  if act.rested then rest:reminded(os.time()) end
  if act.bell == "focus" then
    local round = timer.round
    progress:count("rounds", 1)
    next_phase()
    say(("Round %d done!\nTime for a %d minute break"):format(round, timer.length // 60), 7)
  elseif act.bell == "break" then
    next_phase()
    say(("Ready for round %d?"):format(timer.round + 1), 7)
  end
  if act.level then
    if not present then buddy:play("cheer"); reaction = "cheer" end
    say(("Friendship level %d!"):format(new_level) .. (present and "\nThis is for you!" or ""), 6)
  end

  activity = dev_activity or brain.activity
  local pose = buddy:update(dt, {
    activity = activity, keys = keys,
    pan = prefs.react_pan and (dev_pan and now - dev_pan[2] < 1.5 and dev_pan[1] or session.pan) or nil,
    fader = prefs.react_fader and (dev_fader and now - dev_fader[2] < 1.5 and dev_fader[1] or session.fader) or nil,
    width = prefs.react_width and (dev_width and now - dev_width[2] < 1.5 and dev_width[1] or session.width) or nil,
    zoom = prefs.react_zoom and (dev_zoom and now - dev_zoom[2] < 1.5 and dev_zoom[1] or session.zoom) or nil,
    beat = prefs.groove and play & 1 == 1 and not recording and reaper.TimeMap2_timeToQN(0, reaper.GetPlayPosition()) or nil,
    knob = prefs.react_knob and (dev_knob and now - dev_knob[3] < 2 and {value = dev_knob[1], up = dev_knob[2]} or session.knob) or nil,
    sway = prefs.react_sway, perk = prefs.react_perk, startle = prefs.react_startle, cans = prefs.react_cans,
    holding = worn_items.hand ~= nil, turning = Accessories.turns(worn_items),
    five = brain.five,
    playful = prefs.react_swipe and not (over or press or menu_open or shop.open or settings.open) and now >= hands_until
      and not brain:reacting(now) and not (reaper.JS_Mouse_GetState and reaper.JS_Mouse_GetState(3) ~= 0),   -- not while dragging something
    mouse_x = ux - char.face[1], mouse_y = uy - char.face[2],
    dragging = grab ~= nil, drag_vx = drag_vx,
    playing = play & 1 == 1, recording = recording, edited = event.edited, db = play & 1 == 1 and master_db() or -150,
    sleepy = rest.sleepy, cap = rest.stage >= 2, asleep = dozing, tuck = goodnight ~= nil,
    glass = timer.phase ~= "off" and {sand = timer:sand(os.time()), calm = timer.phase ~= "focus",
                                      paused = timer.paused ~= nil, ready = timer.phase == "ready"} or nil,
  })

  -- Music notes float up from the synth while it plays along
  if activity == "keys" and #keys > 0 and buddy.prop == "keys" and pose.prop > 0.9 and now - note_t > 0.3 then
    local side = math.random() < 0.5 and -1 or 1
    expressions:note(side * math.random(52, 72), -62 - math.random(0, 20))
    note_t = now
  end

  -- Working out the drawing is most of the CPU use, so reuse the last one until something
  -- has moved by about half a pixel. Breathing needs about a third of the frames.
  local dl = ImGui.GetWindowDrawList(ctx)
  local hat = Accessories.hides_hair(worn_items, pose)
  if colors.hat ~= hat then colors.hat, drawn.colors = hat, nil end
  if drawn.gx == gx and drawn.gy == gy and drawn.scale == scale and drawn.colors == colors
    and drawn.spots == show_spots and drawn.prop == buddy.prop and drawn.grab == (grab ~= nil)
    and Motion.distance(pose, drawn.pose) * scale < 0.5 then
    D.replay(dl)
  else
    D.begin(dl)
    D.translate(gx, gy)
    D.scale(scale)
    char.draw(D, colors, pose, not grab, attach)
    local function scene() Props.scene(D, pose, buddy.flags, colors) end
    if char.pixelate then char.pixelate(D, 2, scene) else scene() end
    drawn.gx, drawn.gy, drawn.scale, drawn.colors = gx, gy, scale, colors
    drawn.spots, drawn.prop, drawn.grab = show_spots, buddy.prop, grab ~= nil
    for k, v in pairs(pose) do drawn.pose[k] = v end
    redraws = redraws + 1
  end

  expressions:update(dt, goodnight and (now - goodnight > 1 and "zzz" or nil) or not goodnight and brain.hold or nil)
  if #confetti > 0 or expressions:active() then
    X.begin(dl)
    X.translate(gx, gy)
    X.scale(scale)
    local function effects()
      draw_confetti(dt)
      if not recording then expressions:draw(X, char, pose, colors, Accessories.over_head(worn_items, pose), bubble ~= nil) end
    end
    if char.pixelate then char.pixelate(X, 1, effects) else effects() end
  end

  draw_bubble(dl, dt, gx, gy + (char.top - 18) * scale, x0, x0 + w, scale)
  apply_fade(dt, now, brain:reacting(now) or bubble ~= nil or #confetti > 0 or activity == "gift" or brain.five
    or over ~= nil or press ~= nil or grab ~= nil or menu_open or now < hands_until or goodnight ~= nil)

  menu_open = false
  for id, contents in pairs({menu = menu, timer = timer_menu}) do
    if ImGui.IsPopupOpen(ctx, id) then
      menu_open = true
      local cc, vc = theme.Push(ctx)
      ImGui.PushStyleVar(ctx, ImGui.StyleVar_WindowPadding, 8, 8)
      if ImGui.BeginPopup(ctx, id) then contents(); ImGui.EndPopup(ctx) end
      ImGui.PopStyleVar(ctx)
      theme.Pop(ctx, cc, vc)
    end
  end

  ImGui.End(ctx)
end

-- ReaImGui 0.10 closes the context when a picture changes while nothing reaches the screen
-- (see D.hold in Draw.lua), and it shows its own error window. paused stops that when REAPER is
-- hidden, but only with js_ReaScriptAPI. Either way, start over with a new one, where it was.
local function context_lost()
  if ImGui.ValidatePtr(ctx, "ImGui_Context*") then return end
  local shop_open = shop.open
  new_context()
  new_ui()
  if shop_open then shop.show() end
  press, grab = nil, nil
  if docked then set_dock = dock elseif float_x then back_x, back_y = float_x, float_y end
  hold_pixels = HOLD_FRAMES
end

local main_hwnd = reaper.GetMainHwnd()
local function loop()
  context_lost()
  -- Only js_ReaScriptAPI can tell. Without it, a hide still costs ReaImGui's error window,
  -- but context_lost brings the buddy back
  paused.on = reaper.JS_Window_IsVisible and not reaper.JS_Window_IsVisible(main_hwnd) or false
  local now = reaper.time_precise()
  local dt = math.min(0.1, now - last_t)
  last_t = now
  dev_commands()
  reaper.SetExtState(EXT, "alive", tostring(now), false)
  if reaper.GetExtState(EXT, "open_shop") ~= "" then   -- from "ReaBuddy Shop and Wardrobe.lua"
    reaper.DeleteExtState(EXT, "open_shop", false)
    shop.show()
  end
  frame(dt)
  shop.draw()
  settings.draw()
  frames = frames + 1
  cost = cost + ((reaper.time_precise() - now) * 1000 - cost) * 0.03
  reaper.SetExtState(EXT, "dev_state", ("press=%s grab=%s over=%s clip=%s five=%s palm=%.1f activity=%s show=%s timer=%s fade=%.2f flags=%d db=%.0f cost=%.2fms frames=%d redraws=%d"):format(
    press ~= nil, grab ~= nil, over, buddy.clip, brain.five, buddy.pose.palm, activity, expressions.id or expressions.holding, timer.phase == "off" and "off" or timer:status(os.time()), fade.shown, #buddy.flags, master_db(), cost, frames, redraws), false)
  if running then reaper.defer(loop) end
end

-- Running the action again closes the buddy, and the toolbar button shows its state.
if reaper.set_action_options then
  reaper.set_action_options(1 | 4)
end
reaper.atexit(function()
  reaper.DeleteExtState(EXT, "alive", false)
  progress:save()
  settings.flush()
  if reaper.set_action_options then reaper.set_action_options(8) end
end)
reaper.defer(loop)
