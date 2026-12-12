# ReaStart Dashboard

A project launcher and organizer for REAPER. ReaStart is a dockable window that lists
every REAPER project under the folders you choose, so you can find, tag, open and create
projects from one place. It was built for game audio teams that keep their projects on a
shared drive: tags, notes and who's working on what are saved next to each project, so
everyone on the team sees the same information.

![The Projects tab, with tag filters on the left and the selected project's details on the right](images/projects-table.png)

ReaStart is a native REAPER extension (not a script) for Windows and macOS.

## Features

- **Browse every project** under one or more root folders, in a table or a grid of artwork cards
- **Search** by name, path or tag, and filter by tags and team members
- **Search inside projects**: find the project an exported file came from by the name of the item or region it was made from
- **Saved views**: keep a set of filters under a name and bring it back with one click
- **Organize** projects with tags, team members, notes, colors, icons and artwork
- **Create** new projects from blank or from a project template, in any folder
- **Sets**: group projects that belong together and open them all at once
- **Track Templates**: browse, tag and insert track templates, and save new ones
- **Auto Rules**: tag, color and assign projects automatically by folder or name
- **Opened By and time tracking**: see who opened each project and how long they actively worked on it
- **See who has a project open**: get a warning before you open a project a teammate is already working in
- **Project Health Monitor**: a separate window that watches the open project for media outside the project folder, missing media and plugins, unused files and unsaved changes
- **Quick search**: a Spotlight-style popup to open a project or insert a template by typing its name
- **Perforce** integration (optional): check out, get latest, view history and submit from the dashboard

## Installation

1. Install [ReaPack](https://reapack.com) if you don't have it.
2. In REAPER, choose **Extensions > ReaPack > Import repositories...** and paste:
   ```
   https://github.com/schapps/ReaperScripts/raw/master/index.xml
   ```
3. In **Extensions > ReaPack > Browse packages**, install **ReaStart Dashboard**.
4. Restart REAPER.

ReaStart adds three actions to the Action List. Bind them to keys or toolbar buttons
(the Schapps toolbar icons package includes a ReaStart icon):

| Action | What it does |
| --- | --- |
| `ReaStart Dashboard: Toggle window` | Opens or closes the dashboard |
| `ReaStart Dashboard: Quick search` | Opens the quick search popup |
| `ReaStart Dashboard: Project Health Monitor` | Opens or closes the Project Health Monitor |

## Getting started

1. Run **ReaStart Dashboard: Toggle window**.
2. The first time, ReaStart asks for your name. It's used to record who opens each
   project, so use the same name your teammates know you by.
3. Click the **gear** (Settings), go to **Directories**, and add the folder (or folders)
   where your projects live under **Project root directories**. Click **Save**.
4. ReaStart scans the folders and lists every `.rpp` it finds. Double-click a project to open it.

Scanning runs in the background, and the list is cached on your computer, so the
dashboard opens instantly even when projects are on a network drive. The status bar
shows **Scanning...** while it works and **Up to date** when it's done. Click
**Refresh** to rescan.

## The window

The header has buttons to **dock or float** the window, open **Settings**, open the
**Project Health Monitor**, and show **About**. Below that are the tabs:

| Tab | Shows |
| --- | --- |
| **Projects** | Every project under your root directories |
| **Recent** | REAPER's recent projects list |
| **Templates** | Your REAPER project templates |
| **Sets** | Groups of projects you've made |
| **Track Templates** | Your track templates |
| **Directory** | A folder tree of your root directories, for creating projects in a specific folder |

Press **Esc** to close the dashboard when it's floating.

## Projects

The Projects, Recent and Templates tabs share the same layout: a toolbar, a search box,
a filter panel on the left, the project list in the middle, and a detail pane on the right.

### Toolbar

- **New Project**: a blank project in a new tab
- **New from template**: pick a project template to start from
- **Open project**: REAPER's open dialog
- **Open selected project**: opens the selected projects
- On the right: **List view**, **Grid view**, **Toggle detail pane**, **Auto Rules**
  (magic wand) and **Time Report** (clock)

### Search and filters

Type in the search box to match project names, paths and tags. **Ctrl+F** (Cmd+F on macOS) jumps to it.

The filter panel lists every tag and team member used in your projects, with a count.
Tick one or more to show only matching projects. **AND** shows projects that have all
the ticked tags; click it to switch to **OR**, which shows projects with any of them.
Right-click a tag or user to edit its name and color or delete it. **+** adds a new one.

Click the **Views**, **Tags** or **Users** heading to collapse that section. A collapsed
section shows how many of its entries are active.

### Saved views

![A saved view selected in the filter panel, showing only the projects that match it](images/saved-views.png)

A saved view remembers a set of filters so you don't have to tick them again: the tags and
users (with **AND**/**OR**), the search text, and list or grid view. Unlike a set, a view
isn't a fixed list. New projects that match the filters show up in it on their own.

To make one, set up the filters you want, click **+** next to **Views** at the top of the
filter panel, and give it a name.

- **Click a view** to apply it, replacing the current filters. The active view is highlighted.
  Click it again to clear the filters.
- **Right-click a view** to **Rename** or **Delete** it, or choose **Update to current filters**
  to save your current filters over it.
- **Drag** views to reorder them.

Views work on the Projects, Recent and Templates tabs. They're stored on your computer,
not shared with the team.

### Searching inside projects

![Searching for "impact": each project shows the region that matched, and the detail pane lists every match](images/search-inside.png)

With **Inside projects** ticked next to the search box (it is by default), search on the
Projects and Recent tabs also looks at the names of the items, regions and subprojects
inside each project. If your exported files are named after items or regions, search for
a file's name to find the project it was made in. You can paste the whole file name:
an extension like `.wav` is ignored.

- Type at least 3 characters to search inside projects.
- The list shows why a project matched, such as `Contains region: SFX_Dirt_Footstep_01 (+3 more)`.
  The detail pane lists the matches under **Search Matches**.
- **Click a match** in the detail pane to open the project and go straight to it, with the
  item selected or the cursor at the region. You can also right-click a project and choose
  **Open and go to item** (or **region** or **subproject**) for its best match.
- With **Collapse subprojects** on, a match inside a subproject shows on its parent project.
- Markers and track names aren't searched.

ReaStart reads each project once in the background to learn its names, and shows
**Indexing projects** with a count next to the search box while it works. Until that
finishes, some matches may be missing. After that it only re-reads projects that change.
Names are from the last time each project was saved.

Untick **Inside projects** to search only project names, paths and tags. ReaStart
remembers your choice.

### List and grid views

The list view is a sortable table. Click a column header to sort.

- **Name**, **Last Modified** and **Size** (the `.rpp` size, or the whole folder with
  **Compute project folder size** on in Settings)
- **Tags** and **Users** (team members)
- **Opened By**: who has opened the project. Hover for dates and open counts.
- **FX** and **Media**: warnings for missing plugins and for media outside the project folder

Pinned projects are listed first. Projects with subprojects show an arrow to expand them
(when **Collapse subprojects** is on in Settings).

The grid view shows each project as a card with its artwork or icon:

![Grid view](images/projects-grid.png)

Click to select, Ctrl/Cmd+click or Shift+click to select several, and use the arrow keys
to move through the list. Double-click a project to open it. Projects open in a new tab,
or in an empty unsaved tab if one is open, unless you turn off **Open project in new tab**.

### Detail pane

The right side shows the selected project's artwork, path, tags, team, who opened it and
when, how much time each person spent on it, file stats, notes, and its Perforce status
if Perforce is on.

### When a teammate has a project open

![A project open on a teammate's computer, with an amber badge in the list and the details on the right](images/open-by-teammate.png)

When someone on your team has a project open, ReaStart shows an amber badge next to its name.
Select the project to see who has it open, on which computer, since when, and whether they
have unsaved changes.

If you open a project that someone else already has open, ReaStart asks first, so you don't
overwrite each other's work:

![ReaStart's warning that Jordan Lee already has the project open](images/already-open.png)

If you open several at once, you can open all of them or only the ones nobody else has
open. If you open a project from REAPER's own File menu instead, ReaStart tells you just
after it opens.

- It works for projects inside your project root directories on a shared drive. Everyone
  needs ReaStart 1.3.0 or later.
- While you have a project open, ReaStart keeps a small hidden file next to it
  (its name contains `.reastart-lock`) and removes it when you close the project. If REAPER crashes,
  teammates stop seeing the project as open after about 5 minutes.
- It's only a warning. It doesn't lock the project or stop anyone from saving.
- Perforce workspaces are separate copies, so badges don't appear between them. With Perforce on,
  the warning also tells you when someone else has the project checked out.

To stop showing teammates what you have open, turn off **Let teammates see when I have a
project open** in **Settings > General**. You'll still see theirs.

### Right-click menu

![Right-click menu on a project](images/context-menu.png)

- **Edit project...**: tags, team, notes, color, icon and artwork
- **Set color...**, **Set icon...**, **Set image artwork...**: for every selected project at once
- **Open in Recovery Mode**: opens the project with its FX offline, for a project that crashes on load
- **Show in Finder** / **Show in Explorer**
- **Pin to top** / **Unpin from top**
- **Tag** and **User**: add or remove a tag or team member on the selected projects
- **Create Set...** and **Add to Set**
- With Perforce on: **Check Out**, **Get Latest**, **Mark for Add**, **Show History** and **Submit...**

### Editing a project

![Edit project](images/edit-project.png)

**Edit project...** sets the project's tags, team members (user tags), notes, color, icon
and artwork. Type in the tag or user box to search existing ones or add a new one.
Artwork picked with **Browse** is copied into the project folder, so it travels with the project.
You can also drag an image file onto a project to use it as artwork.

### Where project info is stored

Everything you set on a project is saved in a small file next to the `.rpp`:

```
Footsteps.rpp
Footsteps.reastart.json
```

When someone copies or syncs the project folder, its tags, notes and history go with it.
There's no server or shared database: everyone who points ReaStart at the same shared
folder sees the same information.

Your own settings, cache, pins, sets and saved views are stored on your computer only, in
`UserPlugins/ReaStart` inside REAPER's resource folder.

## Recent and Templates

**Recent** lists REAPER's recent projects with the same views, filters and detail pane.

**Templates** lists the project templates in REAPER's `ProjectTemplates` folder and in any
**Project template root directories** you add in Settings. Double-click one to start a new
project from it. Templates can be tagged and organized like projects.

## Sets

![Sets](images/sets.png)

A set is a named group of projects, such as everything for one milestone. To make one,
select projects in the Projects tab, right-click, and choose **Create Set...**. Add more
later with **Add to Set**.

Select a set to see its projects and notes, and click the **×** next to a project to remove
it from the set. Double-click a set, or right-click it and choose **Open All Projects**, to
open every project in it. Right-click a set to rename or delete it. Sets are stored on your
computer, not shared with the team.

## Track Templates

![Track Templates](images/track-templates.png)

Lists the track templates in REAPER's `TrackTemplates` folder and in any **Track template
root directories** you add in Settings. Track templates get the same tags, team, notes,
color, icon and artwork as projects, and the same filters. The **FX** column warns when a
template uses plugins you don't have installed.

- **New Track Template**: save the tracks selected in REAPER as a template, choosing
  whether to include items and envelopes
- **Insert Track Template**: insert the selected template into the current project
  (or double-click it)

## Directory

![Directory](images/directory.png)

A folder tree of your project root directories. Expand folders to browse them, and select
one to see the projects and audio files inside.

Click **New Project** to create a project in the selected folder, either **Blank** or
**From Template**. Turn on **Create subdirectory for new project** to put it in its own
folder. Right-click a folder to rename it, delete it, or show it in Finder/Explorer.

## Auto Rules

![Auto Rules](images/auto-rules.png)

Auto Rules tag projects for you. Each rule says: **when** a project is inside a folder
(**Folder path**) or its name contains some text (**Name pattern**), **then** give it these
tags, team members, icon, color and artwork. Open it with the magic wand in the toolbar.

- Rules apply to **Projects** or **Track Templates**.
- Rules are checked from the top. Tags and team members from every matching rule are
  added together; for icon and color, the first matching rule wins. Use the arrows next to
  **Edit Rule** to change the order.
- Anything you set on a project yourself takes priority over a rule.
- Rules don't write to the project's own file. Delete a rule and its tags go away.

Rules are saved to an **Auto rule definitions file**. In **Settings > General**, point it at
a file on your shared drive and the whole team uses the same rules; changes anyone makes
show up for everyone. **Export** saves a copy of your rules to another file.

## Time tracking

ReaStart records how long each person actively works on each project, per day. Time only
counts while you're making changes: once you've made no edits for a few minutes (3 by
default, set in **Settings > General**), the clock stops until you edit again. Leaving a
project open overnight doesn't count.

Each project's time shows in its detail pane. The **Time Report** (clock button) totals it
across projects and people, filtered by user, project and date range:

![Time Report](images/time-report.png)

## Project Health Monitor

![Project Health Monitor](images/health-monitor.png)

A separate window that watches whichever project tab is active and shows six checks.
Click a tile to list what it found.

| Check | Warns about |
| --- | --- |
| **Outside Project** | Media used by the project that lives outside the project folder |
| **Missing Media** | Media files that are offline or missing |
| **Missing Plugins** | Plugins the project uses that aren't installed |
| **Unused Media** | Audio files in the project's recording folder that no item uses |
| **Folder Size** | The project folder's size, by category (media, peaks, backups, other) |
| **Unsaved Changes** | Whether the project has unsaved changes, and when it was last saved |

Some checks have a **Fix All** button:

- **Outside Project** copies the files into the project folder and relinks the items to the copies.
  The wrench next to each file does the same for one file.
- **Missing Media** runs SWS's *Find missing media* action (needs the SWS extension).
- **Unused Media** opens REAPER's *Project Directory Cleanup*, where you choose what to delete.

The monitor updates on its own when you switch project tabs or make changes. Dock it
anywhere in REAPER; it's sized to sit along the bottom of the main window. Choose which
tiles to show in **Settings > Health Monitor**, and turn on **Open Project Health Monitor
when REAPER starts** in **Settings > General** to keep it open.

## Quick search

![Quick search](images/spotlight.png)

**ReaStart Dashboard: Quick search** opens a small search box over REAPER. Type part of a
name, path or tag to search projects, project templates and track templates. Use the
**up and down arrows** to pick a result and **Enter** to open the project or insert the
template. **Esc** closes it. Bind this action to a shortcut for the fastest way to open a project.

![Quick search showing regions found inside projects](images/spotlight-inside.png)

Quick search also [looks inside projects](#searching-inside-projects). Those results are in
their own **Inside Projects** group, one per project. Press **Enter** to open the project, or
**Shift+Enter** to open it and go to the matching item or region. The **Inside projects**
checkbox in the dashboard doesn't affect quick search.

## Perforce

If your team uses Perforce, turn on **Enable Perforce integration** in **Settings > Perforce**
and enter your server (P4PORT), user (P4USER) and workspace (P4CLIENT). ReaStart uses the
`p4` command-line client; set its path if it isn't found.

The detail pane then shows each project's status (checked out by you, locked by someone
else, not in the workspace, and so on), and the right-click menu gets **Check Out**,
**Get Latest**, **Mark for Add**, **Show History** and **Submit...**.

- **Lock files on checkout**: lock the files so no one else can submit them
- **Automatically check out on open**: check out a project when you open it from ReaStart

## Settings

![Settings](images/settings.png)

**General**

- **Your name**, and the idle time after which active time stops counting
- **Let teammates see when I have a project open**: see
  [When a teammate has a project open](#when-a-teammate-has-a-project-open)
- **Open ReaStart when REAPER starts**
- **Open ReaStart when a new project tab is created**
- **Open Project Health Monitor when REAPER starts**
- **Collapse subprojects**: list subprojects under their parent project instead of on their own
- **Compute project folder size**: show the whole folder's size instead of the `.rpp` size
  (slower on network drives)
- **Open project in new tab**
- **Close ReaStart window on project load**
- **Auto rule definitions file**: see [Auto Rules](#auto-rules)
- **Tab to open on launch**: Projects, Recent, Sets, or the tab you used last (**Most Recent**)

**Directories**: project root directories, project template root directories, and track
template root directories.

**Perforce**: see [Perforce](#perforce).

**Appearance**: accent color, Health Monitor status colors, and the default sort column and direction.

**Health Monitor**: which tiles to show.

## Troubleshooting

**No projects show up.** Check that a project root directory is set in **Settings >
Directories**, then click **Refresh**. ReaStart looks for `.rpp` files in every folder
under each root.

**The list is out of date.** Click **Refresh** in the status bar. Changes on a network
drive can take a moment to appear.

**Searching for an item or region doesn't find its project.** Check that **Inside projects**
is ticked next to the search box and that **Indexing projects** has finished. The project
also needs to have been saved since the item or region was named.

**A teammate's tags or notes don't show up.** They're saved in the `.reastart.json` file
next to the project. Make sure that file was synced or copied along with the `.rpp`.

**A project shows as open, but nobody has it open.** REAPER probably crashed or lost its
connection on that computer. The badge goes away on its own after about 5 minutes.

**Missing Media's Fix All does nothing.** It needs the [SWS Extension](https://www.sws-extension.org).

## Feedback

Report bugs or request features at
[github.com/schapps/ReaperScripts/issues](https://github.com/schapps/ReaperScripts/issues).
