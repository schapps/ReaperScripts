# Subproject Scripts

Scripts for working with REAPER subprojects: whole projects placed as items inside another
project. They turn a busy sound design session into a stack of tidy, versioned building
blocks. Bounce a layered sound into a subproject, make new versions of it without losing
the old ones, keep every version as a take you can switch between, and pull the layers
back out when you need to.

![Subproject items in a parent project, colored by Color Subproject Items](images/arrange-subprojects.png)

## The scripts

| Script | What it does |
| --- | --- |
| [Subproject Manager](#subproject-manager) | One window that lists every subproject item in the project, with buttons for the actions below |
| [Create Subproject from Selected Track(s) (GUI)](#create-subproject-from-selected-tracks-gui) | Moves the selected tracks into a new subproject, with naming, channel, tail and folder options |
| [Duplicate Subproject Items to New Take, Copying RPP to New Version](#duplicate-subproject-items-to-new-take) | Saves a copy of a subproject as the next version (`_v02`, `_v03`...) and adds it as a new take |
| [Explode Selected Subprojects to Tracks](#explode-selected-subprojects-to-tracks) | Copies a subproject's tracks back into the parent project as child tracks |
| [Open Subproject Item](#open-subproject-item) | Opens the selected subproject items in their own tabs |
| [Save and Render RPP-Prox, Disabling Video Track First](#save-and-render-rpp-prox-disabling-video-track-first) | Saves and renders a subproject without the video track's audio |
| [Set Subproject Start and End Markers to Time Selection](#set-subproject-start-and-end-markers-to-time-selection) | Moves the `=START` and `=END` markers to the time selection |
| [Color Subproject Items](#color-subproject-items) | Colors every subproject item in the project |

## Installation

1. Install [ReaPack](https://reapack.com) if you don't have it.
2. In REAPER, choose **Extensions > ReaPack > Import repositories...** and paste:
   ```
   https://github.com/schapps/ReaperScripts/raw/master/index.xml
   ```
3. In **Extensions > ReaPack > Browse packages**, install the scripts you want, plus:
   - **Schapps ReaImGUI Theme** (needed by the scripts with a window)
   - **ReaImGui**
   - **js_ReaScriptAPI** (lets the Subproject Manager browse for files)
4. Install the [SWS Extension](https://www.sws-extension.org). Create Subproject and Explode use it.

Each script shows up in the Action List under its name. Assign keyboard shortcuts or
toolbar buttons to the ones you use most; the Schapps toolbar icons package includes
subproject icons.

## How the scripts fit together

A typical round trip:

1. Build a sound from several layers on one or more tracks.
2. Select the tracks and run **Create Subproject**. The layers move into a subproject
   named, for example, `Wyvern_Roar_v01`, and the parent project gets one rendered item in their place.
3. When the sound needs changes, run **Duplicate Subproject Items** on the item. It saves
   `Wyvern_Roar_v02` next to the original and adds it as a new take, so v01 is still one
   click away.
4. Open the subproject (**Open Subproject Item**, or double-click the item), make your
   edits, and render it again (**Save and Render RPP-Prox**).
5. Use the **Subproject Manager** to see every subproject in the project, switch versions,
   preview them, and run all of the above from one place.

Versions follow a `_vNN` naming pattern. Create Subproject adds `_v01` when **Track Version**
is on, and Duplicate looks for that suffix to suggest the next number.

## Subproject Manager

![Subproject Manager](images/subproject-manager.png)

A window listing every subproject item in the current project, one row per item. It
updates as you work, so you can keep it docked.

### The list

| Column | Shows |
| --- | --- |
| Color swatch | The item's color. Click to pick a new color for the item, or for every selected item |
| ▶ | Plays the item from its start, stopping at its end |
| Take Name | The active take's name. Double-click to rename it |
| Take Version | Which take is active, such as **2 of 2**. Use **<** and **>** to switch versions |
| Start, End, Length | The item's position and length |
| Track | The track the item is on |
| RPP File | The subproject file the active take plays |

- **Filter by take name** at the top narrows the list.
- Click a column header to sort by it; click again to reverse, and a third time to clear sorting.
  Right-click a header to show or hide columns.
- Items with the same name that overlap in time are listed once.

### Selecting

The list and REAPER's item selection are the same: selecting a row selects that item in
the arrange view and moves the edit cursor to it.

- **Click** a row to select only that item.
- **Ctrl+click** to add or remove a row, **Shift+click** to select a range.
- **Drag** in the empty space below the rows to lasso-select.
- **Ctrl+A** selects every listed item. **Space** starts and stops playback.

**Ctrl+click** or **Shift+click** on **<** or **>** switches the version of every item that
uses the same subproject file at once, so copies of a sound stay in step.

### Buttons

These act on the selected subproject items.

- **Export**: runs an export script of your choice with the items selected. Pick the
  script with the **gear** button (**Settings > Export Script**). The button is disabled
  until a script is set.
- **Open Selected**: opens each item's subproject in a new tab.
- **Update Subprojects**: opens each subproject, saves and re-renders it, closes it, and
  returns to this project, so the items play the latest version of each subproject.
- **Duplicate New Version**: opens [Duplicate Subproject Items](#duplicate-subproject-items-to-new-take) for the selected items.
- **Explode Subprojects**: copies each subproject's tracks into child tracks of the item's
  track and mutes the original item, like [Explode Selected Subprojects to Tracks](#explode-selected-subprojects-to-tracks).

## Create Subproject from Selected Track(s) (GUI)

![Create Subproject](images/create-subproject.png)

Moves the selected tracks into a new subproject and replaces them with a single rendered
subproject item. Select the tracks, optionally make a time selection or select items to
set the subproject's length, then run the script and click **Create**. The count at the
bottom follows your selection, so you can open the window first and select afterwards.

- **Name**: the subproject's name. Leave it empty to use the first selected track's name.
- **Channels**: **Auto** sets the subproject's channel count to match the selected tracks
  (the widest one, if several). Untick it to type a channel count.
- **Tail (sec)**: extra time after the end, so reverb and delay tails aren't cut off.

Options:

- **Copy Video Track(s)**: copies any track with "video" in its name into the subproject,
  so you can work to picture.
- **Run Dynamic Split**: runs REAPER's Dynamic Split with your last settings on the new item.
- **Close Subproject After Creation**: closes the subproject's tab when it's done, instead of leaving it open.
- **Track Version (append _v01)**: adds `_v01` to the name, so Duplicate can continue with v02, v03 and so on.
- **Use Subprojects Folder**: saves the subproject and its render in its own folder
  (`Subprojects/<name>/`) inside the project folder, and copies the media it uses (other than video) into
  `Subprojects/<name>/Media/`. The subproject then has everything it needs in one folder.

With a time selection or selected items, the script sets the subproject's `=START` and
`=END` markers to that range (plus the tail), renders it, and places the new item at the
edit cursor. If the result is effectively mono (a stereo render whose channels are nearly identical),
the item is set to play as mono.

Without a time selection or selected items, it creates the subproject and opens it so you can
set the length yourself.

## Duplicate Subproject Items to New Take

![Duplicate Subproject](images/duplicate-subproject.png)

*Full name: Duplicate Subproject Items to New Take, Copying RPP to New Version.*

Makes a new version of a subproject without touching the old one. For each selected item,
it copies the subproject's `.rpp` to a new file, adds that file as a new take on the item,
and renders it. The new take becomes active, and a take marker shows the version name, so
you can always switch back to an earlier version.

The window lists each selected subproject with its current version and the new one. The
new version defaults to the next number (`v01` becomes `v02`), and you can type any other
name. The **Resulting File** turns red if that file already exists. If items that share a
subproject are on different versions, the window warns you to line them up first.

- **Close Subproject After Duplication**: closes each new subproject's tab after it's saved.

The window follows your selection, so you can open it first and select items afterwards.

## Explode Selected Subprojects to Tracks

![Explode Subprojects](images/explode-subprojects.png)

Copies the tracks inside each selected subproject back into the parent project, as child
tracks under the item's track. Use it when you want to tweak a layer in context, or to
stop using a subproject.

The original item is muted, so you can compare or go back. Tick **Delete original item**
to remove it instead. If several selected items use the same subproject, its tracks are
copied once.

> **Known issue:** if the subproject's media is saved with paths relative to the
> subproject's folder (for example, one made with **Use Subprojects Folder**), the
> exploded items show as offline, because those paths no longer point to the right place
> from the parent project.

## Open Subproject Item

Opens every selected subproject item in its own project tab, leaving your other tabs
open. If a subproject is already open, it switches to that tab.

![A subproject open in its own tab, with its =START and =END markers](images/subproject-tab.png)

## Save and Render RPP-Prox, Disabling Video Track First

Run this inside a subproject to save it and render its audio for the parent project
(REAPER's *Save project and render RPP-PROX*). Before rendering, it turns off the
master send of any track with "video" in its name, so a reference video's audio doesn't
end up in the render. It turns those sends back on afterwards.

## Set Subproject Start and End Markers to Time Selection

Run this inside a subproject to set how much of it the parent project plays. It moves
the `=START` marker to the start of the time selection and `=END` to its end, creating
them if they don't exist and removing any duplicates. Save and render the subproject
afterwards to update the parent.

## Color Subproject Items

Colors every subproject item in the current project lavender, so they stand out from
regular audio items. To use another color, open the script and change the RGB values
passed to `reaper.ColorToNative`. In the Subproject Manager, you can also set colors per
item with the color swatch.

## Troubleshooting

**"Missing Dependency" when a script starts.** Install **Schapps ReaImGUI Theme** and
**ReaImGui** from ReaPack, then run the script again.

**The parent project doesn't show my changes to a subproject.** The parent plays the
subproject's last render. Save and render the subproject (**Save and Render RPP-Prox**,
or **Update Subprojects** in the Manager).

**The subproject item is too short, or cuts off a tail.** Open the subproject, make a time
selection covering what should play, run **Set Subproject Start and End Markers to Time
Selection**, then save and render.

## Feedback

Report bugs or request features at
[github.com/schapps/ReaperScripts/issues](https://github.com/schapps/ReaperScripts/issues).
