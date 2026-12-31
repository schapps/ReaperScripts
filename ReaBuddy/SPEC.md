# ReaBuddy: spec

Status: draft 2, 2026-12-12. Items marked **SPIKE** still need a quick test in REAPER; **TESTED** ones were confirmed by the feel test (REAPER 7.82, macOS).

## What it is

A small animal that lives in a REAPER window, reacts to what you're doing, and cheers you on. Time spent working together builds friendship, and friendship unlocks accessories and special skins to dress it up with.

## Principles

1. **It looks after you.** No hunger, sickness, death or sadness. Come back after a month and it's delighted to see you.
2. **It never interrupts.** No popups, no focus stealing, no sound by default. It reacts in its own window only.
3. **It goes quiet when it matters.** No expressions or tricks while recording.
4. **It rewards showing up, not grinding.** Points come mostly from normal work. Nothing is lost by taking a day off, so there are no streaks.
5. **It stays out of the project.** It only reads project state: no undo points, no dirty flag, nothing saved in the RPP.
6. **It's for everyone who uses REAPER.** Sound designers, editors, podcasters and musicians. Any wording says "session" or "sound", not "song" or "track of the year", and nothing depends on a project having a meaningful tempo.

## Buddies

The bears are free from the start and the rest are bought with points (see Shop). Everyone starts with 200 points to spend (`WELCOME` in `Lib/Progress.lua`), enough for any buddy; saves from before that got them once, marked by `welcome=1`. They're points only, not friendship, so the level still starts at 1. The user picks one, names it, and chooses a skin. Switching animals keeps friendship and accessories. Built: bear, fox, rabbit, frog, beaver, shark, cat, dog, sea otter, red panda, penguin, axolotl, owl, pig, koala, raccoon, turtle.

Characters come in **families**, each with its own art style and cast:

