-- @noindex
-- Every reaction the buddy has, for the Reactions tab of the settings window. Each is on unless
-- turned off; key is its ExtState and prefs key. ReaBuddy.lua leaves out what a turned off
-- reaction would have reacted to, so Brain and Motion never hear about it.

return {
  {section = "While you work"},
  {key = "react_sway", label = "Sways along with playback"},
  {key = "react_perk", label = "Perks up at quiet details", tip = "When playback goes quiet after a loud part"},
  {key = "react_startle", label = "Jumps at sudden loud hits"},
  {key = "react_cans", label = "Puts on headphones while you record", tip = "It still sits still and keeps quiet while you record"},
  {key = "react_clap", label = "Claps when you stop recording", tip = "After recording for more than 5 seconds"},
  {key = "react_save", label = "Thumbs up when you save", tip = "Or a small nod if you save often"},
  {key = "react_render_wait", label = "Waits with you while you render"},
  {key = "react_render_done", label = "Celebrates when a render finishes"},
  {key = "react_five", label = "Asks for a high five after a long render", tip = "Holds up a paw for 20 seconds after a render\nof 20 seconds or more. Click the paw"},
  {key = "react_edits", label = "Mashes a keyboard during lots of quick edits"},
  {key = "react_markers", label = "Plants a flag for markers and regions"},
  {key = "react_greet", label = "Waves hello when it opens", tip = "At most once an hour"},

  {section = "Other windows", tip = "These need js_ReaScriptAPI"},
  {key = "react_notes", label = "Takes notes while you rename", tip = "In The Last Renamer"},
  {key = "react_search", label = "Gets out a magnifying glass while you search", tip = "In the Media Explorer, nvk_SEARCH and the ReaStart Dashboard"},
  {key = "react_box", label = "Carries a box for subprojects", tip = "In Create Subproject and the Subproject Manager"},
  {key = "react_paint", label = "Paints while you color", tip = "In rodilab's Color palette"},
  {key = "react_split", label = "Snips while you split", tip = "In REAPER's Dynamic split items window"},

  {section = "Playing along", column = 2},
  {key = "react_keys", label = "Plays a synth along with your MIDI keyboard", tip = "After 3 notes in 2 seconds. Knobs, faders and pads don't count"},
  {key = "groove", label = "Grooves to the project tempo", tip = "Sways and nods on the beat during playback.\nTurn it off for projects that never set a tempo"},

  {section = "Mixer and plugins"},
  {key = "react_pan", label = "Leans when you pan a track"},
  {key = "react_width", label = "Shows a track's width with its paws"},
  {key = "react_fader", label = "Reacts to fader moves", tip = "Perks up at a big push, and tamps down a fader pulled down"},
  {key = "react_knob", label = "Turns a knob along with an FX parameter"},
  {key = "react_zoom", label = "Leans in or back when you zoom"},
  {key = "react_phase", label = "Somersaults when you flip a track's polarity"},
  {key = "react_mute", label = "Shushes when you mute a track"},
  {key = "react_solo", label = "Steps into a spotlight when you solo a track"},
  {key = "clipping", label = "Winces when the master clips", tip = "When the master goes over 0 dB during playback.\nAt most every 20 seconds"},

  {section = "For fun"},
  {key = "react_swipe", label = "Swipes at the cursor", tip = "Now and then, when you wiggle it beside your buddy"},

  {section = "Rest and late nights"},
  {key = "react_doze", label = "Dozes off when you're away", tip = "After 5 minutes without activity"},
  {key = "breaks", label = "Reminds you to take breaks", tip = "After 90 minutes of nonstop work"},
  {key = "late", label = "Gets sleepy late at night", tip = "Yawns after bedtime, then puts on a nightcap"},
}
