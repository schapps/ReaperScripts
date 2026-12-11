# The Last Renamer (schapps edition)

A naming-scheme renamer for REAPER. You describe your project's naming convention once,
in a YAML "scheme", and the window turns it into dropdowns, text fields and checkboxes.
Fill them in, and it builds the name and applies it to items, regions, tracks or files
on disk, numbering them as it goes.

> **Credit:** this script is a fork of **[The Last Renamer](https://www.aaroncendan.me/side-projects/the-last-renamer)**
> by **[Aaron Cendan](https://www.aaroncendan.me)**. The naming schemes, the
> scheme format, the UCS scheme, presets, history, metadata and the core renaming
> engine are all Aaron's work. This edition was built on top of his
> The Last Renamer v2.32 and adds a few features of its own (listed below).
> If you find it useful, check out [Aaron's original](https://www.aaroncendan.me/side-projects/the-last-renamer)
> and his other [REAPER scripts](https://github.com/acendan/reascripts).

![The Last Renamer, Scheme Naming tab](images/scheme-naming.png)

## What this edition adds

Everything in Aaron's The Last Renamer, plus:

- **Predictive Naming**: type a whole name in one box, with scheme-aware autocomplete
  and a live table of each target's current and new name.
- **Visual Editor**: view and edit a scheme as a node graph instead of editing YAML by hand.
- **Files target**: rename audio (or any) files on disk with your scheme, with undo.
- **Linked dropdowns**: dropdowns in the same link group pick the same item together.
  Tick **Hide if linked** on one (or add `hidelinked: true`) to hide it from the list
  while it still adds its own short code to the name.
- **Alphabetized dropdowns**: tick **Alphabetize** in a dropdown's options (or add
  `alphabetize: true`) to keep its list in alphabetical order as items are added.
- **Perforce integration**: offers to check out a scheme file before changing it.
- **Export button**: run a render or export script of your choice right after naming.
- Self-contained: doesn't need Aaron's ACendan Lua Utilities, and uses the shared
  Schapps ReaImGui theme to match the other scripts in this repository.

## Installation

1. Install [ReaPack](https://reapack.com) if you don't have it.
2. In REAPER, choose **Extensions > ReaPack > Import repositories...** and paste:
   ```
   https://github.com/schapps/ReaperScripts/raw/master/index.xml
   ```
3. In **Extensions > ReaPack > Browse packages**, install:
   - **Schapps Renamer - a fork of The Last Renamer**
   - **Schapps ReaImGUI Theme**
   - **ReaImGui** (0.10 or newer)
   - **js_ReaScriptAPI**
4. Install the [SWS Extension](https://www.sws-extension.org) and restart REAPER.

Run **schapps_The Last Renamer** from the Action List. Adding it to a toolbar or a
key makes it quick to reach.

## Getting started

1. Select the items you want to name.
2. Pick a scheme in **Settings > Scheme**. Four come with the script:
   - **Example - Legendary AAA Game**: a typical game audio convention.
   - **Universal Category System**: the [UCS](https://universalcategorysystem.com) category and subcategory list.
   - **Example - All Features**: a demo of everything a scheme can do.
   - **Example - Minimalist**: a single text field.
3. Fill in the fields. The **Name Preview** at the bottom shows the result as you type.
4. Click **Rename**, or press Enter in any field.

Each selected item gets the name, numbered in order:

| Before | After |
| --- | --- |
| ![Items before renaming](images/rename-before.png) | ![Items after renaming](images/rename-after.png) |

## Scheme Naming

The **Scheme Naming** tab shows one widget per field in the scheme, top to bottom
in name order:

- **Dropdowns** pick from a list. Many write a short code into the name (for example
  "Interactable" becomes `Int`). Click **x** next to a dropdown to clear it.
  Right-click a dropdown and choose **Rename Selected...** to rename the selected
  option, and its short code, in the scheme.
- **Text fields** take free text. Schemes can set capitalization, so `wood creak`
  can become `Wood_Creak`. Hover **(?)** for the field's help.
- **Checkboxes** add a word when ticked, such as `lp` for loops.
- **Number fields** set where enumeration starts.

Some fields only appear when another field has a certain value. In the All Features
example, picking "Dogs" or "Cats" shows a **Domesticated** checkbox.

Under the fields:

- **Capture Name**: reads the first selected target's name and fills in the fields from it.
- **Clear All Fields**: resets every field.
- **Presets** (page icon): save the current fields as a named preset, then **Load**,
  **Overwrite** or **Delete** presets.
  Presets are saved per scheme in `Presets/<scheme title>.ini` next to the script.
- **History** (clock icon): reload one of the last names you used with this scheme.

  ![History list](images/history.png)

- **Name Preview**: the name as it will be applied. The copy button puts it on the clipboard.

### Targets

| Target | Modes |
| --- | --- |
| **Items** | Selected, All |
| **Regions** | Selected (in the Region/Marker Manager), All, Time Selection, Edit Cursor |
| **Tracks** | Selected, All |
| **Files** | Selected, All (see [Renaming files](#renaming-files)) |

With **Respect Overlaps** on, items that overlap each other on the same track share
a number, and each overlapping group gets the next number.

Below the targets:

- **Rename** applies the name. It can be undone with REAPER's Undo, except for files.
- **Export** runs the script set in **Settings > Export Script**, for example a
  render or export script, so you can name and export in one go.

## Predictive Naming

The **Predictive Naming** tab is a faster way to name things once you know your
scheme. Instead of a widget per field, there's one text box. As you type, it
suggests values for the field you're on. Press Tab to accept the greyed-out
suggestion, or click one from the list.

![Predictive Naming suggestions](images/predictive-suggestions.png)

The table shows each target's current name and its new name, with numbering, before
you rename anything. What you type isn't forced to match the scheme.

![Predictive Naming preview](images/predictive-naming.png)

## Renaming files

Set **Target** to **Files** and a **Files** pane opens beside the fields. Drag files
or folders into it from Finder or Explorer, or click **+** to pick files. Then use
your scheme as usual.

![Renaming files on disk](images/files-target.png)

- The pane shows each file's current and new name. Extensions are kept.
- Problems are shown in red: an empty name, two files getting the same name, or a
  name that already exists on disk. Nothing is renamed until they're fixed.
- Items in the open project that use a renamed file are pointed at the new file.
- **Undo Rename** (top right of the pane) puts the names back. REAPER's Undo can't
  rename files on disk, so use this button instead.
- Drag the divider between the fields and the pane to resize it.

## Visual Editor

Click the diagram icon at the top right (or **Settings > Visual Editor**) to see the
current scheme as a graph. Fields that only show for certain values branch off their
parent, labelled with those values. Click a field to see its type, help text and
values on the right.

![Visual Editor](images/visual-editor.png)

Right-click the canvas to add a field, or right-click a field to edit it, add a child
field, move it, or delete it. Drag a field onto another to make it that field's
child. Middle-drag pans the canvas.

In a dropdown's **Options**, tick **Alphabetize** to keep the list in alphabetical order.
Numbers count up naturally (Item 2 before Item 10), and each item keeps its short code.
New and renamed items move into place when you save the field or add them from the main
window's right-click menu, and the move up/down buttons are turned off. On a dropdown that
uses a shared `$wildcard`, the wildcard itself is sorted, for every field that uses it.

![Visual Editor field menu](images/visual-editor-menu.png)

- **Manage Wildcards...** edits shared `$wildcard` lists that several fields use.
  Fields that use one show a gold outline and a `$`.
- **Root Settings...** edits scheme-wide settings such as the separator and character limit.
- **Undo Last Change** reverts the last edit.

Changes are saved to the scheme's YAML file.

## Metadata

Turn on **Settings > Enable Metadata Tab** to add a **Metadata** tab. Fill in
fields such as description, designer, microphone and location, then click
**Apply Metadata**. The script stores them in a `META` marker after each target,
and REAPER embeds them in the files when you render.

![Metadata tab](images/metadata.png)

Rendering with metadata needs **Add new metadata** turned on in REAPER's Render window.
The fields come from `Meta/meta.yaml` in the script's folder.

## Settings

Click the gear icon at the top right.

<img src="images/settings.png" alt="Settings" width="360" align="right">

**Scheme**

- **Scheme**: which scheme to use.
- **Validate Scheme**: check the scheme for YAML errors.
- **Visual Editor**: open the [Visual Editor](#visual-editor).
- **Add Shared Scheme / Remove Shared Scheme**: use a scheme file from outside the
  schemes folder, such as one your team shares through Perforce.
  Shared scheme filenames can't contain hyphens.
- **Open Schemes Folder / Rescan Folder**: open the folder, or pick up schemes you added to it.

**Perforce**

- **Enable Perforce Integration**: before changing a scheme file that's tracked in
  Perforce, offer to check it out. Needs the `p4` command-line client.

**Options**

- **Auto Clear Fields**: clear the fields whenever a scheme loads.
- **Auto Close on Rename**: close the window after a rename.
- **Enable Metadata Tab**: show the [Metadata](#metadata) tab.
- **Enable Autofill Dropdowns**: experimental dropdowns you can type into, with Tab to complete.
- **NVK Folder Items**: with Items > Selected, rename only NVK folder items.
- **Auto Populate from Selected Item**: when you select an item, fill in the fields from its name.
- **External App Button**: show a button that opens an external app.
- **UI Scale** and **History Count**.

**Export Script**: the Lua script the **Export** button runs. Paths inside the REAPER
resource folder are stored as relative paths.

**Backup**: export the current scheme's presets to an `.ini` file, or drag `.ini`
files into the box and import them. Tick **Overwrite?** to replace existing presets
instead of adding to them.

<br clear="right">

## Writing your own scheme

A scheme is a YAML file in the schemes folder (**Settings > Open Schemes Folder**).
Copy one of the examples to a new file name and edit it, or build it in the
[Visual Editor](#visual-editor). Give your copy a new name: ReaPack may overwrite the
example files when it updates the script.

A small scheme:

```yaml
title: My Game
separator: "_"
find: [" "]
replace: "_"
fields:
  - field: Category
    value: [Ambience, Footsteps, Weapons]
    short: [AMB, FS, WPN]
  - field: Description
    value: ""
    capitalization: Title
    help: What the sound is, from specific to generic.
  - field: Loop
    value: false
    btrue: "lp"
    bfalse: ""
  - field: Enumeration
    value: 1
    zeroes: 1
```

`Footsteps` + `concrete run` + Loop off gives `FS_Concrete_Run_01`, `FS_Concrete_Run_02`, and so on.

Only one number field per scheme counts up. For a number someone types by hand, such as an
ID that must always be 7 digits, use a text field with `zeroes` and `maxchars`:

```yaml
  - field: Asset ID
    value: ""
    zeroes: 6     # an all-digit entry is padded: 300 -> 0000300
    maxchars: 7   # the field accepts no more than 7 characters
```

Linked dropdowns pick the same item by name. When one only exists to write a different
code for the same pick, hide it with `hidelinked`:

```yaml
  - field: Character
    value: [Bob, Alice, Ghost]
    link: "character"
  - field: Character Code
    value: [Bob, Alice]
    short: [B01, A02]
    link: "character"
    hidelinked: true   # not shown; follows Character and adds B01/A02
```

A group always keeps at least one dropdown visible. If you pick an item the hidden field
doesn't have (Ghost here), a yellow warning appears where the field would be, and the
field is left out of the name. The Visual Editor lists those missing items when you tick
**Hide if linked**.

To keep a dropdown sorted as items are added, add `alphabetize: true`. Items added by
hand in the YAML are sorted the next time the list is saved from the script.

Open `Example.yaml` (**Example - All Features**) to see every option in use:
conditional child fields, shared `$wildcard` lists, required fields, character limits
and more. Aaron's [scheme documentation](https://github.com/acendan/reascripts/wiki/The-Last-Renamer)
explains each option. This edition adds `link:` and `hidelinked:` for [linked dropdowns](#what-this-edition-adds),
and `alphabetize:`.

## Credits

The Last Renamer was created by **Aaron Cendan**. Read about it, and the thinking
behind it, at
[aaroncendan.me/side-projects/the-last-renamer](https://www.aaroncendan.me/side-projects/the-last-renamer).
His original is free and open source and available from his ReaPack repository:

```
https://acendan.github.io/reascripts/index.xml
```

This schapps edition is a modified fork of that script by Stephen Schappler.
Please report problems with this edition here, not to Aaron.

## Feedback

Report bugs or request features at
[github.com/schapps/ReaperScripts/issues](https://github.com/schapps/ReaperScripts/issues).
