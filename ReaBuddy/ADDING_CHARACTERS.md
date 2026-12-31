# Adding to ReaBuddy

## A new character

A character is a **species** in one of the families. The family file does the hard part (body, arms, face, every reaction); the species file supplies what makes the animal itself, usually 50 to 100 lines.

| Family | Builder | Good one to copy | The idea |
|---|---|---|---|
| Softies | `Plush.lua` | `PlushFox.lua` | Plush toy. No outlines, short clean fur, tiny face. Each animal has its own fabric (`fluff`, `curls`) |
| Gearheads | `Gearhead.lua` | `GearBeaver.lua` | Animal built from audio gear, with a screen for a face. Ears or tail should *be* a piece of gear, and ideally do something during playback |
| Punks | `Punk.lua` | `PunkBear.lua` | Graffiti. Loud flat color, thick ink, neon paint outline, its own outfit. No real logos or political symbols |
| Classic | `RoundBody.lua` | `Fox.lua` | Round, soft outline, big eyes. Simple shapes; the ears, muzzle and tail do the work |
| Polygons | `Polygon.lua` | `PolygonBear.lua` | Low-poly 3D, like a PlayStation 1 game. The face is a small painted texture; ears, snout and tail are simple solids |

All in `Lib/Characters/`.

1. **Pick the two or three features that say the animal** at thumbnail size: a fox is ears, cheeks and tail; a beaver is teeth and tail. Put the detail there and keep the rest plain.
2. **Copy a species file** from the family and change it. The comment at the top of the family file lists what it can supply.
3. **Register it** in `Lib/Characters.lua`: add the id to `order` and a line below. Ids go in the save file, so never rename one. It's sold in the shop for `price` points unless it's in `free`.
4. **Draw the check sheet** (no REAPER needed) and look at it:
   ```
   HEIGHT=2800 DevTools/ReaBuddy/sheet punk_fox out.png
   ```
   It shows every pose, emote and skin, plus small sizes, using the real code. Fix anything it prints as leaving the canvas with `width` and `height`.
5. **Check the graphics over its head**: `HEIGHT=19000 DevTools/ReaBuddy/sheet expressions out.png`. They sit above `top`.
6. **Check it working**: `HEIGHT=19000 DevTools/ReaBuddy/sheet working out.png`. Headphones should sit over the ears, which comes from `fit.buds`, or for animals without ears on the sides without crossing the eyes (`fit.cans`, `cans_y`, `cans_arch`), and paws should meet when clapping.
7. **Check it resting**: `HEIGHT=19000 DevTools/ReaBuddy/sheet resting out.png`. The nightcap shouldn't cover an eye (`fit.cap`), and the blanket should cover the feet (`fit.blanket`).
8. **Check petting**: `HEIGHT=16000 DevTools/ReaBuddy/sheet petting out.png` (`ONLY=fox` for one animal). Dots show what counts as its nose, ears, belly, feet, tail and head. They come from `nose`, `hit`, `fit.buds`, the style's `feet`, and the tail's own drawing (`tail`, or `back` for Gearheads, Punks and Softies). Add `p.tail` to the tail's rotation so it can wag, and set `tail = false` if that `back` isn't a tail. `sheet swipe` shows it reaching for the cursor with either paw, and `sheet five` its open paw for a high five, which should be clear of its ears.
9. **Check it wearing things**: `HEIGHT=88000 DevTools/ReaBuddy/sheet outfits out.png`. Adjust with `fit`. Earbuds go in the ears (`fit.buds`): `HEADS=1 HEIGHT=3000 DevTools/ReaBuddy/sheet buds out.png` shows them close up.
10. **Try it in REAPER**: `rt run ReaBuddy/ReaBuddy.lua`, then use the dev commands below.

### Polygons are checked in REAPER

Their 3D is worked out by ReaImGui (`Lib/Raster.lua`), so the sheets and `media` can't draw them. Use the gallery instead, which opens a window in the test REAPER and takes a picture of it:

