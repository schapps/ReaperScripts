# ReaBuddy

A small animal that lives in REAPER, reacts to what you're doing and
cheers you on. It sways along with playback, puts on headphones while you record,
throws confetti when a render finishes, asks for a high five, and falls asleep when you wander off.

![Four buddies dancing: a bear in a scarf, a plush fox in star sunglasses, a robot cat with devil horns and wings, and a punk bear](images/hero.gif)

Time spent working together earns points for new characters, outfits, skins and
emotes. There's nothing to feed and nothing to lose: come back after a month and
your buddy is just happy to see you.

**Contents:** [Features](#features) · [Installation](#installation) ·
[Getting started](#getting-started) · [What it reacts to](#what-it-reacts-to) ·
[Focus timer](#focus-timer) · [Characters](#characters) · [Friendship and points](#friendship-and-points) ·
[The shop](#the-shop) · [Settings](#settings) · [FAQ](#faq) · [For developers](#for-developers)

## Features

- **85 characters:** seventeen animals, each in five art styles
- **Reacts to your session:** playback, recording, saving, rendering, fast editing, and more
- **Reacts to the mixer and plugins:** panning, faders, width, FX knobs, mutes, solos, clipping and more
- **Likes attention:** scratch its ears, tickle its belly or feet, boop its nose, pet its tail or give it a high five
- **Plays along:** takes out a little synth when you play a MIDI keyboard, and grooves to the project tempo
- **A number of accessories for each slot** (head, glasses, neck, back and held) that fit every character, plus 16 special skins and 26 emotes
- **Golden accessories:** twelve you can only earn, like a crown for collecting all the others
- **Loadouts:** save your favorite looks and switch between them
- **Focus timer:** rounds of work and breaks, with an hourglass next to your buddy
- **Looks out for you:** break reminders, and a buddy that gets sleepy when it's late
- **Stays out of the way:** no sound, no popups, no stealing focus, and no expressions while you record
- **Your call:** every reaction can be turned on or off on its own in [Settings](#reactions)
- **Never touches your project:** it only reads what's going on, so there are no undo points and nothing is saved in your RPP
- Floats with a transparent background, or docks

## Installation

ReaBuddy is tested on REAPER 7, and uses these packages from [ReaPack](https://reapack.com):

| Package | Needed for |
| --- | --- |
| **ReaImGui** 0.10 or newer | Everything |
| **Schapps ReaImGUI Theme** | Everything |
| **js_ReaScriptAPI** (optional) | Reacting to other windows, and Cmd+click or Ctrl+click for emotes |

1. In REAPER, choose **Extensions > ReaPack > Import repositories...** and paste this address:
   `https://github.com/schapps/ReaperScripts/raw/master/index.xml`
2. Choose **Extensions > ReaPack > Browse packages...** and install **ReaBuddy** and the packages above.
3. Open the Action List and run **ReaBuddy**.

## Getting started

Run **ReaBuddy** from the Action List. Run it again to close it. You can put it on
a toolbar, and the button lights up while your buddy is out.

**ReaBuddy Shop and Wardrobe** is a second action that opens the shop directly. If your
buddy isn't out yet, it comes out too.

| | | |
| :---: | :---: | :---: |
| ![A shark being petted, with hearts](images/petting.gif) | ![A frog being picked up and swung around](images/dragging.gif) | ![A rabbit doing a triple spin](images/emote-pirouette.gif) |
| **Click** to pet it | **Drag** to pick it up and move it | **Double-click** for its emote |

Where you click matters:

| | | |
| :---: | :---: | :---: |
| ![A bear giggling and squirming](images/petting-belly.gif) | ![A plush fox leaning into an ear scratch](images/petting-ear.gif) | ![A robot cat surprised by a boop, then rubbing its nose](images/petting-nose.gif) |
| **Belly:** tickles, more each time | **Ears:** leans into the scratch | **Nose:** boop |

| | |
| :---: | :---: |
| ![A plush raccoon giggling, then laughing as its feet kick](images/petting-feet.gif) | ![A beagle looking round, then wagging its tail](images/petting-tail.gif) |
| **Feet:** tries not to laugh | **Tail:** wags, faster each time |

Its eyes follow the cursor when it's close. Wiggle the cursor beside your buddy and, now
and then, it takes a swipe at it:

![A cat crouching, wiggling and batting at the cursor](images/swipe.gif)

After a render of 20 seconds or more, it holds up a paw. Click the paw for a high five:

![A plush beagle dancing after a render, then getting a high five](images/highfive.gif)

If it gets dropped off the edge of the screen, it comes back by itself.

**Right-click** your buddy for the menu:

<img src="images/menu.png" width="246" alt="The right-click menu, with the friendship level at the top and an icon for each item">

| Item | What it does |
| --- | --- |
| **Shop and wardrobe...** | Spend points and change outfits. See [The shop](#the-shop) |
| **Loadout** | Put on a look you saved. Shows up once you have one. See [Loadouts](#loadouts) |
| **Buddy** | Switch between the characters you have |
| **Skin** | Change its colors |
| **Emote** | Pick what a double-click does |
| **Focus timer** | Start, pause or stop a round. See [Focus timer](#focus-timer) |
| **Dock** | Dock it, or float it again |
| **Settings...** | The window, the focus timer, and which reactions are on. See [Settings](#settings) |
| **Say goodnight** | Tucks it in, then closes the window |
| **Close** | Closes the window |

## What it reacts to

Your buddy never speaks. It uses its body and small graphics over its head.

> **Every reaction on this page can be turned off.** Right-click your buddy, choose
> **Settings...** and open the **Reactions** tab. They're all on to start with. See
> [Reactions](#reactions).

### While you work

<table>
<tr>
<td align="center"><img src="images/playback.gif" width="220" alt="A beagle swaying to playback"><br><b>Playback</b><br>Sways with the level, perks up at quiet details and once in a while jumps at a sudden, very loud hit</td>
<td align="center"><img src="images/recording.gif" width="220" alt="A punk fox putting on headphones, then clapping"><br><b>Recording</b><br>Puts on headphones and sits still, then claps when you stop</td>
<td align="center"><img src="images/editing.gif" width="220" alt="A rabbit mashing at a keyboard, with a sweat drop"><br><b>Lots of quick edits</b><br>Takes out a keyboard and mashes away with you</td>
</tr>
<tr>
<td align="center"><img src="images/saving.gif" width="220" alt="A cat giving a thumbs up with a star"><br><b>Saving</b><br>A thumbs up and a star, or a small nod if you save often</td>
<td align="center"><img src="images/render.gif" width="220" alt="A robot frog waiting for a render, then dancing in confetti"><br><b>Rendering</b><br>Waits with you, then celebrates when it's done. After a long one, it asks for a <a href="#getting-started">high five</a></td>
<td align="center"><img src="images/greeting.gif" width="220" alt="A bear waving with sparkles"><br><b>Opening ReaBuddy</b><br>Waves hello</td>
</tr>
<tr>
<td align="center"><img src="images/renaming.gif" width="220" alt="A plush beaver writing on a notepad"><br><b>Renaming</b><br>Takes notes while you use <a href="../Renamer/README.md">The Last Renamer</a></td>
<td align="center"><img src="images/searching.gif" width="220" alt="A fox looking through a magnifying glass"><br><b>Searching</b><br>Gets out a magnifying glass in the Media Explorer, nvk_SEARCH and the <a href="../ReaStartDashboard/README.md">ReaStart Dashboard</a></td>
<td align="center"><img src="images/boxing.gif" width="220" alt="A plush red panda holding a cardboard box labeled SUBPROJ"><br><b>Subprojects</b><br>Carries a big box in <a href="../Subprojects/README.md">Create Subproject and Subproject Manager</a></td>
</tr>
<tr>
<td align="center"><img src="images/painting.gif" width="220" alt="A penguin painting a rainbow on an easel"><br><b>Coloring</b><br>Paints a rainbow in rodilab's Color palette</td>
<td align="center"><img src="images/splitting.gif" width="220" alt="An otter cutting an item up with scissors"><br><b>Splitting</b><br>Snips up an item in REAPER's Dynamic split items window</td>
<td align="center"><img src="images/markers.gif" width="220" alt="A cat planting a red flag, with two more popping up next to it"><br><b>Adding markers and regions</b><br>Plants a flag, red for a marker and blue for a region</td>
</tr>
</table>

Renaming, searching, subprojects, coloring and splitting need js_ReaScriptAPI, and only happen while that window has focus.

### Playing along

<table>
<tr>
<td align="center"><img src="images/keys.gif" width="220" alt="A plush cat playing a little synth, with music notes floating up"><br><b>Playing a MIDI keyboard</b><br>Takes out a little synth and plays along. Starts after 3 notes in 2 seconds, and controller knobs, faders and pads don't count</td>
<td align="center"><img src="images/groove.gif" width="220" alt="A robot beagle swaying and nodding on the beat"><br><b>Grooving</b><br>Sways and nods on the beat when the project has a tempo. Turn it off in <a href="#reactions">Settings</a> for projects that never set one</td>
</tr>
</table>

### In the mixer and plugins

These follow the last track you touched, and the plugin you're tweaking. Only the master counts for clipping.

<table>
<tr>
<td align="center"><img src="images/panning.gif" width="220" alt="A fox leaning left and right with its arms out"><br><b>Panning</b><br>Leans the same way, with its arms out for balance</td>
<td align="center"><img src="images/width.gif" width="220" alt="A punk rabbit holding its paws apart, then together, then crossed"><br><b>Width</b><br>Wide paws for wide, pressed together for mono, crossed for a flipped image</td>
<td align="center"><img src="images/fader.gif" width="220" alt="A beaver perking up, then tamping down with a paw"><br><b>Faders</b><br>Perks up at a big push, and tamps the sound down with a paw as you pull one down</td>
</tr>
<tr>
<td align="center"><img src="images/knob.gif" width="220" alt="A robot cat turning a big knob on a stand"><br><b>Turning an FX parameter</b><br>Turns a big knob along with it, left or right</td>
<td align="center"><img src="images/zooming.gif" width="220" alt="A plush owl leaning in, then going wide eyed"><br><b>Zooming</b><br>Leans in, curious, as you zoom in, and goes wide eyed as you zoom out</td>
<td align="center"><img src="images/polarity.gif" width="220" alt="A penguin doing a somersault"><br><b>Flipping polarity</b><br>Does a somersault</td>
</tr>
<tr>
<td align="center"><img src="images/muting.gif" width="220" alt="A punk cat with a paw to its mouth"><br><b>Muting</b><br>Shh</td>
<td align="center"><img src="images/soloing.gif" width="220" alt="A plush bear in a spotlight with its arms out"><br><b>Soloing</b><br>Steps into the spotlight</td>
<td align="center"><img src="images/clipping.gif" width="220" alt="A pig wincing, with a big red exclamation point over its head"><br><b>Clipping</b><br>Winces when the master goes over 0 dB, at most every 20 seconds. You can turn it off in <a href="#reactions">Settings</a></td>
</tr>
</table>

### Rest and late nights

<table>
<tr>
<td align="center"><img src="images/dozing.gif" width="220" alt="A plush cat asleep, then waking with a stretch"><br><b>Dozing off</b><br>Falls asleep after 5 minutes without activity, and wakes up when you're back</td>
<td align="center"><img src="images/break.gif" width="220" alt="A robot bear stretching with a teacup over its head"><br><b>Break reminder</b><br>Stretches and suggests tea after 90 minutes of nonstop work</td>
</tr>
<tr>
<td align="center"><img src="images/late.gif" width="220" alt="A plush rabbit in a nightcap nodding off and catching itself"><br><b>Late nights</b><br>Yawns after bedtime, then puts on a nightcap, then pretends it wasn't asleep</td>
<td align="center"><img src="images/goodnight.gif" width="220" alt="A plush bear asleep under a blanket"><br><b>Say goodnight</b><br>Pulls up a blanket and closes after 5 seconds. Click it to stay up</td>
</tr>
</table>

- Stepping away from REAPER for five minutes counts as a break and restarts the 90 minutes.
- Bedtime is 11 pm unless you change it in [Settings](#reactions). Late nights end at 5 am.
- Listening to a long playback, recording or rendering never puts it to sleep.

## Focus timer

Work in rounds with breaks in between, also known as the Pomodoro technique. Right-click
your buddy and choose **Focus timer > Start round 1**.

<img src="images/focus.gif" width="220" alt="A bear turning over an hourglass, taking notes, then stretching when the sand runs out">

1. Your buddy turns over an hourglass and gets down to work with you for **25 minutes**.
2. When the sand runs out it stretches, and a **5 minute break** starts. Every fourth break
   is **15 minutes**.
3. After the break it waves. The next round starts when you say so, and the hourglass is put
   away if you don't start one within 10 minutes.

Point at the hourglass to see the time left, or click it to pause, skip ahead, stop or start the
next round. While paused, it lies on its side. Change the lengths in [Settings](#settings).

- If a round ends while you're recording, your buddy waits until you stop to tell you, and
  the break starts then.
- The 90 minute break reminder is off while the timer is in use.
- Closing ReaBuddy stops the timer.

## Characters

Every animal comes in five styles. The five bears are free, and the others cost
200 points each. You start with 200 points, so you can pick any buddy right away.

### Classic

Round and soft, with big eyes.

![Classic bear, fox, rabbit, frog, beaver, shark, cat, beagle, sea otter, red panda, penguin, axolotl, owl, pig, koala, raccoon and turtle](images/style-classic.png)

### Polygons

Low-poly 3D, like a PlayStation 1 game, with big pixels. What they wear and hold is
pixelated to match.

![Low-poly bear, fox, rabbit, frog, beaver, shark, cat, beagle, sea otter, red panda, penguin, axolotl, owl, pig, koala, raccoon and turtle](images/style-polygons.png)

### Softies

Plush toys with stitched seams and fabric paws.

![Plush bear, fox, rabbit, frog, beaver, shark, cat, beagle, sea otter, red panda, penguin, axolotl, owl, pig, koala, raccoon and turtle](images/style-softies.png)

### Gearheads

Robots built from studio gear, with a screen for a face. Look for the knobs,
faders, meters and reels.

![Robot bear, fox, rabbit, frog, beaver, shark, cat, beagle, sea otter, red panda, penguin, axolotl, owl, pig, koala, raccoon and turtle](images/style-gearheads.png)

### Punks

Street art with thick ink, loud outfits and a neon outline that pulses with playback.

![Punk bear, fox, rabbit, frog, beaver, shark, cat, beagle, sea otter, red panda, penguin, axolotl, owl, pig, koala, raccoon and turtle](images/style-punks.png)

## Friendship and points

Working in REAPER earns friendship, and three times as many points. **Friendship**
sets your level and never goes down. **Points** are for spending, and spending
them doesn't lower your level. The heart at the top of the shop and the right-click menu
shows your level, and the bar next to it how far it is to the next one.

| What you do | Points | Most per day |
| --- | --- | --- |
| Each active minute in REAPER | 3 | No limit |
| Finish a render | 15 | 45 |
| Finish a recording longer than 5 seconds | 6 | 30 |
| Pet your buddy | 6 | 30 |
| Save a project that has unsaved changes | 2 | 40 |

Saving only earns points, not friendship.

A minute is active if you've edited, recorded, played something or moved the edit
cursor in the last two minutes. Playback left running by itself stops counting
after 15 minutes. Days off cost nothing, and there are no streaks.

Level 2 takes 60 friendship, about an hour of work, and each level after that takes
30 more than the one before. **Level 3** comes with a present. Click your buddy to
open it:

![A plush beagle holding a present, which opens to turn it rainbow colored](images/present.gif)

## The shop

Right-click your buddy and choose **Shop and wardrobe...**, or run the
**ReaBuddy Shop and Wardrobe** action, which you can put on a toolbar or a shortcut.
Click anything you own to put it on, and click an outfit piece again to take it off.
Click something you don't own yet to try it on in the preview, then get it with the
button. Everything is bought with points, never money.

The cards show what's what:

- **A check:** it's yours
- **Gold:** you have enough points for it
- **Dimmed, with a lock:** you need more points, or it's a present you haven't earned yet

Buddies you've worn before show up in the skin you last gave them. At the right of the
outfit tabs, **Randomize** puts on something you own in every slot, in a random color, and
**Remove all** takes everything off at once.

![The Buddies tab of the shop, with the rabbit being tried on](images/shop.png)

### Outfits

Any character can wear any accessory. There are five slots, so you can combine
something for the head, the eyes, the neck and the back, plus something to hold.
Each slot has its own tab in the shop. To take something off, pick **Nothing** at the
start of its tab.

Many of them come in six colors, like the beanie, the scarf, the guitar and the laser
sword. Click a dot on the card to change the color. All the colors come with the item, so
there's nothing more to buy, and loadouts remember which one you picked.

The earbuds and headphones go on each character's own ears, wherever those are. Animals
without ears, like the frog, wear them on the sides of the head.

![Twelve characters wearing different combinations of accessories](images/outfits.png)

Some of them move: propellers and wind-up keys turn, jetpacks fire in the air, and
the VU meter glasses and field recorder follow your playback.

<img src="images/wearing.gif" width="220" alt="A robot cat with a propeller cap, VU meter glasses, drumsticks and a jetpack">

#### Holidays

Further down each tab is a **Holidays** section, with things for Valentine's
Day, St. Patrick's Day, Easter, the Fourth of July, Halloween, Thanksgiving, Hanukkah,
Christmas and New Year. They're there all year, so you can wear a Santa hat in July.

![Eight characters dressed up for different holidays](images/holidays.png)

#### Game night

After the holidays, each slot has a **Game night** section: 26 nods to favorite games,
like a sneaky bandana, a way too big sword, a save crystal that floats beside your
buddy, and a singing blob that bounces along with playback. See if you can spot them all.

![Eight characters dressed up as nods to games, with wigs, swords, a gamepad and a save crystal](images/game-night.png)

#### Head

![The Head tab of the shop, with a plush fox trying on the wizard hat](images/shop-head.png)

#### Glasses

![The Glasses tab of the shop, with a robot cat trying on the VU meter glasses](images/shop-glasses.png)

#### Neck

![The Neck tab of the shop, with a beagle trying on the cable scarf](images/shop-neck.png)

#### Back

![The Back tab of the shop, with a punk bear trying on the guitar](images/shop-back.png)

#### Held

Your buddy puts down what it's holding when it needs its paws, for example to take
notes or clap, and picks it up again afterward.

![The Held tab of the shop, with a bear trying on the iced coffee](images/shop-held.png)

#### Earned accessories

These accessories can't be bought. They arrive as presents, and the shop shows how far
along you are. The twelve golden ones have their own section at the end of each tab.

![Six characters wearing all twelve golden accessories](images/golden.png)

| Present | For |
| --- | --- |
| **Golden headphones** | 100 finished renders |
| **Golden tape reels** | 10 hours of recording |
| **Miner's helmet** | Working past bedtime on 10 nights |
| **Golden floppy disk** | Saving 1000 times, in any project |
| **Golden shades** | 100 active hours together |
| **Golden hourglass** | 100 finished focus rounds |
| **Golden flag** | Adding 1000 markers or regions |
| **Golden scissors** | 5000 edits |
| **Golden paw medallion** | Petting your buddy 1000 times |
| **Golden glove** | 50 high fives |
| **Golden bow tie** | Owning 50 accessories |
| **Golden wings** | Reaching friendship level 20 |
| **Golden crown** | Getting all the other golden ones |
| **Birthday cake** | A year together |

- **Saves** count when the project has unsaved changes.
- **Markers, regions and edits:** several at once, like from a script, count as one.
- **Focus rounds** count when they run out, not when you skip to the break.

### Skins

Each character has five to seven skins for free. Some are natural colors, and others are
made for that animal, like a panda, a calico cat, a tiger shark or a strawberry rabbit.

![Fifteen characters in some of their free skins](images/skins.png)

There are also 16 special skins. Each one unlocks for all 85 characters at once. The shine
on the metal ones moves as your buddy looks around.

| Skin | Points |
| --- | --- |
| **Rainbow** | Free, as the level 3 present |
| **Midnight**, **Candy** | 150 |
| **Cow**, **Ice cream** | 200 |
| **Patchwork**, **Sunset**, **Aurora**, **Burlap** | 250 |
| **Galaxy**, **Ghost of Sparta**, **Little Robot** | 300 |
| **Holographic**, **Rose gold**, **Chrome** | 400 |
| **Gold** | 500 |

![The 16 special skins on different characters](images/skins-special.png)

![The 16 special skins on Polygons](images/skins-polygons.png)

### Emotes

Double-click your buddy to play its emote. Choose which one in the shop or the
right-click menu.

<table>
<tr>
<td align="center"><img src="images/emote-twirl.gif" width="130" alt="Twirl"><br><b>Twirl</b><br>Free</td>
<td align="center"><img src="images/emote-wave.gif" width="130" alt="Wave"><br><b>Wave</b><br>Free</td>
<td align="center"><img src="images/emote-bow.gif" width="130" alt="Take a bow"><br><b>Take a bow</b><br>40</td>
<td align="center"><img src="images/emote-facepalm.gif" width="130" alt="Facepalm"><br><b>Facepalm</b><br>40</td>
<td align="center"><img src="images/emote-shrug.gif" width="130" alt="Shrug"><br><b>Shrug</b><br>40</td>
</tr>
<tr>
<td align="center"><img src="images/emote-peekaboo.gif" width="130" alt="Peekaboo"><br><b>Peekaboo</b><br>40</td>
<td align="center"><img src="images/emote-flex.gif" width="130" alt="Flex"><br><b>Flex</b><br>60</td>
<td align="center"><img src="images/emote-dab.gif" width="130" alt="Dab"><br><b>Dab</b><br>60</td>
<td align="center"><img src="images/emote-kiss.gif" width="130" alt="Chef's kiss"><br><b>Chef's kiss</b><br>60</td>
<td align="center"><img src="images/emote-roof.gif" width="130" alt="Raise the roof"><br><b>Raise the roof</b><br>60</td>
</tr>
<tr>
<td align="center"><img src="images/emote-laugh.gif" width="130" alt="Belly laugh"><br><b>Belly laugh</b><br>60</td>
<td align="center"><img src="images/emote-doubledab.gif" width="130" alt="Double dab"><br><b>Double dab</b><br>80</td>
<td align="center"><img src="images/emote-disco.gif" width="130" alt="Disco"><br><b>Disco</b><br>80</td>
<td align="center"><img src="images/emote-floss.gif" width="130" alt="Floss"><br><b>Floss</b><br>80</td>
<td align="center"><img src="images/emote-headbang.gif" width="130" alt="Headbang"><br><b>Headbang</b><br>80</td>
</tr>
<tr>
<td align="center"><img src="images/emote-robot.gif" width="130" alt="The robot"><br><b>The robot</b><br>80</td>
<td align="center"><img src="images/emote-guitar.gif" width="130" alt="Air guitar"><br><b>Air guitar</b><br>80</td>
<td align="center"><img src="images/emote-drums.gif" width="130" alt="Air drums"><br><b>Air drums</b><br>80</td>
<td align="center"><img src="images/emote-conductor.gif" width="130" alt="Conductor"><br><b>Conductor</b><br>80</td>
<td align="center"><img src="images/emote-dj.gif" width="130" alt="DJ"><br><b>DJ</b><br>80</td>
</tr>
<tr>
<td align="center"><img src="images/emote-armwave.gif" width="130" alt="The wave"><br><b>The wave</b><br>80</td>
<td align="center"><img src="images/emote-pirouette.gif" width="130" alt="Triple spin"><br><b>Triple spin</b><br>120</td>
<td align="center"><img src="images/emote-jetjump.gif" width="130" alt="Robot Jump"><br><b>Robot Jump</b><br>120</td>
<td align="center"><img src="images/emote-backflip.gif" width="130" alt="Backflip"><br><b>Backflip</b><br>120</td>
<td align="center"><img src="images/emote-micdrop.gif" width="130" alt="Mic drop"><br><b>Mic drop</b><br>120</td>
</tr>
<tr>
<td align="center"><img src="images/emote-bubble.gif" width="130" alt="Bubble gum"><br><b>Bubble gum</b><br>120</td>
</tr>
</table>

### Loadouts

Save your buddy's whole look, with its character, skin, outfit and emote, and switch back
to it later.

![The Loadouts tab of the shop, with seven saved looks and a pirate shark in the preview](images/shop-loadouts.png)

- **Save:** open the **Loadouts** tab and click the card with the plus, then type a name.
  It saves what your buddy is wearing now.
- **Wear:** click a loadout to preview it, then click **Wear**. You can also right-click
  your buddy and pick one under **Loadout**.
- **Change:** **Update** replaces a loadout with what your buddy is wearing now. You can
  also rename or delete it.

## Settings

Right-click your buddy and choose **Settings...** Changes apply right away. There are two
tabs: **General** for the window and the focus timer, and **Reactions** for everything your
buddy reacts to.

<img src="images/settings.png" width="352" alt="The General tab of the settings window">

| Setting | What it does |
| --- | --- |
| **Size** | From half size to 2.5x when floating. When docked, your buddy fills the docker |
| **Opacity** | How see-through your buddy is while floating, from 20% to 100%, so you can see REAPER behind it. Needs [js_ReaScriptAPI](https://forum.cockos.com/showthread.php?t=212174) |
| **Solid while it reacts** | Below 100% opacity, your buddy turns solid while it reacts, talks or is under the mouse, then fades back |
| **Docked** | Docks it, or floats it again |
| **Docked background** | The color behind your buddy when docked. Type a hex value or click the swatch. **Reset** goes back to `#282828` |
| **Focus**, **Break**, **Long break** | How long each part of the [focus timer](#focus-timer) is. The long break comes after every fourth round |

### Reactions

The **Reactions** tab has a checkbox for everything your buddy reacts to, from swaying
with playback to swiping at the cursor and asking for high fives. They're all on to start with. If there's one
you'd rather do without, turn it off. **Turn all off** leaves a buddy that just sits with you,
and **Turn all on** brings everything back. **Bedtime**, when late nights start, is here too.

Turning off wincing at clipping is handy for projects that clip on purpose, and turning off
grooving for projects that never set a tempo.

<img src="images/settings-reactions.png" width="588" alt="The Reactions tab of the settings window, with a checkbox for every reaction">

Docked at the bottom of REAPER:

![ReaBuddy docked below the arrange view](images/docked.png)

## FAQ

**Does it change my project?**
No. It only reads things like the transport state and whether the project changed.

**Will it distract me while recording?**
No. It sits still with its headphones on until you stop. Reminders and level ups
wait until you're done.

**Where is my progress saved?**
In `Data/ReaBuddy/save.txt` inside your REAPER resource folder
(**Options > Show REAPER resource path in explorer/finder...**). Everything stays on your computer. To
move your buddy to another machine, copy that folder. Your chosen character,
outfit and settings are kept separately by REAPER, so pick those again.

**It doesn't react to other windows, like the Renamer or Media Explorer.**
Install js_ReaScriptAPI from ReaPack and restart REAPER.

**I don't like one of the reactions.**
Turn it off. Right-click your buddy, choose **Settings...**, and uncheck it in the
**Reactions** tab. Every reaction has its own checkbox, and **Turn all off** leaves a buddy
that just sits with you.

**My hat disappeared.**
Hats come off for the recording headphones and for the late-night nightcap, and
go back on afterward.

## For developers

Characters are drawn in code, with no image files, so they stay sharp at any size.

- [ADDING_CHARACTERS.md](ADDING_CHARACTERS.md): how to add characters, skins, accessories, emotes and expressions
- [SPEC.md](SPEC.md): the design, and what's planned next
- `DevTools/ReaBuddy/sheet`: draws check sheets without opening REAPER
- `DevTools/ReaBuddy/media`: remakes the pictures and GIFs on this page
