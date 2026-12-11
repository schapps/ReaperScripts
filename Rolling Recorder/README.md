# Rolling Recorder

An always-on recorder for REAPER. A JSFX on the Monitor FX chain keeps the last
few seconds or minutes of everything you hear, and a window shows that audio as
a waveform with a sweeping record head. When you play something you like and
weren't recording, drag it straight out of the window into your project.

Based on BirdBird's Global Sampler.

![Rolling Recorder recording, with the Spectral waveform and the Sparkles record head effect](images/rolling-recorder.gif)

## Features

- Rolling buffer of 1 to 600 seconds, recording 2, 4, 6 or 8 channels
- Pauses during digital silence (optional), so the buffer holds only audio you played
- Waveform view with zoom, scroll, normalize and REAPER-style spectral coloring
- Click a sound to select it, then drag it onto any track, or below the last track to make a new one
- Alt+click to preview from any point
- Actions to insert the last sound, the last playthrough, the last X seconds, or the current selection, which you can bind to keys or toolbar buttons
- Minimal display mode that shows only the waveform, for a slim docked strip
- Custom colors and 14 optional [record head effects](#record-head-effects)

## Installation

1. Install [ReaPack](https://reapack.com) if you don't have it.
2. In REAPER, choose **Extensions > ReaPack > Import repositories...** and paste:
   ```
   https://github.com/schapps/ReaperScripts/raw/master/index.xml
   ```
3. In **Extensions > ReaPack > Browse packages**, install:
   - **Rolling Recorder**
   - **Schapps ReaImGUI Theme**
   - **ReaImGui** (0.10 or newer)
   - **js_ReaScriptAPI**
4. Install the [SWS Extension](https://www.sws-extension.org) and restart REAPER.

ReaPack installs five actions, which you can find in the Action List:

| Action | What it does |
| --- | --- |
| `Rolling Recorder` | Opens the Rolling Recorder window |
| `Rolling Recorder - Insert Last Playthrough` | Inserts what was recorded since playback last started |
| `Rolling Recorder - Insert Last X Seconds` | Asks for a number of seconds and inserts that much |
| `Rolling Recorder - Insert Selection at Edit Cursor` | Inserts the audio selected in the window |
| `Rolling Recorder - Insert Last Sound` | Inserts the most recent sound before the record head, as if you'd clicked it |

## Getting started

1. Run **Rolling Recorder** from the Action List.
2. The first time, the window says the JSFX is missing. Click **Add to Monitor FX**.
   This puts **JS: Rolling Recorder** on the Monitor FX chain
   (**View > Monitoring FX**), where it hears everything REAPER plays and every
   armed, monitored input, in every project.
3. Play or perform something. The status chip turns to **REC** and the waveform
   fills in behind the red record head.
4. Click a sound in the waveform to select it, then drag the selection onto a track.

The JSFX records whether the window is open or not. You can close the window and
use the insert actions on their own, or dock the window and leave it open.

You can also put the JSFX on the master track or on a single track instead of the
Monitor FX chain, for example to capture one instrument only. The window uses the
Monitor FX instance first, then the master, then tracks.

## The window

### Toolbar

- **Status chip**
  - **REC**: recording.
  - **PAUSED**: you paused it with the pause button.
  - **SILENCE**: waiting for signal, when Pause on silence is on. Recording resumes on its own.
  - **BUSY**: the buffer is being reallocated or exported.
  - **OFFLINE**: no Rolling Recorder JSFX was found.
- **Buffer info**: sample rate, channel count, and how much of the buffer is filled.
- **Pause / Resume**: stops and restarts recording without clearing the buffer.
- **Settings** (gear icon): see [Settings](#settings).

Turn on **Minimal display mode** in Settings to hide the toolbar and show only the
waveform. Pause, resume and Settings are still in the right-click menu.

### Waveform

The waveform shows the whole buffer as a ring. The record head moves left to right
and wraps around: just left of the head is the newest audio, just right of it is the
oldest, about to be written over. A selection can't cross the head, because the
audio on either side of it isn't continuous.

Click a sound to select it. Here recording is paused while choosing what to keep:

![A sound selected in the waveform, with recording paused](images/select.png)

Zoom in with the mouse wheel, or with **Zoom to selection** in the right-click menu. A scroll bar appears at the bottom:

![Zoomed in on a selection](images/zoom.png)

### Mouse

| Mouse | Action |
| --- | --- |
| Click a sound | Select it, out to the silence on each side |
| Drag on the waveform | Select a range |
| Drag a selection onto a track | Insert it there, at the drop position (snapped to grid) |
| Drag a selection below the last track | Insert it on a new track |
| Click a selection | Clear it |
| Alt+click and hold | Preview from that point, until you release |
| Mouse wheel | Zoom in time around the mouse |
| Shift+wheel, or middle-drag | Scroll |
| Double middle-click | Zoom out to the whole buffer |
| Ctrl/Cmd+wheel | Waveform height |
| Right-click | Menu |

The same list is in the Settings popup under **Mouse**.

### Right-click menu

![Right-click menu](images/right-click-menu.png)

- **Insert selection at edit cursor**: on the first selected track, or a new track if none is selected
- **Insert last playthrough at edit cursor**
- **Insert last X seconds at edit cursor...**
- **Zoom to selection**
- **Zoom out to whole buffer**
- **Clear selection**
- **Pause recording** / **Resume recording**
- **Settings...**

## Inserting audio

Each insert writes the audio to a new file in the project's recording folder and
places it as an item at the edit cursor.

- **Selection**: what you selected in the window. If the record head has written over
  part of it since you selected it, only the part that's left is inserted.
- **Last playthrough**: everything recorded since playback or recording last
  started (or the current playthrough, if the transport is still running).
  This is the way to keep a take you played while not recording.
- **Last sound**: the most recent sound before the record head, the same chunk you'd get
  by clicking it in the window (it uses the **Click-select silence** setting). If a sound is
  still coming in, it's inserted up to the record head. Only available as an action.
- **Last X seconds**: the most recent X seconds. The script remembers the last value you used.

Playthrough and X-seconds inserts need a selected track; they use the first one.
Selection and last-sound inserts use a new track if none is selected. Bind them to keys or add them to a
toolbar to grab audio without opening the window.

## Settings

<img src="images/settings.png" alt="Settings popup" width="300" align="right">

Open these with the gear button, or **Settings...** in the right-click menu.

### Recording

These are stored in the JSFX, so they stay with the Monitor FX chain (or the track the JSFX is on).

- **Length (seconds)**: buffer length, 1-600. The longest buffer that fits depends
  on the channel count and sample rate; hover the field to see it. Changing this clears the buffer.
- **Channels**: 2, 4, 6 or 8 input channels. Changing this clears the buffer.
- **Pause on silence**: stop recording during digital silence.
- **Silence hold (ms)**: how long silence must last before recording pauses.

### Colors

Background, record head, waveform and selection. Each has a **Reset** button.
Colors and view settings are saved for the window and apply in every project.

### View

- **Minimal display mode**: hide the toolbar and show only the waveform. Right-click
  the waveform to pause, resume or open Settings.
- **Click-select silence (dB)**: how quiet it must get for a click selection to stop there.
  Lower it to split sounds less, raise it to split them more.
- **Waveform zoom**: waveform height (same as Ctrl/Cmd+wheel).
- **Normalize waveform**: scale the display so the loudest audio fills the height.
  This changes only the display, not the recorded audio.
- **Spectral waveform**: color the waveform by frequency, like REAPER's spectral peaks:
  blue and magenta for lows, red and yellow for low mids, green and cyan for highs.
- **Spectral tint threshold**: how tonal a sound must be to get color. Lower it to tint
  more, raise it to tint less. 0.75 is close to REAPER's default.
- **Show channels separately**: one lane per channel instead of a combined waveform.
- **Record head effect**: None, or one of the 14 [record head effects](#record-head-effects).
- **Effect size (px)**: how large the effect is.
- **Particles react to audio**: for particle effects, loud sounds throw out bigger,
  faster bursts and silence makes none.

### Buffer

- **Clear buffer**: erase everything recorded.
- **Show JSFX**: open the JSFX's own window.

## Record head effects

Purely for fun: pick an effect for the record head in **Settings > Record head effect**, and set
its size with **Effect size (px)**. These clips show each one at 150 px with the Spectral waveform on.

With **Particles react to audio** on, the particle effects (Sparkles, Hearts, Snowflakes, Shapes,
Bubbles, Embers, Confetti, Notes, Stars and Petals) follow the level at the record head: loud sounds
throw out bursts of bigger, faster particles, and silence makes none.

<table>
<tr><td width="50%"><img src="images/effects/trail.gif" alt="Trail effect"><br><b>Trail</b>: A fading trail behind the head</td><td width="50%"><img src="images/effects/glow.gif" alt="Glow effect"><br><b>Glow</b>: A soft halo around the head</td></tr>
<tr><td width="50%"><img src="images/effects/pulse.gif" alt="Pulse effect"><br><b>Pulse</b>: A glow that breathes</td><td width="50%"><img src="images/effects/sparkles.gif" alt="Sparkles effect"><br><b>Sparkles</b>: Twinkling particles drifting off behind the head</td></tr>
<tr><td width="50%"><img src="images/effects/hearts.gif" alt="Hearts effect"><br><b>Hearts</b>: Little hearts floating up</td><td width="50%"><img src="images/effects/snowflakes.gif" alt="Snowflakes effect"><br><b>Snowflakes</b>: Flakes drifting down</td></tr>
<tr><td width="50%"><img src="images/effects/shapes.gif" alt="Shapes effect"><br><b>Shapes</b>: Colored triangles, circles, crosses and squares</td><td width="50%"><img src="images/effects/rainbow.gif" alt="Rainbow effect"><br><b>Rainbow</b>: A wavy rainbow trail behind the head</td></tr>
<tr><td width="50%"><img src="images/effects/bubbles.gif" alt="Bubbles effect"><br><b>Bubbles</b>: Rising bubbles that pop</td><td width="50%"><img src="images/effects/embers.gif" alt="Embers effect"><br><b>Embers</b>: Glowing sparks drifting up</td></tr>
<tr><td width="50%"><img src="images/effects/confetti.gif" alt="Confetti effect"><br><b>Confetti</b>: Tumbling colored paper</td><td width="50%"><img src="images/effects/notes.gif" alt="Notes effect"><br><b>Notes</b>: Music notes floating up</td></tr>
<tr><td width="50%"><img src="images/effects/stars.gif" alt="Stars effect"><br><b>Stars</b>: Spinning stars</td><td width="50%"><img src="images/effects/petals.gif" alt="Petals effect"><br><b>Petals</b>: Pink petals drifting down</td></tr>
</table>

## Tips

- Dock the window under the arrange view so the last few minutes are always in view.
  Turn on **Minimal display mode** to keep it as short as possible.
- Bind **Insert Last Sound** to a key: play something, put the edit cursor where you want it,
  and press the key, without reaching for the window.
- With **Pause on silence** on, a 60-second buffer can hold far more than a minute of
  session time, because the gaps between takes aren't recorded.
- To record what an instrument plays without recording the whole mix, put the JSFX on that track instead.
- Monitor FX are not part of the project, so the JSFX keeps recording when you switch or open projects.

## Troubleshooting

**The window says OFFLINE or asks to add the JSFX.** Click **Add to Monitor FX**, or
check that **JS: Rolling Recorder** is on the Monitor FX chain and isn't bypassed.

**Nothing is being recorded.** Check the status chip. **PAUSED** means the pause
button is on. **SILENCE** means no signal is reaching the JSFX: check that the
transport is playing, or that the track is armed with input monitoring on.

**"Missing Dependency" at startup.** Install the packages listed in [Installation](#installation),
then restart REAPER.

**"The selected audio has already been recorded over."** The record head passed your
selection before you inserted it. Use a longer buffer, or pause recording while you choose.

**The buffer is shorter than the length I set.** The buffer is limited by memory.
At high sample rates and channel counts, the longest buffer is shorter; hover
**Length** in Settings to see the limit.

## Feedback

Report bugs or request features at
[github.com/schapps/ReaperScripts/issues](https://github.com/schapps/ReaperScripts/issues).