```
DevTools/ReaBuddy/gallery out.png "poly_fox gold" "poly_cat head=crown eyes=shades" "poly_bear yaw:3.1 mouth_open:1"
```

Each one is a character, then a skin, accessories and pose values if you like. Look at it from the back (`yaw:3.1`), yawning, petted (`eye_happy:1`) and startled (`eye_open:1.3 ear_perk:1.2`). Units are the same, but y goes up and z comes toward you. A redraw takes about 1 to 1.7 ms.

### What to look for on the sheet

- Rest, small size: can you tell what animal it is?
- Petted, yawn, cheer: are the paws where they should be, and is the face still visible?
- Magnifying glass: is it over the eye? If not, set `hands = {peer = {...}}`.
- Box, easel and scissors (`sheet props`): do the paws line up, and does the easel stay inside the canvas?
- Hourglass and flags (`HEIGHT=13500 DevTools/ReaBuddy/sheet timer out.png`): does the paw reach them, and do they stay inside the canvas?
- Startled and swung: does anything come apart or cross over, like long ears?
- Skins: does the face still read on the darkest and lightest?

The sheet can't show one thing: REAPER only smooths the edges of fills whose points run clockwise. To mirror a shape, use `D.push(); D.scale(-1, 1)` rather than negating its x values, which reverses the order.

### Keep it cheap

The sheet prints the drawing calls. Up to about 165 calls and 2300 points is fine, which is about 1.0 to 1.6 ms a frame in REAPER. Compare ms per frame (in `dev_state`), not CPU %, which shifts with the Mac's clock speed.

## A new skin

Add an entry to the species' `skins`; the first is the default. Natural colors are free. `special = true` means it has to be unlocked:

- With a `price`, it's sold in the shop. One purchase unlocks it for every character, so they all need it.
- Without a price, it's a level present, listed in `REWARDS` in `Progress.lua`.

To add a look in all five styles at once, use `Lib/Skins.lua` instead: `LOOKS` is for one animal and `SPECIAL` is for everyone. You give it colors by what they're for, and it fills in each style's own names. The comment at the top lists them.

A color can also be a finish from `Lib/Finish.lua`: metal, foil, a gradient over the whole figure, or a pattern of marks. Each band or mark is another drawing call, and Softies cost the most because of their scalloped edges. Keep new ones under about 2 ms a frame on `plush_redpanda`.

- `HEIGHT=2900 DevTools/ReaBuddy/sheet skins_fox out.png` shows one animal in every skin and style.
- `HEIGHT=15500 DevTools/ReaBuddy/sheet finishes out.png` shows everyone moving about in the finishes.
- `lua DevTools/ReaBuddy/test_skins.lua` checks that ids are unique and everyone has the special ones.

## A new accessory

Add an entry to `Lib/Accessories.lua`; the comment at the top explains the options. Draw hats with the head below y = 0, neckwear centered on y = 10, and held things around the paw at 0,0.

1. `HEIGHT=31000 DevTools/ReaBuddy/sheet items out.png` shows every accessory by itself and on one of each style.
2. Add it to `OUTFITS` in `DevTools/ReaBuddy/sheet.lua` and check the outfits sheet, since it has to fit everyone.
3. For something held, `HEIGHT=9600 DevTools/ReaBuddy/sheet held out.png` shows it in action.
4. If it could just as well be another color, give it `colors = shades(...)`: its own color first, then up to five from `DYES`, and draw with `c.fill`, `c.edge` and so on. `HEIGHT=6500 DevTools/ReaBuddy/sheet colors out.png` shows them all.

Without a price it has to be earned: add it to `MILESTONES` in `Lib/Progress.lua`. `lua DevTools/ReaBuddy/test_progress.lua` checks that everything is either sold or earned.

## A new emote