- **Softies**: plush toys (proposed look, replacing the feel-test bear's outlined style). No outlines; the edge is short, soft fur, with only a few fur marks inside so the shapes stay clean. Each animal gets its own fabric: curly for the bear, brushed for the fox, long and fluffy for the rabbit. Small bead eyes set low and wide, a stitched nose and mouth, suede paw pads, visible seams, floppy limbs and a weighted bottom. The face stays tiny, so emotion also comes from the body: ears droop, fur puffs up when startled. Inspired by plush toys in general; don't copy any brand's actual characters.
  - TESTED: the plush bear is built (`Lib/Characters/Plush.lua`, `PlushBear.lua`) and can be picked in the right-click menu under Buddy. It adds about 6-8% of one CPU core in REAPER, against 4-5% for the original bear, which was over the 5% target. Since then the last drawing is reused until something moves by about half a pixel: about 0.95 ms a frame on average instead of 1.45, or roughly 3% of a core. Compare ms per frame, not CPU %, which shifts with the Mac's clock speed. A ReaImGui context that skips a frame is deleted, so frames can't simply be skipped.
- **Gearheads**: animals built like studio gear. Knobs, faders and fins for ears, and a screen for a face that can show expressions, meters or symbols.
- **Punks**: street art. Fat marker lines, spray paint, drips, studs, patches and attitude.
- **Polygons**: low-poly 3D, like a PlayStation 1 game (`Lib/Characters/Polygon.lua`, drawn by `Lib/Raster.lua`). Corners snap to whole pixels, textures are 64 x 64, light is worked out per corner, and colors are 15-bit with a dither. It moves as smoothly as the other styles; a 15 frames a second cap was tried and dropped. ReaImGui has no 3D, so a function it compiles to machine code fills in an image: 1 to 1.7 ms a redraw. Accessories, props and graphics are the usual vector drawings, turned into the same pixels. Hats and scarves don't turn along in a twirl.

Concept art: https://claude.ai/artifact/8dzq3DuTaacA9ndhYoa3C3 (Families page, private).

Each animal has the same abilities and one signature idle move: the pig wiggles its snout, the rabbit flops an ear, the bear scratches its back, the fox curls up in its tail.

## What it does

What's built and what's still to come is under "Development phases".

| Moment | Reaction |
|---|---|
| Script opens | Waves and greets you by time of day |
| Playback | Listens and reacts to the sound: sways with the level, ears perk up at quiet details, startled hop at a sudden, very loud hit (peak over -6 dB, 30 dB over what it's been hearing, at most every 90 s, and not right after pressing play) |
| Recording | Puts on headphones and sits still, with no expressions |
| Recording stops | Claps |
| Project saved | Small thumbs up |
| Render running | Watches with anticipation |
| Render ends | Confetti and a proud dance |
| Marker or region added | Plants a flag; the next few pop up next to it |
| Focus timer | Turns over an hourglass, stretches when a round is done and waves when the break is over |
| Lots of edits in a short time | Squints and mashes at a keyboard |
| Playing a MIDI keyboard | Plays along on a little synth, with music notes floating up |
| Panning a track | Leans and looks that way, arms out for balance; wobbles at hard left or right |
| Setting a track's width | Shows how wide with its paws: apart for wide, together for mono, crossed for flipped |
| Turning an FX parameter | A big knob pops up on its left, and it reaches up and turns it along |
| A fader moved a lot | Way up: whoa, ears up, eyes wide. Way down: tamps it down with a paw, lower the further it goes |
| Zooming the arrange view | Way in: leans in for a curious closer look. Way out: pulls back, eyes wide |
| Flipping a track's polarity | Flips head over heels |
| Muting a track | "Shh": a paw to its mouth |
| Soloing a track | A moment in a spotlight |
| Playback, with grooving on | Sways and nods on the beat (can be turned off) |
| The master clips | Winces with its paws over its ears, under a big red "!" (can be turned off) |
| About 90 minutes of continuous work | Stretches and suggests a break, once |
| No activity for 5 minutes | Dozes off, then wakes happily when you return |
| Late at night | Gets sleepier as the night goes on (see below) |
| Level up | Presents the new accessory or skin as a gift to open |

**Late nights** play out in stages, starting from a bedtime the user can set (default 11 pm) and ending at 5 am:

1. **Bedtime**: the occasional yawn and slow blinks.
2. **An hour later**: changes into pajamas, rubs its eyes, yawns more often.
3. **Two and a half hours later**: nods off, catches itself and pretends it was awake the whole time.

It's company, never a telling-off. A render finishing still gets confetti, just a very sleepy dance. Right-click > **Say goodnight** tucks it in and closes the window. Late nights can be turned off in Settings.

**Expressions, not speech.** The buddy is silent. It shows feelings with its body and with small graphics above its head, like anime characters do (see Phase 1). Spoken lines are deferred and may never be added. The short labels for a level up, a present or a new item stay, since they carry information.

## Interacting

- **Click**: pet it. **Double-click**: it does a trick.
- **Petting by area** (built 2026-12-19, `touch` in `Lib/Characters.lua`, poses in `Lib/Motion.lua`): the belly tickles, more with each click until it laughs itself to tears; an ear gets a scratch that it leans into; the nose is a boop: scrunch, stare, then a delighted rub. Anywhere else is the usual pat on the head. The feet tickle too (built 2026-12-24): the one clicked kicks while it giggles behind a paw, and from the third click on it laughs out loud with both feet going. The tail (same day, found from the character's own tail drawing by `Lib/Tails.lua`) makes it look round, then wag, faster with each click. Animals without ears, or with no tail showing beside the body, don't have those, and an axolotl's gills count as ears. All of them earn the same.
- **Swiping at the cursor** (built 2026-12-19, `SWIPE` and the `swipe` clip in `Lib/Motion.lua`): its eyes already followed a nearby cursor. Keep it moving beside the buddy for 0.7 s and it perks up, crouches, wiggles and bats at it twice with the paw on that side. Then not again for 40 to 90 seconds. Never with the cursor on the buddy (that's for petting), a mouse button down (needs js_ReaScriptAPI), a menu, the shop or settings open, or while recording, asleep, very sleepy or busy with something. Settings > Reactions turns it off. Dev hook: `swipe`.
- **High five** (built 2026-12-19): after the dance for a render of 20 seconds or more, it holds up an open paw for 20 seconds, with a little bounce now and then. Clicking the paw (`on_paw` in `Lib/Characters.lua`) gets a smack, sparkles and a happy hop, and earns the same as petting. Nobody takes it: it just puts the paw down, no disappointment. Other reactions and petting go first and it comes back up after; recording, a new render or a present ends it. Timing is in `Lib/Brain.lua`. Settings > Reactions turns it off. Dev hooks: `event=rendered` to be asked, `five` to give it.
- **Skipped for now** (2026-12-19): throwing it (tumbles, lands dizzy, shakes it off) and the daily treat, with a favorite for each animal.
- **Drag**: pick it up; it dangles, then lands. Let go of it off screen (or unplug its monitor) and it comes back to the nearest screen, so it can always be reached.
- **Right-click**: menu for Wardrobe, Stats, Settings, Say goodnight, Close.
- **Treat**: one per day, from the menu. Purely a bonus; skipping it has no effect.

Any modifier-click gets a tooltip.

## Friendship and unlocks

Two numbers grow together:

- **Friendship** never goes down. It sets the level, and some levels come with a present to open.
- **Points** are for spending in the shop. Buying something never lowers the level. The first 200 are a welcome present, with no friendship.

Nothing is random and nothing costs real money. Built: earning, levels, presents and the save file (`Lib/Progress.lua`). Rainbow fur is the level 3 present, reachable after about 2 to 2.5 active hours.

| Source | Friendship | Daily cap |
|---|---|---|
| Active minute in REAPER | 1 | none |
| Render finished | 5 | 15 |
| Recording finished | 2 | 10 |
| Petting | 2 | 10 |
| Saving a project with unsaved changes | none, 2 points instead | 40 points |

Points are three times friendship (`POINTS` in `Lib/Progress.lua`, raised from 1 on 2026-12-15), so the shop fills faster than the levels go up. Saving is the exception (`spend` in `EARN`): just points, as agreed on 2026-12-19.

A minute is active if the project changed, the transport ran, or the edit cursor moved in the last 2 minutes. Looped playback with no other activity stops counting after 15 minutes.

Going from level *n* to *n+1* costs `60 + 30 × (n − 1)` friendship. Level 2 takes about an hour. At five active hours a day, level 20 takes just under four working weeks. These numbers live in one table so they're easy to tune.

**Skins** change a character's colors, separately from what it wears, so any accessory goes with any skin. Each character has its own list and remembers which one is on.

- **Natural colors and looks made for one animal are free** from the start: panda, calico, tiger shark, watermelon penguin. Built: 49 looks, each in all five styles (`Lib/Skins.lua`).
- **Special skins are earned or bought**, and fit every character: rainbow is a level present and the rest are in the shop. Some are more than flat colors: metal, gradients over the whole figure, and patterns (`Lib/Finish.lua`).

A skin is one fur color, or a list of colors for each body part (ears, head, body, arms, legs). Getting a special skin unlocks it for every character.

**Accessories** are built in five slots (see Shop). Ideas not built yet:

- Face: mustache
- Background: studio, campsite, forest field recording, night sky

**Milestones** (built, `MILESTONES` in `Lib/Progress.lua`) give accessories that aren't sold: golden headphones for 100 renders, golden tape reels for 10 hours of recording, a miner's helmet for working past bedtime on 10 nights, a golden floppy disk on a chain for 1000 saves, a birthday cake after a year, and the golden ones below. A save counts if the project had unsaved changes, past the daily limit on points too, from 0.10.23 on. The shop shows what to do and how far along it is, and each arrives as a present to open. Late nights count even when the sleepy behavior is turned off.

**Golden ones** (agreed 2026-12-19) are a section of their own at the end of each tab. Besides the headphones, reels and floppy: shades for 100 active hours, an hourglass for 100 focus rounds, a flag for 1000 markers or regions, scissors for 5000 edits, a paw medallion for 1000 pets, a glove for 50 high fives, a bow tie for owning 50 accessories, wings for friendship level 20, and a crown for all the others. Anything with an id starting `gold_` counts toward the crown, so adding another one raises its goal; whoever has the crown keeps it. No streaks. A golden microphone for recordings, a keytar for MIDI notes and a clapperboard for an hour-long render were ideas for later.

**Held items** are in the right paw (drumsticks in both). They're put away while the paw is needed: tool props, petting, sleeping, putting headphones on, and clips that aren't in `KEEPS_HELD` in `Lib/Motion.lua`.

## Shop and emotes

Built (`Lib/Shop.lua`, right-click > Shop and wardrobe). It's one window for buying and for dressing up, so it replaces the separate wardrobe. Clicking something owned puts it on straight away, and clicking an outfit piece that's on takes it off. Clicking something not owned tries it on in a live preview, with a button to get it. There are no timers or limited offers.

Cards show at a glance where things stand (`LOOK` in `Lib/Shop.lua`): owned ones are plain with a green check, ones there are points enough for are gold with the price on a tag, and the rest are dimmed with a lock. A locked one is clear while it's being tried on.

| What | Price | Notes |
|---|---|---|
| Buddies | 200 | The five bears are free, one per style |
| Outfits | 30 to 150 | 125 pieces in five slots, each with its own tab: head, glasses, neck, back, held. Any character can wear any of them. Four are earned instead (see Milestones) |
| Special skins | 150 to 500 | 15, from Midnight to Gold, including Ghost of Sparta, Little Robot and Burlap. One purchase unlocks it for every character |
| Emotes | 40 to 120 | 26, of which Twirl and Wave are free. The mic and the bubble gum are in `EmoteProps.lua`, drawn by `Characters.lua` so the shop shows them too. Robot Jump lights `jets`, blue flames under the feet drawn by `Characters.lua` for every style |

- **Loadouts** are whole looks (character, skin, outfit, emote) with a name, kept in the save file and free. They're saved from what's in use, so everything in them is owned; anything that isn't, after a lost save for example, is left off when putting one on. Also in the right-click menu. The shop takes key presses only while a name is being typed.
- **Colors**: 37 outfit pieces whose color isn't the point of them (bow tie, headphones, scarf, but not crown or pearls) come in six colors, with a dot for each on the card. They're free with the piece, and can be tried on before buying it. Each piece remembers its last color, and loadouts keep theirs.
- **Holidays**: 33 pieces for Valentine's Day, St. Patrick's Day, Easter, the Fourth of July, Halloween, Thanksgiving, Hanukkah, Christmas, New Year and Lunar New Year, under their own heading at the end of each slot's tab. They're sold all year, like everything else.
- **Game night**: 26 pieces that nod to favorite games by shape and color only, with no names, logos or exact designs, in their own section after the holidays (`group` in `Lib/Accessories.lua`). The save crystal and siren light use `turns`, the singing blob hops with playback.
- Rainbow stays a level present and is never sold.
- One emote is equipped at a time. Double-click does it, and so does Ctrl+click (Cmd on a Mac) when js_ReaScriptAPI is installed. A tooltip lists what clicks do.
- A hat replaces a character's own hair or headwear. The flower, devil horns and angel halo don't, and they stay on while recording.
- Earbuds go in each ear, at `fit.buds`, or on the sides of the head for animals without ears. They come out for the recording headphones and the nightcap.
- Hats can sit behind what sticks up from a head: a character with `fit.behind` attaches `head_back` before drawing those, and real hats go there instead (every frog, behind its eyes). `fit.hats` moves single hats on one character, and an item's `nudge` moves it on one style.
- **Wigs** are headwear with hair behind the head too (`draw_back`, drawn at `head_back`, which every character attaches before its head). There are Huntress braids, a big wavy mane with two beaded braids, and Soldier spikes, one big spike sweeping up to the side with smaller ones flaring out, each in six hair colors. Ears poke through the spikes (`ears = true`: `hides_hair` gives "ears" and characters draw their ears again over it, unless `species.wig_ears = false`, then attach `head_over` for the wig's `draw_over`, the spikes hanging down over the ears), except on Polygons, whose ears are part of the model. On frogs, with eyes on top of the head, all of it goes behind the head.
- Headphones, including the recording ones, go over ears on top of the head (`fit.ear_cans`, worked out from `fit.buds`), with the band over the top. Animals without ears and the dogs, whose ears hang down, wear them on the sides.
- A day with five active hours earns roughly 900 points. These prices and the free bears are agreed for now (2026-12-12), to adjust after using it for a while.

## Windows

1. **Buddy**: the main window. Floats with no title bar and a transparent background by default, and can be docked. Scales with its size.
2. **Wardrobe**: buddy preview on the left, slots and items on the right. Locked items appear as silhouettes with the level that unlocks them.
3. **Stats**: friendship, time together, renders, recordings, days worked together. Framed as memories, not productivity scores.
4. **Settings** (`Lib/Settings.lua`, right-click > Settings), in two tabs. **General**: size, opacity, docking, docked background color (#282828 by default) and focus timer lengths. **Reactions**: a checkbox for every reaction, all on by default, plus bedtime; the list is `Lib/Reactions.lua`, and `ReaBuddy.lua` leaves out what a turned off reaction would react to, so Brain and Motion never hear about it. Dev hook: `settings=Reactions` opens at a tab. Not built yet: name, reduced motion, start with REAPER, reset.

Wardrobe, Stats and Settings use the shared `Common/ReaImGuiTheme.lua`.

## Art

**Vector art drawn in code** with ReaImGui draw lists, as a simple puppet.

- A character owns its whole look: drawing, size, petting area, and named hand positions ("cheeks", "up", "yawn"). Movement only sends it pose numbers, so a completely different art style can be added later without touching the rest.
- The first four animals share one round body; each supplies only its ears, snout, tail and markings.
- Every character marks the same accessory spots (back, neck, eyes, head, hand), so one accessory fits all of them. A very different style may need its own versions.
- Poses are sets of numbers that blend smoothly. Fur color is a setting, and it stays sharp at any size.

## Technical design

Lua and ReaImGui 0.10, packaged through ReaPack like Rolling Recorder.

```
ReaBuddy/
  ReaBuddy.lua              main action, windows, loop
  ReaBuddy Shop and Wardrobe.lua   second action: asks the main one to open the shop, starting it if needed
  Lib/Session.lua           watches REAPER for saves, edits, recordings and renders
  Lib/Rest.lua              idle time, breaks and bedtime
  Lib/Timer.lua             the focus timer's rounds and breaks
  Lib/Watch.lua             which tool has focus
  Lib/Brain.lua             events -> mood, animation, expressions, with cooldowns
  Lib/Progress.lua          points, levels, unlocks, save file
  Lib/Level.lua             friendship level badge and bar, for the shop and the menu
  Lib/Icons.lua             icons for the menu and the shop's tabs
  Lib/Motion.lua            poses, clips and blending; knows nothing about looks
  Lib/Draw.lua              vector shapes on a ReaImGui draw list
  Lib/Characters.lua        list of characters, and what each one must provide
  Lib/Characters/*.lua      one file per character, plus RoundBody.lua, the shared round body
  Lib/Accessories.lua       accessory drawing and unlock levels
  Lib/Expressions.lua       graphics above the head
```

Brain and Progress make no REAPER calls, so they can be tested with fake events and a fake clock.

**Detecting events** (polled about 4 times a second, separate from drawing):

- Edits: `GetProjectStateChangeCount`
- Play and record: `GetPlayState`
- Sound level: `Track_GetPeakInfo` on the master track, read every frame during playback and smoothed
- Render: `EnumProjects(0x40000000)` returns the project being rendered. **TESTED**: the script keeps running during a normal render. A render started from inside another script freezes all scripts until it's done, so the buddy misses it. `GetPlayState` says "playing" during a render, so check for rendering first.
- Finished or cancelled: **TESTED**. `RENDER_STATS` is filled in *while* rendering, so it can't be read the moment a render ends. A finished render stops "playing" right away and keeps its stats, even if its window stays open. A cancelled one keeps "playing" until its window closes, and only then are the stats cleared. So wait for the play state to stop, then look at the stats (`Lib/Session.lua`).
- Save: `IsProjectDirty` goes from dirty to clean while `GetProjectStateChangeCount` stays the same. **TESTED**: undoing back to the saved state leaves the project dirty, so it isn't mistaken for a save.
- Recording: **TESTED**. `GetPlayState` only knows about the tab in front, so use `GetPlayStateEx` on the project that started recording.
- Edits: **TESTED**. `GetProjectStateChangeCount` also goes up for selections, sometimes without an undo point. It doesn't for moving the cursor, zooming or playback.
- Switching project tabs resets the baselines, so a switch is never mistaken for an edit or a save.

**Saving progress**: one file in the REAPER resource folder under `Data/ReaBuddy/`, with a version number. Written every few minutes, on level up and on exit, to a temp file first and then renamed. The previous copy is kept as a backup. Everything stays on the user's machine.

**Single instance**: running the action again toggles the buddy off, so two copies never write the same save file.

**Start with REAPER**: opt-in. It adds a clearly marked block to `__startup.lua`, and turning it off removes only that block.

**Window behavior**: no collapse button, since collapsing a ReaImGui window can corrupt its state until REAPER restarts. After petting the buddy, the spacebar must still control REAPER's transport: the ImGui context uses `ConfigFlags_NoKeyboard` for this. **TESTED** with real clicks.

**Performance**: target under 5% of one core, all day. **TESTED**: an empty ReaImGui window already costs about 1%, and the feel-test bear added roughly 1-6% in noisy measurements, at about 1 ms per frame. ReaImGui closes a window that skips frames, so we can't save CPU by drawing less often; keep each frame cheap instead.

## Build order

1. **Feel test**: one bear in a floating and docked window, with idle, blink, petting, a yawn and reacting to playback. Resolve every SPIKE here. Continue only if it's charming.
2. **Reactions**: the watcher and all moments in the table, split into the three development phases below.
3. **Friendship**: points, save file, level-up gift, wardrobe with 6 accessories.
4. **Content**: all four animals, the full accessory set, stats, settings.
5. **Release**: README with screenshots and a GIF, ReaPack package.

## Not in the first release

Sound effects, mini-games, multiple buddies at once, sharing or leaderboards, user-made accessories, AI chat.

## Decisions

- **Name**: ReaBuddy. Roadie was dropped because it leans toward music.
- **Art**: drawn in code, in five families: Classic, Softies, Gearheads and Punks are vector, and Polygons are 3D.
- **Home**: floating with a transparent background by default.
- **Break reminders**: on by default, once per 90 minutes.
- **Speech**: deferred (2026-12-12). Silent, with graphics above the head instead.

## Reacting to the tool in use

The buddy joins in with what you're doing: in The Last Renamer it takes out a notepad and pencil, and in ReaStart Dashboard, the Media Explorer and nvk_SEARCH it looks around through a magnifying glass. In Create Subproject and Subproject Manager it carries a cardboard box labeled SUBPROJ, in rodilab's Color palette it paints a rainbow on an easel, and in Dynamic split items it cuts up an item with scissors.

- **Focus, not open windows.** Many scripts stay docked all day, so only the focused window counts (`Lib/Watch.lua`). It must keep focus for 0.6 s. The buddy carries on for 4 s afterward, so hopping to the arrange view and back is calm.
- **Short.** It writes for a few seconds, then mostly holds the pad and jots a line now and then. Nothing while recording.
- Props live in `Lib/Props.lua`; tools are a list of window titles in `Watch.lua`. ReaStart's windows have no titles, so it's recognized by its toggle action and, when docked, its docker. Giving those windows titles in the extension would be simpler and sturdier.
- Needs js_ReaScriptAPI. Without it there are no reactions and no errors.
- Ideas: broom (Project Cleanup), stethoscope (Project Health Monitor), boom mic (Rolling Recorder), tea during long renders. Props could be earned by using the tool for the first time.

## Cast

Each of the five styles (Classic, Softies, Gearheads, Punks, Polygons) has the same seventeen animals: bear, fox, rabbit, frog, beaver, shark, cat, dog (a beagle), sea otter, red panda, penguin, axolotl, owl, pig, koala, raccoon and turtle. That's 85 characters. The cat is inspired by Toro Inoue, but must stay its own design: it has its own tail, paws, outfits and name. `ADDING_CHARACTERS.md` is the guide for adding more.

## Development phases

The moments still to build, in three phases. Each one is usable on its own.

**Already built:** reacting to playback, yawning and drooping late at night, presents and confetti when one is opened, the notepad, magnifying glass, box, easel and scissors, and all three phases below.

### Phase 1: Expressions and everyday moments (built)

**Expressions** (`Lib/Expressions.lua`): small graphics that pop up above or beside the head, hold for a moment, then fade.

| Graphic | Meaning | Used for |
|---|---|---|
| Sparkles | Delighted | Greeting, finished render |
| Hearts | Loved | Petting |
| ! | Surprised | Sudden loud sound, waking up |
| ? | Curious | Now and then while searching with the magnifying glass |
| Star | Well done | Saving, finished recording |
| Sweat drop | Working hard | Lots of quick edits |
| Three dots | Waiting | Long render |
| Zzz | Asleep | Dozing, nodding off late at night |
| Teacup | Time for a break | Break reminder |

- Vector shapes drawn in code, one at a time, readable at the smallest size. They go above hats and ears (`char.top`).
- One set of shapes in three finishes: stitched felt for Softies, glowing pixels for Gearheads, spray paint for Punks.
- Nothing that reads as anger, sadness or blame, like anger marks or tears.

**Deciding what to show** (`Lib/Brain.lua`): takes events and picks one reaction. No REAPER calls, so it can be tested with a fake clock.

- When moments overlap, the first in this list wins: recording, being picked up or petted, presents and level ups, render, greeting, saving, tool props, quick edits, break reminder, dozing.
- A missed reaction is dropped, not saved for later. Level ups, presents and break reminders wait for a quiet moment.

**Moments**

- **Greeting**: waves with sparkles when the script opens; sleepier late at night. At most once an hour, so restarting the script doesn't repeat it.
- **Saving**: thumbs up with a star. At most once every 10 minutes; other saves get a small nod.
- **Rendering**: watches with anticipation, with three dots if it takes over 20 seconds.
- **Render finished**: confetti, sparkles and a proud dance. Nothing if it was cancelled. Renders under 5 seconds get a short cheer, so batches of small files don't set off constant confetti.

Also built: one confetti party a minute at most, so a render queue gets short cheers after the first. Reactions never interrupt an emote you asked for. `DevTools/ReaBuddy/test_brain.lua` tests the choices, and `DevTools/ReaBuddy/sheet expressions` draws every graphic on everyone.

### Phase 2: Working along with you (built)

- **Recording**: puts on studio headphones and sits still, with no expressions. Shop hats come off until recording ends; the flower, horns and halo stay. If it's already wearing the shop headphones, it keeps them.
- **Recording finished**: takes them off and claps, with a star. Only after recordings over 5 seconds, the same rule as for points. After shorter ones it just takes the headphones off.
- **Quick edits**: takes out a keyboard and mashes at it with a determined squint, and a sweat drop now and then. Each edit sets its paws off hard for a moment; keys under a paw light up. (Rolling up sleeves was tried first and didn't read well.) Starts at 20 edits in a minute and ends 8 seconds after the last one (it was 20, which felt like it never stopped). Quick edits in a row each count: a run of changes counts again for each new item or track, or every half second while stopped (it used to count once, so rapid splitting never got there). Tool props take priority.
- **Playing a MIDI keyboard**: takes out a little synth and plays along, head bopping. Each note brings a paw down on about the right spot (low notes on its left), and that key lights up; music notes float up now and then. Its keys face the buddy, so we see the back, with knobs and a screen. Reads REAPER's MIDI input history (`MIDI_GetRecentInputEvent`), so no track has to be armed. Only note-ons count: knobs, wheels, pedals and devices enabled only for control don't. Starts at 3 notes in 2 seconds, so one button press on a controller doesn't set it off, and ends 4 seconds after the last note. Comes before tool props and render watching, after a present. Playing also counts as being there for dozing off. Dev hook: `notes=60,64,67`.
- **Panning a track**: leans toward where the last touched track is panned, its head and eyes going that way too, more the further it goes, with its arms out for balance like on a tightrope (the arm on that side dips). All the way over, it wobbles with wide eyes and flaps. Straightens up 1.5 s after the pan stops moving. Switching tracks isn't panning, and automation doesn't move the knob, so it doesn't count. Dual pan uses the middle of the two. Not while recording, asleep or in the middle of something. Watched in `Lib/Session.lua`. Dev hook: `pan=-1`.
- **Fader moves**: moving the last touched track's volume 3 dB or more from where the move started gets a reaction, strongest at 12 dB. Up: whoa, with ears up, wide eyes and paws up a little. Down: a paw comes up to its chin, palm down, and presses lower the further it goes, like tamping the sound down, reaching its lap at 21 dB. (A paw cupped behind its ear was tried first and didn't read well.) Lasts while it's moving and 1.5 s after, like panning. Dev hook: `fader=12`.
- **Width**: setting the last touched track's width makes it show how wide with its paws at chest height, like "this big": far apart at 100%, pressed together at mono, crossed over for a flipped image. Its eyes go to its paws. Lasts while it's moving and 1.5 s after, like panning. Dev hook: `width=-0.5`.
- **FX parameters**: turning the last touched FX parameter (track, master or take FX) brings up a big knob on a stand on its left (the flags for markers are on the right); the hourglass, if it's out, tucks away until the knob is gone. It reaches up with its left paw and turns it along: the pointer and a ring of lit ticks follow the parameter's value, so it turns right as it goes up and left as it goes down. Its paw grips just behind the pointer, so the pointer still shows. The knob goes away 2 s after the parameter stops. Only the user's own moves count: not with parameter modulation on, and not with automation while playing. Uses `GetTouchedOrFocusedFX` (REAPER 7), or `GetLastTouchedFX` for track FX on older versions. Dev hook: `knob=0.7`.
- **Zooming**: zooming the arrange view about 1.4 times or more from where the zoom started gets a reaction, strongest at 8 times. In: leans in for a curious closer look, head tilted and dipped, brows up and a small "ooh" (a squint was tried first and looked sinister). Out: pulls back, eyes wide and mouth open. Lasts 1.5 s after the zoom stops. Switching projects isn't zooming. Dev hook: `zoom=-3` (doublings).
- **Polarity**: flipping any track's polarity makes it flip head over heels, turning around its middle with a little hop, and land happy. Dev hook: `event=phased`.
- **Mute and solo**: muting a track gets a "shh", a paw up to its mouth with eyes closed. Soloing one gets a moment in a soft spotlight from above, with a happy bounce. Only for turning them on, not off. All tracks are checked every 0.1 s; adding or removing tracks doesn't count. Dev hooks: `event=muted`, `event=soloed`.
- **Grooving** (Settings > Reactions, on by default; turn it off for projects that never set a tempo): during playback its sway follows the project's beats, one way and back every two, with a nod on each beat. It grooves even to quiet parts.

These reactions to the mixer and plugins come after the activity props, so they take the paws even while it's taking notes or playing keys.
- **The master clips**: over 0 dB on the master during playback, it winces with its paws on the sides of its head and eyes squeezed shut, under a big shaking red "!". At most every 20 seconds, and not while recording or asleep. Only the master counts: tracks mix in floating point, so a track over 0 dB doesn't distort, and loud tracks are normal in sound design. Settings > Reactions turns it off, for projects that clip on purpose. Dev hook: `clipped`.

A recording keeps going in its own tab, so the headphones stay on while looking at another one. Clicking around to select things isn't an edit, and a long fader move or written automation is one edit. The numbers are at the top of `Lib/Brain.lua`. `DevTools/ReaBuddy/sheet working` draws all of it on everyone.

Still open: whether 20 edits a minute feels right in normal use.

### Phase 3: Rest and time (built)

- **Dozing off**: falls asleep with Zzz after 5 minutes idle, then wakes with "!" and a happy stretch. Idle means no mouse movement, edits, cursor moves, playback, recording or rendering, so a long listen never puts it to sleep.
- **Break reminder**: stretches and shows a teacup after 90 minutes of continuous work. Five minutes away from REAPER count as a break and restart the clock, even if the mouse is busy in another program. If you keep working, it shows again 90 minutes later. It waits for recording, playback, renders, bursts of edits and tools to end.
- **Late nights**: an hour after bedtime it puts on a nightcap, which replaces shop headwear, and rubs its eyes every few minutes. An hour and a half after that it also nods off, catches itself with "!" and looks around innocently. Dances are very sleepy.
- **Say goodnight**: in the menu at any hour. It pulls up a blanket, falls asleep, and the window closes after 5 seconds. A click keeps it up.
- **Options**: break reminders, late nights and bedtime (9 pm to 2 am) are in the settings window.

Timing is in `Lib/Rest.lua`, tested with a fake clock by `DevTools/ReaBuddy/test_rest.lua`. `DevTools/ReaBuddy/sheet resting` draws all of it on everyone. Asleep it redraws about a third as often as awake, and costs about the same with the Zzz.

## Focus timer and flags (built 2026-12-13)

**Focus timer** (`Lib/Timer.lua`, right-click > Focus timer): 25 minutes of work, a 5 minute break, and a 15 minute one after every fourth round. The lengths are in the settings.

- **An hourglass** stands next to the buddy, with amber sand for work and teal for breaks. It lies on its side while paused. The buddy turns it over at each start and takes notes for the first few seconds of a round.
- **Nothing starts a round by itself.** After a break the hourglass wiggles every 15 seconds, and is put away after 10 minutes.
- **The end of a phase waits** for recording, petting and other reactions, and the break starts once it's been announced. It uses a short label, since it carries information. Playback and tools don't hold it up.
- If nobody's there when a round ends, the break starts quietly. The end of a break waits until they're back.
- It replaces the 90 minute reminder while it's on. It earns nothing extra, and isn't kept when the script closes.

**Flags**: adding a marker plants a red pennant, and a region a blue banner. While one is up, more pop up next to it, three at most, and they're gone 5 seconds after the last one. Nothing while recording. `Lib/Session.lua` compares how many there are, since adding one from a script doesn't raise `GetProjectStateChangeCount` (**TESTED**). Opening a project in the same tab doesn't count.

The hourglass and flags are drawn by `Props.scene`, on the ground instead of on the body, so they don't sway along. `DevTools/ReaBuddy/sheet timer` draws them with everyone, and `test_timer.lua` tests the timer with a fake clock.

## Next, in order

1. A stats window, the rest of the settings, and a name for the buddy.
2. More props for tools (see the ideas above) and more animals: pig, raccoon, owl.
3. Version 1.0. It's been on ReaPack since 0.2.0 (2026-12-14); every release needs a new `@version` and `@changelog` in `ReaBuddy.lua`.

Alongside all of this: tune prices and friendship, and pick out characters that need another pass.