Add an entry to `EMOTES` in `Lib/Motion.lua`. `move(q, s, t, n)` sets pose numbers, with `s` as the character's hand spots. Move hands relative to those spots, never to fixed positions, so every body can do it. `check` lists the moments to put on the sheet. `quick = true` lets paws keep up with fast moves, and `flips = true` is for going head over heels with `over`. Things it holds or blows up go in `Lib/EmoteProps.lua`. See it on everyone with `EMOTE=<id> DevTools/ReaBuddy/sheet emote out.png`.

## A new prop for a tool

Draw it in `Lib/Props.lua`, add how it's used to `ACTS` in `Lib/Motion.lua`, and the window title to `Lib/Watch.lua`.

## A new expression

The graphics over its head are in `Lib/Expressions.lua`: add a shape to `ICONS`, pixels for the Gearheads to `PIXELS`, how long it shows to `LENGTH`, and its id to `E.IDS`. The finish for each style is automatic. Check it with `HEIGHT=19000 DevTools/ReaBuddy/sheet expressions out.png`.

When it shows is decided in `Lib/Brain.lua`; add the case to `DevTools/ReaBuddy/test_brain.lua`.

## The README's pictures

After changing how something looks, run `DevTools/ReaBuddy/media` to remake them all, or `DevTools/ReaBuddy/media ReaBuddy/images hero skins` for some. `DevTools/ReaBuddy/gallery media` remakes the ones with Polygons. New moments and accessories go in `DevTools/ReaBuddy/media.lua`. It runs the real code, so the GIFs match what REAPER shows. The shop, settings and docked pictures are screenshots.

## Dev commands

```
rt eval 'reaper.SetExtState("SPS_ReaBuddy", "dev", "char=gear_fox", false)'
```

| Command | Does |
|---|---|
| `char=<id>`, `skin=<id>` | Switch, even if it's not unlocked (a skin must be) |
| `friendship=<n>` | Set friendship and points, and forget everything unlocked |
| `points=<n>` | Set points to spend, keeping friendship and everything unlocked |
| `shop=<tab, item or buy/use>` | Open the shop, for example `shop=Outfits`, `shop=wear:cape`, `shop=wear:cape.blue` (clicks its blue dot), `shop=buy` |
| `wear=<id>`, `wear=<id>.<color>`, `wear=hand:` | Wear something, even if it's not unlocked; empty a slot (`head:`, `eyes:`...) |
| `count=renders:100` | Add to a total for milestones: `renders`, `saves`, `recorded` (seconds), `nights`, `minutes`, `rounds`, `marks`, `edits`, `pets` or `fives`. `count=days:365` sets how long ago you met |
| `settings`, `dock=-1`, `dockbg=334455` | Open the settings; dock it (`0` floats it again); try a docked background |
| `activity=notes`, `search`, `gift` | Act as if that tool had focus; empty to stop |
| an emote or clip, like `disco` or `yawn=0.5` | Play it, or freeze it partway |
| `show=<expression>` | Show a graphic, like `show=star` |
| `event=saved`, `rendered`, `short`, `recorded`, `edited`, `opened`, `level` | Act as if that just happened. `short` is a short render, `edited` a burst of edits |
| `recording=1`, `recording=0` | Act as if recording |
| `nomouse=1`, then `idle=299` | Ignore the mouse, and pretend nobody's been there for that many seconds |
| `worked=91`, `goodnight` | Minutes worked without a break; tuck it in |
| `pet`, `pet=belly` (or `ear_l`, `ear_r`, `nose`, `foot_l`, `foot_r`, `tail`), `hour=23.5`, `spots`, `here`, `quit` | Pet, pretend it's late, mark accessory spots, move to the cursor, close |

These change the saved settings in the test install, so back up `Data/ReaBuddy/save.txt` first if it matters. Friendship and buying have their own tests: `lua DevTools/ReaBuddy/test_progress.lua`.
